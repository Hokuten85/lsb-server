-- Module-owned drop lists. IDs 4990-4999 are reserved by legacy_limbus.
--
-- Rebuild the reserved range on every activation so dbtool is idempotent.
DELETE FROM `mob_droplist` WHERE `dropId` BETWEEN 4990 AND 4999;

-- Central Temenos 3rd Floor normal mobs drop 0-2 Ancient Beastcoins. Retail
-- captures contain both zero- and one-coin kills, so the inherited 3236 list
-- (one guaranteed plus two optional rows) is impossible for this battlefield.
-- Keep the two inherited optional roll rates while removing the guaranteed row.

INSERT INTO `mob_droplist` VALUES (4990,0,0,1000,1875,240); -- Ancient Beastcoin, Very Common 24%
INSERT INTO `mob_droplist` VALUES (4990,0,0,1000,1875,240); -- Ancient Beastcoin, Very Common 24%

-- Central Temenos 4th Floor crate-spawned Mystic Avatars produced exactly
-- three coins in independent 2020 and 2021 retail captures. They must not
-- share Carbuncle's six-to-eight-coin drop list.
INSERT INTO `mob_droplist` VALUES (4991,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (4991,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (4991,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed

-- Central Apollyon normal mobs have a packet-observed 3-7 range. Preserve the
-- inherited three guaranteed and 10% optional rolls, adding the fourth
-- optional roll required by the observed seven-coin kill.
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
INSERT INTO `mob_droplist` VALUES (4992,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%

-- Eastern Temenos Mystic Avatars can drop two Ancient Beastcoins, while base
-- list 2860 caps them at one. Evidence: replay-filtered analyzer 2.1 SHA-256
-- 479973f7497bb19a76cd1fc9d3cf4213edde3e7bad6479ce1ad023ade4407395
-- proves a maximum of at least two. FFXIclopedia Mystic Avatar revision 842687
-- independently supports a two-coin maximum. Neither source proves the rate or
-- TH response, so the second standard TH-adjusted roll is a reversible 24%
-- operational baseline, not a retail-proven probability.
DELETE FROM `mob_droplist` WHERE `dropId` = 4993;

INSERT INTO `mob_droplist` VALUES (4993,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (4993,0,0,1000,1875,240);  -- Ancient Beastcoin, provisional Very Common 24%
