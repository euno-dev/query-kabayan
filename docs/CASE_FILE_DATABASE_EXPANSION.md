# Case File SQL Expansion — 2026-11-19

This batch keeps the existing Express/MySQL and Flutter architecture and the original three-challenge progression.

## Queryable evidence

- Mission 1 reads the **current** `students` roster (`SELECT`/`FROM`). Eli is absent because this is not a historical roster.
- Mission 2 reads `archived_student_records` and filters `enrollment_status = 'withdrawn'` (`WHERE`). It returns Eli Santos, Nina Soriano, and Rico Salcedo.
- Mission 3 searches that archive for surnames starting with `S` and sorts alphabetically (`LIKE`/`ORDER BY`). It returns Salcedo, Santos, and Soriano.

`scholarship_review` is fictional context, not proof of fraud or causation. Eli's personal letter is **not** stored in the queryable database.

## Database migration / demo reset

For a fresh installation run scripts 00 through 04 in order (see README). On an existing installation, back up both databases before running schema/seed scripts; script 02 drops practice tables and script 03 reseeds the application challenges. Do not run them against valuable saved progress.

## Verification limitations

SQL expected-result fixtures were checked against the seed data by inspection. No live MySQL query or Flutter compilation was performed in this environment. End-to-end gameplay must be tested on Windows.
