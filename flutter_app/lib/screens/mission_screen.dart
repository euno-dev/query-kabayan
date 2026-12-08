import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_service.dart';
import '../asset_paths.dart';
import '../audio_controller.dart';
import '../case_file_data.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../widgets/staged_portrait.dart';
import '../widgets/game_settings.dart';
import '../widgets/pixel_ui.dart';

class MissionScreen extends StatefulWidget {
  const MissionScreen({
    super.key,
    required this.api,
    required this.playerId,
    required this.challengeId,
    required this.missionNumber,
    required this.missionCount,
    required this.onNext,
    required this.onExit,
  });

  final ApiService api;
  final int playerId;
  final int challengeId;
  final int missionNumber;
  final int missionCount;
  final VoidCallback onNext;
  final VoidCallback onExit;

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen>
    with TickerProviderStateMixin {
  // Keep the same EditableText and IME connection as the keyboard resizes the stage.
  final _editorKey = GlobalKey();
  final TextEditingController _editor = TextEditingController();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    animationBehavior: AnimationBehavior.preserve,
  );
  static final _deskArt = AssetImage(AssetPaths.background('workstation_pov')!);
  late final _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 880),
  );
  bool _approaching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_approaching) return;
    _approaching = true;
    if (GameAudio.instance.reducedMotion ||
        MediaQuery.disableAnimationsOf(context)) {
      _arrival.value = 1;
    } else {
      precacheImage(_deskArt, context).then((_) {
        if (mounted) _arrival.forward();
      });
    }
  }

  ChallengeBundle? _bundle;
  List<SchemaTable> _schema = [];
  List<String> _hints = [];
  ChallengeStatus? _status;
  ExecuteResponse? _response;
  String? _loadError;
  String? _actionError;
  bool _running = false;
  bool _hinting =
      false; // blocks a second hint request while one is in flight (double-click)

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _arrival.dispose();
    _shake.dispose();
    _editor.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final bundle = await widget.api.getChallenge(
        widget.challengeId,
        widget.playerId,
      );
      final schema = await widget.api.getSchema();
      if (!mounted) return;
      setState(() {
        _bundle = bundle;
        _schema = schema;
        _status = bundle.status;
        _hints = List<String>.from(bundle.unlockedHints);
        _editor.text = bundle.challenge.starterSql;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    }
  }

  Future<void> _execute() async {
    if (_running || _hinting || (_status?.isCompleted ?? true)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _running = true;
      _actionError = null;
    });
    try {
      final res = await widget.api.execute(
        widget.challengeId,
        widget.playerId,
        _editor.text,
      );
      if (mounted) {
        setState(() {
          _response = res;
          _status = res.status;
        });
        if (res.outcome == 'correct') {
          GameAudio.instance.success();
        } else {
          GameAudio.instance.failure();
          if (!GameAudio.instance.reducedMotion &&
              !MediaQuery.disableAnimationsOf(context)) {
            _shake.forward(from: 0);
          }
        }
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _actionError = e.message);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _useHint() async {
    if (_hinting || _running) return;
    _hinting = true;
    setState(() => _actionError = null);
    try {
      final res = await widget.api.useHint(widget.challengeId, widget.playerId);
      if (mounted) {
        setState(() {
          _hints = [..._hints, res.hintText];
          _status = res.status;
        });
        // Asking for a hint is part of learning; it is NOT a wrong answer.
        // The HintResponse contains hintText and status, not an outcome field.
        GameAudio.instance.click();
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _actionError = e.message);
    } finally {
      _hinting = false;
    }
  }

  void _showCaseFile() {
    final completeCount =
        widget.missionNumber - 1 + ((_status?.isCompleted ?? false) ? 1 : 0);
    var selected = completeCount == 0 ? 0 : completeCount - 1;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, change) => Dialog(
          backgroundColor: AppColors.ink,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 870, maxHeight: 710),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.folder_special, color: AppColors.accent),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text(
                          'CASE FILE  •  THE RECORDS WE LEAVE BEHIND',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),
                  Text(
                    '$completeCount / ${caseEvidence.length} verified SQL clues',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 9),
                  LinearProgressIndicator(
                    value: completeCount / caseEvidence.length,
                    color: AppColors.accent,
                    backgroundColor: AppColors.panel,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final wide = box.maxWidth >= 600;
                        final list = ListView.builder(
                          itemCount: caseEvidence.length,
                          itemBuilder: (_, i) {
                            final unlocked = i < completeCount;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (i % 4 == 0)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      6,
                                      12,
                                      6,
                                      6,
                                    ),
                                    child: Text(
                                      'ACT ${caseActNames[i ~/ 4]}',
                                      style: const TextStyle(
                                        color: AppColors.accent,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ListTile(
                                  dense: true,
                                  selected: selected == i,
                                  selectedTileColor: AppColors.panel,
                                  onTap: () => change(() => selected = i),
                                  leading: Icon(
                                    unlocked
                                        ? Icons.check_circle
                                        : Icons.lock_outline,
                                    color: unlocked
                                        ? AppColors.success
                                        : AppColors.muted,
                                    size: 18,
                                  ),
                                  title: Text(
                                    unlocked
                                        ? caseEvidence[i].title
                                        : 'Evidence ${i + 1} — Locked',
                                    style: TextStyle(
                                      color: unlocked
                                          ? AppColors.paper
                                          : AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Mission ${i + 1}',
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                        final unlocked = selected < completeCount;
                        final detail = SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  unlocked
                                      ? caseEvidence[selected].title
                                      : 'EVIDENCE SEALED',
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 19,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                if (!unlocked)
                                  const Text(
                                    'Complete this SQL mission to unlock the associated clue.',
                                    style: TextStyle(color: AppColors.muted),
                                  )
                                else ...[
                                  const SectionLabel('CONFIRMED BY SQL'),
                                  Text(
                                    caseEvidence[selected].fact,
                                    style: const TextStyle(
                                      color: AppColors.paper,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  const SectionLabel(
                                    'WHAT THIS DOES NOT PROVE',
                                  ),
                                  Text(
                                    caseEvidence[selected].limit,
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  const SectionLabel('NEXT INVESTIGATIVE LEAD'),
                                  Text(
                                    caseEvidence[selected].nextLead,
                                    style: const TextStyle(
                                      color: AppColors.teal,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                        if (wide) {
                          return Row(
                            children: [
                              Expanded(flex: 5, child: list),
                              const VerticalDivider(color: AppColors.muted),
                              Expanded(flex: 6, child: detail),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            Expanded(flex: 3, child: list),
                            const Divider(color: AppColors.muted),
                            Expanded(flex: 2, child: detail),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Facts come from SQL. Memories, testimony, and Eli’s letter come from people.',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSchemaDialog() {
    if (_schema.isEmpty) return;
    String selected = _schema.first.name;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, change) => Dialog(
          backgroundColor: AppColors.ink,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 610, maxHeight: 590),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.table_chart, color: AppColors.accent),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'DATABASE SCHEMA',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Text(
                    'Choose a table to inspect its fields. Use these names in your SQL query.',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: selected,
                    items: [
                      for (final table in _schema)
                        DropdownMenuItem(
                          value: table.name,
                          child: Text(table.name, style: sqlStyle(size: 14)),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) change(() => selected = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _tableView(
                        _schema.firstWhere((t) => t.name == selected),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'PK = primary key     FK = foreign key',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _mentorMood {
    final res = _response;
    if (res == null) return 'neutral';
    if (res.outcome == 'correct') return 'celebrating';
    if ((_status?.attemptsRemaining ?? 1) == 0) return 'disappointed';
    if (res.outcome == 'wrong_result') return 'worried';
    return 'thinking';
  }

  String get _mentorMessage {
    final res = _response;
    if (res == null)
      return 'Welcome, investigator! Basahin muna ang objective. Yung evidence ay galing sa actual SQL result mo.';
    if (res.outcome == 'correct')
      return 'Ang galing! You found verified evidence. Save it in your Case File and follow the next lead.';
    if ((_status?.attemptsRemaining ?? 1) == 0)
      return 'Mahirap ang query, pero hindi ibig sabihin na failed ka. Review the worked solution, then try the next investigation.';
    if (res.outcome == 'wrong_result')
      return 'Nag-run ang query, pero iba ang result sa goal. Check natin yung filter, columns, at order.';
    return 'Hindi pa tama. Basahin ang error at schema. One step at a time lang, kaya natin ito.';
  }

  Widget _leftColumn(Challenge c, ChallengeStatus st, String scoreRule) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.title, style: monoStyle(size: 22, weight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(
          c.briefing,
          style: const TextStyle(
            color: AppColors.paper,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 15),
        const SectionLabel('SQL OBJECTIVE'),
        Text(
          c.objective,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 16),
        if (widget.missionNumber == 1)
          Image.asset(
            AssetPaths.card('friends_photo')!,
            width: 184,
            height: 106,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.none,
            semanticLabel: 'The photograph of Gabo, Jodi, Miguel and Eli',
          ),
        ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 6),
          initiallyExpanded: widget.missionNumber == 1,
          title: Text(
            'LEARN  •  ${c.concept}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c.lessonText,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 9),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: AppColors.editorBg,
              child: SelectableText(c.exampleSql, style: sqlStyle(size: 12)),
            ),
          ],
        ),
        if (_response != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 76,
                  height: 80,
                  child: StagedPortrait(
                    character: 'ms_liza_reyes',
                    expression: _mentorMood,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _mentorMessage,
                    style: const TextStyle(height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(
          '${st.attemptsRemaining}/${st.maxAttempts} attempts remaining  •  ${st.hintsUsed}/${st.maxHints} hints used',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          scoreRule,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _tableView(SchemaTable t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.name,
          style: sqlStyle(
            color: AppColors.teal,
            weight: FontWeight.bold,
            size: 16,
          ),
        ),
        const SizedBox(height: 10),
        for (final col in t.columns)
          Container(
            margin: const EdgeInsets.only(bottom: 5),
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: AppColors.panel),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    col.name,
                    style: sqlStyle(
                      size: 12,
                      color: AppColors.paper,
                      weight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    col.type,
                    style: sqlStyle(size: 11, color: AppColors.muted),
                  ),
                ),
                if (col.isPrimaryKey)
                  const Text(
                    'PK ',
                    style: TextStyle(color: AppColors.accent, fontSize: 11),
                  ),
                if (col.references != null)
                  const Text(
                    'FK',
                    style: TextStyle(color: AppColors.teal, fontSize: 11),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // ---------- right column: editor, buttons, feedback, results ----------
  bool get _libraryDesk =>
      (widget.missionNumber >= 5 && widget.missionNumber <= 10) ||
      widget.missionNumber >= 17;

  Widget _sqlField({required bool done, bool compact = false}) =>
      CallbackShortcuts(
        key: _editorKey,
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.enter, control: true):
              _execute,
        },
        child: TextField(
          controller: _editor,
          enabled: !done,
          readOnly: _running,
          autocorrect: false,
          enableSuggestions: false,
          smartQuotesType: SmartQuotesType.disabled,
          smartDashesType: SmartDashesType.disabled,
          expands: compact,
          minLines: compact ? null : 4,
          maxLines: compact ? null : 11,
          keyboardType: TextInputType.multiline,
          style: sqlStyle(size: compact ? 25 : 17),
          textAlignVertical: TextAlignVertical.top,
          cursorColor: AppColors.accent,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            filled: true,
            fillColor: AppColors.editorBg,
            hintText: '-- Write your SELECT query here...',
            hintStyle: TextStyle(color: AppColors.muted),
          ),
        ),
      );

  Widget _typingLayout(ChallengeStatus status) {
    return ColoredBox(
      color: AppColors.editorBg,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _sqlField(done: status.isCompleted, compact: true)),
            const SizedBox(width: 10),
            SizedBox(
              width: 184,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _running || status.isCompleted
                          ? null
                          : _execute,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Run query'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      icon: const Icon(Icons.keyboard_hide),
                      label: const Text('Hide keyboard'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rightColumn(Challenge c, ChallengeStatus st) {
    final done = st.isCompleted;
    final res = _response;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(
          '${_libraryDesk ? 'Library records desk' : 'Computer lab'}${defaultTargetPlatform == TargetPlatform.android ? '' : '   •   Ctrl + Enter'}',
        ),
        _sqlField(done: done),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: Text(_running ? 'Running…' : 'Run query'),
              onPressed: (done || _running) ? null : _execute,
            ),
            TextButton.icon(
              icon: const Icon(Icons.lightbulb_outline),
              label: Text('Hint (${st.hintsUsed}/${st.maxHints})'),
              onPressed: (done || _running || st.hintsUsed >= st.maxHints)
                  ? null
                  : _useHint,
            ),
            TextButton.icon(
              icon: const Icon(Icons.undo),
              label: const Text('Reset query'),
              onPressed: (done || _running)
                  ? null
                  : () => setState(() => _editor.text = c.starterSql),
            ),
          ],
        ),
        if (_actionError != null) ...[
          const SizedBox(height: 12),
          Text(_actionError!, style: const TextStyle(color: AppColors.error)),
        ],
        if (_hints.isNotEmpty) ...[
          const SizedBox(height: 16),
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Hints'),
                for (var i = 0; i < _hints.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${i + 1}. ${_hints[i]}',
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (res != null) ...[
          const SizedBox(height: 16),
          _feedbackPanel(res),
          if (res.result != null) ...[
            const SizedBox(height: 16),
            SectionLabel(
              'Your result: ${res.result!.rowCount} row(s)${res.result!.truncated ? ' (showing first 200)' : ''}',
            ),
            ResultTable(
              result: res.result!,
              markSingleMatch: res.outcome == 'correct',
            ),
          ],
          if (res.solution != null) ...[
            const SizedBox(height: 16),
            PixelPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Worked solution'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    color: AppColors.editorBg,
                    child: SelectableText(res.solution!.sql, style: sqlStyle()),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    res.solution!.explanation,
                    style: const TextStyle(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ],
        if (done) ...[
          const SizedBox(height: 16),
          PixelPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('CASE EVIDENCE UNLOCKED'),
                Text(
                  caseEvidence[widget.missionNumber - 1].title,
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  caseEvidence[widget.missionNumber - 1].fact,
                  style: const TextStyle(color: AppColors.paper, height: 1.35),
                ),
                const SizedBox(height: 5),
                Text(
                  'What it DOES NOT prove: ${caseEvidence[widget.missionNumber - 1].limit}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PixelPanel(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    st.solutionRevealed
                        ? 'Mission finished with the solution. Score: ${st.score} / ${st.maxScore}'
                        : 'Mission complete! Score: ${st.score} / ${st.maxScore}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                PixelButton(
                  label: widget.missionNumber >= widget.missionCount
                      ? 'VIEW FINAL STORY'
                      : 'CONTINUE STORY',
                  onPressed: widget.onNext,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _feedbackPanel(ExecuteResponse res) {
    Color color;
    IconData icon;
    switch (res.outcome) {
      case 'correct':
        color = AppColors.success;
        icon = Icons.check_circle;
        break;
      case 'wrong_result':
        color = AppColors.accent;
        icon = Icons.rule;
        break;
      case 'rejected':
        color = AppColors.coral;
        icon = Icons.block;
        break;
      default:
        color = AppColors.error;
        icon = Icons.error;
    }
    return PixelPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  res.feedback.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(res.feedback.message, style: const TextStyle(height: 1.4)),
                if (res.feedback.detail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: AppColors.editorBg,
                    child: SelectableText(
                      'SQLite says: ${res.feedback.detail}',
                      style: sqlStyle(size: 13, color: AppColors.muted),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bundle = _bundle;
    final status = _status;
    Widget body;
    if (_loadError != null) {
      body = Center(
        child: PixelPanel(
          color: AppColors.wall,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _loadError!,
                style: const TextStyle(color: AppColors.error, fontSize: 20),
              ),
              const SizedBox(height: 18),
              PixelButton(label: 'RETRY LOCAL DATA', onPressed: _load),
            ],
          ),
        ),
      );
    } else if (bundle == null || status == null) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.fromLTRB(18, 7, 18, 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 348,
              child: Material(
                color: AppColors.glass,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: _leftColumn(
                      bundle.challenge,
                      status,
                      bundle.scoreRule,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Container(
                color: AppColors.glass,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: SingleChildScrollView(
                  child: _rightColumn(bundle.challenge, status),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _arrival,
            child: GameBackground(
              _libraryDesk ? 'library_day' : 'computer_lab_day',
            ),
            builder: (_, room) =>
                Transform.scale(scale: 1 + .12 * _arrival.value, child: room),
          ),
          AnimatedBuilder(
            animation: _arrival,
            builder: (context, child) {
              final approach = Curves.easeOutCubic.transform(_arrival.value);
              return Opacity(
                opacity: approach,
                child: Transform.translate(
                  offset: Offset(0, -10 * (1 - approach)),
                  child: Transform.scale(
                    scale: 1.05 - .05 * approach,
                    child: child,
                  ),
                ),
              );
            },
            child: AnimatedBuilder(
              animation: _shake,
              builder: (context, child) => Transform.translate(
                key: const ValueKey('workstation-feedback-shake'),
                offset: Offset(
                  math.sin(_shake.value * math.pi * 6) *
                      (1 - _shake.value) *
                      16,
                  0,
                ),
                child: child,
              ),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  // The Scaffold has already consumed the keyboard inset by resizing its body.
                  if (View.of(context).viewInsets.bottom > 0 &&
                      status != null) {
                    return _typingLayout(status);
                  }
                  return Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 720,
                        child: Image(
                          image: _deskArt,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                      Positioned(
                        left: 89,
                        right: 89,
                        top: 21,
                        height: math.min(
                          552.0,
                          math.max(80.0, bounds.maxHeight - 21),
                        ),
                        child: ClipRect(
                          child: FadeTransition(
                            opacity: _arrival.drive(
                              CurveTween(
                                curve: const Interval(
                                  .38,
                                  1,
                                  curve: Curves.easeOut,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  height: 49,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 17,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.glass,
                                    border: Border(
                                      bottom: BorderSide(color: AppColors.rule),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      TextButton.icon(
                                        onPressed: widget.onExit,
                                        icon: const Icon(
                                          Icons.arrow_back,
                                          size: 20,
                                        ),
                                        label: const Text('TITLE'),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        onPressed: _showCaseFile,
                                        icon: const Icon(
                                          Icons.folder_open,
                                          size: 20,
                                        ),
                                        label: const Text('CASE FILE'),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        onPressed: _schema.isEmpty
                                            ? null
                                            : _showSchemaDialog,
                                        icon: const Icon(
                                          Icons.table_view,
                                          size: 20,
                                        ),
                                        label: const Text('SCHEMA'),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'CASE ${widget.missionNumber.toString().padLeft(2, '0')} / ${widget.missionCount}',
                                        style: monoStyle(
                                          size: 18,
                                          weight: FontWeight.bold,
                                        ),
                                      ),
                                      if (status != null) ...[
                                        const SizedBox(width: 22),
                                        for (
                                          var i = 0;
                                          i < status.maxAttempts;
                                          i++
                                        )
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 4,
                                            ),
                                            child: Icon(
                                              i < status.attemptsRemaining
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              size: 21,
                                              color:
                                                  i < status.attemptsRemaining
                                                  ? AppColors.coral
                                                  : AppColors.muted,
                                            ),
                                          ),
                                      ],
                                      const SizedBox(width: 15),
                                      IconButton(
                                        onPressed: () => showGameSettings(
                                          context,
                                          onReturnToTitle: widget.onExit,
                                        ),
                                        tooltip: 'Settings',
                                        icon: const Icon(
                                          Icons.settings,
                                          color: AppColors.accent,
                                          size: 23,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(child: body),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
