import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/profile/language_row.dart';
import 'package:zeus_mobile/app/profile/profile_parts.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/logout_sheet.dart';
import 'package:zeus_mobile/features/profile/data/profile_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Настройки приложения» (Figma `225:317`): language, «Выйти», «Удалить
/// аккаунт». Push toggles are hidden: no API for them yet (notifications
/// spec, «Не сделано»; docs/design.md, question 17).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ProfilePage(
      title: l10n.appSettings,
      children: [
        ProfileCard(
          radius: 16,
          child: Column(
            children: [
              const LanguageRow(),
              settingsDivider,
              SettingsRow(
                title: l10n.logout,
                trailing: const ZeusIcon(ZeusIcons.logout, size: 14.4),
                onTap: () => _logout(context, ref),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => _deleteAccount(context, ref),
          child: Text(
            l10n.deleteAccount,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final phone = ref.read(phoneProvider).valueOrNull;
    if (await confirmLogout(context, phone)) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  /// Confirm → `DELETE /me` → local sign-out. 409 (money on the wallet)
  /// stays here with «Обратитесь в поддержку».
  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.trash,
      title: l10n.deleteAccountTitle,
      message: l10n.deleteAccountMessage,
      confirmLabel: l10n.deleteAccountConfirm,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok) return;
    try {
      await ref.read(profileRepositoryProvider).deleteAccount();
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l10n))));
      return;
    }
    await ref.read(authControllerProvider.notifier).logout();
  }
}
