-- SAFE ONLINE UPGRADE for existing game databases. Does not reset progress.
-- Run this once with the database administrator. Do not rerun 01_app_schema.sql
-- against an existing installation: that script erases saves and game content.
USE sql_game_app;
CREATE TABLE IF NOT EXISTS player_sessions (
  session_id  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  player_id   BIGINT UNSIGNED NOT NULL,
  token_hash BINARY(32)       NOT NULL,
  expires_at DATETIME         NOT NULL,
  created_at TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (session_id),
  UNIQUE KEY uq_player_session_token (token_hash),
  KEY idx_player_session_player (player_id),
  CONSTRAINT fk_session_player FOREIGN KEY (player_id) REFERENCES players (player_id)
) ENGINE=InnoDB;
