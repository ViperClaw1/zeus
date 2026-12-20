import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_dialog.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Name and block; the phone and the role are fixed.
class UserEditDialog extends ConsumerStatefulWidget {
  const UserEditDialog({required this.user, super.key});

  final AdminUser user;

  static Future<void> show(BuildContext context, AdminUser user) => showDialog(
    context: context,
    builder: (_) => UserEditDialog(user: user),
  );

  @override
  ConsumerState<UserEditDialog> createState() => _UserEditDialogState();
}

class _UserEditDialogState extends ConsumerState<UserEditDialog> {
  late final _name = TextEditingController(text: widget.user.name);
  late bool _blocked = widget.user.blocked;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final u = widget.user;
    return UserDialog(
      width: 520,
      title: l.editUser,
      subtitle: '${roleLabel(l, u.role)} · ${formatPhone(u.phone)}',
      submitLabel: l.save,
      onSubmit: () {
        final name = _name.text.trim();
        return ref
            .read(usersRepositoryProvider)
            .update(
              u.id,
              name: name.isEmpty ? null : name,
              blocked: _blocked,
            );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          LabeledField(
            label: l.userName,
            child: AdminField(
              key: const Key('user-name'),
              controller: _name,
              hint: l.userNameHint,
              formatter: LengthLimitingTextInputFormatter(200),
            ),
          ),
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.userBlocked, style: ZeusTextStyles.label),
                    Text(
                      l.userBlockedText,
                      style: ZeusTextStyles.caption.copyWith(
                        color: ZeusColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ZeusAdminSwitch(
                value: _blocked,
                onChanged: (v) => setState(() => _blocked = v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
