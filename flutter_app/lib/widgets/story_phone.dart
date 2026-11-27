import 'package:flutter/material.dart';

import '../asset_paths.dart';
import '../theme.dart';
import '../story_data.dart';

/// The player reads over Miguel's shoulder in both phone scenes.
class StoryPhone extends StatelessWidget {
  const StoryPhone({
    super.key,
    required this.messages,
    required this.archived,
  });
  final List<StoryBeat> messages;
  final bool archived;

  static const ink = AppColors.ink;
  static const paper = AppColors.paper;

  Widget _message(StoryBeat line) {
    final mine = line.chatSender == 'Miguel';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 298),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: mine ? AppColors.seafoam : const Color(0xFFE1E2D9),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 3),
            bottomRight: Radius.circular(mine ? 3 : 16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${line.chatSender}  ·  ${line.chatTime}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF405751)),
            ),
            if (line.chatPhoto)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Image.asset(
                  AssetPaths.card('friends_photo')!,
                  width: 230,
                  fit: BoxFit.contain,
                  semanticLabel: 'The photograph of the four friends',
                  filterQuality: FilterQuality.none,
                ),
              ),
            Text(
              line.text,
              style: const TextStyle(fontSize: 21, height: 1.22, color: ink),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0x95152124),
      child: Center(
        child: Container(
          width: 400,
          height: 676,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF11191D),
            borderRadius: BorderRadius.circular(39),
            border: Border.all(color: const Color(0xFF72807D), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 18,
                offset: Offset(4, 9),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: ColoredBox(
              color: paper,
              child: Column(
                children: [
                  Container(
                    color: ink,
                    padding: const EdgeInsets.fromLTRB(21, 9, 21, 13),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              archived ? '4:38' : messages.last.chatTime!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: paper,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 46,
                              height: 7,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.signal_cellular_alt,
                              size: 16,
                              color: paper,
                            ),
                            const Icon(
                              Icons.battery_full,
                              size: 16,
                              color: paper,
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        const Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.uniformTeal,
                              child: Icon(Icons.groups, color: paper),
                            ),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lunch na?',
                                  style: TextStyle(fontSize: 22, color: paper),
                                ),
                                Text(
                                  '4 members',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.seafoam,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      archived
                          ? 'First year · lunch break'
                          : 'Today · jeepney stop',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF485552),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      key: ValueKey(messages.length),
                      reverse: true,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      itemCount: messages.length,
                      itemBuilder: (_, i) =>
                          _message(messages[messages.length - 1 - i]),
                    ),
                  ),
                  const Divider(height: 1),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('TAP TO CONTINUE',
                      style: TextStyle(color: ink, fontSize: 14)),
                  ),
                  Container(
                    width: 82,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
