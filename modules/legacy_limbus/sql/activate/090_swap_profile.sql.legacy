-- Reversibly replace current Apollyon/Temenos entity rows with the level-75 profile.
-- dbtool reapplies enabled module SQL after the base schema, so a completed install is a
-- deliberate no-op. An interrupted swap is rejected until the operator runs rollback.

CREATE TABLE IF NOT EXISTS `legacy_limbus_backup_mob_species_system` LIKE `mob_species_system`;
CREATE TABLE IF NOT EXISTS `legacy_limbus_backup_mob_pools` LIKE `mob_pools`;
CREATE TABLE IF NOT EXISTS `legacy_limbus_backup_mob_groups` LIKE `mob_groups`;
CREATE TABLE IF NOT EXISTS `legacy_limbus_backup_mob_spawn_points` LIKE `mob_spawn_points`;
CREATE TABLE IF NOT EXISTS `legacy_limbus_backup_npc_list` LIKE `npc_list`;

CREATE TABLE IF NOT EXISTS `legacy_limbus_install_state` (
    `profile_name` VARCHAR(32) NOT NULL,
    `profile_version` INT UNSIGNED NOT NULL,
    `install_status` VARCHAR(16) NOT NULL,
    PRIMARY KEY (`profile_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP PROCEDURE IF EXISTS `legacy_limbus_apply_profile`;
DELIMITER //
CREATE PROCEDURE `legacy_limbus_apply_profile`()
BEGIN
    IF EXISTS (
        SELECT 1
        FROM `legacy_limbus_install_state`
        WHERE `profile_name` = 'level_75'
          AND `install_status` = 'activating'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Legacy Limbus installation was interrupted; run its rollback before dbtool again';
    ELSEIF NOT EXISTS (
        SELECT 1
        FROM `legacy_limbus_install_state`
        WHERE `profile_name` = 'level_75'
          AND `profile_version` = 1
          AND `install_status` = 'swapped'
    ) THEN
        -- Back up every colliding current-era row before arming the partial-install guard.
        -- INSERT IGNORE makes interruption during this backup-only section safe to retry.
        INSERT IGNORE INTO `legacy_limbus_backup_mob_species_system`
        SELECT current_rows.*
        FROM `mob_species_system` AS current_rows
        INNER JOIN `legacy_limbus_stage_mob_species_system` AS legacy_rows
            ON legacy_rows.`speciesID` = current_rows.`speciesID`;

        INSERT IGNORE INTO `legacy_limbus_backup_mob_pools`
        SELECT current_rows.*
        FROM `mob_pools` AS current_rows
        INNER JOIN `legacy_limbus_stage_mob_pools` AS legacy_rows
            ON legacy_rows.`poolid` = current_rows.`poolid`;

        INSERT IGNORE INTO `legacy_limbus_backup_mob_groups`
        SELECT current_rows.*
        FROM `mob_groups` AS current_rows
        INNER JOIN `legacy_limbus_stage_mob_groups` AS legacy_rows
            ON legacy_rows.`zoneid` = current_rows.`zoneid`
            AND legacy_rows.`groupid` = current_rows.`groupid`;

        INSERT IGNORE INTO `legacy_limbus_backup_mob_spawn_points`
        SELECT current_rows.*
        FROM `mob_spawn_points` AS current_rows
        INNER JOIN `legacy_limbus_stage_mob_spawn_points` AS legacy_rows
            ON legacy_rows.`mobid` = current_rows.`mobid`;

        INSERT IGNORE INTO `legacy_limbus_backup_npc_list`
        SELECT current_rows.*
        FROM `npc_list` AS current_rows
        INNER JOIN `legacy_limbus_stage_npc_list` AS legacy_rows
            ON legacy_rows.`npcid` = current_rows.`npcid`;

        -- From here onward rollback is required after interruption. All original rows are
        -- backed up, so rollback can safely remove any partially swapped legacy rows.
        INSERT INTO `legacy_limbus_install_state` VALUES ('level_75', 1, 'activating');
    END IF;

    -- Reapply staging on ordinary dbtool updates, but never overwrite the original backup.
    -- These cross-table backups also run when upgrading an already-swapped v1 database,
    -- because the prior installer left the conflicting current-era rows active.
    INSERT IGNORE INTO `legacy_limbus_backup_mob_spawn_points`
    SELECT current_rows.*
    FROM `mob_spawn_points` AS current_rows
    INNER JOIN `legacy_limbus_stage_npc_list` AS legacy_rows
        ON legacy_rows.`npcid` = current_rows.`mobid`;

    INSERT IGNORE INTO `legacy_limbus_backup_npc_list`
    SELECT current_rows.*
    FROM `npc_list` AS current_rows
    INNER JOIN `legacy_limbus_stage_mob_spawn_points` AS legacy_rows
        ON legacy_rows.`mobid` = current_rows.`npcid`;

    -- Remove cross-table ID collisions before inserting the selected legacy profile;
    -- otherwise the zone loader's later mob insertion shadows a same-ID legacy NPC.
    DELETE current_rows
    FROM `mob_spawn_points` AS current_rows
    INNER JOIN `legacy_limbus_stage_npc_list` AS legacy_rows
        ON legacy_rows.`npcid` = current_rows.`mobid`;

    DELETE current_rows
    FROM `npc_list` AS current_rows
    INNER JOIN `legacy_limbus_stage_mob_spawn_points` AS legacy_rows
        ON legacy_rows.`mobid` = current_rows.`npcid`;

    REPLACE INTO `mob_species_system` SELECT * FROM `legacy_limbus_stage_mob_species_system`;
    REPLACE INTO `mob_pools` SELECT * FROM `legacy_limbus_stage_mob_pools`;
    REPLACE INTO `mob_groups` SELECT * FROM `legacy_limbus_stage_mob_groups`;
    REPLACE INTO `mob_spawn_points` SELECT * FROM `legacy_limbus_stage_mob_spawn_points`;
    REPLACE INTO `npc_list` SELECT * FROM `legacy_limbus_stage_npc_list`;

    UPDATE `legacy_limbus_install_state`
    SET `install_status` = 'swapped'
    WHERE `profile_name` = 'level_75'
      AND `profile_version` = 1;
END//
DELIMITER ;

CALL `legacy_limbus_apply_profile`();
DROP PROCEDURE `legacy_limbus_apply_profile`;
