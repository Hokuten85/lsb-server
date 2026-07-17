-- Module-owned drop lists. IDs 65000-65099 are reserved by legacy_limbus.
--
-- Central Temenos 3rd Floor normal mobs drop 0-2 Ancient Beastcoins. Retail
-- captures contain both zero- and one-coin kills, so the inherited 3236 list
-- (one guaranteed plus two optional rows) is impossible for this battlefield.
-- Keep the two inherited optional roll rates while removing the guaranteed row.

DELETE FROM `mob_droplist` WHERE `dropId` = 65000;

INSERT INTO `mob_droplist` VALUES (65000,0,0,1000,1875,240); -- Ancient Beastcoin, Very Common 24%
INSERT INTO `mob_droplist` VALUES (65000,0,0,1000,1875,240); -- Ancient Beastcoin, Very Common 24%
