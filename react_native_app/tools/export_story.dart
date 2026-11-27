import 'dart:convert';
import 'dart:io';

import '../../flutter_app/lib/case_file_data.dart';
import '../../flutter_app/lib/story_data.dart';

void main() {
  final data = {
    'chapters': storyBeats.map((chapter, beats) => MapEntry(
      '$chapter',
      beats.map((beat) => {
        'who': beat.who,
        'text': beat.text,
        'gabo': beat.textFor('boy'),
        'jodi': beat.textFor('girl'),
        'photoUp': [beat.textFor('boy', photoFaceUp: true), beat.textFor('girl', photoFaceUp: true)],
        'photoDown': [beat.textFor('boy', photoFaceUp: false), beat.textFor('girl', photoFaceUp: false)],
        'chatSender': beat.chatSender, 'chatTime': beat.chatTime, 'chatPhoto': beat.chatPhoto,
        'mood': beat.mood, 'scene': beat.scene, 'sceneArt': beat.sceneArt,
        'solemn': beat.solemn, 'memory': beat.memory,
        'illustration': beat.illustration, 'folderCloseUp': beat.folderCloseUp,
        'choices': beat.choices.map((choice) => {
          'label': choice.label, 'response': choice.response, 'photoFaceUp': choice.photoFaceUp,
        }).toList(),
      }).toList(),
    )),
    'recaps': storyRecaps.map((chapter, text) => MapEntry('$chapter', text)),
    'acts': caseActNames,
    'evidence': caseEvidence.map((entry) => {
      'title': entry.title, 'fact': entry.fact, 'limit': entry.limit, 'nextLead': entry.nextLead,
    }).toList(),
  };
  File('src/story.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
}
