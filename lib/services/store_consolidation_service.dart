import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../storage/drift/blob_store.dart';
import '../storage/drift/offband_database.dart';
import '../storage/prefs_manager.dart';
import '../utils/app_logger.dart';
import 'stale_history_sweep.dart';
// sqlite3 (dart:ffi) is native-only; the conditional import keeps it out of the
// web build (#363/#367).
import '../storage/drift/db_snapshot_web.dart'
    if (dart.library.io) '../storage/drift/db_snapshot_io.dart';

/// What is known about a stray store that has been merged before (#1492).
///
/// [signature] is the store as it was when merged. [pending] names what could
/// not be recovered then: `key:<since>:<store key>` for a whole history, where
/// `since` is the cutoff it was being offered with (0 for everything), and
/// `msg:<hash>` for one unreadable message. Only those are offered again, so
/// one bad message cannot make every launch re-merge, and bring back, messages
/// the user has deleted since.
typedef StrayRecord = ({String signature, Set<String> pending});

/// Consolidation of message stores left in other locations (#367).
///
/// #363 pins the DB to one directory and migrates ONE prior store into it, but
/// a user who ran differently-built copies can have data split across several
/// stores. This adds the messages and contacts of every discovered store to the
/// current one, so nothing shows as a gap.
///
/// Native-only, and it NEVER deletes a source. Runs in `main()` after the
/// prefs→drift migration and before the stores are read into memory, so the UI
/// sees the consolidated data.
///
/// A store is merged in full the first time it is seen. One that a stray older
/// build has since GROWN is merged again, but contributes only messages
/// received after its last merge: the app keeps no record of deletions, so an
/// older message missing here may be one the user deleted (#1492). A store
/// whose signature is unchanged is not re-read, keeping startup cheap.
class StoreConsolidationService {
  StoreConsolidationService._();

  /// What builds before #1492 recorded: path to `mtime:length`. Read so their
  /// stores stay merged, and left in place for a build that still uses it.
  static const _legacySigKey = 'store_consolidation_sigs_v1';
  static const _recordsKey = 'store_consolidation_records_v2';

  /// Stores larger than this are skipped rather than read into memory, so a
  /// pathologically large file cannot stall startup. Well above any realistic
  /// message history; aging-out/archiving is a separate future feature.
  static const _defaultMaxStoreBytes = 200 * 1024 * 1024;

  static Future<void> run() async {
    // Web has a single OPFS/IndexedDB-backed store; there is nothing to scan,
    // and sqlite3 is unavailable there.
    if (kIsWeb) return;
    try {
      final current = await OffbandDatabase.pinnedDatabasePath();
      await mergeStrays(
        (await OffbandDatabase.discoverStorePaths())
            .where((path) => path != current && File(path).existsSync())
            .toSet(),
      );
    } catch (e) {
      // Nothing is recorded on failure, so it retries next launch. Sources are
      // untouched, so no data is lost.
      appLogger.error(
        'Store consolidation failed: $e. Will retry next launch; no data lost.',
        tag: 'Storage',
      );
    }
  }

  /// Merges whichever of [paths] are new, changed or incomplete, and records
  /// the outcome. Visible for testing.
  @visibleForTesting
  static Future<void> mergeStrays(Set<String> paths) async {
    final prefs = PrefsManager.instance;
    final records = _readRecords(prefs.getString(_recordsKey));
    final legacy = _readLegacySignatures(prefs.getString(_legacySigKey));
    final signatures = {for (final path in paths) path: _signatureOf(path)};

    var upgraded = false;
    for (final MapEntry(key: path, value: signature) in signatures.entries) {
      final old = legacy[path];
      if (old == null || records.containsKey(path)) continue;
      // The old form has no write-ahead log part. Same main file means the
      // store is left alone, and is recorded in the new form from here on.
      records[path] = (
        signature: _mainPart(signature) == old ? signature : old,
        pending: const {},
      );
      upgraded = true;
    }

    final toMerge = {
      ...pathsNeedingMerge({
        for (final e in records.entries) e.key: e.value.signature,
      }, signatures),
      for (final path in paths)
        if (records[path]?.pending.isNotEmpty ?? false) path,
    };
    if (toMerge.isNotEmpty) {
      final result = await consolidateStores(toMerge, prior: records);
      for (final path in toMerge) {
        if (result.unmerged.contains(path)) continue;
        records[path] = (
          signature: signatures[path]!,
          pending: result.pending[path] ?? const {},
        );
      }
      appLogger.info(
        'Store consolidation: merged from ${result.stores} store(s), '
        '${result.changed} key(s) updated.',
        tag: 'Storage',
      );
    }
    if (toMerge.isEmpty && !upgraded) return;
    await prefs.setString(
      _recordsKey,
      jsonEncode({
        for (final e in records.entries)
          e.key: {
            'sig': e.value.signature,
            'pending': e.value.pending.toList(),
          },
      }),
    );
  }

  /// The subset of [current] paths whose signature is new or differs from
  /// [prior] - i.e. stores that appeared or changed and must be (re)merged.
  /// Visible for testing.
  @visibleForTesting
  static List<String> pathsNeedingMerge(
    Map<String, String> prior,
    Map<String, String> current,
  ) => [
    for (final e in current.entries)
      if (prior[e.key] != e.value) e.key,
  ];

  /// Reads each store in [otherPaths] and adds what the current [BlobStore] is
  /// missing. Never fatal.
  ///
  /// A store over [maxStoreBytes], or one that cannot be read, is skipped and
  /// reported in `unmerged`, so the caller does not record it as done. What a
  /// readable store held but could not be recovered is in `pending`. A store
  /// with a record in [prior] contributes only what arrived since, plus what
  /// was pending. Visible for testing.
  @visibleForTesting
  static Future<
    ({
      int stores,
      int changed,
      Set<String> unmerged,
      Map<String, Set<String>> pending,
    })
  >
  consolidateStores(
    Iterable<String> otherPaths, {
    int maxStoreBytes = _defaultMaxStoreBytes,
    Map<String, StrayRecord> prior = const {},
  }) async {
    var stores = 0, changed = 0;
    final unmerged = <String>{};
    final pending = <String, Set<String>>{};
    for (final path in otherPaths) {
      final file = File(path);
      if (file.existsSync() && file.lengthSync() > maxStoreBytes) {
        appLogger.warn(
          'Consolidation: store $path is '
          '${(file.lengthSync() / 1024 / 1024).round()}MB, over the '
          '${(maxStoreBytes / 1024 / 1024).round()}MB guard; skipped to keep '
          'startup responsive.',
          tag: 'Storage',
        );
        unmerged.add(path);
        continue;
      }

      final ({Map<String, String> blobs, Map<String, List<String>> messages})
      stray;
      try {
        stray = readStrayStore(path);
      } catch (e) {
        appLogger.warn(
          'Consolidation: could not read store $path: $e (skipped)',
          tag: 'Storage',
        );
        unmerged.add(path);
        continue;
      }
      stores++;

      for (final entry in stray.blobs.entries) {
        if (!BlobStore.isBulkKey(entry.key)) continue;
        if (StaleHistorySweep.isHistoryKey(entry.key)) continue;
        if (await BlobStore.instance.mergeBlob(entry.key, entry.value)) {
          changed++;
        }
      }

      final result = await _mergeHistories(path, stray, prior[path]);
      changed += result.changed;
      if (result.pending.isNotEmpty) pending[path] = result.pending;
    }
    return (
      stores: stores,
      changed: changed,
      unmerged: unmerged,
      pending: pending,
    );
  }

  static Future<({int changed, Set<String> pending})> _mergeHistories(
    String path,
    ({Map<String, String> blobs, Map<String, List<String>> messages}) stray,
    StrayRecord? prior,
  ) async {
    final since = prior == null ? null : _lastWrite(prior.signature);
    final retry = prior?.pending ?? const <String>{};
    final retryKeys = {
      for (final mark in retry.where((m) => m.startsWith('key:')))
        mark.split(':').skip(2).join(':'): int.parse(mark.split(':')[1]),
    };
    final strayOnRows = _keysOnRows(stray.blobs);
    final pending = <String>{};
    var changed = 0, leftOut = 0, unreadable = 0;

    final keys = {
      ...stray.messages.keys,
      ...stray.blobs.keys,
    }.where(StaleHistorySweep.isHistoryKey);
    for (final key in keys) {
      final toRows = StaleHistorySweep.converterFor(key);
      final keySince = retryKeys[key] ?? since ?? 0;
      void failKey() => pending.add('key:$keySince:$key');

      final elements = [...?stray.messages[key]];
      // Once the stray put a key on rows, its blob there is a frozen copy that
      // still holds whatever was deleted afterwards.
      final blob = strayOnRows.contains(key) ? null : stray.blobs[key];
      if (blob != null && blob.isNotEmpty) {
        try {
          elements.addAll((jsonDecode(blob) as List<dynamic>).map(jsonEncode));
        } catch (e) {
          appLogger.error(
            'Consolidation: $key in $path will not decode: $e. It will be '
            'tried again next launch.',
            tag: 'Storage',
          );
          failKey();
        }
      }
      if (elements.isEmpty) continue;

      final converted = await _toRows(elements, toRows);
      final incoming = <MessageRowInput>[];
      final retried = <String>{};
      for (var i = 0; i < elements.length; i++) {
        final row = converted[i];
        if (row == null) {
          unreadable++;
          pending.add(_messageMark(elements[i]));
          continue;
        }
        incoming.add(row);
        if (retry.isNotEmpty && retry.contains(_messageMark(elements[i]))) {
          retried.add(row.mergeKey);
        }
      }

      final result = await BlobStore.instance.addMissingHistory(
        key,
        incoming,
        toRows,
        allow: keySince == 0
            ? null
            : (row) =>
                  retried.contains(row.mergeKey) ||
                  (_arrivedAt(row.payload) ?? 0) > keySince,
      );
      if (result.added > 0) changed++;
      leftOut += result.leftOut;
      if (!result.confirmed) failKey();
    }

    if (unreadable > 0) {
      appLogger.error(
        'Consolidation: $unreadable message(s) in $path could not be read. '
        'The rest were recovered; these will be tried again next launch.',
        tag: 'Storage',
      );
    }
    if (leftOut > 0) {
      appLogger.info(
        'Consolidation: left out $leftOut message(s) from $path that are '
        'missing here but are not known to have arrived since it was last '
        'merged. They may have been deleted here.',
        tag: 'Storage',
      );
    }
    return (changed: changed, pending: pending);
  }

  /// One row per element of [elements], null where that one cannot be read.
  static Future<List<MessageRowInput?>> _toRows(
    List<String> elements,
    BlobToRowsCallback toRows,
  ) async {
    try {
      final rows = await compute(toRows, '[${elements.join(',')}]');
      if (rows.length == elements.length) return rows;
    } catch (_) {
      // At least one is unreadable. Going one at a time finds out which, so it
      // does not cost the others.
    }
    return [
      for (final element in elements)
        () {
          try {
            return toRows('[$element]').single;
          } catch (_) {
            return null;
          }
        }(),
    ];
  }

  /// When this app received or sent the message, by its own clock, or null
  /// when the message does not say. A received message's `timestamp` is the
  /// sender's claim, so it is never used.
  static int? _arrivedAt(String payload) {
    final json = jsonDecode(payload) as Map<String, dynamic>;
    final rxTime = json['rxTime'] as int?;
    if (rxTime != null) return rxTime;
    return json['isOutgoing'] == true ? json['timestamp'] as int? : null;
  }

  static String _messageMark(String element) =>
      'msg:${sha256.convert(utf8.encode(element))}';

  /// The keys a stray store reads from rows. Unreadable means none, which is
  /// how the app itself would read that store.
  static Set<String> _keysOnRows(Map<String, String> blobs) {
    final raw = blobs[BlobStore.migratedMarkerKey];
    if (raw == null || raw.isEmpty) return const {};
    try {
      return (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
    } catch (_) {
      return const {};
    }
  }

  /// Throws when [raw] will not decode, and so does [_readLegacySignatures].
  /// Without the records a merged store cannot be told from a new one, and
  /// merging it as new would bring back deleted messages.
  static Map<String, StrayRecord> _readRecords(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    return {
      for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries)
        e.key: (
          signature: (e.value as Map<String, dynamic>)['sig'] as String,
          pending: ((e.value as Map<String, dynamic>)['pending'] as List)
              .cast<String>()
              .toSet(),
        ),
    };
  }

  static Map<String, String> _readLegacySignatures(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    return Map<String, String>.from(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// `mtime:length`, plus the same for the write-ahead log when it holds
  /// anything: recent messages can sit there without the main file changing.
  /// An empty log is the same as none, because reading a store can create one.
  static String _signatureOf(String path) {
    String part(File f) =>
        '${f.lastModifiedSync().millisecondsSinceEpoch}:${f.lengthSync()}';
    final wal = File('$path-wal');
    return wal.existsSync() && wal.lengthSync() > 0
        ? '${part(File(path))}:${part(wal)}'
        : part(File(path));
  }

  static String _mainPart(String signature) =>
      signature.split(':').take(2).join(':');

  /// When the store behind [signature] was last written.
  static int _lastWrite(String signature) {
    final parts = signature.split(':').map(int.parse).toList();
    return parts.length > 2 ? max(parts[0], parts[2]) : parts[0];
  }
}
