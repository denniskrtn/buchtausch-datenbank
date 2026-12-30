-- =====================================================================
-- Buchtausch-App: Testfälle
-- =====================================================================

-- Tabelle 1 von 15: benutzende
-- Erwartet: 10 Personen, ein Administrator und ein gesperrtes Konto.
SELECT vorname, nachname,
       rolle, gesperrt
  FROM benutzende
 ORDER BY benutzer_id;

-- Tabelle 2 von 15: abholort
-- Erwartet: zwei Abholorte (Zuhause, Büro) mit Koordinaten.
SELECT bezeichnung, plz,
       ST_AsText(standort)
  FROM abholort
 WHERE benutzer_id = 2
 ORDER BY abholort_id;

-- Tabelle 3 von 15: zeitslot
-- Erwartet: zwei Termine am Abholort 1.
SELECT datum, beginn, ende
  FROM zeitslot
 WHERE abholort_id = 1
 ORDER BY datum;

-- Tabelle 4 von 15: buch
-- Erwartet: Die Volltextsuche findet 'Der stille Hafen'.
SELECT titel
  FROM buch
 WHERE to_tsvector('german', titel)
    @@ plainto_tsquery('german',
                       'Hafen');

-- Tabelle 5 von 15: verlag
-- Erwartet: Anzahl der Bücher je Verlag.
SELECT v.name, count(*) AS buecher
  FROM verlag v
  JOIN buch b USING (verlag_id)
 GROUP BY v.name
 ORDER BY buecher DESC, v.name;

-- Tabelle 6 von 15: sprache
-- Erwartet: 10 Sprachen.
SELECT s.bezeichnung,
       count(b.isbn) AS buecher
  FROM sprache s
  LEFT JOIN buch b USING (sprachcode)
 GROUP BY s.bezeichnung
 ORDER BY s.bezeichnung;

-- Tabelle 7 von 15: genre
-- Erwartet: Fehler, die Bezeichnung 'Krimi' ist bereits vorhanden.
INSERT INTO genre (bezeichnung)
VALUES ('Krimi');

-- Tabelle 8 von 15: buch_genre
-- Erwartet: Bücher mit ihren Genres und Hauptgenre.
SELECT b.titel, g.bezeichnung,
       bg.hauptgenre
  FROM buch_genre bg
  JOIN buch b  USING (isbn)
  JOIN genre g USING (genre_id)
 ORDER BY b.titel, g.bezeichnung;

-- Tabelle 9 von 15: person
-- Erwartet: Personen mit der Anzahl ihrer Mitwirkungen.
SELECT p.name, count(*) AS buecher
  FROM person p
  JOIN mitwirkung m USING (person_id)
 GROUP BY p.name
 ORDER BY buecher DESC, p.name;

-- Tabelle 10 von 15: funktion
-- Erwartet: 10 Funktionen
SELECT funktion_id, bezeichnung
  FROM funktion
 ORDER BY funktion_id;

-- Tabelle 11 von 15: mitwirkung
-- Erwartet: Join über die Dreifachbeziehung und eine Person mit zwei Funktionen.
SELECT b.titel, p.name,
       f.bezeichnung
  FROM mitwirkung m
  JOIN buch b     USING (isbn)
  JOIN person p   USING (person_id)
  JOIN funktion f USING (funktion_id)
 ORDER BY b.titel, p.name, f.bezeichnung;

-- Tabelle 12 von 15: exemplar
-- Erwartet: verfügbare Exemplare im Umkreis von 2 km, nach Entfernung sortiert
SELECT *
  FROM buecher_im_umkreis(
         13.4105, 52.5385, 2000);

-- Tabelle 13 von 15: ausleihe
-- Erwartet: Join über die Dreifachbeziehung: Nachname, Buch und Datum.
SELECT u.nachname, b.titel, z.datum
  FROM ausleihe l
  JOIN benutzende u
    ON u.benutzer_id = l.ausleihende_id
  JOIN exemplar e USING (exemplar_id)
  JOIN buch b     USING (isbn)
  JOIN zeitslot z USING (zeitslot_id)
 ORDER BY z.datum, u.nachname;

-- Tabelle 14 von 15: buchbewertung
-- Erwartet: Durchschnitt je Buch, die ausgeblendete Bewertung wird nicht berücksichtigt.
SELECT titel, anzahl_bewertungen,
       durchschnitt
  FROM v_buch_bewertung
 ORDER BY durchschnitt DESC, titel;

-- Tabelle 15 von 15: nutzerbewertung
-- Erwartet: Fehler, zu Ausleihe 1 gibt es diese Richtung bereits
INSERT INTO nutzerbewertung
  (ausleihe_id, richtung, punkte)
VALUES (1, 'an_ausleihende', 3);
