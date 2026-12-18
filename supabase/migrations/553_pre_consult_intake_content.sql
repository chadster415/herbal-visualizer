-- 553: Pre-consult intake form - content
--
-- A short client form (32 questions, about 10-15 minutes) in plain language.
-- Sent as a fillable PDF before the first visit; the practitioner enters or
-- imports the answers, then copies them to the full assessment.
--
--   pre_visit    - reason for the visit + the 13 body systems as one checklist (-> Part 4)
--   pre_urgent   - the 22 red flags as four short checklists, one per area (-> Part 1)
--   pre_health   - medications, conditions, pregnancy, supplements (-> Part 2)
--   pre_body     - three everyday constitution questions + stress site (-> Part 3)
--   pre_life     - quick picks on sleep, diet, movement, stress, history (-> Part 7 text)
--
-- Every checkbox maps one-to-one to a full-assessment answer so the copy is
-- exact. Unticked boxes copy nothing: the practitioner still confirms the
-- safety screen and medications in the visit.
--
-- Also adds two questions to Part 2 of the full assessment that it lacked:
-- med:med_list (medications with doses) and med:allergies.
--
-- Idempotent: every helper upserts.

SET search_path TO herbal, public;

DO $$
DECLARE
  r RECORD;
BEGIN

  -- -------------------------------------------------------------------------
  -- Full assessment: two new Part 2 questions
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('medications', 'med:med_list',
    'What medications do you take, with doses?', 'text',
    'Prescription and over-the-counter. Check each one against Stockley''s and the herb-drug interactions table.', 22);
  PERFORM herbal.intake_add_question('medications', 'med:allergies',
    'Any allergies to foods, plants or medications?', 'text',
    'A ragweed or daisy-family allergy is a caution for the Asteraceae (chamomile, calendula, echinacea, yarrow, arnica).', 23);

  -- -------------------------------------------------------------------------
  -- Sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.intake_sections (key, title, intro, always_asked, sort_order, form) VALUES
    ('pre_visit', 'Your visit',
     'Tell us what brings you in. Skip anything you are unsure of; we will go through it together.',
     true, 101, 'pre_consult'),
    ('pre_urgent', 'Anything urgent?',
     'If any of these are happening **right now**, please contact your doctor, urgent care or 911 instead of waiting for your appointment. Check anything that applies now or in the past month.',
     true, 102, 'pre_consult'),
    ('pre_health', 'Medications and health conditions',
     'Some herbs do not mix with certain medications or conditions, so this part matters most.',
     true, 103, 'pre_consult'),
    ('pre_body', 'How your body runs',
     'There are no right answers. Pick whatever fits you most of the time.',
     true, 104, 'pre_consult'),
    ('pre_life', 'Daily life and history',
     'Rough answers are fine.',
     true, 105, 'pre_consult')
  ON CONFLICT (key) DO UPDATE SET
    title = EXCLUDED.title, intro = EXCLUDED.intro, always_asked = EXCLUDED.always_asked,
    sort_order = EXCLUDED.sort_order, form = EXCLUDED.form;

  -- -------------------------------------------------------------------------
  -- Your visit
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('pre_visit', 'pre:reason', 'What is the main reason you are coming in?', 'text', NULL, 1);
  PERFORM herbal.intake_add_question('pre_visit', 'pre:how_long', 'How long has it been going on?', 'single', NULL, 2);
  PERFORM herbal.intake_add_option('pre:how_long', 'lt1m', 'Less than a month', 1);
  PERFORM herbal.intake_add_option('pre:how_long', '1_6m', '1 to 6 months', 2);
  PERFORM herbal.intake_add_option('pre:how_long', '6_12m', '6 to 12 months', 3);
  PERFORM herbal.intake_add_option('pre:how_long', 'gt1y', 'More than a year', 4);
  PERFORM herbal.intake_add_question('pre_visit', 'pre:tried', 'What have you already tried, and how did it go?', 'text', NULL, 3);
  PERFORM herbal.intake_add_question('pre_visit', 'pre:systems', 'Which of these areas would you like help with?', 'multi', NULL, 4);
  PERFORM herbal.intake_add_question('pre_visit', 'pre:priority', 'Of the areas you checked, which bother you most?', 'text', NULL, 5);
  PERFORM herbal.intake_add_question('pre_visit', 'pre:other', 'Anything else you would like us to know?', 'text', NULL, 6);

  FOR r IN SELECT * FROM (VALUES
    (1,  'heart',       'sys:heart',       'Heart: palpitations, a racing or irregular heartbeat, chest tightness'),
    (2,  'circulation', 'sys:circulation', 'Circulation: blood pressure, cholesterol, cold hands and feet, varicose veins'),
    (3,  'sleep',       'sys:sleep',       'Sleep: falling asleep, staying asleep, waking tired, nightmares'),
    (4,  'nervous',     'sys:nervous',     'Mood and nerves: anxiety, low mood, burnout, headaches, nerve pain, ringing ears, dizziness'),
    (5,  'digestive',   'sys:digestive',   'Digestion: heartburn, nausea, gas, bloating, constipation, diarrhea'),
    (6,  'respiratory', 'sys:respiratory', 'Breathing: cough, colds and flu, asthma, sinus, throat or ear trouble, hay fever'),
    (7,  'immune',      'sys:immune',      'Immunity: catching everything, slow recovery, allergies, autoimmune conditions, swollen glands'),
    (8,  'skin',        'sys:skin',        'Skin: eczema, psoriasis, acne, fungal infections, slow healing, very dry or oily skin'),
    (9,  'urinary',     'sys:urinary',     'Urinary: burning, urgency, stones, leaking, getting up at night to urinate'),
    (10, 'msk',         'sys:msk',         'Muscles and joints: joint pain, tension, cramps, injuries, sciatica, bone density'),
    (11, 'endocrine',   'sys:endocrine',   'Hormones and metabolism: thyroid, blood sugar, unexplained weight change, feeling wired or burnt out'),
    (12, 'menstrual',   'sys:menstrual',   'Periods and menopause: painful, heavy, missing or irregular periods, PMS, endometriosis, PCOS, hot flashes'),
    (13, 'mens',        'sys:mens',        'Men''s health: prostate, erections, libido, testosterone, fertility')
  ) AS t(n, key, full_q, label) LOOP
    PERFORM herbal.intake_add_option('pre:systems', r.key, r.label, r.n);
    PERFORM herbal.intake_prefill_option('pre:systems', r.key, r.full_q, 'yes');
  END LOOP;

  PERFORM herbal.intake_prefill_text('pre:priority', 'sys:priority', NULL, 1);
  PERFORM herbal.intake_prefill_text('pre:reason',   'life:goals', 'Main reason', 1);
  PERFORM herbal.intake_prefill_text('pre:how_long', 'life:goals', 'How long', 2);
  PERFORM herbal.intake_prefill_text('pre:tried',    'life:goals', 'Already tried', 3);
  PERFORM herbal.intake_prefill_text('pre:other',    'life:goals', 'Anything else', 4);

  -- -------------------------------------------------------------------------
  -- Anything urgent? Four checklists; each box -> that safety question's Yes.
  -- The refer note is copied from the full safety option so it shows here too.
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('pre_urgent', 'pre:urgent_heart', 'Heart, lungs and circulation', 'multi', NULL, 1);
  PERFORM herbal.intake_add_question('pre_urgent', 'pre:urgent_gut',   'Digestion and urination', 'multi', NULL, 2);
  PERFORM herbal.intake_add_question('pre_urgent', 'pre:urgent_repro', 'Periods and pregnancy', 'multi', NULL, 3);
  PERFORM herbal.intake_add_question('pre_urgent', 'pre:urgent_other', 'Anything else', 'multi', NULL, 4);

  FOR r IN SELECT * FROM (VALUES
    ('pre:urgent_heart', 1, 'chest_pain',      'Chest pain or pressure, especially with exertion'),
    ('pre:urgent_heart', 2, 'fast_heart',      'A racing heart with chest pain, fainting, breathlessness or weakness'),
    ('pre:urgent_heart', 3, 'heart_failure',   'Breathlessness with swollen ankles, or a cough that is worse lying down'),
    ('pre:urgent_heart', 4, 'bp_extreme',      'Blood pressure over 180/120, or a sudden severe drop'),
    ('pre:urgent_heart', 5, 'stroke',          'Face drooping, arm weakness or slurred speech'),
    ('pre:urgent_heart', 6, 'asthma_now',      'An asthma attack that will not settle'),
    ('pre:urgent_heart', 7, 'cough',           'A cough lasting more than a few weeks, or coughing up blood'),
    ('pre:urgent_heart', 8, 'fever',           'A fever that will not break, or feeling very unwell after a chest infection'),
    ('pre:urgent_gut',   1, 'gallbladder',     'Severe pain in the upper right belly that spreads to the shoulder blade'),
    ('pre:urgent_gut',   2, 'ulcer',           'Stomach pain that has not improved within a week'),
    ('pre:urgent_gut',   3, 'stool_blood',     'Blood in the stool, or black stool'),
    ('pre:urgent_gut',   4, 'jaundice',        'Yellowing of the skin or eyes'),
    ('pre:urgent_gut',   5, 'urine_blood',     'Blood in the urine (red or brown)'),
    ('pre:urgent_gut',   6, 'retention',       'Unable to pass urine, or a very weak stream with pain'),
    ('pre:urgent_gut',   7, 'edema',           'Swelling or water retention with no known cause'),
    ('pre:urgent_repro', 1, 'pregnancy_check', 'A missed period when you could be pregnant'),
    ('pre:urgent_repro', 2, 'bleeding',        'Very heavy bleeding right now, or signs of anemia (pale, exhausted, breathless)'),
    ('pre:urgent_repro', 3, 'pelvic_pain',     'Period pain on one side only, or period pain that started later in life'),
    ('pre:urgent_repro', 4, 'bp_pregnancy',    'High blood pressure during pregnancy'),
    ('pre:urgent_other', 1, 'crisis',          'Confusion, hallucinations, loss of speech, or thoughts of harming yourself or others'),
    ('pre:urgent_other', 2, 'weight_loss',     'Weight loss you cannot explain, drenching night sweats, or a hard lump that does not go away'),
    ('pre:urgent_other', 3, 'wound',           'A deep, puncture or bite wound, or a wound that is red, hot or oozing')
  ) AS t(pre_q, n, key, label) LOOP
    PERFORM herbal.intake_add_option(r.pre_q, r.key, r.label, r.n, 'refer',
      (SELECT o.flag_note FROM herbal.intake_options o
       WHERE o.id = herbal.intake_option_id('safety:' || r.key, 'yes')));
    PERFORM herbal.intake_prefill_option(r.pre_q, r.key, 'safety:' || r.key, 'yes');
  END LOOP;

  -- -------------------------------------------------------------------------
  -- Medications and health conditions
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('pre_health', 'pre:med_list',
    'Please list every medication you take, with the dose.', 'text',
    'Include prescription and over-the-counter medications, and birth control or hormone therapy.', 1);
  PERFORM herbal.intake_add_question('pre_health', 'pre:med_types',
    'Do you take any of these?', 'multi', NULL, 2);
  PERFORM herbal.intake_add_question('pre_health', 'pre:conditions',
    'Have you been told you have any of these?', 'multi', NULL, 3);
  PERFORM herbal.intake_add_question('pre_health', 'pre:pregnancy',
    'Are you pregnant, trying to conceive, or breastfeeding?', 'single', NULL, 4);
  PERFORM herbal.intake_add_question('pre_health', 'pre:supplements',
    'What supplements, vitamins and herbs do you take now?', 'text', NULL, 5);
  PERFORM herbal.intake_add_question('pre_health', 'pre:allergies',
    'Any allergies to foods, plants or medications?', 'text', NULL, 6);

  PERFORM herbal.intake_prefill_text('pre:med_list',    'med:med_list',    NULL, 1);
  PERFORM herbal.intake_prefill_text('pre:supplements', 'med:supplements', NULL, 1);
  PERFORM herbal.intake_prefill_text('pre:allergies',   'med:allergies',   NULL, 1);

  FOR r IN SELECT * FROM (VALUES
    ('pre:med_types',  1, 'anticoag',    'A blood thinner (warfarin, Eliquis, Xarelto, Plavix, daily aspirin)', 'med:anticoag',    'yes'),
    ('pre:med_types',  2, 'bp_meds',     'Blood pressure medication',                                          'med:bp_meds',     'yes'),
    ('pre:med_types',  3, 'rhythm',      'Heart rhythm medication, or a pacemaker',                            'med:rhythm_meds', 'yes'),
    ('pre:med_types',  4, 'psych',       'An antidepressant or other psychiatric medication (SSRI, MAOI, lithium)', 'med:psych_meds', 'yes'),
    ('pre:med_types',  5, 'levodopa',    'Parkinson''s medication (levodopa)',                                 'med:psych_meds',  'yes'),
    ('pre:med_types',  6, 'sedatives',   'Sleeping pills, sedatives or anti-anxiety medication (benzodiazepines)', 'med:sedatives', 'yes'),
    ('pre:med_types',  7, 'thyroid',     'Thyroid medication',                                                 'med:thyroid',     'yes'),
    ('pre:med_types',  8, 'insulin',     'Insulin',                                                            'med:diabetes',    't1'),
    ('pre:med_types',  9, 'immuno',      'Immunosuppressants, chemotherapy, or antifungal medication',         'med:immuno',      'yes'),
    ('pre:conditions', 1, 'high_bp',     'High blood pressure',                                                'med:high_bp',     'yes'),
    ('pre:conditions', 2, 'low_bp',      'Low blood pressure',                                                 'med:low_bp',      'yes'),
    ('pre:conditions', 3, 'slow_hr',     'A slow resting heart rate',                                          'med:slow_hr',     'yes'),
    ('pre:conditions', 4, 'stroke',      'A past stroke or mini-stroke (TIA)',                                 'med:anticoag',    'yes'),
    ('pre:conditions', 5, 'prediabetes', 'Prediabetes or insulin resistance',                                  'med:diabetes',    'ir'),
    ('pre:conditions', 6, 't2',          'Type 2 diabetes',                                                    'med:diabetes',    't2'),
    ('pre:conditions', 7, 't1',          'Type 1 diabetes',                                                    'med:diabetes',    't1'),
    ('pre:conditions', 8, 'thyroid',     'A thyroid condition',                                                'med:thyroid',     'yes'),
    ('pre:conditions', 9, 'autoimmune',  'An autoimmune condition',                                            'med:autoimmune',  'yes'),
    ('pre:conditions', 10, 'depression', 'Depression',                                                         'med:depression',  'yes'),
    ('pre:conditions', 11, 'liver',      'Liver disease',                                                      'med:liver',       'yes'),
    ('pre:conditions', 12, 'gallstones', 'Gallstones',                                                         'med:gallstones',  'yes'),
    ('pre:conditions', 13, 'oxalate',    'Kidney stones (oxalate type, if you know)',                          'med:oxalate',     'yes'),
    ('pre:conditions', 14, 'estrogen',   'Fibroids, endometriosis, or an estrogen-sensitive cancer',           'med:estrogen',    'yes'),
    ('pre:conditions', 15, 'g6pd',       'G6PD deficiency',                                                    'med:g6pd',        'yes'),
    ('pre:conditions', 16, 'infection',  'An infection right now',                                             'med:infection',   'yes')
  ) AS t(pre_q, n, key, label, full_q, full_o) LOOP
    PERFORM herbal.intake_add_option(r.pre_q, r.key, r.label, r.n);
    PERFORM herbal.intake_prefill_option(r.pre_q, r.key, r.full_q, r.full_o);
  END LOOP;

  FOR r IN SELECT * FROM (VALUES
    (1, 'no',            'No'),
    (2, 'pregnant',      'Pregnant'),
    (3, 'trying',        'Trying to conceive'),
    (4, 'breastfeeding', 'Breastfeeding')
  ) AS t(n, key, label) LOOP
    PERFORM herbal.intake_add_option('pre:pregnancy', r.key, r.label, r.n);
    PERFORM herbal.intake_prefill_option('pre:pregnancy', r.key, 'med:pregnancy', r.key);
  END LOOP;

  -- -------------------------------------------------------------------------
  -- How your body runs: a first guess at the constitution scales, mapped to
  -- the "leaning" options only. The practitioner firms them up in the visit.
  -- Tense/lax and stuck/flowing are left to the visit (hard to self-report).
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('pre_body', 'pre:temp',
    'Do you usually run warm or cold?', 'single', NULL, 1);
  PERFORM herbal.intake_add_question('pre_body', 'pre:moisture',
    'Do you tend to be dry or damp?', 'single', NULL, 2);
  PERFORM herbal.intake_add_question('pre_body', 'pre:energy',
    'How is your energy most days?', 'single', NULL, 3);
  PERFORM herbal.intake_add_question('pre_body', 'pre:night_heat',
    'Do you feel hot in the afternoon or at night, with a dry mouth or dry skin?', 'yes_no', NULL, 4);
  PERFORM herbal.intake_add_question('pre_body', 'pre:stress_site',
    'Where do you feel stress first?', 'multi', NULL, 5);

  FOR r IN SELECT * FROM (VALUES
    ('pre:temp',     1, 'warm',   'Warm: I often feel too hot and like cold drinks',                       'const:hot_cold',      'a1'),
    ('pre:temp',     2, 'mid',    'In between',                                                            'const:hot_cold',      'mid'),
    ('pre:temp',     3, 'cold',   'Cold: I often feel chilly and like hot drinks',                         'const:hot_cold',      'b1'),
    ('pre:moisture', 1, 'damp',   'Damp: mucus, congestion, puffiness, or a heavy feeling',                'const:damp_dry',      'a1'),
    ('pre:moisture', 2, 'mid',    'In between',                                                            'const:damp_dry',      'mid'),
    ('pre:moisture', 3, 'dry',    'Dry: dry skin, eyes or mouth, or constipation',                         'const:damp_dry',      'b1'),
    ('pre:energy',   1, 'full',   'Driven or wired: I find it hard to slow down',                          'const:full_depleted', 'a1'),
    ('pre:energy',   2, 'mid',    'Steady',                                                                'const:full_depleted', 'mid'),
    ('pre:energy',   3, 'low',    'Tired: I feel like I am running on empty',                              'const:full_depleted', 'b1')
  ) AS t(pre_q, n, key, label, full_q, full_o) LOOP
    PERFORM herbal.intake_add_option(r.pre_q, r.key, r.label, r.n);
    PERFORM herbal.intake_prefill_option(r.pre_q, r.key, r.full_q, r.full_o);
  END LOOP;

  PERFORM herbal.intake_prefill_option('pre:night_heat', 'yes', 'const:empty_heat', 'yes');
  PERFORM herbal.intake_prefill_option('pre:night_heat', 'no',  'const:empty_heat', 'no');

  FOR r IN SELECT * FROM (VALUES
    (1, 'chest',   'Chest and heart'),
    (2, 'gut',     'Stomach and gut'),
    (3, 'muscles', 'Muscles and head (tension, headaches)'),
    (4, 'skin',    'Skin'),
    (5, 'sleep',   'Sleep'),
    (6, 'mind',    'A racing mind or worry')
  ) AS t(n, key, label) LOOP
    PERFORM herbal.intake_add_option('pre:stress_site', r.key, r.label, r.n);
    PERFORM herbal.intake_prefill_option('pre:stress_site', r.key, 'const:stress_site', r.key);
  END LOOP;

  -- -------------------------------------------------------------------------
  -- Daily life and history: quick picks, copied as lines in Part 7 text
  -- -------------------------------------------------------------------------
  PERFORM herbal.intake_add_question('pre_life', 'pre:sleep_hours', 'How many hours do you usually sleep?', 'single', NULL, 1);
  PERFORM herbal.intake_add_question('pre_life', 'pre:bedtime', 'What time do you usually go to bed and get up?', 'text', NULL, 2);
  PERFORM herbal.intake_add_question('pre_life', 'pre:caffeine', 'Coffee, black tea or energy drinks per day', 'single', NULL, 3);
  PERFORM herbal.intake_add_question('pre_life', 'pre:alcohol', 'Alcoholic drinks per week', 'single', NULL, 4);
  PERFORM herbal.intake_add_question('pre_life', 'pre:diet', 'Any special diet or food sensitivities?', 'text', NULL, 5);
  PERFORM herbal.intake_add_question('pre_life', 'pre:exercise', 'Days a week you exercise or move enough to breathe harder', 'single', NULL, 6);
  PERFORM herbal.intake_add_question('pre_life', 'pre:stress_level', 'Your stress level lately', 'scale', NULL, 7);
  PERFORM herbal.intake_add_question('pre_life', 'pre:stressors', 'Anything big going on: work, family, a loss or a major change?', 'text', NULL, 8);
  PERFORM herbal.intake_add_question('pre_life', 'pre:medical', 'Past surgeries, hospital stays, recent antibiotics, or other diagnoses', 'text', NULL, 9);
  PERFORM herbal.intake_add_question('pre_life', 'pre:family', 'Does any of these run in your family?', 'multi', NULL, 10);
  PERFORM herbal.intake_add_question('pre_life', 'pre:reproductive', 'If relevant: cycle length, pregnancies, menopause', 'text', NULL, 11);

  FOR r IN SELECT * FROM (VALUES
    ('pre:sleep_hours',  1, 'lt5',  'Under 5'),
    ('pre:sleep_hours',  2, '5_6',  '5 to 6'),
    ('pre:sleep_hours',  3, '7_8',  '7 to 8'),
    ('pre:sleep_hours',  4, 'gt8',  'More than 8'),
    ('pre:caffeine',     1, '0',    'None'),
    ('pre:caffeine',     2, '1',    '1'),
    ('pre:caffeine',     3, '2_3',  '2 to 3'),
    ('pre:caffeine',     4, '4',    '4 or more'),
    ('pre:alcohol',      1, '0',    'None'),
    ('pre:alcohol',      2, '1_3',  '1 to 3'),
    ('pre:alcohol',      3, '4_7',  '4 to 7'),
    ('pre:alcohol',      4, '8',    '8 or more'),
    ('pre:exercise',     1, '0',    'Rarely'),
    ('pre:exercise',     2, '1_2',  '1 to 2'),
    ('pre:exercise',     3, '3_4',  '3 to 4'),
    ('pre:exercise',     4, '5',    '5 or more'),
    ('pre:stress_level', 1, '1',    'Low'),
    ('pre:stress_level', 2, '2',    'Mild'),
    ('pre:stress_level', 3, '3',    'Moderate'),
    ('pre:stress_level', 4, '4',    'High'),
    ('pre:stress_level', 5, '5',    'Very high'),
    ('pre:family',       1, 'heart',    'Heart disease'),
    ('pre:family',       2, 'stroke',   'Stroke'),
    ('pre:family',       3, 'diabetes', 'Diabetes'),
    ('pre:family',       4, 'thyroid',  'Thyroid trouble'),
    ('pre:family',       5, 'cancer',   'Cancer'),
    ('pre:family',       6, 'mental',   'Depression or other mental health conditions')
  ) AS t(q, n, key, label) LOOP
    PERFORM herbal.intake_add_option(r.q, r.key, r.label, r.n);
  END LOOP;

  PERFORM herbal.intake_prefill_text('pre:sleep_hours',  'life:sleep',        'Hours of sleep', 1);
  PERFORM herbal.intake_prefill_text('pre:bedtime',      'life:sleep',        'Bed and wake', 2);
  PERFORM herbal.intake_prefill_text('pre:caffeine',     'life:diet',         'Caffeine per day', 1);
  PERFORM herbal.intake_prefill_text('pre:alcohol',      'life:diet',         'Alcohol per week', 2);
  PERFORM herbal.intake_prefill_text('pre:diet',         'life:diet',         'Diet and sensitivities', 3);
  PERFORM herbal.intake_prefill_text('pre:exercise',     'life:movement',     'Exercise days per week', 1);
  PERFORM herbal.intake_prefill_text('pre:stress_level', 'life:stress',       'Stress level', 1);
  PERFORM herbal.intake_prefill_text('pre:stressors',    'life:stress',       'Going on', 2);
  PERFORM herbal.intake_prefill_text('pre:medical',      'life:medical',      NULL, 1);
  PERFORM herbal.intake_prefill_text('pre:family',       'life:family',       'Family history', 1);
  PERFORM herbal.intake_prefill_text('pre:reproductive', 'life:reproductive', NULL, 1);

  PERFORM herbal.validate_intake();
END $$;
