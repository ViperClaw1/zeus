import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/app/language_controller.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Язык приложения · Русский ›» of the settings, client and partner.
class LanguageRow extends ConsumerWidget {
  const LanguageRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    return SettingsRow(
      key: const Key('language'),
      title: l10n.appLanguage,
      trailing: valueChevron(languageName(l10n, code)),
      onTap: () => _pickLanguage(context, ref, code),
    );
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in LanguageController.supported)
              ListTile(
                title: Text(languageName(l10n, c)),
                trailing: c == current
                    ? const ZeusIcon(
                        ZeusIcons.check,
                        color: ZeusColors.actionLink,
                      )
                    : null,
                onTap: () => Navigator.of(sheet).pop(c),
              ),
          ],
        ),
      ),
    );
    if (picked != null) await ref.read(languageProvider.notifier).set(picked);
  }
}
