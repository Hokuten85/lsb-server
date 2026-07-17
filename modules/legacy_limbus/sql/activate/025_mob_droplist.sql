-- Module-owned drop lists. IDs 65000-65099 are reserved by legacy_limbus.
--
-- Central Temenos 3rd Floor normal mobs drop 0-2 Ancient Beastcoins. Retail
-- captures contain both zero- and one-coin kills, so the inherited 3236 list
-- (one guaranteed plus two optional rows) is impossible for this battlefield.
-- Keep the two inherited optional roll rates while removing the guaranteed row.

DELETE FROM `mob_droplist` WHERE `dropId` = 65000;

INSERT INTO `mob_droplist` VALUES (65000,0,0,1000,1875,240); -- Ancient Beastcoin, Very Common 24%
INSERT INTO `mob_droplist` VALUES (65000,0,0,1000,1875,240); -- Ancient Beastcoin, Very Common 24%

-- Central Temenos 4th Floor crate-spawned Mystic Avatars produced exactly
-- three coins in independent 2020 and 2021 retail captures. They must not
-- share Carbuncle's six-to-eight-coin drop list.
INSERT INTO `mob_droplist` VALUES (65001,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (65001,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (65001,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed

-- Central Apollyon normal mobs have a packet-observed 3-7 range. Preserve the
-- inherited three guaranteed and 10% optional rolls, adding the fourth
-- optional roll required by the observed seven-coin kill.
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,1000); -- Ancient Beastcoin, guaranteed
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
INSERT INTO `mob_droplist` VALUES (65002,0,0,1000,1875,100);  -- Ancient Beastcoin, Uncommon 10%
