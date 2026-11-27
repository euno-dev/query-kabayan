-- Step 3: practice database schema (fictional records learners query).
USE sql_game_practice;

-- Safe to re-run: rebuilds every table below. Run 04_seed_practice.sql again afterwards.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS case_notes, support_requests, enrollments, archived_student_records, subjects, students, student_registry, programs;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE programs (
  program_id   INT UNSIGNED NOT NULL,
  program_code VARCHAR(10)  NOT NULL,
  program_name VARCHAR(100) NOT NULL,
  department   VARCHAR(80)  NOT NULL,
  PRIMARY KEY (program_id),
  UNIQUE KEY uq_programs_code (program_code)
) ENGINE=InnoDB;

-- Stable identity shared by current roster and archive history.
CREATE TABLE student_registry (
  registry_id INT UNSIGNED NOT NULL PRIMARY KEY,
  first_name VARCHAR(40) NOT NULL,
  last_name VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE students (
  student_id INT UNSIGNED     NOT NULL,
  registry_id INT UNSIGNED NOT NULL,
  first_name VARCHAR(40)      NOT NULL,
  last_name  VARCHAR(40)      NOT NULL,
  program_id INT UNSIGNED     NOT NULL,
  year_level TINYINT UNSIGNED NOT NULL,
  city       VARCHAR(60)      NOT NULL,
  PRIMARY KEY (student_id),
  UNIQUE KEY uq_students_registry (registry_id),
  CONSTRAINT fk_students_registry FOREIGN KEY (registry_id) REFERENCES student_registry(registry_id),
  KEY idx_students_program (program_id),
  CONSTRAINT fk_students_program FOREIGN KEY (program_id) REFERENCES programs (program_id)
) ENGINE=InnoDB;

CREATE TABLE subjects (
  subject_id   INT UNSIGNED     NOT NULL,
  subject_code VARCHAR(10)      NOT NULL,
  subject_name VARCHAR(100)     NOT NULL,
  units        TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (subject_id),
  UNIQUE KEY uq_subjects_code (subject_code)
) ENGINE=InnoDB;

CREATE TABLE enrollments (
  enrollment_id INT UNSIGNED NOT NULL,
  student_id    INT UNSIGNED NOT NULL,
  subject_id    INT UNSIGNED NOT NULL,
  semester      ENUM('1st','2nd') NOT NULL,
  school_year   VARCHAR(9)   NOT NULL,
  status        ENUM('enrolled','dropped','completed') NOT NULL,
  PRIMARY KEY (enrollment_id),
  UNIQUE KEY uq_enrollment (student_id, subject_id, semester, school_year),
  KEY idx_enrollments_subject (subject_id),
  CONSTRAINT fk_enroll_student FOREIGN KEY (student_id) REFERENCES students (student_id),
  CONSTRAINT fk_enroll_subject FOREIGN KEY (subject_id) REFERENCES subjects (subject_id)
) ENGINE=InnoDB;

-- Fictional historical case-file data. Separate from the current student roster.
-- A historical withdrawal is not proof of misconduct or the cause of anyone's death.
CREATE TABLE archived_student_records (
  archive_id INT UNSIGNED NOT NULL PRIMARY KEY,
  registry_id INT UNSIGNED NOT NULL,
  first_name VARCHAR(40) NOT NULL,
  last_name VARCHAR(40) NOT NULL,
  school_year VARCHAR(9) NOT NULL,
  enrollment_status ENUM('enrolled','withdrawn','graduated') NOT NULL,
  scholarship_review ENUM('none','pending','approved','denied') NOT NULL,
  KEY idx_archive_registry (registry_id),
  CONSTRAINT fk_archive_registry FOREIGN KEY (registry_id) REFERENCES student_registry(registry_id),
  KEY idx_archive_status (enrollment_status),
  KEY idx_archive_surname (last_name)
) ENGINE=InnoDB;

-- Support requests and administrative case notes are fictional teaching data.
-- They document requests and follow-ups, not private correspondence or medical facts.
CREATE TABLE support_requests (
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
CREATE TABLE case_notes (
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
CREATE TABLE support_requests (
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
CREATE TABLE case_notes (
  note_id INT UNSIGNED NOT NULL PRIMARY KEY,
  archive_id INT UNSIGNED NOT NULL,
  note_date DATE NOT NULL,
  note_type ENUM('appeal','follow_up','resolution') NOT NULL,
  note_summary VARCHAR(160) NOT NULL,
  KEY idx_note_archive (archive_id),
  CONSTRAINT fk_notes_archive FOREIGN KEY (archive_id) REFERENCES archived_student_records (archive_id)
) ENGINE=InnoDB;
