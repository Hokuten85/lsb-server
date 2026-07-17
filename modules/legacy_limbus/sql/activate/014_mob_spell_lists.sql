-- Packet-observed spell profiles that belong only to original Limbus mobs.
-- Dedicated IDs avoid changing similarly named/familied mobs outside the module.
DELETE FROM `mob_spell_lists` WHERE `spell_list_id` BETWEEN 65020 AND 65039;

-- Three independent Central Temenos Basement captures show the humanoid
-- Temenos Ghrah casting all six tier-IV elemental nukes, all six tier-III -ga
-- nukes, Sleep II, and Sleepga II.  The base pool had spellList 0, leaving the
-- BLM/WAR boss unable to cast at all.  Community Ghrah references independently
-- state that every form casts magic.
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,147,0,255); -- Fire IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,152,0,255); -- Blizzard IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,157,0,255); -- Aero IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,162,0,255); -- Stone IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,167,0,255); -- Thunder IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,172,0,255); -- Water IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,176,0,255); -- Firaga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,181,0,255); -- Blizzaga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,186,0,255); -- Aeroga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,191,0,255); -- Stonega III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,196,0,255); -- Thundaga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,201,0,255); -- Waterga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,259,0,255); -- Sleep II
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',65020,274,0,255); -- Sleepga II

-- Preserve the base elemental profiles under module-owned IDs, then widen only
-- the spells directly observed at legacy Limbus levels.  The base lists phase
-- these debuffs out at level 50/75, but independent captures show the level-75+
-- Limbus elementals still selecting them.
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Air',65021,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=12;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Earth',65022,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=13;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Ice',65023,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=14;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Water',65024,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=15;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Thunder',65025,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=16;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Fire',65026,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=17;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Light',65027,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=19;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Dark',65039,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=18;

UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65021 AND `spell_id` IN (237);      -- Choke
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65022 AND `spell_id` IN (56,238);   -- Slow, Rasp
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65023 AND `spell_id` IN (236);      -- Frost
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65024 AND `spell_id` IN (240);      -- Drown
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65025 AND `spell_id` IN (239);      -- Shock
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65026 AND `spell_id` IN (235);      -- Burn
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=65027 AND `spell_id` IN (24,46,51,108); -- Dia II, Protect IV, Shell IV, Regen

-- Three Light Elemental captures also establish these spells, which are absent
-- rather than merely level-gated in the base Elemental_Light profile.
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',65027,34,0,255);  -- Diaga II
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',65027,53,0,255);  -- Blink
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',65027,54,0,255);  -- Stoneskin
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',65027,55,0,255);  -- Aquaveil
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',65027,57,0,255);  -- Haste

-- Clone the remaining shared profiles before applying packet-observed Limbus
-- availability.  ON DUPLICATE widens an inherited row and inserts a row that
-- the base profile lacks, without altering the world-wide source list.
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-BLM',65028,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=2;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-RDM',65029,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=3;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-PLD',65030,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=4;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-DRK',65031,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=5;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-BRD',65032,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=6;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-NIN',65033,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=7;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Ahriman',65034,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=11;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-WHM',65035,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=20;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Undead',65036,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=28;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Magic-Pot',65037,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=36;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Weapon',65038,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=42;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,147,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,152,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,157,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,167,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,172,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,176,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,186,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,196,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,214,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,226,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,231,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,235,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,236,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,240,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,245,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,247,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,249,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,250,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,252,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,253,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,254,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,258,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,259,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,273,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',65028,274,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',65029,24,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',65029,34,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',65029,46,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',65029,108,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',65029,253,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-PLD',65030,29,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',65031,145,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',65031,150,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',65031,155,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',65031,170,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',65031,220,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BRD',65032,421,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BRD',65032,423,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,321,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,324,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,327,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,330,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,333,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,336,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,339,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,345,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,348,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',65033,351,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',65034,152,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',65034,235,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',65034,237,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',65034,247,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',65034,259,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',65034,273,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',65035,5,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',65035,10,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',65035,24,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',65035,30,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',65035,34,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',65035,46,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',65036,172,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',65036,236,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',65036,237,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',65036,238,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Magic-Pot',65037,237,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Magic-Pot',65037,240,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Magic-Pot',65037,253,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',65038,34,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',65038,221,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',65038,254,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',65038,258,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Water',65024,226,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255; -- Poisonga II
