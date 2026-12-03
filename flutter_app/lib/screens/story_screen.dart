import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../story_data.dart';
import '../widgets/story_phone.dart';
import '../asset_paths.dart';
import '../audio_controller.dart';
import '../theme.dart';
import '../widgets/game_art.dart';
import '../widgets/game_settings.dart';
import '../widgets/scene_grade.dart';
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
    this.photoFaceUp,
    this.onPhotoChoice,
    this.onReturnToTitle,
  });

  final bool? photoFaceUp;
  final Future<void> Function(bool)? onPhotoChoice;
  final String playerName;
  final String avatar;
  final VoidCallback onDone;
  final VoidCallback? onReturnToTitle;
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
        const StoryBeat('n', 'PREVIOUSLY AT DAVSU — The investigation continues.'),
        StoryBeat('n', storyRecaps[widget.chapter] ?? 'The last evidence has been saved to your Case File.'),
        const StoryBeat('p', 'We know which question comes next. Let’s continue.'),
      ];
    }
    return storyBeats[widget.chapter] ?? storyBeats[0]!;
  }

  StoryBeat get _beat => _beats[_index];
  String get _playerKey => widget.avatar == 'girl' ? 'jodi' : 'gabo';
  String get _friendKey => widget.avatar == 'girl' ? 'gabo' : 'jodi';
  String get _playerName => widget.avatar == 'girl' ? 'Jodi' : 'Gabo';
  String get _friendName => widget.avatar == 'girl' ? 'Gabo' : 'Jodi';
  String get _text => _beat.textFor(widget.avatar, photoFaceUp: widget.photoFaceUp);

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

  String? get _sceneArtKey {
    for (var i = _index; i >= 0; i--) {
      final beat = _beats[i];
      if (beat.memory != _beat.memory) break;
      if (beat.sceneArt != null) return beat.sceneArt;
      if (beat.scene != null) break;
    }
    return null;
  }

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
    // Warm flashbacks retain the opening story theme. Present-day records
    // use the quieter investigation track until the final emotional reveal.
    if (widget.recap || _beat.memory) return GameTrack.storyOpening;
    if (widget.chapter >= 19 || _background == 'memorial' || _background == 'rainy_courtyard') {
      return GameTrack.emotional;
    }
    if (widget.chapter >= 5) return GameTrack.suspense;
    return GameTrack.storyOpening;
  }

  void _startTyping({bool resume = false}) {
    GameAudio.instance.playTrack(_sceneTrack);
    _typewriter?.cancel();
    final total = _text.runes.length;
    if (_beat.chatSender != null) {
      _visibleCharacters = total;
      return;
    }
    if (!resume) _visibleCharacters = _instantText ? total : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!resume && mounted && _dialogueScroll.hasClients) _dialogueScroll.jumpTo(0);
    });
    if (_instantText || total == 0) return;
    _typewriter = Timer.periodic(const Duration(milliseconds: 24), (timer) {
      if (!mounted) { timer.cancel(); return; }
      setState(() { _visibleCharacters = math.min(total, _visibleCharacters + 2); });
      if (_visibleCharacters >= total) timer.cancel();
      if (_visibleCharacters % 12 == 0 || _visibleCharacters >= total) _keepLatestLineVisible();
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
    setState(() { _visibleCharacters = _text.runes.length; });
    _keepLatestLineVisible();
  }

  void _next() {
    if (_visibleCharacters >= _text.runes.length &&
        _beat.choices.isNotEmpty && !_selectedChoices.containsKey(_index)) {
      return;
    }
    GameAudio.instance.click();
    if (_visibleCharacters < _text.runes.length) { _revealText(); return; }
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
    setState(() { _instantText = !_instantText; });
    if (_instantText) _revealText();
  }

  bool _savingChoice = false;

  Future<void> _choose(StoryChoice choice) async {
    GameAudio.instance.click();
    if (_savingChoice || _selectedChoices.containsKey(_index)) return;
    if (choice.photoFaceUp != null && widget.onPhotoChoice != null) {
      _savingChoice = true;
      try {
        await widget.onPhotoChoice!(choice.photoFaceUp!);
      } catch (_) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t save that choice. Tap it to try again.')));
        return;
      } finally {
        _savingChoice = false;
      }
      if (!mounted) return;
    }
    setState(() { _selectedChoices[_index] = choice; });
    _keepLatestLineVisible();
  }

  String _speakerName(String code) => switch (code) {
    'p' => _playerName,
    'f' => _friendName,
    'v' => 'FIRST-YEAR STUDENT',
    'm' => 'MIGUEL',
    'l' => 'MS. LIZA',
    'h' => 'ELI (MEMORY)',
    'e' => 'ELI (LETTER)',
    'c' => 'CARA',
    'a' => 'ALING NENE',
    _ => 'DAVSU • CASE JOURNAL',
  };

  String? _characterFor(String speaker) => switch (speaker) {
    'p' => _playerKey,
    'f' => _friendKey,
    'v' => 'visitor',
    'm' => 'miguel_santos',
    'l' => 'ms_liza_reyes',
    'h' => 'eli',
    'c' => 'cara_dela_cruz',
    'a' => 'aling_nene',
    _ => null,
  };

  // Keep the cast in place across a spoken exchange. Changes of location,
  // time, or scene art start a new exchange, as do narration and written text.
  int? _castBeat(List<StoryBeat> beats) {
    if (_characterFor(_beat.who) != null) return _index;
    // Carry the cast through narration in the same location and timeline.
    // Opening narration uses the first spoken exchange in that scene.
    bool boundary(int i) => beats[i].scene != null || beats[i].sceneArt != null ||
        beats[i].memory != beats[i - 1].memory || beats[i].chatSender != null ||
        beats[i - 1].chatSender != null || beats[i].who == 'e' || beats[i - 1].who == 'e';
    for (var i = _index; i > 0 && !boundary(i); i--) {
      if (_characterFor(beats[i - 1].who) != null) return i - 1;
    }
    for (var i = _index + 1; i < beats.length && !boundary(i); i++) {
      if (_characterFor(beats[i].who) != null) return i;
    }
    return null;
  }

  Map<String, double> _portraitPositions(List<StoryBeat> beats, Map<String, double> illustrated, int castBeat) {
    var first = castBeat;
    while (first > 0 && beats[first].scene == null &&
        beats[first].sceneArt == null &&
        beats[first - 1].memory == beats[first].memory &&
        _characterFor(beats[first - 1].who) != null) {
      first--;
    }
    final speakers = <String>[];
    var current = 0;
    for (var i = first; i < beats.length; i++) {
      final line = beats[i];
      final character = _characterFor(line.who);
      if (character == null || line.memory != beats[first].memory ||
          (i > first && (line.scene != null || line.sceneArt != null))) break;
      if (!illustrated.containsKey(character)) speakers.add(character);
      if (i == castBeat) current = speakers.length;
    }
    if (speakers.isEmpty) return const {};
    final slots = <String?>[null, null];
    String? previous;
    void seat(String speaker) {
      if (!slots.contains(speaker)) {
        final open = slots.indexOf(null);
        var side = open >= 0 ? open : 1 - slots.indexOf(previous!);
        if (speaker == 'miguel_santos') {
          if (slots[1] == previous) slots[0] = previous;
          side = 1;
        } else if (slots[1] == 'miguel_santos' && slots[0] != previous) {
          side = 0;
        }
        slots[side] = speaker;
      }
      previous = speaker;
    }
    // Establish the first pair, then replace the listener when a new speaker enters.
    final openingPair = speakers.toSet().take(2).toList();
    if (openingPair.contains('miguel_santos')) {
      slots[1] = 'miguel_santos';
      slots[0] = openingPair.where((s) => s != 'miguel_santos').firstOrNull;
    } else {
      for (var i = 0; i < openingPair.length; i++) slots[i] = openingPair[i];
    }
    for (final speaker in speakers.take(current)) seat(speaker);
    return {
      if (slots[0] != null) slots[0]!: .17,
      if (slots[1] != null) slots[1]!: .83,
    };
  }

  // Crown-to-chin heights measured with each dialogue sprite at 110 px wide.
  // Framing varies between exports, so equal canvas widths give unequal heads.
  static const _headHeights = {
    'cara_dela_cruz': 75, 'gabo': 62, 'jodi': 76, 'eli': 56,
    'miguel_santos': 62, 'ms_liza_reyes': 71, 'aling_nene': 68,
    'prof_ramon_valdez': 67, 'karlo_aquino': 60,
  };

  double _portraitWidth(String character) =>
      312.0 * 110 / (_headHeights[character] ?? 65);

  // Horizontal eye positions in the authored 16:9 scene illustrations.
  static const _blocking = <String, Map<String, double>>{
    'saved_seat': {'eli': .35},
    'folder_string': {'miguel_santos': .30},
    'first_visitor': {'visitor': .85, 'jodi': .21, 'gabo': .35, 'miguel_santos': .48},
    'admin_queue': {'eli': .28, 'miguel_santos': .49},
    'archive_ledger': {'cara_dela_cruz': .18, 'miguel_santos': .34, 'gabo': .53, 'jodi': .68, 'ms_liza_reyes': .84},
    'library_dates': {'jodi': .17, 'miguel_santos': .83},
    'canteen_count': {'aling_nene': .21, 'gabo': .45, 'jodi': .65, 'miguel_santos': .84},
    'canteen_help': {'eli': .59},
    'canteen_lunch': {'eli': .23, 'gabo': .40, 'jodi': .56, 'miguel_santos': .74},
    'classroom_clipboard': {'ms_liza_reyes': .14, 'cara_dela_cruz': .30, 'gabo': .50, 'jodi': .68, 'miguel_santos': .86},
    'corridor_bench': {'eli': .42, 'miguel_santos': .67},
    'courtyard_folder': {'miguel_santos': .22, 'gabo': .52, 'jodi': .81},
    'eli_library_shelf': {'eli': .70},
    'folder_handoff': {'eli': .28, 'miguel_santos': .74},
    'lab_photo': {'gabo': .36, 'jodi': .51, 'miguel_santos': .67},
    'letter_opening': {'gabo': .82, 'miguel_santos': .40, 'jodi': .16},
    'morning_memorial': {'gabo': .25, 'jodi': .43, 'miguel_santos': .64},
    'plaza_photo': {'eli': .44, 'gabo': .59, 'jodi': .76, 'miguel_santos': .24},
    'printer_forms': {'eli': .20, 'gabo': .46, 'jodi': .66},
    'rainy_lab': {'eli': .25, 'gabo': .58, 'jodi': .85},
    'roster_lab': {'gabo': .26, 'miguel_santos': .34, 'ms_liza_reyes': .46, 'jodi': .63},
  };

  bool get _solemn {
    if (widget.recap) return true;
    for (var i = _index; i >= 0; i--) {
      final direction = _beats[i].solemn;
      if (direction != null) return direction;
    }
    return _beat.mood == 'worried';
  }

  Widget _portrait(String key, {required StageSide side, bool active = true}) => StagedPortrait(
    character: key,
    side: side,
    expression: _solemn ? 'worried' : active ? _beat.mood : 'neutral',
    active: active,
  );

  void _showDialogueLog() {
    _typewriter?.cancel();
    showDialog<void>(context: context, builder: (dialogContext) => Dialog(
      backgroundColor: AppColors.ink,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 590),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Row(children: [
            const Icon(Icons.menu_book, color: AppColors.accent),
            const SizedBox(width: 8),
            const Expanded(child: Text('STORY JOURNAL', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w900))),
            IconButton(onPressed: () => Navigator.pop(dialogContext), icon: const Icon(Icons.close)),
          ]),
          const Text('Earlier dialogue, choices, and flashbacks from this scene.', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 12),
          Expanded(child: ListView.builder(itemCount: _index + 1, itemBuilder: (_, i) {
            final beat = _beats[i];
            final selected = _selectedChoices[i];
            return Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${beat.memory ? '[MEMORY]  ' : ''}${beat.chatSender ?? _speakerName(beat.who)}',
                  style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(beat.textFor(widget.avatar, photoFaceUp: widget.photoFaceUp), style: const TextStyle(color: AppColors.paper, height: 1.35)),
                if (selected != null) ...[
                  const SizedBox(height: 4),
                  Text('YOU: ${selected.label}', style: const TextStyle(color: AppColors.teal)),
                  Text(selected.response, style: const TextStyle(color: AppColors.muted)),
                ],
              ],
            ));
          })),
        ])),
      ),
    )).then((_) {
      if (!mounted) return;
      if (_visibleCharacters < _text.runes.length) _startTyping(resume: true);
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
    final phone = beat.chatSender != null;
    var firstMessage = _index;
    while (phone && firstMessage > 0 && _beats[firstMessage - 1].chatSender != null) {
      firstMessage--;
    }
    final paper = beat.who == 'e';
    final insert = paper ? 'eli_reflection' : beat.illustration;
    final sceneName = insert ?? _sceneArtKey;
    final candidate = sceneName == null ? null : AssetPaths.card(sceneName);
    const cheerfulArt = {'roster_lab', 'admin_queue', 'corridor_bench',
      'classroom_clipboard', 'plaza_photo', 'folder_handoff'};
    final eligibleArt = _solemn && cheerfulArt.contains(sceneName)
        ? null : candidate;
    final fullScene = paper || insert == null || insert == 'eli_library_shelf';
    final speaking = beat.who != 'n' && !paper;
    final bodyInk = paper ? const Color(0xFF24313A) : AppColors.paper;
    final accentInk = paper ? AppColors.uniformTeal : AppColors.seafoam;
    final panelHeight = beat.choices.isNotEmpty ? (speaking ? 310.0 : 334.0) : (paper ? 196.0 : speaking ? 208.0 : 232.0);
    final actor = _characterFor(beat.who);
    final illustrated = eligibleArt != null && fullScene && !beat.folderCloseUp
        ? _blocking[sceneName] ?? const <String, double>{}
        : const <String, double>{};
    final castBeat = phone || paper ? null : _castBeat(_beats);
    // An illustration can stage the whole exchange, or the room can stage
    // live portraits. A photographic insert gets its own narration beat.
    final standaloneArt = eligibleArt != null && actor == null &&
        (insert != null || beat.sceneArt != null);
    final usePortraits = castBeat != null && !standaloneArt &&
        (eligibleArt == null ||
            _portraitPositions(_beats, illustrated, castBeat).isNotEmpty);
    final art = usePortraits ? null : eligibleArt;
    final portraits = usePortraits
        ? _portraitPositions(_beats, const {}, castBeat)
        : const <String, double>{};
    final speakerX = (portraits[actor] ?? illustrated[actor] ?? .5) * 1280;
    final bubbleWidth = portraits.isNotEmpty ? 670.0 : beat.choices.isEmpty ? 758.0 : 900.0;
    final bubbleLeft = portraits.isNotEmpty ? (1280 - bubbleWidth) / 2 : (speakerX - bubbleWidth / 2).clamp(30.0, 1250.0 - bubbleWidth).toDouble();
    final bubbleBottom = 24.0;
    final duration = Duration(milliseconds: GameAudio.instance.reducedMotion ? 0 : 460);

    final scene = Stack(children: [
      AnimatedSwitcher(duration: duration, child: SizedBox.expand(
        key: ValueKey(_background),
        child: gradeStoryArt(_background, GameBackground(_background)))),
      // A photo or letter is the focal point of the entire screen. Don't trap
      // it inside a tiny top-aligned widget with two portraits on top of it.
      if (fullScene && art != null)
        Positioned.fill(child: ClipRect(child: Transform.scale(
          scale: beat.folderCloseUp ? 2.2 : 1,
          alignment: const Alignment(0, .93),
          child: gradeStoryArt(
            sceneName,
            Image.asset(art, fit: BoxFit.cover, filterQuality: FilterQuality.none),
          ),
        )))
      else if (art != null)
        Positioned(top: 59, bottom: panelHeight + 24, left: 160, right: 160,
          child: AnimatedSwitcher(duration: duration,
            child: AspectRatio(key: ValueKey(art), aspectRatio: 1.70, child: Container(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 15),
              decoration: BoxDecoration(
                color: const Color(0xFFE3D8C2),
              ),
              child: Center(child: AspectRatio(
                aspectRatio: 16 / 9,
                child: gradeStoryArt(
                  sceneName,
                  Image.asset(art, fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (_, __, ___) => const Center(child: Text('MEMORY ARCHIVE'))),
                ),
              )),
            )),
          ),
        ),
      for (final character in [...portraits.keys.where((key) => key != actor),
        if (portraits.containsKey(actor)) actor!])
        Positioned(
          key: ValueKey(character),
          left: portraits[character]! * 1280 - _portraitWidth(character) / 2,
          height: character == 'cara_dela_cruz' ? 575 : 700,
          bottom: 0,
          width: _portraitWidth(character),
          child: _portrait(character,
            side: portraits[character]! >= .5 ? StageSide.right : StageSide.left,
            active: actor == null || character == actor),
        ),
      if (phone)
        Positioned.fill(child: StoryPhone(messages: _beats.sublist(firstMessage, _index + 1),
          archived: widget.chapter == 8)),
      Positioned(top: 12, right: 20,
        child: Material(color: AppColors.glass, borderRadius: BorderRadius.circular(8),
          child: PopupMenuButton<String>(
            tooltip: 'Story options',
            icon: const Icon(Icons.more_horiz, color: AppColors.paper),
            onSelected: (action) {
              if (action == 'journal') {
                _showDialogueLog();
              } else if (action == 'settings') {
                showGameSettings(context, onReturnToTitle: widget.onReturnToTitle);
              } else {
                _toggleInstantText();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(enabled: false, child: Text('$_heading · $_sceneLocation')),
              const PopupMenuItem(value: 'journal', child: Text('Story journal')),
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
              PopupMenuItem(value: 'speed', child: Text(_instantText ? 'Enable typewriter' : 'Show text instantly')),
            ],
          ),
        ),
      ),
      if (speaking)
        Positioned(left: speakerX.clamp(bubbleLeft + 30, bubbleLeft + bubbleWidth - 30) - 12, bottom: bubbleBottom + panelHeight,
          width: 24, height: 20, child: const CustomPaint(painter: _SpeechTail())),
      if (!phone) Positioned(bottom: paper ? 12 : speaking ? bubbleBottom : 0,
        key: const ValueKey('story-text-panel'),
        left: speaking ? bubbleLeft : (paper ? 140 : 0),
        right: speaking ? null : (paper ? 140 : 0),
        width: speaking ? bubbleWidth : null, height: panelHeight,
        child: ClipPath(
          clipper: const _PixelBubbleEdge(),
          clipBehavior: speaking ? Clip.hardEdge : Clip.none,
          child: Container(
            padding: EdgeInsets.fromLTRB(speaking ? 40 : (paper ? 32 : 112), 16, speaking ? 40 : (paper ? 32 : 112), speaking ? 15 : 9),
            decoration: BoxDecoration(
              color: speaking ? _speechGray : (paper ? const Color(0xFAF3EEE5) : null),
              borderRadius: paper ? BorderRadius.circular(12) : null,
              gradient: paper || speaking ? null : const LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x8818242B), Color(0xDB18242B)],
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(beat.who == 'n' ? _sceneLocation : _speakerName(beat.who), style: TextStyle(
                color: accentInk, fontSize: 20,
              )),
              const SizedBox(height: 6),
              Expanded(child: SingleChildScrollView(
                controller: _dialogueScroll,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(visibleText, style: TextStyle(color: bodyInk, fontSize: speaking ? 25 : 19, height: 1.3,
                    fontWeight: FontWeight.w400)),
                  if (revealed && beat.choices.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    if (choice == null)
                      for (final option in beat.choices)
                        Padding(padding: const EdgeInsets.only(bottom: 7),
                          child: SizedBox(width: double.infinity, height: 39,
                            child: OutlinedButton(onPressed: () => _choose(option),
                              child: Align(alignment: Alignment.centerLeft,
                                child: Text('▸ ${option.label}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)))))),
                    if (choice != null) ...[
                      Text('YOUR CHOICE: ${choice.label}', style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(choice.response, style: const TextStyle(color: AppColors.paper, fontSize: 17)),
                    ],
                  ],
                ]),
              )),
              if (!requiresChoice || !revealed)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    revealed ? 'TAP TO CONTINUE' : 'TAP TO REVEAL',
                    style: TextStyle(fontSize: 13, color: accentInk),
                  ),
                ),
            ]),
          ),
        ),
      ),
    ]);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: requiresChoice && revealed ? null : _next,
      child: scene,
    );
  }
}

const _speechGray = Color(0xD6333639);

class _PixelBubbleEdge extends CustomClipper<Path> {
  const _PixelBubbleEdge();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..addPolygon([
        const Offset(18, 0), Offset(w - 18, 0),
        Offset(w - 18, 6), Offset(w - 6, 6),
        Offset(w - 6, 18), Offset(w, 18),
        Offset(w, h - 18), Offset(w - 6, h - 18),
        Offset(w - 6, h - 6), Offset(w - 18, h - 6),
        Offset(w - 18, h), Offset(18, h),
        Offset(18, h - 6), Offset(6, h - 6),
        Offset(6, h - 18), Offset(0, h - 18),
        const Offset(0, 18), const Offset(6, 18),
        const Offset(6, 6), const Offset(18, 6),
      ], true);
  }

  @override
  bool shouldReclip(_PixelBubbleEdge oldClipper) => false;
}

class _SpeechTail extends CustomPainter {
  const _SpeechTail();

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final path = Path()..addPolygon([
      Offset(x - 3, 0), Offset(x + 3, 0),
      Offset(x + 3, 7), Offset(x + 7, 7),
      Offset(x + 7, 14), Offset(size.width, 14),
      Offset(size.width, size.height), Offset(0, size.height),
      const Offset(0, 14), Offset(x - 7, 14),
      Offset(x - 7, 7), Offset(x - 3, 7),
    ], true);
    canvas.drawPath(path, Paint()..color = _speechGray..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_SpeechTail oldDelegate) => false;
}
