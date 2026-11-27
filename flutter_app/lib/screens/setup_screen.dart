import 'package:flutter/material.dart';

import '../api_service.dart';
import '../theme.dart';
import '../asset_paths.dart';
import '../widgets/game_art.dart';
import '../widgets/staged_portrait.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.api, required this.playerId,
    required this.initialName, required this.initialAvatar, required this.onDone});
  final ApiService api;
  final int playerId;
  final String initialName;
  final String initialAvatar;
  final Future<void> Function(String name, String avatar) onDone;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late String _avatar = widget.initialAvatar == 'girl' ? 'girl' : 'boy';
  bool _busy = false;
  String? _error;

  Future<void> _continue() async {
    final name = _avatar == 'girl' ? 'Jodi' : 'Gabo';
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.saveProfile(widget.playerId, name, _avatar);
      await widget.onDone(name, _avatar);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _character(String avatar, String name, StageSide side) {
    final selected = _avatar == avatar;
    return Semantics(
      selected: selected,
      button: true,
      label: name,
      child: InkWell(
        onTap: _busy ? null : () => setState(() => _avatar = avatar),
        focusColor: AppColors.seafoam.withValues(alpha: .18),
        child: ExcludeSemantics(
          child: Stack(fit: StackFit.expand, children: [
            // Jodi's source crop has less headroom than Gabo's.
            Positioned.fill(top: avatar == 'girl' ? 24 : 0, bottom: 18, child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.white, Colors.transparent], stops: [.80, 1],
              ).createShader(bounds),
              child: StagedPortrait(character: name.toLowerCase(), expression: 'front', side: side),
            )),
            Align(alignment: Alignment.bottomCenter, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(color: selected ? AppColors.glassHover : AppColors.glass,
                border: Border.all(color: selected ? AppColors.seafoam : AppColors.glassEdge),
                borderRadius: BorderRadius.circular(18)),
              child: Text(name, style: const TextStyle(fontSize: 25, color: AppColors.paper)),
            )),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isJodi = _avatar == 'girl';
    final name = isJodi ? 'Jodi' : 'Gabo';
    return Stack(fit: StackFit.expand, children: [
      const GameBackground('setup'),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.centerLeft, end: Alignment.centerRight,
        colors: [Color(0xF318242B), Color(0xDB18242B), Color(0x0018242B)],
        stops: [0, .26, .64],
      ))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.bottomCenter, end: Alignment.topCenter,
        colors: [Color(0xF018242B), Color(0x0018242B)], stops: [0, .32],
      ))),
      Positioned(left: 56, top: 94, width: 350, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.rotate(angle: -.055, child: Container(width: 180, height: 110, padding: const EdgeInsets.fromLTRB(5, 5, 5, 13), color: const Color(0xFFEAE0CB), child: Image.asset(AssetPaths.card('friends_photo')!, fit: BoxFit.cover, filterQuality: FilterQuality.none))),
          const SizedBox(height: 28),
          const Text('Choose your\nperspective', style: TextStyle(
            color: AppColors.paper, fontSize: 42, height: 1.08)),
          const SizedBox(height: 32),
          Text(isJodi ? '“Tabingi na naman. May tape pa kaya sa drawer ni Eli?”'
              : '“Teka, tabingi yung banner. Kita sa litrato, ’no?”',
            style: const TextStyle(color: AppColors.paper, fontSize: 23, height: 1.35)),
          const SizedBox(height: 36),
          FilledButton(
            onPressed: _busy ? null : _continue,
            style: FilledButton.styleFrom(backgroundColor: AppColors.glass,
              foregroundColor: AppColors.paper, minimumSize: const Size(224, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
            child: Text(_busy ? 'Saving…' : 'Play as $name'),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: const TextStyle(color: AppColors.seafoam))),
        ],
      )),
      Positioned(left: 430, right: 30, bottom: 38, height: 480, child: Row(children: [
        Expanded(child: _character('boy', 'Gabo', StageSide.left)),
        const SizedBox(width: 12),
        Expanded(child: _character('girl', 'Jodi', StageSide.right)),
      ])),
    ]);
  }
}
