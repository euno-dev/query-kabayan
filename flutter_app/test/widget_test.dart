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
}
