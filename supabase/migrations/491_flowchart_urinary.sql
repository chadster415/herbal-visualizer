-- 491: Urinary Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on the urinary system (mainly C26 Urinary I, C28 Urinary 2,
--     C36 Constitution, C60 AMAB Health, C20 First Aid, Herbal Heart Health)
--   - Urinary disorders: Cystitis, Urinary Calculus, Frequency, Dysuria, Hematuria, Edema,
--     Enuresis, Urethritis; plus Prostatitis and Genitourinary Infections (Immune),
--     Benign Prostatic Hypertrophy (Reproductive - Male), Gout (Musculoskeletal)
--     (notes, actions indicated, specific remedies, prescriptions)
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added. Gravel root carries the pyrrolizidine caution from its
-- root entry's herb profile wherever it appears. Life root is left out. See the review notes.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'urinary-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Urinary Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Urinary System materials',
    'A draft built from everything the app holds about the urinary system: class note snippets (mainly Urinary I and II) and the Urinary disorder entries, plus prostatitis, prostate enlargement, and gout. Tags like (C26) or (BHC Uri) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main complaint. Urinary antiseptics work because their essential oils are excreted through the kidneys straight to the site of infection (BHC Uri). For anything chronic, also walk the Kidney Support branch.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Complaint"},
      {"key": "A",      "label": "A. Bladder Infection and Irritation"},
      {"key": "B",      "label": "B. Stones, Gravel, and Gout"},
      {"key": "C",      "label": "C. Water Retention"},
      {"key": "D",      "label": "D. Prostate"},
      {"key": "E",      "label": "E. Bladder Control"},
      {"key": "F",      "label": "F. Kidney Support"}
    ]'::jsonb,
    '{
      "stop": "Caution / find the cause",
      "neutral": "General",
      "heat": "Infection and irritation",
      "stuck": "Stones and gout",
      "cold": "Water retention",
      "rhythm": "Prostate",
      "empty_heat": "Bladder control",
      "damp": "Kidney support"
    }'::jsonb,
    70
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Uri, C28'::text,
     'Read the cautions below before choosing herbs.'::text, 10),
    ('complaint', 'question', 'start', 'neutral', 'What is the main complaint?', NULL, NULL, 20),

    -- A. Bladder infection and irritation
    ('uti_q', 'question', 'A', 'heat', 'What does the bladder picture look like?', 'BHC Uri',
     '- Cystitis is inflammation of the bladder wall and lining, from bacterial infection (usually E. coli) or abrasion from microcrystals in the urine (BHC Uri)
- Antimicrobials rich in terpene essential oils are the core: the oils are excreted through the kidneys, carrying their action to the bladder (BHC Uri)', 100),
    ('cystitis_acute', 'pattern', 'A', 'heat', 'Acute Cystitis or UTI', 'BHC Uri, C20, C26',
     '- Formula: corn silk 2, bearberry 2, buchu 1; 5 ml 3x/day, with an infusion of fresh yarrow often (BHC Uri)
- Hot infusion (Annie McIntyre): marshmallow root 2, corn silk 2, couch grass 2, horsetail 2, bearberry 2, buchu 1; 1 tsp per cup, infuse 10-15 minutes, drink hot 4-5 times a day. Hot infusions can ease symptoms dramatically (BHC Uri)
- Corn silk as a cold infusion "makes the urethra slippery"; bearberry and usnea together (C20)
- Fresh yarrow can work dramatically even in stubborn cystitis; dried yarrow doesn''t match it (BHC Uri)', 110),
    ('cystitis_pain', 'pattern', 'A', 'heat', 'Painful, Spasmodic Urination', 'BHC Uri, C26, P&P',
     '- Cystitis with pain: corn silk 2, bearberry 2, black haw 1, valerian 1; 5 ml 3x/day, plus fresh yarrow infusion (BHC Uri)
- Dysuria formula: black haw, corn silk, bearberry, 1 part each; 2 tsp per cup, a cup every hour until symptoms subside (BHC Uri)', 120),
    ('irritation', 'pattern', 'A', 'heat', 'Hot, Irritated, Burning Lining', 'BHC Uri, C26',
     '- Demulcent diuretics work well, soothing and cooling the inflamed surface (BHC Uri)
- Frequency with infection: corn silk 2, bearberry 1; 2 tsp per cup, a cup every hour until symptoms subside (BHC Uri)
- Marshmallow root helps the mucosal lining and moves waste that is hot and sticky (C26)', 130),
    ('uti_recurrent', 'pattern', 'A', 'heat', 'Recurring UTIs: Prevention', 'BHC Uri, C18, C61, P&P',
     '- Unsweetened cranberry juice stops E. coli from sticking to the urinary lining (its proanthocyanidins block adhesion) (BHC Uri)
- Kidney and bladder tonics: dandelion leaf, goldenrod, cleavers, bladderwrack (C18)', 140),
    ('uti_special', 'pattern', 'A', 'heat', 'UTI in Pregnancy or Children', 'C22',
     '- Usnea is a strong antimicrobial with urinary affinity, safe in pregnancy and children (C22)', 150),
    ('hematuria', 'pattern', 'A', 'stop', 'Blood in the Urine', 'BHC Uri, P&P',
     '- Bleeding can come from where a kidney stone has cut the tissue, or from a focus of infection: find the cause (BHC Uri)
- Formula: periwinkle, shepherd''s purse, corn silk, yarrow, 1 part each; 2 tsp per cup, a cup every 2 hours (BHC Uri)
- Many diuretic plants are also astringent (BHC Uri)', 160),

    -- B. Stones, gravel, gout
    ('stones_q', 'question', 'B', 'stuck', 'Stones and gravel, or uric acid?', NULL, NULL, 200),
    ('stones', 'pattern', 'B', 'stuck', 'Kidney Stones and Gravel', 'BHC Uri, C26, P&P',
     '- Formula: stoneroot, gravel root, corn silk, wild yam, black haw, 1 part each; up to 5 ml 3x/day (BHC Uri)
- Traditional European antilithics: pellitory of the wall, hydrangea, parsley piert, couch grass, nettle, goldenrod. North American: gravel root, stoneroot, corn silk (BHC Uri)
- Calcium oxalate stones: avoid oxalate foods (spinach, rhubarb, beets, parsley, sorrel, chocolate) and limit dairy; magnesium-rich mineral water helps keep calcium dissolved (BHC Uri)
- **Gravel root contains pyrrolizidine alkaloids:** not long term, not in pregnancy or breastfeeding (herb profile)', 210),
    ('gout', 'pattern', 'B', 'stuck', 'Gout and Uric Acid', 'BHC Uri, C40, C73, HH W3, HH W4, P&P',
     '- Uric acid crystals in the joints, most often the big toe; worse with high-purine foods (liver, dried beans and peas, anchovies, gravies), meat and animal fats, and rapid weight-loss diets (BHC Uri)
- Formula: gravel root 2, couch grass 2, celery seed 2, guaiacum 1; up to 5 ml 3x/day, plus strong nettle infusion often (BHC Uri)
- Cherries, hawthorn berries, blueberries, and other dark red-blue berries lower uric acid and protect connective tissue (BHC Uri)
- Case: artichoke leaf 2, celery seed 1, pipsissewa 1, 3 ml 3x/day, with more celery, parsley, and cucumber in the diet; gout flares resolved (HH W3)', 220),

    -- C. Water retention
    ('edema_q', 'question', 'C', 'cold', 'What is behind the water retention?', 'BHC Uri',
     '- **Never treat water retention without addressing its cause:** it can come from the liver, kidneys, pregnancy, PMS, or heart failure (BHC Uri)', 300),
    ('edema', 'pattern', 'C', 'cold', 'General Fluid Retention', 'BHC Uri, C3, C26, C27, HH W1, HH W4, P&P',
     '- Dandelion leaf''s diuretic effect is comparable to furosemide, and it replaces the potassium it flushes: a net mineral gain (BHC Uri, C3)
- Formula: dandelion leaf, 2.5 ml 3x/day or 5 ml when needed, but not at night (BHC Uri)
- Gentle food-grade diuretics: dandelion leaf, nettle, parsley (HH W1)', 310),
    ('edema_lymph', 'pattern', 'C', 'cold', 'Lymphatic Congestion', 'C23, C24, C26', NULL, 320),
    ('edema_damp', 'pattern', 'C', 'cold', 'Heavy, Damp, Sluggish', 'C58, HH W4',
     '- Damp stagnation: heaviness, nausea, bloating, edema, foggy head, pale swollen tongue with toothmarks, slippery pulse. Warm and move; don''t cool (HH W4)', 330),
    ('edema_hormonal', 'pattern', 'C', 'cold', 'Hormonal Water Retention', 'C26, C71',
     '- Aldosterone, estrogen, and cortisol encourage the kidneys to hold sodium and water (C26)
- Tea of dandelion, lemon balm, nettle, and fresh ginger: less bloating and water retention (C71)', 340),

    -- D. Prostate
    ('prostate_q', 'question', 'D', 'rhythm', 'Enlargement or inflammation?', 'BHC Uri',
     '- The prostate wraps around the urethra; enlarged or inflamed, it can block the bladder outlet. Trapped urine can become infected, and back-pressure can lead to kidney infection (BHC Uri)
- For erections, hormones, and fertility, see the [[mens-health-herb-selection#concern|Men''s Health flowchart]]', 400),
    ('bph', 'pattern', 'D', 'rhythm', 'Enlarged Prostate (BPH)', 'BHC Uri, C1, C38, C60, P&P',
     '- Prostate congestion and overgrowth is almost universal in men over 60 (BHC Uri)
- DHT drives the enlargement; saw palmetto blocks 5-alpha reductase, which forms it (BHC Uri)
- Formula: saw palmetto 2, hydrangea 2, sarsaparilla 1, corn silk 1, bearberry 1; up to 5 ml 3x/day (BHC Uri)
- Sitz bath: horsetail, couch grass, bearberry, 1 part each; 2 oz per pint of boiling water (BHC Uri)
- Herbs that down-regulate 5-alpha reductase: saw palmetto, green tea, nettle root, turmeric, reishi, Panax ginseng (C60)', 410),
    ('prostatitis', 'pattern', 'D', 'rhythm', 'Prostatitis', 'BHC Uri, P&P',
     '- Formula: bearberry, buchu, echinacea, saw palmetto, corn silk, 1 part each; up to 5 ml 3x/day, plus an infusion of equal parts corn silk and yarrow through the day (BHC Uri)', 420),

    -- E. Bladder control
    ('control_q', 'question', 'E', 'empty_heat', 'What kind of control problem?', 'BHC Uri',
     '- Frequency means the bladder can''t hold as much as usual; infection, foreign bodies, stones, and tumors can all injure the bladder wall (BHC Uri)', 500),
    ('enuresis', 'pattern', 'E', 'empty_heat', 'Bedwetting in Children', 'P&P', NULL, 510),
    ('incontinence', 'pattern', 'E', 'empty_heat', 'Weak Bladder, Incontinence', 'C28, C60, P&P',
     '- Diuretics like dandelion leaf could make incontinence worse (C28)
- Case infusion for incontinence with stress: oatstraw 3, tulsi 2, lemon balm 1, hot to cold (C28)', 520),
    ('nocturia', 'pattern', 'E', 'empty_heat', 'Waking at Night to Urinate', 'BHC Uri, C69',
     '- Avoid diuretics at night (BHC Uri)
- Horsetail was swapped in for raspberry in a case tea to ease night urination (C69)', 530),
    ('irritable_bladder', 'pattern', 'E', 'empty_heat', 'Irritable, Tense Bladder', 'BHC Uri, C26',
     '- Demulcent diuretics soothe the irritated surface (BHC Uri)', 540),

    -- F. Kidney support
    ('kidney_q', 'question', 'F', 'damp', 'What kind of kidney support?', 'C36', NULL, 600),
    ('kidney_excess', 'pattern', 'F', 'damp', 'Kidney Excess: Heat and Inflammation', 'C26, C36',
     '- Diuretic coolers and metabolic coolers (C36)', 610),
    ('kidney_deficient', 'pattern', 'F', 'damp', 'Kidney Deficiency', 'C1, C24, C36, C73, HH W4',
     '- Kidney deficiency in hypertension: dizziness, fatigue, fear; yin, yang, or both can be depleted (HH W4)
- Constitutionally: improve renal blood supply, support the adrenals and hormonal stimulation, stimulate the nephrons (C36)', 620),
    ('kidney_htn', 'pattern', 'F', 'damp', 'Kidneys and High Blood Pressure', 'C18, C26, HH W4',
     '- The more hypertensive the state, the more damage to the kidneys; regulating the nervous system helps protect kidney function (C26)', 630),
    ('kidney_tonic', 'pattern', 'F', 'damp', 'General Kidney and Bladder Tonic', 'C18, C26, C27, C45',
     '- Urinary support glycerite: nettle, burdock, dandelion leaf, peppermint, to move water and remove waste (C26)', 640)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'complaint', 'Checked, continue', NULL::text, 'solid', 1),

    ('complaint', 'uti_q', 'Bladder infection or irritation', 'Burning, urgency, painful urination', 'solid', 1),
    ('complaint', 'stones_q', 'Stones, gravel, or gout', NULL, 'solid', 2),
    ('complaint', 'edema_q', 'Water retention', 'Swelling, puffiness, edema', 'solid', 3),
    ('complaint', 'prostate_q', 'Prostate', 'Weak stream, retention, pelvic discomfort', 'solid', 4),
    ('complaint', 'control_q', 'Bladder control', 'Frequency, bedwetting, incontinence, night urination', 'solid', 5),
    ('complaint', 'kidney_q', 'Kidney support', 'Long-term kidney health', 'solid', 6),

    ('uti_q', 'cystitis_acute', 'Acute infection', 'Burning, urgency, frequency, cloudy urine', 'solid', 1),
    ('uti_q', 'cystitis_pain', 'With pain and spasm', 'Painful, spasmodic urination', 'solid', 2),
    ('uti_q', 'irritation', 'Hot, irritated lining', 'Burning, scalding, frequent small amounts', 'solid', 3),
    ('uti_q', 'uti_recurrent', 'Keeps coming back', NULL, 'solid', 4),
    ('uti_q', 'uti_special', 'In pregnancy or a child', NULL, 'solid', 5),
    ('uti_q', 'hematuria', 'Blood in the urine', 'Red or brown urine', 'solid', 6),

    ('stones_q', 'stones', 'Stones or gravel', 'Kidney stones, gravel', 'solid', 1),
    ('stones_q', 'gout', 'Gout, high uric acid', 'Hot, painful joint, often the big toe', 'solid', 2),

    ('edema_q', 'edema', 'General fluid retention', NULL, 'solid', 1),
    ('edema_q', 'edema_lymph', 'Lymphatic congestion', 'Sluggish lymph, swollen glands', 'solid', 2),
    ('edema_q', 'edema_damp', 'Heavy, damp, sluggish', 'Heaviness, bloating, foggy head', 'solid', 3),
    ('edema_q', 'edema_hormonal', 'With the cycle or stress hormones', NULL, 'solid', 4),

    ('prostate_q', 'bph', 'Enlarged prostate', 'Weak stream, retention, waking at night', 'solid', 1),
    ('prostate_q', 'prostatitis', 'Inflamed or infected', NULL, 'solid', 2),

    ('control_q', 'enuresis', 'Bedwetting in a child', NULL, 'solid', 1),
    ('control_q', 'incontinence', 'Weak bladder, leaking', 'Atonic, relaxed tissues', 'solid', 2),
    ('control_q', 'nocturia', 'Waking at night to urinate', NULL, 'solid', 3),
    ('control_q', 'irritable_bladder', 'Frequent, irritable, tense', 'Frequency without infection', 'solid', 4),

    ('kidney_q', 'kidney_excess', 'Hot, inflamed', 'Kidney inflammation, kidney pain', 'solid', 1),
    ('kidney_q', 'kidney_deficient', 'Depleted, deficient', 'Fatigue, dizziness, fear, poor function', 'solid', 2),
    ('kidney_q', 'kidney_htn', 'With high blood pressure', NULL, 'solid', 3),
    ('kidney_q', 'kidney_tonic', 'General tonic', NULL, 'solid', 4),

    -- Cross-links
    ('cystitis_acute', 'uti_recurrent', 'Prevent the next one', NULL, 'dashed', 1),
    ('hematuria', 'stones', 'If a stone', NULL, 'dashed', 1),
    ('bph', 'nocturia', 'Night urination', NULL, 'dashed', 1),
    ('edema', 'kidney_tonic', 'Kidney support', NULL, 'dashed', 1),
    ('irritable_bladder', 'irritation', 'Hot lining', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('cystitis_acute', 'Arctostaphylos uva-ursi', NULL::text, 'Urinary antiseptic; in every cystitis formula (BHC Uri, C26)'::text, 1),
    ('cystitis_acute', 'Agathosma betulina', NULL, 'Buchu: antimicrobial volatile oils (BHC Uri)', 2),
    ('cystitis_acute', 'Zea mays', NULL, 'Corn silk: cools urinary inflammation; cold infusion (C20, C26)', 3),
    ('cystitis_acute', 'Achillea millefolium', NULL, 'Fresh plant infusion; urinary antiseptic (BHC Uri, C26)', 4),
    ('cystitis_acute', 'Usnea spp.', NULL, 'Urinary antiseptic; with bearberry (C20, C26)', 5),
    ('cystitis_acute', 'Juniperus communis', NULL, 'Urinary antiseptic; chronic bladder infections (C26)', 6),
    ('cystitis_acute', 'Thymus vulgaris', 'leaf', 'Urinary antiseptic (C26)', 7),
    ('cystitis_acute', 'Lavandula spp.', NULL, 'Anti-inflammatory, antimicrobial, antispasmodic (C26)', 8),
    ('cystitis_acute', 'Solidago virgaurea', NULL, 'Urinary antiseptic (C26)', 9),

    ('cystitis_pain', 'Viburnum prunifolium', NULL, 'Black haw: antispasmodic in the pain and dysuria formulas (BHC Uri)', 1),
    ('cystitis_pain', 'Valeriana officinalis', NULL, 'In the pain formula (BHC Uri)', 2),
    ('cystitis_pain', 'Piper methysticum', NULL, 'Kava: relaxing for bladder tension (C26)', 3),
    ('cystitis_pain', 'Eschscholzia californica', NULL, 'Pain relief and relaxation for the urinary system (C26)', 4),
    ('cystitis_pain', 'Salix spp.', NULL, 'Willow bark: pain relief in the urinary system (C26, P&P)', 5),
    ('cystitis_pain', 'Galium aparine', NULL, 'Scalding urination, irritable bladder (P&P)', 6),

    ('irritation', 'Althaea officinalis', NULL, 'Demulcent; hot and sticky waste (C26, BHC Uri)', 1),
    ('irritation', 'Zea mays', NULL, 'Demulcent diuretic; kidney pain, cooling (BHC Uri, C26)', 2),
    ('irritation', 'Elymus repens', NULL, 'Couch grass: demulcent diuretic (BHC Uri)', 3),
    ('irritation', 'Aloe vera', NULL, 'Cooling, bitter, astringent; best for the bladder (C26)', 4),
    ('irritation', 'Matricaria recutita', NULL, 'Top herb for urinary support (C26)', 5),

    ('uti_recurrent', 'Vaccinium macrocarpon', NULL, 'Unsweetened juice; anti-adhesion (BHC Uri, C61)', 1),
    ('uti_recurrent', 'Taraxacum officinale', 'leaf', 'Flushes out microbes and proteins (C61)', 2),
    ('uti_recurrent', 'Solidago virgaurea', NULL, 'Kidney and bladder tonic (C18)', 3),
    ('uti_recurrent', 'Galium aparine', NULL, 'Kidney and bladder tonic (C18)', 4),
    ('uti_recurrent', 'Fucus vesiculosus', NULL, 'Bladderwrack: kidney and bladder tonic (C18)', 5),
    ('uti_recurrent', 'Agathosma betulina', NULL, 'Chronic atonic urinary conditions (P&P)', 6),

    ('uti_special', 'Usnea spp.', NULL, 'Safe in pregnancy and children (C22)', 1),

    ('hematuria', 'Capsella bursa-pastoris', NULL, 'In the hematuria formula; astringent (BHC Uri)', 1),
    ('hematuria', 'Vinca major', NULL, 'Periwinkle: in the hematuria formula (BHC Uri)', 2),
    ('hematuria', 'Equisetum arvense', NULL, 'Astringent diuretic (BHC Uri, P&P)', 3),
    ('hematuria', 'Alchemilla vulgaris', NULL, 'Astringent diuretic (BHC Uri)', 4),
    ('hematuria', 'Arctostaphylos uva-ursi', NULL, 'Cystitis with hematuria (P&P)', 5),
    ('hematuria', 'Achillea millefolium', NULL, 'In the hematuria formula (BHC Uri)', 6),

    ('stones', 'Eupatorium purpureum', 'Whole herb', 'Gravel root: breaks down oxalates; contains pyrrolizidines, short term only (C26, herb profile)', 1),
    ('stones', 'Collinsonia canadensis', NULL, 'Stoneroot: North American antilithic (BHC Uri)', 2),
    ('stones', 'Zea mays', NULL, 'Corn silk: North American antilithic (BHC Uri)', 3),
    ('stones', 'Hydrangea arborescens', NULL, 'Traditional European specific (BHC Uri)', 4),
    ('stones', 'Parietaria judaica', NULL, 'Pellitory of the wall: traditional European specific (BHC Uri)', 5),
    ('stones', 'Aphanes arvensis', NULL, 'Parsley piert: traditional European specific (BHC Uri)', 6),
    ('stones', 'Elymus repens', NULL, 'Couch grass: traditional European specific (BHC Uri)', 7),
    ('stones', 'Galium aparine', NULL, 'Bladder stone, gravel (P&P)', 8),
    ('stones', 'Dioscorea villosa', NULL, 'Antispasmodic in the stone formula (BHC Uri)', 9),

    ('gout', 'Apium graveolens', NULL, 'Celery seed: in the gout formula and case (BHC Uri, HH W3)', 1),
    ('gout', 'Eupatorium purpureum', 'Whole herb', 'In the gout formula; short term only (BHC Uri, herb profile)', 2),
    ('gout', 'Elymus repens', NULL, 'In the gout formula (BHC Uri)', 3),
    ('gout', 'Guaiacum officinale', NULL, 'In the gout formula (BHC Uri)', 4),
    ('gout', 'Urtica dioica', 'leaf', 'Strong infusion often (BHC Uri)', 5),
    ('gout', 'Salix spp.', NULL, 'Analgesic, anti-inflammatory for gout (C40)', 6),
    ('gout', 'Tinospora cordifolia', NULL, 'Guduchi: cooling; gout in hot, irritated people (C73)', 7),
    ('gout', 'Chimaphila umbellata', 'aerial parts', 'Pipsissewa: renal adjunct in the gout case; not in pregnancy (HH W3, herb profile)', 8),
    ('gout', 'Crataegus spp.', 'berry', 'Dark berries lower uric acid (BHC Uri)', 9),

    ('edema', 'Taraxacum officinale', 'leaf', 'Comparable to furosemide; replaces potassium (BHC Uri, C3)', 1),
    ('edema', 'Galium aparine', NULL, 'Diuretic; dropsy (C26, P&P)', 2),
    ('edema', 'Equisetum arvense', NULL, 'Diuretic (C26)', 3),
    ('edema', 'Urtica dioica', 'leaf', 'Diuretic; food-grade (C26, HH W1)', 4),
    ('edema', 'Petroselinum crispum', NULL, 'Gentle food-grade diuretic (HH W1)', 5),
    ('edema', 'Medicago sativa', NULL, 'Alfalfa: balances fluids, restores electrolytes (C27)', 6),
    ('edema', 'Apium graveolens', NULL, 'Mild diuretic with high blood pressure (HH W4)', 7),
    ('edema', 'Juniperus communis', NULL, 'Edema from renal sluggishness (C26, P&P)', 8),

    ('edema_lymph', 'Ceanothus americanus', NULL, 'Red root: drying lymphatic for water retention (C23)', 1),
    ('edema_lymph', 'Galium aparine', NULL, 'Lymphatic for the urinary system (C26)', 2),
    ('edema_lymph', 'Scrophularia nodosa', NULL, 'Figwort: edema, sluggish cleansing pathways (C24)', 3),

    ('edema_damp', 'Sclerotium Poriae Cocos', NULL, 'Poria: fluid regulation in damp stagnation (HH W4)', 1),
    ('edema_damp', 'Schisandra chinensis', NULL, 'Sour; for congestion and edema (C58)', 2),

    ('edema_hormonal', 'Taraxacum officinale', 'root', 'Balances sodium with potassium (C26)', 1),
    ('edema_hormonal', 'Taraxacum officinale', 'leaf', 'In the bloating tea (C71)', 2),
    ('edema_hormonal', 'Urtica dioica', 'leaf', 'In the bloating tea (C71)', 3),
    ('edema_hormonal', 'Melissa officinalis', NULL, 'In the bloating tea (C71)', 4),
    ('edema_hormonal', 'Zingiber officinale', NULL, 'Fresh, in the bloating tea (C71)', 5),

    ('bph', 'Serenoa repens', NULL, 'Saw palmetto: blocks 5-alpha reductase (BHC Uri, C60)', 1),
    ('bph', 'Urtica dioica', 'root', 'Nettle root: prostate inflammation, androgens (C1, C38, C60)', 2),
    ('bph', 'Hydrangea arborescens', NULL, 'Prostate tonic (BHC Uri, C60)', 3),
    ('bph', 'Zea mays', NULL, 'Enlarged prostate with urine retention (P&P)', 4),
    ('bph', 'Equisetum arvense', NULL, 'Enlarged, inflamed prostate; sitz bath (P&P, BHC Uri)', 5),
    ('bph', 'Althaea officinalis', NULL, 'Soothing root for prostate health (C60)', 6),
    ('bph', 'Curcuma longa', NULL, 'Anti-inflammatory; down-regulates 5-alpha reductase (C60)', 7),
    ('bph', 'Camellia sinensis', NULL, 'Green tea: down-regulates 5-alpha reductase (C60)', 8),

    ('prostatitis', 'Arctostaphylos uva-ursi', NULL, 'Useful antimicrobial (BHC Uri)', 1),
    ('prostatitis', 'Agathosma betulina', NULL, 'Useful antimicrobial (BHC Uri)', 2),
    ('prostatitis', 'Elymus repens', NULL, 'Useful antimicrobial (BHC Uri)', 3),
    ('prostatitis', 'Serenoa repens', NULL, 'Prostatic tonic (BHC Uri)', 4),
    ('prostatitis', 'Echinacea spp.', NULL, 'In the prostatitis formula (BHC Uri)', 5),
    ('prostatitis', 'Turnera diffusa', NULL, 'Damiana: specific remedy (BHC Uri)', 6),
    ('prostatitis', 'Smilax spp.', NULL, 'Sarsaparilla: specific remedy (BHC Uri)', 7),
    ('prostatitis', 'Nymphaea odorata', 'rhizome', 'White pond lily: prostatitis (P&P)', 8),

    ('enuresis', 'Galium aparine', NULL, 'Enuresis in children (P&P)', 1),
    ('enuresis', 'Equisetum arvense', NULL, 'Enuresis and incontinence in children and the elderly (P&P)', 2),
    ('enuresis', 'Zea mays', NULL, 'Enuresis (P&P)', 3),
    ('enuresis', 'Agrimonia eupatoria', NULL, 'Atonic enuresis; relaxed states (P&P)', 4),
    ('enuresis', 'Serenoa repens', NULL, 'Enuresis in children and the elderly (P&P)', 5),

    ('incontinence', 'Agrimonia eupatoria', NULL, 'Astringent; urinary incontinence (C60, P&P)', 1),
    ('incontinence', 'Equisetum arvense', NULL, 'Astringent; incontinence in the elderly (C60, P&P)', 2),
    ('incontinence', 'Serenoa repens', NULL, 'Incontinence in the elderly (P&P)', 3),
    ('incontinence', 'Avena sativa', 'straw', 'Oatstraw in the case infusion (C28)', 4),
    ('incontinence', 'Ocimum sanctum', NULL, 'Tulsi in the case infusion (C28)', 5),

    ('nocturia', 'Equisetum arvense', NULL, 'Eased night urination in a case (C69)', 1),

    ('irritable_bladder', 'Zea mays', NULL, 'Demulcent diuretic (BHC Uri)', 1),
    ('irritable_bladder', 'Elymus repens', NULL, 'Demulcent diuretic (BHC Uri)', 2),
    ('irritable_bladder', 'Althaea officinalis', NULL, 'Demulcent diuretic (BHC Uri)', 3),
    ('irritable_bladder', 'Piper methysticum', NULL, 'Bladder tension (C26)', 4),
    ('irritable_bladder', 'Scutellaria lateriflora', NULL, 'Milder sedative for bladder health (C26)', 5),

    ('kidney_excess', 'Taraxacum officinale', 'leaf', 'Diuretic cooler (C36)', 1),
    ('kidney_excess', 'Arctium lappa', NULL, 'Diuretic cooler (C36)', 2),
    ('kidney_excess', 'Equisetum arvense', NULL, 'Diuretic cooler (C36)', 3),
    ('kidney_excess', 'Capsella bursa-pastoris', NULL, 'Diuretic cooler (C36)', 4),
    ('kidney_excess', 'Iris versicolor', NULL, 'Metabolic cooler; dilates renal arteries (C36)', 5),
    ('kidney_excess', 'Solidago virgaurea', NULL, 'Inflammation and chronic kidney disease (C26)', 6),
    ('kidney_excess', 'Zea mays', NULL, 'Kidney pain; cooling (C26)', 7),

    ('kidney_deficient', 'Angelica sinensis', NULL, 'Improves renal blood supply (C36)', 1),
    ('kidney_deficient', 'Panax ginseng', NULL, 'Supports the adrenals (C36)', 2),
    ('kidney_deficient', 'Glycyrrhiza glabra', NULL, 'Supports the adrenals; short term, can retain water (C18, C36)', 3),
    ('kidney_deficient', 'Equisetum arvense', NULL, 'Stimulates the nephrons (C36)', 4),
    ('kidney_deficient', 'Cordyceps militaris', 'fruiting body', 'Kidney deficiency; gently warming (HH W4)', 5),
    ('kidney_deficient', 'Fructus Lycii Chinensis', NULL, 'Goji: nourishes kidney essence (HH W4)', 6),
    ('kidney_deficient', 'Schisandra chinensis', NULL, 'Nourishes kidney essence (HH W4)', 7),
    ('kidney_deficient', 'Avena sativa', 'milky oats', 'Nourishes kidney essence (HH W4)', 8),
    ('kidney_deficient', 'Astragalus membranaceus', NULL, 'Nephroprotective restorative tonic (C73)', 9),

    ('kidney_htn', 'Scutellaria lateriflora', NULL, 'Regulates the nervous system to protect the kidneys (C26)', 1),
    ('kidney_htn', 'Taraxacum officinale', 'leaf', 'Potassium-sparing diuretic (HH W4)', 2),
    ('kidney_htn', 'Apium graveolens', NULL, 'Mild diuretic, renal alterative (HH W4)', 3),
    ('kidney_htn', 'Hibiscus sabdariffa', 'calyx', 'Diuretic, hypotensive; not with low BP or hydrochlorothiazide (C18, herb profile)', 4),

    ('kidney_tonic', 'Taraxacum officinale', 'leaf', 'Kidney and bladder tonic (C18, C26)', 1),
    ('kidney_tonic', 'Solidago virgaurea', NULL, 'Kidney and bladder tonic (C18)', 2),
    ('kidney_tonic', 'Galium aparine', NULL, 'Kidney and bladder tonic (C18)', 3),
    ('kidney_tonic', 'Fucus vesiculosus', NULL, 'Kidney and bladder tonic (C18)', 4),
    ('kidney_tonic', 'Urtica dioica', 'leaf', 'In the urinary support glycerite (C26)', 5),
    ('kidney_tonic', 'Arctium lappa', NULL, 'In the urinary support glycerite (C26)', 6),
    ('kidney_tonic', 'Medicago sativa', NULL, 'Nourishes kidney and bladder (C27)', 7),
    ('kidney_tonic', 'Silybum marianum', 'seed', 'Protects the kidneys (C45)', 8)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Why volatile oils work in the bladder',
   'The antimicrobials that suit the urinary tract are usually rich in essential oils. Those oils leave the body through the kidneys, so they reach the bladder directly (BHC Uri).', 20),

  (v_fc, 'safety', 'danger', 'Find the cause first',
   '- **Water retention:** never treat it without addressing the cause: liver, kidney, pregnancy, PMS, or heart failure (BHC Uri)
- **Blood in the urine:** can come from a stone cutting the tissue or from infection (BHC Uri)
- **Frequency:** infection, foreign bodies, stones, and tumors can all injure the bladder wall (BHC Uri)
- **Enlarged prostate:** trapped urine can become infected, and back-pressure can lead to kidney infection (BHC Uri)', 10),
  (v_fc, 'safety', 'warning', 'Herb cautions',
   '- **Gravel root** contains pyrrolizidine alkaloids: not for long-term use, and not in pregnancy or breastfeeding (herb profile)
- **Diuretics** can worsen incontinence (C28); keep them out of the evening (BHC Uri)
- **Coffee** is a diuretic that slowly depletes potassium; dandelion leaf replaces what it flushes (C3, BHC Uri)
- **Licorice** can raise blood pressure in sodium-sensitive people and cause water retention: short term only (C18)
- **Vitamin C:** ascorbic acid irritates the bladder; use calcium ascorbate (BHC Uri)
- **Astragalus:** not during an active infection (C5)
- **Hibiscus:** not with low blood pressure, or with hydrochlorothiazide (herb profile)
- **Pipsissewa:** not in pregnancy; slow-growing, so source sustainably (herb profile)
- **Juniper** berries were used traditionally as a female contraceptive (C26)
- **Oxalate stones:** parsley is high in oxalates, so skip it as a diuretic there (BHC Uri)', 20),

  (v_fc, 'A', 'note', 'Urinary herb groups (Urinary I)',
   '- **Urinary antiseptics:** bearberry, juniper, lavender, thyme, usnea, yarrow, goldenrod (C26)
- **Diuretics:** cleavers, dandelion leaf, horsetail, nettle (C26)
- **Demulcents:** marshmallow root, corn silk (C26)
- **Nervines and antispasmodics:** kava, California poppy, skullcap, chamomile, lavender (C26)
- **Pain:** willow bark (C26)', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'kidney-constitution', 'Kidney Excess and Deficiency', 'Lookup',
   'From Constitution I (C36).',
   NULL,
   '{"columns": ["Picture", "Approach", "Herbs"], "rows": [
     {"cells": ["Excess", "Diuretic coolers", "burdock, shepherd''s purse, horsetail, dandelion leaf"], "node_keys": ["kidney_excess"]},
     {"cells": ["Excess", "Metabolic cooler; dilates renal arteries", "blue flag"], "node_keys": ["kidney_excess"]},
     {"cells": ["Deficiency", "Improve renal blood supply and hormonal stimulation", "dong quai"], "node_keys": ["kidney_deficient"]},
     {"cells": ["Deficiency", "Support the adrenals", "ginsengs, licorice, shepherd''s purse"], "node_keys": ["kidney_deficient"]},
     {"cells": ["Deficiency", "Stimulate the nephrons", "horsetail"], "node_keys": ["kidney_deficient"]}
   ]}'::jsonb,
   NULL, 10),

  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Corn silk 2, bearberry 2, buchu 1", "Cystitis; 5 ml 3x/day plus fresh yarrow infusion", "BHC Uri"], "node_keys": ["cystitis_acute"]},
     {"cells": ["Marshmallow root 2, corn silk 2, couch grass 2, horsetail 2, bearberry 2, buchu 1", "Hot cystitis infusion (Annie McIntyre); drink hot 4-5x/day", "BHC Uri"], "node_keys": ["cystitis_acute"]},
     {"cells": ["Corn silk 2, bearberry 2, black haw 1, valerian 1", "Cystitis with pain and discomfort; 5 ml 3x/day", "BHC Uri"], "node_keys": ["cystitis_pain"]},
     {"cells": ["Black haw, corn silk, bearberry (1 part each)", "Painful urination; a cup of infusion every hour", "BHC Uri"], "node_keys": ["cystitis_pain"]},
     {"cells": ["Corn silk 2, bearberry 1", "Frequency with infection; a cup of infusion every hour", "BHC Uri"], "node_keys": ["irritation"]},
     {"cells": ["Periwinkle, shepherd''s purse, corn silk, yarrow (1 part each)", "Blood in the urine; a cup of infusion every 2 hours", "BHC Uri"], "node_keys": ["hematuria"]},
     {"cells": ["Stoneroot, gravel root, corn silk, wild yam, black haw (1 part each)", "Kidney stones; up to 5 ml 3x/day", "BHC Uri"], "node_keys": ["stones"]},
     {"cells": ["Gravel root 2, couch grass 2, celery seed 2, guaiacum 1", "Gout; up to 5 ml 3x/day plus strong nettle infusion", "BHC Uri"], "node_keys": ["gout"]},
     {"cells": ["Artichoke leaf 2, celery seed 1, pipsissewa 1", "Gout with hyperlipidemia (case); 3 ml 3x/day", "HH W3"], "node_keys": ["gout"]},
     {"cells": ["Dandelion leaf", "Edema; 2.5 ml 3x/day or 5 ml when needed, not at night", "BHC Uri"], "node_keys": ["edema"]},
     {"cells": ["Saw palmetto 2, hydrangea 2, sarsaparilla 1, corn silk 1, bearberry 1", "Enlarged prostate; up to 5 ml 3x/day", "BHC Uri"], "node_keys": ["bph"]},
     {"cells": ["Horsetail, couch grass, bearberry (1 part each)", "Prostate sitz bath; 2 oz per pint of boiling water", "BHC Uri"], "node_keys": ["bph"]},
     {"cells": ["Bearberry, buchu, echinacea, saw palmetto, corn silk (1 part each)", "Prostatitis; up to 5 ml 3x/day plus corn silk and yarrow infusion", "BHC Uri"], "node_keys": ["prostatitis"]},
     {"cells": ["Nettle, burdock, dandelion leaf, peppermint", "Urinary support glycerite: move water, remove waste", "C26"], "node_keys": ["kidney_tonic"]},
     {"cells": ["Oatstraw 3, tulsi 2, lemon balm 1", "Hot-to-cold infusion; incontinence with stress (case)", "C28"], "node_keys": ["incontinence"]},
     {"cells": ["Dandelion, lemon balm, nettle, fresh ginger", "Tea for bloating and water retention", "C71"], "node_keys": ["edema_hormonal"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Uri", "BHC Urinary System materials, plus the prostatitis, prostate enlargement, and gout entries: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["HH W1, W3, W4", "Herbal Heart Health (Rosalee de la Foret), Weeks 1, 3, 4"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C3", "BHC Class 3 - Herbal Actions II"]},
     {"cells": ["C5", "BHC Class 5 - Digestion I"]},
     {"cells": ["C18", "BHC Class 18 - Cardiovascular System"]},
     {"cells": ["C20", "BHC Class 20 - Reproductive System 1 and Herbal First Aid"]},
     {"cells": ["C22", "BHC Class 22 - Seaview Trail Herb Walk and Repro 2"]},
     {"cells": ["C23", "BHC Class 23 - Cardiovascular System 2 and Energetics"]},
     {"cells": ["C24", "BHC Class 24 - Huckleberry Herb Walk and Healthy Aging"]},
     {"cells": ["C26", "BHC Class 26 - Urinary I and Glycerites"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C28", "BHC Class 28 - Urinary 2 and Herbs for Pets"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C38", "BHC Class 38 - AMAB Repro II"]},
     {"cells": ["C40", "BHC Class 40 - Musculoskeletal I and II"]},
     {"cells": ["C45", "BHC Class 45 - Liver Detox Pathways"]},
     {"cells": ["C58", "BHC Class 58 - Ayurveda"]},
     {"cells": ["C60", "BHC Class 60 - AMAB Health"]},
     {"cells": ["C61", "BHC Class 61 - Repro IV Hormonal Matrix"]},
     {"cells": ["C69", "BHC Class 69 - Holistic Cancer Support"]},
     {"cells": ["C71", "BHC Class 71 - PMOS"]},
     {"cells": ["C73", "BHC Class 73 - Blood Sugar and Stroke Case Studies"]}
   ]}'::jsonb,
   NULL, 30);

  -- -------------------------------------------------------------------------
  -- Herb terms (auto-links in text)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('bearberry', 'Arctostaphylos uva-ursi', NULL::text),
    ('buchu', 'Agathosma betulina', NULL),
    ('corn silk', 'Zea mays', NULL),
    ('yarrow', 'Achillea millefolium', NULL),
    ('usnea', 'Usnea spp.', NULL),
    ('juniper', 'Juniperus communis', NULL),
    ('thyme', 'Thymus vulgaris', 'leaf'),
    ('lavender', 'Lavandula spp.', NULL),
    ('goldenrod', 'Solidago virgaurea', NULL),
    ('marshmallow root', 'Althaea officinalis', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('couch grass', 'Elymus repens', NULL),
    ('horsetail', 'Equisetum arvense', NULL),
    ('black haw', 'Viburnum prunifolium', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('kava', 'Piper methysticum', NULL),
    ('California poppy', 'Eschscholzia californica', NULL),
    ('willow bark', 'Salix spp.', NULL),
    ('cleavers', 'Galium aparine', NULL),
    ('aloe', 'Aloe vera', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('cranberry', 'Vaccinium macrocarpon', NULL),
    ('dandelion leaf', 'Taraxacum officinale', 'leaf'),
    ('dandelion root', 'Taraxacum officinale', 'root'),
    ('bladderwrack', 'Fucus vesiculosus', NULL),
    ('shepherd''s purse', 'Capsella bursa-pastoris', NULL),
    ('periwinkle', 'Vinca major', NULL),
    ('lady''s mantle', 'Alchemilla vulgaris', NULL),
    ('gravel root', 'Eupatorium purpureum', 'Whole herb'),
    ('stoneroot', 'Collinsonia canadensis', NULL),
    ('hydrangea', 'Hydrangea arborescens', NULL),
    ('pellitory of the wall', 'Parietaria judaica', NULL),
    ('parsley piert', 'Aphanes arvensis', NULL),
    ('parsley', 'Petroselinum crispum', NULL),
    ('nettle root', 'Urtica dioica', 'root'),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('wild yam', 'Dioscorea villosa', NULL),
    ('celery seed', 'Apium graveolens', NULL),
    ('guaiacum', 'Guaiacum officinale', NULL),
    ('guduchi', 'Tinospora cordifolia', NULL),
    ('pipsissewa', 'Chimaphila umbellata', 'aerial parts'),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('artichoke leaf', 'Cynara scolymus', NULL),
    ('alfalfa', 'Medicago sativa', NULL),
    ('red root', 'Ceanothus americanus', NULL),
    ('figwort', 'Scrophularia nodosa', NULL),
    ('poria', 'Sclerotium Poriae Cocos', NULL),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('saw palmetto', 'Serenoa repens', NULL),
    ('green tea', 'Camellia sinensis', NULL),
    ('turmeric', 'Curcuma longa', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('Panax ginseng', 'Panax ginseng', NULL),
    ('ginsengs', 'Panax ginseng', NULL),
    ('sarsaparilla', 'Smilax spp.', NULL),
    ('echinacea', 'Echinacea spp.', NULL),
    ('damiana', 'Turnera diffusa', NULL),
    ('white pond lily', 'Nymphaea odorata', 'rhizome'),
    ('agrimony', 'Agrimonia eupatoria', NULL),
    ('oatstraw', 'Avena sativa', 'straw'),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('blue flag', 'Iris versicolor', NULL),
    ('dong quai', 'Angelica sinensis', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('cordyceps', 'Cordyceps militaris', 'fruiting body'),
    ('goji', 'Fructus Lycii Chinensis', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('hibiscus', 'Hibiscus sabdariffa', 'calyx'),
    ('peppermint', 'Mentha piperita', NULL),
    ('milk thistle', 'Silybum marianum', 'seed'),
    ('raspberry', 'Rubus idaeus', 'leaf')
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '491: loaded flowchart %', v_slug;
END $$;
