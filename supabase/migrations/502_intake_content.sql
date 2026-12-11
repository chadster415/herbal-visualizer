-- 502: Comprehensive intake assessment - content
--
-- A practitioner script used during the visit, built from the 13 herb selection
-- flowcharts (485-497). Seven parts:
--   1 safety         - red flags merged from every chart's stop nodes and safety callouts
--   2 medications    - medications, pregnancy and diagnoses that flag herbs to avoid
--   3 constitution   - five tissue-state spectrums, asked once, linked to the
--                      warm/cold, damp/dry, tense/lax branches across the charts
--   4 systems        - one yes/no line per flowchart
--   5 followups      - GENERATED from the flowcharts by sync_intake_followups()
--   6 tongue_pulse   - options taken from the charts' tongue and pulse signs
--   7 lifestyle      - background questions the charts use as causes or modifiers
--
-- Idempotent: every helper upserts, so re-running keeps option ids (and any
-- saved answers) intact.
-- Not in the DB, so left out of the herb flags: tienchi, blueberry leaf.

SET search_path TO herbal, public;

DO $$
DECLARE
  heart CONSTANT TEXT := 'heart-health-herb-selection';
  sleep CONSTANT TEXT := 'sleep-herb-selection';
  mens  CONSTANT TEXT := 'menstrual-herb-selection';
  dig   CONSTANT TEXT := 'digestive-herb-selection';
  resp  CONSTANT TEXT := 'respiratory-herb-selection';
  skin  CONSTANT TEXT := 'skin-herb-selection';
  uri   CONSTANT TEXT := 'urinary-herb-selection';
  msk   CONSTANT TEXT := 'musculoskeletal-herb-selection';
  nerv  CONSTANT TEXT := 'nervous-herb-selection';
  imm   CONSTANT TEXT := 'immune-herb-selection';
  endo  CONSTANT TEXT := 'endocrine-herb-selection';
  men   CONSTANT TEXT := 'mens-health-herb-selection';
  cv    CONSTANT TEXT := 'cardiovascular-herb-selection';
  r     RECORD;
BEGIN

  -- -------------------------------------------------------------------------
  -- Sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.intake_sections (key, title, intro, always_asked, sort_order) VALUES
    ('safety', 'Part 1: Safety screen',
     'Ask every question. **Any yes means medical evaluation comes first.** Offer to keep working alongside conventional care.',
     true, 1),
    ('medications', 'Part 2: Medications, pregnancy and diagnoses',
     'These do not stop the intake. Each yes flags herbs to avoid or use with caution in every later recommendation.',
     true, 2),
    ('constitution', 'Part 3: Constitution',
     'Asked once about the whole person. Rate each spectrum from what you hear and see. These answers stand in for the warm-or-cold, damp-or-dry and tight-or-weak questions the individual charts ask.',
     true, 3),
    ('systems', 'Part 4: Body systems review',
     'One line per flowchart. Each yes opens that system''s follow-ups in Part 5.',
     true, 4),
    ('followups', 'Part 5: System follow-ups',
     'Generated from the flowcharts. Only the systems marked yes in Part 4 are shown, and each answer opens the next question on that branch.',
     false, 5),
    ('tongue_pulse', 'Part 6: Tongue and pulse',
     'Observed, not asked. Options come from the signs the flowcharts already use.',
     true, 6),
    ('lifestyle', 'Part 7: Lifestyle and history',
     'Background the charts use as causes or modifiers.',
     true, 7)
  ON CONFLICT (key) DO UPDATE SET
    title = EXCLUDED.title, intro = EXCLUDED.intro,
    always_asked = EXCLUDED.always_asked, sort_order = EXCLUDED.sort_order;

  -- -------------------------------------------------------------------------
  -- Part 1: Safety screen
  -- -------------------------------------------------------------------------
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('chest_pain',      'Any chest pain or pressure, especially with exertion?',                                         'Angina or a cardiac event',                         'Heart Health, Cardiovascular'),
      ('heart_failure',   'Breathless, with swollen ankles or a cough that is worse lying down?',                          'Heart failure',                                     'Heart Health, Cardiovascular'),
      ('bp_extreme',      'Blood pressure over 180/120, or a sudden severe drop?',                                         'Hypertensive emergency',                            'Heart Health'),
      ('fast_heart',      'A fast heartbeat with chest pain, fainting, marked breathlessness or weakness?',                'Arrhythmia emergency',                              'Heart Health'),
      ('stroke',          'Face drooping, arm weakness or slurred speech, now or recently?',                               'Stroke: emergency care with no delay',              'Heart Health'),
      ('bp_pregnancy',    'High blood pressure during pregnancy?',                                                         'Gestational hypertension',                          'Cardiovascular'),
      ('crisis',          'Confusion, hallucinations, loss of speech, or thoughts of harming yourself or others?',        'Severe Shen disturbance or crisis',                 'Heart Health, Menstrual'),
      ('fever',           'A fever that won''t break, or feeling very unwell after a chest infection?',                    'Pneumonia',                                         'Respiratory'),
      ('cough',           'A cough lasting more than a few weeks, or coughing up blood?',                                  'Serious lung disease',                              'Respiratory'),
      ('asthma_now',      'An asthma attack happening now?',                                                               'Acute asthma',                                      'Respiratory'),
      ('urine_blood',     'Any blood in the urine (red or brown)?',                                                        'Stone, infection or tumour',                        'Urinary'),
      ('edema',           'Swelling or water retention with no known cause?',                                              'Liver, kidney, heart or pregnancy cause',           'Urinary'),
      ('retention',       'Unable to pass urine, or a very weak stream with pain?',                                        'Urinary retention',                                 'Urinary, Men''s Health'),
      ('gallbladder',     'Severe upper right belly pain spreading to the shoulder blade?',                                'Gallbladder attack',                                'Digestive'),
      ('jaundice',        'Any yellowing of the skin or eyes?',                                                            'Jaundice or liver disease',                         'Digestive'),
      ('ulcer',           'Stomach pain that hasn''t improved within a week?',                                             'Ulcer',                                             'Digestive'),
      ('stool_blood',     'Blood in the stool, or black stool?',                                                           'Bowel bleeding or IBD (standard screen, not in the charts)', 'Digestive'),
      ('pelvic_pain',     'Period pain on one side, or pain that started later in life?',                                  'Pelvic lesion or endometriosis',                    'Menstrual'),
      ('pregnancy_check', 'A missed period with any chance of pregnancy?',                                                 'Pregnancy: rule out before any emmenagogue',        'Menstrual'),
      ('bleeding',        'Very heavy bleeding right now, or signs of anaemia?',                                           'Haemorrhage or fibroids',                           'Menstrual'),
      ('wound',           'A deep, puncture, bite or infected wound (red, hot, oozing)?',                                  'Deep wound infection',                              'Skin'),
      ('weight_loss',     'Unexplained weight loss, night sweats, or a hard lump that doesn''t go away?',                 'Cancer screening (standard screen, not in the charts)', 'Immune')
    ) AS v(key, prompt, points_to, charts)
  LOOP
    PERFORM herbal.intake_add_question('safety', 'safety:' || r.key, r.prompt, 'yes_no',
                                       'From: ' || r.charts, r.n::INTEGER);
    PERFORM herbal.intake_add_option('safety:' || r.key, 'yes', 'Yes', 0, 'refer', r.points_to);
  END LOOP;

  -- -------------------------------------------------------------------------
  -- Part 2: Medications, pregnancy and diagnoses
  -- -------------------------------------------------------------------------
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('anticoag',     'Are you on a blood thinner such as warfarin or daily aspirin, or have you had a stroke?', 'yes_no', 'Most stroke survivors are on anticoagulants. Avoid all blood movers.'),
      ('bp_meds',      'Do you take blood pressure medication? How many?',                                         'yes_no', 'Introduce hypotensive herbs slowly; watch for dizziness on standing. With several BP drugs, less is more.'),
      ('low_bp',       'Do you have low blood pressure?',                                                          'yes_no', NULL),
      ('high_bp',      'Do you have high blood pressure?',                                                         'yes_no', 'DGL is fine for the gut; whole licorice is not.'),
      ('rhythm_meds',  'Any heart rhythm medication, a pacemaker, or an ablation?',                                'yes_no', 'Herbs are still possible: go slow and coordinate with the physician.'),
      ('slow_hr',      'Is your resting heart rate slow (bradycardia)?',                                           'yes_no', NULL),
      ('psych_meds',   'Any SSRIs, MAOIs, levodopa or other psychiatric medication?',                              'yes_no', 'St. John''s wort: serotonin syndrome risk with SSRIs.'),
      ('sedatives',    'Any sedatives, sleeping pills or benzodiazepines?',                                        'yes_no', 'Hypnotics are not combined with sedative medication; most are also hypotensive.'),
      ('thyroid',      'Thyroid medication, or a known thyroid condition?',                                        'yes_no', 'Check which way the thyroid leans before using tulsi.'),
      ('diabetes',     'Do you have diabetes or blood sugar trouble? Which kind?',                                 'single', 'Blood sugar herbs can drop glucose quickly: medication doses may need lowering.'),
      ('immuno',       'Any immunosuppressants, chemotherapy or antifungal medication?',                           'yes_no', NULL),
      ('pregnancy',    'Are you pregnant, trying to conceive, or breastfeeding?',                                  'single', NULL),
      ('autoimmune',   'Any autoimmune condition?',                                                                'yes_no', 'Avoid immune stimulants: stimulation may worsen antibody damage.'),
      ('infection',    'Any active infection right now?',                                                          'yes_no', 'Astragalus before and after an infection, never during.'),
      ('gallstones',   'Any gallstones?',                                                                          'yes_no', 'Choleretics such as dandelion root, artichoke and turmeric are safer.'),
      ('liver',        'Any liver disease, or heavy alcohol use?',                                                 'yes_no', 'Alcohol tinctures may be a problem: use glycerites, or evaporate the alcohol in hot water.'),
      ('depression',   'Any depression?',                                                                          'yes_no', NULL),
      ('estrogen',     'Fibroids, endometriosis, or an estrogen-sensitive cancer?',                                'yes_no', NULL),
      ('oxalate',      'Kidney stones of the oxalate type?',                                                       'yes_no', NULL),
      ('g6pd',         'G6PD deficiency?',                                                                         'yes_no', NULL),
      ('supplements',  'What supplements and other herbs are you taking now?',                                     'text',   'Check each against the herb-drug interaction table.')
    ) AS v(key, prompt, answer_type, guidance)
  LOOP
    PERFORM herbal.intake_add_question('medications', 'med:' || r.key, r.prompt, r.answer_type, r.guidance, r.n::INTEGER);
    IF r.answer_type = 'yes_no' THEN
      PERFORM herbal.intake_add_option('med:' || r.key, 'yes', 'Yes', 0, 'caution', NULL);
    END IF;
  END LOOP;

  PERFORM herbal.intake_add_option('med:diabetes', 'none', 'No',                      0);
  PERFORM herbal.intake_add_option('med:diabetes', 'ir',   'Insulin resistance or prediabetes', 1);
  PERFORM herbal.intake_add_option('med:diabetes', 't2',   'Type 2 diabetes',          2, 'caution', NULL);
  PERFORM herbal.intake_add_option('med:diabetes', 't1',   'Type 1, or on insulin',    3, 'caution', 'Type 1 is treated with insulin and diet; there is no role for oral hypoglycemics.');

  PERFORM herbal.intake_add_option('med:pregnancy', 'no',            'No',                     0);
  PERFORM herbal.intake_add_option('med:pregnancy', 'pregnant',      'Pregnant',               1, 'caution', NULL);
  PERFORM herbal.intake_add_option('med:pregnancy', 'trying',        'Trying to conceive',     2, 'caution', NULL);
  PERFORM herbal.intake_add_option('med:pregnancy', 'breastfeeding', 'Breastfeeding',          3, 'caution', NULL);

  -- Herb flags (herbs named in the flowchart safety callouts)
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('med:anticoag',  'yes', 'Salvia miltiorrhiza',     NULL,           'avoid',   'Blood mover'),
      ('med:anticoag',  'yes', 'Ginkgo biloba',           NULL,           'avoid',   'Blood mover; increases bleeding risk'),
      ('med:anticoag',  'yes', 'Angelica sinensis',       NULL,           'avoid',   'Blood mover'),
      ('med:anticoag',  'yes', 'Allium sativum',          NULL,           'caution', 'Medicinal doses only; culinary garlic is fine. Space 3+ hours from medication'),
      ('med:anticoag',  'yes', 'Zingiber officinale',     NULL,           'caution', 'Increases bleeding risk; space 3+ hours from medication'),
      ('med:anticoag',  'yes', 'Rosmarinus officinalis',  NULL,           'caution', 'Anticoagulant properties'),
      ('med:anticoag',  'yes', 'Crocus sativus',          NULL,           'caution', 'Caution with anticoagulants'),
      ('med:anticoag',  'yes', 'Hypericum perforatum',    NULL,           'avoid',   'Interacts with anticoagulants'),
      ('med:bp_meds',   'yes', 'Tilia platyphyllos',      NULL,           'caution', 'May drop pressure too far with several BP drugs'),
      ('med:bp_meds',   'yes', 'Urtica dioica',           'leaf',         'caution', 'May drop pressure too far with several BP drugs'),
      ('med:bp_meds',   'yes', 'Hibiscus sabdariffa',     'calyx',        'caution', 'Not with hydrochlorothiazide'),
      ('med:bp_meds',   'yes', 'Hypericum perforatum',    NULL,           'avoid',   'Interacts with antihypertensives'),
      ('med:low_bp',    'yes', 'Hibiscus sabdariffa',     'calyx',        'avoid',   'Lowers blood pressure'),
      ('med:low_bp',    'yes', 'Rauvolfia serpentina',    'root',         'avoid',   'Lowers blood pressure'),
      ('med:high_bp',   'yes', 'Glycyrrhiza glabra',      NULL,           'avoid',   'Whole licorice: sodium and fluid retention. DGL is fine'),
      ('med:high_bp',   'yes', 'Panax ginseng',           NULL,           'avoid',   'Can raise blood pressure'),
      ('med:high_bp',   'yes', 'Rhodiola rosea',          NULL,           'avoid',   'Can raise blood pressure'),
      ('med:slow_hr',   'yes', 'Crataegus spp.',          'berry',        'caution', 'Not good for a low heart rate'),
      ('med:slow_hr',   'yes', 'Crataegus spp.',          'leaf & flower','caution', 'Not good for a low heart rate'),
      ('med:psych_meds','yes', 'Hypericum perforatum',    NULL,           'avoid',   'Serotonin syndrome risk with SSRIs'),
      ('med:psych_meds','yes', 'Crocus sativus',          NULL,           'avoid',   'Never with SSRIs'),
      ('med:psych_meds','yes', 'Mucuna pruriens',         NULL,           'caution', 'Caution with levodopa and MAO inhibitors'),
      ('med:sedatives', 'yes', 'Eschscholzia californica',NULL,           'avoid',   'Hypnotic; not with sedative medication'),
      ('med:sedatives', 'yes', 'Humulus lupulus',         NULL,           'avoid',   'Hypnotic; not with sedative medication'),
      ('med:thyroid',   'yes', 'Leonurus cardiaca',       NULL,           'caution', 'Go slow; can worsen hypothyroid issues'),
      ('med:thyroid',   'yes', 'Lycopus spp.',            NULL,           'caution', 'Go slow with thyroid medication'),
      ('med:thyroid',   'yes', 'Ocimum sanctum',          NULL,           'caution', 'Avoid in hypothyroidism: cools the thyroid'),
      ('med:diabetes',  't1',  'Gymnema sylvestre',       'leaf',         'avoid',   'Avoid or use cautiously in type 1; work with the prescriber'),
      ('med:diabetes',  't1',  'Hydrastis canadensis',    NULL,           'avoid',   'Avoid or use cautiously in type 1'),
      ('med:diabetes',  't2',  'Gymnema sylvestre',       'leaf',         'caution', 'Medication doses often need lowering'),
      ('med:diabetes',  't2',  'Momordica charantia',     NULL,           'caution', 'Can drop glucose quickly'),
      ('med:immuno',    'yes', 'Hypericum perforatum',    NULL,           'avoid',   'Interacts with immunosuppressives, antifungals and anticancer drugs'),
      ('med:immuno',    'yes', 'Echinacea spp.',          NULL,           'caution', 'Immune stimulant'),
      ('med:pregnancy', 'pregnant', 'Artemisia vulgaris',      NULL,          'avoid',   'Severely contraindicated in pregnancy'),
      ('med:pregnancy', 'pregnant', 'Gossypium herbaceum',     'root bark',   'avoid',   'Abortifacient'),
      ('med:pregnancy', 'pregnant', 'Angelica sinensis',       NULL,          'avoid',   'Not in pregnancy'),
      ('med:pregnancy', 'pregnant', 'Rubus idaeus',            'leaf',        'caution', 'Avoid in the first trimester and if miscarriage-prone'),
      ('med:pregnancy', 'pregnant', 'Andrographis paniculata', NULL,          'avoid',   'Not in pregnancy'),
      ('med:pregnancy', 'pregnant', 'Centella asiatica',       'aerial parts','avoid',   'Not in pregnancy'),
      ('med:pregnancy', 'pregnant', 'Eupatorium purpureum',    'Whole herb',  'avoid',   'Pyrrolizidine alkaloids'),
      ('med:pregnancy', 'pregnant', 'Eupatorium purpureum',    'Root',        'avoid',   'Pyrrolizidine alkaloids'),
      ('med:pregnancy', 'pregnant', 'Chimaphila umbellata',    'aerial parts','avoid',   'Not in pregnancy'),
      ('med:pregnancy', 'pregnant', 'Momordica charantia',     NULL,          'avoid',   'Abortifacient'),
      ('med:pregnancy', 'pregnant', 'Crocus sativus',          NULL,          'avoid',   'Not in pregnancy'),
      ('med:pregnancy', 'trying',   'Andrographis paniculata', NULL,          'avoid',   'Not when trying to conceive'),
      ('med:pregnancy', 'trying',   'Artemisia vulgaris',      NULL,          'avoid',   'Rule out pregnancy first'),
      ('med:pregnancy', 'trying',   'Gossypium herbaceum',     'root bark',   'avoid',   'Abortifacient'),
      ('med:pregnancy', 'breastfeeding', 'Andrographis paniculata', NULL,     'avoid',   'Not in lactation'),
      ('med:pregnancy', 'breastfeeding', 'Eupatorium purpureum', 'Whole herb','avoid',   'Not while breastfeeding'),
      ('med:pregnancy', 'breastfeeding', 'Eupatorium purpureum', 'Root',      'avoid',   'Not while breastfeeding'),
      ('med:autoimmune','yes', 'Echinacea spp.',          NULL,           'caution', 'Immune stimulant'),
      ('med:autoimmune','yes', 'Astragalus membranaceus', NULL,           'caution', 'Immune stimulant'),
      ('med:infection', 'yes', 'Astragalus membranaceus', NULL,           'avoid',   'Pushes the bug deeper during an active infection'),
      ('med:gallstones','yes', 'Berberis vulgaris',       NULL,           'avoid',   'Strong cholagogue: can trigger an attack'),
      ('med:liver',     'yes', 'Larrea tridentata',       NULL,           'avoid',   'Hard on the liver'),
      ('med:depression','yes', 'Humulus lupulus',         NULL,           'avoid',   'Avoid hops in depression'),
      ('med:depression','yes', 'Rauvolfia serpentina',    'root',         'avoid',   'Avoid with depression'),
      ('med:estrogen',  'yes', 'Humulus lupulus',         NULL,           'avoid',   'Estrogenic'),
      ('med:estrogen',  'yes', 'Trifolium pratense',      NULL,           'avoid',   'Estrogenic'),
      ('med:estrogen',  'yes', 'Angelica sinensis',       NULL,           'avoid',   'Tissue builder; avoid with fibroids and heavy bleeding'),
      ('med:oxalate',   'yes', 'Petroselinum crispum',    NULL,           'caution', 'High in oxalates: skip as a diuretic'),
      ('med:g6pd',      'yes', 'Momordica charantia',     NULL,           'avoid',   'Not in G6PD deficiency')
    ) AS v(qkey, okey, latin, part, severity, note)
  LOOP
    PERFORM herbal.intake_flag_herb(r.qkey, r.okey, r.latin, r.part, r.severity, r.note);
  END LOOP;

  -- -------------------------------------------------------------------------
  -- Part 3: Constitution (scales: a2 a1 mid b1 b2)
  -- -------------------------------------------------------------------------
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('hot_cold',    'Do you run warm or cold? Do you reach for cool drinks or warm ones?',
                      'Hot: red face, thirst, irritable, flushed, sweats easily, rapid pulse. Cold: cold hands and feet, pale, tired, low blood pressure, wants warmth.',
                      'Clearly hot', 'Leaning hot', 'Leaning cold', 'Clearly cold'),
      ('damp_dry',    'Do you tend toward heaviness and mucus, or toward dryness?',
                      'Damp: bloating, edema, foggy head, heavy limbs, loose stool, wet cough. Dry: dry skin, hair and mouth, hard stool, dry cough.',
                      'Clearly damp', 'Leaning damp', 'Leaning dry', 'Clearly dry'),
      ('tense_lax',   'Do you hold tension, or do your tissues feel loose and weak?',
                      'Tense: tight neck and jaw, spasm, cramping, wired, perfectionist, wiry pulse. Lax: weak bladder, loose stool, low tone, slow healing.',
                      'Clearly tense', 'Leaning tense', 'Leaning lax', 'Clearly lax'),
      ('full_depleted','Is your energy too much, or are you running on empty?',
                      'Full: strong, urgent, high blood pressure, loud, full pulse. Depleted: exhausted, worse on exertion, slow recovery, catches everything, weak pulse.',
                      'Clearly full', 'Leaning full', 'Leaning depleted', 'Clearly depleted'),
      ('stuck_flowing','Is any pain fixed and stabbing, or does it move around?',
                      'Stuck: fixed or stabbing pain, bruising, varicose veins, purple tongue, held emotion.',
                      'Clearly stuck', 'Somewhat stuck', 'Mostly flowing', 'Flowing')
    ) AS v(key, prompt, guidance, a2, a1, b1, b2)
  LOOP
    PERFORM herbal.intake_add_question('constitution', 'const:' || r.key, r.prompt, 'scale', r.guidance, r.n::INTEGER);
    PERFORM herbal.intake_add_option('const:' || r.key, 'a2',  r.a2,         0);
    PERFORM herbal.intake_add_option('const:' || r.key, 'a1',  r.a1,         1);
    PERFORM herbal.intake_add_option('const:' || r.key, 'mid', 'In between', 2);
    PERFORM herbal.intake_add_option('const:' || r.key, 'b1',  r.b1,         3);
    PERFORM herbal.intake_add_option('const:' || r.key, 'b2',  r.b2,         4);
  END LOOP;

  PERFORM herbal.intake_add_question('constitution', 'const:empty_heat',
    'Is the heat worse at night or in the afternoon, with dryness?', 'yes_no',
    'Empty heat: night sweats, flushes, dry mouth, a peeled or cracked tongue, a thin rapid pulse. Ask only when the person leans hot.', 6);

  PERFORM herbal.intake_add_question('constitution', 'const:stress_site',
    'Where do you feel stress first?', 'multi', NULL, 7);
  PERFORM herbal.intake_add_option('const:stress_site', 'chest',   'Chest and heart',      0);
  PERFORM herbal.intake_add_option('const:stress_site', 'gut',     'Gut',                  1);
  PERFORM herbal.intake_add_option('const:stress_site', 'muscles', 'Muscles and head',     2);
  PERFORM herbal.intake_add_option('const:stress_site', 'skin',    'Skin',                 3);
  PERFORM herbal.intake_add_option('const:stress_site', 'sleep',   'Sleep',                4);
  PERFORM herbal.intake_add_option('const:stress_site', 'mind',    'Racing mind or worry', 5);

  -- Scale links: the a-end or b-end of each spectrum supports these branches.
  -- Clear answers (a2/b2) weigh 2; leaning answers (a1/b1) weigh 1.
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      -- hot
      ('hot_cold', 'a', heart, 'quality',        'heat_type'),
      ('hot_cold', 'a', sleep, 'threshold_temp', 'threshold_warm'),
      ('hot_cold', 'a', dig,   'sluggish_temp',  'bitters_hot'),
      ('hot_cold', 'a', heart, 'mover_temp',     'mover_hot'),
      ('hot_cold', 'a', dig,   'constip_q',      'constip_hot'),
      ('hot_cold', 'a', resp,  'cough_q',        'cough_hot_dry'),
      ('hot_cold', 'a', resp,  'cough_q',        'cough_hot_damp'),
      ('hot_cold', 'a', skin,  'terrain_q',      'skin_excess'),
      ('hot_cold', 'a', uri,   'kidney_q',       'kidney_excess'),
      -- cold
      ('hot_cold', 'b', heart, 'quality',        'def_feature'),
      ('hot_cold', 'b', sleep, 'threshold_temp', 'threshold_cold'),
      ('hot_cold', 'b', dig,   'sluggish_temp',  'bitters_cold'),
      ('hot_cold', 'b', heart, 'mover_temp',     'mover_cold'),
      ('hot_cold', 'b', dig,   'constip_q',      'constip_cold'),
      ('hot_cold', 'b', resp,  'cough_q',        'cough_cold_dry'),
      ('hot_cold', 'b', resp,  'cough_q',        'cough_cold_damp'),
      ('hot_cold', 'b', dig,   'diarrhea_q',     'diar_cold'),
      ('hot_cold', 'b', mens,  'pain_q',         'pain_cold'),
      ('hot_cold', 'b', mens,  'absent_q',       'absent_cold'),
      ('hot_cold', 'b', cv,    'circ_q',         'cold_hands'),
      -- damp
      ('damp_dry', 'a', heart, 'quality',        'mind'),
      ('damp_dry', 'a', resp,  'cough_q',        'cough_cold_damp'),
      ('damp_dry', 'a', resp,  'cough_q',        'cough_hot_damp'),
      ('damp_dry', 'a', dig,   'diarrhea_q',     'diar_cold'),
      ('damp_dry', 'a', uri,   'edema_q',        'edema_damp'),
      ('damp_dry', 'a', imm,   'low_q',          'low_damp'),
      -- dry
      ('damp_dry', 'b', resp,  'cough_q',        'cough_hot_dry'),
      ('damp_dry', 'b', resp,  'cough_q',        'cough_cold_dry'),
      ('damp_dry', 'b', dig,   'constip_q',      'constip_hot'),
      ('damp_dry', 'b', dig,   'constip_q',      'constip_cold'),
      ('damp_dry', 'b', skin,  'terrain_q',      'skin_dry'),
      ('damp_dry', 'b', skin,  'eczema_q',       'dermatitis_dry'),
      ('damp_dry', 'b', imm,   'low_q',          'low_aging'),
      ('damp_dry', 'b', heart, 'mover_temp',     'mover_dry'),
      ('damp_dry', 'b', endo,  'hyper_q',        'hyper_dry'),
      -- tense
      ('tense_lax', 'a', msk,   'terrain_q',     'msk_excess'),
      ('tense_lax', 'a', msk,   'muscles_q',     'muscle_tension'),
      ('tense_lax', 'a', dig,   'constip_q',     'constip_spastic'),
      ('tense_lax', 'a', sleep, 'nervous',       'wound_tight'),
      ('tense_lax', 'a', sleep, 'threshold_temp','threshold_warm'),
      ('tense_lax', 'a', mens,  'pain_q',        'pain_spasm'),
      ('tense_lax', 'a', uri,   'control_q',     'irritable_bladder'),
      ('tense_lax', 'a', nerv,  'head_q',        'head_tension'),
      -- lax
      ('tense_lax', 'b', msk,   'terrain_q',     'msk_deficient'),
      ('tense_lax', 'b', uri,   'control_q',     'incontinence'),
      ('tense_lax', 'b', dig,   'diarrhea_q',    'diar_cold'),
      ('tense_lax', 'b', dig,   'constip_q',     'constip_dependent'),
      -- full
      ('full_depleted', 'a', heart, 'heat_type', 'full_where'),
      ('full_depleted', 'a', skin,  'terrain_q', 'skin_excess'),
      ('full_depleted', 'a', uri,   'kidney_q',  'kidney_excess'),
      ('full_depleted', 'a', msk,   'terrain_q', 'msk_excess'),
      ('full_depleted', 'a', endo,  'adrenal_q', 'adrenal_wired'),
      -- depleted
      ('full_depleted', 'b', heart, 'quality',   'def_feature'),
      ('full_depleted', 'b', sleep, 'nervous',   'depleted'),
      ('full_depleted', 'b', nerv,  'exhaust_q', 'exhaust_frayed'),
      ('full_depleted', 'b', imm,   'low_q',     'low_deep'),
      ('full_depleted', 'b', endo,  'adrenal_q', 'adrenal_depleted'),
      ('full_depleted', 'b', mens,  'cycle_q',   'repro_deficiency'),
      ('full_depleted', 'b', msk,   'terrain_q', 'msk_deficient'),
      ('full_depleted', 'b', uri,   'kidney_q',  'kidney_deficient'),
      ('full_depleted', 'b', skin,  'terrain_q', 'skin_deficient'),
      ('full_depleted', 'b', resp,  'coldflu_q', 'convalescence'),
      -- stuck
      ('stuck_flowing', 'a', heart, 'quality',   'anticoag'),
      ('stuck_flowing', 'a', mens,  'pain_q',    'pain_ache'),
      ('stuck_flowing', 'a', nerv,  'dep_q',     'dep_stagnant'),
      ('stuck_flowing', 'a', dig,   'constip_q', 'constip_sluggish'),
      ('stuck_flowing', 'a', dig,   'liver_q',   'liver_excess'),
      ('stuck_flowing', 'a', cv,    'circ_q',    'varicose')
    ) AS v(qkey, side, slug, from_key, to_key)
  LOOP
    PERFORM herbal.intake_link_edge('const:' || r.qkey, r.side || '2', r.slug, r.from_key, r.to_key, 2);
    PERFORM herbal.intake_link_edge('const:' || r.qkey, r.side || '1', r.slug, r.from_key, r.to_key, 1);
  END LOOP;

  -- Other constitution links
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('const:empty_heat',  'yes',     heart, 'heat_type', 'empty_feature', 2),
      ('const:empty_heat',  'yes',     endo,  'hyper_q',   'hyper_dry',     1),
      ('const:stress_site', 'chest',   nerv,  'anx_q',     'anx_heart',     1),
      ('const:stress_site', 'chest',   cv,    'bp_q',      'bp_stress',     1),
      ('const:stress_site', 'chest',   heart, 'fast_with', 'r_stress',      1),
      ('const:stress_site', 'gut',     dig,   'gas_q',     'gas_nervous',   1),
      ('const:stress_site', 'gut',     nerv,  'dep_q',     'dep_gut',       1),
      ('const:stress_site', 'muscles', msk,   'muscles_q', 'muscle_tension',1),
      ('const:stress_site', 'muscles', nerv,  'head_q',    'head_tension',  1),
      ('const:stress_site', 'skin',    skin,  'psoriasis_q','psoriasis_anxiety',1),
      ('const:stress_site', 'sleep',   sleep, 'nervous',   'racing_mind',   1),
      ('const:stress_site', 'sleep',   sleep, 'nervous',   'worry',         1),
      ('const:stress_site', 'mind',    nerv,  'anx_q',     'anx_mind',      1),
      ('const:stress_site', 'mind',    nerv,  'anx_q',     'anx_worry',     1),
      -- Part 2 answers that point straight at a branch
      ('med:anticoag',      'yes',     heart, 'anticoag',  'no_movers',     3),
      ('med:anticoag',      'yes',     cv,    'stroke_q',  'stroke_anticoag',2),
      ('med:bp_meds',       'yes',     cv,    'stroke_q',  'stroke_bp',     1),
      ('med:low_bp',        'yes',     heart, 'def_feature','hypotension',  1),
      ('med:low_bp',        'yes',     endo,  'adrenal_q', 'adrenal_lowbp', 1),
      ('med:slow_hr',       'yes',     heart, 'rhythm_type','brady',        2),
      ('med:diabetes',      'ir',      endo,  'sugar_q',   'sugar_ir',      2),
      ('med:diabetes',      't2',      endo,  'sugar_q',   'sugar_t2',      2),
      ('med:diabetes',      't1',      endo,  'sugar_q',   'sugar_t1',      3),
      ('med:pregnancy',     'pregnant',sleep, 'life_stage','pregnancy',     1),
      ('med:pregnancy',     'pregnant',dig,   'special_q', 'preg_digest',   1),
      ('med:pregnancy',     'pregnant',uri,   'uti_q',     'uti_special',   1),
      ('med:pregnancy',     'pregnant',cv,    'bp_q',      'bp_pregnancy',  1),
      ('med:autoimmune',    'yes',     imm,   'over_q',    'auto_general',  2),
      ('med:infection',     'yes',     imm,   'picture',   'acute_q',       2),
      ('med:gallstones',    'yes',     dig,   'liver_q',   'gallbladder',   2),
      ('med:liver',         'yes',     dig,   'liver_q',   'liver_disease', 2),
      ('med:estrogen',      'yes',     mens,  'condition_q','endometriosis',1),
      ('med:estrogen',      'yes',     mens,  'condition_q','fibroids',     1),
      ('med:oxalate',       'yes',     uri,   'stones_q',  'stones',        1),
      ('med:thyroid',       'yes',     endo,  'picture',   'hypo_q',        1),
      ('med:thyroid',       'yes',     endo,  'picture',   'hyper_q',       1)
    ) AS v(qkey, okey, slug, from_key, to_key, weight)
  LOOP
    PERFORM herbal.intake_link_edge(r.qkey, r.okey, r.slug, r.from_key, r.to_key, r.weight);
  END LOOP;

  -- -------------------------------------------------------------------------
  -- Part 4: Body systems review (one screen per flowchart)
  -- -------------------------------------------------------------------------
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('heart',      heart, 'Any palpitations, racing or irregular heartbeat, or chest tightness?', NULL),
      ('circulation',cv,    'Any trouble with blood pressure, cholesterol, cold hands and feet, varicose veins, or a past stroke?', NULL),
      ('sleep',      sleep, 'Any trouble falling asleep, staying asleep, waking unrefreshed, or nightmares?', NULL),
      ('nervous',    nerv,  'Any anxiety, low mood, burnout, headaches, nerve pain, tinnitus or vertigo?', NULL),
      ('digestive',  dig,   'Any heartburn, nausea, gas, bloating, constipation, diarrhea, or trouble with fatty food?', NULL),
      ('respiratory',resp,  'Any cough, colds and flu, asthma, sinus, throat or ear trouble, or hay fever?', NULL),
      ('immune',     imm,   'Do you catch everything or recover slowly? Any autoimmune condition, allergies, swollen glands or recurring infections?', NULL),
      ('skin',       skin,  'Any eczema, psoriasis, acne, fungal infection, slow healing, or very dry or oily skin?', NULL),
      ('urinary',    uri,   'Any burning, urgency, stones, water retention, leaking, or getting up at night to urinate?', NULL),
      ('msk',        msk,   'Any joint pain, muscle tension, cramps, injuries, sciatica, or bone density concerns?', NULL),
      ('endocrine',  endo,  'Any thyroid or blood sugar trouble, unexplained weight change, or feeling wired or burnt out?', NULL),
      ('menstrual',  mens,  'Any painful, heavy, missing or irregular periods, PMS, endometriosis, PCOS, or menopause symptoms?', 'Ask if relevant.'),
      ('mens',       men,   'Any prostate, erection, libido, testosterone or fertility concerns?', 'Ask if relevant.')
    ) AS v(key, slug, prompt, guidance)
  LOOP
    PERFORM herbal.intake_add_question('systems', 'sys:' || r.key, r.prompt, 'yes_no', r.guidance,
                                       r.n::INTEGER, r.slug, true);
  END LOOP;

  PERFORM herbal.intake_add_question('systems', 'sys:priority',
    'Of everything you said yes to, which bothers you most?', 'text',
    'Start Part 5 with this system.', 99);

  -- -------------------------------------------------------------------------
  -- Part 5: System follow-ups, generated from the flowcharts
  -- -------------------------------------------------------------------------
  PERFORM herbal.sync_intake_followups();

  -- -------------------------------------------------------------------------
  -- Part 6: Tongue and pulse
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:tongue_colour',  'Tongue body colour', 'multi', NULL, 1);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:tongue_shape',   'Tongue shape',       'multi', NULL, 2);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:tongue_surface', 'Tongue surface',     'multi', NULL, 3);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:tongue_coat',    'Tongue coat',        'single', NULL, 4);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:pulse_rate',     'Pulse rate',         'single', NULL, 5);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:pulse_quality',  'Pulse quality',      'multi', NULL, 6);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:pulse_rhythm',   'Pulse rhythm',       'single', NULL, 7);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:pulse_positions','Pulse position notes', 'text',
    'For example: empty in the Heart and Lung positions.', 8);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:bp',             'Blood pressure',     'text', 'For example 128/84.', 9);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:resting_hr',     'Resting heart rate (BPM)', 'number', NULL, 10);
  PERFORM herbal.intake_add_question('tongue_pulse', 'tp:standing_hr',    'Heart rate after 10 minutes standing (BPM)', 'number',
    'Only if POTS is suspected. A rise of 30+ BPM points to the POTS branch.', 11);

  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('tp:tongue_colour',  'pale',        'Pale',                 0),
      ('tp:tongue_colour',  'red',         'Red',                  1),
      ('tp:tongue_colour',  'red_tip',     'Red tip',              2),
      ('tp:tongue_colour',  'red_sides',   'Red sides',            3),
      ('tp:tongue_colour',  'purple',      'Purple or purplish',   4),
      ('tp:tongue_shape',   'normal',      'Normal',               0),
      ('tp:tongue_shape',   'swollen',     'Swollen',              1),
      ('tp:tongue_shape',   'toothmarked', 'Toothmarked',          2),
      ('tp:tongue_shape',   'thin',        'Thin',                 3),
      ('tp:tongue_shape',   'quivering',   'Quivering',            4),
      ('tp:tongue_surface', 'normal',      'Normal',               0),
      ('tp:tongue_surface', 'dry',         'Dry',                  1),
      ('tp:tongue_surface', 'wet',         'Wet',                  2),
      ('tp:tongue_surface', 'peeled',      'Peeled',               3),
      ('tp:tongue_surface', 'cracked',     'Cracked (midline, to tip, or deep central)', 4),
      ('tp:tongue_surface', 'red_spots',   'Red spots',            5),
      ('tp:tongue_coat',    'none',        'None',                 0),
      ('tp:tongue_coat',    'thin_white',  'Thin white',           1),
      ('tp:tongue_coat',    'yellow',      'Yellow',               2),
      ('tp:tongue_coat',    'sticky',      'Sticky',               3),
      ('tp:pulse_rate',     'rapid',       'Rapid',                0),
      ('tp:pulse_rate',     'normal',      'Normal',               1),
      ('tp:pulse_rate',     'slow',        'Slow',                 2),
      ('tp:pulse_quality',  'full',        'Full',                 0),
      ('tp:pulse_quality',  'wiry',        'Wiry',                 1),
      ('tp:pulse_quality',  'slippery',    'Slippery',             2),
      ('tp:pulse_quality',  'floating',    'Floating',             3),
      ('tp:pulse_quality',  'thin',        'Thin or fine',         4),
      ('tp:pulse_quality',  'weak',        'Weak or empty',        5),
      ('tp:pulse_quality',  'deep',        'Deep',                 6),
      ('tp:pulse_rhythm',   'regular',     'Regular',              0),
      ('tp:pulse_rhythm',   'knotted',     'Knotted or choppy',    1),
      ('tp:pulse_rhythm',   'irregular',   'Irregular',            2)
    ) AS v(qkey, okey, label, sort)
  LOOP
    PERFORM herbal.intake_add_option(r.qkey, r.okey, r.label, r.sort);
  END LOOP;

  -- Tongue and pulse links (only Heart Health names tongue and pulse signs so far)
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('tp:tongue_colour',  'pale',        heart, 'quality',      'def_feature',   1),
      ('tp:tongue_colour',  'red',         heart, 'quality',      'heat_type',     1),
      ('tp:tongue_colour',  'red_tip',     heart, 'full_where',   'heart_fire',    1),
      ('tp:tongue_colour',  'red_sides',   heart, 'full_where',   'liver_fire',    1),
      ('tp:tongue_colour',  'purple',      heart, 'quality',      'anticoag',      2),
      ('tp:tongue_colour',  'purple',      heart, 'stuck_look',   'congealed',     1),
      ('tp:tongue_shape',   'swollen',     heart, 'quality',      'mind',          1),
      ('tp:tongue_shape',   'toothmarked', heart, 'quality',      'mind',          1),
      ('tp:tongue_shape',   'thin',        heart, 'def_feature',  'blood_def',     1),
      ('tp:tongue_shape',   'quivering',   heart, 'empty_feature','liver_yang',    1),
      ('tp:tongue_surface', 'dry',         heart, 'heat_type',    'empty_feature', 1),
      ('tp:tongue_surface', 'wet',         heart, 'def_feature',  'yang_def',      1),
      ('tp:tongue_surface', 'peeled',      heart, 'heat_type',    'empty_feature', 1),
      ('tp:tongue_surface', 'peeled',      heart, 'empty_feature','heart_yin',     1),
      ('tp:tongue_surface', 'cracked',     heart, 'heat_type',    'empty_feature', 1),
      ('tp:tongue_surface', 'red_spots',   heart, 'mind',         'phlegm',        1),
      ('tp:tongue_coat',    'yellow',      heart, 'heat_type',    'full_where',    1),
      ('tp:tongue_coat',    'sticky',      heart, 'mind',         'phlegm',        1),
      ('tp:pulse_rate',     'rapid',       heart, 'quality',      'heat_type',     1),
      ('tp:pulse_rate',     'slow',        heart, 'rhythm_type',  'brady',         1),
      ('tp:pulse_rate',     'slow',        heart, 'quality',      'def_feature',   1),
      ('tp:pulse_quality',  'full',        heart, 'heat_type',    'full_where',    1),
      ('tp:pulse_quality',  'wiry',        heart, 'full_where',   'liver_fire',    1),
      ('tp:pulse_quality',  'slippery',    heart, 'quality',      'mind',          1),
      ('tp:pulse_quality',  'floating',    heart, 'heat_type',    'empty_feature', 1),
      ('tp:pulse_quality',  'thin',        heart, 'def_feature',  'blood_def',     1),
      ('tp:pulse_quality',  'weak',        heart, 'quality',      'def_feature',   1),
      ('tp:pulse_quality',  'deep',        heart, 'def_feature',  'yang_def',      1),
      ('tp:pulse_rhythm',   'knotted',     heart, 'quality',      'anticoag',      1),
      ('tp:pulse_rhythm',   'irregular',   heart, 'quality',      'rhythm_check',  1)
    ) AS v(qkey, okey, slug, from_key, to_key, weight)
  LOOP
    PERFORM herbal.intake_link_edge(r.qkey, r.okey, r.slug, r.from_key, r.to_key, r.weight);
  END LOOP;

  -- -------------------------------------------------------------------------
  -- Part 7: Lifestyle and history
  -- -------------------------------------------------------------------------
  FOR r IN
    SELECT v.*, row_number() OVER () AS n FROM (VALUES
      ('stress',       'What are your main stressors right now? Any recent shock, loss or trauma? Any long-held anger, grief or resentment?'),
      ('diet',         'Walk me through a typical day of eating. How much caffeine, alcohol, sugar and salt? Any food sensitivities?'),
      ('energy',       'When in the day is your energy worst? Do you feel tired but wired, or crash in the afternoon?'),
      ('movement',     'How active are you? Do you sit most of the day? How do you handle exertion?'),
      ('sleep',        'What time do you go to bed and get up? Screens before bed? Naps?'),
      ('environment',  'Any mold exposure, tick bites, or very little daylight in winter?'),
      ('medical',      'Any surgeries, hospital stays, recent antibiotics, past diagnoses, or an illness that never fully cleared?'),
      ('family',       'Any heart disease, stroke, diabetes, thyroid trouble or cancer in the family?'),
      ('reproductive', 'If relevant: age at first period, cycle length, pregnancies, menopause status?'),
      ('goals',        'What do you most want to change? What have you already tried?')
    ) AS v(key, prompt)
  LOOP
    PERFORM herbal.intake_add_question('lifestyle', 'life:' || r.key, r.prompt, 'text', NULL, r.n::INTEGER);
  END LOOP;

  PERFORM herbal.validate_intake();
END $$;

DO $$ BEGIN RAISE NOTICE '502: intake content loaded'; END $$;
