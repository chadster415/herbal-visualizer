-- 550: Correct three TCM energetics that disagree with the herb's traditional TCM reading
-- - Han Lian Cao (Eclipta): cooling/drying -> cooling/moistening. A yin tonic (paired with
--   Nu Zhen Zi in Er Zhi Wan) that nourishes liver and kidney yin; not a drying herb.
-- - Zhi Ke (mature bitter orange): neutral -> cooling. TCM nature is slightly cold.
--   Drying stays (acrid, bitter, moves qi and phlegm).
-- - Bai Zhu (white atractylodes): moisture neutral -> drying. Bitter-warm, dries damp and
--   strengthens the spleen. Warming stays.
-- Only the changed fields are marked inferred. Each update applies only while the old value
-- is still in place, so a later hand edit is never overwritten.
SET search_path TO herbal, public;

UPDATE herbal.herbs
SET moisture = 'moistening', moisture_inferred = true
WHERE pinyin_name = 'Han Lian Cao' AND is_tcm AND moisture = 'drying';

UPDATE herbal.herbs
SET temperature = 'cooling', temperature_inferred = true
WHERE pinyin_name = 'Zhi Ke' AND is_tcm AND temperature = 'neutral';

UPDATE herbal.herbs
SET moisture = 'drying', moisture_inferred = true
WHERE pinyin_name = 'Bai Zhu' AND is_tcm AND moisture = 'neutral';
