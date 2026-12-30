# Buchtausch-App: Datenbank

Relationale Datenbank für eine Buchtausch-App in PostgreSQL 16 mit PostGIS.

## Inhalt

| Datei | Zweck |
|---|---|
| `docker-compose.yml` | Startet PostgreSQL mit PostGIS und baut die Datenbank auf |
| `sql/01_schema.sql` | Wertebereiche, 15 Tabellen, Indizes |
| `sql/02_trigger.sql` | Trigger für Geschäftsregeln über mehrere Tabellen |
| `sql/03_sichten.sql` | Sichten und Funktion für die Umkreissuche |
| `sql/04_daten.sql` | Beispieldaten |
| `tests/tests.sql` | Ein Testfall für jede Tabelle |
| `tests/negativtests.sql` | Versuche, die eine Geschäftsregel verbietet |
| `tests/performance.sql` | Messung der Umkreissuche und der Volltextsuche mit EXPLAIN ANALYZE |
| `berichte/` | Berichte der drei Phasen als PDF |

## Voraussetzung

Docker Desktop ist installiert und gestartet.

## Datenbank starten

Im Ordner mit der Datei `docker-compose.yml`:

```
docker compose up -d
```

Beim ersten Start werden die Skripte in `sql/` in der Reihenfolge ihrer Dateinamen ausgeführt. Das dauert einige Sekunden. Der Fortschritt ist sichtbar mit:

```
docker compose logs -f db
```

## Verbinden

| Einstellung | Wert |
|---|---|
| Host | localhost |
| Port | 5432 |
| Datenbank | buchtausch |
| Benutzer | buchtausch |
| Passwort | buchtausch |

Mit einem Programm wie pgAdmin oder DBeaver, oder direkt im Container:

```
docker compose exec db psql -U buchtausch -d buchtausch
```

## Testfälle ausführen

```
docker compose exec db psql -U buchtausch -d buchtausch -P pager=off -f /tests/tests.sql
```

Die Datei enthält je Tabelle einen Testfall, wie in der Präsentation gezeigt. Die Tests zu `genre` und `nutzerbewertung` lösen absichtlich einen Fehler aus.

## Negativtests ausführen

```
docker compose exec db psql -U buchtausch -d buchtausch -P pager=off -f /tests/negativtests.sql
```

Jeder Test versucht einen Eintrag, den eine Geschäftsregel verbietet, und endet deshalb mit einer Fehlermeldung. Die Tests N06 und N08 zeigen stattdessen das von der Datenbank berechnete Fälligkeitsdatum. Die Beispieldaten bleiben unverändert.

## Performance messen

```
docker compose exec db psql -U buchtausch -d buchtausch -P pager=off -f /tests/performance.sql
```

Das Skript erzeugt vorübergehend 50.000 Abholorte und 50.000 Bücher, misst die Umkreissuche und die Volltextsuche mit und ohne Index und nimmt die Testdaten wieder zurück. Der Durchlauf dauert einige Sekunden.

## Datenbank zurücksetzen

```
docker compose down -v
docker compose up -d
```

Der erste Befehl löscht die Datenbank mit allen Daten, der zweite baut sie neu auf.

## Hinweis zu den Daten

Alle Personen, Adressen, Bücher und Verlage in den Beispieldaten sind frei erfunden.
