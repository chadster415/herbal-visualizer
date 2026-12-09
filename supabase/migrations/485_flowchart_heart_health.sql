-- 485: Herbal Heart Health - Herb Selection Flowchart
--
-- Source: Obsidian note "Herbal Heart Health - Herb Selection Flowchart"
--   (Herbs with Rosalee / Herbal Heart Health, Weeks 1-5)
--
-- Re-runnable: deletes the flowchart by slug (cascades to everything below it)
-- and reloads it. Ends with herbal.validate_flowchart(), so a broken graph or a
-- missing herb rolls the whole block back.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'heart-health-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, sort_order)
  VALUES (
    v_slug,
    'Heart Health: Herb Selection',
    'Herbal Heart Health - Rosalee de la Foret',
    'Built from Weeks 1-5 of Herbal Heart Health. Tags like (W3) show which week an indication comes from.',
    'Run the safety screen, pick the main quality of the picture, then follow that family using tongue and pulse to tell look-alike patterns apart. Layer in add-ons for rhythm, sleep, emotions, labs, and BP. Patterns rarely come alone (W1): one person can move from heat and tension into depletion, or from deficiency into stagnation. Work through every pattern that fits. "Know what sort of person has a disease" (W5).',
    'safety',
    '[
      {"key": "safety", "label": "Safety Screen"},
      {"key": "start",  "label": "Which Family?"},
      {"key": "A",      "label": "A. Heat Patterns"},
      {"key": "B",      "label": "B. Deficiency Patterns"},
      {"key": "C",      "label": "C. Stagnation Patterns"},
      {"key": "D",      "label": "D. Damp and Phlegm Patterns"},
      {"key": "E",      "label": "E. Rhythm"}
    ]'::jsonb,
    10
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    -- Safety and start
    ('safety', 'question', 'safety', 'stop', 'Any red flags?', NULL::text,
     'Check the Safety Screen before anything else.', 10),
    ('refer', 'referral', 'safety', 'stop', 'Refer Out / Medical Evaluation First', 'W4, W5',
     'When in doubt, refer out, and offer to keep working alongside conventional care.', 20),
    ('quality', 'question', 'start', 'neutral', 'Main quality of the picture?', 'W1',
     'Patterns rarely come alone. Work through every pattern that fits.
- For a condition-based view (blood pressure, cholesterol, veins, stroke recovery), see the [[cardiovascular-herb-selection#concern|Cardiovascular flowchart]]', 30),

    -- A. Heat
    ('heat_type', 'question', 'A', 'heat', 'Full or empty heat?', 'W4',
     'Empty heat means yin is too depleted to cool the fire. It needs nourishing, not just clearing.', 100),
    ('full_where', 'question', 'A', 'heat', 'Where does the full heat show?', NULL, NULL, 110),
    ('empty_feature', 'question', 'A', 'empty_heat', 'Main feature of the empty heat?', NULL, NULL, 120),
    ('liver_fire', 'pattern', 'A', 'heat', 'Liver Fire', 'W4',
     '- Bitter, cooling herbs
- Avoid spicy food', 130),
    ('heart_fire', 'pattern', 'A', 'heat', 'Heart Fire', 'W3',
     '- With Heart Fire from sadness, also check the Heart and Lung pulses (weak, choppy, agitated)
- With Heart Fire from anger, look for Liver Fire or Liver Yang signs', 140),
    ('heat_tension', 'pattern', 'A', 'heat', 'Heat and Tension', 'W1',
     'The "rabbit" picture: wound up, flushed, everything urgent.', 150),
    ('liver_yang', 'pattern', 'A', 'empty_heat', 'Liver Yang Rising', 'W4',
     '- Use self-heal or mistletoe **only** alongside yin nourishers
- Valerian: start slow, it can stimulate', 160),
    ('heart_yin', 'pattern', 'A', 'empty_heat', 'Heart Yin Deficiency', 'W3, W5',
     '- Night-blooming cactus is **the** match: fear, dread, chest pressure, rapid weak irregular pulse
- Add motherwort or bugleweed if heat needs clearing ("bringing on the rain")', 170),

    -- B. Deficiency
    ('def_feature', 'question', 'B', 'cold', 'Key feature of the depletion?', NULL, NULL, 200),
    ('blood_def', 'pattern', 'B', 'cold', 'Blood Deficiency', 'W1, W3, W5',
     '- **Build:** blackstrap molasses alongside the building herbs
- **Fix absorption:** support gut health
- The "piglet" picture: anxious, easily startled', 210),
    ('qi_def', 'pattern', 'B', 'cold', 'Heart Qi Deficiency', 'W3, W5',
     '- Gently warming foods and herbs
- Gentle movement; being sedentary makes it worse
- Add an adaptogen matched to the person (see the adaptogen note)', 220),
    ('yang_def', 'pattern', 'B', 'stop', 'Heart Yang Deficiency', 'W3, W5',
     '- **Can be congestive heart failure: refer.** Supportive care only, alongside medical care
- Gently warming foods and herbs
- Gentle movement; address edema
- Berberine has been studied for CHF
- Check medications before any herb', 230),
    ('cold_def', 'pattern', 'B', 'cold', 'Cold and Deficiency', 'W1',
     'The "Eeyore" picture: cold, low, slow.', 240),
    ('kidney_def', 'pattern', 'B', 'cold', 'Kidney Deficiency', 'W4',
     '- Gentle movement, gently warming foods', 250),
    ('hypotension', 'pattern', 'B', 'cold', 'Hypotension', 'W4',
     '- Check medications first: a dose review with the prescriber comes before herbs
- Hydrate: mineral-rich salt, electrolytes
- Flavonoid-rich foods
- **Caution:** ginkgo can lower BP further', 260),

    -- C. Stagnation
    ('anticoag', 'question', 'C', 'stuck', 'On anticoagulants?', 'W3, W4, W5',
     'Warfarin, aspirin therapy, and most stroke survivors.', 300),
    ('no_movers', 'pattern', 'C', 'stop', 'Avoid Blood Movers', 'W3, W4, W5',
     '- **Avoid** dan shen, ginkgo, dang gui, tienchi
- Caution with medicinal-dose garlic; culinary garlic is fine
- After a stroke, focus on diet and lifestyle and be very conservative with herbs
- Chest pain needs a medical evaluation', 310),
    ('stuck_look', 'question', 'C', 'stuck', 'What does the stagnation look like?', NULL, NULL, 320),
    ('congealed', 'pattern', 'C', 'stuck', 'Congealed Heart Blood', 'W3, W5',
     '- Medical evaluation for chest pain first
- Usually the late stage of another pattern (Heart Fire, or Qi, Yang, or Blood deficiency): treat that pattern too', 330),
    ('stasis_htn', 'pattern', 'C', 'stuck', 'Blood Stasis Hypertension', 'W4',
     '- Exercise to move blood
- Avoid heavy, greasy food', 340),
    ('stagnation', 'pattern', 'C', 'stuck', 'Stagnation', 'W1',
     'Sluggish, pooling circulation with localized pain.', 350),
    ('stroke_prev', 'pattern', 'C', 'stuck', 'Stroke Prevention', 'W5',
     '- Plus diet, movement, and blood sugar
- For **ischemic** stroke risk only; hemorrhagic stroke needs very different herbs', 360),
    ('mover_temp', 'question', 'C', 'stuck', 'Pick blood movers by temperature', NULL, NULL, 370),
    ('mover_hot', 'pattern', 'C', 'stuck', 'Runs Hot: Ginkgo', NULL,
     '- Moves blood without adding heat
- Tincture or extract, not tea
- Monitor if BP is low', 380),
    ('mover_cold', 'pattern', 'C', 'stuck', 'Runs Cold: Warming Movers', NULL, NULL, 390),
    ('mover_dry', 'pattern', 'C', 'stuck', 'Dry Underneath: Dang Gui', NULL,
     'The "dry riverbed": dang gui moves **and** builds blood.', 400),

    -- D. Damp and phlegm
    ('mind', 'question', 'D', 'damp', 'Is the mind affected?', NULL, NULL, 500),
    ('damp_stag', 'pattern', 'D', 'damp', 'Damp Stagnation', 'W4',
     '- Warming, pungent foods
- Avoid greasy and cold foods', 510),
    ('phlegm', 'pattern', 'D', 'damp', 'Phlegm Invading the Heart-Mind', 'W1, W3',
     '- Root is Spleen Qi deficiency: support digestion
- Bitters before meals
- **Severe Shen signs (psychosis, violence, aphasia, talking to oneself): refer**', 520),
    ('fluid', 'question', 'D', 'damp', 'Fluid retention or edema?', NULL, NULL, 530),
    ('diuretics', 'pattern', 'D', 'damp', 'Gentle Diuretics', NULL, NULL, 540),

    -- E. Rhythm
    ('rhythm_check', 'info', 'E', 'stop', 'Rule Out Contributors First', 'W5',
     '- Overactive thyroid, or thyroid medication dose too high
- Stimulants, asthma medications, caffeine
- Food sensitivities, electrolytes
- Infection, Lyme, mold, Long COVID, MCAS', 600),
    ('rhythm_type', 'question', 'E', 'rhythm', 'Which rhythm picture?', 'W5',
     'Find the pattern first (A-D), then pick the rhythm herb that matches it. Herbs support the person; they do not cure structural or serious arrhythmias.', 610),
    ('fast_with', 'question', 'E', 'rhythm', 'What comes with the fast or pounding heart?', NULL, NULL, 620),
    ('brady', 'pattern', 'E', 'rhythm', 'Bradycardia', 'W5',
     '- Check thyroid and drug reactions
- **Avoid** overly relaxing or hypotensive herbs
- Warming, stimulating adaptogens: the ginseng family
- Shensongyangxin formula has been studied; Rich has not used it', 630),
    ('pots', 'pattern', 'E', 'rhythm', 'POTS', 'W5',
     '- Not a do-it-yourself condition: work with a practitioner; recovery is slow
- Blood sugar: small, frequent meals (a continuous glucose monitor can help)
- Hydrate with sea salt electrolytes
- Support peripheral circulation
- No caffeine or alcohol; stay gently active
- Look at gut, infections, autoimmunity
- Home BP monitoring', 640),
    ('afib', 'pattern', 'E', 'rhythm', 'AFib', 'W5',
     '- Find triggers and patterns
- Raises stroke and dementia risk: see Stroke Prevention
- No high-dose fish oil supplements; salmon and other dietary sources are fine
- Treat hypertension', 650),
    ('r_motherwort', 'pattern', 'E', 'rhythm', 'Motherwort', 'W5',
     '- Bitter, cooling, drying
- Acts like a class III antiarrhythmic
- Go slow with thyroid medication or hypothyroidism', 660),
    ('r_bugleweed', 'pattern', 'E', 'rhythm', 'Bugleweed', 'W5',
     '- Gentler than motherwort
- Also for overactive thyroid
- Go slow with thyroid medication or hypothyroidism', 670),
    ('r_nbc', 'pattern', 'E', 'rhythm', 'Night-Blooming Cactus', 'W5',
     '- Moistening, yin-nourishing
- Fresh plant tincture (1:2), about 10-15 drops, sometimes up to 1 mL or more. Start low and titrate
- Get the species right: *Selenicereus grandiflorus*', 680),
    ('r_rauwolfia', 'pattern', 'E', 'rhythm', 'Rauwolfia', 'W5',
     '- Antiarrhythmic plus hypotensive
- **Not** with low BP or depression', 690),
    ('r_yanhusuo', 'pattern', 'E', 'rhythm', 'Yan Hu Suo', 'W5',
     '- Plus blood movers if not on anticoagulants
- *Corydalis yanhusuo* specifically; don''t substitute North American *Corydalis*
- As needed rather than daily: long-term daily use has been linked to raised liver enzymes', 700),
    ('r_stress', 'pattern', 'E', 'rhythm', 'Adaptogens and Nervines', 'W2, W5',
     '- Adaptogen matched to the person (see the adaptogen note)
- Vagal maneuvers for SVT, with cardiologist guidance
- Breath and meditation build vagal tone', 710)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges (LEFT JOIN: a typo in a node key hits the NOT NULL constraint)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, v.tongue, v.pulse, v.style, v.ord
  FROM (VALUES
    ('safety', 'refer', 'Yes', 'Any red flag from the Safety Screen'::text, NULL::text, NULL::text, 'solid', 1),
    ('safety', 'quality', 'No', NULL, NULL, NULL, 'solid', 2),

    ('quality', 'heat_type', 'Hot', 'Red face, irritable, thirst', 'Red', 'Rapid', 'solid', 1),
    ('quality', 'def_feature', 'Cold or depleted', 'Pale, tired, cold hands', 'Pale', 'Weak or thin', 'solid', 2),
    ('quality', 'anticoag', 'Stuck', 'Fixed or stabbing pain', 'Purple', 'Knotted or choppy', 'solid', 3),
    ('quality', 'mind', 'Heavy or damp', 'Bloating, edema, foggy', 'Swollen, toothmarked', 'Slippery', 'solid', 4),
    ('quality', 'rhythm_check', 'Rhythm', 'Palpitations, racing, irregular or slow heartbeat. Use alongside A-D.', NULL, NULL, 'dashed', 5),

    ('heat_type', 'full_where', 'Full heat', 'True excess', 'Red with yellow coat', 'Rapid, full or wiry', 'solid', 1),
    ('heat_type', 'empty_feature', 'Empty heat', 'Yin too depleted to cool the fire', 'Dry, peeled or cracked', 'Floating, thin or empty', 'solid', 2),

    ('full_where', 'liver_fire', 'Anger, irritability', 'Anger, irritability', 'Red sides, yellow coat', 'Rapid and wiry', 'solid', 1),
    ('full_where', 'heart_fire', 'Whole face red, agitated', 'Whole face red, agitation, palpitations, thirst, bitter taste, mouth ulcers, waking often', 'Red swollen tip, midline crack', 'Rapid and full in the Heart position', 'solid', 2),
    ('full_where', 'heat_tension', 'Flushed, high BP, urgent', 'Flushed, irritable, high BP, headaches, poor sleep, everything urgent', NULL, 'Rapid', 'solid', 3),

    ('empty_feature', 'liver_yang', 'Anger, dizziness, headache', 'Anger, frustration, dizziness, headache', 'Dry, red, cracked, maybe quivering', 'Floating', 'solid', 1),
    ('empty_feature', 'heart_yin', 'Palpitations with fear', 'Palpitations with fear, dread or distress, after a shock, loss or trauma; night sweats, flushes, easily startled, disturbed dreams, dry mouth', 'Peeled, red tip, deep central crack', 'Rapid, thin or empty, irregular', 'solid', 2),

    ('def_feature', 'blood_def', 'Palpitations with anxiety', 'Palpitations with anxiety or worry, not only on exertion; dry skin, brittle hair, poor memory, pale lips, trouble falling asleep, easily startled', 'Pale, thin, slightly dry', 'Fine, weak, choppy', 'solid', 1),
    ('def_feature', 'qi_def', 'Worse on exertion', 'Palpitations or exhaustion on exertion such as climbing stairs; short of breath, sweating, pale, prolonged sadness', 'Pale, crack to tip, swollen sides', 'Empty or weak in the Heart and Lung positions', 'solid', 2),
    ('def_feature', 'yang_def', 'Exertion plus overt cold', 'Same as Qi deficiency but overtly cold: lower-body edema, damp, cold limbs, daytime sweating, bright pale face', 'Pale, wet, swollen, maybe dark purple', 'Deep, weak, knotted', 'solid', 3),
    ('def_feature', 'cold_def', 'Cold extremities, low BP', 'Cold hands and feet, low BP, fatigue, dizziness, pallor', NULL, 'Weak', 'solid', 4),
    ('def_feature', 'kidney_def', 'Dizziness, fatigue, fear', 'Dizziness, fatigue, fear; Kidney yin and/or yang depleted', NULL, NULL, 'solid', 5),
    ('def_feature', 'hypotension', 'Low BP, faintness', 'Low BP with dizziness, faintness, confusion, fatigue', NULL, NULL, 'solid', 6),

    ('anticoag', 'no_movers', 'Yes', 'Warfarin, aspirin therapy, most stroke survivors', NULL, NULL, 'solid', 1),
    ('anticoag', 'stuck_look', 'No', NULL, NULL, NULL, 'solid', 2),

    ('stuck_look', 'congealed', 'Chest pain, held emotion', 'Chest pain or angina, palpitations, long-held anger, grief or resentment, cold hands, bluish complexion', 'Purple', 'Knotted or choppy', 'solid', 1),
    ('stuck_look', 'stasis_htn', 'High BP with headache', 'High BP with stabbing or constant headache', 'Purplish', 'Knotted, choppy or wiry', 'solid', 2),
    ('stuck_look', 'stagnation', 'Veins, heavy limbs', 'Varicose veins, heavy limbs, bruising, edema, sharp localized pain', NULL, NULL, 'solid', 3),
    ('stuck_look', 'stroke_prev', 'Stroke prevention', 'AFib or other ischemic stroke risk', NULL, NULL, 'solid', 4),

    ('congealed', 'mover_temp', 'Choose movers', NULL, NULL, NULL, 'solid', 1),
    ('stasis_htn', 'mover_temp', 'Choose movers', NULL, NULL, NULL, 'solid', 1),
    ('stagnation', 'mover_temp', 'Choose movers', NULL, NULL, NULL, 'solid', 1),

    ('mover_temp', 'mover_hot', 'Runs hot', NULL, NULL, NULL, 'solid', 1),
    ('mover_temp', 'mover_cold', 'Runs cold', NULL, NULL, NULL, 'solid', 2),
    ('mover_temp', 'mover_dry', 'Dry or anemic underneath', NULL, NULL, NULL, 'solid', 3),

    ('mind', 'damp_stag', 'No', 'Worry, ungrounded, heaviness, nausea, bloating, edema', 'Pale, swollen, damp, toothmarks', 'Slippery', 'solid', 1),
    ('mind', 'phlegm', 'Yes', 'Foggy, poor concentration, emotional heaviness', 'Sticky coat, red swollen tip, red spots', 'Slippery and full', 'solid', 2),
    ('damp_stag', 'fluid', 'Check fluids', NULL, NULL, NULL, 'solid', 1),
    ('fluid', 'diuretics', 'Yes', NULL, NULL, NULL, 'solid', 1),

    ('rhythm_check', 'rhythm_type', 'Contributors ruled out', NULL, NULL, NULL, 'solid', 1),
    ('rhythm_type', 'fast_with', 'Fast or pounding', NULL, NULL, NULL, 'solid', 1),
    ('rhythm_type', 'brady', 'Slow', 'Bradycardia', NULL, NULL, 'solid', 2),
    ('rhythm_type', 'pots', 'Fast on standing', '+30 BPM within 10 minutes of standing', NULL, NULL, 'solid', 3),
    ('rhythm_type', 'afib', 'Irregular', 'AFib', NULL, NULL, 'solid', 4),

    ('fast_with', 'r_motherwort', 'Anxiety, hot picture', 'Anxiety, chest tightness, overactive thyroid', NULL, NULL, 'solid', 1),
    ('fast_with', 'r_bugleweed', 'Racing but lacks power', 'Racing, tumultuous heart that lacks power; sensitive or reactive person', NULL, NULL, 'solid', 2),
    ('fast_with', 'r_nbc', 'Fear and dread', 'Fear, dread, chest pressure; Heart Yin deficiency', NULL, 'Rapid, weak, irregular', 'solid', 3),
    ('fast_with', 'r_rauwolfia', 'High BP too', 'High blood pressure as well', NULL, NULL, 'solid', 4),
    ('fast_with', 'r_yanhusuo', 'Chest pain, congealed blood', 'Chest pain; congealed blood', 'Purple', 'Knotted', 'solid', 5),
    ('fast_with', 'r_stress', 'Stress-driven', 'Stress-driven, poor vagal tone', NULL, NULL, 'solid', 6),

    -- Cross-links between families
    ('afib', 'stroke_prev', 'Stroke risk', NULL, NULL, NULL, 'dashed', 1),
    ('r_nbc', 'heart_yin', 'Full pattern', NULL, NULL, NULL, 'dashed', 1),
    ('r_yanhusuo', 'congealed', 'Full pattern', NULL, NULL, NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, tongue, pulse, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('liver_fire', 'Scutellaria baicalensis', NULL::text, 'Clears Liver Fire'::text, 1),
    ('liver_fire', 'Viscum album', NULL, 'Cooling, bitter', 2),

    ('heart_fire', 'Gentiana lutea', NULL, 'Clears heat when no yin nourishing is needed', 1),
    ('heart_fire', 'Leonurus cardiaca', NULL, 'Clears heat, calms agitation', 2),
    ('heart_fire', 'Crataegus spp.', 'berry', 'Gently warming but clears heat from the Heart', 3),

    ('heat_tension', 'Tilia platyphyllos', NULL, 'Relaxes vessels and nerves', 1),
    ('heat_tension', 'Leonurus cardiaca', NULL, 'Palpitations with anxiety', 2),
    ('heat_tension', 'Melissa officinalis', NULL, 'Gently calms heart and nerves', 3),
    ('heat_tension', 'Hibiscus sabdariffa', 'calyx', 'Sour, cooling', 4),
    ('heat_tension', 'Viburnum prunifolium', NULL, 'Vascular spasm', 5),
    ('heat_tension', 'Verbena hastata', NULL, 'Wound tight, runs on willpower', 6),

    ('liver_yang', 'Cortex Radicis Mori Albi', NULL, 'Clears heat without depleting yin', 1),
    ('liver_yang', 'Flos Chrysanthemi Morifolii', NULL, 'Cools and moistens', 2),
    ('liver_yang', 'Tilia platyphyllos', NULL, 'Yin-nourishing', 3),
    ('liver_yang', 'Prunella vulgaris', NULL, 'Only with yin nourishers', 4),
    ('liver_yang', 'Viscum album', NULL, 'Only with yin nourishers', 5),
    ('liver_yang', 'Valeriana officinalis', NULL, 'Start slow; can stimulate', 6),

    ('heart_yin', 'Selenicereus grandiflorus', 'stem', 'The match: fear, dread, chest pressure', 1),
    ('heart_yin', 'Tilia platyphyllos', NULL, 'Moistening', 2),
    ('heart_yin', 'Avena sativa', 'milky oats', 'Nourishes and calms', 3),
    ('heart_yin', 'Crataegus spp.', 'berry', 'Heart tonic', 4),
    ('heart_yin', 'Leonurus cardiaca', NULL, 'If heat needs clearing', 5),
    ('heart_yin', 'Lycopus spp.', NULL, 'If heat needs clearing', 6),

    ('blood_def', 'Urtica dioica', 'leaf', 'Builds blood', 1),
    ('blood_def', 'Rumex crispus', NULL, 'Builds blood', 2),
    ('blood_def', 'Arctium lappa', NULL, 'Builds blood', 3),
    ('blood_def', 'Taraxacum officinale', 'root', 'Builds blood', 4),
    ('blood_def', 'Angelica sinensis', NULL, 'If cold, anemic, fatigued', 5),
    ('blood_def', 'Tilia platyphyllos', NULL, 'Calms', 6),
    ('blood_def', 'Avena sativa', 'milky oats', 'Calms (or oat straw)', 7),
    ('blood_def', 'Crataegus spp.', 'berry', 'Calms', 8),
    ('blood_def', 'Selenicereus grandiflorus', 'stem', 'For palpitations', 9),

    ('qi_def', 'Crataegus spp.', 'berry', 'Strengthens contraction, slows the rate', 1),
    ('qi_def', 'Selenicereus grandiflorus', 'stem', 'Strengthens contraction, slows the rate', 2),
    ('qi_def', 'Cordyceps militaris', 'fruiting body', 'Lungs and stamina', 3),

    ('yang_def', 'Crataegus spp.', 'berry', 'Supportive, alongside medical care', 1),
    ('yang_def', 'Selenicereus grandiflorus', 'stem', 'Supportive, alongside medical care', 2),

    ('cold_def', 'Zingiber officinale', NULL, 'Warms circulation and digestion', 1),
    ('cold_def', 'Capsicum annuum', NULL, 'Stimulates blood flow', 2),
    ('cold_def', 'Rosmarinus officinalis', NULL, 'Circulation plus mental clarity', 3),
    ('cold_def', 'Zanthoxylum americanum', NULL, 'Cold, sluggish tissues', 4),

    ('kidney_def', 'Cordyceps militaris', 'fruiting body', NULL, 1),
    ('kidney_def', 'Fructus Lycii Chinensis', NULL, NULL, 2),
    ('kidney_def', 'Schisandra chinensis', NULL, NULL, 3),
    ('kidney_def', 'Avena sativa', 'milky oats', NULL, 4),

    ('hypotension', 'Glycyrrhiza glabra', NULL, 'Raises BP', 1),
    ('hypotension', 'Aesculus hippocastanum', NULL, NULL, 2),
    ('hypotension', 'Rosmarinus officinalis', NULL, 'Often helpful', 3),

    ('no_movers', 'Crataegus spp.', 'berry', 'Safe to use', 1),
    ('no_movers', 'Viburnum prunifolium', NULL, 'Relaxes vessel walls', 2),
    ('no_movers', 'Viburnum opulus', NULL, 'Relaxes vessel walls', 3),

    ('congealed', 'Salvia miltiorrhiza', NULL, 'Ischemia, angina', 1),
    ('congealed', 'Corydalis yanhusuo', 'tuber', 'Arrhythmia, angina, pain; as needed rather than daily', 2),
    ('congealed', 'Radix Pseudoginseng', NULL, 'Moves blood, also stops bleeding', 3),
    ('congealed', 'Radix Puerariae', NULL, 'Ischemia and angina', 4),
    ('congealed', 'Crataegus spp.', 'berry', NULL, 5),
    ('congealed', 'Viburnum prunifolium', NULL, 'Keeps vessel walls supple (adjunct)', 6),
    ('congealed', 'Viburnum opulus', NULL, 'Keeps vessel walls supple (adjunct)', 7),

    ('stasis_htn', 'Angelica sinensis', NULL, NULL, 1),
    ('stasis_htn', 'Ginkgo biloba', NULL, NULL, 2),
    ('stasis_htn', 'Salvia miltiorrhiza', NULL, NULL, 3),

    ('stagnation', 'Curcuma longa', NULL, 'Sluggish, pooling, inflamed', 1),
    ('stagnation', 'Zingiber officinale', NULL, 'Warms and moves', 2),
    ('stagnation', 'Cinnamomum spp.', NULL, 'Warms and moves', 3),
    ('stagnation', 'Angelica sinensis', NULL, NULL, 4),
    ('stagnation', 'Salvia miltiorrhiza', NULL, NULL, 5),

    ('stroke_prev', 'Allium sativum', NULL, 'In food, for almost everyone', 1),
    ('stroke_prev', 'Ginkgo biloba', NULL, NULL, 2),
    ('stroke_prev', 'Salvia miltiorrhiza', NULL, NULL, 3),
    ('stroke_prev', 'Angelica sinensis', NULL, NULL, 4),

    ('mover_hot', 'Ginkgo biloba', NULL, 'Moves blood without heat', 1),
    ('mover_cold', 'Capsicum annuum', NULL, NULL, 1),
    ('mover_cold', 'Cinnamomum spp.', NULL, NULL, 2),
    ('mover_cold', 'Zingiber officinale', NULL, NULL, 3),
    ('mover_dry', 'Angelica sinensis', NULL, 'Moves and builds blood', 1),

    ('damp_stag', 'Sclerotium Poriae Cocos', NULL, 'Spleen and fluid regulation', 1),
    ('damp_stag', 'Inula helenium', NULL, 'Warming, aromatic, moves damp', 2),
    ('damp_stag', 'Schisandra chinensis', NULL, 'Constitutional tonic', 3),

    ('phlegm', 'Sclerotium Poriae Cocos', NULL, 'Calms heart-mind, resolves phlegm', 1),
    ('phlegm', 'Rosmarinus officinalis', NULL, 'Fog plus poor circulation to the extremities', 2),

    ('diuretics', 'Taraxacum officinale', 'leaf', 'Spares potassium', 1),
    ('diuretics', 'Apium graveolens', NULL, NULL, 2),
    ('diuretics', 'Sclerotium Poriae Cocos', NULL, NULL, 3),
    ('diuretics', 'Urtica dioica', 'leaf', NULL, 4),
    ('diuretics', 'Petroselinum crispum', NULL, NULL, 5),

    ('brady', 'Panax ginseng', NULL, 'Warming, stimulating', 1),
    ('r_motherwort', 'Leonurus cardiaca', NULL, 'Bitter, cooling, drying', 1),
    ('r_bugleweed', 'Lycopus spp.', NULL, 'Gentler than motherwort', 1),
    ('r_nbc', 'Selenicereus grandiflorus', 'stem', 'Moistening, yin-nourishing', 1),
    ('r_rauwolfia', 'Rauvolfia serpentina', 'root', 'Not with low BP or depression', 1),
    ('r_yanhusuo', 'Corydalis yanhusuo', 'tuber', 'As needed rather than daily', 1),
    ('r_stress', 'Scutellaria lateriflora', NULL, 'Nervine', 1),
    ('r_stress', 'Passiflora incarnata', NULL, 'Nervine', 2),
    ('r_stress', 'Valeriana officinalis', NULL, 'Nervine', 3)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'tip', 'Fits almost everyone: Hawthorn (*Crataegus spp.*)',
   'Bridges nourishing and tonic actions and suits most patterns (W1). Gently warming overall but clears heat from the Heart, so it works for cold people with trapped heat (W3, W4). The supreme heart tonic, but more for overall heart health than as a direct antiarrhythmic (W5). Not everybody''s medicine, but always worth trying (W4). Use great care with beta blockers, other hypotensive drugs, and cardiac glycosides (W5).', 10),

  (v_fc, 'safety', 'danger', 'Refer out or get a medical evaluation first',
   '- Unexplained chest pain or angina (W3, W4, W5)
- Shortness of breath + ankle swelling + a cough that worsens lying down (W1)
- BP over 180 systolic and/or over 120 diastolic: hypertensive emergency (W4)
- A sudden, severe, unprecedented drop in BP (W4)
- Fast heartbeat with chest pain, severe dizziness or near fainting, marked shortness of breath, or weakness; anything new, acute, or worse than before (W5)
- Recurring rhythm episodes: suggest an EKG, and encourage the client to keep their cardiologist informed (W5)
- Stroke signs: emergency care with no delay (W5)
- Heart failure, or Heart Yang deficiency signs that can correlate with it (W3, W5)
- Severe Shen disturbance: psychosis, violence, aphasia, talking to oneself (W3)
- POTS is not a do-it-yourself condition; work closely with a practitioner (W5)
- When in doubt, refer out, and offer to keep working alongside conventional care (W4, W5)', 10),

  (v_fc, 'safety', 'warning', 'Medications and contraindications',
   '- **Anticoagulants (warfarin, aspirin therapy, most stroke survivors):** avoid all blood movers: dan shen, ginkgo, dang gui, tienchi. Caution with medicinal-dose garlic; culinary garlic is fine. After a stroke, focus on diet and lifestyle and be very conservative with herbs (W3, W4, W5)
- **BP medications, including beta blockers and calcium channel blockers:** introduce hypotensive herbs slowly; watch for dizziness and orthostatic lightheadedness (W3, W4, W5)
- **Antiarrhythmic medications, ablation, pacemaker:** herbs are still possible, but go slow and coordinate with the physician (W5)
- **Statins:** add CoQ10 and milk thistle (W3)
- **Many medications:** start low and go slow (W1 Frank case)
- **Hypertension:** avoid whole licorice (sodium and fluid retention), ginseng, and rhodiola. DGL is fine for the gut (W4)
- **Low BP with hypotensive meds:** a dose review with the prescriber comes first (W4)
- **AFib or arrhythmia-prone:** avoid higher-dose fish oil or omega-3 supplements; salmon and other dietary sources are fine (W5)
- **Thyroid medication or hypothyroidism:** go slow with motherwort and bugleweed (W5)
- **Rauwolfia:** avoid with low BP or depression (W5)
- **Scotch broom:** avoid in pregnancy, AV block, or hypertension (W5)
- **Foxglove and lily of the valley:** historical context only. Foxglove is deadly and never used; lily of the valley only by highly trained herbalists (W5)
- **Ischemic vs hemorrhagic stroke:** these need very different herbs. The blood movers here are for ischemic risk only (W5)', 20),

  (v_fc, 'A', 'note', 'Heat notes',
   '- Motherwort clears heat and linden nourishes yin, so they complement each other and can be combined (W3)
- Cooling motherwort or bugleweed pairs well with moistening night-blooming cactus ("bringing on the rain") (W5)
- Night-blooming cactus dose: fresh plant tincture (1:2), about 10-15 drops, sometimes up to 1 mL or more. Start low and titrate. Get the species right: *Selenicereus grandiflorus* (W5)
- In heart disease, moving stagnation matters more than simply cooling, so a gently warming herb like hawthorn can still fit a hot picture (W3)
- With Heart Fire from sadness, also look at Heart and Lung pulses (weak, choppy, agitated). With Heart Fire from anger, look for Liver Fire or Liver Yang signs (W3)', 10),

  (v_fc, 'B', 'note', 'Choosing an adaptogen for a depleted person',
   'Match the adaptogen to the person''s energy; no single adaptogen is best (W1, W5).
- **Cold and depleted:** Asian ginseng, which is warming and stimulating. Avoid it with hypertension (W4)
- **Exhausted and anxious, depleted by chronic stress:** Ashwagandha, which is warming and tonifying
- **Hot or dry:** American ginseng, which is cooler and moistening
- **Long-term use and immune support:** Eleuthero
- **Debilitated, needs lung and heart endurance:** Cordyceps
- **Needs calming and immune balance:** Reishi
- **Whole-body tonic for liver, kidney, heart, and nerves:** Schisandra
- **Needs uplift and clarity, gentle daily tea:** Tulsi
- **Stress disturbing heart rhythm:** adaptogens help restore autonomic regulation through the HPA axis (W5)', 10),

  (v_fc, 'B', 'note', 'Heart failure',
   'Heart failure and AFib raise each other''s risk. Herbs support but cannot fix structural problems, so be realistic about expectations in long-standing heart failure. Hawthorn and night-blooming cactus are positive inotropes and negative chronotropes: they strengthen the beat and slow the rate (W5).', 20),

  (v_fc, 'C', 'note', 'Stagnation notes',
   '- Congealed blood is usually the late stage of another pattern (Heart Fire, or Qi, Yang, or Blood deficiency), so treat the underlying pattern too (W3)
- Black haw and crampbark relax vessel walls, which keeps them supple and less prone to plaque. They are useful adjuncts here (W3)
- Yan hu suo means *Corydalis yanhusuo* specifically; don''t substitute North American *Corydalis*. Daily long-term use has been linked to raised liver enzymes (W5)', 10),

  (v_fc, 'E', 'note', 'Foundations for every rhythm complaint',
   '- **Cut stimulants:** stop caffeine at least for a while to see whether it''s a trigger. Reduce processed foods (sodium), and test common food sensitivities (gluten, nightshades, dairy)
- **Magnesium:** food first, plus Epsom salt baths or foot baths. Oat straw is "the best" (strong overnight infusion or powder, not tincture), and nettle also helps. Cacao is rich in magnesium, but its caffeine may be too stimulating
- **Potassium over sodium:** apricots, bananas, avocados, nuts and seeds, legumes, spinach, vegetables, seaweed (also replaces the iodine lost from iodized salt). Check labs before supplementing potassium or calcium
- **Vagal tone:** healthy HRV and quick heart rate recovery after exercise both point to lower arrhythmia risk. Breath, meditation, and adaptogens build it (W2, W5)
- **Recovery isn''t linear,** especially with POTS, Lyme, and Long COVID. Prepare clients for setbacks, plateaus, and step-changes', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'tongue-pulse', 'Tongue and Pulse Quick Lookup', 'Lookup',
   'Use this the other way around: if you notice a sign, these are the patterns to consider. Tap a pattern to jump there.',
   NULL,
   '{"columns": ["You see", "Think"], "rows": [
     {"cells": ["Tongue **tip** red or swollen", "Heart Fire, Heart Yin deficiency, Phlegm in Heart-Mind (W3, W5)"], "node_keys": ["heart_fire", "heart_yin", "phlegm"]},
     {"cells": ["Tongue **sides** red", "Liver Fire or Liver Yang (W3, W4)"], "node_keys": ["liver_fire", "liver_yang"]},
     {"cells": ["Tongue red + **yellow coat**", "Full heat: Heart Fire, Liver Fire (W3, W4)"], "node_keys": ["heart_fire", "liver_fire"]},
     {"cells": ["Tongue **peeled**, dry, red, deep central crack", "Heart Yin deficiency (W3, W5)"], "node_keys": ["heart_yin"]},
     {"cells": ["Tongue dry, red, cracked, **quivering**", "Liver Yang Rising (W4)"], "node_keys": ["liver_yang"]},
     {"cells": ["Tongue **pale**, thin, slightly dry", "Heart Blood deficiency (W3, W5)"], "node_keys": ["blood_def"]},
     {"cells": ["Tongue pale, **wet**, swollen", "Heart Yang deficiency (W3)"], "node_keys": ["yang_def"]},
     {"cells": ["Tongue pale, swollen, **toothmarks**", "Damp Stagnation (W4)"], "node_keys": ["damp_stag"]},
     {"cells": ["Tongue pale, crack to tip, swollen sides or indented tip", "Heart Qi deficiency (W3, W5)"], "node_keys": ["qi_def"]},
     {"cells": ["Tongue **purple** or purplish", "Congealed Heart Blood, Blood Stasis (W3, W4, W5)"], "node_keys": ["congealed", "stasis_htn"]},
     {"cells": ["Tongue **sticky** coat, red spots", "Phlegm in Heart-Mind (W3)"], "node_keys": ["phlegm"]},
     {"cells": ["Pulse **rapid + full** (Heart position)", "Heart Fire (W3)"], "node_keys": ["heart_fire"]},
     {"cells": ["Pulse **rapid + wiry**", "Liver Fire (W4)"], "node_keys": ["liver_fire"]},
     {"cells": ["Pulse **floating**", "Liver Yang Rising, yin deficiency (W3, W4, W5)"], "node_keys": ["liver_yang", "heart_yin"]},
     {"cells": ["Pulse **rapid, thin or empty, irregular**", "Heart Yin deficiency: think night-blooming cactus (W3, W5)"], "node_keys": ["heart_yin"]},
     {"cells": ["Pulse **fine, weak, choppy**", "Heart Blood deficiency (W3, W5)"], "node_keys": ["blood_def"]},
     {"cells": ["Pulse **weak** in Heart and Lung positions", "Heart Qi or Yang deficiency (W3, W5)"], "node_keys": ["qi_def", "yang_def"]},
     {"cells": ["Pulse **deep, weak, knotted**", "Heart Yang deficiency (W3)"], "node_keys": ["yang_def"]},
     {"cells": ["Pulse **knotted** (slow, sputtering)", "Congealed Heart Blood (W3, W5)"], "node_keys": ["congealed"]},
     {"cells": ["Pulse **taut or wiry**", "Liver involvement (W3, W4)"], "node_keys": ["liver_fire", "liver_yang"]},
     {"cells": ["Pulse **slippery**", "Damp Stagnation, Phlegm (W3, W4)"], "node_keys": ["damp_stag", "phlegm"]}
   ]}'::jsonb,
   'Pulse positions (W3): left wrist is Heart, Liver, and Kidney-reproductive; right wrist is Lung, Spleen, and Kidney-urinary.',
   10),

  (v_fc, 'emotional-driver', 'Emotional Driver', 'Add-ons',
   'Ask: "How does your emotional distress show up in your body, and where does it feel like tension?" (W4, W1)',
   NULL,
   '{"columns": ["Driver", "Herbs"], "rows": [
     {"cells": ["Anger, frustration", "Clear heat and calm the Liver: see Liver Fire or Liver Yang Rising. Artichoke leaf works on lipids and liver frustration together (W3)"], "node_keys": ["liver_fire", "liver_yang"]},
     {"cells": ["Fear, white coat hypertension", "Address the fear response; home BP monitoring may backfire. Kidney support (W4)"], "node_keys": ["kidney_def"]},
     {"cells": ["Fear or dread with palpitations, after shock or trauma", "Night-blooming cactus (W3, W5)"], "node_keys": ["heart_yin"]},
     {"cells": ["Tension held in the body", "Motherwort, wood betony, valerian, black haw, crampbark"]},
     {"cells": ["Grief, an open or heavy heart", "Hawthorn berry, rose, linden (W1)"]},
     {"cells": ["Palpitations with anxiety", "Motherwort; bugleweed for sensitive people (W1, W5)"], "node_keys": ["r_motherwort", "r_bugleweed"]},
     {"cells": ["Wound tight, perfectionist, overworked", "Blue vervain (W1, W2)"], "node_keys": ["heat_tension"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'sleep', 'Sleep: What Is Actually Getting in the Way?', 'Add-ons', '(W2)', NULL,
   '{"columns": ["Sleep pattern", "Herbs", "Dosing"], "rows": [
     {"cells": ["Tension, irritability, racing mind", "Skullcap (*S. lateriflora*), blue vervain, chamomile (with a digestive component), lavender, passionflower (circular rumination)", "Small, frequent doses through the day"]},
     {"cells": ["Can''t cross the threshold into sleep", "Valerian; hops for warm, tense types, not for cold, depleted ones", "30-60 min before bed"]},
     {"cells": ["Depleted, sleep doesn''t restore", "Milky oats, ashwagandha", "Daily for weeks to months"]},
     {"cells": ["Middle-of-night waking", "California poppy, plus daytime ashwagandha (W4 case)", "Evening or on waking"]}
   ]}'::jsonb,
   NULL, 30),

  (v_fc, 'blood-pressure', 'Blood Pressure', 'Add-ons', '(W4)',
   '- **First steps:** identify triggers (sleep, caffeine, sodium from processed food, emotions); ask whether the BP is labile or steady
- **Hot or anger-driven picture:** hawthorn + hibiscus tea, 2 heaping Tbsp each of the powder in 1 qt boiling water, steeped 1 hour
- **Hypertension with atherosclerosis:** olive leaf
- **Liver Fire or Liver Yang Rising:** mistletoe, with yin nourishers if yin is depleted
- **When other herbs haven''t been enough:** Rauwolfia, which lowers sympathetic nervous system tone. It also fits when the person tends toward a fast or irregular heartbeat (W5)
- **Starting formula:** Cardio Calmpound (hawthorn, linden, motherwort, olive leaf, mistletoe), 60 drops 2-3x/day
- **Foods:** garlic (works cooked), pomegranate (1-2 oz juice), celery seed, leafy greens, cacao, potassium-rich foods (W5)',
   NULL, NULL, 40),

  (v_fc, 'lipids', 'Lipids and Plaque', 'Add-ons', '(W3)',
   '- **Dyslipidemia + liver or frustration picture:** artichoke leaf (raises HDL)
- **High LDL + hypothyroid:** guggul (myrrh is a milder substitute)
- **Plaque:** berberine herbs: barberry, Oregon grape, coptis
- **Liver clearance:** dandelion root, gentian
- **Lowering LDL fast:** red yeast rice, 600 mg/day; it depletes CoQ10
- **Foods:** oyster mushrooms (natural statins), garlic, cacao, beans
- **High uric acid or gout:** celery seed, tart cherry juice, avoid high-purine foods',
   NULL, NULL, 50),

  (v_fc, 'blood-sugar', 'Blood Sugar and Metabolic', 'Add-ons', '(W1, W5)',
   'Cinnamon, fenugreek, berberine herbs (goldenseal, Oregon grape), bitter melon, gymnema, and digestive bitters. Blood sugar swings matter for POTS too; a continuous glucose monitor can help (W5).',
   NULL, NULL, 60),

  (v_fc, 'oral-health', 'Oral Health', 'Add-ons', '(W1, W2)',
   'Ask about bleeding gums and any history of gum disease. Use as rinses: sage, myrrh, calendula, goldenseal, echinacea, and plantain (for sore gums and ulcers).',
   NULL, NULL, 70),

  (v_fc, 'movement', 'Movement Support', 'Add-ons', '(W2)',
   '- **Breathless or depleted during activity:** cordyceps
- **Stamina without overstimulation:** eleuthero
- **Endurance:** schisandra',
   NULL, NULL, 80);

  -- -------------------------------------------------------------------------
  -- Herb terms: words in this flowchart's text that link to an herb page
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('hawthorn berry', 'Crataegus spp.', 'berry'::text),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('Baikal skullcap', 'Scutellaria baicalensis', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('mistletoe', 'Viscum album', NULL),
    ('gentian', 'Gentiana lutea', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('linden', 'Tilia platyphyllos', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('hibiscus', 'Hibiscus sabdariffa', 'calyx'),
    ('black haw', 'Viburnum prunifolium', NULL),
    ('crampbark', 'Viburnum opulus', NULL),
    ('blue vervain', 'Verbena hastata', NULL),
    ('mulberry bark', 'Cortex Radicis Mori Albi', NULL),
    ('chrysanthemum', 'Flos Chrysanthemi Morifolii', NULL),
    ('self-heal', 'Prunella vulgaris', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('night-blooming cactus', 'Selenicereus grandiflorus', 'stem'),
    ('milky oats', 'Avena sativa', 'milky oats'),
    ('oat straw', 'Avena sativa', 'straw'),
    ('bugleweed', 'Lycopus spp.', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('yellow dock', 'Rumex crispus', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('dandelion root', 'Taraxacum officinale', 'root'),
    ('dandelion leaf', 'Taraxacum officinale', 'leaf'),
    ('dang gui', 'Angelica sinensis', NULL),
    ('dong quai', 'Angelica sinensis', NULL),
    ('cordyceps', 'Cordyceps militaris', 'fruiting body'),
    ('ginger', 'Zingiber officinale', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('prickly ash', 'Zanthoxylum americanum', NULL),
    ('goji', 'Fructus Lycii Chinensis', NULL),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('horse chestnut', 'Aesculus hippocastanum', NULL),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('dan shen', 'Salvia miltiorrhiza', NULL),
    ('yan hu suo', 'Corydalis yanhusuo', 'tuber'),
    ('tienchi', 'Radix Pseudoginseng', NULL),
    ('kudzu', 'Radix Puerariae', NULL),
    ('turmeric', 'Curcuma longa', NULL),
    ('cinnamon', 'Cinnamomum spp.', NULL),
    ('garlic', 'Allium sativum', NULL),
    ('poria', 'Sclerotium Poriae Cocos', NULL),
    ('elecampane', 'Inula helenium', NULL),
    ('celery seed', 'Apium graveolens', NULL),
    ('parsley', 'Petroselinum crispum', NULL),
    ('rauwolfia', 'Rauvolfia serpentina', 'root'),
    ('passionflower', 'Passiflora incarnata', NULL),
    ('Asian ginseng', 'Panax ginseng', NULL),
    ('American ginseng', 'Panax quinquefolius', NULL),
    ('ashwagandha', 'Withania somnifera', NULL),
    ('eleuthero', 'Eleutherococcus senticosus', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('scotch broom', 'Cytisus scoparius', NULL),
    ('lily of the valley', 'Convallaria majalis', NULL),
    ('wood betony', 'Stachys officinalis', NULL),
    ('rose', 'Rosa spp.', 'petal'),
    ('chamomile', 'Matricaria recutita', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('California poppy', 'Eschscholzia californica', NULL),
    ('olive leaf', 'Olea europaea', NULL),
    ('artichoke leaf', 'Cynara scolymus', NULL),
    ('guggul', 'Commiphora mukul', NULL),
    ('myrrh', 'Commiphora molmol', NULL),
    ('barberry', 'Berberis vulgaris', NULL),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('coptis', 'Rhizoma Coptidis Chinensis', NULL),
    ('fenugreek', 'Trigonella foenum-graecum', NULL),
    ('bitter melon', 'Momordica charantia', NULL),
    ('gymnema', 'Gymnema sylvestre', 'leaf'),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('sage', 'Salvia officinalis', NULL),
    ('calendula', 'Calendula officinalis', NULL),
    ('echinacea', 'Echinacea spp.', NULL),
    ('plantain', 'Plantago major', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '485: loaded flowchart %', v_slug;
END $$;
