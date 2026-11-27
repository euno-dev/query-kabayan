import 'package:flutter/material.dart';

import '../asset_paths.dart';
import 'game_art.dart';
import 'pixel_art.dart';

/// Bottom-anchored portrait with margins removed at export time.
/// Unlike GamePortrait (a card thumbnail), it never creates its own border or
/// invisible padding. Its visible coat ends at the stage's bottom edge.
enum StageSide { left, right }

class StagedPortrait extends StatelessWidget {
  const StagedPortrait({
    super.key,
    required this.character,
    this.expression = 'neutral',
    this.active = true,
    this.side = StageSide.left,
  });

  final String character;
  final String expression;
  final bool active;
  final StageSide side;

  @override
  Widget build(BuildContext context) {
    final mood = expression == 'talking' ? 'talk' : expression;
    final poses = AssetPaths.portraits[character];
    final path = poses?['${mood}_left'] ?? poses?['neutral_left'];
    final fallback = switch (character) {
      'jodi' => Sprites.girl,
      'ms_liza_reyes' => Sprites.ateLiza,
      'miguel_santos' => Sprites.kuyaMigs,
      _ => Sprites.boy,
    };

    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        active ? Colors.transparent : const Color(0x26000000),
        BlendMode.srcATop,
      ),
      child: Transform.flip(
        flipX: side == StageSide.left,
        child: path == null ? PixelPortrait(sprite: fallback, size: 260) : SizedBox.expand(
        child: Image.asset(
          path,
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          filterQuality: FilterQuality.none,
          errorBuilder: (context, error, stack) => Align(
            alignment: Alignment.bottomCenter,
            child: GamePortrait(
              character: character,
              expression: expression,
              fallback: fallback,
              size: 260,
            ),
          ),
        ),
      )),
    );
  }
}
