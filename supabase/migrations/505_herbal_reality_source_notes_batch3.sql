-- 505: Herbal Reality monographs -> Clinical References, batch 3 (20 herbs, Black cohosh to Cat's claw)
--
-- Same format as 503/504: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- HR data quirks (not carried over):
--   bugleweed: says "bugleweed found in Europe, and bugleweed in North America" (gypsywort is the European species)
--   cardamom: called warming in one section and cool and dry in another; both recorded below
--   cannabis: garbled history sentence ("only in 1928 due to its psychoactive effects") omitted
--   black-root: HR writes it up as Culver's root (Veronicastrum virginicum = Leptandra virginica, herb 175)
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Black Cohosh (25)
-- ============================================================
('black-cohosh', 'summary', $hr$Cooling, acrid relaxant and antispasmodic for women's reproductive and menopausal complaints, neuromuscular and rheumatic pain, and tension-driven head and ear symptoms.$hr$),
('black-cohosh', 'clinical_use', $hr$Reproductive: dysmenorrhoea, PMS (depending on the hormonal pattern) and menopausal symptoms, especially with osteoporosis or rheumatic arthritis; brings on delayed menses.
Nervous and head: headaches (migraine, cluster, ophthalmic; use cautiously in true migraine as it can cause vomiting), tinnitus, vertigo and Meniere's disease where vasoconstriction, high blood pressure or neuromuscular tension is the cause; anxiety and panic; balances an overactive autonomic nervous system after prolonged stress.
Musculoskeletal: powerful antispasmodic and anti-inflammatory for rheumatoid and osteoarthritis and muscle pain; with valerian for lumbago, myalgia, chorea, sciatica, intercostal and trigeminal neuralgia.
Respiratory: spasmodic lung conditions (asthma, whooping cough); supports a viral fever by slowing the pulse and promoting sweating.
Cardiovascular: vascular antispasmodic, traditionally for high blood pressure.
Preparation: dried root preferred; fresh root is more sedative.$hr$),
('black-cohosh', 'energetics', $hr$Pungent, mildly bitter and cooling, with an acridity that softens tension in the cardiovascular and nervous systems. Grounding and earthing; calms overactivity in both sympathetic and parasympathetic branches, making it an excellent choice when anxiety or panic accompany physical symptoms.$hr$),
('black-cohosh', 'traditional_use', $hr$Native American medicine used it for many gynaecological and rheumatic complaints, as a diaphoretic in agues and viral fevers (reputedly curing yellow fever and smallpox), and as a root poultice against rattlesnake venom. The Eclectics gave fluid extract to prevent smallpox and for inflammatory rheumatism and neuralgia. Western herbalism: delayed menstruation, menopausal support, high blood pressure, and persistent or whooping cough, where it acts as expectorant while slowing the pulse and increasing perspiration.$hr$),

-- ============================================================
-- Black Haw (94)
-- ============================================================
('black-haw', 'summary', $hr$Reliable uterine tonic and antispasmodic, specific for dysmenorrhoea and threatened miscarriage.$hr$),
('black-haw', 'clinical_use', $hr$Reproductive: dysmenorrhoea, especially pain spreading to the lower back and down the legs, or dragging groin pressure with drawing leg pain (with wild yam and cramp bark); threatened miscarriage; heavy periods and uterine congestion; endometriosis (with pelvic circulation herbs, astringents and immune stimulants); morning sickness; in late pregnancy where uterine tone is poor, with fibroids, previous severe cramping or haemorrhage, or after many births; after-pains and post-partum haemorrhage; leg cramps in pregnancy (use in pregnancy under a herbalist's guidance).
Cardiovascular: gestational hypertension with hawthorn and relaxing nervines (used by midwives); hypertension generally.
Respiratory: asthma and spasmodic coughs.
Musculoskeletal: neck and back pain; cream with 5% ginger, or 10 ml tincture at bedtime.
Nervous: stress, mild to moderate headache and temporary migraine relief; possibly ADHD.
Digestive and urinary: cramping pain of bile ducts, gut and urinary tract, with diarrhoea or constipation.
Compared with cramp bark: used almost interchangeably, though some prefer black haw for womb pain.$hr$),
('black-haw', 'energetics', $hr$For tense, congested or irritable tissue; dissipates tension held in muscles, blood vessels and the mind. Coumarins (scopoletin, aesculetin) relax muscle directly; iridoid glucosides act as beta-adrenergic agonists, relaxing the airways in asthma and possibly explaining historical use for nervous conditions.$hr$),
('black-haw', 'traditional_use', $hr$The Ye Iswa (Catawba) of the Carolinas used the pounded bark with flour for dysentery and a root tea for stomach troubles. Enslaved women took cotton seed to end pregnancies, and slave owners forced daily black haw infusions to prevent abortion, prompting Dr Thomas Shennan's 19th-century research. Formerly enslaved people's accounts (1930s) describe black haw with wild cherry, slippery elm and mullein as a tonic for rheumatism, fever and stomach ache. 19th and early 20th-century use on both sides of the Atlantic: preventing miscarriage, after-pains, high blood pressure, menorrhagia and dysmenorrhoea; historically also for eye disease, ulcers, diarrhoea, jaundice, palpitations and epilepsy.$hr$),

-- ============================================================
-- Black Horehound (212)
-- ============================================================
('black-horehound', 'summary', $hr$Bitter antiemetic nervine, specific for nausea of nervous-system origin such as motion sickness, migraine and anxiety; also calming and expectorant.$hr$),
('black-horehound', 'clinical_use', $hr$Digestive: nausea and vomiting from the nervous system rather than the stomach (motion sickness, inner-ear infection, labyrinthitis, migraine, anxiety or panic); nervous loss of appetite and nervous dyspepsia; nausea during and after gastritis; biliousness, bilious colic, sour stomach and belching (with ginger, peppermint, catnip, marshmallow); acts mainly on the upper gut; recommended by many herbalists for morning sickness but caution in pregnancy. Very bitter tea; diluted tincture with ginger or honey is easier.
Nervous: calming without heavy sedation; anxiety (with hawthorn, passionflower and valerian, reducing anxiety without cognitive impairment in trials), mild insomnia, panic attacks, fainting from sympathetic overdrive, hysteria, hypochondria; muscle tension and chronic pain from nervous activation (with cramp bark, skullcap, valerian, Jamaican dogwood); possibly mildly antidepressant.
Reproductive: normalises menstruation, both heavy and absent or scanty; menstrual cramps.
Respiratory: chesty cough and bronchitis; dry, tickly spasmodic cough and asthma (with hyssop, lobelia, mullein, marshmallow).
Skin: wash or poultice for wounds, ulcers, rashes and boils; antibacterial including MRSA in vitro, a possible adjunct to antibiotics.
Other: enema or suppository for intestinal worms.$hr$),
('black-horehound', 'energetics', $hr$Strongly bitter (diterpenes increase bile flow and protect the liver). Phenylpropanoids (verbascoside, forsythoside B, arenarioside) bind benzodiazepine, dopamine and opioid receptors, explaining its sedative action, and are antioxidant and antibacterial (possibly by disrupting bacterial quorum sensing). Emotionally it calms hysteria yet lifts the low energy of depression; indicated in nervous debility, low spirits, convulsions or fainting. Gather as flowering begins in July for highest potency.$hr$),
('black-horehound', 'traditional_use', $hr$Used across Europe and North Africa since the 13th century for animal bites, wounds, ulcers, haemorrhoids, menstrual disorders, toothache, nervousness, stomach upset and flatulence. Hool (1918) called it diuretic, diaphoretic, emmenagogue, expectorant, tonic and nervine, and the most prompt and certain remedy for biliousness (even a chewed leaf); "exceedingly useful" for chronic cough, bronchitis, tuberculosis and asthma; "simply wonderful" for both suppressed and excessive menstruation; and with motherwort for labour pains. Dioscorides applied leaves with salt to dog bites and with honey to foul ulcers. Used for swollen liver and spleen in malaria; stems made lamp wicks and burning leaves repelled insects.$hr$),

-- ============================================================
-- Black Pepper (2498)
-- ============================================================
('black-pepper', 'summary', $hr$Hot, drying, penetrating spice (Sanskrit maricha, the sun) that kindles digestion, clears cold, sticky mucus, moves circulation and boosts absorption of other medicines.$hr$),
('black-pepper', 'clinical_use', $hr$Digestive: low appetite, sluggish digestion, anorexia, colic, flatulence, bloating, borborygmus and abdominal pain from cold and damp; burns ama and expels worms and parasites; stimulates liver and pancreas; piperine increases absorption (malabsorption, and as a bioenhancer of other herbs and drugs).
Respiratory: cold, wet kapha conditions with white, sticky mucus and productive cough (asthma, bronchitis, pneumonia, sore throat); pepper-infused oil or ghee in the nose for blocked sinuses; trikatu (with ginger and long pepper) for lungs with sticky mucus.
Immune: raises temperature and induces sweating; clears ama from lymph in low, chronic kapha fevers; with bitter cooling herbs in intermittent fevers such as malaria.
Circulation: opens microcirculation; stagnant blood in cirrhosis, hepatitis and chronic skin lesions; cold uterine congestion in dysmenorrhoea and amenorrhoea.
Endocrine: chromium-containing; diabetes support; a piperine-containing supplement improved insulin sensitivity.
Urinary and reproductive: increases urine flow; menstrual issues and impotence.
External: essential oil poultice for neuralgic and arthritic pain with cold swelling, to draw boils and abscesses; gargle for sore throat; toothache; oral abscess and tooth decay.$hr$),
('black-pepper', 'energetics', $hr$Powerfully heating, drying, sharp and penetrating; rajasic, so balance with sweet herbs or honey. Suits vata debility and nervous exhaustion and kapha lethargy; a rasayana for the respiratory channel (pranavaha srotas). Increases agni, clears ama, and opens even narrow channels to remove deep-seated kapha, which is why small doses are added to stimulate other herbs. Use when symptoms worsen with cold and damp and improve with heat and dryness.$hr$),
('black-pepper', 'traditional_use', $hr$The "king of spices" in Ayurveda and TCM. Ayurveda: kindles agni, stimulates salivation, clears kapha from tongue and chest, treats anorexia, indigestion, liver dysfunction and colic; a third of trikatu; combined with honey to dry secretions and temper its heat; external pastes and creams since the Charaka Samhita (2nd century BC), powdered for brushing aching teeth, decoction gargles, inhaled in comatose patients, and pepper oil in abhyanga massage.$hr$),

-- ============================================================
-- Black Root / Culver's Root (175)
-- ============================================================
('black-root', 'summary', $hr$Bitter cholagogue root for sluggish liver and chronic constipation; gentle when dried and aged, violently purgative when fresh.$hr$),
('black-root', 'clinical_use', $hr$Digestive: chronic constipation and sluggish digestion; signs include a pale or coated tongue, poor fat tolerance, headaches and nausea; promotes bile flow from the gallbladder, increasing motility and appetite with a dose-dependent laxative effect; strengthens liver and pancreas; congestion of the bile ducts, gallbladder disorders and cholecystitis. Combine with hepatics (dandelion root, barberry) and carminatives (fennel, peppermint, ginger).
Skin and joints: part of eliminative protocols for chronic skin and joint conditions.
Caution: too high a dose can cause diarrhoea and vomiting.$hr$),
('black-root', 'energetics', $hr$Bitter tonic and cholagogue. The dried root, stored long enough and dosed correctly, gently tones the bowel and promotes bile without drastic purging; the fresh root was used deliberately for violent catharsis, which explains conflicting historical accounts.$hr$),
('black-root', 'traditional_use', $hr$The fresh root's emetic and purgative power made it central to Native American purification rituals; the Menomini used it to cleanse after contact with a bereaved person. Believed to cure typhus and bilious fevers partly through sweating. The Seneca and Ojibwa cleaned scrofulous sores with the mashed root, the Cherokee chewed it for colic, and the Meskwaki used it in labour. Dr Culver promoted it to settlers for chronic constipation and liverish conditions (hence Culver's root and Culver's physic). Once in the US Pharmacopoeia.$hr$),

-- ============================================================
-- Black Seed / Nigella (2747)
-- ============================================================
('black-seed', 'summary', $hr$Aromatic seed revered as a panacea across many traditions; used for digestion, respiratory complaints, skin inflammation and milk supply.$hr$),
('black-seed', 'clinical_use', $hr$Digestive: flatulence, bloating, digestive spasm and colic (also as a culinary spice); intestinal worms, with evidence in children (see a herbalist).
Respiratory: expectorant for catarrh; antibacterial, antitussive and bronchodilating in respiratory infections and asthma; bronchitis, coughs and chest congestion.
Skin: the oil topically for acne, eczema and psoriasis; swollen joints.
Reproductive: galactagogue (widely used in India); emmenagogue, so avoid in pregnancy; dysmenorrhoea.
Other Middle Eastern uses: obesity, hypertension, gastrointestinal problems.$hr$),
('black-seed', 'energetics', $hr$Called "Habbatul Barakah" (seed of blessing) and a remedy for all ailments in Islamic and Arabic tradition; mentioned in the Bible and by Hippocrates, Pliny and Dioscorides. Antimicrobial and anti-inflammatory internally and topically; over 150 pharmacological studies.$hr$),
('black-seed', 'traditional_use', $hr$Featured in TCM, Islamic, Arabic, Malay, Unani, African and Ayurvedic medicine; found in archaeological sites in Turkey and Africa and in Tutankhamun's tomb. Dioscorides used it as food and for headaches, catarrh, respiratory complaints, toothache, worms, leprosy and skin eruptions; Avicenna for arthritis. Mentioned in the Mishnah, Talmud and Bible. In India: fevers, milk production, digestive upset, as a purgative and to promote uterine contraction to expel the afterbirth.$hr$),

-- ============================================================
-- Black Walnut (288)
-- ============================================================
('black-walnut', 'summary', $hr$Astringent, aromatic bitter hull and leaf that gradually cleanses the gut and blood; antiparasitic and antifungal inside and out.$hr$),
('black-walnut', 'clinical_use', $hr$Digestive: stimulates appetite and bile flow, eases stagnation; relieves both constipation and diarrhoea; bilious colic (tincture of leaves and green nuts); H. pylori, candida and intestinal worms (tannins and juglone).
Skin: blood-cleansing depurative and alterative for eruptive and infected skin (acne, impetigo, psoriasis, eczema, ringworm, athlete's foot), acting gradually alongside better digestion and elimination; leaf compresses for wounds, burns, boils and inflammation; bath for itchy skin.
Mucosa: anticatarrhal for chronic mucous membrane inflammation such as tonsillitis.
Endocrine: drop doses of tincture for goitre and hypothyroidism; possible pancreatic stimulant and hypoglycaemic.
Cardiovascular: astringent vasotonic (physiomedicalists).
Hair: hull decoction rinse eases scalp inflammation and strengthens hair in alopecia.$hr$),
('black-walnut', 'energetics', $hr$Cooling and drying (evident in the dried, blackened hull), with tonic and relaxant effects on tissue. A defensive plant: juglone suppresses competing plants, its tannin-rich leaves repel insects and its nut case is extremely hard; medicinally it extends that protection, cleansing of toxins, parasites and worms. Fresh hull esters give a sweet citrus scent unlike English walnut.$hr$),
('black-walnut', 'traditional_use', $hr$Meskwaki: wash of charred old bark for snakebite. Delaware: strong tea of young twig bark over two days to clear bile from the intestines, green hull juice for ringworm, leaves strewn against insects. Rafinesque (1830): green rind for tetters and ringworm; vermifuge, diaphoretic, antisyphilitic. Gunn: leaf syrup taken over time for scrofula, acting slowly on the lymphatic system; tincture of green walnuts for bilious colic. Gargle for diphtheria.$hr$),

-- ============================================================
-- Blackberry (156)
-- ============================================================
('blackberry', 'summary', $hr$Strongly astringent, cooling leaf that tones lax, inflamed mucosa of the gut and uterus; antioxidant and antibacterial.$hr$),
('blackberry', 'clinical_use', $hr$Digestive: diarrhoea and dysentery (seek advice if over three days); restores gut lining and reduces inflammation after gastric illness; short-term toning in hyperpermeable gut; haemorrhoids (tea and topical cream up to three times daily); mouth inflammation and abscesses (strong infusion), gum health (chewed or as mouthwash); antibacterial against H. pylori (ulcer prevention), E. coli, S. aureus and others.
Reproductive: mild to moderate period pain and heavy periods; sometimes used instead of raspberry leaf in the final trimester to prepare for and shorten labour.
Urinary: inflamed mucosa after infection.
Respiratory and fluids: phlegmy coughs, oedema and fluid retention.
Metabolic: hypoglycaemic support in diabetes (chromium and zinc may contribute).
Cardiovascular: antioxidant flavonoids, angiogenic and regenerative to capillaries.
Eyes: well-filtered mild infusion for conjunctivitis.$hr$),
('blackberry', 'energetics', $hr$Powerfully astringent, cooling and toning; best for hot, flaccid mucous membranes (fluid retention, puffy eyes, poor digestion) and phlegmatic states with excess secretion. Like other rose-family plants it strengthens mucosa and moderates tension. High tannin, vitamin C and flavonoid content.$hr$),
('blackberry', 'traditional_use', $hr$Eaten about 8,000 years ago and used medicinally soon after the ice age. Hippocrates: stems and leaves in white wine for difficult childbirth and as an astringent wound poultice. Romans used leaf infusions widely. Western European and Native American traditions: heavy and painful menstruation, diarrhoea, washing wounds to stop bleeding; also as diuretic, carminative and antidiabetic, and for cough, fever, haemorrhoids and cystitis.$hr$),

-- ============================================================
-- Bladderwrack (118)
-- ============================================================
('bladderwrack', 'summary', $hr$Cool, salty, iodine-rich seaweed traditionally for iodine-deficient underactive thyroid and goitre, obesity and rheumatic joints; soothing to the upper gut.$hr$),
('bladderwrack', 'clinical_use', $hr$Endocrine: hypothyroidism and goitre from dietary iodine deficiency (now uncommon with iodised salt); can worsen autoimmune hypothyroidism (Hashimoto's), and high iodine may reduce thyroid hormone synthesis, so test first and use under an experienced practitioner, possibly with ashwagandha, guggul and black seed; fucoxanthin supports type 2 diabetes and metabolic syndrome.
Weight and lipids: weight loss via insulin response, fat breakdown and appetite regulation (mixed clinical evidence); inhibits bile acid absorption, lowering cholesterol and triglycerides.
Digestive: alginic acid (as in Gaviscon) soothes indigestion, reflux, GORD, gastritis and peptic ulcer (with marshmallow and licorice); mild appetite suppressant; feeds gut flora.
Musculoskeletal: rheumatoid arthritis and other arthritis, internally and as a compress on painful, swollen joints.
Immune: antiviral against herpes simplex; possible preventive role in lymphoma and breast cancer.$hr$),
('bladderwrack', 'energetics', $hr$Cool and salty; for depletion, sluggishness and damp stagnation, and for people who feel weighed down or out of rhythm with life. Traditionally protective for sailors and a symbol of abundance (kept in a purse or over the door); associated with the moon and Saturn: nourishment, tides, structure and boundaries.$hr$),
('bladderwrack', 'traditional_use', $hr$Dioscorides (1st century CE) recommended it for inflammation and gout. Used in European herbalism for thyroid conditions since the 17th century, after goitre was seen to be rare in coastal seaweed-eating populations. The Eclectics considered it specific for exophthalmic and simple goitre and used it for weight loss; King's American Dispensatory (1898) doubted direct weight loss, crediting diet instead, and proposed an alterative action on elimination and glands, toning muscle and reducing fatty degeneration of the heart (developed further by Felter, 1922).$hr$),

-- ============================================================
-- Blue Cohosh (72)
-- ============================================================
('blue-cohosh', 'summary', $hr$Warm, dry uterine tonic for atonic or congested pelvic conditions and small-joint rheumatism; historically a labour remedy, now practitioner-only in pregnancy because of fetal safety concerns.$hr$),
('blue-cohosh', 'clinical_use', $hr$Reproductive: dysmenorrhoea from poor uterine tone; amenorrhoea, dysmenorrhoea and endometriosis with congestion and cycles over 30 days; pelvic heaviness or fullness with poor venous circulation; cervicitis with congestion; regulating cycles in young women; functional secondary amenorrhoea and luteal dysfunction with high prolactin (with agnus castus and false unicorn) via the hypothalamic feedback loop; possible support for oestrogen deficiency and fertility in older women; pain of endometriosis, fibroids, PCOS and menopause. With false unicorn, motherwort and yarrow for uterine weakness.
Pregnancy and labour: formerly used in drop doses (1-7 drops) in the last weeks to prepare the uterus, for slow-starting labour, rigid os or weak contractions, and to pass the placenta; methylcytisine stimulates contractions; case reports of fetal harm (Wood notes possible effects on the baby's heart) mean qualified supervision only.
Musculoskeletal: spasmodic muscular and rheumatic pain, weak muscles, rheumatism of the small joints of hands and feet; eliminates wastes via sweat and urine.
Respiratory: bronchial spasm in bronchitis, asthma and whooping cough; colds and flu with congestion, chill, aching joints and fever.$hr$),
('blue-cohosh', 'energetics', $hr$Sweet, acrid, bitter and pungent; warm and dry, restorative and decongesting. Both relaxes and stimulates smooth muscle: stimulant for weak, cold tissue, relaxant for tension and constriction. Promotes sweating and dispels wind-cold (cold extremities, aching joints). In TCM terms it activates qi and releases constraint; for nervous deficiency with emotional and physical tension.$hr$),
('blue-cohosh', 'traditional_use', $hr$An important Native American remedy for gynaecological, obstetric and neuromuscular conditions, adopted by the Eclectics and Physiomedicalists. Fyfe recommended it for two or three weeks before labour to coordinate uterine contractions and relieve atonic or irritable false pains. Ellingwood used it in late pregnancy as a tonic to prolong gestation until the uterus reached full tone. Also used with black haw to prevent miscarriage in the last two months, though some sources advise against this.$hr$),

-- ============================================================
-- Boneset (50)
-- ============================================================
('boneset', 'summary', $hr$Bitter diaphoretic for the early stage of flu and fevers with chills, exhaustion and deep, bone-penetrating aches; a short-term acute remedy, not a tonic.$hr$),
('boneset', 'clinical_use', $hr$Fever and flu: influenza and flu-like illness with fever, chills, profound fatigue and deep musculoskeletal aching; hot infusion is most effective for diaphoresis; external tea wash to lower fever; for children with yarrow or elderflower three times daily.
Respiratory: acute bronchitis, nasopharyngeal catarrh, colds, coughs and allergic rhinitis with congested mucosa; mild expectorant.
Immune: polysaccharides and sesquiterpene lactones stimulate phagocytosis and white cell production; anti-inflammatory.
Digestive: small doses relieve indigestion, wind, bloating and spasmodic pain; larger doses are laxative and mildly stimulate the liver, supporting elimination in arthritis, skin conditions and intestinal worms.$hr$),
('boneset', 'energetics', $hr$Bitter, cooling and drying, with an affinity for cold, stagnant, systemically congested states; moves inward and downward to the core rather than acting superficially. Suits heavy, exhausting illness where fever struggles to resolve and pain goes deep; its diaphoretic action encourages movement, circulation and release.$hr$),
('boneset', 'traditional_use', $hr$Indigenous peoples of the eastern woodlands used it extensively for influenza, fevers and severe musculoskeletal pain; the name reflects pain felt "to the bones". Adopted by Eclectic and Physiomedical practice for intermittent fevers (malaria), typhoid and yellow fever (Bartram reported success in outbreaks); in the US Pharmacopoeia 1820-1916 as a stimulant and diaphoretic. Also for muscular rheumatism, dyspepsia and digestive weakness in older people, appetite in convalescence, skin disease and tapeworm.$hr$),

-- ============================================================
-- Brahmi / Bacopa (2381)
-- ============================================================
('brahmi', 'summary', $hr$Cooling Ayurvedic brain tonic and nervine trophorestorative that improves memory and learning, protects the brain and calms stress.$hr$),
('brahmi', 'clinical_use', $hr$Cognitive: memory, learning, recall, concentration and clarity; dementia, Alzheimer's, Parkinson's and ADHD; neuroprotective against oxidative and inflammatory damage of ageing.
Nervous: generalised anxiety, overthinking and nervous debility from stress; insomnia from mental hyperactivity; long-term use for depletion, exhaustion, burnout and post-illness brain fog; convalescence and chronic fatigue.
Endocrine: adaptogen acting on the HPA axis; lowers cortisol.
Cardiovascular: Ayurvedic cardiotonic that strengthens contraction and protects heart tissue; palpitations or arrhythmia from excess pitta or heat.$hr$),
('brahmi', 'energetics', $hr$Cooling, sweet and slightly bitter; clears and nourishes nervous tissue. Calms excess pitta (intensity, irritability, heat, mental agitation) and excess vata (scattered, anxious mind). Sattvic, named for Brahman (universal consciousness), promoting love, harmony and spiritual purpose. Bacosides (steroidal saponins) enhance synaptic function and serotonin.$hr$),
('brahmi', 'traditional_use', $hr$Recorded in Indian texts from the 6th century to promote intellect and treat mental disorders, epilepsy (apasmara), mania and hysteria (unmada); enhances sadhaka pitta and consciousness; for exhaustion, stress and debility with vata aggravation; specific for deficient majja dhatu. Formulations include Brahmi Ghrita, Brahmi Rasayana, Saraswatarishta and Saraswat Churna for epilepsy and cognition; also diarrhoea, blood purification and urinary problems.$hr$),

-- ============================================================
-- Bugleweed (133)
-- ============================================================
('bugleweed', 'summary', $hr$Cooling, calming thyroid-specific herb for the rapid, tumultuous pulse, palpitations, anxiety and insomnia of an overactive thyroid or nervous heart.$hr$),
('bugleweed', 'clinical_use', $hr$Endocrine: organ-specific for the thyroid; hyperthyroidism and Graves' disease (studies since the 1950s), reducing rapid heart rate, thin wiry pulse, palpitations and raised temperature; reduced cardiac hypertrophy and beta-receptor density comparably to a beta-blocker; with hawthorn, motherwort and lemon balm. Serious conditions: use under qualified guidance.
Cardiovascular: nervous tachycardia, palpitations, angina and stress-related chest pain; rapid, wild, wiry or irregular tumultuous pulse; cardiotonic (stronger, slower beat) for cardiac or venous insufficiency, congestive heart failure and cardiac oedema; stress-raised blood pressure.
Nervous: anxiety, irritability, hypervigilance, sensitivity and insomnia.
Respiratory: a "nervine for the lungs"; dry irritating cough (especially with fast pulse and fever), chronic bronchitis, bronchial spasm, chronic or mild asthma (with elecampane); lingering cough after a cold.
Other: calming bitter for indigestion or reflux chest pain; diaphoretic for fever; may enhance some antibiotics against resistant bacteria.$hr$),
('bugleweed', 'energetics', $hr$Brings calm equanimity to anxiety and hypervigilance, cooling excess heat and encouraging rest. Gypsywort (Lycopus europaeus, Europe) and bugleweed (L. virginicus, North America) are used interchangeably. Homeopathic picture: restless and pale, repelled by food, worse lying on the right side, with a "horrible tumultuous sensation in the cardiac region". Folklore: protection from evil spirits and witchcraft.$hr$),
('bugleweed', 'traditional_use', $hr$The Eclectics used it for "vascular excitement, with rapid, tumultuous action of the heart but lacking power", any fast pulse, and "wakefulness and morbid vigilance" with overactive circulation, a picture matching hyperthyroidism. Ellingwood: functional or organic heart disease with irritability, irregularity, breathlessness and cardiac oppression, pericarditis and endocarditis; like digitalis in slowing the pulse but without cumulative effects (also noted by Rafinesque, 1828).$hr$),

-- ============================================================
-- Burdock (22)
-- ============================================================
('burdock', 'summary', $hr$Classic depurative root for chronic inflammatory skin conditions such as eczema and psoriasis, working through liver, kidneys, bowel and lymph; start low and combine with eliminatives.$hr$),
('burdock', 'clinical_use', $hr$Skin: one of the most effective remedies for psoriasis, eczema, dermatitis and other inflammatory skin conditions; specific for seborrhoeic conditions; can temporarily aggravate skin, so titrate from a low dose and combine with artichoke, dandelion root, yellow dock or cleavers. Leaves, seeds and root used externally as soothing, mucilaginous skin tonics.
Immune and lymph: mild diaphoretic that moves lymph, supporting infection response and fluid balance.
Digestive: gentle bitter (with dandelion) for appetite and digestion, including in recovery and anorexia nervosa; inulin and fibre ease constipation.
Urinary: diuretic for minor UTI and fluid retention.
Endocrine: improves insulin sensitivity and fasting glucose in insulin resistance, diabetes and metabolic syndrome.
Musculoskeletal: reduces inflammatory markers and oxidative stress in osteoarthritis, gout and rheumatoid arthritis.
EMA traditional uses: diuresis in minor UTI, temporary loss of appetite, seborrhoeic skin.$hr$),
('burdock', 'energetics', $hr$A powerful eliminative "blood purifier" thought to draw toxins from the tissues into circulation, hence the need to pair it with eliminatory herbs to avoid overwhelming clearance. Culpeper: leaves cooling and moderately drying, good for old ulcers and sores. TCM seed (niu bang zi): cool, acrid, releases the exterior; wind-heat colds with fever and sore, red, swollen throat; toxic heat in skin (red swellings, eczema, febrile rashes, mumps, carbuncles), venting early measles rash; moistens the intestines in wind-heat constipation. The root is mainly a food in Japan.$hr$),
('burdock', 'traditional_use', $hr$A classic European blood cleanser; the seeds were favoured by European settlers in North America. TCM records it from around 500 CE; the root for congestion, toxicity and more recently diabetes, the seeds for septic conditions, boils, abscesses and throat inflammation, as cooling diaphoretics and as a diuretic for dropsy. One of the four herbs in Essiac (with sheep sorrel, slippery elm and rhubarb root), promoted by Canadian nurse Rene Caisse as a cancer remedy.$hr$),

-- ============================================================
-- Cacao (2749)
-- ============================================================
('cacao', 'summary', $hr$Sacred Mesoamerican "food of the gods": a mood-lifting, gently stimulating nervine and cardioprotective vasodilator.$hr$),
('cacao', 'clinical_use', $hr$Nervous: mood enhancer and antidepressant (theobromine, tryptophan to serotonin, phenethylamine for endorphins and dopamine, anandamide); low mood and PMS; fatigue and brain fog; alertness, memory and focus (small caffeine content); neuroprotective against Alzheimer's and cognitive decline; magnesium for nerve and muscle relaxation.
Cardiovascular: flavonoids raise nitric oxide, relaxing vessels and lowering systolic and diastolic pressure; lowers LDL and triglycerides; prevents atherosclerosis; improves cerebral blood flow.
Metabolic: improves insulin sensitivity and fat metabolism.
Reproductive: aphrodisiac; supports arousal, libido and sexual function.
Skin: cocoa butter for dry, cracked or inflamed skin, and as a base for pessaries and suppositories.$hr$),
('cacao', 'energetics', $hr$Bitter, cooling and drying; lifts the spirits and energises the depleted. Theobromine (from Theobroma, "food of the gods") is mildly stimulating and mood-enhancing; anandamide is the "bliss molecule". Called a "heart opener" in ceremony, for its effects on mood and pleasure as well as on the vessels of the heart.$hr$),
('cacao', 'traditional_use', $hr$Used in Mesoamerica since at least 1000 BCE: at Olmec San Lorenzo in sacrificial rituals, by the Maya for fertility, regeneration and communication with the divine, and in rites of birth, death and marriage. Olmec, Maya, Zapotec, Mixtec, Toltec and Aztec peoples drank it for nervous exhaustion, digestive dysfunction and emaciation. The Florentine Codex lists over 100 uses (fever, heart conditions); the Badianus Codex the flowers for fatigue. Beans were Aztec currency. Brought to Spain around 1527 and to Britain in 1657 as an aristocratic stimulant.$hr$),

-- ============================================================
-- California Poppy (128)
-- ============================================================
('california-poppy', 'summary', $hr$Cooling, relaxing, non-addictive nervine: anxiolytic at low doses, sedative and analgesic at higher doses; safe for children.$hr$),
('california-poppy', 'clinical_use', $hr$Nervous: nervous tension, acute anxiety and panic attacks, "tired and wired" exhaustion and burnout, depression; quietens repetitive thoughts that prevent sleep; insomnia and restlessness (with passionflower for rumination and hyperactivity, with hops and valerian for sleeplessness); migraine and headache.
Pain: minor aches and nerve pain (neuralgia, neuropathy, sciatica, shingles) internally and topically; pain that disturbs sleep; with corydalis for stronger analgesia; overworked muscles (strong tea plus Epsom salt bath).
Digestive and urinary: spasm in IBS and colic; bedwetting.
Cardiovascular: stress showing as fast heart rate, mild chest pain and palpitations (with hawthorn); antihypertensive.
Children: colic, restlessness, pain, over-excitability and sleep.$hr$),
('california-poppy', 'energetics', $hr$Cooling and relaxing, the antidote to a hot, wired, hyperactive nervous system; calming and centring. Affinity with the emotional heart, harmonising the mind to bring calm when stress shows up in the cardiovascular system.$hr$),
('california-poppy', 'traditional_use', $hr$Native Californians ate the whole plant as a vegetable and used it medicinally for adults and children. Mendocino: root on aching teeth, for stomach ache, and as a wash for headache. Costanoan: flower decoction for sleep and rubbed into hair against lice. Chumash: seed pod poultice to stop lactation.$hr$),

-- ============================================================
-- Cannabis (2601)
-- ============================================================
('cannabis', 'summary', $hr$Acts directly on the endocannabinoid system, with modern use for pain, sleep, anxiety, epilepsy, Parkinson's tremor and cancer support.$hr$),
('cannabis', 'clinical_use', $hr$Pain: favoured over morphine by some cancer patients for its safety profile, preserved coherence and improved appetite.
Sleep: hypnotic effect for insomnia.
Anxiety: used commonly, but its biphasic effect can worsen anxiety at the wrong dose.
Neurological: Parkinson's disease (THC acts on the basal ganglia, reducing tremor); epilepsy.
Other: mental health conditions, inflammation and cancer.
Practice: debated among practitioners because of its legal history and side effects; UK medical cannabis clinics treat pain and insomnia.$hr$),
('cannabis', 'energetics', $hr$The endocannabinoid system, discovered in 1992, acts as a homeostatic regulator across the nervous and immune systems; cannabis binds its receptors directly, explaining its wide range of effects.$hr$),
('cannabis', 'traditional_use', $hr$Used across cultures for about 8,000 years. Solid evidence of use in India from around the 10th century AD (Meulenbeld). One of the 50 fundamental herbs of Chinese medicine, used for over 100 ailments including gout and rheumatism. Cited by Galen and Dioscorides in ancient Greece.$hr$),

-- ============================================================
-- Cardamom (127)
-- ============================================================
('cardamom', 'summary', $hr$Aromatic, antispasmodic seed that strengthens weak digestion, calms acidity and clears mucus from gut and lungs.$hr$),
('cardamom', 'clinical_use', $hr$Digestive: weak digestion with borborygmus, bloating, flatulence, colic, intestinal pain and indigestion; stimulates digestive enzymes and agni, improving absorption; balances excess acidity; nausea, vomiting, morning sickness and burping; relaxes intestinal spasm.
Respiratory: coughs with excess mucus, wheezing asthma, sore throat; freshens breath.
Urinary: painful, burning urination.
Formulation: an aromatic "channel opener" that helps other herbs absorb and reach their target.$hr$),
('cardamom', 'energetics', $hr$Pungent and sweet. HR describes its essential oils as warming, yet also classes it as cool and dry, acting on plasma and blood, with a supportive post-digestive effect. High in sattva and prana in Ayurveda, regulating vital energy in the gut; drying for mucus excess in the digestive and respiratory tracts; tonic to mucous membranes of gut, lungs and urinary tract.$hr$),
('cardamom', 'traditional_use', $hr$Used in ancient Egypt as a medicine, breath freshener and tooth cleaner, and in mummification oils. Early records in Sumer and Ayurvedic texts for infection and digestion. Dioscorides and Hippocrates described it as a digestive aid. Known as the queen of spices; said to have reached Scandinavia with the Vikings.$hr$),

-- ============================================================
-- Catnip (136)
-- ============================================================
('catnip', 'summary', $hr$Gentle aromatic diaphoretic and carminative: the classic children's remedy for fever, colds and colic, calming as it cools.$hr$),
('catnip', 'clinical_use', $hr$Fever and colds: hot tea induces sweating and cools an overheated body, especially fever with chills; calms a restless feverish child toward sleep; eases nasal congestion; with yarrow, elderflower and boneset for colds.
Digestive: painful wind, spasm and colic (especially in children); flatulence and indigestion; tannins help IBS with loose stools and diarrhoea.
Nervous: excitability, insomnia, palpitations and nervous indigestion (with chamomile and lemon balm).
Skin: poultice of crushed fresh leaves for cuts, wounds and bruises; ointment for haemorrhoids.
Other: essential oil studied as an antibacterial, antifungal and mosquito repellent; growing it offers sensory, mood-soothing benefits.$hr$),
('catnip', 'energetics', $hr$Aromatic, relaxing and decongesting, mainly a fever remedy; smooth muscle relaxant from its volatile oils; brings warmth and comfort to cold aches and cramps when taken hot. Some sources called it stimulating; Grieve records that chewing the root (no longer used) made gentle people fierce and quarrelsome.$hr$),
('catnip', 'traditional_use', $hr$Used for coughs, sore throats, fevers, headaches, pneumonia, diarrhoea, asthma, bronchitis, toothache, nervousness, colic and wound healing. A hot infusion to promote sweating, especially with chills. Before Chinese tea arrived, catnip tea was a daily drink in Britain.$hr$),

-- ============================================================
-- Cat's Claw (2646)
-- ============================================================
('cats-claw', 'summary', $hr$Esteemed Amazonian anti-inflammatory and immune modulator (una de gato) for arthritis, inflammatory gut conditions, infections and wound healing.$hr$),
('cats-claw', 'clinical_use', $hr$Musculoskeletal: osteoarthritis and rheumatoid arthritis; alkaloids inhibit pro-inflammatory cytokines, reducing pain.
Digestive: protects the gut lining in diverticulitis, colitis, gastritis, stomach ulcers, leaky gut and IBD.
Immune: raises white cells and modulates inflammation; chronic viral infection, autoimmune and inflammatory disease; improved DNA repair and white cell function in chemotherapy-induced immunodeficiency; adjunct in HIV and cancer (used in Peru and Europe since the 1990s; slows several cancer cell lines in vitro); Lyme disease and Babesia.
Cardiovascular: hypotensive and diuretic; inhibits platelet aggregation (oxindole alkaloids, hirsutine).
Endocrine: improves insulin sensitivity, fasting insulin and glucose.
Nervous: proanthocyanidins reduce beta-amyloid plaques and tau tangles, improving memory; neuroinflammation.
Respiratory: whooping cough and asthma.
Urinary: supports kidney function; UTI.
Skin: wounds, gum infections, small cuts, abrasions and acne.
Reproductive: menstrual irregularity and pain; traditional contraceptive.$hr$),
('cats-claw', 'energetics', $hr$Used by the Incas for physical and spiritual ailments; among the Ashaninka its ceremonial use is reserved for priests, to connect the physical and spiritual. Traditional hot-water bark extracts contain little oxindole alkaloid yet remain highly therapeutic, so its action is not explained by those alkaloids alone.$hr$),
('cats-claw', 'traditional_use', $hr$Used by Aguaruna, Ashaninka, Cashibo, Conibo and Shipibo peoples for at least 2,000 years: asthma, abscesses, fever, urinary inflammation and kidney cleansing, arthritis, rheumatism, bone pain, deep wounds, gastric ulcers, cancer, diabetes, recovery after childbirth, cirrhosis, haemorrhage, menstrual irregularity, and "normalising the body" (akin to an adaptogen); large doses as a long-acting female contraceptive. One of the most used Peruvian remedies for tumours, prescribed in hospitals. The vine's water is drunk for strength and revitalisation. Traditionally taken within la dieta, a retreat with dietary, social and behavioural restrictions.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('black-cohosh', 25), ('black-haw', 94), ('black-horehound', 212), ('black-pepper', 2498), ('black-root', 175),
  ('black-seed', 2747), ('black-walnut', 288), ('blackberry', 156), ('bladderwrack', 118), ('blue-cohosh', 72),
  ('boneset', 50), ('brahmi', 2381), ('bugleweed', 133), ('burdock', 22), ('cacao', 2749),
  ('california-poppy', 128), ('cannabis', 2601), ('cardamom', 127), ('catnip', 136), ('cats-claw', 2646)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
