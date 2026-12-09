-- 484: Herb selection flowcharts - schema
--
-- Decision-tree flowcharts (from class notes) rendered as a guided walkthrough
-- plus an interactive map. One flowchart = one connected graph of nodes and edges.
--
--   flowcharts             - one row per flowchart
--   flowchart_nodes        - questions, patterns, referrals, info steps
--   flowchart_edges        - answers connecting nodes (label + signs/tongue/pulse)
--   flowchart_node_herbs   - herbs recommended at a node, with a short role note
--   flowchart_callouts     - tip / danger / warning / note boxes, per section
--   flowchart_sections     - reference material (lookup tables, add-on lists)
--   flowchart_herb_terms   - words in this flowchart's text that auto-link to an herb
--
-- Text fields support a tiny markdown subset: **bold**, *italic*, and lines
-- starting with "- " as bullet lists.
--
-- Loader helpers (used by content migrations):
--   herbal.flowchart_herb_id(latin, part)  - resolves an herb, raises if missing
--   herbal.validate_flowchart(slug)        - raises if the graph is inconsistent

SET search_path TO herbal, public;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS herbal.flowcharts (
  id           SERIAL PRIMARY KEY,
  slug         TEXT NOT NULL UNIQUE,
  title        TEXT NOT NULL,
  source       TEXT,                 -- e.g. 'Herbal Heart Health - Rosalee de la Foret'
  intro        TEXT,                 -- what the flowchart is built from
  how_to_use   TEXT,
  root_node_key TEXT NOT NULL,       -- where the walkthrough starts
  -- Display names for flowchart_nodes.section, in display order:
  -- [{"key": "A", "label": "Heat Patterns"}, ...]
  section_labels JSONB NOT NULL DEFAULT '[]'::jsonb,
  sort_order   INTEGER NOT NULL DEFAULT 0,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS herbal.flowchart_nodes (
  id           SERIAL PRIMARY KEY,
  flowchart_id INTEGER NOT NULL REFERENCES herbal.flowcharts(id) ON DELETE CASCADE,
  node_key     TEXT NOT NULL,        -- stable key used by edges, callouts, links
  kind         TEXT NOT NULL CHECK (kind IN ('start', 'question', 'pattern', 'info', 'referral')),
  section      TEXT,                 -- groups nodes, e.g. 'safety', 'start', 'A', 'B'
  family       TEXT NOT NULL DEFAULT 'neutral'
               CHECK (family IN ('neutral', 'heat', 'empty_heat', 'cold', 'stuck', 'damp', 'rhythm', 'stop')),
  title        TEXT NOT NULL,        -- question text or pattern name
  sources      TEXT,                 -- e.g. 'W3, W5'
  body         TEXT,                 -- guidance (mini-markdown)
  sort_order   INTEGER NOT NULL DEFAULT 0,
  UNIQUE (flowchart_id, node_key)
);

CREATE TABLE IF NOT EXISTS herbal.flowchart_edges (
  id           SERIAL PRIMARY KEY,
  flowchart_id INTEGER NOT NULL REFERENCES herbal.flowcharts(id) ON DELETE CASCADE,
  from_node_id INTEGER NOT NULL REFERENCES herbal.flowchart_nodes(id) ON DELETE CASCADE,
  to_node_id   INTEGER NOT NULL REFERENCES herbal.flowchart_nodes(id) ON DELETE CASCADE,
  label        TEXT,                 -- short answer text, shown on the map
  signs        TEXT,                 -- general signs for this answer
  tongue       TEXT,
  pulse        TEXT,
  style        TEXT NOT NULL DEFAULT 'solid' CHECK (style IN ('solid', 'dashed')),
  sort_order   INTEGER NOT NULL DEFAULT 0,
  UNIQUE (from_node_id, to_node_id)
);

CREATE TABLE IF NOT EXISTS herbal.flowchart_node_herbs (
  id           SERIAL PRIMARY KEY,
  node_id      INTEGER NOT NULL REFERENCES herbal.flowchart_nodes(id) ON DELETE CASCADE,
  herb_id      INTEGER NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  note         TEXT,
  sort_order   INTEGER NOT NULL DEFAULT 0,
  UNIQUE (node_id, herb_id)
);

CREATE TABLE IF NOT EXISTS herbal.flowchart_callouts (
  id           SERIAL PRIMARY KEY,
  flowchart_id INTEGER NOT NULL REFERENCES herbal.flowcharts(id) ON DELETE CASCADE,
  section      TEXT NOT NULL,        -- 'intro' = shown at the top; otherwise matches flowchart_nodes.section
  kind         TEXT NOT NULL CHECK (kind IN ('tip', 'note', 'warning', 'danger')),
  title        TEXT NOT NULL,
  body         TEXT NOT NULL,
  sort_order   INTEGER NOT NULL DEFAULT 0,
  UNIQUE (flowchart_id, section, title)
);

CREATE TABLE IF NOT EXISTS herbal.flowchart_sections (
  id           SERIAL PRIMARY KEY,
  flowchart_id INTEGER NOT NULL REFERENCES herbal.flowcharts(id) ON DELETE CASCADE,
  slug         TEXT NOT NULL,
  title        TEXT NOT NULL,
  group_name   TEXT NOT NULL DEFAULT 'Reference', -- tab grouping, e.g. 'Lookup', 'Add-ons'
  intro        TEXT,
  body         TEXT,
  -- Optional table: {"columns": [...], "rows": [{"cells": [...], "node_keys": [...]}]}
  -- node_keys turn the row into links that jump the walkthrough to those nodes.
  table_data   JSONB,
  footer       TEXT,
  sort_order   INTEGER NOT NULL DEFAULT 0,
  UNIQUE (flowchart_id, slug)
);

CREATE TABLE IF NOT EXISTS herbal.flowchart_herb_terms (
  id           SERIAL PRIMARY KEY,
  flowchart_id INTEGER NOT NULL REFERENCES herbal.flowcharts(id) ON DELETE CASCADE,
  herb_id      INTEGER NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  term         TEXT NOT NULL,        -- matched case-insensitively, whole words, longest first
  UNIQUE (flowchart_id, term)
);

CREATE INDEX IF NOT EXISTS flowchart_nodes_flowchart_idx ON herbal.flowchart_nodes (flowchart_id);
CREATE INDEX IF NOT EXISTS flowchart_edges_flowchart_idx ON herbal.flowchart_edges (flowchart_id);
CREATE INDEX IF NOT EXISTS flowchart_node_herbs_herb_idx ON herbal.flowchart_node_herbs (herb_id);
CREATE INDEX IF NOT EXISTS flowchart_herb_terms_herb_idx ON herbal.flowchart_herb_terms (herb_id);

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- Resolve an herb by latin name and plant part (NULL part = whole herb).
-- Raises instead of returning NULL so a typo fails the migration loudly.
CREATE OR REPLACE FUNCTION herbal.flowchart_herb_id(p_latin_name TEXT, p_plant_part TEXT DEFAULT NULL)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_id INTEGER;
BEGIN
  SELECT id INTO v_id
  FROM herbal.herbs
  WHERE latin_name = p_latin_name
    AND plant_part IS NOT DISTINCT FROM p_plant_part;
  IF v_id IS NULL THEN
    RAISE EXCEPTION 'flowchart_herb_id: herb not found: % (part: %)', p_latin_name, coalesce(p_plant_part, 'NULL');
  END IF;
  RETURN v_id;
END $$;

-- Check a flowchart's graph: root exists, every node is reachable from the root,
-- every callout section and table node_key points at something real.
CREATE OR REPLACE FUNCTION herbal.validate_flowchart(p_slug TEXT)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_fc        herbal.flowcharts%ROWTYPE;
  v_bad       TEXT;
BEGIN
  SELECT * INTO v_fc FROM herbal.flowcharts WHERE slug = p_slug;
  IF v_fc.id IS NULL THEN
    RAISE EXCEPTION 'validate_flowchart: no flowchart with slug %', p_slug;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM herbal.flowchart_nodes WHERE flowchart_id = v_fc.id AND node_key = v_fc.root_node_key) THEN
    RAISE EXCEPTION 'validate_flowchart(%): root node % does not exist', p_slug, v_fc.root_node_key;
  END IF;

  -- Unreachable nodes
  WITH RECURSIVE reach(id) AS (
    SELECT id FROM herbal.flowchart_nodes WHERE flowchart_id = v_fc.id AND node_key = v_fc.root_node_key
    UNION
    SELECT e.to_node_id FROM herbal.flowchart_edges e JOIN reach r ON e.from_node_id = r.id
  )
  SELECT string_agg(n.node_key, ', ') INTO v_bad
  FROM herbal.flowchart_nodes n
  WHERE n.flowchart_id = v_fc.id AND n.id NOT IN (SELECT id FROM reach);
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_flowchart(%): unreachable nodes: %', p_slug, v_bad;
  END IF;

  -- Callouts pointing at a section no node uses
  SELECT string_agg(DISTINCT c.section, ', ') INTO v_bad
  FROM herbal.flowchart_callouts c
  WHERE c.flowchart_id = v_fc.id
    AND c.section <> 'intro'
    AND NOT EXISTS (SELECT 1 FROM herbal.flowchart_nodes n WHERE n.flowchart_id = v_fc.id AND n.section = c.section);
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_flowchart(%): callouts reference unknown sections: %', p_slug, v_bad;
  END IF;

  -- Table rows linking to node keys that don't exist
  SELECT string_agg(DISTINCT k.key, ', ') INTO v_bad
  FROM herbal.flowchart_sections s,
       jsonb_array_elements(coalesce(s.table_data -> 'rows', '[]'::jsonb)) AS r(elem),
       jsonb_array_elements_text(coalesce(r.elem -> 'node_keys', '[]'::jsonb)) AS k(key)
  WHERE s.flowchart_id = v_fc.id
    AND NOT EXISTS (SELECT 1 FROM herbal.flowchart_nodes n WHERE n.flowchart_id = v_fc.id AND n.node_key = k.key);
  IF v_bad IS NOT NULL THEN
    RAISE EXCEPTION 'validate_flowchart(%): table rows reference unknown node keys: %', p_slug, v_bad;
  END IF;

  RAISE NOTICE 'validate_flowchart(%): OK', p_slug;
END $$;

-- ---------------------------------------------------------------------------
-- Grants and RLS
-- ---------------------------------------------------------------------------

DO $$
DECLARE
  t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'flowcharts', 'flowchart_nodes', 'flowchart_edges', 'flowchart_node_herbs',
    'flowchart_callouts', 'flowchart_sections', 'flowchart_herb_terms'
  ] LOOP
    EXECUTE format('GRANT ALL ON TABLE herbal.%I TO postgres, anon, authenticated, service_role', t);
    EXECUTE format('GRANT ALL ON SEQUENCE herbal.%I TO postgres, anon, authenticated, service_role', t || '_id_seq');
    EXECUTE format('ALTER TABLE herbal.%I ENABLE ROW LEVEL SECURITY', t);
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = t AND policyname = 'anon_read') THEN
      EXECUTE format('CREATE POLICY "anon_read" ON herbal.%I FOR SELECT USING (true)', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = t AND policyname = 'service_write') THEN
      EXECUTE format('CREATE POLICY "service_write" ON herbal.%I FOR ALL TO service_role USING (true) WITH CHECK (true)', t);
    END IF;
  END LOOP;
END $$;

GRANT EXECUTE ON FUNCTION herbal.flowchart_herb_id(TEXT, TEXT) TO postgres, service_role;
GRANT EXECUTE ON FUNCTION herbal.validate_flowchart(TEXT) TO postgres, service_role;

DO $$ BEGIN RAISE NOTICE '484: flowchart tables created'; END $$;
