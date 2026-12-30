-- =====================================================================
-- Buchtausch-App: Trigger
-- =====================================================================

-- Prüft neue und geänderte Ausleihen und legt das Fälligkeitsdatum fest.
CREATE FUNCTION ausleihe_pruefen() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_besitzer_id integer;
    v_postversand boolean;
    v_freigegeben boolean;
    v_max_tage    smallint;
    v_gesperrt    boolean;
BEGIN
    SELECT a.benutzer_id, e.postversand, e.freigegeben, e.max_ausleihdauer_tage
      INTO v_besitzer_id, v_postversand, v_freigegeben, v_max_tage
      FROM exemplar e
      JOIN abholort a ON a.abholort_id = e.abholort_id
     WHERE e.exemplar_id = NEW.exemplar_id;

    IF NEW.ausleihende_id = v_besitzer_id THEN
        RAISE EXCEPTION 'Ein eigenes Exemplar kann nicht ausgeliehen werden.';
    END IF;

    -- Ohne Zeitslot erfolgt die Übergabe per Post.
    IF NEW.zeitslot_id IS NULL AND NOT v_postversand THEN
        RAISE EXCEPTION 'Für dieses Exemplar wird kein Postversand angeboten.';
    END IF;

    -- Sperre und Freigabe gelten nur für neue Ausleihen. Eine laufende Ausleihe
    -- muss sich weiter ändern lassen, auch wenn das Konto inzwischen gesperrt ist.
    IF TG_OP = 'INSERT' THEN
        SELECT gesperrt INTO v_gesperrt
          FROM benutzende
         WHERE benutzer_id = NEW.ausleihende_id;

        IF v_gesperrt THEN
            RAISE EXCEPTION 'Gesperrte Konten können keine Ausleihe anfragen.';
        END IF;

        IF NOT v_freigegeben THEN
            RAISE EXCEPTION 'Das Exemplar ist nicht zum Verleih freigegeben.';
        END IF;
    END IF;

    -- Bei der Übergabe, also sobald das Ausleihdatum gesetzt wird, berechnet die
    -- Datenbank das Fälligkeitsdatum. Ein mitgegebener Wert wird überschrieben.
    IF TG_OP = 'INSERT' OR NEW.ausleihdatum IS DISTINCT FROM OLD.ausleihdatum THEN
        NEW.faelligkeitsdatum := NEW.ausleihdatum + v_max_tage;
    ELSIF NEW.faelligkeitsdatum IS DISTINCT FROM OLD.faelligkeitsdatum THEN
        RAISE EXCEPTION 'Das Fälligkeitsdatum kann nachträglich nicht geändert werden.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_ausleihe_pruefen
    BEFORE INSERT OR UPDATE ON ausleihe
    FOR EACH ROW EXECUTE FUNCTION ausleihe_pruefen();


-- Gesperrte Konten können keine Bücher einstellen. Der Besitzer ergibt sich
-- über den Abholort.
CREATE FUNCTION exemplar_pruefen() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_gesperrt boolean;
BEGIN
    SELECT b.gesperrt INTO v_gesperrt
      FROM abholort a
      JOIN benutzende b ON b.benutzer_id = a.benutzer_id
     WHERE a.abholort_id = NEW.abholort_id;

    IF v_gesperrt THEN
        RAISE EXCEPTION 'Gesperrte Konten können keine Exemplare einstellen.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_exemplar_pruefen
    BEFORE INSERT ON exemplar
    FOR EACH ROW EXECUTE FUNCTION exemplar_pruefen();


-- Ein Buch kann erst bewertet werden, wenn es zurückgegeben wurde.
CREATE FUNCTION buchbewertung_pruefen() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_status ausleihstatus_t;
BEGIN
    SELECT status INTO v_status FROM ausleihe WHERE ausleihe_id = NEW.ausleihe_id;

    IF v_status <> 'zurueckgegeben' THEN
        RAISE EXCEPTION 'Ein Buch kann erst nach der Rückgabe bewertet werden.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_buchbewertung_pruefen
    BEFORE INSERT ON buchbewertung
    FOR EACH ROW EXECUTE FUNCTION buchbewertung_pruefen();


-- Nutzerbewertungen sind erst nach Abschluss der Ausleihe möglich. Abgeschlossen
-- ist sie auch, wenn das Buch nicht zurückgegeben wurde.
CREATE FUNCTION nutzerbewertung_pruefen() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_status ausleihstatus_t;
BEGIN
    SELECT status INTO v_status FROM ausleihe WHERE ausleihe_id = NEW.ausleihe_id;

    IF v_status NOT IN ('zurueckgegeben', 'nicht_zurueckgegeben') THEN
        RAISE EXCEPTION 'Eine Nutzerbewertung ist erst nach Abschluss der Ausleihe möglich.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_nutzerbewertung_pruefen
    BEFORE INSERT ON nutzerbewertung
    FOR EACH ROW EXECUTE FUNCTION nutzerbewertung_pruefen();
