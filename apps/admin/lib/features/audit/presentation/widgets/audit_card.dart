import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';
import 'package:zeus_admin/features/audit/presentation/audit_controller.dart';
import 'package:zeus_admin/features/audit/presentation/widgets/audit_row.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Журнал действий»: group chips, days, «кто» / «что» chips, the records
/// newest first by 50 with «Показать ещё».
class AuditCard extends ConsumerWidget {
  const AuditCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final desktop = Adaptive.isDesktop(context);
    final list = switch (ref.watch(auditProvider)) {
      AsyncError(:final error) => ErrorView(
        message: AppFailure.from(error).message(l),
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(auditProvider),
      ),
      AsyncValue(valueOrNull: final page?) when page.items.isEmpty =>
        ZeusEmptyState(
          icon: ZeusIcons.search,
          title: l.auditEmpty,
          message: l.auditEmptyText,
        ),
      AsyncValue(valueOrNull: final page?) => _List(page: page),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AdminCard(
      child: Padding(
        padding: Adaptive.isPhone(context)
            ? const EdgeInsets.all(16)
            : const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const _Filters(),
            if (desktop) Expanded(child: list) else list,
          ],
        ),
      ),
    );
  }
}

class _Filters extends ConsumerWidget {
  const _Filters();

  Future<void> _days(BuildContext context, WidgetRef ref) async {
    final now = almatyTime(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      // The network opened in 2026: nothing was logged before.
      firstDate: DateTime(2026),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (range == null || !context.mounted) return;
    final f = ref.read(auditFilterProvider.notifier);
    f.state = f.state.withDays(range.start, range.end);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(auditFilterProvider);
    final notifier = ref.read(auditFilterProvider.notifier);
    void set(AuditFilter f) => notifier.state = f;
    final day = DateFormat('dd.MM.yyyy');
    final (from, to) = (filter.from, filter.to);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final group in [null, ...auditGroups])
                ZeusTabChip(
                  label: group == null ? l.tabAll : l.auditGroup(group),
                  selected: filter.group == group,
                  onTap: () => set(filter.withGroup(group)),
                ),
            ],
          ),
        ),
        ZeusAdminButton(
          label: from == null || to == null
              ? l.auditAllDays
              : '${day.format(from)} – ${day.format(to)}',
          icon: ZeusIcons.calendar,
          type: ZeusAdminButtonType.secondary,
          onPressed: () => _days(context, ref),
        ),
        if (from != null) _Clear(onTap: () => set(filter.withDays(null, null))),
        if (filter.actorId != null)
          InputChip(
            label: Text('${l.colWho}: ${filter.actorName ?? l.auditDeleted}'),
            onDeleted: () => set(filter.withActor(null, null)),
            deleteButtonTooltipMessage: l.clearFilter,
          ),
        if (filter.entityId != null)
          InputChip(
            label: Text('${l.colWhat}: ${filter.entityName ?? l.auditDeleted}'),
            onDeleted: () => set(filter.withEntity(null, null)),
            deleteButtonTooltipMessage: l.clearFilter,
          ),
      ],
    );
  }
}

class _Clear extends StatelessWidget {
  const _Clear({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ZeusAdminIconButton(
    icon: ZeusIcons.closeCircle,
    tooltip: AppLocalizations.of(context).clearFilter,
    onPressed: onTap,
  );
}

class _List extends ConsumerWidget {
  const _List({required this.page});

  final AuditPage page;

  Future<void> _more(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    try {
      await ref.read(auditProvider.notifier).more();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final desktop = Adaptive.isDesktop(context);
    final notifier = ref.read(auditFilterProvider.notifier);
    return LayoutBuilder(
      builder: (context, box) {
        final cards = box.maxWidth < auditTableMinWidth;
        final rows = ListView(
          shrinkWrap: !desktop,
          physics: desktop ? null : const NeverScrollableScrollPhysics(),
          children: [
            for (final e in page.items)
              AuditRow(
                entry: e,
                asCard: cards,
                onActor: () => notifier.state = notifier.state.withActor(
                  e.actorId,
                  e.actorName,
                ),
                onEntity: () => notifier.state = notifier.state.withEntity(
                  e.entityId,
                  e.entityName,
                ),
              ),
            if (page.next != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: ZeusAdminButton(
                    label: l.showMore,
                    type: ZeusAdminButtonType.secondary,
                    onPressed: () => _more(context, ref),
                  ),
                ),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!cards) const AuditHeadRow(),
            if (desktop) Expanded(child: rows) else rows,
          ],
        );
      },
    );
  }
}
