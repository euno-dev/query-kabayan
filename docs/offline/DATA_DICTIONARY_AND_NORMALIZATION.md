# Offline database — complete data dictionary

Generated from the packaged SQLite database files and the runtime save schema. **PK** = primary key, **FK** = enforced foreign key within one SQLite file; **logical reference** = ID checked in application logic across separate SQLite files.

## Practice database

File: `practice.sqlite`

### `archived_student_records` (5 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `archive_id` | `INTEGER` | PK | No |  |
| `registry_id` | `INTEGER` | FK → `student_registry.registry_id` | No | Stable person reference (registry primary key or child foreign key) |
| `first_name` | `TEXT` |  | No |  |
| `last_name` | `TEXT` |  | No |  |
| `school_year` | `TEXT` |  | No |  |
| `enrollment_status` | `TEXT` |  | No |  |
| `scholarship_review` | `TEXT` |  | No |  |

### `case_notes` (6 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `note_id` | `INTEGER` | PK | No |  |
| `archive_id` | `INTEGER` | FK → `archived_student_records.archive_id` | No |  |
| `note_date` | `TEXT` |  | No |  |
| `note_type` | `TEXT` |  | No |  |
| `note_summary` | `TEXT` |  | No | Fictional administrative note, not private correspondence |

### `enrollments` (44 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `enrollment_id` | `INTEGER` | PK | No |  |
| `student_id` | `INTEGER` | FK → `students.student_id` | No |  |
| `subject_id` | `INTEGER` | FK → `subjects.subject_id` | No |  |
| `semester` | `TEXT` |  | No |  |
| `school_year` | `TEXT` |  | No |  |
| `status` | `TEXT` |  | No |  |

### `programs` (4 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `program_id` | `INTEGER` | PK | No |  |
| `program_code` | `TEXT` |  | No |  |
| `program_name` | `TEXT` |  | No |  |
| `department` | `TEXT` |  | No |  |

### `student_registry` (25 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `registry_id` | `INTEGER` | PK | No | Stable person reference (registry primary key or child foreign key) |
| `first_name` | `TEXT` |  | No |  |
| `last_name` | `TEXT` |  | No |  |

### `students` (20 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `student_id` | `INTEGER` | PK | No |  |
| `registry_id` | `INTEGER` | FK → `student_registry.registry_id` | No | Stable person reference (registry primary key or child foreign key) |
| `first_name` | `TEXT` |  | No |  |
| `last_name` | `TEXT` |  | No |  |
| `program_id` | `INTEGER` | FK → `programs.program_id` | No |  |
| `year_level` | `INTEGER` |  | No |  |
| `city` | `TEXT` |  | No |  |

### `subjects` (6 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `subject_id` | `INTEGER` | PK | No |  |
| `subject_code` | `TEXT` |  | No |  |
| `subject_name` | `TEXT` |  | No |  |
| `units` | `INTEGER` |  | No |  |

### `support_requests` (8 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `request_id` | `INTEGER` | PK | No |  |
| `archive_id` | `INTEGER` | FK → `archived_student_records.archive_id` | No |  |
| `request_date` | `TEXT` |  | No |  |
| `request_type` | `TEXT` |  | No |  |
| `request_status` | `TEXT` |  | No |  |
| `note_code` | `TEXT` |  | No |  |


## Course Content database

File: `content.sqlite`

### `challenges` (20 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `challenge_id` | `INTEGER` | PK | No |  |
| `lesson_id` | `INTEGER` | FK → `lessons.lesson_id` | No |  |
| `title` | `TEXT` |  | No |  |
| `briefing` | `TEXT` |  | No |  |
| `objective` | `TEXT` |  | No |  |
| `starter_sql` | `TEXT` |  | No |  |
| `expected_result_json` | `TEXT` |  | No | Canonical result, JSON columns / rows / ordered |
| `solution_sql` | `TEXT` |  | No | Worked answer for the mission (locally inspectable) |
| `solution_explanation` | `TEXT` |  | No | Explanation presented after final failed attempt |
| `hint_1` | `TEXT` |  | No |  |
| `hint_2` | `TEXT` |  | No |  |
| `max_score` | `INTEGER` |  | No |  |
| `sort_order` | `INTEGER` |  | No |  |

### `chapters` (5 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `chapter_id` | `INTEGER` | PK | No |  |
| `title` | `TEXT` |  | No |  |
| `description` | `TEXT` |  | No |  |
| `sort_order` | `INTEGER` |  | No |  |
| `is_published` | `INTEGER` |  | No |  |

### `lessons` (20 starter rows)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `lesson_id` | `INTEGER` | PK | No |  |
| `chapter_id` | `INTEGER` | FK → `chapters.chapter_id` | No |  |
| `title` | `TEXT` |  | No |  |
| `concept` | `TEXT` |  | No |  |
| `lesson_text` | `TEXT` |  | No |  |
| `example_sql` | `TEXT` |  | No |  |
| `sort_order` | `INTEGER` |  | No |  |


## Local Saves database

File: `progress.sqlite`

### `challenge_attempts` (runtime save table)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `attempt_id` | `INTEGER` | PK | No |  |
| `player_id` | `INTEGER` | FK → `players.player_id` | No |  |
| `challenge_id` | `INTEGER` |  | No |  |
| `submitted_sql` | `TEXT` |  | No | Submitted SQL audit history, stored on this device |
| `is_correct` | `INTEGER` |  | No |  |
| `attempt_number` | `INTEGER` |  | No |  |
| `hints_used` | `INTEGER` |  | No |  |
| `score_awarded` | `INTEGER` |  | No |  |
| `created_at` | `TEXT` |  | No |  |

### `player_challenge_status` (runtime save table)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `player_id` | `INTEGER` | PK | No |  |
| `challenge_id` | `INTEGER` | PK | No |  |
| `attempts_used` | `INTEGER` |  | No |  |
| `hints_used` | `INTEGER` |  | No |  |
| `is_completed` | `INTEGER` |  | No |  |
| `solution_revealed` | `INTEGER` |  | No |  |
| `score` | `INTEGER` |  | No |  |
| `updated_at` | `TEXT` |  | No |  |

### `player_progress` (runtime save table)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `progress_id` | `INTEGER` | PK | No |  |
| `player_id` | `INTEGER` | FK → `players.player_id` | No |  |
| `chapter_id` | `INTEGER` |  | No |  |
| `status` | `TEXT` |  | No |  |
| `completed_challenges` | `INTEGER` |  | No |  |
| `total_score` | `INTEGER` |  | No |  |
| `completed_at` | `TEXT` |  | Yes |  |

### `players` (runtime save table)

| Column | SQLite type | Key | Nullable | Meaning |
|---|---|---|---|---|
| `player_id` | `INTEGER` | PK | No |  |
| `display_name` | `TEXT` |  | No |  |
| `avatar_choice` | `TEXT` |  | No | Gabo (boy) or Jodi (girl) |
| `photo_face_up` | `INTEGER` |  | Yes | Opening photograph choice (1 shown, 0 turned over, NULL before choice or for older saves) |
| `created_at` | `TEXT` |  | No |  |


## Cross-file logical relationships

- `player_challenge_status.challenge_id` → `content.challenges.challenge_id`: N:1; checked by the Dart service, not a SQLite FK.

- `challenge_attempts.challenge_id` → `content.challenges.challenge_id`: N:1; checked by the Dart service, not a SQLite FK.

- `player_progress.chapter_id` → `content.chapters.chapter_id`: N:1; checked by the Dart service, not a SQLite FK.

- Practice dataset is intentionally independent from player state: learner SELECT cannot mutate saves.

- Within practice.sqlite, `students.registry_id` and `archived_student_records.registry_id` both have enforced FKs to `student_registry.registry_id`; this corrects the disconnected subgraphs in the previous ERD.

## Normalization summary

1. **1NF:** atomic columns and unique row identifiers; `enrollments` links student + subject rather than repeating subjects on `students`.

2. **2NF:** composite-key `player_challenge_status` stores facts about that full player–challenge pair.

3. **3NF:** lesson/chapter and support/archive relationships are key-based. `student_registry` provides a shared identity for current and archived records. The repeated name columns in student snapshots are an **intentional denormalization**, retained to preserve existing teaching queries.

4. **Derived summaries:** `player_progress` deliberately caches chapter totals and status, updated atomically by the game engine for fast progress display. This is a documented denormalization.

5. **Expected results:** `expected_result_json` is structured answer data for evaluation; storing JSON in content is a deliberate design tradeoff for fixed lessons, not a dynamic learner entity.
