import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/support_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

String topicLabel(AppLocalizations l, SupportTopic t) => switch (t) {
  SupportTopic.charging => l.topicCharging,
  SupportTopic.payment => l.topicPayment,
  SupportTopic.other => l.topicOther,
};

/// «5 мин», «2 ч», «вчера», then the date.
String ago(AppLocalizations l, DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inMinutes < 1) return l.agoNow;
  if (d.inHours < 1) return l.agoMinutes(d.inMinutes);
  if (d.inHours < 24) return l.agoHours(d.inHours);
  final yesterday = DateUtils.dateOnly(now).subtract(const Duration(days: 1));
  return DateUtils.dateOnly(t) == yesterday
      ? l.yesterday.toLowerCase()
      : DateFormat('dd.MM.yyyy').format(t);
}

/// «Обращения» (347:3818): search, tickets newest first, «Показать ещё».
class TicketList extends ConsumerWidget {
  const TicketList({required this.selected, super.key});

  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tickets = ref.watch(supportTicketsProvider);
    final page = tickets.valueOrNull;
    final Widget body;
    if (page == null && tickets.hasError) {
      body = ErrorView(
        message: AppFailure.from(tickets.error!).message(l),
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(supportTicketsProvider),
      );
    } else if (page == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (page.items.isEmpty) {
      body = ZeusEmptyState(
        icon: ZeusIcons.chat,
        title: l.ticketsEmpty,
        message: l.ticketsEmptyText,
      );
    } else {
      final now = almatyTime(DateTime.now());
      body = ListView(
        children: [
          for (final t in page.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TicketCard(
                ticket: t,
                now: now,
                selected: t.id == selected,
                onTap: () => context.go('${AdminSection.support.path}/${t.id}'),
              ),
            ),
          if (page.nextCursor != null)
            ZeusAdminButton(
              label: l.showMore,
              type: ZeusAdminButtonType.secondary,
              onPressed: () => _more(context, ref),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        TextField(
          key: const Key('ticketSearch'),
          onChanged: ref.read(supportFilterProvider.notifier).search,
          style: ZeusTextStyles.body,
          decoration: InputDecoration(
            hintText: l.searchTickets,
            hintStyle: ZeusTextStyles.body.copyWith(
              color: ZeusColors.textMuted,
            ),
            filled: true,
            fillColor: ZeusColors.surfaceInput,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 14, right: 8),
              child: ZeusIcon(
                ZeusIcons.search,
                size: 18,
                color: ZeusColors.textMuted,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  Future<void> _more(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    try {
      await ref.read(supportTicketsProvider.notifier).more();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
  }
}

/// «Ticket #1284» (347:3833): dark when selected; topic or «Закрыто» chip.
class TicketCard extends StatelessWidget {
  const TicketCard({
    required this.ticket,
    required this.now,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AdminTicket ticket;
  final DateTime now;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = ticket;
    final title = selected ? ZeusColors.surfaceCard : ZeusColors.textPrimary;
    final muted = selected ? ZeusColors.textMuted : ZeusColors.textSecondary;
    return Material(
      color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: selected
            ? BorderSide.none
            : const BorderSide(color: ZeusColors.borderDefault),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                spacing: 8,
                children: [
                  Text(
                    t.number,
                    style: ZeusTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected ? ZeusColors.brandCyan : muted,
                    ),
                  ),
                  if (t.closed)
                    ZeusStatusChip(
                      label: l.ticketClosed,
                      tone: ZeusStatusTone.offline,
                    )
                  else
                    ZeusStatusChip(
                      label: topicLabel(l, t.topic),
                      tone: ZeusStatusTone.charging,
                    ),
                  const Spacer(),
                  Text(
                    ago(l, t.activeAt, now),
                    style: ZeusTextStyles.caption.copyWith(color: muted),
                  ),
                ],
              ),
              Text(
                t.subject ?? l.ticketNoText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ZeusTextStyles.label.copyWith(color: title),
              ),
              Text(
                '${t.author} · ${roleLabel(l, t.role)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZeusTextStyles.caption.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
