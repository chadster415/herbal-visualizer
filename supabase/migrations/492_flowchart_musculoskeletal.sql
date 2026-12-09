-- 492: Musculoskeletal Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on muscles, joints, bones, and nerves (mainly C40 Musculoskeletal I-II,
--     C66 Musculoskeletal III, C36 Constitution, C17 Herbal Oils, C68 Integumentary III)
--   - Musculoskeletal disorders: Overall, Myalgia, Osteoarthritis, Rheumatoid Arthritis,
--     Osteoporosis, Gout, Bursitis and Tendonitis, Restless Legs, Lumbago, Sciatica
--     (notes, specific remedies, prescriptions)
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added. Sassafras and skunk cabbage appear only inside the BHC
-- liniments; comfrey is topical only. See the review notes.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'musculoskeletal-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Musculoskeletal Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Musculoskeletal System materials',
    'A draft built from everything the app holds about muscles, joints, bones, and nerves: class note snippets (mainly Musculoskeletal I-III) and the Musculoskeletal disorder entries. Tags like (C40) or (BHC MSK) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main complaint. Pair internal medicine with external treatment (liniments, oils, poultices), and look at the whole system: digestion, stress, and circulation all feed musculoskeletal pain (BHC MSK). For chronic pictures, also walk the Muscle Terrain branch.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Complaint"},
      {"key": "A",      "label": "A. Joints and Arthritis"},
      {"key": "B",      "label": "B. Muscle Pain and Tension"},
      {"key": "C",      "label": "C. Injuries"},
      {"key": "D",      "label": "D. Nerve Pain"},
      {"key": "E",      "label": "E. Bones"},
      {"key": "F",      "label": "F. Muscle Terrain"}
    ]'::jsonb,
    '{
      "stop": "Caution",
      "neutral": "General",
      "heat": "Joints and arthritis",
      "stuck": "Muscle pain and tension",
      "damp": "Injuries",
      "rhythm": "Nerve pain",
      "cold": "Bones",
      "empty_heat": "Muscle terrain"
    }'::jsonb,
    80
  )
  RETURNING id INTO v_fc;

  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC MSK'::text,
     'Read the cautions below before choosing herbs, especially external treatments.'::text, 10),
    ('complaint', 'question', 'start', 'neutral', 'What is the main complaint?', NULL, NULL, 20),

    -- A. Joints
    ('joints_q', 'question', 'A', 'heat', 'What kind of joint problem?', NULL, NULL, 100),
    ('osteoarthritis', 'pattern', 'A', 'heat', 'Osteoarthritis: Wear and Tear', 'BHC MSK, C17, C40',
     '- Cartilage frays and wears so bone rubs on bone: pain, swelling, lost motion, usually in fingers, thumbs, neck, lower back, knees, hips (BHC MSK)
- Formula: bogbean 2, meadowsweet 1.5, black cohosh 1, prickly ash 1, celery seed 1, angelica 1, yarrow 1; up to 5 ml 3x/day. Add marshmallow if bogbean irritates the stomach (BHC MSK)
- Exercise is essential: strength training with bands, plus aerobic exercise (BHC MSK)
- Willow works best for arthritis as a decoction (C40)', 110),
    ('rheumatoid', 'pattern', 'A', 'heat', 'Rheumatoid Arthritis: Autoimmune, Symmetrical', 'BHC MSK, C40',
     '- Inflammation of the joint lining, usually symmetrical (both hands, both knees); every system may need tonic support (BHC MSK)
- Formula: bogbean 2, meadowsweet 1.5, wild yam 1.5, guaiacum 1, valerian 1, black cohosh 1, celery seed 1, angelica 1, yarrow 1, St. John''s wort 1; up to 5 ml 3x/day (BHC MSK)
- Anxiety and depression are major aggravators: add nervines (BHC MSK)
- C40 protocol: alteratives and hepatics for waste elimination, lymphatics, a diuretic to drain synovial fluid, digestive bitters, antioxidants to buffer oxidative waste, nervines, and immune modulation (C40)
- **No hot spice externals (cayenne, mustard, ginger) in rheumatoid arthritis** (BHC MSK)', 120),
    ('gout', 'pattern', 'A', 'heat', 'Gout', 'BHC MSK, P&P',
     '- Uric acid crystals in the joint, most often the big toe; worse with high-purine foods, meat, and rapid weight loss (BHC MSK)
- Formula: gravel root 2, couch grass 2, celery seed 2, guaiacum 1; up to 5 ml 3x/day, plus strong nettle infusion often (BHC MSK)
- Cherries, hawthorn berries, and dark berries lower uric acid (BHC MSK)
- Gravel root contains pyrrolizidine alkaloids: short term only, not in pregnancy (herb profile)', 130),

    -- B. Muscles
    ('muscles_q', 'question', 'B', 'stuck', 'What is the muscle picture?', 'BHC MSK',
     '- Muscle aches are also early signs of infections and autoimmune conditions: a vague ache may need a closer look (BHC MSK)', 200),
    ('muscle_tension', 'pattern', 'B', 'stuck', 'Tight, Tense Muscles', 'C17, C27, C36, C40, C68',
     '- Acute muscle tension formula: pedicularis, black cohosh, ginger (C68)
- Pedicularis for teeth grinding and jaw tension: higher dose to unwind, then taper (C17, C68)
- Black cohosh is specific for back tension: maximum 25 drops per dose, as higher doses can cause headaches (C68)
- Long-standing stress holds muscles tight enough to make joints grind (BHC MSK)', 210),
    ('myalgia', 'pattern', 'B', 'stuck', 'Aches, Myalgia, Fibromyalgia', 'BHC MSK, C66',
     '- Fibromyalgia: pain, stiffness, and tender points in muscles and tendons of the neck, spine, shoulders, hips (BHC MSK)
- Formula: willow 2, angelica 1, nettle 1; up to 5 ml 3x/day: salicylate anti-inflammatories, digestive support, alterative action (BHC MSK)
- Add digestive tonics with a history of digestive problems, cardiovascular tonics with hypertension (BHC MSK)
- Fibromyalgia and autoimmune connective tissue: gotu kola, low-dose black cohosh, calendula, gentle lymphatics (cleavers, violet), reishi in soups (C66)', 220),
    ('cramps_rls', 'pattern', 'B', 'stuck', 'Cramps, Spasms, Restless Legs', 'BHC MSK, C1, C27, C40',
     '- Restless legs: caffeine aggravates it; linked to iron or folic acid deficiency (BHC MSK)
- Antispasmodic rub: lobelia and cramp bark tinctures, rubbed into painful muscles (BHC MSK)', 230),

    -- C. Injuries
    ('injury_q', 'question', 'C', 'damp', 'What kind of injury?', NULL, NULL, 300),
    ('sprains', 'pattern', 'C', 'damp', 'Sprains, Strains, Bruises', 'BHC MSK, C2, C17, C68, P&P',
     '- Arnica oil for strains, sprains, bruises; arnica with frankincense as a salve for joint inflammation (C17, C68)
- Comfrey externally for bruised, damaged joints and muscles (P&P)', 310),
    ('tendons', 'pattern', 'C', 'damp', 'Bursitis and Tendonitis', 'BHC MSK, C40',
     '- Overuse and repetitive stress; when acute, use a compress or stimulating liniment on the area. Untreated chronic bursitis can calcify and limit motion (BHC MSK)
- Formula: willow 2, cramp bark 2, celery seed 2, prickly ash 1; up to 5 ml 3x/day, plus the antispasmodic rub (BHC MSK)
- Solomon''s seal acts on collagen and cartilage; nourishes tendons and ligaments (C40)', 320),
    ('fractures', 'pattern', 'C', 'damp', 'Fractures and Connective Tissue Repair', 'C27, C40, P&P',
     '- Solomon''s seal "loosens what''s too tight and tightens what''s too loose"; prevents and removes swelling on bone after injury (C27, C40)', 330),

    -- D. Nerve pain
    ('nerve_q', 'question', 'D', 'rhythm', 'Where is the nerve pain?', NULL, NULL, 400),
    ('sciatica', 'pattern', 'D', 'rhythm', 'Sciatica and Low Back Pain', 'BHC MSK, C40, P&P',
     '- Mustard poultice for acute local pain, sciatica, and gout: powdered mustard seed in warm water, spread on brown paper (BHC MSK)', 410),
    ('neuritis', 'pattern', 'D', 'rhythm', 'Neuritis: Numbness, Tingling', 'C17', NULL, 420),
    ('neuralgia', 'pattern', 'D', 'rhythm', 'Neuralgia and Smooth Muscle Pain', 'C40, P&P', NULL, 430),

    -- E. Bones
    ('bones_q', 'question', 'E', 'cold', 'Bone health', 'BHC MSK',
     '- Bone mass peaks around 35, then loses calcium faster than it rebuilds; kidney disease, Cushing''s, and hyperthyroidism also impair calcium absorption (BHC MSK)
- Prevention: calcium, vitamin D, magnesium, phytoestrogens, and weight-bearing exercise 3 times a week; avoid high-phosphorus foods (BHC MSK)', 500),
    ('osteoporosis', 'pattern', 'E', 'cold', 'Osteoporosis and Bone Density', 'BHC MSK, C40, C68',
     '- Formula: chasteberry 2, horsetail 1, oat 1, nettle 1; up to 5 ml 3x/day. Hormonal normalizers help if started early (BHC MSK)
- Nourishing tea for bone density: nettle 3, oat straw 3, horsetail 2, red clover 1, lemongrass 1; long overnight infusion (C68)', 510),

    -- F. Terrain
    ('terrain_q', 'question', 'F', 'empty_heat', 'Tight and overworked, or weak and under-supplied?', 'C36', NULL, 600),
    ('msk_excess', 'pattern', 'F', 'empty_heat', 'Musculoskeletal Excess', 'C36',
     '- Relax the muscles and disperse blood from the musculature into the viscera; cool the sympathetic stress response (C36)', 610),
    ('msk_deficient', 'pattern', 'F', 'empty_heat', 'Musculoskeletal Deficiency', 'C36',
     '- Stimulate blood flow and the sympathetic response (C36)', 620)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'complaint', 'Checked, continue', NULL::text, 'solid', 1),
    ('complaint', 'joints_q', 'Joint pain or arthritis', NULL, 'solid', 1),
    ('complaint', 'muscles_q', 'Muscle pain or tension', NULL, 'solid', 2),
    ('complaint', 'injury_q', 'An injury', 'Sprain, bruise, tendon, fracture', 'solid', 3),
    ('complaint', 'nerve_q', 'Nerve pain', 'Shooting, burning, tingling pain', 'solid', 4),
    ('complaint', 'bones_q', 'Bones', 'Bone density, osteoporosis', 'solid', 5),
    ('complaint', 'terrain_q', 'The underlying terrain', NULL, 'solid', 6),

    ('joints_q', 'osteoarthritis', 'Wear and tear', 'Stiff, aching, worse with use; fingers, knees, hips', 'solid', 1),
    ('joints_q', 'rheumatoid', 'Inflammatory, symmetrical', 'Hot, swollen joints on both sides; autoimmune', 'solid', 2),
    ('joints_q', 'gout', 'Gout', 'Sudden, very painful joint, often the big toe', 'solid', 3),

    ('muscles_q', 'muscle_tension', 'Tight, tense', 'Back, neck, jaw tension; stress held in the body', 'solid', 1),
    ('muscles_q', 'myalgia', 'Aching all over', 'Diffuse aches, tender points, fibromyalgia', 'solid', 2),
    ('muscles_q', 'cramps_rls', 'Cramps, spasms, restless legs', NULL, 'solid', 3),

    ('injury_q', 'sprains', 'Sprain, strain, bruise', NULL, 'solid', 1),
    ('injury_q', 'tendons', 'Bursitis or tendonitis', 'Overuse, repetitive strain', 'solid', 2),
    ('injury_q', 'fractures', 'Fracture or ligament repair', NULL, 'solid', 3),

    ('nerve_q', 'sciatica', 'Sciatica, low back', 'Pain down the leg; lumbago', 'solid', 1),
    ('nerve_q', 'neuritis', 'Numbness, tingling', 'Peripheral nerve inflammation', 'solid', 2),
    ('nerve_q', 'neuralgia', 'Neuralgia, phantom or smooth muscle pain', NULL, 'solid', 3),

    ('bones_q', 'osteoporosis', 'Bone density', NULL, 'solid', 1),

    ('terrain_q', 'msk_excess', 'Tight, overworked', 'Tension, spasm, stress response', 'solid', 1),
    ('terrain_q', 'msk_deficient', 'Weak, under-supplied', 'Poor circulation, low tone', 'solid', 2),

    ('rheumatoid', 'myalgia', 'Connective tissue', NULL, 'dashed', 1),
    ('muscle_tension', 'msk_excess', 'Terrain', NULL, 'dashed', 1),
    ('tendons', 'fractures', 'Tissue repair', NULL, 'dashed', 1),
    ('sciatica', 'muscle_tension', 'Back tension', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('osteoarthritis', 'Menyanthes trifoliata', NULL::text, 'Bogbean: near-specific; can irritate the stomach (BHC MSK)'::text, 1),
    ('osteoarthritis', 'Harpagophytum procumbens', NULL, 'Devil''s claw: near-specific (BHC MSK)', 2),
    ('osteoarthritis', 'Filipendula ulmaria', NULL, 'Salicylate anti-inflammatory (BHC MSK, C2)', 3),
    ('osteoarthritis', 'Salix spp.', NULL, 'Willow: best as a decoction for arthritis (C40)', 4),
    ('osteoarthritis', 'Urtica dioica', 'leaf', 'Traditional European remedy (BHC MSK)', 5),
    ('osteoarthritis', 'Zanthoxylum americanum', NULL, 'Prickly ash: chronic rheumatic conditions (BHC MSK, P&P)', 6),
    ('osteoarthritis', 'Apium graveolens', NULL, 'Celery seed: in the formula (BHC MSK)', 7),
    ('osteoarthritis', 'Pinus spp.', 'Needles', 'Pine oil for arthritic joints (C17)', 8),
    ('osteoarthritis', 'Rosmarinus officinalis', NULL, 'Rosemary oil increases blood flow (C17)', 9),

    ('rheumatoid', 'Actaea racemosa', NULL, 'Black cohosh: THE rheumatoid arthritis remedy (C40)', 1),
    ('rheumatoid', 'Dioscorea villosa', NULL, 'Wild yam: phytosterol anti-inflammatory (BHC MSK)', 2),
    ('rheumatoid', 'Guaiacum officinale', NULL, 'Especially useful anti-inflammatory (BHC MSK)', 3),
    ('rheumatoid', 'Menyanthes trifoliata', NULL, 'Bogbean: in the formula (BHC MSK)', 4),
    ('rheumatoid', 'Arctium lappa', NULL, 'Alterative: blood and lymph clearing (C40)', 5),
    ('rheumatoid', 'Silybum marianum', 'seed', 'Hepatic: key for waste elimination (C40)', 6),
    ('rheumatoid', 'Taraxacum officinale', 'leaf', 'Diuretic: drains synovial fluid (C40)', 7),
    ('rheumatoid', 'Hypericum perforatum', NULL, 'Anti-inflammatory; oil on the joints and internally (C40)', 8),
    ('rheumatoid', 'Curcuma longa', NULL, 'Anti-inflammatory (C40)', 9),
    ('rheumatoid', 'Echinacea spp.', NULL, 'Immune modulation (C40)', 10),
    ('rheumatoid', 'Rosa spp.', 'hips', 'Antioxidant; buffers oxidative waste (C40)', 11),
    ('rheumatoid', 'Tanacetum parthenium', NULL, 'Feverfew: very helpful for some (BHC MSK)', 12),

    ('gout', 'Apium graveolens', NULL, 'Celery seed: in the gout formula (BHC MSK)', 1),
    ('gout', 'Eupatorium purpureum', 'Whole herb', 'Gravel root: short term only (BHC MSK, herb profile)', 2),
    ('gout', 'Elymus repens', NULL, 'Couch grass: in the formula (BHC MSK)', 3),
    ('gout', 'Guaiacum officinale', NULL, 'In the formula (BHC MSK)', 4),
    ('gout', 'Urtica dioica', 'leaf', 'Strong infusion often (BHC MSK)', 5),
    ('gout', 'Juniperus communis', NULL, 'Gout, rheumatic pain (P&P)', 6),
    ('gout', 'Salix spp.', NULL, 'Gout and aches of all kinds (C40)', 7),

    ('muscle_tension', 'Pedicularis densiflora', 'Aerial parts', 'Strongest skeletal muscle relaxant; jaw tension (C17, C40, C68)', 1),
    ('muscle_tension', 'Piper methysticum', NULL, 'Kava: skeletal muscle relaxant; oil for sore muscles (C17, C40)', 2),
    ('muscle_tension', 'Actaea racemosa', NULL, 'Back tension; max 25 drops per dose (C36, C68)', 3),
    ('muscle_tension', 'Zingiber officinale', NULL, 'In the acute tension formula (C68)', 4),
    ('muscle_tension', 'Valeriana officinalis', NULL, 'Relieves body tension; fresh tincture far stronger (C40)', 5),
    ('muscle_tension', 'Avena sativa', 'milky oats', 'Tension from lost emolliency (C68)', 6),

    ('myalgia', 'Salix spp.', NULL, 'Salicylate anti-inflammatory (BHC MSK)', 1),
    ('myalgia', 'Filipendula ulmaria', NULL, 'Salicylate anti-inflammatory (BHC MSK)', 2),
    ('myalgia', 'Gaultheria procumbens', NULL, 'Wintergreen: salicylate (BHC MSK)', 3),
    ('myalgia', 'Angelica archangelica', NULL, 'In the myalgia formula (BHC MSK)', 4),
    ('myalgia', 'Urtica dioica', 'leaf', 'In the myalgia formula (BHC MSK)', 5),
    ('myalgia', 'Actaea racemosa', NULL, 'Crampy pains; low dose in fibromyalgia (BHC MSK, C66)', 6),
    ('myalgia', 'Centella asiatica', 'aerial parts', 'Foundational connective tissue support (C40, C66)', 7),
    ('myalgia', 'Ganoderma lucidum', 'mushroom', 'In soups and wet foods (C66)', 8),

    ('cramps_rls', 'Viburnum opulus', NULL, 'Cramp bark: relaxes muscles (BHC MSK)', 1),
    ('cramps_rls', 'Lobelia inflata', NULL, 'In the antispasmodic rub; topical (BHC MSK)', 2),
    ('cramps_rls', 'Eschscholzia californica', NULL, 'Muscle cramps and spasms (C40)', 3),
    ('cramps_rls', 'Passiflora incarnata', NULL, 'Strongly relaxing for restless legs (BHC MSK)', 4),
    ('cramps_rls', 'Garrya fremontii', NULL, 'Silk tassel: muscle cramps and spasms; restless legs (C1, C27)', 5),
    ('cramps_rls', 'Piper methysticum', NULL, 'Kava: restless legs, muscle cramps (BHC MSK, C40)', 6),

    ('sprains', 'Arnica montana', NULL, 'Oil or salve, externally (C17, C68)', 1),
    ('sprains', 'Symphytum officinale', 'root', 'Comfrey externally for bruised joints and muscles (P&P)', 2),
    ('sprains', 'Capsicum annuum', NULL, 'Cayenne: sprains, bruises, joint pains; liniment (P&P, BHC MSK)', 3),
    ('sprains', 'Boswellia sacra', NULL, 'Frankincense salve with arnica (C68)', 4),
    ('sprains', 'Centella asiatica', 'aerial parts', 'Healthy inflammation for sprains and strains (C2)', 5),

    ('tendons', 'Salix spp.', NULL, 'In the bursitis formula (BHC MSK)', 1),
    ('tendons', 'Viburnum opulus', NULL, 'Cramp bark: in the formula and rub (BHC MSK)', 2),
    ('tendons', 'Apium graveolens', NULL, 'In the formula (BHC MSK)', 3),
    ('tendons', 'Zanthoxylum americanum', NULL, 'Prickly ash: in the formula (BHC MSK)', 4),
    ('tendons', 'Polygonatum biflorum', NULL, 'Solomon''s seal: nourishes tendons and ligaments (C40)', 5),

    ('fractures', 'Polygonatum biflorum', NULL, 'Collagen and cartilage; swelling on bone after injury (C27, C40)', 1),
    ('fractures', 'Symphytum officinale', 'root', 'Delayed union of fractures (P&P)', 2),
    ('fractures', 'Equisetum arvense', NULL, 'Silica for bones and collagen (C8)', 3),

    ('sciatica', 'Hypericum perforatum', NULL, 'Primary herb for sciatica; oil for nerve pain (C17, C40)', 1),
    ('sciatica', 'Actaea racemosa', NULL, 'Sciatica, neuralgia (P&P)', 2),
    ('sciatica', 'Stachys officinalis', NULL, 'Wood betony: chronic rheumatism and sciatica (P&P)', 3),
    ('sciatica', 'Viscum album', NULL, 'Mistletoe: sciatica, neuralgia (P&P)', 4),
    ('sciatica', 'Brassica spp.', NULL, 'Mustard poultice (BHC MSK)', 5),
    ('sciatica', 'Capsicum annuum', NULL, 'Lumbago (P&P)', 6),

    ('neuritis', 'Hypericum perforatum', NULL, 'Nerve tonic for neuritis (C17)', 1),
    ('neuritis', 'Scutellaria lateriflora', NULL, 'Nerve tonic for neuritis; best fresh (C17)', 2),
    ('neuritis', 'Avena sativa', 'milky oats', 'Nerve tonic for neuritis (C17)', 3),

    ('neuralgia', 'Piscidia spp.', 'Root bark', 'Jamaican dogwood: smooth muscle and phantom pain (C40)', 1),
    ('neuralgia', 'Pedicularis densiflora', 'Aerial parts', 'Pairs with Jamaican dogwood for skeletal pain (C40)', 2),
    ('neuralgia', 'Viscum album', NULL, 'Neuralgia (P&P)', 3),

    ('osteoporosis', 'Vitex agnus-castus', NULL, 'Hormonal normalizer; started early (BHC MSK)', 1),
    ('osteoporosis', 'Equisetum arvense', NULL, 'Horsetail: silica (BHC MSK, C68)', 2),
    ('osteoporosis', 'Urtica dioica', 'leaf', 'In the formula and bone tea (BHC MSK, C68)', 3),
    ('osteoporosis', 'Avena sativa', 'straw', 'Oat straw in the bone tea (BHC MSK, C68)', 4),
    ('osteoporosis', 'Trifolium pratense', NULL, 'Red clover improves bone density after menopause (C68)', 5),
    ('osteoporosis', 'Actaea racemosa', NULL, 'Influences bone mineral loss (C40)', 6),
    ('osteoporosis', 'Medicago sativa', NULL, 'Alfalfa: calcium, potassium for bones (C68)', 7),

    ('msk_excess', 'Actaea racemosa', NULL, 'Muscle relaxant (C36)', 1),
    ('msk_excess', 'Lobelia inflata', NULL, 'Muscle relaxant; drop dose (C36)', 2),
    ('msk_excess', 'Passiflora incarnata', NULL, 'Muscle relaxant (C36)', 3),
    ('msk_excess', 'Scutellaria lateriflora', NULL, 'Muscle relaxant (C36)', 4),
    ('msk_excess', 'Avena sativa', 'milky oats', 'Cools the sympathetic stress response (C36)', 5),

    ('msk_deficient', 'Panax ginseng', NULL, 'Vascular stimulant (C36)', 1),
    ('msk_deficient', 'Pulsatilla vulgaris', NULL, 'Pasqueflower: vascular stimulant (C36)', 2),
    ('msk_deficient', 'Cola vera', NULL, 'Kola nut: stimulates blood flow (C36)', 3)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Healthy inflammation',
   'Anti-inflammatories like willow, meadowsweet, frankincense, and gotu kola promote healthy inflammation, helping it turn on and off rather than simply suppressing it (C2).', 20),
  (v_fc, 'safety', 'warning', 'Cautions',
   '- **Rheumatoid arthritis:** no external applications of hot spices (cayenne, mustard, ginger) (BHC MSK)
- **Cayenne liniment:** never on broken skin or the face; coat the skin with vegetable oil first if it burns too much (BHC MSK)
- **Black cohosh:** maximum 25 drops per dose; higher doses can cause headaches (C68)
- **Bogbean** can irritate the stomach: add marshmallow (BHC MSK)
- **Gravel root** contains pyrrolizidine alkaloids: short term only, not in pregnancy or breastfeeding (herb profile)
- **Lobelia:** drop dose internally; used here mainly in topical rubs
- **Pedicularis** is wild-harvested and parasitic: don''t use plants growing on Senecio or toxic legumes; kava is a more sustainable alternative (C40, herb profile)
- **Valerian:** some people react with stimulation or palpitations (C40)
- **Comfrey:** external use only here
- **Aches can be early infection or autoimmune signs:** look closer if they don''t resolve (BHC MSK)', 10),
  (v_fc, 'A', 'note', 'External treatments for joint pain',
   '- Lavender essential oil in almond oil as an anti-inflammatory rub (BHC MSK)
- St. John''s wort oil, made from fresh blossoms in late summer (BHC MSK)
- Mullein oil rubbed into swollen joints; combines well with black cohosh and lobelia in liniments (BHC MSK)
- Cayenne and glycerin liniment, equal parts, for warming stimulation (BHC MSK)
- Mustard poultices for acute pain, sciatica, gout (BHC MSK)', 10);

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Bogbean 2, meadowsweet 1.5, black cohosh 1, prickly ash 1, celery seed 1, angelica 1, yarrow 1", "Osteoarthritis; up to 5 ml 3x/day", "BHC MSK"], "node_keys": ["osteoarthritis"]},
     {"cells": ["Bogbean 2, meadowsweet 1.5, wild yam 1.5, guaiacum, valerian, black cohosh, celery seed, angelica, yarrow, St. John''s wort (1 each)", "Rheumatoid arthritis; up to 5 ml 3x/day", "BHC MSK"], "node_keys": ["rheumatoid"]},
     {"cells": ["Valerian, passionflower (1 part each)", "Sleep and pain relief in RA; 5-15 ml before bed", "BHC MSK"], "node_keys": ["rheumatoid"]},
     {"cells": ["Gravel root 2, couch grass 2, celery seed 2, guaiacum 1", "Gout; plus strong nettle infusion", "BHC MSK"], "node_keys": ["gout"]},
     {"cells": ["Willow 2, angelica 1, nettle 1", "Myalgia; up to 5 ml 3x/day", "BHC MSK"], "node_keys": ["myalgia"]},
     {"cells": ["Lobelia, cramp bark tinctures (1 part each)", "Antispasmodic rub for painful muscles", "BHC MSK"], "node_keys": ["cramps_rls", "tendons"]},
     {"cells": ["Pedicularis, black cohosh, ginger", "Acute muscle tension", "C68"], "node_keys": ["muscle_tension"]},
     {"cells": ["Willow 2, cramp bark 2, celery seed 2, prickly ash 1", "Bursitis or tendonitis; up to 5 ml 3x/day", "BHC MSK"], "node_keys": ["tendons"]},
     {"cells": ["Chasteberry 2, horsetail 1, oat 1, nettle 1", "Osteoporosis; up to 5 ml 3x/day", "BHC MSK"], "node_keys": ["osteoporosis"]},
     {"cells": ["Nettle 3, oat straw 3, horsetail 2, red clover 1, lemongrass 1", "Bone density tea; long overnight infusion", "C68"], "node_keys": ["osteoporosis"]},
     {"cells": ["Cayenne, slippery elm, mullein (1 part each)", "Cayenne poultice", "BHC MSK"]},
     {"cells": ["Sassafras, prickly ash, cayenne, myrrh tinctures (1 oz each)", "Traditional rheumatism liniment, external only", "BHC MSK"]},
     {"cells": ["Lobelia, skunk cabbage, skullcap, myrrh (1 oz each) in a quart of brandy", "Lobelia liniment, external only", "BHC MSK"]}
   ]}'::jsonb,
   NULL, 10),
  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC MSK", "BHC Musculoskeletal System materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C2", "BHC Class 2 - Herbal Actions I"]},
     {"cells": ["C8", "BHC Class 8 - Immune System I"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2 and Herbal Oils"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C40", "BHC Class 40 - Musculoskeletal I and II"]},
     {"cells": ["C66", "BHC Class 66 - Musculoskeletal III"]},
     {"cells": ["C68", "BHC Class 68 - Integumentary III"]}
   ]}'::jsonb,
   NULL, 20);

  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('bogbean', 'Menyanthes trifoliata', NULL::text),
    ('devil''s claw', 'Harpagophytum procumbens', NULL),
    ('meadowsweet', 'Filipendula ulmaria', NULL),
    ('willow', 'Salix spp.', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('prickly ash', 'Zanthoxylum americanum', NULL),
    ('celery seed', 'Apium graveolens', NULL),
    ('angelica', 'Angelica archangelica', NULL),
    ('yarrow', 'Achillea millefolium', NULL),
    ('black cohosh', 'Actaea racemosa', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('wild yam', 'Dioscorea villosa', NULL),
    ('guaiacum', 'Guaiacum officinale', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('gravel root', 'Eupatorium purpureum', 'Whole herb'),
    ('couch grass', 'Elymus repens', NULL),
    ('pedicularis', 'Pedicularis densiflora', 'Aerial parts'),
    ('kava', 'Piper methysticum', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('calendula', 'Calendula officinalis', NULL),
    ('cleavers', 'Galium aparine', NULL),
    ('violet', 'Viola odorata', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('lobelia', 'Lobelia inflata', NULL),
    ('cramp bark', 'Viburnum opulus', NULL),
    ('arnica', 'Arnica montana', NULL),
    ('frankincense', 'Boswellia sacra', NULL),
    ('comfrey', 'Symphytum officinale', 'root'),
    ('Solomon''s seal', 'Polygonatum biflorum', NULL),
    ('mustard', 'Brassica spp.', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('chasteberry', 'Vitex agnus-castus', NULL),
    ('horsetail', 'Equisetum arvense', NULL),
    ('oat straw', 'Avena sativa', 'straw'),
    ('red clover', 'Trifolium pratense', NULL),
    ('lemongrass', 'Cymbopogon citratus', 'Aerial parts'),
    ('lavender', 'Lavandula spp.', NULL),
    ('mullein', 'Verbascum thapsus', 'leaf'),
    ('passionflower', 'Passiflora incarnata', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('slippery elm', 'Ulmus rubra', NULL),
    ('sassafras', 'Sassafras albidum', NULL),
    ('skunk cabbage', 'Symplocarpus foetidus', NULL),
    ('myrrh', 'Commiphora molmol', NULL),
    ('turmeric', 'Curcuma longa', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '492: loaded flowchart %', v_slug;
END $$;
