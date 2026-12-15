-- Migration 543: Herbal Heart Health - Week 5 - herb pairs
-- Source: Week 5 - Arrhythmia, Heart Failure, Stroke and Long COVID (Richard Mandelbaum RH)
--
-- 1. Bugleweed (133) + Motherwort (131): pair already exists (Priest & Priest, 1982);
--    class context appended to combined_summary (guarded so re-runs don't append twice)
-- 2. Bugleweed (133) + Night-Blooming Cereus (2616): new
--    ("pairs well with cooling motherwort and moistening night-blooming cactus")
-- 3. Ginseng (14) + Ophiopogon Tuber (1579): new - Ren Shen + Mai Dong, the yang/yin-nourishing
--    monarch herbs of Shensongyangxin, explicitly noted as balancing each other
-- Reference pattern: migration 243 (WHERE NOT EXISTS is the sole idempotency guard)

SET search_path TO herbal, public;

DO $$
DECLARE
  v_pair_id INTEGER;
BEGIN

  -- -- 1. Bugleweed (133) + Motherwort (131): append class context ------------------
  UPDATE herbal.herb_pairs
     SET combined_summary = COALESCE(combined_summary || ' | ', '')
         || 'Herbal Heart Health class notes (Richard Mandelbaum): bugleweed is the gentler, cooling, drying option for sensitive people for whom motherwort feels too strong; the two pair well for palpitations and tachycardia, including from hyperthyroidism.'
   WHERE herb1_id = LEAST(131, 133) AND herb2_id = GREATEST(131, 133)
     AND COALESCE(combined_summary, '') NOT LIKE '%Herbal Heart Health%';

  -- -- 2. Bugleweed (133) + Night-Blooming Cereus (2616) ----------------------------
  INSERT INTO herbal.herb_pairs (herb1_id, herb2_id, source, combined_summary)
  VALUES (
    LEAST(133, 2616), GREATEST(133, 2616),
    'Richard Mandelbaum, Herbal Heart Health (Herbs with Rosalee)',
    'Bugleweed is gently bitter, cooling, and drying, for a racing, agitated heart that lacks power. Night-blooming cactus is warming, moistening, and yin-nourishing ("bringing on the rain"), indicated for fear and dread with a rapid, weak, irregular pulse. Together they calm tachycardia and palpitations while the cactus offsets bugleweed''s drying nature.'
  )
  ON CONFLICT (herb1_id, herb2_id) DO NOTHING;

  SELECT id INTO v_pair_id FROM herbal.herb_pairs
  WHERE herb1_id = LEAST(133, 2616) AND herb2_id = GREATEST(133, 2616);

  INSERT INTO herbal.herb_pair_indications (pair_id, indication, sort_order)
  SELECT v_pair_id, ind, ord FROM (VALUES
    ('Palpitations and tachycardia', 10),
    ('Racing heart with anxiety or fear', 20),
    ('Deficient heart yin with heat', 30)
  ) AS t(ind, ord)
  WHERE NOT EXISTS (SELECT 1 FROM herbal.herb_pair_indications WHERE pair_id = v_pair_id);

  INSERT INTO herbal.herb_pair_herb_properties (pair_id, herb_id, property, sort_order)
  SELECT v_pair_id, hid, prop, ord FROM (VALUES
    (133,  'Cooling, drying; calms rapid, tumultuous heart action that lacks power', 10),
    (2616, 'Warming, moistening yin-nourishing nervine; positively inotropic heart tonic', 10)
  ) AS t(hid, prop, ord)
  WHERE NOT EXISTS (SELECT 1 FROM herbal.herb_pair_herb_properties WHERE pair_id = v_pair_id);

  RAISE NOTICE 'Pair 2 done: Bugleweed + Night-Blooming Cereus (id=%)', v_pair_id;

  -- -- 3. Ginseng (14) + Ophiopogon Tuber (1579) ------------------------------------
  INSERT INTO herbal.herb_pairs (herb1_id, herb2_id, source, combined_summary)
  VALUES (
    LEAST(14, 1579), GREATEST(14, 1579),
    'Richard Mandelbaum, Herbal Heart Health (Herbs with Rosalee)',
    'Ren Shen (yang-nourishing) and Mai Dong (yin-nourishing) are the two monarch herbs of the Chinese formula Shensongyangxin, balancing each other. An RCT found the formula significantly increased heart rate in bradycardia without severe side effects (Liu et al. 2014), and it has also been shown helpful for arrhythmia (Lu et al. 2024).'
  )
  ON CONFLICT (herb1_id, herb2_id) DO NOTHING;

  SELECT id INTO v_pair_id FROM herbal.herb_pairs
  WHERE herb1_id = LEAST(14, 1579) AND herb2_id = GREATEST(14, 1579);

  INSERT INTO herbal.herb_pair_indications (pair_id, indication, sort_order)
  SELECT v_pair_id, ind, ord FROM (VALUES
    ('Bradycardia', 10),
    ('Arrhythmia', 20),
    ('Balancing yin and yang of the heart', 30)
  ) AS t(ind, ord)
  WHERE NOT EXISTS (SELECT 1 FROM herbal.herb_pair_indications WHERE pair_id = v_pair_id);

  INSERT INTO herbal.herb_pair_herb_properties (pair_id, herb_id, property, sort_order)
  SELECT v_pair_id, hid, prop, ord FROM (VALUES
    (14,   'Yang-nourishing monarch; warming adaptogen', 10),
    (1579, 'Yin-nourishing monarch; balances the warmth of ginseng', 10)
  ) AS t(hid, prop, ord)
  WHERE NOT EXISTS (SELECT 1 FROM herbal.herb_pair_herb_properties WHERE pair_id = v_pair_id);

  RAISE NOTICE 'Pair 3 done: Ginseng + Ophiopogon (id=%)', v_pair_id;
END $$;
