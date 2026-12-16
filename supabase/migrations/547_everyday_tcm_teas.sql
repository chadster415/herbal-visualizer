-- 547: Everyday TCM teas stay in Tea Builder suggestions
-- The Tea Builder hides TCM herbs from automatic suggestions unless "Include TCM herbs" is on.
-- These ten (mostly from 537) are everyday teas in their own right, so they stay visible
-- like the TCM additives (goji, jujube, citrus peels) do.
SET search_path TO herbal, public;

ALTER TABLE herbal.herb_tea_profiles
  ADD COLUMN IF NOT EXISTS everyday_tcm boolean NOT NULL DEFAULT false;

COMMENT ON COLUMN herbal.herb_tea_profiles.everyday_tcm IS
  'TCM herb drunk as an everyday tea; the Tea Builder suggests it even when TCM herbs are excluded.';

UPDATE herbal.herb_tea_profiles p
SET everyday_tcm = true
FROM herbal.herbs h
WHERE h.id = p.herb_id
  AND h.pinyin_name IN (
    'Ju Hua',       -- chrysanthemum
    'Jin Yin Hua',  -- honeysuckle
    'Sang Ye',      -- mulberry leaf
    'Zhu Ye',       -- bamboo leaf
    'Zi Su',        -- perilla
    'Huo Xiang',    -- agastache
    'Ge Gen',       -- kudzu root
    'Mai Men Dong', -- ophiopogon
    'Nu Zhen Zi',   -- ligustrum
    'Qing Pi'       -- green tangerine peel
  );
