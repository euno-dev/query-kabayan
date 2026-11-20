# ERD and Data Dictionary (matches `database/01_*.sql` and `02_*.sql`)

## Application database `sql_game_app`
```mermaid
erDiagram
  players ||--o{ challenge_attempts : submits
  players ||--o{ player_challenge_status : has
  players ||--o{ player_progress : has
  chapters ||--o{ lessons : contains
  chapters ||--o{ player_progress : tracked_in
  lessons ||--o{ challenges : contains
  challenges ||--o{ challenge_attempts : receives
  challenges ||--o{ player_challenge_status : tracked_in

  players { bigint player_id PK
    varchar display_name
    enum avatar_choice
    timestamp created_at }
  chapters { int chapter_id PK
    varchar title
    text description
    int sort_order UK
    boolean is_published }
  lessons { int lesson_id PK
    int chapter_id FK
    varchar title
    varchar concept
    text lesson_text
    text example_sql
    int sort_order }
  challenges { int challenge_id PK
    int lesson_id FK
    varchar title
    text briefing
    text objective
    text starter_sql
    json expected_result_json
    text solution_sql
    text solution_explanation
    varchar hint_1
    varchar hint_2
    int max_score
    int sort_order }
  player_challenge_status { bigint player_id PK,FK
    int challenge_id PK,FK
    tinyint attempts_used
    tinyint hints_used
    boolean is_completed
    boolean solution_revealed
    int score
    timestamp updated_at }
  challenge_attempts { bigint attempt_id PK
    bigint player_id FK
    int challenge_id FK
    text submitted_sql
    boolean is_correct
    tinyint attempt_number
    tinyint hints_used
    int score_awarded
    timestamp created_at }
  player_progress { bigint progress_id PK
    bigint player_id FK
    int chapter_id FK
    enum status
    int completed_challenges
    int total_score
    timestamp completed_at }
```
Unique constraints: `chapters(sort_order)`, `lessons(chapter_id, sort_order)`, `challenges(lesson_id, sort_order)`, `challenge_attempts(player_id, challenge_id, attempt_number)`, `player_progress(player_id, chapter_id)`.

## Practice database `sql_game_practice`
```mermaid
erDiagram
  programs ||--o{ students : enrolls
  students ||--o{ enrollments : has
  subjects ||--o{ enrollments : taken_in

  programs { int program_id PK
    varchar program_code UK
    varchar program_name
    varchar department }
  students { int student_id PK
    varchar first_name
    varchar last_name
    int program_id FK
    tinyint year_level
    varchar city }
  subjects { int subject_id PK
    varchar subject_code UK
    varchar subject_name
    tinyint units }
  enrollments { int enrollment_id PK
    int student_id FK
    int subject_id FK
    enum semester
    varchar school_year
    enum status }
```
Unique: `programs(program_code)`, `subjects(subject_code)`, `enrollments(student_id, subject_id, semester, school_year)`.

## Cardinalities
- One player has many attempts, many per-challenge status rows and many chapter progress rows (1:N each).
- One chapter has many lessons; one lesson has many challenges (1:N). In the seed data each lesson has exactly one challenge.
- `player_challenge_status` resolves the many-to-many between players and challenges (PK = both ids).
- A program has many students; students and subjects are many-to-many through `enrollments`.

## Data dictionary (key points)
| Table.column | Meaning |
|---|---|
| `players.avatar_choice` | `boy` or `girl` visual presentation only; same story and gameplay. |
| `challenges.expected_result_json` | Hidden answer `{columns, ordered, rows}`; never sent to Flutter. |
| `challenges.solution_sql / solution_explanation` | Returned only after completion or after attempts run out. |
| `player_challenge_status.attempts_used` | Submissions that reached MySQL (validator rejections do not count). Max 5. |
| `player_challenge_status.hints_used` | Hints unlocked (max 2); server-side so the client cannot cheat. |
| `player_challenge_status.score` | 0 until the mission is finished; then the backend-calculated score. |
| `challenge_attempts.hints_used` | Snapshot of hints used at the time of that attempt. |
| `player_progress.total_score` | Sum of mission scores in the chapter (derived, see NORMALIZATION.md). |
| `enrollments.status` | `enrolled`, `dropped` or `completed`. |

## Changes from `DATABASE_DESIGN.md` (justified)
1. **Added** `player_challenge_status`: hints/attempts must persist per player and mission and be server-authoritative; no original table could hold that without overloading `challenge_attempts`.
2. **Added** `challenges.solution_explanation` (needed to show a worked solution).
3. **Renamed** `player_progress.best_score` to `total_score`: the value is a chapter total, not a "best".
