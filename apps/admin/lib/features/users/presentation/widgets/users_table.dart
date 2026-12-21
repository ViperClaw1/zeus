import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_badges.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Column flex weights; actions take a fixed width on the right.
const _flex = [25, 16, 17, 12, 9, 12, 14];

/// Narrower than this the rows become cards.
const usersTableMinWidth = 900.0;

Widget _cells(List<Widget> cells, Widget actions) => Row(
  children: [
    for (final (i, cell) in cells.indexed)
      Expanded(
        flex: _flex[i],
        child: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Align(alignment: Alignment.centerLeft, child: cell),
        ),
      ),
    SizedBox(
      width: 84,
      child: Align(alignment: Alignment.centerRight, child: actions),
    ),
  ],
);

/// Grey header row.
class UsersHeadRow extends StatelessWidget {
  const UsersHeadRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Text head(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.caption.copyWith(
        fontWeight: FontWeight.w500,
        color: ZeusColors.textSecondary,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(12),
      ),
      child: _cells([
        head(l.colUser),
        head(l.colRole),
        head(l.colPhone),
        head(l.colBalance),
        head(l.colCharges),
        head(l.colRegistered),
        head(l.colStatus),
      ], head(l.colActions)),
    );
  }
}

/// Opens the card on a tap; the actions keep their own.
class UserRow extends StatelessWidget {
  const UserRow({
    required this.user,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    this.asCard = false,
    super.key,
  });

  /// A narrow window: a [RowCard] with the same data.
  final bool asCard;
  final AdminUser user;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = user;
    Text plain(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ZeusTextStyles.body,
    );
    final actions = [
      ZeusAdminIconButton(
        icon: ZeusIcons.edit,
        tooltip: l.edit,
        onPressed: onEdit,
      ),
      ZeusAdminIconButton(
        icon: ZeusIcons.trash,
        tooltip: l.delete,
        danger: true,
        onPressed: onDelete,
      ),
    ];
    if (asCard) {
      return RowCard(
        title: _Person(user: u),
        badge: UserStatusChip(user: u),
        onTap: onOpen,
        lines: [
          (l.colRole, RoleChip(role: u.role)),
          (l.colPhone, plain(formatPhone(u.phone))),
          if (u.hasMoney) (l.colBalance, plain(formatTenge(u.balance))),
          if (u.role == Role.client) (l.colCharges, plain('${u.sessions}')),
          (
            l.colRegistered,
            plain(DateFormat('dd.MM.yyyy').format(u.createdAt)),
          ),
        ],
        actions: actions,
      );
    }
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: _cells(
        [
          _Person(user: u),
          RoleChip(role: u.role),
          plain(formatPhone(u.phone)),
          plain(u.hasMoney ? formatTenge(u.balance) : '—'),
          plain(u.role == Role.client ? '${u.sessions}' : '—'),
          plain(DateFormat('dd.MM.yyyy').format(u.createdAt)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: UserStatusChip(user: u),
          ),
        ],
        Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: actions),
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onOpen, child: row),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        UserAvatar(user: user),
        Flexible(
          child: Text(
            user.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZeusTextStyles.label,
          ),
        ),
      ],
    );
  }
}
