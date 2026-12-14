-- Measured absorption from real tincture / glycerite batches
-- (source: "Tincture Ratio Calculator (Testing)" spreadsheet).
-- The Menstruum Calculator auto-applies these as the absorption override for the herb,
-- preferring batches that match the current solvent (alcohol vs glycerin) and dried herb.

CREATE TABLE IF NOT EXISTS herbal.herb_absorption_batches (
  id            SERIAL PRIMARY KEY,
  herb_id       INTEGER REFERENCES herbal.herbs(id) ON DELETE SET NULL,
  herb_name     TEXT NOT NULL,
  batch_date    DATE NOT NULL,
  fresh_dry     TEXT NOT NULL CHECK (fresh_dry IN ('fresh', 'dried', 'semi-dried')),
  plant_part    TEXT,
  maker         TEXT,
  herb_grams    NUMERIC NOT NULL CHECK (herb_grams > 0),
  menstruum     TEXT NOT NULL,
  solvent       TEXT NOT NULL CHECK (solvent IN ('alcohol', 'glycerin')),
  menstruum_ml  NUMERIC NOT NULL CHECK (menstruum_ml > 0),
  ratio         TEXT,
  maceration    TEXT,
  final_ml      NUMERIC NOT NULL CHECK (final_ml >= 0),
  absorbed_pct  NUMERIC GENERATED ALWAYS AS (ROUND((menstruum_ml - final_ml) / menstruum_ml * 100, 1)) STORED,
  notes         TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (herb_name, batch_date, menstruum_ml)
);

CREATE INDEX IF NOT EXISTS herb_absorption_batches_herb_id_idx ON herbal.herb_absorption_batches (herb_id);

GRANT ALL ON TABLE herbal.herb_absorption_batches TO postgres, anon, authenticated, service_role;
GRANT ALL ON SEQUENCE herbal.herb_absorption_batches_id_seq TO postgres, anon, authenticated, service_role;
ALTER TABLE herbal.herb_absorption_batches ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = 'herb_absorption_batches' AND policyname = 'anon_read') THEN
    CREATE POLICY "anon_read" ON herbal.herb_absorption_batches FOR SELECT USING (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'herbal' AND tablename = 'herb_absorption_batches' AND policyname = 'service_write') THEN
    CREATE POLICY "service_write" ON herbal.herb_absorption_batches FOR ALL TO service_role USING (true) WITH CHECK (true);
  END IF;
END $$;

INSERT INTO herbal.herb_absorption_batches
  (herb_id, herb_name, batch_date, fresh_dry, plant_part, maker, herb_grams, menstruum, solvent, menstruum_ml, ratio, maceration, final_ml, notes)
VALUES
  (28, 'Cleavers', '2026-04-24', 'fresh', 'AP', 'Chad', 255.0, 'ETOH 95%', 'alcohol', 500.0, '1:2', '30', 450.0, NULL),
  (109, 'Rosemary', '2026-04-29', 'fresh', 'leaf', 'Chad', 75.0, 'ETOH 95%', 'alcohol', 300.0, '1:4', '36', 210.0, NULL),
  (102, 'Gentian', '2026-05-22', 'dried', 'Root', 'Matt', 75.0, 'ETOH 50%', 'alcohol', 375.0, '1:5', '56', 260.0, NULL),
  (124, 'Ginger', '2026-05-22', 'dried', 'Root', 'Matt', 75.0, 'ETOH 60%', 'alcohol', 375.0, '1:5', '56', 290.0, NULL),
  (76, 'Fennel Seeds', '2026-05-22', 'dried', 'Seed', 'Matt', 125.0, 'ETOH 60% 10% Glycerin', 'alcohol', 375.0, '1:3', '56', 210.0, NULL),
  (205, 'Cascara Sagrada', '2026-05-22', 'dried', 'Bark', 'Matt', 75.0, 'ETOH 40%', 'alcohol', 375.0, '1:5', '56', 240.0, NULL),
  (2241, 'White Oak Bark', '2026-05-22', 'dried', 'Bark', 'Matt', 75.0, 'ETOH 30% 10% Glycerin', 'alcohol', 375.0, '1:5', '56', 280.0, NULL),
  (309, 'Yerba mansa', '2026-05-22', 'fresh', 'whole', 'Chad', 245.0, 'ETOH 70%', 'alcohol', 500.0, '1:2', '30', 460.0, NULL),
  (128, 'California Poppy', '2026-05-25', 'fresh', 'whole', 'Chad', 770.0, 'ETOH 70%', 'alcohol', 1540.0, '1:2', '30', 1290.0, NULL),
  (NULL, 'Hummingbird Sage', '2026-05-25', 'fresh', 'leaf and flower', 'Chad', 47.0, 'ETOH 60%', 'alcohol', 200.0, '1:4', '30', 120.0, NULL),
  (118, 'Bladderwrack Seaweed', '2026-06-01', 'fresh', 'whole', 'Chad', 35.0, 'ETOH 75%', 'alcohol', 80.0, '1:2', '45', 90.0, NULL),
  (39, 'Figwort', '2026-06-06', 'dried', 'AP', 'Chad', 35.0, 'ETOH 45%', 'alcohol', 175.0, '1:5', '31', 112.0, NULL),
  (33, 'Oregon Grape Root', '2026-06-06', 'dried', 'root', 'Chad', 30.0, 'ETOH 60% 3% Vinegar', 'alcohol', 150.0, '1:5', '31', 80.0, NULL),
  (17, 'Schisandra Berry', '2026-06-06', 'dried', 'berry', 'Chad', 34.0, 'ETOH 55%', 'alcohol', 170.0, '1:5', '31', 125.0, NULL),
  (78, 'Licorice root', '2026-06-06', 'dried', 'root', 'Chad', 60.0, 'Glycerin 80% Water 20%', 'glycerin', 300.0, '1:5', 'sous vide 24 hours', 200.0, NULL),
  (130, 'Wild Lettuce', '2026-07-01', 'fresh', 'whole', 'Chad', 200.0, 'ETOH 70%', 'alcohol', 400.0, '1:2', '31', 380.0, NULL),
  (2624, 'Pedicularis', '2026-07-03', 'dried', 'leaf and flower', 'Chad', 113.0, 'ETOH 50%', 'alcohol', 600.0, '1:5', '31', 360.0, NULL),
  (1649, 'Nettle root', '2026-07-05', 'dried', 'root', 'Chad', 6.5, 'ETOH 50%', 'alcohol', 40.0, '1:5', '35', 33.0, NULL),
  (186, 'Saw Palmetto, powdered', '2026-07-05', 'dried', 'berry', 'Chad', 12.0, 'ETOH 95%', 'alcohol', 70.0, '1:5', '35', 48.0, NULL),
  (2363, 'Spilanthes', '2026-07-12', 'dried', 'AP', 'Chad', 114.0, 'ETOH 60%', 'alcohol', 570.0, '1:5', '33', 500.0, NULL),
  (81, 'St. John''s Wort', '2026-07-17', 'fresh', 'leaf and flower', 'Chad', 283.0, 'ETOH 75%', 'alcohol', 566.0, '1:2', '31', 480.0, NULL),
  (142, 'Skullcap', '2026-08-02', 'fresh', 'AP', 'Chad', 200.0, 'ETOH 75%', 'alcohol', 533.0, '1:2', '31', 405.0, NULL),
  (983, 'Blue Vervain', '2026-08-02', 'fresh', 'AP', 'Chad', 230.0, 'ETOH 75%', 'alcohol', 475.0, '1:2', '34', 400.0, NULL),
  (136, 'Catnip', '2026-08-02', 'fresh', 'AP', 'Chad', 200.0, 'ETOH 75%', 'alcohol', 533.0, '1:2', '34', 375.0, NULL),
  (145, 'Valerian', '2026-08-09', 'dried', 'root', 'Chad', 113.0, 'ETOH 65%', 'alcohol', 600.0, '1:5', '32', 400.0, NULL),
  (981, 'Red root', '2026-08-09', 'dried', 'root', 'Chad', 113.0, 'ETOH 60%', 'alcohol', 600.0, '1:5', '32', 430.0, NULL),
  (2229, 'Gotu Kola', '2026-08-10', 'dried', 'leaf', 'Chad', 113.0, 'ETOH 60%', 'alcohol', 500.0, '1:5', '32', 400.0, NULL),
  (2625, 'Fo-Ti', '2026-08-10', 'dried', 'root', 'Chad', 113.0, 'ETOH 60%', 'alcohol', 600.0, '1:5', '32', 465.0, NULL),
  (144, 'Damiana', '2026-08-16', 'dried', 'leaf', 'Chad', 30.0, 'ETOH 60%', 'alcohol', 175.0, '1:5', '31', 150.0, NULL),
  (13, 'Tulsi', '2026-08-21', 'semi-dried', 'AP', 'Chad', 165.0, 'ETOH 75%', 'alcohol', 530.0, '1:3', '31', 340.0, NULL),
  (2229, 'Gotu Kola', '2026-09-04', 'fresh', 'leaf', 'Chad', 227.0, 'ETOH 95%', 'alcohol', 450.0, '1:2', '35', 300.0, NULL),
  (127, 'Cardamom', '2026-09-26', 'dried', 'pods', 'Chad', 102.0, 'Glycerin 60% Water 40%', 'glycerin', 525.0, '1:5', '16 hours sous vide', 500.0, NULL),
  (1651, 'Elder', '2026-09-26', 'dried', 'berry', 'Chad', 100.0, 'Glycerin 60% Water 40%', 'glycerin', 500.0, '1:5', '16 hours sous vide', 400.0, NULL),
  (45, 'Marshmallow', '2026-09-26', 'dried', 'root', 'Chad', 120.0, 'Glycerin 60% Water 40%', 'glycerin', 650.0, '1:5', '16 hours sous vide', 400.0, NULL),
  (136, 'Catnip', '2026-09-26', 'dried', 'leaf', 'Chad', 60.0, 'Glycerin 60% Water 40%', 'glycerin', 675.0, '1:5', '16 hours sous vide', 475.0, NULL),
  (82, 'Lavender', '2026-09-26', 'dried', 'flower', 'Chad', 50.0, 'Glycerin 60% Water 40%', 'glycerin', 350.0, '1:5', '16 hours sous vide', 300.0, NULL),
  (206, 'Milk Thistle', '2026-09-27', 'dried', 'seed', 'Chad', 120.0, 'ETOH 70%', 'alcohol', 600.0, '1:5', '32', 480.0, NULL),
  (42, 'Red Clover', '2026-09-27', 'dried', 'flower', 'Chad', 50.0, 'ETOH 50%', 'alcohol', 250.0, '1:5', '32', 200.0, NULL),
  (91, 'Fenugreek', '2026-10-29', 'dried', 'seed', 'Chad', 125.0, 'ETOH 55%', 'alcohol', 625.0, '1:5', '45', 475.0, NULL),
  (90, 'Linden', '2026-12-14', 'dried', 'leaf and flower', 'Chad', 80.0, 'Glycerin 60% Water 40%', 'glycerin', 500.0, '1:6', '16 hours sous vide', 290.0, 'Date entered as 12/14/2025 in the spreadsheet; corrected to 2026')
ON CONFLICT (herb_name, batch_date, menstruum_ml) DO NOTHING;
