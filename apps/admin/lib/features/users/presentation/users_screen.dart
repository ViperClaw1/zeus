import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_admin/features/users/presentation/users_controller.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_create_dialog.dart';
import 'package:zeus_admin/features/users/presentation/widgets/user_edit_dialog.dart';
import 'package:zeus_admin/features/users/presentation/widgets/users_table.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «03 Пользователи» (656:16214): role tabs, tiles, the table by 20 rows.
/// The search lives in the topbar, the server does it.
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return switch (ref.watch(usersProvider)) {
      AsyncError(:final error) => AdminCard(
        child: ErrorView(
          message: AppFailure.from(error).message(l),
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(usersProvider),
        ),
      ),
      AsyncValue(valueOrNull: final page?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          _Toolbar(page: page),
          _Kpi(page: page),
          Expanded(
            child: AdminCard(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: _Table(page: page),
              ),
            ),
          ),
        ],
      ),
      _ => const AdminCard(child: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.page});

  final UsersPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final selected = ref.watch(usersFilterProvider).role;
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 12,
              children: [
                for (final (role, label) in [
                  (null, l.tabAll),
                  (Role.admin, l.tabAdmins),
                  (Role.accountant, l.tabAccountants),
                  (Role.partner, l.ownerPartners),
                  (Role.client, l.tabClients),
                ])
                  ZeusTabChip(
                    label: label,
                    count: role == null ? page.accounts : page.counts[role]!,
                    selected: role == selected,
                    onTap: () =>
                        ref.read(usersFilterProvider.notifier).showRole(role),
                  ),
              ],
            ),
          ),
        ),
        ZeusAdminButton(
          label: l.addUser,
          icon: ZeusIcons.add,
          onPressed: () async {
            await UserCreateDialog.show(context, role: selected);
            // Closed without success too: a cut request could have saved it.
            if (context.mounted) ref.invalidate(usersProvider);
          },
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.page});

  final UsersPage page;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final average = page.averageBalance;
    // Equal heights: not every tile has the second line.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          for (final tile in [
            ZeusKpiTile(
              value: '${page.accounts}',
              label: l.kpiUsers,
              icon: ZeusIcons.users,
            ),
            ZeusKpiTile(
              value: '${page.counts[Role.admin]}',
              label: l.tabAdmins,
              icon: ZeusIcons.shieldTick,
              trend: l.roleAdminText,
            ),
            ZeusKpiTile(
              value: '${page.counts[Role.partner]}',
              label: l.ownerPartners,
              icon: ZeusIcons.userTag,
            ),
            ZeusKpiTile(
              value: '${page.counts[Role.client]}',
              label: l.tabClients,
              icon: ZeusIcons.people,
            ),
            ZeusKpiTile(
              value: formatTenge(page.clientBalances),
              label: l.kpiBalances,
              icon: ZeusIcons.walletMoney,
              trend: average == null
                  ? null
                  : l.kpiAverage(formatTenge(average)),
            ),
          ])
            Expanded(child: tile),
        ],
      ),
    );
  }
}

class _Table extends ConsumerWidget {
  const _Table({required this.page});

  final UsersPage page;

  Future<void> _edit(BuildContext context, WidgetRef ref, AdminUser u) async {
    await UserEditDialog.show(context, u);
    if (context.mounted) ref.invalidate(usersProvider);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AdminUser u) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.trash,
      title: l.deleteUserTitle(u.title),
      message: l.deleteUserText(u.role.name),
      confirmLabel: l.delete,
      cancelLabel: l.cancel,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(usersRepositoryProvider).delete(u.id);
      if (!context.mounted) return;
      final index = ref.read(usersFilterProvider).page;
      if (page.items.length == 1 && index > 0) {
        // The page is gone with its last row.
        ref.read(usersFilterProvider.notifier).showPage(index - 1);
      }
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
      if (!context.mounted) return;
    }
    // After a failure too: a cut request could have deleted the account.
    ref.invalidate(usersProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final index = ref.watch(usersFilterProvider).page;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.allUsers, style: ZeusTextStyles.heading3),
        const SizedBox(height: 12),
        const UsersHeadRow(),
        Expanded(
          child: page.items.isEmpty
              ? ZeusEmptyState(
                  icon: ZeusIcons.search,
                  title: l.usersNotFound,
                  message: l.usersNotFoundText,
                )
              : ListView(
                  // Each page from its top.
                  key: ValueKey(index),
                  children: [
                    for (final u in page.items)
                      UserRow(
                        user: u,
                        onOpen: () =>
                            context.go('${AdminSection.users.path}/${u.id}'),
                        onEdit: () => _edit(context, ref, u),
                        onDelete: () => _delete(context, ref, u),
                      ),
                  ],
                ),
        ),
        ZeusPagination(
          caption: l.usersShown(page.items.length, page.total),
          page: index,
          pageCount: (page.total / usersPageSize).ceil(),
          onPage: ref.read(usersFilterProvider.notifier).showPage,
          previousTooltip: l.prevPage,
          nextTooltip: l.nextPage,
        ),
      ],
    );
  }
}
