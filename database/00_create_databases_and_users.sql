-- Query, Kabayan! - Step 1: create databases and users.
-- Run in MySQL Workbench with an ADMINISTRATOR connection (e.g. root).
-- BEFORE RUNNING: replace all four CHANGE_ME_... lines below (two per password), then use the
-- same passwords in backend/.env. Never commit real passwords.

CREATE DATABASE IF NOT EXISTS sql_game_app
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS sql_game_practice
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Two accounts per user (localhost + 127.0.0.1) because Node connects over TCP.
CREATE USER IF NOT EXISTS 'sql_game_api'@'localhost'          IDENTIFIED BY 'CHANGE_ME_api_password';
CREATE USER IF NOT EXISTS 'sql_game_api'@'127.0.0.1'          IDENTIFIED BY 'CHANGE_ME_api_password';
CREATE USER IF NOT EXISTS 'sql_game_practice_ro'@'localhost'  IDENTIFIED BY 'CHANGE_ME_practice_password';
CREATE USER IF NOT EXISTS 'sql_game_practice_ro'@'127.0.0.1'  IDENTIFIED BY 'CHANGE_ME_practice_password';

-- Application user: game data only, no DELETE/DROP/CREATE.
GRANT SELECT, INSERT, UPDATE ON sql_game_app.* TO 'sql_game_api'@'localhost';
GRANT SELECT, INSERT, UPDATE ON sql_game_app.* TO 'sql_game_api'@'127.0.0.1';

-- Practice user: SELECT only, practice schema only. Runs ALL learner SQL.
GRANT SELECT ON sql_game_practice.* TO 'sql_game_practice_ro'@'localhost';
GRANT SELECT ON sql_game_practice.* TO 'sql_game_practice_ro'@'127.0.0.1';

FLUSH PRIVILEGES;
