-- 513: Herbal Reality monographs -> Clinical References, batch 11 (20 HR monographs, Self-heal to Vervain)
--
-- Same format as 503-512: paraphrased summary / clinical_use / energetics / traditional_use, keyed by HR slug.
-- Thin HR entries with no traditional-use section: shatavari, sweet-flag-vacha.
-- HR data quirk: vervain dates Hildegard of Bingen to the "10th century" (she lived in the 12th); no century given here.
--
-- Idempotent: re-running updates content in place.

INSERT INTO herbal.herb_source_notes (herb_id, source_id, section_type, content)
SELECT m.herb_id, s.id, v.section_type, v.content
FROM (VALUES

-- ============================================================
-- Self-heal (2437)
-- ============================================================
('self-heal', 'summary', $hr$Cooling, mildly bitter and astringent herb (xia ku cao) that clears heat and Liver fire, softens swollen glands, soothes sore throats and heals wounds.$hr$),
('self-heal', 'clinical_use', $hr$Throat and respiratory: sore throat with or without swollen neck glands; upper respiratory infection in hot, inflamed (not cold, damp) states; gargle or mouth rinse for pharyngitis, gingivitis and mouth ulcers.
Immune: viral and microbial infections of skin, airways and lymph; antiviral against herpes simplex 1 and 2, HIV and influenza; immune-stimulating polysaccharides; lowers fevers; convalescence after fever or overexertion.
Cardiovascular and metabolic: hypertension, hyperglycaemia and hyperlipidaemia (TCM).
Endocrine: goitre.
Nervous: tension headaches linked to hypertension and stress; reduces neuroinflammation, supports mood and cognition.
Reproductive (TCM): mammary gland hyperplasia, acute mastitis and breast cancer formulas.
Eyes: eye irritation ("brightens the eyes").
Skin: first-aid wash, poultice or compress for wounds, abrasions and skin complaints.$hr$),
('self-heal', 'energetics', $hr$Cooling, mildly bitter and gently astringent; restores balance where there is heat, agitation and irritability, and tones tissue after depletion. TCM: bitter, acrid and cold, entering Liver and Gallbladder; clears Liver fire, disperses constrained heat and softens hardness (swollen glands, nodules).$hr$),
('self-heal', 'traditional_use', $hr$Recorded in China from the Eastern Han dynasty (AD 25-220) for sore throat, cooling and wound healing; used to clear Liver fire, dissipate nodules, reduce swelling and brighten the eyes (hypertension, goitre, lymphatic swellings). In Europe a renowned wound herb for ulcers, infections, inflammation and hot swellings; German Braunelle refers to throat infections with brown patches; Culpeper praised it for all ulcers and infected wounds.$hr$),

-- ============================================================
-- Senna (216)
-- ============================================================
('senna', 'summary', $hr$Potent anthraquinone stimulant laxative for short-term, occasional constipation in otherwise healthy people; not for long-term use or an inflamed gut.$hr$),
('senna', 'clinical_use', $hr$Digestive: occasional constipation and where a soft stool is needed (anal fissure, haemorrhoids) (WHO approved for short-term use); sennosides irritate the colon to drive peristalsis and limit water reabsorption. Start with the milder pods rather than the strongly purgative leaves; add ginger or fennel to prevent griping, pain and nausea.
Cautions: avoid habitual use (weakens the bowel, dependency) and inflammatory gut conditions such as Crohn's or IBS; reddish urine is harmless, but suspected blood needs medical review; reduces lactation.
Preferred long-term approaches: mucilaginous herbs (slippery elm, marshmallow), hydration, stress management, diet and exercise; rhubarb, dandelion root and licorice are gentler.
TCM doses (fan xie ye): laxative 0.5-1 g, cathartic 1-3 g, purgative 4-8 g.$hr$),
('senna', 'energetics', $hr$Bitter, sweet (also pungent) and cooling. TCM: sweet, bitter and very cold; drains downward, guides out stagnation, clears heat and purges fire in heat-accumulation constipation. Sanskrit rajavriksha, "king of trees"; Chinese name means "purgative leaf of the foreigners".$hr$),
('senna', 'traditional_use', $hr$Recorded by 9th-century Arabian physicians and in early Chinese and Ayurvedic texts; leaves taken with figs, plums and honey as a laxative. Used for ringworm and intestinal worms, halitosis and biliousness; to cleanse the gut during fasting; for fevers, catarrh, jaundice, obesity, faulty menstruation and smallpox. Culpeper: heats in the second degree and dries in the first, purges choler, phlegm and melancholy, cleanses brain, heart, liver and spleen, and helps melancholy. Levy: pods soaked seven hours in cold water with a pinch of ginger as a cleansing tonic.$hr$),

-- ============================================================
-- Shatavari (852)
-- ============================================================
('shatavari', 'summary', $hr$Cooling, moistening Ayurvedic rasayana, the foremost female reproductive tonic for fertility, menstrual regulation, lactation and menopause; also soothes hot, dry mucosa.$hr$),
('shatavari', 'clinical_use', $hr$Gynaecology: menstrual regulator for dysmenorrhoea, menorrhagia and irregularity (excess pitta heat in the blood); fertility, conception and uterine strength; helps prevent miscarriage; menopause with hot flushes, irritability, poor memory and dryness; balances oestrogen (shatavarin and sarsapogenin are hormone precursors, not phyto-oestrogens); vaginal dryness.
Lactation: stimulates prolactin and milk flow.
Digestive: colitis, Crohn's and dysentery with bleeding (active against Entamoeba histolytica); hyperacidity with sour reflux and burning; bleeding ulcers and gastritis.
Respiratory: dry coughs, sore throat and coughing blood from heat and dryness.
Urinary: cystitis, burning, smelly urine and haematuria; diuretic.
Male: low and irregular sperm count.
Anabolic and immune: builds muscle and blood (mamsa dhatu), nourishes ojas, immune support including in cancer; adaptogen acting on the pituitary and HPA axis.
Nervous: nourishes majja dhatu; calms nerves and vata disorders (spasm, pain, insomnia).$hr$),
('shatavari', 'energetics', $hr$Sweet, bitter, unctuous and cooling; mucilaginous for hot, dry, irritated mucosa; strongly anti-inflammatory (steroidal glycosides such as diosgenin). Name means "a hundred roots" or "she who has a hundred husbands", reflecting its fame as a female tonic. Affinity for shukra, rasa, mamsa and majja dhatus.$hr$),

-- ============================================================
-- Shepherd's Purse (71)
-- ============================================================
('shepherds-purse', 'summary', $hr$Warm, dry, astringent haemostatic, one of the best herbs for heavy menstrual and post-partum bleeding, and a urinary diuretic.$hr$),
('shepherds-purse', 'clinical_use', $hr$Reproductive: menorrhagia (supported by a recent trial), bleeding between periods, dysfunctional bleeding with fibroids, erratic bleeding at menarche and menopausal flooding, endometriosis; poor uterine tone with dark, clotted blood; congestive dysmenorrhoea (with cramp bark for pain); delivery of the placenta and post-partum haemorrhage; uterine and bladder prolapse; leucorrhoea and candida (with calendula and white deadnettle); PMS.
Urinary: diuretic and antimicrobial for UTI and cystitis; uric acid, gravel and gout; haematuria; weak bladder (with couch grass, marshmallow leaf and corn silk).
Digestive: diarrhoea, dysentery, intestinal bleeding and haemorrhoids.
Cardiovascular: amphoteric on blood pressure (one of few herbs that can raise it in lax, flaccid states); oedema; varicose veins and haemorrhoids.
Topical: nosebleeds (soaked cotton), superficial burns, wounds, bruises and varicose veins.$hr$),
('shepherds-purse', 'energetics', $hr$Warm, dry and constricting; moves blood, suited to dark, slowly oozing, stagnant bleeding (unlike cooling yarrow for bright red haemorrhage). For depressed, stagnant, damp tissue; tones vessels, uterus, bladder and gut. Emotionally for people who give too much and deplete themselves, highly strung and doing the work of two or three, helping set boundaries.$hr$),
('shepherds-purse', 'traditional_use', $hr$Culpeper (1653): all fluxes of blood from wounds, bloody urine, spitting blood and to stop the menses. King's American Dispensatory (1898): mildly stimulating, astringent and diuretic, fresh herb more active; haematuria, urinary urgency and deposits, amenorrhoea, chronic menorrhagia, bleeding piles, chronic diarrhoea and dysentery. Fresh bruised herb applied to bruises, strains, rheumatic joints and piles. Fluid extract used to staunch battlefield wounds in World War I. Grieve: one of the best specifics for haemorrhage of stomach, lungs, uterus or kidneys.$hr$),

-- ============================================================
-- Shiitake (226)
-- ============================================================
('shiitake-mushroom', 'summary', $hr$Sweet, neutral nourishing mushroom and qi tonic: immune modulator and cancer adjuvant (lentinan), with cholesterol, blood pressure and gut benefits.$hr$),
('shiitake-mushroom', 'clinical_use', $hr$Cancer: inhibits tumour proliferation and induces apoptosis; with chemotherapy may enhance effect, improve quality of life and immune function and reduce neutropenia (lentinan licensed for stomach cancer in Japan; AHCC widely used).
Immune: raises T and NK cells, modulates macrophages, dendritic cells and cytokines, increases secretory IgA and interferon-gamma; antiviral (HIV, hepatitis, HPV) and selectively antibacterial; candida.
Cardiovascular and metabolic: eritadenine lowers cholesterol; reduces triglycerides, blood pressure and weight gain; ergothioneine and other antioxidants.
Digestive: poor appetite and bloating; modulates gut microbiota.
Nutrition: low fat, rich in protein, fibre, B vitamins, vitamin D2 and copper.$hr$),
('shiitake-mushroom', 'energetics', $hr$Sweet and neutral in East Asian medicine: a gentle, nourishing tonic for regular use, strengthening the Spleen and Stomach and so qi, Blood and wei qi (immunity); also said to reduce dampness and phlegm.$hr$),
('shiitake-mushroom', 'traditional_use', $hr$Called shiitake in Japan (mushroom of the shii tree) and xiang gu, "fragrant mushroom", in China; used for millennia in food and medicine as a qi tonic for strength, digestion, circulation and immunity, and to support fluid metabolism.$hr$),

-- ============================================================
-- Siberian Ginseng / Eleuthero (9)
-- ============================================================
('siberian-ginseng', 'summary', $hr$Gentle adaptogen for physical and mental stress, stamina and recovery; milder than Panax ginseng, though it can over-stimulate sensitive people.$hr$),
('siberian-ginseng', 'clinical_use', $hr$Stress and performance: athletic training, exams, overwork, illness or long-term stress; convalescence; chronic fatigue (with caution, may over-stimulate); ADHD in a formula; sometimes insomnia; suitable for the elderly as a general vitality tonic.
Immune: frequent infections once other causes are excluded, used preventively or in convalescence rather than during acute infection; complementary support alongside chemotherapy.
Cardiovascular: lowers cholesterol and improves oxygenation (supporting athletic performance); traditional caution with high blood pressure.$hr$),
('siberian-ginseng', 'energetics', $hr$A gentle adaptogen that fortifies the body through brief periods of stress, gently increasing energy and stamina while supporting regular sleep.$hr$),
('siberian-ginseng', 'traditional_use', $hr$Used in Eastern medicine for thousands of years, with related species in TCM, for oedema, joint and low back pain, bronchitis, insomnia, anorexia, hernia and paralysis, and for vitality, libido, memory and longevity. Studied in the Soviet Union from the 1950s to boost workers, Olympic athletes and cosmonauts; added to the Soviet pharmacopoeia, with about 3 million regular users by 1976.$hr$),

-- ============================================================
-- Slippery Elm (92)
-- ============================================================
('slippery-elm', 'summary', $hr$Cooling, moistening, nutritive demulcent bark that coats and heals inflamed gut and skin; overharvested, so use sustainable stock or substitute marshmallow root.$hr$),
('slippery-elm', 'clinical_use', $hr$Digestive: gastric and duodenal acidity and ulcers, heartburn and reflux; gastritis, enteritis, haemorrhoids, diarrhoea, dysentery; chronic and acute constipation as a bulk laxative; IBD, Crohn's and diverticular disease with a herbalist; nutritive food in convalescence.
Respiratory: dry, unproductive coughs; pharyngitis, pneumonia and pleurisy.
Skin: burns, scalds, abrasions, infected or inflamed wounds, boils and abscesses; powdered bark with hot water or glycerine as a drawing poultice for abscesses, whitlows, splinters, thorns and sting remnants.
Sustainability: not for home use unless sustainably sourced; marshmallow root powder works equally well.$hr$),
('slippery-elm', 'energetics', $hr$Cooling and moistening, for dry, atrophic or inflamed conditions; both soothing and astringent. Mucilage (similar to linseed's) coats linings so damaged tissue can repair, and draws heat, infection and debris out of wounds and mucosa.$hr$),
('slippery-elm', 'traditional_use', $hr$Bark applied externally to burns, ruptures, skin complaints and wounds; considered one of the best internal and external demulcents, lubricating and soothing the alimentary mucosa and relieving intestinal irritation, and said to quieten the nerves.$hr$),

-- ============================================================
-- Solomon's Seal (1252)
-- ============================================================
('solomons-seal', 'summary', $hr$Moistening, nourishing rhizome, a leading tonic and anti-inflammatory for connective tissue, joints, tendons and ligaments, and for dryness of mucous membranes.$hr$),
('solomons-seal', 'clinical_use', $hr$Musculoskeletal: acute injuries and chronic wear: broken bones, sprains, tendon and ligament injuries, tendonitis, herniated discs, repetitive strain, dry, creaking or grinding joints, osteoarthritis and joints stiff after sitting; normalises tendons and ligaments whether too tight or too lax (hypermobility or stiffness); bruising. Combine with gotu kola, prickly ash or cayenne, St John's wort for nerve impingement (sciatica, carpal tunnel), horsetail for bone and cartilage, mullein root for low back, arnica, willow or birch for injuries.
Immune: joint pain and damage in rheumatoid arthritis, lupus and Lyme disease.
Pelvic and urinary: uterine, bladder or rectal prolapse; testicular infertility from atrophy; leucorrhoea and menorrhagia; urinary and vaginal dryness; ovarian support.
Digestive: dry, inflamed gut, Crohn's and ulcerative colitis; irritable bowel with burning; portal congestion and haemorrhoids; dry constipation; stimulates bile.
Respiratory: dry, sticky mucus and dry cough.
Skin: dry eczema and psoriasis; softens scar tissue.
Cardiovascular: contains only small amounts of convallarin; may calm heart rhythm; aches from statins.
TCM: yu zhu for dry sinews, back pain and yin-deficient constipation; huang jing for Kidney qi deficiency and wasting conditions with thirst, including diabetes.$hr$),
('solomons-seal', 'energetics', $hr$Moistening, nourishing and toning: for systemic dryness and deficiency (people who run hot and have burned off their protective layers, constitutionally dry types, dryness from menopause, COVID or chronic dehydration). Pain with dryness is the key indication.$hr$),
('solomons-seal', 'traditional_use', $hr$Used in Europe since at least 70 AD: Dioscorides applied it to wounds and facial spots. Later European texts describe poultices, plasters and infused wine for broken bones, dislocations, bruising and inflammation in people and livestock. Late 19th and early 20th-century homeopathic and Eclectic texts used it internally as a mucous membrane tonic, for leucorrhoea and menorrhagia, gut inflammation and as a venous tonic.$hr$),

-- ============================================================
-- St John's Wort (81)
-- ============================================================
('st-johns-wort', 'summary', $hr$Sunny, warm, dry restorative nervine for depression combined with exhaustion and tension, nerve pain and injury, menopause, and (as red oil) wounds and burns.$hr$),
('st-johns-wort', 'clinical_use', $hr$Nervous: mild to moderate depression, especially with anxiety, fatigue, seasonal affective disorder, PMS or chronic pain; anxiety, restlessness and insomnia; obsessive compulsive disorder; convalescence after concussion or trauma; chronic fatigue (with Asian tonics); inhibits reuptake of serotonin, noradrenaline, dopamine and GABA; raises nocturnal melatonin.
Nerve pain and injury: neuralgia, facial neuralgia, nerve injuries with residual pain and spasm, injuries to the sacrum and coccyx, traumatic shock; internally and as oil.
Reproductive: perimenopause and menopause (hot flushes, low energy, anxiety, depression); menstrual cramps and PMS; aids hormone clearance via the liver.
Digestive: oesophagitis, gastritis and peptic ulcer; intestinal colic and IBS; bitter liver support.
Immune: enveloped viruses (herpes, shingles, chickenpox, Epstein-Barr, cytomegalovirus, viral hepatitis); antibacterial including S. aureus.
Skin: red infused oil for wounds, bruises, burns, cold sores, shingles; stimulates granulation tissue.
Other: cramps, bedwetting.$hr$),
('st-johns-wort', 'energetics', $hr$Warm and dry, associated with the sun and harvested near midsummer (St John's day); deeply restorative yet relaxing, and uplifting, bringing brightness and optimism. Its value lies where tension and exhaustion combine. Bitter, supporting liver and kidney elimination.$hr$),
('st-johns-wort', 'traditional_use', $hr$Used since the 1st century AD by Galen, Pliny and Hippocrates for ulcers, burns, wounds, abdominal pain and infections. In Europe renowned for spasmodic cramps, nervous tension and insomnia, and for melancholy rooted in depletion and fatigue; a tonic in convalescence after concussion or trauma; for menstrual, muscular and neuralgic cramps.$hr$),

-- ============================================================
-- Sundew (126)
-- ============================================================
('sundew', 'summary', $hr$Small carnivorous plant, an antispasmodic, antitussive expectorant for dry, spasmodic, irritable coughs such as whooping cough and asthma; caustic juice for warts.$hr$),
('sundew', 'clinical_use', $hr$Respiratory: dry, hyperreactive, spasmodic coughs, often with fever: whooping cough, measles cough, chronic bronchitis, spasmodic asthma and early tuberculosis; profound dryness of airway mucosa with vagal irritation; with thyme and butterwort in paediatric whooping cough syrups, with grindelia or lobelia for asthma, with gelsemium or wild cherry for reflex coughs. Excess can worsen cough or cause nausea.
Digestive: flatulence, catarrhal or ulcerous stomach conditions, especially retching triggered by coughing; pepsin-like enzymes; naphthoquinones (plumbagin) antimicrobial for dysentery.
Nervous: calms an overactive sympathetic nervous system.
Skin: caustic fresh juice for warts and corns (buffered with milk for sunburn and hyperpigmentation); head lice; plumbagin solution against fungal (Microsporum) infections.$hr$),
('sundew', 'energetics', $hr$Paradoxical: its "dew" increases under strong sun, and it is biphasic, causing in excess what it relieves. Culpeper placed it under the Sun and Cancer (heat with moisture); Gerard called it hot and dry in the fourth degree; TCM (D. burmannii) treats it as cooling to neutral, clearing Lung heat and phlegm-heat and toxic heat in lungs and gut. Prized by alchemists.$hr$),
('sundew', 'traditional_use', $hr$Used for consumption, chronic wheezing, breathlessness and "salt rheum"; Irish and British folk decocted the leaves in asses' milk for whooping cough and asthma, and used it for fainting and "faintness of the heart" and jaundice. South African D. capensis for syphilis, eye and ear infections, liver pain, morning sickness and as a tranquilliser; Malagasy D. madagascariensis for fever and dysentery; Indian species in Swarnabhasma (gold ash) as an alterative and anti-syphilitic and for blisters. Eclectics and Physiomedicalists used it for dry airways with nervous irritation; early 20th-century French practitioners built tailored cough formulas around it.$hr$),

-- ============================================================
-- Sweet Flag / Vacha / Calamus (2752)
-- ============================================================
('sweet-flag-vacha', 'summary', $hr$Warm, dry, penetrating Ayurvedic rhizome ("speech") that clears mental fog and damp congestion, sharpening concentration, memory and speech.$hr$),
('sweet-flag-vacha', 'clinical_use', $hr$Mind and nerves: mental sluggishness, stagnant depression and poor concentration; memory and recall; speech difficulties and childhood developmental problems; recovery from stroke, loss of speech and epilepsy; nervous stimulant.
Digestive: aromatic carminative for dyspepsia, flatulence, borborygmus and fermentation; calms gastric nerves.
Respiratory: damp, wet coughs; throat obstructions; sinus congestion, nasal polyps and rhinitis.
Urinary: gravel and urinary infections.
Antispasmodic, analgesic and anti-inflammatory in the digestive, respiratory and urinary systems (beta-asarone).$hr$),
('sweet-flag-vacha', 'energetics', $hr$Warm, drying, penetrating, pungent and stimulating, opposing sluggish, heavy, wet, congested conditions, much as it grows in marshland. Its essential oils concentrate on the mind, "scraping" stagnation from the subtle channels and opening the mind to receive and recall information.$hr$),

-- ============================================================
-- Tansy (161)
-- ============================================================
('tansy', 'summary', $hr$Bitter, aromatic, thujone-rich herb, historically a vermifuge but now used externally only, for scabies, lice and as an insect repellent.$hr$),
('tansy', 'clinical_use', $hr$External (current practice): scabies (compress, oil, tincture or cream); lice and fleas; insect repellent sprays, balms and sachets (with lavender, rose geranium, elder leaf or lemongrass); bruises, sprains, rheumatic pain; ointment for pruritus ani.
Internal (historical, now discouraged because of thujone toxicity): roundworm and threadworm; carminative, antispasmodic and bitter digestive; choleretic (caffeic acid) for liver and gallbladder disorders; emmenagogue. Safer alternatives: cramp bark, aniseed, fennel or angelica for spasm; garlic, wormwood, gentian, thyme, calendula and others for worms (several contain thujone and need guidance in children); dandelion, gentian or artichoke as bitters.
Contraindicated in pregnancy (abortifacient).$hr$),
('tansy', 'energetics', $hr$Bitter, calming, cooling and clearing, moving physical and emotional stagnation. Up to 81% thujone in the oil (convulsant when ingested). Flower essence for the indecisive, indifferent or sluggish who avoid pressure, connecting them with inner strength and direction.$hr$),
('tansy', 'traditional_use', $hr$A strewing herb against flies, rubbed on meat to repel insects. Culpeper recommended it to women wanting children and against miscarriage (contrary to modern concerns), fried with eggs in spring to clear winter phlegm, seed and juice for children's worms, and root for gout; tansy cakes were eaten at Easter after Lent. King's American Dispensatory (1898): small cold doses as a tonic in convalescence, dyspepsia, flatulence, hysteria and jaundice; warm infusion as diaphoretic and emmenagogue; seeds for worms; fomentations for swellings and painful periods. Grieve noted large doses cause violent vomiting and purging.$hr$),

-- ============================================================
-- Tea Tree (302)
-- ============================================================
('tea-tree', 'summary', $hr$Warming, drying, strongly antimicrobial essential oil, used diluted and topically only, for bacterial and fungal skin, oral and minor wound infections.$hr$),
('tea-tree', 'clinical_use', $hr$Skin: stings, minor wounds and burns; boils, furuncles and mild bacterial acne (P. acnes); athlete's foot, nail fungus (onychomycosis) and dandruff; verrucae, warts, cold sores and molluscum contagiosum (with iodine); insect bites; head lice deterrent; supports wound healing; antipruritic and analgesic.
Oral: mouthwash for gingivitis, bleeding gums, oral thrush and bad breath (not swallowed).
Respiratory: diluted chest rub for coughs and colds (expectorant, diaphoretic).
Gynaecological: short-term diluted use for thrush and vaginal infections (pessaries), as it can disturb vaginal pH.
Antimicrobial: disrupts bacterial and fungal membranes, effective against MRSA.
Cautions: always dilute (neat oil can cause dermatitis); not for internal use.$hr$),
('tea-tree', 'energetics', $hr$Warming, drying and slightly stimulating (rubefacient), dispersing stagnation and infection; suited to infected, damp or suppurating skin. Associated with purification, cleansing and protection.$hr$),
('tea-tree', 'traditional_use', $hr$Used for thousands of years by Aboriginal Australians as crushed-leaf poultices for wounds, infections and skin conditions and as steam inhalation for colds. Named after Captain Cook's crew reputedly brewed tea from it in 1770 (no reliable record of traditional internal use). Arthur Penfold's 1920s studies of its antimicrobial oil made it a globally popular antiseptic.$hr$),

-- ============================================================
-- Thuja (201)
-- ============================================================
('thuja', 'summary', $hr$Stimulating antiviral, antifungal resolvent for chronic viral infections, warts, polyps and abnormal growths; thujone-containing, so use with care and never in pregnancy.$hr$),
('thuja', 'clinical_use', $hr$Immune: chronic viral infections and prevention (with echinacea and wild indigo); herpes and some influenza strains; adjuvant in infectious disease and colds.
Growths: warts and verrucae (repeated tincture application over weeks), nasal polyps (painted daily, with a snuff), fibroids, endometriosis lesions, prostatic enlargement; virally linked cancers (oral and throat squamous cell, cervical, melanoma, lymphoma) and pelvic cancers under specialist care.
Skin: tinea, ringworm, molluscum, eczema, psoriasis, itchy skin; salves for wounds, bedsores and cancerous ulcers.
Respiratory: stimulating expectorant and diaphoretic; bronchitis with cardiac weakness (BHP); sinusitis.
Urinary: diuretic; urinary infection, urethritis, bedwetting and incontinence from poor muscle tone.
Reproductive: uterine stimulant for amenorrhoea; contraindicated in pregnancy.
Musculoskeletal: rheumatic and arthritic pain; gout (with burdock, celery seed and yarrow).
Nervous: tonic, stimulating nervine (with oat straw).$hr$),
('thuja', 'energetics', $hr$Stimulating and resolvent for lymphatic stagnation, valued in skin and mucosal conditions; the rot-resistant, long-lived, protective tree (some over 1,000 years) mirrors its strong defence against pathogens. Foliage can irritate skin; thujone demands respect.$hr$),
('thuja', 'traditional_use', $hr$In 18th-century Quebec, leaves pounded with grease were boiled into a salve for rheumatic pain; the Iroquois used it for coughs and intermittent fevers. Ellingwood wrote enthusiastically of it for gangrenous ulcers, blood dyscrasias and abnormal growths; in the US Pharmacopoeia 1882-1894 as a uterine stimulant and diuretic. Physiomedicalists used it for cancers, amenorrhoea and venereal warts, and with witch hazel for eczema. In the British Extra Pharmacopoeia (1885, 1892) for warts and fungoid granulations, internally for amenorrhoea, pulmonary catarrh and worms; also historically to counter smallpox vaccination effects.$hr$),

-- ============================================================
-- Thyme (59)
-- ============================================================
('thyme', 'summary', $hr$Warming, drying, antimicrobial culinary herb: a calming expectorant and antispasmodic for coughs, especially in children, and a carminative that balances gut flora.$hr$),
('thyme', 'clinical_use', $hr$Respiratory: dry irritating coughs in children; coughs with tightness or wheeze; productive coughs with lung infection, chronic catarrh and tough phlegm; asthma; whooping cough, bronchitis and pneumonia; steam inhalation of the fresh plant; thymol and carvacrol relax airway spasm and promote mucociliary clearance.
Immune: antibacterial, antifungal and antiviral (influenza, herpes simplex, rhinovirus); fresh herb or strong solution for gum, throat and larynx infection.
Digestive: dyspepsia, colic, flatulence and diarrhoea (tannins); sluggish, cold, bloated digestion; prebiotic, rebalancing dysbiosis and after antibiotics; reduces inflammation and barrier dysfunction in IBD; enteric infections; mild bitter.
Mouth: cooled tea mouthwash for gingivitis, bleeding gums and halitosis; gargle for sore throat and tonsillitis.
External: massage oils and liniments for aching joints, muscle pain, cuts and wounds; infected wounds and fungal skin infections.
Mind: clears mental fog and inertia in depressive, stagnant states.$hr$),
('thyme', 'energetics', $hr$Warming and drying, for cold, damp or stagnant tissue; a warming stimulant for the lungs that expels and dries mucus. Sharp, penetrating scent; hot, dry plants are said to strengthen boundaries, drying leaky mucosa and toning tissue. Rekindles digestive fire. Contains rosmarinic acid (antioxidant).$hr$),
('thyme', 'traditional_use', $hr$A popular calming cough syrup. Thyme tea with honey or sugar was prescribed for whooping cough, sore throats, bronchitis, asthma, pneumonia and children's diarrhoea, and for colic, IBS, dyspepsia and fever in colds. In the Mediterranean a cup was drunk after heavy, greasy meals. Old herbals said it would "purge phlegm" and ease expectoration of tough phlegm. Topically for infected wounds, fungal infections and as a gargle.$hr$),

-- ============================================================
-- Tulsi / Holy Basil (13)
-- ============================================================
('tulsi', 'summary', $hr$Warming, pungent, sacred Ayurvedic adaptogen that clears the mind while calming nerves, relieves congestion and supports respiratory and digestive health.$hr$),
('tulsi', 'clinical_use', $hr$Nervous: mental clarity with calm; brain fog and exhaustion after trauma, depression or anxiety; mild depression (thymoleptic); tension and congestion headaches; insomnia; memory, concentration and protection from cognitive decline and neuroinflammation.
Stress: adrenal support, lowers cortisol; stress-related high blood pressure and tension headaches.
Respiratory: expectorant for wheezing and chest tightness in asthma; bronchitis, rhinitis and respiratory allergy; hot tea clears mucus and induces sweating in fevers; grief held in the lungs.
Immune: antibacterial, antiviral and antifungal; chronic and recurrent infection; protects healthy cells during chemotherapy; downregulates histamine in asthma, hay fever and rhinitis; antioxidant and anti-inflammatory.
Digestive: sluggish digestion and bloating (reduces ama); stress-related digestive complaints.
Beverage: a stimulating yet clarifying alternative to coffee or tea.$hr$),
('tulsi', 'energetics', $hr$Warming and pungent; sattvic, promoting light, love and spiritual clarity, increasing prana and sensory acuity. Reduces kapha and vata, increases pitta; affinity for respiratory, nervous and circulatory systems. Clears damp stagnation, relieves nervous constriction and prevents exhaustion by restoring tone.$hr$),
('tulsi', 'traditional_use', $hr$Sacred in India, grown around temples and courtyards to purify and protect, and widely eaten as food, drink and medicine. Leaves used in fever management including in children, for digestion and bloating, respiratory infection and circulation; chewed for stomach complaints, mixed with honey for coughs, or taken as fresh leaf juice.$hr$),

-- ============================================================
-- Turmeric (203)
-- ============================================================
('turmeric', 'summary', $hr$Warming, drying spice and potent anti-inflammatory that kindles digestion, moves qi and blood, supports the liver and gut, and eases chronic inflammatory and pelvic conditions.$hr$),
('turmeric', 'clinical_use', $hr$Digestive: indigestion, dyspepsia, colic and IBS; inflammatory bowel disease (ulcerative colitis, Crohn's) and gut barrier dysfunction; prebiotic, restoring the microbiome after antibiotics or illness; bowel cancer support; stimulates bile, helps dissolve and prevent gallstones; detoxification from drugs and alcohol (use reputable sources and correct doses to avoid rare liver injury).
Inflammation and immunity: arthritis and rheumatic conditions worse in cold and damp; dermatitis, eczema, urticaria, psoriasis and acne; curcumin downregulates NF-kB and COX-2; modulates macrophages, NK and T cells for low or overactive immunity; allergies.
Reproductive: pelvic inflammation and stagnation, fibroids, cysts, endometriosis, dysmenorrhoea and amenorrhoea, abnormal discharge; pain relieved by a hot water bottle; purifies breast milk.
Circulation: warming circulatory stimulant like ginger and pepper.
Topical: bruises, infections, swellings, mastitis and sprains (stains everything).
Diet: regular culinary use as in India.$hr$),
('turmeric', 'energetics', $hr$Warming and drying; Ayurveda: deepana (kindles agni) and pachana (digests ama), relieving stagnation and metabolic congestion; favoured for pitta-kapha conditions mixed with bitters. TCM: warming, moves qi and Blood, clears damp-heat and relieves pain, best for inflammation rooted in stagnation rather than deficiency.$hr$),
('turmeric', 'traditional_use', $hr$One of Ayurveda's most valued remedies, heating and drying, moving circulation and clearing ama from the lower abdomen and pelvis. In India a stomachic, tonic and blood purifier for poor digestion, fevers, skin conditions, pregnancy vomiting and liver disorders; externally for conjunctivitis, infections, sprains, arthritis, haemorrhoids, eczema and wounds. TCM: rhizome for chest and abdominal pain, jaundice, frozen shoulder, amenorrhoea and post-partum pain from stasis; the cooler tuber for hot conditions such as viral hepatitis. Thai uses include ulcers, haemorrhage, skin disease, ringworm and colds; earlier Western herbalism used it as a digestive stimulant and for jaundice.$hr$),

-- ============================================================
-- Usnea (112)
-- ============================================================
('usnea', 'summary', $hr$Cooling, drying tree lichen, a strong antimicrobial and immune tonic for respiratory, skin and urinary infections, especially gram-positive bacterial ones.$hr$),
('usnea', 'clinical_use', $hr$Respiratory: colds, flu, sinusitis, laryngitis, sore and strep throat, bronchitis, pneumonia and tuberculosis (serious cases under care); hot, green or yellow phlegm with inflammation and wheeze; asthma; throat or nasal spray of diluted tincture.
Immune: gram-positive bacteria (Streptococcus, Staphylococcus), H. pylori, biofilm inhibition; immune tonic in acute and chronic deficiency and viral infection; antipyretic; antifungal and antiparasitic (tinea, protozoa, trichomonas); cytotoxic and antineoplastic in integrative cancer care.
Digestive: gastric ulcers, digestive weakness and atony, gastric inflammation, diarrhoea, dysentery and haemorrhage; mild oral and pharyngeal inflammation (Commission E).
Skin: infused oil, salve, powder or diluted tincture for cuts, scratches, grazes, infected wounds, impetigo, ringworm, athlete's foot, ulcers, acne, cellulitis, eczema, mastitis skin damage, burns and surgical incisions; fresh lichen as an emergency wound dressing.
Urogenital: UTIs; candida and vulvovaginitis as a peri-wash or sitz bath.$hr$),
('usnea', 'energetics', $hr$Bitter, neutral to cooling and drying, slightly sweet (polysaccharides) and tonifying; removes heat and dampness from tissue; affinity for reproductive, respiratory, lymphatic and immune systems. TCM: enters Lung and Liver; clears toxic heat, lung wind-heat and phlegm-heat, opens the airways, and tonifies the immune system.$hr$),
('usnea', 'traditional_use', $hr$Used for infections for thousands of years; Hippocrates prescribed it for uterine and urinary disorders. Native Americans applied fresh lichen compresses to prevent infection and gangrene. Used across Europe, Asia and Russia as an antiseptic, anti-inflammatory and antipyretic. Unani medicine: heart conditions, inflammation, appetite and digestion, breastfeeding inflammation (paste), bladder infections, painful urination, retention and oedema. TCM (song luo): liver detoxifier, malaria, wounds, snakebite, coughs, and powder for burns.$hr$),

-- ============================================================
-- Valerian (145)
-- ============================================================
('valerian', 'summary', $hr$Warming, acrid, pungent sedative and antispasmodic for insomnia, anxiety and stress-driven muscle and gut spasm; paradoxically stimulating for some people.$hr$),
('valerian', 'clinical_use', $hr$Sleep: improves sleep quality and length and reduces waking, especially when tension or anxiety cause insomnia, or overstimulation with exhaustion.
Nervous: anxiety, stress, agitation and nervous overexcitability; tension headaches, neuralgia, nervous spasms; epilepsy and convulsive conditions; restorative in debility, fatigue and convalescence. If too stimulating, substitute skullcap, hops or passionflower.
Musculoskeletal: muscle tension, spasm and cramps aggravated by stress.
Digestive: nervous indigestion, IBS, colic and cramping; reflux (with meadowsweet or marshmallow leaf).
Cardiovascular: palpitations, chest tightness and high blood pressure from nervous overstimulation (with hawthorn).
Reproductive: dysmenorrhoea and uterine spasm worsened by stress.$hr$),
('valerian', 'energetics', $hr$Warming, slightly drying and relaxing; acrid and pungent, relieving constriction and spasm. Wood calls it a paradoxical sedative: it stimulates circulation and nerves while relaxing tension, dispersing stagnant nervous energy rather than suppressing it, which is why some feel it as stimulating. Valerenic acid enhances GABA. Name from Latin valere, "to be strong, healthy".$hr$),
('valerian', 'traditional_use', $hr$A European sedative since the 16th century and a prescription medicine in the 19th and early 20th centuries; valued for epilepsy in the Middle Ages. In the 20th century regarded as a nervine tonic for sleeplessness, nervous unrest, stress, neuralgia and epilepsy. Graeco-Roman physicians saw it as warming and stimulating: diuretic, digestive, menstrual stimulant, expectorant and wound cleanser. Culpeper placed it under Mercury (nerves, movement and circulation). Related species used in North America and Asia.$hr$),

-- ============================================================
-- Vervain (146)
-- ============================================================
('vervain', 'summary', $hr$Cooling, bitter restorative nervine that relaxes the autonomic nervous system, lifts post-viral and burnout depression, supports the liver and breaks fevers.$hr$),
('vervain', 'clinical_use', $hr$Nervous: acute anxiety and depressive states; burnout with low mood; lack of motivation, energy and joy after viral illness such as influenza; nervous irritability; one of the best autonomic relaxants where stress, trauma and burnout are involved (with motherwort and skullcap, plus restoratives such as oat straw or ashwagandha); tics, palsy and Tourette's (Wood); historically epilepsy.
Fever: diaphoretic in early fever (with elderflower and peppermint).
Digestive and liver: bitter liver tonic; cirrhosis, jaundice and persistent viral liver infection (with milk thistle, dandelion root and burdock); colitis and dyspepsia.
Reproductive: uterine tonic; amenorrhoea and dysmenorrhoea with constriction; premenstrual tension and second-half-of-cycle problems; menstrual migraine; pain from cold or atrophic uterus.
Mouth: decoction mouthwash for gingivitis and mouth inflammation.
Large doses may cause a chill.$hr$),
('vervain', 'energetics', $hr$Cooling and dry, deeply restorative; relaxant and antispasmodic, opening circulatory channels; cleansing and relaxing to the viscera (liver, gallbladder and kidney channels), externalising heat and toxicity. Brooke: strengthens and focuses phlegmatic people who lose boundaries in deep emotion. Stableford: a facilitator of change for scattered disharmony from over-striving, anxiety and competitiveness.$hr$),
('vervain', 'traditional_use', $hr$A sacred plant of the Druids, Greeks, Romans and Celts, used to cleanse temple altars, and medicinally for womb pain and confinement. Fyfe reported it curing long-standing epilepsy; well established for depression from hormonal anxiety, chronic stress or angry melancholy (excess black bile). Hildegard of Bingen classed it as cooling and used it for swollen, inflamed throats, ulcers, jaundice and tooth and gum infections. Also for menstrual pain.$hr$)

) AS v(slug, section_type, content)
JOIN (VALUES
  ('self-heal', 2437), ('senna', 216), ('shatavari', 852), ('shepherds-purse', 71), ('shiitake-mushroom', 226),
  ('siberian-ginseng', 9), ('slippery-elm', 92), ('solomons-seal', 1252), ('st-johns-wort', 81), ('sundew', 126),
  ('sweet-flag-vacha', 2752), ('tansy', 161), ('tea-tree', 302), ('thuja', 201), ('thyme', 59),
  ('tulsi', 13), ('turmeric', 203), ('usnea', 112), ('valerian', 145), ('vervain', 146)
) AS m(slug, herb_id) ON m.slug = v.slug
CROSS JOIN herbal.sources s
WHERE s.short_name = 'herbal_reality'
ON CONFLICT (herb_id, source_id, section_type) DO UPDATE SET content = EXCLUDED.content;
