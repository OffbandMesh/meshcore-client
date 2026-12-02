// #1384, epic #1267: turning a radio's held-introduction report into the
// awaiting-acceptance state built in #1383.
//
// The sub-code and its payload are still unassigned on the firmware side, and
// allocation there is merge-ordered, so no number is guessed here. What IS
// determinable is the correlation (which pending message a report names) and
// the capability gate, so those are built and tested now and the byte parse is
// a thin adapter over them later.

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/connector/offband_dm_intro.dart';
import 'package:meshcore_open/models/contact.dart';
import 'package:meshcore_open/models/message.dart';
import 'package:meshcore_open/services/app_debug_log_service.dart';
import 'package:meshcore_open/services/message_retry_service.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

/// A contact in the respCodeContact layout, which is how the connector's
/// contact list is populated from radio truth.
Uint8List _contactFrame(int keyByte, String name) {
  final b = BytesBuilder()
    ..addByte(respCodeContact)
    ..add(List<int>.filled(32, keyByte))
    ..addByte(advTypeChat)
    ..addByte(0)
    ..addByte(0xFF)
    ..add(List<int>.filled(64, 0))
    ..add(Uint8List(32)..setRange(0, name.length, name.codeUnits))
    ..add(_u32(1790000000))
    ..add(_u32(0))
    ..add(_u32(0))
    ..add(_u32(1790000000));
  return b.toBytes();
}

Contact _contact(int keyByte) => Contact(
  publicKey: Uint8List.fromList(List<int>.filled(32, keyByte)),
  receivedName: 'Unproven',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  lastSeen: DateTime.now(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the sub-code stays off until firmware assigns it', () {
    test('it is unassigned, so no frame can be read as this report', () {
      // Null is the safety property, not an oversight: while it holds, the
      // 0xC5 dispatcher never offers a frame to a parser whose payload layout
      // is not fixed, so a real frame cannot be misread.
      expect(offbandUiDmIntroHeld, isNull);
    });

    test('no sub-code matches while it is unassigned, including 0x00', () {
      for (final sub in [0x00, 0x01, 0x18, 0x1C, 0x7F, 0xFF]) {
        expect(
          isDmIntroHeldSubCode(sub),
          isFalse,
          reason:
              'an unassigned sub-code must not claim 0x${sub.toRadixString(16)}',
        );
      }
    });
  });

  group('correlation: which pending message a report names', () {
    late MessageRetryService svc;
    final sends = <String>[];

    setUp(() {
      sends.clear();
      svc = MessageRetryService()..setMinAckWindowForTest(1);
      svc.initialize(
        RetryServiceConfig(
          sendMessage: (_, text, _, _) async => sends.add(text),
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
        ),
      );
    });

    tearDown(() => svc.dispose());

    test('no message in flight means nothing to name', () {
      expect(
        svc.pendingMessageIdForContact(_contact(0x11).publicKeyHex),
        isNull,
      );
    });

    test('it names the in-flight message to that contact', () async {
      await svc.sendMessageWithRetry(contact: _contact(0x11), text: 'hi');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(
        svc.pendingMessageIdForContact(_contact(0x11).publicKeyHex),
        isNotNull,
      );
      expect(
        svc.pendingMessageIdForContact(_contact(0x22).publicKeyHex),
        isNull,
        reason: 'a different contact must not be named',
      );
    });

    test('an attempt number that does not match is ignored rather than '
        'applied to the wrong attempt', () async {
      await svc.sendMessageWithRetry(contact: _contact(0x11), text: 'hi');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final key = _contact(0x11).publicKeyHex;

      expect(svc.pendingMessageIdForContact(key, attempt: 0), isNotNull);
      expect(
        svc.pendingMessageIdForContact(key, attempt: 2),
        isNull,
        reason:
            'a report that arrives after this side moved on must not be '
            'applied to a later attempt',
      );
    });
  });

  group('the connector entry is capability-gated', () {
    late MeshCoreConnector connector;
    late AppDebugLogService log;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      PrefsManager.reset();
      await PrefsManager.initialize();
      log = AppDebugLogService()..setEnabled(true);
      connector = MeshCoreConnector()..setAppDebugLogServiceForTest(log);
      connector.setConnectedForTest();
    });

    String lastLog() => log.entries.isEmpty ? '' : log.entries.last.message;

    test('a radio that does not answer 0xC5 cannot park a message', () {
      // The return value alone would be over-determined: with no capability,
      // no contact and no retry service this refuses three times over. The log
      // line is what identifies WHICH branch refused, so this test proves the
      // gate rather than merely observing a false.
      connector.handleFrameForTest(_contactFrame(0x11, 'Known'));

      expect(
        connector.handleDmHeldForIntroduction(
          Uint8List.fromList(List<int>.filled(6, 0x11)),
        ),
        isFalse,
      );
      expect(
        lastLog(),
        contains('does not answer 0xC5'),
        reason:
            'the capability gate must be the thing that refused, not the '
            'contact lookup behind it',
      );
    });

    test('an unknown contact prefix is refused, not invented', () {
      connector.setFirmwareVerCodeForTest(22);
      connector.handleFrameForTest(_contactFrame(0x11, 'Known'));

      expect(
        connector.handleDmHeldForIntroduction(
          Uint8List.fromList(List<int>.filled(6, 0x99)),
        ),
        isFalse,
      );
    });

    test('a known contact with nothing in flight is refused', () {
      connector.setFirmwareVerCodeForTest(22);
      connector.handleFrameForTest(_contactFrame(0x11, 'Known'));

      expect(
        connector.handleDmHeldForIntroduction(
          Uint8List.fromList(List<int>.filled(6, 0x11)),
        ),
        isFalse,
        reason: 'there is no message to hold',
      );
    });
  });

  group('MessageStatus carries the states this path sets', () {
    test('both states exist and are last, because status.index persists', () {
      expect(MessageStatus.values[4], MessageStatus.awaitingAcceptance);
      expect(MessageStatus.values[5], MessageStatus.notAccepted);
    });
  });
}
