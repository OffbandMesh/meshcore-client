// #1479: the alert output control sits in the radio's own notification
// settings, beside the scope, and only on a radio that advertises it.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/connector/offband_device_ui.dart';
import 'package:meshcore_open/screens/settings/device_ui_view.dart';
import 'package:meshcore_open/storage/drift/blob_store.dart';
import 'package:meshcore_open/storage/drift/offband_database.dart';
import 'package:meshcore_open/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  _Radio({required this.alert, this.output = AlertOutput.tuneAndVibrate});
  final bool alert;
  final AlertOutput? output;
  final List<String> requests = [];
  final List<AlertOutput> writes = [];

  @override
  bool get supportsNotifyScope => true;

  @override
  bool get supportsTunes => false;

  @override
  bool get supportsAlertOutput => alert;

  @override
  DeviceNotifyScope? get deviceNotifyScope => DeviceNotifyScope.self;

  @override
  AlertOutput? get alertOutput => output;

  @override
  Future<void> requestNotifyScope() async => requests.add('scope');

  @override
  Future<void> requestAlertOutput() async => requests.add('alert');

  @override
  Future<void> setAlertOutput(AlertOutput output) async => writes.add(output);
}

void main() {
  late OffbandDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    db = OffbandDatabase(NativeDatabase.memory());
    BlobStore.overrideForTest(BlobStore(db));
  });

  tearDown(() async {
    BlobStore.clearTestOverride();
    await db.close();
  });

  Future<void> pump(WidgetTester tester, _Radio radio) async {
    radio.sendFrameOverrideForTest = (_) {};
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ChangeNotifierProvider<MeshCoreConnector>.value(
        value: radio,
        child: const MaterialApp(
          home: Scaffold(body: DeviceUiView(part: DeviceUiPart.buzzer)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a radio with the tag shows the four choices, after the scope', (
    tester,
  ) async {
    final radio = _Radio(alert: true, output: AlertOutput.vibrateOnly);
    await pump(tester, radio);

    expect(find.text('Alert output'), findsOneWidget);
    for (final label in [
      'Tune and vibrate',
      'Tune only',
      'Vibrate only',
      'Off',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(
      tester.getTopLeft(find.text('Alert output')).dy,
      greaterThan(tester.getTopLeft(find.text('Device notification scope')).dy),
    );
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Vibrate only'))
          .selected,
      isTrue,
    );
    expect(radio.requests, containsAll(['scope', 'alert']));
  });

  testWidgets('a radio without the tag shows no alert output at all', (
    tester,
  ) async {
    final radio = _Radio(alert: false);
    await pump(tester, radio);

    expect(find.text('Device notification scope'), findsOneWidget);
    expect(find.text('Alert output'), findsNothing);
    expect(find.text('Vibrate only'), findsNothing);
    expect(radio.requests, isNot(contains('alert')));
  });

  testWidgets('a tap asks the radio and does not change the shown choice', (
    tester,
  ) async {
    final radio = _Radio(alert: true, output: AlertOutput.tuneAndVibrate);
    await pump(tester, radio);

    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(radio.writes, [AlertOutput.off]);
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Tune and vibrate'))
          .selected,
      isTrue,
    );
  });

  testWidgets('before the radio answers, the section says it is reading', (
    tester,
  ) async {
    final radio = _Radio(alert: true, output: null);
    radio.sendFrameOverrideForTest = (_) {};
    await tester.pumpWidget(
      ChangeNotifierProvider<MeshCoreConnector>.value(
        value: radio,
        child: const MaterialApp(
          home: Scaffold(body: DeviceUiView(part: DeviceUiPart.buzzer)),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Reading alert output from the radio'), findsOneWidget);
  });
}
