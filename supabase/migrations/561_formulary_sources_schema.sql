-- Migration 561: Sources for disorder content + 4-tier formulary schema
--
-- 1. New sources: Hoffmann (Medical Herbalism), Bellebuono (An Herbalist's Guide to Formulary),
--    Pizzorno & Murray (Textbook of Natural Medicine). sources gains a description column.
-- 2. source_id on disorder_prescriptions, disorder_notes, body_system_notes (+ heading on body_system_notes).
-- 3. Backfill: untagged Hoffmann rows -> hoffmann; "Supplements for ..." prescriptions -> pizzorno_murray.
--    Case studies and the Aging body system stay untagged. Priest & Priest rows are unchanged.
-- 4. New tables:
--    disorder_formulary_herbs     - herbs a source places in the 4-tier formula for a disorder (tiers 1-4, or none)
--    body_system_formulary_herbs  - the same at body-system level (e.g. Herbal Tonics by Body System)
--    herb_ups_listings            - United Plant Savers listings as printed in a source (supplements herbs.ups_status)

SET search_path TO herbal, public;

-- ---------------------------------------------------------------------------
-- 1. Sources
-- ---------------------------------------------------------------------------
ALTER TABLE herbal.sources ADD COLUMN IF NOT EXISTS description text;

INSERT INTO herbal.sources (short_name, display_name, full_title, authors, year) VALUES
  ('hoffmann', 'Hoffmann', 'Medical Herbalism: The Science and Practice of Herbal Medicine', 'David Hoffmann', 2003),
  ('bellebuono', 'Bellebuono', 'An Herbalist''s Guide to Formulary: The Art of Creating Herbal Blends', 'Holly Bellebuono', 2017),
  ('pizzorno_murray', 'Pizzorno & Murray', 'Textbook of Natural Medicine', 'Joseph E. Pizzorno and Michael T. Murray', NULL)
ON CONFLICT (short_name) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 2. source_id columns
-- ---------------------------------------------------------------------------
ALTER TABLE herbal.disorder_prescriptions ADD COLUMN IF NOT EXISTS source_id integer REFERENCES herbal.sources(id);
ALTER TABLE herbal.disorder_notes         ADD COLUMN IF NOT EXISTS source_id integer REFERENCES herbal.sources(id);
ALTER TABLE herbal.body_system_notes      ADD COLUMN IF NOT EXISTS source_id integer REFERENCES herbal.sources(id);
ALTER TABLE herbal.body_system_notes      ADD COLUMN IF NOT EXISTS heading text;

CREATE INDEX IF NOT EXISTS disorder_prescriptions_source_id_idx ON herbal.disorder_prescriptions (source_id);
CREATE INDEX IF NOT EXISTS disorder_notes_source_id_idx ON herbal.disorder_notes (source_id);

-- ---------------------------------------------------------------------------
-- 3. Backfill existing rows
-- ---------------------------------------------------------------------------
UPDATE herbal.disorder_specific_remedies r
SET source_id = (SELECT id FROM herbal.sources WHERE short_name = 'hoffmann')
FROM herbal.disorders d
JOIN herbal.body_systems b ON b.id = d.body_system_id
WHERE r.disorder_id = d.id
  AND r.source_id IS NULL
  AND NOT d.is_case_study
  AND b.name <> 'Aging';

UPDATE herbal.disorder_prescriptions p
SET source_id = (SELECT id FROM herbal.sources WHERE short_name =
                   CASE WHEN p.title ILIKE 'Supplements for%' THEN 'pizzorno_murray' ELSE 'hoffmann' END)
FROM herbal.disorders d
JOIN herbal.body_systems b ON b.id = d.body_system_id
WHERE p.disorder_id = d.id
  AND p.source_id IS NULL
  AND NOT d.is_case_study
  AND b.name <> 'Aging';

UPDATE herbal.disorder_notes n
SET source_id = (SELECT id FROM herbal.sources WHERE short_name = 'hoffmann')
FROM herbal.disorders d
JOIN herbal.body_systems b ON b.id = d.body_system_id
WHERE n.disorder_id = d.id
  AND n.source_id IS NULL
  AND n.section IN ('general', 'actions_indicated')
  AND NOT d.is_case_study
  AND b.name <> 'Aging';

UPDATE herbal.body_system_notes n
SET source_id = (SELECT id FROM herbal.sources WHERE short_name = 'hoffmann')
FROM herbal.body_systems b
WHERE n.body_system_id = b.id
  AND n.source_id IS NULL
  AND b.name <> 'Aging';

-- ---------------------------------------------------------------------------
-- 4. New tables
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS herbal.disorder_formulary_herbs (
  id           serial PRIMARY KEY,
  disorder_id  integer NOT NULL REFERENCES herbal.disorders(id) ON DELETE CASCADE,
  herb_id      integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  tiers        smallint[] NOT NULL DEFAULT '{}' CHECK (tiers <@ ARRAY[1,2,3,4]::smallint[]),
  group_label  text,
  description  text,
  is_mention   boolean NOT NULL DEFAULT false,   -- named in running text rather than given its own entry
  sort_order   integer NOT NULL DEFAULT 0,
  source_id    integer NOT NULL REFERENCES herbal.sources(id),
  created_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (disorder_id, herb_id, source_id)
);
CREATE INDEX IF NOT EXISTS disorder_formulary_herbs_herb_idx ON herbal.disorder_formulary_herbs (herb_id);

CREATE TABLE IF NOT EXISTS herbal.body_system_formulary_herbs (
  id              serial PRIMARY KEY,
  body_system_id  integer NOT NULL REFERENCES herbal.body_systems(id) ON DELETE CASCADE,
  herb_id         integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  tiers           smallint[] NOT NULL DEFAULT '{}' CHECK (tiers <@ ARRAY[1,2,3,4]::smallint[]),
  group_label     text NOT NULL DEFAULT '',
  description     text,
  is_mention      boolean NOT NULL DEFAULT false,
  sort_order      integer NOT NULL DEFAULT 0,
  source_id       integer NOT NULL REFERENCES herbal.sources(id),
  created_at      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (body_system_id, herb_id, group_label, source_id)
);
CREATE INDEX IF NOT EXISTS body_system_formulary_herbs_herb_idx ON herbal.body_system_formulary_herbs (herb_id);

CREATE TABLE IF NOT EXISTS herbal.herb_ups_listings (
  id           serial PRIMARY KEY,
  herb_id      integer REFERENCES herbal.herbs(id) ON DELETE CASCADE,   -- NULL when the plant is not in the DB
  plant_name   text NOT NULL,
  latin_name   text,
  list_name    text NOT NULL CHECK (list_name IN ('At-Risk', 'To Watch')),
  region_note  text,
  source_id    integer NOT NULL REFERENCES herbal.sources(id),
  created_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (plant_name, list_name, source_id)
);
CREATE INDEX IF NOT EXISTS herb_ups_listings_herb_idx ON herbal.herb_ups_listings (herb_id);

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['disorder_formulary_herbs', 'body_system_formulary_herbs', 'herb_ups_listings'] LOOP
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
