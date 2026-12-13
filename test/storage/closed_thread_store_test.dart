import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/storage/closed_thread_store.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The per-radio record of which DM threads are closed off the list (#1425).
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  final contactA = 'a' * 64;
  final contactB = 'b' * 64;

  test('it keeps what was saved', () async {
    final store = ClosedThreadStore()..setPublicKeyHex = 'aaaaaaaaaa11';
    await store.save({contactA, contactB});

    final reread = ClosedThreadStore()..setPublicKeyHex = 'aaaaaaaaaa11';
    expect(await reread.load(), {contactA, contactB});
  });

  test('it scopes by radio, not by app', () async {
    final first = ClosedThreadStore()..setPublicKeyHex = 'aaaaaaaaaa11';
    await first.save({contactA});

    final second = ClosedThreadStore()..setPublicKeyHex = 'bbbbbbbbbb22';
    expect(
      await second.load(),
      isEmpty,
      reason: 'a close on one radio says nothing about another',
    );
  });

  test('an unset radio key reads nothing and writes nothing', () async {
    final store = ClosedThreadStore();
    await store.save({contactA});
    expect(await store.load(), isEmpty);

    // And it did not write under a bare prefix, which would be a key every
    // radio then shares.
    expect(PrefsManager.instance.getString('closed_dm_threads'), isNull);
  });

  test('a short key is treated as unset', () async {
    final store = ClosedThreadStore()..setPublicKeyHex = 'abc';
    expect(store.publicKeyHex, '');
    await store.save({contactA});
    expect(await store.load(), isEmpty);
  });

  test('clear empties this radio only', () async {
    final first = ClosedThreadStore()..setPublicKeyHex = 'aaaaaaaaaa11';
    await first.save({contactA});
    final second = ClosedThreadStore()..setPublicKeyHex = 'bbbbbbbbbb22';
    await second.save({contactB});

    await first.clear();

    expect(await first.load(), isEmpty);
    expect(await second.load(), {contactB});
  });

  test('a corrupt record reads as nothing rather than throwing', () async {
    await PrefsManager.instance.setString(
      'closed_dm_threadsaaaaaaaaaa',
      'not json',
    );
    final store = ClosedThreadStore()..setPublicKeyHex = 'aaaaaaaaaa11';
    expect(await store.load(), isEmpty);
  });
}
