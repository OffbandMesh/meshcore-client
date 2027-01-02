import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/storage/channel_message_store.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1493: a chat on rows keeps its old blob for a while, and that copy must
/// never be shown again once the messages in it have been deleted.
const radio = 'aabbccddee';
final radioPublicKey = radio.padRight(64, '0');
const psk = '00112233445566778899aabbccddeeff';
const channelKey = 'channel_messages_${radio}psk_$psk';
final contact = 'cd' * 32;
final dmKey = 'messages_$radio$contact';

ChannelMessage channelMsg(String id, int minute) => ChannelMessage(
  senderName: 'Tester',
  text: 'message $id',
  timestamp: DateTime(2027, 1, 1, 12, minute),
  rxTime: DateTime(2027, 1, 1, 12, minute),
  isOutgoing: false,
  messageId: id,
);

Message dm(String id, int minute) => Message(
  senderKey: Uint8List(32),
  text: 'message $id',
  timestamp: DateTime(2027, 1, 1, 12, minute),
  rxTime: DateTime(2027, 1, 1, 12, minute),
  isOutgoing: false,
  isCli: false,
  messageId: id,
);

ChannelMessageStore channels() => ChannelMessageStore()
  ..setPublicKeyHex = radioPublicKey
  ..channelPskResolver = (_) => psk;

MessageStore dms() => MessageStore()..setPublicKeyHex = radioPublicKey;

Future<List<String>> shownInChannel() async =>
    (await channels().loadChannelMessages(0)).map((m) => m.messageId).toList();

Future<List<String>> shownInDm() async =>
    (await dms().loadMessages(contact)).map((m) => m.messageId).toList();

void main() {
  late OffbandDatabase db;
  late BlobStore current;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    current = BlobStore(db);
    BlobStore.overrideForTest(current);
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  group('#1493 deleting the last message leaves the chat empty', () {
    test('channel', () async {
      await current.write(
        channelKey,
        ChannelMessageStore.encodeHistoryForTest([channelMsg('only', 1)]),
      );
      expect(await shownInChannel(), ['only']);
      await channels().removeChannelMessage(0, channelMsg('only', 1));
      expect(await shownInChannel(), isEmpty);
    });

    test('DM', () async {
      await current.write(
        dmKey,
        MessageStore.encodeHistoryForTest([dm('only', 1)]),
      );
      expect(await shownInDm(), ['only']);
      await dms().removeMessage(contact, dm('only', 1));
      expect(await shownInDm(), isEmpty);
    });

    // The adoption path reads the same fallback the fix closes, so it has to
    // be shown to survive, including into a chat that is already on rows.
    test('pre-#194 slot history is still adopted, and stays adopted', () async {
      await channels().saveChannelMessages(0, []);
      await current.write(
        'channel_messages_${radio}0',
        ChannelMessageStore.encodeHistoryForTest([channelMsg('slot', 1)]),
      );
      expect(await shownInChannel(), ['slot']);
      expect(await shownInChannel(), ['slot']);
      await channels().saveChannelMessages(0, [channelMsg('new', 2)]);
      expect(await shownInChannel(), ['slot', 'new']);
    });

    test('a pre-scoping DM history is still adopted, and stays '
        'adopted', () async {
      await dms().saveMessages(contact, []);
      await PrefsManager.instance.setString(
        'messages_$contact',
        MessageStore.encodeHistoryForTest([dm('legacy', 1)]),
      );
      expect(await shownInDm(), ['legacy']);
      await dms().saveMessages(contact, [dm('new', 2)]);
      expect(await shownInDm(), ['legacy', 'new']);
    });
  });
}
