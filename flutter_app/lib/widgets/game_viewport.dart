import 'package:flutter/material.dart';

/// One 1280 × 720 logical-pixel stage. FittedBox preserves the art and touch
/// geometry on mobile, tablet and desktop without stretching or clipping.
/// Widescreen displays letterbox; Android orientation is configured separately.
class GameViewport extends StatelessWidget {
  const GameViewport({super.key, required this.child});
  static const double logicalWidth = 1280;
  static const double logicalHeight = 720;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => bounds.maxHeight > bounds.maxWidth
      ? const ColoredBox(color: Color(0xFF101327), child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.screen_rotation, size: 54, color: Color(0xFFF3C978)),
            SizedBox(height: 12),
            Text('ROTATE TO LANDSCAPE', style: TextStyle(
              color: Color(0xFFF3C978), fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Query, Kabayan! is designed for a 16:9 game screen.',
              textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFF4E9D6))),
          ]),
        ))
      : ColoredBox(
      color: const Color(0xFF101327),
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.center,
          child: SizedBox(
            width: logicalWidth,
            height: logicalHeight,
            child: ClipRect(child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
              child: child,
            )),
          ),
        ),
      ),
    ),
  );
}
