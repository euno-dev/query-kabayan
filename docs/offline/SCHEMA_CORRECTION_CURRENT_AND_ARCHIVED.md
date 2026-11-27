# ERD correction - current and archived student records (20 November 2026)

## What was wrong
The earlier `practice.sqlite` had two disconnected relational components: current `students -> enrollments -> subjects` and historical `archived_student_records -> support_requests / case_notes`. The diagram lacked a shared student identity. This was a model-design omission, **not** a legitimate relationship to claim as already present. Do not use the previous 14-table ERD.

## Why a direct `archived_student_records.student_id -> students.student_id` FK would be false
The 20 current learners and five historical learners are **different named individuals** in the delivered seed data (e.g. Maria Santos is not Eli Santos). Joining by family name or mapping archive IDs to unrelated current students would corrupt the academic meaning.

## Correct relationship
`student_registry.registry_id` is the stable identity of a person, regardless of school year or membership in the current roster. `students.registry_id` is a required unique FK for one active-roster profile; `archived_student_records.registry_id` is a required FK for zero or more past-year records. Registry IDs 1-20 belong to current fictional students, and 21-25 to the five existing archive-only fictional students. If an archived student later enrolls again, the corresponding current roster row can reference the **same** registry identity. The historical snapshot names in archived records are intentional period-specific copies of identity names.

```mermaid
erDiagram
  student_registry ||--o| students : "current roster entry"
  student_registry ||--o{ archived_student_records : "historical records"
  programs ||--o{ students : "program enrollment"
  students ||--o{ enrollments : "course registrations"
  subjects ||--o{ enrollments : "subject registrations"
  archived_student_records ||--o{ support_requests : "historical support"
  archived_student_records ||--o{ case_notes : "historical notes"
```

## Integrity and 3NF
The foreign keys are in the same SQLite database and are enforced when the connection has `PRAGMA foreign_keys=ON`. Current roster names and archived names remain deliberately duplicated as snapshot values so the existing beginner SQL missions do not require join rewrites. This is **intentional limited denormalization**, not a strict claim that every descriptive attribute across the practice DB is in third normal form. Better normalization later could move display names into registry and expose backward-compatible views, but requires careful lesson migration.

## Course impact
All 20 original SQL missions retain their original tables, queries, answers, rows, and story identities. `student_registry` is an extra eighth practice table. No historical person was falsely mapped to an unrelated present-day student. This is a schema correction, not proof that an Android or Windows build has passed.

## Validation commands
```powershell
python .\tools\build_offline_databases.py
python .\tools\generate_offline_erd.py
python .\tools\verify_offline_package.py
```

Inspect the `docs/offline/ERD_COMPLETE.pdf` generated after this migration. When showing the professor the ERD, highlight both foreign-key paths from `student_registry`.

## SQL demonstration: both tables use the same student identity parent

```sql
-- Current roster profile joined to canonical identity:
SELECT r.registry_id, s.student_id, r.first_name, r.last_name
FROM student_registry AS r JOIN students AS s
  ON r.registry_id = s.registry_id;

-- Historical profile joined to canonical identity:
SELECT r.registry_id, a.archive_id, r.first_name, r.last_name
FROM student_registry AS r JOIN archived_student_records AS a
  ON r.registry_id = a.registry_id;
```

In this starter dataset, no **single individual** appears in both snapshots: the historical students are not among the 20 current students. The tables are nevertheless structurally connected through enforced `student_registry` references, allowing returning students to be recorded correctly in future. **Do not claim there are current/archive row matches when there are none.**

Run `python tools/verify_student_registry_relationship.py` to demonstrate enforced relationships and reject orphan records.
