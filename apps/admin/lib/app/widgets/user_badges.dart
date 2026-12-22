import 'package:flutter/material.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Avatar and role chip colours (656:16214).
({Color chip, Color chipText, Color avatar, Color avatarText}) _colors(
  Role role,
) => switch (role) {
  Role.admin => (
    chip: ZeusColors.textPrimary,
    chipText: ZeusColors.surfaceCard,
    avatar: ZeusColors.textPrimary,
    avatarText: ZeusColors.brandCyan,
  ),
  Role.accountant => (
    chip: const Color(0xFFE9E3FF),
    chipText: const Color(0xFF5B3FC4),
    avatar: const Color(0xFFE9E3FF),
    avatarText: const Color(0xFF5B3FC4),
  ),
  Role.partner => (
    chip: const Color(0x2E45E0FF),
    chipText: ZeusColors.actionLink,
    avatar: ZeusColors.brandCyan,
    avatarText: ZeusColors.textPrimary,
  ),
  Role.client => (
    chip: ZeusColors.surfaceInput,
    chipText: ZeusColors.textSecondary,
    avatar: ZeusColors.surfaceInput,
    avatarText: ZeusColors.textPrimary,
  ),
};

/// «Гульнара Асанова» → «ГА»; signs like «» are skipped, no letters → null.
String? initials(String? name) {
  final words = RegExp(
    r'[\p{L}\p{N}]+',
    unicode: true,
  ).allMatches(name ?? '').take(2);
  return words.isEmpty ? null : words.map((w) => w[0]![0]).join().toUpperCase();
}

/// Initials of [name] on the role's colour; no letters → the user icon.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.name,
    required this.role,
    this.size = 38,
    super.key,
  });

  final String? name;
  final Role role;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = _colors(role);
    final letters = initials(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.avatar, shape: BoxShape.circle),
      child: letters == null
          ? ZeusIcon(ZeusIcons.user, color: c.avatarText)
          : Text(
              letters,
              style: ZeusTextStyles.label.copyWith(
                fontSize: size > 40 ? 18 : null,
                color: c.avatarText,
              ),
            ),
    );
  }
}

/// «Заблокирован» wins over «Заряжает»: the block doesn't stop a charge.
class UserStatusChip extends StatelessWidget {
  const UserStatusChip({required this.user, super.key});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (label, tone) = user.blocked
        ? (l.userBlocked, ZeusStatusTone.error)
        : user.charging
        ? (l.stateCharging, ZeusStatusTone.charging)
        : (l.userActive, ZeusStatusTone.online);
    return ZeusStatusChip(label: label, tone: tone);
  }
}

class RoleChip extends StatelessWidget {
  const RoleChip({required this.role, super.key});

  final Role role;

  @override
  Widget build(BuildContext context) {
    final c = _colors(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: c.chip,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        roleLabel(AppLocalizations.of(context), role),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ZeusTextStyles.caption.copyWith(
          fontWeight: FontWeight.w500,
          color: c.chipText,
        ),
      ),
    );
  }
}
