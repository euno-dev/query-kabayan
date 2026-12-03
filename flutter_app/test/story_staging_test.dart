import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:query_kabayan/screens/story_screen.dart';
import 'package:query_kabayan/story_data.dart';
import 'package:query_kabayan/widgets/staged_portrait.dart';

void main() {
  testWidgets('story settings can cancel or return to the title', (tester) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var returnsToTitle = 0;
    await tester.pumpWidget(MaterialApp(
      home: StoryScreen(
        playerName: 'Gabo',
        avatar: 'boy',
        onDone: () {},
        onReturnToTitle: () => returnsToTitle++,
      ),
    ));

    await tester.tap(find.byTooltip('Story options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final backToTitle = find.text('Back to Title');
    await tester.ensureVisible(backToTitle);
    await tester.tap(backToTitle);
    await tester.pumpAndSettle();
    expect(find.text('Return to the title screen?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(returnsToTitle, 0);
    expect(find.text('Sounds & comfort'), findsOneWidget);

    await tester.tap(backToTitle);
    await tester.pumpAndSettle();
    final confirmation = find.byType(AlertDialog);
    await tester.tap(find.descendant(of: confirmation, matching: backToTitle));
    await tester.pumpAndSettle();
    expect(returnsToTitle, 1);
    expect(find.text('Sounds & comfort'), findsNothing);
  });

  testWidgets('narration reaches the bottom while keeping its top aligned with speech',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: StoryScreen(playerName: 'Gabo', avatar: 'boy', onDone: () {}),
    ));

    final panel = find.byKey(const ValueKey('story-text-panel'));
    final narration = tester.getRect(panel);
    await tester.tapAt(const Offset(40, 40));
    await tester.pump();
    await tester.tapAt(const Offset(40, 40));
    await tester.pump();

    final speech = tester.getRect(panel);
    expect(narration.height, 232);
    expect(speech.top, narration.top);
    expect(narration.bottom, 720);
    expect(speech.bottom, narration.bottom - 24);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Eli’s letter uses full-screen scene artwork on each letter beat',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: StoryScreen(
        playerName: 'Gabo', avatar: 'boy', chapter: 20, onDone: () {},
      ),
    ));
    final beats = storyBeats[20]!;
    final lastLetter = beats.lastIndexWhere((beat) => beat.who == 'e');
    for (var i = 0; i <= lastLetter; i++) {
      if (beats[i].who == 'e') {
        final art = find.byWidgetPredicate((widget) {
          final image = widget is Image ? widget.image : null;
          return image is AssetImage && image.assetName.endsWith('/eli_reflection.png');
        });
        expect(art, findsOneWidget);
        expect(tester.getSize(art), const Size(1280, 720));
        expect(find.byType(StagedPortrait), findsNothing);
      }
      await tester.tapAt(const Offset(40, 40));
      await tester.pump();
      await tester.tapAt(const Offset(40, 40));
      await tester.pump();
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the Chapter 17 library pairings use the authored illustrations',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: StoryScreen(
        playerName: 'Gabo', avatar: 'boy', chapter: 17, onDone: () {},
      ),
    ));

    const expected = {
      0: 'archive_ledger_refined',
      6: 'library_folder_open',
      7: 'library_dates',
      8: 'archive_ledger_refined',
    };
    for (var index = 0; index <= 8; index++) {
      final asset = expected[index];
      if (asset != null) {
        final art = find.byWidgetPredicate((widget) {
          final image = widget is Image ? widget.image : null;
          return image is AssetImage && image.assetName.endsWith('/$asset.png');
        });
        expect(art, findsOneWidget);
        expect(tester.getSize(art), const Size(1280, 720));
        expect(find.byType(StagedPortrait), findsNothing);
      }
      if (index == 8) break;
      for (var tap = 0; tap < 2; tap++) {
        await tester.tapAt(const Offset(40, 40));
        await tester.pump();
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the first-year visitor and both perspectives share the same scene',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final beats = storyBeats[20]!;
    final visitor = beats.indexWhere((beat) => beat.who == 'v');
    final scene = find.byWidgetPredicate((widget) {
      final image = widget is Image ? widget.image : null;
      return image is AssetImage &&
          image.assetName.endsWith('/first_visitor_refined.png');
    });

    for (final avatar in ['boy', 'girl']) {
      await tester.pumpWidget(MaterialApp(
        home: StoryScreen(
          playerName: avatar == 'boy' ? 'Gabo' : 'Jodi',
          avatar: avatar,
          chapter: 20,
          onDone: () {},
        ),
      ));
      for (var i = 0; i <= visitor + 1; i++) {
        if (i >= visitor - 1) {
          expect(scene, findsOneWidget);
          expect(tester.getSize(scene), const Size(1280, 720));
          expect(find.byType(StagedPortrait), findsNothing);
        }
        if (beats[i].chatSender == null) {
          await tester.tapAt(const Offset(40, 40));
          await tester.pump();
        }
        if (beats[i].choices.isNotEmpty) {
          await tester.tap(find.text('▸ ${beats[i].choices.first.label}'));
          await tester.pump();
        }
        await tester.tapAt(const Offset(40, 40));
        await tester.pump();
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  for (final (chapter, beat, illustration) in [
    (8, 6, 'admin_queue'),
    (14, 2, 'roster_lab'),
  ]) {
    testWidgets('chapter $chapter stages the full exchange without an inset',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        home: StoryScreen(
          playerName: 'Gabo', avatar: 'boy', chapter: chapter, onDone: () {},
        ),
      ));
      for (var i = 0; i < beat * 2; i++) {
        await tester.tapAt(const Offset(40, 40));
        await tester.pump();
      }
      final portraits = tester.widgetList<StagedPortrait>(find.byType(StagedPortrait));
      expect(portraits.singleWhere((portrait) => portrait.active).character, 'gabo');
      expect(find.byWidgetPredicate((widget) {
        final image = widget is Image ? widget.image : null;
        return image is AssetImage && image.assetName.endsWith('/$illustration.png');
      }), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('solemn dialogue gives the speaker and listeners worried poses',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: StoryScreen(
        playerName: 'Gabo', avatar: 'boy', chapter: 16, onDone: () {},
      ),
    ));

    final portraits = find.byType(StagedPortrait);
    expect(portraits, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      await tester.tapAt(const Offset(40, 40));
      await tester.pump();
    }
    final cast = tester.widgetList<StagedPortrait>(portraits).toList();
    expect(cast.map((p) => p.expression), everyElement('worried'));
    expect(cast.singleWhere((p) => p.active).character, 'miguel_santos');
    expect(cast.singleWhere((p) => !p.active).expression, 'worried');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the opening photo exchange stages both speakers at full size',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      home: StoryScreen(playerName: 'Gabo', avatar: 'boy', onDone: () {}),
    ));

    expect(find.byType(StagedPortrait), findsNothing);
    for (var i = 0; i < 3; i++) {
      await tester.tapAt(const Offset(40, 40));
      await tester.pump();
      await tester.tapAt(const Offset(40, 40));
      await tester.pump();
    }

    final portraits = find.byType(StagedPortrait);
    expect(tester.widgetList<StagedPortrait>(portraits).map((p) => p.character),
        unorderedEquals(['miguel_santos', 'jodi']));
    expect(tester.widgetList<StagedPortrait>(portraits).map((p) => p.side),
        unorderedEquals(StageSide.values));
    for (final element in portraits.evaluate()) {
      expect(tester.getSize(find.byWidget(element.widget)).width,
          greaterThan(300));
    }

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
