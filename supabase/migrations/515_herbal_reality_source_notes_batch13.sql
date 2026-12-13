-- 515: Herbal Reality monographs -> Clinical References, batch 13 (gap fill: 4 HR monographs skipped between
-- batches 2 and 3: Bilberry, Birch, Bitter melon, Bitter orange)
--
-- Same format as 503-514: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Thin HR entry with no traditional-use section: bitter-melon.
-- bitter-orange maps to herb 1639 (Fructus Citri Aurantii, the TCM fruit); the HR monograph centres on the flower,
--   so fruit (zhi shi / zhi ke) uses are labelled.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Bilberry (1160)
-- ============================================================
('bilberry', 'summary', $hr$Cooling, astringent, anthocyanin-rich berry for capillary and venous health, eyes, metabolic health and a hot, inflamed gut.$hr$),
('bilberry', 'clinical_use', $hr$Circulation: long-term support for varicose veins, haemorrhoids, slow-healing bruises, heavy painful legs, Raynaud's, capillary fragility and spider veins; chronic venous insufficiency and oedema (reduces permeability, raises tone); atherosclerosis and high blood pressure; lowers total and LDL cholesterol, raises HDL, inhibits platelet aggregation.
Eyes: eye fatigue, dryness and discomfort (screen use), poor vision, macular degeneration and cataract; diabetic and hypertensive retinopathy.
Metabolic: insulin resistance, metabolic syndrome, type 2 diabetes and obesity-related inflammation.
Digestive: IBS and IBD; diarrhoea with gastric discomfort or nausea (dried berries, tannins); bulk laxative (fresh berries, pectin); fibre strengthens gut barrier and flora.
Nervous: neuroprotective against cognitive decline; protects the blood-brain barrier.$hr$),
('bilberry', 'energetics', $hr$Cooling, astringent and nutritive with a strong affinity for the cardiovascular system; moves heat and inflammation in chronic disease and tones congested tissue. Polyphenols and phenolic acids protect capillary walls from inflammation and free radicals.$hr$),
('bilberry', 'traditional_use', $hr$An astringent healing fruit: topically for haemorrhoids and vaginal inflammation, internally for diarrhoea, dysentery, gut inflammation and acute vomiting (absorptive for a hot digestive tract); mouthwash and gargle for mouth inflammation and ulcers. Reputed to dry breast milk; used for scurvy and, like cranberry, urinary complaints; used in Europe to colour wine and dye wool.$hr$),

-- ============================================================
-- Birch (68)
-- ============================================================
('birch', 'summary', $hr$Cleansing diuretic and bile stimulant that helps clear uric acid and metabolic wastes: for urinary infection and stones, arthritis, gout and chronic skin conditions.$hr$),
('birch', 'clinical_use', $hr$Urinary: urinary infections and inflamed urinary passages; diuretic that increases both urine and electrolyte excretion (water extracts of leaf work best); urinary antiseptic; traditionally kidney and bladder stones and gravel.
Musculoskeletal: rheumatic and arthritic pain and swelling, osteoarthritis and gout (clears uric acid; salicylates give short-term analgesia); fibromyalgia, myalgia and neuralgia.
Digestive: bark stimulates bile, relieving liver congestion and constipation.
Lymph: buds for swollen lymph glands; cellulitis via release of retained wastes.
Skin and hair: eczema, psoriasis and scabies; wounds and sores externally; dandruff and alopecia (promotes hair growth).
Circulation: lipid-lowering and antioxidant.
Research: betulinic acid studied in breast, bladder and gastric cancers.$hr$),
('birch', 'energetics', $hr$Generally cooling, especially the leaves for eruptive and inflammatory conditions, though catkins and bark are more heating. A fast-growing, adaptable pioneer tree whose bright young bark reflects its cleansing nature. Black birch (B. lenta) bark yields a wintergreen-type oil for joint and muscle pain.$hr$),
('birch', 'traditional_use', $hr$Sap tapped from branches in February or early March for urinary diseases, stones, gravel and dropsy, preserved under olive oil or fermented into birch wine; in the 17th and 18th centuries sap and leaf juice were used to dissolve stones and for scurvy and jaundice, with large doses laxative; leaf and bark decoctions washed skin eruptions. Rheumatic and gout uses came from Eastern Europe in the 20th century: Russian steam baths with birch leaves and twig thrashing, buds in vodka for colds, liver and gallstones and rheumatism. Used by Native American and Canadian First Nations peoples; 19th-century uses for colds, scrofula and sores.$hr$),

-- ============================================================
-- Bitter Melon / Karavella (2556)
-- ============================================================
('bitter-melon', 'summary', $hr$Bitter Ayurvedic vegetable renowned for lowering blood sugar and insulin resistance, also anthelmintic, antiviral and useful for urinary stones.$hr$),
('bitter-melon', 'clinical_use', $hr$Metabolic: diabetes; charantin and polypeptide-P lower blood and urine sugar, increase glucose uptake and glycogen synthesis and reduce insulin resistance; clears kapha obstructing the pancreas.
Digestive: anthelmintic and mildly purging, flushing parasites and bacteria; reduces intestinal inflammation; clears bile from the liver.
Antiviral and antimicrobial: including herpes simplex.
Urinary: stones (inhibits crystal formation).
Skin: alterative for inflammatory skin conditions.
Blood: traditional remedy for anaemia, improving absorption and haemoglobin.$hr$),
('bitter-melon', 'energetics', $hr$Bitter and clearing, yet unusually does not aggravate vata. Kindles the fat-metabolising fire (meda dhatu agni) and tissue fires; clears kapha from the water channels; regulates ranjaka pitta, clearing bile via the liver, acid via the urine and toxins via the bowel.$hr$),

-- ============================================================
-- Bitter Orange (1639 fruit)
-- ============================================================
('bitter-orange', 'summary', $hr$Aromatic citrus whose flower calms anxiety and aids digestion, and whose fruit (zhi shi, zhi ke) is a key TCM qi-moving herb for food stagnation, bloating and constipation.$hr$),
('bitter-orange', 'clinical_use', $hr$Fruit (TCM): zhi shi (immature, bitter, pungent, slightly cold) breaks qi stagnation, guides qi downward and clears phlegm: food stagnation with gas and bloating (with hawthorn fruit and barley sprout), bloating after eating from Spleen qi deficiency (with bai zhu), rectal or uterine prolapse (with tonics), constipation and difficult dysenteric diarrhoea (with rhubarb), epigastric distension with cholecystitis (with chai hu), painful chest obstruction such as angina; best where there is heat, avoided in weakness. Zhi ke (mature fruit) is milder for weaker patients.
Peel: abdominal discomfort, bloating, nausea and indigestion (with fennel, ginger or lemon balm); synephrine is a stimulant used for weight loss.
Flower (Western focus of the monograph): stress, tension and acute anxiety; mood (thymoleptic); stress headaches, digestive disturbance, hypertension and palpitations (with motherwort, skullcap, oat straw or ashwagandha); carminative and antispasmodic for abdominal pain and flatulence; expectorant for colds; mild diuretic; neroli oil eases anxiety (menopause, childbirth).
Skin: orange flower water as a cooling, brightening toner.$hr$),
('bitter-orange', 'energetics', $hr$Flower: bitter and cooling with gentle liver stimulation (Stableford calls it warming and moistening); an aromatic carrier that "clears emotional impressions and tension", easing unresolved emotional issues during transformation. Fruit: bitter and cool, strongly moving qi.$hr$),
('bitter-orange', 'traditional_use', $hr$In India the peel is a laxative, stomachic and emmenagogue, and the dried rind treats atonic dyspepsia. Orange flower water was used for scurvy, fever, enlarged spleen and nervous and hysterical disorders; fruit and rind decoctions for wasting with chronic illness and intermittent fever. Persian medicine uses flower and peel hydrosol for nerves, mood, the liver, bloating, dyspepsia, diarrhoea and frequent periods, and as an aphrodisiac. The fruit appears in the Shennong Bencao Jing; the Ben Cao Gang Mu says it "can chase out accumulated food, eliminate phlegm and clear through constipation".$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('bilberry', 1160), ('birch', 68), ('bitter-melon', 2556), ('bitter-orange', 1639)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
