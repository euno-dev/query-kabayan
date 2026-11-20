-- ONLINE HOST ONLY: run as a MySQL administrator on your hosted server.
-- Make a LOCAL copy named 09_cloud_users.local.sql and replace both CHANGE_ME values.
-- Keep real passwords out of GitHub, screenshots, ZIPs and shared chats.
-- '%' allows internal app containers with different hostnames; keep MySQL's
-- network interface PRIVATE to the hosting platform.
CREATE DATABASE IF NOT EXISTS sql_game_app CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS sql_game_practice CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'sql_game_api'@'%' IDENTIFIED BY 'CHANGE_ME_LONG_RANDOM_API_PASSWORD';
CREATE USER IF NOT EXISTS 'sql_game_practice_ro'@'%' IDENTIFIED BY 'CHANGE_ME_DIFFERENT_LONG_RANDOM_PRACTICE_PASSWORD';
GRANT SELECT, INSERT, UPDATE ON sql_game_app.* TO 'sql_game_api'@'%';
GRANT SELECT ON sql_game_practice.* TO 'sql_game_practice_ro'@'%';
FLUSH PRIVILEGES;

-- If these users already exist and you need to rotate credentials,
-- CREATE USER IF NOT EXISTS will NOT update their passwords; use ALTER USER.
