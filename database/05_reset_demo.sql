-- Reset the demo to a clean state (keeps game content and practice data).
-- Run in Workbench with an ADMIN connection before each rehearsal/presentation.
USE sql_game_app;
-- Workbench enables "safe updates" by default, which rejects DELETE without a WHERE (error 1175).
-- This only affects the current session.
SET SQL_SAFE_UPDATES = 0;
DELETE FROM challenge_attempts;
DELETE FROM player_challenge_status;
DELETE FROM player_progress;
UPDATE players SET display_name = 'Guest', avatar_choice = 'boy' WHERE player_id = 1;
SELECT 'Demo reset complete' AS result;
