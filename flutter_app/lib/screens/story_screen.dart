import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../story_data.dart';
import '../audio_controller.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../widgets/staged_portrait.dart';

/// Scripted visual novel scenes. The SQL mission remains the authoritative
/// source of query results; dialogue choices change reactions, not grading.
class StoryScreen extends StatefulWidget {
  const StoryScreen({
    super.key,
    required this.playerName,
    required this.avatar,
    required this.onDone,
    this.chapter = 0,
    this.recap = false,
  });

  final String playerName;
  final String avatar;
  final VoidCallback onDone;
  final int chapter; // 0 = prologue; 1..20 = post-mission scenes
  final bool recap; // a brief review when continuing a saved campaign

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int _index = 0;
  int _visibleCharacters = 0;
  Timer? _typewriter;
  final ScrollController _dialogueScroll = ScrollController();
  bool _instantText = false;
  final Map<int, StoryChoice> _selectedChoices = {};

  List<StoryBeat> get _beats {
    if (widget.recap) {
      return [
        const StoryBeat(
          'n',
          'PREVIOUSLY AT DAVSU — The investigation continues.',
        ),
        StoryBeat(
          'n',
          storyRecaps[widget.chapter] ??
              'The last evidence has been saved to your Case File.',
        ),
        const StoryBeat(
          'p',
          'We know which question comes next. Let’s continue.',
        ),
      ];
    }
    return storyBeats[widget.chapter] ?? storyBeats[0]!;
  }

  StoryBeat get _beat => _beats[_index];
  String get _playerKey => widget.avatar == 'girl' ? 'jodi' : 'gabo';
  String get _friendKey => widget.avatar == 'girl' ? 'gabo' : 'jodi';
  String get _playerName => widget.avatar == 'girl' ? 'Jodi' : 'Gabo';
  String get _friendName => widget.avatar == 'girl' ? 'Gabo' : 'Jodi';
  String get _text => _beat.textFor(widget.avatar);

  String get _heading {
    if (widget.recap) return 'CASE JOURNAL  •  PREVIOUSLY ON QUERY, KABAYAN!';
    if (widget.chapter == 0) return 'PROLOGUE  •  THE PHOTOGRAPH';
    const actTitles = [
      'THE EMPTY SEAT',
      'RECORDS FROM LAST YEAR',
      'MORE THAN A PATTERN',
      'THE HELP ELI GAVE',
      'THE PROMISE WE KEEP',
    ];
    final act = math.min((widget.chapter - 1) ~/ 4, actTitles.length - 1);
    return 'ACT ${act + 1}  •  ${actTitles[act]}  /  INVESTIGATION ${widget.chapter}';
  }

  // Remember the last scene change across dialogue beats. Before this fix,
  // a beat without an explicit scene jumped back to the chapter default.
  String get _background {
    for (var i = _index; i >= 0; i--) {
      final scene = _beats[i].scene;
      if (scene != null) return scene;
    }
    if (widget.chapter == 0) return 'story_lab';
    if (widget.chapter <= 4) return 'campus_day';
    if (widget.chapter <= 8) return 'library_day';
    if (widget.chapter <= 12) return 'corridor_day';
    if (widget.chapter <= 16) return 'story_lab';
    if (widget.chapter < 20) return 'rainy_courtyard';
    return 'memorial';
  }

  String get _sceneLocation => switch (_background) {
    'story_lab' || 'computer_lab_day' => 'DAVSU • COMPUTER LAB',
    'campus_day' => 'DAVSU • MAIN CAMPUS',
    'campus_night' => 'DAVSU • EVENING CAMPUS',
    'canteen_day' => 'DAVSU • CANTEEN',
    'classroom_day' => 'DAVSU • CLASSROOM',
    'library_day' => 'DAVSU • LIBRARY',
    'corridor_day' => 'DAVSU • CORRIDOR',
    'student_org_day' => 'DAVSU • STUDENT LOUNGE',
    'student_bedroom_day' => 'DAVSU • HOME',
    'rainy_courtyard' => 'DAVSU • RAINY COURTYARD',
    'memorial' => 'DAVSU • MEMORIAL',
    _ => 'DAVSU • CAMPUS',
  };

  String? get _illustration => switch (_beat.illustration) {
    'friends_photo' => 'assets/art/story/friends_photo.png',
    'eli_reflection' => 'assets/art/story/eli_reflection.png',
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void dispose() {
    _typewriter?.cancel();
    _dialogueScroll.dispose();
    super.dispose();
  }

  GameTrack get _sceneTrack {
    // Warm flashbacks retain the nostalgic menu theme. Present-day records
    // use the quieter investigation track until the final emotional reveal.
    if (widget.recap || _beat.memory) return GameTrack.menu;
    if (widget.chapter >= 19 ||
        _background == 'memorial' ||
        _background == 'rainy_courtyard') {
      return GameTrack.emotional;
    }
    if (widget.chapter >= 5) return GameTrack.suspense;
    return GameTrack.menu;
  }

  void _startTyping() {
    GameAudio.instance.playTrack(_sceneTrack);
    _typewriter?.cancel();
    final total = _text.runes.length;
    _visibleCharacters = _instantText ? total : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _dialogueScroll.hasClients) _dialogueScroll.jumpTo(0);
    });
    if (_instantText || total == 0) return;
    _typewriter = Timer.periodic(const Duration(milliseconds: 24), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _visibleCharacters = math.min(total, _visibleCharacters + 2);
      });
      if (_visibleCharacters >= total) timer.cancel();
      if (_visibleCharacters % 12 == 0 || _visibleCharacters >= total)
        _keepLatestLineVisible();
    });
  }

  void _keepLatestLineVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_dialogueScroll.hasClients) return;
      final position = _dialogueScroll.position;
      if (position.maxScrollExtent > position.pixels) {
        _dialogueScroll.jumpTo(position.maxScrollExtent);
      }
    });
  }

  void _revealText() {
    _typewriter?.cancel();
    setState(() {
      _visibleCharacters = _text.runes.length;
    });
    _keepLatestLineVisible();
  }

  void _next() {
    GameAudio.instance.click();
    if (_visibleCharacters < _text.runes.length) {
      _revealText();
      return;
    }
    if (_beat.choices.isNotEmpty && !_selectedChoices.containsKey(_index))
      return;
    if (_index == _beats.length - 1) {
      widget.onDone();
    } else {
      setState(() {
        _index++;
        _startTyping();
      });
    }
  }

  void _toggleInstantText() {
    setState(() {
      _instantText = !_instantText;
    });
    if (_instantText) _revealText();
  }

  void _choose(StoryChoice choice) {
    GameAudio.instance.click();
    if (_selectedChoices.containsKey(_index)) return;
    setState(() {
      _selectedChoices[_index] = choice;
    });
    _keepLatestLineVisible();
  }

  String _speakerName(String code) => switch (code) {
    'p' => _playerName,
    'f' => _friendName,
    'm' => 'MIGUEL',
    'l' => 'MS. LIZA',
    'h' => 'ELI (MEMORY)',
    'e' => 'ELI (LETTER)',
    'c' => 'CARA',
    'a' => 'ALING NENE',
    _ => 'DAVSU • CASE JOURNAL',
  };

  String get _rightKey => switch (_beat.who) {
    'm' => 'miguel_santos',
    'l' => 'ms_liza_reyes',
    'h' || 'e' => 'eli',
    'c' => 'cara_dela_cruz',
    'a' => 'aling_nene',
    _ => _friendKey,
  };

  Widget _portrait(String key, {bool active = true}) => StagedPortrait(
    character: key,
    expression: active ? _beat.mood : 'neutral',
    active: active,
  );

  void _showDialogueLog() {
    _typewriter?.cancel();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.ink,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 590),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu_book, color: AppColors.accent),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'STORY JOURNAL',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Text(
                  'Earlier dialogue, choices, and flashbacks from this scene.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: _index + 1,
                    itemBuilder: (_, i) {
                      final beat = _beats[i];
                      final selected = _selectedChoices[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${beat.memory ? '[MEMORY]  ' : ''}${_speakerName(beat.who)}',
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              beat.textFor(widget.avatar),
                              style: const TextStyle(
                                color: AppColors.paper,
                                height: 1.35,
                              ),
                            ),
                            if (selected != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'YOU: ${selected.label}',
                                style: const TextStyle(color: AppColors.teal),
                              ),
                              Text(
                                selected.response,
                                style: const TextStyle(color: AppColors.muted),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      if (!mounted) return;
      if (_visibleCharacters < _text.runes.length) _startTyping();
    });
  }

  @override
  Widget build(BuildContext context) {
    final beat = _beat;
    final runes = _text.runes.toList();
    final visibleText = String.fromCharCodes(runes.take(_visibleCharacters));
    final revealed = _visibleCharacters >= runes.length;
    final choice = _selectedChoices[_index];
    final requiresChoice = beat.choices.isNotEmpty && choice == null;
    final last = _index == _beats.length - 1;
    final art = _illustration;
    final leftActive = beat.who == 'p';
    final rightActive = {'f', 'm', 'l', 'h', 'e', 'c', 'a'}.contains(beat.who);
    final panelHeight = beat.choices.isNotEmpty ? 252.0 : 176.0;
    final duration = Duration(
      milliseconds: GameAudio.instance.reducedMotion ? 0 : 460,
    );

    return Stack(
      children: [
        AnimatedSwitcher(
          duration: duration,
          child: SizedBox.expand(
            key: ValueKey('${_background}-${beat.memory}'),
            child: GameBackground(_background),
          ),
        ),
        if (beat.memory) Container(color: const Color(0x2AEA9F79)),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x6B14162B), Color(0x11131926), Color(0x9A12142D)],
              stops: [0, .50, 1],
            ),
          ),
        ),
        // A photo or letter is the focal point of the entire screen. Don't trap
        // it inside a tiny top-aligned widget with two portraits on top of it.
        if (art != null)
          Positioned(
            top: 59,
            bottom: panelHeight + 24,
            left: 160,
            right: 160,
            child: AnimatedSwitcher(
              duration: duration,
              child: Container(
                key: ValueKey(art),
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xDD21182F),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accent, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black87,
                      blurRadius: 20,
                      offset: Offset(5, 7),
                    ),
                  ],
                ),
                child: Image.asset(
                  art,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.none,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('MEMORY ARCHIVE')),
                ),
              ),
            ),
          ),
        if (art == null) ...[
          Positioned(
            left: -8,
            bottom: 0,
            height: 600,
            width: 510,
            child: _portrait(_playerKey, active: leftActive),
          ),
          Positioned(
            right: -8,
            bottom: 0,
            height: 600,
            width: 510,
            child: _portrait(_rightKey, active: rightActive),
          ),
        ],
        Positioned(
          top: 17,
          left: 34,
          right: 34,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xE9181A30),
              border: Border.all(color: AppColors.accent, width: 1.8),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .7,
                    ),
                  ),
                ),
                Text(
                  beat.memory
                      ? '✦  MEMORY • BEFORE THE INVESTIGATION'
                      : (beat.who == 'e' ? '✉  LETTER' : '✦  PRESENT DAY'),
                  style: const TextStyle(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 22),
                TextButton.icon(
                  onPressed: _showDialogueLog,
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('LOG'),
                ),
                const SizedBox(width: 9),
                TextButton(
                  onPressed: _toggleInstantText,
                  child: Text(_instantText ? 'TYPEWRITER' : 'INSTANT TEXT'),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_index + 1} / ${_beats.length}',
                  style: monoStyle(size: 12),
                ),
              ],
            ),
          ),
        ),
        if (art == null)
          Positioned(
            top: 67,
            left: 405,
            right: 405,
            child: AnimatedSwitcher(
              duration: duration,
              child: Container(
                key: ValueKey('${_sceneLocation}-${beat.memory}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xDC1A1B33),
                  border: Border.all(color: AppColors.lavender),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  _sceneLocation,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.paper,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        // Portraits meet the bottom edge behind this centered dialogue surface.
        Positioned(
          bottom: 14,
          left: 182,
          right: 182,
          height: panelHeight,
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 9, 18, 7),
            decoration: BoxDecoration(
              color: const Color(0xF41A1B33),
              border: Border.all(color: AppColors.accent, width: 2),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.black,
                  blurRadius: 0,
                  offset: Offset(6, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.paper),
                      ),
                      child: Text(
                        _speakerName(beat.who),
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      beat.memory
                          ? 'FROM THE MEMORY ARCHIVE'
                          : 'THE RECORDS WE LEAVE BEHIND',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        letterSpacing: .6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _dialogueScroll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visibleText,
                          style: const TextStyle(
                            color: AppColors.paper,
                            fontSize: 19,
                            height: 1.3,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (revealed && beat.choices.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          if (choice == null)
                            for (final option in beat.choices)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 39,
                                  child: OutlinedButton(
                                    onPressed: () => _choose(option),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '▸ ${option.label}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          if (choice != null) ...[
                            Text(
                              'YOUR CHOICE: ${choice.label}',
                              style: const TextStyle(
                                color: AppColors.teal,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              choice.response,
                              style: const TextStyle(
                                color: AppColors.paper,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    height: 32,
                    child: TextButton.icon(
                      onPressed: requiresChoice && revealed ? null : _next,
                      icon: Icon(
                        revealed ? Icons.arrow_forward_ios : Icons.fast_forward,
                        color: requiresChoice && revealed
                            ? AppColors.muted
                            : AppColors.accent,
                        size: 16,
                      ),
                      label: Text(
                        !revealed
                            ? 'SHOW TEXT'
                            : last
                            ? (widget.chapter == 20 && !widget.recap
                                  ? 'VIEW EPILOGUE'
                                  : 'CONTINUE')
                            : requiresChoice
                            ? 'CHOOSE A RESPONSE'
                            : 'NEXT  ▶',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: requiresChoice && revealed
                              ? AppColors.muted
                              : AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
