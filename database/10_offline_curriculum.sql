-- Approved offline teaching sequence. IDs are stable across upgrades.
UPDATE lessons SET title='Roster projection',
  concept='SELECT / FROM',
  lesson_text='Read SELECT as the list of fields you want and FROM as the table holding them. Separate fields with commas. The example asks for two fields from the program directory; use Schema to find the fields for your roster.',
  example_sql='SELECT program_code, program_name FROM programs' WHERE lesson_id=1;

UPDATE challenges SET title='Mission 01: Roster projection',
  briefing='Cara needs a roster she can set beside the photograph.',
  objective='Return first_name, last_name and city for every current student.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["first_name", "last_name", "city"], "rows": [["Maria", "Santos", "Imus"], ["Juan", "Dela Cruz", "Bacoor"], ["Angela", "Reyes", "Kawit"], ["Paolo", "Garcia", "Silang"], ["Bea", "Mendoza", "Imus"], ["Carlo", "Bautista", "General Trias"], ["Katrina", "Villanueva", "Dasmarinas"], ["Miguel", "Ramos", "Bacoor"], ["Sofia", "Aquino", "Tagaytay"], ["Rafael", "Castillo", "Kawit"], ["Isabel", "Navarro", "Imus"], ["Jose", "Pascual", "Silang"], ["Hannah", "Soriano", "General Trias"], ["Luis", "Torres", "Dasmarinas"], ["Camille", "Salazar", "Bacoor"], ["Daniel", "Flores", "Tagaytay"], ["Patricia", "Lim", "Kawit"], ["Andrei", "Domingo", "Imus"], ["Nicole", "Valdez", "Silang"], ["Gabriel", "Cruz", "General Trias"]], "ordered": false}',
  solution_sql='SELECT first_name,last_name,city FROM students',
  solution_explanation='Read SELECT as the list of fields you want and FROM as the table holding them. Separate fields with commas. The example asks for two fields from the program directory; use Schema to find the fields for your roster.',
  hint_1='Find the roster table in Schema. Which three names there match the objective?',
  hint_2='Put the three column names after SELECT, separated by commas. FROM introduces the table.' WHERE challenge_id=1;

UPDATE lessons SET title='Check the Santos lead',
  concept='WHERE text',
  lesson_text='WHERE tests a condition for each row. Quote a text value with straight single quotes.',
  example_sql='SELECT first_name FROM students WHERE city = ''Kawit''' WHERE lesson_id=2;

UPDATE challenges SET title='Mission 02: Check the Santos lead',
  briefing='Miguel spots a familiar surname on the printout.',
  objective='Return first_name and last_name for current students whose surname is exactly Santos.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["first_name", "last_name"], "rows": [["Maria", "Santos"]], "ordered": false}',
  solution_sql='SELECT first_name,last_name FROM students WHERE last_name=''Santos''',
  solution_explanation='WHERE tests a condition for each row. Quote a text value with straight single quotes.',
  hint_1='Which column holds a surname rather than a given name?',
  hint_2='Use an equals comparison in WHERE and put the exact surname inside straight quotes.' WHERE challenge_id=2;

UPDATE lessons SET title='Put the third-year roster in order',
  concept='ORDER BY',
  lesson_text='A second sort key breaks ties in the first. Filtering happens before sorting.',
  example_sql='SELECT city,student_id FROM students ORDER BY city,student_id' WHERE lesson_id=3;

UPDATE challenges SET title='Mission 03: Put the third-year roster in order',
  briefing='Cara wants to check the third-year sign-up sheet one line at a time.',
  objective='Return first_name, last_name and student_id for year three, sorted by surname then ID.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["first_name", "last_name", "student_id"], "rows": [["Daniel", "Flores", 16], ["Bea", "Mendoza", 5], ["Jose", "Pascual", 12], ["Angela", "Reyes", 3], ["Maria", "Santos", 1], ["Katrina", "Villanueva", 7]], "ordered": true}',
  solution_sql='SELECT first_name,last_name,student_id FROM students WHERE year_level=3 ORDER BY last_name,student_id',
  solution_explanation='A second sort key breaks ties in the first. Filtering happens before sorting.',
  hint_1='Filter the batch before worrying about its order.',
  hint_2='After ORDER BY, list the surname first and the student ID second to break ties.' WHERE challenge_id=3;

UPDATE lessons SET title='Triage two overlapping registrar leads',
  concept='AND / OR',
  lesson_text='AND binds more tightly than OR. Parentheses let two alternatives share one restriction.',
  example_sql='SELECT subject_name FROM subjects WHERE units=3 AND (subject_code=''CS101'' OR subject_code=''CS102'')' WHERE lesson_id=4;

UPDATE challenges SET title='Mission 04: Triage two overlapping registrar leads',
  briefing='Liza marks two towns on the registrar’s intake map.',
  objective='List student_id and city for third-year students from either Imus or Kawit, in ID order.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["student_id", "city"], "rows": [[1, "Imus"], [3, "Kawit"], [5, "Imus"]], "ordered": true}',
  solution_sql='SELECT student_id,city FROM students WHERE year_level=3 AND (city=''Imus'' OR city=''Kawit'') ORDER BY student_id',
  solution_explanation='AND binds more tightly than OR. Parentheses let two alternatives share one restriction.',
  hint_1='Which restriction must apply to students from both towns?',
  hint_2='Group the two city comparisons in parentheses after the year restriction and AND.' WHERE challenge_id=4;

UPDATE lessons SET title='Search a damaged ledger index',
  concept='LIKE',
  lesson_text='In a LIKE pattern, % matches zero or more characters. Where you place it changes what matches.',
  example_sql='SELECT subject_code FROM subjects WHERE subject_code LIKE ''CS%''' WHERE lesson_id=5;

UPDATE challenges SET title='Mission 05: Search a damaged ledger index',
  briefing='Only the first letter on the old ledger tab is legible.',
  objective='Retrieve archive_id, first_name, last_name and school_year for surnames beginning with S, in archive ID order.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["archive_id", "first_name", "last_name", "school_year"], "rows": [[101, "Eli", "Santos", "2024-2025"], [102, "Nina", "Soriano", "2024-2025"], [103, "Rico", "Salcedo", "2024-2025"]], "ordered": true}',
  solution_sql='SELECT archive_id,first_name,last_name,school_year FROM archived_student_records WHERE last_name LIKE ''S%'' ORDER BY archive_id',
  solution_explanation='In a LIKE pattern, % matches zero or more characters. Where you place it changes what matches.',
  hint_1='Which end of the surname is still legible in the damaged index?',
  hint_2='Use the known first letter followed by % inside the quoted LIKE pattern.' WHERE challenge_id=5;

UPDATE lessons SET title='Read the review outcomes',
  concept='DISTINCT',
  lesson_text='DISTINCT compares the entire projected row. Each extra field changes what counts as a duplicate.',
  example_sql='SELECT DISTINCT city FROM students' WHERE lesson_id=6;

UPDATE challenges SET title='Mission 06: Read the review outcomes',
  briefing='The review ledger repeats the same stamp down the page.',
  objective='Return each scholarship_review label just once.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["scholarship_review"], "rows": [["pending"], ["denied"], ["approved"], ["none"]], "ordered": false}',
  solution_sql='SELECT DISTINCT scholarship_review FROM archived_student_records',
  solution_explanation='DISTINCT compares the entire projected row. Each extra field changes what counts as a duplicate.',
  hint_1='Which field should appear exactly once per different review label?',
  hint_2='Place DISTINCT before that single column. Adding an ID would make the rows distinct again.' WHERE challenge_id=6;

UPDATE lessons SET title='Read the practice contact slips',
  concept='IS NULL',
  lesson_text='SQL uses NULL for an unknown or absent value. Use IS NULL to test it. The starter supplies the slips.',
  example_sql='SELECT student_id FROM students WHERE city IS NOT NULL' WHERE lesson_id=7;

UPDATE challenges SET title='Mission 07: Read the practice contact slips',
  briefing='Liza gives the group three practice slips before they handle the real queue.',
  objective='The practice slips for files 101, 102 and 103 have one blank contact. Return archive_id for missing contacts in ID order.',
  starter_sql='SELECT *
FROM (SELECT 101 AS archive_id, ''Desk A'' AS contact UNION ALL SELECT 102, NULL UNION ALL SELECT 103, ''Desk B'') AS contact_slips',
  expected_result_json='{"columns": ["archive_id"], "rows": [[102]], "ordered": true}',
  solution_sql='SELECT archive_id FROM (SELECT 101 AS archive_id, ''Desk A'' AS contact UNION ALL SELECT 102, NULL UNION ALL SELECT 103, ''Desk B'') AS contact_slips WHERE contact IS NULL ORDER BY archive_id',
  solution_explanation='SQL uses NULL for an unknown or absent value. Use IS NULL to test it. The starter supplies the slips.',
  hint_1='The starter already supplies three slips. Keep it and finish its last SELECT.',
  hint_2='Filter the supplied slips with IS NULL on the contact field. Empty quotes would test a different value.' WHERE challenge_id=7;

UPDATE lessons SET title='Bring two review queues together',
  concept='IN',
  lesson_text='IN checks a single value against a list of allowed values. A match in either category qualifies.',
  example_sql='SELECT city FROM students WHERE year_level IN (1,4)' WHERE lesson_id=8;

UPDATE challenges SET title='Mission 08: Bring two review queues together',
  briefing='Two trays on the counter hold reviews that still need attention.',
  objective='Return archive_id, first_name and scholarship_review for pending and denied reviews, in archive ID order.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["archive_id", "first_name", "scholarship_review"], "rows": [[101, "Eli", "pending"], [102, "Nina", "denied"], [103, "Rico", "pending"]], "ordered": true}',
  solution_sql='SELECT archive_id,first_name,scholarship_review FROM archived_student_records WHERE scholarship_review IN (''pending'',''denied'') ORDER BY archive_id',
  solution_explanation='IN checks a single value against a list of allowed values. A match in either category qualifies.',
  hint_1='Look at the review labels from Mission 6. Which two belong in this queue?',
  hint_2='Use IN with two quoted labels separated by a comma, then order by the archive ID.' WHERE challenge_id=8;

UPDATE lessons SET title='Identify the program behind a code',
  concept='INNER JOIN',
  lesson_text='An inner join returns matching pairs. Qualify a column with its table alias when names overlap.',
  example_sql='SELECT e.enrollment_id,t.units FROM enrollments e JOIN subjects t ON t.subject_id=e.subject_id' WHERE lesson_id=9;

UPDATE challenges SET title='Mission 09: Identify the program behind a code',
  briefing='Cara wants program names on the Tech Fair sheet so volunteers can find their tables.',
  objective='Return first_name, last_name and program_name for each current student in student ID order.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["first_name", "last_name", "program_name"], "rows": [["Maria", "Santos", "Bachelor of Science in Computer Science"], ["Juan", "Dela Cruz", "Bachelor of Science in Computer Science"], ["Angela", "Reyes", "Bachelor of Science in Information Technology"], ["Paolo", "Garcia", "Bachelor of Science in Computer Science"], ["Bea", "Mendoza", "Bachelor of Science in Information Systems"], ["Carlo", "Bautista", "Bachelor of Science in Information Technology"], ["Katrina", "Villanueva", "Bachelor of Science in Computer Science"], ["Miguel", "Ramos", "Bachelor of Science in Business Administration"], ["Sofia", "Aquino", "Bachelor of Science in Information Technology"], ["Rafael", "Castillo", "Bachelor of Science in Computer Science"], ["Isabel", "Navarro", "Bachelor of Science in Information Systems"], ["Jose", "Pascual", "Bachelor of Science in Business Administration"], ["Hannah", "Soriano", "Bachelor of Science in Information Technology"], ["Luis", "Torres", "Bachelor of Science in Computer Science"], ["Camille", "Salazar", "Bachelor of Science in Information Systems"], ["Daniel", "Flores", "Bachelor of Science in Information Technology"], ["Patricia", "Lim", "Bachelor of Science in Business Administration"], ["Andrei", "Domingo", "Bachelor of Science in Computer Science"], ["Nicole", "Valdez", "Bachelor of Science in Information Systems"], ["Gabriel", "Cruz", "Bachelor of Science in Information Technology"]], "ordered": true}',
  solution_sql='SELECT s.first_name,s.last_name,p.program_name FROM students s JOIN programs p ON p.program_id=s.program_id ORDER BY s.student_id',
  solution_explanation='An inner join returns matching pairs. Qualify a column with its table alias when names overlap.',
  hint_1='Use Schema to find the program key on both tables.',
  hint_2='Match the two program_id columns in ON. Read names from the roster and program_name from programs.' WHERE challenge_id=9;

UPDATE lessons SET title='Check identity across records',
  concept='Registry joins',
  lesson_text='A foreign key points to an identity in a parent table. Follow that key before reading a name.',
  example_sql='SELECT s.student_id,r.first_name FROM students s JOIN student_registry r ON r.registry_id=s.registry_id' WHERE lesson_id=10;

UPDATE challenges SET title='Mission 10: Check identity across records',
  briefing='The two Santos entries look alike on paper. Liza opens the registry.',
  objective='Find archived Santos identities by their registry key. Return registry_id, first_name, last_name and archive_id.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["registry_id", "first_name", "last_name", "archive_id"], "rows": [[21, "Eli", "Santos", 101]], "ordered": false}',
  solution_sql='SELECT r.registry_id,r.first_name,r.last_name,a.archive_id FROM student_registry r JOIN archived_student_records a ON a.registry_id=r.registry_id WHERE r.last_name=''Santos''',
  solution_explanation='A foreign key points to an identity in a parent table. Follow that key before reading a name.',
  hint_1='A surname can match more than one person. Find the key shared by the registry and archive.',
  hint_2='Join on registry_id first. Apply the surname condition to the registered identity.' WHERE challenge_id=10;

UPDATE lessons SET title='Count requests by type',
  concept='COUNT + GROUP BY',
  lesson_text='GROUP BY forms one bucket for each distinct key. COUNT(*) counts the rows in each bucket.',
  example_sql='SELECT city,COUNT(*) AS students_here FROM students GROUP BY city' WHERE lesson_id=11;

UPDATE challenges SET title='Mission 11: Count requests by type',
  briefing='Miguel starts making one tally mark per request.',
  objective='Return request_type and its request count as total for every type.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["request_type", "total"], "rows": [["emergency", 2], ["scholarship", 3], ["tutoring", 3]], "ordered": false}',
  solution_sql='SELECT request_type,COUNT(*) AS total FROM support_requests GROUP BY request_type',
  solution_explanation='GROUP BY forms one bucket for each distinct key. COUNT(*) counts the rows in each bucket.',
  hint_1='Imagine a tally sheet with one line per kind of request. Which column labels each line?',
  hint_2='GROUP BY the request type and name the COUNT(*) column total.' WHERE challenge_id=11;

UPDATE lessons SET title='Find categories needing attention',
  concept='HAVING',
  lesson_text='HAVING tests the aggregate after grouping. WHERE applies to individual rows before grouping.',
  example_sql='SELECT city,COUNT(*) AS residents FROM students GROUP BY city HAVING COUNT(*)>1' WHERE lesson_id=12;

UPDATE challenges SET title='Mission 12: Find categories needing attention',
  briefing='The desk can staff two queues first. Cara asks which reached three requests.',
  objective='Return request_type and total for types with at least three requests.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["request_type", "total"], "rows": [["scholarship", 3], ["tutoring", 3]], "ordered": false}',
  solution_sql='SELECT request_type,COUNT(*) AS total FROM support_requests GROUP BY request_type HAVING COUNT(*)>=3',
  solution_explanation='HAVING tests the aggregate after grouping. WHERE applies to individual rows before grouping.',
  hint_1='Start with the grouped totals from the previous mission. Which totals qualify?',
  hint_2='Put the minimum count in HAVING. Three itself must pass, so use an inclusive comparison.' WHERE challenge_id=12;

UPDATE lessons SET title='Summarize adviser coursework',
  concept='MIN / MAX / AVG',
  lesson_text='After joining enrollments to subjects, each row represents an enrollment. Repeated subjects receive repeated weight in the average.',
  example_sql='SELECT MIN(year_level) AS earliest, MAX(year_level) AS latest, ROUND(AVG(year_level), 1) AS mean_year FROM students' WHERE lesson_id=13;

UPDATE challenges SET title='Mission 13: Summarize adviser coursework',
  briefing='The adviser needs the range of coursework before assigning tutoring shifts.',
  objective='Across first-semester enrollments, return minimum, maximum and average subject units. Count each enrollment once and round average to two decimal places.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["minimum", "maximum", "average"], "rows": [[2, 3, 2.84]], "ordered": false}',
  solution_sql='SELECT MIN(t.units) AS minimum,MAX(t.units) AS maximum,ROUND(AVG(t.units),2) AS average FROM enrollments e JOIN subjects t ON t.subject_id=e.subject_id WHERE e.semester=''1st''',
  solution_explanation='After joining enrollments to subjects, each row represents an enrollment. Repeated subjects receive repeated weight in the average.',
  hint_1='Start with enrollments, one row per registration. Where are semester and units stored?',
  hint_2='Join the subject key, filter the first semester, then apply MIN, MAX and a two-place rounded AVG to units.' WHERE challenge_id=13;

UPDATE lessons SET title='Name the people behind requests',
  concept='Multi-table JOIN + WHERE',
  lesson_text='Follow each relationship in order. A person with two matching requests contributes two result rows.',
  example_sql='SELECT a.archive_id,r.last_name FROM archived_student_records a JOIN student_registry r USING(registry_id)' WHERE lesson_id=14;

UPDATE challenges SET title='Mission 14: Name the people behind requests',
  briefing='The request sheet has file numbers where the names should go.',
  objective='Return registered first_name, last_name and request_type for pending requests, sorted by request ID.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["first_name", "last_name", "request_type"], "rows": [["Eli", "Santos", "scholarship"], ["Rico", "Salcedo", "scholarship"], ["Eli", "Santos", "emergency"]], "ordered": true}',
  solution_sql='SELECT r.first_name,r.last_name,q.request_type FROM support_requests q JOIN archived_student_records a ON a.archive_id=q.archive_id JOIN student_registry r ON r.registry_id=a.registry_id WHERE q.request_status=''pending'' ORDER BY q.request_id',
  solution_explanation='Follow each relationship in order. A person with two matching requests contributes two result rows.',
  hint_1='Follow one request by hand: its archive_id leads to an archive, whose registry_id leads to a name.',
  hint_2='Build those two joins first. Filter on the request status and sort by the request ID.' WHERE challenge_id=14;

UPDATE lessons SET title='Find archives with no linked requests',
  concept='LEFT JOIN',
  lesson_text='A left join preserves unmatched left rows. Their right-side columns become NULL.',
  example_sql='SELECT p.program_code,s.student_id FROM programs p LEFT JOIN students s ON s.program_id=p.program_id' WHERE lesson_id=15;

UPDATE challenges SET title='Mission 15: Find archives with no linked requests',
  briefing='Before filing the folders, Cara checks for one with no request slip.',
  objective='Return archive_id for every archive without a linked support request.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["archive_id"], "rows": [[105]], "ordered": false}',
  solution_sql='SELECT a.archive_id FROM archived_student_records a LEFT JOIN support_requests q ON q.archive_id=a.archive_id WHERE q.request_id IS NULL',
  solution_explanation='A left join preserves unmatched left rows. Their right-side columns become NULL.',
  hint_1='Which table must be on the left if even an archive with zero requests should survive?',
  hint_2='After the LEFT JOIN, test the request-side ID for NULL. The archive ID itself still exists.' WHERE challenge_id=15;

UPDATE lessons SET title='Compare case requests against peers',
  concept='Subquery',
  lesson_text='Read the example from the inside out: one count per city, then one average across those counts. The outer HAVING keeps cities above that average. For the case, change what defines a group and what one row counts.',
  example_sql='SELECT city, COUNT(*) AS residents FROM students GROUP BY city HAVING COUNT(*) > (SELECT AVG(n) FROM (SELECT COUNT(*) AS n FROM students GROUP BY city))' WHERE lesson_id=16;

UPDATE challenges SET title='Mission 16: Compare case requests against peers',
  briefing='Liza asks how Eli’s file compares with the other files in the request log.',
  objective='Among archives with at least one request, return archive_id and total for those above the average request count. Sort by archive ID.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["archive_id", "total"], "rows": [[101, 3]], "ordered": true}',
  solution_sql='SELECT archive_id,COUNT(*) AS total FROM support_requests GROUP BY archive_id HAVING COUNT(*)>(SELECT AVG(n) FROM (SELECT COUNT(*) AS n FROM support_requests GROUP BY archive_id)) ORDER BY archive_id',
  solution_explanation='Read the example from the inside out: one count per city, then one average across those counts. The outer HAVING keeps cities above that average. For the case, change what defines a group and what one row counts.',
  hint_1='Try a small query that returns one count per participating archive. Give that count a name.',
  hint_2='Use those grouped rows as a table inside SELECT AVG(...). Compare each outer count to that single value in HAVING.' WHERE challenge_id=16;

UPDATE lessons SET title='Reconstruct the appeal window',
  concept='Date range + sort',
  lesson_text='ISO dates sort chronologically as text. BETWEEN includes both end dates.',
  example_sql='SELECT request_id FROM support_requests WHERE request_date BETWEEN ''2024-08-01'' AND ''2024-08-31''' WHERE lesson_id=17;

UPDATE challenges SET title='Mission 17: Reconstruct the appeal window',
  briefing='Miguel remembers the week of the appeal. The group narrows the date window.',
  objective='Return note_date and note_summary from September 2 through 5, 2024 inclusive. Sort by date then note ID.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["note_date", "note_summary"], "rows": [["2024-09-02", "Asked for a fair review for affected classmates."], ["2024-09-03", "Requested a clear document checklist."], ["2024-09-04", "Asked when a support review could finish."], ["2024-09-05", "Offered to help peers prepare forms."]], "ordered": true}',
  solution_sql='SELECT note_date,note_summary FROM case_notes WHERE note_date BETWEEN ''2024-09-02'' AND ''2024-09-05'' ORDER BY note_date,note_id',
  solution_explanation='ISO dates sort chronologically as text. BETWEEN includes both end dates.',
  hint_1='Look at the stored date format and identify both boundary days.',
  hint_2='BETWEEN includes both dates. Use the note ID after the date in ORDER BY to resolve ties.' WHERE challenge_id=17;

UPDATE lessons SET title='Connect the follow-up clues',
  concept='Joins, filters and aliases',
  lesson_text='Table aliases shorten qualified column references. Keep each note attached to its archive and registered identity.',
  example_sql='SELECT s.student_id AS id,p.program_code FROM students s JOIN programs p USING(program_id)' WHERE lesson_id=18;

UPDATE challenges SET title='Mission 18: Connect the follow-up clues',
  briefing='The group checks whose follow-up each dated note describes.',
  objective='For follow-up notes return registry_id, first_name, note_date and note_summary. Sort by date then note ID.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["registry_id", "first_name", "note_date", "note_summary"], "rows": [[22, "Nina", "2024-09-03", "Requested a clear document checklist."], [23, "Rico", "2024-09-04", "Asked when a support review could finish."], [21, "Eli", "2024-09-05", "Offered to help peers prepare forms."]], "ordered": true}',
  solution_sql='SELECT r.registry_id,r.first_name,n.note_date,n.note_summary FROM case_notes n JOIN archived_student_records a ON a.archive_id=n.archive_id JOIN student_registry r ON r.registry_id=a.registry_id WHERE n.note_type=''follow_up'' ORDER BY n.note_date,n.note_id',
  solution_explanation='Table aliases shorten qualified column references. Keep each note attached to its archive and registered identity.',
  hint_1='Trace a note to its archive, then from that archive to the registered first name.',
  hint_2='Filter note_type on the notes table. Keep the note ID available as a second sort key.' WHERE challenge_id=18;

UPDATE lessons SET title='Build an evidence summary',
  concept='Grouping with joined context',
  lesson_text='Count at the grain of one note. Joining another one-to-many table can accidentally multiply rows.',
  example_sql='SELECT s.program_id,COUNT(e.enrollment_id) AS entries FROM students s JOIN enrollments e USING(student_id) GROUP BY s.program_id' WHERE lesson_id=19;

UPDATE challenges SET title='Mission 19: Build an evidence summary',
  briefing='Miguel opens the folder while Jodi checks the kinds of notes filed under Eli’s ID.',
  objective='For registry ID 21, return note_type and total notes of each type.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["note_type", "total"], "rows": [["appeal", 1], ["follow_up", 1], ["resolution", 1]], "ordered": false}',
  solution_sql='SELECT n.note_type,COUNT(*) AS total FROM case_notes n JOIN archived_student_records a ON a.archive_id=n.archive_id WHERE a.registry_id=21 GROUP BY n.note_type',
  solution_explanation='Count at the grain of one note. Joining another one-to-many table can accidentally multiply rows.',
  hint_1='Which key selects Eli and which field divides his notes into categories?',
  hint_2='Filter to the registry ID before grouping by note_type. Count each matching note only once.' WHERE challenge_id=19;

UPDATE lessons SET title='Present the final case finding',
  concept='Integrative SELECT',
  lesson_text='An integrative SELECT answers one question using several clauses. Start with the registry row. Join archived_student_records on registry_id, then case_notes on archive_id. Use WHERE to keep the chosen student and note type. Select the four fields the reader needs, and sort by note date with note ID as a tie-breaker. This example returns Nina Soriano’s September 3 follow-up about a document checklist.',
  example_sql='SELECT r.first_name, r.last_name, n.note_date, n.note_summary
FROM student_registry r
JOIN archived_student_records a ON a.registry_id = r.registry_id
JOIN case_notes n ON n.archive_id = a.archive_id
WHERE r.registry_id = 22 AND n.note_type = ''follow_up''
ORDER BY n.note_date, n.note_id' WHERE lesson_id=20;

UPDATE challenges SET title='Mission 20: Present the final case finding',
  briefing='Liza asks for the final documented action before the friends open the envelope.',
  objective='For registry ID 21 return first_name, last_name, note_date and note_summary for resolution notes in date then note ID order.',
  starter_sql='SELECT ',
  expected_result_json='{"columns": ["first_name", "last_name", "note_date", "note_summary"], "rows": [["Eli", "Santos", "2024-09-08", "Shared a draft proposal for a peer support desk."]], "ordered": true}',
  solution_sql='SELECT r.first_name,r.last_name,n.note_date,n.note_summary FROM student_registry r JOIN archived_student_records a ON a.registry_id=r.registry_id JOIN case_notes n ON n.archive_id=a.archive_id WHERE r.registry_id=21 AND n.note_type=''resolution'' ORDER BY n.note_date,n.note_id',
  solution_explanation='Combine identity, document type and date. Check the projected fields against the evidence the reader needs.',
  hint_1='Build the named timeline first. Can you identify the archive key and the registry key on the way?',
  hint_2='Keep resolution notes for the requested identity. Return the four fields in the requested order, then sort by date and note ID.' WHERE challenge_id=20;
