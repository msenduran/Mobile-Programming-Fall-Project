import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/chat/chat_repository.dart';
import '../../../domain/models/message.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/format.dart';
import '../../core/empty_state.dart';
import '../../core/session_view_model.dart';
import '../view_models/chat_view_model.dart';

/// The Chat tab on the home screen: the members of the house write to each
/// other. New messages show up at once, also the ones sent on other phones.
class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final houseId = session.house!.id;
    final memberId = session.currentMember!.id;

    return ChangeNotifierProvider(
      // Another house or member makes a new ViewModel thanks to the key.
      key: ValueKey('$houseId/$memberId'),
      create: (context) => ChatViewModel(
        context.read<ChatRepository>(),
        houseId: houseId,
        memberId: memberId,
      ),
      child: const _ChatView(),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<ChatViewModel>();
    final session = context.watch<SessionViewModel>();

    final Widget body;
    if (viewModel.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (viewModel.hasError) {
      body = EmptyState(
        icon: Icons.cloud_off,
        title: l10n.chatLoadErrorTitle,
        message: l10n.chatLoadErrorMessage,
      );
    } else if (viewModel.messages.isEmpty) {
      body = EmptyState(
        icon: Icons.chat_bubble_outline,
        title: l10n.chatEmptyTitle,
        message: l10n.chatEmptyMessage,
      );
    } else {
      final messages = viewModel.messages;
      body = ListView.builder(
        // A reversed list starts at the bottom, so the newest message is
        // always in view, like in every messaging app.
        reverse: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: messages.length,
        itemBuilder: (context, index) {
          final message = messages[messages.length - 1 - index];
          return MessageBubble(
            message: message,
            mine: viewModel.isMine(message),
            senderName: session.memberName(message.memberId),
          );
        },
      );
    }

    return Column(
      children: [
        Expanded(child: body),
        const Divider(height: 1),
        MessageComposer(onSend: viewModel.send),
      ],
    );
  }
}

/// One message: on the right in the primary colour if [mine], otherwise on
/// the left with the sender's name. The time is under the text.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.senderName,
  });

  final Message message;
  final bool mine;
  final String senderName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final background = mine
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;
    final foreground = mine ? colors.onPrimaryContainer : colors.onSurface;
    const round = Radius.circular(16);
    const corner = Radius.circular(4);

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          decoration: BoxDecoration(
            color: background,
            // The pointed corner is on the sender's side.
            borderRadius: BorderRadius.only(
              topLeft: round,
              topRight: round,
              bottomLeft: mine ? round : corner,
              bottomRight: mine ? corner : round,
            ),
          ),
          // As wide as the longest line, so the time can sit on the right.
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!mine)
                  Text(
                    senderName,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                Text(
                  message.text,
                  style: theme.textTheme.bodyLarge?.copyWith(color: foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  formatMessageTime(message.sentAt, locale),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The text field and send button under the messages.
///
/// The typed text is short-lived UI state, so it stays in this widget's
/// State instead of the ViewModel.
class MessageComposer extends StatefulWidget {
  const MessageComposer({super.key, required this.onSend});

  final Future<void> Function(String text) onSend;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  final _controller = TextEditingController();

  bool get _canSend => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    // Redraw so the send button is enabled only when there is some text.
    _controller.addListener(() => setState(() {}));
  }

  Future<void> _send() async {
    if (!_canSend) return;
    final text = _controller.text;
    // Cleared before sending, so tapping twice doesn't send it twice.
    _controller.clear();
    await widget.onSend(text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.send,
              inputFormatters: [
                LengthLimitingTextInputFormatter(Message.maxTextLength),
              ],
              decoration: InputDecoration(
                hintText: l10n.chatInputHint,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              // Giving this keeps the keyboard open after sending.
              onEditingComplete: _send,
            ),
          ),
          IconButton(
            tooltip: l10n.chatSendTooltip,
            icon: const Icon(Icons.send),
            color: Theme.of(context).colorScheme.primary,
            onPressed: _canSend ? _send : null,
          ),
        ],
      ),
    );
  }
}
