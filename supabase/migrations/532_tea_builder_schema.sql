-- 532: Tea Builder schema
-- Source framework: Herbal Academy, Tea Blending 101 Mini Course (ABCs formula after Steven Horne).
--
--   herb_tea_profiles    one row per herb: is it a tea herb, how palatable, flavor/aroma/color, seasons
--   herb_tea_substitutes course "12 Tea-Friendly Herbs & their substitutes" chart (and later sources)
--   recipe_disorders     recipe <-> disorder tags (drives disorder search in the Tea Builder)
--   recipe_seasons       recipe <-> season tags
--   user_tea_blends      per-user saved blends (owner-only RLS)
SET search_path TO herbal, public;

-- ─── herb_tea_profiles ───────────────────────────────────────────────────────
-- tea_suitability:
--   tea              good in a water infusion/decoction
--   tea_limited      usable in tea with a caution (small amounts, short-term, strong taste, at-risk, interactions)
--   tincture_better  key constituents are poorly water-soluble (resins, lipids, phytosterols) or tincture is the norm
--   not_for_tea      toxic, external-only, essential-oil-only, resin, or food - never suggested
-- palatability: 1 (only as medicine) .. 5 (delicious on its own)
-- aroma uses the course's scent categories: citrusy, earthy, floral, herby, minty, spicy, woodsy
CREATE TABLE IF NOT EXISTS herbal.herb_tea_profiles (
  herb_id               integer PRIMARY KEY REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  tea_suitability       text NOT NULL CHECK (tea_suitability IN ('tea', 'tea_limited', 'tincture_better', 'not_for_tea')),
  palatability          smallint NOT NULL CHECK (palatability BETWEEN 1 AND 5),
  palatability_inferred boolean NOT NULL DEFAULT true,
  flavor_notes          text[] NOT NULL DEFAULT '{}',
  aroma                 text[] NOT NULL DEFAULT '{}',
  color                 text,
  seasons               text[] NOT NULL DEFAULT '{}',
  tea_note              text,
  source                text,
  created_at            timestamptz NOT NULL DEFAULT now()
);

-- ─── herb_tea_substitutes ───────────────────────────────────────────────────
-- substitute_herb_id NULL when the substitute is not an herb row (e.g. star anise); substitute_name then holds it.
CREATE TABLE IF NOT EXISTS herbal.herb_tea_substitutes (
  id                 serial PRIMARY KEY,
  herb_id            integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  substitute_herb_id integer REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  substitute_name    text,
  note               text,
  is_primary         boolean NOT NULL DEFAULT false,
  sort_order         integer NOT NULL DEFAULT 0,
  source             text,
  CHECK (substitute_herb_id IS NOT NULL OR substitute_name IS NOT NULL)
);
CREATE UNIQUE INDEX IF NOT EXISTS uq_herb_tea_substitutes
  ON herbal.herb_tea_substitutes (herb_id, COALESCE(substitute_herb_id, 0), COALESCE(substitute_name, ''));

-- ─── recipe_disorders / recipe_seasons ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS herbal.recipe_disorders (
  recipe_id   integer NOT NULL REFERENCES herbal.recipes(id) ON DELETE CASCADE,
  disorder_id integer NOT NULL REFERENCES herbal.disorders(id) ON DELETE CASCADE,
  PRIMARY KEY (recipe_id, disorder_id)
);

CREATE TABLE IF NOT EXISTS herbal.recipe_seasons (
  recipe_id integer NOT NULL REFERENCES herbal.recipes(id) ON DELETE CASCADE,
  season    text NOT NULL CHECK (season IN ('spring', 'summer', 'autumn', 'winter')),
  PRIMARY KEY (recipe_id, season)
);

-- ─── Grants + public-read RLS for the reference tables ──────────────────────
GRANT ALL ON TABLE herbal.herb_tea_profiles    TO postgres, anon, authenticated, service_role;
GRANT ALL ON TABLE herbal.herb_tea_substitutes TO postgres, anon, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.herb_tea_substitutes_id_seq TO postgres, anon, authenticated, service_role;
GRANT ALL ON TABLE herbal.recipe_disorders     TO postgres, anon, authenticated, service_role;
GRANT ALL ON TABLE herbal.recipe_seasons       TO postgres, anon, authenticated, service_role;

ALTER TABLE herbal.herb_tea_profiles    ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.herb_tea_substitutes ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.recipe_disorders     ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.recipe_seasons       ENABLE ROW LEVEL SECURITY;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['herb_tea_profiles', 'herb_tea_substitutes', 'recipe_disorders', 'recipe_seasons'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname='anon_read') THEN
      EXECUTE format('CREATE POLICY "anon_read" ON herbal.%I FOR SELECT USING (true)', t);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename=t AND policyname='service_write') THEN
      EXECUTE format('CREATE POLICY "service_write" ON herbal.%I FOR ALL TO service_role USING (true) WITH CHECK (true)', t);
    END IF;
  END LOOP;
  RAISE NOTICE 'Tea reference tables ready';
END $$;

-- ─── user_tea_blends (per-user) ─────────────────────────────────────────────
-- params: the builder inputs (goal, system/disorder, season, constitution, taste level)
-- herbs:  [{ "herb_id": 55, "name": "Peppermint", "role": "activate", "parts": 2, "grams_per_cup": 1.0 }, ...]
CREATE TABLE IF NOT EXISTS herbal.user_tea_blends (
  id             serial PRIMARY KEY,
  user_id        uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name           text NOT NULL,
  goal           text NOT NULL DEFAULT '',
  params         jsonb NOT NULL DEFAULT '{}'::jsonb,
  herbs          jsonb NOT NULL DEFAULT '[]'::jsonb,
  instructions   text NOT NULL DEFAULT '',
  tasting_notes  text NOT NULL DEFAULT '',
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_user_tea_blends_user ON herbal.user_tea_blends(user_id);

GRANT ALL ON TABLE herbal.user_tea_blends TO postgres, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.user_tea_blends_id_seq TO postgres, authenticated, service_role;

ALTER TABLE herbal.user_tea_blends ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_tea_blends' AND policyname='user_tea_blends_select') THEN
    CREATE POLICY "user_tea_blends_select" ON herbal.user_tea_blends FOR SELECT USING (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_tea_blends' AND policyname='user_tea_blends_insert') THEN
    CREATE POLICY "user_tea_blends_insert" ON herbal.user_tea_blends FOR INSERT WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_tea_blends' AND policyname='user_tea_blends_update') THEN
    CREATE POLICY "user_tea_blends_update" ON herbal.user_tea_blends FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='user_tea_blends' AND policyname='user_tea_blends_delete') THEN
    CREATE POLICY "user_tea_blends_delete" ON herbal.user_tea_blends FOR DELETE USING (auth.uid() = user_id);
  END IF;
  RAISE NOTICE 'user_tea_blends table and owner-only policies ready';
END $$;
