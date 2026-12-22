import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/support_chat_controller.dart';
import 'package:zeus_admin/features/support/presentation/widgets/chat_bubble.dart';
import 'package:zeus_admin/features/support/presentation/widgets/chat_panel.dart';
import 'package:zeus_admin/features/support/presentation/widgets/ticket_list.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

String _when(DateTime t) => DateFormat('dd.MM.yyyy, HH:mm').format(t);

/// «Детали обращения» (347:3975): the ticket, its author, «Закрыть обращение».
class TicketDetails extends ConsumerWidget {
  const TicketDetails({required this.ticket, super.key});

  final AdminTicket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = ticket;
    final session = t.sessionId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.ticketDetails, style: ZeusTextStyles.heading3),
        Text(
          l.ticketCreated(t.number, hhmm(t.createdAt)),
          style: ZeusTextStyles.caption.copyWith(
            color: ZeusColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.detailStatus,
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ),
              Text(
                t.closed ? l.ticketClosed : l.ticketOpen,
                style: ZeusTextStyles.bodyMedium.copyWith(
                  color: t.closed
                      ? ZeusColors.textSecondary
                      : ZeusColors.statusError,
                ),
              ),
            ],
          ),
        ),
        ValueLine(l.detailTopic, topicLabel(l, t.topic)),
        if (session != null)
          ValueLine(l.detailSession, '#${session.substring(0, 6)}'),
        ValueLine(l.detailLast, _when(t.activeAt)),
        ValueLine(
          l.detailRating,
          t.rating == null ? l.detailNoRating : '${t.rating} / 5',
        ),
        const Divider(height: 24, color: ZeusColors.borderDefault),
        Text(l.detailAuthor, style: ZeusTextStyles.label),
        ValueLine(l.colRole, roleLabel(l, t.role)),
        ValueLine(l.colPhone, formatPhone(t.phone)),
        const Spacer(),
        ZeusAdminButton(
          label: l.openUserCard,
          icon: ZeusIcons.user,
          type: ZeusAdminButtonType.secondary,
          onPressed: () => openUser(context, t),
        ),
        if (!t.closed) ...[
          const SizedBox(height: 12),
          ZeusAdminButton(
            label: l.closeTicket,
            icon: ZeusIcons.tickCircle,
            onPressed: () => _close(context, ref),
          ),
        ],
      ],
    );
  }

  Future<void> _close(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.tickCircle,
      title: l.closeTicketTitle(ticket.number),
      message: l.closeTicketText,
      confirmLabel: l.closeTicket,
      cancelLabel: l.cancel,
    );
    if (!ok) return;
    try {
      await ref.read(supportChatProvider(ticket.id).notifier).close();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
  }
}
