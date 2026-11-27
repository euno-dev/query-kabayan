#!/usr/bin/env python3
"""Verify the previously disconnected current/archive practice groups share genuine FKs."""
from pathlib import Path
import sqlite3

DB = Path(__file__).resolve().parents[1] / 'flutter_app/assets/database/practice.sqlite'
with sqlite3.connect(DB) as db:
    db.execute('PRAGMA foreign_keys=ON')
    assert db.execute('PRAGMA foreign_keys').fetchone()[0] == 1
    assert db.execute('PRAGMA integrity_check').fetchone()[0] == 'ok'
    assert db.execute('PRAGMA foreign_key_check').fetchall() == []
    registry_count = db.execute('SELECT COUNT(*) FROM student_registry').fetchone()[0]
    current_join = db.execute('''SELECT COUNT(*) FROM students s
        JOIN student_registry r ON r.registry_id = s.registry_id''').fetchone()[0]
    archive_join = db.execute('''SELECT COUNT(*) FROM archived_student_records a
        JOIN student_registry r ON r.registry_id = a.registry_id''').fetchone()[0]
    assert (registry_count, current_join, archive_join) == (25,20,5)
    assert {r[2] for r in db.execute('PRAGMA foreign_key_list(students)')} >= {'student_registry', 'programs'}
    assert 'student_registry' in {r[2] for r in db.execute('PRAGMA foreign_key_list(archived_student_records)')}
    assert db.execute('SELECT COUNT(DISTINCT registry_id) FROM students').fetchone()[0] == 20
    assert db.execute('''SELECT COUNT(*) FROM students s JOIN archived_student_records a
        ON s.registry_id=a.registry_id''').fetchone()[0] == 0, 'Current and archive seed cohorts must not be falsely equated'
    try:
        db.execute('''INSERT INTO archived_student_records
            (archive_id, registry_id, first_name, last_name, school_year,
             enrollment_status, scholarship_review)
            VALUES(9999,9999,'Orphan','Test','2024-2025','withdrawn','none')''')
    except sqlite3.IntegrityError:
        pass
    else:
        raise AssertionError('Orphan archive unexpectedly accepted')
    db.rollback()
print('PASS: both student cohorts have enforced registry FKs; all rows join; orphan rejected; original distinct identities preserved.')
