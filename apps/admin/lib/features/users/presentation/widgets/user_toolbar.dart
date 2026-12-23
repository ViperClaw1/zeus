import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/widgets/user_badges.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/features/users/presentation/users_controller.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_edit_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Back, role and status, «Редактировать», «Заблокировать» (646:22111).
class UserToolbar extends ConsumerWidget {
  const UserToolbar({required this.user, super.key});

  final AdminUser user;

  /// After a failure too: a cut request could have been saved.
  void _reload(WidgetRef ref) => ref
    ..invalidate(userCardProvider(user.id))
    ..invalidate(partnerProfileProvider(user.id))
    ..invalidate(usersProvider);

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    await UserEditDialog.show(context, user);
    if (context.mounted) _reload(ref);
  }

  /// Unblocking takes nothing away, so it isn't confirmed.
  Future<void> _toggleBlock(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!user.blocked) {
      final confirmed = await ZeusConfirmDialog.show(
        context,
        icon: ZeusIcons.user,
        title: l.blockUserTitle(user.title),
        message: l.userBlockedText,
        confirmLabel: l.block,
        cancelLabel: l.cancel,
        danger: true,
      );
      if (!confirmed || !context.mounted) return;
    }
    try {
      await ref
          .read(usersRepositoryProvider)
          .update(user.id, name: user.name, blocked: !user.blocked);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    }
    if (context.mounted) _reload(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Narrow: the buttons go to the next line.
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            ZeusAdminIconButton(
              icon: ZeusIcons.arrowLeft,
              tooltip: l.backToUsers,
              onPressed: () => context.go(AdminSection.users.path),
            ),
            Text(
              roleLabel(l, user.role),
              style: ZeusTextStyles.label.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
            UserStatusChip(user: user),
          ],
        ),
        Wrap(
          runSpacing: 12,
          spacing: 12,
          children: [
            if (user.role == Role.partner)
              ZeusAdminButton(
                label: l.partnerCabinet,
                icon: ZeusIcons.eye,
                type: ZeusAdminButtonType.secondary,
                onPressed: () => context.go(
                  '${AdminSection.users.path}/${user.id}/cabinet',
                ),
              ),
            ZeusAdminButton(
              label: l.edit,
              type: ZeusAdminButtonType.secondary,
              onPressed: () => _edit(context, ref),
            ),
            ZeusAdminButton(
              label: user.blocked ? l.unblock : l.block,
              type: user.blocked
                  ? ZeusAdminButtonType.secondary
                  : ZeusAdminButtonType.danger,
              onPressed: () => _toggleBlock(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}
