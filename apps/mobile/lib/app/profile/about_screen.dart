import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The page the stores ask for; the app must link to it (App Store 5.1.1).
final Uri privacyPolicyUrl = Uri.parse('https://zeus-energy.kz/privacy-policy');

/// «О приложении»: not in the mock-up — logo, terms of use, privacy policy.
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
          child: Column(
            children: [
              SettingsRow(
                title: l10n.termsTitle,
                trailing: const ZeusIcon(ZeusIcons.chevronRight, size: 14.4),
                onTap: () => context.push('/client/profile/about/terms'),
              ),
              settingsDivider,
              SettingsRow(
                title: l10n.privacyPolicy,
                trailing: const ZeusIcon(ZeusIcons.chevronRight, size: 14.4),
                onTap: () => launchUrl(
                  privacyPolicyUrl,
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
