import 'package:flutter/material.dart';

import '../asset_paths.dart';
import '../theme.dart';
import 'pixel_art.dart';

/// Full-screen background. Uses the real art if art/asset_manifest.json has it for [assetKey];
/// otherwise (or if the file cannot be loaded) shows the built-in placeholder scene.
class GameBackground extends StatelessWidget {
  const GameBackground(this.assetKey, {super.key});
  final String assetKey;

  @override
  Widget build(BuildContext context) {
    final path = AssetPaths.background(assetKey);
    if (path == null) return const PixelScene();
    return SizedBox.expand(
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.none, // keep pixel art crisp
        errorBuilder: (context, error, stack) => const PixelScene(),
      ),
    );
  }
}

/// Character portrait. Uses the real art for [character] + [expression] if the manifest has it
/// (falling back to that character's neutral art); otherwise shows the built-in [fallback] sprite.
class GamePortrait extends StatelessWidget {
  const GamePortrait({
    super.key,
    required this.character,
    required this.fallback,
    this.expression = 'neutral',
    this.size = 96,
    this.selected = false,
  });
  final String character;
  final String expression;
  final PixelSprite fallback;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final placeholder = PixelPortrait(sprite: fallback, size: size, selected: selected);
    final path = AssetPaths.portrait(character, expression);
    if (path == null) return placeholder;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: selected ? AppColors.accent : const Color(0x00000000), width: 3),
      ),
      child: Image.asset(
        path,
        height: size * 1.5,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorBuilder: (context, error, stack) => placeholder,
      ),
    );
  }
}
