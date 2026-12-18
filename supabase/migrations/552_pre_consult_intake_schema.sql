-- 552: Pre-consult intake form - schema
--
-- A short client-facing form (about 30 questions) sent as a fillable PDF before
-- the first visit. The practitioner types the returned answers in the app (or
-- imports the filled PDF), then copies them to the full assessment (501/502)
-- with one button.
--
--   intake_sections.form  - 'full' (the practitioner script, Parts 1-7) or
--                           'pre_consult' (the client form). Both live in the
--                           same intake tables so one saved intake holds both
--                           sets of answers.
--   intake_prefill        - how a pre-consult answer fills the full assessment:
--     option map  (pre_option_id + full_option_id) - choosing the pre-consult
--                 option selects the full-assessment option
--     text copy   (both option ids NULL) - the pre-consult answer is written as
--                 a "Label: answer" line in a full-assessment text question
--
-- Loader helpers (used by 553, all upserting):
--   herbal.intake_question_id(key)
--   herbal.intake_prefill_option(pre_q, pre_o, full_q, full_o)
--   herbal.intake_prefill_text(pre_q, full_q, label, sort)
-- validate_intake() is extended with prefill checks.

SET search_path TO herbal, public;

-- ---------------------------------------------------------------------------
-- Which form a section belongs to
-- ---------------------------------------------------------------------------

ALTER TABLE herbal.intake_sections ADD COLUMN IF NOT EXISTS form TEXT NOT NULL DEFAULT 'full';

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'intake_sections_form_check') THEN
    ALTER TABLE herbal.intake_sections
      ADD CONSTRAINT intake_sections_form_check CHECK (form IN ('full', 'pre_consult'));
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Pre-consult answer -> full assessment answer
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS herbal.intake_prefill (
  id               SERIAL PRIMARY KEY,
  pre_question_id  INTEGER NOT NULL REFERENCES herbal.intake_questions(id) ON DELETE CASCADE,
  pre_option_id    INTEGER REFERENCES herbal.intake_options(id) ON DELETE CASCADE,
  full_question_id INTEGER NOT NULL REFERENCES herbal.intake_questions(id) ON DELETE CASCADE,
  full_option_id   INTEGER REFERENCES herbal.intake_options(id) ON DELETE CASCADE,
  label            TEXT,                  -- text copy: the line label ("Caffeine")
  sort_order       INTEGER NOT NULL DEFAULT 0,
  CHECK ((pre_option_id IS NULL) = (full_option_id IS NULL)),
  UNIQUE NULLS NOT DISTINCT (pre_question_id, pre_option_id, full_question_id, full_option_id)
);
CREATE INDEX IF NOT EXISTS intake_prefill_pre_q_idx ON herbal.intake_prefill (pre_question_id);

-- ---------------------------------------------------------------------------
-- Loader helpers
-- ---------------------------------------------------------------------------

-- Resolve a question id. Raises instead of returning NULL so a typo fails loudly.
CREATE OR REPLACE FUNCTION herbal.intake_question_id(p_key TEXT)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_id INTEGER;
BEGIN
  v_id := (SELECT id FROM herbal.intake_questions WHERE key = p_key);
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'intake_question_id: no question %', p_key;
  END IF;
  RETURN v_id;
END $$;

-- Choosing pre-consult option (p_pre_q, p_pre_o) selects full option (p_full_q, p_full_o).
CREATE OR REPLACE FUNCTION herbal.intake_prefill_option(
  p_pre_q  TEXT,
  p_pre_o  TEXT,
  p_full_q TEXT,
  p_full_o TEXT
) RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO herbal.intake_prefill (pre_question_id, pre_option_id, full_question_id, full_option_id)
  VALUES (herbal.intake_question_id(p_pre_q), herbal.intake_option_id(p_pre_q, p_pre_o),
          herbal.intake_question_id(p_full_q), herbal.intake_option_id(p_full_q, p_full_o))
  ON CONFLICT (pre_question_id, pre_option_id, full_question_id, full_option_id) DO NOTHING;
END $$;

-- The pre-consult answer to p_pre_q is copied as a "label: answer" line to text question p_full_q.
CREATE OR REPLACE FUNCTION herbal.intake_prefill_text(
  p_pre_q  TEXT,
  p_full_q TEXT,
  p_label  TEXT,
  p_sort   INTEGER DEFAULT 0
) RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO herbal.intake_prefill (pre_question_id, pre_option_id, full_question_id, full_option_id, label, sort_order)
  VALUES (herbal.intake_question_id(p_pre_q), NULL, herbal.intake_question_id(p_full_q), NULL, p_label, p_sort)
  ON CONFLICT (pre_question_id, pre_option_id, full_question_id, full_option_id)
  DO UPDATE SET label = EXCLUDED.label, sort_order = EXCLUDED.sort_order;
END $$;

-- ---------------------------------------------------------------------------
-- Validation (501 checks plus prefill checks)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION herbal.validate_intake()
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_bad TEXT;
BEGIN
  -- Supporting links whose branch no longer exists (a chart was reloaded with new keys)
  v_bad := (SELECT string_agg(DISTINCT flowchart_slug || ': ' || from_node_key || ' -> ' || to_node_key, '; ')
            FROM herbal.intake_edge_links
            WHERE link_kind = 'supporting' AND edge_id IS NULL);
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: supporting links to missing branches: %', v_bad;
  END IF;

  -- Screen questions pointing at a flowchart that does not exist
  v_bad := (SELECT string_agg(q.key, ', ')
            FROM herbal.intake_questions q
            WHERE q.is_system_screen
              AND NOT EXISTS (SELECT 1 FROM herbal.flowcharts f WHERE f.slug = q.flowchart_slug));
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: screen questions for unknown flowcharts: %', v_bad;
  END IF;

  -- Choice questions with no active options
  v_bad := (SELECT string_agg(q.key, ', ')
            FROM herbal.intake_questions q
            WHERE q.active AND q.answer_type IN ('yes_no', 'single', 'multi', 'scale')
              AND NOT EXISTS (SELECT 1 FROM herbal.intake_options o WHERE o.question_id = q.id AND o.active));
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: choice questions with no options: %', v_bad;
  END IF;

  -- Pre-consult questions must not carry flowchart links or herb flags (the full
  -- assessment does that once the answers are copied over)
  v_bad := (SELECT string_agg(q.key, ', ')
            FROM herbal.intake_questions q
            JOIN herbal.intake_sections s ON s.id = q.section_id
            WHERE s.form = 'pre_consult'
              AND (q.flowchart_slug IS NOT NULL OR q.is_system_screen
                   OR EXISTS (SELECT 1 FROM herbal.intake_options o
                              JOIN herbal.intake_option_herb_flags f ON f.option_id = o.id
                              WHERE o.question_id = q.id)
                   OR EXISTS (SELECT 1 FROM herbal.intake_options o
                              JOIN herbal.intake_option_edges e ON e.option_id = o.id
                              WHERE o.question_id = q.id)));
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: pre-consult questions with flowchart links or herb flags: %', v_bad;
  END IF;

  -- Prefill rows must run from a pre-consult question to a full-assessment question
  v_bad := (SELECT string_agg(pq.key || ' -> ' || fq.key, ', ')
            FROM herbal.intake_prefill p
            JOIN herbal.intake_questions pq ON pq.id = p.pre_question_id
            JOIN herbal.intake_sections ps ON ps.id = pq.section_id
            JOIN herbal.intake_questions fq ON fq.id = p.full_question_id
            JOIN herbal.intake_sections fs ON fs.id = fq.section_id
            WHERE ps.form <> 'pre_consult' OR fs.form <> 'full');
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: prefill rows in the wrong direction: %', v_bad;
  END IF;

  -- Option maps: each option must belong to its question; text copies must land on a text question
  v_bad := (SELECT string_agg(pq.key || ' -> ' || fq.key, ', ')
            FROM herbal.intake_prefill p
            JOIN herbal.intake_questions pq ON pq.id = p.pre_question_id
            JOIN herbal.intake_questions fq ON fq.id = p.full_question_id
            LEFT JOIN herbal.intake_options po ON po.id = p.pre_option_id
            LEFT JOIN herbal.intake_options fo ON fo.id = p.full_option_id
            WHERE (p.pre_option_id IS NOT NULL AND (po.question_id <> pq.id OR fo.question_id <> fq.id))
               OR (p.pre_option_id IS NULL AND fq.answer_type <> 'text'));
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: prefill rows that do not match their questions: %', v_bad;
  END IF;

  -- Pre-consult questions that fill nothing (not fatal)
  v_bad := (SELECT string_agg(q.key, ', ')
            FROM herbal.intake_questions q
            JOIN herbal.intake_sections s ON s.id = q.section_id
            WHERE s.form = 'pre_consult' AND q.active
              AND NOT EXISTS (SELECT 1 FROM herbal.intake_prefill p WHERE p.pre_question_id = q.id));
  IF v_bad IS NOT NULL THEN
    RAISE NOTICE 'validate_intake: pre-consult questions that fill nothing in the full assessment: %', v_bad;
  END IF;

  -- Flowcharts with follow-ups but no body systems line to open them (not fatal:
  -- a new chart needs a screen question added by hand)
  v_bad := (SELECT string_agg(DISTINCT f.slug, ', ')
            FROM herbal.flowcharts f
            WHERE NOT EXISTS (SELECT 1 FROM herbal.intake_questions q WHERE q.is_system_screen AND q.flowchart_slug = f.slug));
  IF v_bad IS NOT NULL THEN
    RAISE NOTICE 'validate_intake: flowcharts with no body systems line yet: %', v_bad;
  END IF;

  RAISE NOTICE 'validate_intake: OK';
END $$;

-- ---------------------------------------------------------------------------
-- Grants and RLS (same as the other intake reference tables)
-- ---------------------------------------------------------------------------

GRANT ALL ON TABLE herbal.intake_prefill TO postgres, anon, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.intake_prefill_id_seq TO postgres, anon, authenticated, service_role;
ALTER TABLE herbal.intake_prefill ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = 'intake_prefill' AND policyname = 'anon_read') THEN
    CREATE POLICY "anon_read" ON herbal.intake_prefill FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = 'intake_prefill' AND policyname = 'service_write') THEN
    CREATE POLICY "service_write" ON herbal.intake_prefill FOR ALL TO service_role USING (true) WITH CHECK (true);
  END IF;
END $$;

GRANT EXECUTE ON FUNCTION herbal.intake_question_id(TEXT) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.intake_prefill_option(TEXT, TEXT, TEXT, TEXT) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.intake_prefill_text(TEXT, TEXT, TEXT, INTEGER) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.validate_intake() TO postgres, service_role;

DO $$ BEGIN RAISE NOTICE '552: pre-consult intake schema ready'; END $$;
