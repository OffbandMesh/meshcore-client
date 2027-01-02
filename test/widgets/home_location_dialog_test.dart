// The home location dialog (#1488): Save and send stays off until there is
// something to send, the text is trimmed, and the byte cap holds.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:meshcore_open/helpers/channel_reply_text.dart';
import 'package:meshcore_open/l10n/app_localizations.dart';
import 'package:meshcore_open/widgets/home_location_dialog.dart';

Future<List<String?>> _open(
  WidgetTester tester, {
  String initial = '',
  String? confirmLabel,
}) async {
  final results = <String?>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async => results.add(
              await showHomeLocationDialog(
                context,
                initial: initial,
                confirmLabel: confirmLabel,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

TextButton _button(WidgetTester tester, String label) => tester.widget(
  find.ancestor(of: find.text(label), matching: find.byType(TextButton)),
);

void main() {
  testWidgets('Save and send is off while the field is empty', (tester) async {
    final results = await _open(tester, confirmLabel: 'Save and send');
    expect(_button(tester, 'Save and send').onPressed, isNull);

    await tester.enterText(find.byType(TextField), '  Florence, KY  ');
    await tester.pump();
    expect(_button(tester, 'Save and send').onPressed, isNotNull);

    await tester.tap(find.text('Save and send'));
    await tester.pumpAndSettle();
    expect(results, ['Florence, KY']);
  });

  testWidgets('Enter on an empty field does not close Save and send', (
    tester,
  ) async {
    final results = await _open(tester, confirmLabel: 'Save and send');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(results, isEmpty);
    expect(find.text('Save and send'), findsOneWidget);
  });

  testWidgets('Save from App Settings may clear the location', (tester) async {
    final results = await _open(tester, initial: 'Florence, KY');
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(results, ['']);
  });

  testWidgets('Cancel returns nothing', (tester) async {
    final results = await _open(tester, initial: 'Florence, KY');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  testWidgets('the field holds no more than the byte cap', (tester) async {
    await _open(tester);
    await tester.enterText(find.byType(TextField), '📍' * 20);
    await tester.pump();
    final text = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(
      utf8.encode(text.text).length,
      lessThanOrEqualTo(homeLocationMaxBytes),
    );
  });
}
