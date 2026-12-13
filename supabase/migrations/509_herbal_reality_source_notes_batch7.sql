-- 509: Herbal Reality monographs -> Clinical References, batch 7 (20 HR monographs, Henbane to Lady's mantle)
--
-- Same format as 503-508: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Multi-row match written once: honeysuckle -> 1568 (TCM), 2234
-- Thin HR entry with no traditional-use section: horseradish.
-- HR data quirks: juniper attributes "apiol" to juniper (it is celery's; omitted); hibiscus mixes H. sabdariffa
--   (herb 2233) with H. rosa-sinensis uses, so rosa-sinensis-specific uses are labelled.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Henbane (2614)
-- ============================================================
('henbane', 'summary', $hr$Poisonous nightshade-family antispasmodic containing tropane alkaloids (hyoscine); restricted in the UK to qualified herbalists and doctors, used in drop doses only when milder herbs fail.$hr$),
('henbane', 'clinical_use', $hr$Digestive: severe gut spasm and biliary colic; slows transit and secretions in cramping with severe diarrhoea.
Urinary: spasm of the urinary tract.
Respiratory: bronchial spasm, asthma and whooping cough.
Nervous: Parkinson's tremor and excessive salivation; neuralgia, myalgia, Meniere's disease and motion sickness.
External: oil for neuralgia (including sciatica), myalgia and gout.
Conventional use of hyoscine: gut spasm, nausea, overactive bladder, pre-operative medicine, palliative care for respiratory secretions and bowel colic.
Dosing: drop doses with very gradual increases, never exceeding the maximum daily dose.$hr$),
('henbane', 'energetics', $hr$Anticholinergic: dampens the parasympathetic nervous system, which drives involuntary activity such as heart and breathing rate, digestion and urination, hence its relaxation of acute spasm and use in Parkinson's symptoms. Shares tropane alkaloids with datura and belladonna.$hr$),
('henbane', 'traditional_use', $hr$Used as an anaesthetic, analgesic, spasmolytic and sedative; given in childbirth with opium poppy for "twilight sleep" (Wiltshire records). Root necklaces for teething and fits; part of medieval soporific sponges and "sleeping apples" before anaesthesia. Tibetan medicine: seeds for worms, tumours, toothache and lung inflammation. Ayurveda: seed paste on painful joints, gout, neuralgic and dental pain; for Parkinson's tremor and smooth muscle spasm. Traced back to the Babylonians and long linked with soothsaying, witchcraft and magic.$hr$),

-- ============================================================
-- Hibiscus (2233)
-- ============================================================
('hibiscus', 'summary', $hr$Sour, cooling, anthocyanin-rich calyx tea that lowers blood pressure, supports metabolic health and soothes inflamed urinary mucosa in cystitis and recurrent UTIs.$hr$),
('hibiscus', 'clinical_use', $hr$Cardiovascular: lowers systolic and diastolic pressure (ACE inhibition, vasodilation, diuresis); home remedy for mild hypertension or prevention, with a herbalist for moderate to severe cases.
Metabolic: lowers blood lipids and sugars and helps obesity, reducing cardiovascular risk.
Urinary: cystitis and painful urination; nourishes and repairs inflamed tissue during and after UTI; antimicrobial and mildly diuretic; prophylaxis for recurrent UTI (with propolis, corn silk, uva-ursi or juniper); not a stand-alone treatment for infection.
Skin and hair: brightens complexion and promotes hair growth.
H. rosa-sinensis specifically: cold infusion for fever and viral cough; bronchitis and bronchial asthma (India); dysmenorrhoea and menorrhagia (Ayurveda).$hr$),
('hibiscus', 'energetics', $hr$Sweet, sour, cooling and drying (refrigerant); for inflamed, hot, excited tissue states and overactive mucous membranes; rejuvenating and blood-purifying to the cardiovascular system. Ayurveda (H. rosa-sinensis): reduces pitta and kapha, increases vata; cools heat and congestion in urinary and reproductive mucosa; sacred, used in devotion and for the emotional and spiritual heart, pairing with rose.$hr$),
('hibiscus', 'traditional_use', $hr$H. sabdariffa (karkade in Egypt and Sudan): a refrigerant drink to lower body temperature, for cardiovascular and nervous disorders and as a diuretic; flowers for coughs, sore throats and genital problems in North Africa; leaf poultice for wounds and abscesses; traditional hypertension tea in Iran. H. rosa-sinensis in Indonesia and Malaysia: root decoction for venereal disease, fever and sore eyes, and as an antidote to poison; white flower juice for mouth ulcers; flower tea as an expectorant; white buds for hypertension; leaf poultices for boils, sores, headaches and inflammation.$hr$),

-- ============================================================
-- Honeysuckle / Jin Yin Hua (1568, 2234)
-- ============================================================
('honeysuckle', 'summary', $hr$Sweet, cold TCM flower that clears wind-heat, toxic heat and damp-heat: a chief herb for early hot colds and flu, infections, abscesses and inflamed skin.$hr$),
('honeysuckle', 'clinical_use', $hr$Wind-heat: early colds and flu with fever greater than chills, sore throat, headache, cough, yellow or green mucus, floating rapid pulse and red-tipped tongue (Yin Qiao San with forsythia, also for tonsillitis, bronchitis, measles and mumps); up to 30 g in severe cases such as pneumonia; a leading herb in Chinese treatment of SARS and COVID-19. Not for wind-cold (chills greater than fever, clear mucus), which it can worsen.
Toxic heat: sore throat, lung or intestinal abscess, pneumonia; signs of thirst, dry stools, yellow urine, pus, redness, red tongue with yellow coat; gargle with platycodon and forsythia for sore throat and mouth ulcers.
Damp-heat: diarrhoea, dysentery (Bai Tou Weng Tang with pulsatilla; charred to stop bleeding) and painful urination; nausea and vomiting when heat blocks stomach qi.
Skin: boils, sores, swellings (breast, eyes), acne (Cuo Chuan Jian Ji), impetigo wash, furuncles, mastitis, folliculitis and erysipelas (Wu Wei Xiao Du Yin); rosacea, eczema and sensitive skin in cosmetics.
Research: antioxidant, liver-protective, antidiabetic and immune-boosting.$hr$),
('honeysuckle', 'energetics', $hr$Sweet and cold; enters Lung, Large Intestine and Stomach, so it suits upper respiratory, skin (the outward expression of the Lungs) and bowel conditions, balancing this paired organ system in viral infections with both respiratory and gut symptoms. Leading herb among those that "clear heat and relieve toxicity"; cooling and soothing, anti-inflammatory, antiviral and antibacterial.$hr$),
('honeysuckle', 'traditional_use', $hr$First listed around 500 CE in the Ming Yi Bie Lu; the Ben Cao Gang Mu used it for "heat-evil", swellings and dysentery to "protect the body and prolong life", and the Ben Jing Feng Yuan (1695) called it a "holy drug" for detoxifying, drawing pus and treating carbuncles. Taken as distilled jin yin hua dew, in soups, wine, gargles and lozenges (with mint, chrysanthemum and loquat leaf). The stem (ren dong teng, "tolerate winter vine") was decocted with the flowers for infections and early fevers and used as a poultice; leaves as a summer tea to clear heat.$hr$),

-- ============================================================
-- Hops (129)
-- ============================================================
('hops', 'summary', $hr$Bitter, acrid relaxant sedative for insomnia, nervous tension and stress-driven digestion; avoid in significant depression.$hr$),
('hops', 'clinical_use', $hr$Nervous: insomnia, especially with anxiety (enhances GABA; possible melatonin receptor action), best taken in the evening with valerian, passionflower or skullcap; moderate tension and anxiety; acute anxiety and panic; tension headaches, earache and neuralgia; antispasmodic and analgesic for pain linked to central sensitisation.
Digestive: stress-related stomach and duodenal ulcers, indigestion, diarrhoea, colic, IBS and spasm; bitter cholagogue for liver and gallbladder obstruction and cholecystitis.
Reproductive: anaphrodisiac for excessive sexual excitability; nervous irritability with spermatorrhoea, bladder irritability, premature ejaculation and priapism (BHP); amenorrhoea, dysmenorrhoea, hot flushes and menopausal bone loss.
Cautions: oestrogenic (8-prenylnaringenin), so unsuitable with oestrogen-sensitive cancers and may cause breast tissue growth in men with long-term use; can worsen depression.$hr$),
('hops', 'energetics', $hr$Acrid relaxant antispasmodic, like valerian, lobelia and catnip; for constricted, tense tissue with emotional and physical tension. Traditionally thought to engender melancholy and aggravate cold, stagnant people, hence avoiding it in severe depression. Flemish legend tells of the devil giving hops and brewing to a heartbroken apprentice.$hr$),
('hops', 'traditional_use', $hr$Native to Europe and western Asia; first recorded in beer in 736 CE and adopted in Britain by the 14th century. North American use: poultice for swelling and bruises, heated cloth bag on the chest for pneumonia, sedative "nerve medicines". Culpeper and Grieve: heat-sensitive headache, nervous irritation, indigestion, jaundice and liver complaints; warm hop pillows and poultices for neuralgia, toothache and earache; irritable bladder and kidney conditions. Ayurveda: restlessness, indigestion and tension headache.$hr$),

-- ============================================================
-- Horse Chestnut (62)
-- ============================================================
('horse-chestnut', 'summary', $hr$Cooling, drying, astringent venous tonic seed, internally and externally, for chronic venous insufficiency, varicose veins, haemorrhoids and oedema.$hr$),
('horse-chestnut', 'clinical_use', $hr$Circulatory: chronic venous insufficiency (Commission E and EMA approved): varicose veins, swollen, heavy, aching or itchy legs, night cramps; haemorrhoids; phlebitis; spider veins, fragile capillaries and easy bruising; haematoma, contusions and sprains; reduces DVT risk with CVI and before long flights or surgery; contraceptive-pill-related venous problems. Combine with yarrow, gotu kola, bilberry or prickly ash; massage creams toward the heart; compression stockings and leg elevation help.
Nerve compression from oedema: carpal tunnel, disc lesions, sciatica, trigeminal neuralgia, Bell's palsy; diabetic neuropathy and ulcers.
Reproductive: pelvic venous congestion causing menstrual pain; premenstrual fluid retention.
Digestive: tannins ease diarrhoea but may constipate.
Cautions: low oral absorption, so often used both orally and topically; internal use with a herbalist; prefer topical where there is gastric ulcer or gut irritability; do not apply to broken skin.
Other: crushed seed water as a soap substitute; aescin in skin-tightening cosmetics.$hr$),
('horse-chestnut', 'energetics', $hr$Cooling, drying and constricting. Aescin saponins inhibit enzymes that break down capillary walls, "sealing" capillaries to reduce leakage and oedema, and increase venous tone and flow; aesculin and flavonoids add anti-inflammatory action. Flower essence for repeating the same mistakes, poor boundaries and absent-minded children; Wood used it for obsessive, racing thoughts.$hr$),
('horse-chestnut', 'traditional_use', $hr$Used for peripheral vascular problems, haemorrhoids, rheumatism, leg cramps, neuralgia, bladder and bowel problems, diarrhoea and fever; a remedy for congestion with throbbing and dull aching anywhere. King's American Dispensatory (1898): bark tea as tonic, astringent and febrifuge for malaria, fever and dysentery; bark infusion on gangrenous ulcers; seed oil for neuralgia and rheumatism. In the 1800s used internally for visceral neuralgia from congestion and specifically for rectal irritation, haemorrhoids and proctitis (seed tincture 5-20 drops).$hr$),

-- ============================================================
-- Horseradish (113)
-- ============================================================
('horseradish', 'summary', $hr$Hot, pungent stimulant root that dispels cold, damp, mucus-laden congestion in the gut and airways and clears urinary obstruction.$hr$),
('horseradish', 'clinical_use', $hr$Digestive: cold, damp states with loose stools, poor appetite, nausea, flatulence, indigestion and abdominal swelling; gastroenteritis; candida and dysbiosis.
Respiratory: excess mucus, cough, sinusitis, chronic bronchitis and chronic asthma; promotes expectoration.
Musculoskeletal: arthritis, gout, neuralgia and cold extremities (circulatory stimulant and analgesic).
Urinary: blocked urination, dysuria, stones and anuria; nephritis and cystitis.
Infection: chronic infections with mucus, infected wounds, parasites, food poisoning and flu (sulphur compounds are antibiotic).
External: rubefacient, drawing blood to the skin.
Thyroid: glucosinolates can depress thyroid function, helpful in hyperthyroidism but contraindicated in hypothyroidism.$hr$),
('horseradish', 'energetics', $hr$Hot and pungent: sinigrin yields allyl isothiocyanate (mustard oil). Suited to cold, damp conditions with poor circulation and excess phlegm; kindles digestive fire and drives out obstructions by expectoration or urination; antiseptic and analgesic.$hr$),

-- ============================================================
-- Horsetail (151)
-- ============================================================
('horsetail', 'summary', $hr$Cooling, astringent, silica-rich herb for rebuilding bone and connective tissue, strengthening hair and nails, and toning the urinary tract; short-term use only.$hr$),
('horsetail', 'clinical_use', $hr$Musculoskeletal: osteoporosis (especially menopausal), degeneration of bones, ligaments and tendons; fractures once correctly set, internally and topically (with gotu kola and nettle); sprains, strains, torn tendons and joint injuries; post-surgical healing; promotes osteoblasts and limits osteoclasts.
Hair, skin and nails: hair loss and brittle nails (infused oil with rosemary, nettle or amla); wounds and ulcers; styptic decoction to stop bleeding.
Urinary: UTI support during and after infection (with corn silk, bearberry or juniper; not alone); recurrent cystitis, gravel and kidney stones; minor bleeding and ulceration of the urinary tract; BPH; strengthens bladder in prolapse and incontinence.
Blood: nutritive in anaemia (with nettle) and after long illness.
Respiratory: rebuilds elastic lung tissue in bronchitis and asthma.
Use: infusion or decoction for minerals; short courses (two to four weeks, up to three weeks for first aid) as long-term use may deplete thiamine and potassium.$hr$),
('horsetail', 'energetics', $hr$Cooling and drying; cooling through gentle detox via diuresis, and drying and toning to mucous membranes through astringency. A bone and connective tissue tonic and nutritive blood tonic, rich in silica, calcium, manganese and potassium.$hr$),
('horsetail', 'traditional_use', $hr$Used since Greek and Roman times to stop bleeding, heal ulcers and wounds, and for tuberculosis and kidney problems. Culpeper: "very powerful to stop bleeding in or outward", for ulcers and inflammation. Its ash was used for acid dyspepsia. In China called "eyes of fire" and used for eye disorders, as also in early Western practice.$hr$),

-- ============================================================
-- Huang Lian / Coptis (1561)
-- ============================================================
('huang-lian', 'summary', $hr$One of the coldest, most bitter TCM herbs: berberine-rich, it drains fire and dries damp-heat, especially in gut infection and inflammation.$hr$),
('huang-lian', 'clinical_use', $hr$Digestive: damp-heat diarrhoea or dysentery with pus, blood, burning anus, foul stools and tenesmus; gastritis, stomach ulcer, burning pain, acid reflux, vomiting and nausea, bleeding gums (berberine works locally in the gut despite poor absorption). Formulas: with skullcap and rhubarb (Xie Xin Tang family), mu xiang for bloody dysentery (Xiang Lian Wan), wu zhu yu for reflux and gastritis (Zuo Jin Wan), perilla for nausea.
Fire and fever: high fever, irritability, insomnia, nosebleeds or vomiting blood from Liver or Heart fire (Heart fire with tongue ulcers and mania); heat in the ying and blood levels (Qing Ying Tang, Qing Wen Bai Du Yin).
Nervous: insomnia, restlessness and palpitations with cool limbs (Jiao Tai Wan with cinnamon); phlegm-heat agitation with bitter taste (Huang Lian Wen Dan Tang).
Musculoskeletal: damp-heat arthritis with red, swollen joints worse for heat (rheumatoid, gouty), not cold-damp types.
Metabolic: berberine for type 2 diabetes; Stomach heat "wasting and thirsting".
Antiviral (influenza, hepatitis) and antifungal.
Skin and eyes: powder in ointment for hot, swollen, pus-filled sores, burns and boils (not for dry or cool skin); wash for red, painful eyes and epidemic eye infection; mouth and tongue ulcers.
Cautions: avoid in yin or yang deficiency; cold readily damages digestion; caution in qi and Blood deficiency.$hr$),
('huang-lian', 'energetics', $hr$Extremely bitter and cold: bitter drains and dries, cold overcomes heat, giving exceptional fire-draining and damp-drying power. Chinese sayings: "a mute eating huang lian" (suffering in silence) and "good medicine tastes bitter".$hr$),
('huang-lian', 'traditional_use', $hr$The Shennong Bencao Jing used it for eye pain and tearing, to brighten the eyes; a Ming dynasty text records a huang lian eye wash for an epidemic eye infection. Used against fevers since the Han dynasty and central to the Qing dynasty Warm Disease School. Traditional uses: damp-heat in stomach and intestines, sedating fire and resolving toxicity, and topical powder for abscesses, carbuncles, burns and inflamed swellings.$hr$),

-- ============================================================
-- Hyssop (53)
-- ============================================================
('hyssop', 'summary', $hr$Aromatic, bitter, diaphoretic expectorant for congested coughs, feverish colds and bronchitis, also a digestive and convalescent tonic.$hr$),
('hyssop', 'clinical_use', $hr$Respiratory: upper and lower respiratory infection with congestion and cough; stubborn coughs (with mullein or licorice); bronchitis (with thyme, garlic or elecampane); nasopharyngeal catarrh; asthma (anti-inflammatory, relaxes smooth muscle); common cold tea with elderflower, boneset, peppermint and yarrow.
Fever: hot tea to induce sweating; peripheral vasodilator.
Children: feverish colds and persistent coughs (with lime blossom, elderflower, calendula, chamomile); calming.
Digestive: sluggish digestion, wind, colic, bloating and poor appetite (marrubiin stimulates motility and secretions including bile).
General: tonic in exhaustion and convalescence; anxiety states.
Skin: poultice or infused oil of flowering tops for cuts, bruises and joint or muscle pain.$hr$),
('hyssop', 'energetics', $hr$Aromatic, bitter, tonic and expectorant; anti-inflammatory, calming and antimicrobial; promotes perspiration to cool fevers. In Ayurveda the fresh juice is sometimes given for cramping and bloating.$hr$),
('hyssop', 'traditional_use', $hr$A kitchen herb for flavouring and a long-standing respiratory remedy for coughs, chronic catarrh, asthma and bronchitis; hot tea for feverish colds. Considered a tonic to the urinary, digestive and nervous systems; Grieve called hyssop tea "a grateful drink, well adapted to improve the tone of a feeble stomach". Green tops in tea or soup for asthma; also for anxiety and hysteria.$hr$),

-- ============================================================
-- Iceland Moss (48)
-- ============================================================
('iceland-moss', 'summary', $hr$Cooling, moistening, mucilaginous and mildly bitter lichen that soothes dry coughs and irritated throats and protects an inflamed stomach.$hr$),
('iceland-moss', 'clinical_use', $hr$Respiratory: dry and chronic coughs, mouth and throat irritation, bronchial irritation and dry airways; relaxing expectorant that also breaks up tough mucus in nose, throat and chest; chronic bronchitis and blocked sinuses; BHP formula of Iceland moss, licorice and lobelia.
Digestive: coats and protects gastric and duodenal ulcers; gastritis, hiatus hernia, reflux oesophagitis and acid irritation; also low-grade stomach infection with low stomach acid; bitterness aids appetite and digestion.
Skin: in topical formulations for eczema, dry and irritated skin.$hr$),
('iceland-moss', 'energetics', $hr$Cooling and moistening, demulcent and bitter: soothing yet stimulating to digestion. Its essence is protection and fortification, enduring harsh, cold, barren landscapes; associated with clarity, endurance and resilience.$hr$),
('iceland-moss', 'traditional_use', $hr$A vital famine food for Sami and Nordic peoples, made into porridge and bread with rice or flour; in Iceland added to soups, porridge, sausages and skyr, and distilled into schnapps. Boiled into a medicinal broth for respiratory illness, chronic cough, asthma and tuberculosis, and used as a digestive bitter. Industrially used for glucose in Russia during the 1942 sugar shortage.$hr$),

-- ============================================================
-- Blue Flag / Iris (31)
-- ============================================================
('iris', 'summary', $hr$Pungent, bitter, warming alterative root that stimulates liver, gallbladder, pancreas and lymph to clear congestion, used for skin, glandular and digestive problems; narrow therapeutic window.$hr$),
('iris', 'clinical_use', $hr$Digestive and liver: poor digestion and constipation from low bile and liver dysfunction; mild laxative; small doses for nausea (large doses are emetic); chronic hepatitis; duodenal catarrh with jaundice and pale stools; both diarrhoea and constipation by restoring gut tone; stimulates pancreatic and salivary secretions.
Lymphatic: congested, atonic tissue; soft glandular enlargement (poke root for harder ones); lymphadenitis with poke root (BHP); congestion of throat, head and breasts (serious conditions only with a herbalist); fluid accumulations (ascites, generalised oedema); weight loss in Ayurveda.
Endocrine: soft goitre, over several months.
Skin: eczema, psoriasis and eruptions internally and as cream; boils with burdock and echinacea (BHP).
Musculoskeletal: rheumatic conditions, toxic sciatica, rheumatoid and psoriatic arthritis.
Nervous: headaches and migraine from rising heat; mood swings between excitement and apathy; hyperactivity followed by exhaustion.
Use under a herbalist because of its narrow dose range.$hr$),
('iris', 'energetics', $hr$Pungent, bitter and warming; Culpeper: hot and dry in the second degree. For stagnation and atrophy of the mucosa and under-functioning digestion (liver, pancreas, lower bowel); an alterative that clears via blood and lymph. Stableford: promotes personal expression and creativity; mildly nervine, balancing an under-active parasympathetic and over-active sympathetic system.$hr$),
('iris', 'traditional_use', $hr$Widely used by the Eclectics. Ellingwood: liver conditions with jaundice, pale stools and low urine (any chronic jaundice); irritable, inflamed digestive mucosa with nausea, pain after fatty meals, burning diarrhoea; dropsy; antisyphilitic where glands were inactive; psoriasis, eczema, ulcers and goitre. Felter: best for soft glandular enlargements. King's American Dispensatory: digestive, lymphatic and nervous conditions. Priest and Priest: a positive alterative for chronic torpid conditions, specific for hepatic congestion from venous or lymphatic stasis.$hr$),

-- ============================================================
-- Irish Moss (49)
-- ============================================================
('irish-moss', 'summary', $hr$Nutrient-dense red seaweed with soothing gels: a traditional cough remedy, prebiotic bulk laxative and convalescent food.$hr$),
('irish-moss', 'clinical_use', $hr$Respiratory: soothing, demulcent, cooling cough remedy.
Digestive: bulking laxative and prebiotic polysaccharide gel.
Cardiovascular: minerals (potassium, magnesium, iodine, calcium) and omega-3s help hypertension and cholesterol balance.
Nutrition and immunity: protein comparable to pulses, nuts and seeds; vitamins A, B (including some usable B12), C, D, E and K; convalescent broth (for example with mushroom and miso as a vegetarian alternative to bone broth).
Used internally and topically.$hr$),
('irish-moss', 'energetics', $hr$Soothing, demulcent and cooling; gentle but deeply supportive and nourishing.$hr$),
('irish-moss', 'traditional_use', $hr$A Western herbal convalescent food taken in broth, and a traditional cough remedy, often boiled with licorice, ginger and aniseed.$hr$),

-- ============================================================
-- Jamaican Dogwood (2461)
-- ============================================================
('jamaican-dogwood', 'summary', $hr$Cooling, relaxing analgesic and sedative for nerve pain, migraine and insomnia from pain or tension; short-term, practitioner-guided use because of toxicity.$hr$),
('jamaican-dogwood', 'clinical_use', $hr$Pain: neuralgia (sciatica, facial and post-shingles nerve pain), toothache and migraine (with feverfew, wood betony and ginger; feverfew, butterbur and others have better trial evidence); symptomatic relief while the root cause is treated, often as a separate acute medicine.
Sleep: insomnia from pain, nervous tension, worry or stress (with chamomile, lime flower, hops or valerian).
Anxiety: acute anxiety and panic (with passionflower, motherwort and lemon balm).
Musculoskeletal: rheumatism, arthritis and tension-related pain.
Reproductive: dysmenorrhoea (with valerian and cramp bark); historically false labour pains and threatened miscarriage with viburnum.
Digestive: acute gut spasm and pain.
Respiratory: violent, spasmodic or persistent coughs, bronchitis and asthmatic wheeze (alternatives: wild cherry bark, hyssop, elecampane).
Cautions: evidence is from animal studies only; dose limits apply; excess causes nausea, vomiting, headache, salivation, sweating and slow heart rate, and overdose can be fatal.$hr$),
('jamaican-dogwood', 'energetics', $hr$Cooling and relaxing: for nervous excitement, restlessness and heightened pain sensitivity, and for tense, constricted states from prolonged neuromuscular overstimulation (muscle tension, headaches, gut cramps). Mildly narcotic and hypnotic.$hr$),
('jamaican-dogwood', 'traditional_use', $hr$Used by Antillean peoples as an analgesic; narcotic and soporific properties described in 1844 and recommended in place of opium, without its constipation or headaches (BPC 1911). King's American Dispensatory (1898): insomnia, nervous unrest, spasm, pain, migraine and neuralgia, especially prolonged insomnia in the elderly and nervous. Ellingwood (1919): useful where opium or morphine could not be taken; insomnia from worry, anxiety and neurasthenia. Wren (1915): asthma, whooping cough and chronic bronchitis, and with black haw for female complaints. Topically for toothache, mouth infections and haemorrhoids; 10-20 drops of fluid extract every 2-3 hours.$hr$),

-- ============================================================
-- Japanese Knotweed / Hu Zhang (2623)
-- ============================================================
('japanese-knotweed', 'summary', $hr$Cold, bitter TCM root (hu zhang, "tiger's cane") that invigorates Blood, clears heat and toxicity and drains damp; rich in resveratrol for vascular health.$hr$),
('japanese-knotweed', 'clinical_use', $hr$Pain from Blood stasis: sharp, fixed, stabbing pain; trauma (with dang gui and safflower), menstrual pain (with Chinese motherwort and red sage), painful obstruction of joints (with milettia vine); amenorrhoea from Blood stasis with heat (not cold).
Liver and gallbladder: damp-heat jaundice (viral hepatitis, alcohol), cholecystitis, gallstones, pancreatitis, drug-induced hepatitis (added to Yin Chen Hao Tang).
Reproductive: damp-heat vaginal discharge (with Job's tears and dioscorea).
Respiratory: cough with yellow phlegm (with baikal skullcap, loquat leaf and honeysuckle); viral respiratory infections.
Abscesses: internal abscesses with honeysuckle, forsythia and dandelion; fresh herb on external abscesses, burns (with sesame oil), skin infections and snakebite.
Cardiovascular: capillary tonic and circulatory support for peripheral stagnation and degenerative vascular conditions (resveratrol, rutin).
Digestive: anthraquinones give a gentle laxative effect as tincture (with rhubarb or yellow dock).
Immune: Buhner's protocols for Lyme disease (with cat's claw and baikal skullcap).
Foraging caution: invasive stands are often sprayed with herbicide.$hr$),
('japanese-knotweed', 'energetics', $hr$Cold and bitter; enters Liver, Gallbladder and Lung. Primarily invigorates Blood and removes stasis where heat is present; bitter drains excess heat, damp and toxicity downward and descends rebellious Lung qi in cough. A nutritive Blood tonic (vitamins A and C, minerals) that balances tone in the microcirculation; a longevity and anti-ageing herb. Usually a supporting herb in formulas.$hr$),
('japanese-knotweed', 'traditional_use', $hr$Recorded in the Ming Yi Bie Lu (around 500 CE) and included in over 77 classic formulas; also traced to the late Han dynasty. Used for menstrual and traumatic pain, painful obstruction, jaundice, gallstones, vaginal discharge, internal abscesses and cough with yellow phlegm, and topically for burns, abscesses, skin infections and snakebite. Young shoots are eaten as food in China and Japan.$hr$),

-- ============================================================
-- Jujube / Chinese Red Date (1528)
-- ============================================================
('jujube-fruit', 'summary', $hr$Warm, sweet, nourishing fruit that fortifies digestion and Blood, calms exhaustion-driven emotional distress and harmonises formulas by protecting the gut from harsher herbs.$hr$),
('jujube-fruit', 'clinical_use', $hr$Digestive: weak Spleen and Stomach qi with fatigue, shortness of breath, sallow complexion, poor appetite and loose stools; eaten alone, in cooking, porridge or cookies.
Blood: pallor, fatigue, dry eyes, brittle nails, scanty or absent menses and dizziness.
Nervous: emotional disorders from nervous exhaustion: restlessness, yawning, grief and crying (Blood deficiency harming the shen), anxiety and panic; compared with sour jujube seed (suan zao ren), the fruit suits severe emotional exhaustion with irritability and pallor, the seed insomnia with night sweats and flushing (yin deficiency).
Immune: very high vitamin C (200-800 mg per 100 g fresh) plus carbohydrate and protein; with ginger or cinnamon to support fluids during sweating therapies.
Formulation: with fresh ginger to protect digestion from cold, bitter, acrid or draining herbs without blunting them (unlike licorice, which can reduce their action).$hr$),
('jujube-fruit', 'energetics', $hr$Sweet and warm; mildly sedative and neuroprotective; nourishes qi and Blood, moistens, and harmonises other herbs while replenishing lost fluids.$hr$),
('jujube-fruit', 'traditional_use', $hr$Used in Chinese medicine to fortify Spleen and Stomach qi (with breath, the main source of acquired qi) and to generate Blood and fluids; for nervous exhaustion with grief, crying and restlessness. Called "the natural vitamin C pill"; one of the best-tasting medicinal herbs.$hr$),

-- ============================================================
-- Juniper (103)
-- ============================================================
('juniper', 'summary', $hr$Warming, clarifying aromatic berry with an affinity for the urinary and musculoskeletal systems: antiseptic diuretic for cystitis and gout, and an uplifting essential oil.$hr$),
('juniper', 'clinical_use', $hr$Musculoskeletal: gout (clears uric acid and crystals), arthritis and rheumatic conditions in cold, damp, stagnant people; joint and muscle pain internally and topically (inhibits COX-2).
Urinary: strongly antiseptic and diuretic; cystitis, urinary infection or retention (with corn silk and nettle leaf); avoid with kidney damage or infection.
Overlap: older people with joint pain plus difficult urination, water retention or bloating.
Digestive: indigestion, flatulence, abdominal pain and food poisoning; stimulates appetite.
Reproductive: dysmenorrhoea, including warming massage oil.
Nervous: essential oil by inhalation or massage for ADHD, depression, low confidence, negative thoughts, unhelpful habits and psychological stagnation (with lemon or grapefruit).
Skin and scalp: diluted oil (about 2%) for hair growth, psoriasis and oily, congested skin.$hr$),
('juniper', 'energetics', $hr$Warming, gently stimulating, cleansing and purifying; stimulates circulation and appetite. TCM: strengthens the will (zhi) of the water element, governing fear and courage, hence its use for confidence, self-worth and releasing fear and negative thoughts.$hr$),
('juniper', 'traditional_use', $hr$Medicinal use dates to ancient Egypt. Culpeper: "strengthens the brain" and nerves; for dropsy, venomous bites and "fits of the mother" (ironic given gin's later name "mother's ruin"). Grieve: cardiac and hepatic dropsy; in France for chest complaints, scrofula, leucorrhoea and infective discharges. Hildegard of Bingen: juniper-branch saunas for the chest, lungs and liver.$hr$),

-- ============================================================
-- Kapikacchu / Velvet Bean (2575)
-- ============================================================
('kapikacchu', 'summary', $hr$Ayurvedic reproductive and nervous restorative whose seed is rich in L-dopa: specific for Parkinson's disease and a tonic for libido and fertility.$hr$),
('kapikacchu', 'clinical_use', $hr$Nervous: Parkinson's disease (L-dopa crosses into the brain and becomes dopamine; seed up to 7%); tremors, twitching, spasms, cramps, numbness and paralysis; possibly ADHD (modulates dopamine, serotonin and noradrenaline); mildly sedative and anxiolytic (mucunine); with brahmi, gotu kola, jatamansi and gokshura.
Reproductive: male low libido, infertility, impotence, premature ejaculation and spermatorrhoea; improves sperm count, quality and testosterone; libido and stamina in women too; root as uterine stimulant for period pain; with ashwagandha, safed musli, shatavari and gokshura.
Digestive: nervous gut spasm, pain and gas (with fennel, ginger, chitraka); pod hairs (with jaggery and butter, then a purgative) for roundworm; slows glucose absorption in diabetes.
Fluids: root decoction for oedema and painful urination.$hr$),
('kapikacchu', 'energetics', $hr$In Ayurveda the ultimate restorative and tonic for the male and female reproductive systems, strengthening organs, libido, vigour and stamina; also a restorative for the nervous system.$hr$),
('kapikacchu', 'traditional_use', $hr$Used in Africa and Ayurveda mainly for mood, fertility and neurological function, especially Parkinson's. Indian reports also cite diabetes, diarrhoea, gout, aches, gonorrhoea, period pain, rheumatism, sexual debility, snakebite, sterility, tumours, worms and dizziness. Communities in northern Andhra Pradesh combine the root ("dulandundi") with giant milkweed and nirgundi for tuberculosis.$hr$),

-- ============================================================
-- Kava (138)
-- ============================================================
('kava', 'summary', $hr$Pacific Island root that relieves anxiety and tension, eases sleep and promotes sociability; banned in the UK and EU.$hr$),
('kava', 'clinical_use', $hr$Nervous: nervous anxiety, tension and restlessness (former Commission E indication; an observational trial of 156 patients showed clear benefit); sleep; used as an alternative to benzodiazepines and to alcohol socially; neuroprotective via reduced oxidative stress and inflammation.
Musculoskeletal: muscle relaxant and analgesic for rheumatism; kavain inhibits COX.
Pain: local anaesthetic effect in the mouth; neuralgia and toothache; possible dental use.
Urinary: diuretic; relieves burning and pain of UTIs; dysuria and nocturia.
Other historical uses: bronchitis and dyspepsia.
Legal status: banned in the UK and EU since 2002; available in Australasia, the Pacific and the US.$hr$),
('kava', 'energetics', $hr$Bitter and relaxing. Kavalactones enhance GABA-A binding (not at the benzodiazepine site), block sodium and calcium channels, inhibit noradrenaline reuptake and MAO-B, and activate Nrf2. Promotes connection and wellbeing; low Pacific cancer rates and lab studies hint at antitumour effects.$hr$),
('kava', 'traditional_use', $hr$Drunk in Pacific cultures for over 2,000 years; central to ceremonies in Vanuatu, Tonga, Fiji and Pohnpei, exchanged at weddings, to welcome guests and to ask forgiveness; once reserved for male royalty and priests, widely used since the 1970s-80s. The root is pounded, chewed or grated into a cold infusion in a wooden kumete and served in coconut-shell cups; a faikava session may involve over three litres per person. A kava cup is on Pohnpei's flag. Healers deliberately induced the scaly "kava dermopathy" to clear fungal infections and psoriasis.$hr$),

-- ============================================================
-- Kutki (227)
-- ============================================================
('kutki', 'summary', $hr$Intensely bitter, cooling Himalayan root: a premier Ayurvedic liver protector and immunomodulator for liver damage, allergic and autoimmune inflammation.$hr$),
('kutki', 'clinical_use', $hr$Liver: protects against drug-induced and hepatitis (B, C) damage; cirrhosis and liver inflammation; increases bile, lowers bilirubin in jaundice; relieves bitter or sour taste, acidity and nausea (with bhumiamalaki, amla, guduchi, manjishta; add warming aromatics to prevent griping).
Digestive: low doses (under 1 g daily) kindle agni and peristalsis; large doses purge (panchakarma); dysentery with blood, mucus or parasites; "scrapes" toxic accumulations and fat; constipation or diarrhoea with rhubarb, senna, fennel, ginger or cardamom.
Immune and allergy: asthma (reduces severity and duration of attacks), rhinitis and eczema with heat (with long pepper, ephedra and licorice); autoimmune conditions (rheumatoid arthritis, psoriasis, Crohn's); acute and chronic infections; antibacterial.
Respiratory: coughs, chest infections, colds, flu, bronchial asthma (expectorant); a four-herb formula helped mild to moderate COVID-19.
Cardiovascular: palpitations from pitta heat; congestive heart failure (watery diarrhoea reduces fluid load), heart disease, cholesterol and atherosclerosis; with licorice and sugar for heart disease.
Skin: eczema, itching and psoriasis (purifies blood).
Endocrine: diuretic and hypoglycaemic in diabetes.
Fevers: cooling in high temperatures.
Caution: can aggravate vata; unsuited to depleted, cold or dry people.$hr$),
('kutki', 'energetics', $hr$Powerfully bitter, cooling and drying; reduces heat, inflammation, dampness and metabolic congestion; balances pitta and kapha. A purifier that restores function by clearing excess, with special affinity for the liver.$hr$),
('kutki', 'traditional_use', $hr$Used for centuries in Indian, Greek and Arabian medicine as a liver protector, anti-asthmatic and immunomodulator. Mentioned in all three major Ayurvedic classics (Charaka, Sushruta, Ashtanga Hridaya) and most medieval Nighantus; used for fevers. Part of tikta ghrita (bitter ghee), kalmeghasava (liver and jaundice), triphala ghrita and Maha Yogaraj Guggulu (joints).$hr$),

-- ============================================================
-- Lady's Mantle (1014)
-- ============================================================
('ladys-mantle', 'summary', $hr$Bitter, cooling, astringent rose-family tonic for lax, damp tissue, especially of the uterus and gut, and a classic wound herb.$hr$),
('ladys-mantle', 'clinical_use', $hr$Reproductive: heavy and painful periods from congestion or weak uterine tissue; irregular menstruation; leucorrhoea; from menarche to menopause, including premenstrual anxiety and mood swings and unexplained infertility; fibroids and endometriosis (with yarrow and calendula); post-partum prolapse risk, recovery after miscarriage or abortion; vaginal dysbiosis, thrush and pelvic inflammatory disease; premenstrual breast swelling and restoring breast tone after weaning; sitz bath or cream for perineal tears and episiotomy. Acts locally rather than hormonally.
Digestive: acute, non-specific diarrhoea and dysentery (with agrimony or tormentil); flaccid, hyperpermeable gut mucosa; nausea, indigestion and fat digestion.
Mouth, throat and eyes: mouthwash for ulcers, gargle for laryngitis, mild infusion as eyewash for conjunctivitis.
Skin: minor open wounds, fistulous ulcers, rectal tears; suppository for haemorrhoids.
Cardiovascular: venous insufficiency with heavy legs and haemorrhoids.
Fluids: phlegmatic coughs, oedema and fluid retention; mildly diuretic.$hr$),
('ladys-mantle', 'energetics', $hr$Bitter, cooling, dry and astringent. Wood links its morning dew drops to fluid management: tannins control outflow while salicylates aid fluid movement, drawing fluid from damp, weak tissue and restoring tone; his picture is the pale, anaemic, sensitive woman with prominent blue veins and moist skin. Heals physical and energetic imprints of reproductive trauma (miscarriage, sexual trauma, IUD procedures). Energetically for feeling stuck, offering clear vision, courage, endurance, release of past ties and creative flow.$hr$),
('ladys-mantle', 'traditional_use', $hr$One of the most popular medieval woundworts. Long used for female disorders: prolapse, hernia, uterine bleeding and restoring tone after childbirth; leaves on engorged, painful breasts. Also for damp, inflamed joints and infected ears, eyes and throat. Culpeper: "one of the most singular wound herbs", staying bleeding, vomiting and fluxes, drying up moisture in sores and healing green wounds and old fistulous sores.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('henbane', 2614), ('hibiscus', 2233), ('honeysuckle', 1568), ('honeysuckle', 2234), ('hops', 129),
  ('horse-chestnut', 62), ('horseradish', 113), ('horsetail', 151), ('huang-lian', 1561), ('hyssop', 53),
  ('iceland-moss', 48), ('iris', 31), ('irish-moss', 49), ('jamaican-dogwood', 2461), ('japanese-knotweed', 2623),
  ('jujube-fruit', 1528), ('juniper', 103), ('kapikacchu', 2575), ('kava', 138), ('kutki', 227),
  ('ladys-mantle', 1014)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
