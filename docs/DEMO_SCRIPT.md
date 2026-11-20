# Query, Kabayan! — 5–10-Minute Professor Demo

## Before class

1. Start MySQL, ensure backend `.env` matches the two restricted DB accounts.
2. Verify `SELECT COUNT(*) FROM sql_game_app.challenges;` gives **20**. In the practice DB, `students=20`, `support_requests=8`, `case_notes=6`.
3. Back up data if needed. `database/05_reset_demo.sql` wipes only player attempts/progress, keeping the 20 missions and fictional records.
4. Start the backend (`npm.cmd start`) and Flutter (`flutter run -d chrome`). Verify the green API + databases indicator. There should be **no RETRY** button while green.

## Live walkthrough

1. Choose **Gabo or Jodi**; show that character names are fixed.
2. Read a little of the prologue: the old friends' photograph, the missing name, and the call to investigate. Point out portraits **outside** the bottom dialogue box, character nameplate and dialogue **LOG**; there is no skip option.
3. Open Mission 1's **SCHEMA** modal: select `students` and show its fields. Then close it so the editor has space.
4. Submit `SELECT * FROM students;` — SQL executes, but the result has the wrong columns. Explain validation by **result**, not exact SQL string.
5. Request a hint, then run `SELECT first_name, last_name, city FROM students;` — mission completes, awarding score based on attempts/hints.
6. Show the case-file evidence unlocking and the next story segment. Mission 2 uses `SELECT first_name, last_name FROM students WHERE last_name = 'Santos';`.
7. Demonstrate safe SQL by entering `DROP TABLE students;` **before completing a mission**: it is rejected without consuming an attempt and never reaches the MySQL practice account.
8. Show the **20-mission catalog** in MySQL Workbench (`SELECT challenge_id, title FROM sql_game_app.challenges ORDER BY challenge_id;`), the two-database architecture, and the ERD.

### Longer optional demonstration

Complete later missions (see `tools/campaign_reference.json` for your instructor-only solutions). Mission 14 uses `JOIN`; 15 uses `GROUP BY`; 20 finds Eli's peer-support proposal through real case notes. The private letter and revelation are separate story scenes, not SQL rows. Do not present this as a 5-minute complete 20-mission run.
