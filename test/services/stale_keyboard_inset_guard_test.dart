import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/services/app_debug_log_service.dart';
import 'package:meshcore_open/services/stale_keyboard_inset_guard.dart';

/// Stands in for Flutter's view inset and Android's window insets (#1231).
class _Bench {
  double flutterInset = 0;
  NativeImeState? native = const NativeImeState(
    visible: false,
    imeBottomPx: 0,
    navBottomPx: 126,
  );
  Object? queryError;

  /// What Flutter's inset becomes once Android re-dispatches; null = unchanged.
  double? insetAfterReapply = 0;
  ReapplyResult reapplyResult = ReapplyResult.reapplied;

  /// When set, the native query waits on it, so a test can act mid-check.
  Completer<void>? queryGate;

  int queries = 0;
  int reapplies = 0;
  final logs = <(AppDebugLogLevel, String)>[];

  late final StaleKeyboardInsetGuard guard = StaleKeyboardInsetGuard(
    flutterInsetBottom: () => flutterInset,
    queryNative: () async {
      queries++;
      if (queryGate != null) await queryGate!.future;
      if (queryError != null) throw queryError!;
      return native;
    },
    reapplyInsets: () async {
      reapplies++;
      if (reapplyResult != ReapplyResult.reapplied) return reapplyResult;
      if (insetAfterReapply != null) {
        flutterInset = insetAfterReapply!;
        guard.didChangeMetrics();
      }
      return reapplyResult;
    },
    log: (level, message) => logs.add((level, message)),
  );

  Iterable<String> at(AppDebugLogLevel level) =>
      logs.where((e) => e.$1 == level).map((e) => e.$2);
}

const _settle = Duration(milliseconds: 500);

void main() {
  testWidgets('a stale inset on resume is re-applied and logged', (
    tester,
  ) async {
    final bench = _Bench()..flutterInset = 846;

    bench.guard.didChangeAppLifecycleState(AppLifecycleState.paused);
    bench.guard.didChangeAppLifecycleState(AppLifecycleState.resumed);
    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.reapplies, 1);
    expect(bench.at(AppDebugLogLevel.warning).single, contains('846'));
    expect(bench.at(AppDebugLogLevel.warning).single, contains('resumed'));
    expect(bench.at(AppDebugLogLevel.info).single, contains('cleared'));
    expect(bench.at(AppDebugLogLevel.error), isEmpty);
  });

  testWidgets('a keyboard that is really open is left alone', (tester) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..native = const NativeImeState(
        visible: true,
        imeBottomPx: 972,
        navBottomPx: 126,
      );

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.queries, 1);
    expect(bench.reapplies, 0);
    expect(bench.logs, isEmpty);
  });

  testWidgets('a normal close that settles inside the window does nothing', (
    tester,
  ) async {
    final bench = _Bench()..flutterInset = 846;

    bench.guard.didChangeMetrics();
    await tester.pump(const Duration(milliseconds: 300));
    bench.flutterInset = 0;
    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.queries, 0);
    expect(bench.reapplies, 0);
    expect(bench.logs, isEmpty);
  });

  testWidgets('a re-apply that does not clear the inset logs an error', (
    tester,
  ) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..insetAfterReapply = null;

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.reapplies, 1);
    expect(bench.at(AppDebugLogLevel.error).single, contains('still'));
    expect(bench.at(AppDebugLogLevel.info), isEmpty);
  });

  testWidgets('a re-apply Android cannot perform logs an error', (
    tester,
  ) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..reapplyResult = ReapplyResult.unavailable;

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.reapplies, 1);
    expect(bench.at(AppDebugLogLevel.error).single, contains('846'));
    expect(bench.at(AppDebugLogLevel.warning), isEmpty);
  });

  testWidgets('a keyboard that opened before the re-apply is left alone', (
    tester,
  ) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..reapplyResult = ReapplyResult.keyboardVisible;

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.reapplies, 1);
    expect(bench.logs, isEmpty);
  });

  testWidgets('backgrounding mid-check stops the repair', (tester) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..queryGate = Completer<void>();

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    expect(bench.queries, 1);
    bench.guard.didChangeAppLifecycleState(AppLifecycleState.paused);
    bench.queryGate!.complete();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.reapplies, 0);
    expect(bench.logs, isEmpty);
  });

  testWidgets('a failing native query logs an error, never a silent pass', (
    tester,
  ) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..queryError = StateError('channel gone');

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);

    expect(bench.reapplies, 0);
    expect(bench.at(AppDebugLogLevel.error).single, contains('channel gone'));
  });

  testWidgets('no check runs while the app is in the background', (
    tester,
  ) async {
    final bench = _Bench()..flutterInset = 846;

    bench.guard.didChangeAppLifecycleState(AppLifecycleState.paused);
    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.queries, 0);
    expect(bench.reapplies, 0);
  });

  testWidgets('a platform without the native check does nothing', (
    tester,
  ) async {
    final bench = _Bench()
      ..flutterInset = 846
      ..native = null;

    bench.guard.didChangeMetrics();
    await tester.pump(_settle);
    await tester.pump(_settle);

    expect(bench.reapplies, 0);
    expect(bench.logs, isEmpty);
  });
}
