import 'package:flutter/material.dart';

import '../audio_controller.dart';
import '../theme.dart';
import 'pixel_ui.dart';

/// Settings are session-wide and do not require new database tables.
Future<void> showGameSettings(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => StatefulBuilder(
    builder: (context, setLocal) {
      final audio = GameAudio.instance;
      return Dialog(
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.accent, width: 3),
        ),
        child: SizedBox(
          width: 490,
          child: Padding(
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
                Align(
                  alignment: Alignment.centerRight,
                  child: PixelButton(
                    label: 'DONE',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  ),
);
