import 'package:flutter/widgets.dart';

// Match the art within each setting. Most scenes already sit in range.
// Keep these values in sync with the React Native story renderer.
const _grades = <String, ({double brightness, double contrast, double saturation})>{
  'archive_ledger': (brightness: 1.02, contrast: .96, saturation: .90),
  'campus_day': (brightness: .99, contrast: .96, saturation: .94),
  'canteen_help': (brightness: .98, contrast: .97, saturation: .92),
  'classroom_clipboard': (brightness: 1, contrast: .97, saturation: .84),
  'courtyard_folder': (brightness: 1.08, contrast: .93, saturation: 1),
  'folder_string': (brightness: 1.03, contrast: .95, saturation: .91),
  'library_day': (brightness: .99, contrast: .97, saturation: .93),
  'morning_memorial': (brightness: 1.01, contrast: .97, saturation: .94),
  'rainy_courtyard': (brightness: 1.05, contrast: 1.02, saturation: 1.07),
  'rainy_lab': (brightness: 1.04, contrast: .97, saturation: 1),
  'roster_lab': (brightness: 1, contrast: .97, saturation: .91),
};

Widget gradeStoryArt(String? scene, Widget child) {
  final grade = _grades[scene];
  if (grade == null) return child;

  final gain = grade.brightness * grade.contrast;
  final offset = grade.brightness * (1 - grade.contrast) * 127.5;
  final color = grade.saturation * gain;
  // Android's saturation matrix uses these same luminance weights.
  final red = .213 * (gain - color);
  final green = .715 * (gain - color);
  final blue = .072 * (gain - color);
  return ColorFiltered(
    colorFilter: ColorFilter.matrix([
      color + red, green, blue, 0, offset,
      red, color + green, blue, 0, offset,
      red, green, color + blue, 0, offset,
      0, 0, 0, 1, 0,
    ]),
    child: child,
  );
}
