import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_service.dart';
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

class _MissionScreenState extends State<MissionScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _editor = TextEditingController();
  late final AnimationController _shake = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 290),
  );
  ChallengeBundle? _bundle;
  List<SchemaTable> _schema = [];
  List<String> _hints = [];
  ChallengeStatus? _status;
  ExecuteResponse? _response;
  String? _loadError;
  String? _actionError;
  bool _running = false;
  bool _hinting = false; // blocks a second hint request while one is in flight (double-click)

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _shake.dispose();
    _editor.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final bundle = await widget.api.getChallenge(widget.challengeId, widget.playerId);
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
    if (_running || (_status?.isCompleted ?? true)) return;
    setState(() {
      _running = true;
      _actionError = null;
    });
    try {
      final res = await widget.api.execute(widget.challengeId, widget.playerId, _editor.text);
      if (mounted) {
        setState(() {
          _response = res;
          _status = res.status;
        });
        if (res.outcome == 'correct') {
          GameAudio.instance.success();
        } else {
          GameAudio.instance.failure();
          if (!GameAudio.instance.reducedMotion) _shake.forward(from: 0);
        }
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _actionError = e.message);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _useHint() async {
    if (_hinting) return;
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
    final completeCount = widget.missionNumber - 1 +
        ((_status?.isCompleted ?? false) ? 1 : 0);
    var selected = completeCount == 0 ? 0 : completeCount - 1;
    showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, change) => Dialog(
        backgroundColor: AppColors.ink,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 870, maxHeight: 710),
          child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.folder_special, color: AppColors.accent),
                const SizedBox(width: 9),
                const Expanded(child: Text('CASE FILE  •  THE RECORDS WE LEAVE BEHIND',
                  style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900))),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(dialogContext)),
              ]),
              Text('$completeCount / ${caseEvidence.length} verified SQL clues',
                style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 9),
              LinearProgressIndicator(value: completeCount / caseEvidence.length, color: AppColors.accent,
                backgroundColor: AppColors.panel),
              const SizedBox(height: 12),
              Expanded(child: LayoutBuilder(builder: (context, box) {
                final wide = box.maxWidth >= 600;
                final list = ListView.builder(
                  itemCount: caseEvidence.length,
                  itemBuilder: (_, i) {
                    final unlocked = i < completeCount;
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (i % 4 == 0) Padding(padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                        child: Text('ACT ${caseActNames[i ~/ 4]}',
                          style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 11))),
                      ListTile(
                        dense: true,
                        selected: selected == i,
                        selectedTileColor: AppColors.panel,
                        onTap: () => change(() => selected = i),
                        leading: Icon(unlocked ? Icons.check_circle : Icons.lock_outline,
                          color: unlocked ? AppColors.success : AppColors.muted, size: 18),
                        title: Text(unlocked ? caseEvidence[i].title : 'Evidence ${i + 1} — Locked',
                          style: TextStyle(color: unlocked ? AppColors.paper : AppColors.muted, fontSize: 12)),
                        subtitle: Text('Mission ${i + 1}', style: const TextStyle(color: AppColors.muted, fontSize: 10)),
                      ),
                    ]);
                  },
                );
                final unlocked = selected < completeCount;
                final detail = SingleChildScrollView(child: Padding(
                  padding: const EdgeInsets.all(13), child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(unlocked ? caseEvidence[selected].title : 'EVIDENCE SEALED',
                        style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900, fontSize: 19)),
                      const SizedBox(height: 14),
                      if (!unlocked)
                        const Text('Complete this SQL mission to unlock the associated clue.',
                          style: TextStyle(color: AppColors.muted))
                      else ...[
                        const SectionLabel('CONFIRMED BY SQL'),
                        Text(caseEvidence[selected].fact,
                          style: const TextStyle(color: AppColors.paper, height: 1.4)),
                        const SizedBox(height: 18),
                        const SectionLabel('WHAT THIS DOES NOT PROVE'),
                        Text(caseEvidence[selected].limit,
                          style: const TextStyle(color: AppColors.muted, height: 1.4)),
                        const SizedBox(height: 18),
                        const SectionLabel('NEXT INVESTIGATIVE LEAD'),
                        Text(caseEvidence[selected].nextLead,
                          style: const TextStyle(color: AppColors.teal, height: 1.4)),
                      ],
                    ],
                  ),
                ));
                if (wide) return Row(children: [
                  Expanded(flex: 5, child: list),
                  const VerticalDivider(color: AppColors.muted),
                  Expanded(flex: 6, child: detail),
                ]);
                return Column(children: [
                  Expanded(flex: 3, child: list),
                  const Divider(color: AppColors.muted),
                  Expanded(flex: 2, child: detail),
                ]);
              })),
              const SizedBox(height: 8),
              const Text('Facts come from SQL. Memories, testimony, and Eli’s letter come from people.',
                style: TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          )),
        ),
      ),
    ));
  }

  void _showSchemaDialog() {
    if (_schema.isEmpty) return;
    String selected = _schema.first.name;
    showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(
      builder: (context, change) => Dialog(
        backgroundColor: AppColors.ink,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 610, maxHeight: 590),
          child: Padding(padding: const EdgeInsets.all(18), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.table_chart, color: AppColors.accent),
                const SizedBox(width: 8),
                const Expanded(child: Text('DATABASE SCHEMA', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900))),
                IconButton(onPressed: () => Navigator.pop(dialogContext), icon: const Icon(Icons.close)),
              ]),
              const Text('Choose a table to inspect its fields. Use these names in your SQL query.',
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 12),
              DropdownButton<String>(isExpanded: true, value: selected,
                items: [for (final table in _schema) DropdownMenuItem(value: table.name, child: Text(table.name, style: monoStyle(size: 14)))],
                onChanged: (v) { if (v != null) change(() => selected = v); },
              ),
              const SizedBox(height: 8),
              Expanded(child: SingleChildScrollView(child: _tableView(_schema.firstWhere((t) => t.name == selected)))),
              const SizedBox(height: 8),
              const Text('PK = primary key     FK = foreign key', style: TextStyle(color: AppColors.muted, fontSize: 12)),
            ],
          )),
        ),
      ),
    ));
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
    if (res == null) return 'Welcome, investigator! Basahin muna ang objective. Yung evidence ay galing sa actual SQL result mo.';
    if (res.outcome == 'correct') return 'Ang galing! You found verified evidence. Save it in your Case File and follow the next lead.';
    if ((_status?.attemptsRemaining ?? 1) == 0) return 'Mahirap ang query, pero hindi ibig sabihin na failed ka. Review the worked solution, then try the next investigation.';
    if (res.outcome == 'wrong_result') return 'Nag-run ang query, pero iba ang result sa goal. Check natin yung filter, columns, at order.';
    return 'Hindi pa tama. Basahin ang error at schema. One step at a time lang, kaya natin ito.';
  }

  Widget _mentorCard() => PixelPanel(
    color: const Color(0xF12D2947), borderColor: AppColors.lavender,
    padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
    child: SizedBox(height: 232, child: Row(children: [
      SizedBox(width: 190, height: 232,
        child: StagedPortrait(character: 'ms_liza_reyes', expression: _mentorMood)),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('MS. LIZA  •  MENTOR', style: titleStyle(size: 20)),
          const SizedBox(height: 8),
          Text(_mentorMessage, style: const TextStyle(color: AppColors.paper,
            fontSize: 16, height: 1.22, fontWeight: FontWeight.w600)),
        ])),
    ])),
  );

  // Compact left rail: instructions + a small lesson. The full schema is a modal.
  Widget _leftColumn(Challenge c, ChallengeStatus st, String scoreRule) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _mentorCard(),
      const SizedBox(height: 16),
      SectionLabel('INVESTIGATION ${widget.missionNumber.toString().padLeft(2, '0')} / ${widget.missionCount}'),
      Text(c.title, style: titleStyle(size: 26)),
      const SizedBox(height: 12),
      Text(c.briefing, style: const TextStyle(color: AppColors.paper, fontSize: 14, height: 1.4)),
      const SizedBox(height: 15),
      PixelPanel(borderColor: AppColors.accent, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionLabel('SQL OBJECTIVE'),
        Text(c.objective, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.4)),
      ])),
      const SizedBox(height: 12),
      PixelPanel(padding: const EdgeInsets.symmetric(horizontal: 8), child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 6),
        initiallyExpanded: widget.missionNumber == 1,
        title: Text('LEARN  •  ${c.concept}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.lessonText, style: const TextStyle(fontSize: 13, height: 1.4)),
          const SizedBox(height: 9),
          Container(width: double.infinity, padding: const EdgeInsets.all(8), color: AppColors.editorBg,
            child: SelectableText(c.exampleSql, style: monoStyle(size: 12))),
        ],
      )),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: _showSchemaDialog, icon: const Icon(Icons.table_view, size: 17),
        label: const Text('▤  OPEN TABLE REFERENCE'),
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.accent))),
      const SizedBox(height: 12),
      Text('${st.attemptsRemaining}/${st.maxAttempts} attempts remaining  •  ${st.hintsUsed}/${st.maxHints} hints used',
        style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      const SizedBox(height: 6),
      Text(scoreRule, style: const TextStyle(color: AppColors.muted, fontSize: 11, height: 1.3)),
    ]);
  }

  Widget _tableView(SchemaTable t) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.name, style: monoStyle(color: AppColors.teal, weight: FontWeight.bold, size: 16)),
      const SizedBox(height: 10),
      for (final col in t.columns)
        Container(margin: const EdgeInsets.only(bottom: 5), padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.panel, border: Border.all(color: AppColors.muted.withValues(alpha: 0.4))),
          child: Row(children: [
            Expanded(flex: 3, child: Text(col.name, style: monoStyle(size: 12, color: AppColors.paper, weight: FontWeight.bold))),
            Expanded(flex: 2, child: Text(col.type, style: monoStyle(size: 11, color: AppColors.muted))),
            if (col.isPrimaryKey) const Text('PK ', style: TextStyle(color: AppColors.accent, fontSize: 11)),
            if (col.references != null) const Text('FK', style: TextStyle(color: AppColors.teal, fontSize: 11)),
          ]),
        ),
    ]);
  }

  /// The 1280-pixel stage is scaled on phones. Open the SQL editor in an
  /// unscaled dialog so the Android on-screen keyboard stays usable.
  Future<void> _editSqlOnPhone() async {
    if (_running || (_status?.isCompleted ?? false)) return;
    final draft = TextEditingController(text: _editor.text);
    try {
      await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
        title: const Text('EDIT SQL — OFFLINE'),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        contentPadding: const EdgeInsets.all(12),
        content: SizedBox(width: 550, child: SingleChildScrollView(child: TextField(
          controller: draft, autofocus: true, minLines: 2, maxLines: 5,
          keyboardType: TextInputType.multiline, style: monoStyle(size: 15),
          decoration: const InputDecoration(hintText: 'SELECT ... FROM ...'),
        ))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('CANCEL')),
          FilledButton(onPressed: () {
            setState(() => _editor.text = draft.text);
            Navigator.pop(dialogContext);
          }, child: const Text('APPLY QUERY')),
        ],
      ));
    } finally {
      draft.dispose();
    }
  }

  // ---------- right column: editor, buttons, feedback, results ----------
  Widget _rightColumn(Challenge c, ChallengeStatus st) {
    final done = st.isCompleted;
    final res = _response;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('▸  DAVSU SQL TERMINAL   •   CTRL + ENTER'),
        CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.enter, control: true): _execute,
          },
          child: TextField(
            controller: _editor,
            enabled: !done,
            readOnly: _running || Platform.isAndroid,
            onTap: Platform.isAndroid ? _editSqlOnPhone : null, // unscaled mobile editor
            minLines: 7,
            maxLines: 11,
            keyboardType: TextInputType.multiline,
            style: monoStyle(size: 17),
            cursorColor: AppColors.accent,
            decoration: const InputDecoration(
              filled: true,
              fillColor: AppColors.editorBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(9)),
                borderSide: BorderSide(color: AppColors.accent, width: 2)),
              hintText: '-- Write your SELECT query here...',
              hintStyle: TextStyle(color: AppColors.muted),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (Platform.isAndroid) PixelButton(
              label: '✎ EDIT SQL', color: AppColors.lavender,
              onPressed: (done || _running) ? null : _editSqlOnPhone,
            ),
            PixelButton(label: _running ? 'RUNNING...' : '▶  RUN QUERY', onPressed: (done || _running) ? null : _execute),
            PixelButton(
              label: '✦  HINT (${st.hintsUsed}/${st.maxHints})',
              color: AppColors.teal,
              onPressed: (done || _running || st.hintsUsed >= st.maxHints) ? null : _useHint,
            ),
            PixelButton(
              label: '↻  RESET QUERY',
              color: AppColors.paper,
              onPressed: (done || _running) ? null : () => setState(() => _editor.text = c.starterSql),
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
            borderColor: AppColors.teal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Hints'),
                for (var i = 0; i < _hints.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('${i + 1}. ${_hints[i]}', style: const TextStyle(height: 1.4)),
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
            SectionLabel('Your result: ${res.result!.rowCount} row(s)${res.result!.truncated ? ' (showing first 200)' : ''}'),
            ResultTable(result: res.result!),
          ],
          if (res.solution != null) ...[
            const SizedBox(height: 16),
            PixelPanel(
              borderColor: AppColors.coral,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Worked solution'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    color: AppColors.editorBg,
                    child: SelectableText(res.solution!.sql, style: monoStyle()),
                  ),
                  const SizedBox(height: 8),
                  Text(res.solution!.explanation, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ],
        ],
        if (done) ...[
          const SizedBox(height: 16),
          PixelPanel(borderColor: AppColors.teal,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('CASE EVIDENCE UNLOCKED'),
              Text(caseEvidence[widget.missionNumber - 1].title,
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text(caseEvidence[widget.missionNumber - 1].fact,
                style: const TextStyle(color: AppColors.paper, height: 1.35)),
              const SizedBox(height: 5),
              Text('What it DOES NOT prove: ${caseEvidence[widget.missionNumber - 1].limit}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.35)),
            ])),
          const SizedBox(height: 16),
          PixelPanel(
            borderColor: AppColors.success,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    st.solutionRevealed
                        ? 'Mission finished with the solution. Score: ${st.score} / ${st.maxScore}'
                        : 'Mission complete! Score: ${st.score} / ${st.maxScore}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                PixelButton(
                  label: widget.missionNumber >= widget.missionCount ? 'VIEW FINAL STORY' : 'CONTINUE STORY',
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
      borderColor: color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(res.feedback.title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color)),
                const SizedBox(height: 4),
                Text(res.feedback.message, style: const TextStyle(height: 1.4)),
                if (res.feedback.detail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: AppColors.editorBg,
                    child: SelectableText('SQLite says: ${res.feedback.detail}', style: monoStyle(size: 13, color: AppColors.muted)),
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
      body = Center(child: PixelPanel(color: const Color(0xF126243D),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_loadError!, style: const TextStyle(color: AppColors.error, fontSize: 20)),
          const SizedBox(height: 18),
          PixelButton(label: 'RETRY LOCAL DATA', onPressed: _load),
        ])));
    } else if (bundle == null || status == null) {
      body = const Center(child: CircularProgressIndicator(color: AppColors.accent));
    } else {
      body = Padding(padding: const EdgeInsets.fromLTRB(18, 7, 18, 15),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(width: 435, child: PixelPanel(
            color: const Color(0xF0181B31), borderColor: AppColors.lavender,
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(child: _leftColumn(bundle.challenge, status, bundle.scoreRule)))),
          const SizedBox(width: 18),
          Expanded(child: PixelPanel(
            color: const Color(0xF21B1D35), borderColor: AppColors.accent,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: SingleChildScrollView(child: _rightColumn(bundle.challenge, status)))),
        ]),
      );
    }

    return Stack(children: [
      const GameBackground('mission'),
      Container(color: const Color(0xB9121428)),
      AnimatedBuilder(animation: _shake, builder: (context, child) => Transform.translate(
        offset: Offset(GameAudio.instance.reducedMotion ? 0 :
          math.sin(_shake.value * math.pi * 8) * (1 - _shake.value) * 13, 0),
        child: child,
      ), child: Column(children: [
        Container(height: 65, padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: const BoxDecoration(color: Color(0xF316192E),
            border: Border(bottom: BorderSide(color: AppColors.accent, width: 2))),
          child: Row(children: [
            TextButton.icon(onPressed: widget.onExit, icon: const Icon(Icons.arrow_back, size: 20),
              label: const Text('TITLE')),
            const SizedBox(width: 8),
            TextButton.icon(onPressed: _showCaseFile, icon: const Icon(Icons.folder_open, size: 20),
              label: const Text('CASE FILE')),
            const SizedBox(width: 8),
            TextButton.icon(onPressed: _schema.isEmpty ? null : _showSchemaDialog,
              icon: const Icon(Icons.table_view, size: 20), label: const Text('SCHEMA')),
            const Spacer(),
            Text('INVESTIGATION ${widget.missionNumber.toString().padLeft(2, '0')} / ${widget.missionCount}',
              style: titleStyle(size: 23)),
            if (status != null) ...[
              const SizedBox(width: 22),
              for (var i = 0; i < status.maxAttempts; i++) Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(i < status.attemptsRemaining ? Icons.favorite : Icons.favorite_border,
                  size: 21, color: i < status.attemptsRemaining ? AppColors.coral : AppColors.muted),
              ),
            ],
            const SizedBox(width: 15),
            IconButton(onPressed: () => showGameSettings(context), tooltip: 'Settings',
              icon: const Icon(Icons.settings, color: AppColors.accent, size: 23)),
          ]),
        ),
        Expanded(child: body),
      ])),
    ]);
  }
}
