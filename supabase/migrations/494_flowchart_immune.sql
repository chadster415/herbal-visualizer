-- 494: Immune Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on immunity (mainly C8 Immune System I, C9 Immune System II,
--     C36 Constitution I, plus first aid, aging, thyroid, skin, musculoskeletal classes)
--   - Immune disorders: Overall, Autoimmune Diseases, Antibiotic Recovery, Postoperative
--     Recovery, Influenza Convalescence, Boils, Fungal Skin Infections, Vaginitis,
--     Swollen Glands, Mumps, Fevers, Chicken Pox, Restlessness, Shingles, Cancer, Case Study
-- Colds, flu, coughs, sore throat, and hay fever live in the Respiratory flowchart (489);
-- infected wounds in Skin (490); urinary infections in Urinary (491).
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'immune-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Immune Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Immune System materials',
    'A draft built from everything the app holds about immunity: class note snippets (mainly Immune System I and II and Constitution I) and the Immune disorder entries. Colds, flu, and hay fever have their own branches in the [[respiratory-herb-selection#coldflu_q|Respiratory flowchart]]. Tags like (C8) or (BHC Imm) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then decide whether the immune system is fighting something now, under-functioning, over-reacting, congested, or dealing with a local infection. The key question from class is when to stimulate and when not to, so compare the branches.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Picture"},
      {"key": "A",      "label": "A. Fighting an Infection Now"},
      {"key": "B",      "label": "B. Low or Run-Down Immunity"},
      {"key": "C",      "label": "C. Overactive Immunity"},
      {"key": "D",      "label": "D. Lymph Congestion"},
      {"key": "E",      "label": "E. Local Infections"}
    ]'::jsonb,
    '{
      "stop": "Caution or refer",
      "neutral": "General",
      "heat": "Acute illness",
      "empty_heat": "Low immunity",
      "rhythm": "Overactive immunity",
      "stuck": "Lymph congestion",
      "damp": "Local infections"
    }'::jsonb,
    100
  )
  RETURNING id INTO v_fc;

  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Imm, C5, C67'::text,
     'Read the cautions below. Several immune herbs are low-dose plants, and some should not be used during an active infection.'::text, 10),
    ('picture', 'question', 'start', 'neutral', 'What is the immune picture?', 'BHC Imm',
     '- The real question is knowing when to use immunostimulant herbs and, even more important, when not to (BHC Imm)
- Most immune herbs are best described as modulators: they give the immune response more flexibility (BHC Imm)', 20),

    -- A. Fighting an infection now
    ('acute_q', 'question', 'A', 'heat', 'What stage is the illness?', 'C9',
     '- Immunostimulants are preferred right when you first get sick; immunomodulators are for when the illness is further along (C9)
- For colds, flu, coughs, and sore throats, the [[respiratory-herb-selection#coldflu_q|Respiratory flowchart]] goes deeper', 100),
    ('acute_onset', 'pattern', 'A', 'heat', 'First Signs of Getting Sick', 'C2, C8, C15, BHC Imm',
     '- Echinacea: if it''s "not working", you may not be taking enough: 2-3 droppers every 2-3 hours (C8, C2)
- For kids at the first sign, 1/4 tsp every hour until symptoms subside; nice mixed with elderberry (C15)
- Garlic: chop 1/2 clove, let it oxidize, take like a pill every 3-4 hours; the immune-active constituents need raw garlic (C2, HH W4)
- Immunostimulant effects fade quickly, so give them at intervals or continuously (BHC Imm)', 110),
    ('acute_viral', 'pattern', 'A', 'heat', 'A Virus That Needs an Antiviral', 'C8, C49',
     '- Antivirals inhibit viral replication (C8)
- Lomatium is the most potent antiviral in the respiratory materia medica; viral shedding can push waste out through the skin as a rash, so start low (C49)', 120),
    ('acute_fever', 'pattern', 'A', 'heat', 'Fever and Chills', 'C8, C15, C17, C22, C5',
     '- Diaphoretics promote sweating to support the fever (C8)
- Catnip promotes sweating without heating the system, unlike ginger; infant fever baths with strong catnip tea (C15, C17)
- Chamomile and marshmallow for hydration during fevers (C15)
- Sweating baths: strong ginger decoction or mustard (C5, C22)', 130),
    ('acute_aches', 'pattern', 'A', 'heat', 'Bone Aches and Restlessness', 'C9, P&P, BHC Imm',
     '- Analgesic and sedative herbs for the bone aches of flu (C9)
- Valerian: about 10% of people have a stimulating reaction; try a drop dose first (C9)
- Jamaican dogwood is a lower-dose plant: 10-15 drops for pain (C9)
- California poppy: vinegar works well instead of a tincture (C9)', 140),
    ('acute_feeble', 'pattern', 'A', 'heat', 'Infection in a Weak or Elderly Person', 'BHC Imm, C67, P&P',
     '- Focus on deep immune support if the infection is chronic or recurrent, the person is very debilitated, elderly, or under a lot of stress (BHC Imm)
- Bacterial infections in feeble individuals: echinacea with poke root and wild indigo (C67)', 150),
    ('acute_recovery', 'pattern', 'A', 'heat', 'Recovering After Illness, Antibiotics, or Surgery', 'BHC Imm, C9, C5',
     '- Recovery from flu is often slow. Avoid caffeine stimulants: the lift is temporary and slows recovery. Bitter tonics speed recovery (BHC Imm)
- After antibiotics: focus on nutrition and herbal tonics; bitter, hepatic, and tonic actions (BHC Imm)
- After surgery: tonics for the system involved: nettle for skin and membranes, hawthorn and ginkgo for blood vessels, St. John''s wort for nerves (BHC Imm)
- Echinacea at a lower dose and less often during recovery (C9)', 160),

    -- B. Low immunity
    ('low_q', 'question', 'B', 'empty_heat', 'What does the low immunity look like?', 'BHC Imm, C27, C22',
     '- Hobbs describes three levels of herbal activity: deep immune activation, surface immune activation, and adaptogenic or hormonal modulation (BHC Imm)
- Zinc: think of it for chronic low immunity (C27). Beta carotene from food for cellular immunity (C22)', 200),
    ('low_deep', 'pattern', 'B', 'empty_heat', 'Catches Everything, Recurrent Infections', 'C8, C5, C71, C36',
     '- Immune amphoterics, the "deep nourishers", for chronic conditions, not acute illness (C8)
- Astragalus: do NOT take during active infection, it pushes the bug deeper; take daily only when out of infection (C5)
- Immune decoction, to 32 oz water: elderberries 28 g, astragalus 28 g, ginger 14 g (C5)
- Reishi, astragalus, and schisandra together as an immune tonic protocol (C71)', 210),
    ('low_stress', 'pattern', 'B', 'empty_heat', 'Run Down from Stress', 'BHC Imm, C8, C5, C52',
     '- Immunity is an expression of homeostasis; stress sets off a large array of immune changes (psychoneuroimmunology) (BHC Imm)
- Eleuthero, tulsi, and ginseng lower cortisol (C8)
- Chamomile supports the rest and digest response (C8)', 220),
    ('low_damp', 'pattern', 'B', 'empty_heat', 'Damp or Yeasty Terrain', 'C71, C27, C23',
     '- Astragalus polysaccharides can feed yeast and aggravate damp conditions; use reishi or echinacea instead (C71)
- Astragalus is so moistening it can push the body to dampness and drive an infection deeper (C27)
- Drying herbs for yeast overgrowth: black walnut, goldenrod (C23)', 230),
    ('low_aging', 'pattern', 'B', 'empty_heat', 'Older, Dry, Accumulating Waste', 'C24',
     '- Strategy with aging: moisten while stimulating immune function (C24)
- Echinacea and myrrh stimulate immune function while addressing waste accumulation (C24)
- Lymphagogues for accumulation: cleavers, figwort (C24)', 240),

    -- C. Overactive immunity
    ('over_q', 'question', 'C', 'rhythm', 'What is over-reacting?', 'BHC Imm, C8, C73',
     '- Immunostimulant plants should be avoided where some part of the immune system is already inappropriately active; in autoimmune conditions any stimulation might increase antibody damage (BHC Imm)
- Immune amphoterics balance: they bring down excess and raise deficiency (C8)
- Low vitamin D is linked to an increase in all autoimmune disease (C73)', 300),
    ('auto_general', 'pattern', 'C', 'rhythm', 'Autoimmune Condition', 'BHC Imm, C8, C36, C40, C66, C68',
     '- Autoimmune conditions include rheumatoid arthritis, multiple sclerosis, chronic active hepatitis, and psoriasis (BHC Imm)
- Immune excess: Chinese skullcap cools mast cell activation; licorice modulates (C36)
- With fibromyalgia: low-dose black cohosh, calendula, gentle lymphatics (cleavers, violet), gotu kola, and reishi in soups and wet foods; stay nourished (C66)
- Rheumatoid arthritis: echinacea was taught here as an immune *modulator*, with burdock and lymph movers (C40); compare the BHC caution about stimulants above
- Psoriasis: reishi reduces the immune response in the skin (C68)', 310),
    ('auto_thyroid', 'pattern', 'C', 'rhythm', 'Autoimmune Thyroid', 'C67',
     '- Herbs high in rosmarinic acid calm the thyroid response: rosemary (modulates T-cells), self-heal, lemon balm (C67)
- Reishi and astragalus as immune modulators for thyroid health; astragalus when on the edge of burnout with dry tissues (C67)', 320),
    ('allergy', 'pattern', 'C', 'rhythm', 'Allergic and Mast Cell Reactions', 'C8, C2, C65, C68, C49, BHC Case',
     '- Mast cells release histamine in allergic reactions; mast cell stabilizers calm them: Chinese skullcap, mimosa, white peony, evening primrose oil (C8, C65, C68)
- Liver issues correlate with stronger seasonal allergies (C49)
- Eosinophilic esophagitis case formula: Chinese skullcap 30 drops, astragalus 40, silk tree 60, white peony 20; 1 tsp 3x/day, with quercetin 50 mg 2x/day and a cold marshmallow infusion (BHC Case)
- Hay fever: see the [[respiratory-herb-selection#allergy_q|Respiratory flowchart]]', 330),
    ('longcovid', 'pattern', 'C', 'rhythm', 'Lingering Post-Viral Pain (Long COVID)', 'C40',
     '- Stephen Buhner''s protocol for stealth viruses: respiratory cilia dry out, mast cells lock down, and debris overwhelms the tissues, giving a chronically achy body (C40)
- Treatment focus: moisten tissues and clear stagnation (C40)
- St. John''s wort at high doses for long-term chronic pain, especially in a viral picture; check drug interactions (C40)', 340),

    -- D. Lymph
    ('lymph_q', 'question', 'D', 'stuck', 'Where is the lymph congestion?', 'C3, C36',
     '- Lymphatics move the byproducts of metabolism and infection out through the lymph (C3)
- Hot constitution: lymph alteratives (red root, cleavers, calendula). Cold constitution: lymph stimulants (poke, calendula, ocotillo) with circulatory stimulants like prickly ash and cayenne (C36)', 400),
    ('lymph_neck', 'pattern', 'D', 'stuck', 'Swollen Neck Glands, Tonsils, Mumps', 'C1, C22, C9, BHC Imm, P&P',
     '- Cleavers has an affinity for the neck and throat nodes and the tonsils; "strainer for your body" (C1, C22)
- Mumps: echinacea, cleavers, goldenseal, garlic, myrrh (BHC Imm)', 410),
    ('lymph_chest', 'pattern', 'D', 'stuck', 'Chest and Breast', 'C2, C17, C67, P&P',
     '- Violet has a special affinity for the chest; violet oil is great for breast massage (C2, C17)
- Fibrocystic breast: poke with red root (C67)', 420),
    ('lymph_lower', 'pattern', 'D', 'stuck', 'Midsection, Pelvis, and Legs', 'C8, C20, C22, C23',
     '- Red root for the midsection; water retention and lymph congestion (C22, C23)
- Ocotillo for the pelvic floor, lower abdomen, and legs; for sedentary people. Commit for 3-4 months to shift the pattern (C8, C20)', 430),
    ('lymph_hard', 'pattern', 'D', 'stuck', 'Hard, Long-Standing Nodes', 'C8, C22, C67, C71',
     '- Figwort dissolves hardened lymph nodes; "nodosa" refers to them (C8, C22)
- Poke picture: chronic hard inflamed neck nodes, puffy face and ankles, cracks at the corners of the mouth (C67)
- Poke for a few drops to jump-start lymph flow, then shift to a longer-term lymphatic (C71)', 440),
    ('lymph_head', 'pattern', 'D', 'stuck', 'Head: After a Concussion', 'C1, C24',
     '- Self-heal is a brain lymphatic, specifically for drainage after concussion (C1, C24)
- Other concussion support: rosemary, ginkgo, lion''s mane (C24)', 450),

    -- E. Local infections
    ('local_q', 'question', 'E', 'damp', 'Where is the infection?', 'C2',
     '- A sage-y, aromatic smell usually signals antimicrobial action (C2)
- Infected wounds and wound washes are in the [[skin-herb-selection#firstaid_q|Skin flowchart]]; bladder infections in the [[urinary-herb-selection#uti_q|Urinary flowchart]]', 500),
    ('boils', 'pattern', 'E', 'damp', 'Boils and Abscesses', 'BHC Imm, C20, C15, P&P',
     '- The stronger hepatic alteratives are specifics, so take care with dose; echinacea is strongly indicated (BHC Imm)
- Formula: echinacea 3, cleavers 2, yellow dock 1, poke root 1; up to 5 ml 3x/day, plus fresh nettle infusion twice a day (BHC Imm)
- Abscess: goldenseal with Oregon grape root, "can heal infections inside of a wound" (C20)
- Never put aloe on a staph infection: it can seal in the bacteria (C15)', 510),
    ('fungal', 'pattern', 'E', 'damp', 'Fungal: Athlete''s Foot, Nails, Candida', 'C1, C2, C8, C45, C71, BHC Imm',
     '- Berberine plants are antifungal: goldenseal, Oregon grape, barberry (C8)
- Athlete''s foot: lavender and myrrh essential oils, equal parts, in rubbing alcohol until the skin is no longer weepy, then a 3-5% cream; calendula oil if deeply cracked (BHC Imm)
- Calendula''s antifungal resins need an alcohol tincture (C2)
- Avoid astragalus: its polysaccharides feed yeast (C71)', 520),
    ('vaginal', 'pattern', 'E', 'damp', 'Vaginal Infection and Thrush', 'BHC Imm, C61, C22, P&P',
     '- Capsules: black walnut, chaparral, echinacea, goldenseal, marshmallow, pau d''arco in equal parts; 2 capsules 3x/day for 5 days, 2 days off, for 4 weeks (BHC Imm)
- Dusting powder: black walnut 2 tbsp, myrrh 2 tbsp, goldenseal 1 tbsp (BHC Imm)
- Usnea is a strong antimicrobial safe in pregnancy (C22, C65)', 530),
    ('shingles', 'pattern', 'E', 'damp', 'Shingles and Chicken Pox', 'BHC Imm',
     '- Shingles formula: oat, St. John''s wort, echinacea, skullcap, 1 part each; up to 5 ml 4x/day (BHC Imm)
- Peppermint oil topically for a mild local numbing effect (not on very sensitive skin); dust colloidal oatmeal to ease clothing contact (BHC Imm)
- Supplements: vitamin B complex, vitamin C, lysine (BHC Imm)
- Chicken pox: oat, echinacea, chickweed wash (BHC Imm)', 540),
    ('mouth', 'pattern', 'E', 'damp', 'Mouth and Gum Infections', 'HH W1, HH W2, C33',
     '- Mouth rinses with calendula, goldenseal, myrrh, and sage reduce oral bacteria linked to cardiovascular risk (HH W1, HH W2)
- Myrrh: mouth ulcers, dental issues, extractions, gingivitis; uniquely stimulates innate immunity (C33)', 550),
    ('tick', 'pattern', 'E', 'damp', 'Tick Bites', 'C20',
     '- Remove the tick carefully without squishing it, then apply thuja essential oil to the site; "some say this can stop Lyme" (C20)
- Afterward: andrographis for antimicrobial and antiviral support, with astragalus for immune support (C20)', 560),

    -- Referral
    ('cancer', 'pattern', 'start', 'stop', 'Cancer Support', 'BHC Imm, C69, C40',
     '- Work alongside the person''s oncology care
- Marshmallow root for immune support and nourishment during chemotherapy (C69)
- BHC lists alteratives and lymphatics as specifics; the gentler ones are shown here. Lymphatic herbs in traditional Black American herbalism include burdock, elderberry, and poke (BHC Imm, C69)
- St. John''s wort interacts with anticancer drugs and immunosuppressives (C40)', 900)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'picture', 'Checked, continue', NULL::text, 'solid', 1),
    ('picture', 'acute_q', 'Fighting an infection now', 'Coming down with something, fever, recovering', 'solid', 1),
    ('picture', 'low_q', 'Low or run-down immunity', 'Catches everything, slow to recover', 'solid', 2),
    ('picture', 'over_q', 'Overactive immunity', 'Autoimmune, allergic, post-viral', 'solid', 3),
    ('picture', 'lymph_q', 'Swollen glands or lymph congestion', NULL, 'solid', 4),
    ('picture', 'local_q', 'A local infection', 'Boils, fungus, thrush, shingles, mouth, ticks', 'solid', 5),
    ('picture', 'cancer', 'Cancer support', NULL, 'solid', 6),

    ('acute_q', 'acute_onset', 'First signs', 'Just starting; scratchy, tired, achy', 'solid', 1),
    ('acute_q', 'acute_viral', 'Clearly viral', 'Needs an antiviral', 'solid', 2),
    ('acute_q', 'acute_fever', 'Fever and chills', NULL, 'solid', 3),
    ('acute_q', 'acute_aches', 'Bone aches, restless', 'Flu aches, can''t settle', 'solid', 4),
    ('acute_q', 'acute_feeble', 'Weak, elderly, or debilitated', NULL, 'solid', 5),
    ('acute_q', 'acute_recovery', 'Recovering', 'After illness, antibiotics, or surgery', 'solid', 6),

    ('low_q', 'low_deep', 'Catches everything', 'Recurrent or chronic infections', 'solid', 1),
    ('low_q', 'low_stress', 'Run down from stress', 'High cortisol, tired', 'solid', 2),
    ('low_q', 'low_damp', 'Damp or yeasty', 'Fungal tendency, heavy, damp', 'solid', 3),
    ('low_q', 'low_aging', 'Older, dry', 'Dry tissues, accumulation', 'solid', 4),

    ('over_q', 'auto_general', 'Autoimmune', 'RA, MS, psoriasis, with fibromyalgia', 'solid', 1),
    ('over_q', 'auto_thyroid', 'Autoimmune thyroid', NULL, 'solid', 2),
    ('over_q', 'allergy', 'Allergic, histamine', 'Hives, eczema, food reactions', 'solid', 3),
    ('over_q', 'longcovid', 'Lingering after a virus', 'Chronically achy, long COVID', 'solid', 4),

    ('lymph_q', 'lymph_neck', 'Neck, throat, tonsils', NULL, 'solid', 1),
    ('lymph_q', 'lymph_chest', 'Chest or breast', NULL, 'solid', 2),
    ('lymph_q', 'lymph_lower', 'Midsection, pelvis, legs', 'Water retention, sedentary', 'solid', 3),
    ('lymph_q', 'lymph_hard', 'Hard, long-standing nodes', NULL, 'solid', 4),
    ('lymph_q', 'lymph_head', 'Head, after concussion', NULL, 'solid', 5),

    ('local_q', 'boils', 'Boils, abscesses', NULL, 'solid', 1),
    ('local_q', 'fungal', 'Fungal skin, nails, candida', NULL, 'solid', 2),
    ('local_q', 'vaginal', 'Vaginal infection, thrush', NULL, 'solid', 3),
    ('local_q', 'shingles', 'Shingles, chicken pox', NULL, 'solid', 4),
    ('local_q', 'mouth', 'Mouth and gums', NULL, 'solid', 5),
    ('local_q', 'tick', 'Tick bite', NULL, 'solid', 6),

    ('acute_feeble', 'low_deep', 'Keeps recurring', NULL, 'dashed', 1),
    ('low_damp', 'fungal', 'Active fungal infection', NULL, 'dashed', 1),
    ('acute_viral', 'longcovid', 'Never fully recovered', NULL, 'dashed', 1),
    ('boils', 'lymph_hard', 'Glands stay swollen', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('acute_onset', 'Echinacea spp.', NULL::text, 'Immunostimulant at onset; 2-3 droppers every 2-3 hours (C8, C9)'::text, 1),
    ('acute_onset', 'Echinacea angustifolia', NULL, 'Narrow-leaf is stronger than E. purpurea (C8)', 2),
    ('acute_onset', 'Sambucus nigra', 'berry', 'Antiviral, best at the onset; syrup (C8, C15)', 3),
    ('acute_onset', 'Allium sativum', NULL, 'Raw, oxidized 1 minute, every 3-4 hours (C2, C8)', 4),
    ('acute_onset', 'Andrographis paniculata', NULL, 'For active infection, unlike astragalus (C5)', 5),
    ('acute_onset', 'Melissa officinalis', NULL, 'With catnip and tulsi: a mild antiviral trio (C1)', 6),

    ('acute_viral', 'Lomatium dissectum', NULL, 'Most potent respiratory antiviral; start low (C8, C49)', 1),
    ('acute_viral', 'Sambucus nigra', 'berry', 'Inhibits viral replication (C8, C5)', 2),
    ('acute_viral', 'Ligusticum porteri', NULL, 'Osha: antiviral (C8)', 3),
    ('acute_viral', 'Radix Isatidis Seu Baphicacanthi', NULL, 'Isatis root: antiviral (C8)', 4),
    ('acute_viral', 'Lonicera japonica', 'flower bud', 'Japanese honeysuckle: antiviral (C8)', 5),
    ('acute_viral', 'Scutellaria baicalensis', NULL, 'Chinese skullcap: antiviral, used for infections (C8)', 6),
    ('acute_viral', 'Allium sativum', NULL, 'Antiviral and antifungal (C3, C8)', 7),

    ('acute_fever', 'Sambucus nigra', 'flower', 'Diaphoretic to support fever (C8, C9)', 1),
    ('acute_fever', 'Achillea millefolium', NULL, 'Diaphoretic; cools the blood, clears heat (C8, C15)', 2),
    ('acute_fever', 'Nepeta cataria', NULL, 'Sweating without heating; childhood fevers (C15, P&P)', 3),
    ('acute_fever', 'Mentha piperita', NULL, 'Diaphoretic (BHC Imm, C15)', 4),
    ('acute_fever', 'Zingiber officinale', NULL, 'Fever with chills; dried is more diaphoretic (C7, C15)', 5),
    ('acute_fever', 'Eupatorium perfoliatum', NULL, 'Boneset: diaphoretic; also for bone aches (C8, C9)', 6),
    ('acute_fever', 'Filipendula ulmaria', NULL, 'Febrile conditions with excessive heat (P&P)', 7),
    ('acute_fever', 'Matricaria recutita', NULL, 'Hydration; fever with nausea (C15, C9)', 8),
    ('acute_fever', 'Althaea officinalis', NULL, 'Hydration during fevers (C15)', 9),

    ('acute_aches', 'Eupatorium perfoliatum', NULL, 'Boneset: bone aches of flu (C9)', 1),
    ('acute_aches', 'Eschscholzia californica', NULL, 'Analgesic, sedative (C9, BHC Imm)', 2),
    ('acute_aches', 'Passiflora incarnata', NULL, 'Restlessness and wakefulness (C9, P&P)', 3),
    ('acute_aches', 'Lactuca virosa', NULL, 'Wild lettuce: analgesic, sedative (C9)', 4),
    ('acute_aches', 'Piscidia spp.', 'Root bark', 'Jamaican dogwood: 10-15 drops (C9)', 5),
    ('acute_aches', 'Valeriana officinalis', NULL, 'Drop dose first (C9, P&P)', 6),
    ('acute_aches', 'Nepeta cataria', NULL, 'Restlessness, nervous irritation (P&P, BHC Imm)', 7),

    ('acute_feeble', 'Echinacea spp.', NULL, 'With poke and wild indigo for feeble individuals (C67)', 1),
    ('acute_feeble', 'Echinacea angustifolia', NULL, 'Septic infections (P&P)', 2),
    ('acute_feeble', 'Phytolacca americana', NULL, 'Poke: low dose only; start low and slow (C8, C67)', 3),

    ('acute_recovery', 'Withania somnifera', NULL, 'Once the person begins to feel better, not acute (C9)', 1),
    ('acute_recovery', 'Astragalus membranaceus', NULL, 'Only once out of infection (C5)', 2),
    ('acute_recovery', 'Urtica dioica', 'leaf', 'After surgery: skin and membranes (BHC Imm)', 3),
    ('acute_recovery', 'Crataegus spp.', 'berry', 'After surgery: blood vessels (BHC Imm)', 4),
    ('acute_recovery', 'Ginkgo biloba', NULL, 'After surgery: blood vessels (BHC Imm)', 5),
    ('acute_recovery', 'Hypericum perforatum', NULL, 'After surgery: nerves (BHC Imm)', 6),
    ('acute_recovery', 'Echinacea spp.', NULL, 'Lower dose, less often during recovery (C9)', 7),

    ('low_deep', 'Astragalus membranaceus', NULL, 'Immune amphoteric; not when sick (C8, C5)', 1),
    ('low_deep', 'Ganoderma lucidum', 'mushroom', 'Reishi: immune amphoteric (C8, C71)', 2),
    ('low_deep', 'Withania somnifera', NULL, 'Ashwagandha: deep nourisher (C8)', 3),
    ('low_deep', 'Uncaria tomentosa', 'bark', 'Cat''s claw: deep nourisher; see profile cautions (C8, herb profile)', 4),
    ('low_deep', 'Panax ginseng', NULL, 'Ginsengs: deep nourishers (C8)', 5),
    ('low_deep', 'Glycyrrhiza glabra', NULL, 'Immune amphoteric; careful with dose and blood pressure (C8)', 6),
    ('low_deep', 'Schisandra chinensis', NULL, 'Immune amphoteric (C8, C71)', 7),
    ('low_deep', 'Sambucus nigra', 'berry', 'In the immune decoction (C5)', 8),
    ('low_deep', 'Commiphora molmol', NULL, 'Myrrh: innate immunity (C36)', 9),

    ('low_stress', 'Eleutherococcus senticosus', NULL, 'Lowers cortisol; milder, for long-term use (C8, HH W1)', 1),
    ('low_stress', 'Ocimum sanctum', NULL, 'Tulsi: stress response and immune modulation (C8)', 2),
    ('low_stress', 'Panax ginseng', NULL, 'Use while the person is resourced and nourished (C8, C68)', 3),
    ('low_stress', 'Ganoderma lucidum', 'mushroom', 'Tired but wired; chronically stressed or debilitated (C5, HH W1)', 4),
    ('low_stress', 'Matricaria recutita', NULL, 'Rest and digest (C8)', 5),
    ('low_stress', 'Melissa officinalis', NULL, 'Infection-induced stress (C52)', 6),

    ('low_damp', 'Ganoderma lucidum', 'mushroom', 'Instead of astragalus in damp or fungal conditions (C71)', 1),
    ('low_damp', 'Echinacea spp.', NULL, 'Instead of astragalus in damp or fungal conditions (C71)', 2),
    ('low_damp', 'Juglans nigra', NULL, 'Drying; yeast overgrowth (C23)', 3),
    ('low_damp', 'Solidago virgaurea', NULL, 'Goldenrod: drying; yeast overgrowth (C23)', 4),

    ('low_aging', 'Astragalus membranaceus', NULL, 'Moistening immune tonic with aging (C24)', 1),
    ('low_aging', 'Fructus Zizyphi Jujubae', NULL, 'Jujube: moistening (C24)', 2),
    ('low_aging', 'Fructus Lycii Chinensis', NULL, 'Goji: moistening (C24)', 3),
    ('low_aging', 'Asparagus racemosus', NULL, 'Shatavari: moistening (C24)', 4),
    ('low_aging', 'Calendula officinalis', NULL, 'Moistening immune stimulant (C24)', 5),
    ('low_aging', 'Echinacea spp.', NULL, 'With myrrh for waste accumulation (C24)', 6),
    ('low_aging', 'Commiphora molmol', NULL, 'Stimulates innate immunity (C24)', 7),
    ('low_aging', 'Galium aparine', NULL, 'Lymphagogue for accumulation (C24)', 8),

    ('auto_general', 'Ganoderma lucidum', 'mushroom', 'Good for autoimmune conditions; balancing (C8, C66, C68)', 1),
    ('auto_general', 'Scutellaria baicalensis', NULL, 'Cools mast cell activation (C36)', 2),
    ('auto_general', 'Glycyrrhiza glabra', NULL, 'Modulates the immune system; watch blood pressure (C36, C45)', 3),
    ('auto_general', 'Actaea racemosa', NULL, 'Low dose, with fibromyalgia (C66)', 4),
    ('auto_general', 'Calendula officinalis', NULL, 'With fibromyalgia (C66)', 5),
    ('auto_general', 'Centella asiatica', 'aerial parts', 'Gotu kola: foundational tissue support (C66)', 6),
    ('auto_general', 'Galium aparine', NULL, 'Gentle lymphatic (C66, C40)', 7),
    ('auto_general', 'Viola odorata', NULL, 'Gentle lymphatic (C66)', 8),
    ('auto_general', 'Arctium lappa', NULL, 'Alterative for rheumatoid arthritis (C40)', 9),

    ('auto_thyroid', 'Rosmarinus officinalis', NULL, 'Modulates T-cells (C67)', 1),
    ('auto_thyroid', 'Prunella vulgaris', NULL, 'Self-heal: rosmarinic acid (C67)', 2),
    ('auto_thyroid', 'Melissa officinalis', NULL, 'Rosmarinic acid (C67)', 3),
    ('auto_thyroid', 'Ganoderma lucidum', 'mushroom', 'Immune modulating (C67)', 4),
    ('auto_thyroid', 'Astragalus membranaceus', NULL, 'Near burnout with dry tissues (C67)', 5),

    ('allergy', 'Scutellaria baicalensis', NULL, 'Mast cell stabilizer; eczema (C36, C68)', 1),
    ('allergy', 'Albizia julibrissin', 'bark', 'Mimosa: mast cell stabilizer (C68)', 2),
    ('allergy', 'Paeonia lactiflora', 'root', 'White peony: mast cell stabilizing (C65, C68)', 3),
    ('allergy', 'Oenothera biennis', NULL, 'Evening primrose oil: mast cell stabilizer (C8)', 4),
    ('allergy', 'Urtica dioica', 'leaf', 'Antihistamine (C2, C8)', 5),
    ('allergy', 'Schisandra chinensis', NULL, 'Allergic asthma (C8)', 6),
    ('allergy', 'Althaea officinalis', NULL, 'Cold infusion in the EoE case (BHC Case)', 7),

    ('longcovid', 'Scutellaria baicalensis', NULL, 'Buhner protocol (C40)', 1),
    ('longcovid', 'Reynoutria japonica', 'Root', 'Japanese knotweed: Buhner protocol (C40)', 2),
    ('longcovid', 'Ganoderma lucidum', 'mushroom', 'Buhner protocol (C40)', 3),
    ('longcovid', 'Glycyrrhiza glabra', NULL, 'Buhner protocol (C40)', 4),
    ('longcovid', 'Ceanothus americanus', NULL, 'Red root: lymphatic clearance (C40)', 5),
    ('longcovid', 'Salvia officinalis', NULL, 'Sage: Buhner protocol (C40)', 6),
    ('longcovid', 'Hypericum perforatum', NULL, 'High dose for chronic pain in a viral picture (C40)', 7),

    ('lymph_neck', 'Galium aparine', NULL, 'Neck, throat, tonsils (C1, C22)', 1),
    ('lymph_neck', 'Echinacea spp.', NULL, 'Lymphatic for sore throat; mumps (C9, BHC Imm)', 2),
    ('lymph_neck', 'Sambucus nigra', 'flower', 'Swollen glands (BHC Imm)', 3),
    ('lymph_neck', 'Trifolium pratense', NULL, 'Salivary gland congestion (P&P)', 4),
    ('lymph_neck', 'Ulmus rubra', NULL, 'Swollen glands (P&P)', 5),
    ('lymph_neck', 'Hydrastis canadensis', NULL, 'Mumps; lower-dose herb (BHC Imm, C9)', 6),
    ('lymph_neck', 'Commiphora molmol', NULL, 'Mumps (BHC Imm)', 7),

    ('lymph_chest', 'Viola odorata', NULL, 'Chest affinity; breast massage oil (C2, C17)', 1),
    ('lymph_chest', 'Scrophularia nodosa', NULL, 'Mammary nodosities, enlarged glands (P&P)', 2),
    ('lymph_chest', 'Ceanothus americanus', NULL, 'With poke for fibrocystic breast (C67)', 3),
    ('lymph_chest', 'Phytolacca americana', NULL, 'Low dose; with red root (C67)', 4),

    ('lymph_lower', 'Ceanothus americanus', NULL, 'Midsection; water retention (C22, C23)', 1),
    ('lymph_lower', 'Fouquieria splendens', NULL, 'Ocotillo: pelvic floor, lower body (C8, C20)', 2),
    ('lymph_lower', 'Calendula officinalis', NULL, 'Gentle whole-body lymphatic (C8, C36)', 3),

    ('lymph_hard', 'Scrophularia nodosa', NULL, 'Dissolves hardened nodes (C8, C22)', 1),
    ('lymph_hard', 'Phytolacca americana', NULL, 'Drop dose or low dose only (C8, C71)', 2),
    ('lymph_hard', 'Iris versicolor', NULL, 'Blue flag: lymphatic stasis; 10-30 drops (C67, C71)', 3),
    ('lymph_hard', 'Ceanothus americanus', NULL, 'Master lymph mover, whole body (C7, C8)', 4),

    ('lymph_head', 'Prunella vulgaris', NULL, 'Brain lymph drainage after concussion (C1, C24)', 1),
    ('lymph_head', 'Rosmarinus officinalis', NULL, 'Concussion support (C24)', 2),
    ('lymph_head', 'Ginkgo biloba', NULL, 'Concussion support (C24)', 3),

    ('boils', 'Echinacea spp.', NULL, 'Strongly indicated; in the formula (BHC Imm)', 1),
    ('boils', 'Echinacea angustifolia', NULL, 'Furunculosis, carbuncles (P&P)', 2),
    ('boils', 'Arctium lappa', NULL, 'Boils, carbuncles, styes (P&P)', 3),
    ('boils', 'Galium aparine', NULL, 'In the formula (BHC Imm)', 4),
    ('boils', 'Rumex crispus', NULL, 'Yellow dock: in the formula (BHC Imm)', 5),
    ('boils', 'Phytolacca americana', NULL, 'Low dose; in the formula (BHC Imm)', 6),
    ('boils', 'Hydrastis canadensis', NULL, 'Abscess, with Oregon grape (C20)', 7),
    ('boils', 'Mahonia aquifolium', 'root', 'Abscess; boils with coated tongue (C20, C45)', 8),
    ('boils', 'Ulmus rubra', NULL, 'Poultice for abscesses and boils (P&P)', 9),
    ('boils', 'Althaea officinalis', NULL, 'Poultice for abscesses and boils (P&P)', 10),
    ('boils', 'Urtica dioica', 'leaf', 'Fresh infusion twice a day (BHC Imm)', 11),

    ('fungal', 'Hydrastis canadensis', NULL, 'Athlete''s foot, yeast, nail infection (C8, C2)', 1),
    ('fungal', 'Juglans nigra', NULL, 'Yeast, thrush, candida, nail fungus (C2, C8)', 2),
    ('fungal', 'Calendula officinalis', NULL, 'Antifungal; tincture for the resins (C2, C8)', 3),
    ('fungal', 'Mahonia aquifolium', 'root', 'SIBO, candida; penetrates biofilms (C45)', 4),
    ('fungal', 'Origanum vulgare', NULL, 'Oil capsules for recurrent candida, SIBO (C1)', 5),
    ('fungal', 'Allium sativum', NULL, 'Antifungal (C8, BHC Imm)', 6),
    ('fungal', 'Commiphora molmol', NULL, 'Essential oil with lavender (BHC Imm)', 7),
    ('fungal', 'Lavandula spp.', NULL, 'Essential oil with myrrh (BHC Imm)', 8),
    ('fungal', 'Melaleuca spp.', NULL, 'Tea tree oil (BHC Imm)', 9),
    ('fungal', 'Usnea spp.', NULL, 'Antifungal (C8)', 10),
    ('fungal', 'Acmella oleracea', 'Aerial parts', 'Spilanthes: antifungal (C8)', 11),

    ('vaginal', 'Hydrastis canadensis', NULL, 'Vaginitis; in capsules and powder (P&P, BHC Imm)', 1),
    ('vaginal', 'Juglans nigra', NULL, 'In capsules and powder (BHC Imm)', 2),
    ('vaginal', 'Commiphora molmol', NULL, 'In the dusting powder (BHC Imm)', 3),
    ('vaginal', 'Echinacea spp.', NULL, 'In the capsules (BHC Imm)', 4),
    ('vaginal', 'Althaea officinalis', NULL, 'In the capsules (BHC Imm)', 5),
    ('vaginal', 'Arctostaphylos uva-ursi', NULL, 'Uva ursi: vaginitis (C61)', 6),
    ('vaginal', 'Usnea spp.', NULL, 'Safe in pregnancy (C22, C65)', 7),
    ('vaginal', 'Calendula officinalis', NULL, 'Immune and mucous membrane support (C61)', 8),

    ('shingles', 'Avena sativa', 'milky oats', 'In the formula; chicken pox (BHC Imm)', 1),
    ('shingles', 'Hypericum perforatum', NULL, 'In the formula; check drug interactions (BHC Imm)', 2),
    ('shingles', 'Echinacea spp.', NULL, 'In the formula; chicken pox (BHC Imm)', 3),
    ('shingles', 'Scutellaria lateriflora', NULL, 'In the formula (BHC Imm)', 4),
    ('shingles', 'Mentha piperita', NULL, 'Oil topically for numbing (BHC Imm)', 5),
    ('shingles', 'Avena sativa', 'colloidal', 'Dust on affected skin (BHC Imm)', 6),
    ('shingles', 'Stellaria media', NULL, 'Chicken pox wash (BHC Imm)', 7),

    ('mouth', 'Calendula officinalis', NULL, 'Rinse for inflamed, bleeding gums (HH W1, HH W2)', 1),
    ('mouth', 'Commiphora molmol', NULL, 'Ulcers, extractions, gingivitis (C33, HH W1)', 2),
    ('mouth', 'Hydrastis canadensis', NULL, 'Mouth rinse (HH W1)', 3),
    ('mouth', 'Salvia officinalis', NULL, 'Mouth rinse (HH W1)', 4),
    ('mouth', 'Echinacea angustifolia', NULL, 'Mouth rinse (HH W2)', 5),

    ('tick', 'Thuja occidentalis', NULL, 'Essential oil on the bite site only (C20)', 1),
    ('tick', 'Andrographis paniculata', NULL, 'After tick exposure; not in pregnancy (C20, herb profile)', 2),
    ('tick', 'Astragalus membranaceus', NULL, 'Immune support after exposure (C20)', 3),

    ('cancer', 'Althaea officinalis', NULL, 'During chemotherapy (C69)', 1),
    ('cancer', 'Trifolium pratense', NULL, 'Alterative (BHC Imm)', 2),
    ('cancer', 'Arctium lappa', NULL, 'Alterative; lymphatic (BHC Imm, C69)', 3),
    ('cancer', 'Galium aparine', NULL, 'Lymphatic (BHC Imm)', 4),
    ('cancer', 'Viola odorata', NULL, 'Lymphatic (BHC Imm)', 5),
    ('cancer', 'Calendula officinalis', NULL, 'Lymphatic (BHC Imm)', 6),
    ('cancer', 'Urtica dioica', 'leaf', 'Nutritive (BHC Imm)', 7)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Stimulate, modulate, or nourish?',
   '- **Immunostimulants** act fast and fade fast: for the onset of illness (echinacea, elderberry, boneset) (C8, C9, BHC Imm)
- **Immunomodulators** for when the illness is further along, and for over-reactions (C9, BHC Imm)
- **Immune amphoterics**, the deep nourishers, for chronic weakness, never during acute illness (astragalus, reishi, ashwagandha) (C8, C5)', 20),
  (v_fc, 'safety', 'warning', 'Cautions',
   '- **Autoimmune conditions:** avoid immunostimulants; any stimulation might worsen antibody damage (BHC Imm)
- **Astragalus:** not during active infection, it pushes the bug deeper; aggravates damp and fungal conditions (C5, C27, C71)
- **Poke root:** drop dose or low dose only; caustic; start low and slow, it can cause rashes as waste moves out (C8, C67, C68, C71)
- **Lomatium:** start low; it can cause a rash (C49)
- **Blue flag:** lower-dose plant, 10-30 drops (C67)
- **Goldenseal** and **Jamaican dogwood:** lower-dose herbs (C9)
- **Licorice:** careful with dose and high blood pressure (C8, C45)
- **Andrographis:** not in pregnancy or lactation. **Cat''s claw:** avoid in pregnancy; may add to blood pressure drugs and bleeding risk. **Gotu kola:** not in pregnancy (herb profile)
- **St. John''s wort:** significant drug interactions, including immunosuppressives, antifungals, and anticancer drugs (C40)
- **Aloe:** never on a staph infection (C15)', 10),
  (v_fc, 'D', 'tip', 'Match the lymphatic to the place',
   'Cleavers for the neck and throat, violet for the chest, red root for the midsection, ocotillo for the pelvis and legs, self-heal for the head, figwort for hard nodes anywhere (C22, C2, C8, C1). See Reference > Lymphatic Affinities.', 10);

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'categories', 'Immune Herb Categories', 'Lookup',
   'The categories from Immune System I and II (C8, C9). Tap a row to jump to where they are used.',
   NULL,
   '{"columns": ["Category", "Herbs", "When", "Source"], "rows": [
     {"cells": ["Immunostimulants", "Echinacea, elderberry, boneset", "Right at the onset", "C8, C9"], "node_keys": ["acute_onset"]},
     {"cells": ["Antivirals", "Elderberry, lomatium, osha, isatis, Japanese honeysuckle, Chinese skullcap, garlic", "Viral infections", "C8"], "node_keys": ["acute_viral"]},
     {"cells": ["Diaphoretics", "Elder flower, yarrow, catnip, ginger, boneset", "To support a fever", "C8, C9"], "node_keys": ["acute_fever"]},
     {"cells": ["Immune amphoterics (deep nourishers)", "Astragalus, reishi, ashwagandha, cat''s claw, ginsengs, licorice, schisandra", "Chronic weakness, not when sick", "C8"], "node_keys": ["low_deep", "auto_general"]},
     {"cells": ["Cortisol-lowering adaptogens", "Eleuthero, tulsi, ginseng", "Stress-driven low immunity", "C8"], "node_keys": ["low_stress"]},
     {"cells": ["Lymphatics", "Cleavers, red root, figwort, violet, calendula, ocotillo, poke", "Congestion, swollen glands", "C8, C9"], "node_keys": ["lymph_q"]},
     {"cells": ["Antifungals", "Black walnut, calendula, goldenseal, Oregon grape, barberry, garlic, usnea, spilanthes, cardamom", "Yeast, thrush, athlete''s foot, nails", "C8, C2"], "node_keys": ["fungal", "vaginal"]},
     {"cells": ["Mast cell stabilizers", "Chinese skullcap, mimosa, white peony, evening primrose oil", "Allergic reactions", "C8, C65, C68"], "node_keys": ["allergy"]}
   ]}'::jsonb,
   NULL, 10),
  (v_fc, 'lymph', 'Lymphatic Affinities', 'Lookup',
   'Where each lymphatic works best.', NULL,
   '{"columns": ["Herb", "Affinity", "Source"], "rows": [
     {"cells": ["Cleavers", "Neck and throat nodes, tonsils; upper third of the body", "C1, C8, C22"], "node_keys": ["lymph_neck"]},
     {"cells": ["Violet", "Chest and breast", "C2, C17"], "node_keys": ["lymph_chest"]},
     {"cells": ["Red root", "Midsection; also the whole body", "C7, C22"], "node_keys": ["lymph_lower", "lymph_hard"]},
     {"cells": ["Ocotillo", "Pelvic floor, lower abdomen, legs", "C8, C20"], "node_keys": ["lymph_lower"]},
     {"cells": ["Figwort", "General; hardened nodes", "C8, C22"], "node_keys": ["lymph_hard"]},
     {"cells": ["Self-heal", "Brain, after concussion", "C1, C24"], "node_keys": ["lymph_head"]},
     {"cells": ["Calendula", "Gentle, whole body", "C8"], "node_keys": ["lymph_lower"]},
     {"cells": ["Poke root", "Cold, stagnant, hard nodes; low dose", "C36, C67"], "node_keys": ["lymph_hard"]}
   ]}'::jsonb,
   NULL, 20),
  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Elderberries 28 g, astragalus 28 g, ginger 14 g to 32 oz water", "Immune decoction, between illnesses", "C5"], "node_keys": ["low_deep"]},
     {"cells": ["Reishi, astragalus, schisandra", "Immune tonic protocol", "C71"], "node_keys": ["low_deep"]},
     {"cells": ["Echinacea, poke root, wild indigo", "Bacterial infection in a feeble person", "C67"], "node_keys": ["acute_feeble"]},
     {"cells": ["Echinacea 3, cleavers 2, yellow dock 1, poke root 1", "Boils; up to 5 ml 3x/day, plus fresh nettle infusion twice a day", "BHC Imm"], "node_keys": ["boils"]},
     {"cells": ["Lavender and myrrh essential oils, equal parts", "Athlete''s foot; in rubbing alcohol, then a 3-5% cream", "BHC Imm"], "node_keys": ["fungal"]},
     {"cells": ["Black walnut, chaparral, echinacea, goldenseal, marshmallow, pau d''arco (equal parts, capsules)", "Vaginitis; 2 capsules 3x/day, 5 days on, 2 off, 4 weeks", "BHC Imm"], "node_keys": ["vaginal"]},
     {"cells": ["Black walnut 2 tbsp, myrrh 2 tbsp, goldenseal 1 tbsp", "Yoni dusting powder", "BHC Imm"], "node_keys": ["vaginal"]},
     {"cells": ["Oat, St. John''s wort, echinacea, skullcap (1 part each)", "Shingles; up to 5 ml 4x/day", "BHC Imm"], "node_keys": ["shingles"]},
     {"cells": ["Chinese skullcap 30 drops, astragalus 40, silk tree 60, white peony 20", "Eosinophilic esophagitis case; 1 tsp 3x/day", "BHC Case"], "node_keys": ["allergy"]},
     {"cells": ["Chinese skullcap, Japanese knotweed, salvia, reishi, licorice, red root", "Buhner protocol for long COVID and stealth viruses", "C40"], "node_keys": ["longcovid"]},
     {"cells": ["Andrographis with astragalus; thuja essential oil on the site", "After a tick bite", "C20"], "node_keys": ["tick"]}
   ]}'::jsonb,
   NULL, 30),
  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Imm", "BHC Immune System materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["BHC Case", "BHC Immune case study (eosinophilic esophagitis)"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C1, C2, C3", "BHC Classes 1-3 - Herbal Actions"]},
     {"cells": ["C5, C7", "BHC Classes 5 and 7 - Digestion"]},
     {"cells": ["C8, C9", "BHC Classes 8 and 9 - Immune System I and II"]},
     {"cells": ["C15", "BHC Class 15 - Herbs for Children"]},
     {"cells": ["C17", "BHC Class 17 - Nervous System 2 and Herbal Oils"]},
     {"cells": ["C20", "BHC Class 20 - Reproductive System 1 and Herbal First Aid"]},
     {"cells": ["C22, C23, C24, C27", "BHC Classes 22-27 - Herb walks, Energetics, Healthy Aging, Nutrition"]},
     {"cells": ["C33, C68", "BHC Classes 33 and 68 - Skin"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C40, C66", "BHC Classes 40 and 66 - Musculoskeletal"]},
     {"cells": ["C45, C49, C52, C61, C65", "BHC Classes 45-65 - Materia medica, Respiratory, Nervous, Repro"]},
     {"cells": ["C67", "BHC Class 67 - Thyroid"]},
     {"cells": ["C69", "BHC Class 69 - Holistic Cancer Support"]},
     {"cells": ["C71, C73", "BHC Classes 71 and 73 - PMOS, Blood Sugar"]},
     {"cells": ["HH W1, W2, W4", "Herbal Heart Health (Rosalee), Weeks 1, 2, 4"]}
   ]}'::jsonb,
   NULL, 40);

  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('echinacea', 'Echinacea spp.', NULL::text),
    ('elderberries', 'Sambucus nigra', 'berry'),
    ('elderberry', 'Sambucus nigra', 'berry'),
    ('elder flower', 'Sambucus nigra', 'flower'),
    ('garlic', 'Allium sativum', NULL),
    ('andrographis', 'Andrographis paniculata', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('tulsi', 'Ocimum sanctum', NULL),
    ('catnip', 'Nepeta cataria', NULL),
    ('lomatium', 'Lomatium dissectum', NULL),
    ('osha', 'Ligusticum porteri', NULL),
    ('isatis', 'Radix Isatidis Seu Baphicacanthi', NULL),
    ('Japanese honeysuckle', 'Lonicera japonica', 'flower bud'),
    ('Chinese skullcap', 'Scutellaria baicalensis', NULL),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('yarrow', 'Achillea millefolium', NULL),
    ('peppermint', 'Mentha piperita', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('boneset', 'Eupatorium perfoliatum', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('California poppy', 'Eschscholzia californica', NULL),
    ('Jamaican dogwood', 'Piscidia spp.', 'Root bark'),
    ('valerian', 'Valeriana officinalis', NULL),
    ('poke root', 'Phytolacca americana', NULL),
    ('poke', 'Phytolacca americana', NULL),
    ('ashwagandha', 'Withania somnifera', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('ginkgo', 'Ginkgo biloba', NULL),
    ('St. John''s wort', 'Hypericum perforatum', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('cat''s claw', 'Uncaria tomentosa', 'bark'),
    ('ginseng', 'Panax ginseng', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('myrrh', 'Commiphora molmol', NULL),
    ('eleuthero', 'Eleutherococcus senticosus', NULL),
    ('black walnut', 'Juglans nigra', NULL),
    ('goldenrod', 'Solidago virgaurea', NULL),
    ('jujube', 'Fructus Zizyphi Jujubae', NULL),
    ('goji', 'Fructus Lycii Chinensis', NULL),
    ('shatavari', 'Asparagus racemosus', NULL),
    ('calendula', 'Calendula officinalis', NULL),
    ('cleavers', 'Galium aparine', NULL),
    ('figwort', 'Scrophularia nodosa', NULL),
    ('black cohosh', 'Actaea racemosa', NULL),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('violet', 'Viola odorata', NULL),
    ('burdock', 'Arctium lappa', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('self-heal', 'Prunella vulgaris', NULL),
    ('mimosa', 'Albizia julibrissin', 'bark'),
    ('silk tree', 'Albizia julibrissin', 'bark'),
    ('white peony', 'Paeonia lactiflora', 'root'),
    ('evening primrose', 'Oenothera biennis', NULL),
    ('Japanese knotweed', 'Reynoutria japonica', 'Root'),
    ('red root', 'Ceanothus americanus', NULL),
    ('sage', 'Salvia officinalis', NULL),
    ('red clover', 'Trifolium pratense', NULL),
    ('slippery elm', 'Ulmus rubra', NULL),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('ocotillo', 'Fouquieria splendens', NULL),
    ('blue flag', 'Iris versicolor', NULL),
    ('prickly ash', 'Zanthoxylum americanum', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('yellow dock', 'Rumex crispus', NULL),
    ('Oregon grape', 'Mahonia aquifolium', 'root'),
    ('oregano', 'Origanum vulgare', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('tea tree', 'Melaleuca spp.', NULL),
    ('usnea', 'Usnea spp.', NULL),
    ('spilanthes', 'Acmella oleracea', 'Aerial parts'),
    ('barberry', 'Berberis vulgaris', NULL),
    ('uva ursi', 'Arctostaphylos uva-ursi', NULL),
    ('oat', 'Avena sativa', 'milky oats'),
    ('colloidal oatmeal', 'Avena sativa', 'colloidal'),
    ('chickweed', 'Stellaria media', NULL),
    ('thuja', 'Thuja occidentalis', NULL),
    ('meadowsweet', 'Filipendula ulmaria', NULL),
    ('wild lettuce', 'Lactuca virosa', NULL),
    ('passionflower', 'Passiflora incarnata', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '494: loaded flowchart %', v_slug;
END $$;
