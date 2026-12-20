import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/profile_menu.dart';
import 'package:zeus_admin/features/auth/presentation/auth_controller.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/features/stations/presentation/station_controller.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/users/presentation/user_controller.dart';
import 'package:zeus_admin/features/users/presentation/users_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Sidebar sections in Figma order (340:1732); [settings] sits at the bottom.
enum AdminSection {
  stations('/stations', ZeusIcons.flash),
  users('/users', ZeusIcons.users),
  finance('/finance', ZeusIcons.chart),
  led('/led', ZeusIcons.monitor),
  cameras('/cameras', ZeusIcons.camera),
  support('/support', ZeusIcons.support),
  settings('/settings', ZeusIcons.settings);

  const AdminSection(this.path, this.icon);

  final String path;
  final ZeusIcons icon;

  /// What [role] may open; the first one is its home. The accountant only
  /// keeps the finances (admin-panel.md), the API answers 403 to the rest.
  static List<AdminSection> of(Role? role) =>
      role == Role.accountant ? const [finance] : values;

  String label(AppLocalizations l) => switch (this) {
    stations => l.navStations,
    users => l.navUsers,
    finance => l.navFinance,
    led => l.navLed,
    cameras => l.navCameras,
    support => l.navSupport,
    settings => l.navSettings,
  };
}

String roleLabel(AppLocalizations l, Role? role) => switch (role) {
  Role.client => l.roleClient,
  Role.partner => l.ownerPartner,
  Role.accountant => l.roleAccountant,
  Role.admin || null => l.roleAdmin,
};

/// Desktop layout: sidebar, then topbar and [child] on the app background.
/// No [section] (404) → nothing selected; [title] and [subtitle] override
/// the section's.
class AdminShell extends ConsumerWidget {
  const AdminShell({
    required this.child,
    this.section,
    this.title,
    this.subtitle,
    this.userId,
    this.stationId,
    super.key,
  });

  /// The user whose card is open over the users list.
  final String? userId;

  /// The station whose page is open over the stations list.
  final String? stationId;
  final AdminSection? section;
  final String? title;
  final String? subtitle;
  final Widget child;

  ZeusSidebarItem _item(AppLocalizations l, AdminSection s, [int? count]) =>
      ZeusSidebarItem(
        icon: s.icon,
        label: s.label(l),
        badge: count == null ? null : '$count',
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final card = switch (userId) {
      final id? => ref.watch(userCardProvider(id)).valueOrNull?.user.title,
      null => null,
    };
    final station = switch (stationId) {
      final id? => ref.watch(stationProvider(id)).valueOrNull,
      null => null,
    };
    final role = ref.watch(sessionProvider);
    final main = AdminSection.of(role);
    final count = main.contains(AdminSection.stations)
        ? ref.watch(stationsProvider).valueOrNull?.length
        : null;
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZeusSidebar(
            title: 'ZEUS',
            subtitle: l.panelSubtitle,
            sectionLabel: l.navSection,
            items: [
              for (final s in main)
                if (s != AdminSection.settings)
                  _item(l, s, s == AdminSection.stations ? count : null),
            ],
            bottomItems: [
              if (main.contains(AdminSection.settings))
                _item(l, AdminSection.settings),
            ],
            selected: section == null ? null : main.indexOf(section!),
            onSelect: (i) => context.go(main[i].path),
            userName: roleLabel(l, role),
            userRole: 'ZEUS',
            onLogout: () => ref.read(authControllerProvider.notifier).logout(),
            logoutTooltip: l.logout,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZeusTopbar(
                  title:
                      title ??
                      station?.number ??
                      card ??
                      section?.label(l) ??
                      '',
                  subtitle:
                      subtitle ??
                      switch (section) {
                        AdminSection.finance => l.financeSubtitle,
                        AdminSection.users when card != null =>
                          '${l.navUsers} / $card',
                        AdminSection.users => l.usersSubtitle,
                        AdminSection.stations when station != null =>
                          '${l.navStations} / ${station.number} · '
                              '${station.address ?? station.name}',
                        AdminSection.stations when count == null =>
                          l.stationsSubtitle,
                        AdminSection.stations =>
                          '${l.stationsSubtitle} · ${l.stationsCount(count!)}',
                        _ => null,
                      },
                  actions: [
                    // Keys: the typed text must not pass to another section.
                    if (section == AdminSection.users)
                      Visibility(
                        key: const ValueKey(AdminSection.users),
                        // Back from a card the list is still filtered by it.
                        visible: userId == null,
                        maintainState: true,
                        child: ZeusAdminSearchField(
                          hint: l.searchUsers,
                          onChanged: (q) =>
                              ref.read(usersFilterProvider.notifier).search(q),
                        ),
                      ),
                    if (section == AdminSection.stations)
                      Visibility(
                        key: const ValueKey(AdminSection.stations),
                        visible: stationId == null,
                        maintainState: true,
                        child: ZeusAdminSearchField(
                          hint: l.searchStations,
                          onChanged: (q) {
                            ref.read(stationsSearchProvider.notifier).state = q;
                            ref.read(stationsPageIndexProvider.notifier).state =
                                0;
                          },
                        ),
                      ),
                    const ProfileMenu(),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The white content card every section sits on (Figma: radius 24).
class AdminCard extends StatelessWidget {
  const AdminCard({this.child, this.radius = 24, super.key});

  final Widget? child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: child,
  );
}
