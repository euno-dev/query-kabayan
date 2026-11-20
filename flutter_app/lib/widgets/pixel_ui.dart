import 'package:flutter/material.dart';

import '../models.dart';
import '../audio_controller.dart';
import '../theme.dart';

class PixelPanel extends StatelessWidget {
  const PixelPanel({
    super.key,
    required this.child,
    this.color = AppColors.panel,
    this.borderColor = AppColors.paper,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: const [BoxShadow(color: AppColors.black, blurRadius: 0, offset: Offset(4, 5))],
      ),
      child: child,
    );
  }
}

/// Brushed-gold RPG button with hover and click sound; no default Material pill.
class PixelButton extends StatefulWidget {
  const PixelButton({super.key, required this.label, required this.onPressed, this.color = AppColors.accent});
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: enabled ? () { GameAudio.instance.click(); widget.onPressed?.call(); } : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              gradient: enabled ? LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [widget.color.withValues(alpha: 1),
                  Color.lerp(widget.color, AppColors.coral, _hovered ? .22 : .10)!],
              ) : const LinearGradient(colors: [Color(0xFF514C68), Color(0xFF39364C)]),
              border: Border.all(color: enabled ? AppColors.paper : AppColors.muted, width: 2),
              boxShadow: enabled ? const [BoxShadow(color: AppColors.black, offset: Offset(3, 4))] : null,
            ),
            child: Center(child: Text(widget.label, textAlign: TextAlign.center,
              style: TextStyle(color: enabled ? AppColors.ink : AppColors.muted,
                fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: .65))),
          ),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 14),
      ),
    );
  }
}

/// Real result table built from rows returned by embedded SQLite.
class ResultTable extends StatelessWidget {
  const ResultTable({super.key, required this.result});
  final QueryResult result;

  @override
  Widget build(BuildContext context) {
    if (result.columns.isEmpty) {
      return const Text('The query returned no columns.');
    }
    return Container(
      constraints: const BoxConstraints(maxHeight: 320),
      width: double.infinity,
      decoration: BoxDecoration(color: AppColors.editorBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.lavender, width: 2)),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 20, dataRowMinHeight: 38, dataRowMaxHeight: 45,
            columns: [
              for (final c in result.columns)
                DataColumn(label: Text(c, style: monoStyle(color: AppColors.accent, weight: FontWeight.bold))),
            ],
            rows: [
              for (final row in result.rows)
                DataRow(cells: [
                  for (final cell in row)
                    DataCell(Text(cell == null ? 'NULL' : '$cell',
                        style: monoStyle(color: cell == null ? AppColors.muted : AppColors.paper))),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}
