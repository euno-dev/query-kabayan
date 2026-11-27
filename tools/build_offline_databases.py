#!/usr/bin/env python3
"""Reproducibly create the three SQLite files for standalone Query, Kabayan!.

No MySQL server or third-party Python modules needed. The original MySQL seed
scripts remain the editorial source of truth for the fictional game content.
Only the content and practice databases are shipped; progress is created at runtime.
"""
import json
import re
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / 'flutter_app' / 'assets' / 'database'
DEST.mkdir(parents=True, exist_ok=True)

PRACTICE_SCHEMA = '''
PRAGMA foreign_keys = ON;
CREATE TABLE programs (
 program_id INTEGER PRIMARY KEY, program_code TEXT NOT NULL UNIQUE,
 program_name TEXT NOT NULL, department TEXT NOT NULL
);
-- Stable identity spans both the 2026 roster and historical case files.
CREATE TABLE student_registry (
 registry_id INTEGER PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL
);
CREATE TABLE students (
 student_id INTEGER PRIMARY KEY,
 registry_id INTEGER NOT NULL UNIQUE REFERENCES student_registry(registry_id),
 first_name TEXT NOT NULL, last_name TEXT NOT NULL,
 program_id INTEGER NOT NULL REFERENCES programs(program_id),
 year_level INTEGER NOT NULL, city TEXT NOT NULL
);
CREATE INDEX idx_students_program ON students(program_id);
CREATE TABLE subjects (
 subject_id INTEGER PRIMARY KEY, subject_code TEXT NOT NULL UNIQUE,
 subject_name TEXT NOT NULL, units INTEGER NOT NULL
);
CREATE TABLE enrollments (
 enrollment_id INTEGER PRIMARY KEY,
 student_id INTEGER NOT NULL REFERENCES students(student_id),
 subject_id INTEGER NOT NULL REFERENCES subjects(subject_id),
 semester TEXT NOT NULL CHECK (semester IN ('1st','2nd')),
 school_year TEXT NOT NULL,
 status TEXT NOT NULL CHECK (status IN ('enrolled','dropped','completed')),
 UNIQUE(student_id,subject_id,semester,school_year)
);
CREATE INDEX idx_enrollments_subject ON enrollments(subject_id);
CREATE TABLE archived_student_records (
 archive_id INTEGER PRIMARY KEY,
 registry_id INTEGER NOT NULL REFERENCES student_registry(registry_id),
 first_name TEXT NOT NULL, last_name TEXT NOT NULL,
 school_year TEXT NOT NULL, enrollment_status TEXT NOT NULL
 CHECK(enrollment_status IN ('enrolled','withdrawn','graduated')),
 scholarship_review TEXT NOT NULL CHECK(scholarship_review IN ('none','pending','approved','denied'))
);
CREATE INDEX idx_archive_status ON archived_student_records(enrollment_status);
CREATE INDEX idx_archive_surname ON archived_student_records(last_name);
CREATE TABLE support_requests (
 request_id INTEGER PRIMARY KEY,
 archive_id INTEGER NOT NULL REFERENCES archived_student_records(archive_id),
 request_date TEXT NOT NULL,
 request_type TEXT NOT NULL CHECK(request_type IN ('scholarship','tutoring','emergency')),
 request_status TEXT NOT NULL CHECK(request_status IN ('pending','approved','closed')),
 note_code TEXT NOT NULL
);
CREATE INDEX idx_request_archive ON support_requests(archive_id);
CREATE INDEX idx_request_type ON support_requests(request_type);
CREATE TABLE case_notes (
 note_id INTEGER PRIMARY KEY,
 archive_id INTEGER NOT NULL REFERENCES archived_student_records(archive_id),
 note_date TEXT NOT NULL,
 note_type TEXT NOT NULL CHECK(note_type IN ('appeal','follow_up','resolution')),
 note_summary TEXT NOT NULL
);
CREATE INDEX idx_note_archive ON case_notes(archive_id);
'''

CONTENT_SCHEMA = '''
PRAGMA foreign_keys = ON;
CREATE TABLE chapters (
 chapter_id INTEGER PRIMARY KEY, title TEXT NOT NULL, description TEXT NOT NULL,
 sort_order INTEGER NOT NULL UNIQUE, is_published INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE lessons (
 lesson_id INTEGER PRIMARY KEY,
 chapter_id INTEGER NOT NULL REFERENCES chapters(chapter_id),
 title TEXT NOT NULL, concept TEXT NOT NULL, lesson_text TEXT NOT NULL,
 example_sql TEXT NOT NULL, sort_order INTEGER NOT NULL,
 UNIQUE(chapter_id,sort_order)
);
CREATE TABLE challenges (
 challenge_id INTEGER PRIMARY KEY,
 lesson_id INTEGER NOT NULL REFERENCES lessons(lesson_id),
 title TEXT NOT NULL, briefing TEXT NOT NULL, objective TEXT NOT NULL,
 starter_sql TEXT NOT NULL, expected_result_json TEXT NOT NULL,
 solution_sql TEXT NOT NULL, solution_explanation TEXT NOT NULL,
 hint_1 TEXT NOT NULL, hint_2 TEXT NOT NULL, max_score INTEGER NOT NULL DEFAULT 100,
 sort_order INTEGER NOT NULL, UNIQUE(lesson_id,sort_order)
);
'''

PROGRESS_SCHEMA = '''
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
'''


def statements(source):
    # Source files use MySQL's doubled-quote SQL strings; sqlite3 accepts those
    # without rewriting data. Filtering SQL verbs avoids MySQL-only DDL.
    buf = ''
    for line in (ROOT / 'database' / source).read_text('utf-8').splitlines(keepends=True):
        if line.lstrip().startswith('--'):
            continue
        buf += line
        if sqlite3.complete_statement(buf):
            s = buf.strip()
            if s and re.match(r'^(INSERT|UPDATE)\b', s, re.I):
                s = re.sub(r'^INSERT\s+IGNORE\b', 'INSERT OR IGNORE', s, flags=re.I)
                yield s
            buf = ''
    if buf.strip():
        raise ValueError(f'Incomplete source SQL in {source}: {buf[:50]}')


def make(filename, schema, sources, allowed_tables):
    path = DEST / filename
    path.unlink(missing_ok=True)
    conn = sqlite3.connect(path)
    try:
        conn.executescript(schema)
        for source in sources:
            for sql in statements(source):
                # Skip UPDATE players and any other MySQL seed-table statements
                # that do not belong to this database.
                m = re.match(r'^(?:INSERT(?:\s+OR\s+IGNORE)?\s+INTO|UPDATE)\s+(\w+)', sql, re.I)
                if m and m.group(1).lower() in allowed_tables:
                    # Original practice seed repeats support_requests / case_notes.
                    if m.group(1).lower() in ('support_requests', 'case_notes'):
                        sql = re.sub(r'^INSERT\s+INTO', 'INSERT OR IGNORE INTO', sql, flags=re.I)
                    conn.execute(sql)
        conn.commit()
        assert conn.execute('PRAGMA foreign_key_check').fetchall() == [], 'Foreign keys are invalid'
        assert conn.execute('PRAGMA integrity_check').fetchone()[0] == 'ok'
    finally:
        conn.close()
    return path


def check_campaign():
    p = sqlite3.connect(DEST / 'practice.sqlite')
    c = sqlite3.connect(DEST / 'content.sqlite')
    try:
        assert c.execute('SELECT count(*) FROM challenges').fetchone()[0] == 20
        assert c.execute('SELECT count(*) FROM lessons').fetchone()[0] == 20
        assert c.execute('SELECT count(*) FROM chapters').fetchone()[0] == 5
        for i, query, expected_json in c.execute('SELECT challenge_id,solution_sql,expected_result_json FROM challenges ORDER BY challenge_id'):
            expected = json.loads(expected_json)
            cur = p.execute(query)
            actual_cols = [d[0] for d in cur.description]
            actual_rows = [[v for v in row] for row in cur.fetchall()]
            assert [x.lower() for x in actual_cols] == [x.lower() for x in expected['columns']], (i, 'columns')
            def normalize(rows):
                return [tuple(None if x is None else str(x) for x in r) for r in rows]
            actual, want = normalize(actual_rows), normalize(expected['rows'])
            assert sorted(actual) == sorted(want), (i, 'rows', actual, want)
            if expected['ordered']:
                assert actual == want, (i, 'order')
        print('Validated all 20 SQLite solution SQL queries against their expected results.')
    finally:
        p.close()
        c.close()

if __name__ == '__main__':
    make('practice.sqlite', PRACTICE_SCHEMA, ['04_seed_practice.sql', '06_upgrade_to_20_missions.sql'],
         {'programs','student_registry','students','subjects','enrollments','archived_student_records','support_requests','case_notes'})
    make('content.sqlite', CONTENT_SCHEMA, ['03_seed_app.sql', '07_refresh_teaching_examples.sql', '10_offline_curriculum.sql'],
         {'chapters','lessons','challenges'})
    check_campaign()
    # Keep a copy for auditing and setup docs; not bundled with the game binary.
    (ROOT / 'database' / 'offline' / 'progress_schema.sql').write_text(PROGRESS_SCHEMA, 'utf-8')
    print('Created content.sqlite and practice.sqlite; progress.sqlite will be created per device at first launch.')
