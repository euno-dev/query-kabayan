import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:query_kabayan/widgets/game_viewport.dart';

/// This replaces Flutter's generated counter-app test (which refers to MyApp).
/// The educational game uses QueryKabayanApp / GameViewport, not MyApp.
void main() {
  testWidgets('game viewport hosts a landscape stage', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: GameViewport(child: Text('DAVSU'))),
    ));
    expect(find.text('DAVSU'), findsOneWidget);
  });

  testWidgets('SQL draft survives keyboard insets and rotation', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetViewInsets);
    await tester.binding.setSurfaceSize(const Size(844, 390));
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: GameViewport(child: TextField())),
    ));
    final field = find.byType(TextField);
    await tester.enterText(field, 'SELECT city FROM students');
    tester.view.viewInsets = FakeViewPadding(bottom: 130 * tester.view.devicePixelRatio);
    await tester.pumpAndSettle();
    expect(find.text('SELECT city FROM students'), findsOneWidget);
    tester.view.resetViewInsets();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpAndSettle();
    expect(find.text('ROTATE TO LANDSCAPE'), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(844, 390));
    await tester.pumpAndSettle();
    expect(find.text('SELECT city FROM students'), findsOneWidget);
  });
}
