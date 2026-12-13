-- 508: Herbal Reality monographs -> Clinical References, batch 6 (20 HR monographs, Gentian to Helichrysum)
--
-- Same format as 503-507: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Multi-row matches written once: gravel-root -> 117, 2602; hawthorn -> 73 (berry), 1652 (leaf & flower)
-- Thin HR entries with no traditional-use section: gokshura, guduchi, guggul.
-- HR data quirks: guduchi says "specific for hypoglycaemia" right after "lowering blood glucose" (written here as
--   blood sugar regulation in diabetes); guggul has a stray sentence about myrrh's resin and fractures (omitted).
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Gentian (102)
-- ============================================================
('gentian', 'summary', $hr$One of the strongest cold bitters in Western herbalism: a regulating digestive tonic for dyspepsia, poor appetite, sluggish liver and weak assimilation in convalescence.$hr$),
('gentian', 'clinical_use', $hr$Digestive: dyspepsia with pain, burning, bloating or nausea; low stomach acid, poor protein digestion, heaviness; stimulates saliva, gastric juices and bile for fat digestion; gallstones only with a herbalist (obstruction risk); recovery from gut infection; anti-inflammatory in peptic ulcer; digestive dampness (heaviness after meals, sluggishness, white-coated tongue).
Appetite and recovery: anorexia (BHP), loss of appetite after illness or debility; chronic fatigue, convalescence, anaemia and constitutional weakness from poor nutrient absorption; small doses build endurance without over-stimulating.
Liver and hormones: supports toxin and hormone metabolism (PMS, PCOS, endometriosis).
Immune: infectious disease, fever and post-fever recovery; some antifungal activity.
Mood: melancholy and low mood linked to poor digestion ("failure to digest life").
Skin: inflammation linked to poor digestion or liver function.
Use carefully: excess bitters weaken digestion and dry the system; combine with ginger or horseradish for cold, debilitated people.$hr$),
('gentian', 'energetics', $hr$Cold, bitter and gently drying; reduces excess heat, toxicity, dampness and stagnation from poor digestion or bile flow. A regulating bitter that supports rather than forces digestion. Energetically sharpens discernment, physical and emotional, of what is nourishing and what is not.$hr$),
('gentian', 'traditional_use', $hr$Culpeper: "resists putrefaction, poison", a sure preventive against pestilence; strengthens the stomach exceedingly, helps digestion, comforts the heart and prevents fainting; also for sluggish liver and lost appetite. European herbalists applied the powdered root to venomous and dog bites and used it as a vermifuge, and for intermittent or lingering fevers, liver insufficiency and the elderly or depleted.$hr$),

-- ============================================================
-- Ginkgo (165)
-- ============================================================
('ginkgo', 'summary', $hr$Leaf of the oldest living tree species, used to improve cerebral and peripheral circulation, memory and cognition, and inner-ear and eye blood flow.$hr$),
('ginkgo', 'clinical_use', $hr$Nervous: memory and cognitive decline in the elderly, Alzheimer's and vascular dementia, ADHD (supportive); brain fog and fatigue from poor circulation; acute depression or anxiety via better cerebral perfusion; headaches from poor circulation to the head, often with cold hands and feet (investigate frequent or severe headaches).
Ear and eye: tinnitus and vertigo; retinal blood flow, glaucoma and macular degeneration.
Cardiovascular: vasodilation, endothelial protection and vascular tone; hypertension, Raynaud's and intermittent claudication; improves perfusion of ocular, cochlear, skin, brain and coronary vessels and internal organs.
Respiratory: allergic asthma and other inflammatory lung conditions (ginkgolide B).
Cautions: avoid with anticoagulant or antiplatelet drugs and before surgery; one of the most adulterated botanicals, so choose reputable products. Alternatives: gotu kola, rosemary, maca, saffron.$hr$),
('ginkgo', 'energetics', $hr$Neutral in TCM, not disturbing yin-yang balance. Helps Lung qi and astringes the Lungs (breathlessness, chronic cough, asthma), resolves dampness and stagnation from poor blood movement, tonifies the Heart and removes Blood stasis to relieve pain, and clears accumulated phlegm. Its modern TCM role in nourishing the brain ("sea of marrow", Yin Guo Ye Wan) came from Western use.$hr$),
('ginkgo', 'traditional_use', $hr$Native to China, where the seeds (bai guo) were used for cough and wheeze with copious sputum and, per Li Shizhen's Ben Cao Gang Mu, for infections; seeds can cause nausea and toxicity in moderate amounts. Introduced to the West in 1692; the leaf's medicinal value was found by German scientists in 1965, first for peripheral circulation and the German concept of "cerebral insufficiency" (poor memory and concentration, fatigue, low mood, dizziness, tinnitus, headache), then as a neuroprotective. Endangered in the wild; supplies are cultivated.$hr$),

-- ============================================================
-- Ginseng / Panax (14)
-- ============================================================
('ginseng', 'summary', $hr$The original adaptogen and a TCM qi tonic: in short bursts to meet stress and demands, and long term to restore the run-down, convalescent and elderly.$hr$),
('ginseng', 'clinical_use', $hr$Stress and performance: improves mental performance, wellbeing and stress response; switches protective responses on and off efficiently, guarding against exhaustion (soldiers, cosmonauts, students).
Depletion: tonic for the run-down, exhausted, convalescent, injured, elderly and infirm.
Nervous: nervous insomnia, prolonged anxiety, depression, chronic fatigue syndrome; not a stimulant as such, but can aggravate when combined with other stimulants.
Musculoskeletal: muscle regeneration after exertion in the very active and the elderly.
Cardiovascular and metabolic: tonifies the heart and cardiac performance; low-grade circulatory problems; reduces inflammatory markers; hypertension, insulin resistance and type 2 diabetes; lowers cholesterol and lipids.
Reproductive: prostate problems and poor sexual performance in men; depleted libido.$hr$),
('ginseng', 'energetics', $hr$TCM qi tonic supporting active (yang) energy, especially Spleen and Lung qi. Spleen qi deficiency: fatigue and depression with weak digestion, diarrhoea, abdominal tension, prolapse, sallow complexion, pale tongue, frail pulse, possibly dampness. Lung qi deficiency: easy exhaustion, shallow breathing, little speech, spontaneous sweating, pallor, dry skin; acutely for shallow respiration and breathlessness. Also calms the spirit (palpitations with anxiety, insomnia). Fulder proposed that steroid-like ginsenosides modulate the HPA axis.$hr$),
('ginseng', 'traditional_use', $hr$Valued in Asia to maintain mental and physical health into old age and, in higher doses, to meet short-term challenges and recover from illness. Defined in the 1950s as the first adaptogen. 20th-century British herbalism: neurasthenia, neuralgia and depression with low libido. 19th-century Eclectics also used it for asthma and convulsions.$hr$),

-- ============================================================
-- Globe Artichoke (172)
-- ============================================================
('artichoke', 'summary', $hr$Cooling bitter leaf, first choice for stimulating bile, relieving "liverish" digestion and fat or alcohol intolerance, and lowering cholesterol.$hr$),
('artichoke', 'clinical_use', $hr$Liver and gallbladder: choleretic and cholagogue (stools may briefly turn yellower); fat and alcohol intolerance, recurrent gallbladder pain, gallstones and inflammation (contraindicated in biliary obstruction, caution with active stones); MASLD/fatty liver; hangovers.
Digestive: pale, greasy or hard-to-pass stools; constipation unresponsive to usual laxatives (bile softens stool); nausea and vomiting after rich food or alcohol, flatulence, bloating and IBS (with fennel, peppermint or chamomile; with dandelion, burdock or yellow dock for constipation); damp-heat with yellow tongue coat and intolerance of heat and humidity.
Metabolic: lowers cholesterol and triglycerides in hyperlipidaemia, obesity, diabetes and metabolic syndrome; improves phase I and II liver metabolism.
Cardiovascular: reduces dyslipidaemia, endothelial oxidative stress and low-grade inflammation, helping prevent atherosclerosis.
Urinary: mild diuretic.$hr$),
('artichoke', 'energetics', $hr$Cooling bitter that clears the liver, drains dampness and relieves thick, heavy, sluggish stagnation; cools liver heat associated with anger and irritation. For people carrying extra emotional weight or suppressed anger and frustration who struggle to let go, bringing clarity and lightness.$hr$),
('artichoke', 'traditional_use', $hr$Known since antiquity and prized from the 16th to 19th centuries; revived in 20th-century France around the idea of the "crise de foie" (liver crisis). Considered one of the most effective detox remedies for liverish states, gallbladder problems, nausea, fat and alcohol intolerance, related skin problems, jaundice and hepatitis. 19th-century Eclectics used it as a depurative for rheumatism, gout and jaundice, and as a diuretic for oedema, scanty urine and stones.$hr$),

-- ============================================================
-- Goat's Rue (1122)
-- ============================================================
('goats-rue', 'summary', $hr$Drying, cooling European herb for blood sugar regulation, whose guanidine chemistry led to metformin; also a galactagogue and diuretic.$hr$),
('goats-rue', 'clinical_use', $hr$Metabolic: improves insulin sensitivity and lowers blood glucose by reducing gut glucose absorption, regulating liver glucose and increasing uptake in fat and muscle; type 1 and type 2 diabetes, prediabetes and metabolic syndrome, alongside diet and lifestyle; may allow insulin reduction under close medical supervision; protects insulin-producing pancreatic cells; reduces appetite and aids weight loss. Use with diabetic medication only under medical and herbal supervision.
Digestive: pancreatic support where low digestive enzymes cause indigestion or constipation.
Lactation: increases milk flow (with fennel, fenugreek and milk thistle), while addressing other factors affecting supply.
Immune: antibacterial (including S. aureus) and diaphoretic for fevers.
Urinary: diuretic for fluid retention.
Commission E declined approval for lack of evidence, but practitioners use it widely.$hr$),
('goats-rue', 'energetics', $hr$Drying and cooling; balances excess or insufficiency in digestion, metabolism and elimination. Its blood-sugar effect comes from guanidine, the basis for metformin.$hr$),
('goats-rue', 'traditional_use', $hr$Used since medieval times for diabetic symptoms such as frequent urination and intense thirst, and to increase milk yield. Parkinson: powerful against plague and infectious fevers with spots, such as measles and smallpox (German name pestilenzkraut, "pestilence herb"). Culpeper: a foot bath very refreshing for people tired from walking. Research in the 1920s into its blood-sugar effects led to metformin.$hr$),

-- ============================================================
-- Goji / Wolfberry (1548)
-- ============================================================
('goji-berry', 'summary', $hr$Sweet, neutral TCM Blood and yin tonic for Liver and Kidney depletion: nourishes the eyes, strengthens weakness and promotes longevity.$hr$),
('goji-berry', 'clinical_use', $hr$Eyes: blurred or diminished vision, poor night vision, dry eyes, dizziness and vertigo; with chrysanthemum in Qi Ju Di Huang Wan for dry eyes with photophobia or tearing; zeaxanthin (about 15 g daily gives enough) protects retina and lens.
Liver and Kidney deficiency: sore low back and knees, dizziness, tinnitus, weakness, pale complexion, anaemia.
Reproductive: impotence and spermatorrhoea (with rehmannia, cuscuta and eucommia); improves sperm parameters; absent, late or light periods, infertility and menopausal syndrome (Zuo Gui Yin).
Metabolic: "wasting and thirsting" (diabetes); improves insulin secretion and sensitivity and beta-cell proliferation; lowers cholesterol and triglycerides; obesity.
Respiratory: consumptive cough (TB) from Lung and Kidney yin deficiency (with ophiopogon, anemarrhena, fritillaria).
Musculoskeletal: low back, leg and knee weakness.
Research: polysaccharides are antioxidant, anti-ageing, immunomodulating, hepato- and neuroprotective; beta-carotene supports liver and lipids.$hr$),
('goji-berry', 'energetics', $hr$Sweet and neutral; a gentle Blood tonic and important yin tonic for Liver, Kidneys and Lungs, also lightly supporting yang and jing, which makes it useful for overall weakness. Liver Blood and Kidney yin and jing nourish the eyes.$hr$),
('goji-berry', 'traditional_use', $hr$First recorded in the Shennong Bencao Jing (around 100 CE). Called "red raisins" in China and eaten in teas and food for the eyes, longevity and diabetes; folk use of 10 g steamed two to three times daily for diabetes. Traditionally cooked in soups and stews or chewed after steeping, as dried berries can be hard to digest; a daily tea of about 20 g for failing vision.$hr$),

-- ============================================================
-- Gokshura / Tribulus (1507)
-- ============================================================
('gokshura', 'summary', $hr$Cooling Ayurvedic urinary and reproductive tonic: a superb diuretic that prevents stones and nourishes fertility and libido; also for itchy skin of hands and feet.$hr$),
('gokshura', 'clinical_use', $hr$Urinary: bladder and kidney infection, renal colic, kidney stones (inhibits glycolic acid oxidase), urinary retention, cloudy urine and haematuria; soothes urinary membranes; specific for prostate problems and obstructed flow; antimicrobial.
Reproductive: fertility and libido in both sexes; spermatogenesis and virility in men; protodioscin converts to DHEA; strengthens a weak male system including the prostate; rejuvenates uterus and gonads; infertility and impotence with tissue obstruction; lactation.
Skin: hot, irritated, itching skin from toxic congestion in muscle, blood or plasma, especially lesions of the palms and soles, via cooling liver and kidneys.
Nervous: harmala alkaloids with MAOI activity may help balance serotonin in psychological and nervous imbalance.$hr$),
('gokshura', 'energetics', $hr$Cooling and cleansing to kidneys and liver; clears stagnant or toxic accumulations from the urinary system, then supports repair and rejuvenation. Sweet post-digestive effect nourishes reproductive tissue. Named "cow's hoof" for the fruit's shape; kshura also means "scratcher" for its thorns.$hr$),

-- ============================================================
-- Goldenrod (58)
-- ============================================================
('goldenrod', 'summary', $hr$Astringent, diuretic tonic to the mucous membranes of the urinary and upper respiratory tracts: UTIs, stones, sinus catarrh and allergies; a traditional wound herb.$hr$),
('goldenrod', 'clinical_use', $hr$Urinary: acute and chronic infection and inflammation of kidneys, ureters and bladder (nephritis, urethritis, cystitis); kidney trophorestorative; flushes stones and wastes; rutin supports renal microcirculation; as tea with thyme, corn silk, bearberry and couch grass.
Respiratory: sinusitis, allergic rhinitis and nasal catarrh, especially thin, watery mucus with itchy watering eyes (quercetin stabilises mast cells); postnasal drip (with plantain, elderflower, marshmallow; ground ivy for stubborn phlegm); hot infusion as diaphoretic in flu; gargle for laryngitis and pharyngitis.
Fungal: oral and vaginal thrush as mouthwash or douche.
Skin: psoriasis, eczema, herpes and acne via elimination; oedema, swollen ankles and puffy eyes; wash for purulent wounds and ulcers; mouthwash for gum abscess.
Musculoskeletal: infused flower oil for aching muscles; clears wastes in arthritis.$hr$),
('goldenrod', 'energetics', $hr$Drying, astringent and anti-inflammatory; tightens and tones mucosa and smooth muscle. Solidago, "to make whole", reflects sealing wounds. Thriving on dry, poor ground in late summer, it symbolises endurance, resilience, abundance and good news; stems were used as dowsing rods.$hr$),
('goldenrod', 'traditional_use', $hr$Gerard (1597) noted it was prized as an exotic import until found growing in Hampstead Wood, after which "no man will give half a crown for a hundredweight of it". Culpeper: "a sovereign wound herb, inferior to none" for wounds and ulcers; decoction fastens loose teeth; voids gravel and stone; stays bleeding, dysentery and heavy periods. Grieve: painful and heavy periods, warm infusion as diaphoretic, and a spray for diphtheria.$hr$),

-- ============================================================
-- Goldenseal (30)
-- ============================================================
('goldenseal', 'summary', $hr$Bitter, strongly antimicrobial mucous membrane tonic for catarrh anywhere in the body; endangered in the wild, so use cultivated stock or berberine-containing substitutes.$hr$),
('goldenseal', 'clinical_use', $hr$Mucous membranes: excess mucus or catarrh in the respiratory, digestive or reproductive tracts.
Digestive: sluggish digestion and poor appetite (stimulates bile); peptic ulcer and colitis; especially with hepatic symptoms.
Skin and topical: wounds, rashes and fungal infections (tincture in cream or powder); washes for eye, mouth and gum infections.
Reproductive: anti-haemorrhagic in heavy menstrual bleeding despite being a uterine stimulant; douche for thrush and vaginal infections.$hr$),
('goldenseal', 'energetics', $hr$Bitter; soothes and tones membranes and supports digestion, which herbalists treat as central to absorbing nutrients and eliminating toxins.$hr$),
('goldenseal', 'traditional_use', $hr$Used by Indigenous North Americans before colonisation; the Cherokee used it as a stomachic, for sore eyes and as a yellow dye. Pioneers adopted it widely; by 1905 the USDA reported 20,000-30,000 lb supplied yearly. Traditional uses: digestive inflammation, constipation, haemorrhoids, vomiting, dyspepsia, loss of appetite, snuff for nasal catarrh, preventing smallpox scarring; historical use for STDs and in labour is not recommended today.$hr$),

-- ============================================================
-- Gotu Kola (2229)
-- ============================================================
('gotu-kola', 'summary', $hr$Cooling Ayurvedic medhya rasayana and wound healer: restores mind and memory under stress and repairs skin, vessels and nerves.$hr$),
('gotu-kola', 'clinical_use', $hr$Nervous: concentration, memory, learning and recall (long-term use); stress, insomnia and emotional turbulence; acute stress and anxiety; restores function after stress, trauma, illness, head injury or stroke; dementia, chronic fatigue, mental fatigue and cognitive decline; autism spectrum and ADHD (supportive); neuroprotective and promotes nerve regeneration; aids meditation.
Skin: wounds, ulcers and weeping eczema internally and externally; promotes collagen and reduces scarring and fibrosis; eczema, psoriasis, urticaria and acne, especially where stress and inflammation coincide.
Digestive: gastric ulcer and reflux by moderating acidity and enzymes; inflammatory gut conditions with stress.
Cardiovascular: strengthens vessel walls and endothelium; venous insufficiency, varicose veins and haemorrhoids, internally and topically; may reduce plaque.
Musculoskeletal: arthritis, gout and joint inflammation via blood cleansing.$hr$),
('gotu-kola', 'energetics', $hr$Cooling, light, drying and astringent; purifies blood (rakta) of heat. Balances all three doshas, especially pitta-vata aggravation (irritability and anger; anxiety, restlessness, insomnia and exhaustion). Nourishes majja dhatu and sadhaka pitta (intellect and emotional processing); benefits bhrajaka pitta of the skin. One of India's most spiritual herbs, said to balance the brain's hemispheres; shares the name brahmi with bacopa. Associated with longevity.$hr$),
('gotu-kola', 'traditional_use', $hr$About 2,000 years of documented use in India and TCM. In Ayurveda a key medhya rasayana rejuvenating body and nervous system, hastening wound healing and reducing scarring. In TCM used to clear heat and heat-toxin, resolve dampness, treat skin inflammation and promote wound healing.$hr$),

-- ============================================================
-- Gravel Root (117, 2602)
-- ============================================================
('gravel-root', 'summary', $hr$Diuretic root for painful, inflamed or infected urinary tract conditions and gravel, and for chronic gout and rheumatic pain.$hr$),
('gravel-root', 'clinical_use', $hr$Urinary: infection, pain and inflammation of the urinary tract; cystitis, urethritis, dysuria and prostatitis (with pasque flower, analgesics and anti-inflammatories); UTI with demulcents such as corn silk and antiseptics such as thyme or buchu; gravel and stones (traditionally with hydrangea and parsley piert or pellitory-of-the-wall).
Musculoskeletal: osteoarthritis, gout and rheumatism by flushing wastes via the kidneys, often combined with liver remedies to clear wastes through the bowel too.
Quality: buy authenticated stock; it can be hybridised with or adulterated by related species such as boneset.$hr$),
('gravel-root', 'energetics', $hr$Diuretic; helps the body rid itself of waste through the kidneys, hence its name and use for gravel.$hr$),
('gravel-root', 'traditional_use', $hr$Used like its relative boneset for fevers and as a tonic for debility in older people. Cherokee: kidneys, rheumatism, to prepare and tone the womb for labour. Chippewa inhaled vapour of the infusion for colds; Potawatomi used leaf poultices for burns; Navajo used it as a poison antidote. Settlers used it for urinary infection, gravel and stones, as a diaphoretic, and for dropsy, strangury, blood in the urine, gout, rheumatism and chronic kidney and bladder complaints.$hr$),

-- ============================================================
-- Greater Celandine (170)
-- ============================================================
('greater-celandine', 'summary', $hr$Strong bitter cholagogue and antispasmodic for liver and gallbladder stagnation, plus fresh sap for warts; a restricted, practitioner-only herb in the UK (Schedule 20).$hr$),
('greater-celandine', 'clinical_use', $hr$Liver and gallbladder: liver stagnation, jaundice, biliary disease, cholecystitis and gravel; increases bile production and flow and relaxes bile duct spasm (Commission E approved for spastic discomfort of bile ducts and gut); caution with large stones or tumour obstruction.
Digestive: dyspepsia, bloating, early satiety, nausea, belching, epigastric burning, flatulence; constipation with hard, dry or clay-coloured stools not helped by dandelion, burdock or licorice.
Head: migraine and headache from liver and gallbladder tension rising to the occiput and eyes.
Respiratory: dry, hacking cough, whooping cough and bronchitis (antispasmodic).
Skin: fresh orange sap, oil, tincture or ointment for warts and verrucae (several weeks of daily use), corns, herpes sores and ringworm; solar keratosis with turmeric; psoriasis; not on broken skin.
Growths: used by practitioners for tumours, fibroids and endometriosis (experience-based); antimicrobial against MRSA, enterococci, TB and Candida in vitro.
Do not confuse with lesser celandine (Ranunculus ficaria).$hr$),
('greater-celandine', 'energetics', $hr$Bitter; alkaloids (chelidonine, berberine, coptisine) relax smooth muscle by blocking calcium influx and stimulate bile directly in the liver as well as through taste. Emotionally linked to escaping entrapment: worn by defendants in court, root amulets to calm aggression; for those who dominate or abuse power. As a flower essence, sharpens communication and listening and enhances dream interpretation.$hr$),
('greater-celandine', 'traditional_use', $hr$Present in Britain since Roman times and grown near dwellings. 14th-century drink for the blood and jaundice; considered one of the best remedies for hepatic congestion, biliary catarrh, bile duct obstruction, pain under the right ribs extending to the right shoulder blade, bilious headache and liver cough. Gerard and Culpeper dropped the juice (with milk) into the eyes to clear films (not used now, as the sap is caustic; Treben revived it for cataracts). Juice for toothache, wounds, corroding ulcers, warts, corns, ringworm and piles; Felter rated it above arnica as a vulnerary.$hr$),

-- ============================================================
-- Green Tea (149)
-- ============================================================
('green-tea', 'summary', $hr$Cold, bitter, astringent daily beverage that protects vessels and brain, supports metabolism and mood, and clears dampness.$hr$),
('green-tea', 'clinical_use', $hr$Nervous: long-term use helps preserve cognition and memory with ageing; L-theanine raises serotonin, dopamine and GABA for mood, anxiety and depression; caffeine eases fatigue and brain fog; neuroinflammation (chronic fatigue, dementia prevention).
Cardiovascular: EGCG protects the endothelium; lowers cholesterol; helps prevent atherosclerosis and heart disease.
Metabolic: slow metabolism with raised BMI, waist size and other signs of metabolic syndrome; insulin resistance, type 2 diabetes, fatty liver, high cholesterol and blood pressure; part of weight-loss regimes; boosts the body's own antioxidant defences (Nrf2) rather than acting as a direct antioxidant.
Immune: polyphenols modulate innate and adaptive immunity.
Fluids: diuretic for oedema, difficult urination, urinary stones and phlegm.
Skin: inflammatory skin conditions linked to hormonal imbalance.
Best taken as a regular beverage (a coffee substitute) for prevention rather than a quick fix.$hr$),
('green-tea', 'energetics', $hr$Bitter and astringent (tannins), drying dampness by promoting urination. TCM: a cold herb that strongly purges fire: high fever, red face and eyes, thirst, severe headache and irritability in the upper body.$hr$),
('green-tea', 'traditional_use', $hr$Central to Chinese, then Japanese and Korean, social life for nearly two millennia; the earliest tea ceremonies (cha dao, "the way of tea") date to the Tang dynasty about 1,200 years ago. Brought to Europe in the 16th century and first promoted in tea houses as a tonic; black tea overtook green in Britain in the 18th century, and the East India Company introduced tea growing to India.$hr$),

-- ============================================================
-- Guduchi (18)
-- ============================================================
('guduchi', 'summary', $hr$Ayurvedic "amrita", the protector of the body: a rejuvenative that detoxifies through the liver, regenerates liver tissue and modulates immunity.$hr$),
('guduchi', 'clinical_use', $hr$Liver: hepatocyte regeneration after damage from alcohol, chemicals, drugs or chronic illness; viral hepatitis; fibrosis; protecting the liver during hepatotoxic medication.
Immune: activates macrophages, antibodies and phagocytosis; autoimmune and inflammatory disease; supportive in cancer and AIDS.
Musculoskeletal: gout, arthritis and inflammatory joint conditions by clearing toxins and uric acid through the urine.
Skin: suppurative and inflammatory skin (eczema, psoriasis, lupus, burning sensations), including from alcohol or drug use.
Digestive: constipation, intestinal bleeding, haemorrhoids and dysentery; candida-like dysbiosis with bloating, flatulence and malabsorption.
Metabolic: regulates blood sugar in diabetes.
Nervous: calms nervous irritation from congestion.
Reproductive: male sexual dysfunction from excess heat.$hr$),
('guduchi', 'energetics', $hr$Bitter, astringent and pungent, heating, yet sweet post-digestively: bitter and astringent clear pitta and kapha, heat burns toxins (ama), and the sweet aftereffect regulates vata and nourishes reproductive fluids (aphrodisiac). Rejuvenates by first cleansing, removing toxicity without weakening the body; an alterative improving blood quality. It regrows from any replanted piece of stem, reflecting its regenerative nature; "amrita" refers to Indra's life-restoring nectar.$hr$),

-- ============================================================
-- Guggul (877)
-- ============================================================
('guggul', 'summary', $hr$Ayurvedic resin that "scrapes" accumulations from vessels, joints and tissues: lowers LDL and triglycerides, aids weight loss and eases arthritic inflammation.$hr$),
('guggul', 'clinical_use', $hr$Cardiovascular and metabolic: guggulsterone lowers LDL cholesterol and triglycerides; protects vessels against atherosclerosis; ischaemic heart disease, angina and congestive heart failure (improves blood flow, reduces clots); obesity and weight management via enhanced thyroid function and fat metabolism; diabetes.
Musculoskeletal: arthritic pain and swelling.
Reproductive: endometriosis, PCOS and clots; regulates the cycle; strong emmenagogue.
Skin and mucosa: acne (outperformed antibiotics in trials); chronic, stubborn lesions; mouth ulcers; promotes granulation and healing; reduces lipomas, dead tissue and growths.
Immune: raises white cells; infections with pain and inflammation, notably dental, skin, throat and lung infections.$hr$),
('guggul', 'energetics', $hr$Resinous and anti-inflammatory; its key quality is "scraping" toxic deposits and accumulations from the channels, joints and tissues, indicating it wherever accumulation underlies disease.$hr$),

-- ============================================================
-- Gymnema (2232)
-- ============================================================
('gymnema', 'summary', $hr$Cooling, drying "sugar destroyer" that lowers blood glucose, blocks sweet taste and cravings, and helps regenerate pancreatic beta cells.$hr$),
('gymnema', 'clinical_use', $hr$Endocrine: type 1 diabetes as a pancreatic trophorestorative (regenerates beta cells, can reduce insulin needs clinically); type 2 diabetes, prediabetes, hyperglycaemia and metabolic syndrome; diabetic complications (neuropathy, retinopathy, kidney and cardiovascular damage); increases insulin secretion and glucose uptake, reduces gut glucose absorption and liver glucose release. Adjust diabetic medication to avoid hypoglycaemia; diet and lifestyle remain essential.
Cravings and weight: a few drops of tincture, leaf tea or chewed leaf blocks sweet taste for 1-3 hours, reducing sugar cravings and excessive appetite; supports weight loss in obesity.
Cardiovascular: lowers cholesterol and triglycerides by increasing their faecal excretion; improves lipids, glycaemic control, blood pressure and body measures.
Digestive: mild laxative for constipation and related haemorrhoids.
Respiratory: antitussive in asthma, bronchitis and breathlessness.
Sustainability: hard to grow outside the tropics; goat's rue is a European alternative.$hr$),
('gymnema', 'energetics', $hr$Cooling and drying with a sour taste. Gymnemic acids resemble sugar and occupy sweet receptors on the tongue and glucose receptors in the gut; the peptide gurmarin also numbs sweet taste.$hr$),
('gymnema', 'traditional_use', $hr$Used in Ayurveda for diabetes for about 2,000 years; leaf tea for diabetes, obesity and sugar cravings. Also traditionally for arthritis, as a diuretic, and for anaemia, osteoporosis, high cholesterol, asthma, constipation, infections and indigestion. The powdered root was an emetic, expectorant and painkiller, and root juice treated snakebite.$hr$),

-- ============================================================
-- Haritaki (1556)
-- ============================================================
('haritaki', 'summary', $hr$Tibetan "king of medicines" and a third of triphala: a rejuvenative that both purges and astringes, cleansing and toning the whole digestive tract and balancing all three doshas.$hr$),
('haritaki', 'clinical_use', $hr$Digestive: kindles agni and clears ama; constipation (sennosides, about 6 g) and diarrhoea (tannins, about 2 g); dysentery and infections from parasites, amoebae, Shigella or yeast; dysbiosis, flatulence, borborygmus; peptic ulcer, leaky gut, malabsorption and prolapse. Combinations: psyllium and hemp seed for vata constipation, amla for pitta, bibhitaki and pippali for kapha, cardamom and fennel for bloating; chewing the bark aids digestion.
Respiratory: wet, kapha-type coughs, bronchitis, catarrh, asthma, laryngitis, rhinitis, breathlessness, weak voice (with pippali).
Cardiovascular: lowers cholesterol (traditionally with honey) and blood pressure; protects heart and arteries; gout.
Urinary: dysuria, retention, stones and kapha-type diabetes.
Eyes and mouth: wash for eye inflammation and conjunctivitis; gargle for sore throat, stomatitis, gingivitis and periodontal disease.$hr$),
('haritaki', 'energetics', $hr$Contains five of six tastes (all but salty), balancing pitta (sweet, bitter, astringent), kapha (astringent, bitter, pungent) and vata (sour, sweet, pungent). Prabhava: balances all doshas and nourishes while purging; sweet post-digestive effect nourishes shukra dhatu and immunity. A yogavahi that enhances other herbs. Decoction is more astringent, tincture or powder more laxative; unripe fruit more laxative and less rejuvenating. Nourishes brain and nerves.$hr$),
('haritaki', 'traditional_use', $hr$Named for Hara (Shiva) and called abhaya, "fearless" of disease; said to have sprung from a drop of the nectar of immortality. The Medicine Buddha is shown holding it. Taken with rock salt for kapha, sugar for pitta and ghee for vata, and with warm water as a laxative; cooked with castor oil (gandharva haritaki) as a demulcent purgative for vata.$hr$),

-- ============================================================
-- Hawthorn (73 berry, 1652 leaf & flower)
-- ============================================================
('hawthorn', 'summary', $hr$Sweet, cooling, amphoteric heart tonic that normalises blood pressure and rhythm, protects the heart muscle and soothes the emotional heart in grief and stress.$hr$),
('hawthorn', 'clinical_use', $hr$Cardiovascular: moderately high blood pressure (safe regularly and alongside most medications with herbalist guidance), also hypotension; mild angina, intermittent tachycardia and benign arrhythmia (with motherwort or lime flower); dilates coronary arteries, protects against ischaemia and improves cardiac energy use (positive inotrope); mild congestive heart failure, coronary artery disease, degenerative heart conditions and recovery after heart attack; peripheral circulation in chilblains, atherosclerosis and Raynaud's (with cinnamon or ginger; with yarrow, mistletoe or ginkgo for tension); mild diuretic. Berries act more on vessels and blood pressure, flowers more on peripheral circulation.
Nervous: stress with palpitations and hyperventilation; anxiety and sleeplessness with heart sensations (with motherwort and skullcap, plus restoratives such as oat straw or ashwagandha).
Emotional: grief, loss and depressive states.$hr$),
('hawthorn', 'energetics', $hr$Sweet and cooling; astringent and toning yet demulcent and soothing to mucosa. Like other rose-family plants it tones and moderates tension, strengthening the boundary tissues (epithelium, endothelium) and emotional boundaries. Amphoteric: restores balance to tense, excited vascular tissue.$hr$),
('hawthorn', 'traditional_use', $hr$The "mayflower" was a sacred, magical tree in Europe, central to spring rituals of renewal, fertility and love; fruit and leaves were eaten as "bread and cheese". Folk use for fevers; Parkinson (1640) for dropsy; over time its greatest value was found to be for "matters of the heart". Early American herbalists used it for endocarditis, myocarditis, pericarditis, irregular heartbeat and breathless elderly patients with a weak heart. In Asia local species were used for dyspepsia and diarrhoea (charred as intestinal charcoal); Native Americans had digestive, gynaecological and obstetric uses.$hr$),

-- ============================================================
-- He Shou Wu / Fo Ti (2625)
-- ============================================================
('he-shou-wu', 'summary', $hr$TCM longevity herb of "raven-haired Mr He": processed root tonifies Liver and Kidney Blood and jing for greying hair and ageing, the vine calms the spirit for sleep; raw root carries liver toxicity concerns.$hr$),
('he-shou-wu', 'clinical_use', $hr$Ageing (processed root): premature greying and hair loss, dizziness, blurred vision, sore lower back and knees, nocturnal emissions, insomnia and dry skin; modern ageing disorders: high cholesterol, atherosclerosis, angina, coronary heart disease and hypertension (often raw and processed root with red sage).
Sleep (vine, ye jiao teng): insomnia, dream-disturbed sleep and nightmares; pain in the extremities with Blood deficiency; external wash for itching.
Skin: vine for dry, itchy eczema; processed root for dryness and hair; raw root for abscesses, scrofula, goitre, neck lumps and chronic pus-filled ulcers from fire toxins.
Raw root: moistens the bowels in Blood-deficient constipation; chronic malarial fevers with qi and Blood deficiency (with licorice, or in He Ren Yin with ginseng, dang gui, tangerine peel and ginger).
Caution: the raw root is more likely to cause liver damage; avoid high doses or long-term use and monitor.$hr$),
('he-shou-wu', 'energetics', $hr$Raw root: bitter, sweet, astringent, neutral; enters Liver, Heart and Large Intestine; purges and resolves toxicity yet still tonifies Blood. Processed root: same tastes, slightly warm; enters Liver and Kidneys; a balanced tonic, warm but not drying, tonifying but not stagnating. Vine: sweet, slightly bitter, neutral; nourishes Heart and Liver, calms shen and settles the hun. "Hair is the outgrowth of blood" (Li Shizhen), and blood and essence are linked, so greying reflects declining jing.$hr$),
('he-shou-wu', 'traditional_use', $hr$Tang dynasty writer Li Ao tells of He Tianer, born sterile, who saw the vines intertwine at night ("nocturnal commingling vine"), ate the root daily, fathered sons and lived to 160; his grandson reached 130 with no grey hair, becoming "raven-haired He". The plant's night-time movement guided its use for restoring essence, fertility and sleep.$hr$),

-- ============================================================
-- Helichrysum (831)
-- ============================================================
('helichrysum', 'summary', $hr$Mediterranean "everlasting" essential oil, strongly anti-inflammatory and skin-regenerating: a first choice for bruising, scars and musculoskeletal injury, and calming for stress.$hr$),
('helichrysum', 'clinical_use', $hr$Skin and injury: bruising and haematoma (antihaematomic), tissue trauma, scars (cicatrisant, di-ketones), post-surgical healing, abscesses, acne, boils and burns; one of the few oils safe to apply neat.
Musculoskeletal: arthritis, fibromyalgia, strains and sprains; reduces oedema; astringent to deep tissues.
Nervous: stress, anxiety, suppressed anger, agitation and sluggishness; PTSD, shock, anxious depression, addiction and co-dependency (with clary sage, grapefruit, eucalyptus); promotes calm, acceptance, patience and inner strength.
Respiratory: expectorant and mucolytic steam inhalation for thick mucus; relaxes the lungs in asthma and whooping cough; allergic inflammation.
Digestive: early research on metabolic and gut conditions.$hr$),
('helichrysum', 'energetics', $hr$Restorative and relaxant, physically and emotionally. Corsican oil, rich in italidione, is prized. TCM: sweet, neutral to cool; activates qi and Blood with a circulating movement, reducing stagnation and pain and nourishing Heart yin.$hr$),
('helichrysum', 'traditional_use', $hr$Traditionally taken as an infusion or decoction for chronic bronchitis, asthma and whooping cough, liver function, burns, psoriasis and inflammatory bowel disease (antispasmodic on the ileum). Popularised as an essential oil in the 1960s-80s by French aromatic physicians Penoel and Franchomme, who were struck by its effect on tissue trauma and severe bruising; Santini's 1940s-50s studies noted improved coughs and bronchial secretions.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('gentian', 102), ('ginkgo', 165), ('ginseng', 14), ('artichoke', 172), ('goats-rue', 1122),
  ('goji-berry', 1548), ('gokshura', 1507), ('goldenrod', 58), ('goldenseal', 30), ('gotu-kola', 2229),
  ('gravel-root', 117), ('gravel-root', 2602), ('greater-celandine', 170), ('green-tea', 149), ('guduchi', 18),
  ('guggul', 877), ('gymnema', 2232), ('haritaki', 1556), ('hawthorn', 73), ('hawthorn', 1652),
  ('he-shou-wu', 2625), ('helichrysum', 831)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
