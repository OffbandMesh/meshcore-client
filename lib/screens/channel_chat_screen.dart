import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../models/community.dart';
import '../storage/community_store.dart';
import '../utils/destination_routes.dart';
import '../utils/app_logger.dart';
import '../utils/platform_info.dart';
import '../helpers/channel_reply_text.dart';
import '../helpers/chat_scroll_controller.dart';
import '../helpers/settings_persist.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/cyr2lat.dart';
import '../helpers/gif_helper.dart';
import '../helpers/reaction_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../l10n/contact_localization.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../models/contact.dart';
import '../models/translation_support.dart';
import '../models/app_settings.dart';
import '../services/app_settings_service.dart';
import '../services/corescope_service.dart';
import '../services/region_discovery_service.dart';
import '../services/region_scope_banner_service.dart';
import '../widgets/channel_region_scope_dialog.dart';
import '../widgets/region_scope_banner.dart';
import '../widgets/channel_notify_mode.dart';
import '../widgets/contact_add_feedback.dart';
import '../widgets/radio_channel_notify.dart';
import '../widgets/radio_tone.dart';
import '../services/block_service.dart';
import '../services/chat_text_scale_service.dart';
import '../services/translation_service.dart';
import '../utils/emoji_utils.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';
import '../utils/dialog_utils.dart';
import '../widgets/app_bar_title.dart';
import '../widgets/app_destination.dart';
import '../widgets/app_shell.dart';
import '../widgets/channel_drawer_list.dart';
import '../widgets/composer_budget_notice.dart';
import '../widgets/composer_decoration.dart';
import '../widgets/mention_autocomplete.dart';
import '../helpers/emoji_shortcodes.dart';
import '../widgets/chat_zoom_wrapper.dart';
import '../widgets/emoji_picker.dart';
import '../widgets/gif_message.dart';
import '../widgets/home_location_dialog.dart';
import '../widgets/jump_to_bottom_button.dart';
import '../widgets/gif_picker.dart';
import '../widgets/message_translation_button.dart';
import '../widgets/radio_stats_entry.dart';
import '../widgets/sync_progress_overlay.dart';
import '../widgets/translated_message_content.dart';
import '../widgets/unread_divider.dart';
import 'channel_message_path_screen.dart';
import 'map_screen.dart';

class ChannelChatScreen extends StatefulWidget {
  final Channel channel;
  final int initialUnreadCount;

  const ChannelChatScreen({
    super.key,
    required this.channel,
    this.initialUnreadCount = 0,
  });

  @override
  State<ChannelChatScreen> createState() => _ChannelChatScreenState();
}

class _ChannelChatScreenState extends State<ChannelChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ChatScrollController _scrollController = ChatScrollController();
  final FocusNode _textFieldFocusNode = FocusNode();
  ChannelMessage? _replyingToMessage;
  final CommunityStore _communityStore = CommunityStore();
  final CommunityPskIndex _communityIndex = CommunityPskIndex();
  final Map<String, GlobalKey> _messageKeys = {};
  bool _isLoadingOlder = false;
  bool _communitiesLoaded = false;

  /// The channel on screen. Starts as the pushed one, then changes in place
  /// when another is picked from the nav panel, so the panel stays docked and
  /// only the conversation swaps.
  late Channel _currentChannel = widget.channel;

  MeshCoreConnector? _connector;
  DateTime? _lastChannelSendAt;
  bool _channelSkipNextBottomSnap = false;
  String? _unreadDividerMessageId;

  /// The current channel's region scope name (#1258), null when unscoped or the
  /// firmware does not support region scope. Loaded on activate and after the
  /// Set Region Scope dialog.
  String? _regionScope;

  String? _cachedFormatLocale;
  late DateFormat _hmFormat;
  late DateFormat _mdFormat;

  @override
  void initState() {
    super.initState();
    _textFieldFocusNode.addListener(_onTextFieldFocusChange);
    _scrollController.onScrollNearTop = _loadOlderMessages;
    _scrollController.showJumpToBottom.addListener(_clearDividerAtBottom);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadCommunities();
      _activateChannel(widget.initialUnreadCount);
    });
  }

  /// Bind the screen to [_currentChannel]: mark it active, place the unread
  /// divider, and optionally jump to the oldest unread. Runs on first build and
  /// again each time the channel is switched from the nav panel.
  void _activateChannel(int unread) {
    final connector = context.read<MeshCoreConnector>();
    final settings = context.read<AppSettingsService>().settings;
    final messages = connector.getChannelMessages(_currentChannel);

    ChannelMessage? anchor;
    if (unread > 0) {
      anchor = _findOldestUnreadChannelAnchor(messages, unread);
    }
    setState(() {
      _unreadDividerMessageId = anchor?.messageId;
    });
    connector.setActiveChannel(_currentChannel.index);
    _connector = connector;
    _loadRegionScope();

    if (anchor != null && settings.jumpToOldestUnread) {
      _channelSkipNextBottomSnap = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollController.jumpToEstimatedOffset(
          unreadCount: unread,
          totalMessages: messages.length,
          onJumped: () {
            if (!mounted) return;
            _scrollToMessage(anchor!.messageId);
          },
        );
      });
    }
  }

  /// Load the current channel's region scope for the banner (#1258). Null when
  /// the firmware does not support region scope, so the banner stays hidden.
  Future<void> _loadRegionScope() async {
    final connector = context.read<MeshCoreConnector>();
    if (!connector.supportsRegionScope) {
      if (mounted && _regionScope != null) {
        setState(() => _regionScope = null);
      }
      return;
    }
    final scope = await connector.channelRegionScope(_currentChannel.index);
    if (mounted) setState(() => _regionScope = scope);
  }

  // TODO: Reload communities when returning from another screen
  Future<void> _loadCommunities() async {
    final connector = context.read<MeshCoreConnector>();
    _communityStore.setPublicKeyHex = connector.selfPublicKeyHex;
    final communities = await _communityStore.loadCommunities();
    if (mounted) {
      setState(() {
        _communityIndex.initialize(communities);
        _communitiesLoaded = true;
      });
    }
  }

  ChannelMessage? _findOldestUnreadChannelAnchor(
    List<ChannelMessage> messages,
    int unreadCount,
  ) {
    if (unreadCount <= 0 || messages.isEmpty) return null;
    var n = 0;
    ChannelMessage? oldest;
    for (final m in messages.reversed) {
      if (m.isOutgoing) continue;
      n++;
      oldest = m;
      if (n >= unreadCount) break;
    }
    return oldest;
  }

  void _clearDividerAtBottom() {
    if (!_scrollController.showJumpToBottom.value &&
        _unreadDividerMessageId != null) {
      setState(() => _unreadDividerMessageId = null);
    }
  }

  bool get _isTouchPlatform =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  void _onTextFieldFocusChange() {
    if (_textFieldFocusNode.hasFocus && mounted) {
      _scrollController.handleKeyboardOpen();
    }
  }

  Future<void> _loadOlderMessages() async {
    if (_isLoadingOlder) return;
    setState(() => _isLoadingOlder = true);

    final connector = context.read<MeshCoreConnector>();
    await connector.loadOlderChannelMessages(_currentChannel.index);

    if (mounted) {
      setState(() => _isLoadingOlder = false);
    }
  }

  @override
  void dispose() {
    _connector?.setActiveChannel(null);
    _scrollController.showJumpToBottom.removeListener(_clearDividerAtBottom);
    _textFieldFocusNode.removeListener(_onTextFieldFocusChange);
    _textFieldFocusNode.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setReplyingTo(ChannelMessage message) {
    setState(() {
      _replyingToMessage = message;
    });
    // Drop the cursor straight into the composer (the reply banner has just
    // laid out, so focus after the frame). Saves a click/tab on reply. (#131)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _textFieldFocusNode.requestFocus();
    });
  }

  void _cancelReply() {
    setState(() {
      _replyingToMessage = null;
    });
  }

  Future<void> _scrollToMessage(String messageId) async {
    final key = _messageKeys[messageId];
    if (key == null) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_originalMessageNotFound),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final targetContext = key.currentContext;
    if (targetContext == null) return;

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.3,
    );
  }

  Widget _channelIcon(Channel channel) {
    // Determine icon based on channel type
    final ChannelType channelType = Channel.getChannelType(
      channel,
      _communityIndex,
    );
    final bool isCommunityChannel = Channel.isCommunityChannel(channelType);
    IconData icon;
    switch (channelType) {
      case ChannelType.communityPublic:
        icon = Icons.groups;
      case ChannelType.communityHashtag:
        icon = Icons.tag;
      case ChannelType.public:
        icon = Icons.public;
      case ChannelType.hashtag:
        icon = Icons.tag;
      case ChannelType.private:
        icon = Icons.lock;
    }
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: _communitiesLoaded
              ? Icon(icon, size: 20)
              : SizedBox.square(dimension: 20),
        ),
        if (isCommunityChannel)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).cardColor,
                  width: 2,
                ),
              ),
              child: const Icon(Icons.people, size: 8, color: Colors.white),
            ),
          ),
      ],
    );
  }

  Future<void> _disconnect(BuildContext context) async {
    final connector = context.read<MeshCoreConnector>();
    await showDisconnectDialog(context, connector);
  }

  /// Bottom-bar navigation out of an open channel.
  ///
  /// Tapping Channels returns to the channel list. Tapping Contacts or Map
  /// leaves the channel entirely, so the chat is popped first rather than
  /// stranding it under the destination.
  void _handleQuickSwitch(AppDestination destination) {
    final navigator = Navigator.of(context);
    // Channels is this screen's own tab: pop back to the list rather than
    // pushing a second copy of it.
    if (destination == AppDestination.channels) {
      navigator.pop();
      return;
    }
    navigator.pop();
    quickSwitchTo(context, destination);
  }

  /// Open the Set Region Scope picker for the current channel (#815).
  /// Clear Chat deletes the stored history after a red confirm. It used to
  /// empty the screen only, and the history came back on the next load (#1163).
  Future<void> _confirmClearHistory(BuildContext context) async {
    final l10n = context.l10n;
    final connector = context.read<MeshCoreConnector>();
    final channel = _currentChannel;
    final confirmed = await confirmDelete(
      context,
      title: l10n.chat_clearHistoryTitle,
      body: l10n.chat_clearChannelHistoryConfirm(channel.name),
    );
    if (!confirmed) return;
    await connector.clearChannelHistory(channel);
  }

  Future<void> _openRegionScopeDialog() async {
    final connector = context.read<MeshCoreConnector>();
    final channelIndex = _currentChannel.index;
    final current = await connector.channelRegionScope(channelIndex);
    final repeaters = connector.contacts
        .where((c) => c.type == advTypeRepeater)
        .map(
          (c) => RepeaterChoice(
            name: c.name,
            pubKey: c.publicKey,
            // A direct (0-hop) repeater has pathLength 0 and an empty path and
            // is reachable (the best case). Only pathLength -1 (flood/unknown)
            // has no usable route, so only that is treated as "no path".
            hasPath: c.pathLength >= 0,
          ),
        )
        .toList();
    final service = RegionDiscoveryService(
      (pub, timeout) =>
          connector.discoverRegions(repeaterPubKey: pub, timeout: timeout),
    );
    if (!mounted) {
      service.dispose();
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => ChannelRegionScopeDialog(
        channelName: _currentChannel.name,
        currentScope: current,
        repeaters: repeaters,
        service: service,
        onSave: (region) =>
            connector.setChannelRegionScope(channelIndex, region),
      ),
    );
    service.dispose();
    _loadRegionScope(); // the scope may have changed; refresh the banner (#1258)
  }

  /// Switch to another channel picked from the nav panel.
  ///
  /// Swaps the conversation in place rather than pushing a route, so a pinned
  /// panel stays docked and only the chat area changes. The back stack is
  /// untouched, so system back still returns to the channel list.
  void _switchChannel(Channel channel) {
    // The drawer closes itself in ChannelDrawerList, which has a context
    // inside it.
    if (channel.index == _currentChannel.index) return;

    final connector = context.read<MeshCoreConnector>();
    final unread = connector.getUnreadCountForChannelIndex(channel.index);
    connector.markChannelRead(channel.index);

    // Drop per-channel view state before rebinding.
    _replyingToMessage = null;
    _messageKeys.clear();
    _unreadDividerMessageId = null;
    _channelSkipNextBottomSnap = false;
    _textController.clear();

    setState(() => _currentChannel = channel);
    _activateChannel(unread);
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      // The bottom bar is present here too. Without it there is no way out of
      // a channel on desktop, where there is no system back button and the
      // hamburger has taken the back arrow's place.
      selected: AppDestination.channels,
      // Pushed detail: Back pops to the channel list, not to the background
      // (#389). The bar above is only for tab highlighting/switching.
      isTopLevel: false,
      onDestinationSelected: _handleQuickSwitch,
      dmsUnreadCount: context.watch<MeshCoreConnector>().dmsBadgeCount,
      channelsUnreadCount: context
          .watch<MeshCoreConnector>()
          .getTotalChannelsUnreadCount(),
      drawerContent: ChannelDrawerList(
        currentChannelIndex: _currentChannel.index,
        onChannelSelected: _switchChannel,
      ),
      // Present here too: the footer is app-level, so it belongs on every
      // screen carrying the panel, not just the primary views.
      onDisconnect: () => _disconnect(context),
      onSettings: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SettingsScreen()),
      ),
      appBarBuilder: (context, pinned) => FitAppBar(
        // Explicit, because with a drawer present Scaffold would put a hamburger
        // here, and iOS has no system back to fall back on (#1052).
        leading: const BackButton(),
        title: Row(
          children: [
            _channelIcon(_currentChannel),
            const SizedBox(width: 8),
            Expanded(
              child: Consumer<MeshCoreConnector>(
                builder: (context, connector, _) {
                  final unreadCount = connector.getUnreadCountForChannelIndex(
                    _currentChannel.index,
                  );
                  final privacy = _currentChannel.isPublicChannel
                      ? context.l10n.channels_public
                      : context.l10n.channels_private;
                  return AppBarTitle(
                    _currentChannel.name.isEmpty
                        ? context.l10n.channels_channelIndex(
                            _currentChannel.index,
                          )
                        : _currentChannel.name,
                    subtitle:
                        '$privacy • ${context.l10n.chat_unread(unreadCount)}',
                  );
                },
              ),
            ),
          ],
        ),
        centerTitle: false,
        bottom: const SyncProgressAppBarBottom(),
        actions: [
          // Pinned: the panel is already docked, so no button is needed.
          if (!pinned)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                tooltip: context.l10n.channels_title,
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          const RadioStatsIconButton(),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'notifications') {
                showChannelNotifyModeDialog(context, widget.channel);
              } else if (value == 'radioSound') {
                showRadioChannelNotifyDialog(context, _currentChannel);
              } else if (value == 'radioTone') {
                final connector = context.read<MeshCoreConnector>();
                requestChannelRadioTone(connector, _currentChannel.index);
                showChannelRadioToneDialog(context, _currentChannel);
              } else if (value == 'clearChat') {
                unawaited(_confirmClearHistory(context));
              } else if (value == 'setRegionScope') {
                _openRegionScopeDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'notifications',
                child: Row(
                  children: [
                    Icon(
                      channelNotifyModeIcon(
                        context.read<AppSettingsService>().channelNotifyMode(
                          devicePrefix: context
                              .read<MeshCoreConnector>()
                              .selfPublicKeyHex,
                          pskHex: widget.channel.pskHex,
                        ),
                      ),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(context.l10n.channels_notifications),
                  ],
                ),
              ),
              // #544: the RADIO's sound for this channel. Separate from
              // Notifications above, which is the phone's; the two are
              // independent settings and neither reads the other.
              if (radioChannelNotifySupported(
                context.read<MeshCoreConnector>(),
              ))
                const PopupMenuItem(
                  value: 'radioSound',
                  child: Row(
                    children: [
                      Icon(Icons.volume_up_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Radio sound'),
                    ],
                  ),
                ),
              if (context.read<MeshCoreConnector>().supportsTunes)
                const PopupMenuItem(
                  value: 'radioTone',
                  child: Row(
                    children: [
                      Icon(Icons.music_note_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Radio tone'),
                    ],
                  ),
                ),
              if (context.read<MeshCoreConnector>().supportsRegionScope)
                PopupMenuItem(
                  value: 'setRegionScope',
                  child: Row(
                    children: [
                      const Icon(Icons.travel_explore, size: 20),
                      const SizedBox(width: 12),
                      Text(context.l10n.setRegionScope_menu),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'clearChat',
                child: Row(
                  children: [
                    const Icon(Icons.delete, size: 20, color: Colors.red),
                    const SizedBox(width: 12),
                    Text(
                      context.l10n.contact_clearChat,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Consumer<RegionScopeBannerService>(
              builder: (context, bannerSvc, _) {
                final scope = _regionScope;
                final pskHex = _currentChannel.pskHex;
                final show = scope != null && !bannerSvc.isDismissed(pskHex);
                return RegionScopeBanner(
                  regionName: show ? scope : null,
                  onTap: _openRegionScopeDialog,
                  onDismiss: () => bannerSvc.dismiss(pskHex),
                );
              },
            ),
            Expanded(
              // A touch outside a text field does not dismiss the keyboard on
              // mobile, and the keyboard hides the bottom bar (#1052).
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _textFieldFocusNode.unfocus,
                child: Consumer<MeshCoreConnector>(
                  builder: (context, connector, child) {
                    final messages = connector.getChannelMessages(
                      _currentChannel,
                    );
                    final blockService = context.watch<BlockService>();
                    final visibleMessages = messages
                        .where(
                          (m) => !_isChannelSenderHidden(
                            m,
                            connector,
                            blockService,
                          ),
                        )
                        .toList();

                    if (visibleMessages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _currentChannel.isPublicChannel
                                  ? Icons.public
                                  : Icons.tag,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              context.l10n.chat_noMessages,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.l10n.chat_sendMessageToStart,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Reverse messages so newest appear at bottom with reverse: true
                    final reversedMessages = visibleMessages.reversed.toList();
                    final itemCount =
                        reversedMessages.length + (_isLoadingOlder ? 1 : 0);

                    // Auto-scroll to bottom if user is already at bottom
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_channelSkipNextBottomSnap) {
                        _channelSkipNextBottomSnap = false;
                        return;
                      }
                      _scrollController.scrollToBottomIfAtBottom();
                    });

                    return Stack(
                      children: [
                        ChatZoomWrapper(
                          child: ListView.builder(
                            reverse: true, // List grows from bottom up
                            controller: _scrollController,
                            keyboardDismissBehavior: _isTouchPlatform
                                ? ScrollViewKeyboardDismissBehavior.onDrag
                                : ScrollViewKeyboardDismissBehavior.manual,
                            padding: const EdgeInsets.all(8),
                            itemCount: itemCount,
                            itemBuilder: (context, index) {
                              // Loading indicator now appears at end (bottom) of reversed list
                              if (_isLoadingOlder && index == itemCount - 1) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final messageIndex = index;
                              final message = reversedMessages[messageIndex];
                              if (!_messageKeys.containsKey(
                                message.messageId,
                              )) {
                                _messageKeys[message.messageId] = GlobalKey();
                              }
                              final isUnreadAnchor =
                                  _unreadDividerMessageId != null &&
                                  message.messageId == _unreadDividerMessageId;
                              // Day divider above the first message of each
                              // calendar day. List is reversed, so the older
                              // neighbour is at index+1.
                              final olderIdx = messageIndex + 1;
                              final showDayDivider =
                                  olderIdx >= reversedMessages.length ||
                                  !_isSameDay(
                                    message.timestamp,
                                    reversedMessages[olderIdx].timestamp,
                                  );
                              return Container(
                                key: _messageKeys[message.messageId]!,
                                child: Builder(
                                  builder: (context) {
                                    final textScale = context
                                        .select<ChatTextScaleService, double>(
                                          (service) => service.scale,
                                        );
                                    final bubble = _buildMessageBubble(
                                      message,
                                      textScale,
                                    );
                                    if (!showDayDivider && !isUnreadAnchor) {
                                      return bubble;
                                    }
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (showDayDivider)
                                          _buildDayDivider(
                                            context,
                                            message.timestamp,
                                          ),
                                        if (isUnreadAnchor)
                                          const UnreadDivider(),
                                        bubble,
                                      ],
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                        JumpToBottomButton(scrollController: _scrollController),
                      ],
                    );
                  },
                ),
              ),
            ),
            _buildMessageComposer(),
          ],
        ),
      ),
    );
  }

  void _markAsUnread(ChannelMessage message) {
    final connector = context.read<MeshCoreConnector>();
    final messages = connector.getChannelMessages(_currentChannel);
    var count = 0;
    var found = false;
    for (final m in messages) {
      if (m.messageId == message.messageId) found = true;
      if (found && !m.isOutgoing) count++;
    }
    connector.setChannelUnreadCount(_currentChannel.index, count);
  }

  /// Block the sender of a channel post. Resolves the claimed name to known
  /// pubkey(s) and blocks each (full block: DM + adverts + all channels); if it
  /// resolves to nothing, blocks the name globally across all channels (promotes
  /// to a pubkey block later, once the identity is learned, #174).
  Future<void> _blockChannelSender(ChannelMessage message) async {
    final connector = context.read<MeshCoreConnector>();
    final blockService = context.read<BlockService>();
    final l10n = context.l10n;
    final name = message.senderName;
    final keys = connector.resolveContactKeysByName(name);
    if (keys.isNotEmpty) {
      for (final key in keys) {
        await blockService.block(key);
      }
      if (!mounted) return;
      showDismissibleSnackBar(context, content: Text(l10n.block_blocked(name)));
    } else {
      await blockService.blockName(name);
      if (!mounted) return;
      showDismissibleSnackBar(
        context,
        content: Text(l10n.block_blockedNameOnly(name)),
      );
    }
  }

  /// Contact actions for the sender of a channel post (#468). Channel frames
  /// carry no key, so the claimed name is resolved against known + discovered
  /// contacts. Every node claiming that name gets its own row: an ambiguous
  /// namesake is never resolved for the user.
  void _showSenderActions(ChannelMessage message) {
    if (message.isOutgoing) return;
    final connector = context.read<MeshCoreConnector>();
    final candidates = connector.resolveContactsByName(message.senderName);
    final ambiguous = candidates.length > 1;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: _buildAvatar(message.senderName),
                  title: Text(message.senderName),
                  subtitle: ambiguous
                      ? Text(
                          l10n.channel_senderMultipleMatches(candidates.length),
                        )
                      : null,
                ),
                const Divider(height: 1),
                ..._buildSenderContactEntries(sheetContext, message),
                ListTile(
                  leading: Icon(Icons.block, color: Colors.red.shade700),
                  title: Text(l10n.block_sender),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _blockChannelSender(message);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.close),
                  title: Text(l10n.common_cancel),
                  onTap: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Sender contact rows, shared by the avatar-tap sheet and the long-press
  /// menu so both offer exactly the same actions. An unresolved name says so
  /// outright instead of silently offering nothing.
  List<Widget> _buildSenderContactEntries(
    BuildContext sheetContext,
    ChannelMessage message,
  ) {
    final connector = sheetContext.read<MeshCoreConnector>();
    final candidates = connector.resolveContactsByName(message.senderName);
    if (candidates.isEmpty) {
      // States what we actually know: nothing matches this name. Claiming the
      // node was never heard would be a guess, since it may be known under an
      // older advert name (#579).
      return [
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: Text(sheetContext.l10n.channel_senderNameUnknown),
          subtitle: Text(sheetContext.l10n.channel_senderNameUnknownHint),
        ),
      ];
    }
    return [
      for (final candidate in candidates)
        ..._buildSenderCandidateTiles(
          sheetContext,
          candidate,
          showIdentity: candidates.length > 1,
        ),
    ];
  }

  /// Add/view rows for one resolved sender identity. [showIdentity] prefixes an
  /// identifying row (pubkey prefix + type) so colliding namesakes stay apart.
  List<Widget> _buildSenderCandidateTiles(
    BuildContext sheetContext,
    Contact candidate, {
    required bool showIdentity,
  }) {
    final l10n = sheetContext.l10n;
    final connector = sheetContext.read<MeshCoreConnector>();
    final isKnown = connector.contacts.any(
      (c) => c.publicKeyHex == candidate.publicKeyHex,
    );

    return [
      if (showIdentity)
        ListTile(
          dense: true,
          leading: const Icon(Icons.fingerprint),
          title: Text(
            l10n.channel_senderCandidate(
              candidate.publicKeyHex.substring(
                0,
                math.min(8, candidate.publicKeyHex.length),
              ),
              candidate.typeLabel(l10n),
            ),
          ),
        ),
      if (!isKnown)
        ListTile(
          leading: const Icon(Icons.add_reaction_sharp),
          title: Text(l10n.discoveredContacts_addContact),
          onTap: () {
            Navigator.pop(sheetContext);
            _addSenderContact(candidate);
          },
        )
      // A repeater or room server reached through a channel post still needs
      // its login flow, which lives on the Contacts screen. Say it is already
      // known rather than dropping the user into a chat that cannot work.
      else if (candidate.type == advTypeChat)
        ListTile(
          leading: const Icon(Icons.chat_bubble_outline),
          title: Text(l10n.contacts_openChat),
          onTap: () {
            Navigator.pop(sheetContext);
            _openSenderChat(candidate);
          },
        )
      else
        ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: Text(l10n.channel_senderAlreadyContact),
        ),
    ];
  }

  Future<void> _addSenderContact(Contact candidate) async {
    final connector = context.read<MeshCoreConnector>();
    final l10n = context.l10n;
    // importDiscoveredContact silently no-ops without a radio, and sendFrame
    // throws on a mid-write disconnect. Neither may reach the user as a tap
    // that just did nothing (#565).
    if (!connector.isConnected) {
      _showSenderError(l10n.channel_senderAddNotConnected);
      return;
    }
    try {
      await importDiscoveredContactWithFeedback(context, connector, candidate);
    } catch (e) {
      appLogger.error('Adding channel sender ${candidate.name} failed: $e');
      if (!mounted) return;
      _showSenderError(l10n.channel_senderAddFailed(e.toString()));
    }
  }

  void _showSenderError(String message) {
    showDismissibleSnackBar(
      context,
      content: Text(message),
      backgroundColor: Theme.of(context).colorScheme.error,
      persist: true,
    );
  }

  void _openSenderChat(Contact candidate) {
    final connector = context.read<MeshCoreConnector>();
    final unread = connector.getUnreadCountForContactKey(
      candidate.publicKeyHex,
    );
    connector.markContactRead(candidate.publicKeyHex);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChatScreen(contact: candidate, initialUnreadCount: unread),
      ),
    );
  }

  /// A channel post is hidden only when its claimed name resolves to at least
  /// one identity and *every* matching pubkey is blocked (an ambiguous namesake
  /// with any unblocked match is still shown), or the name is in blockedNames.
  bool _isChannelSenderHidden(
    ChannelMessage message,
    MeshCoreConnector connector,
    BlockService blockService,
  ) {
    if (message.isOutgoing) return false;
    final name = message.senderName;
    if (blockService.isNameBlocked(name)) return true;
    final keys = connector.resolveContactKeysByName(name);
    return keys.isNotEmpty && keys.every(blockService.isBlocked);
  }

  Widget _buildMessageBubble(ChannelMessage message, double textScale) {
    final settingsService = context.watch<AppSettingsService>();
    final enableTracing = settingsService.settings.enableMessageTracing;
    // The packet's own hash width; device-wide mode only for legacy records
    // with no stored path-len byte (#985).
    final hashWidth = message.effectivePathHashWidth(
      context.read<MeshCoreConnector>().pathHashByteWidth,
    );
    final isOutgoing = message.isOutgoing;
    final gifUrl = GifHelper.resolveGifUrl(message.text);
    final gifReplyName = gifUrl != null
        ? TranslatedMessageContent.leadingReplyName(message.text)
        : null;
    final poi = parseMarkerText(message.text);
    final translatedDisplayText =
        message.translatedText != null &&
            message.translatedText!.trim().isNotEmpty
        ? message.translatedText!.trim()
        : message.text;
    final originalDisplayText = message.isOutgoing
        ? message.originalText
        : (translatedDisplayText != message.text ? message.text : null);
    final displayPath = message.pathBytes.isNotEmpty
        ? message.pathBytes
        : (message.pathVariants.isNotEmpty
              ? message.pathVariants.first
              : Uint8List(0));

    const maxSwipeOffset = 64.0;
    const replySwipeThreshold = 64.0;
    const bodyFontSize = 14.0;
    final messageBody = Column(
      crossAxisAlignment: isOutgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: isOutgoing
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isOutgoing) ...[
              // The avatar is the contact-action shortcut (#468). The sender
              // name text is deliberately NOT a tap target: on a phone it sits
              // too close to the message body to hit reliably.
              GestureDetector(
                onTap: () => _showSenderActions(message),
                child: _buildAvatar(message.senderName),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: GestureDetector(
                onTap: PlatformInfo.isDesktop
                    ? null
                    : () => _showMessagePathInfo(message),
                onLongPress: () => _showMessageActions(message),
                onSecondaryTapUp: PlatformInfo.isDesktop
                    ? (_) => _showMessageActions(message)
                    : null,
                child: Container(
                  padding: gifUrl != null
                      ? const EdgeInsets.all(4)
                      : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.65,
                  ),
                  decoration: BoxDecoration(
                    color: isOutgoing
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isOutgoing) ...[
                        Padding(
                          padding: gifUrl != null
                              ? const EdgeInsets.only(
                                  left: 8,
                                  top: 4,
                                  bottom: 4,
                                )
                              : EdgeInsets.zero,
                          child: Text(
                            message.senderName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        if (gifUrl == null) const SizedBox(height: 4),
                      ],
                      if (poi != null)
                        _buildPoiMessage(
                          context,
                          poi,
                          isOutgoing,
                          textScale,
                          message.senderName,
                        )
                      else if (gifUrl != null)
                        Column(
                          crossAxisAlignment: isOutgoing
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (gifReplyName != null) ...[
                              TranslatedMessageContent.mentionChip(
                                context,
                                gifReplyName,
                                TextStyle(fontSize: bodyFontSize * textScale),
                              ),
                              const SizedBox(height: 4),
                            ],
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: GifMessage(
                                    url: gifUrl,
                                    backgroundColor: Colors.transparent,
                                    fallbackTextColor: isOutgoing
                                        ? Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer
                                              .withValues(alpha: 0.7)
                                        : Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: TranslatedMessageContent(
                                displayText: translatedDisplayText,
                                originalText: originalDisplayText,
                                style: TextStyle(
                                  fontSize: bodyFontSize * textScale,
                                ),
                                originalStyle: TextStyle(
                                  fontSize: bodyFontSize * textScale,
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 4),
                      _buildMetaRow(context, message, isOutgoing),
                      if (enableTracing && displayPath.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Padding(
                          padding: gifUrl != null
                              ? const EdgeInsets.symmetric(horizontal: 8)
                              : EdgeInsets.zero,
                          child: Text(
                            context.l10n.channels_via(
                              _formatPathPrefixes(displayPath, hashWidth),
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (message.reactions.isNotEmpty) ...[
          const SizedBox(height: 4),
          Padding(
            padding: EdgeInsets.only(left: isOutgoing ? 0 : 48),
            child: _buildReactionsDisplay(message),
          ),
        ],
      ],
    );

    if (!isOutgoing && !PlatformInfo.isDesktop) {
      return _SwipeReplyBubble(
        maxSwipeOffset: maxSwipeOffset,
        replySwipeThreshold: replySwipeThreshold,
        onReplyTriggered: () => _setReplyingTo(message),
        hintBuilder: ({required isStart}) =>
            _buildReplySwipeHint(isStart: isStart),
        child: messageBody,
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: messageBody,
      );
    }
  }

  Widget _buildReplySwipeHint({required bool isStart}) {
    final colorScheme = Theme.of(context).colorScheme;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.reply, color: colorScheme.primary),
        const SizedBox(width: 6),
        Text(
          context.l10n.chat_reply,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    return Container(
      alignment: isStart ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: colorScheme.primary.withValues(alpha: 0.08),
      child: isStart
          ? content
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.chat_reply,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.reply, color: colorScheme.primary),
              ],
            ),
    );
  }

  Widget _buildReactionsDisplay(ChannelMessage message) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: message.reactions.entries.map((entry) {
        final emoji = entry.key;
        final count = entry.value;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              if (count > 1) ...[
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPoiMessage(
    BuildContext context,
    MarkerPayload poi,
    bool isOutgoing,
    double textScale,
    String senderName, {
    Widget? trailing,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textColor = isOutgoing
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface;
    final metaColor = textColor.withValues(alpha: 0.7);
    final channelColor = _currentChannel.isPublicChannel
        ? Colors.orange
        : Colors.blue;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.location_on_outlined, color: channelColor),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: () {
            final selfName = context.read<MeshCoreConnector>().selfName ?? 'Me';
            final fromName = isOutgoing ? selfName : senderName;
            final key = buildSharedMarkerKey(
              sourceId: 'channel:${_currentChannel.index}',
              label: poi.label,
              fromName: fromName,
              flags: poi.flags,
              isChannel: true,
            );
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MapScreen(
                  highlightPosition: poi.position,
                  highlightLabel: poi.label,
                  highlightMarkerKey: key,
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.chat_poiShared,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14 * textScale,
                ),
              ),
              if (poi.label.isNotEmpty)
                Text(
                  poi.label,
                  style: TextStyle(color: metaColor, fontSize: 12 * textScale),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 4), trailing],
      ],
    );
  }

  void _showGifPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => GifPicker(
        onGifSelected: (gifId) {
          _textController.text = GifHelper.encodeGif(gifId);
        },
      ),
    );
  }

  /// The composer `+` picker. (#611)
  ///
  /// Owner decision: one `+` beside the text entry, offering GIF and Contact
  /// for now, rather than a dedicated button per thing you can attach. The
  /// sendable set stays small because a channel message shares a 160-byte
  /// payload with the `Sender: ` prefix.
  void _showAttachPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.gif_box),
              title: Text(sheetContext.l10n.chat_attachGif),
              onTap: () {
                Navigator.pop(sheetContext);
                _showGifPicker(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(sheetContext.l10n.chat_attachMyContact),
              subtitle: Text(sheetContext.l10n.chat_attachMyContactSubtitle),
              onTap: () {
                Navigator.pop(sheetContext);
                _insertMyContactCard(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Puts this device's own contact card into the composer. (#611)
  ///
  /// Inserts rather than sends, matching the GIF picker, so the text can be
  /// reviewed and captioned before it goes out.
  ///
  /// Emits the compact `<key:type:name>` form observed on the live mesh, NOT
  /// the `meshcore://` URI. The URI is ~117 bytes against ~75 here, and the
  /// channel payload budget is 160 including the `Sender: ` prefix.
  void _insertMyContactCard(BuildContext context) {
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    final keyHex = connector.selfPublicKeyHex;
    if (keyHex.length != pubKeySize * 2) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_contactCardNeedsConnection),
      );
      return;
    }

    final card = Contact.buildChannelShare(
      publicKeyHex: keyHex,
      name: connector.selfName ?? '',
      // This device is a companion.
      type: advTypeChat,
    );

    // Append rather than replace, so a caption already typed is not lost.
    final existing = _textController.text.trimRight();
    _textController.text = existing.isEmpty ? card : '$existing $card';
    _textController.selection = TextSelection.collapsed(
      offset: _textController.text.length,
    );
  }

  Widget _buildAvatar(String senderName) {
    final initial = _getFirstCharacterOrEmoji(senderName);
    final color = _getColorForName(senderName);

    return CircleAvatar(
      radius: 18,
      backgroundColor: color.withValues(alpha: 0.2),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _getFirstCharacterOrEmoji(String name) {
    if (name.isEmpty) return '?';

    final emoji = firstEmoji(name);
    if (emoji != null) return emoji;

    final runes = name.runes.toList();
    if (runes.isEmpty) return '?';
    return String.fromCharCode(runes[0]).toUpperCase();
  }

  Color _getColorForName(String name) {
    // Generate a consistent color based on the name hash
    final hash = name.hashCode;
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
      Colors.cyan,
      Colors.amber,
      Colors.deepOrange,
    ];

    return colors[hash.abs() % colors.length];
  }

  Widget _buildReplyBanner(double textScale) {
    final message = _replyingToMessage!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.reply,
            size: 18,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.chat_replyingTo(message.senderName),
                  style: TextStyle(
                    fontSize: 12 * textScale,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
                Text(
                  message.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11 * textScale,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSecondaryContainer.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: _cancelReply,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageComposer() {
    final connector = context.watch<MeshCoreConnector>();
    final maxBytes = maxChannelMessageBytes(
      connector.selfName,
      maxFrameBytes: connector.effectiveMaxFrameSize,
    );
    final settings = context.watch<AppSettingsService>().settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Says so out loud when the link leaves no room for text, instead of
        // presenting a field that silently rejects every keystroke (#684).
        ComposerBudgetNotice(
          maxBytes: maxBytes,
          transport: connector.activeTransport,
          isConnected: connector.isConnected,
        ),
        if (_replyingToMessage != null)
          Builder(
            builder: (context) {
              final textScale = context.select<ChatTextScaleService, double>(
                (service) => service.scale,
              );
              return _buildReplyBanner(textScale);
            },
          ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: composerDecoration(context),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => _showAttachPicker(context),
                tooltip: context.l10n.chat_attachTooltip,
              ),
              if (settings.translationEnabled)
                MessageTranslationButton(
                  enabled: settings.composerTranslationEnabled,
                  languageCode: settings.translationTargetLanguageCode,
                  onPressed: _showTranslationOptions,
                ),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _textController,
                  builder: (context, value, child) {
                    final gifUrl = GifHelper.resolveGifUrl(value.text);
                    if (gifUrl != null) {
                      return Focus(
                        autofocus: true,
                        onKeyEvent: (node, event) {
                          if (event is KeyDownEvent &&
                              (event.logicalKey == LogicalKeyboardKey.enter ||
                                  event.logicalKey ==
                                      LogicalKeyboardKey.numpadEnter)) {
                            _sendMessage();
                            return KeyEventResult.handled;
                          }
                          return KeyEventResult.ignored;
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: GifMessage(
                                  url: gifUrl,
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                  fallbackTextColor: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.6),
                                  maxSize: 160,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _textController.clear();
                                _textFieldFocusNode.requestFocus();
                              },
                            ),
                          ],
                        ),
                      );
                    }
                    return MentionAutocompleteField(
                      maxBytes: maxBytes,
                      controller: _textController,
                      focusNode: _textFieldFocusNode,
                      candidates: _buildMentionCandidates(connector),
                      emojiShortcodes: emojiShortcodesWithAliases,
                      hintText: context.l10n.chat_typeMessage,
                      onSubmitted: (_) => _sendMessage(),
                      encoder:
                          connector.isChannelCyr2LatEnabled(
                            _currentChannel.index,
                          )
                          ? (text) => connector.prepareChannelOutboundText(
                              _currentChannel.index,
                              text,
                            )
                          : null,
                      decoration: InputDecoration(
                        hintText: context.l10n.chat_typeMessage,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        filled: true,
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                tooltip: context.l10n.chat_sendMessage,
                onPressed: _sendMessage,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<MentionCandidate> _buildMentionCandidates(MeshCoreConnector connector) {
    final candidates = <MentionCandidate>[];
    final seen = <String>{};

    // Recent senders in this channel, keyed to their most recent timestamp.
    // Names are carried VERBATIM: the `@[name]` token must byte-match the
    // advert name the device stores, whitespace included (#497). Emptiness is
    // tested on a trimmed copy, but the raw name is what gets kept.
    final recentTime = <String, DateTime>{};
    for (final message in connector.getChannelMessages(_currentChannel)) {
      if (message.isOutgoing) continue;
      final name = message.senderName;
      final probe = name.trim();
      if (probe.isEmpty || probe == 'Unknown') continue;
      final existing = recentTime[name];
      if (existing == null || message.timestamp.isAfter(existing)) {
        recentTime[name] = message.timestamp;
      }
    }
    recentTime.forEach((name, time) {
      candidates.add(
        MentionCandidate(name: name, recent: true, lastSeen: time),
      );
      // Same equivalence as mentionsName, or a real contact silently
      // vanishes from the list while still being matchable. (#497)
      seen.add(MeshCoreConnector.foldAscii(name));
    });

    // Known contacts not already present as a recent sender. Same rule: the
    // contact's name is kept raw so the inserted token matches the device.
    for (final contact in connector.allContacts) {
      final name = contact.name;
      if (name.trim().isEmpty) continue;
      if (!seen.add(MeshCoreConnector.foldAscii(name))) continue;
      candidates.add(MentionCandidate(name: name, recent: false));
    }
    return candidates;
  }

  Future<void> _showTranslationOptions() async {
    final settingsService = context.read<AppSettingsService>();
    final settings = settingsService.settings;
    await showMessageTranslationSheet(
      context: context,
      enabled: settings.composerTranslationEnabled,
      selectedLanguageCode: settings.translationTargetLanguageCode,
      onEnabledChanged: settingsService.setComposerTranslationEnabled,
      onLanguageSelected: settingsService.setTranslationTargetLanguageCode,
    );
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    if (_lastChannelSendAt != null &&
        now.difference(_lastChannelSendAt!) < const Duration(seconds: 1)) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_sendCooldown),
      );
      return;
    }
    _lastChannelSendAt = now;

    final connector = context.read<MeshCoreConnector>();
    final settings = context.read<AppSettingsService>().settings;
    final translationService = context.read<TranslationService>();

    String messageText = text;
    String? originalText;
    String? translatedLanguageCode;
    String? translationModelId;
    if (settings.translationEnabled) {
      final targetLanguageCode = translationService.resolvedTargetLanguageCode(
        Localizations.localeOf(context).languageCode,
      );
      if (translationService.shouldTranslateOutgoing(
        text: text,
        targetLanguageCode: targetLanguageCode,
      )) {
        final result = await translationService.translateOutgoingText(
          text: text,
          targetLanguageCode: targetLanguageCode,
        );
        if (!mounted) return;
        if (result != null &&
            result.status == MessageTranslationStatus.completed &&
            result.translatedText.isNotEmpty) {
          messageText = result.translatedText;
          originalText = text;
          translatedLanguageCode = result.targetLanguageCode;
          translationModelId = result.modelId;
        }
      }
    }
    if (_replyingToMessage != null) {
      messageText = '@[${_replyingToMessage!.senderName}] $messageText';
    }

    final maxBytes = maxChannelMessageBytes(
      connector.selfName,
      maxFrameBytes: connector.effectiveMaxFrameSize,
    );
    final outboundText = connector.prepareChannelOutboundText(
      _currentChannel.index,
      messageText,
    );
    if (utf8.encode(outboundText).length > maxBytes) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.chat_messageTooLong(maxBytes)),
      );
      return;
    }

    // When messageText is transformed with cyr2lat, it (generally) hasn't visual differences,
    // but we getting messages doubles in chat screen (source text and transformed).
    // To prevent, we'll perform transform of source before pass to main sender logic.
    // We can pass whole text, senderName will be kept intact
    if (connector.isChannelCyr2LatEnabled(_currentChannel.index)) {
      messageText = Cyr2Lat.encode(messageText);
    }
    // end transform

    // Refuse before clearing so the draft survives the refusal.
    if (_refuseIfSlotUnconfirmed(connector)) return;

    _textController.clear();
    _cancelReply();
    _textFieldFocusNode.requestFocus();
    connector.sendChannelMessage(
      _currentChannel,
      messageText,
      originalText: originalText,
      translatedLanguageCode: translatedLanguageCode,
      translationModelId: translationModelId,
    );
  }

  /// #1063: an outgoing write on a slot this connection has not confirmed
  /// would persist under an unknown identity and be orphaned, so refuse at
  /// the attempt and say why (a sync can confirm the slot seconds later, so
  /// greying the composer would mislead).
  bool _refuseIfSlotUnconfirmed(MeshCoreConnector connector) {
    if (connector.canSendOnChannel(_currentChannel.index)) return false;
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.channel_slotUnconfirmedSendBlocked),
      backgroundColor: Theme.of(context).colorScheme.error,
      persist: true,
    );
    return true;
  }

  /// One-click reply quoting the route a message took, hop count + path,
  /// truncated with … to fit the channel byte budget, fired directly. (#106)
  /// One-tap reply with the route, the home location (#1488), or both.
  Future<void> _sendQuickReply(
    ChannelMessage message, {
    required bool withRoute,
    required bool withLocation,
  }) async {
    final connector = context.read<MeshCoreConnector>();
    // The reply goes to the channel the message is in, even if the view
    // changes while the home location dialog is open.
    final channel = _currentChannel;
    String? location;
    if (withLocation) {
      final settingsService = context.read<AppSettingsService>();
      location = settingsService.settings.homeLocation;
      if (location.isEmpty) {
        final entered = await showHomeLocationDialog(
          context,
          initial: '',
          message: context.l10n.chat_homeLocationNeeded,
          confirmLabel: context.l10n.chat_saveAndSend,
        );
        if (entered == null || entered.isEmpty || !mounted) return;
        await persistSetting(
          context,
          () => settingsService.setHomeLocation(entered),
        );
        if (!mounted) return;
        location = entered;
      }
    }

    String? routeLead;
    var path = '';
    if (withRoute) {
      final w = message.effectivePathHashWidth(connector.pathHashByteWidth);
      // Same number the hop badge shows; byte division is only the fallback
      // for records with no decodable path-len byte (#985).
      final decodedHops = message.hopCount;
      final hops = (decodedHops != null && decodedHops >= 0)
          ? decodedHops
          : message.pathBytes.length ~/ w;
      routeLead = '${context.l10n.chat_hopsCount(hops)} · via ';
      path = _formatPathPrefixes(message.pathBytes, w);
    }

    final built = buildChannelReplyText(
      senderName: message.senderName,
      location: location,
      routeLead: routeLead,
      path: path,
      maxBytes: maxChannelMessageBytes(
        connector.selfName,
        maxFrameBytes: connector.effectiveMaxFrameSize,
      ),
      encodedLength: (text) => utf8
          .encode(connector.prepareChannelOutboundText(channel.index, text))
          .length,
    );
    if (built == null) {
      _showSenderError(context.l10n.chat_replyTooLong);
      return;
    }
    var text = built;
    if (connector.isChannelCyr2LatEnabled(channel.index)) {
      text = Cyr2Lat.encode(text);
    }
    if (_refuseIfSlotUnconfirmed(connector)) return;
    connector.sendChannelMessage(channel, text);
  }

  void _ensureDateFormats(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final clock = context.read<AppSettingsService>().settings.clockFormat;
    final systemUses24 = MediaQuery.of(context).alwaysUse24HourFormat;
    final key = '$locale|${clock.index}|$systemUses24';
    if (key != _cachedFormatLocale) {
      _cachedFormatLocale = key;
      _hmFormat = switch (clock) {
        ClockFormat.twentyFourHour => DateFormat.Hm(locale),
        ClockFormat.twelveHour => DateFormat('h:mm a', locale),
        ClockFormat.system =>
          systemUses24 ? DateFormat.Hm(locale) : DateFormat.jm(locale),
      };
      _mdFormat = DateFormat.Md(locale);
    }
  }

  String _formatTime(BuildContext context, DateTime time) {
    _ensureDateFormats(context);
    // Time per the user's clock setting; the date is shown via day dividers.
    return _hmFormat.format(time);
  }

  Widget _buildMetaRow(
    BuildContext context,
    ChannelMessage message,
    bool isOutgoing,
  ) {
    final metaColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[400]
        : Colors.grey[600];
    final metaStyle = TextStyle(fontSize: 11, color: metaColor);
    final hops = message.hopCount ?? 0;
    final dot = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Text('·', style: metaStyle),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_formatTime(context, message.timestamp), style: metaStyle),
        if (!isOutgoing && hops > 0) ...[dot, _buildHopBadge(context, message)],
        if (isOutgoing && message.repeatCount > 0) ...[
          dot,
          Tooltip(
            message: context.l10n.channel_heardTooltip(message.repeatCount),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cell_tower, size: 12, color: metaColor),
                const SizedBox(width: 4),
                Text('${message.repeatCount}', style: metaStyle),
              ],
            ),
          ),
        ],
        // CoreScope observer count (#524), shown parallel to the radio-heard
        // count with a distinct icon, never merged into one number. Tap to
        // re-query on demand (the count only ever climbs).
        if (isOutgoing && (message.coreScopeObserverCount ?? 0) > 0) ...[
          dot,
          Tooltip(
            message: _coreScopeLabel(message),
            child: InkWell(
              onTap: message.onAirHash == null
                  ? null
                  : () => _refreshCoreScope(message),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                // Generous padding so the small badge is a reliable tap target.
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_outlined, size: 12, color: metaColor),
                    const SizedBox(width: 4),
                    Text('${message.coreScopeObserverCount}', style: metaStyle),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (isOutgoing) ...[
          const SizedBox(width: 6),
          Icon(
            message.status == ChannelMessageStatus.sent
                ? Icons.check
                : message.status == ChannelMessageStatus.pending
                ? Icons.schedule
                : Icons.error_outline,
            size: 14,
            color: message.status == ChannelMessageStatus.failed
                ? Colors.red
                : metaColor,
          ),
        ],
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Date header rendered above the first message of each calendar day.
  Widget _buildDayDivider(BuildContext context, DateTime time) {
    _ensureDateFormats(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysAgo = today
        .difference(DateTime(time.year, time.month, time.day))
        .inDays;
    final label = daysAgo == 0
        ? 'Today'
        : daysAgo == 1
        ? 'Yesterday'
        : _mdFormat.format(time);
    final color = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[400]
        : Colors.grey[700];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Divider(color: color?.withValues(alpha: 0.25))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          Expanded(child: Divider(color: color?.withValues(alpha: 0.25))),
        ],
      ),
    );
  }

  Widget _buildHopBadge(BuildContext context, ChannelMessage message) {
    // message.hopCount is already a hop count (path-len low 6 bits). It used to
    // be divided by the device width, which halved it at 2-byte width. (#309)
    final hops = message.hopCount ?? 0;
    final color = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey[400]
        : Colors.grey[600];
    return InkWell(
      onTap: () => _showMessagePathInfo(message),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.route, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              context.l10n.chat_hopsCount(hops),
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessagePathInfo(ChannelMessage message) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ChannelMessagePathScreen(message: message, channelMessage: true),
      ),
    );
  }

  String _coreScopeLabel(ChannelMessage message) {
    final observers = message.coreScopeObserverCount ?? 0;
    final observations = message.coreScopeObservationCount;
    return observations == null
        ? context.l10n.channel_coreScopeTooltip(observers)
        : context.l10n.channel_coreScopeCounts(observers, observations);
  }

  Future<void> _refreshCoreScope(ChannelMessage message) async {
    final hash = message.onAirHash;
    if (hash == null) return;
    final connector = context.read<MeshCoreConnector>();
    final l10n = context.l10n;
    final result = await connector.refreshCoreScopeCounts(
      message.channelIndex ?? _currentChannel.index,
      message.messageId,
      hash,
    );
    if (!mounted) return;
    final text = switch (result.status) {
      CoreScopeStatus.found => l10n.channel_coreScopeCounts(
        result.counts!.observers,
        result.counts!.observations,
      ),
      CoreScopeStatus.notFound => l10n.channel_coreScopeNotFound,
      CoreScopeStatus.unreachable => l10n.channel_coreScopeRefreshFailed,
    };
    _showCoreScopeBanner(text);
  }

  /// Top banner (out of the way of the composer), auto-dismissed after a few
  /// seconds. Used for the CoreScope refresh result (#524).
  void _showCoreScopeBanner(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        content: Text(message),
        leading: const Icon(Icons.cloud_outlined),
        actions: [
          TextButton(
            onPressed: messenger.hideCurrentMaterialBanner,
            child: Text(context.l10n.common_ok),
          ),
        ],
      ),
    );
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) messenger.hideCurrentMaterialBanner();
    });
  }

  void _retryChannelMessage(ChannelMessage message) {
    final connector = context.read<MeshCoreConnector>();
    if (_refuseIfSlotUnconfirmed(connector)) return;
    connector.sendChannelMessage(_currentChannel, message.text);
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_sendingAgain),
    );
  }

  void _showMessageActions(ChannelMessage message) {
    final translationService = context.read<TranslationService>();
    final canTranslateMessage =
        translationService.canTranslateIncoming(
          text: message.text,
          isCli: false,
          isOutgoing: message.isOutgoing,
        ) &&
        (message.translatedText?.trim().isEmpty ?? true);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.reply),
                title: Text(context.l10n.chat_reply),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _setReplyingTo(message);
                },
              ),
              if (message.pathBytes.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.alt_route),
                  title: Text(context.l10n.chat_replyWithRoute),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _sendQuickReply(
                      message,
                      withRoute: true,
                      withLocation: false,
                    );
                  },
                ),
              if (!message.isOutgoing)
                ListTile(
                  leading: const Icon(Icons.home_outlined),
                  title: Text(context.l10n.chat_replyWithLocation),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _sendQuickReply(
                      message,
                      withRoute: false,
                      withLocation: true,
                    );
                  },
                ),
              if (message.pathBytes.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.share_location),
                  title: Text(context.l10n.chat_replyWithRouteAndLocation),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _sendQuickReply(
                      message,
                      withRoute: true,
                      withLocation: true,
                    );
                  },
                ),
              if (PlatformInfo.isDesktop)
                ListTile(
                  leading: const Icon(Icons.route),
                  title: Text(context.l10n.chat_path),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showMessagePathInfo(message);
                  },
                ),
              // Offer resend on an outgoing channel message until a repeater
              // repeats it back (repeatCount > 0). The radio-ack checkmark
              // (status == sent) does NOT mean a repeat was heard, so gate on the
              // repeat-back, not status. Channel sends aren't auto-retried, so
              // this is the only recovery path. (#256, #555)
              if (message.isOutgoing && message.repeatCount == 0)
                ListTile(
                  leading: const Icon(Icons.refresh),
                  title: Text(context.l10n.message_sendAgain),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _retryChannelMessage(message);
                  },
                ),
              // CoreScope observer count refresh (#524), owner feature. A large,
              // reliable tap target vs the small inline badge.
              if (message.isOutgoing && message.onAirHash != null)
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: Text(context.l10n.channel_coreScopeRefresh),
                  subtitle: message.coreScopeObserverCount != null
                      ? Text(_coreScopeLabel(message))
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _refreshCoreScope(message);
                  },
                ),
              // Can't react to your own messages
              if (!message.isOutgoing)
                ListTile(
                  leading: const Icon(Icons.add_reaction_outlined),
                  title: Text(context.l10n.chat_addReaction),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showEmojiPicker(message);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.copy),
                title: Text(context.l10n.common_copy),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _copyMessageText(message.text);
                },
              ),
              if (canTranslateMessage)
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(context.l10n.translation_translateMessage),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    unawaited(
                      context.read<MeshCoreConnector>().translateChannelMessage(
                        _currentChannel.index,
                        message,
                        manualTranslation: true,
                      ),
                    );
                  },
                ),
              if (!message.isOutgoing)
                ListTile(
                  leading: const Icon(Icons.mark_chat_unread_outlined),
                  title: Text(context.l10n.chat_markAsUnread),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _markAsUnread(message);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(context.l10n.common_delete),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await _deleteMessage(message);
                },
              ),
              // Same sender contact actions the avatar tap offers (#468), so
              // long-press remains a superset of every gesture on the message.
              if (!message.isOutgoing) ...[
                const Divider(height: 1),
                ..._buildSenderContactEntries(sheetContext, message),
                ListTile(
                  leading: Icon(Icons.block, color: Colors.red.shade700),
                  title: Text(context.l10n.block_sender),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _blockChannelSender(message);
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.close),
                title: Text(context.l10n.common_cancel),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEmojiPicker(ChannelMessage message) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => EmojiPicker(
        onEmojiSelected: (emoji) {
          _sendReaction(message, emoji);
        },
      ),
    );
  }

  void _sendReaction(ChannelMessage message, String emoji) {
    final connector = context.read<MeshCoreConnector>();
    final emojiIndex = ReactionHelper.emojiToIndex(emoji);
    if (emojiIndex == null) return; // Unknown emoji, skip
    final timestampSecs = message.timestamp.millisecondsSinceEpoch ~/ 1000;
    final hash = ReactionHelper.computeReactionHash(
      timestampSecs,
      message.senderName,
      message.text,
    );
    final reactionText = ReactionHelper.encodeReaction(hash, emojiIndex);
    if (_refuseIfSlotUnconfirmed(connector)) return;
    connector.sendChannelMessage(_currentChannel, reactionText);
  }

  void _copyMessageText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_messageCopied),
    );
  }

  Future<void> _deleteMessage(ChannelMessage message) async {
    await context.read<MeshCoreConnector>().deleteChannelMessage(message);
    if (!mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.chat_messageDeleted),
    );
  }

  String _formatPathPrefixes(Uint8List pathBytes, int hashWidth) {
    final w = hashWidth < 1 ? 1 : hashWidth;
    final hops = <String>[];
    for (var i = 0; i < pathBytes.length; i += w) {
      final end = (i + w <= pathBytes.length) ? i + w : pathBytes.length;
      hops.add(
        pathBytes
            .sublist(i, end)
            .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
            .join(),
      );
    }
    return hops.join(',');
  }
}

class _SwipeReplyBubble extends StatefulWidget {
  final double maxSwipeOffset;
  final double replySwipeThreshold;
  final VoidCallback onReplyTriggered;
  final Widget Function({required bool isStart}) hintBuilder;
  final Widget child;

  const _SwipeReplyBubble({
    required this.maxSwipeOffset,
    required this.replySwipeThreshold,
    required this.onReplyTriggered,
    required this.hintBuilder,
    required this.child,
  });

  @override
  State<_SwipeReplyBubble> createState() => _SwipeReplyBubbleState();
}

class _SwipeReplyBubbleState extends State<_SwipeReplyBubble> {
  Offset? _swipeStartPosition;
  double _swipeOffset = 0;
  double _maxSwipeDistance = 0;
  int? _swipePointerId;
  bool _swipeLockedToHorizontal = false;

  void _handleSwipeStart(Offset position) {
    _swipeStartPosition = position;
    _maxSwipeDistance = 0;
    if (_swipeOffset != 0) {
      setState(() => _swipeOffset = 0);
    }
  }

  void _handleSwipePointerDown(PointerDownEvent event) {
    _swipePointerId = event.pointer;
    _swipeLockedToHorizontal = false;
    _handleSwipeStart(event.position);
  }

  void _handleSwipePointerMove(PointerMoveEvent event) {
    if (_swipePointerId != event.pointer || _swipeStartPosition == null) {
      return;
    }

    final dx = event.position.dx - _swipeStartPosition!.dx;

    const axisLockThreshold = 12.0;
    if (!_swipeLockedToHorizontal) {
      if (-dx < axisLockThreshold) {
        return;
      }
      _swipeLockedToHorizontal = true;
    }

    _handleSwipeUpdate(event.position);
  }

  void _handleSwipeUpdate(Offset position) {
    if (_swipeStartPosition == null) return;

    final dx = position.dx - _swipeStartPosition!.dx;
    if (dx >= 0) return;

    if (-dx < 6) return;

    if (-dx > _maxSwipeDistance) {
      _maxSwipeDistance = -dx;
    }

    final double clamped = dx.clamp(-widget.maxSwipeOffset, 0.0).toDouble();
    final adjusted = _applySwipeResistance(clamped, widget.maxSwipeOffset);
    if (adjusted != _swipeOffset) {
      setState(() => _swipeOffset = adjusted);
    }
  }

  void _handleSwipePointerUp(Offset position) {
    if (_swipeLockedToHorizontal && _swipeStartPosition != null) {
      final dx = position.dx - _swipeStartPosition!.dx;
      final peak = math.max(
        _maxSwipeDistance,
        (-dx).clamp(0.0, double.infinity),
      );
      if (peak >= widget.replySwipeThreshold) {
        widget.onReplyTriggered();
        HapticFeedback.selectionClick();
      }
    }
    _resetSwipe();
  }

  void _resetSwipe() {
    if (_swipeOffset != 0) {
      setState(() => _swipeOffset = 0);
    }
    _swipeStartPosition = null;
    _maxSwipeDistance = 0;
    _swipePointerId = null;
    _swipeLockedToHorizontal = false;
  }

  double _applySwipeResistance(double rawOffset, double maxOffset) {
    final abs = rawOffset.abs();
    if (abs <= 0) return 0;
    final norm = (abs / maxOffset).clamp(0.0, 1.0);
    const deadZone = 0.18;
    if (norm <= deadZone) {
      return rawOffset.sign * maxOffset * (norm * 0.08);
    }
    final t = ((norm - deadZone) / (1 - deadZone)).clamp(0.0, 1.0);
    final curved = t < 0.5
        ? 16 * math.pow(t, 5)
        : 1 - math.pow(-2 * t + 2, 5) / 2;
    const deadZoneEnd = 0.0144;
    return rawOffset.sign *
        maxOffset *
        (deadZoneEnd + curved * (1 - deadZoneEnd));
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _handleSwipePointerDown,
      onPointerMove: _handleSwipePointerMove,
      onPointerUp: (event) => _handleSwipePointerUp(event.position),
      onPointerCancel: (_) => _resetSwipe(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: _swipeOffset.abs() / widget.maxSwipeOffset,
                child: widget.hintBuilder(isStart: false),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              transform: Matrix4.translationValues(_swipeOffset, 0, 0),
              curve: Curves.easeOut,
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}
