import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/widgets/app_bar_title.dart';

// #1275 gave every header one title style. #1364: that style cut long names
// off ("KB9QDI Mo...", "Node M..."), and names that start alike became
// indistinguishable. A title now wraps at 20 pt and the header grows; it never
// shrinks, which would undo a larger text size the user chose.

Future<void> _pump(
  WidgetTester tester,
  String title, {
  String? subtitle,
  double width = 411,
  TextScaler scaler = TextScaler.noScaling,
  int actions = 4,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scaler),
          child: Scaffold(
            appBar: FitAppBar(
              leading: const BackButton(),
              title: AppBarTitle(title, subtitle: subtitle),
              actions: [
                for (var i = 0; i < actions; i++)
                  IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
              ],
            ),
            body: const Align(
              alignment: Alignment.topLeft,
              child: Text('BODY'),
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

/// The toolbar height a title and subtitle should get: the standard 56, or
/// their laid-out height plus padding when that is more.
double _fitted(WidgetTester tester, String title, String sub) {
  final content =
      _para(tester, title).size.height + _para(tester, sub).size.height;
  return math.max(
    kToolbarHeight,
    (content + FitAppBar.verticalPadding * 2).ceilToDouble(),
  );
}

/// The title's lines fit inside the header and the body starts below it.
void _expectWholeAndInside(WidgetTester tester, String title, String? sub) {
  final bar = tester.getRect(find.byType(AppBar));
  final t = _para(tester, title);
  expect(t.didExceedMaxLines, isFalse, reason: 'title cut off');
  expect(
    tester.getRect(find.text(title)).bottom,
    lessThanOrEqualTo(bar.bottom),
  );
  expect(tester.getRect(find.text(title)).top, greaterThanOrEqualTo(bar.top));
  if (sub != null) {
    expect(_para(tester, sub).didExceedMaxLines, isFalse);
    expect(
      tester.getRect(find.text(sub)).bottom,
      lessThanOrEqualTo(bar.bottom),
    );
  }
  expect(
    tester.getRect(find.text('BODY')).top,
    greaterThanOrEqualTo(bar.bottom),
  );
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('title is 20 pt, subtitle 14 normal, nothing shrinks', (
    tester,
  ) async {
    await _pump(tester, 'Alpha', subtitle: 'Beta');
    final title = _para(tester, 'Alpha');
    final subtitle = _para(tester, 'Beta');
    expect(title.text.style!.fontSize, 20);
    expect(subtitle.text.style!.fontSize, 14);
    expect(subtitle.text.style!.fontWeight, FontWeight.normal);
    expect(subtitle.text.style!.decoration, isNot(TextDecoration.underline));
    expect(find.byType(FittedBox), findsNothing);
  });

  testWidgets('the header is exactly as tall as its title needs', (
    tester,
  ) async {
    await _pump(tester, 'Alpha', subtitle: 'Beta');
    expect(
      tester.getSize(find.byType(AppBar)).height,
      _fitted(tester, 'Alpha', 'Beta'),
    );
  });

  for (final scaler in [TextScaler.noScaling, const TextScaler.linear(1.3)]) {
    testWidgets('a long DM name wraps whole and the header grows ($scaler)', (
      tester,
    ) async {
      const name = 'Strycher-H4R2-GUI1';
      const sub = 'Flood (auto) • Unread: 0';
      await _pump(tester, name, subtitle: sub, scaler: scaler);
      final p = _para(tester, name);
      expect(
        p.size.height,
        greaterThan(p.getMinIntrinsicHeight(double.infinity)),
        reason: 'the name should need a second line here',
      );
      expect(
        tester.getSize(find.byType(AppBar)).height,
        _fitted(tester, name, sub),
      );
      // Drawn at the user's text size, not shrunk to fit.
      expect(_para(tester, name).textScaler.scale(20), scaler.scale(20));
      _expectWholeAndInside(tester, name, sub);
    });
  }

  testWidgets('a cut-off title is never drawn, even on the first frame', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: FitAppBar(
            leading: const BackButton(),
            title: const AppBarTitle('Strycher-H4R2-GUI1', subtitle: 'Flood'),
            actions: [
              for (var i = 0; i < 4; i++)
                IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
            ],
          ),
          body: const Align(alignment: Alignment.topLeft, child: Text('BODY')),
        ),
      ),
    );
    // First frame: the toolbar is still 56 and the title needs more.
    expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);
    expect(tester.renderObject(find.byType(FitAppBarContent)), paintsNothing);
    await tester.pump();
    expect(
      tester.renderObject(find.byType(FitAppBarContent)),
      isNot(paintsNothing),
    );
    _expectWholeAndInside(tester, 'Strycher-H4R2-GUI1', 'Flood');
  });

  testWidgets('a notched phone keeps the title whole below the status bar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 59);
    addTearDown(tester.view.resetPadding);
    const name = 'Strycher-H4R2-GUI1';
    const sub = 'Flood (auto) • Unread: 0';
    await _pump(tester, name, subtitle: sub);
    final bar = tester.getRect(find.byType(AppBar));
    expect(tester.getRect(find.text(name)).top, greaterThanOrEqualTo(59));
    expect(
      bar.height,
      59 + _fitted(tester, name, sub),
      reason: 'status bar plus the fitted toolbar',
    );
    _expectWholeAndInside(tester, name, sub);
  });

  testWidgets('a very long name on a narrow screen still fits whole', (
    tester,
  ) async {
    // MeshCore names are at most 32 bytes.
    final name = 'W' * 32;
    final sub = 'x' * 60;
    await _pump(
      tester,
      name,
      subtitle: sub,
      width: 360,
      actions: 3,
      scaler: const TextScaler.linear(1.3),
    );
    _expectWholeAndInside(tester, name, sub);
  });

  testWidgets('the header shrinks back when the title gets shorter', (
    tester,
  ) async {
    await _pump(tester, 'Strycher-H4R2-GUI1', subtitle: 'Flood (auto)');
    expect(
      tester.getSize(find.byType(AppBar)).height,
      greaterThan(kToolbarHeight),
    );
    final grown = tester.getSize(find.byType(AppBar)).height;
    await _pump(tester, 'Bob', subtitle: 'Flood (auto)');
    final back = tester.getSize(find.byType(AppBar)).height;
    expect(back, lessThan(grown));
    expect(back, _fitted(tester, 'Bob', 'Flood (auto)'));
  });

  test('every app bar title goes through AppBarTitle or plain Text', () {
    final offenders = <String>[];
    final appBar = RegExp(r'\b(Fit)?AppBar\(');
    final title = RegExp(r'\btitle:\s*');
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      // FitAppBar itself forwards its own title into the AppBar it builds.
      if (f.path.endsWith('app_bar_title.dart')) continue;
      final src = f.readAsStringSync();
      for (final m in appBar.allMatches(src)) {
        final window = src.substring(m.end, (m.end + 400).clamp(0, src.length));
        final t = title.firstMatch(window);
        if (t == null) continue;
        final value = window.substring(t.end);
        final head = value.substring(0, value.length.clamp(0, 220));
        // A Consumer wrapper is fine as long as what it builds is AppBarTitle.
        final consumer = RegExp(r'^Consumer\d?<[^>]+>\(').hasMatch(value);
        final ok = consumer
            ? src
                  .substring(m.end, (m.end + 1200).clamp(0, src.length))
                  .contains('AppBarTitle(')
            : RegExp(r'^(const\s+)?(AppBarTitle|Text|Row)\(').hasMatch(value) &&
                  !head.contains('fontSize') &&
                  !head.contains('FittedBox');
        if (!ok) {
          final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
          offenders.add('${f.path}:$line');
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('every header holding an AppBarTitle is a FitAppBar', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      for (final m in RegExp(r'(?<![A-Za-z])AppBar\(').allMatches(src)) {
        var depth = 1;
        var i = m.end;
        while (depth > 0 && i < src.length) {
          final c = src[i];
          if (c == '(') depth++;
          if (c == ')') depth--;
          i++;
        }
        if (src.substring(m.start, i).contains('AppBarTitle(')) {
          final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
          offenders.add('${f.path}:$line');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'a wrapped title would be clipped');
  });

  test('no title in a header is cut off with an ellipsis', () {
    for (final path in [
      'lib/widgets/app_bar_title.dart',
      'lib/widgets/app_bar.dart',
    ]) {
      expect(
        File(path).readAsStringSync().contains('TextOverflow.ellipsis'),
        isFalse,
        reason: path,
      );
    }
  });

  test('no dotted-underline tap targets remain in headers', () {
    final chat = File('lib/screens/chat_screen.dart').readAsStringSync();
    expect(chat.contains('TextDecorationStyle.dotted'), isFalse);
  });
}
