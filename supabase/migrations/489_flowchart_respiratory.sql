-- 489: Respiratory Issues - Herb Selection Flowchart (DRAFT for review)
--
-- Synthesized from data already in the DB, not from a single class flowchart:
--   - class_note_snippets on the respiratory system (mainly C9 Immune II, C13-C14 Respiratory 1-2,
--     C49-C50 Respiratory III-IV, C15 Herbs for Children, C36 Constitution)
--   - Respiratory - Lower and Upper disorders: Overall, Cough, Bronchitis (acute, chronic,
--     recovery), Pertussis, Asthma, Emphysema, Pleurisy, Common Cold, Influenza (and
--     convalescence), Hay Fever, Sinusitis, Laryngitis, Tonsillitis, and the upper-respiratory
--     "All" entry (notes, actions indicated, specific remedies, prescriptions)
-- Every indication carries a source tag; the key is the "Sources" reference section.
-- No outside sources were added. Ma huang, bloodroot, and ipecac appear only inside
-- the BHC prescriptions, not as recommended herbs. See the review notes.
--
-- Re-runnable: deletes the flowchart by slug and reloads it.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_slug CONSTANT TEXT := 'respiratory-herb-selection';
  v_fc   INTEGER;
BEGIN
  DELETE FROM herbal.flowcharts WHERE slug = v_slug;

  INSERT INTO herbal.flowcharts (slug, title, source, intro, how_to_use, root_node_key, section_labels, family_labels, sort_order)
  VALUES (
    v_slug,
    'Respiratory Issues: Herb Selection',
    'Draft synthesized from BHC class notes and BHC Respiratory System materials',
    'A draft built from everything the app holds about the respiratory system: class note snippets (mainly Respiratory 1-4 and Immune II) and the Respiratory disorder entries. Tags like (C13) or (BHC Resp) show where each indication comes from; see Reference > Sources for the key.',
    'Check safety, then pick the main complaint. For coughs, your notes sort by tissue state: hot or cold, dry or damp (C9, C13). Match the herb to the opposite state: cooling and moistening for hot and dry, warming and drying for cold and damp. Walk every branch that fits.',
    'safety',
    '[
      {"key": "safety", "label": "Safety"},
      {"key": "start",  "label": "Main Complaint"},
      {"key": "A",      "label": "A. Cough"},
      {"key": "B",      "label": "B. Chest Infection"},
      {"key": "C",      "label": "C. Asthma and Breathing"},
      {"key": "D",      "label": "D. Colds and Flu"},
      {"key": "E",      "label": "E. Throat, Sinus, Ears"},
      {"key": "F",      "label": "F. Allergies and Hay Fever"}
    ]'::jsonb,
    '{
      "stop": "Caution / get checked",
      "neutral": "General",
      "stuck": "Cough",
      "heat": "Chest infection",
      "rhythm": "Asthma and breathing",
      "empty_heat": "Colds and flu",
      "damp": "Throat, sinus, ears",
      "cold": "Allergies"
    }'::jsonb,
    50
  )
  RETURNING id INTO v_fc;

  -- -------------------------------------------------------------------------
  -- Nodes
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_nodes (flowchart_id, node_key, kind, section, family, title, sources, body, sort_order)
  SELECT v_fc, v.k, v.kind, v.sec, v.fam, v.title, v.src, v.body, v.ord
  FROM (VALUES
    ('safety', 'info', 'safety', 'stop', 'Check Safety First', 'BHC Resp, C5, C49'::text,
     'Read the cautions below before choosing herbs.'::text, 10),
    ('complaint', 'question', 'start', 'neutral', 'What is the main complaint?', NULL, NULL, 20),

    -- A. Cough
    ('cough_q', 'question', 'A', 'stuck', 'What is the cough like?', 'BHC Resp, C3, C9, C13',
     '- Treat the person and their experience, not just the cough: balance stimulating, demulcent, antimicrobial, and antitussive herbs (BHC Resp)
- **Stimulating expectorants** for productive coughs where sputum needs to come out; **relaxing expectorants** for dry, irritating coughs; **pulmonaries** (amphoteric expectorants) benefit both lung tissue and function (BHC Resp)
- Elecampane fits any cough type: both stimulating and relaxing (C3, C9)
- Cough can come from reflux (GERD), with stomach acid backing up into the throat (BHC Resp)', 100),
    ('cough_hot_dry', 'pattern', 'A', 'stuck', 'Hot and Dry: Sharp, Painful, Unproductive', 'C9, C13, C15, C23',
     '- Cooling and moistening remedies (C13)
- Wild cherry bark is only for dry, unproductive coughs; for a productive cough, use an expectorant such as mullein instead (C15)
- Wild cherry syrup: soak the bark in water before tincturing for the cherry flavor; combine with marshmallow and honey (C9)', 110),
    ('cough_cold_dry', 'pattern', 'A', 'stuck', 'Cold and Dry: Sticky Mucus That Won''t Come Up', 'C9, C13, C36',
     '- Warming and moistening agents (C9, C13)
- Aralia increases mucus secretion in dry tissues (C36)', 120),
    ('cough_cold_damp', 'pattern', 'A', 'stuck', 'Cold and Damp: Wet, Rattly, Productive', 'BHC Resp, C9, C13, C15',
     '- Warming and drying remedies: the stimulating expectorants (C9, C13)
- Stimulating, saponin-containing expectorants are best for subacute or chronic bronchitis, where active expectoration is needed (BHC Resp)
- Don''t suppress a cough that is bringing mucus up (BHC Resp)', 130),
    ('cough_hot_damp', 'pattern', 'A', 'stuck', 'Hot and Damp: Thick Mucus with Heat', 'C9, C13, C27, BHC Resp',
     '- Cooling and drying remedies (C13), with relaxing expectorants to loosen secretions (C9)
- Relaxing expectorants with antimicrobials are often the key in acute chest infections (BHC Resp)', 140),
    ('cough_spasm', 'pattern', 'A', 'stuck', 'Spasmodic, Paroxysmal, Croupy', 'BHC Resp, C14, C49, C50, P&P',
     '- Wild cherry bark is the primary herb for calming a spasmodic cough (C49)
- Angelica breaks the loop where coughing triggers more bronchial spasm (C50)
- Paroxysmal cough formula: thyme, sundew, wild cherry bark, aniseed, 1 part each; hot infusion several times a day, which also replaces fluids and promotes sweating (BHC Resp)', 150),
    ('cough_chronic', 'pattern', 'A', 'stuck', 'Lingering or Chronic Cough', 'BHC Resp, C36, C49, C50, P&P',
     '- Chronic overproduction of mucus (respiratory excess): cool it with mullein, horsetail, grindelia, licorice, or wild cherry. With hyperventilation under stress, consider a thyroid picture (C36)
- Chronically dry, underactive membranes (respiratory deficiency): increase secretion with aralia or osha; raise parasympathetic tone with pasqueflower or small doses of lobelia (C36)
- Repair tea for chronic membranes: calendula, horsetail, plantain (C50)
- Quit smoking; cut back dairy and refined starches; build up exercise gradually (BHC Resp)', 160),

    -- B. Chest infection
    ('chest_q', 'question', 'B', 'heat', 'Which stage of chest infection?', 'BHC Resp',
     '- Acute bronchitis usually starts as a cold or sore throat that becomes a secondary infection and spreads to the lungs; it can be confused with asthma (BHC Resp)', 200),
    ('bronch_acute', 'pattern', 'B', 'heat', 'Acute Bronchitis', 'BHC Resp, C14',
     '- Cough with thick green or yellow mucus, often with fever for a few days; usually lasts about a week, but the cough can linger for weeks while the lining heals (BHC Resp)
- Relaxing expectorants plus antimicrobials are often the key; key relaxing expectorants: coltsfoot, mullein, plantain, Iceland moss, fenugreek, marshmallow, lungwort (BHC Resp)
- Deep Lung Formula: elecampane, angelica, yerba santa, yarrow, hawthorn, mullein, yerba mansa, garlic, osha (C14)
- Steam inhalations of pine, eucalyptus, and thyme break up congestion (C14)', 210),
    ('bronch_recovery', 'pattern', 'B', 'heat', 'Recovery After Bronchitis', 'BHC Resp, C49',
     '- A bout of acute bronchitis is often followed by debility: use respiratory tonics and bitter tonics (BHC Resp)
- Airway inflammation can take up to a month to fully recover (C49)
- Essential oils in inhalations, baths, and chest massage shorten recovery: bergamot, myrrh, basil, marjoram, sandalwood, thyme (BHC Resp)', 220),
    ('pneumonia', 'pattern', 'B', 'stop', 'Pneumonia or Persistent Fever', 'BHC Resp, C14',
     '- Persistent fever after bronchitis suggests pneumonia: get it checked (BHC Resp)
- Garlic when Western medicine is unavailable: 5-7 raw cloves a day, swallowed in honey as small pill-sized pieces (C14)
- Mustard poultice on the chest: mustard powder, flour, and water (C14)', 230),

    -- C. Asthma and breathing
    ('asthma_q', 'question', 'C', 'rhythm', 'What is the breathing picture?', 'BHC Resp',
     '- Asthma is chronic airway inflammation with wheezing, chest tightness, cough, and hard breathing; a dry cough is sometimes the only sign (BHC Resp)
- About 75% of childhood asthma is allergy-related, and up to 30% of asthma may come from reflux (BHC Resp)', 300),
    ('asthma_acute', 'pattern', 'C', 'stop', 'Tight Chest Right Now', 'BHC Resp, C13, C49',
     '- **During an asthma attack, inhaling an antispasmodic essential oil is the only practical herbal help** (BHC Resp)
- Lobelia is the key antispasmodic and bronchodilator: drop dose only, 5-30 drops; it causes vomiting at higher doses (C49)
- Dyspnea formula (tinctures): gumweed 24, pill-bearing spurge 24, lobelia 12, wild cherry 12, licorice 12, motherwort 12, ma huang 10, aniseed oil 1; 5 ml 3x/day (BHC Resp)', 310),
    ('asthma_allergic', 'pattern', 'C', 'rhythm', 'Allergic Asthma (with Eczema or Hay Fever)', 'BHC Resp, C2, C8',
     '- Childhood asthma is closely linked with eczema, hay fever, hives, and migraine in the person or close relatives (BHC Resp)
- Childhood atopic asthma with eczema: cleavers, red clover, nettle, 1 part each, plus 2 parts of the dyspnea formula; up to 5 ml 3x/day (BHC Resp)', 320),
    ('asthma_nervous', 'pattern', 'C', 'rhythm', 'Asthma with Stress or Panic', 'C14, C49, C50',
     '- Passionflower interrupts the panic-asthma feedback cycle (C50)
- Motherwort and hawthorn are both nervine and circulatory, supporting the blood flow behind gas exchange (C49)', 330),
    ('asthma_tonic', 'pattern', 'C', 'rhythm', 'Building the Lungs Between Episodes', 'C14, C49, C50',
     '- Astragalus is the primary pulmonary trophorestorative and the most-used herb in asthma: 2-4 ml. Stop during acute illness and resume for prevention (C49)
- Mucus membrane repair tea for chronic cases: calendula, horsetail, plantain (C50)', 340),
    ('emphysema', 'pattern', 'C', 'stop', 'Emphysema and Chronic Lung Damage', 'BHC Resp, C14, C49, P&P',
     '- Emphysema often develops from chronic bronchitis: constant coughing damages the alveolar walls, and over time the heart can be strained (BHC Resp)
- Formula: bloodroot 1, elecampane 1, plus 1 part of the dyspnea formula; up to 5 ml 3x/day (BHC Resp)
- Elecampane for deep lung structures where the alveoli are gummed up (C49)', 350),

    -- D. Colds and flu
    ('coldflu_q', 'question', 'D', 'empty_heat', 'What stage of the cold or flu?', 'BHC Resp',
     '- Treatment works best started at the very first sign of infection (BHC Resp)
- Secondary bacterial infections are the biggest risk of a cold or flu: sinusitis, ear infections, bronchitis (BHC Resp)
- For low immunity, swollen glands, and other infections, see the [[immune-herb-selection#picture|Immune flowchart]]', 400),
    ('first_signs', 'pattern', 'D', 'empty_heat', 'First Signs of Illness', 'BHC Resp, C2, C5, C13, C14, C15',
     '- Echinacea at the first sign: 3 droppers every 2 hours (C2); for children, 1/4 tsp every hour until symptoms subside, nice with elderberry (C15)
- Flu: a moderately hot bath with a few drops of antiviral essential oil often brings on a sweat and deep sleep; repeat for 2-3 days. Tea tree can irritate skin: 3-4 drops at most (BHC Resp)
- Kitchen remedy: 1 oz fresh ginger, 1 tsp coriander seed, 3 cloves, a slice of lemon, a cinnamon stick; simmer 15 minutes in a pint of water, drink a cup hot every 2 hours (BHC Resp)
- **Don''t take astragalus during an active infection** (C5)', 410),
    ('fever_aches', 'pattern', 'D', 'empty_heat', 'Fever, Chills, and Body Aches', 'BHC Resp, C9, C14, C15',
     '- Boneset is the best for aches and pains with fever, and the favorite flu diaphoretic; its bitterness is part of the medicine (BHC Resp)
- Cold formula: elder, peppermint, yarrow, 1 part each; drink hot often (BHC Resp)
- Flu formula: goldenseal and echinacea tincture, 2.5 ml every 2 hours, plus a strong hot boneset infusion every hour (BHC Resp)
- Linden is the choice with a history of heart disease: diaphoretic and heart tonic (BHC Resp)
- For bone aches: California poppy, wild lettuce, passionflower, valerian, kava, hops, Jamaican dogwood (C9, C14)', 420),
    ('runny_nose', 'pattern', 'D', 'empty_heat', 'Runny or Stuffy Nose', 'BHC Resp, C2, C9, C14, C15, C49',
     '- Mucus is part of the normal response to infection: let it play out before reaching for anticatarrhals; something wants to come up and out (C49, BHC Resp)
- Steams: thyme, eucalyptus, rosemary, oregano, sage, ginger (C15); chamomile flowers under a towel for 5-10 minutes (BHC Resp)
- Mustard footbath: 1 tbsp mustard powder in 4 pints hot water, 10 minutes twice a day (BHC Resp)', 430),
    ('convalescence', 'pattern', 'D', 'empty_heat', 'Recovering, or Catching Everything', 'BHC Resp, C14',
     '- Recovery from flu is often slow: bitter tonics speed it up; avoid caffeine stimulants, whose lift is only temporary (BHC Resp)
- Frequent or recurrent colds need tonic remedies (BHC Resp)
- Immune tonics belong after the acute phase resolves (C14)', 440),

    -- E. Throat, sinus, ears
    ('heent_q', 'question', 'E', 'damp', 'Where is it?', NULL, NULL, 500),
    ('sore_throat', 'pattern', 'E', 'damp', 'Sore Throat', 'C8, C9, C14',
     '- Demulcents soothe, antimicrobials fight infection, lymphatics drain (C9)
- Marshmallow root powder with water and honey: let it sit an hour, then take from a small 4 oz jar every few hours (C9)
- Lavender salt-water gargle (C14)
- Echinacea numbs the throat: 60-90 drops every 3 hours (C9)', 510),
    ('tonsils', 'pattern', 'E', 'damp', 'Tonsillitis', 'BHC Resp, C1, C14, P&P',
     '- Lymphatic alteratives are the local specifics; cleavers is the most famous in the UK (BHC Resp)
- Formula: cleavers 2, echinacea 2, wild indigo 1, calendula 1; up to 5 ml 3x/day; add diaphoretics with fever (BHC Resp)
- Neck fomentation at night: strong infusion of mullein 3, lobelia 1 on a cloth wrapped around the neck (BHC Resp)', 520),
    ('laryngitis', 'pattern', 'E', 'damp', 'Laryngitis and Lost Voice', 'BHC Resp, P&P',
     '- Usually from a cold or overusing the voice (BHC Resp)
- Gargle hourly: 3 drops of cypress or bergamot essential oil in 1/2 cup warm water (BHC Resp)', 530),
    ('sinusitis', 'pattern', 'E', 'damp', 'Sinus Congestion and Sinusitis', 'BHC Resp, C1, C9, C15, C27, C49',
     '- Sinus openings are narrow and block quickly when membranes swell during a cold or hay fever; infected cheek sinuses can cause toothache (BHC Resp)
- Formula: goldenrod, elder, echinacea, wild indigo, 1 part each; 5 ml 3x/day (BHC Resp)
- Steam: compound tincture of benzoin 30 ml with peppermint, lavender, Scots pine, and eucalyptus oils; a teaspoon in a pint of boiled water, inhale under a towel with eyes closed (BHC Resp)
- A drop or two of yerba mansa tincture in the neti pot (C9, C49)
- If the body is using the sinuses to clear waste through catarrh, support that rather than block it (BHC Resp)', 540),
    ('earache', 'pattern', 'E', 'damp', 'Earache with Congestion', 'C14, C15',
     '- Garlic and mullein flower oil for congestion-type earaches in children, with warm packs on the lower back and a decongestant tea (C15)', 550),

    -- F. Allergies and hay fever
    ('allergy_q', 'question', 'F', 'cold', 'In season, or preparing ahead?', 'BHC Resp',
     '- Hay fever (allergic rhinitis) affects the nose lining and often the eyes and throat; give tonic support to both upper and lower respiratory systems (BHC Resp)', 600),
    ('hayfever_now', 'pattern', 'F', 'cold', 'Hay Fever in Season', 'BHC Resp, C2, C9, C14, C49, P&P',
     '- Formula: ma huang 1, goldenseal 1, eyebright 1, nettle 2, goldenrod 2; 5 ml 3x/day. Ideally start 2 months before the season, building from 2.5 ml once a day (BHC Resp)
- Essential oils on a tissue to sniff if steam makes it worse: chamomile, lemon balm, lavender (BHC Resp)
- Chrysanthemum tea as an eye wash for itchy eyes (C14)', 610),
    ('hayfever_prep', 'pattern', 'F', 'cold', 'Preparing the Terrain Before Spring', 'C8, C49',
     '- Through winter: licorice tea with reishi and astragalus lessens spring allergic responses and mineralizes the body (C49)
- Liver issues go with stronger seasonal allergies (C49)', 620)
  ) AS v(k, kind, sec, fam, title, src, body, ord);

  -- -------------------------------------------------------------------------
  -- Edges
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_edges (flowchart_id, from_node_id, to_node_id, label, signs, tongue, pulse, style, sort_order)
  SELECT v_fc, f.id, t.id, v.label, v.signs, NULL, NULL, v.style, v.ord
  FROM (VALUES
    ('safety', 'complaint', 'Checked, continue', NULL::text, 'solid', 1),

    ('complaint', 'cough_q', 'Cough', NULL, 'solid', 1),
    ('complaint', 'chest_q', 'Chest infection', 'Bronchitis, fever with chest symptoms', 'solid', 2),
    ('complaint', 'asthma_q', 'Asthma or hard breathing', 'Wheezing, chest tightness, shortness of breath', 'solid', 3),
    ('complaint', 'coldflu_q', 'Cold or flu', NULL, 'solid', 4),
    ('complaint', 'heent_q', 'Throat, sinus, or ears', NULL, 'solid', 5),
    ('complaint', 'allergy_q', 'Allergies or hay fever', NULL, 'solid', 6),

    ('cough_q', 'cough_hot_dry', 'Hot and dry', 'Sharp, painful, unproductive', 'solid', 1),
    ('cough_q', 'cough_cold_dry', 'Cold and dry', 'Sticky mucus that won''t come out', 'solid', 2),
    ('cough_q', 'cough_cold_damp', 'Cold and damp', 'Wet, rattly, loose, productive', 'solid', 3),
    ('cough_q', 'cough_hot_damp', 'Hot and damp', 'Thick, colored mucus with heat or fever', 'solid', 4),
    ('cough_q', 'cough_spasm', 'Spasmodic, croupy', 'Paroxysms or fits of coughing; croup', 'solid', 5),
    ('cough_q', 'cough_chronic', 'Lingering or chronic', 'Weeks to months; recurring', 'solid', 6),

    ('chest_q', 'bronch_acute', 'Acute bronchitis', 'Cough with thick green or yellow mucus, maybe fever', 'solid', 1),
    ('chest_q', 'bronch_recovery', 'Recovering after bronchitis', 'Lingering cough and weakness', 'solid', 2),
    ('chest_q', 'pneumonia', 'Persistent fever, very unwell', 'Fever that won''t break after bronchitis', 'solid', 3),

    ('asthma_q', 'asthma_acute', 'Tight chest right now', 'Active wheezing, chest tightness', 'solid', 1),
    ('asthma_q', 'asthma_allergic', 'Allergic, with eczema or hay fever', NULL, 'solid', 2),
    ('asthma_q', 'asthma_nervous', 'With stress or panic', 'Panic and breathing feed each other', 'solid', 3),
    ('asthma_q', 'asthma_tonic', 'Building between episodes', 'Prevention and lung tonics', 'solid', 4),
    ('asthma_q', 'emphysema', 'Emphysema or chronic lung damage', NULL, 'solid', 5),

    ('coldflu_q', 'first_signs', 'First signs', 'Just starting: scratchy throat, chills, fatigue', 'solid', 1),
    ('coldflu_q', 'fever_aches', 'Fever, chills, body aches', NULL, 'solid', 2),
    ('coldflu_q', 'runny_nose', 'Runny or stuffy nose', NULL, 'solid', 3),
    ('coldflu_q', 'convalescence', 'Recovering, or catching everything', 'Slow recovery, recurrent colds', 'solid', 4),

    ('heent_q', 'sore_throat', 'Sore throat', NULL, 'solid', 1),
    ('heent_q', 'tonsils', 'Tonsils', 'Swollen tonsils, tender neck glands', 'solid', 2),
    ('heent_q', 'laryngitis', 'Voice box, lost voice', NULL, 'solid', 3),
    ('heent_q', 'sinusitis', 'Sinuses', 'Blocked, painful sinuses', 'solid', 4),
    ('heent_q', 'earache', 'Ears', 'Earache with congestion', 'solid', 5),

    ('allergy_q', 'hayfever_now', 'In season now', 'Sneezing, itchy eyes, runny nose', 'solid', 1),
    ('allergy_q', 'hayfever_prep', 'Preparing ahead', 'Winter terrain work', 'solid', 2),

    -- Cross-links
    ('cough_hot_damp', 'bronch_acute', 'Chest infection', NULL, 'dashed', 1),
    ('bronch_acute', 'cough_cold_damp', 'Match the cough', NULL, 'dashed', 1),
    ('bronch_recovery', 'cough_chronic', 'Lingering cough', NULL, 'dashed', 1),
    ('asthma_allergic', 'hayfever_prep', 'Prepare the terrain', NULL, 'dashed', 1),
    ('runny_nose', 'sinusitis', 'Sinuses blocked', NULL, 'dashed', 1),
    ('emphysema', 'cough_chronic', 'Chronic cough', NULL, 'dashed', 1)
  ) AS v(fk, tk, label, signs, style, ord)
  LEFT JOIN herbal.flowchart_nodes f ON f.flowchart_id = v_fc AND f.node_key = v.fk
  LEFT JOIN herbal.flowchart_nodes t ON t.flowchart_id = v_fc AND t.node_key = v.tk;

  -- -------------------------------------------------------------------------
  -- Herbs per node
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_node_herbs (node_id, herb_id, note, sort_order)
  SELECT n.id, herbal.flowchart_herb_id(v.latin, v.part), v.note, v.ord
  FROM (VALUES
    ('cough_hot_dry', 'Althaea officinalis', NULL::text, 'Cooling, moistening antitussive (C9, C13)'::text, 1),
    ('cough_hot_dry', 'Verbascum thapsus', 'leaf', 'Cooling, moistening; flowers preferred over the hairy leaves (C9, C23, C49)', 2),
    ('cough_hot_dry', 'Prunus serotina', NULL, 'Antitussive, antispasmodic; dry coughs only (C9, C15)', 3),
    ('cough_hot_dry', 'Inula helenium', NULL, 'Cooling and moistening for hot, dry lungs (C13)', 4),
    ('cough_hot_dry', 'Viola odorata', NULL, 'Cooling, moistening, mild expectorant (C8)', 5),

    ('cough_cold_dry', 'Glycyrrhiza glabra', NULL, 'Warming and moistening; careful with high blood pressure (C9, C13)', 1),
    ('cough_cold_dry', 'Zingiber officinale', NULL, 'Fresh ginger: warming and moistening (C9)', 2),
    ('cough_cold_dry', 'Aralia californica', NULL, 'Warming and moistening; increases mucus secretion (C13, C36)', 3),
    ('cough_cold_dry', 'Inula helenium', NULL, 'Fits any cough type (C9)', 4),

    ('cough_cold_damp', 'Ligusticum porteri', NULL, 'Stimulating expectorant, warming and drying; 10-15 drops every few hours (C9, C13)', 1),
    ('cough_cold_damp', 'Grindelia squarrosa', 'flowering tops', 'Stimulating expectorant; large doses irritate kidneys and stomach (C9, herb profile)', 2),
    ('cough_cold_damp', 'Eriodictyon californicum', NULL, 'Stimulating expectorant; "super drying" (C9, C23)', 3),
    ('cough_cold_damp', 'Lomatium dissectum', NULL, 'Stimulating expectorant; potent antiviral, start low (C9, C49)', 4),
    ('cough_cold_damp', 'Marrubium vulgare', NULL, 'Bitter aromatic expectorant; expels tough phlegm (C15)', 5),
    ('cough_cold_damp', 'Inula helenium', NULL, 'Warming and drying for damp or cold lungs (C5)', 6),
    ('cough_cold_damp', 'Allium sativum', NULL, 'Expectorant, antiviral, antifungal (C3)', 7),

    ('cough_hot_damp', 'Usnea spp.', NULL, 'Cooling and drying (C13)', 1),
    ('cough_hot_damp', 'Lobelia inflata', NULL, 'Relaxing expectorant for hot, damp cough; drop dose (C9, C49)', 2),
    ('cough_hot_damp', 'Aralia californica', NULL, 'Relaxing expectorant for hot, damp cough (C9)', 3),
    ('cough_hot_damp', 'Plantago major', NULL, 'Relaxing expectorant; for leaky tissues secreting mucus (C13, C27)', 4),
    ('cough_hot_damp', 'Hydrastis canadensis', NULL, 'Antimicrobial and anticatarrhal (BHC Resp)', 5),

    ('cough_spasm', 'Prunus serotina', NULL, 'The primary herb for spasmodic cough (C49)', 1),
    ('cough_spasm', 'Angelica archangelica', NULL, 'Cough that triggers more spasm (C50)', 2),
    ('cough_spasm', 'Drosera rotundifolia', NULL, 'Traditional specific for whooping cough (BHC Resp)', 3),
    ('cough_spasm', 'Thymus vulgaris', 'leaf', 'Antitussive (C14)', 4),
    ('cough_spasm', 'Trifolium pratense', NULL, 'Spasmodic or croupy coughs (P&P)', 5),
    ('cough_spasm', 'Sambucus nigra', 'flower', 'Dry coryza, spasmodic croup (P&P)', 6),
    ('cough_spasm', 'Verbascum thapsus', 'leaf', 'Paroxysmal laryngeal cough (P&P)', 7),

    ('cough_chronic', 'Inula helenium', NULL, 'Deep lung structures; chronic cough in the elderly (C49, P&P)', 1),
    ('cough_chronic', 'Ganoderma lucidum', 'mushroom', 'Pulmonary trophorestorative for chronic cough (C49)', 2),
    ('cough_chronic', 'Schisandra chinensis', NULL, 'Liquefies hardened lung material (C49, C58)', 3),
    ('cough_chronic', 'Verbascum thapsus', 'leaf', 'Toning lung remedy; irritable chronic bronchitis (BHC Resp, P&P)', 4),
    ('cough_chronic', 'Pseudostellaria heterophylla', NULL, 'Prince seng: specific for lung tissue restoration (C49)', 5),
    ('cough_chronic', 'Centella asiatica', 'aerial parts', 'Alveolar tissue integrity; not in pregnancy (C49, herb profile)', 6),
    ('cough_chronic', 'Cetraria islandica', NULL, 'Nutritive support in chronic bronchitis (BHC Resp)', 7),
    ('cough_chronic', 'Prunus serotina', NULL, 'Chronic bronchitis with debility (P&P)', 8),

    ('bronch_acute', 'Inula helenium', NULL, 'Pulmonary tonic and expectorant (BHC Resp, C14)', 1),
    ('bronch_acute', 'Ligusticum porteri', NULL, 'Excellent specific for tracheobronchitis (BHC Resp)', 2),
    ('bronch_acute', 'Verbascum thapsus', 'leaf', 'Pulmonary tonic and expectorant (BHC Resp)', 3),
    ('bronch_acute', 'Tussilago farfara', NULL, 'Relaxing expectorant; leaf and flower only, no more than a month at a time (BHC Resp)', 4),
    ('bronch_acute', 'Althaea officinalis', NULL, 'Demulcent, soothing (BHC Resp)', 5),
    ('bronch_acute', 'Allium sativum', NULL, 'Antimicrobial and immune support (BHC Resp)', 6),
    ('bronch_acute', 'Thymus vulgaris', 'leaf', 'Antimicrobial; steams (BHC Resp, C14)', 7),
    ('bronch_acute', 'Usnea spp.', NULL, 'Antimicrobial for bronchitis (C14)', 8),
    ('bronch_acute', 'Aralia californica', NULL, 'Bronchitis: antimicrobial, antispasmodic, expectorant (C14)', 9),

    ('bronch_recovery', 'Marrubium vulgare', NULL, 'Lung remedy with valuable bitter properties (BHC Resp)', 1),
    ('bronch_recovery', 'Verbascum thapsus', 'leaf', 'Toning remedy for the lungs (BHC Resp)', 2),
    ('bronch_recovery', 'Centella asiatica', 'aerial parts', 'Supports deep connective tissue and gas exchange (C49)', 3),
    ('bronch_recovery', 'Astragalus membranaceus', NULL, 'Tonic once the acute infection is over (C49)', 4),

    ('pneumonia', 'Allium sativum', NULL, 'Raw cloves in honey when Western medicine is unavailable (C14)', 1),
    ('pneumonia', 'Inula helenium', NULL, 'Herb for pneumonia (C14)', 2),
    ('pneumonia', 'Brassica spp.', NULL, 'Mustard poultice on the chest (C14)', 3),

    ('asthma_acute', 'Lobelia inflata', NULL, 'Key antispasmodic and bronchodilator; 5-30 drops (C49)', 1),
    ('asthma_acute', 'Hyssopus officinalis', NULL, 'Antispasmodic oil to inhale in a crisis (BHC Resp)', 2),
    ('asthma_acute', 'Lavandula spp.', NULL, 'Antispasmodic oil to inhale in a crisis (BHC Resp)', 3),
    ('asthma_acute', 'Pimpinella anisum', NULL, 'Antispasmodic oil to inhale in a crisis (BHC Resp)', 4),
    ('asthma_acute', 'Rosmarinus officinalis', NULL, 'Antispasmodic oil to inhale in a crisis (BHC Resp)', 5),
    ('asthma_acute', 'Prunus serotina', NULL, 'Antitussive, bronchodilator, antispasmodic (C14)', 6),
    ('asthma_acute', 'Grindelia camporum', NULL, 'Gumweed: antispasmodic, expectorant, decongestant (BHC Resp, C20)', 7),

    ('asthma_allergic', 'Galium aparine', NULL, 'In the atopic asthma formula (BHC Resp)', 1),
    ('asthma_allergic', 'Trifolium pratense', NULL, 'In the atopic asthma formula (BHC Resp)', 2),
    ('asthma_allergic', 'Urtica dioica', 'leaf', 'Antihistamine action; in the atopic asthma formula (C2, BHC Resp)', 3),
    ('asthma_allergic', 'Schisandra chinensis', NULL, 'Immune amphoteric for allergic asthma (C8)', 4),
    ('asthma_allergic', 'Anemopsis californica', NULL, 'Yerba mansa: anticatarrhal for asthma (C14)', 5),

    ('asthma_nervous', 'Passiflora incarnata', NULL, 'Interrupts the panic-asthma cycle (C50)', 1),
    ('asthma_nervous', 'Leonurus cardiaca', NULL, 'Nervine and circulatory; 1-4 ml (C14, C49)', 2),
    ('asthma_nervous', 'Crataegus spp.', 'berry', 'Nervine, circulatory, cardiotonic (C14, C49)', 3),
    ('asthma_nervous', 'Scutellaria lateriflora', NULL, 'Nervine for asthma (C14)', 4),
    ('asthma_nervous', 'Eschscholzia californica', NULL, 'Nervine for asthma (C14)', 5),

    ('asthma_tonic', 'Astragalus membranaceus', NULL, 'Primary pulmonary trophorestorative; 2-4 ml (C49)', 1),
    ('asthma_tonic', 'Verbascum thapsus', 'leaf', 'Demulcent, relaxing expectorant, pulmonary tonic (C14)', 2),
    ('asthma_tonic', 'Chondrus crispus', NULL, 'Demulcent and pulmonary tonic (C14)', 3),
    ('asthma_tonic', 'Pseudostellaria heterophylla', NULL, 'Pulmonary tonic (C14, C49)', 4),
    ('asthma_tonic', 'Schisandra chinensis', NULL, 'Pulmonary tonic (C14)', 5),
    ('asthma_tonic', 'Ganoderma lucidum', 'mushroom', 'Lung tonic (C18, C49)', 6),
    ('asthma_tonic', 'Plantago major', NULL, 'Repair tea; lung tonic (C18, C50)', 7),

    ('emphysema', 'Inula helenium', NULL, 'Expectorant; emphysematous conditions (C14, P&P)', 1),
    ('emphysema', 'Grindelia squarrosa', 'flowering tops', 'Expectorant for emphysema (C14)', 2),
    ('emphysema', 'Tussilago farfara', NULL, 'Chronic emphysema; time-limited use (P&P, BHC Resp)', 3),

    ('first_signs', 'Echinacea spp.', NULL, 'Frequent, higher doses at the very first sign (C2, C15)', 1),
    ('first_signs', 'Sambucus nigra', 'berry', 'Antiviral; pairs with echinacea (C5, C15)', 2),
    ('first_signs', 'Ligusticum porteri', NULL, 'Powerful antiviral and diaphoretic at first sign (C13)', 3),
    ('first_signs', 'Andrographis paniculata', NULL, 'For active infection; not in pregnancy (C5, C14, herb profile)', 4),
    ('first_signs', 'Zingiber officinale', NULL, 'Fresh ginger: antiviral (C14)', 5),
    ('first_signs', 'Allium sativum', NULL, 'Antimicrobial; in fire cider (C13, C14)', 6),
    ('first_signs', 'Melissa officinalis', NULL, 'Antiviral for colds (C14)', 7),

    ('fever_aches', 'Eupatorium perfoliatum', NULL, 'Best for aches with fever; favorite flu diaphoretic (BHC Resp)', 1),
    ('fever_aches', 'Sambucus nigra', 'flower', 'Diaphoretic for fever (BHC Resp, C14)', 2),
    ('fever_aches', 'Achillea millefolium', NULL, 'Diaphoretic for fever (BHC Resp, C14)', 3),
    ('fever_aches', 'Nepeta cataria', NULL, 'Diaphoretic without heating the system (C14, C15)', 4),
    ('fever_aches', 'Tilia platyphyllos', NULL, 'Diaphoretic and heart tonic (BHC Resp)', 5),
    ('fever_aches', 'Mentha piperita', NULL, 'In the cold formula; nausea with flu (BHC Resp, C14)', 6),
    ('fever_aches', 'Zingiber officinale', NULL, 'Diaphoretic for fever chills (C14, C15)', 7),

    ('runny_nose', 'Solidago virgaurea', NULL, 'Anticatarrhal for the runny nose that won''t stop (C9, C49)', 1),
    ('runny_nose', 'Anemopsis californica', NULL, 'Anticatarrhal; warming, for anything sinus (C9, C27)', 2),
    ('runny_nose', 'Hydrastis canadensis', NULL, 'Anticatarrhal, drying astringent; lower dose herb (C9)', 3),
    ('runny_nose', 'Eupatorium perfoliatum', NULL, 'Anticatarrhal for runny, stuffy nose (C14)', 4),
    ('runny_nose', 'Sambucus nigra', 'flower', 'Anticatarrhal; good as a steam (BHC Resp, C15)', 5),
    ('runny_nose', 'Thymus vulgaris', 'leaf', 'Steam to open the airways (C1, C15)', 6),
    ('runny_nose', 'Rosmarinus officinalis', NULL, 'Opens the sinuses; steams (C1, C9)', 7),
    ('runny_nose', 'Eucalyptus spp.', NULL, 'Steams for congestion (C15, BHC Resp)', 8),

    ('convalescence', 'Astragalus membranaceus', NULL, 'Immune tonic after the acute phase (C14)', 1),
    ('convalescence', 'Eleutherococcus senticosus', NULL, 'Immune tonic after the acute phase (C14)', 2),
    ('convalescence', 'Ganoderma lucidum', 'mushroom', 'Adaptogen and immune tonic after the acute phase (C14)', 3),
    ('convalescence', 'Grifola frondosa', 'fruiting body', 'Immune tonic after the acute phase (C14)', 4),
    ('convalescence', 'Rhodiola rosea', NULL, 'Immune tonic for colds (C14)', 5),
    ('convalescence', 'Marrubium vulgare', NULL, 'Bitter lung tonic (BHC Resp)', 6),

    ('sore_throat', 'Althaea officinalis', NULL, 'Demulcent; powder with water and honey (C9, C14)', 1),
    ('sore_throat', 'Ulmus rubra', NULL, 'Demulcent (C9, C14)', 2),
    ('sore_throat', 'Linum usitatissimum', NULL, 'Flax seed tea (C9)', 3),
    ('sore_throat', 'Viola odorata', NULL, 'Soothing for sore throats (C8)', 4),
    ('sore_throat', 'Allium sativum', NULL, 'Raw: antimicrobial (C9, C14)', 5),
    ('sore_throat', 'Salvia officinalis', NULL, 'Antimicrobial (C9, C14)', 6),
    ('sore_throat', 'Thymus vulgaris', 'leaf', 'Antimicrobial (C9, C14)', 7),
    ('sore_throat', 'Galium aparine', NULL, 'Lymphatic (C9)', 8),
    ('sore_throat', 'Echinacea spp.', NULL, 'Lymphatic; numbing (C9)', 9),

    ('tonsils', 'Galium aparine', NULL, 'Famous UK specific; lymphatic for tonsils (BHC Resp, C1)', 1),
    ('tonsils', 'Echinacea spp.', NULL, 'In the tonsillitis formula (BHC Resp)', 2),
    ('tonsils', 'Baptisia tinctoria', NULL, 'Tonsillitis and quinsy (P&P, BHC Resp)', 3),
    ('tonsils', 'Calendula officinalis', NULL, 'In the tonsillitis formula (BHC Resp)', 4),
    ('tonsils', 'Ceanothus americanus', NULL, 'Red root: lymphatic support (C14)', 5),
    ('tonsils', 'Phytolacca americana', NULL, 'Lymphatic; small doses only (C14, P&P)', 6),

    ('laryngitis', 'Collinsonia canadensis', NULL, 'Laryngeal inflammation and catarrh (P&P)', 1),
    ('laryngitis', 'Commiphora molmol', NULL, 'Specific remedy for laryngitis (BHC Resp)', 2),
    ('laryngitis', 'Cupressus sempervirens', NULL, 'Essential oil gargle (BHC Resp)', 3),
    ('laryngitis', 'Citrus aurantium ssp. bergamia', NULL, 'Essential oil gargle (BHC Resp)', 4),
    ('laryngitis', 'Capsicum annuum', NULL, 'Gargle (BHC Resp)', 5),

    ('sinusitis', 'Solidago virgaurea', NULL, 'Naso-pharyngeal catarrh with sneezing (P&P); in the formula (BHC Resp)', 1),
    ('sinusitis', 'Sambucus nigra', 'flower', 'Hot, stuck sinuses with clogged ears and watery eyes (C15, P&P)', 2),
    ('sinusitis', 'Euphrasia spp.', NULL, 'Rhinitis, sinusitis (P&P)', 3),
    ('sinusitis', 'Anemopsis californica', NULL, 'Neti pot, a drop or two (C9, C49)', 4),
    ('sinusitis', 'Echinacea spp.', NULL, 'In the sinusitis formula (BHC Resp)', 5),
    ('sinusitis', 'Baptisia tinctoria', NULL, 'In the sinusitis formula (BHC Resp)', 6),
    ('sinusitis', 'Rosmarinus officinalis', NULL, 'Opens the sinuses (C1)', 7),

    ('earache', 'Verbascum thapsus', 'leaf', 'Mullein flower oil with garlic; flower tincture as anodyne (C14, C15)', 1),
    ('earache', 'Allium sativum', NULL, 'With mullein flower oil (C14, C15)', 2),

    ('hayfever_now', 'Urtica dioica', 'leaf', 'Fresh nettle: antiallergenic, antihistamine (C2, C14)', 1),
    ('hayfever_now', 'Euphrasia spp.', NULL, 'Sneezing, watery eyes; works best fresh (P&P, C8)', 2),
    ('hayfever_now', 'Solidago virgaurea', NULL, 'Anticatarrhal; local substitute for eyebright (C8, C14)', 3),
    ('hayfever_now', 'Hydrastis canadensis', NULL, 'Anticatarrhal (C14)', 4),
    ('hayfever_now', 'Anemopsis californica', NULL, 'Decoction, or a little in the neti pot (C49)', 5),
    ('hayfever_now', 'Flos Chrysanthemi Morifolii', NULL, 'Tea as an eye wash for itchy eyes (C14)', 6),
    ('hayfever_now', 'Verbascum thapsus', 'leaf', 'Hay fever (P&P)', 7),

    ('hayfever_prep', 'Glycyrrhiza glabra', NULL, 'Winter tea; shifts the body from acidic toward alkaline (C49)', 1),
    ('hayfever_prep', 'Ganoderma lucidum', 'mushroom', 'Winter terrain work (C49)', 2),
    ('hayfever_prep', 'Astragalus membranaceus', NULL, 'Winter terrain work (C49)', 3),
    ('hayfever_prep', 'Schisandra chinensis', NULL, 'Immune amphoteric (C8)', 4)
  ) AS v(nk, latin, part, note, ord)
  LEFT JOIN herbal.flowchart_nodes n ON n.flowchart_id = v_fc AND n.node_key = v.nk;

  -- -------------------------------------------------------------------------
  -- Callouts
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_callouts (flowchart_id, section, kind, title, body, sort_order)
  VALUES
  (v_fc, 'intro', 'note', 'About this draft',
   'Built by Claude from your notes already in the app, with no outside sources. Every indication has a source tag (see Reference > Sources). Review it and correct anything that doesn''t match how you were taught.', 10),
  (v_fc, 'intro', 'tip', 'Match the herb to the lung''s tissue state',
   'Hot and dry lungs need cooling, moistening remedies; cold and dry need warming and moistening; cold and damp need warming and drying stimulating expectorants; hot and damp need cooling and drying (C13). "Dry for wet, wet for dry" (C3).', 20),

  (v_fc, 'safety', 'danger', 'Get it checked first',
   '- **A cough that lasts more than a few days, doesn''t respond to treatment, or brings up blood** should be investigated: it may be a sign of serious disease (BHC Resp)
- **Persistent fever after bronchitis** suggests pneumonia (BHC Resp)
- **Asthma attack:** inhaling an antispasmodic essential oil is the only practical herbal help in the moment (BHC Resp)
- **Whooping cough (pertussis):** herbs support but don''t replace appropriate antibiotic treatment (BHC Resp)
- **Chronic bronchitis and emphysema** can eventually strain the heart (BHC Resp)', 10),
  (v_fc, 'safety', 'warning', 'Herb cautions',
   '- **Astragalus:** not during an active infection, as it pushes the bug deeper; use it before and after (C5, C49)
- **Lobelia:** drop dose only (5-30 drops); it is an emetic at higher doses (C13, C20, C49)
- **Osha:** very drying; balance with moistening herbs, or overuse can leave a dry cough. Also a powerful emmenagogue (C13, C49)
- **Lomatium:** the most potent respiratory antiviral; viral shedding can push out a rash, so start low (C49)
- **Licorice:** careful with high blood pressure (C13)
- **Coltsfoot:** leaf and flower for no more than one month at a time; never the root internally (BHC Resp)
- **Mullein leaf** hairs are irritating: prefer the flowers, or strain well (C23, C49)
- **Grindelia:** large doses can irritate the kidneys and stomach (herb profile)
- **Andrographis:** not in pregnancy or lactation (herb profile)
- **Poke root:** small doses only (C14)
- **Tea tree oil** in the bath can irritate the skin: 3-4 drops at most (BHC Resp)', 20),

  (v_fc, 'A', 'note', 'Expectorants and other lung actions',
   '- Stimulating expectorants: grindelia, osha, yerba santa (C13)
- Relaxing expectorants: mullein, plantain, elecampane (C13)
- Demulcents: mullein, marshmallow, licorice, Irish moss (C13)
- Antispasmodics: wild cherry bark, lobelia (C13)
- Bronchodilators: osha, lobelia, pine (C13)
- Lung tonics: mullein, prince seng (C13); reishi, plantain, eleuthero (C18)
- Of mullein, elecampane, and coltsfoot, coltsfoot is the best for children (BHC Resp)', 10),

  (v_fc, 'D', 'note', 'Immune tonics wait until after the acute phase',
   'Astragalus, eleuthero, reishi, and maitake are immune tonics: use them before and after illness, not during the acute phase. For an active infection use andrographis, echinacea, elderberry, and the diaphoretics instead (C5, C14).', 10);

  -- -------------------------------------------------------------------------
  -- Reference sections
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  VALUES
  (v_fc, 'cough-grid', 'Cough by Tissue State', 'Lookup',
   'The four lung states from Respiratory 1 (C13) and Immune II (C9). Tap a pattern to jump there.',
   NULL,
   '{"columns": ["State", "What it looks like", "Remedy approach", "Herbs"], "rows": [
     {"cells": ["Hot and dry", "Sharp, painful, unproductive", "Cooling, moistening", "mullein, marshmallow, wild cherry, elecampane"], "node_keys": ["cough_hot_dry"]},
     {"cells": ["Cold and dry", "Sticky mucus that won''t come out", "Warming, moistening", "licorice, fresh ginger, aralia"], "node_keys": ["cough_cold_dry"]},
     {"cells": ["Cold and damp", "Wet, rattly, loose", "Warming, drying (stimulating expectorants)", "osha, grindelia, yerba santa, lomatium"], "node_keys": ["cough_cold_damp"]},
     {"cells": ["Hot and damp", "Thick mucus with heat", "Cooling, drying; relaxing expectorants", "usnea, lobelia, aralia"], "node_keys": ["cough_hot_damp"]}
   ]}'::jsonb,
   NULL, 10),

  (v_fc, 'constitution', 'Respiratory Excess and Deficiency', 'Lookup',
   'From Constitution I (C36).',
   NULL,
   '{"columns": ["Picture", "Approach", "Herbs"], "rows": [
     {"cells": ["Excess: overproduction of mucus", "Cool the overproduction; with stress-driven hyperventilation, consider the thyroid", "mullein, horsetail, grindelia, licorice, wild cherry"], "node_keys": ["cough_chronic"]},
     {"cells": ["Deficiency: dry, underactive tissues", "Increase mucus secretion", "aralia, osha"], "node_keys": ["cough_cold_dry"]},
     {"cells": ["Deficiency: low parasympathetic tone", "Raise parasympathetic function", "pasqueflower, lobelia (small doses)"]},
     {"cells": ["Deficiency: sluggish lymph", "Stimulate the lymph", "Queen''s delight"]}
   ]}'::jsonb,
   NULL, 20),

  (v_fc, 'formulas', 'Formulas from Class', 'Reference', NULL, NULL,
   '{"columns": ["Formula", "Use and dose", "Source"], "rows": [
     {"cells": ["Coltsfoot 2, marshmallow 2, hyssop 2, licorice 1, aniseed 1", "Cough; 1 tsp dried herb per cup, infused, drink often", "BHC Resp"], "node_keys": ["cough_q"]},
     {"cells": ["Thyme, sundew, wild cherry bark, aniseed (1 part each)", "Whooping cough and paroxysmal coughs; hot infusion several times a day", "BHC Resp"], "node_keys": ["cough_spasm"]},
     {"cells": ["Elecampane, Iceland moss, coltsfoot, mullein (1 part each)", "Chronic bronchitis with debility; hot infusion 3x/day", "BHC Resp"], "node_keys": ["cough_chronic"]},
     {"cells": ["Elecampane, echinacea, horehound, mullein (1 part each)", "Chronic bronchitis with infection; up to 5 ml 3x/day plus raw garlic", "BHC Resp"], "node_keys": ["cough_chronic"]},
     {"cells": ["Elecampane, bloodroot, horehound, mullein (1 part each)", "Chronic bronchitis with severe congestion; up to 5 ml 3x/day", "BHC Resp"], "node_keys": ["cough_chronic"]},
     {"cells": ["Elecampane, angelica, yerba santa, yarrow, hawthorn, mullein, yerba mansa, garlic, osha", "Deep Lung Formula for bronchitis", "C14"], "node_keys": ["bronch_acute"]},
     {"cells": ["Gumweed 24, pill-bearing spurge 24, lobelia 12, wild cherry 12, licorice 12, motherwort 12, ma huang 10, aniseed oil 1", "Dyspnea formula for asthma; 5 ml 3x/day", "BHC Resp"], "node_keys": ["asthma_acute"]},
     {"cells": ["Cleavers, red clover, nettle (1 part each) + 2 parts dyspnea formula", "Childhood atopic asthma with eczema; up to 5 ml 3x/day", "BHC Resp"], "node_keys": ["asthma_allergic"]},
     {"cells": ["Bloodroot 1, elecampane 1 + 1 part dyspnea formula", "Emphysema; up to 5 ml 3x/day", "BHC Resp"], "node_keys": ["emphysema"]},
     {"cells": ["Calendula, horsetail, plantain", "Repair tea for chronic respiratory membranes", "C50"], "node_keys": ["asthma_tonic", "cough_chronic"]},
     {"cells": ["Elder, peppermint, yarrow (1 part each)", "Common cold; 1-2 tsp per cup, drink hot often", "BHC Resp"], "node_keys": ["fever_aches"]},
     {"cells": ["Goldenseal 1, echinacea 1 + hourly hot boneset infusion", "Influenza; 2.5 ml tincture every 2 hours", "BHC Resp"], "node_keys": ["fever_aches"]},
     {"cells": ["Fresh ginger 1 oz, coriander seed 1 tsp, 3 cloves, lemon slice, cinnamon stick", "Kitchen remedy to ward off a cold; a cup hot every 2 hours", "BHC Resp"], "node_keys": ["first_signs"]},
     {"cells": ["Chamomile, thyme, oregano (1 part each)", "Steam inhalation; 1 tbsp in a pint of boiling water", "BHC Resp"], "node_keys": ["runny_nose"]},
     {"cells": ["Goldenrod, elder, echinacea, wild indigo (1 part each)", "Sinusitis; 5 ml 3x/day", "BHC Resp"], "node_keys": ["sinusitis"]},
     {"cells": ["Cleavers 2, echinacea 2, wild indigo 1, calendula 1", "Tonsillitis; up to 5 ml 3x/day", "BHC Resp"], "node_keys": ["tonsils"]},
     {"cells": ["Mullein 3, lobelia 1 (strong infusion)", "Tonsillitis fomentation around the neck at night", "BHC Resp"], "node_keys": ["tonsils"]},
     {"cells": ["Ma huang 1, goldenseal 1, eyebright 1, nettle 2, goldenrod 2", "Hay fever; start 2 months before the season", "BHC Resp"], "node_keys": ["hayfever_now"]},
     {"cells": ["Licorice, reishi, astragalus", "Winter tea to prepare for hay fever season", "C49"], "node_keys": ["hayfever_prep"]}
   ]}'::jsonb,
   NULL, 30),

  (v_fc, 'sources', 'Sources', 'Reference', 'What the tags mean. All are from notes already in the app.', NULL,
   '{"columns": ["Tag", "Source"], "rows": [
     {"cells": ["BHC Resp", "BHC Respiratory System materials: disorder notes, specific remedies, and prescriptions"]},
     {"cells": ["P&P", "Priest & Priest, Herbal Medication (specific remedies)"]},
     {"cells": ["herb profile", "Contraindications on the herb''s page in the app"]},
     {"cells": ["C1", "BHC Class 1 - Bancroft Garden Walk"]},
     {"cells": ["C2, C3", "BHC Classes 2-3 - Herbal Actions I and II"]},
     {"cells": ["C5", "BHC Class 5 - Digestion I"]},
     {"cells": ["C8", "BHC Class 8 - Immune System I"]},
     {"cells": ["C9", "BHC Class 9 - Immune System II"]},
     {"cells": ["C13", "BHC Class 13 - Limpia and Respiratory 1"]},
     {"cells": ["C14", "BHC Class 14 - Respiratory 2"]},
     {"cells": ["C15", "BHC Class 15 - Herbs for Children"]},
     {"cells": ["C18", "BHC Class 18 - Cardiovascular System"]},
     {"cells": ["C20", "BHC Class 20 - Reproductive System 1 and Herbal First Aid"]},
     {"cells": ["C23", "BHC Class 23 - Cardiovascular System 2 and Energetics"]},
     {"cells": ["C27", "BHC Class 27 - Nutrition 2 and Herbal Energetics"]},
     {"cells": ["C36", "BHC Class 36 - Constitution I"]},
     {"cells": ["C49", "BHC Class 49 - Respiratory III and Clinical"]},
     {"cells": ["C50", "BHC Class 50 - Respiratory IV and Supplements"]},
     {"cells": ["C58", "BHC Class 58 - Ayurveda"]}
   ]}'::jsonb,
   NULL, 40);

  -- -------------------------------------------------------------------------
  -- Herb terms (auto-links in text)
  -- -------------------------------------------------------------------------
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_fc, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('mullein', 'Verbascum thapsus', 'leaf'::text),
    ('marshmallow root', 'Althaea officinalis', NULL),
    ('marshmallow', 'Althaea officinalis', NULL),
    ('wild cherry bark', 'Prunus serotina', NULL),
    ('wild cherry', 'Prunus serotina', NULL),
    ('elecampane', 'Inula helenium', NULL),
    ('violet', 'Viola odorata', NULL),
    ('licorice', 'Glycyrrhiza glabra', NULL),
    ('fresh ginger', 'Zingiber officinale', NULL),
    ('ginger', 'Zingiber officinale', NULL),
    ('aralia', 'Aralia californica', NULL),
    ('osha', 'Ligusticum porteri', NULL),
    ('grindelia', 'Grindelia squarrosa', 'flowering tops'),
    ('gumweed', 'Grindelia camporum', NULL),
    ('yerba santa', 'Eriodictyon californicum', NULL),
    ('lomatium', 'Lomatium dissectum', NULL),
    ('horehound', 'Marrubium vulgare', NULL),
    ('garlic', 'Allium sativum', NULL),
    ('usnea', 'Usnea spp.', NULL),
    ('lobelia', 'Lobelia inflata', NULL),
    ('plantain', 'Plantago major', NULL),
    ('goldenseal', 'Hydrastis canadensis', NULL),
    ('angelica', 'Angelica archangelica', NULL),
    ('sundew', 'Drosera rotundifolia', NULL),
    ('thyme', 'Thymus vulgaris', 'leaf'),
    ('red clover', 'Trifolium pratense', NULL),
    ('elder', 'Sambucus nigra', 'flower'),
    ('elderberry', 'Sambucus nigra', 'berry'),
    ('aniseed', 'Pimpinella anisum', NULL),
    ('reishi', 'Ganoderma lucidum', 'mushroom'),
    ('schisandra', 'Schisandra chinensis', NULL),
    ('prince seng', 'Pseudostellaria heterophylla', NULL),
    ('gotu kola', 'Centella asiatica', 'aerial parts'),
    ('Iceland moss', 'Cetraria islandica', NULL),
    ('coltsfoot', 'Tussilago farfara', NULL),
    ('calendula', 'Calendula officinalis', NULL),
    ('horsetail', 'Equisetum arvense', NULL),
    ('astragalus', 'Astragalus membranaceus', NULL),
    ('hyssop', 'Hyssopus officinalis', NULL),
    ('lavender', 'Lavandula spp.', NULL),
    ('rosemary', 'Rosmarinus officinalis', NULL),
    ('pine', 'Pinus spp.', 'Needles'),
    ('eucalyptus', 'Eucalyptus spp.', NULL),
    ('cleavers', 'Galium aparine', NULL),
    ('nettle', 'Urtica dioica', 'leaf'),
    ('yerba mansa', 'Anemopsis californica', NULL),
    ('passionflower', 'Passiflora incarnata', NULL),
    ('motherwort', 'Leonurus cardiaca', NULL),
    ('hawthorn', 'Crataegus spp.', 'berry'),
    ('skullcap', 'Scutellaria lateriflora', NULL),
    ('California poppy', 'Eschscholzia californica', NULL),
    ('Irish moss', 'Chondrus crispus', NULL),
    ('echinacea', 'Echinacea spp.', NULL),
    ('andrographis', 'Andrographis paniculata', NULL),
    ('lemon balm', 'Melissa officinalis', NULL),
    ('boneset', 'Eupatorium perfoliatum', NULL),
    ('yarrow', 'Achillea millefolium', NULL),
    ('catnip', 'Nepeta cataria', NULL),
    ('linden', 'Tilia platyphyllos', NULL),
    ('peppermint', 'Mentha piperita', NULL),
    ('wild lettuce', 'Lactuca virosa', NULL),
    ('valerian', 'Valeriana officinalis', NULL),
    ('kava', 'Piper methysticum', NULL),
    ('hops', 'Humulus lupulus', NULL),
    ('Jamaican dogwood', 'Piscidia spp.', 'Root bark'),
    ('goldenrod', 'Solidago virgaurea', NULL),
    ('eyebright', 'Euphrasia spp.', NULL),
    ('oregano', 'Origanum vulgare', NULL),
    ('sage', 'Salvia officinalis', NULL),
    ('chamomile', 'Matricaria recutita', NULL),
    ('mustard', 'Brassica spp.', NULL),
    ('eleuthero', 'Eleutherococcus senticosus', NULL),
    ('maitake', 'Grifola frondosa', 'fruiting body'),
    ('rhodiola', 'Rhodiola rosea', NULL),
    ('slippery elm', 'Ulmus rubra', NULL),
    ('flax', 'Linum usitatissimum', NULL),
    ('wild indigo', 'Baptisia tinctoria', NULL),
    ('red root', 'Ceanothus americanus', NULL),
    ('poke root', 'Phytolacca americana', NULL),
    ('stoneroot', 'Collinsonia canadensis', NULL),
    ('myrrh', 'Commiphora molmol', NULL),
    ('cypress', 'Cupressus sempervirens', NULL),
    ('bergamot', 'Citrus aurantium ssp. bergamia', NULL),
    ('cayenne', 'Capsicum annuum', NULL),
    ('chrysanthemum', 'Flos Chrysanthemi Morifolii', NULL),
    ('tea tree', 'Melaleuca spp.', NULL),
    ('benzoin', 'Styrax benzoin', NULL),
    ('pasqueflower', 'Pulsatilla vulgaris', NULL),
    ('Queen''s delight', 'Stillingia sylvatica', NULL),
    ('fenugreek', 'Trigonella foenum-graecum', NULL)
  ) AS v(term, latin, part);

  PERFORM herbal.validate_flowchart(v_slug);
  RAISE NOTICE '489: loaded flowchart %', v_slug;
END $$;
