import 'package:flutter_test/flutter_test.dart';
import 'package:query_kabayan/offline_sql_safety.dart';

void main() {
  test('regular learner SELECT is accepted', () {
    expect(validateLearnerSql('SELECT first_name FROM students;').ok, isTrue);
    expect(validateLearnerSql('SELECT first_name FROM students;').sql,
        'SELECT first_name FROM students');
    expect(validateLearnerSql("SELECT last_name FROM students WHERE city = 'Imus'").ok,
        isTrue);
  });

  test('SQL injection and writes are rejected without consuming an attempt', () {
    for (final sql in [
      'DROP TABLE students',
      'SELECT * FROM students; DELETE FROM students;',
      'SELECT * FROM students -- comment',
      'SELECT * FROM students /* hidden */',
      'SELECT * FROM sqlite_master',
      'SELECT load_extension("lib")',
      'SELECT randomblob(1000000000)',
      'WITH RECURSIVE seq(x) AS (SELECT 1) SELECT x FROM seq',
      'PRAGMA writable_schema = 1',
      'SELECT * FROM students UNION SELECT * FROM sql_game_app.players',
    ]) {
      expect(validateLearnerSql(sql).ok, isFalse, reason: sql);
    }
  });

  test('strings are not mistaken for SQL injection', () {
    expect(validateLearnerSql("SELECT city FROM students WHERE city = 'DROP'").ok, isTrue);
    expect(validateLearnerSql("SELECT city FROM students WHERE city = 'semi;colon'").ok, isTrue);
  });

  test('curly quotes, empty and overlong queries are rejected', () {
    expect(validateLearnerSql('').ok, isFalse);
    expect(validateLearnerSql('SELECT * FROM students WHERE city = ‘Imus’').ok, isFalse);
    expect(validateLearnerSql('SELECT ${List.filled(1020, 'x').join()}').ok, isFalse);
  });
}
