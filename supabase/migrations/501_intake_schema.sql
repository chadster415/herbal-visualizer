-- 501: Comprehensive intake assessment - schema
--
-- A practitioner script used during the visit. Built from the herb selection
-- flowcharts (484-497): safety and constitution are asked once, a body systems
-- review opens only the follow-ups that apply, and answers point at flowchart
-- branches.
--
--   intake_sections             - the seven parts of the intake
--   intake_questions            - what the practitioner asks (+ what to look/listen for)
--   intake_options              - answer options
--   intake_question_conditions  - show a question only when one of these options is chosen
--   intake_option_edges         - supporting links: an answer adds weight to a flowchart branch
--   intake_option_herb_flags    - an answer flags herbs to avoid or use with caution
--   user_intakes                - one completed intake per client visit (owner-only)
--   user_intake_answers         - the answers given in that intake (owner-only)
--
-- Links to flowcharts use STABLE KEYS (flowchart slug + node keys), never ids:
-- the flowchart content migrations delete and re-insert their rows, so edge
-- and node ids change every time a chart is reloaded.
--
-- Part 5 (system follow-ups) is GENERATED from the flowcharts by
-- herbal.sync_intake_followups(): every question node becomes an intake
-- question and every answer edge an option. Re-run it after adding or
-- reloading a flowchart:  SELECT herbal.sync_intake_followups();
-- Removed branches are marked inactive, never deleted, so saved answers survive.
--
-- Loader helpers (used by content migrations, all upserting):
--   herbal.intake_add_question(...)  herbal.intake_add_option(...)
--   herbal.intake_option_id(...)     herbal.intake_link_edge(...)
--   herbal.intake_flag_herb(...)     herbal.validate_intake()

SET search_path TO herbal, public;

-- ---------------------------------------------------------------------------
-- Reference tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS herbal.intake_sections (
  id            SERIAL PRIMARY KEY,
  key           TEXT NOT NULL UNIQUE,     -- 'safety', 'medications', 'constitution', 'systems', 'followups', 'tongue_pulse', 'lifestyle'
  title         TEXT NOT NULL,
  intro         TEXT,                     -- shown above the section (mini-markdown)
  always_asked  BOOLEAN NOT NULL DEFAULT true,
  sort_order    INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS herbal.intake_questions (
  id               SERIAL PRIMARY KEY,
  section_id       INTEGER NOT NULL REFERENCES herbal.intake_sections(id) ON DELETE CASCADE,
  key              TEXT NOT NULL UNIQUE,  -- generated follow-ups: 'fc:<slug>:<node_key>'
  prompt           TEXT NOT NULL,         -- what the practitioner asks
  guidance         TEXT,                  -- what to look or listen for (mini-markdown)
  answer_type      TEXT NOT NULL CHECK (answer_type IN ('yes_no', 'single', 'multi', 'scale', 'text', 'number')),
  -- Body systems review: the flowchart a yes opens (is_system_screen = true).
  -- Follow-ups: the flowchart the question belongs to; shown when that
  -- system's screen question is answered yes.
  flowchart_slug   TEXT,
  is_system_screen BOOLEAN NOT NULL DEFAULT false,
  node_key         TEXT,                  -- generated follow-ups: the flowchart question node
  generated        BOOLEAN NOT NULL DEFAULT false,
  active           BOOLEAN NOT NULL DEFAULT true,
  sort_order       INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS herbal.intake_options (
  id               SERIAL PRIMARY KEY,
  question_id      INTEGER NOT NULL REFERENCES herbal.intake_questions(id) ON DELETE CASCADE,
  key              TEXT NOT NULL,         -- generated options: the target node_key
  label            TEXT NOT NULL,
  guidance         TEXT,                  -- signs that point to this answer (generated options read the edge's signs/tongue/pulse instead)
  -- 'refer' = stop and refer out first; 'caution' = a safety branch, read its cautions
  flag             TEXT CHECK (flag IN ('refer', 'caution')),
  flag_note        TEXT,
  -- Generated options: this option IS the edge (question.node_key -> edge_to_node_key)
  edge_to_node_key TEXT,
  active           BOOLEAN NOT NULL DEFAULT true,
  sort_order       INTEGER NOT NULL DEFAULT 0,
  UNIQUE (question_id, key)
);

CREATE TABLE IF NOT EXISTS herbal.intake_question_conditions (
  question_id  INTEGER NOT NULL REFERENCES herbal.intake_questions(id) ON DELETE CASCADE,
  option_id    INTEGER NOT NULL REFERENCES herbal.intake_options(id) ON DELETE CASCADE,
  PRIMARY KEY (question_id, option_id)
);

CREATE TABLE IF NOT EXISTS herbal.intake_option_edges (
  id              SERIAL PRIMARY KEY,
  option_id       INTEGER NOT NULL REFERENCES herbal.intake_options(id) ON DELETE CASCADE,
  flowchart_slug  TEXT NOT NULL,
  from_node_key   TEXT NOT NULL,
  to_node_key     TEXT NOT NULL,
  weight          SMALLINT NOT NULL DEFAULT 1 CHECK (weight BETWEEN 1 AND 3),
  UNIQUE (option_id, flowchart_slug, from_node_key, to_node_key)
);

CREATE TABLE IF NOT EXISTS herbal.intake_option_herb_flags (
  id         SERIAL PRIMARY KEY,
  option_id  INTEGER NOT NULL REFERENCES herbal.intake_options(id) ON DELETE CASCADE,
  herb_id    INTEGER NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  severity   TEXT NOT NULL CHECK (severity IN ('avoid', 'caution')),
  note       TEXT,
  UNIQUE (option_id, herb_id)
);

CREATE INDEX IF NOT EXISTS intake_questions_section_idx ON herbal.intake_questions (section_id);
CREATE INDEX IF NOT EXISTS intake_questions_flowchart_idx ON herbal.intake_questions (flowchart_slug);
CREATE INDEX IF NOT EXISTS intake_options_question_idx ON herbal.intake_options (question_id);
CREATE INDEX IF NOT EXISTS intake_option_edges_option_idx ON herbal.intake_option_edges (option_id);
CREATE INDEX IF NOT EXISTS intake_option_herb_flags_herb_idx ON herbal.intake_option_herb_flags (herb_id);

-- ---------------------------------------------------------------------------
-- Per-user tables (excluded from backups by the user_ prefix)
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS herbal.user_intakes (
  id            SERIAL PRIMARY KEY,
  user_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  client_label  TEXT NOT NULL CHECK (btrim(client_label) <> ''),  -- name or initials, as the practitioner prefers
  visit_date    DATE NOT NULL DEFAULT current_date,
  notes         TEXT NOT NULL DEFAULT '',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_user_intakes_user ON herbal.user_intakes (user_id);

CREATE TABLE IF NOT EXISTS herbal.user_intake_answers (
  id            SERIAL PRIMARY KEY,
  user_id       UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  intake_id     INTEGER NOT NULL REFERENCES herbal.user_intakes(id) ON DELETE CASCADE,
  question_id   INTEGER NOT NULL REFERENCES herbal.intake_questions(id) ON DELETE CASCADE,
  option_id     INTEGER REFERENCES herbal.intake_options(id) ON DELETE CASCADE,  -- NULL for text/number answers
  text_value    TEXT,
  number_value  NUMERIC,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  -- one row per chosen option (multi = several rows); one row for a text/number answer
  UNIQUE NULLS NOT DISTINCT (intake_id, question_id, option_id)
);
CREATE INDEX IF NOT EXISTS idx_user_intake_answers_user ON herbal.user_intake_answers (user_id);
CREATE INDEX IF NOT EXISTS idx_user_intake_answers_intake ON herbal.user_intake_answers (intake_id);

-- ---------------------------------------------------------------------------
-- Every answer-to-branch link, resolved to the current flowchart rows.
-- 'direct' = a generated follow-up option (weight 3); 'supporting' = a link
-- from constitution, tongue/pulse or other answers (weight 1-2).
-- ---------------------------------------------------------------------------

CREATE OR REPLACE VIEW herbal.intake_edge_links
WITH (security_invoker = true) AS
WITH links AS (
  SELECT o.id AS option_id, q.flowchart_slug, q.node_key AS from_node_key,
         o.edge_to_node_key AS to_node_key, 3::SMALLINT AS weight, 'direct'::TEXT AS link_kind
  FROM herbal.intake_options o
  JOIN herbal.intake_questions q ON q.id = o.question_id
  WHERE o.edge_to_node_key IS NOT NULL AND o.active AND q.active
  UNION ALL
  SELECT l.option_id, l.flowchart_slug, l.from_node_key, l.to_node_key, l.weight, 'supporting'
  FROM herbal.intake_option_edges l
)
SELECT l.*, f.id AS flowchart_id, fn.id AS from_node_id, tn.id AS to_node_id, e.id AS edge_id
FROM links l
LEFT JOIN herbal.flowcharts f ON f.slug = l.flowchart_slug
LEFT JOIN herbal.flowchart_nodes fn ON fn.flowchart_id = f.id AND fn.node_key = l.from_node_key
LEFT JOIN herbal.flowchart_nodes tn ON tn.flowchart_id = f.id AND tn.node_key = l.to_node_key
LEFT JOIN herbal.flowchart_edges e ON e.from_node_id = fn.id AND e.to_node_id = tn.id;

-- ---------------------------------------------------------------------------
-- Loader helpers
-- ---------------------------------------------------------------------------

-- Upsert a question. A yes_no question also gets its 'yes' and 'no' options.
CREATE OR REPLACE FUNCTION herbal.intake_add_question(
  p_section        TEXT,
  p_key            TEXT,
  p_prompt         TEXT,
  p_answer_type    TEXT,
  p_guidance       TEXT    DEFAULT NULL,
  p_sort           INTEGER DEFAULT 0,
  p_flowchart_slug TEXT    DEFAULT NULL,
  p_is_screen      BOOLEAN DEFAULT false
) RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_section INTEGER;
  v_id      INTEGER;
BEGIN
  SELECT id INTO v_section FROM herbal.intake_sections WHERE key = p_section;
  IF v_section IS NULL THEN
    RAISE EXCEPTION 'intake_add_question: no section %', p_section;
  END IF;

  INSERT INTO herbal.intake_questions
    (section_id, key, prompt, guidance, answer_type, flowchart_slug, is_system_screen, generated, active, sort_order)
  VALUES
    (v_section, p_key, p_prompt, p_guidance, p_answer_type, p_flowchart_slug, p_is_screen, false, true, p_sort)
  ON CONFLICT (key) DO UPDATE SET
    section_id = EXCLUDED.section_id, prompt = EXCLUDED.prompt, guidance = EXCLUDED.guidance,
    answer_type = EXCLUDED.answer_type, flowchart_slug = EXCLUDED.flowchart_slug,
    is_system_screen = EXCLUDED.is_system_screen, active = true, sort_order = EXCLUDED.sort_order
  RETURNING id INTO v_id;

  IF p_answer_type = 'yes_no' THEN
    INSERT INTO herbal.intake_options (question_id, key, label, sort_order)
    VALUES (v_id, 'yes', 'Yes', 0), (v_id, 'no', 'No', 1)
    ON CONFLICT (question_id, key) DO NOTHING;
  END IF;

  RETURN v_id;
END $$;

-- Upsert an option under a question (by question key).
CREATE OR REPLACE FUNCTION herbal.intake_add_option(
  p_question_key TEXT,
  p_key          TEXT,
  p_label        TEXT,
  p_sort         INTEGER DEFAULT 0,
  p_flag         TEXT    DEFAULT NULL,
  p_flag_note    TEXT    DEFAULT NULL,
  p_guidance     TEXT    DEFAULT NULL
) RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_q  INTEGER;
  v_id INTEGER;
BEGIN
  SELECT id INTO v_q FROM herbal.intake_questions WHERE key = p_question_key;
  IF v_q IS NULL THEN
    RAISE EXCEPTION 'intake_add_option: no question %', p_question_key;
  END IF;

  INSERT INTO herbal.intake_options (question_id, key, label, guidance, flag, flag_note, active, sort_order)
  VALUES (v_q, p_key, p_label, p_guidance, p_flag, p_flag_note, true, p_sort)
  ON CONFLICT (question_id, key) DO UPDATE SET
    label = EXCLUDED.label, guidance = EXCLUDED.guidance, flag = EXCLUDED.flag,
    flag_note = EXCLUDED.flag_note, active = true, sort_order = EXCLUDED.sort_order
  RETURNING id INTO v_id;
  RETURN v_id;
END $$;

-- Resolve an option id. Raises instead of returning NULL so a typo fails loudly.
CREATE OR REPLACE FUNCTION herbal.intake_option_id(p_question_key TEXT, p_option_key TEXT)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_id INTEGER;
BEGIN
  SELECT o.id INTO v_id
  FROM herbal.intake_options o
  JOIN herbal.intake_questions q ON q.id = o.question_id
  WHERE q.key = p_question_key AND o.key = p_option_key;
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'intake_option_id: no option %/%', p_question_key, p_option_key;
  END IF;
  RETURN v_id;
END $$;

-- Link an answer to a flowchart branch. Raises if the branch does not exist.
CREATE OR REPLACE FUNCTION herbal.intake_link_edge(
  p_question_key TEXT,
  p_option_key   TEXT,
  p_slug         TEXT,
  p_from_key     TEXT,
  p_to_key       TEXT,
  p_weight       INTEGER DEFAULT 1
) RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM herbal.flowchart_edges e
    JOIN herbal.flowcharts f ON f.id = e.flowchart_id
    JOIN herbal.flowchart_nodes fn ON fn.id = e.from_node_id
    JOIN herbal.flowchart_nodes tn ON tn.id = e.to_node_id
    WHERE f.slug = p_slug AND fn.node_key = p_from_key AND tn.node_key = p_to_key
  ) THEN
    RAISE EXCEPTION 'intake_link_edge: no edge %: % -> %', p_slug, p_from_key, p_to_key;
  END IF;

  INSERT INTO herbal.intake_option_edges (option_id, flowchart_slug, from_node_key, to_node_key, weight)
  VALUES (herbal.intake_option_id(p_question_key, p_option_key), p_slug, p_from_key, p_to_key, p_weight)
  ON CONFLICT (option_id, flowchart_slug, from_node_key, to_node_key) DO UPDATE SET weight = EXCLUDED.weight;
END $$;

-- Flag an herb on an answer (by latin name + plant part, as flowchart_herb_id).
CREATE OR REPLACE FUNCTION herbal.intake_flag_herb(
  p_question_key TEXT,
  p_option_key   TEXT,
  p_latin_name   TEXT,
  p_plant_part   TEXT,
  p_severity     TEXT,
  p_note         TEXT DEFAULT NULL
) RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO herbal.intake_option_herb_flags (option_id, herb_id, severity, note)
  VALUES (herbal.intake_option_id(p_question_key, p_option_key),
          herbal.flowchart_herb_id(p_latin_name, p_plant_part), p_severity, p_note)
  ON CONFLICT (option_id, herb_id) DO UPDATE SET severity = EXCLUDED.severity, note = EXCLUDED.note;
END $$;

-- ---------------------------------------------------------------------------
-- Generate Part 5 (system follow-ups) from the flowcharts
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION herbal.sync_intake_followups()
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_section INTEGER;
  r         RECORD;
  e         RECORD;
  v_q       INTEGER;
  v_qn      INTEGER := 0;
  v_on      INTEGER := 0;
  v_cn      INTEGER;
  v_off     INTEGER;
BEGIN
  SELECT id INTO v_section FROM herbal.intake_sections WHERE key = 'followups';
  IF v_section IS NULL THEN
    RAISE EXCEPTION 'sync_intake_followups: the followups section does not exist';
  END IF;

  -- Everything generated goes inactive; the loop turns back on what still exists.
  UPDATE herbal.intake_questions SET active = false WHERE generated;
  UPDATE herbal.intake_options o SET active = false
  FROM herbal.intake_questions q
  WHERE q.id = o.question_id AND q.generated;

  FOR r IN
    SELECT f.slug, f.sort_order AS f_sort, n.id AS node_id, n.node_key, n.title, n.sort_order AS n_sort
    FROM herbal.flowcharts f
    JOIN herbal.flowchart_nodes n ON n.flowchart_id = f.id
    WHERE n.kind = 'question'
      AND n.node_key <> 'safety'
      AND coalesce(n.section, '') <> 'safety'   -- the safety screen is Part 1
  LOOP
    INSERT INTO herbal.intake_questions
      (section_id, key, prompt, answer_type, flowchart_slug, node_key, generated, active, sort_order)
    VALUES
      (v_section, 'fc:' || r.slug || ':' || r.node_key, r.title, 'single', r.slug, r.node_key, true, true,
       r.f_sort * 1000 + r.n_sort)
    ON CONFLICT (key) DO UPDATE SET
      section_id = EXCLUDED.section_id, prompt = EXCLUDED.prompt, answer_type = 'single',
      flowchart_slug = EXCLUDED.flowchart_slug, node_key = EXCLUDED.node_key,
      generated = true, active = true, sort_order = EXCLUDED.sort_order
    RETURNING id INTO v_q;
    v_qn := v_qn + 1;

    FOR e IN
      SELECT tn.node_key AS to_key, tn.kind, tn.family, coalesce(ed.label, tn.title) AS label, ed.sort_order
      FROM herbal.flowchart_edges ed
      JOIN herbal.flowchart_nodes tn ON tn.id = ed.to_node_id
      WHERE ed.from_node_id = r.node_id
    LOOP
      INSERT INTO herbal.intake_options (question_id, key, label, flag, edge_to_node_key, active, sort_order)
      VALUES (v_q, e.to_key, e.label,
              CASE WHEN e.kind = 'referral' THEN 'refer' WHEN e.family = 'stop' THEN 'caution' END,
              e.to_key, true, e.sort_order)
      ON CONFLICT (question_id, key) DO UPDATE SET
        label = EXCLUDED.label, flag = EXCLUDED.flag, edge_to_node_key = EXCLUDED.edge_to_node_key,
        active = true, sort_order = EXCLUDED.sort_order;
      v_on := v_on + 1;
    END LOOP;
  END LOOP;

  -- Show a follow-up only when the answer that leads to it was chosen: either an
  -- edge straight to its node, or an edge to a pattern/info node that points on to it.
  -- A follow-up with no condition is the chart's first question, shown whenever
  -- the system is marked yes in the body systems review.
  DELETE FROM herbal.intake_question_conditions c
  USING herbal.intake_questions q
  WHERE q.id = c.question_id AND q.generated;

  INSERT INTO herbal.intake_question_conditions (question_id, option_id)
  SELECT DISTINCT tq.id, o.id
  FROM herbal.intake_questions tq
  JOIN herbal.flowcharts f        ON f.slug = tq.flowchart_slug
  JOIN herbal.flowchart_nodes tn  ON tn.flowchart_id = f.id AND tn.node_key = tq.node_key
  JOIN herbal.flowchart_edges e1  ON e1.flowchart_id = f.id
  JOIN herbal.flowchart_nodes p   ON p.id = e1.from_node_id
  JOIN herbal.flowchart_nodes x   ON x.id = e1.to_node_id
  JOIN herbal.intake_questions pq ON pq.generated AND pq.active AND pq.flowchart_slug = f.slug AND pq.node_key = p.node_key
  JOIN herbal.intake_options o    ON o.question_id = pq.id AND o.key = x.node_key AND o.active
  WHERE tq.generated AND tq.active AND pq.id <> tq.id
    AND (x.id = tn.id
         OR (x.kind IN ('pattern', 'info')
             AND EXISTS (SELECT 1 FROM herbal.flowchart_edges e2 WHERE e2.from_node_id = x.id AND e2.to_node_id = tn.id)));
  GET DIAGNOSTICS v_cn = ROW_COUNT;

  SELECT count(*) INTO v_off FROM herbal.intake_questions WHERE generated AND NOT active;

  RAISE NOTICE 'sync_intake_followups: % questions, % options, % conditions (% retired questions kept for saved answers)',
    v_qn, v_on, v_cn, v_off;
END $$;

-- ---------------------------------------------------------------------------
-- Validation
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION herbal.validate_intake()
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_bad TEXT;
BEGIN
  -- Supporting links whose branch no longer exists (a chart was reloaded with new keys)
  SELECT string_agg(DISTINCT flowchart_slug || ': ' || from_node_key || ' -> ' || to_node_key, '; ') INTO v_bad
  FROM herbal.intake_edge_links
  WHERE link_kind = 'supporting' AND edge_id IS NULL;
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: supporting links to missing branches: %', v_bad;
  END IF;

  -- Screen questions pointing at a flowchart that does not exist
  SELECT string_agg(q.key, ', ') INTO v_bad
  FROM herbal.intake_questions q
  WHERE q.is_system_screen
    AND NOT EXISTS (SELECT 1 FROM herbal.flowcharts f WHERE f.slug = q.flowchart_slug);
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: screen questions for unknown flowcharts: %', v_bad;
  END IF;

  -- Choice questions with no active options
  SELECT string_agg(q.key, ', ') INTO v_bad
  FROM herbal.intake_questions q
  WHERE q.active AND q.answer_type IN ('yes_no', 'single', 'multi', 'scale')
    AND NOT EXISTS (SELECT 1 FROM herbal.intake_options o WHERE o.question_id = q.id AND o.active);
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_intake: choice questions with no options: %', v_bad;
  END IF;

  -- Flowcharts with follow-ups but no body systems line to open them (not fatal:
  -- a new chart needs a screen question added by hand)
  SELECT string_agg(DISTINCT f.slug, ', ') INTO v_bad
  FROM herbal.flowcharts f
  WHERE NOT EXISTS (SELECT 1 FROM herbal.intake_questions q WHERE q.is_system_screen AND q.flowchart_slug = f.slug);
  IF v_bad IS NOT NULL THEN
    RAISE NOTICE 'validate_intake: flowcharts with no body systems line yet: %', v_bad;
  END IF;

  RAISE NOTICE 'validate_intake: OK';
END $$;

-- ---------------------------------------------------------------------------
-- Grants and RLS
-- ---------------------------------------------------------------------------

-- Reference tables: public read, service write (same as the flowchart tables)
DO $$
DECLARE
  t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'intake_sections', 'intake_questions', 'intake_options', 'intake_question_conditions',
    'intake_option_edges', 'intake_option_herb_flags'
  ] LOOP
    EXECUTE format('GRANT ALL ON TABLE herbal.%I TO postgres, anon, authenticated, service_role', t);
    EXECUTE format('ALTER TABLE herbal.%I ENABLE ROW LEVEL SECURITY', t);
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = t AND policyname = 'anon_read') THEN
      EXECUTE format('CREATE POLICY "anon_read" ON herbal.%I FOR SELECT USING (true)', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = t AND policyname = 'service_write') THEN
      EXECUTE format('CREATE POLICY "service_write" ON herbal.%I FOR ALL TO service_role USING (true) WITH CHECK (true)', t);
    END IF;
  END LOOP;

  FOREACH t IN ARRAY ARRAY[
    'intake_sections', 'intake_questions', 'intake_options', 'intake_option_edges', 'intake_option_herb_flags'
  ] LOOP
    EXECUTE format('GRANT ALL ON SEQUENCE herbal.%I TO postgres, anon, authenticated, service_role', t || '_id_seq');
  END LOOP;
END $$;

GRANT SELECT ON herbal.intake_edge_links TO postgres, anon, authenticated, service_role;

-- Per-user tables: owner-only, no anon
GRANT ALL ON TABLE herbal.user_intakes        TO postgres, authenticated, service_role;
GRANT ALL ON TABLE herbal.user_intake_answers TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_intakes_id_seq        TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_intake_answers_id_seq TO postgres, authenticated, service_role;

ALTER TABLE herbal.user_intakes        ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.user_intake_answers ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY['user_intakes', 'user_intake_answers'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_select') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR SELECT USING (auth.uid() = user_id)', t||'_select', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_insert') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR INSERT WITH CHECK (auth.uid() = user_id)', t||'_insert', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_update') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id)', t||'_update', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname=t||'_delete') THEN
      EXECUTE format('CREATE POLICY %I ON herbal.%I FOR DELETE USING (auth.uid() = user_id)', t||'_delete', t);
    END IF;
  END LOOP;
END $$;

GRANT EXECUTE ON FUNCTION herbal.intake_add_question(TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER, TEXT, BOOLEAN) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.intake_add_option(TEXT, TEXT, TEXT, INTEGER, TEXT, TEXT, TEXT) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.intake_option_id(TEXT, TEXT) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.intake_link_edge(TEXT, TEXT, TEXT, TEXT, TEXT, INTEGER) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.intake_flag_herb(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.sync_intake_followups() TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.validate_intake() TO postgres, service_role;

DO $$ BEGIN RAISE NOTICE '501: intake tables created'; END $$;
