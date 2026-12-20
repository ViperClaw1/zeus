import 'package:flutter/material.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_badges.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Avatar, name, role, phone (646:22128).
class UserInfo extends StatelessWidget {
  const UserInfo({required this.user, super.key});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdminCard(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 14,
              children: [
                UserAvatar(user: user, size: 56),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        user.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ZeusTextStyles.heading2,
                      ),
                      RoleChip(role: user.role),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 29, color: ZeusColors.borderDefault),
            ValueLine(l.colPhone, formatPhone(user.phone)),
            ValueLine(l.colRegistered, l.dayDate(user.createdAt)),
            if (user.role == Role.partner)
              ValueLine(l.owed, formatTenge(user.balance, withTiyn: true)),
          ],
        ),
      ),
    );
  }
}
