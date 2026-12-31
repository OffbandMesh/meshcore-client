import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/connector/meshcore_connector.dart';
import 'package:meshcore_open/widgets/app_bar.dart';
import 'package:meshcore_open/widgets/app_bar_title.dart' show FitAppBar;
import 'package:provider/provider.dart';

// #1478: on an S25 FE at a large text size the "Channels" header wrapped to two
// lines. The top-level screen headers (Channels, Contacts, Map, Discovery,
// Line of sight) keep 20 pt and shrink only when the name would not fit on one
// line. Names in DM, channel and repeater headers still wrap (#1364).

Future<void> _pump(
  WidgetTester tester,
  String title, {
  double width = 384,
  TextScaler scaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => MeshCoreConnector(),
      child: MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: scaler),
            child: Scaffold(
              appBar: FitAppBar(
                leading: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.menu),
                ),
                title: AppBarTitle(title),
                actions: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.sync)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

RenderParagraph _para(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

void main() {
  testWidgets('a large text size keeps "Channels" on one line inside the bar', (
    tester,
  ) async {
    await _pump(tester, 'Channels', scaler: const TextScaler.linear(2));
    final p = _para(tester, 'Channels');
    expect(
      p.size.height,
      p.getMinIntrinsicHeight(double.infinity),
      reason: 'the title wrapped to a second line',
    );
    final drawn = tester.getRect(find.text('Channels'));
    final action = tester.getRect(find.byIcon(Icons.sync));
    expect(drawn.right, lessThanOrEqualTo(action.left));
    expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);
    expect(tester.takeException(), isNull);
  });

  testWidgets('at a normal text size the title is drawn at full 20 pt', (
    tester,
  ) async {
    await _pump(tester, 'Channels', width: 411);
    final p = _para(tester, 'Channels');
    expect(p.text.style!.fontSize, 20);
    expect(tester.getSize(find.text('Channels')).width, p.size.width);
    expect(tester.getRect(find.text('Channels')).width, p.size.width);
  });

  test('only the five top-level screens use the one-line header', () {
    // Name headers (DM, channel, repeater) must keep wrapping (#1364), so the
    // one-line header is used by these five screens and nowhere else.
    final importer = RegExp(r"import '[^']*widgets/app_bar\.dart';");
    final users = <String>{
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            importer.hasMatch(f.readAsStringSync()))
          f.uri.pathSegments.last,
    };
    expect(users, {
      'channels_screen.dart',
      'contacts_screen.dart',
      'map_screen.dart',
      'discovery_screen.dart',
      'line_of_sight_map_screen.dart',
    });
    for (final screen in users) {
      final src = File('lib/screens/$screen').readAsStringSync();
      expect(src, contains('AppBarTitle('), reason: screen);
    }
  });

  testWidgets('a large text size that still fits is not shrunk', (
    tester,
  ) async {
    await _pump(tester, 'Map', scaler: const TextScaler.linear(1.5));
    final p = _para(tester, 'Map');
    // AppBar itself caps title scaling at 1.34x; nothing below that.
    expect(p.textScaler.scale(20), closeTo(26.8, 0.01));
    expect(tester.getRect(find.text('Map')).width, p.size.width);
  });
}
