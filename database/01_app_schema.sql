-- Step 2: application database schema (game content, guest profile, attempts, progress).
USE sql_game_app;

-- Safe to re-run: rebuilds every table below. WARNING: this erases saved progress and content,
-- so run 03_seed_app.sql again afterwards (see docs/SETUP_WINDOWS.md).
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS player_sessions, player_progress, challenge_attempts, player_challenge_status, challenges, lessons, chapters, players;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE players (
  player_id    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  display_name VARCHAR(40)     NOT NULL,
  avatar_choice ENUM('boy','girl') NOT NULL,
  created_at   TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (player_id)
) ENGINE=InnoDB;

-- Independent guest sessions for online browser play; stores only a hash of the secret token.
CREATE TABLE player_sessions (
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

CREATE TABLE chapters (
  chapter_id   INT UNSIGNED NOT NULL,
  title        VARCHAR(100) NOT NULL,
  description  TEXT         NOT NULL,
  sort_order   INT UNSIGNED NOT NULL,
  is_published BOOLEAN      NOT NULL DEFAULT TRUE,
  PRIMARY KEY (chapter_id),
  UNIQUE KEY uq_chapters_sort (sort_order)
) ENGINE=InnoDB;

CREATE TABLE lessons (
  lesson_id   INT UNSIGNED NOT NULL,
  chapter_id  INT UNSIGNED NOT NULL,
  title       VARCHAR(100) NOT NULL,
  concept     VARCHAR(60)  NOT NULL,
  lesson_text TEXT         NOT NULL,
  example_sql TEXT         NOT NULL,
  sort_order  INT UNSIGNED NOT NULL,
  PRIMARY KEY (lesson_id),
  UNIQUE KEY uq_lessons_chapter_sort (chapter_id, sort_order),
  CONSTRAINT fk_lessons_chapter FOREIGN KEY (chapter_id) REFERENCES chapters (chapter_id)
) ENGINE=InnoDB;

CREATE TABLE challenges (
  challenge_id         INT UNSIGNED NOT NULL,
  lesson_id            INT UNSIGNED NOT NULL,
  title                VARCHAR(100) NOT NULL,
  briefing             TEXT         NOT NULL,
  objective            TEXT         NOT NULL,
  starter_sql          TEXT         NOT NULL,
  expected_result_json JSON         NOT NULL,  -- server-side only
  solution_sql         TEXT         NOT NULL,  -- server-side only
  solution_explanation TEXT         NOT NULL,  -- server-side only until revealed
  hint_1               VARCHAR(255) NOT NULL,
  hint_2               VARCHAR(255) NOT NULL,
  max_score            INT UNSIGNED NOT NULL DEFAULT 100,
  sort_order           INT UNSIGNED NOT NULL,
  PRIMARY KEY (challenge_id),
  UNIQUE KEY uq_challenges_lesson_sort (lesson_id, sort_order),
  CONSTRAINT fk_challenges_lesson FOREIGN KEY (lesson_id) REFERENCES lessons (lesson_id)
) ENGINE=InnoDB;

-- Added to the original design: per-player, per-challenge state (hints/attempts/score).
CREATE TABLE player_challenge_status (
  player_id         BIGINT UNSIGNED  NOT NULL,
  challenge_id      INT UNSIGNED     NOT NULL,
  attempts_used     TINYINT UNSIGNED NOT NULL DEFAULT 0,
  hints_used        TINYINT UNSIGNED NOT NULL DEFAULT 0,
  is_completed      BOOLEAN          NOT NULL DEFAULT FALSE,
  solution_revealed BOOLEAN          NOT NULL DEFAULT FALSE,
  score             INT UNSIGNED     NOT NULL DEFAULT 0,
  updated_at        TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (player_id, challenge_id),
  CONSTRAINT fk_pcs_player    FOREIGN KEY (player_id)    REFERENCES players (player_id),
  CONSTRAINT fk_pcs_challenge FOREIGN KEY (challenge_id) REFERENCES challenges (challenge_id)
) ENGINE=InnoDB;

CREATE TABLE challenge_attempts (
  attempt_id     BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  player_id      BIGINT UNSIGNED  NOT NULL,
  challenge_id   INT UNSIGNED     NOT NULL,
  submitted_sql  TEXT             NOT NULL,
  is_correct     BOOLEAN          NOT NULL,
  attempt_number TINYINT UNSIGNED NOT NULL,
  hints_used     TINYINT UNSIGNED NOT NULL DEFAULT 0,
  score_awarded  INT UNSIGNED     NOT NULL DEFAULT 0,
  created_at     TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (attempt_id),
  UNIQUE KEY uq_attempt_number (player_id, challenge_id, attempt_number),
  CONSTRAINT fk_attempts_player    FOREIGN KEY (player_id)    REFERENCES players (player_id),
  CONSTRAINT fk_attempts_challenge FOREIGN KEY (challenge_id) REFERENCES challenges (challenge_id)
) ENGINE=InnoDB;

CREATE TABLE player_progress (
  progress_id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  player_id            BIGINT UNSIGNED NOT NULL,
  chapter_id           INT UNSIGNED    NOT NULL,
  status               ENUM('not_started','in_progress','completed') NOT NULL DEFAULT 'not_started',
  completed_challenges INT UNSIGNED    NOT NULL DEFAULT 0,
  total_score          INT UNSIGNED    NOT NULL DEFAULT 0,
  completed_at         TIMESTAMP       NULL DEFAULT NULL,
  PRIMARY KEY (progress_id),
  UNIQUE KEY uq_progress_player_chapter (player_id, chapter_id),
  CONSTRAINT fk_progress_player  FOREIGN KEY (player_id)  REFERENCES players (player_id),
  CONSTRAINT fk_progress_chapter FOREIGN KEY (chapter_id) REFERENCES chapters (chapter_id)
) ENGINE=InnoDB;
