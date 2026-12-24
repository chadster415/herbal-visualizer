-- Migration 572: Intake screen wording for the flowchart branches added in 571 (Bellebuono disorders)
--
-- Part 4 body-system screen questions (sys:*) and the matching pre-consult checklist options (pre:systems,
-- linked by intake_prefill) now name the new branches, so a "no" can't hide them:
--   circulation: low blood pressure, heart attack      nervous: grief, memory, focus, dementia, Parkinson's
--   menstrual: pelvic pain, conceiving, birth, weaning  immune: cold sores, Lyme      skin: lice, burns, wounds
--   urinary: protein in the urine                       mens: energy, hair loss
-- Musculoskeletal (joint pain, bone density) and digestive (gas, bloating) already cover their new branches.
-- Labels only: option keys (and so the fillable PDF field names) are unchanged. Re-runnable.

SET search_path TO herbal, public;

UPDATE herbal.intake_questions q
SET prompt = v.prompt
FROM (VALUES
  ('sys:circulation', 'Any trouble with high or low blood pressure, cholesterol, cold hands and feet, varicose veins, or a past stroke or heart attack?'),
  ('sys:nervous',     'Any anxiety, low mood or grief, burnout, headaches, nerve pain, tinnitus or vertigo, or trouble with memory, focus, or brain health (dementia, Parkinson''s)?'),
  ('sys:menstrual',   'Any painful, heavy, missing or irregular periods, PMS, pelvic pain, endometriosis, PCOS, trouble conceiving, menopause symptoms, or an upcoming birth or weaning?'),
  ('sys:immune',      'Do you catch everything or recover slowly? Any autoimmune condition, allergies, swollen glands, recurring infections, cold sores, or Lyme disease?'),
  ('sys:skin',        'Any eczema, psoriasis, acne, fungal infection, lice, burns or slow-healing wounds, or very dry or oily skin?'),
  ('sys:urinary',     'Any burning, urgency, stones, water retention, leaking, getting up at night to urinate, or protein in the urine?'),
  ('sys:mens',        'Any prostate, erection, libido, testosterone, fertility, energy, or hair loss concerns?')
) AS v(qkey, prompt)
WHERE q.key = v.qkey;

-- Pre-consult checklist options, matched through the prefill row that maps each one to its sys:* question
UPDATE herbal.intake_options po
SET label = v.label
FROM (VALUES
  ('sys:circulation', 'Circulation: high or low blood pressure, cholesterol, cold hands and feet, varicose veins, a past stroke or heart attack'),
  ('sys:nervous',     'Mood, nerves, and brain: anxiety, low mood, grief, burnout, headaches, nerve pain, ringing ears, dizziness, memory or focus'),
  ('sys:menstrual',   'Periods, fertility, and menopause: painful, heavy, missing or irregular periods, PMS, pelvic pain, endometriosis, PCOS, trouble conceiving, hot flashes, birth or weaning'),
  ('sys:immune',      'Immunity: catching everything, slow recovery, allergies, autoimmune conditions, swollen glands, cold sores, Lyme disease'),
  ('sys:skin',        'Skin: eczema, psoriasis, acne, fungal infections, lice, burns or slow-healing wounds, very dry or oily skin'),
  ('sys:urinary',     'Urinary: burning, urgency, stones, leaking, getting up at night to urinate, protein in the urine'),
  ('sys:mens',        'Men''s health: prostate, erections, libido, testosterone, fertility, energy, hair loss')
) AS v(qkey, label)
JOIN herbal.intake_questions fq ON fq.key = v.qkey
JOIN herbal.intake_prefill p ON p.full_question_id = fq.id
JOIN herbal.intake_questions pq ON pq.id = p.pre_question_id AND pq.key = 'pre:systems'
WHERE po.id = p.pre_option_id;

DO $$ BEGIN PERFORM herbal.validate_intake(); END $$;
