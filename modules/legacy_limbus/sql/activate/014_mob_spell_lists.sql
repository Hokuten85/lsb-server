-- Packet-observed spell profiles that belong only to original Limbus mobs.
-- Dedicated IDs avoid changing similarly named/familied mobs outside the module.
-- Keep IDs below the map runtime's exclusive MAX_MOBSPELLLIST_ID limit (5000).
DELETE FROM `mob_spell_lists` WHERE `spell_list_id` BETWEEN 4920 AND 4939;

-- Three independent Central Temenos Basement captures show the humanoid
-- Temenos Ghrah casting all six tier-IV elemental nukes, all six tier-III -ga
-- nukes, Sleep II, and Sleepga II.  The base pool had spellList 0, leaving the
-- BLM/WAR boss unable to cast at all.  Community Ghrah references independently
-- state that every form casts magic.
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,147,0,255); -- Fire IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,152,0,255); -- Blizzard IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,157,0,255); -- Aero IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,162,0,255); -- Stone IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,167,0,255); -- Thunder IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,172,0,255); -- Water IV
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,176,0,255); -- Firaga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,181,0,255); -- Blizzaga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,186,0,255); -- Aeroga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,191,0,255); -- Stonega III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,196,0,255); -- Thundaga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,201,0,255); -- Waterga III
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,259,0,255); -- Sleep II
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Temenos-Ghrah',4920,274,0,255); -- Sleepga II

-- Preserve the base elemental profiles under module-owned IDs, then widen only
-- the spells directly observed at legacy Limbus levels.  The base lists phase
-- these debuffs out at level 50/75, but independent captures show the level-75+
-- Limbus elementals still selecting them.
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Air',4921,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=12;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Earth',4922,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=13;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Ice',4923,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=14;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Water',4924,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=15;
-- Base schema constrains spell_list_name to varchar(30); this label is descriptive only.
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elem-Thunder',4925,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=16;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Fire',4926,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=17;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Light',4927,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=19;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Elemental-Dark',4939,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=18;

UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4921 AND `spell_id` IN (237);      -- Choke
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4922 AND `spell_id` IN (56,238);   -- Slow, Rasp
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4923 AND `spell_id` IN (236);      -- Frost
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4924 AND `spell_id` IN (240);      -- Drown
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4925 AND `spell_id` IN (239);      -- Shock
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4926 AND `spell_id` IN (235);      -- Burn
UPDATE `mob_spell_lists` SET `max_level`=255 WHERE `spell_list_id`=4927 AND `spell_id` IN (24,46,51,108); -- Dia II, Protect IV, Shell IV, Regen

-- Three Light Elemental captures also establish these spells, which are absent
-- rather than merely level-gated in the base Elemental_Light profile.
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',4927,34,0,255);  -- Diaga II
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',4927,53,0,255);  -- Blink
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',4927,54,0,255);  -- Stoneskin
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',4927,55,0,255);  -- Aquaveil
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Light',4927,57,0,255);  -- Haste

-- Clone the remaining shared profiles before applying packet-observed Limbus
-- availability.  ON DUPLICATE widens an inherited row and inserts a row that
-- the base profile lacks, without altering the world-wide source list.
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-BLM',4928,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=2;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-RDM',4929,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=3;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-PLD',4930,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=4;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-DRK',4931,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=5;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-BRD',4932,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=6;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-NIN',4933,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=7;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Ahriman',4934,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=11;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-WHM',4935,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=20;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Undead',4936,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=28;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Magic-Pot',4937,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=36;
INSERT INTO `mob_spell_lists` SELECT 'Legacy-Limbus-Weapon',4938,`spell_id`,`min_level`,`max_level` FROM `mob_spell_lists` WHERE `spell_list_id`=42;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,147,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,152,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,157,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,167,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,172,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,176,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,186,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,196,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,214,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,226,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,231,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,235,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,236,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,240,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,245,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,247,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,249,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,250,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,252,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,253,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,254,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,258,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,259,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,273,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BLM',4928,274,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',4929,24,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',4929,34,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',4929,46,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',4929,108,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-RDM',4929,253,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-PLD',4930,29,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',4931,145,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',4931,150,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',4931,155,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',4931,170,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-DRK',4931,220,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BRD',4932,421,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-BRD',4932,423,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,321,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,324,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,327,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,330,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,333,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,336,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,339,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,345,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,348,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-NIN',4933,351,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',4934,152,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',4934,235,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',4934,237,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',4934,247,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',4934,259,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Ahriman',4934,273,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',4935,5,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',4935,10,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',4935,24,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',4935,30,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',4935,34,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-WHM',4935,46,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',4936,172,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',4936,236,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',4936,237,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Undead',4936,238,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Magic-Pot',4937,237,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Magic-Pot',4937,240,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Magic-Pot',4937,253,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',4938,34,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',4938,221,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',4938,254,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;
INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Weapon',4938,258,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255;

INSERT INTO `mob_spell_lists` VALUES ('Legacy-Limbus-Elemental-Water',4924,226,0,255) ON DUPLICATE KEY UPDATE `min_level`=0,`max_level`=255; -- Poisonga II
