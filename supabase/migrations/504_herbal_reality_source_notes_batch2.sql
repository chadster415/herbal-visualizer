-- 504: Herbal Reality monographs -> Clinical References, batch 2 (20 herbs, Agnus castus to Bhumiamalaki)
--
-- Same format as 503: paraphrased summary / clinical_use / energetics / traditional_use per herb.
-- Notes are keyed by HR slug and mapped to herb ids, so a monograph that covers more than one DB row
-- (both plant parts, or a TCM row plus a Western row for the same root) is written once:
--   albizia -> 2285 (bark), 2746 (flowers); bai-shao -> 1509 (TCM), 2238; baikal-skullcap -> 1563 (TCM), 2274
-- Asafoetida, bhringaraj and bhumiamalaki are short HR entries with no traditional-use section.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Agnus castus / Chasteberry (190)
-- ============================================================
('agnus-castus', 'summary', $hr$The favourite European women's remedy: a pituitary-acting regulator for PMS, irregular cycles, high prolactin, perimenopausal symptoms and hormonal acne.$hr$),
('agnus-castus', 'clinical_use', $hr$Reproductive: PMS (especially with fluid retention, breast swelling, poor sleep and mood changes), PMDD, irregular, long, short or absent cycles (most effective where corpus luteum or progesterone is deficient), mid-cycle bleeding from an IUD, PCOS (with barberry or gymnema for insulin resistance), endometriosis, fibroids, ovarian cysts and perimenopause where PMS seems to take over; infertility from anovulation or poor implantation; improves libido and sexual function where hormonal.
Endocrine: dopaminergic at the anterior pituitary, lowering high prolactin (hyperprolactinaemia, including from pituitary tumours); progesteronic and HPO-axis regulating, indirectly easing oestrogen excess; anti-androgenic in PCOS.
Lactation: dose-dependent; low doses raise prolactin and milk supply, high doses reduce oversupply.
Nervous: calming nervine for premenstrual and perimenopausal anxiety, low mood and mood swings; stress-raised prolactin.
Skin: internally for hormonal acne, especially with PCOS.$hr$),
('agnus-castus', 'energetics', $hr$Warming and drying, so suited to damp, cool conditions such as fluid retention; hot and bitter on tasting. Its paradoxical traditional reputation (both suppressing and supporting sexual function) is read by modern practitioners as amphoteric. One of the great women's remedies of a culture, alongside shatavari in India and dong quai in China.$hr$),
('agnus-castus', 'traditional_use', $hr$Named for chastity ("chaste tree"); monks used it to suppress libido, hence monk's pepper; Dioscorides mentions it to ward off wolves. Parkinson: brings milk and menses, eases pains and inflammation of the womb, and restrains sexual urges; he settled the Galen dispute by calling it a mean between hot and cold. Galenic texts: hot and dry in the third degree. Hippocratic texts: bleeding, expelling the afterbirth, wounds, inflammation and swollen spleen. The Eclectics used it to steady menstruation, promote lactation, and for impotence, sexual melancholia, sexual irritability with nervousness and mild dementia.$hr$),

-- ============================================================
-- Agrimony (148)
-- ============================================================
('agrimony', 'summary', $hr$Gentle astringent, relaxant tonic to all mucosa-lined organs, from mouth to bowel, liver and urinary tract; for loose, lax or inflamed tissue and for tension hidden behind a cheerful face.$hr$),
('agrimony', 'clinical_use', $hr$Digestive: mild diarrhoea in adults and children, dysentery, recovery after gastritis; intestinal atony; mucous colitis, GI ulceration, haemorrhoids; a primary gut-healing herb for inflamed or permeable bowel mucosa (with calendula).
Liver and gallbladder: hepatoprotective (lowers liver injury markers); cholecystitis and cholestasis.
Respiratory and throat: catarrh with colds, sinusitis, acute bronchitis; gargle for laryngitis, pharyngitis, tonsillitis and inflamed vocal cords.
Urinary: diuretic and mucosal tonic; incontinence, cystitis, bladder atony, pyelonephritis.
Skin and wounds: strong decoction as a wash three times daily; tannins form a protective film; antibacterial against S. aureus in infected wounds; compresses or ointment for chronic eczema, psoriasis, purulent wounds and ulcers; oral mucosal inflammation.
Reproductive: gentle uterine tonic; period pain, heavy bleeding (anti-haemorrhagic), premenstrual fluid retention.$hr$),
('agrimony', 'energetics', $hr$Energetically neutral; astringent with mild bitter acridity; a tissue relaxant for constricted states. Wood calls it a superlative remedy for tension, especially in people who hold their breath to hide pain, often with digestive complaints; its bitterness acts via vagal reflexes. Bach flower picture: troubles hidden behind a mask of cheerfulness, the sad clown, dreading being alone; helps accept the darker side and find peace with life's ebbs and flows.$hr$),
('agrimony', 'traditional_use', $hr$Anglo-Saxons (garclive) used it for wounds, snakebite and warts; medieval vinegar infusions with mugwort for bad backs and all wounds. A key ingredient of arquebusade water for gunshot wounds (battle of Morat, 1476), still used in France for sprains and bruises. Listed in the London materia medica for coughs, diarrhoea and relaxed bowels. Famous for jaundice and liver complaints: Gerard recommended it for "naughty livers" and Pliny called it a herb of princely authority.$hr$),

-- ============================================================
-- Albizia / Silk Tree (2285 bark, 2746 flowers)
-- ============================================================
('albizia', 'summary', $hr$TCM "collective happiness" herb that nourishes the Heart and calms the shen, specific for anxiety, depression, irritability and insomnia from pent-up emotion and Liver qi stagnation.$hr$),
('albizia', 'clinical_use', $hr$Nervous and emotional: depression, anxiety (mild to panic attacks), anger, irritability, moodiness, palpitations, poor memory and grief; key signs are chest distension or oppression, frequent sighing, hypochondriac distension and a wiry pulse; insomnia worse for stress or anger with waking at 2-4am. Bark (he huan pi) anchors the shen; flowers (he huan hua) are uplifting and suit qi (not Blood) stagnation with epigastric pain.
Musculoskeletal: bark moves Blood to ease pain and swelling from trauma, including fractures ("knits bones"); chronic degenerative joint and muscle conditions.
Women's health: period pain with clots, premenstrual tension (added premenstrually), irregular cycles with ovulation pain, amenorrhoea, and fertility formulas where Liver or Heart qi stagnation, Liver fire, Blood stasis or shen disturbance are involved.
Respiratory: lung abscess formulas (bark).
Skin: abscesses, carbuncles, boils and slow-healing wounds, internally or topically (bark).$hr$),
('albizia', 'energetics', $hr$Sweet and neutral: nourishes the Heart and calms the shen; neutral temperature suits hot or cold constitutions, and its mildness suits young, old and long-term use. Unlike most herbs in its category, which treat shen disturbance from Heart Blood or Liver yin deficiency, albizia excels where the disturbance comes from qi stagnation; the bark also invigorates Blood when qi stagnation progresses to Blood stasis.$hr$),
('albizia', 'traditional_use', $hr$Recorded for disorders of the shen in the Shen Nong Ben Cao Jing (Han dynasty). Few classical formulas include it, but it is commonly added to introduce or strengthen spirit-calming action. In China it is recommended to help people express and move through grief.$hr$),

-- ============================================================
-- Aloe vera (202)
-- ============================================================
('aloe-vera', 'summary', $hr$Two medicines in one leaf: the cooling, demulcent inner gel for burns, hot inflamed skin and irritated gut lining, and the bitter latex, a stimulant laxative.$hr$),
('aloe-vera', 'clinical_use', $hr$Skin: inner gel for minor and second-degree burns (heals about 3.8 days faster than antimicrobial dressings in pooled trials), radiation burns, sunburn, wounds, scars, stretch marks, psoriasis, eczema, seborrhoeic dermatitis, mouth ulcers, urticaria, acne and oral or vulval lichen planus; 0.5% extract cream showed promise in small genital herpes trials (acemannan).
Digestive: juice soothes an inflamed gut wall; reflux (comparable to omeprazole and ranitidine in one small trial), heartburn, hiatus hernia, hyperacidity, peptic ulcer, ulcerative colitis, intestinal bleeding; bitter principle stimulates bile; dried latex is a strong laxative (gel varies in aloin content depending on processing).
Metabolic: gel lowers fasting glucose, HbA1c, triglycerides, total and LDL cholesterol in prediabetes.
Microbiome: traditional use in candida and gut dysbiosis (polysaccharides fed to gut flora; theoretical).
Eyes: topically for inflammation and swelling.
Reproductive: Ayurvedic female tonic; heavy bleeding or clotting; hot, dry menopausal symptoms (untested); topical gel for PUPPP itching in pregnancy (internal use not advised in pregnancy or lactation).$hr$),
('aloe-vera', 'energetics', $hr$Cooling and moistening; clears heat and heals mucous membranes. Sanskrit kumari, "young maiden", for its affinity with the menstrual cycle and tissue rejuvenation; an Ayurvedic "hero" herb for all seven tissues and all three doshas that carries other herbs where needed. Leaf has three layers: outer rind, yellow anthraquinone-rich latex (aloins: laxative, irritant) and clear polysaccharide gel (soothing, healing, antiviral).$hr$),
('aloe-vera', 'traditional_use', $hr$First recorded on a Mesopotamian tablet around 2100 BCE and in Egyptian texts around 1550 BCE. Dioscorides used it for wounds, hair loss, genital ulcers and haemorrhoids; Alexander reputedly treated soldiers' wounds with it and Cleopatra credited it for her beauty. Ayurveda: a rasayana for skin, intestines and reproductive tissue; kumari asava is a fermented medicated wine; added fresh to formulas to reduce pitta. The dried latex was traded as "aloes", a purgative alongside senna and cascara. Gel was studied in the 1930s and widely used for radiation burns in the 1950s; still applied to burns in Mexico and Central America.$hr$),

-- ============================================================
-- Amla / Indian Gooseberry (882)
-- ============================================================
('amla', 'summary', $hr$Ayurveda's cooling, vitamin C-rich rasayana ("the nurse"): protective for heart, vessels, liver, gut and immunity, balancing all three doshas and a core ingredient of triphala and chyawanprash.$hr$),
('amla', 'clinical_use', $hr$Cardiovascular: lowers raised cholesterol, repairs arterial damage via antioxidants; tonic for weakness of heart and vessels.
Digestive: inflammation and bleeding in the gut, digestive sensitivity, ulcers, dyspepsia; sour then bitter taste stimulates digestive juices and appetite; liver tonic; small doses may constipate, larger doses are laxative.
Immune: acute and ongoing support; cytoprotective in recovery from severe viral infection and during radiotherapy or chemotherapy.
Respiratory: lung tonic during and after acute infections and after quitting smoking.
Musculoskeletal and autoimmune: protects against connective tissue and autoimmune damage.
Metabolic: supports blood sugar control and pancreatic islet function in diabetes; convalescence and depletion from poor assimilation.
Ageing and stress: adaptogenic and anti-ageing; suited to all stages of life.
Skin: supports wound healing and repair.$hr$),
('amla', 'energetics', $hr$Light, dry and cooling; carries every taste except salty. Called Dhatri, "the nurse" or mother, for gently restoring all tissues, especially blood and muscle; increases ojas. Unusually for a sour herb it does not aggravate pitta, because it is cooling, and it balances vata, pitta and kapha. Aphrodisiac and mind tonic that lifts wellbeing; one of Ayurveda's finest adaptogens.$hr$),
('amla', 'traditional_use', $hr$Indian folk medicine used it for liver disease, stomach ulcers, inflammation, metabolic disorders, old-age complaints, skin disorders, hair loss, colds and fever; as laxative, liver tonic and stomachic. All parts used: astringent root bark for ulcerative colitis, gastric ulcer, jaundice, diarrhoea and muscle pain; cooling, digestive flowers; leaves for conjunctivitis, dyspepsia, diarrhoea and dysentery; seeds for asthma and bronchitis.$hr$),

-- ============================================================
-- Andrographis (2629)
-- ============================================================
('andrographis', 'summary', $hr$The intensely cold, bitter "king of bitters": an immune-stimulating antiviral and antibacterial for acute infections and convalescence, and a protector of the liver.$hr$),
('andrographis', 'clinical_use', $hr$Immune: broad antiviral (herpes simplex, influenza, hepatitis, dengue, coronavirus) and antibacterial (E. coli, Klebsiella, S. aureus; disrupts biofilms), useful against antimicrobial resistance; stimulates NK cells, phagocytes and T cells while modulating cytokines; lowered immunity in acute and chronic infection; inhibits histamine release in mild allergies.
Respiratory: colds, flu, pharyngotonsillitis, sinusitis, coughs, otitis media, lingering infections; prevention, acute use and recovery.
Digestive and liver: hepatoprotective and choleretic; hepatitis and sluggish liver with poor tolerance of fat or alcohol; gallbladder complaints; loss of appetite after infection (with cardamom or cinnamon); parasitic, protozoal and fungal gut infection, dysentery; improves gut flora; haemorrhoids.
Urinary and reproductive: UTI prevention and treatment; vaginitis.
Skin: hot, red, itchy inflammatory skin (eczema, acne, abscesses, sores) linked to sluggish liver clearance; wash or cream for infected skin.$hr$),
('andrographis', 'energetics', $hr$Very bitter and cold (cold in the first degree in Western terms); drains and cools heat through the liver and blood. Pair with warming herbs such as ginger or astragalus in cold, debilitated people. TCM (chuan xin lian): clears toxic heat (re du), often with dampness: febrile disease with cough and sore throat, lung abscess, foul diarrhoea, dysentery, UTI, oozing eczema, ulcers, and damp-heat of liver, bile and kidneys; externally for oozing wounds, boils, burns and snakebite.$hr$),
('andrographis', 'traditional_use', $hr$Bitter choleretic for liver problems in Ayurveda and TCM. Ayurveda (kalamegha, "black cloud"; bhunimba, "neem of the earth"): bitter stomach tonic and vermifuge to increase appetite and ease flatulence, hyperacidity and biliousness; also diabetes, hepatitis, general debility, feverish stomach complaints in children and restoring appetite and strength in convalescence.$hr$),

-- ============================================================
-- Angelica (65)
-- ============================================================
('angelica', 'summary', $hr$Warming, aromatic, bitter circulatory stimulant that moves cold, damp congestion out of the gut, lungs, lymph and pelvis; a leading Western carminative and menstrual remedy.$hr$),
('angelica', 'clinical_use', $hr$Digestive: one of the most important Western carminatives; dyspepsia, sluggish digestion, flatulence, colic, bloating, GI spasm, poor appetite and fat assimilation; recovery from gastric infection with diarrhoea after astringents and anti-infectives; best taken before meals.
Respiratory: warming expectorant and mucolytic for chronic or profuse catarrh (bronchitis, emphysema), especially with sluggish digestion, distension, poor appetite and loose stools; chest poultice for coughs.
Reproductive: both stimulates pelvic blood flow and relaxes uterine muscle; brings on delayed menses, eases menstrual cramps (with cramp bark, calendula and ginger), endometriosis pain and pelvic congestion; post-partum for placenta release; not for use in pregnancy.
Circulation and carrier: aromatic carrier that helps deliver other herbs; cold extremities, Raynaud's, headaches and migraines from poor peripheral circulation, fluid retention, blood pressure formulas.
Musculoskeletal: cold, damp aches and arthritis that worsen in autumn and winter; gout; warm compress to joints.
Urinary: antiseptic support with urinary tonics for UTI and cystitis.
Caution: furanocoumarins can cause photosensitivity.$hr$),
('angelica', 'energetics', $hr$Warming, oily and nourishing, yet drying through its expectorant action; diffusive and aromatic, moving stagnant fluids, blood and energy out of congested tissue. For cold, depressed tissue states and depressed mood alike; useful in convalescence. TCM: awakens appetite, invigorates spleen, stomach and intestines; for yin excess (cold, damp, phlegm in lungs, gut and uterus). Revered as a sacred, imagination-opening herb; Stableford sees it freeing those emotionally stuck from holding on or rigidity, moving blood and energy upward and outward.$hr$),
('angelica', 'traditional_use', $hr$Named after a monk's vision of the archangel Michael revealing it as a cure for plague. Culpeper (1653): resists poison, comforts heart, blood and spirits, and treats plague and epidemics; juice for eyes, ears, tooth cavities and ulcers; distilled water for gout, sciatica and pain. Candied stalks and roots were eaten to prevent infection while fasting; long used for cold stomach complaints, digestion and coughs.$hr$),

-- ============================================================
-- Aniseed (108)
-- ============================================================
('aniseed', 'summary', $hr$Sweet, warming aromatic seed that settles gas and colic, loosens and calms coughs, and supports milk supply and hormonal symptoms.$hr$),
('aniseed', 'clinical_use', $hr$Digestive: carminative and antispasmodic for colic (safe for babies), griping, cramps, bloating, belching, nausea, flatulence and halitosis; trials support it in functional dyspepsia and IBS; blends with fennel and caraway for wind, with fennel, chamomile and peppermint for nausea, with dandelion root or artichoke for bilious stagnation.
Respiratory: warming expectorant for cold, damp, congested lungs with wet cough; mucolytic for stuck mucus and increases mucociliary clearance; antispasmodic for dry, spasmodic cough, whooping cough and asthma; antimicrobial in acute and chronic bronchitis (with coltsfoot, white horehound, lobelia).
Reproductive: galactagogue (anethole blocks dopamine, freeing prolactin), reaching the baby through milk; reduces menopausal hot flushes and PMS; with celery seed and saffron for dysmenorrhoea and PCOS symptoms; mildly oestrogenic.
External: diluted oil for head lice and scabies; analgesic.$hr$),
('aniseed', 'energetics', $hr$Sweet, pungent and warming; dry by some accounts, warm and moist by Wood's. Suited to cold, atrophic tissue (dryness, nervousness, restlessness, constipation, gas, bloating). Paradoxically dries excess mucus in lungs and gut yet restores moisture and function to very dry tissue.$hr$),
('aniseed', 'traditional_use', $hr$Used in England since the 14th century in cakes, cordials and liqueurs after meals against indigestion. King's American Dispensatory (1898): stimulant carminative for flatulence, infant colic and nausea, and to prevent griping from other medicines; the 1911 BPC added it to purgatives for the same reason and to cough mixtures. Grieve: hard, dry coughs that are difficult to expectorate (lozenges, smoked seeds, aniseed liqueur for bronchitis and spasmodic asthma), hiccups, headaches, breath freshening. Folk uses as abortifacient, galactagogue, to raise libido and ease birth; for migraine, melancholy, nightmares and seizures; topically for lice and scabies.$hr$),

-- ============================================================
-- Arnica (114)
-- ============================================================
('arnica', 'summary', $hr$External-only first-aid remedy for bruises, sprains, swelling and musculoskeletal pain; toxic if taken internally.$hr$),
('arnica', 'clinical_use', $hr$Musculoskeletal: sprains, myalgia, rheumatic pain, fracture oedema, post-exercise soreness, post-surgical swelling; arnica gel compares with ibuprofen for hand osteoarthritis and helps knee OA; in balms with comfrey, St John's wort, wintergreen and chilli.
Skin and bruising: unbroken skin only; bruises and haematoma (clinically supported), contusions, inflamed insect bites, boils; superficial phlebitis, varicose veins, haemorrhoids and lymphoedema.
Pain: compress to head and neck after concussion for headache and visual disturbance; along the jaw after dental surgery for pain and trismus.
Mouth and throat: diluted tincture gargle (not swallowed) for tonsillitis and laryngitis; mouth rinse for gingivitis and periodontitis with calendula, myrrh, propolis and clove.
Commission E approves external use for haematoma, dislocation, contusion, fracture oedema, rheumatic and muscle pain, joint pain, oral and throat inflammation, boils, phlebitis and insect bites.
Caution: can irritate skin or cause allergy; calendula and comfrey are alternatives for sensitive skin.$hr$),
('arnica', 'energetics', $hr$Warming and drying: draws blood to the area and clears inflammation and fluid stagnation. Volatile oils are rubefacient (counter-irritant), dilating local vessels. Helenalin and other sesquiterpene lactones inhibit prostaglandins and the inflammatory cascade that causes heat, swelling and pain, and are antibacterial and antifungal; it both dampens inflammation and stimulates phagocytosis. In homeopathy for injury, exertion, concussion and shock; as a flower essence, "the flower of recovery" that reconnects parts of the self fragmented by trauma.$hr$),
('arnica', 'traditional_use', $hr$Medieval use for haematoma, varicosities, phlebitis, gout, rheumatism, indigestion, wounds and heart disease; Hildegard of Bingen for injuries, falls and trauma. Native Americans used it for trauma, fever, meningitis and exhaustion. 17th-century pharmacopoeias: angina, fevers, paralysis, slow wounds, leg ulcers, sore throat gargle. King's American Dispensatory (1898) used flowers and root externally, diluted, for bruising, insect bites, cuts, strains and backache, and internally in small doses for fevers, palsy, rheumatism, dropsy, concussion and weak spinal innervation, warning that about 50 ml of tincture could kill. Grieve (1932) advised against internal use; it is no longer recommended internally.$hr$),

-- ============================================================
-- Asafoetida (2645)
-- ============================================================
('asafoetida', 'summary', $hr$Sharply pungent, heating Ayurvedic resin that clears stubborn congestion and spasm, above all in the digestive tract.$hr$),
('asafoetida', 'clinical_use', $hr$Digestive: bloating, flatulence, colic, intestinal spasm and undigested food in the stool; candida and worms; kindles digestive fire (may aggravate a very sensitive gut). Key ingredient of the Ayurvedic digestive formula hingvastakacurna.
Respiratory: antispasmodic for cough and asthma.
Nervous: congestion of the nervous system with exhaustion; paralysis, sciatica, epilepsy.
Cardiovascular: cardiac pain from obstruction and congestion.
Reproductive: menstrual clotting, delayed menses, leucorrhoea, uterine spasm; warms the uterus to support ovulation; low libido, impotence and infertility from a cold, congested uterus.$hr$),
('asafoetida', 'energetics', $hr$Sharp, hot and unctuous; strongly pungent and pervading, clearing deep-seated congestion and accumulations in the digestive, reproductive and nervous systems; best for cold, sluggish conditions.$hr$),

-- ============================================================
-- Astragalus (225)
-- ============================================================
('astragalus', 'summary', $hr$China's leading qi tonic (huang qi) for low immunity, recurrent infections, debility and fatigue; builds resilience and endurance over months.$hr$),
('astragalus', 'clinical_use', $hr$Immune: recurrent colds and viral infections, taken regularly for several months, especially through winter; raises white cell counts; polysaccharides activate macrophages and T cells, raise antibodies and lower pro-inflammatory cytokines; antiviral (flu, hepatitis B, herpes, COVID-19). Use preventively or in recovery; stop during an active infection.
Respiratory: prevents recurrent respiratory infection; allergic airway inflammation (asthma, hay fever, winter mould); slows COPD progression.
Fatigue: chronic fatigue, post-viral fatigue and long COVID; qi deficiency with poor appetite.
Cardiovascular: cardioprotective; heart failure (IV extracts used in China to improve ejection fraction), ischaemic heart disease and angina, viral endocarditis; vasodilator, anti-atherosclerotic; main herb in Chinese hospitals for stroke recovery.
Urinary: kidney protective; improves GFR in chronic kidney disease and diabetic nephropathy; slows renal fibrosis; diuretic for oedema.
Endocrine: improves insulin sensitivity, gut barrier and lipids in metabolic syndrome and type 2 diabetes.
Musculoskeletal: rheumatoid arthritis.
Preparation: dried root powder, or liquids made to extract both polysaccharides and saponins.$hr$),
('astragalus', 'energetics', $hr$Warm and sweet; a nourishing qi tonic entering Spleen and Lungs. TCM actions: tonifies Spleen qi (poor appetite, diarrhoea, fatigue, easy bruising and bleeding); raises yang qi (prolapse of uterus, stomach or rectum, uterine bleeding); strengthens wei qi to stabilise the exterior (spontaneous sweating, susceptibility to colds, qi deficiency after cancer treatment); helps build Blood with rehmannia and dang gui; promotes urination for Spleen-deficient oedema; drains pus and heals chronic sores; also diabetes, numbness and post-stroke complications.$hr$),
('astragalus', 'traditional_use', $hr$Used for centuries in TCM as a tonic for fatigue, especially with poor appetite, spontaneous sweating and diarrhoea; also to reduce blood loss, improve kidney function, and aid recovery from postpartum fever, organ prolapse, uterine bleeding and severe blood loss.$hr$),

-- ============================================================
-- White Atractylodes / Bai Zhu (1510)
-- ============================================================
('atractylodes', 'summary', $hr$Indispensable TCM Spleen qi tonic that strengthens digestion and dries dampness, treating both root and branch of fatigue, loose stools and fluid accumulation.$hr$),
('atractylodes', 'clinical_use', $hr$Digestive: Spleen qi deficiency with fatigue, weak limbs, poor appetite, bloating, vomiting and frequent loose stools worse for tiredness, exertion or raw food, distension better for pressure and warmth; used where IBD, diarrhoea-predominant IBS, food sensitivities, candida, coeliac disease, malabsorption, poor childhood nutrition or eating disorders rest on this pattern; modulates gut flora. Shen Ling Bai Zhu San is a main formula for chronic diarrhoea and ulcerative colitis.
Fluids: oedema and urinary dysfunction from dampness, via diuresis.
Mind: forgetfulness, poor concentration, anxiety and insomnia rooted in weak digestion (gut-brain link).
Immune: strengthens wei qi and stabilises the exterior in spontaneous sweating.
Other Spleen-deficiency patterns: nosebleeds, rheumatism, painful urination, threatened miscarriage, skin conditions; modern interest in cancer support, osteoporosis, obesity, diabetes and neuroprotection.
Formulas: deputy herb in Si Jun Zi Tang (with ginseng, poria, licorice).$hr$),
('atractylodes', 'energetics', $hr$Bitter, sweet and warm; supports the Earth element (Spleen and Stomach). Bitter drains and dries; sweet with warmth tonifies and harmonises. Preparation shifts its emphasis: raw (sheng bai zhu) best dries dampness and promotes urination; stir-fried (chao bai zhu) warms and tonifies Spleen qi; charred (bai zhu tan) astringes to stop diarrhoea.$hr$),
('atractylodes', 'traditional_use', $hr$First recorded in the Shen Nong Ben Cao Jing (2nd century CE), not yet distinguished from related species, for wind-cold-damp joint pain, muscle wasting, spasm, deep ulcers, internal heat and indigestion; eaten long-term as fried cakes to "prolong life and satisfy hunger". Given its own entry as bai zhu in the Song dynasty Ben Cao Yan Yi (around 1100 CE).$hr$),

-- ============================================================
-- White Peony / Bai Shao (1509 TCM, 2238)
-- ============================================================
('bai-shao', 'summary', $hr$Sour, cool TCM Blood and yin tonic that softens the Liver: a chief herb for menstrual problems and cramping, spasmodic pain, and for calming rising Liver yang.$hr$),
('bai-shao', 'clinical_use', $hr$Menstrual: absent, light, irregular, painful or early periods and mid-cycle bleeding, especially with Liver Blood deficiency (dry skin, hair and nails, tingling limbs, insomnia, blurred vision, pale tongue, thin pulse); used mainly in the follicular (yin) phase, and in the luteal phase for qi and Blood stagnation (PMT, anovulation from high prolactin); period-related breast distension, headaches, diarrhoea, fever and skin outbreaks.
Pain and spasm: cramping abdominal, chest, flank, calf, hand and foot pain from Blood deficiency or qi stagnation; Shao Yao Gan Cao Tang (equal parts with licorice) for calf cramps, sciatica, bronchial spasm.
Gynaecological and fertility: endometriosis, pelvic inflammatory disease, abdominal masses, excess discharge; female and male infertility formulas (low sperm, erectile dysfunction).
Obstetric: morning sickness, pregnancy abdominal pain, oedema, dizziness; post-partum depression, pain, constipation and poor lactation.
Digestive: IBS-type pain and diarrhoea from Liver qi invading the Spleen (with bai zhu); dysenteric cramps.
Nervous: headaches, dizziness, tinnitus, insomnia, irritability, mood swings; epilepsy and spasms; Parkinson's formulas.
Immune: rheumatoid arthritis and lupus.
Cardiovascular: hypertension from Liver yang rising.
Skin and sweating: spontaneous and night sweats; with gui zhi to harmonise ying and wei in colds and in itching and hives; chronic dry, itchy skin, dermatitis and lupus from yin and Blood deficiency; also discharge, bleeding and involuntary ejaculation.$hr$),
('bai-shao', 'energetics', $hr$Bitter, sour and cool; enters Liver and Spleen. Nourishes Blood, preserves yin, regulates menses, calms the Liver and anchors Liver yang, harmonises ying and wei qi, astringes and stops pain. Paeoniflorin is sedative, antispasmodic, anti-inflammatory and neuroprotective; phytoestrogens and testosterone-lowering effects may explain its menstrual and menopausal use.$hr$),
('bai-shao', 'traditional_use', $hr$Peony flowers were offered to the king in Henan almost 4,000 years ago. The root was used in cooking (Confucius was a fan), as a fasting aid to steady blood sugar, and in Daoist alchemy against food, drink and heavy metal toxicity. Listed in the Shennong Bencao Jing (around 100 AD) for evil qi, abdominal pain, Blood stasis, masses, urinary difficulty and qi deficiency. Possibly used by the ancient Greeks and in the European Pharmacopoeia until the 19th century.$hr$),

-- ============================================================
-- Baikal Skullcap / Huang Qin (1563 TCM, 2274)
-- ============================================================
('baikal-skullcap', 'summary', $hr$Cold, bitter Chinese root used in formulas for allergies, hypersensitivity, chronic inflammation, infection and metabolic disease; clears heat and damp-heat.$hr$),
('baikal-skullcap', 'clinical_use', $hr$Respiratory and allergy: asthma (especially with secondary bronchitis), hay fever, allergic rhinitis and eczema, fungal and bacterial airway infections, acute viral respiratory infection; pair with licorice or other moistening herbs when there is no infection.
Immune: autoimmune and long-term immunological problems and infections, notably chronic hepatitis and lung disease.
Liver: hepatitis and liver support.
Nervous: interest in reducing neuroinflammation in dementia, chronic psychiatric and neurological disease, chronic fatigue and fibromyalgia.
Metabolic: metabolic syndrome, insulin resistance and type 2 diabetes.
Cardiovascular and renal: hypertension and diabetic cardiovascular problems; cardio-, hepato- and renoprotective.
Chinese clinical use also includes acute gastroenteritis, infantile diarrhoea, vomiting in pregnancy, threatened miscarriage and some cancer therapies.
Skin: baicalin-rich extracts topically.$hr$),
('baikal-skullcap', 'energetics', $hr$Cooling and drying; clears heat (inflammation, agitation, hyperactivity) and especially damp-heat (hepatitis, infected or acutely inflamed mucosa). For "dry heat" conditions such as hay fever and uncomplicated asthma with dry mucosa and unproductive cough, combine with cool, moistening herbs such as licorice. As in the Shanghan Lun, where it appears in a warming formula with bupleurum, ginseng and ginger, the combination matters more than the single herb.$hr$),
('baikal-skullcap', 'traditional_use', $hr$First described in the Zhou dynasty over 3,000 years ago; the Shennong Ben Cao Jing records it for lung and liver disease. The aerial parts were also drunk as tea to clear heat and dampness and promote digestion.$hr$),

-- ============================================================
-- Barberry (158)
-- ============================================================
('barberry', 'summary', $hr$Bitter, cooling berberine herb: a liver and gallbladder tonic and blood purifier, with antimicrobial, anti-inflammatory and cardiometabolic benefits.$hr$),
('barberry', 'clinical_use', $hr$Digestive and liver (root and bark): amoebic dysentery, infective diarrhoea and gastric infection (active and recovery phases); hepatic and hepatoprotective for congestion, gallstones, biliousness, jaundice, hepatitis and cirrhosis; hepatic portal congestion with haemorrhoids and constipation.
Immune: autoimmune and rheumatic conditions (lowers inflammation in rheumatoid arthritis, raises T-helper cells); antiparasitic with other vermifuges (with reduced dietary sugar); enlarged spleen; traditional use in malaria and leishmaniasis, including topically.
Urinary: recovery from UTI and chronic recurrent cystitis (with horsetail, cornsilk, bilberry); not a stand-alone treatment, and back pain suggests kidney involvement needing medical care.
Cardiovascular (fruit): blood purifier and endothelial antioxidant; prevention of hypertension and tachyarrhythmia, lowers peripheral resistance; heart disease and arrhythmia.
Metabolic (fruit): blood sugar and cholesterol lowering; adjunct in type 2 diabetes and pancreatic health.
Mouth: infusion or fruit mouthwash against plaque, gingivitis and caries bacteria.
General: nutritive (vitamin C, copper, zinc, manganese); debility in convalescence.$hr$),
('barberry', 'energetics', $hr$Bitter and cooling; specific for heat and stagnant fluids. Its bitter action on the liver aids elimination, which is why it helps skin inflammation such as acne: heat and toxins surfacing through the skin often reflect a congested liver. A blood purifier that cools by reducing inflammatory by-products in circulation.$hr$),
('barberry', 'traditional_use', $hr$Used for over 2,500 years. European folk medicine applied it to nearly every digestive, urinary and respiratory infection, and as a bitter tonic and antipyretic for the liver. Iranian traditional medicine classes it cold and dry, anti-arrhythmic and sedative: checks diarrhoea, strengthens stomach, liver and heart, clears excess bile, relieves thirst and cools stomach heat. The tart berries have long been used for diarrhoea.$hr$),

-- ============================================================
-- Basil (420)
-- ============================================================
('basil', 'summary', $hr$Warming, uplifting kitchen herb for stress-related digestive upset, trapped wind and low, anxious mood.$hr$),
('basil', 'clinical_use', $hr$Digestive: stomachic and carminative, a specific for flatulence and trapped wind; antispasmodic for griping and IBS; antibacterial against food-borne pathogens such as Salmonella; can be taken as tea, tincture or syrup for children, at higher-than-culinary doses for medicinal effect.
Nervous: anxiolytic and mood-lifting, harmonising the autonomic nervous system; anxiety, depression, nervousness, irritability; some adaptogenic reputation; tension headaches and migraine.
Circulation and metabolic: improves peripheral and cerebral circulation; lowers blood glucose and AGEs in diabetes; anti-atherosclerotic and anti-thrombotic; diuretic and mildly diaphoretic.
Immune and skin: eugenol is antifungal (tinea), antibacterial and anthelmintic; insect stings, snakebite and skin infections externally; polysaccharides are antioxidant and immunomodulating.
General: daily antioxidant tonic for vitality.$hr$),
('basil', 'energetics', $hr$Warming stimulant; Galen called it hot and moist in the second degree. Moves blood to the periphery; volatile oils open, relax and relieve tension, so it feels both relaxing and energising. Clears stagnation and suits "depressive" states of tissue and mind; Wood describes the deep inner cold it addresses as the dying down of life's innate heat. Its scent opens the lungs and lifts emotion. Historically said to turn melancholy (black bile, cold and dry) into cheerfulness.$hr$),
('basil', 'traditional_use', $hr$Pliny: basil vinegar for the stomach, belching, jaundice, dropsy, bloody diarrhoea and to strengthen the womb; diuretic. Parkinson: basil cordial for palpitations, melancholy and sadness. Liniment for head colds, catarrh and headache; powdered seed as snuff to clear the head; juice in children's ears. Dioscorides: juice for dim sight and watery, inflamed eyes. Mixed with copper for warts.$hr$),

-- ============================================================
-- Bearberry / Uva ursi (46)
-- ============================================================
('bearberry', 'summary', $hr$Astringent urinary antiseptic for short-term treatment of lower UTIs and a tonic to lax mucous membranes of the urinary, reproductive and digestive tracts.$hr$),
('bearberry', 'clinical_use', $hr$Urinary: mild lower UTI with burning and frequency once serious causes are ruled out, used for up to a week at home; arbutin disinfects and tannins astringe; chronic or recurrent cystitis, urethritis, prostatitis, pyelitis and gravel, with diuretics such as corn silk and restoratives such as horsetail or juniper; neutralises acidic urine; incontinence, bladder ulceration, profuse urination in diabetes; recurrent infection is best managed with a herbalist.
Reproductive: lax uterus with heavy bleeding, menorrhagia, dysmenorrhoea from poor tone, prolapse, post-partum flooding; leucorrhoea and thrush; prostatitis with seminal emissions.
Digestive: chronic diarrhoea from lax mucosa, indigestion, nausea, excess phlegm, slow gastric emptying, bowel ulceration, digestive weakness in diabetes; H. pylori.
Respiratory: reduces phlegmy secretions in acute bronchitis.
Musculoskeletal: arthritis and oedema (alterative, astringent).
Skin: arbutin (a hydroquinone) in topical lightening products for age spots and melasma; strong or prolonged use risks rebound pigmentation and irritation.$hr$),
('bearberry', 'energetics', $hr$Aromatic, pungent and astringent; cooling by clearing toxic heat through the kidneys. For depressed, under-functioning tissue with over-relaxed mucosa, especially in the reproductive, urinary and digestive tracts. A protective herb (eaten by bears) that strengthens boundary tissues and, emotionally, helps sensitive people and empaths stop energy "leaking" out.$hr$),
('bearberry', 'traditional_use', $hr$Long used as a urinary antimicrobial for kidney and bladder infection. The Eclectics used it for chronic and recurrent urinary infection and irritation, bedwetting, mucus or blood in the urine, chronic diarrhoea, dysentery, menorrhagia and gonorrhoea. The Carrier people of northern British Columbia used leaf poultices for wounds and the leaves for hypertension, menstrual cramps and menopausal mood changes.$hr$),

-- ============================================================
-- Wood Betony (207)
-- ============================================================
('betony', 'summary', $hr$Grounding nervine with an affinity for the head: for stress headaches, frazzled nerves, dissociation and stress-related digestive tension.$hr$),
('betony', 'clinical_use', $hr$Nervous: calms and nourishes a debilitated nervous system; anxiety (with motherwort and skullcap), nervous debility (with oat straw or ashwagandha), hysteria, neuralgia, vertigo, mild insomnia and nightmares; improves circulation to the head.
Head: headaches and migraines from stress, tension or poor circulation (pairs well with skullcap); sinus headaches and head colds (tannins clear mucosal congestion); eye and inner-ear conditions; eyewash (finely filtered) for conjunctivitis.
Digestive: mild bitter, aromatic and antispasmodic for nausea, dyspepsia, heartburn, cramps, colic and IBS, best where linked to stress; a guiding herb in stomach formulas; possible role in leaky gut.
Cardiovascular: stress-related hypertension alongside hawthorn, bilberry or diuretics; not directly hypotensive.
First aid: chewed fresh herb as a poultice for minor wounds and grazes.
Taste: quite bitter; blends well with lavender, lemon balm and chamomile.$hr$),
('betony', 'energetics', $hr$Most modern herbalists treat it as warming, relaxing and aromatic (Salmon: hot and dry in the second degree), though some call it cooling. For tense, constricted tissue and hypervigilance after trauma or prolonged stress, with tense breathing, palpitations and gut spasm. Specific for dissociation: Wood calls it a remedy for rootedness and groundedness, for people cut off from the earth or their bodies.$hr$),
('betony', 'traditional_use', $hr$Antonius Musa, physician to Augustus, claimed it cured 47 diseases; an Italian saying urged "sell your coat and buy betony". Grown in monastery gardens as a nerve tonic for all ailments of the head: hysteria, headache, neuralgia, toothache. Dioscorides, Pliny and Gerard used it for stomach pain, constipation, nausea and vomiting; also as an alterative for rheumatism, an emmenagogue, an anthelmintic, and for skin, gynaecological and urinary disorders. Carried as a protective talisman and planted at holy places and graves.$hr$),

-- ============================================================
-- Bhringaraj / Eclipta (1555)
-- ============================================================
('bhringaraj', 'summary', $hr$Cooling Ayurvedic "king of the hair": the classic oil for greying, hair loss and hot head complaints, and a liver protector that builds blood.$hr$),
('bhringaraj', 'clinical_use', $hr$Hair and scalp: premature greying, alopecia and early baldness (decocted in coconut oil and applied).
Head and senses: oil as nose and ear drops for sinus, nasal and ear congestion and infection; headaches; loose teeth, hearing problems, dizziness, vertigo; conjunctivitis, styes and red eyes.
Liver and blood: hepatoprotective, normalises liver enzymes; cirrhosis and hepatitis; increases bile flow and appetite; builds blood in anaemia; capillary strengthening and hypotensive.
Nervous: insomnia, mental agitation, stress and tension.
Skin: itching and inflammation in urticaria, eczema and ringworm; helps repigment the skin.
Respiratory: clears mucus in asthma and bronchitis.
Reproductive: rejuvenates reproductive deficiency; checks excessive uterine bleeding.$hr$),
('bhringaraj', 'energetics', $hr$Cooling and slightly pungent; counters heat and irritation throughout the body, including the blood and liver. Nourishes the hair follicles and calms the head and mind; its pungency shifts lung congestion.$hr$),

-- ============================================================
-- Bhumiamalaki / Stonebreaker (222)
-- ============================================================
('bhumiamalaki', 'summary', $hr$Cooling, astringent Ayurvedic "amalaki of the earth" for liver disease (notably hepatitis B) and urinary and gall stones.$hr$),
('bhumiamalaki', 'clinical_use', $hr$Liver: chronic hepatitis; antiviral against hepatitis B (surface antigen activity); protects liver tissue from oxidative stress.
Urinary: kidney and gallbladder stones (inhibits calcium oxalate crystal growth and lowers urinary calcium and uric acid); diuretic for obstructed flow, urinary infection and burning.
Digestive: stomachic, carminative, antispasmodic and laxative; hyperacidity, inflammation, constipation and dysentery; improves appetite.
Reproductive: gonorrhoea, menorrhagia and other genital complaints (whole plant).
Cardiometabolic: hypotensive; lowers raised cholesterol.$hr$),
('bhumiamalaki', 'energetics', $hr$Astringent, sour and cooling in Ayurveda; bitter and sweet with a sweet post-digestive effect (vipaka), which makes it effectively astringent. The leaf alkaloid phyllanthoside relaxes digestive smooth muscle.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('agnus-castus', 190), ('agrimony', 148), ('albizia', 2285), ('albizia', 2746), ('aloe-vera', 202),
  ('amla', 882), ('andrographis', 2629), ('angelica', 65), ('aniseed', 108), ('arnica', 114),
  ('asafoetida', 2645), ('astragalus', 225), ('atractylodes', 1510), ('bai-shao', 1509), ('bai-shao', 2238),
  ('baikal-skullcap', 1563), ('baikal-skullcap', 2274), ('barberry', 158), ('basil', 420), ('bearberry', 46),
  ('betony', 207), ('bhringaraj', 1555), ('bhumiamalaki', 222)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
