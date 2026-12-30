-- =====================================================================
-- Buchtausch-App: Performance-Messung
-- =====================================================================

BEGIN;

-- Die JIT-Übersetzung wird deaktiviert, weil sie die Messung ohne Index verfälscht.
SET LOCAL jit = off;

-- Vorlauf: Beim ersten Aufruf lädt PostgreSQL PostGIS und das deutsche
-- Wörterbuch. Dies soll nicht in die Messung einfließen.
SELECT count(*)
  FROM abholort
 WHERE ST_DWithin(standort, ST_SetSRID(ST_MakePoint(13.4105, 52.5385), 4326)::geography, 2000);
SELECT count(*)
  FROM buch
 WHERE to_tsvector('german', titel) @@ plainto_tsquery('german', 'Hafen');

-- Messung 1: Beispieldaten
EXPLAIN ANALYZE
SELECT count(*)
  FROM abholort
 WHERE ST_DWithin(standort, ST_SetSRID(ST_MakePoint(13.4105, 52.5385), 4326)::geography, 2000);

EXPLAIN ANALYZE
SELECT count(*)
  FROM buch
 WHERE to_tsvector('german', titel) @@ plainto_tsquery('german', 'Hafen');

-- Testdaten: Abholorte als gleichmäßiges Raster über Berlin und Umgebung.
INSERT INTO abholort (benutzer_id, bezeichnung, strasse, hausnummer, plz, ort, standort)
SELECT 1, 'Test ' || n, 'Teststraße', '1', '10115', 'Berlin',
       ST_SetSRID(ST_MakePoint(13.0 + (n % 1000) * 0.0008,
                               52.3 + (n / 1000) * 0.008), 4326)::geography
  FROM generate_series(0, 49999) AS n;

-- Testdaten: Bücher. Jeder fünfzigste Titel enthält das Wort 'Hafen'.
INSERT INTO buch (isbn, titel, erscheinungsjahr, verlag_id, sprachcode)
SELECT '9790000' || lpad(n::text, 6, '0'),
       'Testbuch ' || n || ' ' ||
       (ARRAY['Hafen','Garten','Reise','Winter','Sommer','Fluss','Berg','Stadt','Insel','Wald',
              'Nacht','Morgen','Sturm','Feuer','Wasser','Himmel','Erde','Stein','Licht','Schatten',
              'Brücke','Turm','Mauer','Fenster','Garn','Kerze','Brief','Karte','Schiff','Zug',
              'Markt','Mühle','Quelle','Wiese','Feld','Hof','Dorf','Küste','Strand','Düne',
              'Wolke','Regen','Schnee','Nebel','Wind','Frost','Tau','Mond','Stern','Sonne'])[1 + n % 50],
       2000, 1, 'de'
  FROM generate_series(0, 49999) AS n;

-- Ohne aktuelle Statistiken kennt PostgreSQL die neue Datenmenge nicht.
ANALYZE abholort;
ANALYZE buch;

-- Messung 2: große Datenmenge mit Index
EXPLAIN ANALYZE
SELECT count(*)
  FROM abholort
 WHERE ST_DWithin(standort, ST_SetSRID(ST_MakePoint(13.4105, 52.5385), 4326)::geography, 2000);

EXPLAIN ANALYZE
SELECT count(*)
  FROM buch
 WHERE to_tsvector('german', titel) @@ plainto_tsquery('german', 'Hafen');

-- Messung 3: große Datenmenge ohne Index. Die beiden Einstellungen verbieten
-- PostgreSQL, Indizes zu benutzen.
SET LOCAL enable_indexscan = off;
SET LOCAL enable_bitmapscan = off;

EXPLAIN ANALYZE
SELECT count(*)
  FROM abholort
 WHERE ST_DWithin(standort, ST_SetSRID(ST_MakePoint(13.4105, 52.5385), 4326)::geography, 2000);

EXPLAIN ANALYZE
SELECT count(*)
  FROM buch
 WHERE to_tsvector('german', titel) @@ plainto_tsquery('german', 'Hafen');

ROLLBACK;

-- Die zurückgenommenen Testzeilen belegen noch Speicherplatz. VACUUM gibt ihn frei,
-- damit ein weiterer Durchlauf dieselben Bedingungen vorfindet.
VACUUM abholort;
VACUUM buch;
