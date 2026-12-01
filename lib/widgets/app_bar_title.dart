import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// The two-line app-bar title: the title, and a subtitle under it. Every
/// screen with a subtitle uses this, so the sizes cannot drift apart again.
/// (#1275)
///
/// Neither line is cut off. A long name wraps, and the header grows to fit it
/// when it sits in a [FitAppBar]. Names that start alike are told apart by the
/// part a cut would hide, and shrinking would undo a larger text size the user
/// chose. (#1364)
class AppBarTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  static const titleStyle = TextStyle(fontSize: 20);

  static const subtitleStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  const AppBarTitle(this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return FitAppBarContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // AppBar sets softWrap off and an ellipsis for its title; undo both.
          Text(
            title,
            style: titleStyle,
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
          if (sub != null && sub.isNotEmpty)
            Text(
              sub,
              style: subtitleStyle,
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
        ],
      ),
    );
  }
}

/// An [AppBar] whose toolbar grows to fit a title that wraps. (#1364)
///
/// Takes exactly [AppBar]'s parameters. The Scaffold lays the body out below
/// the app bar's actual height and uses [preferredSize] only as a ceiling, so
/// this reports a generous ceiling and sizes the toolbar from the title's
/// laid-out height. The title is measured where it really sits, after the
/// leading button and the actions, so no widths are guessed. [toolbarHeight]
/// is the least the toolbar will be.
class FitAppBar extends AppBar {
  FitAppBar({
    super.key,
    super.leading,
    super.automaticallyImplyLeading,
    super.title,
    super.actions,
    super.automaticallyImplyActions,
    super.flexibleSpace,
    super.bottom,
    super.elevation,
    super.scrolledUnderElevation,
    super.notificationPredicate,
    super.shadowColor,
    super.surfaceTintColor,
    super.shape,
    super.backgroundColor,
    super.foregroundColor,
    super.iconTheme,
    super.actionsIconTheme,
    super.primary,
    super.centerTitle,
    super.excludeHeaderSemantics,
    super.titleSpacing,
    super.toolbarOpacity,
    super.bottomOpacity,
    super.toolbarHeight,
    super.leadingWidth,
    super.toolbarTextStyle,
    super.titleTextStyle,
    super.systemOverlayStyle,
    super.forceMaterialTransparency,
    super.useDefaultSemanticsOrder,
    super.clipBehavior,
    super.actionsPadding,
    super.animateColor,
  });

  /// Room for a title several lines tall at a large text size, plus a bottom.
  static const double maxHeight = 2000;

  /// Space above and below the title inside the toolbar.
  /// A one-line title and subtitle (47 pt in Roboto with the app-bar line
  /// height) keep the standard 56 pt header.
  static const double verticalPadding = 4;

  @override
  Size get preferredSize => const Size.fromHeight(maxHeight);

  @override
  State<FitAppBar> createState() => _FitAppBarState();
}

class _FitAppBarState extends State<FitAppBar> {
  late double _toolbarHeight = _least;

  double get _least => widget.toolbarHeight ?? kToolbarHeight;

  void _contentHeight(double height) {
    final wanted = math.max(
      _least,
      (height + FitAppBar.verticalPadding * 2).ceilToDouble(),
    );
    if (wanted == _toolbarHeight) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && wanted != _toolbarHeight) {
        setState(() => _toolbarHeight = wanted);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final bar = AppBar(
      leading: w.leading,
      automaticallyImplyLeading: w.automaticallyImplyLeading,
      title: w.title,
      actions: w.actions,
      automaticallyImplyActions: w.automaticallyImplyActions,
      flexibleSpace: w.flexibleSpace,
      bottom: w.bottom,
      elevation: w.elevation,
      scrolledUnderElevation: w.scrolledUnderElevation,
      notificationPredicate: w.notificationPredicate,
      shadowColor: w.shadowColor,
      surfaceTintColor: w.surfaceTintColor,
      shape: w.shape,
      backgroundColor: w.backgroundColor,
      foregroundColor: w.foregroundColor,
      iconTheme: w.iconTheme,
      actionsIconTheme: w.actionsIconTheme,
      primary: w.primary,
      centerTitle: w.centerTitle,
      excludeHeaderSemantics: w.excludeHeaderSemantics,
      titleSpacing: w.titleSpacing,
      toolbarOpacity: w.toolbarOpacity,
      bottomOpacity: w.bottomOpacity,
      toolbarHeight: _toolbarHeight,
      leadingWidth: w.leadingWidth,
      toolbarTextStyle: w.toolbarTextStyle,
      titleTextStyle: w.titleTextStyle,
      systemOverlayStyle: w.systemOverlayStyle,
      forceMaterialTransparency: w.forceMaterialTransparency,
      useDefaultSemanticsOrder: w.useDefaultSemanticsOrder,
      clipBehavior: w.clipBehavior,
      actionsPadding: w.actionsPadding,
      animateColor: w.animateColor,
    );
    // AppBar fills the height it is offered, and the ceiling above is
    // generous, so give it exactly its own height.
    final top = w.primary ? MediaQuery.paddingOf(context).top : 0.0;
    return _FitAppBarScope(
      onContentHeight: _contentHeight,
      toolbarHeight: _toolbarHeight,
      child: SizedBox(
        height: AppBar.preferredHeightFor(context, bar.preferredSize) + top,
        child: bar,
      ),
    );
  }
}

class _FitAppBarScope extends InheritedWidget {
  const _FitAppBarScope({
    required this.onContentHeight,
    required this.toolbarHeight,
    required super.child,
  });

  final ValueChanged<double> onContentHeight;
  final double toolbarHeight;

  @override
  bool updateShouldNotify(_FitAppBarScope oldWidget) =>
      oldWidget.onContentHeight != onContentHeight ||
      oldWidget.toolbarHeight != toolbarHeight;
}

/// Lays its child out at its full height and tells the enclosing [FitAppBar]
/// that height. Outside a [FitAppBar] it only lays out.
class FitAppBarContent extends SingleChildRenderObjectWidget {
  const FitAppBarContent({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    final scope = _scope(context);
    return _RenderFitContent(scope?.onContentHeight, scope?.toolbarHeight);
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final scope = _scope(context);
    (renderObject as _RenderFitContent)
      ..onHeight = scope?.onContentHeight
      ..toolbarHeight = scope?.toolbarHeight;
  }

  static _FitAppBarScope? _scope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FitAppBarScope>();
}

class _RenderFitContent extends RenderProxyBox {
  _RenderFitContent(this.onHeight, this._toolbarHeight);

  ValueChanged<double>? onHeight;

  double? _toolbarHeight;
  set toolbarHeight(double? value) {
    if (value == _toolbarHeight) return;
    _toolbarHeight = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    size = constraints.constrain(child.size);
    onHeight?.call(child.size.height);
  }

  /// True for the one frame where the toolbar is still shorter than the
  /// content; it grows on the next frame. Nothing is drawn then, so a
  /// cut-off title is never shown. The same sum as [FitAppBar] uses.
  bool get _waitingToGrow {
    final toolbar = _toolbarHeight;
    if (toolbar == null) return false;
    final needed = (child!.size.height + FitAppBar.verticalPadding * 2)
        .ceilToDouble();
    return needed > toolbar;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_waitingToGrow) return;
    final dy = (size.height - child!.size.height) / 2;
    context.paintChild(child!, offset + Offset(0, dy));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_waitingToGrow) return false;
    final dy = (size.height - child!.size.height) / 2;
    return result.addWithPaintOffset(
      offset: Offset(0, dy),
      position: position,
      hitTest: (result, transformed) =>
          child!.hitTest(result, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final dy = (size.height - child.size.height) / 2;
    transform.translateByDouble(0, dy, 0, 1);
  }
}
