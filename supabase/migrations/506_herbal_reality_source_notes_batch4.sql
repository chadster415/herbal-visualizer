-- 506: Herbal Reality monographs -> Clinical References, batch 4 (20 HR monographs, Celery to Couch grass)
--
-- Same format as 503-505: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Multi-row matches written once: chai-hu -> 224, 2247; comfrey -> 89 (root), 1650 (leaf);
--   corydalis -> 1633 (TCM), 2228
-- Thin HR entries with no traditional-use section: coriander, corn-silk (celery has none either).
-- HR data quirk: couch-grass names "bearberry (Berberis vulgaris)"; Berberis is barberry, so the Latin name is omitted.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Celery seed (66)
-- ============================================================
('celery', 'summary', $hr$Pungent, aromatic seed (Ayurvedic ajmoda) that lightens heavy digestion and acts as a urinary antiseptic diuretic and antispasmodic.$hr$),
('celery', 'clinical_use', $hr$Urinary: apiol is a urinary antiseptic and diuretic for urinary and kidney infections; seed is specific for cold-type kidney and bladder discomfort (frequent pale urine, low back ache, nocturia), while the stalk suits hot-type complaints (cystitis, burning, frequent dark urine).
Musculoskeletal: relieves inflammation and water retention in joint conditions; eases muscular cramps and pain, including with infection.
Digestive: flatulence, borborygmus and intestinal cramps; moves digestion downward.
Respiratory: dilates bronchioles and clears mucus in asthma, bronchitis, cough and sinus congestion.
Reproductive: antispasmodic for dysmenorrhoea and menstrual cramps.
Cardiovascular: heart pain from nervous constriction.$hr$),
('celery', 'energetics', $hr$Pungent and aromatic; like other umbellifers a digestive "lightener". Its volatile oil apiol is antispasmodic, antimicrobial and vasodilating, regulating the balance of tension and relaxation in smooth muscle; with its diuretic action it helps the body expel congested wastes as a whole-body cleanser.$hr$),

-- ============================================================
-- Centaury (159)
-- ============================================================
('centaury', 'summary', $hr$Intensely bitter, cooling gentian-family herb that wakes up appetite and digestion and supports liver and gallbladder; a sustainable alternative to gentian root.$hr$),
('centaury', 'clinical_use', $hr$Digestive: weak or sluggish digestion, poor appetite (including in children and the elderly), dyspepsia, heartburn, reflux, nausea and fullness after meals (with meadowsweet and marshmallow); raises pepsin and stomach acid, pancreatic secretions and bile flow, and tones the gut wall; best taken in small amounts 30 minutes before meals; constipation and bloating; poor nutrition and anaemia. Contraindicated with gastric ulcers and hyperacidity.
Liver and gallbladder: jaundice, gallstones and liver congestion (gallstones need a herbalist, as bitters can move stones); intestinal parasites.
Recovery: convalescence, chronic fatigue, post-viral syndrome and stress-related loss of appetite; lifts the spirits and calms the nerves.
Immune: febrifuge that clears heat through elimination; gentiopicrin is antimalarial.
Metabolic: may help post-meal blood glucose (caution with diabetes medication).
Musculoskeletal: gout, arthritis and rheumatism.
Skin: acne, eczema and boils internally (alterative); infusion topically for cuts, grazes, boils and ulcers.$hr$),
('centaury', 'energetics', $hr$Bitter and cooling: clears heat and inflammation from liver, stomach, spleen and blood, and stops heat rising as anger, erratic heartbeat or manic behaviour. Bitterness works via taste receptors and the nervous system to trigger the whole digestive cascade. Linked to suppressed rage (solar plexus and throat); as a flower essence for timid, submissive people easily dominated or drained by others, giving courage and will.$hr$),
('centaury', 'traditional_use', $hr$Romans called it fel terrae, "bile of the earth". Dioscorides, Pliny and Galen used it to purge choleric humours; Saxons for snakebite and intermittent fever (feverwort). Parkinson (1640): cleansing bitter for liver, gallbladder and spleen and a febrifuge. Culpeper (1653): opens obstructions of liver, gall and spleen, jaundice, worms, joint pain, gout, cramps, wounds and ulcers, to bring on menses and expel a dead birth, and against adder bites: "very wholesome, but not very toothsome". Hool (1918): appetite and digestive tonic, heart strengthener, with raspberry leaf for the delicate and elderly. Grieve: dyspepsia, heartburn, muscular rheumatism, with barberry for jaundice, and as a vermifuge.$hr$),

-- ============================================================
-- Chaga (2754)
-- ============================================================
('chaga', 'summary', $hr$Antioxidant birch fungus taken as a daily decocted tonic for cellular protection, digestive and metabolic health, fatigue and convalescence.$hr$),
('chaga', 'clinical_use', $hr$Cardiovascular: heart disease, high cholesterol, hypertension, high blood sugar and atherosclerosis.
Digestive: protects gastric mucosa in gastritis and ulcers; reduces oxidative stress in IBD; intestinal health tonic; used in Russia as a colonic decoction; hepatoprotective.
Metabolic: beta-glucans lower blood sugar.
Immune: immunomodulating; anti-proliferative and pro-apoptotic in vitro; traditional cancer use (breast, cervix, skin) with limited human data, best within integrative oncology care; polysaccharides boost lymphocytes and block lipid peroxidation.
General: fatigue, convalescence, systemic inflammation and depletion; anti-ageing; prevention of oxidative-stress diseases.
Preparation: heat extracts the active compounds; drink as a decocted tea or add the decoction to smoothies, broths, stews or cacao.$hr$),
('chaga', 'energetics', $hr$Warm and sweet; cytoprotective. In TCM it harmonises the Heart shen, supports memory and concentration, nourishes Liver, Kidneys and Heart, revives the Blood, calms the mind and increases qi, entering the Liver, Spleen, Heart, Kidney and Stomach channels.$hr$),
('chaga', 'traditional_use', $hr$Folk remedy in Russia, Poland and the Baltics for gastritis, ulcers and cancer. In Russia and Siberia a strong decoction was drunk for general health, vitality, preventing illness and recovering from it. Hippocrates mentions chaga infusions for washing wounds. TCM used it for metabolism, cardiovascular health and as an antiseptic and anti-inflammatory.$hr$),

-- ============================================================
-- Chai Hu / Bupleurum (224, 2247)
-- ============================================================
('chai-hu', 'summary', $hr$Versatile TCM shaoyang "pivot" herb that releases lingering pathogens, frees constrained Liver qi and raises sinking yang, depending on dose and partners.$hr$),
('chai-hu', 'clinical_use', $hr$Immune: shaoyang disorders with alternating chills and fever, bitter taste, dry throat, dizziness, fullness under the ribs and dry heaves (Xiao Chai Hu Tang, large 24 g dose); malarial fevers; antiviral (influenza, coronavirus, hepatitis) and immunomodulating. Must be distinguished from purely exterior (taiyang) or deficient interior conditions.
Nervous and emotional: the main herb for Liver qi stagnation: irritability, emotional instability, frequent sighing, dizziness, vertigo, headache, flank and abdominal fullness; chief herb in Xiao Yao San (anxiety, depression, functional GI disorders, PMS); Chai Hu Shu Gan San; antidepressant and neuroprotective. Not for mania, severe anger or Liver Fire, where its raising action worsens heat.
Reproductive: PMS, menstrual pain and irregularity, amenorrhoea (with peony); small doses with cimicifuga and astragalus for uterine prolapse and menopausal deficiency heat (Bu Zhong Yi Qi Tang).
Digestive: reflux, nausea, vomiting, indigestion, bloating and haemorrhoids, acting via the gut-brain axis (Liver invading Spleen; IBS, premenstrual bloating).
Other: low-grade afternoon or evening deficiency fever; prolapse, dragging sensations, discharge; guide herb to the temples in headache (not for Liver yang rising); skin, eye and ear disorders.$hr$),
('chai-hu', 'energetics', $hr$Light, acrid and dispersing; neutral (Shennong) to slightly cool. Dose sets the action: small (up to 3 g) raises yang, moderate (6-9 g) disperses constrained qi (Si Ni San for cold limbs from stagnation, not deficiency), large lifts out a lingering pathogen. Li Gao: acts on Blood in the organs and qi in the channels. Partners direct it: dang gui for Blood stasis, bitter orange for qi stagnation, rehmannia, peony or goji for Blood deficiency, ginseng, atractylodes or poria for qi deficiency, baikal skullcap for heat, ginger or cinnamon for cold. Can deplete yin, so use carefully in deficiency.$hr$),
('chai-hu', 'traditional_use', $hr$The Shanghan Lun (2nd century CE) used it to expel pathogens at the shaoyang level, half interior and half exterior, where the struggle between pathogen and correct qi makes symptoms swing back and forth (Xiao Chai Hu Tang with baikal skullcap, ginseng, pinellia, licorice, ginger and jujube). Also in Si Ni San for qi failing to reach the extremities, Chai Hu Shu Gan San for Liver qi stagnation, and Bu Zhong Yi Qi Tang to raise sinking yang and clear empty heat. Widely prescribed for premenstrual symptoms in China and Taiwan, amenorrhoea in Japan and menstrual irregularity in Pakistan.$hr$),

-- ============================================================
-- Chickweed (88)
-- ============================================================
('chickweed', 'summary', $hr$Cooling, soothing "soother of fires" for itchy, hot, inflamed skin and for heat and irritation in the gut, urinary tract and airways.$hr$),
('chickweed', 'clinical_use', $hr$Skin: a key topical for itching (pruritus), eczema, psoriasis, urticaria, heat rash, bites, stings, boils and spots; drawing and vulnerary for splinters, cuts, wounds, abscesses and ulcers.
Eyes: irritated, inflamed eyes externally; supports eyesight internally (vitamin A).
Digestive: reflux, IBS, gastritis, colitis, indigestion, peptic ulcer and constipation (demulcent, astringent, mildly laxative and carminative); heat in liver and gallbladder; mild appetite suppressant before meals for weight loss.
Urinary: soothing diuretic for cystitis and irritable bladder (seek urgent care for acute UTI); fluid retention and related hypertension; clears uric acid in gout, rheumatism and arthritis.
Respiratory: hot, dry, irritated presentations: harsh cough, asthma, sore throat and hoarseness.$hr$),
('chickweed', 'energetics', $hr$Cooling and moistening; ruled by the moon and water. Suits thin, dry, brittle people needing softening, not watery or phlegmatic types. Resolves heat-and-dryness emotions such as deep anger and grudges; as a flower essence for those weighed down by unresolved past experiences. Homeopathic Alsine media for hot, congested inflammatory states worse in the morning or heat, better for cold air and movement.$hr$),
('chickweed', 'traditional_use', $hr$Culpeper: juice or distilled water for heat and redness in the eyes, painful hot piles, and hot ulcers and sores of the genitals and legs. Gerard: boiled leaves with hog's grease, fenugreek, linseed and marshmallow root as a poultice to take down swelling, which "comforteth, digesteth, defendeth and suppurateth". With elecampane for hydrophobia; juice for scurvy; the water an old remedy for obesity. Dioscorides: crushed with cornmeal as a poultice for inflamed eyes.$hr$),

-- ============================================================
-- Chicory (2227)
-- ============================================================
('chicory', 'summary', $hr$Cooling bitter root with a lingering sweetness that tones liver and gallbladder, gently moves the bowels and steadies blood sugar and sugar cravings.$hr$),
('chicory', 'clinical_use', $hr$Digestive and liver: mild digestive tonic like dandelion; stimulates bile flow; constipation rooted in biliousness or poor liver function; gallstones, jaundice and enlarged liver; reduces heat and inflammation in the gut; counters fermentation and infection in a sluggish gut prone to dysbiosis; expels excess internal mucus; laxative and diuretic; liver and kidney complaints.
Metabolic: high blood sugar with excessive appetite and sugar cravings; regulates appetite.
Musculoskeletal: rheumatism and gout, by improving uric acid elimination.
Immune: lowers temperature in high fevers and inflammation during infection.
Skin: leaf paste for pitta-type inflammatory skin (Ayurveda, physiomedicalism).$hr$),
('chicory', 'energetics', $hr$Cooling bitter that purifies the blood through the liver; earthy, grounding, mildly sedative and relaxing to the nervous system.$hr$),
('chicory', 'traditional_use', $hr$Once considered a better bitter than dandelion. Long used as a coffee substitute or blend, said to "contra-stimulate" by correcting coffee's excitation. Known to the Romans (Pliny) and named differently in nearly every European country; used for bilious constipation, gout and rheumatic complaints.$hr$),

-- ============================================================
-- Chilli peppers / Cayenne (47)
-- ============================================================
('chilli-peppers', 'summary', $hr$Among the hottest herbs: a powerful circulatory stimulant and diaphoretic for cold, depressed tissue, and a capsaicin pain reliever inside and out.$hr$),
('chilli-peppers', 'clinical_use', $hr$Pain: capsaicin depletes substance P, blocking pain and itch without dulling touch, temperature or pressure; liniments for back, muscle, joint and nerve pain (carpal tunnel, rheumatism, neuralgia, sciatica), shingles and post-herpetic neuralgia; rheumatoid arthritis.
Circulation: vasodilator and cardiac stimulant; cold extremities, poor peripheral circulation and tissue damage from poor perfusion; angina; carrier herb that drives other herbs to the tissues; for deeply cold, congested or cyanotic tissue. Not for severe hypertension or systemic heat and inflammation.
Fever and respiratory: diaphoretic to break a fever; coughs, colds, sinus infection, rhinitis and allergic airway inflammation.
Digestive: carminative for flatulence, dyspepsia and colic; stimulates stomach acid and mucosal blood flow (may help prevent ulcers, though sources differ on ulcers and hyperacidity); protects against gut infections; supports the microbiome.
Metabolic: raises energy expenditure and fat oxidation and reduces appetite; take an hour before low-intensity exercise in obesity and hyperlipidaemia.
Nervous and reproductive: low mood with low libido, with damiana or shatavari.
Topical: rubefacient for rheumatic pain; itchy skin and psoriasis.
Dose: very small amounts in prescriptions; daily dietary chilli suffices for home use.$hr$),
('chilli-peppers', 'energetics', $hr$Warming stimulant, hot in the third degree. Best for cold, depressed tissue: pale complexion, dark circles, cold hands and skin, low resistance to infection, poor mucosal tone with congestion and excess mucus. Opens microcirculation and perfusion to the periphery and mucosa, bringing warmth and vitality; Mills: its influence "reaches every organ through its primary influence upon the circulation".$hr$),
('chilli-peppers', 'traditional_use', $hr$Native to Central and South America, used as food and medicine for at least 9,000 years and cultivated in Mexico for about 7,000. Introduced into Ayurveda, TCM, Japanese and Korean medicine; in TCM a digestive stimulant and diaphoretic; in China and Japan a tincture ointment for muscle pain and frostbite.$hr$),

-- ============================================================
-- Chrysanthemum (1572)
-- ============================================================
('chrysanthemum', 'summary', $hr$Cooling TCM flower tea, a specific for red, itchy, inflamed eyes, and for fevers, sore throats and stress-related hypertension.$hr$),
('chrysanthemum', 'clinical_use', $hr$Eyes: any eye inflammation with swelling, itching, redness or dryness, such as conjunctivitis and eczema around the eyes; believed to improve eyesight; poultice or powder externally.
Respiratory and fever: diaphoretic and antiseptic for feverish infections, acute respiratory infection and sore throat, especially with headache and malaise.
Nervous: stress with hypertension, headache, insomnia or dizziness; clears the heat of anger.
Digestive: bitter; increases liver function and bile flow.
Skin: poultice or powder for skin infections, sores, boils and acne.$hr$),
('chrysanthemum', 'energetics', $hr$Cooling and heat-clearing (yellow flowers clear heat and detoxify; white flowers infused in wine for nervous conditions). Recorded in the Shennong Bencaojing. Related plants include Chrysanthemum indicum in TCM and feverfew and tansy in Western herbalism.$hr$),
('chrysanthemum', 'traditional_use', $hr$Brewed as tea or infused in wine and used in several compound prescriptions. Yellow flower tea for fevers, colds, sore throat, eye conditions, vertigo and hypertension; poultice or powder for sore eyes, skin infections, sores, boils and acne. Tong Xiang, the "City of Chrysanthemums", grows about 90% of China's supply.$hr$),

-- ============================================================
-- Cinnamon (167)
-- ============================================================
('cinnamon', 'summary', $hr$Warming, sweet, aromatic spice for anything worse with cold: sluggish digestion, chills, cold joints and pelvic pain eased by warmth; a classic convalescent tonic.$hr$),
('cinnamon', 'clinical_use', $hr$Digestive: cold, sluggish digestion, flatulence and colic; loose, watery stools with undigested food; dysbiosis and candida; restores appetite when run down.
Circulation: Raynaud's, arthritis and circulatory insufficiency; cardiac insufficiency with cold extremities, breathlessness, fluid accumulation and tiredness.
Respiratory: clears mucus; hot decoction to sweat out fevers; with fresh ginger as a tea at the first sign of a cold or chest infection.
Urinary and reproductive: nocturia and frequent urination aggravated by cold; nourishes the reproductive system in infertility and impotence.
Women's health: antispasmodic for dysmenorrhoea; both amenorrhoea and menorrhagia; drying astringent for damp, stagnant pelvic conditions (ovarian cysts, fibroids, endometriosis).
Recovery: convalescence and chronic fatigue, especially when feeling cold.
Formulation: flavours strong medicines.$hr$),
('cinnamon', 'energetics', $hr$Warming, sweet and aromatic with slight bitterness; stimulates circulation, dispels cold and builds core strength. Penetrates deep into the tissues. Especially for sluggish digestion and poor absorption in convalescence, and for congestive lower abdominal or pelvic problems and joint pain made worse by cold and damp.$hr$),
('cinnamon', 'traditional_use', $hr$One of the most valuable spices of early commerce, prized for immediate benefits to digestion and circulation; spices were added to food to aid digestion, prevent gut infection and build resilience. One of Asia's most popular convalescent tonics. Valued as a perfume: the Book of Proverbs mentions a bed perfumed with myrrh, aloes and cinnamon.$hr$),

-- ============================================================
-- Clary Sage (743)
-- ============================================================
('clary-sage', 'summary', $hr$Strongly aromatic herb, mostly used as essential oil, with an affinity for the female reproductive and nervous systems: hormonal symptoms, stress and muscle spasm.$hr$),
('clary-sage', 'clinical_use', $hr$Endocrine and reproductive: sclareol acts as a selective oestrogen receptor modulator; menopausal symptoms, dysmenorrhoea and PMS with low oestrogen, and severe PMS with oestrogen dominance; uterine tonic and spasmolytic; supportive in menarche, labour and menopause; pelvic damp or congestion.
Nervous: stress, anxiety, depression, tension, emotional and mental fatigue, ADHD; linalool is anxiolytic on inhalation; headaches and migraine.
Musculoskeletal: analgesic and antispasmodic for cramps, sore muscles, fibromyalgia, aching legs and stiffness (borneol).
Digestive: leaf and flower tea for bloating, flatulence and IBS.
Respiratory: antimicrobial, mildly expectorant lung tonic for congestion and infection.
Use: essential oil diluted topically or inhaled, never ingested; young leaves as tea or in cooking.$hr$),
('clary-sage', 'energetics', $hr$Decongestant and astringent, for damp and congestion especially in the pelvis. Its aroma is at once restorative and relaxing, grounding yet uplifting, strengthening yet calming, fortifying and clarifying. TCM: strengthens qi and restores mental debility; connects with the po (bodily soul). Euphoric; used in meditation to quiet worry and overthinking, stimulate "awareness from within" and soften hard protective structures.$hr$),
('clary-sage', 'traditional_use', $hr$Romans used the infusion for digestion, breathing and the menstrual cycle, scented bath houses with it, and added it to beer and wine as a hop substitute for bitterness and intoxication; it gave wine a muscatel flavour (muscatel sage). The most popular tea in Britain before black tea arrived; also applied as a poultice.$hr$),

-- ============================================================
-- Cleavers (28)
-- ============================================================
('cleavers', 'summary', $hr$Cooling, demulcent spring lymphatic that clears congestion and supports immunity, the urinary tract and chronic skin conditions.$hr$),
('cleavers', 'clinical_use', $hr$Lymphatic and immune: primary lymphatic herb; spring colds and seasonal infections; lymphoedema, mumps, tonsillitis, glandular fever and fluid retention; raises splenocytes, NK activity and cytokines; integrative cancer support and remission (with medical oversight).
Respiratory: reduces swelling, mucus and congestion of the upper airways.
Urinary: soothing diuretic for cystitis, interstitial cystitis, chronic UTI, urethritis, prostatitis, BPH and epididymitis (with corn silk and marshmallow); silica strengthens mucosal connective tissue.
Skin: eczema, acne and psoriasis, especially dry types, by supporting elimination via liver, kidneys and lymph.
Nervous: Wood's picture of nervousness, sympathetic excess, itchy skin, an unsettled feeling and insatiability (with oat straw, lemon balm or vervain).
Use: best fresh in early to mid spring as a daily tonic; freeze juice (succus) in ice trays.$hr$),
('cleavers', 'energetics', $hr$Cooling and demulcent; moves lymph and reduces tissue stagnation, which allays inflammation and cools systemically. For hot, inflamed or chronic inflammatory states: fluid retention, excess phlegm and rheumatic conditions.$hr$),
('cleavers', 'traditional_use', $hr$Historically used for tumours, cancer, tuberculosis, syphilis and dropsy, and widely as a blood purifier for hot, inflamed skin. Culpeper added earache and "colds of the head". An 1883 British Medical Journal case describes fresh cleavers poultices three times daily more than halving stubborn leg ulcers within a month.$hr$),

-- ============================================================
-- Clove (111)
-- ============================================================
('clove', 'summary', $hr$Warming, pungent flower bud: a local anodyne for toothache and a digestive, antimicrobial and expectorant remedy.$hr$),
('clove', 'clinical_use', $hr$Dental: powder or diluted essential oil on the gum for tooth pain.
Digestive: sluggish upper and lower digestion, intestinal spasm, flatulence, stomach cramps and poor appetite; nausea, vomiting and hiccups, especially when linked to anxiety (with ginger and cardamom); candida and dysbiosis (with neem, calendula or triphala, plus less sugar); intestinal worms.
Respiratory: expectorant and antispasmodic for stuck phlegm, spasmodic cough, bronchitis, asthma (with black seed), pleurisy, laryngitis and sore throat.
Reproductive: premature ejaculation and impotence (supported by trials); low libido; aphrodisiac.
Topical: diluted oil for muscle pain, cramps, headache and low back pain.
Mood: essential oil for severe fatigue, low energy and depression.$hr$),
('clove', 'energetics', $hr$Sweet, pungent and warming. TCM: makes qi descend (akin to carminative), grounding nausea tied to nervousness. Ayurveda: reduces all three doshas, mainly kapha: clears congestion of the lungs and the orifices of the head, lifting lethargy and dullness toward clarity.$hr$),
('clove', 'traditional_use', $hr$First recorded around 300 BC in Han China as a breath freshener. Grown only on the Indonesian spice islands under Dutch control, at one time worth more than its weight in gold; smuggled out in the 18th century, now chiefly grown in Zanzibar. Used for nausea, vomiting, flatulence and weak digestion, and clove oil placed in decayed teeth for pain.$hr$),

-- ============================================================
-- Codonopsis (2407)
-- ============================================================
('codonopsis', 'summary', $hr$Gentle, nourishing TCM qi and Blood tonic, often a substitute for ginseng, for chronic fatigue, depletion and convalescence.$hr$),
('codonopsis', 'clinical_use', $hr$Fatigue and stress: qi deficiency (fatigue, breathlessness, weakness, low motivation, pale skin, weak pulse, deep coldness), burnout after prolonged stress; adaptogen acting on the HPA axis; anti-ageing and longevity tonic.
Immune: chronic run-down states (not acute viral illness); polysaccharide immunomodulation; restores immunity after surgery and chemotherapy; adjunct and antimetastatic in cancer.
Blood: nourishes and regenerates Blood for all ages.
Digestive: prebiotic inulin-type fructans feed Bifidobacterium; antiulcer.
Respiratory: dry, inflamed lungs; COPD.
Metabolic: improves lipids and lowers blood sugar; antioxidant.
Nervous: supports neuronal regeneration in neurodegeneration and nerve damage.$hr$),
('codonopsis', 'energetics', $hr$Sweet and neutral (also described as cooling and moistening); enters the Spleen and Lung channels to replenish qi; moistens and soothes dry, inflamed tissue, especially lungs and gut. A large dose substitutes for Panax ginseng in qi deficiency, a cheaper and more sustainable choice.$hr$),
('codonopsis', 'traditional_use', $hr$Long eaten in China as a deeply nutritive food and medicine; recorded from the Qing dynasty to strengthen the Spleen, tonify the Lungs, nourish Blood and moisten dry, inflamed tissues.$hr$),

-- ============================================================
-- Coltsfoot (60)
-- ============================================================
('coltsfoot', 'summary', $hr$Soothing demulcent, antitussive and antispasmodic for dry, spasmodic coughs and irritated airways; contains low levels of pyrrolizidine alkaloids, so avoid regular or excessive use.$hr$),
('coltsfoot', 'clinical_use', $hr$Respiratory: dry, irritating, tickly, non-productive cough; whooping cough and dry asthmatic cough; Commission E approves it for acute respiratory catarrh with cough and hoarseness and mild inflammation of the mouth and throat; laryngitis and tonsillitis; chronic lung disease (asthma, COPD, chronic bronchitis, emphysema, silicosis, smoking damage) with deep, dry mucus, where it restores cilia and mucosa, dilates bronchi and loosens phlegm. Not for damp, productive coughs. Combine with mullein, white horehound, plantain, marshmallow and licorice; alternatives include cherry bark, pleurisy root, wild lettuce and hyssop.
Digestive: demulcent for inflamed or ulcerated gut; tussilagone reduced colitis damage in vivo.
Skin: fresh bruised leaves for boils, abscesses and ulcers; flower poultice for eczema, sores, varicose veins and bites; facial steam or toner for blemishes and oily skin.
Safety: mainly non-toxic PAs with traces of toxic senkirkine and senecionine; no human toxicity at recommended doses, but avoid regular or excessive use (especially teas, as PAs are water soluble).$hr$),
('coltsfoot', 'energetics', $hr$Fresh herb cooling, dried more heating, which explains conflicting accounts. Both drying and moistening as needed: thickens and dries excess phlegm and astringes mucosa, yet its mucilage soothes dry conditions.$hr$),
('coltsfoot', 'traditional_use', $hr$Culpeper: fresh leaves or juice (cool and dry) for hot, dry cough, wheezing and breathlessness; dried leaves or roots (hot and dry) as tea or smoke for thin rheums on the lungs; distilled water compresses for hot swellings, burns and piles. Principal ingredient of British herb tobacco (with buckbean, eyebright, betony, rosemary, thyme, lavender and chamomile) for asthma and bronchitis; smoked since Dioscorides, Galen and Pliny. Felter: emollient and demulcent for coughs, asthma, whooping cough, laryngitis, bronchitis, scrofula and gut catarrh; powdered leaf as snuff for headache and nasal obstruction. Grieve: "nature's best herb for the lungs"; coltsfoot wine for lung disease, with horehound, marshmallow and ground ivy.$hr$),

-- ============================================================
-- Comfrey (89 root, 1650 leaf)
-- ============================================================
('comfrey', 'summary', $hr$Cooling, moistening tissue healer for wounds, sprains, fractures and joint pain, used mainly externally because of its pyrrolizidine alkaloids.$hr$),
('comfrey', 'clinical_use', $hr$Skin: allantoin speeds granulation and healing and reduces scarring; rosmarinic acid and mucilage soothe; burns, scalds, sunburn, rashes, bruises, bites, ulcers, eczema, acne, psoriasis, atopic dermatitis and venous leg ulcers (clinically supported); poultice, compress, soak or wash (allantoin dissolves in hot water). Do not apply to broken or infected wounds, since fast surface healing can trap infection.
Bone and soft tissue: one of the best herbs for fractures (allantoin, silica, minerals); sprains, strains, contusions, pulled muscles, ligament damage and myalgia; in ankle sprains it reduced pain and swelling and outperformed diclofenac; root ointment reduces pain and stiffness and improves mobility in knee osteoarthritis; gout; warm compresses penetrate well.
Internal (practitioner-only, short-term, low dose): leaf infusion for up to six weeks for slow-healing fractures; gastric and duodenal ulcer, reflux, oesophagitis, ulcerative colitis and hiatus hernia only when safer herbs (slippery elm, marshmallow, licorice, plantain, meadowsweet) fail.
Safety: root is for external use only; internal leaf use is restricted by some regulators (PAs can cause veno-occlusive liver disease); skin absorption of PAs is low.$hr$),
('comfrey', 'energetics', $hr$Cooling, moistening and slightly constricting. Homeopathic comfrey for injuries avoids the PA risk. Emotionally linked to the base chakra: for people lacking structure, providing order and a soothing, grounding layer over raw emotional wounds and trauma; confers determination and the ability to fuse together what has come apart.$hr$),
('comfrey', 'traditional_use', $hr$Its common names reflect long use for wounds, injured tissue and broken bones. Parkinson applied bruised fresh root on leather to fractures, wounds, gout, painful joints, ulcers and gangrene; root decoction externally for mastitis and bleeding piles; internally for lung ulcers and coughing blood. Strong root decoctions, wines or syrups were drunk for pneumonia, quinsy, whooping cough, haemoptysis, diarrhoea, dysentery, leucorrhoea and passive haemorrhage. Young leaves were eaten as greens and the roots roasted with chicory and dandelion as a coffee substitute. Many traditional internal uses have been reconsidered since PA toxicity was discovered.$hr$),

-- ============================================================
-- Cordyceps (2634)
-- ============================================================
('cordyceps', 'summary', $hr$Gently warming, nourishing TCM fungus that tonifies Lung and Kidney: builds stamina, breathing capacity and sexual vitality; cultivated C. militaris is the sustainable choice.$hr$),
('cordyceps', 'clinical_use', $hr$Energy and stress: adaptogen and restorative for acute or chronic stress, fatigue, convalescence, ageing and low resilience; improves blood oxygenation and aerobic capacity; HPA modulation.
Respiratory: antitussive, bronchodilator and expectorant for asthma, bronchitis, COPD, wheezing, breathlessness and phlegm; chronic Lung weakness from qi or yin deficiency.
Reproductive: female fertility; male impotence, premature ejaculation, spermatorrhoea, low libido and low sperm count, quality and motility (cordycepin stimulates testosterone).
Immune: immunomodulating and anti-inflammatory for over- or underactive immunity; beta-glucans activate macrophages, dendritic and NK cells; antiviral (COVID-19, dengue, hepatitis C, Epstein-Barr); adjunct in cancer.
Cardiovascular: protects heart muscle from ischaemia; lowers blood pressure, heart rate and lipids; approved in China for arrhythmia.
Metabolic and liver: lowers blood glucose, improves insulin sensitivity; restores liver function.
Urinary: nephroprotective in chronic and diabetic kidney disease.
Nervous: low mood, depression, anxiety and sleep.$hr$),
('cordyceps', 'energetics', $hr$Gently warming, moist and sweet: fosters strength rather than stimulating, for coldness, weakness and exhaustion. TCM (dong chong xia cao): enters Lung and Kidney, tonifies Kidney yang and jing and nourishes the Lungs, nourishing both what is taken in (breath) and what is stored (constitution).$hr$),
('cordyceps', 'traditional_use', $hr$Ophiocordyceps sinensis has been recorded in Chinese and Tibetan medicine for over 700 years: weak lower back and limbs, nocturia, frequent urination, poor memory, tinnitus, recovery from illness and consumptive cough. Tibetan yartsa gumbu ("worm in summer, grass in winter") has been a male virility tonic for over 500 years; healers in Sikkim, Bhutan and Nepal used it for asthma and erectile dysfunction. Listed as a drug in the Chinese Pharmacopoeia in 1964. Wild O. sinensis is threatened by overharvesting.$hr$),

-- ============================================================
-- Coriander (100)
-- ============================================================
('coriander', 'summary', $hr$Aromatic carminative seed that is unusually cooling and moistening: soothes an irritated gut and clears excess heat.$hr$),
('coriander', 'clinical_use', $hr$Digestive: stimulates digestive enzymes and metabolism in sluggish digestion; aromatic carminative.
Heat and irritation: cools hot irritation in the digestive, urinary and respiratory tracts.
Respiratory and fever: encourages expectoration and sweating (diaphoretic).
Mood: its sweet aroma subtly lifts the spirits.$hr$),
('coriander', 'energetics', $hr$Stimulating yet cooling and moistening; clears excess heat throughout the body, particularly hot irritation of the gut, urinary tract and airways.$hr$),

-- ============================================================
-- Corn Silk (95)
-- ============================================================
('corn-silk', 'summary', $hr$Soothing, nourishing demulcent diuretic for the linings of the urinary tract and kidneys.$hr$),
('corn-silk', 'clinical_use', $hr$Urinary: frequent urination and urgency, cystitis, kidney infection, urethritis, prostatitis and catarrhal conditions of the urinary tract; coats inflamed mucosa, reduces heat and irritation from infection or damage, and flushes out infective agents through diuresis.$hr$),
('corn-silk', 'energetics', $hr$Mild stimulant, diuretic and demulcent acting mainly on the urinary tract and kidneys; forms a protective mucilaginous layer over inflamed linings, guarding against further damage from heat and toxicity.$hr$),

-- ============================================================
-- Corydalis (1633 TCM, 2228)
-- ============================================================
('corydalis', 'summary', $hr$Powerful TCM pain reliever that moves stagnant qi and Blood, used for pain of almost any origin and to aid sleep, without dulling the mind.$hr$),
('corydalis', 'clinical_use', $hr$Pain: musculoskeletal, neuropathic, cardiovascular, digestive and gynaecological pain and traumatic injury, especially from obstruction; over 80 alkaloids act on neurological and inflammatory pathways; combines easily with herbs that target the area; one of the most popular pain herbs in Chinese medicine and increasingly in Western practice.
Gynaecological: dysmenorrhoea; promotes menstrual flow.
Digestive: stomach ulcers.
Sleep: promotes sleep.
Caution: strongly moving at the expense of qi and Blood; use restraint in deficient patients and avoid long-term use without addressing the root cause; pair with dang gui, ginseng or licorice to protect.$hr$),
('corydalis', 'energetics', $hr$Acrid and warm, "mobilising without conserving": invigorates Blood, moves qi and stops pain. Its strength comes at the cost of potentially depleting qi and Blood.$hr$),
('corydalis', 'traditional_use', $hr$Used in Chinese medicine since the 8th century to invigorate Blood, promote qi flow and relieve pain from qi and Blood stasis, for dysmenorrhoea, stomach ulcers and sleep. Historically only narcotic, toxic or restricted herbs such as opium poppy, cannabis and datura exceeded its analgesic power.$hr$),

-- ============================================================
-- Couch Grass (179)
-- ============================================================
('couch-grass', 'summary', $hr$Cooling, moistening demulcent diuretic and urinary tonic for UTIs, gravel and stones, and BPH; "one of the most valuable of our indigenous remedies".$hr$),
('couch-grass', 'clinical_use', $hr$Urinary: all-round urinary tonic (with cleavers and yarrow); cystitis, urethritis, pyelonephritis and interstitial cystitis; concentrated, irritating urine; tones bladder muscle so it empties fully, helping recurrent cystitis; antimicrobial and anti-adhesive (tincture extracts these better, so combine tea and tincture in infection); with marshmallow, corn silk, horsetail and bearberry for UTI; prevents and treats gravel and stones by flushing urates, oxalates, calcium and phosphate (Commission E approved); bedwetting and incontinence (silica).
Prostate: BPH and sub-acute or chronic prostatitis with strangury; tones a hypotonic bladder.
Digestive: mucilage soothes and clears heat from the stomach, intestines, liver and gallbladder.
Musculoskeletal: gout and rheumatism by clearing uric acid.
Respiratory: mild expectorant and demulcent for bronchitis, laryngitis (Commission E), irritating and whooping cough, sore throat and tonsillitis (with sage).
General: spring tonic to eliminate wastes through the kidneys.$hr$),
('couch-grass', 'energetics', $hr$Cooling and moistening; a remedy for heat and irritation in dry, atrophic tissue. Triticin forms soothing mucilage; mannitol is an osmotic diuretic that increases urine volume more than solids, suiting concentrated, irritating urine; agropyrene is antibiotic. Mild stimulation of liver and kidneys helps eliminate heat and wastes. Emotionally, eases making life changes more skilfully.$hr$),
('couch-grass', 'traditional_use', $hr$Dioscorides, Galen, Pliny and Marcellus Empiricus used the root decoction for suppressed urine and bladder stones. Culpeper (1653): "gallantly provokes urine" and eases kidneys oppressed with gravel, taken boiled in white wine as a morning drink; worth more to a physician than "five acres of carrots twice told over". Cherokee: bedwetting, incontinence and stones. In the 1911 BPC as a demulcent diuretic for genito-urinary catarrh. Early 20th century: pyelitis, purulent cystitis, high uric acid, painful urination, strangury, haematuria, prostatitis, gonorrhoea, jaundice and fevers. Bruised root applied to fresh wounds; seeds and rhizomes ground for flour in famine.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('celery', 66), ('centaury', 159), ('chaga', 2754), ('chai-hu', 224), ('chai-hu', 2247),
  ('chickweed', 88), ('chicory', 2227), ('chilli-peppers', 47), ('chrysanthemum', 1572), ('cinnamon', 167),
  ('clary-sage', 743), ('cleavers', 28), ('clove', 111), ('codonopsis', 2407), ('coltsfoot', 60),
  ('comfrey', 89), ('comfrey', 1650), ('cordyceps', 2634), ('coriander', 100), ('corn-silk', 95),
  ('corydalis', 1633), ('corydalis', 2228), ('couch-grass', 179)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
