# Normalization (based on the actual schema)

**1NF** - every column holds one atomic value and every table has a primary key. The one deliberate exception is `challenges.expected_result_json`: it is an opaque answer document that is only ever read whole by the backend and compared as a unit; it is never filtered or joined by its parts, so splitting it into tables would add complexity without benefit.

**2NF** - no partial dependencies. Tables with composite keys: `player_challenge_status (player_id, challenge_id)` - attempts, hints, completion and score describe the *pair*, not either id alone. Other tables use single-column surrogate keys, so partial dependency cannot occur. `enrollments` has a surrogate key plus a unique composite `(student_id, subject_id, semester, school_year)` to prevent duplicates.

**3NF** - no transitive dependencies. Program name/department live in `programs`, referenced by `students.program_id` (not repeated per student). Subject name/units live in `subjects`. Lesson text lives in `lessons`; a challenge reaches its chapter through `lesson_id -> lessons.chapter_id` instead of storing `chapter_id` twice.

**Accepted redundancy (controlled denormalization)**
- `player_progress.completed_challenges` and `total_score` are derivable from `player_challenge_status`. They are kept because the original design asks for a progress summary and reading it is cheap; they are recomputed from the status rows inside the same transaction that changes them, so they cannot drift.
- `challenge_attempts.hints_used` is a historical snapshot (hints at the time of the attempt), not a copy of current state.
- `students.city` is plain text. A separate `cities` table would be fully normalized but adds a join to the very first beginner lessons; the trade-off is intentional.
