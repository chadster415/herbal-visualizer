-- 503: Herbal Reality monographs -> Clinical References (test batch of 10 herbs)
--
-- Source: herbalreality.com monographs, downloaded 2026-12-10 (App/Herbal Reality/monographs/{slug}.json).
-- Content is condensed and paraphrased from the monograph fields:
--   summary          <- herb_summary + overall monograph
--   clinical_use     <- what_can_i_use_it_for + what_practioners_say (one line per body system)
--   energetics       <- into_the_heart_of
--   traditional_use  <- tradtional_uses
-- Not carried over: research, recipe, how_does_it_feel, did_you_know, safety (handled elsewhere).
-- Data fixes: Ashwagandha's monograph repeats a nausea/vomiting paragraph copied from Ginger (omitted);
-- Rosemary's calls rosmarinic acid a volatile oil (omitted).
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.sources (short_name, display_name, full_title, authors, url)
VALUES ('herbal_reality', 'Herbal Reality', 'Herbal Reality herb monographs', 'Herbal Reality practitioner writers', 'https://www.herbalreality.com')
ON CONFLICT (short_name) DO NOTHING;

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT v.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Chamomile (84) - herbalreality.com/herb/chamomile
-- ============================================================
(84, 'summary', $hr$Gentle cooling, relaxing aromatic for stress-driven digestive upset at any age; a first choice for sensitive people and children.$hr$),
(84, 'clinical_use', $hr$Digestive: carminative, antispasmodic and anti-inflammatory for indigestion, colic, flatulence, bloating, cramping, functional dyspepsia, nervous diarrhoea, inflammatory bowel conditions and gastric ulcer; flavonoids relax GI smooth muscle.
Nervous: nervine, mild sedative and anxiolytic (apigenin acts on GABA-A) for restlessness, irritability, anxiety-driven insomnia and general nervous tension.
Children: tea is the safest form; colic, insomnia, anxiety, diarrhoea, unsettled babies and teething.
Reproductive: dysmenorrhoea, amenorrhoea and menopausal symptoms.
Respiratory: steam inhalation for sinusitis, catarrh, bronchitis, chronic asthma, hay fever and flu; reduces airway inflammation and muscular tension.
Skin: cream, wash or ointment for eczema, dermatitis, wounds, burns, nappy rash, bites and stings; flowers in children's baths for sleep and childhood eczema.
Eyes: cooled infusion as a compress for sore, red, irritated eyes.$hr$),
(84, 'energetics', $hr$Cooling, gently astringent and drying, relaxing and aromatic; suited to tension, inflamed states and nervous hypersensitivity. Dries excess secretions on respiratory and digestive mucosa. Wood describes an affinity for the gut-brain axis, soothing both ends equally. Galenic tradition calls it warming; others resolve this as warming to digestion but cooling to inflammation. Matricin converts to blue chamazulene in hot water; apigenin calms an overactive nervous system.$hr$),
(84, 'traditional_use', $hr$Culpeper placed it under the sun: warming, drying and strengthening to the stomach, restoring cold, stagnant, weak digestion; tea for wind, cramping, bloating and colic. The Eclectics used it for nervous irritability arising from pain or spasm, specifically infant colic, digestive irritability and teething. Applied topically for skin inflammation and wound healing.$hr$),

-- ============================================================
-- Ashwagandha (20) - herbalreality.com/herb/ashwagandha
-- ============================================================
(20, 'summary', $hr$Ayurvedic rasayana and adaptogen for stress that has run on into fatigue, depletion, poor sleep and weakened immunity; strengthens and calms at the same time.$hr$),
(20, 'clinical_use', $hr$Stress response: primary herb for Selye's general adaptation syndrome; improves mental performance and resilience under pressure and aids recovery afterwards; the "adrenal exhaustion" picture.
Sleep: chronic insomnia arising from depletion.
Immune: chronic low immunity and recurrent infection, protection from immunosuppressive drugs or lifestyle, raises white cell counts; chronic inflammatory and arthritic conditions; cancer support.
Muscle: reduces inflammation and builds tone; muscle weakness, low body weight, emaciation, anaemia, convalescence, athletic exertion, slow-developing children and the elderly; heart and uterine tonic.
Reproductive: male fertility (sperm count, motility, sexual performance) and libido in both sexes; vata-type deficient menstrual imbalance with uterine spasm (dysmenorrhoea, amenorrhoea).
Endocrine: regulates thyroid in both hypo- and hyperthyroidism; long-term menopausal hot flushes from depletion.$hr$),
(20, 'energetics', $hr$A rasayana (rejuvenative) that nourishes mind and vigour in weak, debilitated or exhausted states; one of Ayurveda's most prized. Unusual in being both a tonic and an adaptogen: it strengthens an exhausted or agitated nervous system while calming it, restoring energy through deeper sleep (somnifera means sleep-inducing).$hr$),
(20, 'traditional_use', $hr$Called a medhya rasayana in Ayurveda (promotes learning and memory). Given with pungent, heating herbs such as ginger and long pepper to increase its tonic effect. The root was used for inflammation, skin and respiratory conditions, building strength in sick children and the elderly, and sleep. Galactagogue in Ayurveda and South-East Asian medicine; a 1990 WHO manual gives 0.5 g powder twice daily with milk for insufficient lactation.$hr$),

-- ============================================================
-- Calendula (70) - herbalreality.com/herb/calendula
-- ============================================================
(70, 'summary', $hr$Warming, drying lymphatic and wound healer: first choice for swollen upper-body lymph nodes, weeping inflamed skin and first aid, with a bitter action on the liver.$hr$),
(70, 'clinical_use', $hr$Lymphatic: swollen nodes (especially in the neck after unresolved throat infection), lymphoedema, congestive stagnant states with water retention; infusion through the day or tincture in acute infection; part of holistic cancer support. Long-standing swollen nodes need medical review.
Skin and first aid: bruises, abrasions, slow-healing wounds, burns, bites, stings, sunburn, acne, athlete's foot, ringworm, shingles, nappy rash, sprains; an infusion wash cleans grit from wounds. In eczema and dermatitis it suits weeping, damp, inflamed presentations and may be too drying for scaly, dry ones.
Mouth, throat and eyes: high-alcohol tincture as a mouthwash for inflamed gums, ulcers and sore throat; gargle for laryngitis; infusion only as an eyewash for tired eyes and styes.
Digestive: inflammation and ulceration of the upper gut (gastritis, reflux oesophagitis); bitter and choleretic, supporting the liver in jaundice, hepatitis and cirrhosis alongside liver herbs; powder or high-alcohol extract in dysbiosis and candida regimes.
Hormonal: PMS linked to poor hepatic clearance of hormones.
Cardiovascular: tones veins; poor circulation, varicose veins, haemorrhoids, internal bleeding from injury.$hr$),
(70, 'energetics', $hr$Warm in the first degree in Greek terms and hot and dry in Western terms: warms cold, damp tissue and drives lymphatic congestion out through the skin by diaphoresis; useful in deep fevers. A classic cicatrizer that knits exposed tissue, and a safer choice than comfrey for broken skin.$hr$),
(70, 'traditional_use', $hr$Best known as a healing astringent able to staunch bleeding, for infected, slow-healing, discharging or bleeding wounds; a Dr Reynolds praised calendula compresses for gunshot wounds in the American West (1886). Used for infection and erosion of the upper digestive tract and, for its bitterness, jaundice and liver disease. Topically for fungal infections, gum disease and sore throat; ointment for broken capillaries and sunburn.$hr$),

-- ============================================================
-- Echinacea (26) - herbalreality.com/herb/echinacea
-- ============================================================
(26, 'summary', $hr$The practitioner's go-to for infection, working mainly through innate immunity at mucosal surfaces, with a special focus on the throat and upper airways.$hr$),
(26, 'clinical_use', $hr$Respiratory: prevention and treatment of colds, flu, tonsillitis, pharyngitis, laryngitis, sinusitis and middle ear pain; most effective taken at first onset and every two hours after; also chronic respiratory infection and whooping cough.
Immune: acute and chronic bacterial, viral, protozoal and fungal infections (including candida and thrush), especially on accessible surfaces such as the upper gut; stimulates macrophages, NK cells and T and B lymphocytes; recurrent infection, low immunity, post-viral fatigue, convalescence and being run-down from stress or overwork; also moderates allergy and hypersensitivity. A complement to, not a substitute for, conventional treatment.
External: mouthwash for gum disease and mouth and throat inflammation; boils, carbuncles, abscesses, infected wounds and bites; hot, irritated skin (eczema, psoriasis); douche for vaginal infection.$hr$),
(26, 'energetics', $hr$Defends from the outside in by mobilising defences at mucosal surfaces. Alkylamides (isobutylamides), concentrated in the root, produce the characteristic tingling and numbing of the tongue that marks good quality; they modulate cytokine production in white cells near the mucosa and activate CB2 cannabinoid receptors.$hr$),
(26, 'traditional_use', $hr$Native peoples used it for more ailments than any other plant (Gilmore): snakebite and other venomous bites, septic and poisoned conditions, burns, wounds, toothache and sore throat. The Eclectics adopted E. angustifolia root, prized for its alkylamide tingle and salivation. Madaus found it the leading US home remedy for infection in the 1930s and, because angustifolia was hard to cultivate, built a German medicine from E. purpurea aerial parts. It remained the most popular US infection remedy until antibiotics arrived after WWII.$hr$),

-- ============================================================
-- Ginger (124) - herbalreality.com/herb/ginger
-- ============================================================
(124, 'summary', $hr$Hot, pungent antidote to cold: for any symptom worse with cold and damp and better with heat, especially in digestion, circulation and the airways.$hr$),
(124, 'clinical_use', $hr$Digestive: weak, slow or congested digestion; nausea and vomiting (motion sickness, pregnancy, post-operative); colic, bloating, flatulence; recovery from illness. Dry ginger stimulates congested digestion; fresh calms a nervous digestion and is laxative in IBS-type constipation.
Circulation: increases peripheral circulation, vasodilation and sweating; fresh is more peripheral and diaphoretic (fevers), dry more central and thermogenic.
Respiratory: colds with congested airways and productive coughs with phlegm; partners well with cinnamon.
Musculoskeletal: aches, pains and spasms; joint health (in Ayurvedic guggul formulas such as Yograj guggul); oil or ointment externally for pain and inflammation.
Reproductive: menstrual cramps that are relieved by a hot water bottle (fresh ginger tea); increases milk supply.
Metabolic: part of regimes for metabolic syndrome and prediabetes.
Caution: it does not suit everyone; stop if it feels uncomfortable rather than persisting.$hr$),
(124, 'energetics', $hr$Strongly warming and pungent. Shogaols and gingerols drive peripheral arterial circulation and clear congestion, bringing more blood to the tissues. Raises mucosal blood flow in the airways (loosening mucus) and the gut (improving secretions); volatile oils add antispasmodic action against colic, nausea and vomiting. In Ayurvedic terms it clears ama from the blood and kindles agni.$hr$),
(124, 'traditional_use', $hr$China: sheng jiang (fresh; most dispersing, short-acting; toxicity, food poisoning, sweating in fevers), gan jiang (dried; longer-lasting, for poor tone, congestion, debility, cold limbs, pale complexion, undigested food in the stool) and pao jiang (quick-fried; strongest and least dispersing, conserves energy and stops bleeding: recurrent nosebleeds, spitting blood, mid-cycle uterine bleeding). Ayurveda calls it vishwabhesaja, "universal medicine": digestion, chronic rheumatism, venomous bites, colds and flu. European and early American practitioners used it as an appetite stimulant and carminative for sluggish digestion, for debility, nervous exhaustion and poor circulation, and as a diaphoretic and mucus mover in colds; early American physicians favoured it for menstrual cramps.$hr$),

-- ============================================================
-- Lemon Balm (134) - herbalreality.com/herb/lemon-balm
-- ============================================================
(134, 'summary', $hr$Cooling, fragrant mint-family nervine for stress felt as tension in the nerves, heart and gut; gentle enough for children.$hr$),
(134, 'clinical_use', $hr$Nervous: sympathetic excess; anxiety, nervous agitation, irritability, restlessness, insomnia and mild depression; nerve pain (fibromyalgia, neuralgia, numbness); improves memory and clarity while calming (exam stress).
Digestive: indigestion, flatulence, intestinal cramping, IBS and heartburn made worse by stress; aids fat digestion; children may prefer its taste to chamomile.
Cardiovascular: palpitations, hyperventilation, angina and raised blood pressure from sympathetic overactivity; gentle circulatory tonic and peripheral vasodilator.
Respiratory: relaxant for asthma and spasmodic coughs; diaphoretic to manage viral fevers.
Antiviral: herpes simplex 1 and 2; diluted essential oil or cream topically for cold sores, tea or tincture systemically.
Endocrine: improves lipid ratios in diabetes.$hr$),
(134, 'energetics', $hr$Cooling, with sour, sweet and bitter tastes; for nervous irritation with heat and tension. Picture: tense, excited tissue, sharp or irregular pulse, palpitations, raised blood pressure and a bright red or pink tongue, heat rising from prolonged stress. Galenic: relieves choleric excess and heat of the heart, and melancholy by moving stagnant vapours of the heart. Volatile oils modulate GABA-A. Ayurveda: cools pitta; a medhya herb for sadhaka pitta disturbance (anxiety, fear of failure, low self-esteem, insomnia); clears pitta from rasa and rakta dhatus and cools the eyes and mutravaha srotas.$hr$),
(134, 'traditional_use', $hr$A home fever remedy for its diaphoretic action. Culpeper said it makes the mind and heart merry and revives the heart; long used to lift gloom and despair. Used for fertility, in love potions and as an aphrodisiac, especially where libido is suppressed by stress, anxiety or sexual trauma, helping women reconnect with a sense of wholeness.$hr$),

-- ============================================================
-- Yarrow (44) - herbalreality.com/herb/yarrow
-- ============================================================
(44, 'summary', $hr$Ancient first-aid and household herb with dual energetics that regulates blood and circulation: stops bleeding, moves stagnation, breaks dry fevers and tones vessels, gut and pelvic tissue.$hr$),
(44, 'clinical_use', $hr$Fever and respiratory: colds and flu with a dry fever; opens peripheral microcirculation to bring on a sweat and break the fever, classically with elderflower and peppermint; decongestant for phlegm and sinusitis.
Cardiovascular: tonic to heart and vessels, restoring tone and elasticity; flavonoids reduce platelet adhesion and improve endothelial function; varicose veins, haemorrhoids, thrombotic conditions with hypertension; key vasodilator in hypertension formulas alongside hawthorn, garlic, lime flower and adaptogens.
Digestive: bitter-aromatic stimulant for appetite, bile flow and fat digestion; hepatic portal congestion (with haemorrhoids); astringent tonic to gut mucosa; antispasmodic for colic, stomach cramps, nervous dyspepsia and gastritis.
Genitourinary: emmenagogue and menstrual regulator via pelvic circulation, yet also reduces heavy bleeding; dysmenorrhoea; uterine prolapse and fibroids from poor perfusion; prostatitis and early BPH; urinary antimicrobial and diuretic for UTI and cystitis.
Skin and first aid: wounds and ulcers; cineol is antiseptic and azulene promotes granulation; best fresh; chewed or macerated poultice in the field, salve for wounds, haemorrhoids and varicosities; mouthwash for bleeding gums; scalp rinse with nettle and rosemary for hair growth.$hr$),
(44, 'energetics', $hr$Dual energetics: warming (aromatic, draws heat to the core) and cooling (moves blood to the skin and releases heat through sweat); drying or fluid-promoting as needed. Wood: "both cooling and warming, fluid generating and controlling", so it normalises opposite conditions. Regulates blood flow both ways: staunches bleeding yet moves stagnant blood (bruising, varicosities, thrombosis), brings on menses or curbs heavy flow. A protective warriors' herb that strengthens boundary tissues (skin, mucosa, endothelium), physically and emotionally.$hr$),
(44, 'traditional_use', $hr$Pollen has been found in burial caves up to 60,000 years old. Named for Achilles, who used it on soldiers' wounds; old names Soldier's Woundwort and Knight's Milfoil. Culpeper: drying and binding, restrains violent bleeding, heals wounds, inflammations, ulcers, fistulas and moist discharges, and eases cramps. Cherokee, Iroquois and Mohegan peoples used it as a digestive aid and for swellings.$hr$),

-- ============================================================
-- Skullcap (142) - herbalreality.com/herb/skullcap
-- ============================================================
(142, 'summary', $hr$Cooling, restorative nervine for frayed, depleted, "tired and wired" nervous systems; calms without dulling the mind.$hr$),
(142, 'clinical_use', $hr$Nervous: trophorestorative for long-term stress, burnout, overwork and emotional strain; best in chronic rather than acute states; sympathetic overdrive and prolonged high cortisol; insomnia with ruminating thoughts; low mood (thymoleptic); with ashwagandha, St John's wort or schisandra for exhaustion; a tincture can be carried for acute panic.
Tension and spasm: tension headaches, tight neck, shoulders and lower back, tremors, twitching, leg cramps, neuralgia, epilepsy.
Withdrawal: alcohol, barbiturates and tranquillisers; baicalin and baicalein enhance GABA-A activity without benzodiazepine-like depression.
Reproductive: stress-worsened dysmenorrhoea (with black haw or cramp bark); endometriosis pain and sleep disturbance (with peony); PMS and PMDD mood symptoms (anxiety, irritability, anger, despair, panic); menopausal low mood with vitex or black cohosh; hot flushes with sage; postpartum depression.
Cardiovascular: palpitations, stress-related hypertension, fast heart rate, emotional tightness in the chest.
Digestive: stress-related IBS and gut spasm from gut-brain dysregulation.$hr$),
(142, 'energetics', $hr$Cooling, drying, relaxing and restorative; nurtures the nerves back to balance rather than numbing feelings. Clears the excess dampness behind looping thoughts; unlike hops it brings clarity rather than sedation. Ayurveda: lowers pitta and heat-driven emotions (anger, hatred, irritation), anchors tense vata; sattvic, often paired with gotu kola. TCM: regulates Heart qi constrained from deficiency, calms the shen, treats deficiency-type internal wind (tremor, twitching, convulsions) and Heart yin deficiency with agitation.$hr$),
(142, 'traditional_use', $hr$Native American uses included breast pain, promoting menstruation, expelling the placenta, ceremonies marking girls' transition to womanhood, stress, insomnia, PMS and diarrhoea. Eighteenth-century American medicine used it for rabies (later discredited), earning the name mad dog weed. Nineteenth-century Physiomedicalists used it for excitability, phobias, anxiety and seizures, and as a specific for St Vitus' dance.$hr$),

-- ============================================================
-- Rosemary (109) - herbalreality.com/herb/rosemary
-- ============================================================
(109, 'summary', $hr$Warming, pungent circulatory stimulant for the head, gut and joints; a brain tonic for memory and mood whose traditional uses are backed by modern research.$hr$),
(109, 'clinical_use', $hr$Nervous and cognitive: raises cerebral blood flow and reduces neuroinflammation; memory, concentration and exam study; convalescent fatigue; antioxidant neuroprotection (dementia and Parkinson's risk); low mood, sluggishness and anxiety.
Digestive: carminative for bloating, gas and cramps; bitter, supporting the liver and fat breakdown; rosmarinic acid is antimicrobial (S. aureus, E. coli, Salmonella, Candida) and improves gut flora and barrier in dysbiosis and chronic gut inflammation; carnosic acid inhibits lipases and promotes fat oxidation (AMPK, PPAR) in hyperlipidaemia and weight gain.
Respiratory: decongestant and expectorant; tea or steam inhalation for chest infection; bronchial antispasmodic in asthma.
Immune: antiviral; chronic fatigue and post-viral syndromes.
Musculoskeletal: analgesic and anti-inflammatory (COX-2, nitric oxide); rheumatoid arthritis, osteoarthritis, gout; bone density and fracture recovery; diluted essential oil topically or in a bath with lavender.
Skin and scalp: acne, rosacea, eczema; antioxidant skincare; scalp rinse or oil for hair growth, dandruff and seborrhoeic dermatitis.$hr$),
(109, 'energetics', $hr$Warming, uplifting, pungent, aromatic and stimulating; tonifies and clarifies the mind, digestion and joints. Its bitterness relieves "liverishness" from accumulated yellow bile. Suited to cold conditions: colds, flu, coughs, chills. The scent lifts mood; a herb of remembrance, protection and renewal.$hr$),
(109, 'traditional_use', $hr$European folk use for flatulence and bloating, raising the spirits and recovery from illness; seen as stimulating circulation to the head and linked to the heart. Dioscorides: the flower eaten in a preserve comforts the brain, heart and stomach, sharpens understanding, restores memory and treats cold ailments of the head and stomach. Prescribed by Galen, Hippocrates and Dioscorides for liver problems.$hr$),

-- ============================================================
-- Licorice (78) - herbalreality.com/herb/liquorice
-- ============================================================
(78, 'summary', $hr$Sweet, demulcent harmoniser found in most traditions' formulas; soothes irritated mucosa of the airways, gut and urinary tract and supports the adrenals and liver.$hr$),
(78, 'clinical_use', $hr$Respiratory: dry, irritable coughs with scanty or stuck phlegm, sore throat, laryngitis, tonsillitis; at higher doses a stimulating expectorant for yellow-green sputum.
Digestive: gastritis, peptic ulcer, reflux and hyperacidity (increases protective mucus); intestinal inflammation and spasm; dry constipation; low doses are antiemetic for heat-type nausea; used to arrest bleeding in the gut and lungs.
Liver: hepatoprotective in hepatitis, cirrhosis and chronic liver disease.
Endocrine and adrenal: glycyrrhetinic acid slows cortisol breakdown and binds mineralocorticoid receptors (pseudo-aldosterone effect); adaptogen for short-term stress fatigue; Addison's disease, ME and chronic fatigue; reduces testosterone synthesis and is oestrogen-like in women.
Urinary: burning cystitis, by coating the urinary lining.
Skin: topically for itchy dry skin, red, hot inflamed eruptions, and coming off steroid creams.
Formulation: sweetens and harmonises blends.$hr$),
(78, 'energetics', $hr$Emollient, demulcent and nutritive; coats hot, irritated membranes (respiratory, digestive, urinary) so damaged tissue can repair. Constituents mimic adrenal cortex hormones, tonifying the body and guarding against adrenal exhaustion.$hr$),
(78, 'traditional_use', $hr$Strikingly consistent across European, Indian and Chinese traditions: laryngitis, pharyngitis, cough, peptic ulcer, hepatitis. Root sticks are used worldwide as toothbrushes, supported for tooth decay and gum health. Europe: sweetener and harmoniser, cough and stomach remedy, convalescent tonic. TCM: in the majority of formulas; tonifies the Spleen, clears Heat and Fire Poison (sore throat, boils), moistens the Lungs, stops cough, eases spasm, and antidotes drug or food poisoning (also in Ayurveda). Ayurveda: viral respiratory infection, asthma, eye irritation, oral and peptic ulcers, liver disease, constipation, painful urination, genitourinary catarrh, wound infection, arthritis, and as a rejuvenative.$hr$)

) AS v(herb_id, section_type, content)
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
