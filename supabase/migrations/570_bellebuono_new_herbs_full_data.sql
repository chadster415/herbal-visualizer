-- Migration 570: Full herb data for the 8 herbs created bare in migration 562 (Bellebuono formulary)
--
-- Wild Sarsaparilla (Aralia nudicaulis, root), Mastic (Pistacia lentiscus, resin), Pygeum (Prunus africana, bark),
-- Cubeb (Piper cubeba, fruit), Griffonia (Griffonia simplicifolia, seed), Butcher's Broom (Ruscus aculeatus, rhizome),
-- Jewelweed (Impatiens capensis, aerial parts), Soy (Glycine max, seed).
--
-- Reference checks (all five books):
--   MM Materia Medica:   Aralia nudicaulis, Cubeba, Impatiens, Pygeum africanum, Ruscus aculeatus found
--                        (SYNONYM_MAP updated, lib/mm-materia-medica.ts regenerated); Mastic, Griffonia, Soy absent
--   Stockley's:          Butcher's broom p.104 and Pygeum p.339 (no interactions found); Soya pp.365-368
--                        (levothyroxine, MAOIs, warfarin, caffeine); images in public/contraindications/
--   Easley:              Butcher's Broom (cooling, drying, slightly constricting; 1 ml) and Pygeum (cooling; 1-2 ml)
--   Hoffmann:            none of the 8
--   Tilgner:             Butcher's broom (1:5 dry, 10-50 drops)
-- Energetics: Easley values are confirmed; Bellebuono lists Wild Sarsaparilla among warming circulatory herbs
-- (confirmed); everything else follows the infer-energetics / infer-taste rules and is flagged inferred.
-- Wild Sarsaparilla already has Circulatory Stimulant / Cardiovascular from migration 569 (Bellebuono).

SET search_path TO herbal, public;

-- ---------------------------------------------------------------------------
-- 1. Synonyms, energetics, taste
-- ---------------------------------------------------------------------------
UPDATE herbal.herbs h
SET synonyms = v.synonyms
FROM (VALUES
  ('Aralia nudicaulis',       'root',         ARRAY['American Sarsaparilla', 'Small Spikenard', 'Rabbit Root', 'Shot Bush', 'False Sarsaparilla', 'Wild Licorice']),
  ('Pistacia lentiscus',      'resin',        ARRAY['Mastic Gum', 'Gum Mastic', 'Mastiha', 'Chios Mastic', 'Lentisk', 'Mastic Tree']),
  ('Prunus africana',         'bark',         ARRAY['Pygeum africanum', 'African Plum', 'African Cherry', 'African Prune', 'Red Stinkwood']),
  ('Piper cubeba',            'fruit',        ARRAY['Cubeb Pepper', 'Cubebs', 'Cubeba', 'Java Pepper', 'Tailed Pepper', 'Kabab Chini']),
  ('Griffonia simplicifolia', 'seed',         ARRAY['Griffonia Seed', 'Griffonia Bean', '5-HTP', 'Bandeiraea simplicifolia']),
  ('Ruscus aculeatus',        'rhizome',      ARRAY['Knee Holly', 'Box Holly', 'Kneeholm', 'Pettigree', 'Sweet Broom', 'Ruscus']),
  ('Impatiens capensis',      'aerial parts', ARRAY['Spotted Touch-Me-Not', 'Touch-Me-Not', 'Orange Jewelweed', 'Spotted Jewelweed', 'Orange Balsam', 'Impatiens biflora']),
  ('Glycine max',             'seed',         ARRAY['Soya', 'Soybean', 'Soya Bean', 'Edamame', 'Glycine soja'])
) AS v(latin, part, synonyms)
WHERE h.latin_name = v.latin AND h.plant_part = v.part AND h.synonyms = '{}';

-- Confirmed (source) energetics
UPDATE herbal.herbs SET temperature = 'warming', temperature_inferred = false           -- Bellebuono: warming circulatory herb
WHERE latin_name = 'Aralia nudicaulis' AND plant_part = 'root';
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false,           -- Easley: cooling, drying, slightly constricting
                        moisture = 'drying', moisture_inferred = false,
                        tone = 'toning', tone_inferred = false
WHERE latin_name = 'Ruscus aculeatus' AND plant_part = 'rhizome';
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false,           -- Easley: cooling
                        moisture = 'moistening', moisture_inferred = true                -- beta-sitosterol major, no volatile terpenoids
WHERE latin_name = 'Prunus africana' AND plant_part = 'bark';

-- Inferred energetics and taste
UPDATE herbal.herbs SET temperature = 'warming', temperature_inferred = true,            -- resin + 3 volatile terpenoid categories
                        moisture = 'drying', moisture_inferred = true,                   -- monoterpenes (alpha-pinene, myrcene)
                        taste = 'pungent', taste_inferred = true
WHERE latin_name = 'Pistacia lentiscus' AND plant_part = 'resin';
UPDATE herbal.herbs SET temperature = 'warming', temperature_inferred = true,            -- sabinene, terpinen-4-ol, cubebene, caryophyllene
                        moisture = 'drying', moisture_inferred = true,
                        taste = 'pungent', taste_inferred = true
WHERE latin_name = 'Piper cubeba' AND plant_part = 'fruit';
UPDATE herbal.herbs SET moisture = 'moistening', moisture_inferred = true                -- isoflavone-dominant: neutral / moistening
WHERE latin_name = 'Glycine max' AND plant_part = 'seed';
-- Griffonia, Jewelweed: no constituent rule fires; energetics and taste left unset.

-- ---------------------------------------------------------------------------
-- 2. Contraindications
-- ---------------------------------------------------------------------------
UPDATE herbal.herbs h
SET contraindications = v.ci, contraindications_source = v.src
FROM (VALUES
  ('Aralia nudicaulis', 'root',
   'No well-documented contraindications. Not to be confused with sarsaparilla (Smilax spp.). Avoid in pregnancy and lactation for lack of safety data.',
   'general herbal literature'),
  ('Pistacia lentiscus', 'resin',
   'Avoid in clients with nut allergies (pistachio family, Anacardiaceae). Long-term effects in humans have not been well studied; for peptic or gastric ulcer, use capsules for up to four weeks.',
   'Bellebuono'),
  ('Prunus africana', 'bark',
   'No known warnings (Easley); no interactions found (Stockley''s). Mild gastrointestinal upset is occasionally reported. Have prostate cancer ruled out before self-treating urinary symptoms as BPH. Wild bark is overharvested (CITES Appendix II): choose cultivated or certified-sustainable sources.',
   'Easley / Stockley''s'),
  ('Piper cubeba', 'fruit',
   'MM limits internal use to about a week at a time. Large doses irritate the gastrointestinal and urinary tracts; avoid in acute kidney inflammation. Avoid in pregnancy.',
   'MM / general herbal literature'),
  ('Griffonia simplicifolia', 'seed',
   'Source of 5-HTP: do not combine with SSRIs, SNRIs, MAOIs, triptans, tramadol, St. John''s wort or other serotonergic agents (risk of serotonin syndrome). Use caution with carbidopa. Nausea and gastrointestinal upset are common at higher doses. Avoid in pregnancy and lactation. Historic eosinophilia-myalgia cases were linked to contaminated products; use reputable sources.',
   'general herbal literature'),
  ('Ruscus aculeatus', 'rhizome',
   'No known warnings (Easley); no interactions found (Stockley''s). Acts as a vasoconstrictor and may raise blood pressure slightly; use caution in hypertension. May contain heart-affecting glycosides (Bellebuono). Occasional nausea or gastrointestinal upset.',
   'Easley / Stockley''s / Bellebuono'),
  ('Impatiens capensis', 'aerial parts',
   'Used topically (fresh juice, fresh plant tincture). Internal use is not advised: the plant contains oxalates and larger amounts are emetic and cathartic.',
   'MM / general herbal literature'),
  ('Glycine max', 'seed',
   'Soya products may reduce levothyroxine absorption and raise the required dose; separate doses and keep soy intake consistent. Fermented soya (soy sauce, aged tofu, fermented bean paste) can be high in tyramine: avoid with MAOIs (hypertensive crisis). Natto, soy milk and soy protein can reduce the effect of warfarin and related anticoagulants (vitamin K). Soya formula may increase caffeine clearance in infants. Isoflavones: see Stockley''s Isoflavones entry for tamoxifen, paclitaxel and theophylline.',
   'Stockley''s')
) AS v(latin, part, ci, src)
WHERE h.latin_name = v.latin AND h.plant_part = v.part;

-- ---------------------------------------------------------------------------
-- 3. Primary actions by body system
-- ---------------------------------------------------------------------------
INSERT INTO herbal.herb_primary_actions (herb_id, primary_action_id, body_system_id, body_system_note, relative_strength)
SELECT h.id, pa.id, b.id, v.note, v.strength::herbal.strength_level
FROM (VALUES
  -- Wild Sarsaparilla
  ('Aralia nudicaulis', 'root', 'Adaptogen', 'Nervous', 'mild',
   'Gentle ginseng-family tonic for fatigue, stamina and endurance; a "yang" energizing effect much milder than black tea and without caffeine (Bellebuono).'),
  ('Aralia nudicaulis', 'root', 'Nootropic', 'Nervous', 'mild',
   'Tier 3 or 4 herb for mental acuity and mental fog, especially as a tincture (Bellebuono).'),
  ('Aralia nudicaulis', 'root', 'Alterative', 'Skin', 'mild',
   'Traditional Eclectic and Indigenous "blood purifier" for chronic skin eruptions and rheumatic complaints.'),
  ('Aralia nudicaulis', 'root', 'Expectorant', 'Respiratory - Lower', 'mild',
   'Traditional remedy for coughs and chest colds, often as a cold infusion or syrup.'),
  ('Aralia nudicaulis', 'root', 'Diaphoretic', 'All', 'mild',
   'Warming, mildly diaphoretic; used in traditional practice at the onset of colds.'),
  -- Mastic
  ('Pistacia lentiscus', 'resin', 'Antibacterial', 'Digestive', 'moderate',
   'Active against Helicobacter pylori; relieves symptoms of peptic and gastric ulcer (Bellebuono tier 2 specific).'),
  ('Pistacia lentiscus', 'resin', 'Carminative', 'Digestive', 'mild',
   'The resin has long been chewed to ease stomachache and dyspepsia.'),
  ('Pistacia lentiscus', 'resin', 'Anticariogenic', 'Digestive', 'mild',
   'Mastic chewing gum reduces Streptococcus mutans and plaque; traditional Mediterranean oral hygiene.'),
  ('Pistacia lentiscus', 'resin', 'Hypolipidemic', 'Cardiovascular', 'mild',
   'Reduces cholesterol build-up; Bellebuono uses it for elevated cholesterol and arteriosclerosis.'),
  ('Pistacia lentiscus', 'resin', 'Hypotensive', 'Cardiovascular', 'mild',
   'Traditionally used to lower high blood pressure; a Bellebuono tier 1 option for hypertension alongside garlic.'),
  -- Pygeum
  ('Prunus africana', 'bark', 'Prostate Tonic', 'Reproductive - Male', 'strong',
   'Benign prostatic hyperplasia: improves urine flow, nocturia and residual volume in clinical studies; Bellebuono places it in all four tiers for BPH.'),
  ('Prunus africana', 'bark', 'Anti-Inflammatory', 'Reproductive - Male', 'moderate',
   'Anti-inflammatory specific to the genitourinary tract (Bellebuono, Easley); phytosterols and pentacyclic triterpenes reduce prostatic inflammation and oedema.'),
  ('Prunus africana', 'bark', 'Urinary System Tonic', 'Urinary', 'moderate',
   'Improves bladder function and urinary incontinence associated with BPH (Bellebuono).'),
  ('Prunus africana', 'bark', 'Diuretic', 'Urinary', 'mild',
   'Mild diuretic (Easley); usually combined with other urinary herbs.'),
  -- Cubeb
  ('Piper cubeba', 'fruit', 'Carminative', 'Digestive', 'moderate',
   'Aromatic for digestive complaints, gas and dyspepsia (Bellebuono).'),
  ('Piper cubeba', 'fruit', 'Stimulating Expectorant', 'Respiratory - Lower', 'moderate',
   'Warming aromatic for bronchial ailments with excess mucus (Bellebuono).'),
  ('Piper cubeba', 'fruit', 'Antimicrobial', 'Urinary', 'moderate',
   'Historic urinary antiseptic (cystitis, urethritis, gonorrhea); volatile oil is excreted in the urine. Short-term use only.'),
  ('Piper cubeba', 'fruit', 'Nootropic', 'Nervous', 'mild',
   'Used as an aromatic for poor memory; Bellebuono suggests it for dementia alongside gotu kola and hawthorn.'),
  -- Griffonia
  ('Griffonia simplicifolia', 'seed', 'Antidepressant', 'Nervous', 'moderate',
   'Seeds yield 5-HTP, the direct precursor of serotonin; studied for depression (Bellebuono).'),
  ('Griffonia simplicifolia', 'seed', 'Hypnotic', 'Nervous', 'mild',
   '5-HTP feeds serotonin and melatonin synthesis; used for sleep onset and quality.'),
  ('Griffonia simplicifolia', 'seed', 'Nervine Tonic', 'Nervous', 'mild',
   'Studied for activity against Parkinson''s disease as well as depression (Bellebuono); used as a standardized extract rather than the crude seed.'),
  -- Butcher's Broom
  ('Ruscus aculeatus', 'rhizome', 'Tonic', 'Cardiovascular', 'strong',
   'Vascular tonic (venotonic) for chronic venous insufficiency, varicose veins, phlebitis and hemorrhoids (Easley, Stockley''s); tones arteries and veins.'),
  ('Ruscus aculeatus', 'rhizome', 'Astringent', 'Cardiovascular', 'moderate',
   'Slightly constricting (Easley); ruscogenins reduce capillary permeability and venous pooling. Applied as a fomentation or compress for bruises and hemorrhoids.'),
  ('Ruscus aculeatus', 'rhizome', 'Anti-Inflammatory', 'Cardiovascular', 'moderate',
   'Reported anti-inflammatory and reduces vascular permeability (Stockley''s); used for leg swelling and heaviness.'),
  ('Ruscus aculeatus', 'rhizome', 'Hypertensive', 'Cardiovascular', 'mild',
   'One of the few herbal vasoconstrictors (Hoffmann via Bellebuono); may raise blood pressure slightly. Considered for hypotension and poor venous return.'),
  -- Jewelweed
  ('Impatiens capensis', 'aerial parts', 'Antipruritic', 'Skin', 'strong',
   'Juicy stalk rubbed directly on itchy skin (Bellebuono); classic folk remedy for poison ivy, nettle sting and insect bites.'),
  ('Impatiens capensis', 'aerial parts', 'Anti-Inflammatory', 'Skin', 'moderate',
   'Fresh juice or fresh plant tincture calms contact dermatitis and rashes (MM: topical use).'),
  ('Impatiens capensis', 'aerial parts', 'Antifungal', 'Skin', 'mild',
   'Naphthoquinones (2-methoxy-1,4-naphthoquinone, lawsone) are antifungal; traditional topical use for athlete''s foot and ringworm.'),
  -- Soy
  ('Glycine max', 'seed', 'Hormonal Normalizer', 'Reproductive - Female', 'mild',
   'Estrogenic: isoflavones (genistein, daidzein) are phytoestrogens, believed partly responsible for milder menopausal symptoms in soy-eating populations (Bellebuono, Stockley''s).'),
  ('Glycine max', 'seed', 'Hypolipidemic', 'Cardiovascular', 'mild',
   'Soya protein gives a small, consistent reduction in blood lipids in clinical studies, probably independent of isoflavone content (Stockley''s).'),
  ('Glycine max', 'seed', 'Nutritive', 'All', 'moderate',
   'High-protein food bean (tofu, soy milk, tempeh, miso); also used for postmenopausal bone health.')
) AS v(latin, part, action, system, strength, note)
JOIN herbal.herbs h ON h.latin_name = v.latin AND h.plant_part = v.part
JOIN herbal.primary_actions pa ON pa.name = v.action
JOIN herbal.body_systems b ON b.name = v.system
ON CONFLICT (herb_id, primary_action_id, body_system_id) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 4. General constituents
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  PERFORM herbal.ensure_constituent('masticadienoic acid', 'tirucallane triterpenoid acid',
    'Acidic triterpene of mastic resin; principal fraction responsible for anti-Helicobacter pylori activity.');
  PERFORM herbal.ensure_constituent('isomasticadienoic acid', 'tirucallane triterpenoid acid',
    'Isomer of masticadienoic acid in mastic resin; contributes to antibacterial activity against Helicobacter pylori.');
  PERFORM herbal.ensure_constituent('oleanonic acid', 'pentacyclic triterpenoid',
    'Oleanane triterpene ketone-acid; antibacterial and anti-inflammatory.');
  PERFORM herbal.ensure_constituent('beta-sitostenone', 'phytosterol',
    'Oxidized phytosterol (sitost-4-en-3-one); contributes to anti-inflammatory and antiproliferative effects on prostate tissue.');
  PERFORM herbal.ensure_constituent('n-docosanol', 'fatty alcohol',
    'Long-chain fatty alcohol, present as ferulic esters; lowers prostatic cholesterol and testosterone uptake in animal studies.');
  PERFORM herbal.ensure_constituent('cubebin', 'dibenzylbutyrolactone lignan',
    'Characteristic lignan of cubeb; anti-inflammatory, analgesic and antimicrobial; inhibits several CYP enzymes in vitro.');
  PERFORM herbal.ensure_constituent('hinokinin', 'dibenzylbutyrolactone lignan',
    'Lignan with anti-inflammatory, antimicrobial and antitrypanosomal activity.');
  PERFORM herbal.ensure_constituent('alpha-cubebene', 'sesquiterpene',
    'Tricyclic sesquiterpene hydrocarbon of cubeb oil; anti-inflammatory and antimicrobial.');
  PERFORM herbal.ensure_constituent('5-hydroxytryptophan', 'amino acid',
    'Direct metabolic precursor of serotonin and melatonin; crosses the blood-brain barrier, raising central serotonin.');
  PERFORM herbal.ensure_constituent('ruscogenin', 'steroidal saponin aglycone',
    'Spirostanol sapogenin (1-beta-hydroxydiosgenin); venotonic, reduces capillary permeability and inflammation.');
  PERFORM herbal.ensure_constituent('neoruscogenin', 'steroidal saponin aglycone',
    'Spirostanol sapogenin paired with ruscogenin; venoconstrictive alpha-adrenergic activity.');
  PERFORM herbal.ensure_constituent('2-methoxy-1,4-naphthoquinone', 'naphthoquinone',
    'Naphthoquinone with antipruritic, anti-inflammatory and antifungal activity.');
  PERFORM herbal.ensure_constituent('lawsone', 'naphthoquinone',
    '2-hydroxy-1,4-naphthoquinone; antifungal and antimicrobial; binds skin proteins (the dye in henna).');
  PERFORM herbal.ensure_constituent('glycitein', 'isoflavone',
    'Minor soy isoflavone; weak estrogen receptor agonist.');
  PERFORM herbal.ensure_constituent('coumestrol', 'coumestan',
    'Potent phytoestrogen concentrated in legume sprouts; estrogen receptor agonist.');
END $$;

INSERT INTO herbal.herb_constituents (herb_id, constituent_id, concentration_level, notes, sort_order, needs_review)
SELECT h.id, c.id, v.lvl::herbal.concentration_level, v.notes, v.sort_order, v.review
FROM (VALUES
  -- Wild Sarsaparilla (root)
  ('Aralia nudicaulis', 'root', 'falcarinol',            'major',    10, 'Polyacetylene isolated from the root; antimycobacterial activity.', false),
  ('Aralia nudicaulis', 'root', 'falcarindiol',          'major',    20, 'Root polyacetylene alongside falcarinol; antimycobacterial and anti-inflammatory.', false),
  ('Aralia nudicaulis', 'root', 'polyacetylenes',        'moderate', 30, NULL, false),
  ('Aralia nudicaulis', 'root', 'triterpenoid saponins', 'moderate', 40, 'Oleanane-type saponins typical of Aralia; ginseng-family tonic activity.', true),
  ('Aralia nudicaulis', 'root', 'beta-sitosterol',       'minor',    50, NULL, true),
  ('Aralia nudicaulis', 'root', 'tannins',               'minor',    60, NULL, true),
  -- Mastic (resin)
  ('Pistacia lentiscus', 'resin', 'resins',                 'primary',  10, 'The whole drug is an oleoresin exuded from the bark (Chios mastic).', false),
  ('Pistacia lentiscus', 'resin', 'masticadienoic acid',    'major',    20, 'Main acidic triterpene; the anti-Helicobacter pylori fraction.', false),
  ('Pistacia lentiscus', 'resin', 'isomasticadienoic acid', 'major',    30, NULL, false),
  ('Pistacia lentiscus', 'resin', 'alpha-pinene',           'major',    40, 'Dominant monoterpene of mastic oil (often 60-80%).', false),
  ('Pistacia lentiscus', 'resin', 'oleanonic acid',         'moderate', 50, NULL, false),
  ('Pistacia lentiscus', 'resin', 'myrcene',                'moderate', 60, 'Second monoterpene of the oil; also present as an insoluble poly-beta-myrcene polymer.', false),
  ('Pistacia lentiscus', 'resin', 'beta-pinene',            'minor',    70, NULL, false),
  ('Pistacia lentiscus', 'resin', 'limonene',               'minor',    80, NULL, false),
  ('Pistacia lentiscus', 'resin', 'beta-caryophyllene',     'minor',    90, NULL, false),
  ('Pistacia lentiscus', 'resin', 'linalool',               'trace',   100, NULL, false),
  -- Pygeum (bark) - Stockley's: phytosterols incl. beta-sitosterol and beta-sitostenone, triterpenes based on oleanolic and ursolic acids, ferulic esters
  ('Prunus africana', 'bark', 'beta-sitosterol',  'major',    10, 'Principal phytosterol; anti-inflammatory and antiproliferative in prostate tissue.', false),
  ('Prunus africana', 'bark', 'beta-sitostenone', 'moderate', 20, NULL, false),
  ('Prunus africana', 'bark', 'ursolic acid',     'moderate', 30, 'Pentacyclic triterpene; reduces prostatic oedema.', false),
  ('Prunus africana', 'bark', 'oleanolic acid',   'moderate', 40, NULL, false),
  ('Prunus africana', 'bark', 'ferulic acid',     'minor',    50, 'Present as esters of long-chain fatty alcohols (n-docosyl and n-tetracosyl ferulate).', false),
  ('Prunus africana', 'bark', 'n-docosanol',      'minor',    60, 'Bound as n-docosyl ferulate.', false),
  ('Prunus africana', 'bark', 'campesterol',      'minor',    70, NULL, true),
  ('Prunus africana', 'bark', 'tannins',          'minor',    80, NULL, true),
  -- Cubeb (unripe fruit)
  ('Piper cubeba', 'fruit', 'cubebin',            'primary', 10, 'Defining lignan of cubeb berries.', false),
  ('Piper cubeba', 'fruit', 'sabinene',           'major',   20, 'Leading monoterpene of the volatile oil (10-20% of the fruit).', false),
  ('Piper cubeba', 'fruit', 'alpha-cubebene',     'major',   30, 'Sesquiterpene named for the plant.', false),
  ('Piper cubeba', 'fruit', 'terpinen-4-ol',      'moderate', 40, NULL, false),
  ('Piper cubeba', 'fruit', 'beta-caryophyllene', 'moderate', 50, NULL, false),
  ('Piper cubeba', 'fruit', 'hinokinin',          'moderate', 60, NULL, false),
  ('Piper cubeba', 'fruit', 'limonene',           'minor',   70, NULL, false),
  ('Piper cubeba', 'fruit', 'alpha-pinene',       'minor',   80, NULL, false),
  -- Griffonia (seed)
  ('Griffonia simplicifolia', 'seed', '5-hydroxytryptophan', 'primary', 10, 'Seeds contain roughly 6-20% 5-HTP by weight; the commercial source of 5-HTP.', false),
  ('Griffonia simplicifolia', 'seed', 'linoleic acid',       'minor',   20, 'Seed fixed oil.', true),
  ('Griffonia simplicifolia', 'seed', 'oleic acid',          'minor',   30, 'Seed fixed oil.', true),
  -- Butcher's Broom (rhizome) - Stockley's: saponins based on ruscogenin and neoruscogenin
  ('Ruscus aculeatus', 'rhizome', 'ruscogenin',         'primary',  10, 'Extracts are standardised to at least 1% total sapogenins expressed as ruscogenins (Ph Eur).', false),
  ('Ruscus aculeatus', 'rhizome', 'neoruscogenin',      'major',    20, NULL, false),
  ('Ruscus aculeatus', 'rhizome', 'steroidal saponins', 'major',    30, 'Ruscine, ruscoside and the aculeosides of the root.', false),
  ('Ruscus aculeatus', 'rhizome', 'beta-sitosterol',    'minor',    40, NULL, true),
  ('Ruscus aculeatus', 'rhizome', 'stigmasterol',       'minor',    50, NULL, true),
  -- Jewelweed (aerial parts)
  ('Impatiens capensis', 'aerial parts', '2-methoxy-1,4-naphthoquinone', 'major',    10, 'Main antipruritic and antifungal naphthoquinone of Impatiens.', false),
  ('Impatiens capensis', 'aerial parts', 'lawsone',                      'moderate', 20, NULL, false),
  ('Impatiens capensis', 'aerial parts', 'kaempferol',                   'minor',    30, NULL, true),
  ('Impatiens capensis', 'aerial parts', 'quercetin',                    'minor',    40, NULL, true),
  -- Soy (seed) - Stockley's: isoflavones mainly genistein and daidzein, coumestans, phytosterols; oil rich in linoleic and linolenic acids
  ('Glycine max', 'seed', 'isoflavones',           'major',    10, 'Present mainly as glycosides; aglycones dominate only in fermented products.', false),
  ('Glycine max', 'seed', 'genistein',             'major',    20, NULL, false),
  ('Glycine max', 'seed', 'daidzein',              'major',    30, NULL, false),
  ('Glycine max', 'seed', 'linoleic acid',         'major',    40, 'Main fatty acid of soya oil.', false),
  ('Glycine max', 'seed', 'glycitein',             'minor',    50, NULL, false),
  ('Glycine max', 'seed', 'alpha-linolenic acid',  'minor',    60, NULL, false),
  ('Glycine max', 'seed', 'oleic acid',            'minor',    70, NULL, false),
  ('Glycine max', 'seed', 'phytosterols',          'minor',    80, NULL, false),
  ('Glycine max', 'seed', 'triterpenoid saponins', 'minor',    90, 'Soyasaponins.', false),
  ('Glycine max', 'seed', 'coumestrol',            'trace',   100, 'Mainly in the sprouts (Stockley''s).', false)
) AS v(latin, part, constituent, lvl, sort_order, notes, review)
JOIN herbal.herbs h ON h.latin_name = v.latin AND h.plant_part = v.part
JOIN herbal.constituents c ON c.name = v.constituent
ON CONFLICT (herb_id, constituent_id) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 5. Menstruum (all 11 args, per set_menstruum overload rule)
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  PERFORM herbal.set_menstruum('Aralia nudicaulis', 50::INTEGER, 60::INTEGER, NULL::INTEGER, NULL::INTEGER, true,
    '50–60% alcohol or cold infusion',
    'MM: tincture 1:5 in 60% alcohol, 15-30 drops, or cold infusion 2-4 oz, both to 3x a day. Polyacetylenes need alcohol; saponins extract in moderate alcohol or water.',
    false, false, false);
  PERFORM herbal.set_menstruum('Pistacia lentiscus', 80::INTEGER, 95::INTEGER, NULL::INTEGER, NULL::INTEGER, false,
    '80–95% alcohol or powder (capsules)',
    'Oleoresin: triterpenoid acids and volatile oil need high alcohol; water is ineffective. Usually taken as powdered resin in capsules or chewed as gum.',
    false, true, false);
  PERFORM herbal.set_menstruum('Prunus africana', 50::INTEGER, 70::INTEGER, NULL::INTEGER, NULL::INTEGER, false,
    '50–70% alcohol or powder (capsules)',
    'Easley: dried bark 1:5 in 50% alcohol, 1-2 ml 3x daily; MM: 2-6 g a day as powder in capsules or honey pills. Phytosterols and pentacyclic triterpenes favour the upper alcohol range.',
    false, true, false);
  PERFORM herbal.set_menstruum('Piper cubeba', 70::INTEGER, 80::INTEGER, NULL::INTEGER, NULL::INTEGER, false,
    '70–80% alcohol',
    'MM: unripe fruit tincture 1:5 in 80% alcohol, 10-30 drops, or capsules #00, 1-3, to 3x a day for up to a week. Volatile oil and lignans (cubebin) are lipophilic.',
    false, true, false);
  PERFORM herbal.set_menstruum('Griffonia simplicifolia', NULL::INTEGER, NULL::INTEGER, NULL::INTEGER, NULL::INTEGER, false,
    'standardized extract (capsules)',
    'Used almost entirely as a standardized 5-HTP seed extract in capsules; the crude seed is not a traditional preparation.',
    true, true, false);
  PERFORM herbal.set_menstruum('Ruscus aculeatus', 50::INTEGER, 60::INTEGER, NULL::INTEGER, NULL::INTEGER, true,
    '50–60% alcohol or decoction',
    'Easley: dried 1:5 in 60% alcohol, 1 ml 1-3x daily, or standard decoction 2-4 oz; MM: fresh tincture 1:2, 30-60 drops 3x a day; Tilgner: 1:5 dry, 10-50 drops. Steroidal saponins extract well in moderate alcohol.',
    false, true, false);
  PERFORM herbal.set_menstruum('Impatiens capensis', NULL::INTEGER, NULL::INTEGER, NULL::INTEGER, NULL::INTEGER, true,
    'fresh juice or fresh plant tincture (1:2)',
    'MM: fresh juice for topical use or fresh plant tincture 1:2, both as needed. Activity is lost on drying; the juice is often frozen as ice cubes for later use.',
    true, false, false);
  PERFORM herbal.set_menstruum('Glycine max', 50::INTEGER, 70::INTEGER, NULL::INTEGER, NULL::INTEGER, true,
    'as food, or 50–70% alcohol',
    'Taken mainly as food (tofu, soy milk, tempeh, miso). Isoflavones extract best in 50-70% alcohol; fermentation converts glycosides to the active aglycones.',
    true, true, false);
END $$;
