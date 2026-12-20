import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «22 Добавить пользователя» (656:16920): the role, the name, the phone to
/// sign in with. The role can't be changed later.
class UserCreateDialog extends ConsumerStatefulWidget {
  const UserCreateDialog({this.role, super.key});

  /// The tab the dialog was opened from.
  final Role? role;

  static Future<void> show(BuildContext context, {Role? role}) => showDialog(
    context: context,
    builder: (_) => UserCreateDialog(role: role),
  );

  @override
  ConsumerState<UserCreateDialog> createState() => _UserCreateDialogState();
}

class _UserCreateDialogState extends ConsumerState<UserCreateDialog> {
  late Role _role = widget.role ?? Role.client;
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final phone = parsePhone(_phone.text);
    final name = _name.text.trim();
    return UserDialog(
      title: l.newUser,
      subtitle: l.newUserHint,
      submitLabel: l.addRole(_role.name),
      onSubmit: phone == null
          ? null
          : () => ref
                .read(usersRepositoryProvider)
                .create(
                  phone: phone,
                  role: _role,
                  name: name.isEmpty ? null : name,
                ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          _RoleCards(
            selected: _role,
            onSelect: (role) => setState(() => _role = role),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Expanded(
                child: LabeledField(
                  label: l.userName,
                  child: AdminField(
                    key: const Key('user-name'),
                    controller: _name,
                    hint: l.userNameHint,
                    formatter: LengthLimitingTextInputFormatter(200),
                  ),
                ),
              ),
              Expanded(
                child: LabeledField(
                  label: l.userPhone,
                  child: AdminField(
                    key: const Key('user-phone'),
                    controller: _phone,
                    hint: '+7 700 123 45 67',
                    formatter: FilteringTextInputFormatter.allow(
                      RegExp(r'[\d\s+()-]'),
                    ),
                    onChanged: () => setState(() {}),
                  ),
                ),
              ),
            ],
          ),
          if (phone == null && _phone.text.trim().isNotEmpty)
            Text(
              l.userPhoneInvalid,
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.statusError,
              ),
            ),
        ],
      ),
    );
  }
}

class _RoleCards extends StatelessWidget {
  const _RoleCards({required this.selected, required this.onSelect});

  final Role selected;
  final ValueChanged<Role> onSelect;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final role in const [
          Role.admin,
          Role.partner,
          Role.client,
          Role.accountant,
        ])
          Expanded(
            child: _RoleCard(
              role: role,
              selected: role == selected,
              onTap: () => onSelect(role),
            ),
          ),
      ],
    ),
  );
}

/// Role card (656:17410): the icon on a tile, a radio, the name, what it opens.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final Role role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (icon, text) = switch (role) {
      Role.admin => (ZeusIcons.shieldTick, l.roleAdminText),
      Role.partner => (ZeusIcons.userTag, l.rolePartnerText),
      Role.client => (ZeusIcons.user, l.roleClientText),
      Role.accountant => (ZeusIcons.receipt2, l.roleAccountantText),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        width: 2,
        color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceInput,
      ),
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? ZeusColors.surfaceCard : ZeusColors.surfaceInput,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _RoleIcon(icon: icon, selected: selected),
                    _Radio(selected: selected),
                  ],
                ),
                const SizedBox(height: 8),
                Text(roleLabel(l, role), style: ZeusTextStyles.label),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleIcon extends StatelessWidget {
  const _RoleIcon({required this.icon, required this.selected});

  final ZeusIcons icon;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(10),
    ),
    child: ZeusIcon(
      icon,
      color: selected ? ZeusColors.brandCyan : ZeusColors.textPrimary,
    ),
  );
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
      border: Border.all(
        width: selected ? 5 : 1.5,
        color: selected ? ZeusColors.brandCyan : ZeusColors.borderDefault,
      ),
    ),
  );
}
