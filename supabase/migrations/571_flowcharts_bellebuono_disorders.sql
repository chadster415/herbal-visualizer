-- Migration 571: Sync the herb selection flowcharts with the Bellebuono disorders (migration 563)
--
-- Source tag in all new text: (Bell) = Holly Bellebuono, An Herbalist's Guide to Formulary, as loaded on the
-- disorder pages (migrations 564-568). (herb profile) = the herb's contraindications in the app.
--
-- New disorders already covered by a pattern get (Bell) bullets, herbs, and formulas appended:
--   Gas and Bloating -> digestive gas_meals / gas_nervous, menstrual pms_fluid
--   Crohn's and IBD -> digestive ibd          Parasites -> digestive dysbiosis (+ new skin lice)
--   Viral Infections -> immune acute_viral    Grief and Heartache -> nervous dep_stagnant
--   Burns -> skin burns    Wounds -> skin cuts / deep_wound / bruises_scars    Dry Skin -> skin skin_dry / itchy_rash
--   Stroke and Heart Attack -> cardiovascular athero / angina (+ new post_mi)
--   Hypotension and Poor Circulation -> cardiovascular cold_hands (+ new low_bp)
--   Erectile Dysfunction -> mens-health ed_circ / ed_desire / ed_anxiety
--   Inflammation and Pain -> musculoskeletal osteoarthritis (+ new arthritis_insomnia)
--   Urinary Muscle Debility -> urinary incontinence
-- New disorders with no pattern get new nodes:
--   nervous section F (brain_q: memory, adhd, dementia, parkinsons)
--   menstrual section G (birth_q: birth_contractions, birth_labia, birth_transition, drying_milk),
--     menstrual pelvic_pain (A) and fertility (F, Anovulation + Infertility)
--   cardiovascular low_bp, post_mi; immune lyme; skin lice; musculoskeletal arthritis_insomnia, growing_bones;
--   mens-health vitality, hair_loss; urinary proteinuria
--
-- Text only (no herb chip; the app has no safety notes or the book itself warns): Scotch broom, khella,
-- night-blooming cereus, periwinkle, stephania, lobelia, rue, wormwood, pennyroyal, poke, juniper, blue cohosh,
-- false unicorn, goldenseal (UpS at-risk), wintergreen.
--
-- Re-runnable: nodes upsert on (flowchart, node_key); edges, node herbs, and terms skip conflicts; appended
-- text is guarded by a (Bell) check; sources rows and section/family labels are added once.
-- Flowcharts are matched by slug and nodes by key (ids differ between local and prod).

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug text;
BEGIN
  -- ===================================================================
  -- 1. Section and family labels for the two new sections
  -- ===================================================================
  UPDATE herbal.flowcharts
  SET section_labels = section_labels || '[{"key": "F", "label": "F. Memory, Focus, and the Aging Brain"}]'::jsonb,
      family_labels  = family_labels || '{"damp": "Memory and the aging brain"}'::jsonb
  WHERE slug = 'nervous-herb-selection' AND NOT section_labels @> '[{"key": "F"}]'::jsonb;

  UPDATE herbal.flowcharts
  SET section_labels = section_labels || '[{"key": "G", "label": "G. Birth and Postpartum"}]'::jsonb,
      family_labels  = family_labels || '{"neutral": "General, birth and postpartum"}'::jsonb
  WHERE slug = 'menstrual-herb-selection' AND NOT section_labels @> '[{"key": "G"}]'::jsonb;

  -- ===================================================================
  -- 2. New nodes
  -- ===================================================================
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT fc.id, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    -- Cardiovascular ---------------------------------------------------
    ('cardiovascular-herb-selection', 'low_bp', 'pattern', 'A', 'heat', 'Low Blood Pressure (Hypotension)', 'Bell',
$b$- There are few herbal vasoconstrictors, though astringents often help (Bell)
- Butcher's broom and Scotch broom are vasoconstrictors (Hoffmann via Bell). Butcher's broom may contain heart-affecting glycosides; Scotch broom has no safety notes in the app, so it stays in text only
- Horse chestnut and butcher's broom tone the vessel walls; best when congestion in the vessels is behind the low pressure (Bell)
- Cranesbill: a gentle astringent, taken as a tea for chronic hypotension (Bell)
- Yarrow: an occasional tier 3 herb for low pressure and vessel tone (Bell)
- Warming spices (cayenne, ginger, cinnamon, cardamom) give an energizing lift when low pressure comes with depleted energy, nausea, or light-headedness (Bell)
- Formula for low blood pressure: oatstraw 2, milky oats 2, cranesbill 1, motherwort 1, peppermint ½ (Bell)
- Exhausted with low blood pressure: see [[endocrine-herb-selection#adrenal_lowbp|the adrenal picture]]$b$, 170),
    ('cardiovascular-herb-selection', 'post_mi', 'pattern', 'C', 'rhythm', 'After a Heart Attack', 'Bell',
$b$- Recovery happens under a cardiologist's care: herbs support it and don't replace medication (Bell)
- Formula for post-heart attack care: hawthorn 2, oatstraw 2, milky oats 2, khella 1, night-blooming cereus 1, garlic 1, ginger 1 (Bell)
- Khella and night-blooming cereus are strong cardioactive herbs with no safety notes in the app: they appear here in the book's formula only, for use under qualified supervision
- See also [[cardiovascular-herb-selection#angina|Angina]] and [[cardiovascular-herb-selection#stroke_q|stroke recovery]]$b$, 350),

    -- Nervous: section F -------------------------------------------------
    ('nervous-herb-selection', 'brain_q', 'question', 'F', 'damp', 'What is the main brain concern?', 'Bell',
$b$- Mental fog and memory loss can come from menopause and other hormone changes, head injury, stroke, restricted blood supply, drug overdose, or infection: look for the cause (Bell)$b$, 600),
    ('nervous-herb-selection', 'memory', 'pattern', 'F', 'damp', 'Brain Fog and Memory', 'Bell',
$b$- Tier 1 tonics: lemon balm (calms and tones the nervous system; a favorite of test-takers), gotu kola (cerebral tonic that directs blood flow to the brain), schisandra, milky oats, linden, hawthorn (Bell)
- Tier 2 specifics: ginkgo (usable at any tier; a vasodilator), rosemary (a strong circulatory stimulant, much stronger than gotu kola: short term only internally), ginger, peppermint (Bell)
- Tier 3 or 4: wild sarsaparilla (energy without caffeine), cacao (sparingly; lifts mood and clarity) (Bell)
- Hawthorn matters here: the risk factors for dementia are nearly the same as for heart disease (Bell)
- Low motivation with the fog: see [[nervous-herb-selection#dep_motivation|Low Motivation, Brain Fog]]. After a stroke: [[cardiovascular-herb-selection#stroke_mind|Memory, Mood, and Sleep]]$b$, 610),
    ('nervous-herb-selection', 'adhd', 'pattern', 'F', 'damp', 'Focus, ADD, and ADHD', 'Bell',
$b$- Lemon balm acts on the limbic-hippocampal area: it helps sift which memories need "glue" and lets a child let go of excessive, irrelevant, or confusing stimuli. A tier 1 tonic for stress and a tier 2 specific for focus (Bell)
- Formula for focus: lemon balm 2, eleuthero 1, ginkgo 1, peppermint 1 (Bell)
- Formula for ADD/ADHD: lemon balm 2, ashwagandha 1, oat 1, vervain 1 (Bell)$b$, 620),
    ('nervous-herb-selection', 'dementia', 'pattern', 'F', 'damp', 'Dementia and Alzheimer''s', 'Bell',
$b$- Work alongside the diagnosis and the client's doctor (Bell)
- Beyond gotu kola and hawthorn: ginkgo (a vasodilator that may slow the deterioration of neural cells), turmeric (curcumin helps clear beta-amyloid and supports the myelin sheath), cinnamon (beta-amyloid and insulin), bacopa (reduced beta-amyloid plaques in animal studies), rhodiola (MAO-B inhibition in research), rosemary (the herb for memory; not in pregnancy), cubeb (an aromatic for poor memory) (Bell)
- The blood sugar link: Alzheimer's is being called type 3 diabetes, so hypoglycemic herbs are being studied: bitter melon, ginseng, coptis and the other berberine herbs, Oregon grape and goldenseal (Bell)
- Periwinkle (Vinca minor) is the source of vinpocetine, but its alkaloids are potentially toxic: text only (Bell)
- Formula for early-onset Alzheimer's: hawthorn 2, turmeric 2, cinnamon 1, ginkgo 1 (Bell)
- Formula for dementia with irritability: lemon balm 2, rhodiola 1, rosemary 1, rose 1 (Bell)
- Formula for possible dementia prevention: turmeric 2, cinnamon 1, bacopa 1, peppermint 1, black pepper ½ (Bell)$b$, 630),
    ('nervous-herb-selection', 'parkinsons', 'pattern', 'F', 'stop', 'Parkinson''s Disease', 'Bell, herb profile',
$b$- Dopamine-producing neurons die off or stop using dopamine, affecting the hands and legs, speech, and swallowing (Bell)
- Work alongside the neurologist: velvet bean is a natural source of L-dopa and adds to levodopa drugs and MAO inhibitors (herb profile)
- Ashwagandha, turmeric, astragalus, and codonopsis warrant more study (Bell)
- Velvet bean: rapid antispasmodic onset and longer intervals between doses in one trial (Bell)
- Griffonia: the seeds yield 5-HTP, studied for Parkinson's and depression; not with serotonergic drugs (Bell, herb profile)
- Corydalis: complex alkaloids with antispasmodic activity (Bell)
- Formula for muscle spasms in Parkinson's: turmeric 2, astragalus 1, velvet bean 1, St. John's wort 1 (Bell)$b$, 640),

    -- Digestive: nothing new (appends only) -------------------------------

    -- Immune ---------------------------------------------------------------
    ('immune-herb-selection', 'lyme', 'pattern', 'E', 'stop', 'Lyme Disease', 'Bell, herb profile',
$b$- Get tested and work alongside the doctor (Bell)
- Take these formulas as capsules or powders, not teas or tinctures, made from freshly dried, potent, organic herbs (Bell)
- Tier 2 specifics: andrographis (antispirochete that crosses the blood-brain barrier; can cause skin rashes; not in pregnancy), Japanese knotweed (resveratrol; key against Lyme and its coinfections, especially brain and nerve inflammation), cat's claw (the arthritic pain), astragalus, spilanthes (possibly antispirochetal) (Bell, herb profile)
- Stephania is used for nerve inflammation and ocular Lyme, but the app has no safety notes for it: text only (Bell)
- Tier 3: eleuthero (energy and nerve function; also a tier 1 tonic), boneset (deep, chronic muscle aches), wild sarsaparilla (fatigue) (Bell)
- With muscle or bone pain: Japanese knotweed 2, pau d'arco 1, cat's claw 1, teasel root 1, boneset 1 (Bell)
- For immune support: astragalus 2, andrographis 1, elder 1, eleuthero 1 (Bell)
- With fatigue and mental fog: lemon balm 2, ginkgo 2, cat's claw 1, eleuthero 1, wild sarsaparilla 1 (for men); lemon balm 2, ginkgo 2, eleuthero 2, cat's claw 1, motherwort 1, ginger 1 (for women) (Bell)$b$, 570),

    -- Skin ---------------------------------------------------------------
    ('skin-herb-selection', 'lice', 'pattern', 'C', 'heat', 'Head Lice and External Parasites', 'Bell',
$b$- Head lice: calendula 2, tea tree 1, rosemary 1, sage 1, as a topical wash or a wrap covered with cellophane (Bell)
- External parasites: tea tree 2, peppermint 1, eucalyptus 1, oregano 1 essential oils, 10-20 drops in ½ cup witch hazel extract. Cover the hair, avoid the eyes, cover with a cap or towel for several hours, then rinse well (Bell)
- Internal parasites: see [[digestive-herb-selection#dysbiosis|Dysbiosis, SIBO, Parasites]]$b$, 350),

    -- Menstrual ------------------------------------------------------------
    ('menstrual-herb-selection', 'pelvic_pain', 'pattern', 'A', 'stuck', 'Chronic Pelvic Pain and Pelvic Congestion', 'Bell',
$b$- Tier 2 specifics beyond cramp bark: dong quai (pelvic congestion and uterine cramps), corydalis (spasms and pelvic pain that prevent sleep), black cohosh, wild yam (pelvic congestion), ginger (internally or topically), raspberry leaf (pelvic congestion, postpartum pain, fibroids), turmeric (Bell)
- Tonics: chamomile (tier 1), motherwort (tier 1 or tier 3) (Bell)
- Formula: motherwort 2, wild yam 1, ginger 1, raspberry 1 (Bell)
- Another: chamomile 2, dong quai 1, licorice 1, valerian 1 (Bell)$b$, 160),
    ('menstrual-herb-selection', 'fertility', 'pattern', 'F', 'damp', 'Anovulation and Infertility', 'Bell',
$b$- Infertility is diagnosed after twelve months of trying. Rule out physical illness with a health care practitioner: ovulatory, thyroid, or adrenal problems, pelvic infection or inflammation (Bell)
- Stress is a large contributor, and it feeds on itself (Bell)
- Tier 2 specifics: black cohosh (modulates estrogen and lowers elevated LH; for anovulation and amenorrhea; UpS at-risk) and chaste tree (balances the pituitary; bleeding between cycles, too frequent or too few cycles) (Bell)
- To encourage ovulation: hormone modulators (black cohosh, chaste tree, wild yam), red clover, pituitary tonics (ashwagandha, chaste tree), thyroid tonics (bladderwrack, bugleweed, licorice), adaptogens (eleuthero, ginseng, schisandra, ashwagandha), mineral-rich nettle and alfalfa, bitters (yarrow, chamomile, motherwort) (Bell)
- Nervine tonics and anxiolytics are key: oats, lemon balm, motherwort (stop as soon as pregnancy begins), passionflower, skullcap, vervain, St. John's wort, tulsi (Bell)
- Ashwagandha gives a strong base for conception. Aphrodisiacs such as damiana only for energy and arousal, never as the foundation (Bell)
- Formula for anovulation: motherwort 2, red clover 1, nettle 1, chasteberry 1 (Bell)
- Formula for infertility: chasteberry 2, passionflower 1, black cohosh 1, ashwagandha 1 (Bell)
- The partner's side: see [[mens-health-herb-selection#fert_q|Men's fertility]]$b$, 680),
    ('menstrual-herb-selection', 'birth_q', 'question', 'G', 'neutral', 'Which stage of birth or postpartum?', 'Bell',
$b$- Birth herbs are given with a midwife or another qualified attendant. Stimulating herbs avoided all through pregnancy are used only now, at the onset of labor (Bell)
- Digestion during pregnancy: see [[digestive-herb-selection#preg_digest|Digestion in Pregnancy]]$b$, 700),
    ('menstrual-herb-selection', 'birth_contractions', 'pattern', 'G', 'neutral', 'Supporting Contractions at the Onset of Labor', 'Bell',
$b$- These herbs help activate uterine contraction and open the cervix (Bell)
- Traditional: false unicorn root, blue cohosh, and black cohosh, all on the UpS lists (text only here). Acceptable substitutes: ginger, peppermint (Bell)
- As homeopathic tablets, infusions, or tinctures: 5-20 drops every 15-20 minutes until contractions are steady, rhythmic, and strong (Bell)$b$, 710),
    ('menstrual-herb-selection', 'birth_labia', 'pattern', 'G', 'neutral', 'Preparing the Labia and Perineum', 'Bell',
$b$- Dry tissues don't stretch: good diet, hydration, and omega-3 foods all through pregnancy (Bell)
- Gently rub with an oil infused with mallow, calendula, red clover, or plantain, or with evening primrose oil; repeat during labor if desired (Bell)$b$, 720),
    ('menstrual-herb-selection', 'birth_transition', 'pattern', 'G', 'neutral', 'Transition: Panic and Fear', 'Bell',
$b$- Transition is the short, normal passage from active labor to pushing. It can bring panic, fear, anxiety, and anger, and is rarely medicated (Bell)
- Soothe with words, massage, and tier 1 and 2 nervine tonics that balance without sedating: skullcap, black cohosh, passionflower, motherwort (Bell)
- More sedative: hops, valerian (Bell)$b$, 730),
    ('menstrual-herb-selection', 'drying_milk', 'pattern', 'G', 'neutral', 'Drying Up Milk When Weaning', 'Bell',
$b$- Astringent herbs inhibit prolactin, constrict the mammary ducts, and reduce milk flow: sage, yarrow, goldenseal (UpS at-risk, text only), and to a lesser extent raspberry leaf (Bell)
- Most effective internally as infusions, tinctures, foods, or capsules; they can also be applied topically (Bell)
- Don't squeeze out the remaining milk: it stimulates more production (Bell)$b$, 740),

    -- Musculoskeletal ------------------------------------------------------
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'pattern', 'A', 'heat', 'Arthritis Pain That Disrupts Sleep', 'Bell',
$b$- Sedative antispasmodics for pain that keeps someone awake: valerian (stress that tightens muscles; also neuralgia, colic, headache), Jamaican dogwood (strong: nausea and dizziness possible, use with caution), cramp bark, wild yam. Lobelia stays in text only: dosing is key or it causes nausea or vomiting (Bell)
- To drink: skullcap 2, Jamaican dogwood 1, willow 1, lavender ½; or chamomile 2, valerian 2, meadowsweet 1, hops 1 (Bell)
- Topically: lavender 2, arnica 1, mullein 1, dandelion ½ as a liniment or salve; or Scots pine 2, black mustard 1, diluted in a carrier oil or used as a plaster (Bell)
- For sleep itself: see [[sleep-herb-selection|Sleep]]$b$, 140),
    ('musculoskeletal-herb-selection', 'growing_bones', 'pattern', 'E', 'cold', 'Building Bone in Girls and Young Women', 'Bell',
$b$- Mineral-rich herbs plus foods that help calcium absorption: yogurt and other dairy, oysters, sardines, beet greens, beans; vitamin D (sunlight) and vitamin C. Avoid sodas with calcium-rich foods (Bell)
- Horsetail: silica, calcium, magnesium, and other minerals (Bell)
- Oats: oatmeal, granola, and oat snacks supply calcium, magnesium, chromium, and silica (Bell)
- Infusion: fennel seed, poppy seed, raspberry leaf, nettle leaf. Salty snack: sesame, celery, dill, and fennel seeds (Bell)
- Formula for bone support: oat 2, alfalfa 2, horsetail 1, nettle 1 (Bell)$b$, 520),

    -- Men's health ---------------------------------------------------------
    ('mens-health-herb-selection', 'vitality', 'pattern', 'C', 'rhythm', 'Low Energy and Vitality', 'Bell',
$b$- Herbs that promote healthy, sustained, usually yang energy: yarrow, ginger, cayenne, garlic, wild sarsaparilla, ginseng, peppermint, black tea, damiana (Bell)
- Wild sarsaparilla gives a gentler lift than black tea, with no caffeine (Bell)
- Depleted by chronic stress: see [[nervous-herb-selection#exhaust_stress|Matching an Adaptogen]]$b$, 330),
    ('mens-health-herb-selection', 'hair_loss', 'pattern', 'C', 'rhythm', 'Hair Loss and Balding', 'Bell',
$b$- No herb directly reverses pattern baldness; some help indirectly (Bell)
- Nourishing: nettle leaf. Cerebral tonics: ginkgo, gotu kola, lemon balm. Vasodilators: ginger, cayenne, yarrow, hawthorn (Bell)
- A rosemary scalp rinse clears clogging oils and residues; microbes are implicated in some hair loss (Bell)$b$, 340),

    -- Urinary --------------------------------------------------------------
    ('urinary-herb-selection', 'proteinuria', 'pattern', 'F', 'stop', 'Protein in the Urine', 'Bell',
$b$- Excess protein in the urine suggests the kidneys aren't working at their best: it needs medical evaluation (Bell)
- Actions: diuretics, hepatics, nutritives, cardiotonics. The book names no specific herbs here; see [[urinary-herb-selection#kidney_tonic|General Kidney and Bladder Tonic]] (Bell)$b$, 650)
  ) AS v(slug, k, kind, sec, fam, title, src, body, ord)
  JOIN herbal.flowcharts fc ON fc.slug = v.slug
  ON CONFLICT (flowchart_id, node_key) DO UPDATE
    SET kind = EXCLUDED.kind, section = EXCLUDED.section, family = EXCLUDED.family, title = EXCLUDED.title,
        sources = EXCLUDED.sources, body = EXCLUDED.body, sort_order = EXCLUDED.sort_order;

  -- ===================================================================
  -- 3. New edges (LEFT JOIN: a typo in a node key hits the NOT NULL constraint)
  -- ===================================================================
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT fc.id, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('cardiovascular-herb-selection', 'concern', 'low_bp', 'Low blood pressure', 'Light-headed, low energy, low readings', 'solid', 6),
    ('cardiovascular-herb-selection', 'heart_q', 'post_mi', 'After a heart attack', 'Rebuilding after a myocardial infarction', 'solid', 5),
    ('cardiovascular-herb-selection', 'angina', 'post_mi', 'If it was a heart attack', NULL::text, 'dashed', 1),

    ('nervous-herb-selection', 'complaint', 'brain_q', 'Memory, focus, or brain health', 'Brain fog, forgetfulness, poor focus, dementia, Parkinson''s', 'solid', 6),
    ('nervous-herb-selection', 'brain_q', 'memory', 'Brain fog, poor memory', 'Foggy, forgetful, slow thinking; menopause fog', 'solid', 1),
    ('nervous-herb-selection', 'brain_q', 'adhd', 'Poor focus, ADD/ADHD', 'Distractible, overwhelmed by stimuli', 'solid', 2),
    ('nervous-herb-selection', 'brain_q', 'dementia', 'Dementia or Alzheimer''s', 'Diagnosed cognitive decline', 'solid', 3),
    ('nervous-herb-selection', 'brain_q', 'parkinsons', 'Parkinson''s disease', 'Tremor, stiffness, slowed movement', 'solid', 4),
    ('nervous-herb-selection', 'dep_motivation', 'memory', 'Memory and clarity', NULL, 'dashed', 1),
    ('nervous-herb-selection', 'memory', 'dementia', 'If it is progressing', NULL, 'dashed', 1),

    ('immune-herb-selection', 'picture', 'lyme', 'Lyme disease', 'Diagnosed or suspected Lyme; fatigue, joint pain, fog', 'solid', 7),
    ('immune-herb-selection', 'tick', 'lyme', 'If Lyme develops', NULL, 'dashed', 1),

    ('skin-herb-selection', 'infection_q', 'lice', 'Lice or external parasites', 'Itchy scalp, nits, mites', 'solid', 5),

    ('menstrual-herb-selection', 'pain_q', 'pelvic_pain', 'Chronic pelvic pain', 'Ongoing pelvic pain or congestion, not only with the period', 'solid', 6),
    ('menstrual-herb-selection', 'condition_q', 'fertility', 'Anovulation or infertility', 'Not ovulating, or trying to conceive for a year', 'solid', 4),
    ('menstrual-herb-selection', 'complaint', 'birth_q', 'Birth or weaning', 'Labor, delivery, drying up milk', 'solid', 7),
    ('menstrual-herb-selection', 'birth_q', 'birth_contractions', 'Onset of labor', 'Contractions need encouragement', 'solid', 1),
    ('menstrual-herb-selection', 'birth_q', 'birth_labia', 'Preparing for birth', 'Fear of tearing; dry tissues', 'solid', 2),
    ('menstrual-herb-selection', 'birth_q', 'birth_transition', 'Transition', 'Panic, fear, or anger near full dilation', 'solid', 3),
    ('menstrual-herb-selection', 'birth_q', 'drying_milk', 'Weaning', 'Drying up the milk', 'solid', 4),

    ('musculoskeletal-herb-selection', 'joints_q', 'arthritis_insomnia', 'Pain disrupting sleep', 'Arthritis pain that keeps them awake', 'solid', 4),
    ('musculoskeletal-herb-selection', 'bones_q', 'growing_bones', 'Building bone while growing', 'Girls and young women', 'solid', 2),

    ('mens-health-herb-selection', 'concern', 'vitality', 'Energy and vitality', 'Low energy, stamina, drive', 'solid', 5),
    ('mens-health-herb-selection', 'concern', 'hair_loss', 'Hair loss', 'Thinning or balding', 'solid', 6),

    ('urinary-herb-selection', 'kidney_q', 'proteinuria', 'Protein in the urine', 'Proteinuria on a test', 'solid', 5)
  ) AS v(slug, fk, tk, label, signs, style, ord)
  JOIN herbal.flowcharts fc ON fc.slug = v.slug
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = fc.id AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = fc.id AND t.node_key = v.tk
  ON CONFLICT (from_node_id, to_node_id) DO NOTHING;

  -- ===================================================================
  -- 4. Appended (Bell) text on existing nodes
  -- ===================================================================
  UPDATE herbal.flowchart_nodes n
  SET body = concat_ws(E'\n', nullif(n.body, ''), v.txt),
      sources = CASE WHEN coalesce(n.sources, '') = '' THEN 'Bell' ELSE n.sources || ', Bell' END
  FROM (VALUES
    ('cardiovascular-herb-selection', 'cold_hands',
$b$- Warming herbs for circulation to the periphery: wild sarsaparilla (a gentle "yang" lift without caffeine), peppermint (directs its action outward; relieves cold hands and feet), cayenne, ginger, cinnamon, cardamom (Bell)
- Formula for poor circulation to the periphery: garlic 2, prickly ash 1, wild sarsaparilla 1, peppermint 1, cayenne 1 (Bell)
- Low blood pressure: see [[cardiovascular-herb-selection#low_bp|Low Blood Pressure]]$b$),
    ('cardiovascular-herb-selection', 'athero',
$b$- Formula for preventive heart care: linden 2, oatstraw 1, milky oats 1, spearmint 1, rose 1 (Bell)
- Another for preventive heart care: hawthorn 2, linden 1, garlic 1, oatstraw 1, milky oats 1 (Bell)
- Formula to strengthen blood vessels: hawthorn 2, motherwort 1, prickly ash 1, nettle 1 (Bell)$b$),
    ('cardiovascular-herb-selection', 'angina',
$b$- After angina: ginkgo 2, hawthorn 2, yarrow 1, motherwort 1; or oats 2, hawthorn 2, prickly ash 1, garlic 1 (Bell)$b$),
    ('endocrine-herb-selection', 'adrenal_lowbp',
$b$- Low blood pressure without the adrenal picture: see [[cardiovascular-herb-selection#low_bp|Low Blood Pressure]] (Bell)$b$),

    ('nervous-herb-selection', 'dep_stagnant',
$b$- Rose has a special place for grief, sadness, and bereavement: as tea, syrup, honey, bath, massage oil, or chewed fresh (Bell)
- Motherwort when overwhelmed or grieving the loss of a part of oneself, such as freedom or youth: chew the leaves or take the tincture (Bell)
- Lemony herbs (lemon balm, lemon verbena, lemon) awaken and refresh after a period of mourning (Bell)
- Also traditional for grief: borage, violet, mullein, St. John's wort, basil, spearmint, tulsi, lemongrass, hawthorn (Bell)
- Formulas for grief: rose 2, hawthorn 1, lemon balm 1, St. John's wort 1 as a tea or honey; or motherwort 2, skullcap 1, wild sarsaparilla 1, rose 1 as a tincture (Bell)
- For opening up to love: rose 2, ashwagandha 1, cacao 1, rhodiola 1 as a tea or hot cocoa (Bell)$b$),

    ('digestive-herb-selection', 'gas_meals',
$b$- Carminatives are the tier 2 herbs in almost any formula for gas: chamomile, spearmint, peppermint, fennel, fenugreek, anise, licorice, ginger, dill, cinnamon, cardamom, sage, thyme, lemon balm, hops, angelica (Bell)
- Avoid in pregnancy: pennyroyal (text only), cinnamon, wintergreen (Bell)
- Many carminatives are also antispasmodic; ginger and oregano are key. Wild yam, valerian, and cramp bark reduce spasms in the gut (Bell)
- Formula for food-triggered gas: chamomile 2, fennel 1, spearmint 1 (Bell)
- Gas and bloating before the period: see [[menstrual-herb-selection#pms_fluid|Bloating and Water Retention]]$b$),
    ('digestive-herb-selection', 'gas_nervous',
$b$- Formula for anxiety-triggered gas: chamomile 2, lemon balm 1, ginger ½ (Bell)$b$),
    ('digestive-herb-selection', 'ibd',
$b$- Tier 2: fennel, fenugreek, dill, chamomile, plus anti-inflammatories and carminatives: wild yam (key; acts on the pelvic region), lemon balm (the anxiety as well as gas, bloating, constipation), lemon verbena, turmeric, ginger (Bell)
- Tier 3: bitters, antispasmodics, and demulcents: cramp bark, aloe juice (also dabbed on anal fissures), boswellia (boswellic acids are specified for Crohn's), cat's claw (anti-TNF) (Bell)
- Motherwort works at tier 1, 2, or 3; short term only, up to 4 weeks (Bell)
- Other demulcents as thick teas: marshmallow root, plantain leaf, slippery elm, arrowroot (Bell)
- Rectal bleeding and painful anal sores: witch hazel, goldenseal, or plantain topically, as a sitz bath or salve (Bell)
- Formula for Crohn's with cramps: lemon verbena 2, wild yam 1, cramp bark 1, frankincense 1 (Bell)
- Formula for Crohn's with anal fissures: chamomile 2, aloe 1, fennel 1, slippery elm 1 (Bell)$b$),
    ('digestive-herb-selection', 'dysbiosis',
$b$- Most vermifuges are very bitter and best taken as tinctures: wormwood, mugwort, black walnut hull, rue (text only; rue can cause an allergic rash topically) (Bell)
- Garlic and cayenne are strong antimicrobials; avoid internally in children four or younger. Raw garlic keeps its potency, cooked garlic loses it (Bell)
- Formulas for giardia: sage 2, garlic 1, cramp bark 1, chamomile 1; or lemon balm 2, goldenseal 1, sage 1, slippery elm 1, fennel ½ (Bell)
- Head lice and external parasites: see [[skin-herb-selection#lice|Head Lice]]$b$),
    ('digestive-herb-selection', 'preg_digest',
$b$- Birth and weaning: see [[menstrual-herb-selection#birth_q|Birth and Postpartum]] (Bell)$b$),

    ('immune-herb-selection', 'acute_viral',
$b$- Support the liver, kidneys, and digestive tract during a viral infection, not only the immune cells, or secondary infections can show up in the mouth, throat, and skin (Bell)
- Common antivirals: echinacea (a large dose at the first sign, rather than as a preventive), lemon balm (herpes simplex topically; fever and influenza), licorice (EBV, herpes, influenza), ginseng (suppresses the inflammation phase of influenza), Chinese skullcap, juniper (text only; avoid in kidney disease and pregnancy), and inhaled cinnamon, rosemary, or eucalyptus oils (Bell)
- Immune-enhancing polysaccharides: eleuthero, licorice, saw palmetto, bladderwrack, astragalus. Also bitter melon and quercetin-rich foods (Bell)
- Poke root contains antiviral lectins but can cause hallucinations and stomach upset internally: text only (Bell)
- Formula for influenza: lemon balm 2, garlic 1, rose 1, elder 1 (Bell)
- Formula for cold sores (herpes simplex): lemon balm 2, licorice 1, red clover 1, echinacea 1 (Bell)
- Colds with sinus congestion: echinacea 2, horseradish 1, elderflower 1, elderberry 1; or elder 2, nettle 1, Oregon grape 1, feverfew 1. Colds with chest congestion: elder 2, licorice 1, sage 1, mullein 1 (Bell)$b$),

    ('skin-herb-selection', 'burns',
$b$- Mucilage gel for mild burns: simmer chopped mallow root or plantain leaf 20-30 minutes, skim, cool, and apply the slimy liquid directly or on soft flannel (Bell)
- Lavender reduces scar formation but may be too intense on fresh burns; never put essential oils directly on freshly burned tissue (Bell)
- As the skin re-forms: calendula, chickweed, comfrey, red clover, lavender, lemon balm, elder, and yarrow (once dry and the blisters are gone), in soothing oils or honey (Bell)
- Honey is a centuries-old first aid for burns: it holds moisture and protects the regenerating skin (Bell)
- Shock needs emergency care. Headache: willow, meadowsweet, lavender, feverfew; warm chamomile tea calms the nerves and stomach (Bell)
- To drink: skullcap 2, red clover 1, oat 1. Topically: marshmallow 2, aloe 1, red clover 1; or red clover 2, plantain 1, lavender 1, as a salve, oil, compress, or infused honey (Bell)$b$),
    ('skin-herb-selection', 'cuts',
$b$- Most wounds need a mix of: vulneraries (comfrey and yarrow "sew" tissue; goldenseal and thyme kill germs), astringents (cranesbill, shepherd's purse, cinquefoil, witch hazel, goldenrod, yarrow; an oak or witch hazel leaf wash once debris is cleared), cooling anti-inflammatories (calendula, plantain, red clover, violet leaf), and emollients (Bell)
- Comfrey leaf knits skin together, but not on deep cuts or exposed tissue (Bell)
- Chickweed cools red, hot, itchy tissue; St. John's wort topically and as a tincture for nerve pain and stress (Bell)
- Tier 1 nervines for the emotional side of an injury: motherwort, lemon balm, oatstraw, lemon verbena, skullcap, chamomile, valerian, catnip (especially for children), hops, passionflower. Give plenty of clean drinking water (Bell)
- To drink: lemon balm 2, red clover 1, willow 1. Topically: yarrow 1, red clover 1, comfrey ½, elder leaf 2, as a salve, compress, or poultice (Bell)$b$),
    ('skin-herb-selection', 'deep_wound',
$b$- Strong antibacterials for general wounds (often too strong for burns): goldenseal, thyme, oregano, sage, yarrow, mint, calendula, as a compress or liniment. Avoid poultices on open wounds: pieces of herb irritate healing tissue (Bell)
- Pain relief lets the body heal: well-diluted clove oil numbs the superficial nerves (Bell)$b$),
    ('skin-herb-selection', 'bruises_scars',
$b$- Arnica: a strong anti-inflammatory and analgesic for bruising and muscle and joint pain. Topical only, never as a tincture, and use sparingly since it is over-harvested (Bell)$b$),
    ('skin-herb-selection', 'skin_dry',
$b$- Tier 1 is mostly nervine tonics: lemon balm, motherwort, chamomile, skullcap, red clover, nettle, rhodiola, gotu kola, passionflower (motherwort and chamomile if anxiety raises blood pressure) (Bell)
- Hepatics: dandelion, burdock (with eruptions or acne), milk thistle, turmeric (Bell)
- Tier 3 or 4 for circulation: hawthorn, prickly ash, motherwort, linden, ginger, rosemary, gentian, cayenne, ginkgo (Bell)
- Emollient rinses and lotions: rose petal tea; oat lotion (soak oats or oatstraw in warm water, strain, apply or add to a bath) (Bell)
- To drink: nettle 2, passionflower 1, ginger 1. Topically: calendula 2, rose 1, elder 1, as a salve, lotion, or oil (Bell)$b$),
    ('skin-herb-selection', 'itchy_rash',
$b$- Jewelweed: rub the juicy stalk directly on itchy skin (Bell)$b$),

    ('menstrual-herb-selection', 'pms_fluid',
$b$- Formula for premenstrual gas and bloating: wild yam 2, chamomile 1, dandelion 1, fenugreek 1 (Bell)$b$),

    ('musculoskeletal-herb-selection', 'osteoarthritis',
$b$- Tier 1 tonics for rheumatic complaints: oatstraw, milky oats, vervain, chamomile, eleuthero, rhodiola, tulsi, lemon balm (Bell)
- Internal anti-inflammatories: devil's claw, turmeric, willow and meadowsweet (never give salicin herbs to anyone under 17 with a fever: Reye's syndrome) (Bell)
- Formula for arthritis: oat 2, devil's claw 1, prickly ash 1, cramp bark 1, as a tea, tincture, or capsule (Bell)
- Warming topicals as compresses, poultices, salves, or liniments, diluted in water, witch hazel, or oil: ginger, mustard, yarrow, plantain, violet, wintergreen (text only), cinnamon, cayenne. Keep away from soft, delicate tissues (eyes, vagina) and open wounds (Bell)
- Arnica: topical or homeopathic only, never as a tincture. Liniment: arnica 2, wintergreen 1, eucalyptus 1, Scots pine 1, dandelion 1 (Bell)$b$),

    ('mens-health-herb-selection', 'ed_circ',
$b$- Rule out heart disease, diabetes, and atherosclerosis first: nearly half of men with diabetes have ED, and some blood pressure and antidepressant drugs cause it (Bell)
- Cardiotonics: hawthorn, garlic, motherwort. Vasodilators: peppermint, ginger, gotu kola; ginger with warming stimulants as a hot tea or cordial when needed (Bell)
- Formula: hawthorn 2, peppermint 1, saw palmetto 1, ginger 1 (Bell)$b$),
    ('mens-health-herb-selection', 'ed_desire',
$b$- Warming, uplifting herbs (not caffeine): wild sarsaparilla, ginger, peppermint, cayenne, bitters; adaptogens eleuthero and ginseng (Bell)
- Formula: eleuthero 2, wild sarsaparilla 1, Jamaican dogwood 1, garlic 1 (Bell)$b$),
    ('mens-health-herb-selection', 'ed_anxiety',
$b$- Nervine tonics: oatstraw, milky oats, lemon balm, motherwort, passionflower, St. John's wort (Bell)$b$),
    ('mens-health-herb-selection', 'fert_stress',
$b$- The partner's side: see [[menstrual-herb-selection#fertility|Anovulation and Infertility]] (Bell)$b$),

    ('urinary-herb-selection', 'incontinence',
$b$- When the muscles that regulate urine flow are lax from age or injury, urine can back up (risking infection) or leak. Actions: nutritives, circulatory tonics, nervine tonics, astringents (Bell)$b$)
  ) AS v(slug, nk, txt)
  JOIN herbal.flowcharts fc ON fc.slug = v.slug
  WHERE n.flowchart_id = fc.id AND n.node_key = v.nk
    AND coalesce(n.body, '') NOT LIKE '%(Bell)%';

  -- ===================================================================
  -- 5. Herbs per node (sort_order 100+ so appended herbs follow the originals)
  -- ===================================================================
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    -- cardiovascular
    ('cardiovascular-herb-selection', 'low_bp', 'Ruscus aculeatus', 'rhizome', 'Butcher''s broom: vasoconstrictor that tones vessel walls; may contain heart-affecting glycosides (Bell)', 1),
    ('cardiovascular-herb-selection', 'low_bp', 'Aesculus hippocastanum', NULL, 'Tones vessel tissue when congestion drives low pressure (Bell)', 2),
    ('cardiovascular-herb-selection', 'low_bp', 'Geranium maculatum', NULL, 'Cranesbill: gentle astringent tea for chronic hypotension (Bell)', 3),
    ('cardiovascular-herb-selection', 'low_bp', 'Achillea millefolium', NULL, 'Occasional tier 3 for pressure and vessel tone (Bell)', 4),
    ('cardiovascular-herb-selection', 'low_bp', 'Avena sativa', 'straw', 'In the low blood pressure formula (Bell)', 5),
    ('cardiovascular-herb-selection', 'low_bp', 'Avena sativa', 'milky oats', 'In the low blood pressure formula (Bell)', 6),
    ('cardiovascular-herb-selection', 'low_bp', 'Leonurus cardiaca', NULL, 'In the low blood pressure formula (Bell)', 7),
    ('cardiovascular-herb-selection', 'low_bp', 'Mentha piperita', NULL, 'Promotes circulation; mild constricting action on vessels (Bell)', 8),
    ('cardiovascular-herb-selection', 'low_bp', 'Capsicum annuum', NULL, 'Warming lift for depleted energy and light-headedness (Bell)', 9),
    ('cardiovascular-herb-selection', 'post_mi', 'Crataegus spp.', 'berry', 'Lead herb in the post-heart attack formula (Bell)', 1),
    ('cardiovascular-herb-selection', 'post_mi', 'Avena sativa', 'straw', 'Nourishing base (Bell)', 2),
    ('cardiovascular-herb-selection', 'post_mi', 'Avena sativa', 'milky oats', 'Nourishing base (Bell)', 3),
    ('cardiovascular-herb-selection', 'post_mi', 'Allium sativum', NULL, 'In the post-heart attack formula (Bell)', 4),
    ('cardiovascular-herb-selection', 'post_mi', 'Zingiber officinale', 'rhizome', 'In the post-heart attack formula (Bell)', 5),
    ('cardiovascular-herb-selection', 'cold_hands', 'Aralia nudicaulis', 'root', 'Wild sarsaparilla: warming "yang" lift without caffeine (Bell)', 101),
    ('cardiovascular-herb-selection', 'cold_hands', 'Mentha piperita', NULL, 'Directs its action outward; cold hands and feet (Bell)', 102),
    ('cardiovascular-herb-selection', 'cold_hands', 'Allium sativum', NULL, 'Lead herb in the periphery formula (Bell)', 103),
    ('cardiovascular-herb-selection', 'athero', 'Allium sativum', NULL, 'Preventive heart care formula (Bell)', 101),
    ('cardiovascular-herb-selection', 'athero', 'Avena sativa', 'straw', 'Preventive heart care formulas (Bell)', 102),
    ('cardiovascular-herb-selection', 'athero', 'Avena sativa', 'milky oats', 'Preventive heart care formulas (Bell)', 103),
    ('cardiovascular-herb-selection', 'athero', 'Leonurus cardiaca', NULL, 'Strengthen blood vessels formula (Bell)', 104),
    ('cardiovascular-herb-selection', 'athero', 'Zanthoxylum americanum', NULL, 'Prickly ash: strengthen blood vessels formula (Bell)', 105),
    ('cardiovascular-herb-selection', 'athero', 'Urtica dioica', 'leaf', 'Strengthen blood vessels formula (Bell)', 106),
    ('cardiovascular-herb-selection', 'angina', 'Achillea millefolium', NULL, 'After angina formula (Bell)', 101),
    ('cardiovascular-herb-selection', 'angina', 'Allium sativum', NULL, 'After angina formula (Bell)', 102),
    -- nervous
    ('nervous-herb-selection', 'memory', 'Melissa officinalis', NULL, 'Tier 1 nervine tonic; a favorite of test-takers (Bell)', 1),
    ('nervous-herb-selection', 'memory', 'Centella asiatica', 'aerial parts', 'Tier 1 cerebral tonic; blood flow to the brain (Bell)', 2),
    ('nervous-herb-selection', 'memory', 'Ginkgo biloba', NULL, 'Any tier; vasodilator for memory (Bell)', 3),
    ('nervous-herb-selection', 'memory', 'Schisandra chinensis', 'berry', 'Tier 1 adaptogen (Bell)', 4),
    ('nervous-herb-selection', 'memory', 'Avena sativa', 'milky oats', 'Tier 1 nourishing tonic (Bell)', 5),
    ('nervous-herb-selection', 'memory', 'Tilia platyphyllos', 'leaf & flower', 'Tier 1 tonic or tier 4 vehicle (Bell)', 6),
    ('nervous-herb-selection', 'memory', 'Crataegus spp.', 'berry', 'Tier 1 or 3; heart and brain share risk factors (Bell)', 7),
    ('nervous-herb-selection', 'memory', 'Rosmarinus officinalis', 'leaf', 'Tier 2; strong circulatory stimulant, short term internally (Bell)', 8),
    ('nervous-herb-selection', 'memory', 'Zingiber officinale', 'rhizome', 'Tier 2; clears the mind (Bell)', 9),
    ('nervous-herb-selection', 'memory', 'Mentha piperita', NULL, 'Tier 2, 3, or 4; boosts blood flow (Bell)', 10),
    ('nervous-herb-selection', 'memory', 'Aralia nudicaulis', 'root', 'Wild sarsaparilla: tier 3 or 4; energy without caffeine (Bell)', 11),
    ('nervous-herb-selection', 'memory', 'Theobroma cacao', 'seed', 'Tier 3 or 4, sparingly (Bell)', 12),
    ('nervous-herb-selection', 'adhd', 'Melissa officinalis', NULL, 'Tier 2 specific for focus; lead herb in both formulas (Bell)', 1),
    ('nervous-herb-selection', 'adhd', 'Eleutherococcus senticosus', NULL, 'In the focus formula (Bell)', 2),
    ('nervous-herb-selection', 'adhd', 'Ginkgo biloba', NULL, 'In the focus formula (Bell)', 3),
    ('nervous-herb-selection', 'adhd', 'Mentha piperita', NULL, 'In the focus formula (Bell)', 4),
    ('nervous-herb-selection', 'adhd', 'Withania somnifera', NULL, 'In the ADD/ADHD formula (Bell)', 5),
    ('nervous-herb-selection', 'adhd', 'Avena sativa', 'milky oats', 'In the ADD/ADHD formula (Bell)', 6),
    ('nervous-herb-selection', 'adhd', 'Verbena officinalis', NULL, 'In the ADD/ADHD formula (Bell)', 7),
    ('nervous-herb-selection', 'dementia', 'Crataegus spp.', 'berry', 'Lead herb, early-onset formula (Bell)', 1),
    ('nervous-herb-selection', 'dementia', 'Curcuma longa', NULL, 'Beta-amyloid and myelin (Bell)', 2),
    ('nervous-herb-selection', 'dementia', 'Ginkgo biloba', NULL, 'Vasodilator; may slow neural deterioration (Bell)', 3),
    ('nervous-herb-selection', 'dementia', 'Cinnamomum spp.', NULL, 'Beta-amyloid and insulin (Bell)', 4),
    ('nervous-herb-selection', 'dementia', 'Bacopa monnieri', NULL, 'Reduced plaques in animal studies (Bell)', 5),
    ('nervous-herb-selection', 'dementia', 'Rhodiola rosea', NULL, 'MAO-B inhibition in research (Bell)', 6),
    ('nervous-herb-selection', 'dementia', 'Rosmarinus officinalis', 'leaf', 'The herb for memory; not in pregnancy (Bell)', 7),
    ('nervous-herb-selection', 'dementia', 'Centella asiatica', 'aerial parts', 'Cerebral tonic (Bell)', 8),
    ('nervous-herb-selection', 'dementia', 'Piper cubeba', 'fruit', 'Cubeb: aromatic for poor memory (Bell)', 9),
    ('nervous-herb-selection', 'dementia', 'Momordica charantia', NULL, 'Hypoglycemic; not in pregnancy (Bell, herb profile)', 10),
    ('nervous-herb-selection', 'dementia', 'Melissa officinalis', NULL, 'Lead herb, dementia with irritability (Bell)', 11),
    ('nervous-herb-selection', 'parkinsons', 'Mucuna pruriens', NULL, 'Natural L-dopa; caution with levodopa drugs and MAOIs (Bell, herb profile)', 1),
    ('nervous-herb-selection', 'parkinsons', 'Griffonia simplicifolia', 'seed', '5-HTP; not with serotonergic drugs (Bell, herb profile)', 2),
    ('nervous-herb-selection', 'parkinsons', 'Corydalis yanhusuo', 'tuber', 'Antispasmodic alkaloids (Bell)', 3),
    ('nervous-herb-selection', 'parkinsons', 'Curcuma longa', NULL, 'Lead herb in the muscle spasm formula (Bell)', 4),
    ('nervous-herb-selection', 'parkinsons', 'Astragalus membranaceus', NULL, 'Warrants more study; in the formula (Bell)', 5),
    ('nervous-herb-selection', 'parkinsons', 'Withania somnifera', NULL, 'Warrants more study (Bell)', 6),
    ('nervous-herb-selection', 'dep_stagnant', 'Leonurus cardiaca', NULL, 'Grieving the loss of a part of oneself (Bell)', 101),
    ('nervous-herb-selection', 'dep_stagnant', 'Melissa officinalis', NULL, 'Awakens and refreshes after mourning (Bell)', 102),
    ('nervous-herb-selection', 'dep_stagnant', 'Aloysia citrodora', 'leaf', 'Lemon verbena: awakens and refreshes (Bell)', 103),
    ('nervous-herb-selection', 'dep_stagnant', 'Hypericum perforatum', 'flowering tops', 'In the grief formula (Bell)', 104),
    -- digestive
    ('digestive-herb-selection', 'gas_meals', 'Mentha spicata', 'Aerial parts', 'Food-triggered gas formula (Bell)', 101),
    ('digestive-herb-selection', 'gas_meals', 'Zingiber officinale', 'rhizome', 'Carminative and antispasmodic; key (Bell)', 102),
    ('digestive-herb-selection', 'gas_meals', 'Anethum graveolens', NULL, 'Dill: carminative (Bell)', 103),
    ('digestive-herb-selection', 'gas_nervous', 'Zingiber officinale', 'rhizome', 'Anxiety-triggered gas formula (Bell)', 101),
    ('digestive-herb-selection', 'ibd', 'Aloysia citrodora', 'leaf', 'Lemon verbena: tier 2; lead herb for Crohn''s with cramps (Bell)', 101),
    ('digestive-herb-selection', 'ibd', 'Curcuma longa', NULL, 'Tier 2 for bowel inflammation (Bell)', 102),
    ('digestive-herb-selection', 'ibd', 'Viburnum opulus', NULL, 'Cramp bark: tier 3 (Bell)', 103),
    ('digestive-herb-selection', 'ibd', 'Aloe vera', NULL, 'Tier 3 demulcent; juice for fissures (Bell)', 104),
    ('digestive-herb-selection', 'ibd', 'Boswellia sacra', NULL, 'Boswellic acids for Crohn''s; tier 3 (Bell)', 105),
    ('digestive-herb-selection', 'ibd', 'Uncaria tomentosa', 'bark', 'Cat''s claw: anti-TNF; avoid in pregnancy (Bell, herb profile)', 106),
    ('digestive-herb-selection', 'ibd', 'Ulmus rubra', NULL, 'Slippery elm: demulcent (Bell)', 107),
    ('digestive-herb-selection', 'ibd', 'Leonurus cardiaca', NULL, 'Tier 1-3; up to 4 weeks only (Bell)', 108),
    ('digestive-herb-selection', 'ibd', 'Melissa officinalis', NULL, 'Tier 2 carminative and nervine (Bell)', 109),
    ('digestive-herb-selection', 'dysbiosis', 'Artemisia vulgaris', NULL, 'Mugwort: bitter vermifuge (Bell)', 101),
    ('digestive-herb-selection', 'dysbiosis', 'Allium sativum', NULL, 'Raw; not internally under age five (Bell)', 102),
    ('digestive-herb-selection', 'dysbiosis', 'Salvia officinalis', NULL, 'Lead herb, giardia formula (Bell)', 103),
    -- immune
    ('immune-herb-selection', 'acute_viral', 'Echinacea angustifolia', NULL, 'Large dose at the first sign (Bell)', 101),
    ('immune-herb-selection', 'acute_viral', 'Melissa officinalis', NULL, 'Herpes simplex topically; influenza (Bell)', 102),
    ('immune-herb-selection', 'acute_viral', 'Glycyrrhiza glabra', 'root', 'EBV, herpes, influenza (Bell)', 103),
    ('immune-herb-selection', 'acute_viral', 'Panax ginseng', NULL, 'Suppresses the inflammation phase of influenza (Bell)', 104),
    ('immune-herb-selection', 'lyme', 'Andrographis paniculata', NULL, 'Tier 2 antispirochete; not in pregnancy (Bell, herb profile)', 1),
    ('immune-herb-selection', 'lyme', 'Reynoutria japonica', 'Root', 'Japanese knotweed: tier 2; brain and nerve inflammation (Bell)', 2),
    ('immune-herb-selection', 'lyme', 'Uncaria tomentosa', 'bark', 'Cat''s claw: tier 2 for arthritic pain; avoid in pregnancy (Bell, herb profile)', 3),
    ('immune-herb-selection', 'lyme', 'Astragalus membranaceus', NULL, 'Tier 2; lead herb in the immune support formula (Bell)', 4),
    ('immune-herb-selection', 'lyme', 'Acmella oleracea', 'Aerial parts', 'Spilanthes: tier 2; possibly antispirochetal (Bell)', 5),
    ('immune-herb-selection', 'lyme', 'Eleutherococcus senticosus', NULL, 'Tier 1 or 3; energy and nerves (Bell)', 6),
    ('immune-herb-selection', 'lyme', 'Eupatorium perfoliatum', NULL, 'Boneset: tier 3 for deep muscle aches (Bell)', 7),
    ('immune-herb-selection', 'lyme', 'Aralia nudicaulis', 'root', 'Wild sarsaparilla: tier 3 for fatigue (Bell)', 8),
    -- skin
    ('skin-herb-selection', 'lice', 'Calendula officinalis', NULL, 'Lead herb in the head lice wash (Bell)', 1),
    ('skin-herb-selection', 'lice', 'Melaleuca spp.', NULL, 'Tea tree: lice and external parasites (Bell)', 2),
    ('skin-herb-selection', 'lice', 'Rosmarinus officinalis', 'leaf', 'Head lice wash (Bell)', 3),
    ('skin-herb-selection', 'lice', 'Salvia officinalis', NULL, 'Head lice wash (Bell)', 4),
    ('skin-herb-selection', 'burns', 'Althaea officinalis', 'root', 'Marshmallow: mucilage gel for mild burns (Bell)', 101),
    ('skin-herb-selection', 'burns', 'Plantago major', NULL, 'Mucilage gel; topical formula (Bell)', 102),
    ('skin-herb-selection', 'burns', 'Trifolium pratense', 'flower', 'Red clover: in all three burn formulas (Bell)', 103),
    ('skin-herb-selection', 'burns', 'Scutellaria lateriflora', 'aerial parts', 'Lead herb in the burn formula to drink (Bell)', 104),
    ('skin-herb-selection', 'cuts', 'Geranium maculatum', NULL, 'Cranesbill: astringent (Bell)', 101),
    ('skin-herb-selection', 'cuts', 'Capsella bursa-pastoris', NULL, 'Shepherd''s purse: astringent (Bell)', 102),
    ('skin-herb-selection', 'cuts', 'Trifolium pratense', 'flower', 'Cooling anti-inflammatory; both wound formulas (Bell)', 103),
    ('skin-herb-selection', 'cuts', 'Stellaria media', NULL, 'Chickweed: cools red, hot, itchy tissue (Bell)', 104),
    ('skin-herb-selection', 'cuts', 'Hypericum perforatum', 'flowering tops', 'Topically and as a tincture for nerve pain (Bell)', 105),
    ('skin-herb-selection', 'cuts', 'Symphytum officinale', 'leaf', 'Comfrey leaf: knits skin; not on deep cuts (Bell)', 106),
    ('skin-herb-selection', 'cuts', 'Melissa officinalis', NULL, 'Tier 1 nervine; lead herb in the wound formula to drink (Bell)', 107),
    ('skin-herb-selection', 'deep_wound', 'Thymus vulgaris', 'leaf', 'Strong antibacterial (Bell)', 101),
    ('skin-herb-selection', 'deep_wound', 'Origanum vulgare', NULL, 'Strong antibacterial (Bell)', 102),
    ('skin-herb-selection', 'deep_wound', 'Salvia officinalis', NULL, 'Strong antibacterial (Bell)', 103),
    ('skin-herb-selection', 'bruises_scars', 'Arnica montana', NULL, 'Topical only, never as a tincture; use sparingly (Bell)', 101),
    ('skin-herb-selection', 'skin_dry', 'Rosa spp.', 'petal', 'Soothing petal tea or rinse (Bell)', 101),
    ('skin-herb-selection', 'skin_dry', 'Avena sativa', 'straw', 'Oat lotion for dry, itchy skin (Bell)', 102),
    ('skin-herb-selection', 'skin_dry', 'Passiflora incarnata', NULL, 'Tier 1 nervine; dry skin formula (Bell)', 103),
    ('skin-herb-selection', 'skin_dry', 'Melissa officinalis', NULL, 'Tier 1 nervine (Bell)', 104),
    ('skin-herb-selection', 'itchy_rash', 'Impatiens capensis', 'aerial parts', 'Jewelweed: juicy stalk on itchy skin (Bell)', 101),
    -- menstrual
    ('menstrual-herb-selection', 'pms_fluid', 'Dioscorea villosa', NULL, 'Lead herb, premenstrual gas and bloating (Bell)', 101),
    ('menstrual-herb-selection', 'pms_fluid', 'Matricaria recutita', NULL, 'Premenstrual gas formula (Bell)', 102),
    ('menstrual-herb-selection', 'pms_fluid', 'Trigonella foenum-graecum', 'seed', 'Premenstrual gas formula (Bell)', 103),
    ('menstrual-herb-selection', 'pelvic_pain', 'Viburnum opulus', NULL, 'Cramp bark: tier 2 (Bell)', 1),
    ('menstrual-herb-selection', 'pelvic_pain', 'Angelica sinensis', NULL, 'Dong quai: tier 2 for pelvic congestion and cramps (Bell)', 2),
    ('menstrual-herb-selection', 'pelvic_pain', 'Corydalis yanhusuo', 'tuber', 'Pelvic pain that prevents sleep (Bell)', 3),
    ('menstrual-herb-selection', 'pelvic_pain', 'Dioscorea villosa', NULL, 'Wild yam: pelvic congestion (Bell)', 4),
    ('menstrual-herb-selection', 'pelvic_pain', 'Actaea racemosa', NULL, 'Black cohosh: analgesic, antispasmodic; UpS at-risk (Bell)', 5),
    ('menstrual-herb-selection', 'pelvic_pain', 'Zingiber officinale', 'rhizome', 'Internally or topically (Bell)', 6),
    ('menstrual-herb-selection', 'pelvic_pain', 'Rubus idaeus', 'leaf', 'Raspberry leaf: pelvic congestion, fibroids (Bell)', 7),
    ('menstrual-herb-selection', 'pelvic_pain', 'Curcuma longa', NULL, 'Antispasmodic, anti-inflammatory (Bell)', 8),
    ('menstrual-herb-selection', 'pelvic_pain', 'Leonurus cardiaca', NULL, 'Tier 1 or 3; lead herb in the formula (Bell)', 9),
    ('menstrual-herb-selection', 'pelvic_pain', 'Matricaria recutita', NULL, 'Excellent tier 1 tonic (Bell)', 10),
    ('menstrual-herb-selection', 'fertility', 'Vitex agnus-castus', 'fruit', 'Chaste tree: tier 2; balances the pituitary (Bell)', 1),
    ('menstrual-herb-selection', 'fertility', 'Actaea racemosa', NULL, 'Black cohosh: tier 2 for anovulation; UpS at-risk (Bell)', 2),
    ('menstrual-herb-selection', 'fertility', 'Trifolium pratense', 'flower', 'Red clover: estrogenic precursor (Bell)', 3),
    ('menstrual-herb-selection', 'fertility', 'Withania somnifera', NULL, 'Pituitary tonic and adaptogen; a base for conception (Bell)', 4),
    ('menstrual-herb-selection', 'fertility', 'Leonurus cardiaca', NULL, 'Lead herb for anovulation; stop once pregnant (Bell)', 5),
    ('menstrual-herb-selection', 'fertility', 'Urtica dioica', 'leaf', 'Mineral-rich (Bell)', 6),
    ('menstrual-herb-selection', 'fertility', 'Passiflora incarnata', NULL, 'Nervine; infertility formula (Bell)', 7),
    ('menstrual-herb-selection', 'fertility', 'Avena sativa', 'milky oats', 'Nervine tonic (Bell)', 8),
    ('menstrual-herb-selection', 'birth_contractions', 'Zingiber officinale', 'rhizome', 'Substitute for the UpS-listed uterine stimulants (Bell)', 1),
    ('menstrual-herb-selection', 'birth_contractions', 'Mentha piperita', NULL, 'Substitute for the UpS-listed uterine stimulants (Bell)', 2),
    ('menstrual-herb-selection', 'birth_labia', 'Malva sylvestris', NULL, 'Mallow-infused oil (Bell)', 1),
    ('menstrual-herb-selection', 'birth_labia', 'Calendula officinalis', NULL, 'Calendula-infused oil (Bell)', 2),
    ('menstrual-herb-selection', 'birth_labia', 'Trifolium pratense', 'flower', 'Red clover-infused oil (Bell)', 3),
    ('menstrual-herb-selection', 'birth_labia', 'Plantago major', NULL, 'Plantain-infused oil (Bell)', 4),
    ('menstrual-herb-selection', 'birth_labia', 'Oenothera biennis', NULL, 'Evening primrose oil, fresh or from a capsule (Bell)', 5),
    ('menstrual-herb-selection', 'birth_transition', 'Scutellaria lateriflora', 'aerial parts', 'Balances without sedating (Bell)', 1),
    ('menstrual-herb-selection', 'birth_transition', 'Actaea racemosa', NULL, 'Balances without sedating; UpS at-risk (Bell)', 2),
    ('menstrual-herb-selection', 'birth_transition', 'Passiflora incarnata', NULL, 'Balances without sedating (Bell)', 3),
    ('menstrual-herb-selection', 'birth_transition', 'Leonurus cardiaca', NULL, 'Balances without sedating (Bell)', 4),
    ('menstrual-herb-selection', 'birth_transition', 'Humulus lupulus', NULL, 'Hops: more sedative (Bell)', 5),
    ('menstrual-herb-selection', 'birth_transition', 'Valeriana officinalis', 'root', 'More sedative (Bell)', 6),
    ('menstrual-herb-selection', 'drying_milk', 'Salvia officinalis', NULL, 'Astringent; inhibits prolactin (Bell)', 1),
    ('menstrual-herb-selection', 'drying_milk', 'Achillea millefolium', NULL, 'Astringent (Bell)', 2),
    ('menstrual-herb-selection', 'drying_milk', 'Rubus idaeus', 'leaf', 'Milder astringent (Bell)', 3),
    -- musculoskeletal
    ('musculoskeletal-herb-selection', 'osteoarthritis', 'Avena sativa', 'straw', 'Tier 1; lead herb in the arthritis formula (Bell)', 101),
    ('musculoskeletal-herb-selection', 'osteoarthritis', 'Verbena officinalis', NULL, 'Vervain: tier 1 tonic (Bell)', 102),
    ('musculoskeletal-herb-selection', 'osteoarthritis', 'Curcuma longa', NULL, 'Internal anti-inflammatory (Bell)', 103),
    ('musculoskeletal-herb-selection', 'osteoarthritis', 'Viburnum opulus', NULL, 'Cramp bark: in the arthritis formula (Bell)', 104),
    ('musculoskeletal-herb-selection', 'osteoarthritis', 'Arnica montana', NULL, 'Topical or homeopathic only (Bell)', 105),
    ('musculoskeletal-herb-selection', 'osteoarthritis', 'Zingiber officinale', 'rhizome', 'Warming topical (Bell)', 106),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Valeriana officinalis', 'root', 'Sedative for stress that tightens muscles (Bell)', 1),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Piscidia spp.', 'Root bark', 'Jamaican dogwood: strong; nausea and dizziness possible (Bell)', 2),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Scutellaria lateriflora', 'aerial parts', 'Lead herb in a formula to drink (Bell)', 3),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Matricaria recutita', NULL, 'Lead herb in a formula to drink (Bell)', 4),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Humulus lupulus', NULL, 'Hops (Bell)', 5),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Salix spp.', NULL, 'Willow: anodyne (Bell)', 6),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Filipendula ulmaria', NULL, 'Meadowsweet: anodyne (Bell)', 7),
    ('musculoskeletal-herb-selection', 'arthritis_insomnia', 'Lavandula spp.', 'flower', 'Lead herb in the topical liniment (Bell)', 8),
    ('musculoskeletal-herb-selection', 'growing_bones', 'Equisetum arvense', NULL, 'Horsetail: silica, calcium, magnesium (Bell)', 1),
    ('musculoskeletal-herb-selection', 'growing_bones', 'Avena sativa', 'milky oats', 'Calcium, magnesium, silica (Bell)', 2),
    ('musculoskeletal-herb-selection', 'growing_bones', 'Medicago sativa', NULL, 'Alfalfa: bone support formula (Bell)', 3),
    ('musculoskeletal-herb-selection', 'growing_bones', 'Urtica dioica', 'leaf', 'Mineral-rich (Bell)', 4),
    ('musculoskeletal-herb-selection', 'growing_bones', 'Rubus idaeus', 'leaf', 'In the mineral infusion (Bell)', 5),
    ('musculoskeletal-herb-selection', 'growing_bones', 'Foeniculum vulgare', 'seed', 'In the mineral infusion and snack (Bell)', 6),
    -- men's health
    ('mens-health-herb-selection', 'ed_circ', 'Allium sativum', NULL, 'Cardiotonic (Bell)', 101),
    ('mens-health-herb-selection', 'ed_circ', 'Mentha piperita', NULL, 'Vasodilator (Bell)', 102),
    ('mens-health-herb-selection', 'ed_circ', 'Zingiber officinale', 'rhizome', 'Vasodilator; hot tea or cordial when needed (Bell)', 103),
    ('mens-health-herb-selection', 'ed_circ', 'Centella asiatica', 'aerial parts', 'Vasodilator (Bell)', 104),
    ('mens-health-herb-selection', 'ed_desire', 'Aralia nudicaulis', 'root', 'Wild sarsaparilla: warming, uplifting (Bell)', 101),
    ('mens-health-herb-selection', 'ed_desire', 'Eleutherococcus senticosus', NULL, 'Adaptogen; lead herb in the formula (Bell)', 102),
    ('mens-health-herb-selection', 'ed_anxiety', 'Avena sativa', 'straw', 'Nervine tonic (Bell)', 101),
    ('mens-health-herb-selection', 'ed_anxiety', 'Melissa officinalis', NULL, 'Nervine tonic (Bell)', 102),
    ('mens-health-herb-selection', 'vitality', 'Aralia nudicaulis', 'root', 'Wild sarsaparilla: yang energy, no caffeine (Bell)', 1),
    ('mens-health-herb-selection', 'vitality', 'Panax ginseng', NULL, 'Sustained energy (Bell)', 2),
    ('mens-health-herb-selection', 'vitality', 'Zingiber officinale', 'rhizome', 'Warming (Bell)', 3),
    ('mens-health-herb-selection', 'vitality', 'Allium sativum', NULL, 'Warming (Bell)', 4),
    ('mens-health-herb-selection', 'vitality', 'Capsicum annuum', NULL, 'Warming (Bell)', 5),
    ('mens-health-herb-selection', 'vitality', 'Turnera diffusa', 'leaf', 'Damiana (Bell)', 6),
    ('mens-health-herb-selection', 'vitality', 'Achillea millefolium', NULL, 'Yarrow (Bell)', 7),
    ('mens-health-herb-selection', 'vitality', 'Mentha piperita', NULL, 'Peppermint (Bell)', 8),
    ('mens-health-herb-selection', 'vitality', 'Camellia sinensis', NULL, 'Black tea (Bell)', 9),
    ('mens-health-herb-selection', 'hair_loss', 'Urtica dioica', 'leaf', 'Top micronutrient herb (Bell)', 1),
    ('mens-health-herb-selection', 'hair_loss', 'Ginkgo biloba', NULL, 'Cerebral tonic (Bell)', 2),
    ('mens-health-herb-selection', 'hair_loss', 'Centella asiatica', 'aerial parts', 'Cerebral tonic (Bell)', 3),
    ('mens-health-herb-selection', 'hair_loss', 'Zingiber officinale', 'rhizome', 'Vasodilator (Bell)', 4),
    ('mens-health-herb-selection', 'hair_loss', 'Crataegus spp.', 'berry', 'Vasodilator (Bell)', 5),
    ('mens-health-herb-selection', 'hair_loss', 'Rosmarinus officinalis', 'leaf', 'Antimicrobial scalp rinse (Bell)', 6)
  ) AS v(slug, nk, latin, part, note, ord)
  JOIN herbal.flowcharts fc ON fc.slug = v.slug
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = fc.id AND n.node_key = v.nk
  ON CONFLICT (node_id, herb_id) DO NOTHING;

  -- ===================================================================
  -- 6. Birth safety callout (menstrual section G)
  -- ===================================================================
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  SELECT fc.id, 'G', 'warning', 'Herbs at birth',
$b$- Stimulating herbs are avoided all through pregnancy and used only at the onset of labor, with a midwife or another qualified attendant (Bell)
- The traditional uterine stimulants (false unicorn, blue cohosh, black cohosh) are on the United Plant Savers lists, and the app has no safety notes for blue cohosh or false unicorn: they appear in text only. The book's substitutes are ginger and peppermint (Bell)
- Motherwort is stopped as soon as pregnancy begins (Bell)$b$, 10
  FROM herbal.flowcharts fc WHERE fc.slug = 'menstrual-herb-selection'
  ON CONFLICT (flowchart_id, section, title) DO UPDATE SET body = EXCLUDED.body;

  -- ===================================================================
  -- 7. Sources row on every chart that gained (Bell) text
  -- ===================================================================
  UPDATE herbal.flowchart_sections s
  SET table_data = jsonb_set(s.table_data, '{rows}', (s.table_data -> 'rows') ||
        '[{"cells": ["Bell", "Holly Bellebuono, An Herbalist''s Guide to Formulary (2017): tier herbs, notes, and formulas from the app''s disorder pages"]}]'::jsonb)
  FROM herbal.flowcharts fc
  WHERE s.flowchart_id = fc.id AND s.slug = 'sources'
    AND fc.slug IN ('cardiovascular-herb-selection', 'nervous-herb-selection', 'digestive-herb-selection',
                    'immune-herb-selection', 'skin-herb-selection', 'menstrual-herb-selection',
                    'musculoskeletal-herb-selection', 'mens-health-herb-selection', 'urinary-herb-selection',
                    'endocrine-herb-selection')
    AND NOT (s.table_data -> 'rows') @> '[{"cells": ["Bell"]}]'::jsonb;

  -- ===================================================================
  -- 8. Herb terms: each dictionary term is linked in a chart only when it appears (whole word) in that
  --    chart's (Bell) text. Terms the chart already maps are left alone.
  -- ===================================================================
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT fc.id, herbal.flowchart_herb_id(d.latin, d.part), d.term
  FROM (VALUES
    ('butcher''s broom', 'Ruscus aculeatus', 'rhizome'), ('scotch broom', 'Cytisus scoparius', NULL::text),
    ('horse chestnut', 'Aesculus hippocastanum', NULL), ('cranesbill', 'Geranium maculatum', NULL),
    ('yarrow', 'Achillea millefolium', NULL), ('oatstraw', 'Avena sativa', 'straw'), ('milky oats', 'Avena sativa', 'milky oats'),
    ('motherwort', 'Leonurus cardiaca', NULL), ('peppermint', 'Mentha piperita', NULL), ('cayenne', 'Capsicum annuum', NULL),
    ('ginger', 'Zingiber officinale', 'rhizome'), ('cinnamon', 'Cinnamomum spp.', NULL), ('cardamom', 'Elettaria cardamomum', 'fruit'),
    ('hawthorn', 'Crataegus spp.', 'berry'), ('garlic', 'Allium sativum', NULL), ('wild sarsaparilla', 'Aralia nudicaulis', 'root'),
    ('prickly ash', 'Zanthoxylum americanum', NULL), ('linden', 'Tilia platyphyllos', 'leaf & flower'),
    ('spearmint', 'Mentha spicata', 'Aerial parts'), ('rose', 'Rosa spp.', 'petal'), ('nettle', 'Urtica dioica', 'leaf'),
    ('ginkgo', 'Ginkgo biloba', NULL), ('khella', 'Ammi visnaga', NULL), ('night-blooming cereus', 'Selenicereus grandiflorus', 'stem'),
    ('lemon balm', 'Melissa officinalis', NULL), ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('schisandra', 'Schisandra chinensis', 'berry'), ('rosemary', 'Rosmarinus officinalis', 'leaf'), ('cacao', 'Theobroma cacao', 'seed'),
    ('eleuthero', 'Eleutherococcus senticosus', NULL), ('ashwagandha', 'Withania somnifera', NULL), ('vervain', 'Verbena officinalis', NULL),
    ('turmeric', 'Curcuma longa', NULL), ('bacopa', 'Bacopa monnieri', NULL), ('rhodiola', 'Rhodiola rosea', NULL),
    ('cubeb', 'Piper cubeba', 'fruit'), ('bitter melon', 'Momordica charantia', NULL), ('ginseng', 'Panax ginseng', NULL),
    ('coptis', 'Rhizoma Coptidis Chinensis', NULL), ('Oregon grape', 'Mahonia aquifolium', 'root'), ('goldenseal', 'Hydrastis canadensis', NULL),
    ('periwinkle', 'Vinca minor', 'aerial parts'), ('black pepper', 'Piper nigrum', NULL), ('velvet bean', 'Mucuna pruriens', NULL),
    ('griffonia', 'Griffonia simplicifolia', 'seed'), ('corydalis', 'Corydalis yanhusuo', 'tuber'), ('astragalus', 'Astragalus membranaceus', NULL),
    ('codonopsis', 'Codonopsis pilosula', NULL), ('St. John''s wort', 'Hypericum perforatum', 'flowering tops'),
    ('lemon verbena', 'Aloysia citrodora', 'leaf'), ('lemon', 'Citrus limon', NULL), ('borage', 'Borago officinalis', NULL),
    ('violet', 'Viola odorata', NULL), ('mullein', 'Verbascum thapsus', 'leaf'), ('basil', 'Ocimum basilicum', NULL),
    ('tulsi', 'Ocimum sanctum', 'aerial parts'), ('lemongrass', 'Cymbopogon citratus', 'Aerial parts'),
    ('skullcap', 'Scutellaria lateriflora', 'aerial parts'), ('chamomile', 'Matricaria recutita', NULL),
    ('fennel', 'Foeniculum vulgare', 'seed'), ('fenugreek', 'Trigonella foenum-graecum', 'seed'), ('licorice', 'Glycyrrhiza glabra', 'root'),
    ('dill', 'Anethum graveolens', NULL), ('sage', 'Salvia officinalis', NULL), ('thyme', 'Thymus vulgaris', 'leaf'),
    ('hops', 'Humulus lupulus', NULL), ('angelica', 'Angelica archangelica', NULL), ('pennyroyal', 'Mentha pulegium', NULL),
    ('wintergreen', 'Gaultheria procumbens', NULL), ('oregano', 'Origanum vulgare', NULL), ('wild yam', 'Dioscorea villosa', NULL),
    ('valerian', 'Valeriana officinalis', 'root'), ('cramp bark', 'Viburnum opulus', NULL), ('aloe', 'Aloe vera', NULL),
    ('boswellia', 'Boswellia sacra', NULL), ('frankincense', 'Boswellia sacra', NULL), ('cat''s claw', 'Uncaria tomentosa', 'bark'),
    ('marshmallow root', 'Althaea officinalis', 'root'), ('marshmallow', 'Althaea officinalis', 'root'), ('plantain', 'Plantago major', NULL),
    ('slippery elm', 'Ulmus rubra', NULL), ('witch hazel', 'Hamamelis virginiana', NULL), ('wormwood', 'Artemisia absinthium', NULL),
    ('mugwort', 'Artemisia vulgaris', NULL), ('black walnut', 'Juglans nigra', NULL), ('rue', 'Ruta graveolens', NULL),
    ('echinacea', 'Echinacea angustifolia', NULL), ('Chinese skullcap', 'Scutellaria baicalensis', NULL),
    ('juniper', 'Juniperus communis', NULL), ('eucalyptus', 'Eucalyptus spp.', NULL), ('saw palmetto', 'Serenoa repens', 'berry'),
    ('bladderwrack', 'Fucus vesiculosus', 'thallus'), ('poke root', 'Phytolacca americana', NULL), ('elder', 'Sambucus nigra', 'flower'),
    ('elderflower', 'Sambucus nigra', 'flower'), ('elderberry', 'Sambucus nigra', 'berry'), ('red clover', 'Trifolium pratense', 'flower'),
    ('horseradish', 'Armoracia rusticana', NULL), ('feverfew', 'Tanacetum parthenium', NULL),
    ('andrographis', 'Andrographis paniculata', NULL), ('Japanese knotweed', 'Reynoutria japonica', 'Root'),
    ('spilanthes', 'Acmella oleracea', 'Aerial parts'), ('stephania', 'Radix Stephaniae Tetrandrae', NULL),
    ('boneset', 'Eupatorium perfoliatum', NULL), ('pau d''arco', 'Tabebuia impetiginosa', NULL),
    ('calendula', 'Calendula officinalis', NULL), ('tea tree', 'Melaleuca spp.', NULL), ('mallow', 'Malva sylvestris', NULL),
    ('lavender', 'Lavandula spp.', 'flower'), ('chickweed', 'Stellaria media', NULL), ('comfrey leaf', 'Symphytum officinale', 'leaf'),
    ('willow', 'Salix spp.', NULL), ('meadowsweet', 'Filipendula ulmaria', NULL), ('shepherd''s purse', 'Capsella bursa-pastoris', NULL),
    ('goldenrod', 'Solidago virgaurea', NULL), ('oak', 'Quercus spp.', NULL), ('catnip', 'Nepeta cataria', 'aerial parts'),
    ('passionflower', 'Passiflora incarnata', NULL), ('clove', 'Syzygium aromaticum', NULL), ('arnica', 'Arnica montana', NULL),
    ('burdock', 'Arctium lappa', NULL), ('milk thistle', 'Silybum marianum', 'seed'), ('gentian', 'Gentiana lutea', 'root'),
    ('jewelweed', 'Impatiens capensis', 'aerial parts'), ('dong quai', 'Angelica sinensis', NULL), ('black cohosh', 'Actaea racemosa', NULL),
    ('raspberry leaf', 'Rubus idaeus', 'leaf'), ('raspberry', 'Rubus idaeus', 'leaf'), ('chaste tree', 'Vitex agnus-castus', 'fruit'),
    ('chasteberry', 'Vitex agnus-castus', 'fruit'), ('bugleweed', 'Lycopus spp.', NULL), ('alfalfa', 'Medicago sativa', NULL),
    ('damiana', 'Turnera diffusa', 'leaf'), ('false unicorn', 'Chamaelirium luteum', 'root'),
    ('blue cohosh', 'Caulophyllum thalictroides', NULL), ('evening primrose', 'Oenothera biennis', NULL),
    ('Jamaican dogwood', 'Piscidia spp.', 'Root bark'), ('lobelia', 'Lobelia inflata', NULL), ('Scots pine', 'Pinus sylvestris', NULL),
    ('black mustard', 'Brassica nigra', NULL), ('mustard', 'Brassica spp.', NULL), ('horsetail', 'Equisetum arvense', NULL),
    ('devil''s claw', 'Harpagophytum procumbens', NULL), ('dandelion', 'Taraxacum officinale', 'root'), ('black tea', 'Camellia sinensis', NULL)
  ) AS d(term, latin, part)
  CROSS JOIN herbal.flowcharts fc
  WHERE EXISTS (
          SELECT 1 FROM herbal.flowchart_nodes n
          WHERE n.flowchart_id = fc.id AND n.body LIKE '%(Bell%'
            AND n.body ~* ('\m' || regexp_replace(d.term, '\.', '\\.', 'g') || '\M'))
     OR EXISTS (
          SELECT 1 FROM herbal.flowchart_callouts c
          WHERE c.flowchart_id = fc.id AND c.body LIKE '%(Bell)%'
            AND c.body ~* ('\m' || regexp_replace(d.term, '\.', '\\.', 'g') || '\M'))
  ON CONFLICT (flowchart_id, term) DO NOTHING;

  -- ===================================================================
  -- 9. Validate every touched chart, then re-sync the intake follow-ups
  -- ===================================================================
  FOREACH v_slug IN ARRAY ARRAY['cardiovascular-herb-selection', 'nervous-herb-selection', 'digestive-herb-selection',
                                'immune-herb-selection', 'skin-herb-selection', 'menstrual-herb-selection',
                                'musculoskeletal-herb-selection', 'mens-health-herb-selection', 'urinary-herb-selection',
                                'endocrine-herb-selection'] LOOP
    PERFORM herbal.validate_flowchart(v_slug);
  END LOOP;

  PERFORM herbal.sync_intake_followups();
  PERFORM herbal.validate_intake();
  RAISE NOTICE '571: flowcharts synced with the Bellebuono disorders';
END $$;
