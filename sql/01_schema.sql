-- =====================================================================
-- Buchtausch-App: Schema
-- =====================================================================

-- PostGIS liefert den Datentyp geography und die Funktionen für die Umkreissuche.
CREATE EXTENSION IF NOT EXISTS postgis;


-- ---------------------------------------------------------------------
-- Wertebereiche (feste Wertelisten als Aufzählungstypen)
-- ---------------------------------------------------------------------

-- Rollen der Benutzenden.
CREATE TYPE rolle_t AS ENUM ('benutzende', 'admin');

-- Zustand eines Exemplars.
CREATE TYPE zustand_t AS ENUM ('neuwertig', 'sehr_gut', 'gut', 'gebraucht', 'beschaedigt');

-- Ablauf einer Ausleihe von der Anfrage bis zur Rückgabe.
CREATE TYPE ausleihstatus_t AS ENUM (
    'angefragt', 'bestaetigt', 'abgelehnt',
    'ausgeliehen', 'zurueckgegeben', 'nicht_zurueckgegeben'
);

-- Richtung einer Nutzerbewertung.
CREATE TYPE richtung_t AS ENUM ('an_ausleihende', 'an_verleihende');


-- ---------------------------------------------------------------------
-- Personen, Orte, Zeiten
-- ---------------------------------------------------------------------

-- Registrierte Personen mit Anschrift, Rolle und Sperrkennzeichen.
CREATE TABLE benutzende (
    benutzer_id integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vorname     varchar(100) NOT NULL,
    nachname    varchar(100) NOT NULL,
    strasse     varchar(100) NOT NULL,
    hausnummer  varchar(10)  NOT NULL,
    plz         char(5)      NOT NULL CHECK (plz ~ '^[0-9]{5}$'),
    ort         varchar(100) NOT NULL,
    email       varchar(254) NOT NULL UNIQUE,
    telefon     varchar(30),
    rolle       rolle_t      NOT NULL DEFAULT 'benutzende',
    gesperrt    boolean      NOT NULL DEFAULT false
);

-- Jeder Abholort gehört genau einer Person. Darüber erschließt sich, wem ein Exemplar gehört.
CREATE TABLE abholort (
    abholort_id integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    benutzer_id integer      NOT NULL REFERENCES benutzende (benutzer_id) ON DELETE CASCADE,
    bezeichnung varchar(50)  NOT NULL,
    strasse     varchar(100) NOT NULL,
    hausnummer  varchar(10)  NOT NULL,
    plz         char(5)      NOT NULL CHECK (plz ~ '^[0-9]{5}$'),
    ort         varchar(100) NOT NULL,
    -- 4326 = WGS 84, das Koordinatensystem von GPS (Länge und Breite).
    standort    geography(Point, 4326) NOT NULL,
    -- Jede Person benennt ihre Abholorte eindeutig.
    UNIQUE (benutzer_id, bezeichnung)
);

-- Konkrete Abholtermine, die an einem Abholort angeboten werden.
CREATE TABLE zeitslot (
    zeitslot_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    abholort_id integer NOT NULL REFERENCES abholort (abholort_id) ON DELETE CASCADE,
    datum       date    NOT NULL,
    beginn      time    NOT NULL,
    ende        time    NOT NULL,
    CHECK (ende > beginn),

    -- Derselbe Termin wird an einem Ort nicht doppelt angelegt.
    UNIQUE (abholort_id, datum, beginn),
    -- Ziel des Fremdschlüssels in ausleihe, der Zeitslot und Abholort gemeinsam prüft.
    UNIQUE (zeitslot_id, abholort_id)
);


-- ---------------------------------------------------------------------
-- Bücher und Stammdaten
-- ---------------------------------------------------------------------

-- Stammdaten der Verlage.
CREATE TABLE verlag (
    verlag_id integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      varchar(100) NOT NULL UNIQUE
);

-- Stammdaten der Sprachen.
CREATE TABLE sprache (
    sprachcode  char(2)     PRIMARY KEY CHECK (sprachcode ~ '^[a-z]{2}$'),
    bezeichnung varchar(50) NOT NULL UNIQUE
);

-- Stammdaten der Genres.
CREATE TABLE genre (
    genre_id    integer     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bezeichnung varchar(50) NOT NULL UNIQUE
);

-- Eine Buchausgabe. Übersetzungen und andere Formate haben eine eigene ISBN
-- und sind deshalb eigene Einträge.
CREATE TABLE buch (
    isbn             char(13)     PRIMARY KEY CHECK (isbn ~ '^[0-9]{13}$'),
    titel            varchar(200) NOT NULL,
    erscheinungsjahr smallint     CHECK (erscheinungsjahr BETWEEN 1450 AND 2100),
    verlag_id        integer      NOT NULL REFERENCES verlag (verlag_id),
    sprachcode       char(2)      NOT NULL REFERENCES sprache (sprachcode)
);

-- Auflösung der n:m-Beziehung zwischen buch und genre.
CREATE TABLE buch_genre (
    isbn       char(13) NOT NULL REFERENCES buch (isbn) ON DELETE CASCADE,
    genre_id   integer  NOT NULL REFERENCES genre (genre_id),
    hauptgenre boolean  NOT NULL DEFAULT false,
    PRIMARY KEY (isbn, genre_id)
);

-- Mitwirkende an Büchern, keine Benutzer der App.
CREATE TABLE person (
    person_id integer      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      varchar(100) NOT NULL
);

-- Art der Mitwirkung an einem Buch, z. B. Autor oder Übersetzer.
CREATE TABLE funktion (
    funktion_id integer     GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    bezeichnung varchar(50) NOT NULL UNIQUE
);

-- Dreifachbeziehung zwischen buch, person und funktion. Der Schlüssel umfasst
-- alle drei Spalten, damit eine Person an einem Buch mehrere Funktionen haben kann.
CREATE TABLE mitwirkung (
    isbn        char(13) NOT NULL REFERENCES buch (isbn) ON DELETE CASCADE,
    person_id   integer  NOT NULL REFERENCES person (person_id),
    funktion_id integer  NOT NULL REFERENCES funktion (funktion_id),
    PRIMARY KEY (isbn, person_id, funktion_id)
);

-- Der Besitzer wird nicht gespeichert. Er ergibt sich über den Abholort,
-- sonst wäre die Angabe doppelt vorhanden (dritte Normalform).
CREATE TABLE exemplar (
    exemplar_id           integer   GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    isbn                  char(13)  NOT NULL REFERENCES buch (isbn),
    abholort_id           integer   NOT NULL REFERENCES abholort (abholort_id),
    zustand               zustand_t NOT NULL,
    max_ausleihdauer_tage smallint  NOT NULL CHECK (max_ausleihdauer_tage > 0),
    postversand           boolean   NOT NULL DEFAULT false,
    -- Vom Besitzer zum Verleih angeboten. Ob das Exemplar gerade verliehen ist,
    -- ergibt sich aus den Ausleihen und wird nicht gespeichert.
    freigegeben           boolean   NOT NULL DEFAULT true,
    -- Ziel des Fremdschlüssels in ausleihe, der Exemplar und Abholort gemeinsam prüft.
    UNIQUE (exemplar_id, abholort_id)
);


-- ---------------------------------------------------------------------
-- Ausleihe und Bewertungen
-- ---------------------------------------------------------------------

-- Dreifachbeziehung zwischen ausleihender Person, Exemplar und Zeitslot.
CREATE TABLE ausleihe (
    ausleihe_id           integer         GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ausleihende_id        integer         NOT NULL REFERENCES benutzende (benutzer_id),
    exemplar_id           integer         NOT NULL,
    -- Abholort des Exemplars. Über diese Spalte prüfen die beiden zusammengesetzten
    -- Fremdschlüssel unten, dass der Zeitslot zum Abholort des Exemplars gehört.
    -- Die Angabe ist damit bewusst doppelt vorhanden (Abweichung von der dritten Normalform).
    abholort_id           integer         NOT NULL,
    -- Ohne Zeitslot erfolgt die Übergabe per Post.
    zeitslot_id           integer,
    status                ausleihstatus_t NOT NULL DEFAULT 'angefragt',
    anfragedatum          date            NOT NULL DEFAULT CURRENT_DATE,
    ausleihdatum          date,
    -- Wird bei der Übergabe von einem Trigger berechnet (Ausleihdatum plus maximale
    -- Ausleihdauer) und ändert sich danach nicht mehr, auch wenn die Ausleihdauer
    -- des Exemplars angepasst wird.
    faelligkeitsdatum     date,
    rueckgabedatum        date,
    zustand_bei_rueckgabe zustand_t,
    termin_eingehalten    boolean,
    -- Der Abholort der Ausleihe ist der Abholort des Exemplars.
    FOREIGN KEY (exemplar_id, abholort_id) REFERENCES exemplar (exemplar_id, abholort_id),
    -- Der Zeitslot liegt an diesem Abholort. Ohne Zeitslot entfällt die Prüfung.
    FOREIGN KEY (zeitslot_id, abholort_id) REFERENCES zeitslot (zeitslot_id, abholort_id),
    -- Die Übergabe kann nicht vor der Anfrage liegen.
    CHECK (ausleihdatum >= anfragedatum),
    -- Die Rückgabe kann nicht vor der Übergabe liegen.
    CHECK (rueckgabedatum >= ausleihdatum),
    -- Eine Fälligkeit gibt es genau dann, wenn das Buch übergeben wurde.
    CHECK ((ausleihdatum IS NULL) = (faelligkeitsdatum IS NULL)),
    -- Ab dem Status 'ausgeliehen' muss ein Ausleihdatum vorhanden sein.
    CHECK (status IN ('angefragt', 'bestaetigt', 'abgelehnt') OR ausleihdatum IS NOT NULL),
    -- Ein Rückgabedatum gibt es genau beim Status 'zurueckgegeben'.
    CHECK ((status = 'zurueckgegeben') = (rueckgabedatum IS NOT NULL))
);

-- Die Bewertung hängt an der Ausleihe und gehört damit zu einem konkreten Ausleihvorgang.
-- Ein Trigger stellt sicher, dass erst nach der Rückgabe bewertet werden kann.
CREATE TABLE buchbewertung (
    buchbewertung_id integer  GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ausleihe_id      integer  NOT NULL UNIQUE REFERENCES ausleihe (ausleihe_id) ON DELETE CASCADE,
    punkte           smallint NOT NULL CHECK (punkte BETWEEN 1 AND 5),
    kommentar        text,
    datum            date     NOT NULL DEFAULT CURRENT_DATE,
    ausgeblendet     boolean  NOT NULL DEFAULT false
);


-- Gegenseitige Bewertung von verleihender und ausleihender Person.
CREATE TABLE nutzerbewertung (
    nutzerbewertung_id integer    GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ausleihe_id        integer    NOT NULL REFERENCES ausleihe (ausleihe_id) ON DELETE CASCADE,
    richtung           richtung_t NOT NULL,
    punkte             smallint   NOT NULL CHECK (punkte BETWEEN 1 AND 5),
    kommentar          text,
    datum              date       NOT NULL DEFAULT CURRENT_DATE,
    ausgeblendet       boolean    NOT NULL DEFAULT false,
    -- Je Ausleihe und Richtung ist nur eine Bewertung möglich.
    UNIQUE (ausleihe_id, richtung)
);


-- ---------------------------------------------------------------------
-- Indizes
-- ---------------------------------------------------------------------

-- Räumlicher Index für die Umkreissuche.
CREATE INDEX idx_abholort_standort ON abholort USING gist (standort);

-- Volltextindex für die Suche nach Buchtiteln in deutscher Sprache.
CREATE INDEX idx_buch_titel_volltext ON buch USING gin (to_tsvector('german', titel));

-- Ein Zeitslot kann nur einmal vergeben werden. Abgelehnte Anfragen werden nicht berücksichtigt,
-- damit der Termin danach wieder frei ist.
CREATE UNIQUE INDEX uq_ausleihe_zeitslot_aktiv
    ON ausleihe (zeitslot_id)
    WHERE zeitslot_id IS NOT NULL AND status <> 'abgelehnt';

-- Ein Exemplar kann nicht gleichzeitig mehrfach verliehen sein.
-- Mehrere offene Anfragen sind erlaubt, aber nur eine laufende Ausleihe.
CREATE UNIQUE INDEX uq_ausleihe_exemplar_laufend
    ON ausleihe (exemplar_id)
    WHERE status IN ('bestaetigt', 'ausgeliehen', 'nicht_zurueckgegeben');

-- Je Buch kann höchstens ein Genre das Hauptgenre sein.
CREATE UNIQUE INDEX uq_buch_genre_hauptgenre
    ON buch_genre (isbn)
    WHERE hauptgenre;
