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
