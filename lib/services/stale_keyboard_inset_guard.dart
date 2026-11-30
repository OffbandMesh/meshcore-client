import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../utils/app_logger.dart';
import 'app_debug_log_service.dart';

/// Android's own view of the keyboard, read from the window's root insets.
class NativeImeState {
  const NativeImeState({
    required this.visible,
    required this.imeBottomPx,
    required this.navBottomPx,
  });

  final bool visible;
  final int imeBottomPx;
  final int navBottomPx;
}

/// What Android did with a re-apply request. It re-checks the keyboard itself,
/// on the main thread, so a keyboard that opened after [NativeImeState] was
/// read is never handed a keyboard-closed dispatch.
enum ReapplyResult { reapplied, keyboardVisible, unavailable }

/// Repairs a keyboard inset that Flutter keeps after the keyboard has gone
/// (#1231), silently, logging every repair.
///
/// Works around flutter/flutter#191156: backgrounding the app while the
/// keyboard animates makes the engine re-dispatch the insets it cached when the
/// keyboard opened. Flutter then shrinks the screen by a keyboard that is not
/// there and drops the bottom bar's safe-area padding, so the bar slides under
/// the system buttons. Nothing corrects it until the keyboard opens again.
///
/// Once metrics and lifecycle have been quiet for [settle], a nonzero Flutter
/// inset is checked against Android; if Android says the keyboard is hidden,
/// the insets are dispatched again and the result is checked.
///
/// Remove this, and `KeyboardInsetFunctions.kt`, once the pinned Flutter
/// contains flutter/flutter#191453.
class StaleKeyboardInsetGuard with WidgetsBindingObserver {
  StaleKeyboardInsetGuard({
    required double Function() flutterInsetBottom,
    required Future<NativeImeState?> Function() queryNative,
    required Future<ReapplyResult> Function() reapplyInsets,
    required void Function(AppDebugLogLevel level, String message) log,
    this.settle = const Duration(milliseconds: 500),
  }) : _flutterInsetBottom = flutterInsetBottom,
       _queryNative = queryNative,
       _reapplyInsets = reapplyInsets,
       _log = log;

  static const MethodChannel _channel = MethodChannel(
    'meshcore_open/keyboard_insets',
  );

  /// The guard the app runs, talking to Android over the platform channel.
  static StaleKeyboardInsetGuard forApp() => StaleKeyboardInsetGuard(
    flutterInsetBottom: () =>
        WidgetsBinding
            .instance
            .platformDispatcher
            .implicitView
            ?.viewInsets
            .bottom ??
        0,
    queryNative: _queryChannel,
    reapplyInsets: _reapplyChannel,
    log: (level, message) =>
        appLogger.log(message, tag: 'KeyboardInset', level: level),
  );

  static Future<NativeImeState?> _queryChannel() async {
    final state = await _channel.invokeMapMethod<String, Object?>(
      'getImeState',
    );
    if (state == null ||
        state['supported'] != true ||
        state['available'] != true) {
      return null;
    }
    return NativeImeState(
      visible: state['imeVisible'] == true,
      imeBottomPx: (state['imeBottomPx'] as int?) ?? 0,
      navBottomPx: (state['navBottomPx'] as int?) ?? 0,
    );
  }

  static Future<ReapplyResult> _reapplyChannel() async {
    final result = await _channel.invokeMethod<String>('reapplyInsets');
    return switch (result) {
      'reapplied' => ReapplyResult.reapplied,
      'keyboard_visible' => ReapplyResult.keyboardVisible,
      _ => ReapplyResult.unavailable,
    };
  }

  final double Function() _flutterInsetBottom;
  final Future<NativeImeState?> Function() _queryNative;
  final Future<ReapplyResult> Function() _reapplyInsets;
  final void Function(AppDebugLogLevel level, String message) _log;
  final Duration settle;

  Timer? _timer;
  bool _checking = false;
  bool _foreground = true;
  AppLifecycleState? _lastLifecycle;
  DateTime? _lastLifecycleAt;

  @override
  void didChangeMetrics() {
    if (_foreground) _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lastLifecycle = state;
    _lastLifecycleAt = DateTime.now();
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _schedule();
    } else {
      _timer?.cancel();
    }
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(settle, () => unawaited(_check()));
  }

  Future<void> _check() async {
    if (_checking || !_foreground) return;
    final stale = _flutterInsetBottom();
    if (stale <= 0) return;
    _checking = true;
    try {
      final native = await _queryNative();
      if (native == null || native.visible || !_foreground) return;

      final detail =
          'Flutter bottom=${stale.round()}px, Android keyboard hidden '
          '(ime=${native.imeBottomPx}px, nav=${native.navBottomPx}px), '
          'last lifecycle=${_describeLifecycle()}';
      switch (await _reapplyInsets()) {
        case ReapplyResult.keyboardVisible:
          return;
        case ReapplyResult.unavailable:
          _log(
            AppDebugLogLevel.error,
            'Stale keyboard inset, and Android could not re-apply insets: '
            '$detail.',
          );
          return;
        case ReapplyResult.reapplied:
          _log(
            AppDebugLogLevel.warning,
            'Stale keyboard inset: $detail. Re-applied insets.',
          );
      }

      await Future<void>.delayed(settle);
      if (!_foreground) return;
      final after = _flutterInsetBottom();
      if (after <= 0) {
        _log(AppDebugLogLevel.info, 'Stale keyboard inset cleared.');
        return;
      }
      final recheck = await _queryNative();
      if (recheck != null && recheck.visible) return;
      _log(
        AppDebugLogLevel.error,
        'Stale keyboard inset still present after re-apply: Flutter '
        'bottom=${after.round()}px, Android keyboard hidden.',
      );
    } catch (error) {
      _log(AppDebugLogLevel.error, 'Keyboard inset check failed: $error');
    } finally {
      _checking = false;
    }
  }

  String _describeLifecycle() {
    final state = _lastLifecycle;
    final at = _lastLifecycleAt;
    if (state == null || at == null) return 'none since launch';
    final ago = DateTime.now().difference(at).inMilliseconds;
    return '${state.name} ${ago}ms ago';
  }

  void dispose() => _timer?.cancel();
}

/// Runs a [StaleKeyboardInsetGuard] for as long as it is in the tree. Android
/// only: the native side exists there alone, and web on an Android browser
/// has no such channel.
class StaleKeyboardInsetRepair extends StatefulWidget {
  const StaleKeyboardInsetRepair({super.key, required this.child});

  final Widget child;

  @override
  State<StaleKeyboardInsetRepair> createState() =>
      _StaleKeyboardInsetRepairState();
}

class _StaleKeyboardInsetRepairState extends State<StaleKeyboardInsetRepair> {
  StaleKeyboardInsetGuard? _guard;

  @override
  void initState() {
    super.initState();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final guard = _guard = StaleKeyboardInsetGuard.forApp();
    WidgetsBinding.instance.addObserver(guard);
  }

  @override
  void dispose() {
    final guard = _guard;
    if (guard != null) {
      WidgetsBinding.instance.removeObserver(guard);
      guard.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
