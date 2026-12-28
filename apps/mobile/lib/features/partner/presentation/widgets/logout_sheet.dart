import 'package:flutter/material.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Выйти из аккаунта?» (496:24166), the same for the client and the partner;
/// `true` only when confirmed.
Future<bool> confirmLogout(BuildContext context, String? phone) async {
  final l10n = AppLocalizations.of(context);
  final sure = await PartnerSheet.show<bool>(
    context,
    (sheet) => PartnerSheet(
      danger: true,
      icon: const ZeusIcon(
        ZeusIcons.logout,
        size: 28,
        color: ZeusColors.statusError,
      ),
      title: l10n.partnerLogoutTitle,
      text: phone == null
          ? l10n.partnerLogoutText
          : l10n.partnerLogoutPhone(formatPhone(phone)),
      actions: [
        ZeusButton(
          label: l10n.logout,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        ZeusButton(
          label: l10n.cancel,
          type: ZeusButtonType.outline,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
      ],
    ),
  );
  return sure ?? false;
}
