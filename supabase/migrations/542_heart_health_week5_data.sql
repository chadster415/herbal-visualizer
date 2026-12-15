-- Migration 542: Herbal Heart Health - Week 5 - Arrhythmia, Heart Failure, Stroke and Long COVID - Data
-- Source: ~/Obsidian/Obsidian Vault/Classes/Herbs with Rosalee/Herbal Heart Health/Week 5 - Arrhythmia, Heart Failure, Stroke and Long COVID.md
-- Presenter: Richard Mandelbaum RH
-- class_name: 'Herbal Heart Health - Week 5 - Arrhythmia, Heart Failure, Stroke and Long COVID'
-- source_blocks are the verbatim slide titles + bullets (image embeds dropped), grouped by topic.
--
-- Herb normalizations applied:
-- "Oat straw (Avena sativa)" -> Oat, straw (id=2287)
-- "Nettles" -> Nettle leaf (id=43)
-- "Night-blooming cactus / cereus (Selenicereus grandiflorus)" -> Night-Blooming Cereus (id=2616)
-- "Yan Hu Suo (Corydalis yanhusuo)" -> Corydalis (id=2228), as in earlier class notes
-- "Dang gui" -> Dong Quai (id=1009)
-- "Ren Shen" -> Ginseng (id=14); "Mai Dong" -> Ophiopogon Tuber (id=1579)
-- "Huang Lian" -> Coptis Rhizome (id=1561); "Suan Zao Ren" -> Sour Jujube Seed (id=1616)
-- "Wu Wei Zi" -> Schizandra (id=17); "Chi Shao" -> Red Peony Root (id=1522); "Long Gu" -> Dragon Bone (id=1576)
-- "Oregon grape root" -> Oregon Grape (id=33)
-- Supplements: Magnesium (21), Potassium (22), Fish Oils (Omega-3) (33)
--
-- Skipped:
-- Foxglove (Digitalis): not in DB (historical context only; "herbalists do not use it")
-- Shensongyangxin members not in DB: Sang Ji Sheng (Taxillus chinensis), Shan Zhu Yu (Cornus officinalis),
--   Gan Song (Nardostachys), Tu Bie Chong (Eupolyphaga sinensis, insect)
-- Seaweed: generic category (no species named)
-- Berberine: isolated compound, no supplements row; captured on goldenseal / Oregon grape / barberry
-- Arrhythmia overview, conventional treatment, vagal maneuvers, POTS, AFib/stroke background slides:
--   no herb or supplement named (entity check requires one)
--
-- Keyword merges: "SVT" -> existing 'tachycardia'; "congealed heart blood" -> existing 'blood stasis';
--   "deficient heart yin" -> existing 'yin deficiency'; "metabolic health" -> existing 'metabolic syndrome';
--   "dementia / cognitive decline" not keyworded (no herb attached)
-- New ailment keywords: atrial fibrillation, bradycardia, stroke prevention (synonyms below)
-- New action keywords: antiarrhythmic, negative chronotropic
-- New general keywords: magnesium source, atrial fibrillation caution
-- Ailment patterns: 4 TCM arrhythmia patterns under 'arrhythmia'
-- Herb pairs: see 543

SET search_path TO herbal, public;

DO $$
DECLARE
  c_class CONSTANT text := 'Herbal Heart Health - Week 5 - Arrhythmia, Heart Failure, Stroke and Long COVID';
  sb_00 text := $q$# Caffeine, Stimulants, and Processed Foods
- Eliminate caffeine and other nervous system stimulants, at least temporarily, to see if it is a trigger
- Reduce processed foods, which tend to be high in sodium (electrolyte imbalance raises arrhythmia risk)
- Depending on sensitivity, consider sugar, agrochemicals, and artificial ingredients; also test common food sensitivities (gluten, nightshades, dairy)

# Consider Magnesium Deficiency
- Magnesium may benefit polymorphic ventricular tachycardia and SVT; hypomagnesemia's role in atrial fibrillation is well established (Negru et al. 2022)
- Use magnesium-rich foods and possibly supplements without overdoing it; Epsom salt baths and foot baths are a gentle topical source

# Magnesium-Rich Herbs
- Oat straw (*Avena sativa*) is "the best": gently calming, deeply nourishing; use as powder or strong overnight infusion rather than tincture for mineral content
- Nettles (*Urtica dioica*) is also a good magnesium source
- Cacao (*Theobroma cacao*) is rich in magnesium, but use care: its caffeine can be too stimulating for arrhythmia-prone people

# Sodium, Potassium, and Calcium Balance
- Improve the sodium/potassium balance (and less likely, calcium); too much of either can also cause trouble
- Best to consult a physician and run labs before supplementing potassium or calcium; focus on foods first

# Potassium-Rich Foods
- Reduce processed foods and pure NaCl while increasing potassium, since the two work in opposition
- Focus on apricots, bananas, avocados, nuts and seeds, legumes, spinach, fruits and vegetables in general, and natural sea salts in moderation
- These changes also help with hypertension

# Seaweed Is Potassium-Rich
- Seaweed supplies potassium plus macro- and micronutrients
- It also supplies dietary iodine, important when cutting out iodized table salt and processed salt; source organic seaweed from clean waters$q$;
  sb_01 text := $q$# Herbal Approaches: Supportive, Not Curative
- Section header opening the antiarrhythmic herbs portion of the class
- Herbs support the heart and person; they do not cure structural or serious arrhythmias

# Summary of Major Antiarrhythmic Herbs (Yarnell & Abascal)
- Table from Yarnell & Abascal, "Botanicals for Regulating Heart Rhythms" (2003), highly recommended and free online
- Covers motherwort, skullcap, Scotch broom, night-blooming cereus, rauwolfia, lily-of-the-valley, and hawthorn, with parts used, adult doses, and warnings
- Notable warnings: Scotch broom avoid in pregnancy, AV block, hypertension (may cause bradycardia); rauwolfia avoid in depression; night-blooming cereus "do not overdose"; hawthorn none$q$;
  sb_02 text := $q$# Night-Blooming Cactus (*Selenicereus grandiflorus*)
- Sweet, mildly bitter, warming, moistening yin-nourishing nervine for mild heart failure, atherosclerosis, angina, and arrhythmias; get the species ID right
- Indicated for fear and dread with a rapid, weak and/or choppy, irregular pulse, sometimes with chest pressure; a perfect match for the deficient heart yin pattern
- Rich prefers fresh plant tincture, ~10-15 drops (1:2), sometimes up to 1 mL or more; start low and titrate. He finds it gentle despite some herbalists' cautions

# John Uri Lloyd on Night-Blooming Cactus
- "Simple valvular murmurs during the course of an attack of hysteria, or during the early stages of neurasthenia, will quite promptly disappear from its influence." (1908)
- Neurasthenia is roughly adrenal exhaustion and burnout, matching the same indications as cactus today$q$;
  sb_03 text := $q$# Motherwort (*Leonurus cardiaca*)
- Bitter, cooling, drying: "putting out the fire"
- Indicated for palpitations with anxiety and chest tightness, including from hyperthyroidism
- With hyperthyroid meds, or with hypothyroidism, go slow and stay in close contact; Rich would be most cautious with motherwort of the thyroid-related mints

# Motherwort Research
- Motherwort extract shows multidirectional activity on the heart corresponding to class III antiarrhythmic drugs, justifying its use in tachycardia (Wojtyniak et al. 2013)
- A related East Asian *Leonurus* species is used for many similar purposes$q$;
  sb_04 text := $q$# Bugleweed (*Lycopus spp.*)
- Gently bitter, cooling, and drying mint-family herb, also useful in many cases of hyperthyroidism
- A gentler option for sensitive or reactive people for whom motherwort feels too strong
- Pairs well with cooling motherwort and moistening night-blooming cactus ("bringing on the rain")

# Bugleweed: Felter on Vascular Excitement
- Effective for "vascular excitement, with rapid, tumultuous action of the heart, but lacking power" (Harvey Wickes Felter, The Eclectic Materia Medica, 1922)
- Captures the bugleweed picture: a racing, agitated heart that is not strong$q$;
  sb_05 text := $q$# Rauwolfia (*Rauvolfia serpentina*)
- Bitter, cooling, and calming; especially useful when blood pressure is also high and the person is prone to tachycardia or arrhythmia
- Also hypotensive (see Week 4), so avoid if blood pressure is already low; whole-herb sources are hard to find, Rich uses it in the hypertension capsule formula shared in Week 4

# Rauwolfia: Antiarrhythmic Alkaloids
- "Contains the alkaloids reserpine and ajmaline, which have diverse anti-arrhythmic actions." (Yarnell, Herbs for Atrial Fibrillation, 2017)
- Antiarrhythmic and hypotensive activity together make it relevant to much of this class$q$;
  sb_06 text := $q$# Yan Hu Suo (*Corydalis yanhusuo*)
- Cooling, acrid, bitter; moves blood. A traditional remedy for arrhythmia, ischemia, and angina, fitting the congealed heart blood pattern
- Also Rich's most-used herb for pain relief broadly ("where there is pain there is stuck blood or qi"); poppy family but contains no opiates, rarely mildly sedating
- Better for as-needed use than daily long-term use (Rosalee has heard of elevated liver enzymes with ongoing daily use); tincture from Herbalist & Alchemist, decoction, or granules

# Corydalis Research
- "Corydalis yanhusuo can promote coronary artery dilation, protect against arrhythmia and myocardial and cerebral ischemia, and alleviate myocardial infarction." (Zhang et al. 2020)
- This specific Asian species should not be swapped for native North American *Corydalis* species$q$;
  sb_07 text := $q$# Hawthorn (*Crataegus spp.*)
- Sweet, sour, warming; the supreme heart tonic and heart-mind nervine, more for general heart health (underlying causes and consequences) than directly antiarrhythmic, and less predictable for arrhythmia
- Caution: avoid or use great care when combining with beta blockers, other hypotensives, or cardiac glycoside drugs; the concern is the interaction, not the herb itself$q$;
  sb_08 text := $q$# Consider Other Nervines
- Skullcap (*Scutellaria lateriflora*), Passionflower (*Passiflora incarnata*), Valerian (*Valeriana officinalis*)
- As with adaptogens, be a matchmaker: choose the nervine that fits the individual$q$;
  sb_09 text := $q$# AFib and Omega-3 Supplements
- People with AFib should use caution with fish oil and omega-3 supplementation and avoid higher doses until more is known (Cardiovasc J Afr 2021 meta-analysis)
- Dietary sources like salmon are fine and recommended; Rich would skip supplements for arrhythmia-prone clients rather than guess a safe dose

# AFib: A Risk Factor for Dementia and Cognitive Decline
- Atrial fibrillation is a major risk factor for dementia and cognitive decline, as is heart disease in general (Fekete et al. 2025)

# Atrial Fibrillation and Stroke Risk
- Even asymptomatic, subclinical AFib increases stroke risk, another reason a baseline or periodic EKG can be worthwhile
- Additional risk factors: insulin resistance, diabetes, sedentary lifestyle, hypertension, food choices, alcohol, tobacco, and existing heart disease$q$;
  sb_10 text := $q$# Ischemic Stroke
- An ischemic stroke occurs when a blood clot (thrombus) blocks an artery leading to the brain (Mayo Clinic)
- Clots often form in arteries damaged by atherosclerotic plaque, including the carotid artery in the neck, then break off and travel

# Stroke Is a Medical Emergency
- Do not delay emergency care: every second counts for recovery
- Herbalists can help lower risk beforehand and assist recovery afterwards
- Distinguish ischemic stroke (87% of strokes) from hemorrhagic stroke (bleeding in the brain), which calls for a very different herb list

# Keep the Blood Moving
- Most ischemic stroke survivors will be on anticoagulant drugs; in that case focus primarily on healthy diet and lifestyle and be very conservative with herbs
- Herbs that gently thin and move the blood can be helpful in prevention

# Garlic (*Allium sativum*)
- A warming blood-moving herb; dietary amounts of garlic are encouraged even for most people
- Use more cautiously in medicinal doses if someone is on blood thinners

# Blood-Moving Herbs: Do Not Combine With Anticoagulants
- Ginkgo (*Ginkgo biloba*), Dan shen (*Salvia miltiorrhiza*), Dang gui (*Angelica sinensis*): blood movers Rich reaches for quickly in prevention
- Do not combine with anticoagulant drugs; on their own, outside that context, they are quite safe$q$;
  sb_11 text := $q$# Atrial Fibrillation and Heart Failure
- AFib indicates an increased risk of heart failure, and vice versa: the relationship is a two-way street
- Heart failure means the heart muscle is damaged and compromised, from a heart attack or gradually over a long time

# Deficient Heart Qi/Yang and Collapsed Heart Yang: "Water Insulting the Heart"
- A primarily physical exhaustion that can still cause depression and anxiety; palpitations and/or exhaustion upon exertion (e.g. climbing stairs), chest pain, angina, pale, fatigued, short of breath
- In deficient yang the person is more overtly cold, with damp stagnation and edema (especially in the lower body), as in congestive heart failure
- Pulse: empty, weak, especially in the heart and lung positions. Tongue: pale, possibly swollen along a central crack, cracking into or indented at the tip

# Addressing Heart Failure Gently
- Heart-healthy foods, gentle appropriate movement (being sedentary makes it worse), and gently warming foods and herbs to support circulation
- Heart tonics hawthorn and night-blooming cactus are positively inotropic and negatively chronotropic: they strengthen heart contractions and slow the rate. Still be careful if someone is on medications
- Address metabolic health, edema, hypertension, etc. as needed$q$;
  sb_12 text := $q$# Berberine for Congestive Heart Failure
- An RCT found 300-500 mg berberine three times daily benefited congestive heart failure, including "a significant decrease in mortality" on long-term follow-up (Zeng et al. 2003)
- Small-scale study; unclear whether berberine-rich herbs (goldenseal, Oregon grape root, barberry) have the same impact, though they help metabolic health$q$;
  sb_13 text := $q$# Foxglove (*Digitalis*): For Historical Context Only
- Foxglove is the source of digoxin, used in late-stage congestive heart failure; the cardiac glycosides are still extracted from farmed plants
- This plant is deadly poisonous: herbalists do not use or consume it in any way

# William Withering and the Foxglove
- In 1775 Withering learned of a family remedy for dropsy (edema) kept secret "by an old woman in Shropshire" who had made cures "after the more regular practitioners had failed" (An Account of the Foxglove, 1785)
- Foxglove's entry into mainstream medicine was a major medical accomplishment that came from a wise-woman herbalist

# Lily of the Valley (*Convallaria majalis*): For Historical Context Only
- With proper training, an experienced herbalist can use lily of the valley, which contains gentler levels of cardiac glycosides but can still be dangerous
- Information for the back pocket, not for general use$q$;
  sb_14 text := $q$# A Word About Bradycardia: When the Heart Can't Keep Up
- Section header on bradycardia (slow heart rate), illustrated by the turtle in contrast to the tachycardia hare

# Bradycardia: When the Heart Can't Keep Up
- Lifestyle and food interventions are important; check thyroid health and consider adverse drug reactions
- Be careful: overly relaxing or hypotensive herbs can make it worse
- There are fewer herbal tools; focus on autonomic regulation, possibly with more stimulating, warming adaptogens such as the ginseng family$q$;
  sb_15 text := $q$# Shensongyangxin Formula for Bradycardia
- A randomized, double-blind, placebo-controlled multicenter trial found the classic Chinese formula Shensongyangxin significantly increased heart rate in bradycardia without severe side effects (Liu et al. 2014)
- The same formula has also been shown helpful for arrhythmia (Lu et al. 2024); Rich has not used it clinically

# Shensongyangxin Formula Ingredients
- Monarch (Jun) herbs: Ren Shen (*Panax ginseng*, yang-nourishing) and Mai Dong (dwarf lilyturf tuber, yin-nourishing), balancing each other
- Ministers (Chen): Sang Ji Sheng (*Taxillus chinensis*), Shan Zhu Yu (*Cornus officinalis*), Huang Lian (*Coptis chinensis*), Dan Shen (*Salvia miltiorrhiza*)
- Adjuvants (Zuo): Suan Zao Ren (*Ziziphus* seed), Wu Wei Zi (*Schisandra chinensis*), Chi Shao (red peony root), Tu Bie Chong (*Eupolyphaga sinensis*), Long Gu (fossil bone); Envoy (Shi): Gan Song (*Nardostachys*)$q$;
BEGIN
  IF EXISTS (SELECT 1 FROM herbal.class_note_snippets WHERE class_name = c_class) THEN
    RAISE NOTICE 'Week 5 snippets already loaded, skipping';
    RETURN;
  END IF;

  INSERT INTO herbal.class_note_snippets
    (herb_id, snippet_text, class_name, note_type, section_header, sort_order, source_block)
  VALUES
  (2287, $q$Oat straw (Avena sativa) is "the best" magnesium-rich herb for arrhythmia support: gently calming and deeply nourishing. Use as a powder or strong overnight infusion rather than tincture to get the mineral content.$q$,
   c_class, 'generated', $q$Diet and Minerals for Arrhythmia$q$, 20, sb_00),
  (43, $q$Nettles (Urtica dioica) are a good magnesium source for arrhythmia support (magnesium deficiency is tied to SVT, ventricular tachycardia, and atrial fibrillation).$q$,
   c_class, 'generated', $q$Diet and Minerals for Arrhythmia$q$, 30, sb_00),
  (2749, $q$Cacao (Theobroma cacao) is rich in magnesium, but use care: its caffeine can be too stimulating for arrhythmia-prone people.$q$,
   c_class, 'generated', $q$Diet and Minerals for Arrhythmia$q$, 40, sb_00),
  (131, $q$Motherwort (Leonurus cardiaca) is one of the major antiarrhythmic herbs in Yarnell & Abascal's "Botanicals for Regulating Heart Rhythms" (2003).$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 60, sb_01),
  (142, $q$Skullcap (Scutellaria lateriflora) is one of the major antiarrhythmic herbs in Yarnell & Abascal's "Botanicals for Regulating Heart Rhythms" (2003).$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 70, sb_01),
  (164, $q$Scotch broom (Cytisus scoparius) is listed among the major antiarrhythmic herbs (Yarnell & Abascal 2003), with warnings: avoid in pregnancy, AV block, and hypertension; may cause bradycardia.$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 80, sb_01),
  (2616, $q$Night-blooming cereus (Selenicereus grandiflorus) is listed among the major antiarrhythmic herbs (Yarnell & Abascal 2003), with the warning "do not overdose."$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 90, sb_01),
  (2758, $q$Rauwolfia (Rauvolfia serpentina) is listed among the major antiarrhythmic herbs (Yarnell & Abascal 2003), with the warning to avoid in depression.$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 100, sb_01),
  (163, $q$Lily of the valley (Convallaria majalis) is listed among the major antiarrhythmic herbs in Yarnell & Abascal's "Botanicals for Regulating Heart Rhythms" (2003).$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 110, sb_01),
  (73, $q$Hawthorn (Crataegus spp.) is listed among the major antiarrhythmic herbs (Yarnell & Abascal 2003), with no warnings.$q$,
   c_class, 'generated', $q$Major Antiarrhythmic Herbs$q$, 120, sb_01),
  (2616, $q$Night-blooming cactus (Selenicereus grandiflorus): sweet, mildly bitter, warming, moistening yin-nourishing nervine for mild heart failure, atherosclerosis, angina, and arrhythmias. Indicated for fear and dread with a rapid, weak and/or choppy, irregular pulse, sometimes with chest pressure - a perfect match for the deficient heart yin pattern. Get the species ID right.$q$,
   c_class, 'generated', $q$Night-Blooming Cactus$q$, 130, sb_02),
  (2616, $q$Rich prefers night-blooming cactus as a fresh plant tincture, about 10-15 drops (1:2), sometimes up to 1 mL or more; start low and titrate. He finds it gentle despite some herbalists' cautions. John Uri Lloyd (1908): valvular murmurs during hysteria or early neurasthenia (roughly burnout/adrenal exhaustion) "will quite promptly disappear from its influence."$q$,
   c_class, 'generated', $q$Night-Blooming Cactus$q$, 140, sb_02),
  (131, $q$Motherwort (Leonurus cardiaca): bitter, cooling, drying - "putting out the fire." Indicated for palpitations with anxiety and chest tightness, including from hyperthyroidism. Research shows multidirectional cardiac activity corresponding to class III antiarrhythmic drugs, justifying its use in tachycardia (Wojtyniak et al. 2013).$q$,
   c_class, 'generated', $q$Motherwort$q$, 150, sb_03),
  (131, $q$With hyperthyroid medications, or with hypothyroidism, go slow with motherwort and stay in close contact; of the thyroid-related mints, Rich would be most cautious with motherwort.$q$,
   c_class, 'generated', $q$Motherwort$q$, 160, sb_03),
  (133, $q$Bugleweed (Lycopus spp.): gently bitter, cooling, drying mint, also useful in many cases of hyperthyroidism. A gentler option for sensitive or reactive people for whom motherwort feels too strong. Felter (1922): for "vascular excitement, with rapid, tumultuous action of the heart, but lacking power."$q$,
   c_class, 'generated', $q$Bugleweed$q$, 170, sb_04),
  (133, $q$Bugleweed pairs well with cooling motherwort and moistening night-blooming cactus ("bringing on the rain") for palpitations and tachycardia.$q$,
   c_class, 'generated', $q$Bugleweed$q$, 180, sb_04),
  (2758, $q$Rauwolfia (Rauvolfia serpentina): bitter, cooling, calming; especially useful when blood pressure is also high and the person is prone to tachycardia or arrhythmia. Contains the alkaloids reserpine and ajmaline, which have diverse antiarrhythmic actions (Yarnell 2017). Also hypotensive, so avoid if blood pressure is already low.$q$,
   c_class, 'generated', $q$Rauwolfia$q$, 190, sb_05),
  (2228, $q$Yan hu suo (Corydalis yanhusuo): cooling, acrid, bitter; moves blood. A traditional remedy for arrhythmia, ischemia, and angina, fitting the congealed heart blood pattern. Research: promotes coronary artery dilation and protects against arrhythmia and myocardial and cerebral ischemia (Zhang et al. 2020). Do not swap in native North American Corydalis species.$q$,
   c_class, 'generated', $q$Corydalis (Yan Hu Suo)$q$, 200, sb_06),
  (2228, $q$Corydalis is Rich's most-used herb for pain relief broadly ("where there is pain there is stuck blood or qi"); poppy family but contains no opiates, rarely mildly sedating. Better for as-needed use than daily long-term use (Rosalee has heard of elevated liver enzymes with ongoing daily use).$q$,
   c_class, 'generated', $q$Corydalis (Yan Hu Suo)$q$, 210, sb_06),
  (73, $q$Hawthorn (Crataegus spp.): sweet, sour, warming; the supreme heart tonic and heart-mind nervine. More for general heart health (underlying causes and consequences) than directly antiarrhythmic, and less predictable for arrhythmia. Avoid or use great care combining with beta blockers, other hypotensives, or cardiac glycoside drugs - the concern is the interaction, not the herb itself.$q$,
   c_class, 'generated', $q$Hawthorn$q$, 220, sb_07),
  (142, $q$Skullcap (Scutellaria lateriflora) is one of the nervines to consider for arrhythmia; as with adaptogens, be a matchmaker and choose the nervine that fits the individual.$q$,
   c_class, 'generated', $q$Other Nervines$q$, 230, sb_08),
  (137, $q$Passionflower (Passiflora incarnata) is one of the nervines to consider for arrhythmia; as with adaptogens, be a matchmaker and choose the nervine that fits the individual.$q$,
   c_class, 'generated', $q$Other Nervines$q$, 240, sb_08),
  (145, $q$Valerian (Valeriana officinalis) is one of the nervines to consider for arrhythmia; as with adaptogens, be a matchmaker and choose the nervine that fits the individual.$q$,
   c_class, 'generated', $q$Other Nervines$q$, 250, sb_08),
  (21, $q$Garlic (Allium sativum) is a warming blood-moving herb for stroke prevention; dietary amounts are encouraged even for most people, but use more cautiously in medicinal doses if someone is on blood thinners.$q$,
   c_class, 'generated', $q$Stroke Prevention$q$, 270, sb_10),
  (165, $q$Ginkgo (Ginkgo biloba) is a blood mover Rich reaches for quickly in stroke prevention. Do not combine with anticoagulant drugs; outside that context it is quite safe. Most ischemic stroke survivors will be on anticoagulants, so be very conservative with herbs there.$q$,
   c_class, 'generated', $q$Stroke Prevention$q$, 280, sb_10),
  (956, $q$Dan shen (Salvia miltiorrhiza) is a blood mover Rich reaches for quickly in stroke prevention. Do not combine with anticoagulant drugs; outside that context it is quite safe. Most ischemic stroke survivors will be on anticoagulants, so be very conservative with herbs there.$q$,
   c_class, 'generated', $q$Stroke Prevention$q$, 290, sb_10),
  (1009, $q$Dang gui (Angelica sinensis) is a blood mover Rich reaches for quickly in stroke prevention. Do not combine with anticoagulant drugs; outside that context it is quite safe. Most ischemic stroke survivors will be on anticoagulants, so be very conservative with herbs there.$q$,
   c_class, 'generated', $q$Stroke Prevention$q$, 300, sb_10),
  (73, $q$Hawthorn is a heart tonic for gently addressing heart failure: positively inotropic and negatively chronotropic - it strengthens heart contractions and slows the rate. Still be careful if someone is on medications.$q$,
   c_class, 'generated', $q$Heart Failure$q$, 310, sb_11),
  (2616, $q$Night-blooming cactus is a heart tonic for gently addressing heart failure: positively inotropic and negatively chronotropic - it strengthens heart contractions and slows the rate. Still be careful if someone is on medications.$q$,
   c_class, 'generated', $q$Heart Failure$q$, 320, sb_11),
  (30, $q$An RCT found 300-500 mg berberine three times daily benefited congestive heart failure, including a significant decrease in mortality (Zeng et al. 2003). Small study; unclear whether berberine-rich herbs like goldenseal (Hydrastis canadensis) have the same impact, though they help metabolic health.$q$,
   c_class, 'generated', $q$Berberine for Congestive Heart Failure$q$, 330, sb_12),
  (33, $q$An RCT found 300-500 mg berberine three times daily benefited congestive heart failure, including a significant decrease in mortality (Zeng et al. 2003). Small study; unclear whether berberine-rich herbs like Oregon grape root (Mahonia aquifolium) have the same impact, though they help metabolic health.$q$,
   c_class, 'generated', $q$Berberine for Congestive Heart Failure$q$, 340, sb_12),
  (158, $q$An RCT found 300-500 mg berberine three times daily benefited congestive heart failure, including a significant decrease in mortality (Zeng et al. 2003). Small study; unclear whether berberine-rich herbs like barberry (Berberis vulgaris) have the same impact, though they help metabolic health.$q$,
   c_class, 'generated', $q$Berberine for Congestive Heart Failure$q$, 350, sb_12),
  (163, $q$Lily of the valley (Convallaria majalis) is for historical context only: with proper training an experienced herbalist can use it, as it contains gentler levels of cardiac glycosides than foxglove, but it can still be dangerous. Information for the back pocket, not for general use.$q$,
   c_class, 'generated', $q$Foxglove and Lily of the Valley$q$, 360, sb_13),
  (14, $q$For bradycardia there are fewer herbal tools; focus on autonomic regulation, possibly with more stimulating, warming adaptogens such as the ginseng family. Avoid overly relaxing or hypotensive herbs, which can make it worse; check thyroid health and adverse drug reactions.$q$,
   c_class, 'generated', $q$Bradycardia$q$, 370, sb_14),
  (14, $q$Ren shen (Panax ginseng, yang-nourishing) is a monarch (Jun) herb of Shensongyangxin, balanced by the yin-nourishing Mai Dong. An RCT found the formula significantly increased heart rate in bradycardia without severe side effects (Liu et al. 2014); also shown helpful for arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 380, sb_15),
  (1579, $q$Mai dong (Ophiopogon, dwarf lilyturf tuber, yin-nourishing) is a monarch (Jun) herb of Shensongyangxin, balancing the yang-nourishing Ren Shen. An RCT found the formula significantly increased heart rate in bradycardia without severe side effects (Liu et al. 2014).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 390, sb_15),
  (1561, $q$Huang lian (Coptis chinensis) is a minister (Chen) herb in Shensongyangxin, the classic Chinese formula shown to increase heart rate in bradycardia (Liu et al. 2014) and to help arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 400, sb_15),
  (956, $q$Dan shen (Salvia miltiorrhiza) is a minister (Chen) herb in Shensongyangxin, the classic Chinese formula shown to increase heart rate in bradycardia (Liu et al. 2014) and to help arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 410, sb_15),
  (1616, $q$Suan zao ren (Ziziphus seed) is an adjuvant (Zuo) herb in Shensongyangxin, the classic Chinese formula shown to increase heart rate in bradycardia (Liu et al. 2014) and to help arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 420, sb_15),
  (17, $q$Wu wei zi (Schisandra chinensis) is an adjuvant (Zuo) herb in Shensongyangxin, the classic Chinese formula shown to increase heart rate in bradycardia (Liu et al. 2014) and to help arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 430, sb_15),
  (1522, $q$Chi shao (red peony root) is an adjuvant (Zuo) herb in Shensongyangxin, the classic Chinese formula shown to increase heart rate in bradycardia (Liu et al. 2014) and to help arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 440, sb_15),
  (1576, $q$Long gu (fossil bone) is an adjuvant (Zuo) ingredient in Shensongyangxin, the classic Chinese formula shown to increase heart rate in bradycardia (Liu et al. 2014) and to help arrhythmia (Lu et al. 2024).$q$,
   c_class, 'generated', $q$Shensongyangxin Formula for Bradycardia$q$, 450, sb_15);

  INSERT INTO herbal.class_note_snippets
    (supplement_id, snippet_text, class_name, note_type, section_header, sort_order, source_block)
  VALUES
  (21, $q$Magnesium may benefit polymorphic ventricular tachycardia and SVT; hypomagnesemia's role in atrial fibrillation is well established (Negru et al. 2022). Use magnesium-rich foods and possibly supplements without overdoing it; Epsom salt baths and foot baths are a gentle topical source.$q$,
   c_class, 'generated', $q$Diet and Minerals for Arrhythmia$q$, 10, sb_00),
  (22, $q$Improve the sodium/potassium balance for arrhythmia by reducing processed foods and pure NaCl while increasing potassium-rich foods (apricots, bananas, avocados, nuts and seeds, legumes, spinach, seaweed). Consult a physician and run labs before supplementing potassium; focus on foods first. These changes also help with hypertension.$q$,
   c_class, 'generated', $q$Diet and Minerals for Arrhythmia$q$, 50, sb_00),
  (33, $q$People with atrial fibrillation should use caution with fish oil and omega-3 supplementation and avoid higher doses until more is known (Cardiovasc J Afr 2021 meta-analysis). Dietary sources like salmon are fine and recommended; Rich would skip supplements for arrhythmia-prone clients rather than guess a safe dose.$q$,
   c_class, 'generated', $q$Atrial Fibrillation and Omega-3$q$, 260, sb_09);
END $$;

-- === KEYWORDS (herbs) ===
INSERT INTO herbal.herb_keywords (herb_id, keyword, category) VALUES
  (131, 'arrhythmia', 'ailment'),
  (131, 'palpitations', 'ailment'),
  (131, 'tachycardia', 'ailment'),
  (131, 'hyperthyroidism', 'ailment'),
  (131, 'antiarrhythmic', 'action'),
  (142, 'arrhythmia', 'ailment'),
  (142, 'antiarrhythmic', 'action'),
  (142, 'nervine', 'action'),
  (164, 'arrhythmia', 'ailment'),
  (164, 'antiarrhythmic', 'action'),
  (2616, 'arrhythmia', 'ailment'),
  (2616, 'palpitations', 'ailment'),
  (2616, 'heart failure', 'ailment'),
  (2616, 'angina', 'ailment'),
  (2616, 'yin deficiency', 'ailment'),
  (2616, 'antiarrhythmic', 'action'),
  (2616, 'positive inotropic', 'action'),
  (2616, 'negative chronotropic', 'action'),
  (2758, 'arrhythmia', 'ailment'),
  (2758, 'tachycardia', 'ailment'),
  (2758, 'hypertension', 'ailment'),
  (2758, 'antiarrhythmic', 'action'),
  (163, 'arrhythmia', 'ailment'),
  (163, 'heart failure', 'ailment'),
  (163, 'cardiac glycosides', 'general'),
  (73, 'arrhythmia', 'ailment'),
  (73, 'heart failure', 'ailment'),
  (73, 'positive inotropic', 'action'),
  (73, 'negative chronotropic', 'action'),
  (133, 'tachycardia', 'ailment'),
  (133, 'palpitations', 'ailment'),
  (133, 'hyperthyroidism', 'ailment'),
  (2228, 'arrhythmia', 'ailment'),
  (2228, 'angina', 'ailment'),
  (2228, 'ischemia', 'ailment'),
  (2228, 'blood stasis', 'ailment'),
  (2228, 'chronic pain', 'ailment'),
  (2228, 'blood moving', 'action'),
  (137, 'arrhythmia', 'ailment'),
  (137, 'nervine', 'action'),
  (145, 'arrhythmia', 'ailment'),
  (145, 'nervine', 'action'),
  (2287, 'arrhythmia', 'ailment'),
  (2287, 'nourishing nervine', 'action'),
  (2287, 'magnesium source', 'general'),
  (43, 'arrhythmia', 'ailment'),
  (43, 'magnesium source', 'general'),
  (2749, 'magnesium source', 'general'),
  (21, 'stroke prevention', 'ailment'),
  (21, 'blood moving', 'action'),
  (21, 'anticoagulant interaction', 'general'),
  (165, 'stroke prevention', 'ailment'),
  (165, 'blood moving', 'action'),
  (165, 'anticoagulant interaction', 'general'),
  (956, 'stroke prevention', 'ailment'),
  (956, 'blood moving', 'action'),
  (956, 'anticoagulant interaction', 'general'),
  (1009, 'stroke prevention', 'ailment'),
  (1009, 'blood moving', 'action'),
  (1009, 'anticoagulant interaction', 'general'),
  (30, 'metabolic syndrome', 'ailment'),
  (33, 'metabolic syndrome', 'ailment'),
  (158, 'metabolic syndrome', 'ailment'),
  (14, 'bradycardia', 'ailment'),
  (14, 'adaptogen', 'action'),
  (1579, 'bradycardia', 'ailment')
ON CONFLICT (herb_id, keyword) DO NOTHING;

-- === KEYWORDS (supplements) ===
INSERT INTO herbal.herb_keywords (supplement_id, keyword, category) VALUES
  (21, 'arrhythmia', 'ailment'),
  (21, 'atrial fibrillation', 'ailment'),
  (21, 'tachycardia', 'ailment'),
  (22, 'arrhythmia', 'ailment'),
  (22, 'hypertension', 'ailment'),
  (33, 'atrial fibrillation caution', 'general')
ON CONFLICT (supplement_id, keyword) WHERE supplement_id IS NOT NULL DO NOTHING;

-- === AILMENT SEARCH TERMS (new keywords only) ===
INSERT INTO herbal.ailment_search_terms (ailment_keyword, synonyms) VALUES
  ('atrial fibrillation', ARRAY['AFib', 'A-fib', 'AF', 'irregular heartbeat', 'atrial arrhythmia', 'irregularly irregular pulse']),
  ('bradycardia', ARRAY['slow heart rate', 'slow heartbeat', 'sinus bradycardia', 'low pulse', 'heart block']),
  ('stroke prevention', ARRAY['stroke risk', 'ischemic stroke', 'cerebrovascular accident', 'CVA', 'TIA', 'clot prevention'])
ON CONFLICT (ailment_keyword) DO NOTHING;

-- === AILMENT PATTERNS: arrhythmia (TCM patterns of disharmony) ===
DO $$
DECLARE
  v_class text := $q$Herbal Heart Health - Week 5 - Arrhythmia, Heart Failure, Stroke and Long COVID$q$;
  v_pid integer;
BEGIN
  INSERT INTO herbal.ailment_patterns (ailment_keyword, name, guidance, class_name, sort_order)
  VALUES ('arrhythmia', $q$Deficient Heart Blood$q$, $q$Mainly mental/emotional exhaustion with palpitations and anxiety: worry, restlessness, difficulty falling asleep, poor memory, dull thinking, dizziness. Cold, tired, malnourished, possibly anemic; often impaired gut health and absorption ("you are what you absorb"). Tongue pale, thin, slightly dry; pulse fine, weak, irregular/choppy.$q$, v_class, 1)
  ON CONFLICT (ailment_keyword, name) DO NOTHING;
  INSERT INTO herbal.ailment_patterns (ailment_keyword, name, guidance, class_name, sort_order)
  VALUES ('arrhythmia', $q$Deficient Heart Yin (The Heart Feeling Vexed)$q$, $q$A deeper depletion than deficient heart blood: palpitations with anxiety, fear, distress; common after a shocking loss or tragedy, sometimes PTSD. Dry, burned-out state with false heat: five-center heat, flushes, night sweats, easily startled, disturbed dreams, dry mouth and thirst. Tongue peeled, dry, red at the tip with a deep central crack; pulse rapid, irregular/choppy, empty or thin.$q$, v_class, 2)
  ON CONFLICT (ailment_keyword, name) DO NOTHING;
  SELECT id INTO v_pid FROM herbal.ailment_patterns WHERE ailment_keyword = 'arrhythmia' AND name = $q$Deficient Heart Yin (The Heart Feeling Vexed)$q$;
  INSERT INTO herbal.ailment_pattern_herbs (pattern_id, herb_id, note, sort_order) VALUES
    (v_pid, 2616, $q$Perfect match: fear and dread with a rapid, weak and/or choppy, irregular pulse; yin-nourishing, moistening$q$, 1)
  ON CONFLICT (pattern_id, herb_id) DO NOTHING;
  INSERT INTO herbal.ailment_patterns (ailment_keyword, name, guidance, class_name, sort_order)
  VALUES ('arrhythmia', $q$Congealed or Stagnant Heart Blood$q$, $q$Usually a more serious, long-standing state from heart disease, atherosclerosis, or coronary artery disease. Palpitations, chest pain, angina; long-term repressed anger, anxiety, resentment, grief; cold pain, cold hands, cyanosis. Tongue purple; pulse knotted (slow and sputtering), choppy.$q$, v_class, 3)
  ON CONFLICT (ailment_keyword, name) DO NOTHING;
  SELECT id INTO v_pid FROM herbal.ailment_patterns WHERE ailment_keyword = 'arrhythmia' AND name = $q$Congealed or Stagnant Heart Blood$q$;
  INSERT INTO herbal.ailment_pattern_herbs (pattern_id, herb_id, note, sort_order) VALUES
    (v_pid, 2228, $q$Moves blood; traditional for arrhythmia, ischemia, and angina. Better as-needed than daily long-term$q$, 1)
  ON CONFLICT (pattern_id, herb_id) DO NOTHING;
  INSERT INTO herbal.ailment_patterns (ailment_keyword, name, guidance, class_name, sort_order)
  VALUES ('arrhythmia', $q$Deficient Heart Qi/Yang ("Water Insulting the Heart")$q$, $q$Primarily physical exhaustion: palpitations or exhaustion on exertion (e.g. stairs), chest pain, angina, pale, fatigued, short of breath. In deficient yang, overtly cold with damp stagnation and edema (especially lower body), as in congestive heart failure. Pulse empty, weak in heart and lung positions; tongue pale, possibly swollen. Use heart-healthy foods, gentle movement, and gently warming foods and herbs.$q$, v_class, 4)
  ON CONFLICT (ailment_keyword, name) DO NOTHING;
  SELECT id INTO v_pid FROM herbal.ailment_patterns WHERE ailment_keyword = 'arrhythmia' AND name = $q$Deficient Heart Qi/Yang ("Water Insulting the Heart")$q$;
  INSERT INTO herbal.ailment_pattern_herbs (pattern_id, herb_id, note, sort_order) VALUES
    (v_pid, 73, $q$Heart tonic; positively inotropic, negatively chronotropic. Careful with medications$q$, 1),
    (v_pid, 2616, $q$Heart tonic; positively inotropic, negatively chronotropic. Careful with medications$q$, 2)
  ON CONFLICT (pattern_id, herb_id) DO NOTHING;
END $$;
