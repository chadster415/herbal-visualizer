-- 497: Cardiovascular Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - Cardiovascular disorders: Hypertension, Elevated Cholesterol, Arteriosclerosis,
--     Angina Pectoris, Congestive Heart Failure, Palpitations, Peripheral Arterial
--     Occlusive Disease, Varicose Veins (notes, specific remedies, prescriptions)
--   - class_note_snippets mainly from C18 and C23 (Cardiovascular), C72 (Stroke),
--     C36 (Constitution I), plus C2, C3, C22, C50, C52, C65, C68, C71
-- Organized by condition. The TCM-pattern view (heat, deficiency, stasis, damp, rhythm)
-- is the Heart Health flowchart (485), which this chart points to.
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'cardiovascular-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Cardiovascular Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Cardiovascular materials',
    'A draft built from the BHC Cardiovascular disorder entries and class notes (mainly Cardiovascular 1 and 2 and Stroke), organized by condition. For the TCM pattern view of the heart, open the [[heart-health-herb-selection#quality|Heart Health flowchart]]. Tags like (C23) or (BHC CV) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety first: many people with heart conditions take blood thinners or several blood pressure drugs. Then pick the condition. Most BHC formulas share one base (hawthorn, linden, yarrow, cramp bark, plus garlic in the diet), so notice what each variation adds.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Concern"},
      {"key": "A",      "label": "A. Blood Pressure"},
      {"key": "B",      "label": "B. Cholesterol and Arteries"},
      {"key": "C",      "label": "C. The Heart Itself"},
      {"key": "D",      "label": "D. Circulation and Veins"},
      {"key": "E",      "label": "E. Stroke Recovery"}
    ]'::jsonb,
    '{
      "stop": "Caution or medical care",
      "neutral": "General",
      "heat": "Blood pressure",
      "damp": "Cholesterol and arteries",
      "rhythm": "The heart",
      "cold": "Circulation and veins",
      "empty_heat": "Stroke recovery"
    }'::jsonb,
    15
  )
  RETURNING id INTO v_fc;

  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC CV, C72'::text,
     'Read the cautions below. Ask about blood thinners and blood pressure medications before choosing any herb.'::text, 10),
    ('concern', 'question', 'start', 'neutral', 'What is the main concern?', 'C2',
     '- Hawthorn berry acts on the heart muscle; hawthorn leaf and flower act on the blood vessels (C2)
- For a TCM pattern differential (heat, deficiency, blood stasis, damp, rhythm), use the [[heart-health-herb-selection#quality|Heart Health flowchart]]', 20),

    -- A. Blood pressure
    ('bp_q', 'question', 'A', 'heat', 'What comes with the high blood pressure?', 'BHC CV, C3',
     '- High blood pressure usually has no symptoms until complications arise. Diet, stress, social factors, salt, weight, smoking, exercise, massage, relaxation, and meditation all matter (BHC CV)
- Base formula: hawthorn 2, linden 1, yarrow 1, cramp bark 1, valerian 1; up to 5 ml 3x/day, plus 1 clove of fresh garlic 3x/day (BHC CV)
- Linden works best semi-preventively, when blood pressure starts to creep up, not in acute conditions (C3)', 100),
    ('bp_stress', 'pattern', 'A', 'heat', 'Stress, Anxiety, White Coat', 'BHC CV, C23, C52, C26',
     '- Formula with a major stress component: the base plus eleuthero and skullcap (BHC CV)
- Calming blend from class: linden, hawthorn leaf and flower, motherwort, and possibly tulsi (C23)
- Linden for white coat hypertension: calms the nervous tension that drives blood pressure up (C52)
- Calming the nervous system also protects the kidneys from hypertensive damage (C26)', 110),
    ('bp_palp', 'pattern', 'A', 'heat', 'With Palpitations', 'BHC CV',
     '- Formula: motherwort 2, hawthorn 2, linden 1, yarrow 1, cramp bark 1 (BHC CV)', 120),
    ('bp_headache', 'pattern', 'A', 'heat', 'With Headache', 'BHC CV, P&P',
     '- Formula: hawthorn 2, linden 1, yarrow 1, cramp bark 1; add wood betony when headaches are part of the picture (BHC CV)
- Mistletoe: congestive headache with hypertension (P&P)', 130),
    ('bp_other', 'pattern', 'A', 'heat', 'With Debility, Indigestion, Bronchitis, or PMS', 'BHC CV',
     '- The base formula changes with what comes alongside (BHC CV):
- Debility: add mugwort
- Indigestion: add chamomile (2 parts) and valerian
- Bronchitis: add horehound and mullein
- PMS: add skullcap, valerian, and chasteberry', 140),
    ('bp_food', 'pattern', 'A', 'heat', 'Kitchen Medicine and Hot Weather', 'C18, C23, BHC CV',
     '- Hibiscus when the season gets hot: high in magnesium, lowers blood pressure (ACE mechanism), and is diuretic (C18)
- Red drank: hibiscus decocted twice, with ginger, clove, cinnamon, and honey (C18)
- Garlic is the #1 heart medicine: lowers LDL, raises HDL (C18)
- Hawthorn suits colder climates, hibiscus tropical ones (C18)', 150),
    ('bp_pregnancy', 'pattern', 'A', 'stop', 'High Blood Pressure in Pregnancy', 'C22, C65',
     '- Gestational hypertension needs medical monitoring
- Black haw is first choice over cramp bark; both have long folk use and relax the tissues (C22, C65)
- Reishi is second choice; use it as food, not powders, in pregnancy (C65)', 160),

    -- B. Cholesterol and arteries
    ('chol_q', 'question', 'B', 'damp', 'Cholesterol, or the arteries themselves?', 'BHC CV',
     '- HDL carries cholesterol to the liver for elimination; excess LDL builds up in the arteries. Desirable total cholesterol is under 200 mg/dl (BHC CV)
- Hypertension is a key driver of atherosclerosis, and many people with atherosclerosis have normal cholesterol (BHC CV)', 200),
    ('chol', 'pattern', 'B', 'damp', 'High Cholesterol', 'BHC CV, C1, C23, C50, C71',
     '- Guggul keeps LDL from oxidizing; garlic lowers cholesterol even cooked and is antiplatelet (BHC CV)
- Bulky fiber like psyllium "fills and scrapes" and feeds the microbiome (C23)
- CoQ10 is essential for people on statins (C50)', 210),
    ('athero', 'pattern', 'B', 'damp', 'Atherosclerosis and Prevention', 'BHC CV, C18, C23, C50, P&P',
     '- Atherosclerosis can be prevented, slowed, or sometimes reversed through diet and lifestyle; address hypertension, diabetes, smoking, diet, and weight (BHC CV)
- Formula: hawthorn 2, linden 1, yarrow 1, cramp bark 1, ginkgo 1; up to 5 ml 3x/day, plus garlic (BHC CV)
- Gotu kola restores connective tissue and the integrity of veins and arteries (C18)
- Turmeric and sassafras reduce LDL and platelet clumping (C18)
- Nattokinase for cardiovascular plaque (C50)', 220),

    -- C. The heart itself
    ('heart_q', 'question', 'C', 'rhythm', 'What is happening with the heart?', 'BHC CV',
     '- Chest pain, breathlessness, and swelling need medical care. These herbs support prescription treatment and do not replace it (BHC CV)', 300),
    ('angina', 'pattern', 'C', 'stop', 'Angina', 'BHC CV, P&P',
     '- Angina is chest pain from too little oxygen to the heart, usually triggered by exertion; it usually lasts under 5 minutes and is not a heart attack (BHC CV)
- Formula: hawthorn 3, motherwort 2, yarrow 1, linden 1, cramp bark 1, ginkgo 1; up to 5 ml 3x/day, plus garlic (BHC CV)
- 5 ml hawthorn tincture at the first sign of an attack; this does not replace prescription medication (BHC CV)', 310),
    ('chf', 'pattern', 'C', 'stop', 'Congestive Heart Failure', 'BHC CV, P&P',
     '- The heart can''t pump well enough; breathlessness from fluid in the lungs, fatigue, ankle swelling, cough (BHC CV)
- Herbal treatment focuses on cardiotonics, vasodilators, hypotensives, diuretics, and nervines. Cardiac glycoside herbs like lily of the valley are the basis of drugs and are not for home use (BHC CV, C38)
- Mild CHF formula: hawthorn 3, ginkgo 1, linden 1, dandelion 1, cramp bark 1, valerian 1 (BHC CV)', 320),
    ('palpitations', 'pattern', 'C', 'rhythm', 'Palpitations', 'P&P, C15, C17, C23, C40, C52',
     '- Valerian can cause palpitations in dry people; pair it with California poppy (C40)
- For the full rhythm picture (fast, slow, AFib, POTS), see the [[heart-health-herb-selection#rhythm_type|Heart Health flowchart]]', 330),
    ('bypass', 'pattern', 'C', 'rhythm', 'Recovering After Bypass Surgery', 'C23',
     '- Calming herbs so the brain signals more efficiently: catnip, cinnamon, skullcap, yarrow (C23)', 340),

    -- D. Circulation and veins
    ('circ_q', 'question', 'D', 'cold', 'Arteries or veins?', 'C36',
     '- Cardiovascular deficiency signs: thready, shallow pulse; mottled skin on the thighs and upper arms (C36)', 400),
    ('cold_hands', 'pattern', 'D', 'cold', 'Cold Hands and Feet, Raynaud''s', 'C23, C36, C24, P&P',
     '- Vasodilators for cardiovascular deficiency: ginkgo, prickly ash, pasqueflower, ginger (C36)
- Warming herbs for poor circulation: ginger, cinnamon, damiana, fennel, sarsaparilla, astragalus (C23)
- Cayenne relaxes the capillaries so other herbs reach the tissues (C18)', 410),
    ('claudication', 'pattern', 'D', 'cold', 'Leg Pain When Walking (Claudication)', 'BHC CV',
     '- Narrowed leg arteries starve the muscles of oxygen, so lactic acid builds up (BHC CV)
- Hawthorn, horse chestnut, and ginkgo are all specifics (BHC CV)
- Formula: hawthorn, horse chestnut, ginkgo, prickly ash, cramp bark, 1 part each; up to 5 ml 3x/day, plus garlic (BHC CV)', 420),
    ('varicose', 'pattern', 'D', 'cold', 'Varicose Veins and Venous Stasis', 'BHC CV, C18, C20, C68, C71, P&P',
     '- Leaky vein valves let blood pool, so veins swell and twist and legs ache (BHC CV)
- Formula: hawthorn, prickly ash, ginkgo, yarrow, horse chestnut, 1 part each; up to 5 ml 3x/day (BHC CV)
- Lotion: distilled witch hazel 80 ml, horse chestnut tincture 10 ml, comfrey tincture 10 ml; rose water optional (BHC CV)
- Horse chestnut, stoneroot, and horsebalm bring fluid back up to the heart (C18)
- Ocotillo encourages venous return for sedentary people; commit 3-4 months (C20)', 430),

    -- E. Stroke recovery
    ('stroke_q', 'question', 'E', 'empty_heat', 'What does recovery need?', 'C72',
     '- With multiple medications, less is more: focus on single herbs where possible, like burdock (C72)
- Take medications morning and evening and herbs at midday (C72)', 500),
    ('stroke_anticoag', 'pattern', 'E', 'stop', 'On Blood Thinners', 'C72, C40',
     '- With anticoagulants like warfarin, avoid ginkgo, garlic, and ginger: they increase bleeding risk (C72)
- Rosemary is not recommended because of its anticoagulant properties; some fish oils are a bleeding risk (C72)
- If garlic or ginger is used, wait 3 or more hours after medications (C72)
- St. John''s wort: do not take with these medications (C72, C40)', 510),
    ('stroke_bp', 'pattern', 'E', 'empty_heat', 'Gentle Support on Many Medications', 'C72',
     '- Case (hypertension, AFib, stage 4 kidney disease): hibiscus, nettle, cleavers, oat straw at midday (C72)
- Caution: linden, nettle, cleavers, and oat straw can lower blood pressure too much on several blood pressure drugs (C72)', 520),
    ('stroke_mind', 'pattern', 'E', 'empty_heat', 'Memory, Mood, and Sleep', 'C72, C23',
     '- Bacopa and ginkgo for memory and cognition; massage the head with an oil of both (C72)
- Linden calms the person and helps them accept what happened (C23)
- Time sleep herbs like valerian and hops between 5 and 7 PM (C72)', 530)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'concern', 'Checked, continue', NULL::text, 'solid', 1),
    ('concern', 'bp_q', 'High blood pressure', NULL, 'solid', 1),
    ('concern', 'chol_q', 'Cholesterol or arteries', 'High LDL, atherosclerosis, prevention', 'solid', 2),
    ('concern', 'heart_q', 'The heart itself', 'Angina, heart failure, palpitations', 'solid', 3),
    ('concern', 'circ_q', 'Circulation or veins', 'Cold extremities, leg pain, varicose veins', 'solid', 4),
    ('concern', 'stroke_q', 'Recovering from a stroke', NULL, 'solid', 5),

    ('bp_q', 'bp_stress', 'Stress or anxiety', 'Worse at the doctor, tense, wound up', 'solid', 1),
    ('bp_q', 'bp_palp', 'Palpitations', NULL, 'solid', 2),
    ('bp_q', 'bp_headache', 'Headache', 'Congestive, pounding head', 'solid', 3),
    ('bp_q', 'bp_other', 'Debility, indigestion, bronchitis, PMS', NULL, 'solid', 4),
    ('bp_q', 'bp_food', 'Mild; food-based support', NULL, 'solid', 5),
    ('bp_q', 'bp_pregnancy', 'Pregnancy', NULL, 'solid', 6),

    ('chol_q', 'chol', 'High cholesterol', 'High LDL or total cholesterol', 'solid', 1),
    ('chol_q', 'athero', 'Arteries, prevention', 'Atherosclerosis, family history', 'solid', 2),

    ('heart_q', 'angina', 'Chest pain on exertion', NULL, 'solid', 1),
    ('heart_q', 'chf', 'Breathless, swollen ankles', 'Diagnosed heart failure', 'solid', 2),
    ('heart_q', 'palpitations', 'Palpitations', 'Racing, skipping, pounding', 'solid', 3),
    ('heart_q', 'bypass', 'After bypass surgery', NULL, 'solid', 4),

    ('circ_q', 'cold_hands', 'Cold hands and feet', 'Raynaud''s, mottled skin', 'solid', 1),
    ('circ_q', 'claudication', 'Leg pain when walking', 'Eases with rest', 'solid', 2),
    ('circ_q', 'varicose', 'Varicose veins, swollen legs', 'Aching, heavy, twisted veins', 'solid', 3),

    ('stroke_q', 'stroke_anticoag', 'On blood thinners', NULL, 'solid', 1),
    ('stroke_q', 'stroke_bp', 'Many medications', 'Several blood pressure drugs', 'solid', 2),
    ('stroke_q', 'stroke_mind', 'Memory, mood, sleep', NULL, 'solid', 3),

    ('bp_palp', 'palpitations', 'More on palpitations', NULL, 'dashed', 1),
    ('chol', 'athero', 'Arteries too', NULL, 'dashed', 1),
    ('claudication', 'athero', 'Same root cause', NULL, 'dashed', 1),
    ('angina', 'stroke_anticoag', 'On blood thinners', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('bp_stress', 'Tilia platyphyllos', NULL::text, 'Second most important hypotensive; anxiety and tension (BHC CV, C52)'::text, 1),
    ('bp_stress', 'Crataegus spp.', 'leaf & flower', 'In the calming blend (C23)', 2),
    ('bp_stress', 'Leonurus cardiaca', NULL, 'Hypotensive nervine for anxiety (C17, C23)', 3),
    ('bp_stress', 'Ocimum sanctum', NULL, 'Tulsi: optional in the calming blend (C23)', 4),
    ('bp_stress', 'Eleutherococcus senticosus', NULL, 'In the stress formula (BHC CV)', 5),
    ('bp_stress', 'Scutellaria lateriflora', NULL, 'In the stress formula; protects kidneys (BHC CV, C26)', 6),
    ('bp_stress', 'Rhodiola rosea', NULL, 'Normalizes blood pressure; stress-induced arrhythmia (C23)', 7),

    ('bp_palp', 'Leonurus cardiaca', NULL, 'Add for palpitations (BHC CV)', 1),
    ('bp_palp', 'Crataegus spp.', 'berry', 'Most important hypotensive in Western herbalism (BHC CV)', 2),
    ('bp_palp', 'Tilia platyphyllos', NULL, 'In the formula (BHC CV)', 3),
    ('bp_palp', 'Achillea millefolium', NULL, 'Yarrow: in the formula (BHC CV)', 4),
    ('bp_palp', 'Viburnum opulus', NULL, 'Cramp bark: in the formula (BHC CV)', 5),

    ('bp_headache', 'Stachys officinalis', NULL, 'Wood betony: when headaches are part of it (BHC CV)', 1),
    ('bp_headache', 'Viscum album', NULL, 'Mistletoe: a specific; congestive headache (BHC CV, P&P)', 2),
    ('bp_headache', 'Olea europaea', NULL, 'Olive: a specific for hypertension (BHC CV)', 3),
    ('bp_headache', 'Crataegus spp.', 'berry', 'Base formula (BHC CV)', 4),

    ('bp_other', 'Artemisia vulgaris', NULL, 'Mugwort: with debility (BHC CV)', 1),
    ('bp_other', 'Matricaria recutita', NULL, 'Chamomile: with indigestion (BHC CV)', 2),
    ('bp_other', 'Marrubium vulgare', NULL, 'Horehound: with bronchitis (BHC CV)', 3),
    ('bp_other', 'Verbascum thapsus', 'leaf', 'Mullein: with bronchitis (BHC CV)', 4),
    ('bp_other', 'Vitex agnus-castus', NULL, 'Chasteberry: with PMS (BHC CV)', 5),
    ('bp_other', 'Valeriana officinalis', NULL, 'In several variations (BHC CV)', 6),

    ('bp_food', 'Hibiscus sabdariffa', 'calyx', 'Hot weather; not with low BP (C18, herb profile)', 1),
    ('bp_food', 'Allium sativum', NULL, '1 clove fresh 3x/day; #1 heart medicine (BHC CV, C18)', 2),
    ('bp_food', 'Allium cepa', NULL, 'Onion: lowers blood pressure (BHC CV)', 3),
    ('bp_food', 'Zingiber officinale', NULL, 'In red drank (C18)', 4),
    ('bp_food', 'Cinnamomum spp.', NULL, 'In red drank; hypotensive (C18, C73)', 5),

    ('bp_pregnancy', 'Viburnum prunifolium', NULL, 'Black haw: first choice (C65, C22)', 1),
    ('bp_pregnancy', 'Viburnum opulus', NULL, 'Cramp bark: relaxes the tissues (C65, C22)', 2),
    ('bp_pregnancy', 'Crataegus spp.', 'berry', 'Gestational hypertension (C22)', 3),
    ('bp_pregnancy', 'Ganoderma lucidum', 'mushroom', 'Second choice; as food only (C65)', 4),

    ('chol', 'Commiphora mukul', NULL, 'Guggul: keeps LDL from oxidizing (BHC CV)', 1),
    ('chol', 'Allium sativum', NULL, 'Lowers cholesterol, even cooked; antiplatelet (BHC CV, C18)', 2),
    ('chol', 'Capsicum annuum', NULL, 'Cayenne: may lower cholesterol (BHC CV)', 3),
    ('chol', 'Trigonella foenum-graecum', NULL, 'Fenugreek: lowers LDL; high doses (BHC CV, C73)', 4),
    ('chol', 'Carum carvi', NULL, 'Caraway: cholesterol-lowering spice (BHC CV)', 5),
    ('chol', 'Phyllanthus emblica', NULL, 'Amla: Asian remedy for cholesterol (BHC CV)', 6),
    ('chol', 'Ligustrum lucidum', NULL, 'Privet: Asian remedy for cholesterol (BHC CV)', 7),
    ('chol', 'Ganoderma lucidum', 'mushroom', 'Lowers cholesterol; anti-clotting (C23)', 8),
    ('chol', 'Eleutherococcus senticosus', NULL, 'Lowers cholesterol (C23)', 9),
    ('chol', 'Cynara scolymus', NULL, 'Artichoke leaf: cholesterol and blood pressure (C1)', 10),
    ('chol', 'Iris versicolor', NULL, 'Blue flag: LDL and VLDL; low dose (C71)', 11),
    ('chol', 'Plantago ovata', 'seed husk', 'Psyllium: fiber; take with plenty of water (C23, herb profile)', 12),
    ('chol', 'Curcuma longa', NULL, 'Reputed cholesterol-lowering (BHC CV)', 13),

    ('athero', 'Crataegus spp.', 'berry', 'Coronary sclerosis in the elderly; in the formula (P&P, BHC CV)', 1),
    ('athero', 'Ginkgo biloba', NULL, 'In the formula; avoid with blood thinners (BHC CV, C72)', 2),
    ('athero', 'Tilia platyphyllos', NULL, 'In the formula (BHC CV)', 3),
    ('athero', 'Centella asiatica', 'aerial parts', 'Gotu kola: vessel integrity (C18)', 4),
    ('athero', 'Curcuma longa', NULL, 'Reduces LDL and platelet clumping (C18)', 5),
    ('athero', 'Panax ginseng', NULL, 'Reduces LDL oxidation (C23)', 6),
    ('athero', 'Rosmarinus officinalis', NULL, 'Circulatory weakness after stress or illness (P&P)', 7),
    ('athero', 'Lycopus spp.', NULL, 'Bugleweed: chronic circulatory insufficiency (P&P)', 8),

    ('angina', 'Crataegus spp.', 'berry', '5 ml at the first sign; improves coronary flow (BHC CV)', 1),
    ('angina', 'Leonurus cardiaca', NULL, 'In the formula (BHC CV)', 2),
    ('angina', 'Salvia miltiorrhiza', NULL, 'Dan shen: dilates coronary arteries (BHC CV)', 3),
    ('angina', 'Ginkgo biloba', NULL, 'In the formula; avoid with blood thinners (BHC CV, C72)', 4),

    ('chf', 'Crataegus spp.', 'berry', 'Primary cardiotonic for CHF (BHC CV)', 1),
    ('chf', 'Tilia platyphyllos', NULL, 'Cardiovascular support plus anxiety (BHC CV)', 2),
    ('chf', 'Allium sativum', NULL, 'Overall cardiovascular support (BHC CV)', 3),
    ('chf', 'Coleus forskohlii', NULL, 'Lowers BP while improving heart contraction (BHC CV)', 4),
    ('chf', 'Taraxacum officinale', 'leaf', 'Dandelion: diuretic in the formula (BHC CV, C18)', 5),
    ('chf', 'Leonurus cardiaca', NULL, 'Cardiac debility, tachycardia (P&P)', 6),

    ('palpitations', 'Crataegus spp.', 'berry', 'Tachycardia, extra beats (P&P)', 1),
    ('palpitations', 'Leonurus cardiaca', NULL, 'Fried and frazzled; can worsen hypothyroid (C17, C52, C18)', 2),
    ('palpitations', 'Lycopus spp.', NULL, 'Bugleweed: nervous tachycardia (P&P)', 3),
    ('palpitations', 'Tilia platyphyllos', NULL, 'Nerves causing heat and palpitations (C17, C52)', 4),
    ('palpitations', 'Valeriana officinalis', NULL, 'Nervous palpitations; can cause them in dry people (P&P, C40)', 5),
    ('palpitations', 'Prunus serotina', NULL, 'Wild cherry bark: smooth muscle spasm (C15)', 6),
    ('palpitations', 'Rhodiola rosea', NULL, 'Stress-induced arrhythmias (C23)', 7),

    ('bypass', 'Nepeta cataria', NULL, 'Calming (C23)', 1),
    ('bypass', 'Cinnamomum spp.', NULL, 'Calming, nervine support (C23)', 2),
    ('bypass', 'Scutellaria lateriflora', NULL, 'Calming (C23)', 3),
    ('bypass', 'Achillea millefolium', NULL, 'Keeps the body calm (C23)', 4),

    ('cold_hands', 'Zanthoxylum americanum', NULL, 'Prickly ash: specific for Raynaud''s (C23, C36)', 1),
    ('cold_hands', 'Capsicum annuum', NULL, 'Cold extremities with blue tinge (P&P, C18)', 2),
    ('cold_hands', 'Ginkgo biloba', NULL, 'Vasodilator (C36)', 3),
    ('cold_hands', 'Zingiber officinale', NULL, 'Vasodilator; warming (C36, C23)', 4),
    ('cold_hands', 'Pulsatilla vulgaris', NULL, 'Pasqueflower: vasodilator; drop dose (C36)', 5),
    ('cold_hands', 'Cinnamomum spp.', NULL, 'Warming for poor circulation (C23)', 6),
    ('cold_hands', 'Astragalus membranaceus', NULL, 'Warming; poor circulation (C23)', 7),
    ('cold_hands', 'Panax ginseng', NULL, 'Chilled in a warm room, cold fingertips (C24)', 8),

    ('claudication', 'Crataegus spp.', 'berry', 'A specific (BHC CV)', 1),
    ('claudication', 'Aesculus hippocastanum', NULL, 'Horse chestnut: specific; studied as safe and effective (BHC CV)', 2),
    ('claudication', 'Ginkgo biloba', NULL, 'Specific; reduces vascular resistance (BHC CV)', 3),
    ('claudication', 'Zanthoxylum americanum', NULL, 'In the formula (BHC CV)', 4),
    ('claudication', 'Viburnum opulus', NULL, 'In the formula (BHC CV)', 5),

    ('varicose', 'Aesculus hippocastanum', NULL, 'The traditional European specific (BHC CV, C18)', 1),
    ('varicose', 'Hamamelis virginiana', NULL, 'Witch hazel: lotion base (BHC CV, P&P)', 2),
    ('varicose', 'Collinsonia canadensis', NULL, 'Stoneroot (horsebalm): venous return (C18)', 3),
    ('varicose', 'Fouquieria splendens', NULL, 'Ocotillo: venous return, poor leg circulation (C20)', 4),
    ('varicose', 'Zanthoxylum americanum', NULL, 'In the formula (BHC CV)', 5),
    ('varicose', 'Achillea millefolium', NULL, 'In the formula (BHC CV)', 6),
    ('varicose', 'Iris versicolor', NULL, 'Venous and lymphatic stasis; low dose (C71)', 7),
    ('varicose', 'Calendula officinalis', NULL, 'Poorly healing stasis wounds (C68)', 8),
    ('varicose', 'Ulmus rubra', NULL, 'Varicose ulcers, hemorrhoids (P&P)', 9),
    ('varicose', 'Centella asiatica', 'aerial parts', 'Vein integrity (C18)', 10),

    ('stroke_bp', 'Hibiscus sabdariffa', 'calyx', 'Case herb; watch for low BP (C72)', 1),
    ('stroke_bp', 'Urtica dioica', 'leaf', 'Case herb; may lower BP too much (C72)', 2),
    ('stroke_bp', 'Galium aparine', NULL, 'Cleavers: case herb; may lower BP too much (C72)', 3),
    ('stroke_bp', 'Avena sativa', 'straw', 'Oat straw: calm focus, minerals (C72)', 4),
    ('stroke_bp', 'Arctium lappa', NULL, 'Burdock: a single-herb approach (C72)', 5),

    ('stroke_mind', 'Bacopa monnieri', NULL, 'Memory, cognition, anxiety (C72)', 1),
    ('stroke_mind', 'Ginkgo biloba', NULL, 'Circulation and cognition; not with blood thinners (C72)', 2),
    ('stroke_mind', 'Tilia platyphyllos', NULL, 'Calm; accepting what happened (C23)', 3),
    ('stroke_mind', 'Valeriana officinalis', NULL, 'Sleep, between 5 and 7 PM (C72)', 4),
    ('stroke_mind', 'Humulus lupulus', NULL, 'Hops: sleep, between 5 and 7 PM (C72)', 5),
    ('stroke_mind', 'Curcuma longa', NULL, 'Anti-inflammatory (C72)', 6)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Find a few herbs that cover most actions',
   'Linden "can do a lot of things"; don''t use a ton of herbs, find a few that cover most of the actions needed (C23). Hawthorn and linden anchor almost every BHC cardiovascular formula (BHC CV).', 20),
  (v_fc, 'safety', 'warning', 'Cautions',
   '- **Chest pain, breathlessness, or swelling:** medical care first. Herbs support, and do not replace, prescription treatment for angina and heart failure (BHC CV)
- **Blood thinners (warfarin):** avoid ginkgo, garlic, and ginger; rosemary not recommended; some fish oils add bleeding risk. Space other herbs 3+ hours from medications (C72)
- **Several blood pressure drugs:** linden, nettle, cleavers, and oat straw may drop pressure too far; less is more (C72)
- **Lily of the valley** is a cardiac glycoside like foxglove: not for home use (C38, BHC CV)
- **Licorice** can raise blood pressure in sodium-sensitive people (C18, HH W4)
- **Hawthorn:** not good for a low heart rate (C60)
- **Motherwort** can worsen hypothyroid issues (C18)
- **Hibiscus:** not with low blood pressure or with hydrochlorothiazide (herb profile)
- **California poppy** and other hypnotics are also hypotensive; not with sedative medications (C3)
- **St. John''s wort** interacts with cardiac drugs, antihypertensives, and anticoagulants (C40, C72)', 10);

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'bp_variations', 'The BHC Hypertension Formula and Its Variations', 'Lookup',
   'Every version is up to 5 ml 3x/day, with 1 clove of fresh garlic (or 200-300 mg extract) 3x/day (BHC CV).', NULL,
   '{"columns": ["When there is also", "Formula", "Source"], "rows": [
     {"cells": ["Nothing else (base)", "Hawthorn 2, linden 1, yarrow 1, cramp bark 1, valerian 1", "BHC CV"], "node_keys": ["bp_q"]},
     {"cells": ["A major stress component", "Base + eleuthero 1, skullcap 1", "BHC CV"], "node_keys": ["bp_stress"]},
     {"cells": ["Headache", "Hawthorn 2, linden 1, yarrow 1, cramp bark 1", "BHC CV"], "node_keys": ["bp_headache"]},
     {"cells": ["Palpitations", "Motherwort 2, hawthorn 2, linden 1, yarrow 1, cramp bark 1", "BHC CV"], "node_keys": ["bp_palp"]},
     {"cells": ["Debility", "Hawthorn 2, linden 1, yarrow 1, cramp bark 1, mugwort 1", "BHC CV"], "node_keys": ["bp_other"]},
     {"cells": ["Indigestion", "Hawthorn 2, chamomile 2, linden 1, yarrow 1, cramp bark 1, valerian 1", "BHC CV"], "node_keys": ["bp_other"]},
     {"cells": ["Bronchitis", "Hawthorn 2, linden 1, yarrow 1, horehound 1, cramp bark 1, mullein 1", "BHC CV"], "node_keys": ["bp_other"]},
     {"cells": ["PMS", "Base + skullcap 1, chasteberry 1", "BHC CV"], "node_keys": ["bp_other"]}
   ]}'::jsonb,
   NULL, 10),
  (v_fc, 'formulas', 'Other Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Hawthorn 2, linden 1, yarrow 1, cramp bark 1, ginkgo 1", "Atherosclerosis; up to 5 ml 3x/day", "BHC CV"], "node_keys": ["athero"]},
     {"cells": ["Hawthorn 3, motherwort 2, yarrow 1, linden 1, cramp bark 1, ginkgo 1", "Angina; up to 5 ml 3x/day, plus 5 ml hawthorn at first sign", "BHC CV"], "node_keys": ["angina"]},
     {"cells": ["Hawthorn 3, ginkgo 1, linden 1, dandelion 1, cramp bark 1, valerian 1", "Mild congestive heart failure; up to 5 ml 3x/day", "BHC CV"], "node_keys": ["chf"]},
     {"cells": ["Hawthorn, horse chestnut, ginkgo, prickly ash, cramp bark (1 part each)", "Claudication; up to 5 ml 3x/day", "BHC CV"], "node_keys": ["claudication"]},
     {"cells": ["Hawthorn, prickly ash, ginkgo, yarrow, horse chestnut (1 part each)", "Varicose veins; up to 5 ml 3x/day", "BHC CV"], "node_keys": ["varicose"]},
     {"cells": ["Witch hazel 80 ml, horse chestnut tincture 10 ml, comfrey tincture 10 ml", "Varicose vein lotion", "BHC CV"], "node_keys": ["varicose"]},
     {"cells": ["Linden, hawthorn leaf and flower, motherwort, optional tulsi", "Calming blend for hypertension", "C23"], "node_keys": ["bp_stress"]},
     {"cells": ["Hibiscus (2 decoctions), ginger, clove, cinnamon, honey", "Red drank", "C18"], "node_keys": ["bp_food"]},
     {"cells": ["Hibiscus, nettle, cleavers, oat straw, at midday", "Stroke recovery case", "C72"], "node_keys": ["stroke_bp"]}
   ]}'::jsonb,
   NULL, 20),
  (v_fc, 'supplements', 'Supplements from Class', 'Reference',
   'From the BHC Cardiovascular entries (citing Pizzorno and Murray) and Supplements class.', NULL,
   '{"columns": ["Condition", "Supplements", "Source"], "rows": [
     {"cells": ["Hypertension", "Magnesium 800-1,200 mg/day; vitamin C; vitamin E; CoQ10 50 mg 2-3x/day; garlic", "BHC CV"], "node_keys": ["bp_q"]},
     {"cells": ["Atherosclerosis", "Magnesium, vitamins C and E, CoQ10, niacin 500 mg with meals, garlic", "BHC CV"], "node_keys": ["athero"]},
     {"cells": ["Angina", "Magnesium 200-400 mg 3x/day, CoQ10 150-300 mg/day, garlic", "BHC CV"], "node_keys": ["angina"]},
     {"cells": ["Heart failure", "Magnesium, thiamine, L-carnitine, CoQ10 150-300 mg/day", "BHC CV"], "node_keys": ["chf"]},
     {"cells": ["Varicose veins", "Vitamins A, B complex, C with bioflavonoids, E; magnesium; zinc", "BHC CV"], "node_keys": ["varicose"]},
     {"cells": ["On statins", "CoQ10 is essential", "C50"], "node_keys": ["chol"]},
     {"cells": ["Plaque", "Nattokinase, on an empty stomach", "C50"], "node_keys": ["athero"]}
   ]}'::jsonb,
   NULL, 30),
  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC CV", "BHC Cardiovascular materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C1, C2, C3", "BHC Classes 1-3 - Herbal Actions"]},
     {"cells": ["C15", "BHC Class 15 - Herbs for Children"]},
     {"cells": ["C17, C40, C52", "BHC Classes 17, 40, 52 - Nervous, Musculoskeletal"]},
     {"cells": ["C18", "BHC Class 18 - Cardiovascular System and Compost"]},
     {"cells": ["C20, C22, C65", "BHC Classes 20, 22, 65 - Reproductive, Fertility and Pregnancy"]},
     {"cells": ["C23", "BHC Class 23 - Cardiovascular System 2 and Energetics"]},
     {"cells": ["C24", "BHC Class 24 - Healthy Aging"]},
     {"cells": ["C26", "BHC Class 26 - Urinary I"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C38, C60", "BHC Classes 38 and 60 - AMAB Health"]},
     {"cells": ["C50", "BHC Class 50 - Respiratory IV and Supplements"]},
     {"cells": ["C68, C71, C73", "BHC Classes 68, 71, 73 - Skin, PMOS, Blood Sugar"]},
     {"cells": ["C72", "BHC Class 72 - Stroke"]},
     {"cells": ["HH W4", "Herbal Heart Health (Rosalee), Week 4"]}
   ]}'::jsonb,
   NULL, 40);

  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('hawthorn leaf and flower', 'Crataegus spp.', 'leaf & flower'),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('linden', 'Tilia platyphyllos', NULL::text),
    ('yarrow', 'Achillea millefolium', NULL),
    ('cramp bark', 'Viburnum opulus', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('garlic', 'Allium sativum', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('eleuthero', 'Eleutherococcus senticosus', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('rhodiola', 'Rhodiola rosea', NULL),
    ('wood betony', 'Stachys officinalis', NULL),
    ('mistletoe', 'Viscum album', NULL),
    ('olive', 'Olea europaea', NULL),
    ('mugwort', 'Artemisia vulgaris', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('horehound', 'Marrubium vulgare', NULL),
    ('mullein', 'Verbascum thapsus', 'leaf'),
    ('chasteberry', 'Vitex agnus-castus', NULL),
    ('hibiscus', 'Hibiscus sabdariffa', 'calyx'),
    ('onion', 'Allium cepa', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('black haw', 'Viburnum prunifolium', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('guggul', 'Commiphora mukul', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('fenugreek', 'Trigonella foenum-graecum', NULL),
    ('caraway', 'Carum carvi', NULL),
    ('amla', 'Phyllanthus emblica', NULL),
    ('privet', 'Ligustrum lucidum', NULL),
    ('artichoke', 'Cynara scolymus', NULL),
    ('blue flag', 'Iris versicolor', NULL),
    ('psyllium', 'Plantago ovata', 'seed husk'),
    ('turmeric', 'Curcuma longa', NULL),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('Panax ginseng', 'Panax ginseng', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('bugleweed', 'Lycopus spp.', NULL),
    ('dan shen', 'Salvia miltiorrhiza', NULL),
    ('coleus', 'Coleus forskohlii', NULL),
    ('dandelion', 'Taraxacum officinale', 'leaf'),
    ('wild cherry bark', 'Prunus serotina', NULL),
    ('California poppy', 'Eschscholzia californica', NULL),
    ('catnip', 'Nepeta cataria', NULL),
    ('prickly ash', 'Zanthoxylum americanum', NULL),
    ('pasqueflower', 'Pulsatilla vulgaris', NULL),
    ('damiana', 'Turnera diffusa', NULL),
    ('fennel', 'Foeniculum vulgare', NULL),
    ('sarsaparilla', 'Smilax spp.', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('horse chestnut', 'Aesculus hippocastanum', NULL),
    ('witch hazel', 'Hamamelis virginiana', NULL),
    ('stoneroot', 'Collinsonia canadensis', NULL),
    ('horsebalm', 'Collinsonia canadensis', NULL),
    ('ocotillo', 'Fouquieria splendens', NULL),
    ('calendula', 'Calendula officinalis', NULL),
    ('slippery elm', 'Ulmus rubra', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('cleavers', 'Galium aparine', NULL),
    ('oat straw', 'Avena sativa', 'straw'),
    ('burdock', 'Arctium lappa', NULL),
    ('bacopa', 'Bacopa monnieri', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '497: loaded flowchart %', v_slug;
END $$;
