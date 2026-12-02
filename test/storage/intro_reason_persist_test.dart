// #1389: the revoke reason survives a restart.
//
// Acceptance criterion: "The reason survives an app restart." Without this the
// chat would read "They declined your message request" until the app was next
// opened and then silently fall back to the reasonless wording, which looks
// like the client changing its mind about what happened.
//
// Goes through the public store API, because that is what the app calls.

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/message_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late OffbandDatabase db;

  final contactKey = 'bb' * 16;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
  });

  tearDown(() async {
    await db.close();
    BlobStore.clearTestOverride();
  });

  Message held(IntroRevokedReason? reason) => Message(
    senderKey: Uint8List.fromList(List<int>.filled(32, 0xBB)),
    text: 'hi',
    timestamp: DateTime.fromMillisecondsSinceEpoch(1790000000000),
    isOutgoing: true,
    messageId: 'm1',
    status: MessageStatus.notAccepted,
    introRevokedReason: reason,
  );

  Future<Message> roundTrip(Message m) async {
    final store = MessageStore()..setPublicKeyHex = 'a' * 20;
    await store.saveMessages(contactKey, [m]);
    // A fresh store is the restart: nothing in memory carries over.
    final reloaded = MessageStore()..setPublicKeyHex = 'a' * 20;
    final loaded = await reloaded.loadMessages(contactKey);
    expect(loaded, hasLength(1));
    return loaded.single;
  }

  test('the status and the reason both come back', () async {
    final back = await roundTrip(held(IntroRevokedReason.declined));
    expect(back.status, MessageStatus.notAccepted);
    expect(back.introRevokedReason, IntroRevokedReason.declined);
  });

  test('every reason round-trips, not just the first', () async {
    for (final reason in IntroRevokedReason.values) {
      final back = await roundTrip(held(reason));
      expect(back.introRevokedReason, reason, reason: reason.name);
    }
  });

  test('a message with no reason comes back with none', () async {
    // The 24-hour bound's outcome. It must not acquire a reason on reload.
    final back = await roundTrip(held(null));
    expect(back.status, MessageStatus.notAccepted);
    expect(back.introRevokedReason, isNull);
  });

  test('awaiting-acceptance survives too, with its index intact', () async {
    // `status.index` is what is persisted, so the two new values being last in
    // the enum is load-bearing for every stored message, not just these.
    final waiting = held(
      null,
    ).copyWith(status: MessageStatus.awaitingAcceptance);
    final back = await roundTrip(waiting);
    expect(back.status, MessageStatus.awaitingAcceptance);
  });

  test(
    'a stored reason byte this build does not know reads back as null',
    () async {
      // Forward compatibility, the other direction from the parser: a firmware
      // that grows a sixth reason, written by a later build of this app, must
      // not crash an older one or be read as one of the five. The stored value
      // is the WIRE byte precisely so this is decidable.
      final json = MessageStore.encodeHistoryForTest([
        held(IntroRevokedReason.declined),
      ]).replaceAll('"introRevokedReason":3', '"introRevokedReason":99');
      expect(json, contains('"introRevokedReason":99'));

      final decoded = MessageStore.decodeHistoryForTest(json);
      expect(decoded.single.status, MessageStatus.notAccepted);
      expect(decoded.single.introRevokedReason, isNull);
    },
  );
}
