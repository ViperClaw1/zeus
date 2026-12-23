import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/price_dialog.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/tariff_rows.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Тарифы» of the settings (08.2, the per-station model of admin-panel.md):
/// every station with its price and idle fee; ticked ones get one new price.
/// [onHistory] opens the station's price changes in the journal.
class TariffsCard extends ConsumerStatefulWidget {
  const TariffsCard({required this.onHistory, super.key});

  final void Function(AdminStation station) onHistory;

  @override
  ConsumerState<TariffsCard> createState() => _TariffsCardState();
}

class _TariffsCardState extends ConsumerState<TariffsCard> {
  Set<String> _picked = {};

  Future<void> _change(List<AdminStation> all) async {
    await PriceDialog.show(context, [
      for (final s in all)
        if (_picked.contains(s.id)) s,
    ]);
    if (mounted) setState(() => _picked = {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdminCard(
      child: Padding(
        padding: Adaptive.isPhone(context)
            ? const EdgeInsets.all(16)
            : const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: switch (ref.watch(stationsProvider)) {
          AsyncError(:final error) => ErrorView(
            message: AppFailure.from(error).message(l),
            retryLabel: l.retry,
            onRetry: () => ref.invalidate(stationsProvider),
          ),
          AsyncValue(valueOrNull: final all?) => _body(l, all),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _body(AppLocalizations l, List<AdminStation> all) {
    final desktop = Adaptive.isDesktop(context);
    // A station gone after a reload is not ticked any more.
    final picked = _picked.where((id) => all.any((s) => s.id == id)).toSet();
    final header = Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.tariffsTitle, style: ZeusTextStyles.heading3),
            Text(
              l.tariffsText,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ],
        ),
        ZeusAdminButton(
          label: l.changePrice(picked.length),
          icon: ZeusIcons.tariff,
          onPressed: picked.isEmpty ? null : () => _change(all),
        ),
      ],
    );
    if (all.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          ZeusEmptyState(
            icon: ZeusIcons.flash,
            title: l.tariffsEmpty,
            message: l.tariffsText,
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final cards = box.maxWidth < tariffsTableMinWidth;
        void tick(String id, {required bool on}) => setState(
          () => _picked = on ? {..._picked, id} : ({..._picked}..remove(id)),
        );
        final rows = ListView(
          shrinkWrap: !desktop,
          physics: desktop ? null : const NeverScrollableScrollPhysics(),
          children: [
            for (final s in all)
              TariffRow(
                station: s,
                asCard: cards,
                picked: picked.contains(s.id),
                onPick: (on) => tick(s.id, on: on),
                onHistory: () => widget.onHistory(s),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            header,
            TariffsHeadRow(
              all: picked.length == all.length,
              some: picked.isNotEmpty,
              onAll: (on) => setState(
                () => _picked = on ? {for (final s in all) s.id} : {},
              ),
              columns: !cards,
            ),
            if (desktop) Expanded(child: rows) else rows,
          ],
        );
      },
    );
  }
}
