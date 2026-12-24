-- Migration 569: Link Bellebuono formulary groups to primary actions
--
-- The book groups herbs by action ("Antilithic", "Vulneraries", "Demulcent"...). Migrations 564-567 stored
-- those as free-text group_label only. This links them to herbal.primary_actions so the book's herb text can
-- show wherever actions are shown (disorder Actions Indicated cards, body system pages, herb pages).
--
-- 1. primary_action_id on disorder_formulary_herbs and body_system_formulary_herbs (labels that are not an
--    action, like "Vehicle" or a sentence, stay NULL).
-- 2. Option (a): when the book gives a herb its own entry under an action, and the DB does not yet record
--    that herb + action + body system, add a herb_primary_actions row tagged Bellebuono (no note; the text
--    stays on the formulary row). Herbs only named in passing (is_mention) never create action rows.

SET search_path TO herbal, public;

ALTER TABLE herbal.disorder_formulary_herbs    ADD COLUMN IF NOT EXISTS primary_action_id integer REFERENCES herbal.primary_actions(id);
ALTER TABLE herbal.body_system_formulary_herbs ADD COLUMN IF NOT EXISTS primary_action_id integer REFERENCES herbal.primary_actions(id);
CREATE INDEX IF NOT EXISTS disorder_formulary_herbs_action_idx    ON herbal.disorder_formulary_herbs (primary_action_id);
CREATE INDEX IF NOT EXISTS body_system_formulary_herbs_action_idx ON herbal.body_system_formulary_herbs (primary_action_id);

DROP TABLE IF EXISTS formulary_label_actions;
CREATE TEMP TABLE formulary_label_actions (group_label text PRIMARY KEY, action_name text NOT NULL);
INSERT INTO formulary_label_actions (group_label, action_name) VALUES
  ('adaptogen', 'Adaptogen'), ('adaptogens', 'Adaptogen'), ('Adaptogens', 'Adaptogen'), ('Adaptogens (strongest)', 'Adaptogen'),
  ('Alterative', 'Alterative'),
  ('Analgesic', 'Analgesic'), ('Anodynes', 'Analgesic'),
  ('anti-inflammatories', 'Anti-Inflammatory'), ('Anti-inflammatories', 'Anti-Inflammatory'),
  ('Anti-inflammatory', 'Anti-Inflammatory'), ('Anti-Inflammatory', 'Anti-Inflammatory'),
  ('Antibacterial', 'Antibacterial'), ('Bacteria and Antibacterial Herbs', 'Antibacterial'),
  ('Antibacterial, Antifungal', 'Antimicrobial'),
  ('antidepressant', 'Antidepressant'),
  ('Antilithic', 'Antilithic'),
  ('antimicrobial', 'Antimicrobial'), ('Antimicrobial', 'Antimicrobial'),
  ('Antispasmodic', 'Antispasmodic'), ('Antispasmodics', 'Antispasmodic'),
  ('Antiviral', 'Antiviral'),
  ('Astringent', 'Astringent'), ('Astringents', 'Astringent'), ('Mild astringents', 'Astringent'),
  ('Medium astringents', 'Astringent'), ('Astringent and Anti-Catarrhal', 'Astringent'),
  ('Strong astringents (Strong astringents should be used with caution and only in extreme situations.)', 'Astringent'),
  ('Bitters', 'Bitter'),
  ('cardiotonics', 'Cardiotonic'), ('Safe and common cardiotonics include', 'Cardiotonic'),
  ('carminatives', 'Carminative'),
  ('Common antiparasitic herbs include', 'Anthelmintic'),
  ('Demulcent', 'Demulcent'), ('Demulcents and Anti-Inflammatories', 'Demulcent'),
  ('Diuretic', 'Diuretic'),
  ('Emollient', 'Emollient'),
  ('Fungi and Antifungal Herbs', 'Antifungal'),
  ('hepatic', 'Hepatic'), ('Hepatic Herbs', 'Hepatic'),
  ('Nervine Tonic', 'Nervine Tonic'), ('nervine tonics', 'Nervine Tonic'), ('Nervine tonics', 'Nervine Tonic'),
  ('Nervine Tonics', 'Nervine Tonic'), ('Nervine Tonics (mildest)', 'Nervine Tonic'),
  ('Anxiolytics and nervine tonics', 'Nervine Tonic'),
  ('Sedatives', 'Sedative'),
  ('Uterine tonics', 'Uterine Tonic'),
  ('vasodilators', 'Peripheral Vasodilator'),
  ('Vulneraries', 'Vulnerary'),
  ('Warming Herbs', 'Circulatory Stimulant'), ('Warming and Stimulant', 'Circulatory Stimulant'),
  ('warming/stimulating', 'Circulatory Stimulant'),
  ('Warming herbs and spices may help improve circulation. These include', 'Circulatory Stimulant'),
  ('respiratory tonics', 'Pulmonary Tonic'),
  ('Hormone modulators', 'Hormonal Normalizer'),
  ('Mineral-rich herbs', 'Nutritive'), ('nourishing', 'Nutritive');

UPDATE herbal.disorder_formulary_herbs f
SET primary_action_id = pa.id
FROM formulary_label_actions m
JOIN herbal.primary_actions pa ON pa.name = m.action_name
WHERE f.group_label = m.group_label AND f.primary_action_id IS NULL;

UPDATE herbal.body_system_formulary_herbs f
SET primary_action_id = pa.id
FROM formulary_label_actions m
JOIN herbal.primary_actions pa ON pa.name = m.action_name
WHERE f.group_label = m.group_label AND f.primary_action_id IS NULL;

-- Option (a): action rows for herbs the book gives their own entry under an action
INSERT INTO herbal.herb_primary_actions (herb_id, primary_action_id, body_system_id, source_id)
SELECT DISTINCT f.herb_id, f.primary_action_id, d.body_system_id, f.source_id
FROM herbal.disorder_formulary_herbs f
JOIN herbal.disorders d ON d.id = f.disorder_id
WHERE f.primary_action_id IS NOT NULL AND NOT f.is_mention AND d.body_system_id IS NOT NULL
ON CONFLICT (herb_id, primary_action_id, body_system_id) DO NOTHING;

INSERT INTO herbal.herb_primary_actions (herb_id, primary_action_id, body_system_id, source_id)
SELECT DISTINCT f.herb_id, f.primary_action_id, f.body_system_id, f.source_id
FROM herbal.body_system_formulary_herbs f
WHERE f.primary_action_id IS NOT NULL AND NOT f.is_mention
ON CONFLICT (herb_id, primary_action_id, body_system_id) DO NOTHING;
