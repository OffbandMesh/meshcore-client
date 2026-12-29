import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/offband_capability_advert.dart';
import 'package:meshcore_open/connector/offband_conference.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/screens/settings/conference_switch_card.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// #1466: the Queen City Con switch card in Settings › Experimental.
void main() {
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
    await db.close();
    BlobStore.clearTestOverride();
  });

  void advertise(List<int> tags) => connector.handleFrameForTest(
    Uint8List.fromList([
      cmdOffbandDeviceUi,
      offbandUiInfoGet,
      for (final t in tags) ...[t, 0x00],
    ]),
  );

  Widget harness() => ChangeNotifierProvider<MeshCoreConnector>.value(
    value: connector,
    child: const MaterialApp(
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: Scaffold(body: ConferenceSwitchCard()),
    ),
  );

  bool sentGet() => sent.any((f) => f.length == 2 && f[1] == offbandUiConfGet);

  testWidgets('no card and no read on a radio without tag 0x0A', (t) async {
    advertise([0x09]);
    await t.pumpWidget(harness());
    await t.pumpAndSettle();

    expect(find.text('Queen City Con'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(sentGet(), isFalse);
  });

  testWidgets('with the tag: reads on open, then shows the radio value', (
    t,
  ) async {
    advertise([offbandInfoTagConference]);
    await t.pumpWidget(harness());
    await t.pumpAndSettle();

    expect(find.text('Queen City Con'), findsOneWidget);
    expect(sentGet(), isTrue);
    // Not answered yet: the switch is disabled rather than showing a guess.
    expect(
      t.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged,
      isNull,
    );

    connector.handleFrameForTest([0xC5, 0x24, 1]);
    await t.pumpAndSettle();

    final tile = t.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isTrue);
    expect(tile.onChanged, isNotNull);
  });

  testWidgets('flipping it sends the SET and shows the joined result', (
    t,
  ) async {
    advertise([offbandInfoTagConference]);
    await t.pumpWidget(harness());
    await t.pumpAndSettle();
    connector.handleFrameForTest([0xC5, 0x24, 0]);
    await t.pumpAndSettle();

    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect(sent.last, [0xC5, 0x25, 1]);

    connector.handleFrameForTest([0xC5, 0x25, 1, 3, 0, 0]);
    await t.pumpAndSettle();

    expect(find.text('Joined 3 channels'), findsOneWidget);
    expect(t.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isTrue);

    // The join started a channel re-read; end it the way a session ends so
    // its retry timers do not outlive the test.
    await connector.disconnect();
    await t.pumpAndSettle();
  });

  testWidgets('a refusal shows as an error on the card', (t) async {
    advertise([offbandInfoTagConference]);
    await t.pumpWidget(harness());
    await t.pumpAndSettle();
    connector.handleFrameForTest([0xC5, 0x24, 0]);
    await t.pumpAndSettle();

    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    connector.handleFrameForTest([0xC5, 0x7F, 5]);
    await t.pumpAndSettle();

    expect(find.text('The radio could not read the request'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  group('conferenceResultLine', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    ({String text, bool warning})? line(bool requested, List<int> reply) =>
        conferenceResultLine(
          l10n,
          ConferenceSetOutcome(
            requested: requested,
            reply: parseConferenceReply(reply)!,
          ),
        );

    test('every channel added', () {
      expect(line(true, [0xC5, 0x25, 1, 3, 0, 0]), (
        text: 'Joined 3 channels',
        warning: false,
      ));
      expect(line(true, [0xC5, 0x25, 1, 1, 0, 0])!.text, 'Joined 1 channel');
    });

    test('some were already here', () {
      expect(line(true, [0xC5, 0x25, 1, 2, 4, 0]), (
        text: 'Joined 2 · 4 already here',
        warning: false,
      ));
    });

    test("some didn't fit, as a warning, with already-here kept", () {
      expect(line(true, [0xC5, 0x25, 1, 2, 0, 1]), (
        text: "Joined 2 · 1 didn't fit",
        warning: true,
      ));
      expect(line(true, [0xC5, 0x25, 1, 2, 3, 1]), (
        text: "Joined 2 · 3 already here · 1 didn't fit",
        warning: true,
      ));
    });

    test('nothing to add', () {
      expect(line(true, [0xC5, 0x25, 1, 0, 5, 0]), (
        text: 'Already joined',
        warning: false,
      ));
    });

    test('turned off keeps the channels', () {
      expect(line(false, [0xC5, 0x25, 0, 0, 0, 0]), (
        text: 'Channels kept · leave them from Channels',
        warning: false,
      ));
    });

    test('asked for on and read back off gives no line: it is an error', () {
      expect(line(true, [0xC5, 0x25, 0, 0, 0, 0]), isNull);
    });

    test('no SET yet gives no line', () {
      expect(conferenceResultLine(l10n, null), isNull);
    });
  });
}
