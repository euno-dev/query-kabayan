-- Step 5: practice data. All records are fictional.
USE sql_game_practice;

INSERT INTO programs (program_id, program_code, program_name, department) VALUES
  (1, 'BSCS', 'Bachelor of Science in Computer Science', 'College of Computer Studies'),
  (2, 'BSIT', 'Bachelor of Science in Information Technology', 'College of Computer Studies'),
  (3, 'BSIS', 'Bachelor of Science in Information Systems', 'College of Computer Studies'),
  (4, 'BSBA', 'Bachelor of Science in Business Administration', 'College of Business');

-- Unified identities: IDs 1-20 current, 21-25 historical.
INSERT INTO student_registry (registry_id, first_name, last_name) VALUES
  (1, 'Maria', 'Santos'),
  (2, 'Juan', 'Dela Cruz'),
  (3, 'Angela', 'Reyes'),
  (4, 'Paolo', 'Garcia'),
  (5, 'Bea', 'Mendoza'),
  (6, 'Carlo', 'Bautista'),
  (7, 'Katrina', 'Villanueva'),
  (8, 'Miguel', 'Ramos'),
  (9, 'Sofia', 'Aquino'),
  (10, 'Rafael', 'Castillo'),
  (11, 'Isabel', 'Navarro'),
  (12, 'Jose', 'Pascual'),
  (13, 'Hannah', 'Soriano'),
  (14, 'Luis', 'Torres'),
  (15, 'Camille', 'Salazar'),
  (16, 'Daniel', 'Flores'),
  (17, 'Patricia', 'Lim'),
  (18, 'Andrei', 'Domingo'),
  (19, 'Nicole', 'Valdez'),
  (20, 'Gabriel', 'Cruz'),
  (21, 'Eli', 'Santos'),
  (22, 'Nina', 'Soriano'),
  (23, 'Rico', 'Salcedo'),
  (24, 'Lara', 'Mendoza'),
  (25, 'Paolo', 'Reyes');

INSERT INTO students (student_id, registry_id, first_name, last_name, program_id, year_level, city) VALUES
  (1, 1, 'Maria', 'Santos', 1, 3, 'Imus'),
  (2, 2, 'Juan', 'Dela Cruz', 1, 2, 'Bacoor'),
  (3, 3, 'Angela', 'Reyes', 2, 3, 'Kawit'),
  (4, 4, 'Paolo', 'Garcia', 1, 1, 'Silang'),
  (5, 5, 'Bea', 'Mendoza', 3, 3, 'Imus'),
  (6, 6, 'Carlo', 'Bautista', 2, 2, 'General Trias'),
  (7, 7, 'Katrina', 'Villanueva', 1, 3, 'Dasmarinas'),
  (8, 8, 'Miguel', 'Ramos', 4, 4, 'Bacoor'),
  (9, 9, 'Sofia', 'Aquino', 2, 1, 'Tagaytay'),
  (10, 10, 'Rafael', 'Castillo', 1, 2, 'Kawit'),
  (11, 11, 'Isabel', 'Navarro', 3, 4, 'Imus'),
  (12, 12, 'Jose', 'Pascual', 4, 3, 'Silang'),
  (13, 13, 'Hannah', 'Soriano', 2, 2, 'General Trias'),
  (14, 14, 'Luis', 'Torres', 1, 4, 'Dasmarinas'),
  (15, 15, 'Camille', 'Salazar', 3, 1, 'Bacoor'),
  (16, 16, 'Daniel', 'Flores', 2, 3, 'Tagaytay'),
  (17, 17, 'Patricia', 'Lim', 4, 2, 'Kawit'),
  (18, 18, 'Andrei', 'Domingo', 1, 1, 'Imus'),
  (19, 19, 'Nicole', 'Valdez', 3, 2, 'Silang'),
  (20, 20, 'Gabriel', 'Cruz', 2, 4, 'General Trias');

INSERT INTO subjects (subject_id, subject_code, subject_name, units) VALUES
  (1, 'CS101', 'Introduction to Programming', 3),
  (2, 'CS102', 'Data Structures', 3),
  (3, 'IM101', 'Information Management', 3),
  (4, 'MATH101', 'Discrete Mathematics', 3),
  (5, 'FIL101', 'Komunikasyon sa Akademikong Filipino', 3),
  (6, 'PE101', 'Physical Fitness', 2);

INSERT INTO enrollments (enrollment_id, student_id, subject_id, semester, school_year, status) VALUES
  (1, 1, 2, '1st', '2026-2027', 'enrolled'),
  (2, 1, 3, '1st', '2026-2027', 'enrolled'),
  (3, 1, 6, '1st', '2026-2027', 'enrolled'),
  (4, 2, 3, '1st', '2026-2027', 'enrolled'),
  (5, 2, 5, '1st', '2026-2027', 'enrolled'),
  (6, 3, 1, '1st', '2026-2027', 'enrolled'),
  (7, 3, 4, '1st', '2026-2027', 'dropped'),
  (8, 4, 3, '1st', '2026-2027', 'enrolled'),
  (9, 4, 5, '1st', '2026-2027', 'enrolled'),
  (10, 5, 2, '1st', '2026-2027', 'enrolled'),
  (11, 5, 5, '1st', '2026-2027', 'enrolled'),
  (12, 5, 6, '1st', '2026-2027', 'enrolled'),
  (13, 6, 1, '1st', '2026-2027', 'enrolled'),
  (14, 7, 2, '1st', '2026-2027', 'dropped'),
  (15, 7, 3, '1st', '2026-2027', 'enrolled'),
  (16, 7, 6, '1st', '2026-2027', 'enrolled'),
  (17, 8, 3, '1st', '2026-2027', 'enrolled'),
  (18, 8, 5, '1st', '2026-2027', 'enrolled'),
  (19, 9, 1, '1st', '2026-2027', 'enrolled'),
  (20, 9, 4, '1st', '2026-2027', 'enrolled'),
  (21, 10, 3, '1st', '2026-2027', 'dropped'),
  (22, 10, 5, '1st', '2026-2027', 'enrolled'),
  (23, 11, 2, '1st', '2026-2027', 'enrolled'),
  (24, 11, 5, '1st', '2026-2027', 'enrolled'),
  (25, 11, 6, '1st', '2026-2027', 'enrolled'),
  (26, 12, 1, '1st', '2026-2027', 'enrolled'),
  (27, 13, 2, '1st', '2026-2027', 'enrolled'),
  (28, 13, 3, '1st', '2026-2027', 'dropped'),
  (29, 13, 6, '1st', '2026-2027', 'enrolled'),
  (30, 14, 3, '1st', '2026-2027', 'enrolled'),
  (31, 14, 5, '1st', '2026-2027', 'enrolled'),
  (32, 15, 1, '1st', '2026-2027', 'enrolled'),
  (33, 15, 4, '1st', '2026-2027', 'enrolled'),
  (34, 16, 3, '1st', '2026-2027', 'enrolled'),
  (35, 16, 5, '1st', '2026-2027', 'dropped'),
  (36, 17, 2, '1st', '2026-2027', 'enrolled'),
  (37, 17, 5, '1st', '2026-2027', 'enrolled'),
  (38, 17, 6, '1st', '2026-2027', 'enrolled'),
  (39, 18, 1, '1st', '2026-2027', 'enrolled'),
  (40, 19, 2, '1st', '2026-2027', 'enrolled'),
  (41, 19, 3, '1st', '2026-2027', 'enrolled'),
  (42, 19, 6, '1st', '2026-2027', 'dropped'),
  (43, 20, 3, '1st', '2026-2027', 'enrolled'),
  (44, 20, 5, '1st', '2026-2027', 'enrolled');

-- Fictional archival entries used by Chapters 2 and 3.
-- Eli's private letter is a story artifact, NOT a database row.
INSERT INTO archived_student_records
  (archive_id, registry_id, first_name, last_name, school_year, enrollment_status, scholarship_review) VALUES
  (101, 21, 'Eli', 'Santos', '2024-2025', 'withdrawn', 'pending'),
  (102, 22, 'Nina', 'Soriano', '2024-2025', 'withdrawn', 'denied'),
  (103, 23, 'Rico', 'Salcedo', '2024-2025', 'withdrawn', 'pending'),
  (104, 24, 'Lara', 'Mendoza', '2024-2025', 'enrolled', 'approved'),
  (105, 25, 'Paolo', 'Reyes', '2024-2025', 'graduated', 'none');

-- Teaching-only support and follow-up data. Historical status alone is not proof of misconduct.
INSERT INTO support_requests (request_id, archive_id, request_date, request_type, request_status, note_code) VALUES
  (201,101,'2024-08-08','scholarship','pending','tuition_review'),
  (202,102,'2024-08-09','scholarship','closed','documents_check'),
  (203,103,'2024-08-10','scholarship','pending','review_queue'),
  (204,101,'2024-08-15','tutoring','approved','study_circle'),
  (205,104,'2024-08-17','tutoring','approved','peer_support'),
  (206,102,'2024-08-22','emergency','closed','transport_aid'),
  (207,103,'2024-08-25','tutoring','approved','lab_access'),
  (208,101,'2024-09-01','emergency','pending','referral');

INSERT INTO case_notes (note_id, archive_id, note_date, note_type, note_summary) VALUES
  (301,101,'2024-09-02','appeal','Asked for a fair review for affected classmates.'),
  (302,102,'2024-09-03','follow_up','Requested a clear document checklist.'),
  (303,103,'2024-09-04','follow_up','Asked when a support review could finish.'),
  (304,101,'2024-09-05','follow_up','Offered to help peers prepare forms.'),
  (305,104,'2024-09-06','resolution','Confirmed tutoring hours were arranged.'),
  (306,101,'2024-09-08','resolution','Shared a draft proposal for a peer support desk.');

-- Teaching-only support and follow-up data. Historical status alone is not proof of misconduct.
INSERT INTO support_requests (request_id, archive_id, request_date, request_type, request_status, note_code) VALUES
  (201,101,'2024-08-08','scholarship','pending','tuition_review'),
  (202,102,'2024-08-09','scholarship','closed','documents_check'),
  (203,103,'2024-08-10','scholarship','pending','review_queue'),
  (204,101,'2024-08-15','tutoring','approved','study_circle'),
  (205,104,'2024-08-17','tutoring','approved','peer_support'),
  (206,102,'2024-08-22','emergency','closed','transport_aid'),
  (207,103,'2024-08-25','tutoring','approved','lab_access'),
  (208,101,'2024-09-01','emergency','pending','referral');

INSERT INTO case_notes (note_id, archive_id, note_date, note_type, note_summary) VALUES
  (301,101,'2024-09-02','appeal','Asked for a fair review for affected classmates.'),
  (302,102,'2024-09-03','follow_up','Requested a clear document checklist.'),
  (303,103,'2024-09-04','follow_up','Asked when a support review could finish.'),
  (304,101,'2024-09-05','follow_up','Offered to help peers prepare forms.'),
  (305,104,'2024-09-06','resolution','Confirmed tutoring hours were arranged.'),
  (306,101,'2024-09-08','resolution','Shared a draft proposal for a peer support desk.');
