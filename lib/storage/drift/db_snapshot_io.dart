import 'package:sqlite3/sqlite3.dart';

/// Snapshots [source] to [target] with SQLite `VACUUM INTO` (a consistent,
/// transaction-based copy). Native only; isolated in its own file so the
/// `dart:ffi`-backed sqlite3 import never reaches the web build (#363).
void vacuumInto(String source, String target) {
  final db = sqlite3.open(source, mode: OpenMode.readOnly);
  try {
    db.execute("VACUUM INTO '${target.replaceAll("'", "''")}'");
  } finally {
    db.close();
  }
}

/// Reads another store's history in both formats: its `stored_blobs`, and the
/// payloads in `message_records` by store key, oldest first (#1492). A store
/// from before #920 has no `message_records`, which reads as no messages.
///
/// One transaction, so an older build still writing to the store cannot make
/// the two halves disagree. Native only.
({Map<String, String> blobs, Map<String, List<String>> messages})
readStrayStore(String path) {
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    db.execute('BEGIN');
    final blobs = {
      for (final r in db.select('SELECT key, value FROM stored_blobs'))
        r['key'] as String: r['value'] as String,
    };
    final messages = <String, List<String>>{};
    final hasRows = db
        .select(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' "
          "AND name = 'message_records'",
        )
        .isNotEmpty;
    if (hasRows) {
      for (final r in db.select(
        'SELECT store_key, payload FROM message_records '
        'ORDER BY store_key, timestamp_ms',
      )) {
        messages
            .putIfAbsent(r['store_key'] as String, () => [])
            .add(r['payload'] as String);
      }
    }
    return (blobs: blobs, messages: messages);
  } finally {
    db.close();
  }
}
