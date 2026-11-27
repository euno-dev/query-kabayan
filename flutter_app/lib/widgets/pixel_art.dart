import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// A tiny sprite: each character in [rows] is one pixel, coloured via [palette].
/// '.' means transparent. All sprites are original artwork drawn in code.
class PixelSprite {
  const PixelSprite(this.rows, this.palette);
  final List<String> rows;
  final Map<String, Color> palette;

  PixelSprite recolor(Map<String, Color> changes) =>
      PixelSprite(rows, {...palette, ...changes});
}

const _boyRows = [
  '....hhhhhhhh....',
  '...hhhhhhhhhh...',
  '..hhhhhhhhhhhh..',
  '..hhhhhhhhhhhh..',
  '..hhsssssssshh..',
  '..hssssssssssh..',
  '..hsessssssesh..',
  '..hssssssssssh..',
  '...ssssmmssss...',
  '....ssssssss....',
  '......ssss......',
  '..tttttccttttt..',
  '.tttttttttttttt.',
  '.tttttttttttttt.',
  '.tttttttttttttt.',
  '.tttttttttttttt.',
];

const _girlRows = [
  '....hhhhhhhh....',
  '..hhhhhhhhhhhh..',
  '.hhhhhhhhhhhhhh.',
  '.hhhhhhhhhhhhhh.',
  '.hhhsssssssshhh.',
  '.hhsssssssssshh.',
  '.hhsesssssseshh.',
  '.hhsssssssssshh.',
  '.hhssssmmsssshh.',
  '.hh.ssssssss.hh.',
  '.hh...ssss...hh.',
  '..tttttccttttt..',
  '.tttttttttttttt.',
  '.tttttttttttttt.',
  '.tttttttttttttt.',
  '.tttttttttttttt.',
];

class Sprites {
  static const _faceDetails = {
    'e': Color(0xFF1A1A1A),
    'm': Color(0xFFB5523B),
    'c': Color(0xFFF4E8D0),
  };
  static const _base = {
    ..._faceDetails,
    'h': Color(0xFF2B1B17),
    's': Color(0xFFE0A87C),
  };

  static const boy = PixelSprite(
    [
      '.....hhhhhh.....',
      '...hhhhhhhhh....',
      '..hhhhrrrrhhh..',
      '..hhrrrrrrrrhh..',
      '..hssssssssssh..',
      '.rhshhsssshhsh..',
      '.rhssessssessh..',
      'rrhssssssssssh..',
      '..hhsssmmsssh...',
      '...hhssssssh....',
      '...hh.ssss.h....',
      '..ttbtcccctbtt..',
      '.tttbtcckctbttt.',
      '.tttbtcckctbttt.',
      '.ttcbtcckctbctt.',
      '.tttbtcckctbttt.',
    ],
    {
      ..._base,
      't': Color(0xFF315962),
      'r': Color(0xFFA32C3A),
      'k': Color(0xFF24242A),
      'b': Color(0xFF514854),
    },
  );
  static const girl = PixelSprite(
    [
      '.....hhhhhh.....',
      '...hhhhhhhhhh...',
      '..hhhhhhhhhrhh..',
      '..hyhhhhhhhahh..',
      '..hhhshsshshbh..',
      '..hhsssssssshh..',
      '..hhsesssseshh..',
      '..hhsssssssshh..',
      '..hhhssmmsshhh..',
      '..hhhhsssshhhh..',
      '..hhhh.ss.hhhh..',
      '...tbccssccbt...',
      '..ttbtcccctbtt..',
      '.tttbttrrttbttt.',
      '.tttbtrrrrtbttt.',
      '.tttbttrrttbttt.',
    ],
    {
      ..._base,
      't': Color(0xFF315962),
      'r': Color(0xFFAC3541),
      'a': Color(0xFF539EC4),
      'y': Color(0xFFFFCF4C),
      'b': Color(0xFF514854),
    },
  );

  // Supporting characters (recoloured variants of the same shapes).
  static const ateLiza = PixelSprite(_girlRows, {
    ..._faceDetails,
    's': Color(0xFFE0A87C),
    't': Color(0xFF8E6BBF),
    'h': Color(0xFF3A2433),
  });
  static const kuyaMigs = PixelSprite(_boyRows, {
    ..._faceDetails,
    't': Color(0xFFE5C25A),
    'h': Color(0xFF1B1B26),
    's': Color(0xFFC98F63),
  });

  static PixelSprite forAvatar(String avatar) => avatar == 'girl' ? girl : boy;
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.sprite);
  final PixelSprite sprite;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = sprite.rows.length;
    final cols = sprite.rows.first.length;
    final cell = math.min(size.width / cols, size.height / rows);
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows; y++) {
      final line = sprite.rows[y];
      for (var x = 0; x < line.length && x < cols; x++) {
        final color = sprite.palette[line[x]];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SpritePainter old) => old.sprite != sprite;
}

class PixelPortrait extends StatelessWidget {
  const PixelPortrait({
    super.key,
    required this.sprite,
    this.size = 96,
    this.selected = false,
  });
  final PixelSprite sprite;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.wall,
        border: Border.all(
          color: selected ? AppColors.accent : AppColors.paper,
          width: 3,
        ),
      ),
      child: CustomPaint(painter: _SpritePainter(sprite)),
    );
  }
}

/// Static campus computer-lab background (original pixel-style artwork).
class PixelScene extends StatelessWidget {
  const PixelScene({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(child: CustomPaint(painter: _LabPainter()));
  }
}

class _LabPainter extends CustomPainter {
  const _LabPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gw = 160.0;
    const gh = 90.0;
    final s = math.max(size.width / gw, size.height / gh);
    final ox = (size.width - gw * s) / 2;
    final oy = (size.height - gh * s) / 2;
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..isAntiAlias = false;

    void r(double x, double y, double w, double h, int argb) {
      paint.color = Color(argb);
      canvas.drawRect(
        Rect.fromLTWH(ox + x * s, oy + y * s, w * s + 0.5, h * s + 0.5),
        paint,
      );
    }

    // Wall and floor
    r(0, 0, 160, 62, 0xFF3B3552);
    r(0, 50, 160, 12, 0xFF2F2B45);
    r(0, 62, 160, 28, 0xFF5A4A5E);
    for (var x = 0.0; x < 160; x += 20) {
      r(x, 62, 1, 28, 0xFF4A3C4E);
    }
    r(0, 74, 160, 1, 0xFF4A3C4E);
    r(0, 84, 160, 1, 0xFF4A3C4E);

    // Window with a late-afternoon sky, rooftops and a coconut palm
    r(96, 8, 56, 38, 0xFF1E1A2E);
    r(98, 10, 52, 8, 0xFF6B5B95);
    r(98, 18, 52, 8, 0xFFB5677D);
    r(98, 26, 52, 9, 0xFFE8895C);
    r(98, 35, 52, 9, 0xFFF4B860);
    r(106, 31, 9, 9, 0xFFFFE08A);
    r(98, 36, 10, 8, 0xFF2B2640);
    r(112, 33, 8, 11, 0xFF2B2640);
    r(138, 34, 12, 10, 0xFF2B2640);
    r(131, 28, 2, 16, 0xFF2B2640);
    r(126, 26, 12, 2, 0xFF2B2640);
    r(124, 28, 4, 2, 0xFF2B2640);
    r(136, 28, 4, 2, 0xFF2B2640);
    r(122, 10, 2, 34, 0xFF1E1A2E);
    r(98, 26, 52, 2, 0xFF1E1A2E);
    r(94, 46, 60, 3, 0xFF8C6D4F);
    r(88, 62, 44, 22, 0x33F4B860);

    // Bulletin board
    r(10, 10, 44, 28, 0xFF8C6D4F);
    r(12, 12, 40, 24, 0xFFC49A6C);
    r(15, 15, 10, 8, 0xFFF4E8D0);
    r(28, 16, 9, 7, 0xFF9AD1D4);
    r(40, 15, 9, 9, 0xFFF4B860);
    r(17, 26, 12, 8, 0xFFE8895C);
    r(33, 27, 14, 7, 0xFFF4E8D0);
    r(19, 15, 1, 1, 0xFFE5646B);
    r(32, 16, 1, 1, 0xFFE5646B);
    r(44, 15, 1, 1, 0xFFE5646B);

    // Poster
    r(66, 12, 22, 26, 0xFFF4E8D0);
    r(69, 15, 16, 4, 0xFF3FA796);
    r(69, 21, 12, 2, 0xFF3B3552);
    r(69, 25, 16, 2, 0xFF3B3552);
    r(69, 29, 10, 2, 0xFF3B3552);

    // Ceiling light
    r(56, 0, 40, 3, 0xFFFFF1C9);
    r(46, 3, 60, 8, 0x22FFF1C9);

    // Desk, monitors, keyboard
    r(14, 58, 112, 4, 0xFF8C6D4F);
    r(14, 62, 112, 10, 0xFF6F5440);
    r(16, 72, 3, 12, 0xFF6F5440);
    r(121, 72, 3, 12, 0xFF6F5440);
    for (var i = 0; i < 2; i++) {
      final mx = 24.0 + i * 40;
      r(mx, 36, 30, 20, 0xFF1B1826);
      r(mx + 2, 38, 26, 15, 0xFF1E3A3F);
      r(mx + 4, 41, 12, 1, 0xFF7BE0A4);
      r(mx + 4, 44, 18, 1, 0xFF7BE0A4);
      r(mx + 4, 47, 9, 1, 0xFF7BE0A4);
      r(mx + 4, 50, 15, 1, 0xFF7BE0A4);
      r(mx + 13, 56, 4, 2, 0xFF1B1826);
      r(mx + 9, 57, 12, 1, 0xFF1B1826);
      r(mx + 4, 58, 22, 1, 0xFF2B2640);
    }

    // Soft vignette
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x66000000)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _LabPainter old) => false;
}
