-- Central Temenos Basement DRG Aerns use Spirit Surge (packet action 1893).
-- The current-retail base row is commented out, so the legacy profile restores it.
-- A Northern Tower Kindred also completes Condemnation (packet action 564).
INSERT INTO `mob_skills` VALUES (564,311,'condemnation',0,0.0,7.0,2000,1500,4,0,0,0,0,0,0);
INSERT INTO `mob_skills` VALUES (1893,438,'spirit_surge',0,0.0,7.0,2000,0,1,2,0,0,0,0,0);
