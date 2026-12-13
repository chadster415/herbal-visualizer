-- 511: Herbal Reality monographs -> Clinical References, batch 9 (20 HR monographs, Mullein to Pleurisy root)
--
-- Same format as 503-510: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Multi-row matches written once: nettle -> 43 (leaf), 1649 (root); wild-oats -> 178 (milky oats), 2287 (straw)
-- Thin HR entries with no traditional-use section: neem, nutmeg, parsley.
-- HR data quirks: pasqueflower gives qin pi as "Fraxinus excelsior" (the TCM herb is Chinese ash; Latin omitted),
--   and its TCM material describes P. chinensis root rather than P. vulgaris (labelled as such).
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Mullein (61)
-- ============================================================
('mullein', 'summary', $hr$Soothing demulcent expectorant for sore, dry, irritated airways and hacking coughs; flower oil for earache.$hr$),
('mullein', 'clinical_use', $hr$Respiratory: dry, hacking, spasmodic coughs and sore, inflamed, dry airways; bronchitis, tracheitis, whooping cough, asthma, respiratory infections and tuberculosis; mucilage soothes while saponins stimulate mucociliary clearance of hard-to-shift phlegm; mildly diaphoretic for feverish respiratory infections (with elderflower or lime flower).
Ears: infused flower oil drops for earache, otitis externa or media and ear-canal eczema (sometimes with garlic).
Mouth: leaf or flower oil for mouth ulcers.
Skin: leaf poultice or ointment for wounds, burns and haemorrhoids.$hr$),
('mullein', 'energetics', $hr$Soft and soothing (name from Latin mollis, "soft"); a dual-purpose respiratory remedy that both moistens irritated mucosa and promotes expectoration.$hr$),
('mullein', 'traditional_use', $hr$Leaf and flower used across Europe, North America, India and Pakistan, internally for the lungs and externally as a vulnerary for burns, wounds and bruises. Petal oil for earache, haemorrhoids and inflamed mucosa; dried leaves smoked for asthma and coughing spasms. Grown on a large scale in Ireland and sold in chemists for tuberculosis until antimycobacterial drugs arrived.$hr$),

-- ============================================================
-- Mustard (116)
-- ============================================================
('mustard', 'summary', $hr$Hot, pungent seed for cold, damp, congested states: decongests sinuses and lungs, breaks fevers, stimulates digestion and circulation, and warms aching joints as a rubefacient.$hr$),
('mustard', 'clinical_use', $hr$Respiratory: sinus and lung congestion, coughs, colds, flu, chronic bronchitis, sinusitis, chronic rhinitis and hay fever; thins mucus; may stop a cold progressing to sinusitis, ear infection or pneumonia; gargle for sore throat; chest poultice or plaster (20 minutes improved chronic bronchitis and immunity); foot bath for colds and flu.
Fever: stimulating diaphoretic; relieves chills and lethargy.
Musculoskeletal: rheumatism, arthritis, neuralgia, sciatica, gout, muscle spasm and chilblains; poultice or plaster improved osteoarthritis pain, stiffness and function.
Digestive: appetite and digestion; flatulence, dyspepsia and colic; seed-coat mucilage for chronic constipation.
Circulation: cold hands and feet; mustard oil may protect the heart after heart attack.
Nervous: mustard foot bath for warmth, energy, relaxation and stress relief in fatigue and low vitality.
Cancer: isothiocyanates antiproliferative; protective as part of diet.$hr$),
('mustard', 'energetics', $hr$Warming stimulant for cold, damp, depressed tissue (pale, cold skin and extremities, poor resilience to infection, excess mucus). Sinigrin yields allyl isothiocyanate (mustard oil): mucolytic, strongly antibacterial and excreted via the lungs; irritates tissue to stimulate digestive juices and relax lower gut spasm.$hr$),
('mustard', 'traditional_use', $hr$Used since Hippocrates internally for digestion and externally as a counterirritant poultice over inflamed areas such as the chest in pneumonia and bronchitis. Large doses as an emetic in snakebite and mushroom poisoning; a teaspoon in boiling water for hiccups. Culpeper: against drowsiness and forgetfulness, rubbed on temples and nostrils to quicken the spirits, seeds chewed for toothache. Hot mustard foot baths drew congestion from the head in colds and headache. Gerard (1623): mustard with vinegar as a sauce aids digestion and warms the stomach.$hr$),

-- ============================================================
-- Myrrh (99)
-- ============================================================
('myrrh', 'summary', $hr$Warm, stimulating, astringent resin: antimicrobial, analgesic and vulnerary for relaxed, damp mucosa of the mouth, throat, gut and reproductive tract, and for wounds.$hr$),
('myrrh', 'clinical_use', $hr$Mouth and throat: gingivitis, gum disease, bleeding gums, mouth ulcers, bad breath, sore throat, tonsillitis and laryngitis.
Respiratory: catarrh of nose, throat and ears; sinusitis, cough, asthma, bronchitis and colds (inhibits IL-6).
Digestive: indigestion, gas, heaviness, mucus in stool (pale, flabby, damp tongue); IBS, inflammatory bowel disease and leaky gut (lowers IL-13), diarrhoea, gastric ulcer, worms, rectal fissure and haemorrhoids.
Reproductive: vaginitis, leucorrhoea, yeast infection, watery discharge; emmenagogue; healed episiotomy wounds better than frankincense in a trial; reported shrinkage of an ovarian cyst.
Skin: wounds, abrasions, boils, spots, eczema and herpes; athlete's foot with lavender oil.
Antimicrobial: Strep. pyogenes, S. aureus, E. coli, Candida, tinea, herpes simplex 1, influenza A; antiparasitic (schistosomiasis).
Metabolic: with haritaki for diabetes (Saudi Arabia).
Musculoskeletal: arthritis (historically with chilli; with bai shao in osteoarthritis research).$hr$),
('myrrh', 'energetics', $hr$Warm, stimulating and astringent: for relaxed mucosa and skin with hypersecretion and dampness, pelvic congestion and phlegm. Terpenoids give analgesia via opioid pathways; antimicrobial both directly and by stimulating white cells; promotes fibroblasts, collagen and epithelial healing.$hr$),
('myrrh', 'traditional_use', $hr$Native to the Middle East and north-east Africa. Requested from Egypt by the King of Gezer for healing in the 14th century BCE; Sumerians used it for tooth infections and worms in the 12th century BCE; one of the Magi's gifts. Used in China from the 7th century with frankincense for trauma, swelling and joint problems. Common in Britain and the USA (even in 18th-century rural account books); in the British Pharmacopoeia and Commission E.$hr$),

-- ============================================================
-- Nasturtium (189)
-- ============================================================
('nasturtium', 'summary', $hr$Hot, pungent garden herb: a urinary and respiratory antiseptic with mustard-oil compounds, a vascular tonic and a traditional hair-loss remedy.$hr$),
('nasturtium', 'clinical_use', $hr$Urinary: threatening or recurrent UTI and cystitis as a tea (with hibiscus, corn silk and plantain); antiseptic, anti-inflammatory and diuretic (benzyl isothiocyanate excreted in urine); kidney stones traditionally; in Germany combined with horseradish as a herbal antibiotic for acute sinusitis, bronchitis and UTI.
Respiratory: colds, flu, catarrh, cough, sinusitis, chronic bronchitis and chronic asthma with cold, damp phlegm; antibacterial via the lungs; possibly moderates cytokine storms.
Cardiovascular: tones and relaxes capillaries; diuretic and antihypertensive; coronary heart disease support; improved lipids in diabetic patients.
Musculoskeletal: mild muscle pains (internally) and rubefacient poultice for joint inflammation.
Skin and hair: alopecia and baldness (tincture internally, infusion topically), dandruff; juice for lipomas and polyps; infected, slow-healing wounds.
Reproductive: menstrual pain.
Food: flowers, leaves and seeds eaten fresh; rich in vitamin C and minerals.$hr$),
('nasturtium', 'energetics', $hr$Hot and pungent relaxing vasotonic alterative: both tones and relaxes capillaries, suiting people with tension and vascular weakness together; improves circulation to every organ and a sense of vitality and radiance.$hr$),
('nasturtium', 'traditional_use', $hr$Brought to Europe from South America in the 16th century and used medicinally across Europe by the 18th century, including for scurvy thanks to its vitamin C.$hr$),

-- ============================================================
-- Neem (2638)
-- ============================================================
('neem', 'summary', $hr$Intensely bitter, cooling Ayurvedic herb for infection and inflammation of the skin and gut, clearing bacteria, fungi and parasites while purifying the blood.$hr$),
('neem', 'clinical_use', $hr$Skin: hot, itching, oozing, burning, infected skin (aggravated rakta and pitta): active eczema and psoriasis, acne, urticaria, ringworm, scabies and lice; oil at 2-5% externally for fungal and bacterial infection; deodorant for foul sweat.
Digestive: hyperacidity, ulcers, colitis and Crohn's (high pitta and kapha); mucus and bleeding in the gut; fissures, fistulas and haemorrhoids; worms and parasites; chronic dysbiosis, candida and protozoal infection.
Respiratory: clears kapha and pitta accumulations.
Metabolic: diabetes; regulates blood sugar and clears kapha from the pancreas.
Mouth: toothache, gingivitis and oral hygiene; leaf mouthwash and twig toothbrushes.
Fever: high pitta fevers and malaria-like intermittent fevers.
Reproductive: reduces sperm count; affinity for the uterus and its inflammatory disorders.$hr$),
('neem', 'energetics', $hr$Cooling, drying and bitter; purifies the blood, supporting rapid healing and preventing recurrence. Azadirachtin and nimbin are fast-acting antibacterial, antifungal and anti-inflammatory. Legend says its healing power began with a drop of the nectar of immortality.$hr$),

-- ============================================================
-- Nettle (43 leaf, 1649 root)
-- ============================================================
('nettle', 'summary', $hr$Mineral-rich nutritive tonic and gentle depurative that rebuilds strength after illness, clears metabolic wastes and calms allergy; root for BPH.$hr$),
('nettle', 'clinical_use', $hr$Nutrition: iron, magnesium, calcium, chromium, zinc and silicon; fatigue, convalescence and anaemia; builds red blood cells; spring tonic (young leaves before flowering) in soups, stews and teas.
Allergy and immune: hay fever and allergic rhinitis (blocks H1 receptors, stabilises mast cells); reduces IL-1, IL-6 and prostaglandins in chronic inflammation and autoimmunity.
Skin: eczema, psoriasis, acne and allergic dermatitis via blood purification and immune calming; ointment or fresh juice for burns, bites and wounds.
Musculoskeletal: gout, rheumatoid and osteoarthritis (clears uric acid, inhibits NF-kB); traditional urtication of arthritic joints; fluid retention and oedema.
Endocrine and cardiovascular: insulin secretion and blood glucose; hypertension and hyperlipidaemia; bitter stimulates bile.
Urinary: diuretic; root for BPH and urinary symptoms (lignans block SHBG binding, inhibits aromatase); seed as kidney and adrenal tonic for stress resilience.
Reproductive: astringent leaf for heavy periods and anaemia from blood loss; galactagogue.
Bleeding: tea applied to wounds.$hr$),
('nettle', 'energetics', $hr$A "pirate plant" that thrives anywhere, drawing nutrients from poor soil, hence its richness. Nutritive alterative that eliminates toxins while restoring mineral stores; astringent; restores balance in allergic conditions of skin and airways.$hr$),
('nettle', 'traditional_use', $hr$Traditional Western uses include uterine haemorrhage, nosebleeds and skin eruptions; European monographs support use in rheumatism and arthritis. Romans used it as a topical counter-irritant for arthritic pain. Known as a blood purifier and stimulating tonic; the Eclectics used the leaf for diarrhoea, dysentery and chronic disease, and the seeds for consumption and goitre.$hr$),

-- ============================================================
-- Nutmeg (1595)
-- ============================================================
('nutmeg', 'summary', $hr$Aromatic, astringent seed that deeply relaxes and restores a frayed nervous system, settles bowel looseness and spasm, and is a classic aphrodisiac.$hr$),
('nutmeg', 'clinical_use', $hr$Nervous: agitation, excitability and hyperactivity disturbing sleep and concentration; insomnia with night waking and a racing mind; relaxes and tonifies a weakened nervous system; improves blood flow to the brain and clarity.
Pain: muscle pain in angina, fibromyalgia and arthritis.
Digestive: bloating and indigestion (myristicin); diarrhoea and dysentery; intestinal spasm, pain and gas; improves absorption in the small intestine; anthelmintic.
Reproductive and urinary: male infertility and premature ejaculation; primary aphrodisiac; weak urinary flow, prostatic disease and incontinence.
Respiratory: hot, penetrating quality clears mucus and lung congestion.$hr$),
('nutmeg', 'energetics', $hr$Pungent, hot, penetrating and astringent; calms and draws an expansive, excited mind inward while tonifying the nerves. Sanskrit jatiphala ("caste fruit") and madashauda ("intoxicating fruit").$hr$),

-- ============================================================
-- Oak (153)
-- ============================================================
('oak', 'summary', $hr$Strongly astringent bark that tones lax tissue and checks discharge and bleeding: acute diarrhoea, inflamed gums and throat, haemorrhoids and varicose veins.$hr$),
('oak', 'clinical_use', $hr$Digestive: acute diarrhoea and dysentery (bark decoction boiled 10-15 minutes, sipped often; maintain hydration and seek care if it persists).
Mouth and throat: mouthwash for bleeding or inflamed gums, gum disease and mouth ulcers; tooth powder; gargle for boggy, infected tonsillitis, pharyngitis and laryngitis.
Respiratory: catarrh and congested sinuses; snuff for nosebleeds; nasal polyps.
Cardiovascular: varicose veins and haemorrhoids as cream or lotion (with witch hazel, horse chestnut, calendula, chamomile or rose), sitz bath or enema.
Gynaecological: menorrhagia and leucorrhoea (douche), though yarrow, lady's mantle, shepherd's purse, raspberry leaf or white deadnettle are often preferred; investigate underlying causes.
Skin and first aid: compress for bruises, varicose veins, acute eye conditions and bleeding wounds; powder for foul ulcers and septic wounds.
Caution: use tannin-rich herbs short-term as they reduce absorption of nutrients including iron.$hr$),
('oak', 'energetics', $hr$Astringent; tannins form a protective barrier over tissue. Long associated with strength, courage, protection and longevity (its timber built ships, homes and cathedrals). In the Ogham, oak (duir) means "door", access to inner strength and peace. Oak flower essence is for the steadfast who are reaching the limit of their endurance.$hr$),
('oak', 'traditional_use', $hr$Used since Hippocrates, Galen and Dioscorides for diarrhoea, heavy uterine bleeding and spitting blood. Culpeper (1653): inner bark and acorn skin to stay spitting of blood and bloody flux; decoction of bark and acorn cups for vomiting and bleeding. Powdered bark was tried in early consumption after tanners seemed exempt from it. Homeopathic oak for alcoholism and cravings.$hr$),

-- ============================================================
-- Oats / Wild Oats (178 milky oats, 2287 straw)
-- ============================================================
('wild-oats', 'summary', $hr$Primary nervous system trophorestorative: nourishes and calms frazzled, exhausted nerves; the milky seed soothes hot, dry, irritated skin.$hr$),
('wild-oats', 'clinical_use', $hr$Nervous: nervous exhaustion and weakness, depression, anxiety, insomnia, chronic fatigue and ME; poor memory and concentration; shingles, herpes, neuralgia and neuritis; withdrawal from drugs, tobacco and other addictions, including sexual excess; nourishes nerve cells while calming overstimulation.
Endocrine: nourishes thyroid, pancreas, adrenals and gonads; metabolic weakness and hormonal imbalance; blood sugar balance.
Urinary and reproductive: bladder weakness, impotence, low libido and premature ejaculation.
Skin: emollient oat bath (oats in muslin squeezed into the water) or cream for eczema, psoriasis, dermatitis and hot, dry, irritated skin.
Nutrition: wide range of vitamins and minerals; nourishing convalescent food in daily meals.
Parts: monograph focuses on oat straw (dried, decocted or tinctured 1:5 in 25% alcohol), with oatmeal as food and milky seed as emollient.$hr$),
('wild-oats', 'energetics', $hr$Deeply nourishing and restorative; promotes harmony, growth and vitality; especially for deficiency, debility and exhaustion. Soothes the body outside and in.$hr$),
('wild-oats', 'traditional_use', $hr$Long used in Europe for nervous exhaustion, insomnia and "weakness of the nerves"; oat tea for rheumatism and water retention; topically for irritated skin and eaten as food. Green-top tincture for tobacco withdrawal; also for headaches, migraine, shingles, fatigue, wasting conditions such as MS, and epilepsy. King's American Dispensatory: one of the most important restoratives for nervous prostration and exhaustion after typhoid and low fevers, for weak heart and insomnia, and to support those withdrawing from morphine.$hr$),

-- ============================================================
-- Olive Leaf (106)
-- ============================================================
('olive-leaf', 'summary', $hr$Cooling, bitter, astringent leaf used mainly to lower blood pressure and protect the cardiovascular system, with antiviral and urinary benefits.$hr$),
('olive-leaf', 'clinical_use', $hr$Cardiovascular: hypertension (well researched; ACE inhibition, calcium channel blocking, vasodilation and diuresis), reduced arterial stiffness, anti-atherosclerotic and lipid-lowering; protective for the ageing and those predisposed to heart disease; home use for mild cases, practitioner care for moderate to severe.
Immune: viral fevers; antiviral against influenza, RSV, herpes, HPV and hepatitis B and C; improved temperature, breathing, oxygen saturation and CRP in COVID-19 patients.
Urinary: diuretic and antibacterial for water retention and recurrent UTI support, toning urinary mucosa (tea).
Digestive: olive oil protects the stomach in chronic gastritis and is laxative for poor lower-bowel tone.
Skin: olive leaf and oil for psoriasis, eczema, skin and mucosal infections; oil soothes mild sunburn.$hr$),
('olive-leaf', 'energetics', $hr$Cooling, bitter and astringent, yet energising. Best for relaxed, atonic tissue (loss of elasticity, prolapse, spongy gums, varicose veins, limp tongue) and for invigorating depressed, under-functioning mucosa. Bach's Olive essence is for those "spent in body and mind", exhausted to tears and joyless, restoring strength and vitality.$hr$),
('olive-leaf', 'traditional_use', $hr$Cultivated for over 7,000 years; the first plant in the Bible ("the leaf thereof for medicine", Ezekiel 47:12) and a symbol of peace and abundance. Used in Egyptian embalming and found in pharaohs' tombs; Greeks offered olive branches, crowned Olympic champions and lit the eternal flame with olive oil; the Hippocratic Corpus lists over 60 uses for the oil. Leaf used for intermittent, typhoid and bilious fevers, malaria, fluid retention, nephritis, dyspepsia, gastritis, exhaustion and convalescence; King's American Dispensatory (1898) used a strong decoction to regulate body temperature.$hr$),

-- ============================================================
-- Oregano (406)
-- ============================================================
('oregano', 'summary', $hr$Warming, drying, strongly antimicrobial kitchen herb for minor infections, upper respiratory congestion, digestive spasm and gut dysbiosis.$hr$),
('oregano', 'clinical_use', $hr$Immune: broad antibacterial, antifungal and antiparasitic (thymol, carvacrol): E. coli, Salmonella, Staphylococcus, Listeria, Giardia, Candida, Blastocystis and others; immunomodulating; serious infections may still need antibiotics; choose quality oregano oil.
Respiratory: lung tonic with affinity for the upper airways; tea or tincture to speed recovery from colds; ointment around the nose (avoiding eyes), nasal spray or steam inhalation.
Digestive: mild spasmodic complaints, bloating, flatulence and cramps; prebiotic-like support for beneficial flora (Lactobacillus); SIBO (with pau d'arco, olive leaf and sage); intestinal dysbiosis and parasites, with reduced sugar and a detox protocol.
Skin: ointment for minor wounds, cuts and grazes; ringworm, athlete's foot and toenail fungus; topical antiviral; mouthwash for gingivitis and oral infection.
Metabolic: antioxidant and chemopreventive; raises HDL and lowers LDL.$hr$),
('oregano', 'energetics', $hr$Warming and drying; aromatic volatile oils stimulate and energise. Specific for the "depressed" state of tissue and mind, Wood's "deep cold within an organism from the dying down of the innate heat of life", with infective tendencies and putrefaction; enlivens by improving blood flow and opening the lungs.$hr$),
('oregano', 'traditional_use', $hr$Used for centuries for asthma, bronchitis and coughs, and in Europe for diarrhoea, indigestion and stomach ache. Greeks used it internally and as hot fomentations for skin conditions, local infections, dropsy and convulsions; Egyptians as a preservative and antidote to poisons and insect stings.$hr$),

-- ============================================================
-- Oregon Grape (33)
-- ============================================================
('oregon-grape', 'summary', $hr$Cooling, bitter berberine root for chronic skin conditions (psoriasis, eczema, acne) and sluggish, infected or inflamed digestion; works locally in skin and gut.$hr$),
('oregon-grape', 'clinical_use', $hr$Skin (topical): psoriasis (slows keratinocyte overgrowth, shown in a human trial), atopic eczema and itch, dermatitis, acne (P. acnes), skin infections (S. aureus), fungal infections (Candida); compress or poultice for boils, wounds and itchy skin.
Skin (internal): chronic acne, boils, herpes, eczema and psoriasis via cleansing of liver, gut and lymph.
Digestive: dyspepsia, nausea, constipation, headache and malaise from sluggish digestion; peptic ulcer, GORD; gallbladder disease and gallstones; intestinal infections (S. aureus, Salmonella, Shigella), dysentery and dysbiosis; IBS and inflammatory bowel disease (berberine stays in the gut).
Mouth and throat: gargle for sore throat; mouthwash for gingivitis.
Musculoskeletal: gout, rheumatism and arthritis from poor clearance of wastes.
With antibiotics: berberine helps antibiotics work against MRSA and prevents yeast overgrowth.$hr$),
('oregon-grape', 'energetics', $hr$Cooling and drying; clears inflammatory heat and phlegm; strong bitterness moves stagnation. Suits fiery emotions: anger, irritability, self-criticism and perfectionism; the flower essence transforms self-criticism into self-acceptance and dispels fear and mistrust of others.$hr$),
('oregon-grape', 'traditional_use', $hr$Entered Western herbalism in the late 19th century as a febrifuge and stomachic; early 20th-century uses for psoriasis, syphilis, dyspepsia and constipation; used to raise appetite, improve digestion and absorption, purify blood, cleanse lymph, clear chronic catarrh, support the liver and restore vitality. Hoffmann, Bone, Wood and McIntyre all value it for chronic scaly skin, stomach and gallbladder complaints.$hr$),

-- ============================================================
-- Parsley (120)
-- ============================================================
('parsley', 'summary', $hr$Diuretic kitchen herb that clears excess water and heat through the kidneys, relaxes digestive spasm and stimulates delayed menses and milk.$hr$),
('parsley', 'clinical_use', $hr$Urinary: diuretic and tonic for heat and inflammation in the urinary tract and kidneys; kidney stones and fluid retention; jaundice.
Digestive: antispasmodic for nervous indigestion, flatulence, colic and gut cramps.
Reproductive: brings on delayed or absent menses; promotes breast milk; strong uterine stimulant, contraindicated in early pregnancy.
Immune: vitamin C for an under-active immune system.$hr$),
('parsley', 'energetics', $hr$Eliminates excess water and toxic heat; apiole relaxes the digestive nervous system and stimulates the kidneys, urinary tract and uterus.$hr$),

-- ============================================================
-- Pasqueflower (36)
-- ============================================================
('pasqueflower', 'summary', $hr$Cold, dry, potent nervine and reproductive analgesic for anxiety, panic and painful reproductive conditions; use in small, cautious doses and consider sustainable alternatives.$hr$),
('pasqueflower', 'clinical_use', $hr$Reproductive: dysmenorrhoea with scanty menses and nervous tension, ovarian and ovulation pain (BHP); painful testes and epididymitis.
Nervous: anxiety, panic attacks (keep a bottle to hand), hyperactivity, low mood and melancholy; nervous headaches, catarrhal frontal headache, menstrual headache and neuralgia (with passionflower, wood betony and lavender); insomnia from nervous exhaustion or nightmares (with hops and valerian); withdrawal from sedatives and anxiety medication.
Eyes, ears and throat: internally for catarrh and congestion of eyes, ears and nose, bright yellow or green catarrh; glaucoma, cataract and nervous eye tics; middle-ear congestion.
Skin: boils and skin infections as cream or wash.
TCM (P. chinensis root, bai tou weng): damp-heat and toxic dysentery with more blood than pus and fever (Bai Tou Weng Tang, 12-30 g, with huang lian, huang bai and qin pi); gastroenteritis, ulcerative colitis, vaginal discharge, UTI, conjunctivitis; external wash for scrofula, haemorrhoids and itchy discharge; avoid with weak (Spleen yang deficient) digestion or long-term.
Alternatives: motherwort, passionflower, raspberry leaf, shatavari.$hr$),
('pasqueflower', 'energetics', $hr$Cold and dry; affinity for the heart (physical, emotional, spiritual) and reproductive system, especially where the mind plays a large role. Picture (Henrietta's Herbal): weeps easily, wandering, unsettled mind, weak soft pulse, dry tissues, sunken dark eye sockets; gloomy, overwhelmed, melancholic. TCM root is bitter and cold, clearing heat and toxicity from large intestine, liver and stomach.$hr$),
('pasqueflower', 'traditional_use', $hr$Highly esteemed by the Eclectics for uterine disorders, menstrual pain, amenorrhoea, middle-ear pain and congestion, nervousness, anxiety and insomnia. In China the root (bai tou weng, "white-headed gentleman") appears in the Shen Nong Ben Cao Jing as a chief herb for dysenteric disorder and later for the eyes; Bai Tou Weng Tang in the Shang Han Lun treats severe terminal-yin dysentery with bleeding.$hr$),

-- ============================================================
-- Passionflower (137)
-- ============================================================
('passionflower', 'summary', $hr$Mildly cooling anxiolytic nervine and gentle sedative for anxiety with racing, repetitive thoughts and for restful sleep without grogginess.$hr$),
('passionflower', 'clinical_use', $hr$Nervous: anxiety with racing or repetitive thoughts, agitation, restlessness, panic, palpitations, headaches and neuralgic pain; ADD; withdrawal from sedatives, anxiety medication, alcohol and drugs (with hops and valerian); acute mania and panic, yet safe for chronic anxiety; gentler than valerian or hops.
Sleep: insomnia, taken in the evening; restful sleep without next-day grogginess.
Spasm: epileptic convulsions, Parkinson's, neuralgia and shingles pain.
Digestive: stress IBS, indigestion, flatulence, intestinal spasm, reflux, colic and dysentery.
Cardiovascular: stress-driven hypertension, tachycardia and palpitations.
Respiratory: spasmodic asthma and whooping cough with tension in lungs and diaphragm.$hr$),
('passionflower', 'energetics', $hr$Mildly cooling with a subtle sour taste, reducing heat and nervous excitation (like sorrel and lemon balm). Ayurveda: reduces pitta and kapha and moves obstructed vata, but in excess may increase vata. TCM: calms the spirit, tonifies Heart yin and clears internal wind from Liver yang. Eclectics: debility with nervous irritability and atony; sleeplessness from overwork, worry and exhaustion.$hr$),
('passionflower', 'traditional_use', $hr$Aztecs used it for urinary disorders, fractures and contusions; Native Americans as a sedative. Spanish physician Monardes brought it to Europe from Peru in 1569, after which it entered European folk medicine. North American physicians used it for seizures and epilepsy; early 20th-century Europeans for anxiety and mild sleep disorders. Grieve described it as a nervous system depressant acting on descending motor pathways.$hr$),

-- ============================================================
-- Patchouli / Huo Xiang (1564)
-- ============================================================
('patchouli', 'summary', $hr$Grounding aromatic, mainly used as essential oil, for anxious, overstimulated or disconnected states, inflamed and infected skin, and digestive regulation.$hr$),
('patchouli', 'clinical_use', $hr$Nervous: anxiety, insecurity, disconnection and dissociation; overstimulation and sensory processing difficulties (ADHD, autism, PTSD, sensory integration disorder, dyslexia, dysregulated interoception); reduces sympathetic activity on inhalation; grounds those overly focused on spiritual experiences.
Skin: fungal and bacterial skin conditions (athlete's foot, acne, cracked heels, eczema) without harming the skin microbiome (pogostone, patchoulol); moistens and restores elasticity to dry, cracked skin.
Circulation: venotonic in topical blends for varicose veins and phlebitis.
Digestive: dried leaf internally (not the oil) for inflammatory or dysbiotic gut conditions, pain and stress; carminative and appetite-regulating; astringent.
Other: insect repellent; aphrodisiac, easing sexual inhibition.$hr$),
('patchouli', 'energetics', $hr$Simultaneously calming and gently stimulating: grounding but not sedating. TCM: sweet, warm or neutral; earth and water; nourishes Heart and Kidney yin, strengthens the Spleen and invigorates Blood, for qi deficiency with weak immunity, loose stools, chronic anxiety or dissociation. Leaves are often lightly fermented before long distillation to deepen the oil.$hr$),
('patchouli', 'traditional_use', $hr$One of the few remedies shared by Greek, Ayurvedic and Chinese medicine. Used across India and China for colds, headaches, fever, nausea, vomiting, diarrhoea, abdominal pain and insect and snake bites; in TCM formulas such as Baoji Pill and Houdan Pill for inflammatory disorders.$hr$),

-- ============================================================
-- Pellitory of the Wall (185)
-- ============================================================
('pellitory-of-the-wall', 'summary', $hr$Cooling, moistening demulcent diuretic that soothes the urinary tract and helps dissolve small kidney and bladder stones; also for dry coughs.$hr$),
('pellitory-of-the-wall', 'clinical_use', $hr$Urinary: kidney and bladder stones and gravel (stone solvent), cystitis, pyelitis, nephritis, painful urination, fluid retention from kidney dysfunction; with parsley piert, buchu, bearberry or juniper; potassium nitrate drives diuresis, polysaccharides and flavonoids soothe.
Respiratory: chronic and dry coughs, bronchial irritation, wheezing and shortness of breath (juice or decoction with honey or sugar).
Skin: sprains and contusions (Italy); fresh plant for spots, swellings, sunburn and skin inflammation; warm poultice with mallow and oil for bruises, tendons and muscles; burns and wounds.
Other traditional: rheumatism, uterine disorders and ear irritation.$hr$),
('pellitory-of-the-wall', 'energetics', $hr$Cooling and moistening, for heat and dryness in the urinary and respiratory tracts; demulcent, emollient and mildly astringent.$hr$),
('pellitory-of-the-wall', 'traditional_use', $hr$Long used across Europe and the Mediterranean for kidney and bladder stones, nephritis and cystitis; a traditional stone recipe combines equal parts pellitory, wild carrot and parsley piert. Culpeper mixed it with sugar or honey for dry cough and sore throat. Used as poultice or ointment for burns, wounds and inflamed skin.$hr$),

-- ============================================================
-- Pinellia / Ban Xia (1513)
-- ============================================================
('pinellia', 'summary', $hr$Warm, acrid TCM rhizome, a primary herb for drying dampness, transforming phlegm and sending rebellious qi down in cough, nausea and vomiting; toxic unless properly prepared.$hr$),
('pinellia', 'clinical_use', $hr$Respiratory: cough and wheezing with thin, watery or abundant phlegm and a stifling chest.
Digestive: nausea and vomiting (with ginger; ginger and poria for vomiting fluids; ginseng and honey for vomiting with weakness, from the Jin Gui Yao Lue); epigastric and abdominal distension, poor appetite and pain.
Phlegm accumulations: nodules, goitre, scrofula, plum-pit sensation in the throat, chest and epigastric oppression; joint pain and numbness from phlegm in the channels; dizziness and sensory disturbance.
Nervous: insomnia with racing thoughts (with sorghum, from the Ling Shu); chronic psychological and neurological disorders rooted in phlegm; Er Chen Tang (with poria) is the base of most phlegm formulas.
Topical: powdered for sores, ulcers, carbuncles; with egg white on breast abscess; cooked in vinegar as a gargle for swollen tongue.
Safety: requires careful processing; use only under professional guidance.$hr$),
('pinellia', 'energetics', $hr$Warm, dispersing and drying, with a slippery nature that loosens phlegm and directs it downward to be eliminated. Ban xia, "half summer", is harvested near the solstice when nature's qi turns downward and inward, mirroring its action against the upward movement of cough and vomiting. Chinese "phlegm" (tan) extends beyond lung mucus to any congealed product of disrupted fluid metabolism.$hr$),
('pinellia', 'traditional_use', $hr$Renowned for drying dampness, transforming phlegm, descending rebellious qi, dissipating nodules and dispersing clumps. The Ling Shu (2nd-1st century BCE) recommends pinellia and sorghum for insomnia when obstructed channels stop qi entering the yin at night. The Essentials from the Golden Cabinet gives simple pinellia formulas for vomiting.$hr$),

-- ============================================================
-- Plantain (85)
-- ============================================================
('plantain', 'summary', $hr$Humble "green sticking plaster": a soothing, astringent wound healer and mucous membrane tonic for skin, lungs, gut and urinary tract.$hr$),
('plantain', 'clinical_use', $hr$Skin and first aid (greater plantain preferred): insect bites, nettle stings, wounds, bruises, sunburn, ulcers, rashes, shingles, eczema, psoriasis and haemorrhoids; chewed "spit poultice" in the field; staunches bleeding (with yarrow); draws splinters and boils; potential for pressure and diabetic foot ulcers; soothes irritant essential-oil rubs.
Respiratory (ribwort preferred): coughs, sore throats, mild bronchitis, sinusitis, allergic rhinitis and catarrh; strengthens lung mucosa after infection; hot infusion with honey, or with yarrow and elderflower.
Ears and mouth: ear infections, earache, toothache, mouth ulcers, gum disease, tonsillitis.
Digestive and urinary: gastric inflammation, chronic or acute mucosal irritation, diarrhoea (strong tea), internal bleeding and ulceration; cystitis, urinary retention, blood in urine.
Preparations: infusions, syrups, gargles, salves, compresses, enemas, suppositories, douches and eye washes (filter well and sterilise).$hr$),
('plantain', 'energetics', $hr$Soothing and healing; iridoid glycosides, mucilage and tannins give anti-inflammatory, demulcent, astringent and styptic actions. Greater plantain excels topically, ribwort in the lungs.$hr$),
('plantain', 'traditional_use', $hr$Wound use documented since Dioscorides. Native Americans adopted the introduced greater plantain as a wound healer, calling it "white man's footprint". Both species used interchangeably for toothache, earache, mouth ulcers, gum disease, tonsillitis, lung infection, internal bleeding, ulceration, haemorrhoids and urinary complaints, and as drawing agents for festering wounds, splinters and boils.$hr$),

-- ============================================================
-- Pleurisy Root (67)
-- ============================================================
('pleurisy-root', 'summary', $hr$Cooling, moistening relaxing diaphoretic and expectorant: one of the best remedies for pleurisy and for hot, dry lower respiratory conditions with fever.$hr$),
('pleurisy-root', 'clinical_use', $hr$Respiratory: pleurisy (reabsorbs pleural effusion, eases pleuritic pain and cough), bronchitis, pneumonia, influenza, laryngitis and tuberculosis; asthma, emphysema, whooping cough and dry, spasmodic cough; expectorant and lung tonic.
Fever: diaphoretic to release heat through the skin (with ginger, lime blossom or yarrow).
Digestive: colic, trapped wind, flatulence, indigestion and nervous dyspepsia; headaches from gastric disturbance.
Cardiovascular: lowers arterial tension and blood pressure; pericarditis and pericardial pain; rapid pulse.
Skin: brings out rashes in measles and chickenpox; moistens dry skin and hair.
Caution: excess causes vomiting and diarrhoea.$hr$),
('pleurisy-root', 'energetics', $hr$Cooling and moistening; for excited, dry, atrophic and constricted tissue. Opens the pores of skin and pleura, decongesting stuck mucus to restore membrane moisture. Shifts fluids toward the lungs and skin and away from the kidneys, indirectly calming sympathetic excess.$hr$),
('pleurisy-root', 'traditional_use', $hr$One of the most common Native American medicines, for heart and lungs, dysentery, dropsy and asthma, and emetic in large doses; powder used externally for venereal sores, ulcers, piles and rattlesnake bite; stem fibre made bowstrings and its silk candle wicks. In the US Pharmacopoeia 1820-1905 for pleurisy, fever, asthma, tuberculosis, bronchitis and pneumonia. Felter and King's American Dispensatory: the diaphoretic "par excellence" of the Eclectic materia medica; five-drop doses for asthma, with lobelia for dry, constricted cough, with eyebright and chamomile for nasal catarrh; pleurodynia, intercostal neuralgia, rheumatism and pericardial pain.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('mullein', 61), ('mustard', 116), ('myrrh', 99), ('nasturtium', 189), ('neem', 2638),
  ('nettle', 43), ('nettle', 1649), ('nutmeg', 1595), ('oak', 153), ('wild-oats', 178), ('wild-oats', 2287),
  ('olive-leaf', 106), ('oregano', 406), ('oregon-grape', 33), ('parsley', 120), ('pasqueflower', 36),
  ('passionflower', 137), ('patchouli', 1564), ('pellitory-of-the-wall', 185), ('pinellia', 1513), ('plantain', 85),
  ('pleurisy-root', 67)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
