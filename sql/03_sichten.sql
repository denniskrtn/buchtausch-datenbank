-- =====================================================================
-- Buchtausch-App: Sichten und Funktionen
-- =====================================================================

-- Exemplare mit Buch, Besitzer und Abholort. Die Spalte verfuegbar wird berechnet
-- statt gespeichert: freigegeben, Besitzer nicht gesperrt und keine laufende Ausleihe.
CREATE VIEW v_exemplar_uebersicht AS
SELECT e.exemplar_id,
       b.isbn,
       b.titel,
       e.zustand,
       e.max_ausleihdauer_tage,
       e.postversand,
       a.abholort_id,
       a.bezeichnung            AS abholort,
       a.plz,
       a.ort,
       a.standort,
       u.benutzer_id            AS besitzer_id,
       u.vorname || ' ' || u.nachname AS besitzer,
       e.freigegeben
           AND NOT u.gesperrt
           AND NOT EXISTS (SELECT 1
                             FROM ausleihe l
                            WHERE l.exemplar_id = e.exemplar_id
                              AND l.status IN ('bestaetigt', 'ausgeliehen', 'nicht_zurueckgegeben'))
                                AS verfuegbar
  FROM exemplar e
  JOIN buch b       ON b.isbn = e.isbn
  JOIN abholort a   ON a.abholort_id = e.abholort_id
  JOIN benutzende u ON u.benutzer_id = a.benutzer_id;


-- Umkreissuche über die Koordinaten der Abholorte. ST_DWithin nutzt den räumlichen
-- Index, ST_Distance liefert die Entfernung in Metern.
CREATE FUNCTION buecher_im_umkreis(p_laenge double precision,
                                   p_breite double precision,
                                   p_radius_m integer)
RETURNS TABLE (exemplar_id  integer,
               titel        varchar,
               zustand      zustand_t,
               abholort     varchar,
               ort          varchar,
               entfernung_m integer)
LANGUAGE sql STABLE AS $$
    SELECT v.exemplar_id,
           v.titel,
           v.zustand,
           v.abholort,
           v.ort,
           round(ST_Distance(v.standort,
                             ST_SetSRID(ST_MakePoint(p_laenge, p_breite), 4326)::geography))::integer
      FROM v_exemplar_uebersicht v
     WHERE v.verfuegbar
       AND ST_DWithin(v.standort,
                      ST_SetSRID(ST_MakePoint(p_laenge, p_breite), 4326)::geography,
                      p_radius_m)
     -- Sortierung nach der sechsten Spalte (Entfernung), bei gleicher Entfernung
     -- nach der ersten Spalte (exemplar_id).
     ORDER BY 6, 1;
$$;

-- Überfällige Ausleihen: Buch ist ausgeliehen und das Fälligkeitsdatum überschritten.
CREATE VIEW v_ausleihe_ueberfaellig AS
SELECT l.ausleihe_id,
       b.titel,
       u.vorname || ' ' || u.nachname AS ausleihende_person,
       l.ausleihdatum,
       l.faelligkeitsdatum,
       CURRENT_DATE - l.faelligkeitsdatum AS tage_ueberfaellig
  FROM ausleihe l
  JOIN exemplar e   ON e.exemplar_id = l.exemplar_id
  JOIN buch b       ON b.isbn = e.isbn
  JOIN benutzende u ON u.benutzer_id = l.ausleihende_id
 WHERE l.status = 'ausgeliehen'
   AND l.faelligkeitsdatum < CURRENT_DATE;

-- Die Bewertung hängt an der Ausleihe, deshalb führt der Weg zum Buch über
-- ausleihe und exemplar. Von Administratoren ausgeblendete Bewertungen
-- sollen den Durchschnitt nicht beeinflussen.
CREATE VIEW v_buch_bewertung AS
SELECT b.isbn,
       b.titel,
       count(w.buchbewertung_id)      AS anzahl_bewertungen,
       round(avg(w.punkte), 2)        AS durchschnitt
  FROM buch b
  JOIN exemplar e      ON e.isbn = b.isbn
  JOIN ausleihe l      ON l.exemplar_id = e.exemplar_id
  JOIN buchbewertung w ON w.ausleihe_id = l.ausleihe_id
 WHERE NOT w.ausgeblendet
 GROUP BY b.isbn, b.titel;

-- Durchschnittliche Bewertung je Person. Die Richtung bestimmt, wer bewertet wurde:
-- an_ausleihende bewertet die ausleihende Person, an_verleihende den Besitzer.
CREATE VIEW v_benutzer_bewertung AS
SELECT u.benutzer_id,
       u.vorname || ' ' || u.nachname AS name,
       count(*)                       AS anzahl_bewertungen,
       round(avg(n.punkte), 2)        AS durchschnitt
  FROM nutzerbewertung n
  JOIN ausleihe l   ON l.ausleihe_id = n.ausleihe_id
  JOIN exemplar e   ON e.exemplar_id = l.exemplar_id
  JOIN abholort a   ON a.abholort_id = e.abholort_id
  JOIN benutzende u ON u.benutzer_id = CASE n.richtung
                                           WHEN 'an_ausleihende' THEN l.ausleihende_id
                                           ELSE a.benutzer_id
                                       END
 WHERE NOT n.ausgeblendet
 GROUP BY u.benutzer_id, u.vorname, u.nachname;

-- Zuverlässigkeit je ausleihender Person: Anteil der fristgerecht
-- zurückgegebenen Bücher an allen abgeschlossenen Ausleihen.
CREATE VIEW v_zuverlaessigkeit AS
SELECT u.benutzer_id,
       u.vorname || ' ' || u.nachname AS name,
       count(*)                       AS abgeschlossene_ausleihen,
       count(*) FILTER (WHERE l.status = 'zurueckgegeben'
                          AND l.rueckgabedatum <= l.faelligkeitsdatum) AS fristgerecht,
       round(100.0 * count(*) FILTER (WHERE l.status = 'zurueckgegeben'
                                        AND l.rueckgabedatum <= l.faelligkeitsdatum)
             / count(*))              AS quote_prozent
  FROM ausleihe l
  JOIN benutzende u ON u.benutzer_id = l.ausleihende_id
 WHERE l.status IN ('zurueckgegeben', 'nicht_zurueckgegeben')
 GROUP BY u.benutzer_id, u.vorname, u.nachname;
