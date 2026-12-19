import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «К станциям», for the accountant «К финансам»; nothing when already there.
class _HomeButton extends ConsumerWidget {
  const _HomeButton({this.current});

  final AdminSection? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = AdminSection.of(ref.watch(sessionProvider)).first;
    if (home == current) return const SizedBox.shrink();
    return ZeusAdminButton(
      label: home == AdminSection.finance ? l.toFinance : l.toStations,
      icon: ZeusIcons.arrowRight,
      onPressed: () => context.go(home.path),
    );
  }
}

/// «Скоро» for a section that is not built yet (28, 421:13052).
class ComingSoonCard extends StatelessWidget {
  const ComingSoonCard({required this.section, super.key});

  final AdminSection section;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdminCard(
      child: ZeusEmptyState(
        icon: section.icon,
        title: l.comingSoonTitle,
        message: l.comingSoonText,
        actions: [_HomeButton(current: section)],
      ),
    );
  }
}

/// 404 (30, 415:25877): «4 ⚡ 4», headline, text, «К станциям». «Назад»
/// (the browser has one) and the support link (no section yet) are skipped.
class NotFoundCard extends StatelessWidget {
  const NotFoundCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const digit = Text(
      '4',
      style: TextStyle(
        fontFamily: ZeusTextStyles.fontFamily,
        package: 'zeus_ui',
        fontSize: 160,
        height: 170 / 160,
        fontWeight: FontWeight.w500,
        color: ZeusColors.textPrimary,
      ),
    );
    return AdminCard(
      radius: 28,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                digit,
                const SizedBox(width: 12),
                Container(
                  width: 140,
                  height: 140,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: ZeusColors.textPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const ZeusIcon(
                    ZeusIcons.flash,
                    size: 72,
                    color: ZeusColors.brandCyan,
                  ),
                ),
                const SizedBox(width: 12),
                digit,
              ],
            ),
            const SizedBox(height: 20),
            Text(l.notFoundHeadline, style: ZeusTextStyles.heading1),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Text(
                l.notFoundText,
                textAlign: TextAlign.center,
                style: ZeusTextStyles.bodyLarge.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _HomeButton(),
          ],
        ),
      ),
    );
  }
}
