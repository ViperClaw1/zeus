import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «О приложении»: not in the mock-up — logo and the terms of use.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProfilePage(
      title: l10n.aboutApp,
      children: [
        const ProfileCard(
          radius: 16,
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: SizedBox(height: 40, child: FittedBox(child: ZeusLogo())),
          ),
        ),
        ProfileCard(
          radius: 16,
          child: SettingsRow(
            title: l10n.termsTitle,
            trailing: const ZeusIcon(ZeusIcons.chevronRight, size: 14.4),
            onTap: () => context.push('/client/profile/about/terms'),
          ),
        ),
      ],
    );
  }
}
