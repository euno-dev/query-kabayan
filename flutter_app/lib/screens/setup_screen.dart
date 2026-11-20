import 'package:flutter/material.dart';

import '../api_service.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../widgets/pixel_art.dart';
import '../widgets/pixel_ui.dart';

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

  Widget _character(String value, String name, String description, PixelSprite sprite) {
    final selected = _avatar == value;
    return InkWell(
      onTap: _busy ? null : () => setState(() => _avatar = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 400, height: 440,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? const Color(0xED403350) : const Color(0xDE25263E),
          border: Border.all(color: selected ? AppColors.accent : AppColors.lavender, width: selected ? 4 : 2),
          boxShadow: selected ? const [BoxShadow(color: Color(0x88693E5A), blurRadius: 24)] : null,
        ),
        child: Stack(children: [
          Positioned(top: 5, left: 15, right: 15, height: 302,
            child: Center(child: GamePortrait(character: value == 'boy' ? 'gabo' : 'jodi',
              fallback: sprite, expression: 'happy', size: 202))),
          Positioned(bottom: 0, left: 0, right: 0, height: 152,
            child: Container(padding: const EdgeInsets.fromLTRB(17, 8, 17, 6),
              decoration: BoxDecoration(color: const Color(0xF0151A2E), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11)),
                border: Border(top: BorderSide(color: selected ? AppColors.accent : AppColors.lavender, width: 2))),
              child: Column(children: [
                Text(name, style: titleStyle(size: 28)),
                const SizedBox(height: 5),
                Text(description, textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.paper, fontSize: 14, height: 1.15)),
                const SizedBox(height: 5),
                Text(selected ? '✦ SELECTED ✦' : 'TAP TO SELECT',
                  style: TextStyle(color: selected ? AppColors.success : AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
              ])),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
    const GameBackground('setup'),
    Container(color: const Color(0xA514142B)),
    Positioned(top: 30, left: 0, right: 0,
      child: Column(children: [
        Text('Choose Your Perspective', style: titleStyle(size: 45)),
        const Text('One friendship, two ways of seeing the truth.',
          style: TextStyle(color: AppColors.paper, fontSize: 19)),
      ])),
    Positioned(top: 120, left: 200, right: 200,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _character('boy', 'GABO', 'Curious, practical, and determined to find the missing answer.', Sprites.boy),
        _character('girl', 'JODI', 'Observant, empathetic, and determined to see the whole story.', Sprites.girl),
      ])),
    if (_error != null) Positioned(bottom: 82, left: 250, right: 250,
      child: Center(child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 16)))),
    Positioned(left: 486, width: 308, bottom: 24,
      child: PixelButton(label: _busy ? 'SAVING...' : 'CONFIRM CHARACTER ▶',
        onPressed: _busy ? null : _continue)),
  ]);
}
