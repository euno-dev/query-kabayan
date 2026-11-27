import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/widgets/game_viewport.dart';

void main() {
  testWidgets('fills a 1920 × 1080 window', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const stage = Key('stage');
    await tester.pumpWidget(const MaterialApp(
      home: GameViewport(child: SizedBox.expand(key: stage)),
    ));
    expect(tester.getRect(find.byKey(stage)),
        const Rect.fromLTWH(0, 0, 1920, 1080));
  });
}
