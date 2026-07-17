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
