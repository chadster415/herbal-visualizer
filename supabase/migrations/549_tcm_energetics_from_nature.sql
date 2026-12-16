-- 549: Energetics for 86 TCM herbs from their traditional TCM nature
-- These herbs had the placeholder neutral/neutral and no constituent data, so the
-- constituent rules (infer-energetics skill) cannot apply. Temperature follows each herb's
-- standard TCM nature: warm/hot -> warming, cool/cold -> cooling, neutral stays neutral.
-- Moisture is set only where the TCM category is clear (yin/blood tonics and moistening herbs
-- -> moistening; aromatic damp-resolving, damp-draining, bitter-cold damp-heat and astringent
-- herbs -> drying); the rest keep neutral and are not flagged.
-- Every value set here is marked inferred. Updates apply only while the placeholder is still
-- in place, so source-confirmed or hand-edited values are never overwritten.
SET search_path TO herbal, public;

UPDATE herbal.herbs h
SET temperature = CASE WHEN h.temperature = 'neutral' AND NOT h.temperature_inferred
                       THEN v.temperature::herbal.temperature_energetic ELSE h.temperature END,
    temperature_inferred = CASE WHEN h.temperature = 'neutral' AND NOT h.temperature_inferred
                                THEN true ELSE h.temperature_inferred END,
    moisture = CASE WHEN v.moisture IS NOT NULL AND h.moisture = 'neutral' AND NOT h.moisture_inferred
                    THEN v.moisture::herbal.moisture_energetic ELSE h.moisture END,
    moisture_inferred = CASE WHEN v.moisture IS NOT NULL AND h.moisture = 'neutral' AND NOT h.moisture_inferred
                             THEN true ELSE h.moisture_inferred END
FROM (VALUES
  ('Bai He', 'cooling', 'moistening'),
  ('Bai Ji', 'cooling', NULL::text),
  ('Bai Ji Li', 'warming', NULL::text),
  ('Bai Qian', 'warming', NULL::text),
  ('Bai Zi Ren', 'neutral', 'moistening'),
  ('Bie Jia', 'cooling', 'moistening'),
  ('Bing Lang', 'warming', NULL::text),
  ('Bu Gu Zhi', 'warming', 'drying'),
  ('Cang Er Zi', 'warming', 'drying'),
  ('Cang Zhu', 'warming', 'drying'),
  ('Chan Tui', 'cooling', NULL::text),
  ('Chi Shao', 'cooling', NULL::text),
  ('Chuan Bei Mu', 'cooling', 'moistening'),
  ('Chuan Lian Zi', 'cooling', NULL::text),
  ('Chuan Xiong', 'warming', 'drying'),
  ('Ci Shi', 'cooling', NULL::text),
  ('Dan Dou Chi', 'cooling', NULL::text),
  ('Dan Nan Xing', 'cooling', NULL::text),
  ('Di Gu Pi', 'cooling', NULL::text),
  ('Du Huo', 'warming', 'drying'),
  ('Du Zhong', 'warming', NULL::text),
  ('E Jiao', 'neutral', 'moistening'),
  ('E Zhu', 'warming', NULL::text),
  ('Fang Feng', 'warming', NULL::text),
  ('Fu Ling', 'neutral', 'drying'),
  ('Fu Xiao Mai', 'cooling', NULL::text),
  ('Fu Zi', 'warming', 'drying'),
  ('Gua Lou', 'cooling', 'moistening'),
  ('Gui Ban', 'cooling', 'moistening'),
  ('Hai Jin Sha', 'cooling', 'drying'),
  ('Hai Tong Pi', 'neutral', 'drying'),
  ('Han Fang Ji', 'cooling', 'drying'),
  ('Hong Hua', 'warming', NULL::text),
  ('Hu Tao Ren', 'warming', 'moistening'),
  ('Hua Shi', 'cooling', 'drying'),
  ('Huang Bai', 'cooling', 'drying'),
  ('Ji Nei Jin', 'neutral', NULL::text),
  ('Jie Geng', 'neutral', NULL::text),
  ('Jin Qian Cao', 'cooling', 'drying'),
  ('Ju He', 'neutral', NULL::text),
  ('Li Zhi He', 'warming', NULL::text),
  ('Lian Zi', 'neutral', NULL::text),
  ('Long Gu', 'neutral', 'drying'),
  ('Mang Xiao', 'cooling', 'moistening'),
  ('Mu Dan Pi', 'cooling', NULL::text),
  ('Mu Li', 'cooling', 'drying'),
  ('Mu Xiang', 'warming', 'drying'),
  ('Pei Lan', 'neutral', 'drying'),
  ('Pu Huang', 'neutral', NULL::text),
  ('Qian Hu', 'cooling', NULL::text),
  ('Qian Shi', 'neutral', 'drying'),
  ('Qiang Huo', 'warming', 'drying'),
  ('Qin Jiao', 'cooling', NULL::text),
  ('San Leng', 'neutral', NULL::text),
  ('San Qi', 'warming', NULL::text),
  ('Sang Ji Sheng', 'neutral', NULL::text),
  ('Sang Zhi', 'neutral', NULL::text),
  ('Sha Yuan Zi', 'warming', NULL::text),
  ('Shan Dou Gen', 'cooling', NULL::text),
  ('She Gan', 'cooling', NULL::text),
  ('Shi Chang Pu', 'warming', 'drying'),
  ('Shi Di', 'neutral', NULL::text),
  ('Shi Gao', 'cooling', NULL::text),
  ('Shu Di', 'warming', 'moistening'),
  ('Shu Mi', 'neutral', NULL::text),
  ('Suan Zao Ren', 'neutral', 'moistening'),
  ('Tian Men Dong', 'cooling', 'moistening'),
  ('Ting Li Zi', 'cooling', 'drying'),
  ('Wu Ling Zhi', 'warming', NULL::text),
  ('Wu Yao', 'warming', NULL::text),
  ('Wu Zhu Yu', 'warming', 'drying'),
  ('Xi Xin', 'warming', 'drying'),
  ('Xiang Fu', 'neutral', NULL::text),
  ('Xie Bai', 'warming', NULL::text),
  ('Xin Yi Hua', 'warming', 'drying'),
  ('Xing Ren', 'warming', 'moistening'),
  ('Xu Duan', 'warming', NULL::text),
  ('Yi Zhi Ren', 'warming', 'drying'),
  ('Yu Jin', 'cooling', NULL::text),
  ('Yuan Zhi', 'warming', NULL::text),
  ('Ze Xie', 'cooling', 'drying'),
  ('Zhi Mu', 'cooling', 'moistening'),
  ('Zhi Shi', 'cooling', NULL::text),
  ('Zhi Zi', 'cooling', 'drying'),
  ('Zhu Ru', 'cooling', NULL::text),
  ('Zi Wan', 'warming', 'moistening')
) AS v(pinyin, temperature, moisture)
WHERE h.pinyin_name = v.pinyin AND h.is_tcm;

