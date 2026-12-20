import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_file.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Новый отчёт» (496:23935): a period and a station → Excel → the share
/// sheet. The file is built at once and not kept, so there is no list of
/// ready ones; one type and format (spec partner-mode).
class PartnerReportScreen extends ConsumerStatefulWidget {
  const PartnerReportScreen({super.key});

  @override
  ConsumerState<PartnerReportScreen> createState() =>
      _PartnerReportScreenState();
}

class _PartnerReportScreenState extends ConsumerState<PartnerReportScreen> {
  /// The API takes no more, both days included.
  static const _maxDays = 366;

  late final DateTime _today;
  late DateTimeRange _range;
  String? _stationId;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _today = DateUtils.dateOnly(almatyTime(DateTime.now()));
    _range = DateTimeRange(
      start: DateTime(_today.year, _today.month),
      end: DateTime(_today.year, _today.month, _today.day),
    );
  }

  bool get _tooLong =>
      DateTime.utc(_range.end.year, _range.end.month, _range.end.day)
          .difference(
            DateTime.utc(
              _range.start.year,
              _range.start.month,
              _range.start.day,
            ),
          )
          .inDays >=
      _maxDays;

  Future<void> _pick() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      // The network opened in 2026: nothing to count before.
      firstDate: DateTime(2026),
      lastDate: DateTime(_today.year, _today.month, _today.day),
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  Future<void> _build(BuildContext button) async {
    setState(() => _busy = true);
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    await shareFile(
      button,
      ref,
      load: () => ref
          .read(partnerRepositoryProvider)
          .report(from: _range.start, to: _range.end, stationId: _stationId),
      name: 'zeus-${day(_range.start)}-${day(_range.end)}.xlsx',
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stations =
        ref.watch(partnerStationsProvider).valueOrNull ??
        const <PartnerStation>[];
    return PartnerPage(
      title: l10n.partnerReport,
      back: true,
      children: [
        PartnerCard(
          children: [
            _label(l10n.partnerTabStations),
            _Field(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  key: const Key('reportStation'),
                  value: _stationId,
                  isExpanded: true,
                  style: ZeusTextStyles.bodyMedium.copyWith(
                    color: ZeusColors.textPrimary,
                  ),
                  icon: const ZeusIcon(ZeusIcons.arrowDown, size: 16),
                  items: [
                    DropdownMenuItem(
                      child: Text(l10n.partnerReportAllStations),
                    ),
                    for (final s in stations)
                      DropdownMenuItem(value: s.id, child: Text(s.number)),
                  ],
                  onChanged: (id) => setState(() => _stationId = id),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _label(l10n.partnerReportPeriod),
            _Field(
              onTap: _pick,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.date(_range.start)} — ${l10n.date(_range.end)}',
                      style: ZeusTextStyles.bodyMedium,
                    ),
                  ),
                  const ZeusIcon(ZeusIcons.arrowDown, size: 16),
                ],
              ),
            ),
            if (_tooLong)
              Text(
                l10n.partnerReportTooLong,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.statusError,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              l10n.partnerReportContents,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ],
        ),
        Builder(
          builder: (button) => ZeusButton(
            label: l10n.partnerReportBuild,
            loading: _busy,
            trailing: const ZeusIcon(
              ZeusIcons.documentDownload,
              color: ZeusColors.brandCyan,
            ),
            onPressed: _tooLong ? null : () => unawaited(_build(button)),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Text(
    text,
    style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
  );
}

/// «Поле» (496:23953): grey, 50 px.
class _Field extends StatelessWidget {
  const _Field({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceInput,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        child: child,
      ),
    ),
  );
}
