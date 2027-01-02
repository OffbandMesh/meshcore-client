import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/models/channel_message.dart';
import 'package:meshcore_open/services/store_consolidation_service.dart';
import 'package:meshcore_open/storage/channel_message_store.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

/// #1492: what a launch does with a stray store it has met before. The app
/// keeps no record of deletions, so the record of a past merge is the only
/// thing that stops a later one from bringing deleted messages back.
const radio = 'aabbccddee';
const psk = '00112233445566778899aabbccddeeff';
const key = 'channel_messages_${radio}psk_$psk';
const recordsKey = 'store_consolidation_records_v2';

DateTime at(int minute) => DateTime(2027, 1, 1, 12, minute);

ChannelMessage msg(
  String id,
  int minute, {
  bool outgoing = false,
  bool received = true,
}) => ChannelMessage(
  senderName: 'Tester',
  text: 'message $id',
  timestamp: at(minute),
  rxTime: outgoing || !received ? null : at(minute),
  isOutgoing: outgoing,
  messageId: id,
);

ChannelMessageStore channels() => ChannelMessageStore()
  ..setPublicKeyHex = radio.padRight(64, '0')
  ..channelPskResolver = (_) => psk;

Future<List<String>> shown() async =>
    (await channels().loadChannelMessages(0)).map((m) => m.messageId).toList();

void main() {
  late OffbandDatabase db;
  late BlobStore current;
  late Directory tmp;
  late String path;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    current = BlobStore(db);
    BlobStore.overrideForTest(current);
    tmp = Directory.systemTemp.createTempSync('stray_records');
    path = '${tmp.path}/offband_store.sqlite';
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  /// Writes the stray's history as of [minute], which is also when its file
  /// says it was last written.
  void writeStray(String value, int minute) {
    final s = sqlite3.open(path);
    s.execute(
      'CREATE TABLE IF NOT EXISTS stored_blobs(key TEXT PRIMARY KEY, '
      'value TEXT)',
    );
    s.execute('INSERT OR REPLACE INTO stored_blobs VALUES(?, ?)', [key, value]);
    s.close();
    File(path).setLastModifiedSync(at(minute));
  }

  String encode(List<ChannelMessage> messages) =>
      ChannelMessageStore.encodeHistoryForTest(messages);

  Future<void> launch() => StoreConsolidationService.mergeStrays({path});

  Map<String, dynamic>? record() {
    final raw = PrefsManager.instance.getString(recordsKey);
    if (raw == null) return null;
    return (jsonDecode(raw) as Map<String, dynamic>)[path]
        as Map<String, dynamic>?;
  }

  Future<void> setRecord(String signature, List<String> pending) =>
      PrefsManager.instance.setString(
        recordsKey,
        jsonEncode({
          path: {'sig': signature, 'pending': pending},
        }),
      );

  String mark(String element) => 'msg:${sha256.convert(utf8.encode(element))}';

  test('a deleted message stays deleted when the stray grows, and the new '
      'message arrives', () async {
    writeStray(encode([msg('a', 1), msg('b', 2)]), 5);
    await launch();
    expect(await shown(), ['a', 'b']);
    await channels().removeChannelMessage(0, msg('a', 1));

    writeStray(
      encode([
        msg('a', 1),
        msg('b', 2),
        msg('c', 7),
        msg('sent', 8, outgoing: true),
      ]),
      9,
    );
    await launch();
    expect(await shown(), ['b', 'c', 'sent']);
  });

  test('an unchanged stray is not merged again', () async {
    writeStray(encode([msg('a', 1)]), 5);
    await launch();
    await channels().removeChannelMessage(0, msg('a', 1));
    await launch();
    expect(await shown(), isEmpty);
  });

  test('a message with no receive time is left out of a later merge', () async {
    writeStray(encode([msg('a', 1)]), 5);
    await launch();
    // Its claimed time is the sender's, so it proves nothing about arrival.
    writeStray(encode([msg('a', 1), msg('claimed', 8, received: false)]), 9);
    await launch();
    expect(await shown(), ['a']);
  });

  test('a stray marked done by an older build is left alone until it '
      'grows', () async {
    writeStray(encode([msg('a', 1)]), 5);
    await PrefsManager.instance.setString(
      'store_consolidation_sigs_v1',
      jsonEncode({
        path: '${at(5).millisecondsSinceEpoch}:${File(path).lengthSync()}',
      }),
    );
    await launch();
    expect(await shown(), isEmpty);
    expect(record(), isNotNull);

    writeStray(encode([msg('a', 1), msg('b', 7)]), 9);
    await launch();
    expect(await shown(), ['b']);
  });

  test('messages still in the write-ahead log count as a change', () async {
    writeStray(encode([msg('a', 1)]), 5);
    final open = sqlite3.open(path);
    addTearDown(open.close);
    open.execute('PRAGMA journal_mode = WAL');
    open.execute('PRAGMA wal_autocheckpoint = 0');
    File(path).setLastModifiedSync(at(5));
    await launch();
    expect(await shown(), ['a']);

    final before = File(path).statSync();
    open.execute('UPDATE stored_blobs SET value = ? WHERE key = ?', [
      encode([msg('a', 1), msg('b', 7)]),
      key,
    ]);
    // The case is only real if the main file looks untouched.
    expect(File(path).statSync().size, before.size);
    expect(File(path).statSync().modified, before.modified);
    await launch();
    expect(await shown(), ['a', 'b']);
  });

  test('one unreadable message does not cost the rest, and is not marked '
      'done', () async {
    final good = jsonDecode(encode([msg('a', 1), msg('b', 2)])) as List;
    final bad = {...good.first as Map<String, dynamic>, 'text': 7};
    writeStray(jsonEncode([good[0], bad, good[1]]), 5);
    await launch();
    expect(await shown(), ['a', 'b']);
    expect(record()!['pending'], [mark(jsonEncode(bad))]);

    // It is looked at again every launch, which must not undo a deletion.
    await channels().removeChannelMessage(0, msg('a', 1));
    await launch();
    expect(await shown(), ['b']);
    expect(record()!['pending'], [mark(jsonEncode(bad))]);
  });

  test('a message that could not be read before is offered once it '
      'can', () async {
    writeStray(encode([msg('a', 1), msg('b', 2)]), 5);
    final element = jsonEncode((jsonDecode(encode([msg('a', 1)])) as List)[0]);
    await setRecord(
      '${at(5).millisecondsSinceEpoch}:${File(path).lengthSync()}',
      [mark(element)],
    );
    await launch();
    expect(await shown(), ['a'], reason: 'b may have been deleted here');
    expect(record()!['pending'], isEmpty);
  });

  test('a channel that could not be written is not marked done, and is '
      'retried in full', () async {
    await current.write(key, 'not json');
    writeStray(encode([msg('a', 1)]), 5);
    await launch();
    expect(await current.read(key), 'not json', reason: 'never overwritten');
    expect(record()!['pending'], ['key:0:$key']);

    await current.write(key, encode([msg('b', 2)]));
    await launch();
    expect(await shown(), ['a', 'b']);
    expect(record()!['pending'], isEmpty);
  });

  test('a channel that fails in a later merge keeps its own cutoff', () async {
    writeStray(encode([msg('a', 1)]), 5);
    await launch();
    await channels().removeChannelMessage(0, msg('a', 1));

    await current.write(BlobStore.migratedMarkerKey, 'not json');
    current.resetMigratedKeyCache();
    writeStray(encode([msg('a', 1), msg('b', 7)]), 9);
    await launch();
    expect(record()!['pending'], ['key:${at(5).millisecondsSinceEpoch}:$key']);

    await current.write(BlobStore.migratedMarkerKey, jsonEncode([key]));
    current.resetMigratedKeyCache();
    await launch();
    expect(await shown(), ['b']);
    expect(record()!['pending'], isEmpty);
  });

  test('nothing is written while the format marker is unreadable', () async {
    await current.write(BlobStore.migratedMarkerKey, 'not json');
    writeStray(encode([msg('a', 1)]), 5);
    await launch();
    expect(await current.read(key), isNull);
    expect(record()!['pending'], ['key:0:$key']);
  });

  test('unreadable records stop the merge instead of starting over', () async {
    writeStray(encode([msg('a', 1)]), 5);
    await PrefsManager.instance.setString(recordsKey, 'not json');
    await expectLater(launch(), throwsFormatException);
    expect(await shown(), isEmpty);
    expect(PrefsManager.instance.getString(recordsKey), 'not json');
  });

  test('the stray file itself is never changed', () async {
    writeStray(encode([msg('a', 1)]), 5);
    final before = File(path).readAsBytesSync();
    await launch();
    expect(File(path).readAsBytesSync(), before);
    expect(File(path).lastModifiedSync(), at(5));
  });
}
