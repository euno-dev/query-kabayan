# Offline campaign

Five acts follow the investigation from the current roster to Eli’s documented proposal. Each mission grades the columns, rows and any required ordering from a real SQLite SELECT. Existing saves retain their mission IDs, scores and completion status.

| Mission | Concept | Assignment |
| --- | --- | --- |
| Mission 01: Roster projection | SELECT / FROM | Return first_name, last_name and city for every current student. |
| Mission 02: Check the Santos lead | WHERE text | Return first_name and last_name for current students whose surname is exactly Santos. |
| Mission 03: Put the third-year roster in order | ORDER BY | Return first_name, last_name and student_id for year three, sorted by surname then ID. |
| Mission 04: Triage two overlapping registrar leads | AND / OR | List student_id and city for third-year students from either Imus or Kawit, in ID order. |
| Mission 05: Search a damaged ledger index | LIKE | Retrieve archive_id, first_name, last_name and school_year for surnames beginning with S, in archive ID order. |
| Mission 06: Read the review outcomes | DISTINCT | Return each scholarship_review label just once. |
| Mission 07: Read the practice contact slips | IS NULL | The practice slips for files 101, 102 and 103 have one blank contact. Return archive_id for missing contacts in ID order. |
| Mission 08: Bring two review queues together | IN | Return archive_id, first_name and scholarship_review for pending and denied reviews, in archive ID order. |
| Mission 09: Identify the program behind a code | INNER JOIN | Return first_name, last_name and program_name for each current student in student ID order. |
| Mission 10: Check identity across records | Registry joins | Find archived Santos identities by their registry key. Return registry_id, first_name, last_name and archive_id. |
| Mission 11: Count requests by type | COUNT + GROUP BY | Return request_type and its request count as total for every type. |
| Mission 12: Find categories needing attention | HAVING | Return request_type and total for types with at least three requests. |
| Mission 13: Summarize adviser coursework | MIN / MAX / AVG | Across first-semester enrollments, return minimum, maximum and average subject units. Count each enrollment once and round average to two decimal places. |
| Mission 14: Name the people behind requests | Multi-table JOIN + WHERE | Return registered first_name, last_name and request_type for pending requests, sorted by request ID. |
| Mission 15: Find archives with no linked requests | LEFT JOIN | Return archive_id for every archive without a linked support request. |
| Mission 16: Compare case requests against peers | Subquery | Among archives with at least one request, return archive_id and total for those above the average request count. Sort by archive ID. |
| Mission 17: Reconstruct the appeal window | Date range + sort | Return note_date and note_summary from September 2 through 5, 2024 inclusive. Sort by date then note ID. |
| Mission 18: Connect the follow-up clues | Joins, filters and aliases | For follow-up notes return registry_id, first_name, note_date and note_summary. Sort by date then note ID. |
| Mission 19: Build an evidence summary | Grouping with joined context | For registry ID 21, return note_type and total notes of each type. |
| Mission 20: Present the final case finding | Integrative SELECT | For registry ID 21 return first_name, last_name, note_date and note_summary for resolution notes in date then note ID order. |

The contact slips in mission 7 are supplied by its starter query. They are fictional examples. Mission 10 uses the registry relationship to establish identity. The personal letter belongs to the final conversation.
