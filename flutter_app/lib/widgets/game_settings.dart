import 'dart:ui' show AppExitType;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio_controller.dart';
import '../theme.dart';
import 'pixel_ui.dart';

/// Settings are session-wide and do not require new database tables.
Future<void> showGameSettings(BuildContext context, {VoidCallback? onReturnToTitle}) => showDialog<void>(
  context: context,
  builder: (context) => StatefulBuilder(
    builder: (context, setLocal) {
      final audio = GameAudio.instance;
      final canQuit = !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.windows);

      Future<void> leave({required bool quit}) async {
        final label = quit ? 'Quit Game' : 'Back to Title';
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (confirmation) => AlertDialog(
            title: Text(quit ? 'Quit the game?' : 'Return to the title screen?'),
            content: const Text('You can continue from your last saved checkpoint.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(confirmation, false),
                child: const Text('Cancel'),
              ),
              PixelButton(
                label: label,
                onPressed: () => Navigator.pop(confirmation, true),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        Navigator.pop(context);
        if (!quit) {
          onReturnToTitle?.call();
        } else if (defaultTargetPlatform == TargetPlatform.android) {
          await SystemNavigator.pop();
        } else {
          await ServicesBinding.instance.exitApplication(AppExitType.required);
        }
      }

      return Dialog(
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: SizedBox(
          width: 490,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('DAVSU  •  GAME SETTINGS'),
                Text('Sounds & comfort', style: titleStyle(size: 25)),
                const SizedBox(height: 16),
                Text(
                  'BACKGROUND MUSIC  ${(audio.musicVolume * 100).round()}%',
                  style: const TextStyle(color: AppColors.paper),
                ),
                Slider(
                  value: audio.musicVolume,
                  activeColor: AppColors.accent,
                  onChanged: (v) {
                    setLocal(() => audio.musicVolume = v);
                    audio.setMusicVolume(v);
                  },
                ),
                Text(
                  'SOUND EFFECTS  ${(audio.effectsVolume * 100).round()}%',
                  style: const TextStyle(color: AppColors.paper),
                ),
                Slider(
                  value: audio.effectsVolume,
                  activeColor: AppColors.accent,
                  onChanged: (v) {
                    setLocal(() => audio.effectsVolume = v);
                    audio.setEffectsVolume(v);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reduce screen shake and motion'),
                  value: audio.reducedMotion,
                  activeThumbColor: AppColors.accent,
                  onChanged: (v) => setLocal(() => audio.reducedMotion = v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (onReturnToTitle != null)
                      PixelButton(label: 'Back to Title', onPressed: () => leave(quit: false)),
                    if (canQuit)
                      PixelButton(label: 'Quit Game', onPressed: () => leave(quit: true)),
                    PixelButton(label: 'Done', onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  ),
);
