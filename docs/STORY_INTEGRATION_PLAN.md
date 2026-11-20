# The Records We Leave Behind — narrative integration status

## Implemented in this batch
- Replaced the opening scene with a DAVSU introduction to Eli, the old photograph, and the roster investigation.
- Reframed the three seeded challenges as narrative leads without changing their SQL objectives, expected result JSON, solutions, or hints.
- Replaced the former Tech Fair celebration with a reflective case-file ending.

## Important narrative limitation
This is a **first narrative integration pass**, not the complete proposed 30–45 minute tragedy. The current practice database contains no Eli student record, scholarship history, archived messages, or evidence of wrongdoing. Consequently, the SQL query results cannot truthfully establish those story claims. The current ending deliberately leaves the mystery unresolved instead of falsely presenting those claims as proven.

## Next planned story-and-database batch
1. Finalize Eli's backstory and the role of Gabo, Jodi, Miguel and Ms. Reyes; write the full dialogue and twists.
2. Add fictional records/tables and corresponding safe query objectives, then update expected results and tests together.
3. Add post-mission dialogue scenes and a full epilogue that is unlocked by verified mission completion.
4. Export separate new artwork for title, scenes, Eli portraits, photographs, clues and ending; integrate into Flutter without replacing approved protagonist artwork.

## Existing project constraints
- Current challenges: SELECT/FROM on `students`; WHERE on `students.year_level = 3`; LIKE and ORDER BY on last names starting with S.
- Preserve real backend SQL execution and server-side expected result validation.
- Database seed scripts are not migrations; running them over existing tables can fail or reset data. Back up data and use a fresh demo database for verification.
