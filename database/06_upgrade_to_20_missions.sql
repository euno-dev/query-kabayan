-- OPTIONAL: Upgrade a running 3-mission installation to the 20-mission story.
-- BACK UP BOTH DATABASES FIRST. This deliberately resets guest mission progress because challenge IDs change.
-- It preserves the existing student roster, archive records, database users, and guest profile.
USE sql_game_practice;
CREATE TABLE IF NOT EXISTS support_requests (
  request_id INT UNSIGNED NOT NULL PRIMARY KEY,
  archive_id INT UNSIGNED NOT NULL,
  request_date DATE NOT NULL,
  request_type ENUM('scholarship','tutoring','emergency') NOT NULL,
  request_status ENUM('pending','approved','closed') NOT NULL,
  note_code VARCHAR(40) NOT NULL,
  KEY idx_request_archive (archive_id),
  KEY idx_request_type (request_type),
  CONSTRAINT fk_requests_archive FOREIGN KEY (archive_id) REFERENCES archived_student_records (archive_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS case_notes (
  note_id INT UNSIGNED NOT NULL PRIMARY KEY,
  archive_id INT UNSIGNED NOT NULL,
  note_date DATE NOT NULL,
  note_type ENUM('appeal','follow_up','resolution') NOT NULL,
  note_summary VARCHAR(160) NOT NULL,
  KEY idx_note_archive (archive_id),
  CONSTRAINT fk_notes_archive FOREIGN KEY (archive_id) REFERENCES archived_student_records (archive_id)
) ENGINE=InnoDB;

-- Support requests and administrative case notes are fictional teaching data.
-- They document requests and follow-ups, not private correspondence or medical facts.
CREATE TABLE IF NOT EXISTS support_requests (
  request_id INT UNSIGNED NOT NULL PRIMARY KEY,
  archive_id INT UNSIGNED NOT NULL,
  request_date DATE NOT NULL,
  request_type ENUM('scholarship','tutoring','emergency') NOT NULL,
  request_status ENUM('pending','approved','closed') NOT NULL,
  note_code VARCHAR(40) NOT NULL,
  KEY idx_request_archive (archive_id),
  KEY idx_request_type (request_type),
  CONSTRAINT fk_requests_archive FOREIGN KEY (archive_id) REFERENCES archived_student_records (archive_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS case_notes (
  note_id INT UNSIGNED NOT NULL PRIMARY KEY,
  archive_id INT UNSIGNED NOT NULL,
  note_date DATE NOT NULL,
  note_type ENUM('appeal','follow_up','resolution') NOT NULL,
  note_summary VARCHAR(160) NOT NULL,
  KEY idx_note_archive (archive_id),
  CONSTRAINT fk_notes_archive FOREIGN KEY (archive_id) REFERENCES archived_student_records (archive_id)
) ENGINE=InnoDB;

-- Teaching-only support and follow-up data. Historical status alone is not proof of misconduct.
INSERT IGNORE INTO support_requests (request_id, archive_id, request_date, request_type, request_status, note_code) VALUES
  (201,101,'2024-08-08','scholarship','pending','tuition_review'),
  (202,102,'2024-08-09','scholarship','closed','documents_check'),
  (203,103,'2024-08-10','scholarship','pending','review_queue'),
  (204,101,'2024-08-15','tutoring','approved','study_circle'),
  (205,104,'2024-08-17','tutoring','approved','peer_support'),
  (206,102,'2024-08-22','emergency','closed','transport_aid'),
  (207,103,'2024-08-25','tutoring','approved','lab_access'),
  (208,101,'2024-09-01','emergency','pending','referral');

INSERT IGNORE INTO case_notes (note_id, archive_id, note_date, note_type, note_summary) VALUES
  (301,101,'2024-09-02','appeal','Asked for a fair review for affected classmates.'),
  (302,102,'2024-09-03','follow_up','Requested a clear document checklist.'),
  (303,103,'2024-09-04','follow_up','Asked when a support review could finish.'),
  (304,101,'2024-09-05','follow_up','Offered to help peers prepare forms.'),
  (305,104,'2024-09-06','resolution','Confirmed tutoring hours were arranged.'),
  (306,101,'2024-09-08','resolution','Shared a draft proposal for a peer support desk.');

-- Teaching-only support and follow-up data. Historical status alone is not proof of misconduct.
INSERT IGNORE INTO support_requests (request_id, archive_id, request_date, request_type, request_status, note_code) VALUES
  (201,101,'2024-08-08','scholarship','pending','tuition_review'),
  (202,102,'2024-08-09','scholarship','closed','documents_check'),
  (203,103,'2024-08-10','scholarship','pending','review_queue'),
  (204,101,'2024-08-15','tutoring','approved','study_circle'),
  (205,104,'2024-08-17','tutoring','approved','peer_support'),
  (206,102,'2024-08-22','emergency','closed','transport_aid'),
  (207,103,'2024-08-25','tutoring','approved','lab_access'),
  (208,101,'2024-09-01','emergency','pending','referral');

INSERT IGNORE INTO case_notes (note_id, archive_id, note_date, note_type, note_summary) VALUES
  (301,101,'2024-09-02','appeal','Asked for a fair review for affected classmates.'),
  (302,102,'2024-09-03','follow_up','Requested a clear document checklist.'),
  (303,103,'2024-09-04','follow_up','Asked when a support review could finish.'),
  (304,101,'2024-09-05','follow_up','Offered to help peers prepare forms.'),
  (305,104,'2024-09-06','resolution','Confirmed tutoring hours were arranged.'),
  (306,101,'2024-09-08','resolution','Shared a draft proposal for a peer support desk.');

USE sql_game_app;
SET SQL_SAFE_UPDATES = 0;
DELETE FROM challenge_attempts;
DELETE FROM player_challenge_status;
DELETE FROM player_progress;
DELETE FROM challenges;
DELETE FROM lessons;
DELETE FROM chapters;
INSERT INTO chapters (chapter_id, title, description, sort_order, is_published) VALUES
  (1, 'The Empty Seat', 'Four quiet checks at DAVSU reveal that a current roster cannot tell the whole story.', 1, 1),
  (2, 'Records From Last Year', 'The archived list holds three withdrawals, but no simple explanation.', 2, 1),
  (3, 'More Than a Pattern', 'The friends investigate pending reviews without confusing data with blame.', 3, 1),
  (4, 'The Help Eli Gave', 'Support requests reveal a student trying to help more people than anyone knew.', 4, 1),
  (5, 'The Promise We Keep', 'Case notes lead to the letter and a truth the database alone cannot describe.', 5, 1);

INSERT INTO lessons (lesson_id, chapter_id, title, concept, lesson_text, example_sql, sort_order) VALUES
  (1, 1, 'Investigation 01', 'SELECT / FROM', 'SELECT names the fields to display; FROM tells SQL which table to read. Start small: choosing a single useful column is different from SELECT *, which returns everything.', 'SELECT city FROM students;', 1),
  (2, 1, 'Investigation 02', 'WHERE (text)', 'WHERE keeps only rows that satisfy a condition. Text values need single quotes. Try comparing a familiar field with = before filtering another field yourself.', 'SELECT first_name FROM students WHERE city = ''Imus'';', 2),
  (3, 1, 'Investigation 03', 'WHERE (number)', 'WHERE also compares numeric values. For an integer, use the number directly; unlike text, quotation marks are not needed. Identify the condition before writing SQL.', 'SELECT first_name FROM students WHERE year_level = 2;', 3),
  (4, 1, 'Investigation 04', 'ORDER BY', 'ORDER BY sorts the returned rows, not the stored records. ASC goes A-to-Z or low-to-high; DESC reverses it. Sorting follows SELECT and FROM.', 'SELECT city FROM students ORDER BY city DESC;', 4),
  (5, 2, 'Investigation 05', 'Historical WHERE', 'A year range stored as VARCHAR is text, even when it contains numbers. WHERE checks equality only when the value matches the stored format. An empty result may mean a different year.', 'SELECT first_name FROM archived_student_records WHERE school_year = ''2023-2024'';', 1),
  (6, 2, 'Investigation 06', 'WHERE (status)', 'Status is a text field. A WHERE condition isolates a status without establishing why the student received it. The same technique works on many tables.', 'SELECT first_name FROM archived_student_records WHERE enrollment_status = ''enrolled'';', 2),
  (7, 2, 'Investigation 07', 'COUNT', 'COUNT(*) counts rows. If the task asks for a named result column, AS supplies an alias. A WHERE filter changes which rows are included in the count.', 'SELECT COUNT(*) AS total_students FROM students;', 3),
  (8, 2, 'Investigation 08', 'WHERE (review)', 'Filtering scholarship outcomes is the same WHERE skill applied to a new column. Read the schema carefully: review status and enrollment status describe different things.', 'SELECT first_name FROM archived_student_records WHERE scholarship_review = ''approved'';', 4),
  (9, 3, 'Investigation 09', 'LIKE', 'LIKE matches text patterns. % means any number of characters: R% matches values beginning with R. Add ORDER BY only when a task requires an ordered list.', 'SELECT last_name FROM students WHERE last_name LIKE ''R%'';', 1),
  (10, 3, 'Investigation 10', 'DISTINCT', 'DISTINCT removes duplicate result values. It is useful for exploring categories before asking about individual people. ORDER BY can make those categories easier to read.', 'SELECT DISTINCT city FROM students ORDER BY city;', 2),
  (11, 3, 'Investigation 11', 'AND', 'AND combines conditions; a row must meet both. If your result is empty, test each condition separately before combining them. Be careful about assumptions based on status.', 'SELECT first_name FROM students WHERE city = ''Imus'' AND year_level = 2;', 3),
  (12, 3, 'Investigation 12', 'IN', 'IN tests whether one field equals any item in a list. It avoids repeating many OR comparisons. The values must have the correct text or numeric type.', 'SELECT first_name FROM students WHERE city IN (''Imus'', ''Kawit'');', 4),
  (13, 4, 'Investigation 13', 'Filtered Requests', 'A new table may represent requests rather than students. Read its columns first, then use WHERE to focus on one request category. A request is not proof it was granted.', 'SELECT request_id FROM support_requests WHERE request_type = ''tutoring'';', 1),
  (14, 4, 'Investigation 14', 'JOIN', 'A JOIN connects related tables using matching keys, such as archive_id. Table aliases make repeated column names unambiguous. Join first, then select the fields you need.', 'SELECT a.first_name, r.request_type FROM archived_student_records a JOIN support_requests r ON a.archive_id = r.archive_id;', 2),
  (15, 4, 'Investigation 15', 'GROUP BY', 'GROUP BY gathers rows sharing a value; COUNT(*) then counts rows inside each group. Remember that grouping and filtering are different operations.', 'SELECT request_status, COUNT(*) AS group_total FROM support_requests GROUP BY request_status;', 3),
  (16, 4, 'Investigation 16', 'JOIN and WHERE', 'JOIN brings related fields together; WHERE narrows the joined result. Filtering by a request type is one example, and filtering by a person takes different conditions.', 'SELECT a.first_name, r.request_type FROM archived_student_records a JOIN support_requests r ON a.archive_id = r.archive_id WHERE r.request_type = ''tutoring'';', 4),
  (17, 5, 'Investigation 17', 'Case Notes', 'case_notes stores administrative actions, not personal letters. Use SELECT to choose useful columns and WHERE to inspect a category of note without inventing motives.', 'SELECT note_id FROM case_notes WHERE note_type = ''follow_up'';', 1),
  (18, 5, 'Investigation 18', 'Chronology', 'ORDER BY a date column creates a timeline. ASC means oldest first; DESC means newest first. Use the requested field and sort direction when constructing a timeline.', 'SELECT request_date FROM support_requests ORDER BY request_date DESC;', 2),
  (19, 5, 'Investigation 19', 'JOIN (notes)', 'You can JOIN case_notes to archived_student_records via archive_id. A WHERE filter can then select a particular person or note category. Specify table aliases when names overlap.', 'SELECT a.first_name, n.note_type FROM case_notes n JOIN archived_student_records a ON n.archive_id = a.archive_id WHERE n.note_type = ''appeal'';', 3),
  (20, 5, 'Investigation 20', 'Final Evidence', 'A multi-condition investigation combines JOIN and WHERE to narrow evidence to a specific event. Build the query incrementally and verify the result; records alone cannot explain someone''s private feelings.', 'SELECT n.note_type FROM case_notes n JOIN archived_student_records a ON n.archive_id = a.archive_id WHERE a.last_name = ''Mendoza'';', 4);

INSERT INTO challenges (challenge_id, lesson_id, title, briefing, objective, starter_sql, expected_result_json, solution_sql, solution_explanation, hint_1, hint_2, sort_order) VALUES
  (1, 1, 'Mission 01: The Student Roster', 'Ms. Liza asks for a truthful list before anyone guesses why Eli is absent.', 'Return first_name, last_name, city for every current student.', 'SELECT *
FROM students;', '{"columns": ["first_name", "last_name", "city"], "ordered": false, "rows": [["Maria", "Santos", "Imus"], ["Juan", "Dela Cruz", "Bacoor"], ["Angela", "Reyes", "Kawit"], ["Paolo", "Garcia", "Silang"], ["Bea", "Mendoza", "Imus"], ["Carlo", "Bautista", "General Trias"], ["Katrina", "Villanueva", "Dasmarinas"], ["Miguel", "Ramos", "Bacoor"], ["Sofia", "Aquino", "Tagaytay"], ["Rafael", "Castillo", "Kawit"], ["Isabel", "Navarro", "Imus"], ["Jose", "Pascual", "Silang"], ["Hannah", "Soriano", "General Trias"], ["Luis", "Torres", "Dasmarinas"], ["Camille", "Salazar", "Bacoor"], ["Daniel", "Flores", "Tagaytay"], ["Patricia", "Lim", "Kawit"], ["Andrei", "Domingo", "Imus"], ["Nicole", "Valdez", "Silang"], ["Gabriel", "Cruz", "General Trias"]]}', 'SELECT first_name, last_name, city FROM students;', 'A current roster does not include everyone who ever studied at DAVSU.', 'Replace * with the three requested columns.', 'Use SELECT first_name, last_name, city FROM students.', 1),
  (2, 2, 'Mission 02: Another Santos', 'Jodi finds the name Santos. The team must establish whether this is actually Eli.', 'Return first_name, last_name for current students whose last_name is Santos.', 'SELECT first_name, last_name
FROM students;', '{"columns": ["first_name", "last_name"], "ordered": false, "rows": [["Maria", "Santos"]]}', 'SELECT first_name, last_name FROM students WHERE last_name = ''Santos'';', 'A shared surname is not a shared identity.', 'Filter on the last_name column.', 'Try WHERE last_name = ''Santos''.', 1),
  (3, 3, 'Mission 03: The Third-Year Batch', 'Miguel remembers the year level in Eli’s notebook.', 'Return first_name, last_name, year_level for students whose year_level is 3.', 'SELECT first_name, last_name, year_level
FROM students;', '{"columns": ["first_name", "last_name", "year_level"], "ordered": false, "rows": [["Maria", "Santos", 3], ["Angela", "Reyes", 3], ["Bea", "Mendoza", 3], ["Katrina", "Villanueva", 3], ["Jose", "Pascual", 3], ["Daniel", "Flores", 3]]}', 'SELECT first_name, last_name, year_level FROM students WHERE year_level = 3;', 'The list identifies current students, not historical ones.', 'Filter year_level using WHERE.', 'Use WHERE year_level = 3.', 1),
  (4, 4, 'Mission 04: Order of Names', 'Sorting the current names will make the physical roster easier to compare.', 'Return first_name, last_name from students, ordered by last_name ascending.', 'SELECT first_name, last_name
FROM students;', '{"columns": ["first_name", "last_name"], "ordered": true, "rows": [["Sofia", "Aquino"], ["Carlo", "Bautista"], ["Rafael", "Castillo"], ["Gabriel", "Cruz"], ["Juan", "Dela Cruz"], ["Andrei", "Domingo"], ["Daniel", "Flores"], ["Paolo", "Garcia"], ["Patricia", "Lim"], ["Bea", "Mendoza"], ["Isabel", "Navarro"], ["Jose", "Pascual"], ["Miguel", "Ramos"], ["Angela", "Reyes"], ["Camille", "Salazar"], ["Maria", "Santos"], ["Hannah", "Soriano"], ["Luis", "Torres"], ["Nicole", "Valdez"], ["Katrina", "Villanueva"]]}', 'SELECT first_name, last_name FROM students ORDER BY last_name;', 'The ordered list closes the first investigation, not the whole mystery.', 'Add an ORDER BY clause after FROM.', 'Sort using ORDER BY last_name ASC.', 1),
  (5, 5, 'Mission 05: The Old Ledger', 'Ms. Liza receives permission to inspect a fictional teaching copy of the archived ledger.', 'Return first_name, last_name, school_year from archived_student_records where school_year is 2024-2025.', 'SELECT first_name, last_name, school_year
FROM archived_student_records;', '{"columns": ["first_name", "last_name", "school_year"], "ordered": false, "rows": [["Eli", "Santos", "2024-2025"], ["Nina", "Soriano", "2024-2025"], ["Rico", "Salcedo", "2024-2025"], ["Lara", "Mendoza", "2024-2025"], ["Paolo", "Reyes", "2024-2025"]]}', 'SELECT first_name, last_name, school_year FROM archived_student_records WHERE school_year = ''2024-2025'';', 'This archive contains Eli’s historical entry.', 'Filter the school_year column.', 'Use WHERE school_year = ''2024-2025''.', 1),
  (6, 6, 'Mission 06: Three Withdrawals', 'The old registry contains a status the friends cannot yet interpret.', 'Return first_name, last_name, enrollment_status for withdrawn archived students.', 'SELECT first_name, last_name, enrollment_status
FROM archived_student_records;', '{"columns": ["first_name", "last_name", "enrollment_status"], "ordered": false, "rows": [["Eli", "Santos", "withdrawn"], ["Nina", "Soriano", "withdrawn"], ["Rico", "Salcedo", "withdrawn"]]}', 'SELECT first_name, last_name, enrollment_status FROM archived_student_records WHERE enrollment_status = ''withdrawn'';', 'Eli, Nina, and Rico share a status. Their reasons remain unknown.', 'Find the status value you need.', 'Filter enrollment_status = ''withdrawn''.', 1),
  (7, 7, 'Mission 07: Count What Changed', 'Cara wants a trustworthy count for the investigation notebook.', 'Return one column named withdrawn_count with the number of withdrawn archive records.', 'SELECT COUNT(*)
FROM archived_student_records;', '{"columns": ["withdrawn_count"], "ordered": false, "rows": [[3]]}', 'SELECT COUNT(*) AS withdrawn_count FROM archived_student_records WHERE enrollment_status = ''withdrawn'';', 'Three records share the status; the count is a clue, not a verdict.', 'Use COUNT(*) and filter by status.', 'Alias it AS withdrawn_count.', 1),
  (8, 8, 'Mission 08: Pending Review', 'There is another column in the archive that Eli had circled.', 'Return first_name, last_name, scholarship_review for archived students whose scholarship_review is pending.', 'SELECT first_name, last_name, scholarship_review
FROM archived_student_records;', '{"columns": ["first_name", "last_name", "scholarship_review"], "ordered": false, "rows": [["Eli", "Santos", "pending"], ["Rico", "Salcedo", "pending"]]}', 'SELECT first_name, last_name, scholarship_review FROM archived_student_records WHERE scholarship_review = ''pending'';', 'A pending review is an unanswered request, not automatically a denial.', 'Look at scholarship_review, not enrollment_status.', 'Use WHERE scholarship_review = ''pending''.', 1),
  (9, 9, 'Mission 09: The Letter S', 'The letter S in Eli’s notebook may refer to people, not a secret code.', 'Return archive_id, first_name, last_name for archived surnames beginning with S, ordered by last_name ascending.', 'SELECT archive_id, first_name, last_name
FROM archived_student_records;', '{"columns": ["archive_id", "first_name", "last_name"], "ordered": true, "rows": [[103, "Rico", "Salcedo"], [101, "Eli", "Santos"], [102, "Nina", "Soriano"]]}', 'SELECT archive_id, first_name, last_name FROM archived_student_records WHERE last_name LIKE ''S%'' ORDER BY last_name;', 'The clue points to multiple students, not Eli alone.', 'Use LIKE with S followed by percent.', 'ORDER BY last_name after WHERE.', 1),
  (10, 10, 'Mission 10: Different Review Outcomes', 'Jodi notices the archive uses several different review labels.', 'Return each distinct scholarship_review value from archived_student_records.', 'SELECT scholarship_review
FROM archived_student_records;', '{"columns": ["scholarship_review"], "ordered": false, "rows": [["pending"], ["denied"], ["approved"], ["none"]]}', 'SELECT DISTINCT scholarship_review FROM archived_student_records;', 'Not every student received the same review outcome.', 'Put DISTINCT right after SELECT.', 'Only the unique scholarship_review values should remain.', 1),
  (11, 11, 'Mission 11: Two Open Files', 'Miguel wants to know which withdrawn students still had an open review.', 'Return first_name, last_name for archived students with enrollment_status withdrawn AND scholarship_review pending, ordered by last_name.', 'SELECT first_name, last_name
FROM archived_student_records;', '{"columns": ["first_name", "last_name"], "ordered": true, "rows": [["Rico", "Salcedo"], ["Eli", "Santos"]]}', 'SELECT first_name, last_name FROM archived_student_records WHERE enrollment_status = ''withdrawn'' AND scholarship_review = ''pending'' ORDER BY last_name;', 'The result connects Eli and Rico, but it cannot explain their lives.', 'Combine two comparisons with AND.', 'Sort by last_name after filtering.', 1),
  (12, 12, 'Mission 12: Reviews Needing Attention', 'A student advocate needs a short list of cases requiring follow-up.', 'Return first_name, last_name, scholarship_review for reviews that are pending or denied, sorted by last_name.', 'SELECT first_name, last_name, scholarship_review
FROM archived_student_records;', '{"columns": ["first_name", "last_name", "scholarship_review"], "ordered": true, "rows": [["Rico", "Salcedo", "pending"], ["Eli", "Santos", "pending"], ["Nina", "Soriano", "denied"]]}', 'SELECT first_name, last_name, scholarship_review FROM archived_student_records WHERE scholarship_review IN (''pending'', ''denied'') ORDER BY last_name;', 'The group decides to investigate processes, not accuse people.', 'Use IN for pending and denied.', 'ORDER BY last_name for an organized list.', 1),
  (13, 13, 'Mission 13: Requests for Help', 'A second dataset shows that some students sought help before withdrawing.', 'Return request_id, archive_id, request_type from support_requests whose request_type is scholarship, ordered by request_id.', 'SELECT request_id, archive_id, request_type
FROM support_requests;', '{"columns": ["request_id", "archive_id", "request_type"], "ordered": true, "rows": [[201, 101, "scholarship"], [202, 102, "scholarship"], [203, 103, "scholarship"]]}', 'SELECT request_id, archive_id, request_type FROM support_requests WHERE request_type = ''scholarship'' ORDER BY request_id;', 'Asking for support required effort. It was not a sign of failure.', 'Choose the scholarship request_type.', 'Sort by request_id.', 1),
  (14, 14, 'Mission 14: Names Behind the Requests', 'Names and applications live in separate tables. Bring them together.', 'Return first_name, last_name, request_type of pending support requests, sorted by last_name then request_id.', 'SELECT a.first_name, a.last_name, r.request_type
FROM archived_student_records a
JOIN support_requests r ON a.archive_id = r.archive_id;', '{"columns": ["first_name", "last_name", "request_type"], "ordered": true, "rows": [["Rico", "Salcedo", "scholarship"], ["Eli", "Santos", "scholarship"], ["Eli", "Santos", "emergency"]]}', 'SELECT a.first_name, a.last_name, r.request_type FROM archived_student_records a JOIN support_requests r ON a.archive_id = r.archive_id WHERE r.request_status = ''pending'' ORDER BY a.last_name, r.request_id;', 'Eli and Rico had applications still awaiting an answer.', 'Filter r.request_status = ''pending''.', 'Sort by a.last_name and r.request_id to break ties.', 1),
  (15, 15, 'Mission 15: A Network of Help', 'The support center asks what kinds of help were requested most.', 'Return request_type and COUNT(*) AS total from support_requests grouped by request_type.', 'SELECT request_type, COUNT(*) AS total
FROM support_requests;', '{"columns": ["request_type", "total"], "ordered": false, "rows": [["emergency", 2], ["scholarship", 3], ["tutoring", 3]]}', 'SELECT request_type, COUNT(*) AS total FROM support_requests GROUP BY request_type;', 'Eli’s notes mention that students also needed tutoring and emergency aid.', 'GROUP BY request_type.', 'Return one row for each request_type.', 1),
  (16, 16, 'Mission 16: Eli Helped Too', 'Miguel discovers that Eli asked for assistance while supporting his classmates.', 'Return request_id, request_type, request_status for support requests belonging to Eli Santos, sorted by request_id.', 'SELECT r.request_id, r.request_type, r.request_status
FROM support_requests r
JOIN archived_student_records a ON a.archive_id = r.archive_id;', '{"columns": ["request_id", "request_type", "request_status"], "ordered": true, "rows": [[201, "scholarship", "pending"], [204, "tutoring", "approved"], [208, "emergency", "pending"]]}', 'SELECT r.request_id, r.request_type, r.request_status FROM support_requests r JOIN archived_student_records a ON a.archive_id = r.archive_id WHERE a.first_name = ''Eli'' AND a.last_name = ''Santos'' ORDER BY r.request_id;', 'Eli was both a helper and someone who needed help.', 'Filter with both a.first_name and a.last_name.', 'Sort using r.request_id.', 1),
  (17, 17, 'Mission 17: The Appeal', 'Ms. Liza finds an administrative appeal logged in the old records.', 'Return note_id, note_date, note_summary for case_notes where note_type is appeal, sorted by note_date.', 'SELECT note_id, note_date, note_summary
FROM case_notes;', '{"columns": ["note_id", "note_date", "note_summary"], "ordered": true, "rows": [[301, "2024-09-02", "Asked for a fair review for affected classmates."]]}', 'SELECT note_id, note_date, note_summary FROM case_notes WHERE note_type = ''appeal'' ORDER BY note_date;', 'Eli asked for a fair review for his classmates.', 'Filter note_type = ''appeal''.', 'ORDER BY note_date.', 1),
  (18, 18, 'Mission 18: The Follow-Ups', 'The dates show which requests were followed up, and in what order.', 'Return note_date, note_type, note_summary for all case_notes ordered from earliest to latest by note_date.', 'SELECT note_date, note_type, note_summary
FROM case_notes;', '{"columns": ["note_date", "note_type", "note_summary"], "ordered": true, "rows": [["2024-09-02", "appeal", "Asked for a fair review for affected classmates."], ["2024-09-03", "follow_up", "Requested a clear document checklist."], ["2024-09-04", "follow_up", "Asked when a support review could finish."], ["2024-09-05", "follow_up", "Offered to help peers prepare forms."], ["2024-09-06", "resolution", "Confirmed tutoring hours were arranged."], ["2024-09-08", "resolution", "Shared a draft proposal for a peer support desk."]]}', 'SELECT note_date, note_type, note_summary FROM case_notes ORDER BY note_date;', 'The records describe attempts to help, not why a person died.', 'Use ORDER BY note_date.', 'An ascending sort is enough.', 1),
  (19, 19, 'Mission 19: Eli’s Work in the Ledger', 'The team reconstructs Eli’s documented efforts without inventing motives.', 'Return note_date and note_type for case_notes connected to Eli Santos, ordered by note_date.', 'SELECT n.note_date, n.note_type
FROM case_notes n
JOIN archived_student_records a ON n.archive_id = a.archive_id;', '{"columns": ["note_date", "note_type"], "ordered": true, "rows": [["2024-09-02", "appeal"], ["2024-09-05", "follow_up"], ["2024-09-08", "resolution"]]}', 'SELECT n.note_date, n.note_type FROM case_notes n JOIN archived_student_records a ON n.archive_id = a.archive_id WHERE a.first_name = ''Eli'' AND a.last_name = ''Santos'' ORDER BY n.note_date;', 'Eli pursued an appeal and follow-up before proposing support for other students.', 'Match n.archive_id with a.archive_id.', 'Filter Eli Santos and order by n.note_date.', 1),
  (20, 20, 'Mission 20: The Proposal Left Behind', 'The last official note points to a peer-support proposal. Miguel still holds a private letter.', 'Return note_date, note_summary for the case_note connected to Eli Santos whose note_type is resolution, ordered by note_date.', 'SELECT n.note_date, n.note_summary
FROM case_notes n
JOIN archived_student_records a ON n.archive_id = a.archive_id;', '{"columns": ["note_date", "note_summary"], "ordered": true, "rows": [["2024-09-08", "Shared a draft proposal for a peer support desk."]]}', 'SELECT n.note_date, n.note_summary FROM case_notes n JOIN archived_student_records a ON n.archive_id = a.archive_id WHERE a.first_name = ''Eli'' AND a.last_name = ''Santos'' AND n.note_type = ''resolution'' ORDER BY n.note_date;', 'The note proves Eli proposed a support desk. His final letter is revealed through the story, not SQL.', 'Filter both Eli’s name and note_type.', 'Use n.note_type = ''resolution'' and ORDER BY n.note_date.', 1);

UPDATE players SET display_name = CASE WHEN avatar_choice = 'girl' THEN 'Jodi' ELSE 'Gabo' END WHERE player_id = 1;
