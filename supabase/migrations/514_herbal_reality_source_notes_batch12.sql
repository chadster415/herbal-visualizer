-- 514: Herbal Reality monographs -> Clinical References, batch 12 (final: 14 HR monographs, Violets to Yerba mate)
--
-- Same format as 503-513: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- wild-yam has no HR energetics section, so it gets summary / clinical_use / traditional_use only.
-- HR data quirk: violets attributes a violet-wine recipe with galangal and licorice to Galen; it reads like
--   Hildegard of Bingen, so it is given here without attribution.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Violet / Heartsease (198)
-- ============================================================
('violets', 'summary', $hr$Cooling, moist, gentle lymphatic and alterative (sweet violet and heartsease) for inflamed skin, dry coughs, swollen glands and cysts; safe for children.$hr$),
('violets', 'clinical_use', $hr$Skin: eczema (especially weeping or seborrhoeic), psoriasis and acne, internally and topically; bee stings, bites and bruises (cream, balm or poultice); rutin strengthens fragile capillaries for bruising and broken veins.
Lymphatic and immune: swollen glands from infection, cysts, congestion and poor lymph flow; benign and malignant breast lumps; antineoplastic (BHP; cyclotides cytotoxic in lab studies only), used within integrative cancer care; heartsease antibacterial and anti-candida in vitro.
Respiratory: harsh, dry coughs, sore throat, colds and flu; whooping cough and acute bronchitis (BHP); chronic nasopharyngeal catarrh (tea); syrup for dry cough.
Urinary: demulcent diuretic for cystitis, polyuria and dysuria (heartsease preferred).
Musculoskeletal: rheumatism and arthritis (heartsease preferred); leaf poultice (salicylates) for sprains, strains and bruises.
Digestive: gentle laxative.
Nervous: violet oil nasal drops for insomnia (Iranian medicine); balances anger and grief; reduces excessive, unwanted thoughts.$hr$),
('violets', 'energetics', $hr$Cooling and moist for heat and dryness, yet specific for damp congestion in atrophic, under-functioning tissue. Typical picture: flaccid, loose skin, prone to cysts, swollen glands and infections with low immunity; moist skin and palms. Sweet, softening and nourishing; violets arrive after winter to soften hardness and clear stagnation, helping in transitions; heartsease comforts the heart in grief (worn at funerals).$hr$),
('violets', 'traditional_use', $hr$Dioscorides: cooling and soothing for heartburn, skin and eye inflammation, and as a plaster for anal prolapse. Poultices on the forehead for headache, watering eyes and hangover headache; dried flowers as a diuretic and to reduce menstrual discharge and abscesses. A medieval recipe cooked violets in wine with galangal and licorice for melancholy oppressing the lungs. Gerard: violet oil for skin complaints and haemorrhoids, and leaves "making the belly soluble". Flower infusions for colds, catarrh, coughs and sore throats; seed for scorpion stings; candied and made into syrups and cosmetics in Tudor times.$hr$),

-- ============================================================
-- White Horehound (160)
-- ============================================================
('white-horehound', 'summary', $hr$Hot, dry, bitter expectorant for dry, unproductive coughs, bronchitis and catarrh, and a bitter digestive for dyspepsia and poor appetite.$hr$),
('white-horehound', 'clinical_use', $hr$Respiratory: dry, unproductive coughs, bronchitis and catarrh; loosens persistent, stubborn phlegm (including in the severe coughing phase of whooping cough); relaxes bronchial smooth muscle to aid expectoration (Hoffmann); spasmolytic for tight, breathless coughs and wheezing (Bone and Mills); synergistic with elecampane (Wood).
Digestive: choleretic bitter for temporary loss of appetite and dyspepsia with bloating, fullness and flatulence.$hr$),
('white-horehound', 'energetics', $hr$Hot and dry in the second degree (Wood): warming and diaphoretic, cutting through phlegm and mucus. Culpeper placed it under Mercury, ruler of lung diseases, coughs and hoarseness.$hr$),
('white-horehound', 'traditional_use', $hr$Long taken as a honey-sweetened infusion or decoction for coughs. The Old English Herbarium: simmered in water for head colds and heavy coughing, in honey for lung disease, and the juice for stomach ache. The 13th-century Physicians of Myddfai gave it warm with honey for pneumonia. Culpeper: dried herb or green juice with honey for shortness of breath, cough and rheum, horehound syrup in every apothecary for tough phlegm in asthmatic elders. Grieve: a simple infusion, a wineglassful three or four times daily, for an ordinary cold.$hr$),

-- ============================================================
-- Wild Cherry Bark (140)
-- ============================================================
('wild-cherry', 'summary', $hr$Sedative, antispasmodic cough suppressant for dry, irritable, exhausting coughs that persist after infection; not for productive coughs.$hr$),
('wild-cherry', 'clinical_use', $hr$Respiratory: dry, irritable, unproductive cough after a chest infection that drains strength, causes pain and disturbs sleep; chronic bronchitis; airway hyperreactivity; asthma triggered by nervousness or stress, with irritated, wheezing airways; croup and whooping cough in children (seek medical care); tracheitis (often an emergency); with coltsfoot, licorice, mullein, marshmallow, goldenrod and thyme. Suppressing a productive cough can hinder recovery.
Digestive: indigestion, poor appetite, chronic diarrhoea and IBS triggered by nervousness.
Nervous: sedative for nervous excitability and prolonged irritation.
Cardiovascular: calms "arterial excitement"; irregular heartbeat; cherry juice flavonoids for capillary fragility.
External: cold bark infusion compress for wounds and acute eye inflammation (tannins).
Caution in pregnancy, especially the first trimester.$hr$),
('wild-cherry', 'energetics', $hr$Sedating and calming to circulation and nerves while toning digestion. Culpeper: a herb of Venus (feelings, water), and cherry symbolises love and romance in folklore; in Japan cherry blossom embodies mono no aware, the beauty of impermanence. Cherry blossom essence opens closed hearts to compassion and acceptance. TCM: for Heart fire blazing (agitation, restlessness, rapid pulse, palpitations, red-tipped tongue).$hr$),
('wild-cherry', 'traditional_use', $hr$Eaten since the early Neolithic; mentioned by Herodotus. Culpeper: good for colds, coughs and hoarseness, sharpens eyesight, provokes appetite and expels stones. Indispensable to Indigenous Americans and settlers in the 19th century; King's American Dispensatory: tonic to digestion, sedative to circulation and nerves, for irritated mucosa of gut, lungs and urinary tract, and chronic convalescent coughs. Cherokee women used it to ease labour; the Penobscot boiled the bark for diarrhoea.$hr$),

-- ============================================================
-- Wild Indigo (23)
-- ============================================================
('wild-indigo', 'summary', $hr$Cooling, drying antimicrobial immune herb specific for upper respiratory infections, especially at first onset, and for infected, swollen glands and septic states.$hr$),
('wild-indigo', 'clinical_use', $hr$Immune: acute colds and flu at first onset (with echinacea and thuja); fever and swollen, painful lymph glands; chronic viral or fungal infection and low-level infections impairing immunity; chronic fatigue; herpes simplex 1 and 2 and Epstein-Barr; post-immunisation reactions (historically typhoid vaccine); arabinogalactan proteins boost phagocytosis.
Respiratory: sinusitis, rhinitis, pharyngitis, laryngitis, tonsillitis, catarrh and earache, especially with foetid discharge or smell from nose or mouth and swollen glands (with echinacea, thyme, elderflower, goldenrod, mullein or ground ivy); chronic bronchitis.
Mouth: mouthwash or gargle for ulcers, inflamed and infected gums and periodontal disease (with chamomile, calendula, myrrh, prickly ash, sage or echinacea).
Skin: wash for wounds, infected skin and sore nipples; poultice with marshmallow root for spots and boils; Staphylococcus skin infections.
Reproductive and urinary: root decoction douche for vaginitis, cervicitis, discharge and candidiasis; chronic cystitis with urinary antiseptics and demulcents.$hr$),
('wild-indigo', 'energetics', $hr$Cooling and drying. Picture: swollen, dusky, blue-purple face and tongue from poor circulation, expressionless, with great physical and mental fatigue (asthenia); homeopathic picture of a besotted look, foggy thinking and falling asleep mid-conversation. Folklore: a guardian plant; flower essence balances third eye and throat chakras.$hr$),
('wild-indigo', 'traditional_use', $hr$Root poultices for snakebite among Indigenous Americans and settlers; Mohegan and Mohican peoples cultivated it for washing wounds. John King (1846) praised it as antiseptic and alterative; Thacher used it on gangrenous sores. By the early 1900s it was an accepted epidemic remedy and briefly in the US Pharmacopoeia for typhoid fever. Ellingwood: specific for a dusky purplish face and tongue and stools like prune juice or foetid meat washings.$hr$),

-- ============================================================
-- Wild Lettuce (130)
-- ============================================================
('wild-lettuce', 'summary', $hr$Cooling, slightly moist acrid bitter sedative and antispasmodic for acute insomnia, anxiety and dry, spasmodic coughs; use at traditional doses.$hr$),
('wild-lettuce', 'clinical_use', $hr$Nervous: short-term insomnia and sleep disturbance; acute anxiety, restlessness, hyperactivity and over-excitability; weaning off sedative medication; used intermittently, with skullcap or valerian, alongside root-cause treatment.
Respiratory: antitussive for dry, spasmodic, nervous or stubborn coughs after colds, or relentless coughing from a tumour; not for productive coughs (see a doctor if a cough lasts over 3-4 weeks).
Musculoskeletal: antispasmodic and anti-rheumatic for smooth and striated muscle tension.
Reproductive: anaphrodisiac; menstrual cramps.
Caution: side effects reported at very high doses.$hr$),
('wild-lettuce', 'energetics', $hr$Moderately cooling and slightly moist, for hot, inflammatory conditions with dryness; one of the great acrid bitters, reducing heat and tension. TCM acrid herbs treat wind and chill (constriction): tension, spasm, unshakeable chills, anxiety and nervousness. Subtle in effect.$hr$),
('wild-lettuce', 'traditional_use', $hr$A well-known European folk painkiller and sedative by the mid-1700s; the dried latex (lactucarium, "opium lettuce") was easy to store and dose, widely used in the 19th century also for kidney disorders, painful menstruation, oedema and jaundice. Grieve cites Dr Collins curing 23 of 24 dropsy cases with the extract. A foraged bitter salad green.$hr$),

-- ============================================================
-- Wild Yam (74)
-- ============================================================
('wild-yam', 'summary', $hr$"Colic root": an antispasmodic and anti-inflammatory for smooth muscle cramping of the bowel, bile ducts and uterus, with indirect hormonal support.$hr$),
('wild-yam', 'clinical_use', $hr$Digestive: intestinal colic, IBS, bloating, biliary colic and gallbladder pain (Grieve: "perhaps the best relief and promptest cure for bilious colic"); colitis and diverticulitis; cholagogue for fat digestion and liver and gallbladder congestion; relieves sharp, gripping pain without suppressing digestion.
Reproductive: dysmenorrhoea with nausea, uterine cramping and ovarian pain; steroidal saponins (diosgenin) mainly oestrogenic, binding hypothalamic receptors, helpful in low-oestrogen menopause; low libido, infertility, PMS and mood swings; nausea and cramping in pregnancy only in small doses with a herbalist. It contains no progesterone.
Musculoskeletal: muscle twitches, restless legs, leg cramps; arthritis, gout and inflammatory rheumatism; traditionally convulsions and epilepsy.
Immune: rheumatoid arthritis and lupus; may stimulate interferon.
Nervous: calming; pain worsened by stress or anxiety.$hr$),
('wild-yam', 'traditional_use', $hr$Indigenous North Americans used the root for colic, difficult labour, musculoskeletal pain and digestive complaints. 19th-century Eclectics called it "colic root" for intestinal, biliary and renal colic, gallstones, dyspepsia, cramping and nausea, often with cramp bark or black cohosh; also for painful menstruation, uterine irritation and menopause. Bartram described it as antirheumatic, anti-inflammatory, muscle-relaxant and cholagogue. Its hormonal reputation grew after diosgenin was used to manufacture steroid hormones in the 20th century.$hr$),

-- ============================================================
-- White Willow (87)
-- ============================================================
('white-willow', 'summary', $hr$Cool, dry salicylate bark, the original source of aspirin: for fever with aches, headaches and hot, swollen rheumatic joints.$hr$),
('white-willow', 'clinical_use', $hr$Fever: supports a healthy fever response while easing body aches, especially in flu and viral infections (seek hospital care for fevers of 39 C or above or lasting several days).
Musculoskeletal: muscular and joint rheumatism, gout and ankylosing spondylitis; hot, swollen, inflamed joints.
Pain: occasional headaches (especially hot, throbbing ones), low back pain and dental pain; recurrent headaches over two weeks need medical review.
Immune: part of integrated care for pain and inflammation in autoimmune conditions.$hr$),
('white-willow', 'energetics', $hr$Cool and dry, for pain with excess heat, dampness, congestion and swelling; drains heat downward. Growing by water, it balances fluids and clears congestion around joints. Its flexibility suits drop doses for rigid emotional states; willow flower essence for inflexibility and resentment, bringing release, optimism and fluidity.$hr$),
('white-willow', 'traditional_use', $hr$The oldest recorded analgesic; used in ancient Egypt and Greece, and by Dioscorides, Hippocrates and Galen for fever and pain. Chinese physicians used it from 500 BC for pain and fever. In Europe also as an antiemetic, to remove warts and to suppress sexual desire.$hr$),

-- ============================================================
-- Wintergreen (77)
-- ============================================================
('wintergreen', 'summary', $hr$Cooling, methyl salicylate-rich essential oil used externally only, diluted, for hot, inflamed musculoskeletal and nerve pain.$hr$),
('wintergreen', 'clinical_use', $hr$Musculoskeletal (topical): rheumatoid and osteoarthritis, rheumatic conditions, myalgia, sprains, strains, tendonitis, sciatica, tissue trauma with pain, haematoma or bruising; first-aid support for fractures and sports injuries.
Urogenital: urogenital inflammation, infective or not; diuretic.
Cardiovascular: antispasmodic and vasodilating for angina, headaches and migraine (in massage blends).
Use: diluted in massage oil only; not for diffusing, steam inhalation or internal use, because methyl salicylate is toxic.$hr$),
('wintergreen', 'energetics', $hr$Holmes: cooling, sweet, woody and pungent, clearing heat; wood and water elements, descending and stabilising. Tierra described it as warming and spicy, with affinity for liver and lungs. Psychospiritually warms and invigorates the sense of self, restoring will, power and passion and dispelling fear and paranoia.$hr$),
('wintergreen', 'traditional_use', $hr$Native American communities ate the berries and drank leaf infusions for rheumatism, headaches, fevers and sore throats, and used it in gargles, mouthwashes and poultices as an antiseptic. Still found in sports injury gels and dental products; internal use, once recommended, is no longer advised.$hr$),

-- ============================================================
-- Witch Hazel (79)
-- ============================================================
('witch-hazel', 'summary', $hr$Cooling, drying, constricting tannin-rich bark for bleeding, lax tissue and venous congestion: haemorrhoids, varicose veins, bruises, wounds and inflamed skin.$hr$),
('witch-hazel', 'clinical_use', $hr$Skin: bruises, swellings, cuts, grazes, bites, stings, boils, bedsores, burns, scalds and sunburn; weeping eczema, atopic and nappy dermatitis (not contact dermatitis); UV erythema; fragile skin after steroids; capillary fragility and chilblains; toner and anti-wrinkle; stops bleeding and nosebleeds; antiviral (influenza A, HPV, HSV-1) and antibacterial.
Venous: haemorrhoids and anal fissure (wash, compress, ointment, suppository); varicose veins, phlebitis and varicose ulcers.
Eyes: swab for tired, sore eyes; eye bath for conjunctivitis.
Respiratory: drying for excess nasal mucus, chronic catarrh, hay fever and chronic bronchitis; nasal douche; gargle for pharyngitis, tonsillitis and laryngitis.
Digestive: mouthwash for bleeding gums and ulcers; internally for stomach and intestinal ulcers and bleeding, vomiting with blood or mucus, diarrhoea, dysentery, mucus colitis, enteritis and gastritis (caution with very inflamed gut).
Reproductive: menorrhagia, uterine stagnation and prolapse; toning after miscarriage and birth; discharge, leucorrhoea and thrush; episiotomy healing.
Musculoskeletal: sprains, strains and aching muscles.
Note: distilled witch hazel has little tannin; use infusions or tinctures where astringency is needed. Too drying for dry constitutions.$hr$),
('witch-hazel', 'energetics', $hr$Cooling, drying and constricting; for relaxed, flaccid or prolapsed tissue that leaks fluids (mucus, blood, diarrhoea). Flower essence for people who push themselves to meet others' expectations.$hr$),
('witch-hazel', 'traditional_use', $hr$Native Americans used it as a snuff for nosebleeds and with flaxseed as a poultice for painful swellings and tumours; twig and leaf tea for burns, boils and wounds. Theron Pond prepared the first distillate in the 1840s, sold commercially from 1848. King's American Dispensatory (1898): tonic astringent with sedative action for haemoptysis, haematemesis, haemorrhages, diarrhoea, dysentery, excess mucus, varicose veins, phlebitis, haemorrhoids, uterine congestion, prolapsed cervix and leucorrhoea; Felter considered it unmatched in menorrhagia and post-partum haemorrhage. Grieve: tea for stomach and bowel bleeding, injected for bleeding piles, and a soaked bandage to stop a burst varicose vein.$hr$),

-- ============================================================
-- Woad / Isatis (1512)
-- ============================================================
('woad', 'summary', $hr$Bitter, cold TCM herb (ban lan gen root, da qing ye leaf, qing dai powder) that clears heat and toxicity in epidemic throat and skin infections; also studied for psoriasis.$hr$),
('woad', 'clinical_use', $hr$Respiratory: warm-type epidemic infections affecting the throat (painful, swollen, ulcerated sore throat, strep throat, mumps) with fever, sweating, aversion to heat, thick phlegm, rapid pulse and red tongue with yellow coat; root preferred for the throat. Not for cold-type illness (use licorice or platycodon) or yin-deficient chronic dry throat (use rehmannia, asparagus or dendrobium).
Skin: leaf for rashes, maculae, papules, sores and boils from deep infections (measles, meningitis, scarlet fever, erysipelas, chickenpox, monkeypox); indigo powder topically (with phellodendron, gypsum, talc or clam shell) for weeping, inflamed damp-heat skin; psoriasis (antiproliferative, anti-inflammatory, anti-angiogenic) topically or internally.
Blood and Liver heat (indigo powder): nosebleeds in febrile disease, cough with blood-streaked sputum from Liver fire, convulsions, dizziness, delirium and incoherent speech from Liver heat (not Blood deficiency); toxic sores.
Antiviral and antibacterial.$hr$),
('woad', 'energetics', $hr$Bitter and cold, entering Lungs, Heart, Stomach and the Blood level; drains heat, resolves fire toxicity and cools Blood. Leaves disperse to the surface (skin); root directs downward (throat). Indigo powder is salty and very cold, entering the Liver to cool Blood and subdue wind.$hr$),
('woad', 'traditional_use', $hr$A core Chinese herb for warm epidemic diseases affecting many people regardless of constitution. In the West, the Hippocratic corpus recommended it for wounds, ulcers and haemorrhoids, and Dioscorides applied dyer's woad leaves to dissolve oedema and tumours, heal bloody wounds, stop bleeding and cure spreading ulcers and herpes.$hr$),

-- ============================================================
-- Wormwood (97)
-- ============================================================
('wormwood', 'summary', $hr$Intensely bitter, aromatic, warming digestive and vermifuge that also lifts depressed mood and eases menstrual pain; thujone-containing, so follow dose limits.$hr$),
('wormwood', 'clinical_use', $hr$Digestive: stimulates appetite and gastric, liver and pancreatic secretions; dyspepsia, poor appetite, anorexia, debility, malnutrition and convalescence; mild gut infections and constipation from low bile or acid; anti-ulcer; enlarged spleen; hepatoprotective in hepatitis, gallbladder inflammation and obstruction (fresh leaf juice, poultice over the liver); Crohn's disease (trial: symptom relief, less steroid use).
Parasites: pinworm, roundworm and other helminths, and protozoa (malaria, leishmania, trypanosomes), at higher doses under a herbalist with diet changes.
Immune: antibacterial (S. aureus, Bacillus) and antifungal (Candida); may enhance antibiotics; sesquiterpene lactones and azulenes antitumour and anti-inflammatory.
Nervous: depression, lethargy, hopelessness (especially after severe trauma), nervous tension and headaches; neuroprotective (Alzheimer's, Parkinson's); night terrors; jaw tension.
Reproductive: amenorrhoea, delayed or scanty prolonged menses, menorrhagia and spasmodic dysmenorrhoea; tones the uterus.
Topical: sprains, strains, bruises and joint inflammation (plaster or poultice); boils, rashes, scabies, athlete's foot, slow wounds and minor infections.
Caution: thujone can cause convulsions in large doses.$hr$),
('wormwood', 'energetics', $hr$Pungent, bitter, aromatic; hot in the first degree (Dioscorides and Galen: hot and dry), though Ayurveda calls it cooling, reducing pitta and kapha. For atrophic, depressed, under-functioning tissue. Wood: encourages dreaming solutions to worries. Brooke: gives courage and fearlessness, a zest for life to the depressed and slow, and releases held anger, "shattering form and then putting it back together".$hr$),
('wormwood', 'traditional_use', $hr$One of medieval Europe's most important herbs; "bitter as wormwood" sets the Polish standard of bitterness, and German wermut echoes "worm". Theophrastus and Dioscorides noted its bitterness (absinthium may mean "unfit to drink"); Dioscorides used it for stomach pain and as an antidote to poison; Pliny as a hypnotic, laxative, emmenagogue and for eye fistulas. The 19th-century drink absinthe could cause seizures in excess. Burned in funerals and to repel evil spirits.$hr$),

-- ============================================================
-- Yellow Dock (37)
-- ============================================================
('yellow-dock', 'summary', $hr$Cooling, bitter, astringent alterative root that gently stimulates the bowel and liver, cleanses the blood and supplies bio-available iron.$hr$),
('yellow-dock', 'clinical_use', $hr$Digestive: gentle laxative for sluggish bowels, including atony from previous laxative overuse (anthraquinones moderated by tannins; take at night, with peppermint or fennel to prevent griping; avoid long-term use); liver congestion and poor absorption (teeth-marked tongue, fullness after meals, lethargy, sallow face); stimulates bile and gastric secretions; mildly antiseptic, emodin active against MRSA.
Blood: iron-deficiency anaemia from heavy periods, poor absorption or long-term PPI use (about 30 mg iron per 100 g); combined with spirulina, nettle, dandelion leaf and ashwagandha.
Skin: acne, boils and eczema via liver and bowel cleansing.
Musculoskeletal: arthritis, rheumatism and gout.
Topical: crushed leaf poultice for nettle rash, stings, burns, scalds, boils and abscesses; decoction wash for itching, acne, bites, cuts, sunburn, aches and inflamed gums; mouthwash for gingivitis, gargle for laryngitis.
Food: young leaves in a spring cleanse.$hr$),
('yellow-dock', 'energetics', $hr$Cooling and cleansing (bitter), binding and drying (astringent); for excess heat in the gut (long red tongue with thick coating), clearing liver stagnation and promoting bile. Rich in minerals and vitamins A, C and E.$hr$),
('yellow-dock', 'traditional_use', $hr$Parkinson: dock (Lapathum, from Greek "to cleanse") is cooling and drying; leaves eaten as greens, seeds for diarrhoea, dysentery and stomach upset, roots as a gentle laxative and to "open obstructions of the blood" in jaundice; root boiled in vinegar for itch, sores and freckles. King's American Dispensatory (1898): alterative, tonic and astringent for scurvy, skin disease, scrofula, syphilis and leprosy, removing chronic lymphatic enlargements; small doses for nervous dyspepsia with flatulence; ointment for scrofulous ulcers and glandular tumours. Grieve: for rheumatism, bilious complaints, blood diseases, jaundice, liver congestion and glandular swellings.$hr$),

-- ============================================================
-- Yerba Mansa (309)
-- ============================================================
('yerba-mansa', 'summary', $hr$Warming, drying, aromatic astringent wetland plant of the Southwest, a regional panacea for damp, congested, infected mucous membranes, wounds and stagnation.$hr$),
('yerba-mansa', 'clinical_use', $hr$Respiratory: sinus congestion, nasal catarrh, rhinitis, sinusitis, sore throat, pharyngitis, tonsillitis, thick lingering post-infection mucus, damp asthma, bronchitis, wet coughs and congestion headaches (with elecampane, thyme, echinacea; add licorice or marshmallow if tissues are dry); root chewed or gargled for mouth, gum and throat infection.
Digestive: anorexia, rectal mucus, colic, dysentery, haemorrhoids, nausea after food, gastric and duodenal ulcers, colitis; convalescence after diarrhoea and gastroenteritis; malabsorption of B12, fat-soluble vitamins and bile acids (Moore).
Urinary: acute cystitis and urethritis with inflamed opening or mucus in urine; bladder complaints and stones; historically venereal disease.
Reproductive: post-partum care and bleeding, sitz baths for healing, vaginitis douche, menstrual cramps; early herpes.
Musculoskeletal: baths, poultices, balms or oil for aching muscles, sore feet, swellings and arthritis.
Skin: wash, powder, paste (with clay), poultice or salve for wounds, ulcers, burns and infected or fungal-prone wet skin (less suited to dry, cracked skin).
Immune: alterative and immune stimulant.
Sustainability: depends on protected wetlands, water tables and respect for First Nations protocols.$hr$),
('yerba-mansa', 'energetics', $hr$Warming, drying, stimulating, cleansing and protective; pungent, aromatic and sweet-astringent (Best), "a cross between camphor and eucalyptus" (Moore). Its signature is movement through stagnation (water, lymph, mucus, inflammation, waste), fitting a desert plant that lives in water-rich wetland havens.$hr$),
('yerba-mansa', 'traditional_use', $hr$Widely used across First Nations (Chumash, Dine, Pueblo, Tewa, Isleta, Paiute, Shoshone, Washoe, Akimel O'odham, Cahuilla, Ohlone, Kawaiisu, Tubatulabal, Comcaac and others), Mexican and Hispanic traditions for purification, respiratory illness, wounds, pain, gout, swelling, urinary disorders, venereal disease and post-natal care; root teas, washes, powders and poultices, leaves on burns and wounds, foot baths for fatigue, and use in sweating and ceremony. Spanish settlers used it as a liniment and blood tea. Shared with the Eclectics, who used it for colds, catarrh and sore throat; the Lloyd brothers sold Specific Medicine Anemopsis.$hr$),

-- ============================================================
-- Yerba Mate (617)
-- ============================================================
('yerba-mate', 'summary', $hr$Energising Guarani infusion with caffeine, theobromine, polyphenols and saponins: lifts fatigue and focus, supports weight management, cholesterol and cardiovascular health.$hr$),
('yerba-mate', 'clinical_use', $hr$Nervous: mental and physical fatigue and weakness (EMA and Commission E approved); focus, memory, concentration and energy with less jitteriness than coffee for some; nervous depression; fatigue headaches and some migraines (caffeine vasoconstricts). Chronic exhaustion needs rest and tonics (ashwagandha, oats, tulsi, astragalus) rather than stimulants.
Weight and metabolism: reduces appetite, raises satiety and energy expenditure, increases fat oxidation in exercise; supports weight loss in obesity.
Cardiovascular: antioxidant; inhibits LDL oxidation, protects HDL, lowers LDL; saponins reduce cholesterol absorption and synthesis; reduces blood viscosity and improves microcirculation.
Urinary: diuretic for minor urinary complaints and flushing (EMA, Commission E).
Rheumatic: antirheumatic and mildly analgesic.
Topical: wash and compress for wounds; inhibits Malassezia (dandruff, seborrhoeic dermatitis).
Caffeine about 80 mg per cup.$hr$),
('yerba-mate', 'energetics', $hr$Stimulating and uplifting (thymoleptic); caffeine and theobromine stimulate the nervous system, heart and breathing, while polyphenols (chlorogenic acid, quercetin, rutin) raise the body's antioxidant status and saponins are anti-inflammatory.$hr$),
('yerba-mate', 'traditional_use', $hr$Used ceremonially for centuries in South America as a stimulant, tonic and diuretic drink, sipped from a gourd through a filtered metal straw (bombilla), sometimes with burnt sugar and lemon; still drunk more than coffee or tea in parts of the region. Jesuit missionaries cultivated and traded it from the 16th century. Potter's Compend listed it between tea and coffee in strength, reducing tissue waste and fatigue and stimulating the mind; Remington's US Dispensatory (1918) noted a strengthening effect on the stomach, with purging and vomiting at large doses.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('violets', 198), ('white-horehound', 160), ('wild-cherry', 140), ('wild-indigo', 23), ('wild-lettuce', 130),
  ('wild-yam', 74), ('white-willow', 87), ('wintergreen', 77), ('witch-hazel', 79), ('woad', 1512),
  ('wormwood', 97), ('yellow-dock', 37), ('yerba-mansa', 309), ('yerba-mate', 617)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
