# 20-mission schema expansion — data dictionary and normalization addendum

The **application database** `sql_game_app` is unchanged structurally: `chapters` (5), `lessons` (20), `challenges` (20), `players` (guest 1), `player_challenge_status`, `challenge_attempts`, and `player_progress`. One chapter has four lesson/challenge pairs. The backend stores expected JSON results and solutions; these are not returned in ordinary challenge payloads.

The **practice database** `sql_game_practice` retains `programs`, `students`, `subjects`, `enrollments`, and `archived_student_records`, and adds:

| Table | Primary key | Foreign key | Purpose |
|---|---|---|---|
| `support_requests` | `request_id` | `archive_id` → `archived_student_records.archive_id` | Fictional support applications: `request_date`, `request_type`, `request_status`, `note_code` |
| `case_notes` | `note_id` | `archive_id` → `archived_student_records.archive_id` | Administrative notes: `note_date`, `note_type`, `note_summary` |

## Simplified ERD

```mermaid
erDiagram
    archived_student_records ||--o{ support_requests : submits
    archived_student_records ||--o{ case_notes : has
    programs ||--o{ students : offers
    students ||--o{ enrollments : enrolls
    subjects ||--o{ enrollments : appears_in
    chapters ||--o{ lessons : contains
    lessons ||--o{ challenges : teaches
    players ||--o{ player_challenge_status : tracks
    challenges ||--o{ player_challenge_status : recorded_in
```

## Normalization

- **1NF:** Each relation has one scalar value per column. Requests and notes are separate rows, not repeated columns on `archived_student_records`.
- **2NF:** Each new table uses a single-column primary key. Non-key attributes describe that request or note, not a part of a composite identifier.
- **3NF:** Person names and archive status remain in `archived_student_records`; support and note tables contain only the person's archive ID and their own request/record attributes. This avoids repeating a person's name in every request and note row.
- `note_summary` is a fictional administrative paraphrase, not private correspondence. Eli's personal letter is a **narrative illustration/dialogue** only.

## Scope and safety

The learner connection is `SELECT`-only on the practice schema. It cannot modify either database. The game never exposes the answer JSON or privileged application credentials to the client. Historical withdrawals and review outcomes must not be presented as proof of institutional wrongdoing or a cause of death.
