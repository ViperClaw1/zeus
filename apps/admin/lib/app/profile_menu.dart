import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/features/auth/presentation/auth_controller.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Topbar profile dropdown (365:4928). Only built items: «Настройки» and
/// «Выйти»; «Мой профиль», «Безопасность», «Поддержка» wait for their sections.
class ProfileMenu extends ConsumerWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final role = ref.watch(sessionProvider);
    return MenuAnchor(
      alignmentOffset: const Offset(0, 8),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(ZeusColors.surfaceCard),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(16),
        shadowColor: WidgetStatePropertyAll(Color(0x29000000)),
        padding: WidgetStatePropertyAll(EdgeInsets.all(8)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            side: BorderSide(color: ZeusColors.borderDefault),
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      menuChildren: [
        SizedBox(
          width: 284,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const ZeusAvatar(size: 40),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(roleLabel(l, role), style: ZeusTextStyles.label),
                    Text(
                      'ZEUS',
                      style: ZeusTextStyles.caption.copyWith(
                        color: ZeusColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: ZeusColors.borderDefault),
        if (AdminSection.of(role).contains(AdminSection.settings)) ...[
          _item(
            ZeusIcons.settings,
            l.navSettings,
            ZeusColors.textPrimary,
            () => context.go(AdminSection.settings.path),
          ),
          const Divider(height: 1, color: ZeusColors.borderDefault),
        ],
        _item(
          ZeusIcons.logout,
          l.logout,
          ZeusColors.statusError,
          () => ref.read(authControllerProvider.notifier).logout(),
        ),
      ],
      builder: (context, controller, _) => ZeusProfileButton(
        name: roleLabel(l, role),
        compact: Adaptive.isPhone(context),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  Widget _item(ZeusIcons icon, String label, Color color, VoidCallback onTap) =>
      MenuItemButton(
        onPressed: onTap,
        leadingIcon: ZeusIcon(icon, color: color),
        style: MenuItemButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: ZeusTextStyles.bodyMedium,
          foregroundColor: color,
        ),
        child: Text(label),
      );
}
