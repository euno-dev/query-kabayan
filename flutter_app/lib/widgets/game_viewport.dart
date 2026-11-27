import 'package:flutter/material.dart';

import '../theme.dart';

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
    builder: (context, bounds) {
      final portrait = bounds.maxHeight > bounds.maxWidth;
      return Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: portrait,
            child: TickerMode(
              enabled: !portrait,
              child: ColoredBox(
                color: AppColors.editorBg,
                child: SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: logicalWidth,
                      height: View.of(context).viewInsets.bottom > 0 && !portrait
                          ? (logicalWidth * bounds.maxHeight / bounds.maxWidth).clamp(120.0, logicalHeight).toDouble()
                          : logicalHeight,
                      child: ClipRect(
                        child: MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(textScaler: TextScaler.noScaling),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (portrait)
            const ColoredBox(
              color: AppColors.editorBg,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.screen_rotation,
                      size: 54,
                      color: AppColors.seafoam,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'ROTATE TO LANDSCAPE',
                      style: TextStyle(
                        color: AppColors.seafoam,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Query, Kabayan! is designed for a 16:9 game screen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.paper),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
