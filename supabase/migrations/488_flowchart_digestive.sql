-- 488: Digestive Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on digestion (mainly C5, C7, C42 Digestion I-III, C33 Food Sensitivities)
--   - Digestive disorders: Functional Dyspepsia, GERD, Gastritis, Peptic Ulcers, Hiatus Hernia,
--     Constipation, Diarrhea, IBS, Ulcerative Colitis, Diverticulitis, Hemorrhoids, Cholecystitis,
--     Cholelithiasis, Jaundice, Chronic Hepatitis, Cirrhosis, Intestinal Parasites
--     (notes, actions indicated, specific remedies, prescriptions)
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added. Comfrey root appears only inside the BHC prescriptions;
-- celandine and lobelia are left out as recommendations. See the review notes.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'digestive-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Digestive Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Digestive System materials',
    'A draft built from everything the app holds about digestion: class note snippets (mainly Digestion I-III and Food Sensitivities) and the Digestive disorder entries. Tags like (C7) or (BHC Digestive) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick where the trouble is. Many branches ask whether the picture runs hot or cold, damp or dry: your Digestion II notes (C7) sort diarrhea and constipation this way. Gut complaints overlap, so walk every branch that fits, and look at the liver when digestion is sluggish.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Where Is the Trouble?"},
      {"key": "A",      "label": "A. Stomach and Upper Digestion"},
      {"key": "B",      "label": "B. Gas, Bloating, Cramping"},
      {"key": "C",      "label": "C. Constipation"},
      {"key": "D",      "label": "D. Diarrhea"},
      {"key": "E",      "label": "E. Chronic Gut Conditions"},
      {"key": "F",      "label": "F. Liver and Gallbladder"},
      {"key": "G",      "label": "G. Pregnancy and Children"}
    ]'::jsonb,
    '{
      "stop": "Caution / get checked",
      "neutral": "General, pregnancy, children",
      "heat": "Stomach",
      "empty_heat": "Gas and bloating",
      "stuck": "Constipation",
      "cold": "Diarrhea",
      "damp": "Chronic gut",
      "rhythm": "Liver and gallbladder"
    }'::jsonb,
    40
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Digestive, C2, C5, C42'::text,
     'Read the cautions below before choosing herbs.'::text, 10),
    ('where', 'question', 'start', 'neutral', 'Where is the trouble?', 'C5',
     '- When working with the digestive system, alcohol can be irritating: prefer glycerites, honeys, or vinegars (C5)', 20),

    -- A. Stomach and upper digestion
    ('upper_q', 'question', 'A', 'heat', 'What is the stomach doing?', 'BHC Digestive',
     '- Indigestion mostly comes from eating too much or too fast, high-fat foods, or eating while stressed. Smoking, alcohol, irritating medications, fatigue, ongoing stress, and exercising on a full stomach add to it (BHC Digestive)
- Often a simple tea of one fresh remedy is the best treatment (BHC Digestive)', 100),
    ('heartburn', 'pattern', 'A', 'heat', 'Heartburn and Reflux', 'BHC Digestive, C17, C23, C33, P&P',
     '- Formula: marshmallow 2, calendula 1, chamomile 1; up to 5 ml 3x/day. Sip chamomile infusion through the day, or take a cold infusion of marshmallow root whenever needed (BHC Digestive)
- Hiatus hernia formula: comfrey root, marshmallow root, meadowsweet, 1 part each; add a carminative nervine such as valerian if stress is a big part (BHC Digestive)
- Aloe juice with electrolytes and a little lime supports the gut lining in heartburn (C33)', 110),
    ('ulcer', 'pattern', 'A', 'heat', 'Gastritis and Ulcers', 'BHC Digestive, C7, C22, P&P',
     '- Gastritis formula: marshmallow 3, meadowsweet 1, chamomile 1; 5 ml total in divided doses 3x/day (BHC Digestive)
- Ulcer, step 1 (calm and start healing): comfrey root, marshmallow root, chamomile, 1 part each; 5 ml 3x/day. Chamomile infusion on an empty stomach reverses the ulcerative process (BHC Digestive)
- Ulcer, step 2 (tone and finish healing): goldenseal 1, comfrey 2, chamomile 2 (BHC Digestive)
- Ulcer-healing formula: plantain, calendula, marshmallow root, taken with applesauce (C22)
- Herbs that inhibit H. pylori: artichoke, cinnamon, clove, cranberry, ginger, goldenseal, olive leaf, oregano, sage, thyme, turmeric (C7)
- **Not better within a week? Get a diagnosis** (BHC Digestive)', 120),
    ('sluggish_temp', 'question', 'A', 'heat', 'Sluggish digestion: does the person run warm or cold?', 'C5, C36, C42, BHC Digestive',
     '- Bitters are fundamentally cooling; for a cold person start with warming carminatives instead (C42)
- Dyspepsia formula: chamomile, peppermint, gentian, valerian, 1 part each; 2.5 ml 10 minutes before eating (BHC Digestive)', 130),
    ('bitters_hot', 'pattern', 'A', 'heat', 'Runs Warm: Cooling Bitters', 'C5, C33, C36, C42',
     '- Take bitters before meals: dandelion root or leaf, artichoke leaf (C33)
- Blue vervain is a gentler bitter than gentian (C42)
- If bitters cause nausea, switch to carminatives: ginger, lemon balm, catnip (C5)', 140),
    ('bitters_cold', 'pattern', 'A', 'heat', 'Runs Cold: Warming Bitters and Carminatives', 'C5, C7, C33, C36, C42',
     '- Warming carminative approach: cold infusion of marshmallow with cinnamon and cardamom first (C42)
- Rekindle digestive fire with warm, well-spiced meals: ginger, turmeric, cinnamon, fennel, coriander, cumin (C33)
- Low stomach acid (hypochlorhydria): carminatives such as cardamom, cinnamon, catnip, lemon balm, lavender, peppermint, rosemary, sage (C7)', 150),
    ('nausea', 'pattern', 'A', 'heat', 'Nausea', 'C5, C7, C9, C25, C27',
     '- Fresh ginger is preferred for digestion; dry ginger is concentrated heat (C7)
- Nausea and bloating before meals responded to bitters (artichoke) in a case (C25)
- Lobelia is an emetic, not an antiemetic (C7)', 160),

    -- B. Gas, bloating, cramping
    ('gas_q', 'question', 'B', 'empty_heat', 'What goes with the gas?', 'C1, C5',
     '- Carminatives are rich in volatile oils and move energy downward; take them after meals (C2, C5)
- Always cover infusions to trap the volatile oils (C1)', 200),
    ('gas_meals', 'pattern', 'B', 'empty_heat', 'Gas and Bloating After Meals', 'C5, C7, C15, C25',
     '- Fennel seed: keep a bowl on the table (C7)
- Peppermint tea after eating (C7)
- Kombu cooked with beans reduces gas (C25)', 210),
    ('gas_nervous', 'pattern', 'B', 'empty_heat', 'Bloating Tied to Stress', 'C5, C7, C25, C33',
     '- Chamomile for gut-brain triggers: up to 1 tsp of tincture or glycerite at trigger time for almost immediate relief (C5)
- Chamomile, linden, and fennel glycerite for gas and bloating after meals with restlessness (C25)', 220),
    ('cramping', 'pattern', 'B', 'empty_heat', 'Cramping and Colic Pain', 'C5, C15, P&P', NULL, 230),
    ('distension', 'pattern', 'B', 'empty_heat', 'Fullness, Distension, Belching', 'C7, P&P', NULL, 240),

    -- C. Constipation
    ('constip_q', 'question', 'C', 'stuck', 'What kind of constipation?', 'C7, BHC Digestive',
     '- Your Digestion II notes sort constipation as hot and dry, cold and dry, or deficient and laxative-dependent (C7)
- General formula: yellow dock 2, dandelion root 2, aniseed 1; up to 5 ml 3x/day (BHC Digestive)', 300),
    ('constip_hot', 'pattern', 'C', 'stuck', 'Hot and Dry', 'C7, C23',
     '- Cooling demulcents moisten a hot, dry gut (C7)', 310),
    ('constip_cold', 'pattern', 'C', 'stuck', 'Cold and Dry', 'C7, C23, C58, C65',
     '- Use dong quai, fenugreek, and licorice as decoctions (C7)
- Ginger activates the migrating motor complex and gets the bowel moving; good for people who run cold (C58, C65)', 320),
    ('constip_sluggish', 'pattern', 'C', 'stuck', 'Sluggish, Stagnant Bowel', 'C5, C22, C36, C42, C58',
     '- Yellow color points to bile; stagnation tends toward constipation (C22)
- Yellow dock and rhubarb root are the gentler bitter laxatives (C42)
- Yellow dock needs a heated decoction to extract; a glycerite, bitter formula, or syrup masks its taste (C46)', 330),
    ('constip_spastic', 'pattern', 'C', 'stuck', 'Tense, Spastic Bowel', 'C42',
     '- Relax the smooth muscle of the gut when tension holds things up (C42)', 340),
    ('constip_dependent', 'pattern', 'C', 'stuck', 'Deficient or Laxative-Dependent', 'C7, C33, C42',
     '- Psyllium husk is a bulking laxative: only with plenty of water (C7, C33)
- Cascara and senna are potent laxatives: a last resort (C42)', 350),

    -- D. Diarrhea
    ('diarrhea_q', 'question', 'D', 'cold', 'What kind of diarrhea?', 'C2, C7, BHC Digestive',
     '- Diarrhea is a wet, hot tissue state, so cold, drying astringents fit (C2)
- Formula: agrimony, cranesbill, chamomile, 1 part each, as an infusion through the day until symptoms subside (BHC Digestive)', 400),
    ('diar_hot', 'pattern', 'D', 'cold', 'Hot and Damp: Sudden, Acute', 'C5, C7, C28, BHC Digestive',
     '- Blackberry root is the best astringent for acute diarrhea and food poisoning: use it temporarily for the acute phase, then move to elimination herbs (C5)
- Oak is a stronger astringent: only as a last resort (BHC Digestive)', 410),
    ('diar_cold', 'pattern', 'D', 'cold', 'Cold and Damp', 'C7, C23, P&P',
     '- Cinnamon slows transit time and can be used preventively (C23)
- Myrrh: small amounts of the resin, extracted in 75-90% alcohol (C7)', 420),
    ('diar_spasm', 'pattern', 'D', 'cold', 'Spasmodic, Cramping', 'C42, P&P',
     '- For severe spasm, add wild yam or cramp bark (C42)', 430),
    ('diar_chronic', 'pattern', 'D', 'cold', 'Chronic or Recurring', 'BHC Digestive, C1, C42, P&P',
     '- Meadowsweet may be the best gentle overall treatment, toning the lining of the small intestine (BHC Digestive)
- Chronic immune support: reishi, astragalus (C42)
- St. John''s wort as a nervine, as long as it isn''t contraindicated (C42)', 440),
    ('diar_microbial', 'pattern', 'D', 'cold', 'Infection Suspected', 'C42, C45', NULL, 450),

    -- E. Chronic gut conditions
    ('gut_q', 'question', 'E', 'damp', 'Which chronic gut condition?', NULL, NULL, 500),
    ('ibs', 'pattern', 'E', 'damp', 'Irritable Bowel Syndrome', 'BHC Digestive, C1',
     '- IBS: cramping, gas, bloating, and changing bowel habits; constipation, diarrhea, or both in turn (BHC Digestive)
- Look at stress, food intolerances (wheat, corn, dairy, coffee, tea, citrus), and occasionally infection or parasites. Fat strongly stimulates colonic contractions (BHC Digestive)
- Formula: bayberry 2, mugwort 1, chamomile 1, peppermint 1, wild yam 1, valerian 1; 5 ml 3x/day, plus a warm carminative nervine infusion often (BHC Digestive)', 510),
    ('leaky_gut', 'pattern', 'E', 'damp', 'Leaky Gut and Food Sensitivities', 'C5, C22, C33, C67',
     '- Demulcents soothe and protect the lining; a full reset can take about 6 months (C5)
- Plantain allows the gaps to close; plantain, calendula, and marshmallow root together heal the gut (C22, C67)
- Nervines for the nervous system side of food sensitivity: chamomile, lemon balm, catnip, passionflower, skullcap, blue vervain (C33)', 520),
    ('ibd', 'pattern', 'E', 'stop', 'Crohn''s or Ulcerative Colitis', 'BHC Digestive, C73, P&P',
     '- Inflammatory bowel disease covers two chronic disorders, Crohn''s and ulcerative colitis: work alongside the diagnosis (BHC Digestive)
- Formula: bayberry 2, wild yam 2, comfrey 2, valerian 1, agrimony 1, chamomile 1; 5 ml 3x/day, with at least one raw garlic clove a day and a warm carminative nervine infusion often (BHC Digestive)', 530),
    ('diverticulitis', 'pattern', 'E', 'damp', 'Diverticulitis', 'BHC Digestive',
     '- Pain and tenderness with constipation alternating with diarrhea; tied to low-fiber diets and straining (BHC Digestive)
- Formula: wild yam 2, valerian 1, cramp bark 1, peppermint 1; 5 ml 3x/day. Sip chamomile or peppermint infusion; eat one raw garlic clove a day (BHC Digestive)', 540),
    ('dysbiosis', 'pattern', 'E', 'damp', 'Dysbiosis, SIBO, Parasites', 'C1, C2, C45, P&P',
     '- Anthelmintics at high doses need kidney support; watch for die-off (Herx) reactions (C2)', 550),
    ('hemorrhoids', 'pattern', 'E', 'damp', 'Hemorrhoids', 'BHC Digestive, P&P',
     '- Avoiding constipation is often the key (BHC Digestive)
- Formula: ginkgo, horse chestnut, dandelion, goldenseal, cranesbill, 1 part each; 5 ml 3x/day (BHC Digestive)
- Topical: horse chestnut tincture 10 ml with distilled witch hazel 80 ml, after every bowel movement; calendula, St. John''s wort, chamomile, plantain, or yarrow salves also help (BHC Digestive)', 560),

    -- F. Liver and gallbladder
    ('liver_q', 'question', 'F', 'rhythm', 'What is the liver and gallbladder picture?', 'C2, C33',
     '- Choleretics (dandelion root, artichoke, turmeric) increase bile production and are safer with gallstone risk; strong cholagogues (barberry) force bile release and can trigger pain or an attack (C2)
- Bitters before meals: dandelion root or leaf, artichoke leaf (C33)', 600),
    ('liver_sluggish', 'pattern', 'F', 'rhythm', 'Sluggish Liver, Poor Fat Digestion', 'C2, C45, C46, C67, C68, C71',
     '- Signs: coated tongue, liver tenderness, slow digestion, forehead headache, fatigue, trouble digesting fats (C45, C67, C68)
- Liver tea: burdock 2, astragalus 2, dandelion 1, orange peel 1, fennel 1, licorice 1 (C45)
- Dandelion root: 2-4 ml twice daily for liver, GI stimulation, and bile flow (C46)', 610),
    ('liver_excess', 'pattern', 'F', 'rhythm', 'Liver Heat, Stagnation, Fatty Liver', 'C17, C36, C45, C46, C73',
     '- Liver excess: stimulate bile without stimulating liver metabolism (C36)
- Liver Qi stagnation: frustration, side pain, indecision, hormonal dysregulation (C46)', 620),
    ('gallbladder', 'pattern', 'F', 'stop', 'Gallbladder Trouble and Gallstones', 'BHC Digestive, C2, C45',
     '- Gallbladder attack: severe pain in the upper right abdomen, radiating to the right shoulder blade, often with nausea and vomiting. Strong pain relief may be needed in severe cases (BHC Digestive)
- Diet and stress management are critical (BHC Digestive)
- Formula: wild yam 2, fringetree 2, valerian 2, dandelion root 1, black root 1; up to 5 ml 3x/day, with chamomile infusion through the day and milk thistle (140 mg silymarin 3x/day) (BHC Digestive)
- Avoid strong cholagogues such as barberry with gallstones (C2)', 630),
    ('liver_disease', 'pattern', 'F', 'stop', 'Diagnosed Liver Disease', 'BHC Digestive, C45',
     '- Hepatitis, cirrhosis, and jaundice need diagnosis and medical care; herbs support (BHC Digestive)
- Chronic hepatitis formula: dandelion root 2, milk thistle 2, echinacea 1, mugwort 1, fringetree 1; start at 2.5 ml 3x/day and build to 5 ml (BHC Digestive)
- In cirrhosis, the alcohol in tinctures may be a problem: use glycerites, or put the dose in hot water so the alcohol evaporates (BHC Digestive)', 640),

    -- G. Pregnancy and children
    ('special_q', 'question', 'G', 'neutral', 'Pregnancy or a child?', NULL, NULL, 700),
    ('preg_digest', 'pattern', 'G', 'neutral', 'Digestion in Pregnancy', 'C22, C65',
     '- Escalate one step at a time: marshmallow root first, then dandelion root, then yellow dock (C22, C65)
- Heartburn: marshmallow root (C22, C65)
- Nausea: ginger as tea, candy, or capsules; chamomile with peppermint (C22, C65)
- Stomach cramps: chamomile first, peppermint if not enough, wild yam if severe or with a history of miscarriage. Stomach cramps can trigger uterine cramps (C22, C65)
- Peppermint as tea only, not essential oil (C65)', 710),
    ('infant_colic', 'pattern', 'G', 'neutral', 'Infant Colic', 'C1, C2, C15, C19',
     '- Colic tincture: dandelion root 2, licorice 1, fennel 1, peppermint 1. 3-4 drops at 2-3 months, 4-6 drops at 3-4 months, 6-8 drops from 4 months (C15)
- Lavender oil massage and warm baths with lavender oil (C15)
- Fennel''s carminative action passes through breast milk to the baby (C1)', 720),
    ('child_bowel', 'pattern', 'G', 'neutral', 'A Child with Diarrhea or Constipation', 'C15',
     '- Diarrhea: gut healing tea of catnip, chamomile, ginger, fennel; blackberry root (leaf is gentler) with plenty of fluids and a simple diet (C15)
- Constipation: bulk builders such as flax, Irish moss, licorice, marshmallow; or a "bulk-building candy" of licorice, fennel, marshmallow root, psyllium seed, and dried fruit (C15)', 730)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'where', 'Checked, continue', NULL::text, 'solid', 1),

    ('where', 'upper_q', 'Stomach and upper digestion', 'Heartburn, stomach pain, slow digestion, nausea', 'solid', 1),
    ('where', 'gas_q', 'Gas, bloating, cramping', NULL, 'solid', 2),
    ('where', 'constip_q', 'Constipation', NULL, 'solid', 3),
    ('where', 'diarrhea_q', 'Diarrhea', NULL, 'solid', 4),
    ('where', 'gut_q', 'A chronic gut condition', 'IBS, leaky gut, IBD, diverticulitis, dysbiosis, hemorrhoids', 'solid', 5),
    ('where', 'liver_q', 'Liver and gallbladder', 'Sluggish fat digestion, liver heat, gallbladder', 'solid', 6),
    ('where', 'special_q', 'Pregnancy or a child', NULL, 'solid', 7),

    ('upper_q', 'heartburn', 'Burning, heartburn, reflux', 'Stomach acid coming up; burning; belching', 'solid', 1),
    ('upper_q', 'ulcer', 'Stomach pain, gastritis, ulcer', 'Red, hot, irritated, inflamed stomach lining', 'solid', 2),
    ('upper_q', 'sluggish_temp', 'Slow, heavy digestion', 'Low appetite, heaviness after meals, low stomach acid', 'solid', 3),
    ('upper_q', 'nausea', 'Nausea', NULL, 'solid', 4),

    ('sluggish_temp', 'bitters_hot', 'Runs warm', 'Warm or hot constitution', 'solid', 1),
    ('sluggish_temp', 'bitters_cold', 'Runs cold', 'Cold constitution, sluggish metabolism', 'solid', 2),

    ('gas_q', 'gas_meals', 'Gas after meals', 'Gas and bloating after eating', 'solid', 1),
    ('gas_q', 'gas_nervous', 'Bloating tied to stress', 'Nervous system and bloating go together', 'solid', 2),
    ('gas_q', 'cramping', 'Cramping, colic pain', 'Colicky pain and spasm', 'solid', 3),
    ('gas_q', 'distension', 'Fullness, distension, belching', 'Gastric distension, belching, flatulence', 'solid', 4),

    ('constip_q', 'constip_hot', 'Hot and dry', 'Heat with dry, hard stool', 'solid', 1),
    ('constip_q', 'constip_cold', 'Cold and dry', 'Cold, dry, slow', 'solid', 2),
    ('constip_q', 'constip_sluggish', 'Sluggish, stagnant', 'Stagnation, low bile, slow peristalsis', 'solid', 3),
    ('constip_q', 'constip_spastic', 'Tense, spastic', 'Tension holding things up', 'solid', 4),
    ('constip_q', 'constip_dependent', 'Deficient or laxative-dependent', 'Weak bowel; relies on laxatives', 'solid', 5),

    ('diarrhea_q', 'diar_hot', 'Hot and damp, sudden', 'Sudden onset, smelly, food poisoning', 'solid', 1),
    ('diarrhea_q', 'diar_cold', 'Cold and damp', 'Cold, loose, over-relaxed', 'solid', 2),
    ('diarrhea_q', 'diar_spasm', 'Spasmodic, cramping', 'Cramping with loose stool', 'solid', 3),
    ('diarrhea_q', 'diar_chronic', 'Chronic or recurring', NULL, 'solid', 4),
    ('diarrhea_q', 'diar_microbial', 'Infection suspected', 'Microbial cause, food poisoning, protozoa', 'solid', 5),

    ('gut_q', 'ibs', 'IBS', 'Cramping, gas, bloating, changing bowel habits', 'solid', 1),
    ('gut_q', 'leaky_gut', 'Leaky gut, food sensitivities', NULL, 'solid', 2),
    ('gut_q', 'ibd', 'Crohn''s or ulcerative colitis', NULL, 'solid', 3),
    ('gut_q', 'diverticulitis', 'Diverticulitis', 'Pain, tenderness, alternating bowel habits', 'solid', 4),
    ('gut_q', 'dysbiosis', 'Dysbiosis, SIBO, parasites', NULL, 'solid', 5),
    ('gut_q', 'hemorrhoids', 'Hemorrhoids', NULL, 'solid', 6),

    ('liver_q', 'liver_sluggish', 'Sluggish, poor fat digestion', 'Coated tongue, liver tenderness, slow digestion, fat intolerance', 'solid', 1),
    ('liver_q', 'liver_excess', 'Liver heat or stagnation', 'Frustration, heat, stagnation, fatty liver', 'solid', 2),
    ('liver_q', 'gallbladder', 'Gallbladder or gallstones', 'Upper right pain, gallstones', 'solid', 3),
    ('liver_q', 'liver_disease', 'Diagnosed liver disease', 'Hepatitis, cirrhosis, jaundice', 'solid', 4),

    ('special_q', 'preg_digest', 'Pregnancy', NULL, 'solid', 1),
    ('special_q', 'infant_colic', 'Infant colic', NULL, 'solid', 2),
    ('special_q', 'child_bowel', 'A child with diarrhea or constipation', NULL, 'solid', 3),

    -- Cross-links
    ('constip_sluggish', 'liver_sluggish', 'Look at the liver', NULL, 'dashed', 1),
    ('ibs', 'gas_nervous', 'Stress and bloating', NULL, 'dashed', 1),
    ('ibs', 'leaky_gut', 'Food sensitivities', NULL, 'dashed', 2),
    ('constip_dependent', 'hemorrhoids', 'With hemorrhoids', NULL, 'dashed', 1),
    ('nausea', 'liver_sluggish', 'Nausea with fats', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('heartburn', 'Althaea officinalis', NULL::text, 'Cooling demulcent, specific for heartburn; cold infusion of the root (C23, BHC Digestive)'::text, 1),
    ('heartburn', 'Filipendula ulmaria', NULL, 'Belching and esophageal burning (P&P)', 2),
    ('heartburn', 'Matricaria recutita', NULL, 'Sipped through the day; heartburn and indigestion insomnia (BHC Digestive, C17)', 3),
    ('heartburn', 'Calendula officinalis', NULL, 'In the reflux formula (BHC Digestive)', 4),
    ('heartburn', 'Aloe vera', NULL, 'Supports the gut lining in heartburn (C33)', 5),

    ('ulcer', 'Althaea officinalis', NULL, 'Heals gastric mucosa; gastric irritation and ulcers (C2, C7)', 1),
    ('ulcer', 'Matricaria recutita', NULL, 'Infusion on an empty stomach (BHC Digestive)', 2),
    ('ulcer', 'Filipendula ulmaria', NULL, 'Dyspepsia with too much stomach acid (P&P)', 3),
    ('ulcer', 'Calendula officinalis', NULL, 'Heals gastric mucosa (C3, C7)', 4),
    ('ulcer', 'Plantago major', NULL, 'In the ulcer-healing formula (C22)', 5),
    ('ulcer', 'Ulmus rubra', NULL, 'Gastric and duodenal ulcer, gastritis (P&P)', 6),
    ('ulcer', 'Glycyrrhiza glabra', NULL, 'Heals gastric mucosa (C7)', 7),
    ('ulcer', 'Hydrastis canadensis', NULL, 'Heals mucosa and inhibits H. pylori; step 2 of ulcer care (C7, BHC Digestive)', 8),
    ('ulcer', 'Centella asiatica', 'aerial parts', 'When tissue is red, hot, irritated, inflamed; not in pregnancy (C7, herb profile)', 9),

    ('bitters_hot', 'Gentiana lutea', NULL, 'Most bitter; cooling (C5, C36)', 1),
    ('bitters_hot', 'Mahonia aquifolium', 'root', 'Cooling, liver-supporting bitter (C36)', 2),
    ('bitters_hot', 'Cynara scolymus', NULL, 'Bitters before meals (C33, C36)', 3),
    ('bitters_hot', 'Taraxacum officinale', 'root', 'Cooling bitter; slightly sweet (C5, C33)', 4),
    ('bitters_hot', 'Arctium lappa', NULL, 'Cooling, least bitter; prebiotic inulin (C5)', 5),
    ('bitters_hot', 'Verbena hastata', NULL, 'Gentler than gentian (C42)', 6),

    ('bitters_cold', 'Zingiber officinale', NULL, 'Start with warming carminatives (C42)', 1),
    ('bitters_cold', 'Angelica archangelica', NULL, 'Warming bitter; upper GI deficiency (C5, C36)', 2),
    ('bitters_cold', 'Citrus sinensis', NULL, 'Orange peel: warming bitter (C5, C33)', 3),
    ('bitters_cold', 'Elettaria cardamomum', NULL, 'Warming carminative; low stomach acid (C7, C42)', 4),
    ('bitters_cold', 'Cinnamomum spp.', NULL, 'Warming carminative; slows peristalsis (C42, C48)', 5),
    ('bitters_cold', 'Zanthoxylum americanum', NULL, 'Functional digestive stimulant (C36)', 6),
    ('bitters_cold', 'Rosmarinus officinalis', NULL, 'Atonic stomach; trouble digesting proteins and fats (C24, P&P)', 7),
    ('bitters_cold', 'Acorus calamus', 'rhizome', 'Low stomach acid; North American (diploid) varieties only (C7, herb profile)', 8),

    ('nausea', 'Zingiber officinale', NULL, 'Prefer fresh; glycerite for nausea (C5, C7)', 1),
    ('nausea', 'Mentha piperita', NULL, 'Antiemetic (C7, C9)', 2),
    ('nausea', 'Matricaria recutita', NULL, 'Antiemetic, carminative (C7, C9)', 3),
    ('nausea', 'Melissa officinalis', NULL, 'Antiemetic, carminative (C7)', 4),
    ('nausea', 'Nepeta cataria', NULL, 'If bitters cause nausea (C5)', 5),
    ('nausea', 'Prunus persica', 'leaf', 'Cooling; for nausea and anything hot (C27)', 6),

    ('gas_meals', 'Foeniculum vulgare', NULL, 'Carminative for gas and bloating (C1, C5, C7)', 1),
    ('gas_meals', 'Mentha piperita', NULL, 'Tea after eating (C7, C15)', 2),
    ('gas_meals', 'Matricaria recutita', NULL, 'Carminative for bloating (C7)', 3),
    ('gas_meals', 'Elettaria cardamomum', NULL, 'Carminative for gas and bloating (C2)', 4),
    ('gas_meals', 'Trigonella foenum-graecum', NULL, 'Carminative after meals (C5)', 5),
    ('gas_meals', 'Laminaria digitata', 'thallus', 'Kombu with beans reduces gas (C25)', 6),

    ('gas_nervous', 'Elettaria cardamomum', NULL, 'When the nervous system and bloating are linked (C7)', 1),
    ('gas_nervous', 'Matricaria recutita', NULL, 'Gut-brain axis; fast relief at trigger time (C5)', 2),
    ('gas_nervous', 'Melissa officinalis', NULL, 'Carminative nervine (C5)', 3),
    ('gas_nervous', 'Nepeta cataria', NULL, 'Calming digestive nervine (C1, C52)', 4),
    ('gas_nervous', 'Ocimum sanctum', NULL, 'Adaptogen and carminative (C33)', 5),
    ('gas_nervous', 'Lavandula spp.', NULL, 'Carminative nervine after meals (C5)', 6),

    ('cramping', 'Dioscorea villosa', NULL, 'Stomach cramping; bilious colic (C5, P&P)', 1),
    ('cramping', 'Viburnum opulus', NULL, 'Colicky pains and spasms (P&P)', 2),
    ('cramping', 'Matricaria recutita', NULL, 'Flatulence, colic, distension, spasm (P&P)', 3),
    ('cramping', 'Nepeta cataria', NULL, 'Flatulent colic, colonic pain (P&P)', 4),
    ('cramping', 'Valeriana officinalis', NULL, 'Flatulent colic, abdominal cramp (P&P)', 5),
    ('cramping', 'Mentha piperita', NULL, 'Gassiness, bloating, and pain (C15)', 6),

    ('distension', 'Zanthoxylum americanum', NULL, 'Gastric distension, belching, flatulence (P&P)', 1),
    ('distension', 'Fructus Immaturus Citri Aurantii', NULL, 'Unripe orange peel for bloating or distension (C7)', 2),
    ('distension', 'Zingiber officinale', NULL, 'Flatulence and internal congestion (P&P)', 3),
    ('distension', 'Salvia officinalis', NULL, 'Gastric debility and flatulence (P&P)', 4),

    ('constip_hot', 'Linum usitatissimum', NULL, 'Cooling demulcent (C7)', 1),
    ('constip_hot', 'Althaea officinalis', NULL, 'Cooling demulcent; dry gut (C7, C23)', 2),
    ('constip_hot', 'Calendula officinalis', NULL, 'Less mucilaginous option (C7)', 3),

    ('constip_cold', 'Glycyrrhiza glabra', NULL, 'Decoction; moistening; stimulates peristalsis (C7, C23, C36)', 1),
    ('constip_cold', 'Angelica sinensis', NULL, 'Decoction (C7)', 2),
    ('constip_cold', 'Trigonella foenum-graecum', NULL, 'Decoction (C7)', 3),
    ('constip_cold', 'Asparagus racemosus', NULL, 'Moistens the GI tract (C7)', 4),
    ('constip_cold', 'Zingiber officinale', NULL, 'Gets the bowel moving; for people who run cold (C58, C65)', 5),
    ('constip_cold', 'Astragalus membranaceus', NULL, 'Warming; slow digestion, constipation (C23)', 6),

    ('constip_sluggish', 'Rumex crispus', NULL, 'Primary for constipation; gentler than senna; 50-60 drops (C22, C58)', 1),
    ('constip_sluggish', 'Rheum palmatum', NULL, 'Gentle bitter laxative (C42)', 2),
    ('constip_sluggish', 'Taraxacum officinale', 'root', 'Bitter; bile flow (C5, C46)', 3),
    ('constip_sluggish', 'Arctium lappa', NULL, 'Bitter; indigestion and constipation (C5)', 4),
    ('constip_sluggish', 'Silybum marianum', 'seed', 'Bile and bowel movement stimulant (C58)', 5),
    ('constip_sluggish', 'Menyanthes trifoliata', NULL, 'Stimulates peristalsis (C36)', 6),

    ('constip_spastic', 'Viburnum opulus', NULL, 'Smooth muscle relaxant (C42)', 1),
    ('constip_spastic', 'Dioscorea villosa', NULL, 'Smooth muscle relaxant (C42)', 2),

    ('constip_dependent', 'Plantago ovata', 'seed husk', 'Bulking laxative; with plenty of water (C7, C33)', 1),
    ('constip_dependent', 'Rumex crispus', NULL, 'Aperient: softens stool (C7)', 2),
    ('constip_dependent', 'Linum usitatissimum', NULL, 'Bulk builder (C15)', 3),

    ('diar_hot', 'Rubus villosus', NULL, 'Blackberry root: best for acute diarrhea and food poisoning (C5, C7)', 1),
    ('diar_hot', 'Matricaria recutita', NULL, 'Tea for hot, damp diarrhea (C7)', 2),
    ('diar_hot', 'Scutellaria baicalensis', NULL, 'Hot, damp diarrhea (C7)', 3),
    ('diar_hot', 'Hydrastis canadensis', NULL, 'Hot, damp diarrhea (C7)', 4),
    ('diar_hot', 'Nuphar lutea', NULL, 'Sudden onset (C7)', 5),
    ('diar_hot', 'Plantago major', NULL, 'Smelly diarrhea; clears damp heat (C28)', 6),
    ('diar_hot', 'Salvia officinalis', NULL, 'Astringent (C7)', 7),
    ('diar_hot', 'Ceanothus americanus', NULL, 'Astringent (C7)', 8),

    ('diar_cold', 'Cinnamomum spp.', NULL, 'Slows transit time (C7, C23)', 1),
    ('diar_cold', 'Zingiber officinale', NULL, 'Diarrhea from over-relaxation (C7, P&P)', 2),
    ('diar_cold', 'Commiphora molmol', NULL, 'Small amounts of the resin (C7)', 3),
    ('diar_cold', 'Fructus Immaturus Citri Aurantii', NULL, 'Bloating or distension with cold, damp diarrhea (C7)', 4),

    ('diar_spasm', 'Foeniculum vulgare', NULL, 'Antispasmodic (C42)', 1),
    ('diar_spasm', 'Nepeta cataria', NULL, 'Antispasmodic (C42)', 2),
    ('diar_spasm', 'Matricaria recutita', NULL, 'Antispasmodic (C42)', 3),
    ('diar_spasm', 'Mentha piperita', NULL, 'Antispasmodic (C42)', 4),
    ('diar_spasm', 'Dioscorea villosa', NULL, 'For severe spasm (C42)', 5),
    ('diar_spasm', 'Valeriana officinalis', NULL, 'Abdominal cramp with diarrhea (P&P)', 6),

    ('diar_chronic', 'Filipendula ulmaria', NULL, 'Best gentle overall treatment (BHC Digestive)', 1),
    ('diar_chronic', 'Agrimonia eupatoria', NULL, 'Excellent remedy (BHC Digestive)', 2),
    ('diar_chronic', 'Geranium maculatum', NULL, 'Excellent remedy (BHC Digestive)', 3),
    ('diar_chronic', 'Alchemilla vulgaris', NULL, 'Excellent remedy (BHC Digestive)', 4),
    ('diar_chronic', 'Achillea millefolium', NULL, 'Astringent; chronic diarrhea (C42, P&P)', 5),
    ('diar_chronic', 'Rubus idaeus', 'leaf', 'Astringent (C42, P&P)', 6),
    ('diar_chronic', 'Rosa spp.', 'petal', 'Chronic IBS and diarrhea (C1)', 7),
    ('diar_chronic', 'Ganoderma lucidum', 'mushroom', 'Chronic immune support (C42)', 8),

    ('diar_microbial', 'Mahonia aquifolium', 'root', 'Food poisoning; antimicrobial, antiprotozoal (C42, C45)', 1),
    ('diar_microbial', 'Echinacea spp.', NULL, 'Immune support for microbial causes (C42)', 2),
    ('diar_microbial', 'Baptisia tinctoria', NULL, 'Immune support for microbial causes (C42)', 3),
    ('diar_microbial', 'Rubus villosus', NULL, 'For the acute phase (C5)', 4),

    ('ibs', 'Matricaria recutita', NULL, 'Direct impact on IBS (BHC Digestive)', 1),
    ('ibs', 'Mentha piperita', NULL, 'Direct impact on IBS (BHC Digestive)', 2),
    ('ibs', 'Dioscorea villosa', NULL, 'Colic-relieving antispasmodic (BHC Digestive)', 3),
    ('ibs', 'Myrica cerifera', NULL, 'Astringent (BHC Digestive)', 4),
    ('ibs', 'Plantago major', NULL, 'Wound-healing (BHC Digestive)', 5),
    ('ibs', 'Rosa spp.', 'petal', 'Astringent for chronic IBS (C1)', 6),

    ('leaky_gut', 'Plantago major', NULL, 'Allows the gaps to close (C5, C22)', 1),
    ('leaky_gut', 'Althaea officinalis', NULL, 'Soothes and protects the lining (C5)', 2),
    ('leaky_gut', 'Linum usitatissimum', NULL, 'Demulcent (C5)', 3),
    ('leaky_gut', 'Calendula officinalis', NULL, 'Vulnerary for gut healing (C67)', 4),
    ('leaky_gut', 'Smilax spp.', NULL, 'Leaky gut and food allergies (C5)', 5),
    ('leaky_gut', 'Ulmus rubra', NULL, 'GI demulcent (C5)', 6),
    ('leaky_gut', 'Glycyrrhiza glabra', NULL, 'GI demulcent (C5)', 7),

    ('ibd', 'Dioscorea villosa', NULL, 'In the colitis formula (BHC Digestive)', 1),
    ('ibd', 'Myrica cerifera', NULL, 'In the colitis formula (BHC Digestive)', 2),
    ('ibd', 'Agrimonia eupatoria', NULL, 'In the colitis formula (BHC Digestive)', 3),
    ('ibd', 'Allium sativum', NULL, 'One raw clove daily (BHC Digestive)', 4),
    ('ibd', 'Baptisia tinctoria', NULL, 'Ulcerative colitis (P&P)', 5),
    ('ibd', 'Chelone glabra', NULL, 'Colitis from liver dysfunction (P&P)', 6),
    ('ibd', 'Cinnamomum spp.', NULL, 'Immunoregulatory; benefits Crohn''s and UC (C73)', 7),

    ('diverticulitis', 'Dioscorea villosa', NULL, 'A very useful specific: antispasmodic and anti-inflammatory (BHC Digestive)', 1),
    ('diverticulitis', 'Viburnum opulus', NULL, 'In the formula (BHC Digestive)', 2),
    ('diverticulitis', 'Mentha piperita', NULL, 'In the formula; sip as infusion (BHC Digestive)', 3),
    ('diverticulitis', 'Allium sativum', NULL, 'One raw clove daily (BHC Digestive)', 4),

    ('dysbiosis', 'Origanum vulgare', NULL, 'Oil capsules for SIBO and candida (C1)', 1),
    ('dysbiosis', 'Mahonia aquifolium', 'root', 'SIBO and candida; penetrates biofilms (C45)', 2),
    ('dysbiosis', 'Artemisia absinthium', NULL, 'Anthelmintic; very bitter (C2, C5)', 3),
    ('dysbiosis', 'Juglans nigra', NULL, 'Anthelmintic (C2)', 4),
    ('dysbiosis', 'Syzygium aromaticum', NULL, 'Anthelmintic (C2)', 5),
    ('dysbiosis', 'Juglans cinerea', NULL, 'Pinworms in children (P&P)', 6),
    ('dysbiosis', 'Chelone glabra', NULL, 'Round and thread worms (P&P)', 7),

    ('hemorrhoids', 'Ranunculus ficaria', NULL, 'Nothing matches pilewort (BHC Digestive)', 1),
    ('hemorrhoids', 'Hamamelis virginiana', NULL, 'Protruding, bleeding hemorrhoids; topical (P&P, BHC Digestive)', 2),
    ('hemorrhoids', 'Aesculus hippocastanum', NULL, 'Internal and topical formulas (BHC Digestive)', 3),
    ('hemorrhoids', 'Collinsonia canadensis', NULL, 'Hemorrhoids (P&P)', 4),
    ('hemorrhoids', 'Achillea millefolium', NULL, 'Bleeding hemorrhoids (P&P)', 5),
    ('hemorrhoids', 'Hypericum perforatum', NULL, 'Hemorrhoids with pain and bleeding (P&P)', 6),
    ('hemorrhoids', 'Rumex crispus', NULL, 'Itching hemorrhoids (P&P)', 7),

    ('liver_sluggish', 'Taraxacum officinale', 'root', 'Choleretic; coated tongue, liver tenderness, forehead headache (C2, C45)', 1),
    ('liver_sluggish', 'Cynara scolymus', NULL, 'Mostly choleretic (C2)', 2),
    ('liver_sluggish', 'Mahonia aquifolium', 'root', 'Liver congestion and low bile; liver tenderness with slow digestion (C45)', 3),
    ('liver_sluggish', 'Arctium lappa', NULL, 'Nourishing, safe for the liver (C45)', 4),
    ('liver_sluggish', 'Silybum marianum', 'seed', 'Liver deficiency: fatigue, poor digestion (C68)', 5),
    ('liver_sluggish', 'Curcuma longa', NULL, 'Mostly choleretic (C2, C45)', 6),
    ('liver_sluggish', 'Iris versicolor', NULL, 'Can''t metabolize fats; nausea; 10-30 drops (C67)', 7),
    ('liver_sluggish', 'Fouquieria splendens', NULL, 'Chronic poor fat digestion (C71)', 8),

    ('liver_excess', 'Taraxacum officinale', 'root', 'Bile without stimulating liver metabolism (C36)', 1),
    ('liver_excess', 'Artemisia vulgaris', NULL, 'Bile without stimulating liver metabolism (C36)', 2),
    ('liver_excess', 'Bupleurum falcatum', NULL, 'Primary herb for Liver Qi stagnation (C46)', 3),
    ('liver_excess', 'Humulus lupulus', NULL, 'Stress-induced stomach heat; the over-thinker (C17, C52)', 4),
    ('liver_excess', 'Curcuma longa', NULL, 'Fatty liver disease (C45)', 5),
    ('liver_excess', 'Arctium lappa', NULL, 'Fatty liver disease (C45)', 6),

    ('gallbladder', 'Chionanthus virginicus', NULL, 'Gallstones; in both gallbladder formulas (P&P, BHC Digestive)', 1),
    ('gallbladder', 'Dioscorea villosa', NULL, 'Antispasmodic in the gallbladder formulas (BHC Digestive)', 2),
    ('gallbladder', 'Taraxacum officinale', 'root', 'Choleretic: safer with gallstone risk (C2)', 3),
    ('gallbladder', 'Silybum marianum', 'seed', 'Standardized silymarin with the formula (BHC Digestive)', 4),
    ('gallbladder', 'Leptandra virginica', NULL, 'Cholecystitis (P&P, BHC Digestive)', 5),
    ('gallbladder', 'Chelone glabra', NULL, 'In the gallstone formula (BHC Digestive)', 6),
    ('gallbladder', 'Arctium lappa', NULL, 'Gallstones and biliary disease (C45)', 7),

    ('liver_disease', 'Silybum marianum', 'seed', 'Closest to a textbook specific; essential in cirrhosis (BHC Digestive)', 1),
    ('liver_disease', 'Taraxacum officinale', 'root', 'Tonic hepatic; traditional specific for jaundice (BHC Digestive)', 2),
    ('liver_disease', 'Chionanthus virginicus', NULL, 'Tonic hepatic (BHC Digestive)', 3),
    ('liver_disease', 'Peumus boldus', NULL, 'Tonic hepatic (BHC Digestive)', 4),
    ('liver_disease', 'Leptandra virginica', NULL, 'Tonic hepatic (BHC Digestive)', 5),
    ('liver_disease', 'Chelone glabra', NULL, 'Tonic hepatic (BHC Digestive)', 6),
    ('liver_disease', 'Verbena officinalis', NULL, 'Traditional specific for jaundice (BHC Digestive)', 7),
    ('liver_disease', 'Mahonia aquifolium', 'root', 'Infectious hepatitis (Hep A) (C45)', 8),

    ('preg_digest', 'Althaea officinalis', NULL, 'First step: heartburn, queasiness, constipation (C22, C65)', 1),
    ('preg_digest', 'Taraxacum officinale', 'root', 'Second step (C22, C65)', 2),
    ('preg_digest', 'Rumex crispus', NULL, 'Third step; iron-rich gentle laxative (C22, C65)', 3),
    ('preg_digest', 'Zingiber officinale', NULL, 'Morning sickness (C22, C65)', 4),
    ('preg_digest', 'Matricaria recutita', NULL, 'Nausea with peppermint; first for stomach cramps (C22, C65)', 5),
    ('preg_digest', 'Mentha piperita', NULL, 'Nausea; stomach cramps; tea only (C22, C65)', 6),
    ('preg_digest', 'Dioscorea villosa', NULL, 'Severe stomach cramps or history of miscarriage (C22, C65)', 7),

    ('infant_colic', 'Foeniculum vulgare', NULL, 'In the colic tincture; via breast milk (C1, C15)', 1),
    ('infant_colic', 'Taraxacum officinale', 'root', 'In the colic tincture (C15)', 2),
    ('infant_colic', 'Glycyrrhiza glabra', NULL, 'In the colic tincture (C15)', 3),
    ('infant_colic', 'Mentha piperita', NULL, 'In the colic tincture (C15)', 4),
    ('infant_colic', 'Nepeta cataria', NULL, 'Restless, colicky kids; with sage historically (C15, C19)', 5),
    ('infant_colic', 'Matricaria recutita', NULL, '"For babies of all ages" (C2)', 6),
    ('infant_colic', 'Lavandula spp.', NULL, 'Oil massage and baths (C15)', 7),

    ('child_bowel', 'Nepeta cataria', NULL, 'Gut healing tea for diarrhea (C15)', 1),
    ('child_bowel', 'Matricaria recutita', NULL, 'Gut healing tea for diarrhea (C15)', 2),
    ('child_bowel', 'Rubus villosus', NULL, 'Blackberry root for diarrhea; leaf is gentler (C15)', 3),
    ('child_bowel', 'Linum usitatissimum', NULL, 'Bulk builder for constipation (C15)', 4),
    ('child_bowel', 'Chondrus crispus', NULL, 'Bulk builder for constipation (C15)', 5),
    ('child_bowel', 'Althaea officinalis', NULL, 'Bulk builder; marshmallow gruel (C15)', 6)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Match the herb to the tissue state',
   'Diarrhea is a wet, hot tissue state, so a cold, dry astringent like blackberry root fits it (C2). Your Digestion II notes sort constipation and diarrhea by hot or cold and damp or dry (C7), and bitters run cooling while carminatives run warming (C5, C42). Ask the energetic question before picking the herb.', 20),

  (v_fc, 'safety', 'danger', 'Get it checked first',
   '- **Ulcer symptoms not better within a week:** seek a skilled diagnosis (BHC Digestive)
- **Gallbladder attack:** severe pain in the upper right abdomen, radiating to the right shoulder blade, with nausea and vomiting (BHC Digestive)
- **Jaundice, hepatitis, cirrhosis:** need diagnosis and medical care; herbs support (BHC Digestive)
- **Crohn''s and ulcerative colitis** are chronic disorders: work alongside the diagnosis (BHC Digestive)', 10),
  (v_fc, 'safety', 'warning', 'Herb cautions',
   '- **Strong cholagogues** such as barberry can trigger pain or an attack with gallstones or obstruction; choleretics like dandelion root, artichoke, and turmeric are safer (C2)
- **Marshmallow** is contraindicated if the person is already constitutionally damp (C2)
- **Psyllium:** always with plenty of water; not with bowel obstruction or narrowing; it can slow absorption of other medicines (C7, herb profile)
- **Cascara and senna** are potent laxatives: last resort only (C42)
- **Cinnamon** slows peristalsis and is drying: caution with severe constipation; pair with flax or marshmallow (C48, C73)
- **Oak** is a stronger astringent: last resort for diarrhea (BHC Digestive)
- **Anthelmintics** (wormwood, black walnut, clove) at high doses need kidney support; watch for die-off reactions (C2)
- **Lobelia** is an emetic: it causes vomiting at higher doses (C7, C20)
- **Calamus:** Indian (tetraploid) varieties contain toxic beta-asarone; use North American varieties (herb profile)
- **Gotu kola:** not in pregnancy (herb profile)
- **St. John''s wort:** use only when not contraindicated; check drug interactions (C42)', 20),

  (v_fc, 'A', 'note', 'Bitters, from least to most',
   '- Least bitter: burdock, chamomile, dandelion root (C5)
- Medium: angelica, artichoke, blue vervain, mugwort, Oregon grape, yarrow (C5)
- Most bitter: andrographis ("king of bitters"), gentian, wormwood (C5)
- Bitters stimulate digestive secretions: stomach acid, pancreatic juices, and bile (C5)', 10),

  (v_fc, 'D', 'note', 'Astringents and the acute phase',
   '- Use strong astringents temporarily for the acute phase, then move to elimination herbs (C5)
- Astringents that tone the tissue: the Rubus family (raspberry, blackberry), yarrow, meadowsweet, the oak family (C42)
- Slow peristalsis with blackberry root, bananas, and bread (C42)', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'herb-groups', 'Herb Groups by Action', 'Lookup',
   'The digestive herb groups from Digestion I (C5) and the Digestive Tincture Blend activity (C33). Tap a pattern to jump there.',
   NULL,
   '{"columns": ["Group", "Herbs", "Use"], "rows": [
     {"cells": ["Cooling bitters", "burdock, dandelion root, gentian, wormwood (C5)", "Stimulate secretions; for warm constitutions"], "node_keys": ["bitters_hot"]},
     {"cells": ["Warming bitters", "angelica, orange peel (C5)", "Stimulate secretions without chilling"], "node_keys": ["bitters_cold"]},
     {"cells": ["Carminatives", "chamomile, fennel, fenugreek, lavender, lemon balm, peppermint (C5)", "Gas and discomfort; take after meals"], "node_keys": ["gas_meals"]},
     {"cells": ["Demulcents", "chamomile, flax, licorice, linden, marshmallow, slippery elm (C5)", "Soothe and protect the lining"], "node_keys": ["heartburn", "leaky_gut", "constip_hot"]},
     {"cells": ["Astringents", "blackberry root, calendula, cinnamon, plantain, yarrow (C5)", "Tone and tighten tissue; diarrhea"], "node_keys": ["diar_hot", "diar_chronic"]},
     {"cells": ["Antispasmodics", "wild yam, cramp bark (C5, C42)", "Cramping and spasm"], "node_keys": ["cramping", "diar_spasm", "constip_spastic"]},
     {"cells": ["Alteratives", "burdock, dandelion root, sarsaparilla, yellow dock (C2, C5)", "Shift the body toward health through the channels of elimination"], "node_keys": ["leaky_gut", "constip_sluggish"]},
     {"cells": ["Cholagogues and choleretics", "artichoke, dandelion root, turmeric (choleretic); barberry, Oregon grape (cholagogue); milk thistle, yellow dock (both) (C2)", "Bile production and flow"], "node_keys": ["liver_sluggish", "gallbladder"]}
   ]}'::jsonb,
   NULL, 10),

  (v_fc, 'blend-energetics', 'Digestive Tincture Blend Energetics', 'Lookup',
   'From the Food Sensitivities class blending activity (C33).',
   NULL,
   '{"columns": ["Herb", "Energetics"], "rows": [
     {"cells": ["Artichoke, burdock, dandelion leaf, gentian, yellow dock", "cooling, drying"]},
     {"cells": ["Catnip, lemon balm", "cooling, drying, relaxing; nervine"]},
     {"cells": ["Chamomile", "warming, drying, relaxing; nervine"]},
     {"cells": ["Cinnamon", "warming, drying, toning"]},
     {"cells": ["Fennel, ginger, orange peel", "warming, drying, relaxing"]},
     {"cells": ["Licorice", "moistening, relaxing"]},
     {"cells": ["Milk thistle", "cooling, moistening"]},
     {"cells": ["Plantain, shatavari", "cooling, moistening, relaxing"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Chamomile, peppermint, gentian, valerian (1 part each)", "Indigestion; 2.5 ml 10 minutes before eating", "BHC Digestive"], "node_keys": ["sluggish_temp"]},
     {"cells": ["Marshmallow 2, calendula 1, chamomile 1", "Reflux (GERD); up to 5 ml 3x/day", "BHC Digestive"], "node_keys": ["heartburn"]},
     {"cells": ["Marshmallow 3, meadowsweet 1, chamomile 1", "Gastritis; 5 ml total in divided doses 3x/day", "BHC Digestive"], "node_keys": ["ulcer"]},
     {"cells": ["Comfrey root, marshmallow root, chamomile (1 part each)", "Ulcer, step 1; 5 ml 3x/day", "BHC Digestive"], "node_keys": ["ulcer"]},
     {"cells": ["Goldenseal 1, comfrey 2, chamomile 2", "Ulcer, step 2; 5 ml 3x/day", "BHC Digestive"], "node_keys": ["ulcer"]},
     {"cells": ["Plantain, calendula, marshmallow root (+ applesauce)", "Ulcers and gut healing", "C22"], "node_keys": ["ulcer", "leaky_gut"]},
     {"cells": ["Comfrey root, marshmallow root, meadowsweet (1 part each)", "Hiatus hernia; 5 ml 3x/day", "BHC Digestive"], "node_keys": ["heartburn"]},
     {"cells": ["Yellow dock 2, dandelion root 2, aniseed 1", "Constipation; up to 5 ml 3x/day", "BHC Digestive"], "node_keys": ["constip_q"]},
     {"cells": ["Agrimony, cranesbill, chamomile (1 part each)", "Diarrhea; infusion through the day", "BHC Digestive"], "node_keys": ["diarrhea_q"]},
     {"cells": ["Bayberry 2, mugwort 1, chamomile 1, peppermint 1, wild yam 1, valerian 1", "IBS; 5 ml 3x/day", "BHC Digestive"], "node_keys": ["ibs"]},
     {"cells": ["Bayberry 2, wild yam 2, comfrey 2, valerian 1, agrimony 1, chamomile 1", "Ulcerative colitis; 5 ml 3x/day plus raw garlic", "BHC Digestive"], "node_keys": ["ibd"]},
     {"cells": ["Wild yam 2, valerian 1, cramp bark 1, peppermint 1", "Diverticulitis; 5 ml 3x/day plus raw garlic", "BHC Digestive"], "node_keys": ["diverticulitis"]},
     {"cells": ["Wild yam 2, fringetree 2, valerian 2, dandelion root 1, black root 1", "Cholecystitis; up to 5 ml 3x/day", "BHC Digestive"], "node_keys": ["gallbladder"]},
     {"cells": ["Wild yam 2, valerian 2, balmony 1, black root 1, fringetree 1", "Gallstones; up to 5 ml 3x/day", "BHC Digestive"], "node_keys": ["gallbladder"]},
     {"cells": ["Dandelion root 2, milk thistle 2, echinacea 1, mugwort 1, fringetree 1", "Chronic hepatitis; 2.5 ml building to 5 ml 3x/day", "BHC Digestive"], "node_keys": ["liver_disease"]},
     {"cells": ["Burdock 2, astragalus 2, dandelion 1, orange peel 1, fennel 1, licorice 1", "Liver tea", "C45"], "node_keys": ["liver_sluggish"]},
     {"cells": ["Fennel 14 g, yellow dock 28 g, elecampane 28 g to 32 oz water", "Digestion decoction; add 10-15% tincture to preserve", "C5"]},
     {"cells": ["Blue vervain, cardamom, ginger", "Bitter digestive tincture", "C67"], "node_keys": ["bitters_cold"]},
     {"cells": ["Dandelion root 2, licorice 1, fennel 1, peppermint 1", "Infant colic; drops by age", "C15"], "node_keys": ["infant_colic"]},
     {"cells": ["Catnip, chamomile, ginger, fennel", "Gut healing tea for childhood diarrhea", "C15"], "node_keys": ["child_bowel"]},
     {"cells": ["Ginkgo, horse chestnut, dandelion, goldenseal, cranesbill (1 part each)", "Hemorrhoids; 5 ml 3x/day", "BHC Digestive"], "node_keys": ["hemorrhoids"]}
   ]}'::jsonb,
   NULL, 30),

  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Digestive", "BHC Digestive System materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C2, C3", "BHC Classes 2-3 - Herbal Actions I and II"]},
     {"cells": ["C5", "BHC Class 5 - Digestion I"]},
     {"cells": ["C7", "BHC Class 7 - Digestion II and Nutrition I"]},
     {"cells": ["C9", "BHC Class 9 - Immune System II"]},
     {"cells": ["C15", "BHC Class 15 - Herbs for Children"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2"]},
     {"cells": ["C19", "BHC Class 19 - Black North American Herbalism"]},
     {"cells": ["C20", "BHC Class 20 - Reproductive System 1 and Herbal First Aid"]},
     {"cells": ["C22", "BHC Class 22 - Seaview Trail Herb Walk and Repro 2"]},
     {"cells": ["C23", "BHC Class 23 - Cardiovascular System 2 and Energetics"]},
     {"cells": ["C24", "BHC Class 24 - Huckleberry Herb Walk and Healthy Aging"]},
     {"cells": ["C25", "BHC Class 25 - Seaweed and Menopause"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C28", "BHC Class 28 - Urinary 2 and Herbs for Pets"]},
     {"cells": ["C33", "BHC Class 33 - Skin 1 and Food Sensitivities"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C42", "BHC Class 42 - Digestive System III"]},
     {"cells": ["C45", "BHC Class 45 - Liver Detox Pathways"]},
     {"cells": ["C46", "BHC Class 46 - Digestive System IV and Tongue Diagnosis"]},
     {"cells": ["C48", "BHC Class 48 - Immune System II and Percolation"]},
     {"cells": ["C52", "BHC Class 52 - Nervous System III"]},
     {"cells": ["C58", "BHC Class 58 - Ayurveda"]},
     {"cells": ["C65", "BHC Class 65 - Fertility and Pregnancy"]},
     {"cells": ["C67", "BHC Class 67 - Thyroid"]},
     {"cells": ["C68", "BHC Class 68 - Integumentary III"]},
     {"cells": ["C71", "BHC Class 71 - PMOS"]},
     {"cells": ["C73", "BHC Class 73 - Blood Sugar and Stroke Case Studies"]}
   ]}'::jsonb,
   NULL, 40);

  -- -------------------------------------------------------------------------
  -- Herb terms (auto-links in text)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('marshmallow root', 'Althaea officinalis', NULL::text),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('calendula', 'Calendula officinalis', NULL),
    ('meadowsweet', 'Filipendula ulmaria', NULL),
    ('comfrey root', 'Symphytum officinale', 'root'),
    ('comfrey', 'Symphytum officinale', 'root'),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('aloe', 'Aloe vera', NULL),
    ('plantain', 'Plantago major', NULL),
    ('slippery elm', 'Ulmus rubra', NULL),
    ('artichoke leaf', 'Cynara scolymus', NULL),
    ('artichoke', 'Cynara scolymus', NULL),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('clove', 'Syzygium aromaticum', NULL),
    ('cranberry', 'Vaccinium macrocarpon', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('olive leaf', 'Olea europaea', NULL),
    ('oregano', 'Origanum vulgare', NULL),
    ('sage', 'Salvia officinalis', NULL),
    ('thyme', 'Thymus vulgaris', 'leaf'),
    ('turmeric', 'Curcuma longa', NULL),
    ('peppermint', 'Mentha piperita', NULL),
    ('gentian', 'Gentiana lutea', NULL),
    ('dandelion root', 'Taraxacum officinale', 'root'),
    ('dandelion leaf', 'Taraxacum officinale', 'leaf'),
    ('blue vervain', 'Verbena hastata', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('catnip', 'Nepeta cataria', NULL),
    ('cardamom', 'Elettaria cardamomum', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('angelica', 'Angelica archangelica', NULL),
    ('orange peel', 'Citrus sinensis', NULL),
    ('fennel', 'Foeniculum vulgare', NULL),
    ('fennel seed', 'Foeniculum vulgare', NULL),
    ('kombu', 'Laminaria digitata', 'thallus'),
    ('linden', 'Tilia platyphyllos', NULL),
    ('yellow dock', 'Rumex crispus', NULL),
    ('aniseed', 'Pimpinella anisum', NULL),
    ('dong quai', 'Angelica sinensis', NULL),
    ('fenugreek', 'Trigonella foenum-graecum', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('rhubarb root', 'Rheum palmatum', NULL),
    ('psyllium husk', 'Plantago ovata', 'seed husk'),
    ('psyllium', 'Plantago ovata', 'seed husk'),
    ('cascara', 'Rhamnus purshiana', NULL),
    ('senna', 'Senna alexandrina', NULL),
    ('flax', 'Linum usitatissimum', NULL),
    ('agrimony', 'Agrimonia eupatoria', NULL),
    ('cranesbill', 'Geranium maculatum', NULL),
    ('blackberry root', 'Rubus villosus', NULL),
    ('oak', 'Quercus spp.', NULL),
    ('myrrh', 'Commiphora molmol', NULL),
    ('wild yam', 'Dioscorea villosa', NULL),
    ('cramp bark', 'Viburnum opulus', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('raspberry', 'Rubus idaeus', 'leaf'),
    ('yarrow', 'Achillea millefolium', NULL),
    ('bayberry', 'Myrica cerifera', NULL),
    ('mugwort', 'Artemisia vulgaris', NULL),
    ('passionflower', 'Passiflora incarnata', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('garlic', 'Allium sativum', NULL),
    ('wormwood', 'Artemisia absinthium', NULL),
    ('black walnut', 'Juglans nigra', NULL),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('horse chestnut', 'Aesculus hippocastanum', NULL),
    ('witch hazel', 'Hamamelis virginiana', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('milk thistle', 'Silybum marianum', 'seed'),
    ('barberry', 'Berberis vulgaris', NULL),
    ('fringetree', 'Chionanthus virginicus', NULL),
    ('black root', 'Leptandra virginica', NULL),
    ('balmony', 'Chelone glabra', NULL),
    ('echinacea', 'Echinacea spp.', NULL),
    ('burdock root', 'Arctium lappa', NULL),
    ('irish moss', 'Chondrus crispus', NULL),
    ('elecampane', 'Inula helenium', NULL),
    ('andrographis', 'Andrographis paniculata', NULL),
    ('lobelia', 'Lobelia inflata', NULL),
    ('calamus', 'Acorus calamus', 'rhizome'),
    ('gotu kola', 'Centella asiatica', 'aerial parts')
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '488: loaded flowchart %', v_slug;
END $$;
