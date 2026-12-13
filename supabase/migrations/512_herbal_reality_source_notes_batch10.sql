-- 512: Herbal Reality monographs -> Clinical References, batch 10 (20 HR monographs, Poke root to Schisandra)
--
-- Same format as 503-511: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- rose -> 850 (petal); rosehips -> 849 (hips).
-- Thin HR entries with no traditional-use section: pomegranate, psyllium, red-clover, rose.
-- HR data quirks: pomegranate's DB row (2753) is labelled root bark, but HR describes mainly the fruit, rind and juice;
--   schisandra names Chinese dogwood as "Cornus kousa" (TCM shan zhu yu is Cornus officinalis; Latin omitted).
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Poke Root (35)
-- ============================================================
('poke-root', 'summary', $hr$Powerful lymphatic remedy for hard, swollen glands and deep congestion; a restricted (Schedule 20), practitioner-only herb with dose and duration limits.$hr$),
('poke-root', 'clinical_use', $hr$Lymphatic and immune: hard lymph nodes with pale, congested mucosa; swollen glands, tonsillitis, laryngitis, adenitis and mumps; lymphoedema; testicular inflammation; adjunct in cancer; polysaccharides and mitogenic lectins stimulate B and T lymphocytes; antiviral and antibacterial (gram-positive).
Breast: mastitis, sore nipples, cystic breast tissue and abscess, as lotion and internally.
Musculoskeletal: chronic rheumatism, removing wastes and reducing muscle inflammation.
Respiratory: inflammatory, catarrhal upper airway conditions (phytolaccosides).
Skin: part of treatment for scabies, tinea, sycosis and acne.
Cautions: slow emetic, purgative and mildly narcotic; not for home use.$hr$),
('poke-root', 'energetics', $hr$For damp stagnation (torpidity): stuck fluid or phlegm, muscle pain, weakness and flaccidity not from poor nutrition, with backed-up digestion and liver. Moves what is stuck. King's American Dispensatory: acts on skin, glands (especially mouth, throat, sexual organs and breasts), fibrous and serous tissue and mucosa; a valuable alterative in dyscrasia.$hr$),
('poke-root', 'traditional_use', $hr$One of the most medicinally important plants of Native Americans; a powerful cleanser for sluggish, congested lymph, from early chronic tiredness with swollen glands to deep congestion in advanced rheumatism, respiratory or autoimmune disease. Grieve: benefits headaches of many kinds, chronic rheumatism, and internally in cancer, especially of the breast, with caution about emetic and purgative effects.$hr$),

-- ============================================================
-- Pomegranate (2753)
-- ============================================================
('pomegranate', 'summary', $hr$Cooling, astringent fruit that soothes an acidic, inflamed gut, binds loose bowels, expels worms, nourishes the heart and blood, and supports oestrogen balance.$hr$),
('pomegranate', 'clinical_use', $hr$Digestive: sweet juice cools an inflamed stomach and intestines; specific for hyperacidity and resulting nausea; astringent rind quickly binds loose bowels; folk remedy for dysentery with blood and mucus; rind and bark alkaloids expel tapeworm, pinworm and roundworm; roasted seeds for excessive appetite (tikshna agni).
Cardiovascular and blood: cordial that strengthens the heart and circulation; nourishes rakta dhatu; for bleeding anywhere in the circulation.
Reproductive: aphrodisiac benefiting semen; rind decoction douche for leucorrhoea; small amounts of estrone support oestrogen levels in menopause; cools burning sensations and flushes.
Nervous: nourishes majja dhatu, brain and nerves.
Antioxidant: ellagic acid and vitamin C.$hr$),
('pomegranate', 'energetics', $hr$Sweet, astringent and cooling (juice); bitter, astringent rind. Slows vata and reduces pitta. Its red colour signals an affinity for heart and blood; a folk symbol of fertility.$hr$),

-- ============================================================
-- Prickly Ash (123)
-- ============================================================
('prickly-ash', 'summary', $hr$Warming, diffusive circulatory stimulant for cold, poorly perfused extremities, nerve pain and arthritic conditions, and a useful antimicrobial.$hr$),
('prickly-ash', 'clinical_use', $hr$Circulation: cold, discoloured or mottled hands and feet, Raynaud's, chilblains, leg and foot cramps, intermittent claudication, restless legs, varicose veins, ulcers and haemorrhoids (with hawthorn, yarrow or horse chestnut); carrier herb that delivers other herbs to tissues.
Nervous: neuralgia, sciatica, trigeminal neuralgia, carpal tunnel and nerve compression, internally and as liniment, salve or plaster; for the person who cannot stay still with pain (St John's wort suits pain worse for movement); improves concentration, memory and cognitive fatigue, especially with stress.
Musculoskeletal: rheumatism, arthritis and gout; fibromyalgia and chronic fatigue; muscle tension and cramp (with cramp bark).
Immune: onset of colds and flu (taken hot as a diaphoretic); upper respiratory infections; antifungal; bacterial and helminth gut infections.
Respiratory: thick, dry catarrh with scanty expectoration; sinus and lung congestion; sore throat, tonsillitis and pharyngitis.$hr$),
('prickly-ash', 'energetics', $hr$Warming and stimulating; TCM tonifies yang, dispels cold and generates warmth for poor circulation and sluggish metabolism. Priest and Priest: "a positive diffusive stimulant", inducing free arterial and capillary circulation and restoring vascular tone. Linked to the solar plexus, vigour, inspiration and intuition; in ancient China burned as incense for blessings and reverence.$hr$),
('prickly-ash', 'traditional_use', $hr$Indigenous North Americans chewed the bark or berries for toothache, rheumatism and stomach problems. Adopted by the Eclectics and used in late 19th-century cholera and typhus epidemics. Z. clava-herculis and Z. americanum are used interchangeably; related species serve elsewhere: Z. zanthoxyloides for rheumatism in West Africa, Z. capense for colic in South Africa, Z. bungeanum (chuan jiao) for cold abdominal pain in TCM.$hr$),

-- ============================================================
-- Psyllium (2240)
-- ============================================================
('psyllium', 'summary', $hr$Mucilaginous, fibre-rich seed husk: a gentle bulk laxative and bowel healer that also eases diarrhoea and helps cholesterol and blood sugar.$hr$),
('psyllium', 'clinical_use', $hr$Digestive: constipation from dryness (absorbs water, keeps stool soft through long transit); also diarrhoea and dysentery (effective against Entamoeba); absorbs mucus, bacteria and toxins in inflammatory bowel conditions; peptic and duodenal ulcers; low-fibre conditions such as Crohn's, ulcerative colitis, diverticulitis and IBS.
Respiratory: soothes dry, unproductive coughs and eases expectoration.
Urinary: soothes hot, inflamed urinary membranes and painful urination.
Metabolic: binds LDL cholesterol and helps control blood sugar.$hr$),
('psyllium', 'energetics', $hr$Demulcent and moistening: about 30% mucilage coats and protects hot, irritated mucosa, allowing repair, while soluble fibre supports peristalsis and elimination.$hr$),

-- ============================================================
-- Raspberry Leaf (155)
-- ============================================================
('raspberry', 'summary', $hr$Cooling, astringent uterine tonic, the classic partus preparator for pregnancy and labour, also for heavy periods, diarrhoea and as a nutritive tea.$hr$),
('raspberry', 'clinical_use', $hr$Reproductive: tones the uterus to prepare for labour (Trickey suggests the last five months of pregnancy), strengthens contractions, reduces interventions and post-partum haemorrhage, aids involution and recovery, and stimulates milk; dysmenorrhoea and menorrhagia; post-operative uterine care; abnormal discharge; endometriosis; morning sickness into the second trimester.
Digestive: diarrhoea, indigestion and bloating; protects gut mucosa.
Skin and mouth: wash or poultice for wounds, burns and bleeding; mouthwash and gargle for inflamed mouth, bleeding gums, sore throat and tonsillitis.
Eyes: infusion for styes, conjunctivitis and blepharitis (with eyebright).
Nutrition: iron, manganese, potassium, zinc, calcium and magnesium; blood tonic; antioxidant.
TCM Chinese raspberry (fu pen zi): astringes urine and semen (frequent urination, incontinence, spermatorrhoea, premature ejaculation), strengthens Kidney yang; Kidney and Liver deficiency with poor vision, impotence, infertility and low back pain.$hr$),
('raspberry', 'energetics', $hr$Cooling and drying, restorative, astringent and mildly stimulating; tannins form a protective film over mucosa, a "boundary keeper" energetically. Galenic: all parts cold and dry in the first degree, for excess secretions, loose bowels, sores and burns.$hr$),
('raspberry', 'traditional_use', $hr$A midwives' favourite for easing labour and encouraging milk; also long used for diarrhoea. Infusion as a wash for conjunctivitis, bleeding gums, ulcers and wounds, and as a gargle; Grieve recommends a poultice with slippery elm for wounds, burns and drawing infection. Culpeper favoured raspberry fruit syrup for digestive and dental complaints, preventing miscarriage and stopping retching. Leaves taken with blackberry leaves for energy and for menstrual cramps.$hr$),

-- ============================================================
-- Red Clover (42)
-- ============================================================
('red-clover', 'summary', $hr$Phyto-oestrogenic blood tonic for hormone-related conditions across adolescence, the menstrual cycle and menopause, and for hormonal skin and spasmodic coughs.$hr$),
('red-clover', 'clinical_use', $hr$Hormonal: female hormonal imbalance, especially oestrogen-related; supports adolescence, menstrual cycle and menopause; isoflavones raise effect where oestrogen is low and block receptors where it is high.
Skin: hormonal skin conditions including teenage and adult acne; eczema and psoriasis (cleansing blood tonic).
Respiratory: expectorant and antispasmodic for spasmodic and whooping cough and excess mucus congestion.$hr$),
('red-clover', 'energetics', $hr$A balancing phyto-oestrogen and cleansing blood tonic with an affinity for the skin.$hr$),

-- ============================================================
-- Red Sage / Dan Shen (956)
-- ============================================================
('red-sage', 'summary', $hr$Cool, bitter TCM Blood mover and leading herb for heart and cerebrovascular health; also calms the shen and protects the liver.$hr$),
('red-sage', 'clinical_use', $hr$Cardiovascular: angina, coronary heart disease, myocardial infarction and damage, atherosclerosis, hypertension and palpitations; vasodilator, anticoagulant and antiplatelet; lowers triglycerides and cholesterol; well tolerated long-term, as prevention, treatment and after heart attack (Compound Danshen Dripping Pill with notoginseng).
Cerebrovascular: stroke (injections with safflower or ligusticum), cerebral oedema; neuroprotective, Alzheimer's.
Reproductive: painful, irregular or absent periods, post-partum pain and retained lochia from Blood stasis (with dang gui); abdominal masses, endometriosis, fibroids and cysts.
Pain: fixed, stabbing pain of chest, flank, epigastrium and abdomen (Dan Shen Yin with sandalwood and cardamom), including angina, hepatitis, pancreatitis, cholecystitis, gastritis, peptic ulcer and period pain; with frankincense for traumatic swelling.
Nervous: restlessness, irritability, insomnia and palpitations from Heart Blood or Kidney yin deficiency (with sour jujube and biota seeds) or from febrile heat.
Liver: primary TCM herb for viral hepatitis damage, alcoholic liver disease, chronic hepatitis and enlarged liver.
Blood: moves old blood to generate new in deficiency with stasis.
Skin: carbuncles and breast abscess (with trichosanthes).$hr$),
('red-sage', 'energetics', $hr$Cool and bitter; enters Heart and Liver; moves, cools and mildly nourishes Blood (likened to Si Wu Tang), breaking clots. Unusual among Blood movers for being cool and sedative, suited to stasis with heat that has "dried" and thickened the blood, and to heart conditions with emotional components. Tanshinones and salvianolic acid B protect vessels and heart muscle. Distinct from common sage (Salvia officinalis).$hr$),
('red-sage', 'traditional_use', $hr$First recorded around 100 CE in the Shennong Bencao Jing as bitter and cool for "evil qi in the heart and abdomen", gurgling intestines, breaking concretions and relieving vexatious fullness. Until the 20th century it was used mainly for bleeding disorders, especially menstrual; its fame as a heart herb is modern.$hr$),

-- ============================================================
-- Rehmannia (223)
-- ============================================================
('rehmannia', 'summary', $hr$Nourishing TCM adaptogen and yin tonic for recovery from prolonged stress and overwork: the raw root cools heat, the cured root builds Blood.$hr$),
('rehmannia', 'clinical_use', $hr$Stress and adrenals: "adrenal fatigue" with physical and mental tiredness over yin deficiency (insomnia, night sweats, early greying, low back and joint pain, low libido, dry skin and hair); modulates cortisol metabolism.
Heat and inflammation (raw/uncured, sheng di): yin-deficient heat with hot skin conditions, joint pain, feverishness, hot flushes and thirst.
Blood (cured/prepared, shu di): anaemia, dizziness, tinnitus, menstrual regulation, convalescence.
Immune: autoimmune conditions such as rheumatoid arthritis, urticaria and asthma; with astragalus, anti-allergic.
Metabolic: lowers blood sugar; supportive in diabetes.
Nervous: age-related memory loss; neuroprotective and trophorestorative; tinnitus and hearing loss.
Kidneys: with astragalus for chronic nephritis and kidney failure.
Ageing: with astragalus as a longevity tonic for memory and health.$hr$),
('rehmannia', 'energetics', $hr$Raw: bitter and sweet, cooling, clearing heat and inflammation. Cured: deeper, richer, slightly warm and nutritive, building Blood (xue). In TCM yin deficiency (lack of coolness and substance) leaves yang in excess as heat and inflammation, which rehmannia replenishes.$hr$),
('rehmannia', 'traditional_use', $hr$Among the most highly valued medicinal plants in 7th-century China for removing excess heat. Used for centuries as an adaptogen and, with astragalus, as a tonic to slow ageing, improve memory and promote longevity.$hr$),

-- ============================================================
-- Reishi (11)
-- ============================================================
('reishi', 'summary', $hr$The "spirit mushroom" (ling zhi): a sweet, neutral qi tonic and adaptogen for low immunity, fatigue, stress and poor sleep, and for recovery from illness.$hr$),
('reishi', 'clinical_use', $hr$Immune: recurrent infection and immune deficiency; support during chemotherapy and radiotherapy (raises NK cell activity and CD3, CD4, CD8 T cells; beta-glucans, though poorly digested); triterpenes damp NF-kB inflammation; rheumatoid arthritis is debated (some advise caution in autoimmunity); fibromyalgia fitness and mood.
Nervous: fatigue, stress, anxiety and insomnia; calms the spirit; improved fatigue and wellbeing in trials.
Respiratory: expectorant for bronchial asthma, coughs and wheezing (with cordyceps for lung and liver).
Liver: hepatotonic; hepatitis and liver fibrosis protection (rare reported liver toxicity).
Cardiovascular: traditional for hypertension, atherosclerosis and cholesterol (with hawthorn and passionflower in chronic or gestational hypertension), though a Cochrane review found no significant blood pressure effect.
Metabolic: may lower glucose and insulin resistance (mixed evidence); caution with diabetic drugs.
Typical person: depleted by chronic stress or illness, tired but unable to sleep, catching frequent infections.$hr$),
('reishi', 'energetics', $hr$Sweet and neutral in modern TCM (bitter and neutral in the Shennong Bencao Jing); enters Heart, Lung, Liver and Kidney; calms shen and tonifies qi. Top-grade herb that can be taken long-term without harm. Called mannentake, mushroom of immortality, and the "10,000-year mushroom" in Japan.$hr$),
('reishi', 'traditional_use', $hr$Ranked top (red) grade in the Shennong Bencao Jing: eases chest tightness, benefits Heart qi, increases wisdom, prevents forgetfulness and, taken long-term, lengthens life. In Daoist texts wild ling zhi was rare and reserved for emperors and the wealthy until cultivation spread its use. TCM uses it for a restless spirit, insomnia, anxiety, palpitations and consumptive cough. Native to Europe but with no recorded European folk use.$hr$),

-- ============================================================
-- Rhodiola (16)
-- ============================================================
('rhodiola', 'summary', $hr$Hardy high-altitude adaptogen that improves resilience to stress, fatigue, cold and altitude, and supports mental and physical performance.$hr$),
('rhodiola', 'clinical_use', $hr$Stress and fatigue: supports the HPA axis; burnout, exhaustion and post-viral fatigue; convalescence; heavy workload, exams, marathon training and mountaineering.
Nervous: learning, attention and short- and long-term memory, especially under stress; mild to moderate depression and anxiety; improves sleep quality with nervines and sedatives.
Cardiovascular: cardioprotective; strengthens contraction and heart rate variability, helping the heart adapt to exercise.
Quality: ensure true R. rosea, as other species are substituted.$hr$),
('rhodiola', 'energetics', $hr$An adaptogen that, like the plant surviving cold and altitude, raises tolerance to physical, chemical and biological stressors and restores normal function. TCM: replenishes qi and supports the Heart and Lung channels.$hr$),
('rhodiola', 'traditional_use', $hr$Recorded by Dioscorides (as rodia riza) in 77 CE. Used for centuries in Scandinavia, Eastern Europe, Russia, Mongolia and Asia to enhance mental and physical performance, adapt to altitude, manage cancer, speed recovery, lift mood, reduce fatigue, boost fertility and fight Siberian winter colds. In Norway used for cattle scurvy, to flavour beer and topically for hair growth and dandruff. In the Russian pharmacopoeia since 1969 as a stimulant for fatigue, infections and psychiatric and neurological conditions. Ayurveda uses it for brain, nerves and muscles.$hr$),

-- ============================================================
-- Rhubarb Root (154)
-- ============================================================
('rhubarb', 'summary', $hr$Bitter, cooling stimulant laxative and purgative for occasional constipation, used short-term, with a cleansing astringent action on the gut and liver.$hr$),
('rhubarb', 'clinical_use', $hr$Digestive: occasional constipation as a short-term stimulant laxative (effect after about 8 hours; maximum two weeks; seek advice if no improvement in five days); chronic constipation needs its underlying cause treated; low doses are astringent for mild diarrhoea and act as a hepatic tonic, high doses purge; clears viscid mucus and debris; damp-heat in the gut with dysentery or mucus (blood in stool needs medical investigation).
Liver and gallbladder: cholagogue; cirrhosis and acute hepatitis with congestion and heat; small gallstones as part of an integrated approach.
Systemic: rheumatic conditions via improved elimination.
Cellular: antioxidant; anti-proliferative in lung, breast and cervical cancer cells (lab).
Cautions: herb-drug interactions and contraindications; consult a herbalist.$hr$),
('rhubarb', 'energetics', $hr$Bitter, light, dry and cooling. Old Western medicine used it to purge all four humours. Ayurveda: reduces pitta and kapha, increases vata; for intestinal congestion, bleeding and blood toxicity, directing vata downward.$hr$),
('rhubarb', 'traditional_use', $hr$Imported from China and Tibet (R. palmatum, R. officinale); long used in China as antibacterial, anti-inflammatory and anticancer, clearing tumours and toxins from the bowel. Ground in vinegar as a poultice for freckles, eczema and inflammation; internally for flatulence, weak stomach and intestines, jaundice, ascites, liver and spleen inflammation, cough, asthma, bleeding, and kidney and bladder pain.$hr$),

-- ============================================================
-- Rose (850 petal)
-- ============================================================
('rose', 'summary', $hr$Cooling, astringent "hundred-petalled" flower with an affinity for heart and blood: calms emotional tension, clears heat from the uterus, skin and gut, and opens the heart.$hr$),
('rose', 'clinical_use', $hr$Gynaecology: heavy bleeding, metrorrhagia, dysmenorrhoea, endometriosis, fibroids, vaginal infection and inflammation; clears heat from uterus and blood; PMS with irritability, sensitivity and heat; libido and fertility; rosewater for menopausal hot flushes.
Nervous and heart: nervous depression and anxiety with agitation, palpitations and tension headaches; emotional and physical heart tension.
Skin: inflammatory and suppurating conditions, eczema, psoriasis, urticaria, itching; rosewater to astringe and calm irritated skin.
Digestive: ulcers, inflammation, acidity, enteritis, heartburn and diarrhoea; fat metabolism and blood lipids.
Reproductive: aphrodisiac.$hr$),
('rose', 'energetics', $hr$Cooling, astringent, anti-inflammatory and drying, clearing heat and congestion from the blood and fluid accumulation from the gut. Opens the heart chakra, increasing patience, compassion and love. Sanskrit shatapatri, "hundred-petalled".$hr$),

-- ============================================================
-- Rosebay Willowherb / Fireweed (2613)
-- ============================================================
('rosebay-willowherb', 'summary', $hr$Astringent, soothing tonic for the intestinal lining and a specific for benign prostatic hyperplasia and bladder tone.$hr$),
('rosebay-willowherb', 'clinical_use', $hr$Digestive: acute and chronic diarrhoea and gastroenteritis; heals ulceration and tightens the gut wall in coeliac disease, ulcerative colitis and Crohn's (similar to agrimony, herb robert and rose geranium).
Urinary: BPH with frequency, difficulty starting and nocturia (HMPC traditional use; clinical evidence of improved symptoms and quality of life); tones the bladder in both sexes; UTI, cystitis, interstitial cystitis, incontinence and kidney or bladder problems; best taken as an infusion.
Topical: wash for ulcers and wounds; mouth rinse or gargle for mouth ulcers, sore throat, tonsillitis and gum inflammation; poultice for burns, sores, swellings and boils.
Food: young shoots like asparagus; leaves and flowers in salads and soup.$hr$),
('rosebay-willowherb', 'energetics', $hr$Astringent, anti-inflammatory, demulcent and diuretic; for relaxed or atrophic tissue. Polyphenols and tannins are antioxidant, antiproliferative and antiandrogenic. Flower essence releases tight muscles from unexpressed anger, grounds during upheaval, and balances willpower and anger; calms wild children and strengthens shy ones.$hr$),
('rosebay-willowherb', 'traditional_use', $hr$Parkinson (1640): very astringent, staunching bleeding, restraining fluxes, healing sores and closing fresh wounds. King's American Dispensatory (1898): never front-rank, but reliable for "summer bowel complaints", chronic and "army" diarrhoea, cholera infantum, muco-enteritis, typhoid dysentery and bowel ulceration; leaf infusion for leucorrhoea, menorrhagia and uterine haemorrhage; topically for eye inflammation, mouth and throat ulcers, eczema and indolent ulcers.$hr$),

-- ============================================================
-- Rosehip (849 hips)
-- ============================================================
('rosehips', 'summary', $hr$Sweet, cooling, vitamin C-rich fruit that supports immunity, protects vessels, eases arthritic inflammation and regenerates skin.$hr$),
('rosehips', 'clinical_use', $hr$Immune: colds and acute viral infections, preventively and during illness (antiviral, raises white cells); convalescence; immunomodulating in autoimmunity.
Musculoskeletal: rheumatoid arthritis and osteoarthritis (powder reduces pain and inflammation; lowers CRP and NF-kB).
Cardiovascular: reduces capillary fragility; varicose veins, atherosclerosis and hypertension; lowers LDL and blood pressure.
Urinary: diuretic; healing after a properly treated UTI.
Digestive: mucilage coats and calms the gut after stomach illness, antibiotics, dysentery or giardia; eases constipation; sore throat tea.
Reproductive (TCM): moves qi and Blood in the lower abdomen for painful, heavy periods.
Skin: topical oil for surgical wounds, ulcers, scars, elasticity and ageing skin (retinoids, fatty acids).
Remove the irritant hairy seeds before use.$hr$),
('rosehips', 'energetics', $hr$Sweet and cooling, both astringent and demulcent, so fairly neutral and amphoteric: tones lax tissue and soothes tense, spasmodic or dry, irritated mucosa; strengthens physical and emotional boundaries and heals grief and depressive states, like rose. Ayurveda: sour, astringent and warming, reducing vata and increasing kapha and pitta.$hr$),
('rosehips', 'traditional_use', $hr$Found in prehistoric settlements. Hippocrates and Pliny may refer to it as "dog rose", believed to cure rabid dog bites; Pliny tells of a mother told in a dream to send her soldier son a dog-rose root decoction (cynorrhodon) for such a bite. Used to strengthen the stomach and for diarrhoea, dysentery, thirst, cough and spitting blood. Culpeper: ripe hip conserve binds the belly and aids digestion; powdered hips break stones, promote urine and ease colic. Long in the British Pharmacopoeia as refrigerant and astringent (Grieve).$hr$),

-- ============================================================
-- Saffron (2573)
-- ============================================================
('saffron', 'summary', $hr$Warming, sattvic, aromatic stigma that lifts depression and grief, nourishes nerves and blood, aids digestion and is a celebrated aphrodisiac.$hr$),
('saffron', 'clinical_use', $hr$Nervous: depression, low mood and emotional fragility, grief; long tradition in mood disorders, possibly via serotonin; nourishes peripheral nerves and brain.
Reproductive: menstrual pain, headaches and low mood; improves circulation to the reproductive organs; libido in men and women.
Digestive: carminative; kindles digestive fire and assimilation; liver-spleen regulation and metabolism; food stagnation, flatulence, bloating and belching from cold.
Cardiovascular: improves circulation and nourishes blood and soft tissue.
Formulation: aromatic harmoniser that helps deliver other herbs; used in small amounts because it is potent and expensive.
Indicated for cold, dry, diminished tissue: pallor, coldness, slow movement, dull sensation, fatigue, foggy thinking, pale tongue, slow pulse, dull aches relieved by warmth.$hr$),
('saffron', 'energetics', $hr$Warming; gives a "glow of love and warmth". Sattvic in Ayurveda, carrying nurturing, compassionate energy. Supports epithelial and nervous tissue where they are atrophic or under-stimulated.$hr$),
('saffron', 'traditional_use', $hr$Used for mood disorders and depression from antiquity, and for digestive complaints as a carminative. A diaphoretic for measles, and a circulatory stimulant to prevent "retrocession" of smallpox and chickenpox rashes into nerves and organs by bringing the rash out through the skin.$hr$),

-- ============================================================
-- Sage (56)
-- ============================================================
('sage', 'summary', $hr$Warm, drying, astringent nootropic that sharpens memory and mood, checks excessive sweating and hot flushes, aids fat digestion and heals mouth and throat.$hr$),
('sage', 'clinical_use', $hr$Nervous: memory, concentration and clear thinking, especially with debility or poor circulation; anxiety, depression and nervous exhaustion; inhibits acetylcholinesterase; improves cognition and reduces agitation in Alzheimer's; stress headaches and migraine.
Reproductive: menopausal hot flushes, night sweats, insomnia, flooding and mood and cognitive changes; heavy, painful or irregular periods; reduces excess lactation; fertility and ovarian health.
Digestive: fat digestion, dyspepsia, heartburn, flatulence, diarrhoea and bloating.
Endocrine: lowers blood glucose and insulin resistance in diabetes, hyperlipidaemia and PCOS.
Respiratory: dries excess secretions; sore throat, laryngitis, colds, sinusitis, tonsillitis, coughs and chest infections.
Mouth and skin: strong infusion gargle or mouthwash for pharyngitis, tonsillitis, stomatitis, gingivitis and glossitis; wash for cuts, burns, bites, sunburn and minor infections; excessive perspiration; oedema.
Caution: do not use neat essential oil on open wounds (high thujone).$hr$),
('sage', 'energetics', $hr$Warm, drying, pungent, slightly acrid to very bitter, yet amphoteric for temperature, heating or cooling as needed. A deeply nourishing, oily tonic and balancer of fluids; clears dampness and heat in congested, phlegmy states (wet tongue, copious sweat). Cover the teapot to keep the volatile oils. TCM: increases qi, resolves phlegm, restores the uterus and repairs skin and mucosa. A sacred cleansing smoke.$hr$),
('sage', 'traditional_use', $hr$Cited by Hippocrates, Paracelsus, Hildegard and others; used in Egyptian, Greek and Roman medicine (Egyptians for fertility; Greeks to staunch wounds, clean ulcers, soothe hoarseness and coughs, enhance memory and as a gargle). Grown in medieval Northern Europe and brought to North America in the 17th century. Gerard, Culpeper and Hill praised it for memory; Culpeper also for headaches and rheumatic and joint pains. A key ingredient of Four Thieves Vinegar against plague; smoke used to fumigate sickrooms.$hr$),

-- ============================================================
-- Sandalwood (413)
-- ============================================================
('sandalwood', 'summary', $hr$Cooling, calming aromatic heartwood for "burning" inflammatory conditions of skin, urinary tract and gut, and for agitation, pain and poor sleep.$hr$),
('sandalwood', 'clinical_use', $hr$Skin: dry eczema, psoriasis, contact dermatitis, acne, urticaria, swelling and burning inflammation; cicatrisant for wounds and scars; powder paste on inflamed skin.
Nervous: calming, sedative, analgesic and gently antidepressant (santalols bind opioid receptors); improves sleep quality and duration; chronic worry and stress tension; bereavement; sciatica and neuralgia.
Respiratory: chest balm or oil for dry and spasmodic coughs and chronic bronchitis; weak gargle for sore throat.
Urinary: bath for cystitis; soothes an inflamed urinary tract or bladder.
Digestive: powder or tincture for chronic diarrhoea and mucous colitis; styptic and bitter aromatic for chronic inflammatory gut conditions.$hr$),
('sandalwood', 'energetics', $hr$Cooling and calming; for hot, inflammatory conditions and emotional heat (agitation leading to exhaustion, headache or insomnia). Ayurveda: cooling and dry; TCM: cooling and moistening, restoring function by replenishing moisture; useful in chronic weak or damp conditions. Aids meditation by bringing us back to ourselves and accepting reality as it is.$hr$),
('sandalwood', 'traditional_use', $hr$A cultural, religious and medicinal staple of the Indian subcontinent since around 1300 BC, used in furniture, perfume and incense. Applied as powder paste to expel bad spirits or disease-causing winds; in TCM formulas for diarrhoea, urinary conditions and venereal discharges. Burned in Hindu temples, said to open the third eye, and used to embalm the dead to carry the soul onward.$hr$),

-- ============================================================
-- Sarsaparilla (40)
-- ============================================================
('sarsaparilla', 'summary', $hr$Broad alterative tonic root that supports the body's detoxification, used for chronic skin disease (especially psoriasis), rheumatic conditions and hormonal balance.$hr$),
('sarsaparilla', 'clinical_use', $hr$Skin: itchy, scaly, dry skin; psoriasis and its complications, eczema, abscesses, boils, age spots, ringworm and acne; lotion externally; douche for discharges.
Musculoskeletal: chronic rheumatism, rheumatoid arthritis and gout (anti-inflammatory, possibly analgesic, inhibits and clears uric acid); autoimmune conditions such as ulcerative colitis and psoriasis.
Digestive: appetite, sluggish digestion, bloating, heartburn, flatulence and colic; supports liver detoxification; saponins bind gut endotoxins; may improve gut microbiota (flavour with fennel, cinnamon or cardamom).
Urinary: diuretic for UTIs, kidney stones, renal colic, painful urination, bedwetting and incontinence.
Reproductive: normalises dysregulated steroid hormones via the liver (not by converting to testosterone, contrary to marketing claims); PMS, irregular cycles, infertility, PID, menorrhagia, cramps, endometriosis, leucorrhoea; menopause with depression, flushes and night sweats; aphrodisiac for low libido, impotence and low sperm count.
Nervous: rejuvenating tonic for fatigue, exhaustion, debility, emaciation and chronic stress.
Respiratory: expectorant and diaphoretic for chronic bronchitis and asthma (with euphorbia and grindelia, BHP).$hr$),
('sarsaparilla', 'energetics', $hr$Energetics disputed (moist and cooling, neutral or warm), reflecting its diffuse action across stagnant, atrophic and depressed tissue states. Astilbin and other flavonoids suppress overactive immune cells and inflammatory cytokines. A strengthening tonic for debility and depression, especially in menopause.$hr$),
('sarsaparilla', 'traditional_use', $hr$Many Smilax species are used similarly. Culpeper's "sarsa-parilla" (likely European S. aspera): hot and dry, for head and joint pains and to provoke sweat. American sarsaparilla reached Europe in the 16th century for syphilis and rheumatism; smoke used for asthma. Native Americans used it for coughs; pirates for venereal disease. In the US Pharmacopoeia 1820-1920, specific for syphilis. African-American traditions drank the root tea as a tonic and blood cleanser and used decoctions for ringworm, itching, psoriasis, eczema and acne. King's American Dispensatory: alterative, diuretic and diaphoretic for syphilis, herpes, rheumatism, dropsy and chronic liver disorders. A flavouring in root beer.$hr$),

-- ============================================================
-- Saw Palmetto (186)
-- ============================================================
('saw-palmetto', 'summary', $hr$Key men's health herb for benign prostatic hyperplasia and its urinary symptoms, and an anti-androgenic support for hair loss; a nutritive, rejuvenating aphrodisiac tonic.$hr$),
('saw-palmetto', 'clinical_use', $hr$Prostate and urinary: BPH with frequent (especially night-time) urination, weak or interrupted flow and incomplete emptying, usually without side effects; chronic prostatitis; cystitis and genitourinary inflammation (antispasmodic and anti-inflammatory).
Endocrine: reduces androgen activity by inhibiting testosterone conversion to DHT; androgenic hair loss.
Reproductive: orchitis, salpingitis and pelvic inflammatory disease (test and treat any STI); atrophy of breasts, ovaries and testes; impotence; male and female fertility; aphrodisiac.
Respiratory (traditional): respiratory inflammation with chronic catarrh.$hr$),
('saw-palmetto', 'energetics', $hr$Sweet, heavy and oily; in Ayurvedic terms a nutritive (bruhana), rejuvenative (rasayana) and aphrodisiac (vajikarana) tonic: nourishes and builds tissue, soothes genitourinary mucosa, relieves spasm, slows ageing of the reproductive organs and revitalises sexual energy.$hr$),
('saw-palmetto', 'traditional_use', $hr$Native Americans of Florida used it as a diuretic, general tonic and for prostate problems, and infusions for stomach ache and dysentery. Settlers noticed animals eating the berries grew fat and sleek. Listed in pharmacopoeias and the National Formulary in the early to mid-1900s for prostatic hypertrophy, nicknamed "old man's friend"; also for respiratory inflammation with catarrh, cystitis, atrophy of sexual tissues and as an aphrodisiac.$hr$),

-- ============================================================
-- Schisandra (17)
-- ============================================================
('schisandra', 'summary', $hr$Five-flavour TCM berry and adaptogen that astringes leaking fluids, calms the shen, protects the liver and strengthens Lung and Kidney for chronic cough.$hr$),
('schisandra', 'clinical_use', $hr$Respiratory: chronic cough and wheeze from Lung and Kidney weakness (Kidneys failing to grasp Lung qi); asthma, COPD, difficulty taking a full breath; moistens dry cough and astringes excess mucus.
Astringent: diarrhoea (especially early morning), frequent urination, leucorrhoea, premature ejaculation, spermatorrhoea, spontaneous and night sweats (with astragalus and cornus), thirst.
Nervous: stress-induced palpitations, anxiety, irritability, insomnia and bad dreams (shen disturbance from Blood and yin deficiency); gently stimulating for cognition, memory and focus; chronic fatigue, lethargy and depression from prolonged stress; neuroprotective (Alzheimer's, Parkinson's).
Liver: lignans regenerate hepatocytes, raise glutathione and enhance cytochrome P450; drug or chemical liver damage, cirrhosis and hepatitis; food sensitivities from poor liver function; hormone clearance in oestrogen dominance, PMS and endometriosis.
Immune: stress-suppressed immunity; raises lymphocytes and interferon-gamma; anti-inflammatory.
Gut: favours beneficial bacteria.
Male reproductive: sperm count, motility and testosterone; erectile dysfunction.
Skin: anti-ageing, soothing and barrier-restoring topically.$hr$),
('schisandra', 'energetics', $hr$Contains all five tastes and benefits all five yin organs (Liver, Kidneys, Heart, Lungs, Spleen). Astringes jing and Lung qi while nourishing, generates fluids and calms the shen; a gently stimulating adaptogen for nervous, immune and endocrine systems.$hr$),
('schisandra', 'traditional_use', $hr$Listed as a superior herb in the Shennong Bencao Jing; a revered longevity tonic, shown in art served by Magu, goddess of eternal youth, alongside reishi and the peach of longevity. In Japan (gomishi) for weak lungs with cough, phlegm and "hood vertigo". Classed as an adaptogen in the Russian pharmacopoeia; Nanai hunters of Siberia used it for stamina in cold, hungry conditions.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('poke-root', 35), ('pomegranate', 2753), ('prickly-ash', 123), ('psyllium', 2240), ('raspberry', 155),
  ('red-clover', 42), ('red-sage', 956), ('rehmannia', 223), ('reishi', 11), ('rhodiola', 16),
  ('rhubarb', 154), ('rose', 850), ('rosebay-willowherb', 2613), ('rosehips', 849), ('saffron', 2573),
  ('sage', 56), ('sandalwood', 413), ('sarsaparilla', 40), ('saw-palmetto', 186), ('schisandra', 17)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
