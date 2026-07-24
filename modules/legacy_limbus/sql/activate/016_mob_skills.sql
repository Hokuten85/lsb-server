-- Central Temenos Basement DRG Aerns use Spirit Surge (packet action 1893).
-- The current-retail base row is commented out, so the legacy profile restores it.
-- A Northern Tower Kindred also completes Condemnation (packet action 564).
INSERT INTO `mob_skills` VALUES (564,311,'condemnation',0,0.0,7.0,2000,1500,4,0,0,0,0,0,0);
INSERT INTO `mob_skills` VALUES (1893,438,'spirit_surge',0,0.0,7.0,2000,0,1,2,0,0,0,0,0);

-- Historical Limbus 0x028 start/finish pairs are bracketed by the millisecond client
-- clock in outgoing 0x015 packets. Preserve the base profile so module rollback can
-- restore it, then install only timings contradicted by at least two source artifacts.
CREATE TABLE IF NOT EXISTS `legacy_limbus_backup_mob_skill_timing` (
    `mob_skill_id` SMALLINT UNSIGNED NOT NULL,
    `mob_prepare_time` SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (`mob_skill_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT IGNORE INTO `legacy_limbus_backup_mob_skill_timing` (`mob_skill_id`, `mob_prepare_time`)
SELECT `mob_skill_id`, `mob_prepare_time`
FROM `mob_skills`
WHERE `mob_skill_id` IN (
    513, 514, 521, 524, 609, 611,
    1259, 1260, 1261, 1262, 1263, 1264, 1265, 1266, 1268, 1269,
    762, 764, 766, 1386, 1521, 1522, 1523, 1524, 1540
);

-- Enhanced weapons and rage attacks.
UPDATE `mob_skills` SET `mob_prepare_time`=2800 WHERE `mob_skill_id` IN (513, 514);
UPDATE `mob_skills` SET `mob_prepare_time`=3000 WHERE `mob_skill_id` IN (611);

-- Packet-constrained provisional Howl timing for the three historical Limbus variants.
-- The base rows remain 1500 ms; activation backs them up and applies 500 ms only inside
-- the default-off legacy_limbus module. Rollback restores the captured values.
UPDATE `mob_skills` SET `mob_prepare_time`=500 WHERE `mob_skill_id` IN (762, 764, 766);

-- Repeated one-second preparations, including Proto-Ultima's standard weapons and screens.
UPDATE `mob_skills` SET `mob_prepare_time`=1000 WHERE `mob_skill_id` IN (
    521, 524, 609, 1259,
    1260, 1261, 1262, 1263, 1264, 1265, 1266, 1268, 1269,
    1522, 1523
);

-- Longer boss preparations and Citadel Buster's post-countdown release.
UPDATE `mob_skills` SET `mob_prepare_time`=2000 WHERE `mob_skill_id` IN (1386, 1521, 1524);
UPDATE `mob_skills` SET `mob_prepare_time`=0 WHERE `mob_skill_id` IN (1540);
