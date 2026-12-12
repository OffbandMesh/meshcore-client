import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The conversation-list summary read (#1414): the last message of every
/// conversation this radio has, without loading any history.
void main() {
  late OffbandDatabase db;
  late MessageStore store;

  const radioKey =
      'aaaaaaaaaa'
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  final alice = 'b' * 64;
  final bob = 'c' * 64;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
    store = MessageStore();
    store.setPublicKeyHex = radioKey;
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  Message msg(String text, int epochMs, {bool outgoing = false}) => Message(
    senderKey: Uint8List.fromList(const [1, 2, 3, 4]),
    text: text,
    timestamp: DateTime.fromMillisecondsSinceEpoch(epochMs),
    isOutgoing: outgoing,
    messageId: '$text-$epochMs',
  );

  group('from rows', () {
    test('gives the newest message of each conversation', () async {
      await store.saveMessages(alice, [
        msg('first', 1700000000000),
        msg('newest', 1700000900000),
        msg('middle', 1700000500000),
      ]);
      await store.saveMessages(bob, [msg('only bob', 1700000100000)]);

      final latest = await store.loadLatestPerContact();

      expect(latest.keys, unorderedEquals([alice, bob]));
      expect(latest[alice]!.text, 'newest');
      expect(latest[bob]!.text, 'only bob');
    });

    test('reads nothing when the radio key is not set', () async {
      await store.saveMessages(alice, [msg('hello', 1700000000000)]);
      final unscoped = MessageStore();

      expect(await unscoped.loadLatestPerContact(), isEmpty);
    });

    test('ignores another radio\'s conversations', () async {
      await store.saveMessages(alice, [msg('mine', 1700000000000)]);
      final other = MessageStore();
      other.setPublicKeyHex = 'd' * 64;
      await other.saveMessages(alice, [msg('theirs', 1700000100000)]);

      expect((await store.loadLatestPerContact())[alice]!.text, 'mine');
      expect((await other.loadLatestPerContact())[alice]!.text, 'theirs');
    });

    test('ignores a key whose remainder is not a contact key', () async {
      // A pre-scoping key is `messages_<contactKey>`, and its remainder after
      // this radio's prefix is 54 characters, not 64. Taking it would put a
      // truncated key in the map, which matches no contact.
      await BlobStore.instance.upsertMessageRows('messages_$alice', [
        MessageRowInput(
          mergeKey: 'legacy',
          timestampMs: 1700000000000,
          payload: jsonEncode({'text': 'unscoped'}),
        ),
      ]);
      // And a key that shares the prefix but belongs to nothing.
      await BlobStore.instance.upsertMessageRows(
        'messages_${radioKey.substring(0, 10)}short',
        [
          MessageRowInput(
            mergeKey: 'short',
            timestampMs: 1700000000000,
            payload: jsonEncode({'text': 'short'}),
          ),
        ],
      );

      expect(await store.loadLatestPerContact(), isEmpty);
    });

    test('a thread whose newest payload will not decode is skipped', () async {
      await BlobStore.instance.upsertMessageRows('${store.keyFor}$alice', [
        MessageRowInput(
          mergeKey: 'broken',
          timestampMs: 1700000900000,
          payload: 'not json at all',
        ),
      ]);
      await store.saveMessages(bob, [msg('fine', 1700000100000)]);

      final latest = await store.loadLatestPerContact();

      expect(latest.keys, [bob], reason: 'one bad row cannot hide the rest');
    });
  });

  group('from a pre-#920 blob', () {
    /// A history as an install that never migrated holds it: the whole
    /// conversation in one blob value, with the key absent from the migrated
    /// set. Written with the store's own encoder so the fixture cannot drift
    /// from what the parser accepts.
    Future<void> plantBlob(String contactKeyHex, List<Message> history) =>
        BlobStore.instance.write(
          '${store.keyFor}$contactKeyHex',
          MessageStore.encodeHistoryForTest(history),
        );

    test('is found, and migrated on the way', () async {
      await plantBlob(alice, [
        msg('older', 1700000000000),
        msg('newest on the blob', 1700000900000),
      ]);

      final latest = await store.loadLatestFromLegacyBlobs({});

      expect(latest[alice]!.text, 'newest on the blob');
      expect(
        await BlobStore.instance.isOnMessageRows('${store.keyFor}$alice'),
        isTrue,
        reason: 'so the next connect finds it in the one query instead',
      );
    });

    test('a conversation the query already found is not read again', () async {
      await plantBlob(alice, [msg('on the blob', 1700000000000)]);

      final latest = await store.loadLatestFromLegacyBlobs({alice});

      expect(latest, isEmpty);
    });

    test('reads nothing when the radio key is not set', () async {
      await plantBlob(alice, [msg('hello', 1700000000000)]);

      expect(await MessageStore().loadLatestFromLegacyBlobs({}), isEmpty);
    });
  });
}
