import 'package:flutter_test/flutter_test.dart';
import 'package:query_kabayan/models.dart';

void main() {
  test('ExecuteResponse parses a wrong_result reply with rows', () {
    final res = ExecuteResponse.fromJson({
      'outcome': 'wrong_result',
      'feedback': {'title': 'Different columns', 'message': 'Check columns', 'detail': ''},
      'result': {
        'columns': ['first_name'],
        'rows': [
          ['Maria'],
          ['Juan']
        ],
        'rowCount': 2,
        'truncated': false,
      },
      'status': {
        'attemptsUsed': 1,
        'attemptsRemaining': 4,
        'maxAttempts': 5,
        'hintsUsed': 0,
        'maxHints': 2,
        'isCompleted': false,
        'solutionRevealed': false,
        'score': 0,
        'maxScore': 100,
      },
      'solution': null,
    });
    expect(res.outcome, 'wrong_result');
    expect(res.result!.rows.length, 2);
    expect(res.status.attemptsRemaining, 4);
    expect(res.solution, isNull);
  });
}
