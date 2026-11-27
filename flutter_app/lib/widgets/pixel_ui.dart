import 'package:flutter/material.dart';

import '../models.dart';
import '../audio_controller.dart';
import '../theme.dart';

class PixelPanel extends StatelessWidget {
  const PixelPanel({
    super.key,
    required this.child,
    this.color = AppColors.panel,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: child,
    );
  }
}

/// Glass menu button with a visible keyboard-focus state.
class PixelButton extends StatefulWidget {
  const PixelButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onFocusChange: (focused) => setState(() => _focused = focused),
          onTap: enabled ? () { GameAudio.instance.click(); widget.onPressed?.call(); } : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: enabled ? (_hovered || _focused ? AppColors.glassHover : AppColors.glass) : AppColors.ink.withValues(alpha: .55),
              border: Border.all(color: _focused ? AppColors.seafoam : AppColors.glassEdge),
            ),
            child: Center(child: Text(widget.label, textAlign: TextAlign.center,
              style: TextStyle(color: enabled ? AppColors.paper : AppColors.muted,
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
  const ResultTable({super.key, required this.result, this.markSingleMatch = false});
  final QueryResult result;
  final bool markSingleMatch;

  @override
  Widget build(BuildContext context) {
    if (result.columns.isEmpty) {
      return const Text('The query returned no columns.');
    }
    return Container(
      constraints: const BoxConstraints(maxHeight: 320),
      width: double.infinity,
      color: AppColors.editorBg,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 20, dataRowMinHeight: 38, dataRowMaxHeight: 45,
            columns: [
              for (final c in result.columns)
                DataColumn(label: Text(c, style: sqlStyle(color: AppColors.accent, weight: FontWeight.bold))),
            ],
            rows: [
              for (final row in result.rows)
                DataRow(color: markSingleMatch && result.rowCount == 1
                    ? const WidgetStatePropertyAll(AppColors.uniformTeal) : null, cells: [
                  for (final cell in row)
                    DataCell(Text(cell == null ? 'NULL' : '$cell',
                        style: sqlStyle(color: cell == null ? AppColors.muted : AppColors.paper))),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}
