import 'package:flutter/material.dart';
import 'package:zeus_mobile/app/profile/language_row.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// «Настройки» (496:23649): only the language. The push switches come with
/// the push itself; no Face ID and SMS code for a reset in the API. The
/// account is not deleted from here: ZEUS opens and closes it.
class PartnerSettingsScreen extends StatelessWidget {
  const PartnerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => PartnerPage(
    title: AppLocalizations.of(context).settings,
    back: true,
    children: const [ProfileCard(radius: 16, child: LanguageRow())],
  );
}
