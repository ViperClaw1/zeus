import 'package:flutter/material.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

const _flex = [34, 24, 20, 20];

/// Narrower than this the rows become cards.
const tariffsTableMinWidth = 720.0;

Widget _cells(Widget check, List<Widget> cells, Widget action) => Row(
  children: [
    SizedBox(width: 40, child: check),
    for (final (i, cell) in cells.indexed)
      Expanded(
        flex: _flex[i],
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Align(alignment: Alignment.centerLeft, child: cell),
        ),
      ),
    SizedBox(width: 48, child: action),
  ],
);

Widget _check({required bool? value, required ValueChanged<bool> onChanged}) =>
    Checkbox(
      value: value,
      tristate: value == null,
      activeColor: ZeusColors.textPrimary,
      onChanged: (v) => onChanged(v ?? false),
    );

/// Grey header with «выбрать все»; on cards only the checkbox and its label.
class TariffsHeadRow extends StatelessWidget {
  const TariffsHeadRow({
    required this.all,
    required this.some,
    required this.onAll,
    required this.columns,
    super.key,
  });

  final bool all;
  final bool some;
  final ValueChanged<bool> onAll;
  final bool columns;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Text head(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.caption.copyWith(
        fontWeight: FontWeight.w500,
        color: ZeusColors.textSecondary,
      ),
    );
    final check = Tooltip(
      message: l.selectAll,
      child: _check(
        value: all ? true : (some ? null : false),
        onChanged: onAll,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(12),
      ),
      child: columns
          ? _cells(check, [
              head(l.colStation),
              head(l.colOwner),
              head(l.colTariff),
              head(l.colIdleFee),
            ], const SizedBox())
          : Row(children: [check, head(l.selectAll)]),
    );
  }
}

class TariffRow extends StatelessWidget {
  const TariffRow({
    required this.station,
    required this.asCard,
    required this.picked,
    required this.onPick,
    required this.onHistory,
    super.key,
  });

  final AdminStation station;
  final bool asCard;
  final bool picked;
  final ValueChanged<bool> onPick;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    Text plain(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.body,
    );
    final name = Text(
      '${s.number} · ${s.name}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.label,
    );
    final owner = plain(
      s.partnerId == null ? 'ZEUS' : s.partnerName ?? l.ownerPartner,
    );
    final price = plain(
      l.tariffPerKwh(formatTenge(s.pricePerKwh, withTiyn: true)),
    );
    final idle = plain(
      s.idleFee
          ? l.idlePerMinute(formatTenge(s.idleFeePerMinute, withTiyn: true))
          : '—',
    );
    final history = ZeusAdminIconButton(
      icon: ZeusIcons.clock,
      tooltip: l.priceHistory,
      onPressed: onHistory,
    );
    final check = _check(value: picked, onChanged: onPick);
    if (asCard) {
      return RowCard(
        title: Row(
          children: [
            check,
            Expanded(child: name),
          ],
        ),
        onTap: () => onPick(!picked),
        lines: [
          (l.colOwner, owner),
          (l.colTariff, price),
          (l.colIdleFee, idle),
        ],
        actions: [history],
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => onPick(!picked),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
          ),
          child: _cells(check, [name, owner, price, idle], history),
        ),
      ),
    );
  }
}
