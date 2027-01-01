-- Central Temenos Basement DRG Aerns use Spirit Surge (packet action 1893).
-- The current-retail base row is commented out, so the legacy profile restores it.
-- A Northern Tower Kindred also completes Condemnation (packet action 564).
DELETE FROM `mob_skills` WHERE `mob_skill_id` IN (564, 1893);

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
    513, 514, 521, 524, 609, 611, 663, 762, 764, 766,
    1259, 1260, 1261, 1262, 1263, 1264, 1265, 1266, 1268, 1269,
    1386, 1521, 1522, 1523, 1524, 1540
);

-- Enhanced weapons and rage attacks.
UPDATE `mob_skills` SET `mob_prepare_time`=2800 WHERE `mob_skill_id` IN (513, 514);
UPDATE `mob_skills` SET `mob_prepare_time`=3000 WHERE `mob_skill_id` IN (611);

-- Howl action evidence/claim/options SHA-256: ae54963e9045880577fd977412823e3218c3f6c00015f3045f389a2f12bd2d70,
-- 29d44378e950ff2ef98a552561f815bb794e730f5cb8f3ca2498166454928ddb,
-- 1f3a7198028f093299aa9e82925de7f0ac96f736a8add08ceaa049713bdcc457.
-- Packets reject 1500ms; 500ms is a module-only provisional community baseline, not packet-exact.
UPDATE `mob_skills` SET `mob_prepare_time`=500 WHERE `mob_skill_id` IN (762, 764, 766);

-- Ice Roar action/claim/options/plan SHA-256: ae54963e9045880577fd977412823e3218c3f6c00015f3045f389a2f12bd2d70,
-- 511ce4fb5b7c916d36e397c16191662e976ec4200fd6513d778e317f07bc66aa,
-- e6e9b73de6235ebeee5338d3842a0880b0e488f7aec0e92b32c2efad76f8d112,
-- 235b76ace18849a73ade63683e77c86ed090c7d260717d2ef6089a46a9faff01.
-- One capture brackets 3000ms but does not prove the exact timer; keep this module-only/provisional.
UPDATE `mob_skills` SET `mob_prepare_time`=3000 WHERE `mob_skill_id` IN (663);

-- Repeated one-second preparations, including Proto-Ultima's standard weapons and screens.
UPDATE `mob_skills` SET `mob_prepare_time`=1000 WHERE `mob_skill_id` IN (
    521, 524, 609, 1259,
    1260, 1261, 1262, 1263, 1264, 1265, 1266, 1268, 1269,
    1522, 1523
);

-- Longer boss preparations and Citadel Buster's post-countdown release.
UPDATE `mob_skills` SET `mob_prepare_time`=2000 WHERE `mob_skill_id` IN (1386, 1521, 1524);
UPDATE `mob_skills` SET `mob_prepare_time`=0 WHERE `mob_skill_id` IN (1540);
