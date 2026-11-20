// Optional REAL CLIENT/API smoke test. Requires running backend and seeded MySQL.
// WARNING: plays all twenty missions as guest 1 and changes saved progress.
// 1. Run database/05_reset_demo.sql as admin BEFORE this test.
// 2. From flutter_app/: dart run tool/api_check.dart
// 3. Run 05_reset_demo.sql again before demonstrating the story.
import 'dart:convert';
import 'dart:io';

import 'package:query_kabayan/api_service.dart';

int fails = 0;
int passes = 0;
void check(String label, bool ok, [String detail = '']) {
  print('${ok ? 'PASS' : 'FAIL'}  $label${ok ? '' : '   <-- $detail'}');
  if (ok) { passes++; } else { fails++; }
}

Future<void> main(List<String> args) async {
  final api = ApiService();
  if (args.isNotEmpty && args.first == 'health') {
    print('health=${(await api.health()).name}');
    return;
  }
  final health = await api.health();
  check('API health', health == ServerHealth.ok);
  if (health != ServerHealth.ok) throw StateError('server and MySQL not ready');
  final before = await api.getProgress(1);
  if (before != null && before.challenges.isNotEmpty) {
    print('STOPPED: guest player already has saved progress. Run database/05_reset_demo.sql first.');
    throw StateError('progress exists');
  }

  // Reference SQL is in the project tools folder, not embedded in Flutter game assets.
  final reference = (jsonDecode(File('../tools/campaign_reference.json').readAsStringSync()) as List)
    .cast<Map<String, dynamic>>();
  check('reference contains 20 missions', reference.length == 20);
  await api.saveProfile(1, 'Jodi', 'girl');
  final p = await api.getProgress(1);
  check('fixed profile name', p != null && p.displayName == 'Jodi' && p.avatarChoice == 'girl');
  final course = await api.getCourse();
  check('20 missions in narrative order', course.length == 20 &&
    course.asMap().entries.every((e) => e.value.challengeId == e.key + 1));
  final schema = await api.getSchema();
  check('practice schema contains new tables',
    ['students', 'archived_student_records', 'support_requests', 'case_notes'].every((n) => schema.any((t) => t.name == n)));

  var r = await api.execute(1, 1, 'DROP TABLE students');
  check('destructive SQL rejected without attempt', r.outcome == 'rejected' && r.status.attemptsUsed == 0);
  r = await api.execute(1, 1, 'SELECT * FROM students');
  check('valid SQL with wrong columns', r.outcome == 'wrong_result' && r.result != null);
  final h = await api.useHint(1, 1);
  check('hint unlocked', h.hintText.isNotEmpty && h.status.hintsUsed == 1);
  r = await api.execute(1, 1, reference[0]['solution'] as String);
  check('first mission correct', r.outcome == 'correct' && r.status.isCompleted);
  r = await api.execute(2, 1, "SELECT first_name FROM students WHERE city = \u2018Imus\u2019");
  check('curly quotes rejected without attempt', r.outcome == 'rejected' && r.status.attemptsUsed == 0);

  for (var id = 2; id <= 20; id++) {
    final sql = reference[id - 1]['solution'] as String;
    final result = await api.execute(id, 1, sql);
    check('mission $id executes and grades correctly',
      result.outcome == 'correct' && result.status.isCompleted,
      'outcome=${result.outcome}, feedback=${result.feedback.message}');
  }
  final complete = await api.getProgress(1);
  check('all 20 missions persisted', complete != null && complete.challenges.where((c) => c.isCompleted).length == 20);
  print('\n$passes passed, $fails failed');
  if (fails != 0) throw StateError('API verification failures');
}
