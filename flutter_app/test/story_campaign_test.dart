import 'package:flutter_test/flutter_test.dart';
import 'package:query_kabayan/story_data.dart';
import 'package:query_kabayan/case_file_data.dart';

void main() {
  test('every SQL mission has a story scene and a matching evidence entry', () {
    expect(storyBeats.keys.toSet(), equals(Set<int>.from(List<int>.generate(21, (i) => i))));
    expect(caseEvidence.length, 20);
    expect(caseActNames.length, 5);
    for (var chapter = 0; chapter <= 20; chapter++) {
      expect(storyBeats[chapter], isNotEmpty, reason: 'Scene $chapter must not be empty');
    }
  });

  test('narrative is fully developed and player responses are not forced skips', () {
    final beats = storyBeats.values.expand((chapter) => chapter).toList();
    expect(beats.length, greaterThanOrEqualTo(280));
    expect(beats.where((beat) => beat.memory).length, greaterThanOrEqualTo(35));
    expect(beats.where((beat) => beat.choices.isNotEmpty).length, greaterThanOrEqualTo(5));
    expect(beats.where((beat) => beat.who == 'h').length, greaterThanOrEqualTo(10));
    expect(beats.where((beat) => beat.who == 'e').length, greaterThanOrEqualTo(4));
    expect(beats.where((beat) => beat.who == 'p' && beat.gabo != null && beat.jodi != null).length,
        greaterThanOrEqualTo(10));
  });

  test('character choice changes dialogue without changing case evidence', () {
    final protagonist = storyBeats[0]!.firstWhere((beat) => beat.who == 'p');
    expect(protagonist.textFor('boy'), contains('Migs'));
    expect(protagonist.textFor('girl'), contains('keyboard'));
    expect(caseEvidence.first.fact, contains('twenty'));
    expect(caseEvidence.last.limit, contains('letter'));
  });

  test('the photo choice has two callbacks and an older-save route', () {
    final options = storyBeats[0]!.expand((beat) => beat.choices);
    expect(options.map((choice) => choice.photoFaceUp), containsAll([true, false]));
    for (final chapter in [2, 20]) {
      final beat = storyBeats[chapter]!.firstWhere((line) => line.photoUpLine != null);
      expect({for (final position in [true, false, null])
        beat.textFor('boy', photoFaceUp: position)}, hasLength(3));
    }
    expect(storyBeats[0]!.length, lessThanOrEqualTo(8));
    expect(storyBeats[0]!.any((line) => line.memory), isFalse);
    expect(storyBeats[20]!.last.text, contains('fourth chair'));
  });

  test('resume recaps cover all unfinished-mission checkpoints', () {
    expect(storyRecaps.length, 19);
    for (var chapter = 1; chapter <= 19; chapter++) {
      expect(storyRecaps[chapter], isNotEmpty);
    }
  });

  test('case file distinguishes confirmed facts from unwarranted inference', () {
    for (final entry in caseEvidence) {
      expect(entry.title, isNotEmpty);
      expect(entry.fact, isNotEmpty);
      expect(entry.limit, isNotEmpty);
      expect(entry.nextLead, isNotEmpty);
    }
  });
}
