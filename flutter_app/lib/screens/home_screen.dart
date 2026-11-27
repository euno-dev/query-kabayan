import 'package:flutter/material.dart';

import '../api_service.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../audio_controller.dart';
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

  bool _restarting = false;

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

  Future<void> _restart() async {
    if (_restarting) return;
    if (_hasProgress) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Restart this case?'),
          content: const Text('Your scores, attempts, and mission progress will be cleared. You can choose either character and begin again.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Keep playing')),
            FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Restart case')),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _restarting = true);
    try {
      await widget.api.restartCase(1);
      if (!mounted) return;
      setState(() => _hasProgress = false);
      widget.onStart();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couldn’t restart the case. Please try again.')));
    } finally {
      if (mounted) setState(() => _restarting = false);
    }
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

  Widget _menuItem(String label, VoidCallback? action) => TextButton(
    onPressed: action == null ? null : () { GameAudio.instance.click(); action(); },
    style: TextButton.styleFrom(
      foregroundColor: AppColors.paper, alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      minimumSize: const Size(250, 48), shape: const RoundedRectangleBorder(),
      textStyle: const TextStyle(fontFamily: gameFontFamily, fontSize: 23),
    ),
    child: Text(label),
  );

  @override
  Widget build(BuildContext context) {
    final ready = _health == ServerHealth.ok && !_restarting;
    return Stack(children: [
      const GameBackground('title'),
      const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
          colors: [Color(0xAB18242B), Color(0x7818242B), Colors.transparent], stops: [0, .28, .58]),
      ))),
      const Positioned(left: 66, top: 62, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Query, Kabayan!', style: TextStyle(fontSize: 50, height: 1.1, color: AppColors.paper)),
          SizedBox(height: 9),
          Text('The Records We Leave Behind', style: TextStyle(fontSize: 18, color: AppColors.seafoam)),
      ])),
      Positioned(left: 56, bottom: 68, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _menuItem(_hasProgress ? 'Continue case' : 'Start game', ready ? widget.onStart : null),
        _menuItem('Restart case', ready ? _restart : null),
        _menuItem('How to play', _showHowToPlay),
        _menuItem('Settings', () => showGameSettings(context)),
        _menuItem('Credits', _showCredits),
      ])),
      if (_health != ServerHealth.ok)
        Positioned(left: 68, bottom: 15, child: Row(children: [
          Text(_health == null ? 'Opening local database…' : 'Local data unavailable'),
          if (_health != null) TextButton(onPressed: _check, child: const Text('Retry')),
        ])),
    ]);
  }
}
