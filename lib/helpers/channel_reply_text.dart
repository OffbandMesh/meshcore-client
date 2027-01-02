/// Longest home location the location replies carry, in UTF-8 bytes (#1488).
/// Small enough to fit beside the longest sender name and a route lead-in.
const int homeLocationMaxBytes = 40;

/// Builds a one-tap channel reply: `@[Sender] ↩ ` followed by the location
/// (`📍 <location>`) and/or the route lead-in, joined by ` · `, then [path].
///
/// Only [path] is ever trimmed, one character at a time with a trailing `…`,
/// until [encodedLength] of the whole text fits [maxBytes]. The location is
/// never cut. Returns null when the text cannot fit even with no path.
String? buildChannelReplyText({
  required String senderName,
  String? location,
  String? routeLead,
  String path = '',
  required int maxBytes,
  required int Function(String text) encodedLength,
}) {
  final parts = [if (location != null) '📍 $location', ?routeLead];
  final head = '@[$senderName] ↩ ${parts.join(' · ')}';
  // Trim whole code points, so a surrogate pair is never split.
  final runes = path.runes.toList();
  var kept = runes.length;
  String text() =>
      '$head${String.fromCharCodes(runes, 0, kept)}'
      '${kept < runes.length ? '…' : ''}';
  while (kept > 0 && encodedLength(text()) > maxBytes) {
    kept--;
  }
  final result = text();
  return encodedLength(result) <= maxBytes ? result : null;
}
