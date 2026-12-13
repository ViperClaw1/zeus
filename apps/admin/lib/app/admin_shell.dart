import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/profile_menu.dart';
import 'package:zeus_admin/features/auth/presentation/auth_controller.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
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

/// Desktop layout: sidebar, then topbar and [child] on the app background.
/// No [section] (404) → nothing selected; [title] and [subtitle] override
/// the section's.
class AdminShell extends ConsumerWidget {
  const AdminShell({
    required this.child,
    this.section,
    this.title,
    this.subtitle,
    super.key,
  });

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
    const main = AdminSection.values;
    final top = main.where((s) => s != AdminSection.settings).toList();
    final count = ref.watch(stationsProvider).valueOrNull?.length;
    final onStations = section == AdminSection.stations;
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
              for (final s in top)
                _item(l, s, s == AdminSection.stations ? count : null),
            ],
            bottomItems: [_item(l, AdminSection.settings)],
            selected: section?.index,
            onSelect: (i) => context.go(main[i].path),
            userName: l.roleAdmin,
            userRole: 'ZEUS',
            onLogout: () => ref.read(authControllerProvider.notifier).logout(),
            logoutTooltip: l.logout,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZeusTopbar(
                  title: title ?? section?.label(l) ?? '',
                  subtitle:
                      subtitle ??
                      (!onStations
                          ? null
                          : count == null
                          ? l.stationsSubtitle
                          : '${l.stationsSubtitle} · ${l.stationsCount(count)}'),
                  actions: [
                    if (onStations)
                      ZeusAdminSearchField(
                        hint: l.searchStations,
                        onChanged: (q) {
                          ref.read(stationsSearchProvider.notifier).state = q;
                          ref.read(stationsPageIndexProvider.notifier).state =
                              0;
                        },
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
