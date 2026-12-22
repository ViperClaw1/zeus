import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/file_picker.dart';
import 'package:zeus_admin/app/widgets/user_badges.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/support_chat_controller.dart';
import 'package:zeus_admin/features/support/presentation/widgets/chat_bubble.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Чат» (347:3883): who wrote, the messages, the answer field. [onDetails] —
/// a narrow window, where the details open in a dialog; [onBack] — a phone.
class ChatPanel extends ConsumerWidget {
  const ChatPanel({required this.chat, this.onDetails, this.onBack, super.key});

  final AdminChat chat;
  final VoidCallback? onDetails;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = chat.ticket;
    final notifier = ref.read(supportChatProvider(t.id).notifier);
    // Newest first, reversed: the list starts at the bottom.
    final shown = chat.messages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(ticket: t, onDetails: onDetails, onBack: onBack),
        const Divider(height: 1, color: ZeusColors.borderDefault),
        Expanded(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            itemCount: shown.length + (chat.typing ? 1 : 0),
            itemBuilder: (context, i) {
              if (chat.typing && i == 0) return TypingLine(name: t.author);
              final at = chat.typing ? i - 1 : i;
              final m = shown[at];
              final older = at + 1 < shown.length ? shown[at + 1] : null;
              final newDay =
                  older == null ||
                  !DateUtils.isSameDay(older.createdAt, m.createdAt);
              return Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Column(
                  spacing: 14,
                  children: [
                    if (newDay) DayLabel(m.createdAt),
                    if (m.author == MessageAuthor.system)
                      SystemLine(m)
                    else
                      ChatBubble(
                        message: m,
                        ticketId: t.id,
                        onRetry: () => notifier.retry(m.clientId!),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const Divider(height: 1, color: ZeusColors.borderDefault),
        if (t.closed)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l.ticketClosedAt(hhmm(t.closedAt ?? t.activeAt)),
              textAlign: TextAlign.center,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          )
        else
          _Composer(ticketId: t.id),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.ticket, this.onDetails, this.onBack});

  final AdminTicket ticket;
  final VoidCallback? onDetails;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = ticket;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        spacing: 12,
        children: [
          if (onBack case final back?)
            ZeusAdminIconButton(
              icon: ZeusIcons.arrowLeft,
              tooltip: l.back,
              onPressed: back,
            ),
          UserAvatar(name: t.name, role: t.role, size: 42),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t.author} · ${t.number}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZeusTextStyles.heading3,
                ),
                Text(
                  '${roleLabel(l, t.role)} · ${formatPhone(t.phone)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onDetails case final details?)
            ZeusAdminIconButton(
              icon: ZeusIcons.more,
              tooltip: l.ticketDetailsTooltip,
              onPressed: details,
            ),
        ],
      ),
    );
  }
}

/// «Composer» (347:3952): photo, text, send.
class _Composer extends ConsumerStatefulWidget {
  const _Composer({required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  SupportChatController get _chat =>
      ref.read(supportChatProvider(widget.ticketId).notifier);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    _chat.send(text: text);
    _focus.requestFocus();
  }

  Future<void> _photo() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    try {
      final photo = await ref.read(photoPickerProvider)();
      if (photo != null) await _chat.send(photo: photo);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        spacing: 10,
        children: [
          ZeusAdminIconButton(
            icon: ZeusIcons.paperclip,
            tooltip: l.attachPhoto,
            onPressed: _photo,
          ),
          Expanded(
            child: TextField(
              key: const Key('reply'),
              controller: _text,
              focusNode: _focus,
              minLines: 1,
              maxLines: 5,
              maxLength: 4000,
              // Enter sends; long text wraps (Shift+Enter is not needed in a chat).
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              onChanged: (_) => _chat.typing(),
              style: ZeusTextStyles.body,
              decoration: InputDecoration(
                hintText: l.replyHint,
                hintStyle: ZeusTextStyles.body.copyWith(
                  color: ZeusColors.textMuted,
                ),
                counterText: '',
                filled: true,
                fillColor: ZeusColors.surfaceInput,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Material(
            color: ZeusColors.textPrimary,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: const Key('send'),
              onTap: _send,
              borderRadius: BorderRadius.circular(12),
              child: Tooltip(
                message: l.send,
                child: const Padding(
                  padding: EdgeInsets.all(9),
                  child: ZeusIcon(
                    ZeusIcons.send2,
                    color: ZeusColors.surfaceCard,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the author's card in «Пользователи».
void openUser(BuildContext context, AdminTicket t) =>
    context.go('${AdminSection.users.path}/${t.userId}');
