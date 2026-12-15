-- Migration 545: Add Herbal Heart Health - Supplemental - Safety content to two flowcharts
--
-- heart-health-herb-selection (source tag: Safety)
--   - "Refer out" danger callout: adds atypical heart attack signs, aortic dissection,
--     sudden severe breathlessness, fainting, BP 180/120 without symptoms (recheck, same-day call),
--     full FAST signs + Bell's palsy mimic, DVT / pulmonary embolism, what to do in session
--   - "Medications" warning callout: adds ginseng to the anticoagulant list, warfarin / vitamin K,
--     St. John's wort (CYP3A4 induction), grapefruit (CYP inhibition), hawthorn + linden alongside
--     BP meds, low potassium (licorice, stimulant laxatives), bitter orange, yohimbe, caffeine-rich herbs
--   - New 'Safety' reference group: Case Triage (Green / Yellow / Red, plus scope of practice)
--     and Thinking Through a Herb-Drug Interaction (the 4 questions)
--   - Herb terms: St. John's wort, grapefruit, bitter orange, yohimbe, ginseng
--
-- cardiovascular-herb-selection (source tag: HH Safety)
--   - Cautions callout: anticoagulant herb list, St. John's wort mechanism, grapefruit,
--     licorice / low potassium, bitter orange and yohimbe, link to the Heart Health red flags and triage
--   - Sources table: adds HH Safety
--   - Herb terms: grapefruit, bitter orange, yohimbe, ginseng, dong quai, dang gui
--
-- No nodes or edges change, so the intake follow-ups need no re-sync.
-- Callouts are matched by (flowchart slug, section, kind) and flowcharts by slug, since ids differ
-- between local and prod. Re-runnable: callout bodies are overwritten, sections and terms are
-- insert-if-missing, and the sources row is only appended once.

SET search_path TO herbal, public;

DO $$
DECLARE
  v_hh integer;
  v_cv integer;
BEGIN
  SELECT id INTO v_hh FROM herbal.flowcharts WHERE slug = 'heart-health-herb-selection';
  SELECT id INTO v_cv FROM herbal.flowcharts WHERE slug = 'cardiovascular-herb-selection';
  IF v_hh IS NULL OR v_cv IS NULL THEN
    RAISE EXCEPTION 'Heart Health or Cardiovascular flowchart not found';
  END IF;

  -- ===================================================================
  -- HEART HEALTH: red flags
  -- ===================================================================
  UPDATE herbal.flowchart_callouts SET body =
$b$- Unexplained chest pain or angina (W3, W4, W5). Women, older adults, and people with diabetes can present atypically: fatigue, indigestion, or simply feeling unwell. No textbook chest pain does not rule out a cardiac event (Safety)
- Sudden tearing or ripping pain in the chest radiating to the back, or in the back itself, often the worst pain ever felt: possible aortic dissection, rare but rapidly fatal when missed (Safety)
- Shortness of breath + ankle swelling + a cough that worsens lying down (W1)
- Sudden severe shortness of breath at rest or lying down (can't sleep flat), or sudden swelling with breathlessness: possible acute heart failure or pulmonary embolism (Safety)
- Fainting (syncope): same-day evaluation at minimum, often emergency care. Feeling faint with a cardiac history also needs prompt attention (Safety)
- BP of 180/120 or higher **with** symptoms (chest pain, shortness of breath, back pain, numbness or weakness, vision changes, trouble speaking): hypertensive emergency (W4, Safety)
- BP of 180/120 or higher **without** symptoms: wait 5 minutes and recheck. If still that high, the client calls their doctor the same day. Probably the red flag you will see most often (Safety)
- A sudden, severe, unprecedented drop in BP (W4)
- Fast heartbeat with chest pain, severe dizziness or near fainting, marked shortness of breath, or weakness; anything new, acute, or worse than before (W5). A sustained rhythm that doesn't feel normal isn't something to ride out (Safety)
- Recurring rhythm episodes: suggest an EKG, and encourage the client to keep their cardiologist informed (W5)
- Stroke signs, FAST: **F**ace drooping, **A**rm weakness, **S**peech difficulty, **T**ime to call. Also sudden severe headache, vision changes, confusion, or trouble walking. Emergency care with no delay; every minute is brain tissue lost (W5, Safety)
- Facial drooping can also come from Bell's palsy or Lyme-related palsy. Don't try to tell them apart: when in doubt, go to the ER (Safety)
- Sudden calf pain and swelling, often in one leg: possible DVT, which can become a pulmonary embolism (sudden chest pain, shortness of breath, sometimes a sense of doom) (Safety)
- Heart failure, or Heart Yang deficiency signs that can correlate with it (W3, W5)
- Severe Shen disturbance: psychosis, violence, aphasia, talking to oneself (W3)
- POTS is not a do-it-yourself condition; work closely with a practitioner (W5)
- **If something acute happens while you're with someone:** call emergency services rather than driving them yourself, note the time symptoms started, stay with them, and use CPR or an AED if trained (Safety)
- When in doubt, refer out, and offer to keep working alongside conventional care (W4, W5, Safety)$b$
  WHERE flowchart_id = v_hh AND section = 'safety' AND kind = 'danger';
  IF NOT FOUND THEN RAISE EXCEPTION 'Heart Health danger callout not found'; END IF;

  -- ===================================================================
  -- HEART HEALTH: medications and contraindications
  -- ===================================================================
  UPDATE herbal.flowchart_callouts SET body =
$b$- **Anticoagulants (warfarin, aspirin therapy, most stroke survivors):** avoid all blood movers: dan shen, ginkgo, dang gui, tienchi. Ginseng also affects platelets and clotting. Caution with medicinal-dose garlic; culinary garlic is fine. After a stroke, focus on diet and lifestyle and be very conservative with herbs (W3, W4, W5, Safety)
- **Warfarin** has a narrow therapeutic index and is monitored by INR; even dietary vitamin K shifts it. Use extreme caution with any herb, and tell the prescriber about every change in the herbal protocol (Safety)
- **St. John's wort** speeds up the liver enzymes (CYP3A4) that clear warfarin, digoxin, and other cardiac drugs, lowering their levels and leaving the client less protected (Safety)
- **Grapefruit** slows the breakdown of many drugs, raising their levels. Statins and calcium channel blockers are on its list (Safety)
- **BP medications, including beta blockers and calcium channel blockers:** introduce hypotensive herbs slowly; watch for dizziness, fainting, fatigue, and orthostatic lightheadedness (W3, W4, W5, Safety)
- **Hawthorn and linden alongside BP medication:** hawthorn is not a harsh hypotensive and linden is gentle and nervous system-oriented; both are generally fine with home BP tracking, especially when starting something new (Safety)
- **Antiarrhythmic medications, ablation, pacemaker:** herbs are still possible, but go slow and coordinate with the physician (W5)
- **Statins:** add CoQ10 and milk thistle (W3)
- **Many medications:** start low and go slow (W1 Frank case)
- **Hypertension:** avoid whole licorice (sodium and fluid retention), ginseng, and rhodiola. DGL is fine for the gut (W4). Licorice also needs caution in heart failure or with diuretics (Safety)
- **Low potassium:** long-term licorice and long-term stimulant laxatives lower potassium, which raises arrhythmia risk and makes digoxin toxicity more likely. Most dangerous alongside a diuretic (Safety)
- **Ask every cardiac client about supplements:** bitter orange (synephrine, in weight-loss and energy products) and yohimbe (men's health and athletic products) raise heart rate and BP; yohimbe can also bring on anxiety (Safety)
- **Caffeine-rich herbs:** fine for most people, but large amounts or concentrated supplements need attention with arrhythmias or hard-to-control BP (Safety)
- **Low BP with hypotensive meds:** a dose review with the prescriber comes first (W4)
- **AFib or arrhythmia-prone:** avoid higher-dose fish oil or omega-3 supplements; salmon and other dietary sources are fine (W5)
- **Thyroid medication or hypothyroidism:** go slow with motherwort and bugleweed (W5)
- **Rauwolfia:** the original source of reserpine. Avoid with low BP or depression; not for general practice (W5, Safety)
- **Scotch broom:** avoid in pregnancy, AV block, or hypertension (W5)
- **Foxglove and lily of the valley:** cardiac glycosides, the same family as digoxin, so dangerous alongside it. Historical context only: foxglove is deadly and never used; lily of the valley only by highly trained herbalists (W5, Safety)
- **Ischemic vs hemorrhagic stroke:** these need very different herbs. The blood movers here are for ischemic risk only (W5)
- **Never** advise reducing, stopping, or adjusting cardiac medications, even when herbs seem to help. Encourage the client to have that conversation with their prescriber (Safety)$b$
  WHERE flowchart_id = v_hh AND section = 'safety' AND kind = 'warning';
  IF NOT FOUND THEN RAISE EXCEPTION 'Heart Health warning callout not found'; END IF;

  -- ===================================================================
  -- HEART HEALTH: new Safety reference sections
  -- ===================================================================
  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  SELECT v_hh, 'case-triage', 'Case Triage: Green, Yellow, Red', 'Safety',
$b$Gauge how cautiously to approach a case. Ask: what medications is this person taking, and what is each one for? Is their condition stable, or still being actively managed? Are we supporting overall vitality, or trying to change cardiovascular function directly? (Safety)$b$,
    NULL,
$j${"columns": ["Zone", "Who", "Herbal approach"], "rows": [
  {"cells": ["Green", "No cardiac medications and no diagnosed cardiovascular condition", "Broad latitude: build resilience, ease occasional stress-related palpitations, shift habits to prevent what runs in the family"], "node_keys": ["quality"]},
  {"cells": ["Yellow", "Well-controlled hypertension, mildly elevated lipids, palpitations found benign, or a stable cardiovascular history. May be on 1-2 well-established, well-tolerated medications, with a physician they trust", "Still appropriate. Support wellness and lifestyle, and watch for herbs that add to or oppose their medications"]},
  {"cells": ["Red", "Heart attack within 6 months, unstable angina, untreated or newly diagnosed arrhythmia (especially AFib), severe or advanced heart failure, blood thinners, several dose-sensitive heart medications, a recent stent, ablation, valve surgery, or bypass, pending cardiac tests, significant kidney or liver impairment, heavy alcohol or stimulant use", "Not off limits, but the work shifts to gentle nervous system, stress, and sleep support rather than targeting the heart directly. Best held by practitioners with deeper cardiovascular experience; if you're newer, consult, co-manage, or refer the herbal piece"], "node_keys": ["refer"]}
]}$j$::jsonb,
$b$**Scope of practice:** we offer education and suggestions; we don't diagnose, treat disease, or prescribe. Never advise changing cardiac medications, and be honest that we can't auscultate, run labs, or read an EKG. Frame suggestions energetically: not "treating hypertension with hawthorn" but "this person presents with heat and tension, so I'm suggesting cooling, relaxing herbs that traditionally support cardiovascular health." Be clear about your role from the first session, help clients tell their providers what they take, know your local urgent care, ER, and integrative physicians before you need them, stay in your role when you disagree with their treatment, and keep good notes (Safety)$b$,
    5
  WHERE NOT EXISTS (SELECT 1 FROM herbal.flowchart_sections WHERE flowchart_id = v_hh AND slug = 'case-triage');

  INSERT INTO herbal.flowchart_sections (flowchart_id, slug, title, group_name, intro, body, table_data, footer, sort_order)
  SELECT v_hh, 'interactions', 'Thinking Through a Herb-Drug Interaction', 'Safety',
$b$Four questions to ask instead of avoiding herbs across the board. Most fear of interactions comes from not knowing the mechanism, not from actual risk (Safety)$b$,
    NULL,
$j${"columns": ["Question", "What to ask", "Example"], "rows": [
  {"cells": ["Therapeutic index", "How narrow is the gap between an effective dose and a harmful one, for the drug and for the herb?", "Warfarin and digoxin have narrow windows. Hawthorn has a wide margin; lily of the valley a narrow one"]},
  {"cells": ["Mechanism of action", "Does the herb add to the drug's effect, oppose it, or have nothing to do with it?", "Licorice raises BP and fluid retention, opposing antihypertensives. Strong hypotensive herbs add to BP medication"]},
  {"cells": ["Metabolism and clearance", "Does the herb change how the drug is cleared by liver (CYP) enzymes or the kidneys?", "Grapefruit inhibits CYP enzymes and raises drug levels. St. John's wort induces CYP3A4 and lowers them"]},
  {"cells": ["Consequences", "How serious would the problem be, how fast would it show up, and would anyone notice in time?", "Statins: a slow cholesterol nudge over months, easy to monitor. Anticoagulants: a serious bleed or clot within days"], "node_keys": ["anticoag"]}
]}$j$::jsonb,
$b$Safety information keeps evolving and no single source has the full picture. Cross-check several references, such as the AHPA Botanical Safety Handbook (2nd edition) and Stockley's Drug Interactions, and look for mechanisms, not just lists (Safety)$b$,
    6
  WHERE NOT EXISTS (SELECT 1 FROM herbal.flowchart_sections WHERE flowchart_id = v_hh AND slug = 'interactions');

  -- ===================================================================
  -- HEART HEALTH: herb terms
  -- ===================================================================
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_hh, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('St. John''s wort', 'Hypericum perforatum', 'flowering tops'),
    ('grapefruit',       'Citrus paradisi',      'peel'),
    ('bitter orange',    'Fructus Citri Aurantii', NULL::text),
    ('yohimbe',          'Pausinystalia johimbe', 'bark'),
    ('ginseng',          'Panax ginseng',        NULL)
  ) AS v(term, latin, part)
  WHERE NOT EXISTS (SELECT 1 FROM herbal.flowchart_herb_terms t WHERE t.flowchart_id = v_hh AND t.term = v.term);

  -- ===================================================================
  -- CARDIOVASCULAR: cautions
  -- ===================================================================
  UPDATE herbal.flowchart_callouts SET body =
$b$- **Red flags and case triage** (chest pain, stroke signs, BP of 180/120 or higher, fainting, calf swelling, and the green/yellow/red framework) are covered in the [[heart-health-herb-selection#safety|Heart Health safety screen]] (HH Safety)
- **Chest pain, breathlessness, or swelling:** medical care first. Herbs support, and do not replace, prescription treatment for angina and heart failure (BHC CV)
- **Blood thinners (warfarin):** avoid ginkgo, garlic, and ginger; rosemary not recommended; some fish oils add bleeding risk. Space other herbs 3+ hours from medications (C72). Ginseng, dong quai, and dan shen also affect platelets or clotting. Warfarin has a narrow margin, so tell the prescriber about any herbal change (HH Safety)
- **Several blood pressure drugs:** linden, nettle, cleavers, and oat straw may drop pressure too far; less is more (C72)
- **Lily of the valley** is a cardiac glycoside like foxglove: not for home use (C38, BHC CV). Dangerous alongside digoxin (HH Safety)
- **Licorice** can raise blood pressure in sodium-sensitive people (C18, HH W4). It also promotes fluid retention, so use caution with heart failure or diuretics, and long-term use lowers potassium (HH Safety)
- **Low potassium** from long-term licorice or stimulant laxatives raises arrhythmia risk and makes digoxin toxicity more likely, especially with a diuretic (HH Safety)
- **Hawthorn:** not good for a low heart rate (C60)
- **Motherwort** can worsen hypothyroid issues (C18)
- **Hibiscus:** not with low blood pressure or with hydrochlorothiazide (herb profile)
- **California poppy** and other hypnotics are also hypotensive; not with sedative medications (C3)
- **St. John's wort** interacts with cardiac drugs, antihypertensives, and anticoagulants (C40, C72). It speeds up the liver enzymes that clear warfarin and digoxin, lowering their levels (HH Safety)
- **Grapefruit** raises the levels of many drugs, including statins and calcium channel blockers (HH Safety)
- **Ask about supplements:** bitter orange (weight-loss and energy products) and yohimbe (men's health and athletic products) raise heart rate and blood pressure (HH Safety)$b$
  WHERE flowchart_id = v_cv AND section = 'safety' AND kind = 'warning';
  IF NOT FOUND THEN RAISE EXCEPTION 'Cardiovascular cautions callout not found'; END IF;

  -- ===================================================================
  -- CARDIOVASCULAR: sources row
  -- ===================================================================
  UPDATE herbal.flowchart_sections
     SET table_data = jsonb_set(table_data, '{rows}',
           (table_data -> 'rows') || '[{"cells": ["HH Safety", "Herbal Heart Health (Rosalee), Supplemental - Safety"]}]'::jsonb)
   WHERE flowchart_id = v_cv AND slug = 'sources'
     AND NOT (table_data -> 'rows') @> '[{"cells": ["HH Safety"]}]'::jsonb;

  -- ===================================================================
  -- CARDIOVASCULAR: herb terms
  -- ===================================================================
  INSERT INTO herbal.flowchart_herb_terms (flowchart_id, herb_id, term)
  SELECT v_cv, herbal.flowchart_herb_id(v.latin, v.part), v.term
  FROM (VALUES
    ('grapefruit',    'Citrus paradisi',        'peel'),
    ('bitter orange', 'Fructus Citri Aurantii', NULL::text),
    ('yohimbe',       'Pausinystalia johimbe',  'bark'),
    ('ginseng',       'Panax ginseng',          NULL),
    ('dong quai',     'Angelica sinensis',      NULL),
    ('dang gui',      'Angelica sinensis',      NULL)
  ) AS v(term, latin, part)
  WHERE NOT EXISTS (SELECT 1 FROM herbal.flowchart_herb_terms t WHERE t.flowchart_id = v_cv AND t.term = v.term);

  PERFORM herbal.validate_flowchart('heart-health-herb-selection');
  PERFORM herbal.validate_flowchart('cardiovascular-herb-selection');
END $$;
