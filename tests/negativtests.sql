-- =====================================================================
-- Buchtausch-App: Negativtests
-- =====================================================================

-- Jeder Negativtest versucht einen Eintrag, den eine Geschäftsregel verbietet,
-- und endet deshalb mit einer Fehlermeldung.
-- N06 und N08 zeigen statt einer Fehlermeldung das Fälligkeitsdatum.
-- BEGIN und ROLLBACK sorgen dafür, dass die Beispieldaten unverändert bleiben.

-- N01 Eigenes Exemplar ausleihen: Exemplar 2 gehört Person 2.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id)
VALUES (2, 2, 2, 15);
ROLLBACK;

-- N02 Ausleihe durch ein gesperrtes Konto: Person 10 ist gesperrt.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id)
VALUES (10, 5, 5, 16);
ROLLBACK;

-- N03 Gesperrtes Konto stellt ein Exemplar ein: Abholort 12 gehört Person 10.
BEGIN;
INSERT INTO exemplar (isbn, abholort_id, zustand, max_ausleihdauer_tage)
VALUES ('9783990000373', 12, 'gut', 21);
ROLLBACK;

-- N04 Nicht freigegebenes Exemplar ausleihen: Exemplar 14 ist nicht freigegeben.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id)
VALUES (1, 14, 9, NULL);
ROLLBACK;

-- N05 Postversand ohne Angebot: Exemplar 5 bietet keinen Postversand an.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id)
VALUES (1, 5, 5, NULL);
ROLLBACK;

-- N06 Falsches Fälligkeitsdatum mitgeben: Exemplar 4 hat 28 Tage Ausleihdauer.
-- Erwartet: Die Datenbank setzt 2026-12-29 statt 2027-12-31.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id,
                      status, anfragedatum, ausleihdatum, faelligkeitsdatum)
VALUES (1, 4, 4, NULL, 'ausgeliehen', '2026-11-28', '2026-12-01', '2027-12-31')
RETURNING ausleihdatum, faelligkeitsdatum;
ROLLBACK;

-- N07 Fälligkeitsdatum einer laufenden Ausleihe ändern: Ausleihe 16 läuft.
BEGIN;
UPDATE ausleihe
   SET faelligkeitsdatum = '2027-01-31'
 WHERE ausleihe_id = 16;
ROLLBACK;

-- N08 Ausleihdauer von Exemplar 2 von 21 auf 7 Tage senken.
-- Erwartet: Die laufende Ausleihe 16 bleibt am 2026-12-19 fällig.
BEGIN;
UPDATE exemplar
   SET max_ausleihdauer_tage = 7
 WHERE exemplar_id = 2;
SELECT ausleihe_id, ausleihdatum, faelligkeitsdatum
  FROM ausleihe
 WHERE ausleihe_id = 16;
ROLLBACK;

-- N09 Buch vor der Rückgabe bewerten: Ausleihe 12 läuft noch.
BEGIN;
INSERT INTO buchbewertung (ausleihe_id, punkte)
VALUES (12, 5);
ROLLBACK;

-- N10 Nutzerbewertung vor Abschluss der Ausleihe: Ausleihe 12 läuft noch.
BEGIN;
INSERT INTO nutzerbewertung (ausleihe_id, richtung, punkte)
VALUES (12, 'an_verleihende', 5);
ROLLBACK;

-- N11 Doppelausleihe: Exemplar 2 ist bereits ausgeliehen (Ausleihe 16).
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id, status)
VALUES (4, 2, 2, 15, 'bestaetigt');
ROLLBACK;

-- N12 Zeitslot doppelt buchen: Zeitslot 13 ist durch die Anfrage 14 belegt.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id)
VALUES (7, 4, 4, 13);
ROLLBACK;

-- N13 Zeitslot an fremdem Abholort: Exemplar 5 liegt am Abholort 5,
-- Zeitslot 15 gehört zum Abholort 2.
BEGIN;
INSERT INTO ausleihe (ausleihende_id, exemplar_id, abholort_id, zeitslot_id)
VALUES (1, 5, 5, 15);
ROLLBACK;
