-- Original Limbus Carbuncle uses its two ward Blood Pacts.  These rows remain
-- commented out in the current-retail base dataset, but packet captures contain
-- 8 Shining Ruby and 14 Glittering Ruby completions from the legacy boss.
-- Remove only module-owned rows so repeated dbtool runs and rollback/re-enable cycles
-- cannot duplicate the profile while unrelated family lists remain untouched.
DELETE FROM `mob_skill_lists`
WHERE (`skill_list_id` = 34 AND `mob_skill_id` IN (908, 909))
   OR `skill_list_id` BETWEEN 65010 AND 65099;

INSERT INTO `mob_skill_lists` VALUES ('Avatar-Carbuncle',34,908); -- Shining Ruby
INSERT INTO `mob_skill_lists` VALUES ('Avatar-Carbuncle',34,909); -- Glittering Ruby

-- Packet-observed legacy Limbus variants use moves outside the modern base
-- family lists.  Dedicated IDs keep the module from changing world mobs.
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Goblin-Slaughterman',65010,590);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Goblin-Slaughterman',65010,591);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Goblin-Slaughterman',65010,592);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Goblin-Slaughterman',65010,1081); -- Frypan

INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Beli',65011,662);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Beli',65011,664);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Beli',65011,665);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Beli',65011,667);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Beli',65011,658); -- Catapult

INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Telchines-Dragoon',65012,771);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Telchines-Dragoon',65012,774);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Telchines-Dragoon',65012,777);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Telchines-Dragoon',65012,780);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Telchines-Dragoon',65012,770); -- Jumping Thrust

INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Kindred-Dark-Knight',65013,559);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Kindred-Dark-Knight',65013,560);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Kindred-Dark-Knight',65013,563);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Kindred-Dark-Knight',65013,1148);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Kindred-Dark-Knight',65013,1149);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Kindred-Dark-Knight',65013,564); -- Condemnation

INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,605);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,606);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,607);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,608);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,609);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,1066);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Abyssdweller-Jhabdebb',65015,766); -- Howl

INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Cronos',65017,662);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Cronos',65017,664);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Cronos',65017,665);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Cronos',65017,666);
INSERT INTO `mob_skill_lists` VALUES ('Legacy-Limbus-Cronos',65017,663); -- Ice Roar
