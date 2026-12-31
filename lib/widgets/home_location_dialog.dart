import 'package:flutter/material.dart';

import '../helpers/channel_reply_text.dart';
import '../helpers/utf8_length_limiter.dart';
import '../l10n/l10n.dart';

/// Edits the app-wide home location (#1488). Returns the trimmed text, or null
/// when cancelled. [message] explains why it was opened, and [confirmLabel]
/// replaces Save (the chat screen uses "Save and send").
Future<String?> showHomeLocationDialog(
  BuildContext context, {
  required String initial,
  String? message,
  String? confirmLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _HomeLocationDialog(
      initial: initial,
      message: message,
      confirmLabel: confirmLabel,
    ),
  );
}

class _HomeLocationDialog extends StatefulWidget {
  const _HomeLocationDialog({
    required this.initial,
    this.message,
    this.confirmLabel,
  });

  final String initial;
  final String? message;
  final String? confirmLabel;

  @override
  State<_HomeLocationDialog> createState() => _HomeLocationDialogState();
}

class _HomeLocationDialogState extends State<_HomeLocationDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Save and send needs something to send; Save may clear the location.
  bool get _canSubmit =>
      widget.confirmLabel == null || _controller.text.trim().isNotEmpty;

  void _submit() {
    if (_canSubmit) Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.appSettings_homeLocation),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.appSettings_homeLocationHint,
            ),
            inputFormatters: const [
              Utf8LengthLimitingTextInputFormatter(homeLocationMaxBytes),
            ],
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => TextButton(
            onPressed: _canSubmit ? _submit : null,
            child: Text(widget.confirmLabel ?? l10n.common_save),
          ),
        ),
      ],
    );
  }
}
