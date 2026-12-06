import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/meshcore_protocol.dart';
import 'package:meshcore_open/services/message_retry_service.dart';
import 'package:meshcore_open/services/path_history_service.dart';
import 'package:meshcore_open/services/storage_service.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// #1392: the radio copies every raw reception to the app, including damaged
// ones it then refuses. A garbled header byte made the app parse from the
// wrong offset, so Nearby Repeaters listed `6a3d8d2c` and `6a3d03da`: tails of
// real paths, cut where no hop boundary is. A: drop what the firmware's own
// parser (Dispatcher::tryParsePacket) refuses. B: an ID is listed only once
// two packets name it.

Uint8List _hex(String s) => Uint8List.fromList([
  for (final b in s.trim().split(RegExp(r'\s+'))) int.parse(b, radix: 16),
]);

// Captured 2026-12-05 from Ben's radio. Each damaged frame is a copy of an
// ordinary packet whose header byte arrived wrong.
final _damaged0730 = _hex(
  '88 2e d6 b8 1e 50 00 82 c3 e9 39 75 c9 86 9a ac 01 6a 3d 8d 2c c7 e0 cb 0c '
  'd1 9a 7b d5 54 ca 34 a0 de b7 af cf a5 b8 1e 50 0a f6 3d d6 e0 c9 d8 72 5b '
  'c4 83 bd b1 52 7e 11 27 64 41 f7 a3 37 a4 4e 89 a0 dd 13 88',
);
final _clean0730 = _hex(
  '88 2f d6 1d 47 c3 00 82 c3 e9 39 75 c9 86 9a ac 01 6a 3d 8d 2c c7 e0 cb 0c '
  'd1 9a 7b d5 54 ca 34 a0 de b7 af cf a5 b8 1e 50 0a f6 3d d6 e0 c9 d8 72 5b '
  'c4 83 bd b1 52 7e 11 27 64 41 f7 a3 37 a4 4e 89 a0 dd 13 88',
);
final _damaged0927 = _hex(
  '88 2f d7 e0 45 60 75 a2 f7 86 9a 24 df 6a 3d 18 0a b6 59 67 dc 31 d5 3a 2a '
  'd3 8d d3 ba cb fb 1a e0 b9 16 6f fe bb 63 2f 21 6f aa 1e 56 31 0a 0b 56 90',
);
final _clean0927 = _hex(
  '88 2e d7 15 45 60 75 a2 f7 86 9a 24 df 6a 3d 18 0a b6 59 67 dc 31 d5 3a 2a '
  'd3 8d d3 ba cb fb 1a e0 b9 16 6f fe bb 63 2f 21 6f aa 1e 56 31 0a 0b 56 90',
);
final _damaged1415 = _hex(
  '88 2f d1 1b 1b c3 00 82 c3 f9 2c 1d e4 86 9a ac 01 6a 3d 03 da e7 88 ae 77 '
  '9a 9e 25 21 1c 73 51 89 7e 6c c9 78 e8 a1 e9 4d 2c 7c 0f 1e 30 ec 06 1b 1b '
  '0f 49 94 9b',
);

/// A flood PUSH_CODE_LOG_RX_DATA frame with a free-form header and path byte.
Uint8List _rxFrame({
  int payloadType = payloadTypeGRPTXT,
  int version = 0,
  required int pathLenRaw,
  required List<int> path,
  List<int> payload = const [1, 2, 3, 4],
}) {
  return (BytesBuilder()
        ..addByte(pushCodeLogRxData)
        ..addByte(-12 & 0xFF)
        ..addByte(0)
        ..addByte((version << 6) | (payloadType << 2) | 0x01)
        ..addByte(pathLenRaw)
        ..add(path)
        ..add(payload))
      .toBytes();
}

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);

List<int> _advertPayload(int keyByte, String name) =>
    (BytesBuilder()
          ..add(List<int>.filled(32, keyByte))
          ..add(_u32(1790000000))
          ..add(List<int>.filled(64, 0))
          ..addByte(advTypeChat | 0x80)
          ..add(name.codeUnits)
          ..addByte(0))
        .toBytes();

void main() {
  late OffbandDatabase db;
  late MeshCoreConnector connector;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));

    connector = MeshCoreConnector();
    connector.initialize(
      retryService: MessageRetryService(),
      pathHistoryService: PathHistoryService(StorageService()),
    );
    connector.setSelfPublicKeyForTest(
      Uint8List.fromList(List.filled(32, 0x0e)),
    );
    connector.sendFrameOverrideForTest = (_) {};
    connector.setConnectedForTest();
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  Set<String> prefixes() =>
      connector.directRepeaters.map((r) => r.prefixHex).toSet();

  void hear(Uint8List frame, {int times = 2}) {
    for (var i = 0; i < times; i++) {
      connector.handleFrameForTest(frame);
    }
  }

  group('A: frames the firmware refuses are dropped', () {
    test('the captured damaged frames add no repeater, even heard twice', () {
      hear(_damaged0730);
      hear(_damaged0927);
      hear(_damaged1415);
      expect(prefixes(), isEmpty);
    });

    test('their clean copies name the real last hop', () {
      hear(_clean0730);
      hear(_clean0927);
      expect(prefixes(), {'6a3d'});
    });

    test('a damaged copy never widens the real repeater it resembles', () {
      hear(_clean0730);
      hear(_damaged0730);
      hear(_damaged1415);
      expect(prefixes(), {'6a3d'});
    });

    test('the reserved width is dropped', () {
      hear(_rxFrame(pathLenRaw: 0xC1, path: [0x6a, 0x3d, 0x8d, 0x2c]));
      expect(prefixes(), isEmpty);
    });

    test('a payload version above 1 is dropped', () {
      hear(_rxFrame(version: 1, pathLenRaw: 0x41, path: [0x6a, 0x3d]));
      expect(prefixes(), isEmpty);
    });

    test('a path longer than the frame is dropped', () {
      hear(_rxFrame(pathLenRaw: 0x45, path: [0x6a, 0x3d], payload: const []));
      expect(prefixes(), isEmpty);
    });

    test('a path longer than the firmware allows is dropped', () {
      // 33 two-byte hops = 66 bytes, over MAX_PATH_SIZE (64).
      hear(
        _rxFrame(
          pathLenRaw: 0x40 | 33,
          path: List<int>.generate(66, (i) => i + 1),
        ),
      );
      expect(prefixes(), isEmpty);
    });

    test('a payload longer than the firmware allows is dropped', () {
      hear(
        _rxFrame(
          pathLenRaw: 0x41,
          path: [0x6a, 0x3d],
          // MAX_PACKET_PAYLOAD is 184.
          payload: List<int>.filled(185, 7),
        ),
      );
      expect(prefixes(), isEmpty);
    });
  });

  group('B: an ID is listed only after two packets name it', () {
    test('one packet is not enough; the second lists it', () {
      hear(_clean0927, times: 1);
      expect(prefixes(), isEmpty);
      hear(_clean0927, times: 1);
      expect(prefixes(), {'6a3d'});
    });

    test('two different one-off IDs do not confirm each other', () {
      hear(_rxFrame(pathLenRaw: 0x41, path: [0x6a, 0x3d]), times: 1);
      hear(_rxFrame(pathLenRaw: 0x41, path: [0x6a, 0x3e]), times: 1);
      expect(prefixes(), isEmpty);
    });

    test('widening to a longer ID also takes two packets', () {
      hear(_rxFrame(pathLenRaw: 0x41, path: [0xf2, 0x83]));
      expect(prefixes(), {'f283'});
      hear(_rxFrame(pathLenRaw: 0x81, path: [0xf2, 0x83, 0x9c]), times: 1);
      expect(prefixes(), {'f283'});
      hear(_rxFrame(pathLenRaw: 0x81, path: [0xf2, 0x83, 0x9c]), times: 1);
      expect(prefixes(), {'f2839c'});
    });

    test('an advert relay is held to the same rule', () {
      final advert = _rxFrame(
        payloadType: payloadTypeADVERT,
        pathLenRaw: 0x41,
        path: [0xf2, 0x83],
        payload: _advertPayload(0x55, 'Echo'),
      );
      hear(advert, times: 1);
      expect(prefixes(), isEmpty);
      hear(advert, times: 1);
      expect(prefixes(), {'f283'});
    });
  });
}
