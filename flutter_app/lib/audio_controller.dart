import 'package:audioplayers/audioplayers.dart';

/// Music and UI effects are separately controlled.
/// Playback errors (such as browser autoplay restrictions) never block the game.
enum GameTrack { menu, storyOpening, gameplay, suspense, emotional, result, resolution }

class GameAudio {
  GameAudio._();
  static final GameAudio instance = GameAudio._();

  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _effectPlayer = AudioPlayer();
  final AudioPlayer _clickPlayer = AudioPlayer();
  double musicVolume = .46;
  double effectsVolume = .65;
  bool reducedMotion = false;
  GameTrack? _currentTrack;
  int _trackChange = 0;
  bool _active = true;
  Future<void> _silencing = Future.value();

  Future<void> setActive(bool active) async {
    if (_active == active) return;
    _active = active;
    ++_trackChange;
    if (!active) {
      _silencing = Future.wait([
        _musicPlayer.stop(), _effectPlayer.stop(), _clickPlayer.stop(),
      ]).then<void>((_) {}).catchError((Object _) {});
      await _silencing;
    } else if (_currentTrack != null) {
      await playTrack(_currentTrack!, force: true);
    }
  }

  static const _tracks = <GameTrack, String>{
    GameTrack.menu: 'after_class.wav',
    GameTrack.storyOpening: 'menu.mp3',
    GameTrack.gameplay: 'gameplay.mp3',
    GameTrack.suspense: 'suspense.mp3',
    GameTrack.emotional: 'emotional.mp3',
    GameTrack.result: 'result.mp3',
    GameTrack.resolution: 'resolution.mp3',
  };

  Future<void> playTrack(GameTrack track, {bool force = false}) async {
    if (track == _currentTrack && !force && _musicPlayer.state == PlayerState.playing) return;
    final change = ++_trackChange;
    _currentTrack = track;
    await _silencing;
    if (!_active || change != _trackChange) return;
    try {
      if (_musicPlayer.state == PlayerState.playing) {
        // Short fade-out so a flashback never cuts the suspense cue abruptly.
        for (final factor in <double>[0.65, 0.30, 0.0]) {
          if (change != _trackChange) return;
          await _musicPlayer.setVolume(musicVolume * factor);
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
      if (change != _trackChange) return;
      await _musicPlayer.stop();
      if (musicVolume <= 0) return;
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(0);
      if (!_active || change != _trackChange) return;
      await _musicPlayer.play(AssetSource('audio/${_tracks[track]}'));
      // Gentle fade-in; the game works even if the browser blocks autoplay.
      for (var step = 1; step <= 5; step++) {
        if (change != _trackChange) return;
        await _musicPlayer.setVolume(musicVolume * step / 5);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    } catch (_) { /* Keep game playable if audio is unavailable. */ }
  }

  Future<void> setMusicVolume(double value) async {
    musicVolume = value.clamp(0, 1).toDouble();
    try {
      await _musicPlayer.setVolume(musicVolume);
      if (musicVolume > 0 && _currentTrack != null && _musicPlayer.state != PlayerState.playing) {
        await playTrack(_currentTrack!, force: true);
      }
    } catch (_) {}
  }

  Future<void> setEffectsVolume(double value) async {
    effectsVolume = value.clamp(0, 1).toDouble();
    try { await _effectPlayer.setVolume(effectsVolume); await _clickPlayer.setVolume(effectsVolume * .60); } catch (_) {}
  }

  Future<void> click() async {
    if (!_active || effectsVolume <= 0) return;
    try {
      await _clickPlayer.stop();
      await _clickPlayer.setVolume(effectsVolume * .55);
      if (!_active) return;
      await _clickPlayer.play(AssetSource('audio/click.mp3'));
    } catch (_) {}
  }

  Future<void> success() => _effect('correct.mp3');
  Future<void> failure() => _effect('incorrect.mp3');

  Future<void> _effect(String asset) async {
    if (!_active || effectsVolume <= 0) return;
    try {
      await _effectPlayer.stop();
      await _effectPlayer.setVolume(effectsVolume);
      if (!_active) return;
      await _effectPlayer.play(AssetSource('audio/$asset'));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _musicPlayer.dispose();
    await _effectPlayer.dispose();
    await _clickPlayer.dispose();
  }
}
