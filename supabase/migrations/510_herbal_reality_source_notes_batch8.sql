-- 510: Herbal Reality monographs -> Clinical References, batch 8 (20 HR monographs, Lavender to Mulberry)
--
-- Same format as 503-509: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Multi-row match written once: mulberry -> 1600 (root bark), 1602 (leaf, TCM), 1603 (twig), 2338 (leaf);
--   the HR monograph covers all parts, so clinical_use states which part does what.
-- Thin HR entries with no traditional-use section: lavender, lemongrass.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Lavender (82)
-- ============================================================
('lavender', 'summary', $hr$Classic heart-cheering nervine and nootropic that calms anxiety, lifts stagnant low mood, eases stress-driven digestion and heals skin.$hr$),
('lavender', 'clinical_use', $hr$Nervous: anxiety, depression, post-traumatic stress, insomnia (including restful sleep for children and the elderly), nervous debility and stress exhaustion; tension headaches; stress-related hypertension; strengthens while relaxing the nerves; linalool is sedative and antispasmodic.
Cognitive: nootropic that raises cerebral circulation and protects the brain; Alzheimer's, dementia and after head injury.
Digestive: stress-related nausea, bloating and indigestion; decongests a stagnant gut and calms the enteric nervous system.
Topical (oil, strong infusion or tincture): eczema, acne, varicose ulcers, nappy rash, impetigo, tinea, scabies, styes, burns, sunburn, cuts, sores, bites and stings, head lice, bruises, sprains, gout and arthritic pain, shingles; baths for muscle spasm or after childbirth; chest rub and inhalation for coughs, colds and catarrh; gargle for sore throat, tonsillitis and hoarseness; mouthwash for ulcers and gums; douche for leucorrhoea.$hr$),
('lavender', 'energetics', $hr$Pungent and aromatic; clears physical and emotional stagnation (stuck digestion, stagnant depression, recurring anxiety) while gently tonifying and relaxing the nervous system. Antioxidant and protective to nerves and gut.$hr$),

-- ============================================================
-- Lemon (535)
-- ============================================================
('lemon', 'summary', $hr$Sour, cooling, vitamin C-rich fruit and rind that supports immunity in colds and flu, stimulates liver and bile, and protects blood vessels.$hr$),
('lemon', 'clinical_use', $hr$Immune: colds, flu, fever, sore and infected throats, bronchitis and asthma; clears mucus; vitamin C boosts innate and adaptive immunity and barrier function; scurvy; integrative cancer support under specialist guidance.
Digestive and liver: stimulates saliva, bile and liver function; fat emulsification, bowel congestion and constipation; hepatic insufficiency; treatment and prevention of gallstones (bitter rind); appetite loss and anorexia; gastroprotective.
Detoxicant: rind for systemic toxicity with heat and inflammation, infective and congestive patterns.
Cardiovascular: strengthens capillaries; lowers blood pressure (diuretic); prevents cholesterol build-up and arteriosclerosis; supports red blood cell formation.
Musculoskeletal: rheumatism, arthritis, gout and high uric acid.
Minerals: improves zinc and iron metabolism.
Topical: rind tea mouthwash for bad breath and gums; astringent juice for skin and nosebleeds; diluted essential oil for pustules, slow wounds, mouth ulcers, boils, chilblains, gout and arthritis; acne scars and ageing skin.$hr$),
('lemon', 'energetics', $hr$Cooling and drying; clears toxic heat through liver detoxification; for damp, toxic, hot and excited mucosal states. Sour, alterative and refrigerant. Ayurveda: light, dry, penetrating and cooling; a heart and blood tonic that kindles agni; reduces vata and kapha but can aggravate pitta; a vehicle (anupana) carrying medicines to the liver.$hr$),
('lemon', 'traditional_use', $hr$James Lind proved in 1753 that citrus cured scurvy, after which the Royal Navy issued lemon rations. Romanian folk medicine gave lemon with sugar for coughs and the juice for sore throats, fevers, rheumatism and high blood pressure. Used as a diaphoretic in fevers, for acute rheumatism and as an antidote to opium poisoning.$hr$),

-- ============================================================
-- Lemon Verbena (2235)
-- ============================================================
('lemon-verbena', 'summary', $hr$Cooling, uplifting aromatic nervine for anxiety, nervous tension and stress-related digestion; also studied for exercise recovery.$hr$),
('lemon-verbena', 'clinical_use', $hr$Nervous: anxiety, nervous tension, mental stress and low mood (GABA-mediated relaxant and mood lifter; geranial and neral); acute stress-related insomnia; with motherwort, skullcap, lavender, lemon balm, chamomile, oat straw or ashwagandha.
Digestive: antispasmodic and stomachic for stomach ache, indigestion, bloating, flatulence, colic, diarrhoea and dyspepsia, especially nervous digestion.
Fever and respiratory: cooling antipyretic in colds and flu; expectorant and decongestant.
Musculoskeletal: reduces exercise-induced muscle damage, strength loss, pain and fatigue (athletes); improves pain and function in mild arthritis (with turmeric, ginger, boswellia, rosehip, willow, devil's claw and omega-3s).
Antioxidant: reduces oxidative stress; neuroprotective in vitro.$hr$),
('lemon-verbena', 'energetics', $hr$Sweet, sour, cooling and slightly moist; relaxant and aromatic. Lifts vital energy and lightens emotional stagnation while soothing nerves; clears excess heat in the gut, muscles and nerves and promotes sweating and expectoration.$hr$),
('lemon-verbena', 'traditional_use', $hr$Native to South America, where it was used for diarrhoea, flatulence, sleep disorders and rheumatism. Brought to Europe by the Spanish in the 17th century; used for asthma, arthritic and rheumatic conditions, skin problems and varicose veins, and as a nerve tonic to sharpen concentration.$hr$),

-- ============================================================
-- Lemongrass (2636)
-- ============================================================
('lemongrass', 'summary', $hr$Pungent, citrusy aromatic diaphoretic that clears the mind, moves circulation and helps fevers, congestion, gut cramps and joint pain.$hr$),
('lemongrass', 'clinical_use', $hr$Fever and infection: mild diaphoretic for fevers; antibacterial for digestive and respiratory infections.
Respiratory: dries excess mucus and phlegm; expectorant in fevers and chronic asthma.
Digestive: regulates intestinal movement; bloating, cramping and colic.
Circulation: invigorates peripheral and cerebral circulation.
Musculoskeletal and nerve: analgesic for arthritic pain and inflammation and nerve pain.
Reproductive: menstrual cramps; promotes breast milk.$hr$),
('lemongrass', 'energetics', $hr$Pungent and bitter, vibrant and stimulating: citral and limonene power through congestion, warm and energise the circulation, and push out phlegm and toxins from the airways and gut.$hr$),

-- ============================================================
-- Lesser Periwinkle (2250)
-- ============================================================
('lesser-periwinkle', 'summary', $hr$Cooling cerebral circulatory tonic for poor memory, dizziness, tinnitus and cerebral arteriosclerosis; source of the drug vinpocetine.$hr$),
('lesser-periwinkle', 'clinical_use', $hr$Cerebral: loss of focus and memory, dizziness, headache, tinnitus, vertigo and labyrinthitis; cerebral arteriosclerosis and Alzheimer's; post-stroke recovery (sometimes substituted for ginkgo); vinpocetine studied for cognitive impairment.
Nervous: anxiety, stress, nervous tension and seasonal affective disorder.
Cardiovascular: high blood pressure (root); peripheral arterial insufficiency, toning blood vessels.
General: restorative in anaemia and anorexia; eye disease.
Parts: roots antispasmodic and hypotensive; fresh flowers gently laxative.
Note: many modern clinical herbalists no longer use it despite its historical record.$hr$),
('lesser-periwinkle', 'energetics', $hr$Cooling, for heat and inflammation. A relaxing circulatory stimulant with an affinity for the head (Wood calls it a cerebral tonic): indole alkaloids dilate vessels and improve oxygen and blood flow to the brain.$hr$),
('lesser-periwinkle', 'traditional_use', $hr$Dioscorides: leaves in wine to reduce bowel discharges and womb pain. Pliny: bleeding, diarrhoea, wounds and venomous bites; tied to a pregnant woman's thigh to prevent miscarriage. Apuleius: against "devil sickness", snakes, poisons, envy and terror. Medieval Boke of Secrets: induces love between husband and wife. Gerard: juice in red wine stops spitting blood and heavy periods. Culpeper: aphrodisiac, stops mouth and nose bleeds, good for nightmares. Tea for scurvy and sore throats; bruised leaves in the nostrils for nosebleeds; lard ointment for skin and bleeding piles; flower syrup as a gentle laxative for children.$hr$),

-- ============================================================
-- Lily of the Valley (163)
-- ============================================================
('lily-of-the-valley', 'summary', $hr$Cardiac glycoside heart tonic for congestive heart failure and cardiac insufficiency; a Schedule 20 restricted, practitioner-only herb with a narrow therapeutic window.$hr$),
('lily-of-the-valley', 'clinical_use', $hr$Cardiovascular: congestive heart failure from weak heart muscle, cardiomyopathy or valve defects (especially mitral insufficiency) with oedema, low blood pressure and weak or slow pulse, or compensatory tachycardia; early heart failure with hawthorn and motherwort; bradycardia and hypotension in the elderly; atrial arrhythmias (with great caution); cardiac oedema via diuresis. Stronger, more efficient contraction without extra oxygen demand; less cumulative and toxic than digitalis, and an experienced practitioner may use it to wean off digoxin.
Respiratory: pulmonary congestion and breathlessness from mitral disease; chronic cor pulmonale (Commission E); endocarditis after respiratory infection (with echinacea and poke root).
Musculoskeletal: rheumatic carditis or pericarditis.
Nervous: memory loss, confusion and fearfulness in elderly cerebrovascular disease; stroke recovery; drop doses for the emotional heart (anxiety, absent-mindedness, depression, per Hedley).
Cautions: low potassium increases toxicity; signs of excess include arrhythmia and bradycardia; dose conservatively and monitor.$hr$),
('lily-of-the-valley', 'energetics', $hr$Cardiac glycosides inhibit the sodium-potassium pump, raising calcium in heart cells: positive inotropic, negative chronotropic and dromotropic, raising blood pressure and promoting diuresis. Poorly absorbed, short half-life and non-cumulative. Hedley: "a herb for the heart and spirits"; Culpeper: restores lost speech and comforts the heart and vital spirits after apoplexy.$hr$),
('lily-of-the-valley', 'traditional_use', $hr$Culpeper: strengthens the brain and weak memory; distilled water for inflamed eyes; flowers on gout. King's American Dispensatory (1898): heart irregularity from mechanical impediment, mitral insufficiency, cardiac dropsy, palpitation with arrhythmia and low arterial pressure; cardiac debility after typhoid; not for degenerative aortic disease; also a digestive tonic, flower decoction for urinary obstruction, powdered flowers on bruises, root for fevers, flower tea for nervous headache and trembling. Ellingwood described dramatic diuresis and a fuller, slower pulse in cardiac oedema. Known to be lethal in excess.$hr$),

-- ============================================================
-- Limeflower / Linden (90)
-- ============================================================
('limeflower', 'summary', $hr$Gentle honey-scented relaxant and diaphoretic for feverish colds, anxiety, sleeplessness and stress-related blood pressure; suitable for children.$hr$),
('limeflower', 'clinical_use', $hr$Fever: hot tea for colds and respiratory infections, steadying a fever by inducing sweating at the right time rather than suppressing it (with bed rest); specific for influenza in children in Germany.
Nervous: anxiety, stress, palpitations, panic, exam stress and social anxiety; insomnia (especially in children), nightmares, night sweats, mild depression and nervous or stress migraines.
Cardiovascular: hypertension, palpitations and arteriosclerosis worsened by stress; varicose veins, phlebitis, migraine and arteritis; relaxes and opens peripheral vessels (flavonoids and saponins).
Respiratory: soothing expectorant for coughs, catarrh, bronchitis and asthma.
Urinary: diuretic for cystitis and urethritis.$hr$),
('limeflower', 'energetics', $hr$Energetics disputed: Mills calls it a peripheral vasodilator, hot in the first degree, directing warmth outward; Wood calls it cooling and moistening for irritable, atrophic tissue. Either way it relaxes nerves, vessels and muscles and deeply rejuvenates nervous and cardiovascular tissue; gently antispasmodic and sedative.$hr$),
('limeflower', 'traditional_use', $hr$Used since the Middle Ages, mainly as a fever tea for all ages from infants to the elderly, one of Europe's first choices for home management of feverish colds. Prized like chamomile as a home relaxant for restlessness, irritability and anxiety, especially in children; long used in England and France for migraine and headache.$hr$),

-- ============================================================
-- Lion's Mane (2632)
-- ============================================================
('lions-mane', 'summary', $hr$Sweet, neutral medicinal mushroom that stimulates nerve growth factor, supports cognition and mood, and protects the gut lining.$hr$),
('lions-mane', 'clinical_use', $hr$Nervous: improves cognitive function, memory and concentration (small human trials); reduces depression and anxiety; stimulates nerve growth factor, myelination and nerve cell growth, and protects neurons (erinacines from mycelium and hericenones from fruiting body cross the blood-brain barrier); mild dementia and Alzheimer's, Parkinson's, MS, traumatic and post-stroke brain injury, surgical nerve damage; reduces neuronal excitability (relevant to autism, seizures, sensory sensitivity).
Digestive: gastric and duodenal ulcers, chronic gastritis, gastric and oesophageal cancer support; immunomodulating, anti-inflammatory and antibacterial on gastric mucosa.
Cardiovascular and metabolic: lowers cholesterol and blood pressure; hypoglycaemic (pre-clinical).
Also hepatoprotective, antioxidant and anti-ageing (pre-clinical).$hr$),
('lions-mane', 'energetics', $hr$Sweet, bland and neutral in TCM (hou tou gu); nourishing and calming; enters Spleen, Stomach and Heart, tonifying and regulating Spleen and Stomach qi and calming the shen. Mild enough for regular use as food and medicine. Spleen qi deficiency links digestive weakness with poor memory, foggy thinking and anxiety, mirroring the gut-brain axis.$hr$),
('lions-mane', 'traditional_use', $hr$Eaten as a culinary and medicinal mushroom in China and Japan for millennia, chiefly for the gut: antimicrobial and immunological benefits in gastric and duodenal ulcers, chronic gastritis and gastric and oesophageal cancer.$hr$),

-- ============================================================
-- Lovage (2236)
-- ============================================================
('lovage', 'summary', $hr$Warming, celery-scented diuretic and carminative: seeds for wind and indigestion, leaf and root for the urinary tract, fluid retention and gout.$hr$),
('lovage', 'clinical_use', $hr$Digestive (mainly seeds): heartburn, indigestion, dyspepsia, fullness, poor appetite, colicky wind and cramps (ligustilide is antispasmodic); sluggish digestion and convalescence (with aniseed, fennel and cardamom).
Urinary (leaf and root): strong diuretic; UTIs, urinary retention, lower urinary inflammation, gravel and stones (with marshmallow leaf and corn silk); caution in chronic kidney disease.
Cardiovascular: oedema of cardiac origin; vasorelaxant.
Musculoskeletal: gout and rheumatic conditions by clearing uric acid (with celery seed and nettle).
Reproductive: emmenagogue and uterine relaxant for amenorrhoea, delayed menses and dysmenorrhoea with pelvic congestion.
Respiratory and immune: mild expectorant and diaphoretic; gargle for tonsillitis, mouthwash for ulcers; antibacterial and synergistic with antibiotics.
Skin: antiseptic for minor wounds, pimples and boils.
Food: leaves like sweet celery in salads and soups, young stems like celery, seeds in baking.$hr$),
('lovage', 'energetics', $hr$Slightly warming and drying (diuretic). Phthalides give the celery-like aroma and antibacterial action. As a flower essence associated with the heart chakra: emotional clarity, heart-centred communication and grounded confidence.$hr$),
('lovage', 'traditional_use', $hr$Ancient Greeks chewed the seeds for digestion and wind; a European aphrodisiac; medieval travellers put leaves in their shoes as a deodorant and antiseptic; compresses for boils and spots; cosmetic use for blemishes and freckles since the 11th century. Culpeper (1653): warms a cold stomach, eases griping and wind, resists poison and infection; distilled water as a gargle for quinsy and for red, dim eyes. Hill (1812): fresh root as a diuretic, for jaundice and fever. King's American Dispensatory (1898): like angelica, a gastric stimulant, diuretic, emmenagogue and carminative. "Lovage" cordial of seed, brandy and sugar was an early 20th-century English pub favourite for a cold stomach.$hr$),

-- ============================================================
-- Maca (851)
-- ============================================================
('maca', 'summary', $hr$Nutritive Andean root and adaptogen that supports stress resilience, energy and cognition, libido and fertility in both sexes, and hormonal balance.$hr$),
('maca', 'clinical_use', $hr$Stress and energy: adaptogen modulating the HPA axis for prolonged stress, burnout and chronic fatigue; energy, stamina, athletic and cognitive performance; altitude sickness; neuroprotective and antidepressant.
Endocrine: amphoteric hormonal support; antidiabetic.
Male reproductive: sperm production and function, libido and sexual desire; supportive in BPH.
Female reproductive: libido, fertility, PMS, menopause and hot flushes; helps prevent post-menopausal osteoporosis.
Cardiovascular: inhibits ACE in vitro, possibly antihypertensive.
Nutrition: antioxidant, trophorestorative superfood; needs regular medicinal doses for effect.$hr$),
('maca', 'energetics', $hr$Deeply nourishing and nurturing; called "food of the brain" by the Incas and their most sacred plant, restoring happiness and balance under stress. Yellow root (most common) for daily use; red considered feminine and nourishing; black masculine, uplifting and energising.$hr$),
('maca', 'traditional_use', $hr$Domesticated by Andean peoples for about 2,000 years, with primitive cultivars dating to 1600 BC. Eaten fresh or dried and cooked like sweet potato as a key food; long used as a fertility medicine for people and livestock. Still used in Peruvian medicine for anaemia, tuberculosis, menstrual and menopausal problems, memory loss, reproductive disorders, immune stimulation and some cancers.$hr$),

-- ============================================================
-- Maitake (2633)
-- ============================================================
('maitake', 'summary', $hr$Nutritious "dancing mushroom" (hen of the woods) with immune-modulating beta-glucans, blood sugar and lipid benefits and possible anti-tumour effects.$hr$),
('maitake', 'clinical_use', $hr$Immune: balances immunity, enhancing a suppressed response and calming an overactive one; anti-tumour activity of polysaccharide (D-fraction) extracts, explored for cancer care.
Metabolic: blood sugar regulation in type 2 diabetes; high cholesterol and blood pressure; gut microbiota regulation in fatty liver disease and diabetes; useful for the elderly.
Fertility: enhanced ovulation-inducing medication in women with PCOS in a small trial.
Also antiviral, antibacterial and antioxidant (mostly pre-clinical).
Nutrition: low fat, high protein (about 23% dry weight), fibre, potassium, vitamin D2 and B vitamins; ideal "kitchen medicine" in regular meals and Japanese hotpots.$hr$),
('maitake', 'energetics', $hr$TCM (hui shu hua): fortifies qi, tones digestion, protects the liver and moistens the lungs; like many medicinal mushrooms, drains dampness and heat and calms the nerves.$hr$),
('maitake', 'traditional_use', $hr$Eaten since ancient times in Japan as a tasty, health-giving food; the name "dancing mushroom" may come from the joy of finding it. In Eastern medicine a medicinal food to strengthen the body and bolster digestive and immune systems.$hr$),

-- ============================================================
-- Marjoram (107)
-- ============================================================
('marjoram', 'summary', $hr$Bitter, cooling Mediterranean kitchen herb that calms sympathetic overdrive, aids digestion, eases colds and fights infection.$hr$),
('marjoram', 'clinical_use', $hr$Nervous: parasympathomimetic and sympatholytic; anxiety, agitation, hypervigilance, sleep and digestive problems from sympathetic excess; stress spasm and epigastric tension; headaches and migraines.
Cardiovascular: vasodilator in hypertension from constriction and tension; tachycardia, palpitations, cardiac disease and dysrhythmia (antiplatelet and cardioprotective).
Digestive: increases acid and pepsin; mild spasmodic complaints, bloating and flatulence; anti-ulcer and mucus-protective.
Respiratory: tea for colds (congestion, inflammation and sinus headache); chest ointment for congestion and coughs.
Immune: antibacterial and antifungal, with garlic, ginger or echinacea for simple infections; skin fungal infections.
Reproductive: regulates the cycle; vaginitis and PCOS (reduces androgens such as DHEA).
Topical: balm for grazes, cuts, wounds and sore skin around the nostrils during colds; muscle aches; warm olive oil infusion as one ear drop for ear infection (sterile preparation).$hr$),
('marjoram', 'energetics', $hr$Bitter and cooling, slightly more pungent than oregano; cools by supporting liver function. Bitter, cooling herbs are often heart-regulating and calming; marjoram rebalances an overactive sympathetic nervous system.$hr$),
('marjoram', 'traditional_use', $hr$Used extensively by the Greeks internally and externally, including as an antidote to narcotic poisons and for convulsions and dropsy. Marjoram growing on a grave signalled the happiness of the departed, and Greek and Roman couples were crowned with marjoram and bay.$hr$),

-- ============================================================
-- Marshmallow (45)
-- ============================================================
('marshmallow', 'summary', $hr$Cooling, moistening mucilage herb that coats and soothes any hot, dry, inflamed or irritated surface: gut, airways, urinary tract and skin.$hr$),
('marshmallow', 'clinical_use', $hr$Digestive (mainly root): gastritis, hyperacidity, reflux oesophagitis, hiatus hernia, peptic ulcer, leaky gut and sensitivities (with calendula for chronic gut inflammation); almost immediate relief in the upper gut; low doses are antidiarrhoeal, larger doses gently laxative and soften stools.
Respiratory (root and leaf): dry, unproductive, tickly coughs, irritation after chest infection, laryngitis and throat inflammation (with thyme or astragalus).
Urinary (mainly leaf): cystitis, urethritis, stones and nephritis, during and after infection (with antimicrobials such as bearberry or cranberry; seek urgent care for kidney pain).
Immune: strengthens mucosal barrier defence.
Skin: poultice or gel for wounds, burns, scars, ulcers and swellings; powdered root drawing poultice or ointment for eruptions, bites, splinters and tick remnants.
Preparation: mucilage is damaged by heat and alcohol, so use cold or warm water extracts or powder.$hr$),
('marshmallow', 'energetics', $hr$Cooling, moist and sweet; specific for hot, dry and dry-atrophic tissue (withered skin, dry tongue, constipation). For the fiery, over-striving choleric type, grounding and softening them. Promotes yin; the "caregiver" for those needing maternal energy. Sweetness indicates nourishment in depletion.$hr$),
('marshmallow', 'traditional_use', $hr$Records of use from the 9th century BC; its name derives from Greek "to heal". Dioscorides and Pliny used it for inflammation, wounds and ulcers; root decoction internally and poultices for abscesses. Medieval cooling remedy for hot swellings, sore throats and coughs; Galenists called it cooling, moistening and softening. Marshmallow and honey confection for coughs became a household remedy; used for cough, pleurisy, ulcers and dysentery. Eaten as a delicacy by Romans and Egyptians and as famine food.$hr$),

-- ============================================================
-- Meadowsweet (75)
-- ============================================================
('meadowsweet', 'summary', $hr$Cooling, astringent salicylate herb: first choice for acid reflux and gastritis, and a gentle anti-inflammatory for hot, painful joints.$hr$),
('meadowsweet', 'clinical_use', $hr$Digestive: hyperacidity, indigestion, reflux, GORD, hiatus hernia, functional dyspepsia, gastritis and gastric ulcer (antacid, protects and heals mucosa; tannins buffer the salicylates); with marshmallow to soothe, with chamomile for wind and spasm; inflammatory bowel or stomach conditions; diarrhoea including reflex diarrhoea in gastroenteritis and in children; gastric infection; reduces gut permeability; gently stimulates bile.
Musculoskeletal: hot, inflamed, painful joints, arthritis and gout (salicylates inhibit COX; diuretic clears uric acid; with nettle and willow bark).
Urinary: cystitis, urethritis, kidney stones and gravel; antiseptic diuretic.
Pain: stomach cramps, headaches, joint and period pain.
Skin: tannins staunch wounds; infected wounds and acne; topically for cervical dysplasia.$hr$),
('meadowsweet', 'energetics', $hr$Cooling, drying and astringent; alleviates excess heat and irritation, tones gastric mucosa and drains metabolic waste; associated with Saturn, draining heat and drying damp in rheumatic joints. TCM: clears fire in stomach and urinary system and Liver heat and stagnation. The original source of salicylates used to make aspirin.$hr$),
('meadowsweet', 'traditional_use', $hr$Highly prized by the Druids in rituals to dispel negativity and protect; flowers found in Bronze Age burials. In Irish myth added to baths to relieve fever; Celts flavoured mead and beer with it and used it to preserve food. Medieval Europe used it for diarrhoea, gastric infections, headaches, rheumatism and gout.$hr$),

-- ============================================================
-- Milk Thistle (206)
-- ============================================================
('milk-thistle', 'summary', $hr$Sweet, mildly bitter, warming seed: a well-researched liver protector and restorative, safe for most, also a galactagogue.$hr$),
('milk-thistle', 'clinical_use', $hr$Liver and gallbladder: cirrhosis, fatty liver, hepatitis and abnormal liver function; liver damage from drugs, alcohol, chemicals and pollution; stimulates bile and fat-soluble nutrient absorption; silymarin stabilises hepatocyte membranes, increases Kupffer cells and liver antioxidant enzymes; supports phase 1 and 2 detoxification.
Digestive: dyspepsia from a sluggish liver; Wood's dry constipation with small, hard, pale or floating stools.
Metabolic: improves insulin sensitivity and glucose metabolism; type 2 diabetes alongside treatment, especially with liver disease.
Immune: modulates lymphocytes and cytokines in autoimmune and immune-related liver conditions; antimicrobial and enhances antibiotics against resistant S. aureus.
Antioxidant: conditions linked to oxidative stress and toxic exposure, including cardiovascular disease.
Lactation: galactagogue.$hr$),
('milk-thistle', 'energetics', $hr$Sweet, warming and nourishing with only mild bitterness, so suited to cold or depleted people needing restoration alongside detoxification; decongests stagnant blood by clearing toxicity. Its milky-veined leaves signal its use for milk flow.$hr$),
('milk-thistle', 'traditional_use', $hr$Used for over 2,000 years for liver and gallbladder disease; in Europe for jaundice, biliary inflammation, hepatitis and haemorrhoids. Dioscorides: venomous snakebite. Culpeper: seed and root infusion to dissolve and expel gallstones. Used by nursing mothers to increase milk, as a bitter digestive tonic, a topical demulcent and an antidepressant.$hr$),

-- ============================================================
-- Mint / Peppermint (55)
-- ============================================================
('mint', 'summary', $hr$Menthol-rich digestive antispasmodic for colic, nausea and IBS, a decongestant diaphoretic for colds, and a calming, clarifying nervine.$hr$),
('mint', 'clinical_use', $hr$Digestive: heartburn, dyspepsia, cramping, distension, colic, flatulence, nausea, vomiting, morning and travel sickness; strong tea (two bags, 15 minutes) for quick relief; peppermint oil capsules for IBS (well supported); gallbladder and bile duct pain (caution with gallstones and inflammatory bowel disease); gastritis and enteritis; about half of people respond, and non-responders may do better with fennel or ginger.
Respiratory: colds, coughs, catarrh, wheezing and asthma; hot tea for sweating; steam inhalation (with a drop of oil) to decongest.
Nervous: mental and emotional tension; anxiety with palpitations and fast heart rate; brain fog, memory and attention.
Reproductive: dysmenorrhoea, menstrual congestion and amenorrhoea; anti-androgenic, possibly helpful in PCOS.
Skin: diluted oil for neuralgia, itching, headache, hot flushes and cracked nipples in breastfeeding; never swallow the oil neat.$hr$),
('mint', 'energetics', $hr$Menthol cools and relieves pain, relaxes gut muscle (cold receptors, calcium channel effects), enhances parasympathetic tone and activates GABA receptors. Described as warming and pungent in some traditions, yet diaphoretic in high doses, cooling the body by sweating.$hr$),
('mint', 'traditional_use', $hr$Among the oldest medicinal herbs in East and West. Used for digestive disorders and to temper stimulant laxatives; for nausea, morning and travel sickness; as a diaphoretic in fevers; to clear the nose and ease coughs, bronchial conditions, pneumonia and sore throats; for digestive, kidney and liver function; for painful periods; externally for pain, itching and headache, and as a mouthwash; mildly sedative; and widely as a flavouring.$hr$),

-- ============================================================
-- Mistletoe (211)
-- ============================================================
('mistletoe', 'summary', $hr$Warming, astringent, amphoteric heart and nerve herb for blood pressure and rhythm, and (as injectable extract) a well-studied cancer adjunct; practitioner use only.$hr$),
('mistletoe', 'clinical_use', $hr$Cardiovascular: hypertension and, amphoterically, hypotension (diuretic and natriuretic; strengthens a weak pulse); tachyarrhythmia or bradycardia; congestive heart failure with cardiac enlargement, valve incompetence, angina, breathlessness, oedema, palpitation on exertion and inability to lie flat; atherosclerosis and vascular inflammation (with bilberry or hawthorn).
Nervous: autonomic balancing and vagal moderation; spasm, twitching, nerve hyperactivity; insomnia, nervousness, anxiety, depression and abdominal nervous tension.
Immune: stimulates innate and adaptive immunity (lectins, viscotoxins).
Cancer: injectable prescription extracts (Iscador, Helixor, abnobaVISCUM) reduce side effects of chemotherapy and radiation, protect microcirculation and improve quality of life; anti-angiogenic; oral preparations deliver little lectin; integrate only with a specialist.
Metabolic: improves glycaemic control and insulin secretion in diabetes and metabolic syndrome.
Not safe for home use.$hr$),
('mistletoe', 'energetics', $hr$Warming and astringent. Wood: opens circulation to areas cut off by tension, lowering cardiovascular tension and blood pressure while bringing healing to long-tensed, weakened tissue; a nervine of inward feeling and contemplation. Stableford: releases emotional constraint. Amphoteric in its cardiovascular effects.$hr$),
('mistletoe', 'traditional_use', $hr$Grieve: convulsions, hysteria, neuralgia and nervous weakness; mistletoe, valerian and vervain for "all kinds of nervous complaints". Early Western heart tonic, a foxglove substitute in typhoid. Hippocrates and Culpeper for spleen disorders; Pliny and Hippocrates for cancers and epilepsy; Druids applied it to cancers and as an antidote to all poisons, hence "all-heal". Rudolf Steiner introduced injectable mistletoe for cancer in 1916, continued in German clinics.$hr$),

-- ============================================================
-- Motherwort (131)
-- ============================================================
('motherwort', 'summary', $hr$Cooling, bitter "mother herb" for anxiety felt in the chest and heart, and a uterine tonic easing menstrual and life-stage transitions.$hr$),
('motherwort', 'clinical_use', $hr$Cardiovascular: any heart condition worsened by stress; palpitations, nervous tachycardia, angina, stress arrhythmia, menopausal palpitations, high blood pressure; heartbreak and grief; cardiotonic with mild slowing of heart rate.
Nervous: anxiety with palpitations, hyperventilation, diaphragm tension, swallowing difficulty and hiatus hernia (supports breathing exercises); excessive emotionality (Wood: red-faced, staring or nervous expression); neuralgia.
Endocrine: hyperthyroidism (TCM considers it thyroid-inhibiting), especially its cardiac symptoms.
Reproductive: menarche, childbirth and menopause; irregular cycles and bleeding from stress, delayed or suppressed menses from emotional tension, secondary amenorrhoea, dysmenorrhoea, ovarian pain, hot flushes; strengthens the uterus before and after birth; regulates the HPO axis via stress reduction.
Urinary: diuretic for fluid congestion, oedema, albuminuria, nephritis and chronic prostatitis; blood in urine from stones.$hr$),
('motherwort', 'energetics', $hr$Cooling and dry, bitter, aromatic and acrid; acrid bitterness triggers vagal reflexes that relax constricted tissue of the visceral organs. Affinity for the physical and emotional heart: cardiac "feebleness" with palpitations and a weak, rapid pulse. TCM: circulates uterine and Heart qi and dispels wind-heat.$hr$),
('motherwort', 'traditional_use', $hr$Used in Europe and China for menstrual irregularity; in China the related Leonurus heterophyllus (yi mu cao) invigorates Blood, regulates menses and supports post-partum care. Its mood-lifting reputation dates from medieval times: Culpeper said it drove "melancholy vapours" from the heart, made people cheerful and settled the wombs of mothers. The Eclectics used it for cardiac function, nervous excitability and emotional and autonomic imbalance. Name cardiaca and German Herzgespann reflect its heart affinity.$hr$),

-- ============================================================
-- Mugwort (115)
-- ============================================================
('mugwort', 'summary', $hr$Warming, drying, bitter-aromatic "dream herb" that moves stagnant blood and regulates menstruation, tones sluggish digestion and gently calms the nerves.$hr$),
('mugwort', 'clinical_use', $hr$Reproductive: powerful emmenagogue for scanty, absent (primary or functional) and irregular periods; painful periods and PMS tension; can also lessen heavy bleeding; moves blood stagnation.
Digestive: bitter tonic for appetite, sluggish digestion, IBS wind and bloating; gastritis; worms.
Nervous: mild depression, anxiety, tension and convulsions; grounds "dreamy" people lost in thought; linked to lucid dreaming.
Other: burned as insect and moth repellent. Moxibustion uses the related Chinese Artemisia argyi.$hr$),
('mugwort', 'energetics', $hr$Bitter and aromatic, generally warming and drying; moves and tones digestion and circulation. Relaxant nervine, carminative and antispasmodic; in humoral terms for cold/depressed, damp and wind/tension tissue states.$hr$),
('mugwort', 'traditional_use', $hr$Called the "mother of all herbs" in several cultures; in Chinese medicine used to regulate menstruation and "calm a restless foetus". Rich history in magic, protection and divination, shifting stagnant energy and used for lucid dreaming and meditation. Used to brew beer until replaced by hops in the late 15th century; traditionally for urinary stones, dropsy and jaundice.$hr$),

-- ============================================================
-- Mulberry (1600 root bark, 1602 leaf TCM, 1603 twig, 2338 leaf)
-- ============================================================
('mulberry', 'summary', $hr$Versatile tree whose parts each have distinct uses: leaf for early hot coughs and red eyes, root bark for deep phlegmy cough and oedema, twig for joint pain, fruit for Blood and yin.$hr$),
('mulberry', 'clinical_use', $hr$Leaf (sang ye): early respiratory infection with dry cough, fever, sore throat, dizziness, headache and red, inflamed eyes (heat, not cold, patterns); eye infections; lowers blood glucose (alpha-glucosidase inhibition) in type 2 diabetes and obesity.
Root bark (sang bai pi): deeper coughs with phlegm obstruction and wheezing; drains fluid for oedema, swelling and difficult urination.
Twig (sang zhi): joint pain, numbness and swelling from wind-damp obstruction (neutral, so for hot or cold types with suitable partners); sudden itching.
Whole root: Liver excess with tremor, spasm, hypertension, red eyes and genital itching.
Fruit: nourishes Liver and Kidney yin and Blood for dizziness, tinnitus, sore back and knees, greying hair, insomnia, thirst and constipation; laxative and expectorant syrups and sore-throat gargles in the West.
Metabolic (leaf and fruit): blood sugar, lipids, adipose tissue and gut microbiota in diabetes, obesity and cardiovascular disease.$hr$),
('mulberry', 'energetics', $hr$Each part acts differently, reflecting mulberry's association with change: the mythical Fusang mulberry bore the ten suns and governed time ("vast seas changing to mulberry fields"); Culpeper placed it under changeable Mercury. Leaves (light, high) treat superficial upper-body heat; root bark (deep) treats deeper Lung phlegm and water; thin twigs enter the channels; sweet-sour fruit supplements fluids.$hr$),
('mulberry', 'traditional_use', $hr$The Shennong Bencao Jing already gave different properties to root bark, leaves and even mushrooms growing on the bark. Black mulberry was grown in European monasteries from the 11th century. Western uses: leaves as antidote to snakebite, aconite and spider bites, for burns (with vinegar or oil) and to stop bleeding; twig and leaf decoction for toothache; ripe berries laxative, unripe binding and menstrual-regulating; berry syrup for mouth and throat inflammation; root bark to kill worms; hardened root juice for toothache and purging.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('lavender', 82), ('lemon', 535), ('lemon-verbena', 2235), ('lemongrass', 2636), ('lesser-periwinkle', 2250),
  ('lily-of-the-valley', 163), ('limeflower', 90), ('lions-mane', 2632), ('lovage', 2236), ('maca', 851),
  ('maitake', 2633), ('marjoram', 107), ('marshmallow', 45), ('meadowsweet', 75), ('milk-thistle', 206),
  ('mint', 55), ('mistletoe', 211), ('motherwort', 131), ('mugwort', 115),
  ('mulberry', 1600), ('mulberry', 1602), ('mulberry', 1603), ('mulberry', 2338)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
