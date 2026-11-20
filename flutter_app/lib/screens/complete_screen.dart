import 'package:flutter/material.dart';

import '../api_service.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../widgets/pixel_ui.dart';

class CompleteScreen extends StatefulWidget {
  const CompleteScreen({super.key, required this.api, required this.playerId,
    required this.course, required this.onBackToTitle});
  final ApiService api;
  final int playerId;
  final List<CourseChallenge> course;
  final VoidCallback onBackToTitle;

  @override
  State<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends State<CompleteScreen> {
  Progress? _progress;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final p = await widget.api.getProgress(widget.playerId);
      if (mounted) setState(() => _progress = p);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  String _scoreText(Progress p, int id) {
    for (final c in p.challenges) {
      if (c.challengeId == id) return c.solutionRevealed ? '${c.score} (guided)' : '${c.score}';
    }
    return '—';
  }

  void _allScores() {
    if (_progress == null) return;
    showDialog<void>(context: context, builder: (c) => Dialog(
      backgroundColor: AppColors.ink,
      child: SizedBox(width: 680, height: 565,
        child: PixelPanel(color: AppColors.ink, borderColor: AppColors.accent,
          child: Column(children: [
            Row(children: [
              Expanded(child: Text('ALL TWENTY INVESTIGATIONS', style: titleStyle(size: 23))),
              IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close)),
            ]),
            Expanded(child: ListView(children: [
              for (var i = 0; i < widget.course.length; i++)
                Padding(padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(children: [
                    Text('${i + 1}.', style: monoStyle(size: 14)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(widget.course[i].title, style: const TextStyle(fontSize: 16))),
                    Text('${_scoreText(_progress!, widget.course[i].challengeId)} pts',
                      style: monoStyle(size: 13, color: AppColors.success)),
                  ])),
            ])),
          ]),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = _progress;
    return Stack(children: [
      const GameBackground('memorial'),
      Container(color: const Color(0x8E18162C)),
      Positioned(top: 35, left: 0, right: 0,
        child: Column(children: [
          Text('CASE CLOSED  •  A PROMISE CONTINUES', style: titleStyle(size: 22)),
          const SizedBox(height: 4),
          Text('The Records We Leave Behind', style: titleStyle(size: 48)),
        ])),
      Positioned(top: 143, left: 75, right: 75, bottom: 85,
        child: PixelPanel(color: const Color(0xF01D2038), borderColor: AppColors.accent,
          padding: const EdgeInsets.all(22),
          child: Row(children: [
            Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionLabel('OUR FIRST-YEAR PHOTOGRAPH'),
              Expanded(child: Center(child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.paper,
                  border: Border.all(color: AppColors.accent, width: 2)),
                child: Image.asset('assets/art/story/friends_photo.png', fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) => const Text('DAVSU FRIENDS PHOTO'))))),
              const SizedBox(height: 9),
              const Text('“Some records end. The promises we keep go on.”',
                style: TextStyle(color: AppColors.accent, fontSize: 18, fontStyle: FontStyle.italic)),
            ])),
            const SizedBox(width: 24),
            Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('For Eli', style: titleStyle(size: 35)),
              const SizedBox(height: 11),
              const Text('Twenty investigations brought the friends closer to the truth. '
                'The roster could not tell Eli’s whole story. His kindness, his struggles, and his unfinished '
                'peer-support proposal live on in the people who remember him.',
                style: TextStyle(color: AppColors.paper, height: 1.35, fontSize: 19)),
              const SizedBox(height: 15),
              const Text('Gabo, Jodi and Miguel choose to carry his promise forward—'
                'not by rewriting the past, but by showing up for the next student who needs help.',
                style: TextStyle(color: AppColors.paper, height: 1.35, fontSize: 18)),
              const Spacer(),
              if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.error)),
              if (p == null && _error == null) const LinearProgressIndicator(color: AppColors.accent),
              if (p != null) ...[
                Text('YOUR INVESTIGATION SCORE', style: titleStyle(size: 19)),
                Text('${p.totalScore} / ${widget.course.length * 100}',
                  style: titleStyle(size: 37, color: AppColors.success)),
                const Text('Score measures SQL practice, not the worth of the story you uncovered.',
                  style: TextStyle(color: AppColors.muted, fontSize: 15)),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: _allScores, icon: const Icon(Icons.list_alt),
                  label: const Text('VIEW MISSION SCORES')),
              ],
            ])),
          ]),
        )),
      Positioned(left: 478, width: 324, bottom: 22,
        child: PixelButton(label: 'RETURN TO TITLE  ▶', onPressed: widget.onBackToTitle)),
    ]);
  }
}
