import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/support/domain/support.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/chat_cards.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/message_actions.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/message_bubble.dart';
import 'package:zeus_mobile/features/support/presentation/widgets/rating_cards.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// What the conversation offers besides messages.
class ThreadActions {
  const ThreadActions({
    required this.onTopic,
    required this.onRetry,
    required this.onCancelQueue,
    required this.onRate,
    required this.onEdit,
    required this.onDelete,
  });

  final void Function(SupportTopic topic, String label) onTopic;
  final void Function(String clientId) onRetry;
  final VoidCallback onCancelQueue;
  final Future<void> Function(int rating) onRate;

  /// The icons of an own message after a long press.
  final void Function(SupportMessage message) onEdit;
  final void Function(SupportMessage message) onDelete;
}

/// «Переписка»: the greeting, then messages by day; the state card at the
/// end — topics (01), queue (03), rating (09) or thanks (10). Starts at the
/// bottom: a reversed list, built from the newest.
class ChatThread extends StatefulWidget {
  const ChatThread({required this.chat, required this.actions, super.key});

  final SupportChat chat;
  final ThreadActions actions;

  @override
  State<ChatThread> createState() => _ChatThreadState();
}

class _ChatThreadState extends State<ChatThread> {
  /// The own message with the icons on: one at a time.
  String? _held;

  SupportChat get chat => widget.chat;
  ThreadActions get actions => widget.actions;

  void _hold(String? id) => setState(() => _held = id);

  Widget _bubble(SupportMessage m) {
    final can = _canChange(m);
    void act(void Function(SupportMessage) action) {
      _hold(null);
      action(m);
    }

    return MessageBubble(
      message: m,
      ticketId: chat.ticket?.id,
      onHold: can ? () => _hold(m.id) : null,
      actions: can && _held == m.id
          ? MessageActions(
              onEdit: m.text != null && !m.hasPhoto
                  ? () => act(actions.onEdit)
                  : null,
              onDelete: () => act(actions.onDelete),
              onDismiss: () => _hold(null),
            )
          : null,
    );
  }

  /// Own, on the server, not deleted, and the ticket still open.
  bool _canChange(SupportMessage m) =>
      m.author == MessageAuthor.user &&
      m.delivery == Delivery.sent &&
      !m.deleted &&
      !(chat.ticket?.closed ?? true);

  /// Bottom first (the list is reversed).
  List<Widget> _tail(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ticket = chat.ticket;
    final answered = chat.messages.any(
      (m) => m.author == MessageAuthor.operator,
    );
    Text caption(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: ZeusTextStyles.captionSmall.copyWith(
        color: ZeusColors.textSecondary,
      ),
    );
    return [
      if (chat.offline) caption(l10n.supportSaved),
      if (ticket == null) ...[
        TopicsCard(onTopic: actions.onTopic),
        caption(l10n.supportAroundClock),
      ] else if (chat.queued)
        QueueCard(onCancel: actions.onCancelQueue)
      else if (ticket.closed) ...[
        if (ticket.rating != null)
          RatedCard(rating: ticket.rating!)
        else if (answered)
          RatingCard(onRate: actions.onRate),
        caption(l10n.supportClosed(hhmm(ticket.closedAt ?? DateTime.now()))),
      ],
      if (chat.typing) const TypingIndicator(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // «Диалог завершён» comes from the ticket: the system message may be late.
    final ms = chat.messages
        .where((m) => m.author != MessageAuthor.system)
        .toList();
    final items = <Widget>[
      ..._tail(context),
      for (var i = 0; i < ms.length; i++) ...[
        if (ms[i].delivery == Delivery.failed && !ms[i].offline)
          SendFailed(onRetry: () => actions.onRetry(ms[i].clientId!)),
        _bubble(ms[i]),
        if (i < ms.length - 1 &&
            !DateUtils.isSameDay(ms[i].createdAt, ms[i + 1].createdAt))
          DayLabel(ms[i].createdAt),
      ],
      MessageBubble(
        message: SupportMessage(
          id: 'greeting',
          author: MessageAuthor.operator,
          text: l10n.supportGreeting,
          createdAt: ms.isEmpty ? DateTime.now() : ms.last.createdAt,
        ),
        ticketId: null,
      ),
      DayLabel(ms.isEmpty ? DateTime.now() : ms.last.createdAt),
    ];
    return ListView.separated(
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, i) => items[i],
    );
  }
}
