import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api_service.dart';
import 'audio_controller.dart';
import 'widgets/game_viewport.dart';
import 'models.dart';
import 'screens/complete_screen.dart';
import 'screens/home_screen.dart';
import 'screens/mission_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/story_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  } catch (_) {
    // Browser targets cannot always control device orientation. The viewport
    // still enforces a landscape game stage and shows a rotate prompt.
  }
  runApp(const QueryKabayanApp());
}

class QueryKabayanApp extends StatelessWidget {
  const QueryKabayanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Query, Kabayan!',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const Scaffold(body: SafeArea(
        child: GameViewport(child: GameRoot()),
      )),
    );
  }
}

enum GameStage { home, setup, story, mission, complete }

/// Holds the simple game state and decides which screen to show.
class GameRoot extends StatefulWidget {
  const GameRoot({super.key});

  @override
  State<GameRoot> createState() => _GameRootState();
}

class _GameRootState extends State<GameRoot> with WidgetsBindingObserver {
  int playerId = 1; // single on-device player (no network identity)
  final ApiService _api = ApiService();

  GameStage _stage = GameStage.home;
  String _name = '';
  String _avatar = 'boy';
  bool? _photoFaceUp;
  List<CourseChallenge> _course = [];
  int _index = 0;
  int _storyChapter = 0;
  bool _resumeRecap = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    didChangeAppLifecycleState(WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) GameAudio.instance.playTrack(GameTrack.menu);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    GameAudio.instance.setActive(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GameAudio.instance.setActive(false);
    super.dispose();
  }

  void _updateTrack() {
    final track = switch (_stage) {
      GameStage.home || GameStage.setup => GameTrack.menu,
      GameStage.mission => _index >= 12 ? GameTrack.suspense : GameTrack.gameplay,
      GameStage.complete => GameTrack.emotional,
      GameStage.story => _storyChapter >= 19 ? GameTrack.emotional :
        (_storyChapter >= 5 ? GameTrack.suspense : GameTrack.storyOpening),
    };
    GameAudio.instance.playTrack(track);
  }

  Future<void> _openSetup() async {
    try {
      playerId = await _api.ensureGuest();
      final p = await _api.getProgress(playerId);
      _photoFaceUp = await _api.getPhotoChoice(playerId);
      if (p != null) {
        _name = p.displayName == 'Guest' ? '' : p.displayName;
        _avatar = p.avatarChoice;
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (mounted) {
      setState(() => _stage = GameStage.setup);
      _updateTrack();
    }
  }

  Future<void> _afterSetup(String name, String avatar) async {
    final course = await _api.getCourse();
    if (course.length != 20) {
      throw ApiException('Expected 20 offline missions, found ${course.length}. Check the bundled SQLite assets.');
    }
    final progress = await _api.getProgress(playerId);
    final firstOpen = course.indexWhere((c) => progress == null || !progress.isDone(c.challengeId));
    if (!mounted) return;
    setState(() {
      _name = name;
      _avatar = avatar;
      _course = course;
      if (firstOpen == -1) {
        _stage = GameStage.complete;
      } else {
        _index = firstOpen;
        _resumeRecap = firstOpen > 0;
        _storyChapter = firstOpen;
        _stage = GameStage.story; // recap on resume, prologue on a new case
      }
    });
    _updateTrack();
  }

  void _nextMission() {
    // Called only after the mission screen confirms completion/solution reveal.
    setState(() {
      _resumeRecap = false;
      _storyChapter = _index + 1;
      _stage = GameStage.story;
    });
    _updateTrack();
  }

  void _returnToTitle() {
    setState(() => _stage = GameStage.home);
    _updateTrack();
  }

  void _afterStory() {
    setState(() {
      if (_resumeRecap) {
        _resumeRecap = false;
        _stage = GameStage.mission;
      } else if (_storyChapter > 0) {
        if (_index + 1 < _course.length) {
          _index++;
          _stage = GameStage.mission;
        } else {
          _stage = GameStage.complete;
        }
      } else {
        _stage = GameStage.mission;
      }
    });
    _updateTrack();
  }

  @override
  Widget build(BuildContext context) {
    final Widget screen;
    switch (_stage) {
      case GameStage.home:
        screen = HomeScreen(api: _api, onStart: _openSetup);
      case GameStage.setup:
        screen = SetupScreen(
          api: _api,
          playerId: playerId,
          initialName: _name,
          initialAvatar: _avatar,
          onDone: _afterSetup,
        );
      case GameStage.story:
        screen = StoryScreen(
          playerName: _name,
          avatar: _avatar,
          chapter: _storyChapter,
          recap: _resumeRecap,
          photoFaceUp: _photoFaceUp,
          onReturnToTitle: _returnToTitle,
          onPhotoChoice: (faceUp) async {
            await _api.savePhotoChoice(playerId, faceUp);
            if (mounted) setState(() => _photoFaceUp = faceUp);
          },
          onDone: _afterStory,
        );
      case GameStage.mission:
        screen = MissionScreen(
          key: ValueKey(_course[_index].challengeId),
          api: _api,
          playerId: playerId,
          challengeId: _course[_index].challengeId,
          missionNumber: _index + 1,
          missionCount: _course.length,
          onNext: _nextMission,
          onExit: _returnToTitle,
        );
      case GameStage.complete:
        screen = CompleteScreen(
          api: _api,
          playerId: playerId,
          course: _course,
          onBackToTitle: _returnToTitle,
        );
    }
    return AnimatedSwitcher(
      duration: Duration(milliseconds: GameAudio.instance.reducedMotion ? 0 : 480),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.015, 0.025), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: SizedBox.expand(key: ValueKey('${_stage.name}-${_stage == GameStage.story ? _storyChapter : (_stage == GameStage.mission ? _index : '')}'), child: screen),
    );
  }
}
