-- =====================================================================
-- Buchtausch-App: Beispieldaten
-- =====================================================================

-- Die IDs werden in Einfügereihenfolge ab 1 vergeben, darauf beziehen sich die Fremdschlüssel.

-- Sprachen.
INSERT INTO sprache (sprachcode, bezeichnung) VALUES
    ('de', 'Deutsch'),
    ('en', 'Englisch'),
    ('fr', 'Französisch'),
    ('es', 'Spanisch'),
    ('it', 'Italienisch'),
    ('nl', 'Niederländisch'),
    ('pl', 'Polnisch'),
    ('tr', 'Türkisch'),
    ('sv', 'Schwedisch'),
    ('da', 'Dänisch');

-- Verlage.
INSERT INTO verlag (name) VALUES
    ('Lindenhof Verlag'),
    ('Nordlicht Verlag'),
    ('Edition Morgenrot'),
    ('Hafenstadt Verlag'),
    ('Kranich Verlag'),
    ('Verlag am Mühlbach'),
    ('Silberdistel Verlag'),
    ('Papierboot Verlag'),
    ('Edition Fernweh'),
    ('Tintenfass Verlag');

-- Genres.
INSERT INTO genre (bezeichnung) VALUES
    ('Krimi'),
    ('Roman'),
    ('Fantasy'),
    ('Historischer Roman'),
    ('Kochbuch'),
    ('Ratgeber'),
    ('Sachbuch'),
    ('Kinderbuch'),
    ('Jugendbuch'),
    ('Biografie');

-- Funktionen für die Mitwirkung an Büchern.
INSERT INTO funktion (bezeichnung) VALUES
    ('Autor'),
    ('Übersetzer'),
    ('Illustrator'),
    ('Herausgeber'),
    ('Fotograf'),
    ('Lektor'),
    ('Verfasser des Vorworts'),
    ('Verfasser des Nachworts'),
    ('Kartograf'),
    ('Bearbeiter');

-- Mitwirkende an den Büchern.
INSERT INTO person (name) VALUES
    ('Henrike Albers'),
    ('Matthias Dorn'),
    ('Ilse Winterfeld'),
    ('Karolina Mertens'),
    ('Georg Hansen'),
    ('Eleanor Whitcombe'),
    ('Stefan Roth'),
    ('Wilhelm Petersen'),
    ('Nora Lindqvist'),
    ('Emil Faber'),
    ('Camille Dufresne'),
    ('Sabine Oltmann');

-- 'Der stille Hafen' ist die Übersetzung von 'The Quiet Harbour' und deshalb
-- eine eigene Ausgabe mit eigener ISBN.
INSERT INTO buch (isbn, titel, erscheinungsjahr, verlag_id, sprachcode) VALUES
    ('9783990000373', 'Das Schweigen am Fluss',         2019,  1, 'de'),
    ('9783990000748', 'Der letzte Leuchtturm',          2021,  2, 'de'),
    ('9783990001110', 'Sterne über dem Moor',           2017,  3, 'de'),
    ('9783990001486', 'Die Kartenmacherin',             2020,  4, 'de'),
    ('9783990001851', 'Brot backen ohne Eile',          2022,  5, 'de'),
    ('9783990002223', 'The Quiet Harbour',              2018,  6, 'en'),
    ('9783990002599', 'Der stille Hafen',               2020,  2, 'de'),
    ('9783990002964', 'Kleine Geschichte der Seefahrt', 2016,  7, 'de'),
    ('9783990003336', 'Mira und der Wolkendrache',      2023,  8, 'de'),
    ('9783990003701', 'Zwischen zwei Sommern',          2015,  9, 'de'),
    ('9783990004074', 'Le jardin d''hiver',             2014, 10, 'fr'),
    ('9783990004449', 'Gärtnern auf dem Balkon',        2024,  5, 'de');

-- Jedes Buch hat genau ein Hauptgenre, einige zusätzlich ein weiteres Genre.
INSERT INTO buch_genre (isbn, genre_id, hauptgenre) VALUES
    ('9783990000373', 1, true),
    ('9783990000373', 2, false),
    ('9783990000748', 2, true),
    ('9783990001110', 3, true),
    ('9783990001110', 9, false),
    ('9783990001486', 4, true),
    ('9783990001486', 2, false),
    ('9783990001851', 5, true),
    ('9783990001851', 6, false),
    ('9783990002223', 1, true),
    ('9783990002599', 1, true),
    ('9783990002964', 7, true),
    ('9783990003336', 8, true),
    ('9783990003336', 3, false),
    ('9783990003701', 2, true),
    ('9783990003701', 9, false),
    ('9783990004074', 2, true),
    ('9783990004449', 6, true);

-- Zwei Personen haben an einem Buch jeweils zwei Funktionen.
INSERT INTO mitwirkung (isbn, person_id, funktion_id) VALUES
    ('9783990000373',  1, 1),
    ('9783990000748',  2, 1),
    ('9783990001110',  3, 1),
    ('9783990001110',  3, 3),
    ('9783990001486',  4, 1),
    ('9783990001851',  5, 1),
    ('9783990001851', 12, 5),
    ('9783990002223',  6, 1),
    ('9783990002599',  6, 1),
    ('9783990002599',  7, 2),
    ('9783990002964',  8, 1),
    ('9783990002964',  2, 4),
    ('9783990003336',  9, 1),
    ('9783990003336', 10, 3),
    ('9783990003701',  4, 1),
    ('9783990004074', 11, 1),
    ('9783990004449', 12, 1),
    ('9783990004449', 12, 5);

-- Benutzende. Die erste Person ist Administrator.
INSERT INTO benutzende (vorname, nachname, strasse, hausnummer, plz, ort, email, telefon, rolle) VALUES
    ('Anna',   'Berger',  'Ahornweg',        '12',  '10435', 'Berlin', 'anna.berger@example.org',   '030 5550101', 'admin'),
    ('Jonas',  'Keller',  'Birkenallee',     '7',   '10437', 'Berlin', 'jonas.keller@example.org',  '030 5550102', 'benutzende'),
    ('Miriam', 'Vogt',    'Kastanienring',   '31a', '10119', 'Berlin', 'miriam.vogt@example.org',   NULL,          'benutzende'),
    ('Tobias', 'Lenz',    'Ulmenstraße',     '4',   '10405', 'Berlin', 'tobias.lenz@example.org',   '030 5550104', 'benutzende'),
    ('Selin',  'Aydin',   'Eschenpfad',      '18',  '10247', 'Berlin', 'selin.aydin@example.org',   '030 5550105', 'benutzende'),
    ('Paul',   'Richter', 'Weidenufer',      '2',   '10999', 'Berlin', 'paul.richter@example.org',  NULL,          'benutzende'),
    ('Clara',  'Neumann', 'Holunderweg',     '25',  '10961', 'Berlin', 'clara.neumann@example.org', '030 5550107', 'benutzende'),
    ('Felix',  'Brandt',  'Erlenstraße',     '9',   '12043', 'Berlin', 'felix.brandt@example.org',  '030 5550108', 'benutzende'),
    ('Lea',    'Sommer',  'Pappelhof',       '14',  '10827', 'Berlin', 'lea.sommer@example.org',    NULL,          'benutzende'),
    ('David',  'Krause',  'Lärchenweg',      '3',   '10781', 'Berlin', 'david.krause@example.org',  '030 5550110', 'benutzende');

-- Abholorte in Berlin. Zwei Personen haben zwei Abholorte.
-- ST_MakePoint erwartet erst die Länge, dann die Breite.
INSERT INTO abholort (benutzer_id, bezeichnung, strasse, hausnummer, plz, ort, standort) VALUES
    ( 1, 'Zuhause', 'Ahornweg',        '12',  '10435', 'Berlin', ST_SetSRID(ST_MakePoint(13.4105, 52.5385), 4326)::geography),
    ( 2, 'Zuhause', 'Birkenallee',     '7',   '10437', 'Berlin', ST_SetSRID(ST_MakePoint(13.4150, 52.5440), 4326)::geography),
    ( 2, 'Büro',    'Zedernplatz',     '1',   '10178', 'Berlin', ST_SetSRID(ST_MakePoint(13.4090, 52.5215), 4326)::geography),
    ( 3, 'Zuhause', 'Kastanienring',   '31a', '10119', 'Berlin', ST_SetSRID(ST_MakePoint(13.4020, 52.5300), 4326)::geography),
    ( 4, 'Zuhause', 'Ulmenstraße',     '4',   '10405', 'Berlin', ST_SetSRID(ST_MakePoint(13.4230, 52.5330), 4326)::geography),
    ( 5, 'Zuhause', 'Eschenpfad',      '18',  '10247', 'Berlin', ST_SetSRID(ST_MakePoint(13.4640, 52.5150), 4326)::geography),
    ( 5, 'Café',    'Platanenstraße',  '40',  '10245', 'Berlin', ST_SetSRID(ST_MakePoint(13.4560, 52.5080), 4326)::geography),
    ( 6, 'Zuhause', 'Weidenufer',      '2',   '10999', 'Berlin', ST_SetSRID(ST_MakePoint(13.4260, 52.4990), 4326)::geography),
    ( 7, 'Zuhause', 'Holunderweg',     '25',  '10961', 'Berlin', ST_SetSRID(ST_MakePoint(13.3950, 52.4930), 4326)::geography),
    ( 8, 'Zuhause', 'Erlenstraße',     '9',   '12043', 'Berlin', ST_SetSRID(ST_MakePoint(13.4370, 52.4810), 4326)::geography),
    ( 9, 'Zuhause', 'Pappelhof',       '14',  '10827', 'Berlin', ST_SetSRID(ST_MakePoint(13.3560, 52.4860), 4326)::geography),
    (10, 'Zuhause', 'Lärchenweg',      '3',   '10781', 'Berlin', ST_SetSRID(ST_MakePoint(13.3520, 52.4960), 4326)::geography);

-- Abholtermine an den Abholorten.
INSERT INTO zeitslot (abholort_id, datum, beginn, ende) VALUES
    ( 1, '2026-09-05', '10:00', '12:00'),
    ( 2, '2026-09-12', '10:00', '11:00'),
    ( 3, '2026-09-15', '12:00', '13:00'),
    ( 4, '2026-09-19', '15:00', '17:00'),
    ( 5, '2026-09-26', '09:00', '11:00'),
    ( 6, '2026-10-03', '14:00', '16:00'),
    ( 7, '2026-10-10', '11:00', '12:00'),
    ( 8, '2026-10-17', '18:00', '19:00'),
    (10, '2026-10-24', '10:00', '12:00'),
    (11, '2026-11-07', '16:00', '18:00'),
    (12, '2026-11-14', '10:00', '11:00'),
    ( 1, '2026-12-12', '10:00', '12:00'),
    ( 4, '2026-12-12', '15:00', '17:00'),
    ( 8, '2026-12-19', '18:00', '19:00'),
    ( 2, '2026-12-19', '10:00', '11:00'),
    ( 5, '2026-12-20', '09:00', '11:00');

-- Von zwei Büchern gibt es je zwei Exemplare verschiedener Besitzer.
-- Das letzte Exemplar ist nicht freigegeben.
INSERT INTO exemplar (isbn, abholort_id, zustand, max_ausleihdauer_tage, postversand, freigegeben) VALUES
    ('9783990000373',  1, 'sehr_gut',  28, false, true),
    ('9783990000748',  2, 'gut',       21, true,  true),
    ('9783990001110',  3, 'gebraucht', 14, false, true),
    ('9783990001486',  4, 'neuwertig', 28, true,  true),
    ('9783990001851',  5, 'gut',       21, false, true),
    ('9783990002223',  6, 'sehr_gut',  30, true,  true),
    ('9783990002599',  7, 'gut',       14, false, true),
    ('9783990002964',  8, 'gebraucht', 28, false, true),
    ('9783990003336',  9, 'neuwertig', 21, true,  true),
    ('9783990003701', 10, 'gut',       28, false, true),
    ('9783990004074', 11, 'sehr_gut',  14, false, true),
    ('9783990004449', 12, 'neuwertig', 21, false, true),
    ('9783990000373',  4, 'gut',       28, false, true),
    ('9783990000748',  9, 'gebraucht', 21, true,  false);

-- abholort_id ist der Abholort des Exemplars.
-- Ausleihen ohne Zeitslot liefen per Post. Zeitslot 14 wurde nach einer
-- Ablehnung erneut angefragt.
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id, status, anfragedatum, ausleihdatum, rueckgabedatum, zustand_bei_rueckgabe, termin_eingehalten) VALUES
    ( 2,  1,  1,    1, 'zurueckgegeben',       '2026-09-01', '2026-09-05', '2026-09-28', 'sehr_gut',  true),
    ( 3,  2,  2,    2, 'zurueckgegeben',       '2026-09-08', '2026-09-12', '2026-10-01', 'gut',       true),
    ( 4,  3,  3,    3, 'zurueckgegeben',       '2026-09-10', '2026-09-15', '2026-10-02', 'gebraucht', false),
    ( 5,  4,  4,    4, 'zurueckgegeben',       '2026-09-15', '2026-09-19', '2026-10-10', 'sehr_gut',  true),
    ( 6,  5,  5,    5, 'zurueckgegeben',       '2026-09-20', '2026-09-26', '2026-10-15', 'gut',       true),
    ( 7,  6,  6,    6, 'zurueckgegeben',       '2026-09-28', '2026-10-03', '2026-10-30', 'sehr_gut',  true),
    ( 8,  7,  7,    7, 'zurueckgegeben',       '2026-10-05', '2026-10-10', '2026-10-24', 'gut',       true),
    ( 9,  8,  8,    8, 'zurueckgegeben',       '2026-10-12', '2026-10-17', '2026-11-10', 'gebraucht', true),
    ( 1,  9,  9, NULL, 'zurueckgegeben',       '2026-10-15', '2026-10-19', '2026-11-06', 'neuwertig', NULL),
    ( 2, 10, 10,    9, 'zurueckgegeben',       '2026-10-20', '2026-10-24', '2026-11-20', 'gut',       true),
    (10, 11, 11,   10, 'nicht_zurueckgegeben', '2026-11-02', '2026-11-07', NULL,         NULL,        true),
    ( 3, 12, 12,   11, 'ausgeliehen',          '2026-11-10', '2026-11-14', NULL,         NULL,        true),
    ( 4,  1,  1,   12, 'bestaetigt',           '2026-12-01', NULL,         NULL,         NULL,        NULL),
    ( 6, 13,  4,   13, 'angefragt',            '2026-12-03', NULL,         NULL,         NULL,        NULL),
    ( 7,  8,  8,   14, 'abgelehnt',            '2026-11-28', NULL,         NULL,         NULL,        NULL),
    ( 5,  2,  2, NULL, 'ausgeliehen',          '2026-11-25', '2026-11-28', NULL,         NULL,        NULL),
    ( 9,  8,  8,   14, 'angefragt',            '2026-12-02', NULL,         NULL,         NULL,        NULL);

-- Das Konto von David Krause wird erst nach den Ausleihen gesperrt, weil
-- gesperrte Konten keine Ausleihe anfragen können.
UPDATE benutzende SET gesperrt = true WHERE email = 'david.krause@example.org';

-- Die Bewertung zu Ausleihe 7 wurde vom Administrator ausgeblendet.
INSERT INTO buchbewertung (ausleihe_id, punkte, kommentar, datum, ausgeblendet) VALUES
    ( 1, 5, 'Spannend bis zur letzten Seite.',                 '2026-09-29', false),
    ( 2, 4, 'Ruhig erzählt, sehr stimmungsvoll.',              '2026-10-02', false),
    ( 3, 3, 'Schöne Idee, in der Mitte etwas langatmig.',      '2026-10-03', false),
    ( 4, 5, 'Toll recherchiert, klare Empfehlung.',            '2026-10-11', false),
    ( 5, 4, 'Die Rezepte gelingen auch Anfängern.',            '2026-10-16', false),
    ( 6, 4, 'Good plot, a little slow at the start.',          '2026-10-31', false),
    ( 7, 1, 'Unsachlicher Kommentar ohne Bezug zum Buch.',     '2026-10-25', true),
    ( 8, 3, 'Informativ, aber sehr trocken geschrieben.',      '2026-11-11', false),
    ( 9, 5, 'Meine Tochter wollte es jeden Abend hören.',      '2026-11-07', false),
    (10, 4, NULL,                                              '2026-11-21', false);

-- Bewertungen in beiden Richtungen.
INSERT INTO nutzerbewertung (ausleihe_id, richtung, punkte, kommentar, datum) VALUES
    ( 1, 'an_ausleihende', 5, 'Pünktlich abgeholt und zurückgebracht.',   '2026-09-28'),
    ( 1, 'an_verleihende', 5, 'Buch war wie beschrieben.',                '2026-09-29'),
    ( 2, 'an_ausleihende', 5, NULL,                                       '2026-10-01'),
    ( 2, 'an_verleihende', 4, 'Nette Übergabe.',                          '2026-10-02'),
    ( 3, 'an_ausleihende', 2, 'Kam zu spät zum Termin, Rückgabe verspätet.', '2026-10-02'),
    ( 3, 'an_verleihende', 4, NULL,                                       '2026-10-03'),
    ( 4, 'an_ausleihende', 5, 'Sehr sorgfältiger Umgang mit dem Buch.',   '2026-10-10'),
    ( 4, 'an_verleihende', 5, 'Zustand sogar besser als angegeben.',      '2026-10-11'),
    ( 5, 'an_ausleihende', 4, NULL,                                       '2026-10-15'),
    ( 5, 'an_verleihende', 5, 'Unkomplizierte Abholung.',                 '2026-10-16'),
    ( 6, 'an_verleihende', 4, 'Alles bestens.',                           '2026-10-31'),
    (11, 'an_ausleihende', 1, 'Buch wurde nicht zurückgegeben.',          '2026-11-30');
