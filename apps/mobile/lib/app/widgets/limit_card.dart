import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Presets (charging-session.md): 1 000 / 2 000 / 5 000 ₸ in tiyn,
/// 10 / 20 / 40 kWh in Wh.
const moneyPresets = [100000, 200000, 500000];
const energyPresets = [10000, 20000, 40000];

const _accent = Color(0xFF0080FF);
const _hint = Color(0xFF64748B);

/// «Лимит зарядки» card (217:5443): the ₸ / kWh switch (248:993), the value,
/// «≈» at the station tariff, presets and a custom value.
class LimitCard extends StatefulWidget {
  const LimitCard({
    required this.limit,
    required this.pricePerKwh,
    required this.onChanged,
    super.key,
  });

  final ChargeLimit limit;
  final int pricePerKwh;
  final ValueChanged<ChargeLimit> onChanged;

  @override
  State<LimitCard> createState() => _LimitCardState();
}

class _LimitCardState extends State<LimitCard> {
  final _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  bool get _money => widget.limit.unit == LimitUnit.money;

  void _unit(LimitUnit unit) {
    if (unit == widget.limit.unit) return;
    _custom.clear();
    final presets = unit == LimitUnit.money ? moneyPresets : energyPresets;
    widget.onChanged((unit: unit, value: presets.first));
  }

  void _preset(int value) {
    _custom.clear();
    widget.onChanged((unit: widget.limit.unit, value: value));
  }

  /// Whole ₸ or whole kWh typed → tiyn or Wh.
  void _typed(String text) => widget.onChanged((
    unit: widget.limit.unit,
    value: (int.tryParse(text) ?? 0) * (_money ? 100 : 1000),
  ));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final l = widget.limit;
    final presets = _money ? moneyPresets : energyPresets;
    String show(ChargeLimit x) => x.unit == LimitUnit.money
        ? formatTenge(x.value)
        : l10n.kwhValue(x.value ~/ 1000);
    final approx = _money
        ? l10n.kwhValue(whFor(l.value, widget.pricePerKwh) ~/ 1000)
        : formatTenge(holdFor(l, widget.pricePerKwh), withTiyn: true);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.limitTitle,
                  style: ZeusTextStyles.body.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                show(l),
                style: ZeusTextStyles.heading2.copyWith(
                  fontSize: 18,
                  color: _accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.limitApprox(
              approx,
              formatTenge(widget.pricePerKwh, withTiyn: true),
            ),
            style: ZeusTextStyles.caption.copyWith(fontSize: 11, color: _hint),
          ),
          const SizedBox(height: 14),
          _Segments(
            labels: [l10n.unitTenge, l10n.unitKwh],
            selected: _money ? 0 : 1,
            onTap: (i) => _unit(LimitUnit.values[i]),
          ),
          const SizedBox(height: 10),
          _Segments(
            labels: [
              for (final p in presets) show((unit: l.unit, value: p)),
            ],
            selected: _custom.text.isEmpty ? presets.indexOf(l.value) : -1,
            onTap: (i) => _preset(presets[i]),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _custom,
            onChanged: _typed,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              hintText: _money ? l10n.limitCustomMoney : l10n.limitCustomEnergy,
            ),
          ),
        ],
      ),
    );
  }
}

/// Segmented switch «80 / 90 / 100%» (248:993): #F0F1F1 track, the picked
/// segment dark with white text. [selected] −1 — none.
class _Segments extends StatelessWidget {
  const _Segments({
    required this.labels,
    required this.selected,
    required this.onTap,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: const Color(0xFFF0F1F1),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Container(
                  alignment: Alignment.center,
                  decoration: i == selected
                      ? BoxDecoration(
                          color: ZeusColors.textPrimary,
                          borderRadius: BorderRadius.circular(9),
                        )
                      : null,
                  child: Text(
                    labels[i],
                    style: ZeusTextStyles.caption.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: i == selected ? ZeusColors.surfaceCard : _hint,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
