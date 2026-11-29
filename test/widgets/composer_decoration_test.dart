import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/widgets/composer_decoration.dart';

// #1276: the DM composer drew a hard top border, the channel composer a soft
// shadow, so the line above the input looked different in the two chats.
void main() {
  testWidgets('the composer bar has a soft shadow and no border', (
    tester,
  ) async {
    late BoxDecoration decoration;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            decoration = composerDecoration(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(decoration.border, isNull);
    expect(decoration.boxShadow, isNotEmpty);
  });

  test('both chats build their composer bar from composerDecoration', () {
    for (final (path, count) in [
      ('lib/screens/chat_screen.dart', 2),
      ('lib/screens/channel_chat_screen.dart', 1),
    ]) {
      final src = File(path).readAsStringSync();
      expect(
        'composerDecoration(context)'.allMatches(src).length,
        count,
        reason: path,
      );
      expect(src.contains('Border(top: BorderSide('), isFalse, reason: path);
    }
  });
}
