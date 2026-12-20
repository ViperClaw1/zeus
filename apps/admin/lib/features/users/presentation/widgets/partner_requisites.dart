import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/features/users/presentation/users_controller.dart';
import 'package:zeus_admin/features/users/presentation/widgets/partner_form_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// White card of the partner: a title, one action, the content.
class PartnerCard extends StatelessWidget {
  const PartnerCard({
    required this.title,
    required this.action,
    required this.child,
    super.key,
  });

  final String title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) => AdminCard(
    radius: 20,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: ZeusTextStyles.heading3)),
              ?action,
            ],
          ),
          child,
        ],
      ),
    ),
  );
}

/// Company, bank account and contract: only the admin changes them.
class PartnerRequisitesCard extends ConsumerWidget {
  const PartnerRequisitesCard({required this.partnerId, super.key});

  final String partnerId;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    PartnerProfile profile,
  ) async {
    await PartnerFormDialog.show(
      context,
      partnerId: partnerId,
      profile: profile,
    );
    if (!context.mounted) return;
    // Closed without success too: a cut request could have saved it. The
    // company name is the user's name.
    ref
      ..invalidate(partnerProfileProvider(partnerId))
      ..invalidate(userCardProvider(partnerId))
      ..invalidate(usersProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(partnerProfileProvider(partnerId));
    final profile = async.valueOrNull;
    return PartnerCard(
      title: l.requisites,
      action: profile == null
          ? null
          : ZeusAdminButton(
              key: const Key('edit-requisites'),
              label: profile.details == null ? l.fill : l.edit,
              type: ZeusAdminButtonType.secondary,
              compact: true,
              onPressed: () => _edit(context, ref, profile),
            ),
      child: switch (async) {
        AsyncValue(valueOrNull: final p?) => _Lines(profile: p),
        AsyncError(:final error) => ErrorView(
          message: AppFailure.from(error).message(l),
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(partnerProfileProvider(partnerId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({required this.profile});

  final PartnerProfile profile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = profile.details;
    final to = d?.contractTo;
    final rates = profile.ratesBp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              l.partnerReqEmpty,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          )
        else ...[
          ValueLine(l.reqCompany, d.company),
          ValueLine(l.reqTaxId, d.taxId),
          ValueLine(l.reqContact, d.contactName ?? '—'),
          ValueLine(l.reqEmail, d.email ?? '—'),
          ValueLine(l.reqBank, d.bankName),
          ValueLine(l.reqAccount, d.bankAccount),
          ValueLine(l.reqContract, d.contractNumber),
          ValueLine(l.contractFrom, l.dayDate(d.contractFrom)),
          ValueLine(
            l.contractTo,
            to == null ? l.contractOpenEnded : l.dayDate(to),
          ),
        ],
        ValueLine(l.navStations, '${profile.stations}'),
        ValueLine(
          l.partnerRate,
          rates.isEmpty ? '—' : rates.map(l.rate).join(', '),
        ),
      ],
    );
  }
}
