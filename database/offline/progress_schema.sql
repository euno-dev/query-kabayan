
PRAGMA foreign_keys = ON;
CREATE TABLE players (
 player_id INTEGER PRIMARY KEY, display_name TEXT NOT NULL DEFAULT 'Gabo',
 avatar_choice TEXT NOT NULL DEFAULT 'boy' CHECK(avatar_choice IN ('boy','girl')),
 photo_face_up INTEGER CHECK(photo_face_up IN (0,1)),
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE player_challenge_status (
 player_id INTEGER NOT NULL REFERENCES players(player_id),
 challenge_id INTEGER NOT NULL,
 attempts_used INTEGER NOT NULL DEFAULT 0 CHECK(attempts_used BETWEEN 0 AND 5),
 hints_used INTEGER NOT NULL DEFAULT 0 CHECK(hints_used BETWEEN 0 AND 2),
 is_completed INTEGER NOT NULL DEFAULT 0, solution_revealed INTEGER NOT NULL DEFAULT 0,
 score INTEGER NOT NULL DEFAULT 0, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(player_id,challenge_id)
);
CREATE TABLE challenge_attempts (
 attempt_id INTEGER PRIMARY KEY AUTOINCREMENT,
 player_id INTEGER NOT NULL REFERENCES players(player_id),
 challenge_id INTEGER NOT NULL,
 submitted_sql TEXT NOT NULL, is_correct INTEGER NOT NULL,
 attempt_number INTEGER NOT NULL,
 hints_used INTEGER NOT NULL DEFAULT 0,
 score_awarded INTEGER NOT NULL DEFAULT 0,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE(player_id,challenge_id,attempt_number)
);
CREATE TABLE player_progress (
 progress_id INTEGER PRIMARY KEY AUTOINCREMENT,
 player_id INTEGER NOT NULL REFERENCES players(player_id),
 chapter_id INTEGER NOT NULL,
 status TEXT NOT NULL DEFAULT 'not_started'
 CHECK(status IN ('not_started','in_progress','completed')),
 completed_challenges INTEGER NOT NULL DEFAULT 0,
 total_score INTEGER NOT NULL DEFAULT 0,
 completed_at TEXT,
 UNIQUE(player_id,chapter_id)
);
INSERT INTO players (player_id,display_name,avatar_choice) VALUES (1,'Gabo','boy');
