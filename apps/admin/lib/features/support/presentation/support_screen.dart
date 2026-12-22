import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/support/domain/support.dart';
import 'package:zeus_admin/features/support/presentation/support_chat_controller.dart';
import 'package:zeus_admin/features/support/presentation/support_controller.dart';
import 'package:zeus_admin/features/support/presentation/widgets/chat_panel.dart';
import 'package:zeus_admin/features/support/presentation/widgets/ticket_details.dart';
import 'package:zeus_admin/features/support/presentation/widgets/ticket_list.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «07 Техподдержка» (347:3560): status chips, counters, then the tickets,
/// the open conversation and its details. [ticketId] — `/support/{id}`.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({this.ticketId, super.key});

  final String? ticketId;

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

/// Reads the list and the counters again every [supportPoll] while open.
class _SupportScreenState extends ConsumerState<SupportScreen> {
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(supportPoll, (_) {
      ref
        ..invalidate(supportTicketsProvider)
        ..invalidate(supportSummaryProvider);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ticketId = widget.ticketId;
    final summary = ref.watch(supportSummaryProvider).valueOrNull;
    return AdminPage(
      header: [
        _Toolbar(summary: summary),
        const SizedBox(height: 24),
        _Kpi(summary: summary),
        const SizedBox(height: 24),
      ],
      body: _Grid(ticketId: ticketId),
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.summary});

  final SupportSummary? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final selected = ref.watch(supportFilterProvider).status;
    final s = summary;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 12,
        children: [
          for (final (status, label, count) in [
            (null, l.tabAll, s == null ? 0 : s.open + s.closed),
            (TicketStatus.open, l.supportOpen, s?.open ?? 0),
            (TicketStatus.closed, l.supportClosed, s?.closed ?? 0),
          ])
            ZeusTabChip(
              label: label,
              count: count,
              selected: status == selected,
              onTap: () =>
                  ref.read(supportFilterProvider.notifier).showStatus(status),
            ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.summary});

  final SupportSummary? summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = summary;
    final rating = s?.rating;
    return TileGrid(
      tiles: [
        ZeusKpiTile(
          value: '${s?.open ?? '—'}',
          label: l.kpiSupportOpen,
          icon: ZeusIcons.messageQuestion,
        ),
        ZeusKpiTile(
          value: '${s?.closed ?? '—'}',
          label: l.kpiSupportClosed,
          icon: ZeusIcons.tickCircle,
        ),
        ZeusKpiTile(
          value: rating == null
              ? '—'
              : NumberFormat('0.0', l.localeName).format(rating),
          label: l.kpiSupportRating,
          icon: ZeusIcons.statusUp,
          trend: s == null
              ? null
              : rating == null
              ? l.kpiSupportNoRating
              : l.kpiSupportRated(s.rated),
        ),
      ],
    );
  }
}

/// Wide: list | chat | details. Narrower: the details in a dialog; a phone
/// shows the list or the chat.
class _Grid extends StatelessWidget {
  const _Grid({required this.ticketId});

  final String? ticketId;

  @override
  Widget build(BuildContext context) {
    final id = ticketId;
    final desktop = Adaptive.isDesktop(context);
    Widget card(Widget child, {double pad = 16}) => AdminCard(
      radius: 20,
      child: Padding(padding: EdgeInsets.all(pad), child: child),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 1200;
        final phone = box.maxWidth < 760;
        void details() => _details(context, id!);
        final list = card(TicketList(selected: id));
        final chat = AdminCard(
          radius: 20,
          child: id == null
              ? ZeusEmptyState(
                  icon: ZeusIcons.chat,
                  title: AppLocalizations.of(context).chatPick,
                  message: AppLocalizations.of(context).chatPickText,
                )
              : _Chat(
                  id: id,
                  onDetails: wide ? null : details,
                  onBack: phone
                      ? () => context.go(AdminSection.support.path)
                      : null,
                ),
        );
        final grid = phone
            ? (id == null ? list : chat)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  SizedBox(width: wide ? 420 : 340, child: list),
                  Expanded(child: chat),
                  if (wide && id != null)
                    SizedBox(
                      width: 360,
                      child: card(_Details(id: id), pad: 20),
                    ),
                ],
              );
        // Narrower than desktop the page scrolls: give the grid a height.
        return desktop ? grid : SizedBox(height: 680, child: grid);
      },
    );
  }

  Future<void> _details(BuildContext context, String id) => showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: ZeusColors.surfaceCard,
      child: SizedBox(
        width: 360,
        height: 560,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _Details(id: id),
        ),
      ),
    ),
  );
}

class _Chat extends ConsumerWidget {
  const _Chat({required this.id, this.onDetails, this.onBack});

  final String id;
  final VoidCallback? onDetails;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return switch (ref.watch(supportChatProvider(id))) {
      AsyncValue(valueOrNull: final chat?) => ChatPanel(
        chat: chat,
        onDetails: onDetails,
        onBack: onBack,
      ),
      AsyncError(:final error) => ErrorView(
        message: AppFailure.from(error).message(l),
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(supportChatProvider(id)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(supportChatProvider(id)).valueOrNull) {
        final chat? => TicketDetails(ticket: chat.ticket),
        null => const SizedBox.shrink(),
      };
}
