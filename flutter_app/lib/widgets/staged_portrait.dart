import 'package:flutter/material.dart';

import 'game_art.dart';
import 'pixel_art.dart';

/// Bottom-anchored portrait with margins removed at export time.
/// Unlike GamePortrait (a card thumbnail), it never creates its own border or
/// invisible padding. Its visible coat ends at the stage's bottom edge.
class StagedPortrait extends StatelessWidget {
  const StagedPortrait({
    super.key,
    required this.character,
    this.expression = 'neutral',
    this.active = true,
  });

  final String character;
  final String expression;
  final bool active;

  String get _stem {
    final name = switch (character) {
      'gabo' || 'jodi' => character,
      'ms_liza_reyes' => 'liza',
      'miguel_santos' => 'miguel',
      'eli' => 'eli',
      'cara_dela_cruz' => 'cara',
      'aling_nene' => 'nene',
      _ => character,
    };
    final mood = switch (name) {
      'gabo' || 'jodi' =>
        expression == 'talk'
            ? 'talking'
            : ({
                    'neutral',
                    'talking',
                    'happy',
                    'surprised',
                    'worried',
                    'thinking',
                  }.contains(expression)
                  ? expression
                  : 'neutral'),
      'liza' =>
        {
              'neutral',
              'happy',
              'thinking',
              'worried',
              'disappointed',
              'celebrating',
            }.contains(expression)
            ? expression
            : 'neutral',
      _ => 'neutral',
    };
    return '${name}_$mood';
  }

  @override
  Widget build(BuildContext context) {
    final path = 'assets/art/staged/$_stem.png';
    final fallback = switch (character) {
      'jodi' => Sprites.girl,
      'ms_liza_reyes' => Sprites.ateLiza,
      'miguel_santos' => Sprites.kuyaMigs,
      _ => Sprites.boy,
    };
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 190),
      opacity: active ? 1.0 : .65,
      child: SizedBox.expand(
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
      ),
    );
  }
}
