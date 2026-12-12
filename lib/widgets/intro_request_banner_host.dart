import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../screens/dms_screen.dart';
import '../utils/route_transitions.dart';
import 'top_toast.dart';

/// Puts a waiting message request in front of the user wherever they are.
///
/// The dot on the DMs tab and the Android notification both land, but the dot
/// is quiet and the notification is gone once it has been swiped. Owner,
/// 2026-12-11: *"I did not see a pop-up like I do for new messages on
/// notifying channels"* (#1410).
///
/// Wraps the home route, so the banner opens over whatever screen is on top.
/// A request that arrives while the app is in the background has no frame to
/// show in, so it is shown on the way back instead, which is the one time the
/// user has most likely missed the notification.
class IntroRequestBannerHost extends StatefulWidget {
  const IntroRequestBannerHost({super.key, required this.child});

  final Widget child;

  @override
  State<IntroRequestBannerHost> createState() => _IntroRequestBannerHostState();
}

class _IntroRequestBannerHostState extends State<IntroRequestBannerHost> {
  late final MeshCoreConnector _connector;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _connector = context.read<MeshCoreConnector>();
    _connector.addListener(_schedule);
    _schedule();
  }

  @override
  void dispose() {
    _connector.removeListener(_schedule);
    super.dispose();
  }

  /// The connector notifies mid-build, and an overlay cannot be inserted then.
  void _schedule() {
    if (_scheduled || !_connector.hasIntroRequestBanner) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _show();
    });
  }

  void _show() {
    final waiting = _connector.takeIntroRequestBanners();
    if (waiting.isEmpty) return;

    final l10n = context.l10n;
    // Several at once is one banner, not a flicker of them: the toast
    // replaces whatever it finds on screen, so two would mean the first was
    // never read.
    final text = waiting.length == 1
        ? l10n.dms_requestTitle(waiting.single.name)
        : l10n.dms_bannerMany(waiting.length);

    final shown = showDismissibleSnackBar(
      context,
      content: Row(
        children: [
          const Icon(Icons.person_search_outlined),
          const SizedBox(width: 12),
          // The name is the sender's own and is not a verified identity, so
          // the banner names them and stops there. Accepting is a decision
          // made on the DMs row, where the key is on screen (#645, #751).
          Expanded(child: Text(text)),
          TextButton(onPressed: _openDms, child: Text(l10n.dms_bannerView)),
        ],
      ),
    );

    // Taking the queue is what marks these announced, and the show can fail
    // after the take when there is no Overlay to put it in. Dropping them
    // there would be permanent, because the once-per-sender guard has already
    // counted them.
    if (!shown) _connector.requeueIntroRequestBanners(waiting);
  }

  void _openDms() {
    TopToast.dismissCurrent();
    // Pushed rather than replacing: this interrupts whatever the user was
    // doing, so Back has to put them back in it.
    Navigator.push(context, buildQuickSwitchRoute(const DmsScreen()));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
