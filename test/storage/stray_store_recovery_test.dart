import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/store_consolidation_service.dart';
import 'package:meshcore_open/storage/channel_message_store.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1492, asserted through the stores the chat screens read, because
/// the #367 tests asserted the blob and stayed green while the messages they
/// "recovered" could not be seen.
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
  late Directory tmp;
  var strays = 0;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    current = BlobStore(db);
    BlobStore.overrideForTest(current);
    tmp = Directory.systemTemp.createTempSync('stray_recovery');
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  /// A stray database file, written by the app's own code.
  Future<String> stray(Future<void> Function(BlobStore) fill) async {
    final path = '${tmp.path}/stray${strays++}.sqlite';
    final other = OffbandDatabase(NativeDatabase(File(path)));
    final blobs = BlobStore(other);
    BlobStore.overrideForTest(blobs);
    try {
      await fill(blobs);
    } finally {
      BlobStore.overrideForTest(current);
      await other.close();
    }
    return path;
  }

  Future<String> oldFormat() => stray((blobs) async {
    await blobs.write(
      channelKey,
      ChannelMessageStore.encodeHistoryForTest([channelMsg('old', 1)]),
    );
    await blobs.write(dmKey, MessageStore.encodeHistoryForTest([dm('old', 1)]));
  });

  Future<String> currentFormat() => stray((_) async {
    await channels().saveChannelMessages(0, [channelMsg('old', 1)]);
    await dms().saveMessages(contact, [dm('old', 1)]);
  });

  Future<void> saveNew() async {
    await channels().saveChannelMessages(0, [channelMsg('new', 2)]);
    await dms().saveMessages(contact, [dm('new', 2)]);
  }

  group('#1492 a stray database is recovered into what the user sees', () {
    test('old format, nothing here yet', () async {
      await StoreConsolidationService.consolidateStores([await oldFormat()]);
      expect(await shownInChannel(), ['old']);
      expect(await shownInDm(), ['old']);
    });

    test('old format, channel already on rows', () async {
      await saveNew();
      await StoreConsolidationService.consolidateStores([await oldFormat()]);
      expect(await shownInChannel(), ['old', 'new']);
    });

    test('old format, DM already on rows', () async {
      await saveNew();
      await StoreConsolidationService.consolidateStores([await oldFormat()]);
      expect(await shownInDm(), ['old', 'new']);
    });

    test('current format, empty channel', () async {
      await StoreConsolidationService.consolidateStores([
        await currentFormat(),
      ]);
      expect(await shownInChannel(), ['old']);
    });

    test('current format, empty DM', () async {
      await StoreConsolidationService.consolidateStores([
        await currentFormat(),
      ]);
      expect(await shownInDm(), ['old']);
    });

    test('current format, channel with messages', () async {
      await saveNew();
      await StoreConsolidationService.consolidateStores([
        await currentFormat(),
      ]);
      expect(await shownInChannel(), ['old', 'new']);
    });

    test('current format, DM with messages', () async {
      await saveNew();
      await StoreConsolidationService.consolidateStores([
        await currentFormat(),
      ]);
      expect(await shownInDm(), ['old', 'new']);
    });

    test('recovered messages land in time order, not at the end', () async {
      await current.write(
        channelKey,
        ChannelMessageStore.encodeHistoryForTest([channelMsg('new', 2)]),
      );
      await StoreConsolidationService.consolidateStores([await oldFormat()]);
      expect(await shownInChannel(), ['old', 'new']);
    });

    test('a message deleted in the stray is not recovered from its retired '
        'blob', () async {
      final path = await stray((blobs) async {
        await blobs.write(
          channelKey,
          ChannelMessageStore.encodeHistoryForTest([
            channelMsg('kept', 1),
            channelMsg('deleted', 2),
          ]),
        );
        await channels().loadChannelMessages(0);
        await channels().removeChannelMessage(0, channelMsg('deleted', 2));
      });
      await StoreConsolidationService.consolidateStores([path]);
      expect(await shownInChannel(), ['kept']);
    });
  });
}
