# Query, Kabayan! — 20-mission campaign

- **01. The Student Roster** — SELECT / FROM: Return first_name, last_name, city for every current student.
- **02. Another Santos** — WHERE (text): Return first_name, last_name for current students whose last_name is Santos.
- **03. The Third-Year Batch** — WHERE (number): Return first_name, last_name, year_level for students whose year_level is 3.
- **04. Order of Names** — ORDER BY: Return first_name, last_name from students, ordered by last_name ascending.
- **05. The Old Ledger** — Historical WHERE: Return first_name, last_name, school_year from archived_student_records where school_year is 2024-2025.
- **06. Three Withdrawals** — WHERE (status): Return first_name, last_name, enrollment_status for withdrawn archived students.
- **07. Count What Changed** — COUNT: Return one column named withdrawn_count with the number of withdrawn archive records.
- **08. Pending Review** — WHERE (review): Return first_name, last_name, scholarship_review for archived students whose scholarship_review is pending.
- **09. The Letter S** — LIKE: Return archive_id, first_name, last_name for archived surnames beginning with S, ordered by last_name ascending.
- **10. Different Review Outcomes** — DISTINCT: Return each distinct scholarship_review value from archived_student_records.
- **11. Two Open Files** — AND: Return first_name, last_name for archived students with enrollment_status withdrawn AND scholarship_review pending, ordered by last_name.
- **12. Reviews Needing Attention** — IN: Return first_name, last_name, scholarship_review for reviews that are pending or denied, sorted by last_name.
- **13. Requests for Help** — Filtered Requests: Return request_id, archive_id, request_type from support_requests whose request_type is scholarship, ordered by request_id.
- **14. Names Behind the Requests** — JOIN: Return first_name, last_name, request_type of pending support requests, sorted by last_name then request_id.
- **15. A Network of Help** — GROUP BY: Return request_type and COUNT(*) AS total from support_requests grouped by request_type.
- **16. Eli Helped Too** — JOIN and WHERE: Return request_id, request_type, request_status for support requests belonging to Eli Santos, sorted by request_id.
- **17. The Appeal** — Case Notes: Return note_id, note_date, note_summary for case_notes where note_type is appeal, sorted by note_date.
- **18. The Follow-Ups** — Chronology: Return note_date, note_type, note_summary for all case_notes ordered from earliest to latest by note_date.
- **19. Eli’s Work in the Ledger** — JOIN (notes): Return note_date and note_type for case_notes connected to Eli Santos, ordered by note_date.
- **20. The Proposal Left Behind** — Final Evidence: Return note_date, note_summary for the case_note connected to Eli Santos whose note_type is resolution, ordered by note_date.

Five acts of four missions each. Chapter endings are reflective; the death reveal is held until the final mission's post-story. Personal letters are story assets, not SQL rows.

Existing installation: back up both databases, then run `database/06_upgrade_to_20_missions.sql` once. It clears previous challenge attempts and progression because the three old challenge IDs have been reassigned. New installation: run SQL setup scripts 00–04 in order (00 with local passwords).
