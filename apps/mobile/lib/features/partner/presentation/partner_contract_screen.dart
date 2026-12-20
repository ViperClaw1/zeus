import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/partner/domain/partner_profile.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_card.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_file.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Договор и условия» (496:24078): tap on a document → PDF in the share
/// sheet. No «подписан»: signing is outside the app.
class PartnerContractScreen extends ConsumerWidget {
  const PartnerContractScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PartnerPage(
      title: l10n.partnerContract,
      back: true,
      onRefresh: () {
        ref.invalidate(partnerProfileProvider);
        return ref.refresh(partnerDocumentsProvider.future);
      },
      children: [
        Loaded(
          value: ref.watch(partnerProfileProvider),
          onRetry: () => ref.invalidate(partnerProfileProvider),
          builder: (p) => Column(
            spacing: 12,
            children: [_contract(l10n, p), _terms(l10n, p)],
          ),
        ),
        SectionTitle(l10n.partnerDocuments),
        Loaded(
          value: ref.watch(partnerDocumentsProvider),
          onRetry: () => ref.invalidate(partnerDocumentsProvider),
          builder: (docs) => Column(
            spacing: 6,
            children: [
              if (docs.isEmpty)
                Text(l10n.partnerNoDocuments, style: ZeusTextStyles.body),
              for (final d in docs) _DocumentItem(document: d),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contract(AppLocalizations l10n, PartnerProfile p) {
    final from = p.contractFrom;
    final to = p.contractTo;
    final today = DateUtils.dateOnly(almatyTime(DateTime.now()));
    // Both are calendar days, but one is UTC: compare the dates only.
    final over =
        to != null &&
        DateTime.utc(to.year, to.month, to.day).isBefore(
          DateTime.utc(today.year, today.month, today.day),
        );
    return PartnerCard(
      dark: true,
      children: [
        Row(
          children: [
            Expanded(child: DarkCaption(l10n.partnerContractCard)),
            if (p.contractNumber != null)
              StatusPill(
                over ? l10n.partnerContractOver : l10n.partnerContractActive,
                color: over ? ZeusColors.statusError : ZeusColors.brandCyan,
              ),
          ],
        ),
        DarkAmount(
          p.contractNumber == null ? '—' : '№ ${p.contractNumber}',
        ),
        if (from != null)
          DarkCaption(
            to == null
                ? l10n.partnerContractOpen(l10n.date(from))
                : l10n.partnerContractDates(l10n.date(from), l10n.date(to)),
          ),
      ],
    );
  }

  Widget _terms(AppLocalizations l10n, PartnerProfile p) => PartnerCard(
    title: l10n.partnerTerms,
    children: [
      InfoRow(l10n.partnerShare, l10n.rates(p.ratesBp)),
      InfoRow(l10n.partnerPayouts, l10n.partnerMonthly),
      InfoRow(l10n.partnerTabStations, '${p.stationsTotal}'),
      InfoRow(l10n.partnerMaintenance, 'ZEUS'),
    ],
  );
}

class _DocumentItem extends ConsumerStatefulWidget {
  const _DocumentItem({required this.document});

  final PartnerDocument document;

  @override
  ConsumerState<_DocumentItem> createState() => _DocumentItemState();
}

class _DocumentItemState extends ConsumerState<_DocumentItem> {
  var _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    final d = widget.document;
    await shareFile(
      context,
      ref,
      load: () => ref.read(partnerRepositoryProvider).document(d.id),
      name: d.fileName,
      mimeType: 'application/pdf',
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => PartnerItem(
    icon: ZeusIcons.documentText,
    title: widget.document.title,
    subtitle:
        'PDF · ${AppLocalizations.of(context).fileSize(
          widget.document.sizeBytes,
        )}',
    onTap: _busy ? null : () => unawaited(_open()),
    trailing: _busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : null,
  );
}
