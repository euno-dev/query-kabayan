import 'package:flutter/material.dart';

import '../api_service.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../widgets/staged_portrait.dart';
import '../widgets/pixel_ui.dart';
import '../widgets/game_settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api, required this.onStart});
  final ApiService api;
  final VoidCallback onStart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ServerHealth? _health;
  bool _hasProgress = false;

  @override
  void initState() { super.initState(); _check(); }

  Future<void> _check() async {
    setState(() => _health = null);
    final health = await widget.api.health();
    var progressExists = false;
    if (health == ServerHealth.ok) {
      try {
        final progress = await widget.api.getProgress(1);
        progressExists = progress != null && progress.challenges.isNotEmpty;
      } on ApiException { /* Health is independent of saved progress. */ }
    }
    if (mounted) setState(() { _health = health; _hasProgress = progressExists; });
  }

  void _showHowToPlay() => showDialog<void>(context: context, builder: (c) => AlertDialog(
    title: Text('Welcome to DAVSU', style: titleStyle(size: 27)),
    content: const SizedBox(width: 480, child: Text(
      'Choose Gabo or Jodi and follow twenty story-connected SQL investigations. '
      'Each query runs against a real SQLite practice database on your device.\n\n'
      'Inspect the mission objective and database schema; write a SELECT query and press EXECUTE. '
      'Hints guide your learning, and every clue moves Eli’s story forward.\n\n'
      'Incorrect queries cost an attempt, but the story can always continue using a worked solution.')),
    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('GOT IT'))],
  ));

  void _showCredits() => showDialog<void>(context: context, builder: (c) => AlertDialog(
    title: Text('Credits', style: titleStyle(size: 27)),
    content: const SizedBox(width: 440, child: Text(
      'Query, Kabayan! — The Records We Leave Behind\n'
      'A fictional DAVSU campus mystery about friendship, memory, and learning SQL.\n\n'
      'Artwork: Original game art.\n'
      'Music and effects: User-supplied tracks.\n'
      'Technology: Flutter • Dart • SQLite (fully offline).')),
    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('CLOSE'))],
  ));

  @override
  Widget build(BuildContext context) {
    final status = switch (_health) {
      null => 'OPENING LOCAL DATABASE…',
      ServerHealth.ok => 'OFFLINE  •  READY TO PLAY',
      ServerHealth.databaseProblem => 'LOCAL DATABASE ERROR',
      ServerHealth.offline => 'LOCAL DATA UNAVAILABLE',
    };
    final color = _health == ServerHealth.ok ? AppColors.success :
      _health == null ? AppColors.muted : AppColors.error;
    return Stack(children: [
      const GameBackground('title'),
      Container(decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0x6611192B), Color(0xA31B1732), Color(0xCB141526)],
        stops: [0, .52, 1],
      ))),
      // Two non-overlapping scenic portraits. Never cover the centered menu.
      Positioned(left: -10, bottom: 0, width: 450, height: 535,
        child: const StagedPortrait(character: 'gabo', expression: 'happy')),
      Positioned(right: -10, bottom: 0, width: 450, height: 535,
        child: const StagedPortrait(character: 'jodi', expression: 'happy')),
      Positioned(top: 30, left: 360, width: 560,
        child: Column(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 7),
            decoration: BoxDecoration(color: const Color(0xDF27223D), borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.accent, width: 1.5)),
            child: const Text('✦  DAVSU  •  A FILIPINO SQL MYSTERY  ✦',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.paper, letterSpacing: 1.1))),
          const SizedBox(height: 20),
          Text('Query,\nKabayan!', textAlign: TextAlign.center,
            style: titleStyle(size: 90).copyWith(height: .86,
              shadows: const [Shadow(color: Color(0xFF231126), offset: Offset(5, 7), blurRadius: 1),
                Shadow(color: Color(0xFFA55E62), blurRadius: 17)])),
          const SizedBox(height: 10),
          Text('THE RECORDS WE LEAVE BEHIND', style: titleStyle(size: 23, color: AppColors.paper)),
        ])),
      Positioned(left: 475, width: 330, top: 348,
        child: Column(children: [
          PixelButton(label: _hasProgress ? '▶  CONTINUE CASE' : '▶  START GAME',
            onPressed: _health == ServerHealth.ok ? widget.onStart : null),
          const SizedBox(height: 11),
          PixelButton(label: '📖  HOW TO PLAY', color: AppColors.lavender, onPressed: _showHowToPlay),
          const SizedBox(height: 11),
          PixelButton(label: '⚙  SETTINGS', color: AppColors.paper,
            onPressed: () => showGameSettings(context)),
          const SizedBox(height: 11),
          PixelButton(label: '✦  CREDITS', color: AppColors.lavender, onPressed: _showCredits),
        ])),
      Positioned(left: 414, right: 414, bottom: 16,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: const Color(0xE916182E),
            borderRadius: BorderRadius.circular(10), border: Border.all(color: color, width: 1.5)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.circle, color: color, size: 10),
            const SizedBox(width: 8),
            Text(status, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold)),
            if (_health == ServerHealth.offline || _health == ServerHealth.databaseProblem) ...[
              const SizedBox(width: 5),
              TextButton(onPressed: _check, child: const Text('RETRY')),
            ],
          ])),
      ),
    ]);
  }
}
