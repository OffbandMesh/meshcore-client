import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// #838 Option A (sync is truth): a live advert the client overhears must NOT be
// promoted into the persisted contact list (that is what drifted a long session
// above radio truth). It feeds discovery only, and nudges a reconcile so a
// contact the radio actually added still surfaces. Only the sync stream, which
// is radio truth, populates the contact list.
Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

/// A contact-stream / NEW_ADVERT frame in the respCodeContact layout.
Uint8List _contactFrame(
  int keyByte,
  String name, {
  int code = respCodeContact,
}) {
  final b = BytesBuilder()
    ..addByte(code)
    ..add(List<int>.filled(32, keyByte))
    ..addByte(advTypeChat)
    ..addByte(0) // flags
    ..addByte(0xFF) // flood path
    ..add(List<int>.filled(64, 0))
    ..add(Uint8List(32)..setRange(0, name.length, name.codeUnits))
    ..add(_u32(1790000000))
    ..add(_u32(0))
    ..add(_u32(0))
    ..add(_u32(1790000000));
  return b.toBytes();
}

/// A raw over-the-air advert wrapped in PUSH_CODE_LOG_RX_DATA (0x88), the
/// firehose the radio sends for everything it hears. routeType 0x01 keeps it
/// off the flood/direct transport-byte path.
Uint8List _rxAdvertFrame(int keyByte, String name) {
  final header = (payloadTypeADVERT << 2) | 0x01;
  final payload = BytesBuilder()
    ..add(List<int>.filled(32, keyByte))
    ..add(_u32(1790000000)) // timestamp
    ..add(List<int>.filled(64, 0)) // signature
    ..addByte(advTypeChat | 0x80) // type + hasName
    ..add(name.codeUnits)
    ..addByte(0); // C-string terminator
  return (BytesBuilder()
        ..addByte(pushCodeLogRxData)
        ..addByte(0) // snr
        ..addByte(0) // rssi
        ..addByte(header)
        ..addByte(0) // pathLenRaw -> no path
        ..add(payload.toBytes()))
      .toBytes();
}

void main() {
  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late List<Uint8List> sent;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    connector = MeshCoreConnector();
    connector.contactsForTest.clear();
    sent = [];
    connector.sendFrameOverrideForTest = sent.add;
    connector.setConnectedForTest();
    // The radio's auto-add policy says chat nodes are eligible; pre-fix this is
    // exactly what made the client promote every overheard chat advert.
    connector.handleFrameForTest(
      Uint8List.fromList([respCodeAutoAddConfig, autoAddChatFlag]),
    );
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  Set<String> contactNames() =>
      connector.contactsForTest.map((c) => c.name).toSet();
  Set<String> discoveredNames() =>
      connector.discoveredContactsForTest.map((c) => c.name).toSet();
  int getContactsRequests() =>
      sent.where((f) => f.isNotEmpty && f[0] == cmdGetContacts).length;

  test(
    'a NEW_ADVERT push for an unknown node stays out of the contact list',
    () async {
      connector.handleFrameForTest(
        _contactFrame(0x44, 'Delta', code: pushCodeNewAdvert),
      );
      await Future<void>.delayed(Duration.zero);

      expect(
        contactNames(),
        isNot(contains('Delta')),
        reason: 'a live advert must not be promoted to a persisted contact',
      );
      expect(
        discoveredNames(),
        contains('Delta'),
        reason: 'it belongs in discovery instead',
      );
    },
  );

  test(
    'a raw over-the-air advert (0x88) stays out of the contact list',
    () async {
      connector.handleFrameForTest(_rxAdvertFrame(0x55, 'Echo'));
      await Future<void>.delayed(Duration.zero);

      expect(contactNames(), isNot(contains('Echo')));
      expect(discoveredNames(), contains('Echo'));
    },
  );

  test(
    'an unknown auto-add-eligible advert nudges a contact reconcile',
    () async {
      final before = getContactsRequests();
      connector.handleFrameForTest(
        _contactFrame(0x66, 'Foxtrot', code: pushCodeNewAdvert),
      );
      // The reconcile is debounced; give it room to fire.
      await Future<void>.delayed(const Duration(milliseconds: 1200));

      expect(
        getContactsRequests(),
        greaterThan(before),
        reason: 'a new advert should pull the radio truth, not add locally',
      );
    },
  );

  test(
    'the contact sync stream still populates the list (sync is truth)',
    () async {
      await connector.getContacts();
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeContactsStart, ..._u32(1)]),
      );
      connector.handleFrameForTest(_contactFrame(0x77, 'Golf'));
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeEndOfContacts, ..._u32(0)]),
      );
      await Future<void>.delayed(Duration.zero);

      expect(contactNames(), contains('Golf'));
    },
  );

  test('a NEW_ADVERT for an EXISTING contact still refreshes it', () async {
    await connector.getContacts();
    connector.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, ..._u32(1)]),
    );
    connector.handleFrameForTest(_contactFrame(0x88, 'Hotel'));
    connector.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, ..._u32(0)]),
    );
    await Future<void>.delayed(Duration.zero);
    expect(contactNames(), contains('Hotel'));

    // A later advert for the same node must keep it (it is radio truth).
    connector.handleFrameForTest(
      _contactFrame(0x88, 'Hotel', code: pushCodeNewAdvert),
    );
    await Future<void>.delayed(Duration.zero);
    expect(contactNames(), contains('Hotel'));
  });

  // #1399: the nudge above had no termination condition. A held DM
  // introduction is re-offered by the radio as a synthetic NEW_ADVERT after
  // every contacts sync and is never in the contact list, so the client
  // answered every re-offer with another sync, about once a second,
  // indefinitely. Measured over seven hours on the owner's radios. Free space
  // in the contact table is not an exit: it continued at 341 of 350.
  group('the reconcile nudge terminates (#1399)', () {
    // Past the 800 ms debounce, so each wait sees the sync or its absence.
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 950));

    /// The radio answers the sync that just went out with nothing, which is
    /// what it always answers while an introduction is held.
    ///
    /// This has to come AFTER the debounce has fired, not before: a reply that
    /// arrives before the request leaves `_isLoadingContacts` set, and then
    /// every later nudge is suppressed by that instead of by the fix. A first
    /// draft of these tests got that wrong and passed for the wrong reason.
    void emptySyncReply() {
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeContactsStart, ..._u32(0)]),
      );
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeEndOfContacts, ..._u32(0)]),
      );
    }

    /// One turn of the loop the log captured: the radio re-offers a held
    /// sender, the nudge fires, and the sync comes back empty.
    Future<void> reOfferAndEmptySync(int keyByte, String name) async {
      connector.handleFrameForTest(
        _contactFrame(keyByte, name, code: pushCodeNewAdvert),
      );
      await settle();
      emptySyncReply();
      await Future<void>.delayed(Duration.zero);
    }

    test('a re-offered key nudges once, not once per advert', () async {
      await reOfferAndEmptySync(0x91, 'intro-919191');
      expect(getContactsRequests(), 1, reason: 'the first ask is the point');

      for (var i = 0; i < 4; i++) {
        await reOfferAndEmptySync(0x91, 'intro-919191');
      }

      expect(
        getContactsRequests(),
        1,
        reason:
            'a completed sync already declined to deliver this key; asking '
            'again is the loop',
      );
    });

    test('a different unsaved key still gets its own nudge', () async {
      await reOfferAndEmptySync(0x92, 'intro-929292');
      await reOfferAndEmptySync(0x93, 'intro-939393');

      expect(
        getContactsRequests(),
        2,
        reason: 'suppression is per key, not a global off switch',
      );
    });

    test('a sync that delivers the key lets it nudge again', () async {
      await reOfferAndEmptySync(0x94, 'Indigo');
      expect(getContactsRequests(), 1);

      // The radio delivers it as a real contact, which answers the question
      // the nudge was asking.
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeContactsStart, ..._u32(1)]),
      );
      connector.handleFrameForTest(_contactFrame(0x94, 'Indigo'));
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeEndOfContacts, ..._u32(0)]),
      );
      await Future<void>.delayed(Duration.zero);
      expect(contactNames(), contains('Indigo'));

      connector.contactsForTest.clear();
      await reOfferAndEmptySync(0x94, 'Indigo');

      expect(
        getContactsRequests(),
        2,
        reason: 'the suppression is cleared once the key arrives for real',
      );
    });

    test('a reconnect starts fresh, because the next radio has its own '
        'contact list', () async {
      await reOfferAndEmptySync(0x95, 'intro-959595');
      expect(getContactsRequests(), 1);

      await connector.disconnect();
      connector.setConnectedForTest();
      connector.handleFrameForTest(
        Uint8List.fromList([respCodeAutoAddConfig, autoAddChatFlag]),
      );

      await reOfferAndEmptySync(0x95, 'intro-959595');

      expect(
        getContactsRequests(),
        2,
        reason: 'suppression must not outlive the connection it was learned on',
      );
    });
  });
}
