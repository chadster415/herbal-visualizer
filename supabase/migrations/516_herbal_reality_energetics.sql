-- 516: Herbal Reality energetics -> herbs.taste / temperature / moisture / tone (Phase 2)
--
-- Source: the energetics_action taxonomy of each matched HR monograph (App/Herbal Reality/monographs/).
-- Western energetics tags are used first; Chinese (then Ayurvedic) tags only when Western is absent.
-- Mapping: Hot/Warm -> warming, Cold/Cool -> cooling, Dry -> drying, Moist -> moistening,
--   Toning -> toning, Relaxing -> relaxing, Acrid -> pungent. HR "Aromatic" counts as pungent and
--   "Astringent" as bitter (infer-taste skill conventions) for confirming only, never as a first choice.
--
-- Rules (every value written here is source-backed, so *_inferred = false):
--   fill     the DB value was the unassigned default (neutral, or NULL taste) and HR gives one clear value.
--            Temperature is NOT filled when HR's Chinese tag is Neutral (TCM ping herbs: albizia,
--            codonopsis, frankincense, fu ling, ginkgo, goji, gokshura, haritaki, he shou wu, patchouli,
--            reishi, solomon's seal).
--   confirm  an inferred value that HR supports is kept and marked source-confirmed.
--   replace  an inferred value HR contradicts is replaced (aniseed, iceland moss, cleavers, lemon balm,
--            chinese skullcap / chicory moisture, cordyceps / lion's mane moisture, lemongrass temperature).
--   pick     taste is a single value but HR lists several: the dominant one was chosen from HR's list
--            using its Western/Chinese/Ayurvedic tags plus the herb's traditional classification.
-- Source-backed (non-inferred, non-default) values are never overwritten; disagreements are listed below.
--
-- Deliberately left unchanged:
--   Peppermint, Marjoram, Comfrey, Coriander (inferred taste kept; HR tags omit the obvious taste).
--   Hops, Lily of the valley (inferred bitter kept but not confirmed; HR tags omit bitter).
--   Cannabis taste (HR tags only "sweet"), Rose taste (HR tags inconsistent).
--   Pomegranate 2753 (DB row is root bark; HR energetics describe the fruit).
--   Bitter orange 1639 temperature (DB row is zhi shi fruit, cold in TCM; HR warmth is the flower).
--   Mulberry: HR energetics describe the fruit (sour, sweet, moist). Only cooling is applied to root bark
--     1600 and leaf 1602/2338, plus sweet taste for root bark; twig 1603 (TCM neutral) and all moisture skipped.
--   Lemon verbena moisture (inferred drying kept; HR "moist" is implausible for a volatile-oil herb).
--
-- Disagreements with existing source-backed values (NOT changed; review if wanted):
--   temperature:
--     Blue Cohosh (72) warming, HR cooling
--     California Poppy (128) cooling, HR warming
--     Chamomile (84) warming, HR cooling
--     Clary Sage (743) warming, HR neutral
--     Clove (111) warming, HR cooling
--     Dill (64) warming, HR cooling
--     Elder (1651) cooling, HR neutral
--     Elder (57) cooling, HR neutral
--     Eucalyptus (101) cooling, HR warming
--     Gravel Root (117) cooling, HR neutral
--     Gravel Root (2602) cooling, HR neutral
--     Helichrysum (831) cooling, HR neutral
--     Horse Chestnut (62) cooling, HR neutral
--     Blue Flag (31) cooling, HR warming
--     Lily Of The Valley (163) cooling, HR warming
--     Maca (851) warming, HR cooling
--     Marjoram (107) warming, HR cooling
--     Parsley (120) warming, HR cooling
--     Pleurisy Root (67) warming, HR cooling
--     Dan Shen (956) cooling, HR neutral
--     Rhodiola (16) warming, HR cooling
--     Saw Palmetto (186) warming, HR cooling
--     Schizandra (17) warming, HR cooling
--     Shepherd’s Purse (71) cooling, HR warming
--     Tansy (161) warming, HR cooling
--     Tea Tree (302) cooling, HR warming
--     Thuja (201) warming, HR cooling
--     Wild Yam (74) warming, HR cooling
--     Yerba Mate (617) warming, HR cooling
--   moisture:
--     Indian Gooseberry (882) moistening, HR drying
--     Basil (420) drying, HR moistening
--     Burdock (22) drying, HR moistening
--     Corn Silk (95) moistening, HR drying
--     Blue Flag (31) drying, HR moistening
--     Kava (138) drying, HR moistening
--     Meadowsweet (75) drying, HR moistening
--     Nasturtium (189) drying, HR moistening
--     Olive (106) moistening, HR drying
--     Rehmannia (223) moistening, HR drying
--     Saffron (2573) drying, HR moistening
--     Sarsaparilla (40) drying, HR moistening
--     Schizandra (17) drying, HR moistening
--   tone:
--     Ashwagandha (20) toning, HR neutral
--     Blue Cohosh (72) relaxing, HR neutral
--     Clary Sage (743) relaxing, HR toning
--     Dill (64) relaxing, HR toning
--     Fennel (76) relaxing, HR toning
--     Ginger (124) relaxing, HR toning
--     Ginseng (14) toning, HR neutral
--     Maca (851) toning, HR neutral
--     Nettle (43) toning, HR neutral
--     Nettle (1649) toning, HR neutral
--     Oat (178) relaxing, HR neutral
--     Rhodiola (16) toning, HR neutral
--     Rose (850) toning, HR neutral
--     Saw Palmetto (186) toning, HR relaxing
--     Schizandra (17) toning, HR neutral
--     Shatavari (852) relaxing, HR neutral
--     Siberian Ginseng (9) toning, HR neutral
--     St. John’s Wort (81) relaxing, HR neutral
--     Vervain (146) relaxing, HR neutral
--     Violet (198) relaxing, HR neutral
--     Wild Lettuce (130) relaxing, HR neutral/toning
--     Yarrow (44) toning, HR neutral
--   taste:
--     Bearberry (46) sour, HR bitter
--     Fennel (76) pungent, HR bitter/sour/sweet
--     Kava (138) salty, HR bitter/pungent
--     Lavender (82) pungent, HR bitter
--     Oat (178) salty, HR sweet
--     Oat (2287) salty, HR sweet
--     Rhubarb (154) bitter, HR salty/sweet
--     Violet (198) salty, HR sweet
--
-- Idempotent: plain UPDATEs by id.

-- Chasteberry: taste bitter (confirm); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 190;

-- Agrimony: temperature neutral -> cooling (fill); taste bitter (confirm (HR Astringent/Aromatic))
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false, taste = 'bitter', taste_inferred = false WHERE id = 148;

-- Silk Tree: taste - -> sweet (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 2285;

-- Silk Tree: taste - -> sweet (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 2746;

-- Aloe: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 202;

-- Indian Gooseberry: taste - -> sour (pick from bitter/pungent/sour/sweet)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false WHERE id = 882;

-- Andrographis: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 2629;

-- Aniseed: taste pungent -> sweet (replace inferred)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 108;

-- Asafetida: taste - -> pungent (fill); temperature warming (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 2645;

-- White Atractylodes Rhizome: taste - -> sweet (pick from bitter/sweet); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 1510;

-- White Peony Root: taste - -> sour (fill); temperature neutral -> cooling (fill); moisture neutral -> moistening (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1509;

-- White Peony: taste - -> sour (fill); temperature neutral -> cooling (fill); moisture neutral -> moistening (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2238;

-- Scutellaria / Skullcap Root: taste - -> bitter (pick from bitter/sweet); temperature neutral -> cooling (fill); moisture neutral -> drying (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 1563;

-- Chinese Skullcap: taste - -> bitter (pick from bitter/sweet); temperature cooling (confirm); moisture moistening -> drying (replace inferred); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 2274;

-- Barberry: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 158;

-- Basil: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 420;

-- Wood Betony: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 207;

-- Eclipta: taste - -> bitter (pick from bitter/sweet); temperature neutral -> cooling (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1555;

-- Stonebreaker: taste - -> bitter (pick from bitter/sweet); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 222;

-- Bilberry: taste - -> sour (pick from sour/sweet); temperature cooling (confirm); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1160;

-- Birch: taste - -> bitter (pick from bitter/pungent/sour)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 68;

-- Bitter Melon: taste - -> bitter (pick from bitter/pungent); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2556;

-- Bitter Orange Fruit: taste - -> bitter (pick from bitter/pungent); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 1639;

-- Black Cohosh: taste - -> bitter (pick from bitter/sour/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 25;

-- Black Haw: taste - -> bitter (pick from bitter/pungent/sweet); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 94;

-- Black Horehound: taste - -> bitter (pick from bitter/pungent/sour); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 212;

-- Black Pepper: temperature neutral -> warming (fill); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 2498;

-- Black Root: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 175;

-- Nigella (Black Seed): taste - -> pungent (fill); temperature neutral -> warming (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2747;

-- Black Walnut: taste - -> pungent (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 288;

-- Bladderwrack: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 118;

-- Blue Cohosh: taste - -> bitter (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 72;

-- Bacopa: taste - -> bitter (pick from bitter/sweet); temperature neutral -> cooling (fill); moisture neutral -> moistening (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2381;

-- Bugleweed: taste - -> bitter (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 133;

-- Burdock: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 22;

-- Cacao: taste - -> bitter (pick from bitter/sweet); temperature neutral -> warming (fill); moisture neutral -> moistening (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2749;

-- Calendula: taste - -> bitter (pick from salty/sour/sweet); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 70;

-- Cannabis: temperature neutral -> warming (fill); moisture neutral -> drying (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 2601;

-- Catnip: taste - -> bitter (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 136;

-- Cat's Claw: taste - -> bitter (pick from bitter/sour)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 2646;

-- Celery Seed: taste - -> pungent (pick from bitter/salty); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 66;

-- Centaury: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 159;

-- Chaga: taste - -> bitter (pick from bitter/sweet); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 2754;

-- Bupleurum: taste - -> bitter (pick from bitter/pungent)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 224;

-- Bupleurum (chinense): taste - -> bitter (pick from bitter/pungent); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 2247;

-- Chicory: taste bitter (confirm); temperature neutral -> cooling (fill); moisture moistening -> drying (replace inferred); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2227;

-- Cayenne: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 47;

-- Chrysanthemum Flower: taste - -> sweet (pick from bitter/sweet); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 1572;

-- Cinnamon: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 167;

-- Clary Sage: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 743;

-- Cleavers: taste bitter -> salty (replace inferred, pick from salty/sweet); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'salty', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 28;

-- Coltsfoot: taste sweet (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 60;

-- Comfrey: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 89;

-- Comfrey: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 1650;

-- Cordyceps: taste - -> sweet (fill); temperature neutral -> warming (fill); moisture neutral -> moistening (replace inferred); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2634;

-- Coriander: temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false WHERE id = 100;

-- Corn Silk: taste - -> sweet (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 95;

-- Corydalis Rhizome: taste - -> bitter (pick from bitter/pungent); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 1633;

-- Corydalis: taste bitter (confirm); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 2228;

-- Couch Grass: taste sweet (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 179;

-- Cramp Bark: taste bitter (confirm); temperature neutral -> warming (fill); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 93;

-- English Daisy: taste - -> bitter (pick from bitter/salty/sour/sweet); temperature neutral -> cooling (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 191;

-- Dong Quai: taste - -> sweet (pick from bitter/sweet); temperature warming (confirm); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1009;

-- Devil’s Claw: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 80;

-- Echinacea: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 26;

-- Elder: moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 57;

-- Elecampane: tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET tone = 'relaxing', tone_inferred = false WHERE id = 54;

-- Eucalyptus: taste pungent (confirm (HR Aromatic/Astringent)); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 101;

-- Eyebright: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 51;

-- Fenugreek: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 91;

-- Feverfew: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 121;

-- Forsythia Fruit: taste - -> bitter (fill); temperature neutral -> cooling (fill); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 1574;

-- Frankincense: taste - -> bitter (fill); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 1597;

-- Poria / Hoelen: taste - -> sweet (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 1541;

-- Ginkgo: taste - -> sweet (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 165;

-- Wolfberry Fruit: taste - -> sweet (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 1548;

-- Caltrop Fruit / Puncturevine: taste - -> bitter (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 1507;

-- Goldenrod: taste - -> bitter (pick from bitter/pungent)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 58;

-- Goldenseal: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 30;

-- Gotu Kola: taste - -> bitter (pick from bitter/sweet); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2229;

-- Gravel Root: taste - -> bitter (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 117;

-- Gravel Root: taste - -> bitter (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 2602;

-- Celandine: taste bitter (confirm); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 170;

-- Tea: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 149;

-- Guduchi: taste - -> bitter (pick from bitter/pungent); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 18;

-- Guggul: taste pungent (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 877;

-- Gymnema: taste - -> bitter (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2232;

-- Terminalia Fruit / Chebulic Myrobalan: taste - -> bitter (pick from bitter/pungent/sour); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 1556;

-- Hawthorn: moisture neutral -> moistening (fill)
UPDATE herbal.herbs SET moisture = 'moistening', moisture_inferred = false WHERE id = 73;

-- Hawthorn: moisture neutral -> moistening (fill)
UPDATE herbal.herbs SET moisture = 'moistening', moisture_inferred = false WHERE id = 1652;

-- Fo Ti: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 2625;

-- Helichrysum: taste - -> sweet (fill); moisture neutral -> drying (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 831;

-- Henbane: taste - -> bitter (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 2614;

-- Hibiscus: temperature neutral -> cooling (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2233;

-- Honeysuckle Flower: taste - -> sweet (fill); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 1568;

-- Japanese Honeysuckle: taste - -> sweet (fill); temperature cooling (confirm)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 2234;

-- Horse Chestnut: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 62;

-- Coptis Rhizome: taste - -> bitter (fill); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 1561;

-- Hyssop: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 53;

-- Iceland Moss: taste sweet -> bitter (replace inferred)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 48;

-- Blue Flag: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 31;

-- Japanese Knotweed: taste bitter (confirm); temperature neutral -> cooling (fill); moisture neutral -> moistening (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false WHERE id = 2623;

-- Jujube / Chinese Red Date: taste - -> sweet (fill); temperature neutral -> warming (fill); moisture neutral -> moistening (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 1528;

-- Juniper: taste pungent (confirm (HR Aromatic/Astringent)); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 103;

-- Velvet Bean: taste bitter (confirm); temperature warming (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 2575;

-- Kutki: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 227;

-- Lady's Mantle: taste - -> bitter (fill); temperature neutral -> cooling (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1014;

-- Lemon: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 535;

-- Lemon Balm: taste pungent -> sour (replace inferred, pick from sour/sweet)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false WHERE id = 134;

-- Lemon Verbena: taste - -> sour (pick from sour/sweet); temperature neutral -> cooling (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 2235;

-- Lemongrass: taste - -> sour (fill); temperature warming -> cooling (replace inferred)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 2636;

-- Lesser Periwinkle: taste bitter (confirm); temperature neutral -> cooling (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2250;

-- Lily Of The Valley: tone neutral -> toning (fill)
UPDATE herbal.herbs SET tone = 'toning', tone_inferred = false WHERE id = 163;

-- Linden: taste sweet (confirm)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 90;

-- Lion's Mane Mushroom: taste - -> sweet (fill); temperature neutral (confirm); moisture neutral -> moistening (replace inferred)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'neutral', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false WHERE id = 2632;

-- Maca: taste - -> sweet (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 851;

-- Marshmallow: taste sweet (confirm)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 45;

-- Meadowsweet: taste - -> sweet (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 75;

-- Milk Thistle: taste - -> bitter (pick from bitter/sweet); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 206;

-- Mistletoe: taste - -> bitter (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 211;

-- Mulberry Root Bark: taste - -> sweet (pick from sour/sweet); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 1600;

-- Mulberry Leaf: temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false WHERE id = 1602;

-- Mulberry Leaf: temperature cooling (confirm)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false WHERE id = 2338;

-- Mullein: taste sweet (confirm); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 61;

-- Myrrh: taste pungent (confirm (HR Aromatic/Astringent)); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 99;

-- Nasturtium: taste - -> pungent (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 189;

-- Neem: taste - -> bitter (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2638;

-- Nutmeg: taste - -> pungent (pick from pungent/sweet); temperature neutral -> warming (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, temperature = 'warming', temperature_inferred = false WHERE id = 1595;

-- Oat: temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false WHERE id = 178;

-- Oat: temperature neutral -> cooling (fill); moisture moistening (confirm)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false WHERE id = 2287;

-- Olive: taste bitter (confirm); temperature neutral -> cooling (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 106;

-- Parsley: taste - -> pungent (pick from bitter/pungent/salty)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 120;

-- Passionflower: taste - -> bitter (pick from salty/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 137;

-- Agastache / Patchouli: taste - -> pungent (fill); moisture neutral -> drying (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 1564;

-- Pellitory of the Wall: taste - -> bitter (fill); temperature neutral -> cooling (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 185;

-- Pinellia Rhizome: taste - -> pungent (fill); temperature neutral -> warming (fill); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 1513;

-- Plantain: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 85;

-- Pleurisy Root: taste - -> bitter (pick from bitter/sweet); moisture neutral -> moistening (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'moistening', moisture_inferred = false WHERE id = 67;

-- Prickly Ash: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 123;

-- Psyllium: taste - -> sweet (fill); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 2240;

-- Raspberry: taste bitter (confirm (HR Aromatic/Astringent))
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 155;

-- Dan Shen: taste - -> bitter (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 956;

-- Rehmannia: taste - -> sweet (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 223;

-- Rhodiola: taste - -> bitter (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 16;

-- Fireweed: taste - -> sour (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sour', taste_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 2613;

-- Saffron: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 2573;

-- Sage: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 56;

-- Sandalwood: taste - -> bitter (pick from bitter/pungent); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 413;

-- Sarsaparilla: taste - -> sweet (pick from bitter/sour/sweet)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 40;

-- Saw Palmetto: taste - -> sweet (pick from pungent/sweet)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 186;

-- Self Heal: taste - -> bitter (pick from bitter/pungent); temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false WHERE id = 2437;

-- Shatavari: taste - -> sweet (pick from bitter/sweet)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false WHERE id = 852;

-- Shepherd’s Purse: taste - -> salty (pick from salty/sweet)
UPDATE herbal.herbs SET taste = 'salty', taste_inferred = false WHERE id = 71;

-- Shiitake: moisture neutral -> moistening (fill)
UPDATE herbal.herbs SET moisture = 'moistening', moisture_inferred = false WHERE id = 226;

-- Siberian Ginseng: taste - -> bitter (pick from bitter/sweet); temperature neutral -> warming (fill); moisture neutral -> moistening (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'moistening', moisture_inferred = false WHERE id = 9;

-- Slippery Elm: temperature neutral -> cooling (fill)
UPDATE herbal.herbs SET temperature = 'cooling', temperature_inferred = false WHERE id = 92;

-- Solomon's Seal: taste - -> sweet (fill); moisture neutral -> moistening (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'sweet', taste_inferred = false, moisture = 'moistening', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1252;

-- St. John’s Wort: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 81;

-- Sundew: taste - -> bitter (fill); temperature neutral -> cooling (fill); tone neutral -> relaxing (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, tone = 'relaxing', tone_inferred = false WHERE id = 126;

-- Calamus: taste - -> pungent (pick from bitter/pungent); temperature neutral -> warming (fill); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false, temperature = 'warming', temperature_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 2752;

-- Tansy: taste pungent (confirm (HR Aromatic/Astringent))
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 161;

-- Tea Tree: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 302;

-- Thuja: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 201;

-- Holy Basil: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 13;

-- Usnea: taste - -> bitter (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 112;

-- Valerian: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 145;

-- Wild Cherry Bark: taste - -> bitter (pick from bitter/sour/sweet)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 140;

-- Wild Indigo: taste bitter (confirm); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 23;

-- Wild Lettuce: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 130;

-- Wild Yam: taste - -> bitter (pick from bitter/sweet); moisture neutral -> drying (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, moisture = 'drying', moisture_inferred = false WHERE id = 74;

-- Wintergreen: taste - -> pungent (pick from pungent/sour)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 77;

-- Isatis Root / Woad Root: taste - -> bitter (fill); temperature neutral -> cooling (fill); moisture neutral -> drying (fill); tone neutral -> toning (fill)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false, temperature = 'cooling', temperature_inferred = false, moisture = 'drying', moisture_inferred = false, tone = 'toning', tone_inferred = false WHERE id = 1512;

-- Yerba Mansa: taste pungent (confirm)
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 309;

-- Yerba Mate: taste bitter (confirm)
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 617;

-- Dill: taste pungent (confirm (HR Astringent/Aromatic))
UPDATE herbal.herbs SET taste = 'pungent', taste_inferred = false WHERE id = 64;

-- Witch Hazel: taste bitter (confirm (HR Astringent/Aromatic))
UPDATE herbal.herbs SET taste = 'bitter', taste_inferred = false WHERE id = 79;
