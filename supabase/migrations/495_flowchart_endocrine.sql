-- 495: Endocrine and Thyroid Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on thyroid, blood sugar, and the HPA axis (mainly C67 Thyroid,
--     C73 Blood Sugar, C71 PMOS, C36 Constitution I, C17/C52 Nervous, C25, C50, C57, C65)
--   - Endocrine disorders: Hypothyroidism, Hyperthyroidism, Enlarged Thyroid,
--     Diabetes Mellitus, Adrenal Disorders (notes, specific remedies, prescriptions)
-- PCOS/PMOS has its own branch in the Menstrual flowchart (487) and is only pointed to here.
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'endocrine-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Endocrine and Thyroid Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Endocrine materials',
    'A draft built from everything the app holds about the endocrine system: class note snippets (mainly Thyroid, Blood Sugar, and PMOS) and the Endocrine disorder entries. PCOS has its own branch in the [[menstrual-herb-selection#pcos_q|Menstrual flowchart]]. Tags like (C67) or (BHC Endo) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety first: many of these herbs work alongside medications such as thyroid hormone or blood sugar drugs. Then pick the gland or system that leads. Within thyroid, the herbs for underactive and overactive pictures often pull in opposite directions, so compare the branches.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Picture"},
      {"key": "A",      "label": "A. Underactive Thyroid"},
      {"key": "B",      "label": "B. Overactive Thyroid"},
      {"key": "C",      "label": "C. Hashimoto''s"},
      {"key": "D",      "label": "D. Blood Sugar and Insulin"},
      {"key": "E",      "label": "E. Adrenals and Cortisol"}
    ]'::jsonb,
    '{
      "stop": "Caution or refer",
      "neutral": "General",
      "cold": "Underactive thyroid",
      "heat": "Overactive thyroid",
      "rhythm": "Hashimoto''s",
      "damp": "Blood sugar",
      "empty_heat": "Adrenals and cortisol"
    }'::jsonb,
    110
  )
  RETURNING id INTO v_fc;

  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Endo, C73'::text,
     'Read the cautions below. Blood sugar herbs can act quickly, and several herbs interact with thyroid, diabetes, and blood pressure medications.'::text, 10),
    ('picture', 'question', 'start', 'neutral', 'Which gland or system leads?', NULL,
     '- For PCOS / PMOS, the [[menstrual-herb-selection#pcos_q|Menstrual flowchart]] has a full branch (blood sugar, androgens, ovulation, inflammation)', 20),

    -- A. Underactive thyroid
    ('hypo_q', 'question', 'A', 'cold', 'What stands out in the hypothyroid picture?', 'BHC Endo, C67',
     '- Hypothyroidism slows all physical and mental processes: fatigue, cold intolerance, severe constipation, heavy periods, weight gain despite less appetite. It is easily blamed on stress, depression, or overwork (BHC Endo)
- No herb replaces thyroid hormone, so drug therapy often stays the base; herbs help the body deal with the condition and its treatment. In mild cases bitters alone may be enough, and they help in all cases (BHC Endo)
- Always start with selenium, 200 mcg, for thyroid nourishment; Brazil nuts as food (C67)', 100),
    ('hypo_slow', 'pattern', 'A', 'cold', 'Foggy, Forgetful, Slow Transit', 'C67, C46, C58',
     '- Ashwagandha has the most affinity for this hypothyroid picture: foggy, forgetful, slow transit time (C67)
- Gotu kola is specific for an underfunctioning thyroid; swap it for ashwagandha in thyroid formulas (C46)
- Bitter digestive tincture from the thyroid case: blue vervain, cardamom, ginger (C67)', 110),
    ('hypo_mineral', 'pattern', 'A', 'cold', 'Mineral-Poor, Weight Gain, Low Iodine', 'BHC Endo, C67, C25, C50, P&P',
     '- Bladderwrack picture: thyroid hypofunction, tendency toward obesity, malnutrition with mineral deficiencies (C67). It is only truly specific when there is iodine deficiency (BHC Endo)
- Iodine: the thyroid''s only use is to make T3 and T4; dose 150 mcg/day. Antagonists: raw brassicas, unfermented soy, fluorine, bromine, chlorine (C50)
- Kombu is very potent in iodine; a small strip in broth is usually enough (C25)
- Alfalfa picture: malabsorption, poor appetite, nervousness, weakness, poor nutritional status (C67)', 120),
    ('hypo_fat', 'pattern', 'A', 'cold', 'Can''t Digest Fats, High Cholesterol', 'C67, HH W3, BHC Endo',
     '- Blue flag picture: hypothyroid, can''t metabolize fats (even vomiting from fats), nausea headaches, light-colored stools, high LDL and VLDL. Lower-dose plant: 10-30 drops (C67)
- Guggul lowers LDL and raises HDL and supports the thyroid: ideal for high LDL with hypothyroidism (HH W3)
- Hypothyroidism speeds up atherosclerosis; cardiovascular tonics lessen the damage (BHC Endo)', 130),
    ('hypo_fluid', 'pattern', 'A', 'cold', 'Puffy, Fluid Retention, Enlarged Thyroid', 'C67, P&P',
     '- Poke picture: thyroid hypofunction with fluid retention and low immunity, puffy face and ankles, chronic hard inflamed neck nodes, cracks at the corners of the mouth. Start low and slow (C67)
- Enlarged thyroid: blue flag, poke (P&P)', 140),
    ('hypo_mood', 'pattern', 'A', 'cold', 'Low Mood and Constipation', 'C17, C52, BHC Endo',
     '- Thyroid-induced depression: ashwagandha, bacopa, kelp, damiana, red ginseng (C17, C52)
- Nervines help, but avoid strong relaxants like hops and valerian: too sedating for a slowed system. St. John''s wort and mugwort for low mood (BHC Endo)
- Constipation: hepatic laxatives first (yellow dock, butternut); in extreme cases cascara sagrada or senna (BHC Endo)', 150),

    -- B. Overactive thyroid
    ('hyper_q', 'question', 'B', 'heat', 'What stands out in the hyperthyroid picture?', 'BHC Endo, C25',
     '- Signs: nervousness, irritability, can''t sit still, rapid pulse and palpitations, heat intolerance and sweating, fine tremor, weight loss with big appetite, bulging eyes (BHC Endo)
- Controlling the cause is hard; herbs give symptom relief and support prescription medication (BHC Endo)
- Often underweight with a high metabolism; the dryness can lead to inflammation (C25)', 200),
    ('hyper_heart', 'pattern', 'B', 'heat', 'Racing Heart and Palpitations', 'BHC Endo, C67, P&P',
     '- Bugleweed is one of the best examples of a true specific; it can dramatically improve the hyperthyroid picture (BHC Endo)
- Bugleweed picture: goiter phase with tachycardia, shallow breathing, anxiety, palpitations. A metabolic cooler, interchangeable with motherwort for cardiovascular support (C67)
- Formula: bugleweed 4, motherwort 2, skullcap 2, hawthorn 1; up to 5 ml 3x/day (BHC Endo)', 210),
    ('hyper_heat', 'pattern', 'B', 'heat', 'Heat, Agitation, Anger', 'C67, C68, C24, C25, C73',
     '- Rosmarinic acid herbs calm the uptake of T3 into the tissues: motherwort, tulsi, lemon balm, rosemary, self-heal. More for hyper, but no harm for hypo (C67, C24)
- Motherwort cools an aggravated, hot thyroid and helps with agitation (C68)
- Tulsi gently cools an overactive thyroid (C73)', 220),
    ('hyper_dry', 'pattern', 'B', 'heat', 'Dry and Burnt Out', 'C67',
     '- Moistening adaptogens when the tissues are dry from hyperthyroid burnout: schisandra, astragalus, shatavari (C67)', 230),
    ('hyper_sleep', 'pattern', 'B', 'heat', 'Can''t Sleep', 'BHC Endo',
     '- Formula: valerian and passionflower, 1 part each; 5-15 ml half an hour before bed (BHC Endo)
- More options in the [[sleep-herb-selection#cause|Sleep flowchart]]', 240),

    -- C. Hashimoto's
    ('hash_q', 'question', 'C', 'rhythm', 'Which part of the Hashimoto''s plan?', 'C67',
     '- The C67 case built the plan in layers: nourish, calm the immune response, repair gut and absorption, then constitutional formulas (C67)', 300),
    ('hash_nourish', 'pattern', 'C', 'rhythm', 'Nourish First', 'C67, C73',
     '- Selenium 200 mcg: low selenium is a risk factor for Hashimoto''s (C67)
- Vitamin D: deficiency correlates with Hashimoto''s; high doses were used in the case (C67)
- Zinc 20-40 mg for glucose metabolism and thyroid health (C73)
- Bladderwrack capsules for iodine and minerals; nourishing infusion of alfalfa and red clover (C67)', 310),
    ('hash_calm', 'pattern', 'C', 'rhythm', 'Calm the Immune Response', 'C67',
     '- Rosmarinic acid herbs calm the thyroid response; rosemary modulates T-cells (C67)
- Reishi as an immune modulator for thyroid health (C67)
- See the [[immune-herb-selection#auto_general|Immune flowchart]] for autoimmune conditions in general', 320),
    ('hash_gut', 'pattern', 'C', 'rhythm', 'Gut and Absorption', 'C67',
     '- Absorption tincture: tulsi, schisandra, ashwagandha, milk thistle, rosemary; rosemary supports methylation (C67)
- Bitter digestive tincture: blue vervain, cardamom, ginger (C67)
- Gut lining: calendula and plantain for leaky gut (C67)', 330),
    ('hash_formula', 'pattern', 'C', 'rhythm', 'Constitutional Formulas', 'C67',
     '- Jill Stansbury''s Hashimoto''s formula: guggul, bladderwrack, licorice, Panax ginseng, blue flag in equal parts; 1-2 droppers 3-5x/day for months (C67)
- Adaptogen and nervine tincture: ashwagandha, milky oats, licorice (C67)
- Reproductive tincture: white peony, cinnamon, burdock, licorice, gotu kola (C67)', 340),

    -- D. Blood sugar
    ('sugar_q', 'question', 'D', 'damp', 'What is the blood sugar picture?', 'BHC Endo, C73',
     '- Diabetes changes how the body handles fats, so damage builds in the small arteries of the eyes, kidneys, heart, and brain (BHC Endo)
- Match the herb to the mechanism: insulin sensitizers (cinnamon, ginsengs, fenugreek, berberine plants), herbs that raise insulin output (gymnema), and herbs that slow liver glucose release (blueberry leaf) (C73)
- Supplements from class: chromium 400-800 mcg, magnesium 400-600 mg, alpha-lipoic acid, inositol, B vitamins, zinc (C73, C50)', 400),
    ('sugar_ir', 'pattern', 'D', 'damp', 'Insulin Resistance and Prediabetes', 'C73, C24, C25',
     '- The key herbs at the top of the blood sugar section: cinnamon, American ginseng, rehmannia (C73)
- Combination for insulin resistance: bitter melon, American ginseng, cinnamon, holy basil, barberry (C73)
- Fenugreek only works at high doses: 5-30 g a day; easy in food (C73)
- Astragalus with dong quai, 1 part to 5, decocted up to 4 hours, for insulin sensitivity (C73)
- Pick the berberine plant by the person: goldenseal with mucous membrane issues, Oregon grape when they need an alterative (skin, kidneys) (C73)', 410),
    ('sugar_t2', 'pattern', 'D', 'damp', 'Type 2 Diabetes', 'C73, C71, BHC Endo, P&P, HH W1',
     '- Type 2 formula partners: cinnamon, gymnema, bitter melon, hibiscus; or bitter melon, gymnema, fenugreek, kudzu (C73)
- Goat''s rue''s alkaloid galegine was the template for metformin (C73)
- European hypoglycemics: garlic, goat''s rue, mulberry leaf, olive, bilberry (BHC Endo)
- Cinnamon is drying: pair it with flax or marshmallow if there is constipation (C73)', 420),
    ('sugar_t1', 'pattern', 'D', 'stop', 'Type 1 or Insulin-Dependent', 'BHC Endo, C73',
     '- Type 1 is treated with insulin and diet; there is no role for oral hypoglycemics (BHC Endo)
- Avoid or use cautiously: blueberry leaf, goldenseal, gymnema (C73)
- C73 also lists gymnema for insulin-dependent diabetes because it raises insulin levels; compare with the BHC note above and work with the prescriber', 430),
    ('sugar_stress', 'pattern', 'D', 'damp', 'Jittery, Stress-Driven Blood Sugar', 'C73, C52, C57',
     '- Eleuthero for the burnt-out, busy person with jittery blood sugar; it lowers cortisol and improves insulin sensitivity (C73)
- Caffeine can cause a stress response that spikes blood sugar; consider the person''s sensitivity before green tea (C73)
- Devil''s club when blood sugar comes with patterns of addiction (C73, C52)', 440),
    ('sugar_protect', 'pattern', 'D', 'damp', 'Protecting Heart, Nerves, and Lipids', 'C73, HH W3',
     '- Bitter melon can prevent and treat diabetic neuropathy (C73)
- Hawthorn and linden were added when blood pressure was found high at the edge of type 2 (C73)
- Metabolic syndrome with poor lipids: black seed with turmeric (C73)
- Cayenne improves blood sugar after meals and lipid disorders (HH W3)', 450),

    -- E. Adrenals
    ('adrenal_q', 'question', 'E', 'empty_heat', 'What is the cortisol picture?', 'BHC Endo, C2',
     '- The adrenal medulla handles the immediate stress response; the cortex handles long-term stress (BHC Endo)
- Actions indicated: adaptogen, nervine tonic, bitter tonic; saponin-rich plants are most important (BHC Endo)
- Adaptogens regulate the HPA axis; they work over 3-6 months, though resilience builds within weeks (C2)', 500),
    ('adrenal_wired', 'pattern', 'E', 'empty_heat', 'Cortisol Stuck High: Tired but Wired', 'C8, C17, C28, C36, C73',
     '- Reishi helps the body metabolize cortisol when stuck in overdrive (C36)
- Eleuthero, tulsi, and ginseng lower cortisol (C8)
- Blue vervain for chronic high-cortisol anxiety (C17)
- Case with elevated cortisol: hot-to-cold infusion of oat straw 3, tulsi 2, lemon balm 1 (C28)', 510),
    ('adrenal_depleted', 'pattern', 'E', 'empty_heat', 'Depleted and Exhausted', 'BHC Endo, C36, C45, C23, HH W2, C65',
     '- Licorice is the model adaptogen for HPA dysregulation (adrenal fatigue) and adrenal insufficiency from aging; contraindicated with high blood pressure (C36, C45, BHC Endo)
- Ashwagandha for the depleted person who can''t restore through sleep (HH W2)
- Panax ginseng only if the person is well nourished; otherwise it can lead to burnout (C65)', 520),
    ('adrenal_lowbp', 'pattern', 'E', 'empty_heat', 'Exhausted with Low Blood Pressure', 'HH W4',
     '- Licorice can help low blood pressure through the same cortisol and aldosterone effect that makes it risky in high blood pressure (HH W4)
- Hydrate with mineral-rich sea salts and electrolytes (HH W4)', 530)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'picture', 'Checked, continue', NULL::text, 'solid', 1),
    ('picture', 'hypo_q', 'Underactive thyroid', 'Tired, cold, slow, constipated, gaining weight', 'solid', 1),
    ('picture', 'hyper_q', 'Overactive thyroid', 'Hot, wired, racing heart, losing weight', 'solid', 2),
    ('picture', 'hash_q', 'Hashimoto''s', 'Autoimmune thyroid', 'solid', 3),
    ('picture', 'sugar_q', 'Blood sugar or insulin', 'Insulin resistance, diabetes, metabolic syndrome', 'solid', 4),
    ('picture', 'adrenal_q', 'Adrenals and cortisol', 'Chronic stress, burnout', 'solid', 5),

    ('hypo_q', 'hypo_slow', 'Foggy and slow', 'Forgetful, slow transit time', 'solid', 1),
    ('hypo_q', 'hypo_mineral', 'Mineral-poor, weight gain', 'Poor nutrition, low iodine', 'solid', 2),
    ('hypo_q', 'hypo_fat', 'Can''t digest fats', 'High cholesterol, nausea from fats', 'solid', 3),
    ('hypo_q', 'hypo_fluid', 'Puffy, enlarged thyroid', 'Fluid retention, hard neck nodes', 'solid', 4),
    ('hypo_q', 'hypo_mood', 'Low mood, constipation', NULL, 'solid', 5),

    ('hyper_q', 'hyper_heart', 'Racing heart, palpitations', 'Tachycardia, anxiety, shallow breathing', 'solid', 1),
    ('hyper_q', 'hyper_heat', 'Heat, agitation', 'Hot, angry, irritable', 'solid', 2),
    ('hyper_q', 'hyper_dry', 'Dry and burnt out', 'Thin, dry tissues', 'solid', 3),
    ('hyper_q', 'hyper_sleep', 'Can''t sleep', NULL, 'solid', 4),

    ('hash_q', 'hash_nourish', 'Nourish first', 'Selenium, vitamin D, minerals', 'solid', 1),
    ('hash_q', 'hash_calm', 'Calm the immune response', NULL, 'solid', 2),
    ('hash_q', 'hash_gut', 'Gut and absorption', 'Malabsorption, leaky gut', 'solid', 3),
    ('hash_q', 'hash_formula', 'Constitutional formulas', NULL, 'solid', 4),

    ('sugar_q', 'sugar_ir', 'Insulin resistance', 'Prediabetes, metabolic syndrome', 'solid', 1),
    ('sugar_q', 'sugar_t2', 'Type 2 diabetes', NULL, 'solid', 2),
    ('sugar_q', 'sugar_t1', 'Type 1 or on insulin', NULL, 'solid', 3),
    ('sugar_q', 'sugar_stress', 'Jittery, stress-driven', 'Burnt out, cravings, caffeine', 'solid', 4),
    ('sugar_q', 'sugar_protect', 'Protect heart, nerves, lipids', 'Neuropathy, blood pressure, cholesterol', 'solid', 5),

    ('adrenal_q', 'adrenal_wired', 'Stuck in overdrive', 'Tired but wired, anxious', 'solid', 1),
    ('adrenal_q', 'adrenal_depleted', 'Depleted', 'Exhausted, sleep doesn''t restore', 'solid', 2),
    ('adrenal_q', 'adrenal_lowbp', 'Exhausted with low blood pressure', NULL, 'solid', 3),

    ('hypo_fat', 'sugar_protect', 'Lipids too', NULL, 'dashed', 1),
    ('hyper_dry', 'adrenal_depleted', 'Burnt out', NULL, 'dashed', 1),
    ('sugar_stress', 'adrenal_wired', 'Cortisol driven', NULL, 'dashed', 1),
    ('hash_calm', 'hyper_heat', 'Same rosmarinic herbs', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('hypo_slow', 'Withania somnifera', NULL::text, 'Most affinity for the foggy, slow, depleted picture (C67)'::text, 1),
    ('hypo_slow', 'Centella asiatica', 'aerial parts', 'Gotu kola: specific for an underfunctioning thyroid (C46)', 2),
    ('hypo_slow', 'Schisandra chinensis', NULL, 'Sour and stimulating for hypothyroid congestion (C58)', 3),
    ('hypo_slow', 'Verbena hastata', NULL, 'Bitter digestive tincture (C67)', 4),
    ('hypo_slow', 'Elettaria cardamomum', NULL, 'Bitter digestive tincture (C67)', 5),
    ('hypo_slow', 'Zingiber officinale', NULL, 'Bitter digestive tincture (C67)', 6),

    ('hypo_mineral', 'Fucus vesiculosus', NULL, 'Specific only with iodine deficiency (BHC Endo, C67, P&P)', 1),
    ('hypo_mineral', 'Laminaria digitata', 'thallus', 'Kombu: small strip in broth; very potent iodine (C25)', 2),
    ('hypo_mineral', 'Medicago sativa', NULL, 'Alfalfa: malabsorption, poor nutritional status (C67)', 3),
    ('hypo_mineral', 'Trifolium pratense', NULL, 'Nourishing infusion with alfalfa (C67)', 4),

    ('hypo_fat', 'Iris versicolor', NULL, 'Blue flag: poor fat metabolism; 10-30 drops (C67)', 1),
    ('hypo_fat', 'Commiphora mukul', NULL, 'Guggul: high LDL plus hypothyroidism (HH W3)', 2),
    ('hypo_fat', 'Glycyrrhiza glabra', NULL, 'Hypolipidemic; not with high blood pressure (C67, HH W4)', 3),
    ('hypo_fat', 'Crataegus spp.', 'berry', 'Cardiovascular tonic (BHC Endo)', 4),
    ('hypo_fat', 'Ginkgo biloba', NULL, 'Cardiovascular tonic (BHC Endo)', 5),
    ('hypo_fat', 'Allium sativum', NULL, 'Cardiovascular tonic (BHC Endo)', 6),

    ('hypo_fluid', 'Phytolacca americana', NULL, 'Poke: low dose; start low and slow (C67, P&P)', 1),
    ('hypo_fluid', 'Iris versicolor', NULL, 'Enlarged thyroid; lymphatic stasis (P&P, C67)', 2),

    ('hypo_mood', 'Withania somnifera', NULL, 'Thyroid-related depression (C17, C52)', 1),
    ('hypo_mood', 'Bacopa monnieri', NULL, 'Mood and memory with hypothyroidism (C17, C52)', 2),
    ('hypo_mood', 'Fucus vesiculosus', NULL, 'Kelp: can be dried into capsules (C17, C52)', 3),
    ('hypo_mood', 'Turnera diffusa', NULL, 'Damiana: thyroid-related depression (C17, C52)', 4),
    ('hypo_mood', 'Panax ginseng', NULL, 'Red ginseng: thyroid-related depression (C17, C52)', 5),
    ('hypo_mood', 'Hypericum perforatum', NULL, 'Antidepressant; check drug interactions (BHC Endo)', 6),
    ('hypo_mood', 'Artemisia vulgaris', NULL, 'Mugwort: antidepressant (BHC Endo)', 7),
    ('hypo_mood', 'Rumex crispus', NULL, 'Yellow dock: hepatic laxative (BHC Endo)', 8),

    ('hyper_heart', 'Lycopus spp.', NULL, 'Bugleweed: the specific; nervous tachycardia (BHC Endo, C67, P&P)', 1),
    ('hyper_heart', 'Leonurus cardiaca', NULL, 'Hyperthyroid cardiac reactions (P&P, C67)', 2),
    ('hyper_heart', 'Scutellaria lateriflora', NULL, 'In the formula (BHC Endo)', 3),
    ('hyper_heart', 'Crataegus spp.', 'berry', 'In the formula (BHC Endo)', 4),

    ('hyper_heat', 'Leonurus cardiaca', NULL, 'Cools an aggravated, hot thyroid (C67, C68)', 1),
    ('hyper_heat', 'Ocimum sanctum', NULL, 'Tulsi: calms T3 uptake; gently cooling (C67, C25, C73)', 2),
    ('hyper_heat', 'Melissa officinalis', NULL, 'Rosmarinic acid (C67, C25)', 3),
    ('hyper_heat', 'Rosmarinus officinalis', NULL, 'Rosmarinic acid (C67, C24)', 4),
    ('hyper_heat', 'Prunella vulgaris', NULL, 'Self-heal: rosmarinic acid (C67)', 5),

    ('hyper_dry', 'Schisandra chinensis', NULL, 'Moistening adaptogen after hyperthyroid burnout (C67)', 1),
    ('hyper_dry', 'Astragalus membranaceus', NULL, 'Moistening; edge of burnout with dry tissues (C67)', 2),
    ('hyper_dry', 'Asparagus racemosus', NULL, 'Shatavari: moistening adaptogen (C67)', 3),

    ('hyper_sleep', 'Valeriana officinalis', NULL, 'In the formula (BHC Endo)', 1),
    ('hyper_sleep', 'Passiflora incarnata', NULL, 'In the formula (BHC Endo)', 2),

    ('hash_nourish', 'Fucus vesiculosus', NULL, 'Capsules in the case plan (C67)', 1),
    ('hash_nourish', 'Medicago sativa', NULL, 'Nourishing infusion (C67)', 2),
    ('hash_nourish', 'Trifolium pratense', NULL, 'Nourishing infusion (C67)', 3),
    ('hash_nourish', 'Urtica dioica', 'leaf', 'Morning juice with lemon balm and fennel (C67)', 4),

    ('hash_calm', 'Rosmarinus officinalis', NULL, 'Modulates T-cells (C67)', 1),
    ('hash_calm', 'Prunella vulgaris', NULL, 'Rosmarinic acid (C67)', 2),
    ('hash_calm', 'Melissa officinalis', NULL, 'Rosmarinic acid (C67)', 3),
    ('hash_calm', 'Ganoderma lucidum', 'mushroom', 'Immune modulating (C67)', 4),

    ('hash_gut', 'Ocimum sanctum', NULL, 'Absorption tincture; see the tulsi caution (C67)', 1),
    ('hash_gut', 'Schisandra chinensis', NULL, 'Absorption tincture (C67)', 2),
    ('hash_gut', 'Withania somnifera', NULL, 'Absorption tincture (C67)', 3),
    ('hash_gut', 'Silybum marianum', 'seed', 'Absorption tincture (C67)', 4),
    ('hash_gut', 'Rosmarinus officinalis', NULL, 'Methylation and nutrient absorption (C67)', 5),
    ('hash_gut', 'Calendula officinalis', NULL, 'Gut healing, leaky gut (C67)', 6),
    ('hash_gut', 'Plantago major', NULL, 'Gut healing, leaky gut (C67)', 7),

    ('hash_formula', 'Commiphora mukul', NULL, 'Stansbury formula (C67)', 1),
    ('hash_formula', 'Fucus vesiculosus', NULL, 'Stansbury formula (C67)', 2),
    ('hash_formula', 'Glycyrrhiza glabra', NULL, 'In three of the case formulas (C67)', 3),
    ('hash_formula', 'Panax ginseng', NULL, 'Stansbury formula (C67)', 4),
    ('hash_formula', 'Iris versicolor', NULL, 'Stansbury formula; low-dose plant (C67)', 5),
    ('hash_formula', 'Avena sativa', 'milky oats', 'Scaffolding or calming, as needed (C67)', 6),
    ('hash_formula', 'Paeonia lactiflora', 'root', 'Reproductive tincture (C67)', 7),
    ('hash_formula', 'Centella asiatica', 'aerial parts', 'Reproductive tincture (C67)', 8),

    ('sugar_ir', 'Cinnamomum spp.', NULL, 'Key herb; helps beta cells use insulin; lowers A1C (C73)', 1),
    ('sugar_ir', 'Panax quinquefolius', NULL, 'Key herb; milder than Asian ginseng; 7-10 days to act (C73)', 2),
    ('sugar_ir', 'Rehmannia glutinosa', NULL, 'Key herb for insulin resistance (C73)', 3),
    ('sugar_ir', 'Momordica charantia', NULL, 'Insulin resistance with high lipids; see profile cautions (C73)', 4),
    ('sugar_ir', 'Berberis vulgaris', NULL, 'Berberine: insulin sensitivity, triglycerides (C73)', 5),
    ('sugar_ir', 'Trigonella foenum-graecum', NULL, 'High doses only; lowers fasting glucose and A1C (C73)', 6),
    ('sugar_ir', 'Astragalus membranaceus', NULL, 'With dong quai; decoct (C73)', 7),
    ('sugar_ir', 'Angelica sinensis', NULL, 'Dong quai: 5 parts to 1 astragalus (C73)', 8),
    ('sugar_ir', 'Dioscorea opposita', 'root', 'Chinese yam: insulin sensitivity (C73)', 9),
    ('sugar_ir', 'Grifola frondosa', 'fruiting body', 'Maitake: high dose (C73, C28)', 10),
    ('sugar_ir', 'Panax ginseng', NULL, 'Small doses; early insulin resistance in older, depleted people (C73, C24)', 11),
    ('sugar_ir', 'Hydrastis canadensis', NULL, 'Berberine, with mucous membrane issues (C73)', 12),
    ('sugar_ir', 'Mahonia aquifolium', 'root', 'Berberine, when an alterative is needed (C73, C71)', 13),

    ('sugar_t2', 'Cinnamomum spp.', NULL, 'Type 2 formula partner (C73, HH W1)', 1),
    ('sugar_t2', 'Gymnema sylvestre', 'leaf', 'Raises insulin; monitor for drops (C73, herb profile)', 2),
    ('sugar_t2', 'Momordica charantia', NULL, 'Type 2 formula partner (C73, HH W1)', 3),
    ('sugar_t2', 'Hibiscus sabdariffa', 'calyx', 'Lowers sugar and blood pressure; not with low BP (C73, herb profile)', 4),
    ('sugar_t2', 'Radix Puerariae', NULL, 'Kudzu: with bitter melon and gymnema (C73)', 5),
    ('sugar_t2', 'Galega officinalis', NULL, 'Goat''s rue: metformin template (C73, BHC Endo)', 6),
    ('sugar_t2', 'Andrographis paniculata', NULL, 'Type 2 with sluggish liver; not in pregnancy (C71)', 7),
    ('sugar_t2', 'Morus alba', NULL, 'Mulberry leaf: European hypoglycemic (BHC Endo)', 8),
    ('sugar_t2', 'Olea europaea', NULL, 'Olive: European hypoglycemic (BHC Endo)', 9),
    ('sugar_t2', 'Allium sativum', NULL, 'European hypoglycemic (BHC Endo)', 10),
    ('sugar_t2', 'Chionanthus virginicus', NULL, 'Fringetree: alimentary glycosuria (P&P)', 11),
    ('sugar_t2', 'Linum usitatissimum', NULL, 'Flax: moistens alongside drying cinnamon (C73)', 12),

    ('sugar_t1', 'Gymnema sylvestre', 'leaf', 'Raises insulin output; only with the prescriber (C73, herb profile)', 1),

    ('sugar_stress', 'Eleutherococcus senticosus', NULL, 'Burnt-out, busy, jittery (C73)', 1),
    ('sugar_stress', 'Ocimum sanctum', NULL, 'Blood sugar with brain fog or low mood; not in hypothyroid (C52, C57)', 2),
    ('sugar_stress', 'Withania somnifera', NULL, 'Constitutional support; blood sugar (C57)', 3),
    ('sugar_stress', 'Bacopa monnieri', NULL, 'Constitutional support; blood sugar (C57)', 4),
    ('sugar_stress', 'Oplopanax horridus', NULL, 'Devil''s club: with patterns of addiction (C73, C52)', 5),
    ('sugar_stress', 'Melissa officinalis', NULL, 'Nervine in the blood sugar case (C73)', 6),

    ('sugar_protect', 'Momordica charantia', NULL, 'Diabetic neuropathy (C73)', 1),
    ('sugar_protect', 'Crataegus spp.', 'berry', 'Added for raised blood pressure (C73)', 2),
    ('sugar_protect', 'Tilia platyphyllos', NULL, 'Linden: added for raised blood pressure (C73)', 3),
    ('sugar_protect', 'Nigella sativa', 'seed', 'Black seed: lipids, with turmeric; CYP interaction (C73)', 4),
    ('sugar_protect', 'Curcuma longa', NULL, 'With black seed for metabolic syndrome (C73)', 5),
    ('sugar_protect', 'Capsicum annuum', NULL, 'After-meal blood sugar and lipids (HH W3)', 6),
    ('sugar_protect', 'Opuntia spp.', 'pad, fruit, flower', 'Nopal juice with celery (C73)', 7),

    ('adrenal_wired', 'Ganoderma lucidum', 'mushroom', 'Metabolizes cortisol stuck in overdrive (C36, C5)', 1),
    ('adrenal_wired', 'Eleutherococcus senticosus', NULL, 'Lowers cortisol (C8, C73)', 2),
    ('adrenal_wired', 'Ocimum sanctum', NULL, 'Lowers cortisol; gentle, not over-stimulating (C8, C46)', 3),
    ('adrenal_wired', 'Verbena hastata', NULL, 'Chronic high-cortisol anxiety (C17)', 4),
    ('adrenal_wired', 'Panax quinquefolius', NULL, 'Helps lower cortisol (C73)', 5),
    ('adrenal_wired', 'Avena sativa', 'straw', 'Oat straw infusion in the cortisol case (C28)', 6),
    ('adrenal_wired', 'Melissa officinalis', NULL, 'In the cortisol case infusion (C28)', 7),

    ('adrenal_depleted', 'Glycyrrhiza glabra', NULL, 'HPA dysregulation; not with high blood pressure (C36, C45, BHC Endo)', 1),
    ('adrenal_depleted', 'Withania somnifera', NULL, 'Can''t restore through sleep (HH W2, C57)', 2),
    ('adrenal_depleted', 'Avena sativa', 'milky oats', 'Moistening; adrenal fatigue and anxiety (C23)', 3),
    ('adrenal_depleted', 'Schisandra chinensis', NULL, 'Regulates cortisol; balances energy (C27)', 4),
    ('adrenal_depleted', 'Panax ginseng', NULL, 'Only if well nourished (C65, C22)', 5),
    ('adrenal_depleted', 'Dioscorea villosa', NULL, 'Wild yam: saponin-rich (BHC Endo)', 6),

    ('adrenal_lowbp', 'Glycyrrhiza glabra', NULL, 'Raises low blood pressure (HH W4)', 1)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'safety', 'warning', 'Cautions',
   '- **Blood sugar herbs** can drop glucose quickly: monitor blood and urine glucose closely (BHC Endo). Medication doses often need lowering with gymnema (herb profile)
- **Cinnamon and fenugreek** work together with pioglitazone (Actos) (C73). **Bitter melon:** not in pregnancy, G6PD deficiency, or children (herb profile)
- **Type 1 diabetes:** avoid or use cautiously blueberry leaf, goldenseal, gymnema (C73). Blueberry leaf may stress the liver (C73)
- **Hypothyroid:** avoid tulsi (cooling to the thyroid) and strong sedatives like hops and valerian (C52, C73, BHC Endo). Motherwort can worsen hypothyroid issues (C18)
- **Bladderwrack** is only truly specific with iodine deficiency (BHC Endo)
- **Licorice:** contraindicated with high blood pressure (BHC Endo, HH W4, C45)
- **Panax ginseng:** can burn out someone who is not well nourished; larger doses can push insulin secretion (C65, C73)
- **Hibiscus:** check for low blood pressure first (C67, herb profile)
- **Blue flag** (10-30 drops) and **poke** (start low and slow) are low-dose plants (C67)
- **Andrographis:** not in pregnancy or when trying to conceive (C71). **Black seed** affects a liver enzyme pathway (C73)
- **Hyperthyroid:** herbs support, not replace, prescription treatment (BHC Endo)', 10),
  (v_fc, 'C', 'warning', 'Tulsi in a Hashimoto''s plan',
   'The C67 case used tulsi in the absorption tincture, while C52 and C73 say to avoid tulsi in hypothyroidism because it cools the thyroid. Check which way the thyroid is leaning before including it.', 10),
  (v_fc, 'D', 'tip', 'Mechanism matters',
   'Insulin sensitizers fit insulin resistance. Gymnema raises insulin output instead, so it is "not ideal for pure insulin resistance". Blueberry leaf slows liver glucose release and does not improve insulin sensitivity (C73).', 10);

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'thyroid', 'Hypo vs Hyper: Which Way Do the Herbs Push?', 'Lookup',
   'Several thyroid herbs suit one direction and not the other.', NULL,
   '{"columns": ["Herb", "Hypothyroid", "Hyperthyroid", "Source"], "rows": [
     {"cells": ["Ashwagandha", "Specific: foggy, slow", "-", "C67"], "node_keys": ["hypo_slow"]},
     {"cells": ["Gotu kola", "Specific for underfunction", "-", "C46"], "node_keys": ["hypo_slow"]},
     {"cells": ["Bladderwrack", "Only with iodine deficiency", "-", "BHC Endo, C67"], "node_keys": ["hypo_mineral"]},
     {"cells": ["Bugleweed", "-", "The specific; metabolic cooler", "BHC Endo, C67"], "node_keys": ["hyper_heart"]},
     {"cells": ["Motherwort", "Can worsen hypothyroid issues", "Cools a hot thyroid", "C18, C68"], "node_keys": ["hyper_heart", "hyper_heat"]},
     {"cells": ["Tulsi", "Avoid: cools the thyroid", "Calms T3 uptake", "C52, C67"], "node_keys": ["hyper_heat"]},
     {"cells": ["Lemon balm, rosemary, self-heal", "No harm", "More indicated", "C67"], "node_keys": ["hyper_heat", "hash_calm"]},
     {"cells": ["Hops, valerian", "Avoid: too sedating", "Valerian for sleep", "BHC Endo"], "node_keys": ["hyper_sleep"]}
   ]}'::jsonb,
   NULL, 10),
  (v_fc, 'sugar', 'Blood Sugar Herbs by Mechanism', 'Lookup',
   'From the Blood Sugar class (C73).', NULL,
   '{"columns": ["Herb", "How it works", "Best fit", "Source"], "rows": [
     {"cells": ["Cinnamon", "Helps beta cells use insulin; lowers A1C", "Insulin resistance, metabolic syndrome; drying", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["American ginseng", "Insulin sensitizer; lowers cortisol", "Milder, more neutral than Asian ginseng", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["Panax ginseng", "Insulin sensitizer; lowers cortisol", "Older, depleted people; small doses", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["Fenugreek", "Insulin sensitizer; lowers LDL", "High doses, in food", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["Barberry, Oregon grape, goldenseal", "Berberine: insulin sensitivity, triglycerides", "Pick by skin, kidney, or mucous membrane picture", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["Bitter melon", "Lowers sugar and cholesterol", "Insulin resistance with high lipids; neuropathy", "C73"], "node_keys": ["sugar_ir", "sugar_protect"]},
     {"cells": ["Gymnema", "Raises insulin levels", "Insulin-dependent diabetes; not pure insulin resistance", "C73"], "node_keys": ["sugar_t2", "sugar_t1"]},
     {"cells": ["Goat''s rue", "Slows gut glucose absorption; raises tissue uptake", "Type 2; metformin template", "C73"], "node_keys": ["sugar_t2"]},
     {"cells": ["Blueberry leaf", "Slows liver glucose release", "Use cautiously; not for insulin resistance", "C73"], "node_keys": ["sugar_t1"]},
     {"cells": ["Eleuthero", "Lowers cortisol; insulin sensitizer", "Burnt-out, jittery", "C73"], "node_keys": ["sugar_stress"]}
   ]}'::jsonb,
   NULL, 20),
  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Bugleweed 4, motherwort 2, skullcap 2, hawthorn 1", "Hyperthyroidism; up to 5 ml 3x/day", "BHC Endo"], "node_keys": ["hyper_heart"]},
     {"cells": ["Valerian, passionflower (1 part each)", "Insomnia with hyperthyroidism; 5-15 ml before bed", "BHC Endo"], "node_keys": ["hyper_sleep"]},
     {"cells": ["Guggul, bladderwrack, licorice, Panax ginseng, blue flag (equal parts)", "Stansbury Hashimoto''s formula; 1-2 droppers 3-5x/day for months", "C67"], "node_keys": ["hash_formula"]},
     {"cells": ["Tulsi, schisandra, ashwagandha, milk thistle, rosemary", "Absorption tincture (thyroid case)", "C67"], "node_keys": ["hash_gut"]},
     {"cells": ["Blue vervain, cardamom, ginger", "Bitter digestive tincture (thyroid case)", "C67"], "node_keys": ["hash_gut", "hypo_slow"]},
     {"cells": ["Ashwagandha, milky oats, licorice", "Adaptogen and nervine tincture (thyroid case)", "C67"], "node_keys": ["hash_formula"]},
     {"cells": ["White peony, cinnamon, burdock, licorice, gotu kola", "Reproductive tincture (thyroid case)", "C67"], "node_keys": ["hash_formula"]},
     {"cells": ["Alfalfa, red clover", "Nourishing infusion (thyroid case)", "C67"], "node_keys": ["hash_nourish"]},
     {"cells": ["Bitter melon, American ginseng, cinnamon, holy basil, barberry", "Insulin resistance", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["Dong quai 5 : astragalus 1, decocted", "Insulin sensitivity; 2-4 ml 3x/day", "C73"], "node_keys": ["sugar_ir"]},
     {"cells": ["Cinnamon, gymnema, bitter melon, hibiscus", "Type 2 diabetes", "C73"], "node_keys": ["sugar_t2"]},
     {"cells": ["Bitter melon, gymnema, fenugreek, kudzu", "Type 2 diabetes", "C73"], "node_keys": ["sugar_t2"]},
     {"cells": ["Oat straw 3, tulsi 2, lemon balm 1 (hot-to-cold infusion)", "Elevated cortisol, PTSD case", "C28"], "node_keys": ["adrenal_wired"]}
   ]}'::jsonb,
   NULL, 30),
  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Endo", "BHC Endocrine materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C2", "BHC Class 2 - Herbal Actions I"]},
     {"cells": ["C8", "BHC Class 8 - Immune System I"]},
     {"cells": ["C17, C52", "BHC Classes 17 and 52 - Nervous System"]},
     {"cells": ["C18, C23", "BHC Classes 18 and 23 - Cardiovascular"]},
     {"cells": ["C22, C57, C65", "BHC Classes 22, 57, 65 - Reproductive, Fertility"]},
     {"cells": ["C24, C25, C27, C28", "BHC Classes 24-28 - Healthy Aging, Seaweed and Menopause, Nutrition, Urinary 2"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C45, C46, C58", "BHC Classes 45, 46, 58 - Liver, Digestive IV, Ayurveda"]},
     {"cells": ["C50", "BHC Class 50 - Respiratory IV and Supplements"]},
     {"cells": ["C67", "BHC Class 67 - Thyroid"]},
     {"cells": ["C68", "BHC Class 68 - Integumentary III"]},
     {"cells": ["C71", "BHC Class 71 - PMOS"]},
     {"cells": ["C73", "BHC Class 73 - Blood Sugar and Stroke Case Study Presentations"]},
     {"cells": ["HH W1-W4", "Herbal Heart Health (Rosalee), Weeks 1-4"]}
   ]}'::jsonb,
   NULL, 40);

  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('ashwagandha', 'Withania somnifera', NULL::text),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('blue vervain', 'Verbena hastata', NULL),
    ('cardamom', 'Elettaria cardamomum', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('bladderwrack', 'Fucus vesiculosus', NULL),
    ('kelp', 'Fucus vesiculosus', NULL),
    ('kombu', 'Laminaria digitata', 'thallus'),
    ('alfalfa', 'Medicago sativa', NULL),
    ('red clover', 'Trifolium pratense', NULL),
    ('blue flag', 'Iris versicolor', NULL),
    ('guggul', 'Commiphora mukul', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('poke', 'Phytolacca americana', NULL),
    ('bacopa', 'Bacopa monnieri', NULL),
    ('damiana', 'Turnera diffusa', NULL),
    ('red ginseng', 'Panax ginseng', NULL),
    ('Panax ginseng', 'Panax ginseng', NULL),
    ('Asian ginseng', 'Panax ginseng', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('mugwort', 'Artemisia vulgaris', NULL),
    ('yellow dock', 'Rumex crispus', NULL),
    ('butternut', 'Juglans cinerea', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('bugleweed', 'Lycopus spp.', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('holy basil', 'Ocimum sanctum', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('self-heal', 'Prunella vulgaris', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('shatavari', 'Asparagus racemosus', NULL),
    ('passionflower', 'Passiflora incarnata', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('milk thistle', 'Silybum marianum', 'seed'),
    ('calendula', 'Calendula officinalis', NULL),
    ('plantain', 'Plantago major', NULL),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('oat straw', 'Avena sativa', 'straw'),
    ('white peony', 'Paeonia lactiflora', 'root'),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('American ginseng', 'Panax quinquefolius', NULL),
    ('rehmannia', 'Rehmannia glutinosa', NULL),
    ('bitter melon', 'Momordica charantia', NULL),
    ('barberry', 'Berberis vulgaris', NULL),
    ('fenugreek', 'Trigonella foenum-graecum', NULL),
    ('dong quai', 'Angelica sinensis', NULL),
    ('Chinese yam', 'Dioscorea opposita', 'root'),
    ('maitake', 'Grifola frondosa', 'fruiting body'),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('gymnema', 'Gymnema sylvestre', 'leaf'),
    ('hibiscus', 'Hibiscus sabdariffa', 'calyx'),
    ('kudzu', 'Radix Puerariae', NULL),
    ('goat''s rue', 'Galega officinalis', NULL),
    ('andrographis', 'Andrographis paniculata', NULL),
    ('mulberry leaf', 'Morus alba', NULL),
    ('olive', 'Olea europaea', NULL),
    ('bilberry', 'Vaccinium myrtillus', NULL),
    ('blueberry leaf', 'Vaccinium myrtillus', NULL),
    ('garlic', 'Allium sativum', NULL),
    ('flax', 'Linum usitatissimum', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('eleuthero', 'Eleutherococcus senticosus', NULL),
    ('devil''s club', 'Oplopanax horridus', NULL),
    ('linden', 'Tilia platyphyllos', NULL),
    ('black seed', 'Nigella sativa', 'seed'),
    ('turmeric', 'Curcuma longa', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('wild yam', 'Dioscorea villosa', NULL),
    ('fringetree', 'Chionanthus virginicus', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '495: loaded flowchart %', v_slug;
END $$;
