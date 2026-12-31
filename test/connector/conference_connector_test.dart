// #1466: the Queen City Con switch in the connector. Gated on advert tag 0x0A,
// the SET reply's re-read value is the truth, refusals show on this surface,
// and the channel list re-reads only when the radio actually joined something.

import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_conference.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OffbandDatabase db;
  late MeshCoreConnector connector;
  late List<List<int>> sent;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
    sent = [];
    connector = MeshCoreConnector();
    connector.sendFrameOverrideForTest = (d) => sent.add(d.toList());
    connector.setConnectedForTest();
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  void advertise(List<int> tags) => connector.handleFrameForTest(
    Uint8List.fromList([
      cmdOffbandDeviceUi,
      offbandUiInfoGet,
      for (final t in tags) ...[t, 0x00],
    ]),
  );

  List<List<int>> conferenceFrames() => sent
      .where(
        (f) =>
            f.length >= 2 &&
            f[0] == cmdOffbandDeviceUi &&
            (f[1] == offbandUiConfGet || f[1] == offbandUiConfSet),
      )
      .toList();

  bool channelReadSent() => sent.any((f) => f.first == cmdGetChannel);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('the gate', () {
    test(
      'without tag 0x0A nothing is sent and the switch is unsupported',
      () async {
        // A GUI-less Offband radio: DM introductions (0x09), no conference tag.
        advertise([0x09]);
        expect(connector.supportsConference, isFalse);

        await connector.requestConferenceState();
        await connector.setConference(true);

        expect(conferenceFrames(), isEmpty);
      },
    );

    test(
      'with tag 0x0A the GET and SET go out as the firmware expects',
      () async {
        advertise([offbandInfoTagConference]);
        expect(connector.supportsConference, isTrue);
        await settle();
        sent.clear();

        await connector.requestConferenceState();
        await connector.setConference(true);
        await connector.setConference(false);

        expect(conferenceFrames(), [
          [0xC5, 0x24],
          [0xC5, 0x25, 1],
          [0xC5, 0x25, 0],
        ]);
      },
    );

    // The card reads on open, but it can open before the advert lands, and a
    // reconnect re-advertises under a card that is already open. Either way
    // the switch would sit disabled until the screen was reopened.
    test('the advert alone reads the switch, with no screen open', () async {
      advertise([offbandInfoTagConference]);
      await settle();

      expect(conferenceFrames(), [
        [0xC5, 0x24],
      ]);
    });
  });

  group('the state', () {
    setUp(() => advertise([offbandInfoTagConference]));

    test('null until the radio answers, then the GET value', () async {
      expect(connector.conferenceOn, isNull);
      await connector.requestConferenceState();
      connector.handleFrameForTest([0xC5, 0x24, 1]);
      expect(connector.conferenceOn, isTrue);
      expect(connector.conferenceLastSet, isNull);
    });

    test('the SET reply sets the state and keeps the counts', () async {
      await connector.setConference(true);
      connector.handleFrameForTest([0xC5, 0x25, 1, 4, 1, 0]);

      expect(connector.conferenceOn, isTrue);
      final outcome = connector.conferenceLastSet!;
      expect(outcome.requested, isTrue);
      expect(outcome.reply.counts!.joined, 4);
      expect(outcome.reply.counts!.already, 1);
      expect(outcome.keptOff, isFalse);
      expect(connector.deviceUiError, isNull);
    });

    test(
      'the re-read value wins over the request, and shows as an error',
      () async {
        await connector.setConference(true);
        connector.handleFrameForTest([0xC5, 0x25, 0, 0, 0, 0]);

        expect(connector.conferenceOn, isFalse);
        expect(connector.conferenceLastSet!.keptOff, isTrue);
        expect(connector.deviceUiErrorSurface, DeviceUiSurface.conference);
        expect(connector.deviceUiError, 'The radio kept Queen City Con off');
      },
    );

    test('turning it off as asked is not an error', () async {
      await connector.setConference(false);
      connector.handleFrameForTest([0xC5, 0x25, 0, 0, 0, 0]);

      expect(connector.conferenceOn, isFalse);
      expect(connector.conferenceLastSet!.keptOff, isFalse);
      expect(connector.deviceUiError, isNull);
    });

    test('re-reading on open clears the previous result line', () async {
      await connector.setConference(true);
      connector.handleFrameForTest([0xC5, 0x25, 1, 2, 0, 0]);
      expect(connector.conferenceLastSet, isNotNull);

      await connector.requestConferenceState();
      expect(connector.conferenceLastSet, isNull);
    });
  });

  group('refusals', () {
    setUp(() => advertise([offbandInfoTagConference]));

    test('0x7F 1 on a SET is shown as no switch, on this surface', () async {
      await connector.setConference(true);
      connector.handleFrameForTest([0xC5, 0x7F, 1]);

      expect(connector.deviceUiErrorSurface, DeviceUiSurface.conference);
      expect(
        connector.deviceUiError,
        'This radio has no Queen City Con switch',
      );
    });

    test('0x7F 5 on a SET is shown as a rejected request', () async {
      await connector.setConference(true);
      connector.handleFrameForTest([0xC5, 0x7F, 5]);

      expect(connector.deviceUiErrorSurface, DeviceUiSurface.conference);
      expect(connector.deviceUiError, 'The radio could not read the request');
    });

    test('a refused GET is shown too, not just logged', () async {
      await connector.requestConferenceState();
      connector.handleFrameForTest([0xC5, 0x7F, 1]);

      expect(connector.deviceUiErrorSurface, DeviceUiSurface.conference);
      expect(
        connector.deviceUiError,
        'This radio has no Queen City Con switch',
      );
    });

    test(
      'a GET answered while a SET is out leaves the SET its refusal',
      () async {
        await connector.requestConferenceState();
        connector.handleFrameForTest([0xC5, 0x24, 1]);
        // Screen reopened, and the switch tapped before the re-read answered.
        await connector.requestConferenceState();
        await connector.setConference(false);
        connector.handleFrameForTest([0xC5, 0x24, 1]);
        connector.handleFrameForTest([0xC5, 0x7F, 5]);

        expect(connector.deviceUiErrorSurface, DeviceUiSurface.conference);
        expect(connector.deviceUiError, 'The radio could not read the request');
      },
    );

    test('the error stays until the next conference request', () async {
      await connector.setConference(true);
      connector.handleFrameForTest([0xC5, 0x7F, 1]);
      await settle();
      expect(connector.deviceUiError, isNotNull);

      await connector.setConference(true);
      expect(connector.deviceUiError, isNull);
    });
  });

  group('the channel list', () {
    setUp(() => advertise([offbandInfoTagConference]));

    test('is re-read when the SET joined channels', () async {
      await connector.setConference(true);
      sent.clear();
      connector.handleFrameForTest([0xC5, 0x25, 1, 3, 0, 0]);
      await settle();

      expect(channelReadSent(), isTrue);
    });

    test('is not re-read when nothing joined', () async {
      await connector.setConference(true);
      sent.clear();
      connector.handleFrameForTest([0xC5, 0x25, 1, 0, 5, 0]);
      connector.handleFrameForTest([0xC5, 0x25, 0, 0, 0, 0]);
      connector.handleFrameForTest([0xC5, 0x24, 1]);
      await settle();

      expect(channelReadSent(), isFalse);
    });
  });

  group('the switch state belongs to one radio', () {
    Future<void> switchedOn() async {
      advertise([offbandInfoTagConference]);
      await connector.setConference(true);
      connector.handleFrameForTest([0xC5, 0x25, 1, 1, 0, 0]);
      expect(connector.conferenceOn, isTrue);
    }

    test('a fresh device-info drops it', () async {
      await switchedOn();
      connector.clearDeviceUiStateForTest();

      expect(connector.conferenceOn, isNull);
      expect(connector.conferenceLastSet, isNull);
      expect(connector.supportsConference, isFalse);
    });

    test('a disconnect drops it', () async {
      await switchedOn();
      await connector.disconnect();

      expect(connector.conferenceOn, isNull);
      expect(connector.conferenceLastSet, isNull);
      expect(connector.supportsConference, isFalse);
    });
  });
}
