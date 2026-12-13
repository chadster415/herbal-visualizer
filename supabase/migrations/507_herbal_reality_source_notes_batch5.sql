-- 507: Herbal Reality monographs -> Clinical References, batch 5 (20 HR monographs, Cramp bark to Garlic)
--
-- Same format as 503-506: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Multi-row match written once: dandelion -> 122 (root), 1648 (leaf)
-- HR data quirks (Latin names omitted): fu-ling calls ren shen "ginseng (Eleutherococcus senticosus)";
--   forsythia labels wild chrysanthemum as C. x morifolium (wild chrysanthemum is C. indicum).
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Cramp Bark (93)
-- ============================================================
('cramp-bark', 'summary', $hr$Acrid relaxant and antispasmodic for smooth and skeletal muscle tension: menstrual cramps, threatened miscarriage, back and neck spasm, and stress-driven tension.$hr$),
('cramp-bark', 'clinical_use', $hr$Reproductive: dysmenorrhoea and endometriosis; threatened miscarriage from uterine cramping (acute dosing such as 2-3 ml every 15 minutes over 2-3 hours, under a herbalist).
Urinary: relaxes the ureter to help pass stones; bedwetting in children.
Musculoskeletal: muscle cramps and tension; nerve pain from muscle spasm ("trapped nerve"); neck and shoulder tension with headache rising from the nape; lower back and gluteal tension radiating into the thighs.
Nervous: balances the autonomic nervous system (parasympathomimetic and sympatholytic); anxiety or panic with chest tightness (investigate unexplained chest tightness); contains valeric acid.
Digestive: colic, IBS, constipation, diverticular disease, gallstone disease and peptic ulcer; tannins and proanthocyanidins protect the gut lining.
Cardiovascular: angina, intermittent claudication, high blood pressure and arteritis (with yarrow, hawthorn or motherwort).
Respiratory: bronchial spasm in post-viral cough, whooping cough and asthma (with marshmallow or mullein; not a sole asthma treatment); hiccups.$hr$),
('cramp-bark', 'energetics', $hr$Acrid relaxant for constricted, spasmodic tissue anywhere in the body, whether from emotional or physical causes. Suits people left tense and over-reactive after trauma or prolonged stress, with gut spasm, tense breathing, palpitations and a "highly strung" feeling. Viburnin, scopoletin and aesculetin relax uterine muscle; proanthocyanidins raise nitric oxide and are strongly antioxidant.$hr$),
('cramp-bark', 'traditional_use', $hr$Long used as a spasmolytic in pregnancy, especially for threatened miscarriage; esteemed in Russian and Ukrainian folklore. Meskwaki: menstrual cramps, arthritis and back pain. Penobscot: swollen glands and gout. Iroquois: uterine prolapse after childbirth. Listed in the US Pharmacopoeia (1894-1916) and National Formulary (1916-1960) as a sedative and antispasmodic.$hr$),

-- ============================================================
-- English Daisy (191)
-- ============================================================
('daisy', 'summary', $hr$Cheerful wound and bruise herb, a non-toxic, sustainable "poor man's arnica", that also loosens stuck phlegm and supports joints and lymph.$hr$),
('daisy', 'clinical_use', $hr$Skin and injury: bruises from blows, injuries and sprains (saponins break down pooled blood for lymphatic clearance); fresh wounds, ulcers and abscesses; promotes collagen and reduces scarring (similar to calendula); varicose veins, haemorrhoids, cuts, burns and inflamed skin; oil, balm, compress or wash; root decoction for eczema; leaf infusion as insect repellent; eye wash for inflamed eyes.
Respiratory: stimulating expectorant (via vagal reflex from the gut) for thick, stuck mucus and unproductive cough; not for dry, spasmodic cough; mouthwash for sore throat, chewed leaves for mouth ulcers.
Musculoskeletal: mild diuretic and anti-inflammatory for arthritis, gout and rheumatism; balm with arnica, chilli, rosemary and peppermint.
Immune: supports lymphatic clearance; antiproliferative in lab studies only.
Food: edible flowers in salads; vinegar or honey extracts.$hr$),
('daisy', 'energetics', $hr$Cooling and drying for hot, painful bruises, ulcers, swellings and burns; astringent. Saponins stimulate phagocytes and act as a gentle irritant expectorant and diuretic; external use avoids their blood-damaging effect. As a flower remedy: eases compulsive patterns, OCD, melancholy and worry; restores playfulness and the inner child; like the daisy that springs back after being trodden on, it helps us bounce back from emotional bruising.$hr$),
('daisy', 'traditional_use', $hr$Featured in Gerard, Parkinson, Culpeper and Grieve, drawing on British folk tradition, but absent from Eclectic texts and official monographs. Gerard: crushed with butter (and mallows) for joint pain and gout; "bruise-wort" for bruises and swellings. Parkinson: seldom left out of wound drinks and salves; the ointment "doth wonderfully help all wounds that have inflammations". Culpeper: for wounds inwardly or outwardly, mouth and genital ulcers, sciatica and gout (with agrimony), and to cool the liver. Juice-soaked bandages for battlefield wounds. Hill (1812): root decoction for scurvy, leaf infusion for hectic fevers. Early 1900s: venous congestion, deep tissue injury after surgery, sprains, muscle soreness and gout, comparable to arnica and witch hazel. Called bairnwort, the child's flower.$hr$),

-- ============================================================
-- Damiana (144)
-- ============================================================
('damiana', 'summary', $hr$Warming, aromatic, mood-lifting nervine and pelvic tonic: for low mood, nervous exhaustion and anxiety, and a long-standing aphrodisiac for men and women.$hr$),
('damiana', 'clinical_use', $hr$Nervous: mild anxiety and low mood, depression, PMS with mood swings, stress, nervous tension, exhaustion, fatigue and malaise; nervine trophorestorative (with ashwagandha, astragalus, oat straw, vervain, passionflower or skullcap); less suited to hyperactive, excitable anxiety; apigenin is anxiolytic and analgesic.
Reproductive: aphrodisiac and sexual tonic, increasing pelvic circulation, libido and stamina; male impotence, premature ejaculation, spermatorrhoea, prostate complaints and sexual inadequacy with psychological causes (with saw palmetto or goji); menopause including vaginal dryness; pelvic stagnation, delayed menstruation and uterine cramps.
Urinary: mild diuretic and mucous membrane tonic during recovery from UTI or bladder irritation.
Other: decongestant for catarrh, headaches and migraine; mild laxative and appetite enhancer.$hr$),
('damiana', 'energetics', $hr$Warming and pungent with high volatile oil content; a diffusive circulatory tonic for the pelvis and a mucous membrane restorative for reproductive, urinary and digestive organs. Harmonises the autonomic nervous system while gently stimulating the central nervous system, so it is both uplifting and calming; best for depressed, debilitated, deficient or atrophic states.$hr$),
('damiana', 'traditional_use', $hr$Used by the Aztecs and Maya for impotence, to increase sexual desire in men and women and to stimulate the nerves; the Maya used it for giddiness and loss of balance. In Central America the leaves were brewed into a honey-sweetened love potion, and also added to liquor or smoked to ease anxiety.$hr$),

-- ============================================================
-- Dandelion (122 root, 1648 leaf)
-- ============================================================
('dandelion', 'summary', $hr$Gentle, beginner-friendly bitter that improves liver, bile and kidney function, helping chronic skin conditions, arthritis, fluid retention and sluggish digestion.$hr$),
('dandelion', 'clinical_use', $hr$Liver and gallbladder (root): one of the safest choleretics; fat and alcohol intolerance, digestive congestion, dyspepsia, NAFLD and metabolic syndrome, constipation; gallstones and cholecystitis (with artichoke, after ruling out obstruction); jaundice from hepatitis.
Digestive: gentle bitter for appetite and digestion, a first step before stronger bitters (andrographis, gentian, wormwood); suits poor appetite with heat, a yellow-coated tongue or intolerance of rich food.
Skin: eczema and chronic skin conditions rooted in poor liver and kidney elimination or sluggish bowels.
Musculoskeletal: osteoarthritis and gout, aiding elimination of acid wastes (with celery seed, nettle and birch).
Urinary (leaf especially): diuretic for fluid retention, oedema, premenstrual bloating and high blood pressure (needs fairly high doses); flushes the urinary tract; dilutes bile and urine to discourage stones.
Root for liver and leaf for kidneys, though both overlap.$hr$),
('dandelion', 'energetics', $hr$Bitter, cooling and drying; a cornerstone of herbal practice and a general detox component. Parkinson: its bitterness "doth more open and clense", relieving obstructions of liver, gall and spleen, and it "wonderfully openeth the uritorie parts". In TCM (pu gong ying) cooling and cleansing for damp-heat, toxic, inflamed and chronically infected conditions.$hr$),
('dandelion', 'traditional_use', $hr$Taraxacum may derive from Greek for "inflammation" and "curative". Arabian physicians (10th-11th centuries) used it for liver and spleen; Fuchs (1543) for gout, diarrhoea, spleen and liver complaints. Native North Americans used root and herb for kidney disease, dyspepsia and heartburn; folk medicine as a blood purifier, mild laxative and for arthritis, rheumatism and eczema. TCM: hepatitis, upper respiratory infection, bronchitis and pneumonia, and (unlike Europe) to stimulate lactation.$hr$),

-- ============================================================
-- Dang Gui / Dong Quai (1009)
-- ============================================================
('dang-gui', 'summary', $hr$TCM's chief Blood tonic, "women's ginseng": warming, nourishing and invigorating for menstrual and gynaecological problems rooted in Blood deficiency, stasis or cold.$hr$),
('dang-gui', 'clinical_use', $hr$Blood deficiency: pallor, dizziness, fatigue, dry skin, blurred vision, palpitations, tinnitus, thin pulse and pale tongue, with or without anaemia.
Menstrual: the primary herb for most abnormal menstruation: absent, light or late periods (deficiency or cold), painful periods with dark clots (stasis), irregular cycles; pain, headaches, body aches and dizziness after periods (deficiency) or before them with breast distension (stagnation).
Gynaecological: endometriosis, pelvic inflammatory disease, PCOS, polyps and fibroids.
Fertility: Blood deficiency affecting the endometrium (Gui Shao Di Huang Tang for amenorrhoea-related infertility).
Pregnancy: long Chinese use at reduced dose as dry-fried dang gui for fatigue, abdominal pain, constipation and recurrent miscarriage from Blood deficiency; Western sources often discourage it.
Post-partum: abdominal pain, lochia problems, constipation, fever, joint pain, dizziness and poor lactation; eaten in broths during the "golden month".
Menopause: hot flushes, restlessness, insomnia, high blood pressure and abdominal pain from stasis.
Pain: fixed, stabbing pain worse for pressure and cold, better for warmth; trauma; wind-damp joint pain with Blood deficiency.
Digestive: dry constipation in the elderly and post-partum.
Skin: slow-healing sores and abscesses; dry, itchy skin from Blood deficiency (Yang Xue Run Fu Yin); chilblains and purpura from cold (Dang Gui Si Ni Tang).$hr$),
('dang-gui', 'energetics', $hr$Sweet, acrid, bitter and warm; nourishes, invigorates and harmonises Blood, dispels cold, enters Heart, Liver and Spleen. Name means "state of return". Processing changes it: dry-fried is warmer and gentler (for pregnancy), wine- or vinegar-fried invigorates Blood more, charred stops bleeding. Root head tonifies most, tail invigorates most and directs Blood to the extremities. Ferulic acid and Z-ligustilide are quality markers. Not the same as Western angelica (A. archangelica); Japanese A. acutiloba may be even more tonifying.$hr$),
('dang-gui', 'traditional_use', $hr$Recorded nearly 2,000 years ago in the Shen Nong Ben Cao Jing. A culinary herb in Chinese broths and congees for mothers during the post-partum "golden month", after menstruation and for the frail and elderly, the softened root eaten with rice. One of the few TCM herbs made into a medicinal wine on its own, as alcohol releases its volatile oils and enhances its Blood-moving and pain-relieving effects.$hr$),

-- ============================================================
-- Devil's Claw (80)
-- ============================================================
('devils-claw', 'summary', $hr$Gentle, well-tolerated anti-inflammatory for chronic low back pain and osteoarthritis, needing high doses over at least a month.$hr$),
('devils-claw', 'clinical_use', $hr$Musculoskeletal: chronic low back pain and osteoarthritis, used as a herbal alternative to anti-inflammatory drugs; over 3 g daily for at least one to two months; more effective for moderate than severe problems.
Digestive: its bitterness and indigenous digestive use may merit more exploration.$hr$),
('devils-claw', 'energetics', $hr$Bitter. Acts differently from aspirin-type or steroidal anti-inflammatories and has no reported stomach upset; best seen as a gentle but potentially effective aid for persistent aches and pains.$hr$),
('devils-claw', 'traditional_use', $hr$The San and Khoi peoples of southern Africa, and later Bantu speakers, used the root tuber for joint and muscle pain, digestive problems, headaches and fever, and externally for skin inflammation, wounds, ulcers, boils and pain.$hr$),

-- ============================================================
-- Dill (64)
-- ============================================================
('dill', 'summary', $hr$Gentle, cooling carminative and antispasmodic seed for wind, colic and nervous stomach, and a galactagogue; suits babies, elders and sensitive people.$hr$),
('dill', 'clinical_use', $hr$Digestive: wind, bloating, cramping, colic, post-meal discomfort, nausea, constipation and diarrhoea; sluggish or nervous digestion (with fennel or chamomile); infant colic (dill water); reduced post-caesarean gas in trials; discourages unwanted fermentation; vermifuge in India.
Nervous: mild nervine for stress-related digestive upset, irritability and poor sleep; hiccups and tension headaches.
Respiratory: harsh, dry cough and mild asthma.
Reproductive: painful periods; emmenagogue; supports lactation (with fennel, aniseed, fenugreek), easing infant colic through breast milk.
Musculoskeletal: abdominal cramps and muscle tightness; infused oil or liniment for sprains, bruises and arthritis.
Urinary: mild diuretic.
Immune: antibacterial and antifungal, including against Candida.$hr$),
('dill', 'energetics', $hr$Cooling and dispersing; moves stuck energy and stagnation in the gut, yet its aromatic nature brings circulation to cold, tense tissue. Soft and calming, easing tension so things move along. Ayurveda (shatapushpa): warming, digestive and diuretic, for vata imbalance.$hr$),
('dill', 'traditional_use', $hr$Seeds found in Egyptian tombs. Dioscorides described it as warming and useful for indigestion, hiccups and intestinal pain; Romans also applied it in oils and poultices for swelling. A medieval European home remedy for flatulence, colic and cramping in children (dill water for infants) and a protective charm. Ayurveda used it for digestion, abdominal pain, nervous disturbance, lactation and post-partum recovery.$hr$),

-- ============================================================
-- Elderberry (1651)
-- ============================================================
('elderberry', 'summary', $hr$Antioxidant-rich berry syrup for preventing and shortening colds and flu; a family first-aid staple.$hr$),
('elderberry', 'clinical_use', $hr$Immune: preventive through autumn and winter and at the first sign of infection; neutralises flu neuraminidase (10 strains), inhibits viral replication and haemagglutination; shortened colds by up to two days in a trial; immunomodulating for both excess and deficient immunity.
Respiratory: expectorant for acute and chronic mucus congestion; coats and soothes sore throats and irritating coughs.
Cardiovascular: anthocyanins support endothelial function and vascular tone.
Skin and tissue: vitamin C supports wound healing; astringent and toning to skin and capillaries.
Use: honey or sugar syrup, appealing to children and safe for all the family.$hr$),
('elderberry', 'energetics', $hr$Gently warming and drying; cleanses mucous membranes, especially of the airways and skin. Ayurveda: reduces pitta and clears excess kapha. Wood's indications: reddish, rough, dry, mottled or blue-tinged complexion, or a blue tinge to tongue, eyes and mouth in fever, reflecting sluggish circulation or stagnant phlegm.$hr$),
('elderberry', 'traditional_use', $hr$The elder carries rich folklore: protection from evil and witchcraft (branches placed in graves), a symbol of grief (Shakespeare's Cymbeline; said to be the wood of the cross), and in Scandinavia home to a dryad who haunts anyone who fells it. Almost every part of the tree has been used for medicines and drinks; today it is known for warding off colds and flu.$hr$),

-- ============================================================
-- Elderflower (57)
-- ============================================================
('elderflower', 'summary', $hr$Anti-catarrhal, diaphoretic flower for colds, flu and fevers, sinus congestion and hay fever; safe for the whole family.$hr$),
('elderflower', 'clinical_use', $hr$Respiratory: common cold and flu, especially early; catarrhal inflammation of the upper airways (sinusitis, tonsillitis, hay fever with itchy eyes and sneezing); inner-ear congestion; children prone to constant coughs, colds and runny noses (also review diet).
Fever: hot infusion supports a healthy fever and sweating (with peppermint and yarrow); seek medical help if the cause is unclear or symptoms persist.
Skin: diaphoretic that clears pores; infusion, lotion or distilled water improves complexion and blemishes; eye and skin inflammation.
Circulation: peripheral vasodilator for cold extremities; oedema and congestive conditions.
Sleep: gently relaxing for nightmares and disturbed sleep in adults and children.$hr$),
('elderflower', 'energetics', $hr$Called hot and dry in Western terms, yet cooling in effect when drunk hot to induce sweating; Ayurveda: bitter, pungent and cooling, reducing kapha and pitta. Most agree its overall effect is cooling.$hr$),
('elderflower', 'traditional_use', $hr$Grieve: inflammatory lung disease including pleurisy, and eruptive fevers such as measles and scarlet fever; as a lotion or distilled water to tone the skin and clear blemishes. Long listed in the British Herbal Pharmacopoeia for colds and flu, especially early; also for inflamed eyes and skin.$hr$),

-- ============================================================
-- Elecampane (54)
-- ============================================================
('elecampane', 'summary', $hr$Warming aromatic bitter root and lung tonic: expectorant, bronchial antispasmodic and antimicrobial for deep, phlegmy and long-standing coughs.$hr$),
('elecampane', 'clinical_use', $hr$Respiratory: lung infections needing expectoration plus antimicrobial action; phlegmy coughs with thick mucus (with white horehound for bronchial catarrh); asthma, emphysema, bronchitis, whooping cough, pleurisy and tuberculosis; "old coughs" and advanced lung disease such as bronchiectasis and pneumoconiosis.
Digestive: weak digestion with low digestive fire, poor appetite, fat intolerance, bloating, wind and foggy head; stimulates secretions and peristalsis; intestinal worms (with wormwood and pumpkin seed).
Fatigue: chronic fatigue and convalescence, for its warming tonic effect.$hr$),
('elecampane', 'energetics', $hr$Warming aromatic bitter; a tonic for the lungs and for a depleted system, kindling low agni.$hr$),
('elecampane', 'traditional_use', $hr$Used in Western, Ayurvedic and Chinese medicine. Gerard: good for an old cough and for those who cannot breathe freely unless they hold their necks upright, given as a linctus; it "voids out thick clammy humors, which stick in the chest and lungs". Root decoction or tincture as a lung tonic and for intestinal worms.$hr$),

-- ============================================================
-- Eucalyptus (101)
-- ============================================================
('eucalyptus', 'summary', $hr$Warm, dry, strongly antiseptic volatile-oil herb, used mostly as inhalant or external oil, for respiratory congestion and infection, wounds and aching muscles.$hr$),
('eucalyptus', 'clinical_use', $hr$Respiratory: broad antibacterial and antiviral (S. pneumoniae, S. aureus, H. influenzae) for colds, flu, sinusitis, otitis media, bronchitis and pneumonia, with multi-constituent action that resists antimicrobial resistance; steam inhalation, diffuser or chest balm to loosen mucus and open airways (with peppermint); internally as tincture or infusion in asthma, acute and chronic bronchitis and COPD; damp coughs, lingering chest infection, catarrh; with echinacea, astragalus, elderberry and rosehip in cold season; promotes sweating to resolve fevers (chickenpox, measles).
Mouth and throat: infusion or tincture as gargle, spray or rinse for sore throat, gum and tooth infections.
Skin: wounds, burns, abscesses, skin infections, cold sores, shingles; antifungal for athlete's foot, ringworm and jock itch (clinically shown); MRSA and Candida; head lice blends; douche for thrush, discharge and haemorrhoids; promotes wound healing.
Musculoskeletal: diluted oil or bath (with Epsom salts) for arthritis, aching muscles, gout and neuralgia; temples for headache (with peppermint or rosemary).
Other: room spray for mental fatigue, airborne pathogens and insects.$hr$),
('eucalyptus', 'energetics', $hr$Warm and dry: for dampness and stagnation, such as thick mucus on the membranes; volatile oils break down mucus while tannins dry and tone, and its antimicrobial action protects. As flower essences: liberating acceptance of life; E. macrocarpa restores energy after burnout; E. caesia gives direction at a crossroads.$hr$),
('eucalyptus', 'traditional_use', $hr$Aboriginal peoples burned the leaves for inhalation, used them as wound poultices and internally for fever and infection; gum and sap treated burns, cuts, sores and intermittent fever. Felter recounts an 1850s ship's crew recovering from a deadly fever off Australia by drinking leaf infusion; introduced to Europe by Dr Ramel in 1866 as an antimalarial febrifuge, and planted widely to dry mosquito breeding grounds. Eclectic uses: atonic dyspepsia, catarrh of stomach, airways and bladder, laryngitis, asthma, bronchitis, tuberculosis, whooping cough, scarlet fever and typhoid; topically for foetid discharges, ulcers, gangrene, leucorrhoea and gonorrhoea; inhaled or smoked for catarrh and asthma. Gum lozenges for sore throat and as a styptic; eucalyptus honey for fevers and catarrh.$hr$),

-- ============================================================
-- Eyebright (51)
-- ============================================================
('eyebright', 'summary', $hr$Astringent, anti-inflammatory and antihistamine tonic for the eyes and upper-airway mucosa: hay fever, catarrh, sinusitis and conjunctivitis.$hr$),
('eyebright', 'clinical_use', $hr$Allergy and respiratory: mild allergies with watery, inflamed eyes, itchy nose and sneezing; hay fever, allergic rhinitis, chronic sneezing, catarrh, nasopharyngeal catarrh, chronic sinusitis and sinus headache; common cold and asthma with excess mucus; relaxed tonsils and sore throat; protects eyes and mucosa in the catarrhal phase of measles.
Eyes: eye bath or drops for conjunctivitis, blepharitis, red eye and styes; eyestrain, diabetic visual problems and corneal opacity; occasional tonic eye bath.
Ears: serous otitis media and catarrhal deafness.
Skin: topically after prolonged UV exposure.
Suitable for all ages.$hr$),
('eyebright', 'energetics', $hr$Cooling; in TCM terms sour and cooling, reducing Liver heat (bitter constituents support liver function). Acts specifically on the mucous lining of the eyes and upper respiratory tract, with an affinity for the sensory organs of the head.$hr$),
('eyebright', 'traditional_use', $hr$Recorded from the 14th century to "cure all evils of the eye"; highly regarded by 16th-century herbalists. Used for eye infections, conjunctivitis and blepharitis, and for mucous conditions of the eyes, middle ear, sinuses and nose, whether infectious or allergic.$hr$),

-- ============================================================
-- False Unicorn (2617)
-- ============================================================
('false-unicorn', 'summary', $hr$Powerful female reproductive tonic for pelvic congestion, uterine weakness and recurrent miscarriage, but endangered: practitioner use only when sustainable alternatives fail.$hr$),
('false-unicorn', 'clinical_use', $hr$Reproductive: recurrent miscarriage from uterine or cervical weakness or hormonal imbalance (a case report showed hourly tincture stopped bleeding and cramping in threatened miscarriage); uterine prolapse; pelvic heaviness and "falling out" sensation, atony of bladder or uterus, premenstrual congestive pain; leucorrhoea, amenorrhoea and dysmenorrhoea; endometriosis and ovarian cysts; healing the uterus after birth, miscarriage, abortion or surgery; low cervical mucus; infertility where low oestrogen affects ovulation (diosgenin, hypothalamic oestrogen receptors).
Male: infertility, spermatorrhoea, prostatic hypertrophy and impotence.
Wider tonic: digestive and urinary systems; for nervous, weak constitutions.
Alternatives (prefer these): tribulus, motherwort, chaste berry, raspberry leaf, true unicorn root, partridge berry, dang gui and maca.$hr$),
('false-unicorn', 'energetics', $hr$For heaviness and stagnant circulation in the pelvis, often with haemorrhoids, varicose veins of the legs or vulval varicosities. An oestrogen-like tonic to the endometrium and pelvic circulation, with a secondary mucous membrane tonic effect.$hr$),
('false-unicorn', 'traditional_use', $hr$A major Native American women's herb for preventing miscarriage, menstrual problems and fertility, so popular that wild populations are now nearly non-existent and endangered in most states, and it is hard to cultivate. King's American Dispensatory (1898): one of the most valuable uterine tonics, gradually removing abnormal conditions while imparting tone, for leucorrhoea, amenorrhoea, dysmenorrhoea and repeated miscarriage.$hr$),

-- ============================================================
-- Fennel (76)
-- ============================================================
('fennel', 'summary', $hr$Sweet, gently warming seed: a prime carminative for colic and gas, an expectorant for chest infections, and a support for menstruation and milk supply.$hr$),
('fennel', 'clinical_use', $hr$Digestive: indigestion, flatulence, colic, cramps, nausea, low appetite and metabolism; lower abdominal pain from bowel tension; fennel water for baby colic; convalescence.
Respiratory: stronger doses for bronchitis, catarrh and productive coughs.
Fever: supports a flagging fever, especially of digestive or respiratory origin.
Women's health: dysmenorrhoea and menstrual obstruction with cramps and dragging; increases breast milk.
Nervous: tension from muscle spasm in the gut, lungs and womb; nourishing to brain and nerves.
Urinary: cystitis, difficult or burning urination, dark or cloudy urine.
Eyes: sterile seed decoction as an eye bath for conjunctivitis and styes.
Other: specific for inguinal hernia and lower abdominal pain.$hr$),
('fennel', 'energetics', $hr$Classed in many traditions as heating and drying, a gentle version of the hot spices, for "cold" conditions with heavy mucus and low energy; yet it aids digestion without aggravating inflammation. Its essential oils relax smooth muscle.$hr$),
('fennel', 'traditional_use', $hr$Prometheus carried stolen fire in a fennel stalk. A culinary herb since Roman and Egyptian times; Parkinson (1640): "sweet and somewhat hot and comforting the stomach", helping digest phlegmatic fish and heavy meats. A common gripe water ingredient for infant colic and used to increase milk in women and livestock. Also for appetite in convalescence, coughs, nausea, hiccups, breathlessness and wheezing; Chinese barefoot doctors used very large doses for acute cramping abdominal pain; eye cleanser in Europe and Asia.$hr$),

-- ============================================================
-- Fenugreek (91)
-- ============================================================
('fenugreek', 'summary', $hr$Warming, nourishing mucilaginous seed that steadies blood sugar and cholesterol, soothes the gut, supports convalescence, hormones and milk supply.$hr$),
('fenugreek', 'clinical_use', $hr$Metabolic: lowers post-meal blood sugar and blood fats and cholesterol by slowing absorption; part of weight-management diets.
Digestive: mucilage soothes inflamed oesophagus, stomach and intestines; bulking effect steadies both constipation and loose stools; bitterness supports liver function and assimilation.
Recovery: warming tonic for depleted states, convalescence and chronic fatigue; gently stimulates appetite.
Women's health: galactagogue; post-partum bowel support; painful periods; menopause (steroidal saponins).
Men's health: impotence, premature ejaculation, low libido and age-related androgen decline.
External: poultice to draw infections, boils and splinters; arthritic swellings.$hr$),
('fenugreek', 'energetics', $hr$Warming and sustaining; combines gentle soothing support for the gut with substantial metabolic and hormonal activity. HR suggests it deserves wider use as a food supplement in middle and older age.$hr$),
('fenugreek', 'traditional_use', $hr$European tradition: convalescent remedy to stimulate appetite and assimilation, and a gentle bulk laxative. TCM: deficient cold conditions such as hernia, stabbing lower abdominal pain, congestive period pain and low-grade pelvic inflammation. A persistent tradition for stimulating milk in women and livestock; a highly nourishing cattle feed.$hr$),

-- ============================================================
-- Feverfew (121)
-- ============================================================
('feverfew', 'summary', $hr$Bitter aromatic leaf for fevers and, most famously, migraine and headache; anti-inflammatory and vasodilating.$hr$),
('feverfew', 'clinical_use', $hr$Fever: supports sweating to break a fever while maintaining immune response (with elderflower and peppermint).
Nervous: prevention and treatment of migraine and headache (parthenolide blocks serotonin, prostaglandin and noradrenaline-driven vasoconstriction); recurring headaches need investigation, and feverfew is symptomatic rather than root treatment (combine with nervines such as oat straw, lemon balm or skullcap); dizziness, tinnitus, vertigo and Meniere's disease (with ginkgo and black cohosh).
Musculoskeletal: pain and inflammation in rheumatic flare-ups as part of a broader plan.
Digestive: nausea and indigestion; with anthelmintics for worms and pinworms.
Other: painful menstruation, toothache, psoriasis, and topically for insect bites.$hr$),
('feverfew', 'energetics', $hr$Aromatic, with grounding bitterness and acridity; cooling by stimulating the liver to eliminate toxins. A vasodilator that relieves constriction in the microcirculation, which is often stress-driven in migraine.$hr$),
('feverfew', 'traditional_use', $hr$Named as a febrifuge for fevers and chills. Dioscorides prescribed it for "all hot inflammations"; warm infusions purged choler and treated colds, fevers, delayed menses and worms; decoctions for cough and wheezing; bound to the wrists in medieval English folk medicine. "Parthenium" may come from saving a man who fell from the Parthenon, or from treating young women's menstrual cramps. Gerard: "very good for them that are giddie in the head" and for the melancholic and sad. Long used for headache, migraine, rheumatoid arthritis, stomach ache, toothache and insect bites.$hr$),

-- ============================================================
-- Forsythia Fruit / Lian Qiao (1574)
-- ============================================================
('forsythia', 'summary', $hr$Fundamental cold TCM fruit for clearing heat and toxicity: early-stage hot colds and flu, hot sores, abscesses and nodules; classically paired with honeysuckle.$hr$),
('forsythia', 'clinical_use', $hr$Immune: wind-heat (warm-type) colds and flu with pronounced fever, slight chills, sore throat, headache, red eyes and mouth ulcers (with honeysuckle; with woad or burdock seed for tonsillitis); severe febrile disease with delirium, rashes and subcutaneous bleeding (Qing Ying Tang). Avoid when chills and aversion to cold predominate, which need warming herbs.
Internal inflammation: intestinal and lung abscesses (with honeysuckle, wild chrysanthemum and dandelion); lumps and nodules from lymphatic obstruction.
Skin: the "sage-like herb for sores": hot, red rashes, sores, lesions, swellings, abscesses, ulcers and furuncles; avoid when skin is not hot and red or worse for cold.
Urinary: drains heat through urine; burning, painful or bloody urination and stones from heat.$hr$),
('forsythia', 'energetics', $hr$Cold and dispersing, without tonifying properties. Zhang Yuansu: drains heat from the Heart channel, clears heat from the upper burner, and treats sores. Its heart-shaped, hollow fruit gives an affinity for the Heart (high fever, irritability, delirium) and a draining, unblocking quality that disperses clumped heat in the surface vessels; its lightness lifts it to the upper and exterior body.$hr$),
('forsythia', 'traditional_use', $hr$Used to clear wind-heat in externally contracted warm diseases, to clear heat from the Heart and the nutritive (ying) level when a pathogen goes deeper, and to treat sores, swellings, abscesses and ulcers inside and out, dispersing accumulations of toxic phlegm into nodules and stones.$hr$),

-- ============================================================
-- Frankincense (1597)
-- ============================================================
('frankincense', 'summary', $hr$Sacred resin, mostly used as essential oil, that calms and uplifts the nervous system, supports stress-linked respiratory and immune problems, and heals wounds and joint pain.$hr$),
('frankincense', 'clinical_use', $hr$Nervous: anxiety, depression, grief, confusion, insomnia, poor focus and ADHD; transitions, low self-esteem and breaking unnecessary attachments; palliative care for spiritual connection and acceptance; slows breathing and activates rest-and-digest; inhalation acts directly on the limbic system.
Respiratory: recurrent respiratory infections and stress-triggered asthma (massage blend: anxiolytic, antispasmodic, mildly expectorant, antibacterial).
Immune: immunostimulant (lymphocyte proliferation in vitro); support with HIV and after chemotherapy; in vitro anticancer interest.
Skin: wounds and ulcers (antioxidant, anti-inflammatory, cell-regenerating, antibacterial); anti-ageing skincare (limited evidence).
Musculoskeletal: topical oils and balms for arthritis, muscular and rheumatic pain and spasm; menstrual cramps and epigastric pain.
Forms: Indian frankincense (B. serrata) resin as internal expectorant and topical astringent; East African B. sacra essential oil prized for aroma.$hr$),
('frankincense', 'energetics', $hr$Both stimulating and balancing; steadying in times of change. Heating the resin releases incensole acetate, which activates TRPV3 receptors in skin and brain, explaining its mood effects. TCM: fire and metal, neutral to warm, rising and circulating; tonifies qi, strengthens shen, expels phlegm and diffuses Lung qi, and relieves musculoskeletal pain. Ayurveda (mainly B. serrata): drying and astringent for kapha. Said to balance the base, solar plexus, throat, third eye and crown chakras, connecting lower and higher centres.$hr$),
('frankincense', 'traditional_use', $hr$Name from French franc incens, "pure incense". In ancient Egypt the resin "tears" were the "sweat of the gods", burned as incense, its char used as kohl, and a main ingredient in the sacred incense kyphi; cited many times in the Bible; used in Sumerian skincare (4500-4000 BCE). Considered the first perfume and still burned in churches, synagogues and mosques; a first-choice oil for deepening meditation.$hr$),

-- ============================================================
-- Fu Ling / Poria (1541)
-- ============================================================
('fu-ling', 'summary', $hr$Sweet, bland TCM mushroom that drains dampness through urination, strengthens the Spleen, feeds the gut microbiota and calms the spirit.$hr$),
('fu-ling', 'clinical_use', $hr$Fluids and urinary: oedema, scanty or difficult urination, bloating, swelling and heaviness; firms the stool in diarrhoea; with pinellia for phlegm (Er Chen Tang, the base of most phlegm formulas).
Digestive: Spleen deficiency with dampness (poor appetite, loose stools, fatigue, epigastric distension); prebiotic polysaccharides boost short-chain-fatty-acid-producing bacteria.
Metabolic and immune: blood sugar, lipids, obesity, inflammation, oxidative stress and immunomodulation via the microbiome; protects gut, liver and vessels.
Nervous: palpitations, anxiety, insomnia and forgetfulness from dampness clouding the mind (Ding Zhi Wan) or Blood deficiency (Suan Zao Ren Tang, draining dampness from the sour jujube seed).
Musculoskeletal: fixed, chronic damp joint pain and swelling (Fu Ling Wan), perhaps metabolic arthritis.$hr$),
('fu-ling', 'energetics', $hr$Sweet (fortifies the Spleen) and bland (leaches dampness), both tonifying and draining. Different parts differ: white body (bai fu ling) tonifies the Spleen; the part around the pine root (fu shen) calms the Heart and spirit; the reddish outer layer (chi fu ling) suits damp-heat and Blood stasis in the urinary tract; the dark peel (fu ling pi) drains water most strongly for oedema. Outer layers are rich in triterpenoids, the inner body in polysaccharides.$hr$),
('fu-ling', 'traditional_use', $hr$Used to promote urination and drain dampness (urinary difficulty, diarrhoea, oedema), to strengthen the Spleen and harmonise the middle burner, and to quiet the Heart and calm the spirit in palpitations, insomnia and forgetfulness from turbid phlegm or Heart and Spleen deficiency.$hr$),

-- ============================================================
-- Garlic (21)
-- ============================================================
('garlic', 'summary', $hr$Pungent, warming kitchen medicine chest for the heart and vessels, lungs, gut and immunity; antibacterial, antifungal and antiparasitic.$hr$),
('garlic', 'clinical_use', $hr$Cardiovascular: hypertension (relaxes endothelium, dilates vessels); atherosclerosis, both preventing and regressing plaque; lowers cholesterol and blood fats; improves microcirculation and tissue perfusion.
Respiratory: upper respiratory infection and catarrh; colds, coughs and mild chest infections (volatile oils exhaled through the alveoli cleanse the lungs); chronic lung disease; part of integrated tuberculosis care (allicin is immunomodulating); improves arterial oxygen.
Digestive: prebiotic that boosts Lactobacillus and diversity while selectively removing pathogens; flatulence and indigestion; mild food poisoning and dysentery; parasites and Candida (with less sugar).
Metabolic: regulates blood sugar and lipids; antioxidant.
External: mild infused oil for fungal infections, ringworm and ear infections (one drop twice daily, sterile preparation).$hr$),
('garlic', 'energetics', $hr$Pungent, light and warming; Ayurveda: reduces vata and kapha, increases pitta, kindles digestive fire, penetrates all tissues and restores vitality where there is coldness or atrophy. Rejuvenates vata and the free flow of breath, linking mind, inspiration and breathing. A decongestant that moves stagnation and heat outward through sweating.$hr$),
('garlic', 'traditional_use', $hr$Bulbs found in Tutankhamun's tomb. European folk remedy of garlic water with honey for whooping cough and worms. In Pakistan for stomach illness, coughs and fever; in Nepal, East Asia and the Middle East for fevers and digestive and lung illness.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('cramp-bark', 93), ('daisy', 191), ('damiana', 144), ('dandelion', 122), ('dandelion', 1648),
  ('dang-gui', 1009), ('devils-claw', 80), ('dill', 64), ('elderberry', 1651), ('elderflower', 57),
  ('elecampane', 54), ('eucalyptus', 101), ('eyebright', 51), ('false-unicorn', 2617), ('fennel', 76),
  ('fenugreek', 91), ('feverfew', 121), ('forsythia', 1574), ('frankincense', 1597), ('fu-ling', 1541),
  ('garlic', 21)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
