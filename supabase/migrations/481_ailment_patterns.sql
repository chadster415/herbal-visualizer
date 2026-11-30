-- 481: Ailment patterns - differentiated herbal strategies within an ailment
-- (e.g. Sleep Support -> "Tension, Irritability, Overactive Mind" vs "Depletion ...").
-- Keyed by the class-notes ailment keyword (herb_keywords.keyword where category='ailment').
-- First data set: Herbal Heart Health Week 2 "Herbal Support for Sleep - Three Patterns".
SET search_path TO herbal, public;

CREATE TABLE IF NOT EXISTS herbal.ailment_patterns (
  id              serial PRIMARY KEY,
  ailment_keyword text NOT NULL,
  name            text NOT NULL,
  guidance        text,
  class_name      text,
  sort_order      integer NOT NULL DEFAULT 0,
  created_at      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (ailment_keyword, name)
);

CREATE TABLE IF NOT EXISTS herbal.ailment_pattern_herbs (
  id          serial PRIMARY KEY,
  pattern_id  integer NOT NULL REFERENCES herbal.ailment_patterns(id) ON DELETE CASCADE,
  herb_id     integer NOT NULL REFERENCES herbal.herbs(id) ON DELETE CASCADE,
  note        text,
  sort_order  integer NOT NULL DEFAULT 0,
  UNIQUE (pattern_id, herb_id)
);

CREATE INDEX IF NOT EXISTS idx_ailment_patterns_keyword ON herbal.ailment_patterns(ailment_keyword);
CREATE INDEX IF NOT EXISTS idx_ailment_pattern_herbs_herb ON herbal.ailment_pattern_herbs(herb_id);

GRANT ALL ON TABLE herbal.ailment_patterns TO postgres, anon, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.ailment_patterns_id_seq TO postgres, anon, authenticated, service_role;
GRANT ALL ON TABLE herbal.ailment_pattern_herbs TO postgres, anon, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.ailment_pattern_herbs_id_seq TO postgres, anon, authenticated, service_role;

ALTER TABLE herbal.ailment_patterns ENABLE ROW LEVEL SECURITY;
ALTER TABLE herbal.ailment_pattern_herbs ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='ailment_patterns' AND policyname='anon_read') THEN
    CREATE POLICY "anon_read" ON herbal.ailment_patterns FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='ailment_patterns' AND policyname='service_write') THEN
    CREATE POLICY "service_write" ON herbal.ailment_patterns FOR ALL TO service_role USING (true) WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='ailment_pattern_herbs' AND policyname='anon_read') THEN
    CREATE POLICY "anon_read" ON herbal.ailment_pattern_herbs FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='herbal' AND tablename='ailment_pattern_herbs' AND policyname='service_write') THEN
    CREATE POLICY "service_write" ON herbal.ailment_pattern_herbs FOR ALL TO service_role USING (true) WITH CHECK (true);
  END IF;
  RAISE NOTICE 'ailment_patterns + ailment_pattern_herbs ready';
END $$;

-- ─── Sleep Support: three patterns (Herbal Heart Health - Week 2) ─────────────
DO $$
DECLARE
  v_class text := 'Herbal Heart Health - Week 2 - Building a Resilient Heart';
  v_p1 integer; v_p2 integer; v_p3 integer;
BEGIN
  INSERT INTO herbal.ailment_patterns (ailment_keyword, name, guidance, class_name, sort_order) VALUES
    ('sleep support', 'Tension, Irritability, Overactive Mind',
     'Small, frequent responsive doses work better than large bedtime doses.', v_class, 1),
    ('sleep support', 'Difficulty Crossing the Threshold',
     'Taken 30-60 min before bed.', v_class, 2),
    ('sleep support', 'Depletion and Unrestorative Sleep',
     'Nourishing tonics used over weeks to months, not acute sedatives.', v_class, 3)
  ON CONFLICT (ailment_keyword, name) DO NOTHING;

  SELECT id INTO v_p1 FROM herbal.ailment_patterns WHERE ailment_keyword = 'sleep support' AND name = 'Tension, Irritability, Overactive Mind';
  SELECT id INTO v_p2 FROM herbal.ailment_patterns WHERE ailment_keyword = 'sleep support' AND name = 'Difficulty Crossing the Threshold';
  SELECT id INTO v_p3 FROM herbal.ailment_patterns WHERE ailment_keyword = 'sleep support' AND name = 'Depletion and Unrestorative Sleep';

  INSERT INTO herbal.ailment_pattern_herbs (pattern_id, herb_id, note, sort_order) VALUES
    (v_p1, 142, NULL, 1),  -- Skullcap
    (v_p1, 983, NULL, 2),  -- Blue Vervain
    (v_p1,  84, NULL, 3),  -- Chamomile
    (v_p1,  82, NULL, 4),  -- Lavender
    (v_p1, 137, NULL, 5),  -- Passionflower
    (v_p2, 145, NULL, 1),  -- Valerian
    (v_p2, 129, 'Best for warm/tense types; less suited to cold/depleted', 2),  -- Hops
    (v_p3, 178, NULL, 1),  -- Oat (milky oats)
    (v_p3,  20, NULL, 2)   -- Ashwagandha
  ON CONFLICT (pattern_id, herb_id) DO NOTHING;

  RAISE NOTICE 'Sleep Support patterns loaded (% / % / %)', v_p1, v_p2, v_p3;
END $$;
