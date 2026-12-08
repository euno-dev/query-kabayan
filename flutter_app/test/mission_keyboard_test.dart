import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:query_kabayan/api_service.dart';
import 'package:query_kabayan/audio_controller.dart';
import 'package:query_kabayan/models.dart';
import 'package:query_kabayan/screens/mission_screen.dart';
import 'package:query_kabayan/widgets/game_viewport.dart';

class _MissionData extends ApiService {
  String? submitted;
  bool returnWrongResult = false;
  @override
  Future<ExecuteResponse> execute(int challengeId, int playerId, String sql) async {
    submitted = sql;
    if (returnWrongResult) {
      final bundle = await getChallenge(challengeId, playerId);
      return ExecuteResponse(
        outcome: 'wrong_result',
        feedback: const FeedbackInfo(title: 'Wrong result', message: '', detail: ''),
        result: null,
        status: bundle.status,
        solution: null,
      );
    }
    throw ApiException('Test feedback');
  }
  @override
  Future<List<SchemaTable>> getSchema() async => [];
  @override
  Future<ChallengeBundle> getChallenge(int challengeId, int playerId) async =>
      const ChallengeBundle(
        challenge: Challenge(
          challengeId: 1,
          title: "Mission 01: Roster projection",
          briefing: "Cara needs a roster she can set beside the photograph.",
          objective: "Return first_name, last_name and city for every current student.",
          starterSql: "SELECT ",
          lessonTitle: "Mission 01: Roster projection",
          concept: "SELECT / FROM",
          lessonText: "A projection chooses which columns to return. Rows stay together as you pick fields.",
          exampleSql: "SELECT program_code FROM programs",

        ),
        status: ChallengeStatus(
          attemptsUsed: 0, attemptsRemaining: 5, maxAttempts: 5,
          hintsUsed: 0, maxHints: 2, isCompleted: false,
          solutionRevealed: false, score: 0, maxScore: 100,
        ),
        unlockedHints: [], scoreRule: 'Start at 100. -10 per wrong attempt, -15 per hint.',
      );
}

void main() {
  for (final keyboardOpen in [false, true]) {
    testWidgets('wrong results shake the workstation with keyboardOpen=$keyboardOpen', (tester) async {
      final api = _MissionData()..returnWrongResult = true;
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: GameViewport(child: MissionScreen(
        api: api, playerId: 1, challengeId: 1, missionNumber: 1, missionCount: 20,
        onNext: () {}, onExit: () {},
      )))));
      await tester.pumpAndSettle();
      if (keyboardOpen) {
        tester.view.viewInsets = FakeViewPadding(bottom: 292 * tester.view.devicePixelRatio);
        await tester.pumpAndSettle();
      }
      final shake = find.byKey(const ValueKey('workstation-feedback-shake'));
      double horizontalOffset() => tester.widget<Transform>(shake).transform.storage[12];
      expect(horizontalOffset(), 0);
      await tester.tap(find.text('Run query'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 27));
      expect(horizontalOffset().abs(), greaterThan(5));
      await tester.pumpAndSettle();
      expect(horizontalOffset().abs(), lessThan(0.01));
    });
  }

  testWidgets('a tall landscape keyboard leaves the live editor and actions reachable', (tester) async {
    final api = _MissionData();
    final oldMotion = GameAudio.instance.reducedMotion;
    GameAudio.instance.reducedMotion = true;
    addTearDown(() => GameAudio.instance.reducedMotion = oldMotion);
    addTearDown(tester.view.resetViewInsets);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(844, 390));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: GameViewport(child: MissionScreen(
      api: api, playerId: 1, challengeId: 1, missionNumber: 1, missionCount: 20,
      onNext: () {}, onExit: () {},
    )))));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    await tester.enterText(field, 'SELECT city');
    final state = tester.state<EditableTextState>(find.descendant(of: field, matching: find.byType(EditableText)));
    tester.view.viewInsets = FakeViewPadding(bottom: 292 * tester.view.devicePixelRatio);
    await tester.pumpAndSettle();
    expect(tester.state(find.descendant(of: field, matching: find.byType(EditableText))), same(state));
    expect(state.widget.focusNode.hasFocus, isTrue);
    expect(tester.getRect(field).bottom, lessThanOrEqualTo(98.1));
    expect(tester.getRect(field).height, greaterThan(60));
    expect(find.text('TITLE'), findsNothing);
    expect(find.text('Run query').hitTestable(), findsOneWidget);
    expect(find.text('Hide keyboard').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Hide keyboard'));
    await tester.pump();
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('TITLE'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, 'SELECT city');
    await tester.enterText(field, 'SELECT city FROM students');
    tester.view.viewInsets = FakeViewPadding(bottom: 292 * tester.view.devicePixelRatio);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run query'));
    await tester.pumpAndSettle();
    expect(api.submitted, 'SELECT city FROM students');
  });
}
