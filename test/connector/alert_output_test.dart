// #1479: the alert output setting (meshcore-firmware#2854), on a board with
// both a buzzer and a vibration motor. Gated on advert tag 0x0B, read with
// 0x26, written with 0x27, the SET reply re-read rather than echoed.
//
// Pins the gate (the tag, and nothing sent without it), that the shown value
// is always the radio's reply and never the tap, that a refusal carries its
// reason, and that Cycle alert output is offered only where the radio's mask
// says so.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An Offband device-info reply with the buzzer's caps bit set.
List<int> _deviceInfo() {
  final v = ascii.encode('1.5.0-1.17.0');
  final f = Uint8List(87);
  f[0] = 13;
  f[1] = 22;
  f.setRange(60, 60 + v.length, v);
  f[84] = offbandCap2NotifyScope;
  return f;
}

/// A `0xC5` `0x1C` advert reply carrying [tags] as zero-length records.
List<int> _advert(List<int> tags) => [
  cmdOffbandDeviceUi,
  offbandUiInfoGet,
  for (final t in tags) ...[t, 0x00],
];

void main() {
  group('frames', () {
    test('GET and SET encode as the plan of record says', () {
      expect(buildAlertOutputGetFrame(), [0xC5, 0x26]);
      expect(buildAlertOutputSetFrame(AlertOutput.tuneAndVibrate), [
        0xC5,
        0x27,
        0,
      ]);
      expect(buildAlertOutputSetFrame(AlertOutput.tuneOnly), [0xC5, 0x27, 1]);
      expect(buildAlertOutputSetFrame(AlertOutput.vibrateOnly), [
        0xC5,
        0x27,
        2,
      ]);
      expect(buildAlertOutputSetFrame(AlertOutput.off), [0xC5, 0x27, 3]);
    });

    test('each value decodes from a GET and from a SET reply', () {
      for (final o in AlertOutput.values) {
        for (final sub in [offbandUiAlertOutputGet, offbandUiAlertOutputSet]) {
          final r = parseAlertOutputReply(
            Uint8List.fromList([0xC5, sub, o.code]),
          );
          expect(r!.isError, isFalse);
          expect(r.alertOutput, o);
        }
      }
    });

    test('an unknown value is an error the user sees, not a fallback', () {
      final r = parseAlertOutputReply(Uint8List.fromList([0xC5, 0x26, 4]));
      expect(r!.isError, isTrue);
      expect(r.alertOutput, isNull);
      expect(r.errorMessage, contains('unknown alert output'));
    });

    test('a truncated reply or another sub-code is not an alert reply', () {
      expect(parseAlertOutputReply(Uint8List.fromList([0xC5, 0x26])), isNull);
      expect(
        parseAlertOutputReply(Uint8List.fromList([0xC5, 0x01, 0])),
        isNull,
      );
      expect(
        parseAlertOutputReply(Uint8List.fromList([0xC4, 0x26, 0])),
        isNull,
      );
    });

    test('the labels are the four the issue names', () {
      expect(AlertOutput.values.map((o) => o.label), [
        'Tune and vibrate',
        'Tune only',
        'Vibrate only',
        'Off',
      ]);
    });
  });

  group('Cycle alert output button action', () {
    Set<ButtonAction> offered(int mask) => parseButtonMatrixReply(
      Uint8List.fromList([0xC5, 0x03, mask, 0]),
    )!.matrix!.availableActions.toSet();

    test('is action 5', () {
      expect(ButtonAction.cycleAlertOutput.code, 0x05);
      expect(ButtonAction.fromCode(0x05), ButtonAction.cycleAlertOutput);
    });

    test('is offered when the mask sets bit 5 (an X1)', () {
      expect(offered(0x3F), contains(ButtonAction.cycleAlertOutput));
    });

    test('is not offered without bit 5 (a T1000-E sends 0x1F)', () {
      expect(offered(0x1F), isNot(contains(ButtonAction.cycleAlertOutput)));
    });

    test('an assignment of it from the radio is read, not skipped', () {
      final r = parseButtonMatrixReply(
        Uint8List.fromList([0xC5, 0x03, 0x3F, 1, 0x02, 0x05]),
      );
      expect(
        r!.matrix!.assignments[ButtonSequence.triple],
        ButtonAction.cycleAlertOutput,
      );
    });
  });

  group('connector', () {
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
      connector.sendFrameOverrideForTest = (data) => sent.add(data.toList());
      connector.setConnectedForTest();
    });

    tearDown(() async {
      BlobStore.clearTestOverride();
      await db.close();
    });

    bool sentSub(int sub) => sent.any(
      (f) => f.length >= 2 && f[0] == cmdOffbandDeviceUi && f[1] == sub,
    );

    void connectWith(List<int> tags) {
      connector.handleFrameForTest(_deviceInfo());
      connector.handleFrameForTest(Uint8List.fromList(_advert(tags)));
    }

    test(
      'a radio without tag 0x0B is never asked, and offers nothing',
      () async {
        connectWith([offbandInfoTagChanNotify]);
        expect(connector.supportsAlertOutput, isFalse);
        expect(sentSub(offbandUiAlertOutputGet), isFalse);

        await connector.requestAlertOutput();
        await connector.setAlertOutput(AlertOutput.off);
        expect(sentSub(offbandUiAlertOutputGet), isFalse);
        expect(sentSub(offbandUiAlertOutputSet), isFalse);
        expect(connector.alertOutput, isNull);
      },
    );

    test('a radio with tag 0x0B is read when the advert settles', () {
      connectWith([offbandInfoTagAlertOutput]);
      expect(connector.supportsAlertOutput, isTrue);
      expect(sentSub(offbandUiAlertOutputGet), isTrue);
      expect(connector.alertOutput, isNull, reason: 'nothing answered yet');

      connector.handleFrameForTest([0xC5, 0x26, 2]);
      expect(connector.alertOutput, AlertOutput.vibrateOnly);
    });

    test(
      'a SET shows the value the radio stored, not the one asked for',
      () async {
        connectWith([offbandInfoTagAlertOutput]);
        connector.handleFrameForTest([0xC5, 0x26, 0]);
        sent.clear();

        await connector.setAlertOutput(AlertOutput.off);
        expect(sent, [
          [0xC5, 0x27, 3],
        ]);
        expect(
          connector.alertOutput,
          AlertOutput.tuneAndVibrate,
          reason: 'unchanged until the radio answers',
        );

        connector.handleFrameForTest([0xC5, 0x27, 1]);
        expect(connector.alertOutput, AlertOutput.tuneOnly);
        expect(connector.deviceUiError, isNull);
      },
    );

    test('ERR_MALFORMED shows a reason on the alert output surface', () async {
      connectWith([offbandInfoTagAlertOutput]);
      connector.handleFrameForTest([0xC5, 0x26, 0]);

      await connector.setAlertOutput(AlertOutput.vibrateOnly);
      connector.handleFrameForTest([0xC5, 0x7F, 0x05]);
      expect(connector.deviceUiErrorSurface, DeviceUiSurface.alertOutput);
      expect(
        connector.deviceUiError,
        'The radio did not accept that alert output',
      );
      expect(connector.alertOutput, AlertOutput.tuneAndVibrate);
    });

    test('ERR_UNSUPPORTED_ACTION says why, in this setting\'s words', () async {
      connectWith([offbandInfoTagAlertOutput]);
      await connector.setAlertOutput(AlertOutput.tuneOnly);
      connector.handleFrameForTest([0xC5, 0x7F, 0x01]);
      expect(connector.deviceUiErrorSurface, DeviceUiSurface.alertOutput);
      expect(connector.deviceUiError, contains('vibration motor'));
    });

    test('an unknown stored value is shown as an error, not a choice', () {
      connectWith([offbandInfoTagAlertOutput]);
      connector.handleFrameForTest([0xC5, 0x26, 9]);
      expect(connector.alertOutput, isNull);
      expect(connector.deviceUiError, contains('unknown alert output'));
    });

    test('one radio\'s value is gone after a disconnect', () async {
      connectWith([offbandInfoTagAlertOutput]);
      connector.handleFrameForTest([0xC5, 0x26, 3]);
      expect(connector.alertOutput, AlertOutput.off);

      await connector.disconnect();
      expect(connector.alertOutput, isNull);
      expect(connector.supportsAlertOutput, isFalse);
    });
  });
}
