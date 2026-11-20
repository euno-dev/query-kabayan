// Plain data classes that mirror the JSON returned by the backend.

int _int(dynamic v) => (v as num).toInt();

class ChallengeStatus {
  const ChallengeStatus({
    required this.attemptsUsed,
    required this.attemptsRemaining,
    required this.maxAttempts,
    required this.hintsUsed,
    required this.maxHints,
    required this.isCompleted,
    required this.solutionRevealed,
    required this.score,
    required this.maxScore,
  });

  final int attemptsUsed;
  final int attemptsRemaining;
  final int maxAttempts;
  final int hintsUsed;
  final int maxHints;
  final bool isCompleted;
  final bool solutionRevealed;
  final int score;
  final int maxScore;

  factory ChallengeStatus.fromJson(Map<String, dynamic> j) => ChallengeStatus(
        attemptsUsed: _int(j['attemptsUsed']),
        attemptsRemaining: _int(j['attemptsRemaining']),
        maxAttempts: _int(j['maxAttempts']),
        hintsUsed: _int(j['hintsUsed']),
        maxHints: _int(j['maxHints']),
        isCompleted: j['isCompleted'] == true,
        solutionRevealed: j['solutionRevealed'] == true,
        score: _int(j['score']),
        maxScore: _int(j['maxScore']),
      );
}

class Challenge {
  const Challenge({
    required this.challengeId,
    required this.title,
    required this.briefing,
    required this.objective,
    required this.starterSql,
    required this.lessonTitle,
    required this.concept,
    required this.lessonText,
    required this.exampleSql,
  });

  final int challengeId;
  final String title;
  final String briefing;
  final String objective;
  final String starterSql;
  final String lessonTitle;
  final String concept;
  final String lessonText;
  final String exampleSql;

  factory Challenge.fromJson(Map<String, dynamic> j) => Challenge(
        challengeId: _int(j['challengeId']),
        title: j['title'] as String,
        briefing: j['briefing'] as String,
        objective: j['objective'] as String,
        starterSql: j['starterSql'] as String,
        lessonTitle: j['lessonTitle'] as String,
        concept: j['concept'] as String,
        lessonText: j['lessonText'] as String,
        exampleSql: j['exampleSql'] as String,
      );
}

class ChallengeBundle {
  const ChallengeBundle({
    required this.challenge,
    required this.status,
    required this.unlockedHints,
    required this.scoreRule,
  });

  final Challenge challenge;
  final ChallengeStatus status;
  final List<String> unlockedHints;
  final String scoreRule;

  factory ChallengeBundle.fromJson(Map<String, dynamic> j) => ChallengeBundle(
        challenge: Challenge.fromJson(j['challenge'] as Map<String, dynamic>),
        status: ChallengeStatus.fromJson(j['status'] as Map<String, dynamic>),
        unlockedHints: (j['unlockedHints'] as List).map((e) => e as String).toList(),
        scoreRule: j['scoreRule'] as String,
      );
}

class HintResponse {
  const HintResponse({required this.hintText, required this.status});
  final String hintText;
  final ChallengeStatus status;

  factory HintResponse.fromJson(Map<String, dynamic> j) => HintResponse(
        hintText: j['hintText'] as String,
        status: ChallengeStatus.fromJson(j['status'] as Map<String, dynamic>),
      );
}

class QueryResult {
  const QueryResult({required this.columns, required this.rows, required this.rowCount, required this.truncated});
  final List<String> columns;
  final List<List<dynamic>> rows;
  final int rowCount;
  final bool truncated;

  factory QueryResult.fromJson(Map<String, dynamic> j) => QueryResult(
        columns: (j['columns'] as List).map((e) => e.toString()).toList(),
        rows: (j['rows'] as List).map((r) => List<dynamic>.from(r as List)).toList(),
        rowCount: _int(j['rowCount']),
        truncated: j['truncated'] == true,
      );
}

class FeedbackInfo {
  const FeedbackInfo({required this.title, required this.message, required this.detail});
  final String title;
  final String message;
  final String detail;

  factory FeedbackInfo.fromJson(Map<String, dynamic> j) => FeedbackInfo(
        title: j['title'] as String,
        message: j['message'] as String,
        detail: (j['detail'] ?? '') as String,
      );
}

class Solution {
  const Solution({required this.sql, required this.explanation});
  final String sql;
  final String explanation;

  factory Solution.fromJson(Map<String, dynamic> j) =>
      Solution(sql: j['sql'] as String, explanation: j['explanation'] as String);
}

/// outcome is one of: correct, wrong_result, sql_error, rejected
class ExecuteResponse {
  const ExecuteResponse({
    required this.outcome,
    required this.feedback,
    required this.result,
    required this.status,
    required this.solution,
  });

  final String outcome;
  final FeedbackInfo feedback;
  final QueryResult? result;
  final ChallengeStatus status;
  final Solution? solution;

  factory ExecuteResponse.fromJson(Map<String, dynamic> j) => ExecuteResponse(
        outcome: j['outcome'] as String,
        feedback: FeedbackInfo.fromJson(j['feedback'] as Map<String, dynamic>),
        result: j['result'] == null ? null : QueryResult.fromJson(j['result'] as Map<String, dynamic>),
        status: ChallengeStatus.fromJson(j['status'] as Map<String, dynamic>),
        solution: j['solution'] == null ? null : Solution.fromJson(j['solution'] as Map<String, dynamic>),
      );
}

class CourseChallenge {
  const CourseChallenge({required this.challengeId, required this.title, required this.concept});
  final int challengeId;
  final String title;
  final String concept;
}

class SchemaColumn {
  const SchemaColumn({required this.name, required this.type, required this.isPrimaryKey, required this.references});
  final String name;
  final String type;
  final bool isPrimaryKey;
  final String? references;
}

class SchemaTable {
  const SchemaTable({required this.name, required this.columns});
  final String name;
  final List<SchemaColumn> columns;
}

class ChallengeProgress {
  const ChallengeProgress({required this.challengeId, required this.isCompleted, required this.solutionRevealed, required this.score});
  final int challengeId;
  final bool isCompleted;
  final bool solutionRevealed;
  final int score;
}

class Progress {
  const Progress({required this.displayName, required this.avatarChoice, required this.challenges});
  final String displayName;
  final String avatarChoice;
  final List<ChallengeProgress> challenges;

  int get totalScore => challenges.fold(0, (sum, c) => sum + c.score);
  bool isDone(int challengeId) => challenges.any((c) => c.challengeId == challengeId && c.isCompleted);
}
