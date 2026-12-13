import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_admin_topbar.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// One row of [ZeusSidebar]. [badge] is the grey counter; [badgeAccent]
/// paints it green (Figma «Техподдержка»: unread).
class ZeusSidebarItem {
  const ZeusSidebarItem({
    required this.icon,
    required this.label,
    this.badge,
    this.badgeAccent = false,
  });

  final ZeusIcons icon;
  final String label;
  final String? badge;
  final bool badgeAccent;
}

/// «Admin / Sidebar» (340:1732): 280 px, logo, section [items], then
/// [bottomItems] and the profile card pinned to the bottom. [selected] indexes
/// [items] followed by [bottomItems]; `null` → nothing highlighted («Раздел=Нет»).
/// Without [onLogout] the profile card has no logout button.
class ZeusSidebar extends StatelessWidget {
  const ZeusSidebar({
    required this.title,
    required this.subtitle,
    required this.sectionLabel,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.userName,
    required this.userRole,
    this.onLogout,
    this.logoutTooltip,
    this.bottomItems = const [],
    super.key,
  });

  final String title;
  final String subtitle;
  final String sectionLabel;
  final List<ZeusSidebarItem> items;
  final List<ZeusSidebarItem> bottomItems;
  final int? selected;
  final ValueChanged<int> onSelect;
  final String userName;
  final String userRole;
  final VoidCallback? onLogout;
  final String? logoutTooltip;

  Widget _item(int index, ZeusSidebarItem item) => _SidebarTile(
    item: item,
    selected: index == selected,
    onTap: () => onSelect(index),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: const BoxDecoration(
        color: ZeusColors.surfaceCard,
        border: Border(right: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Logo(title: title, subtitle: subtitle),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: Text(
              sectionLabel.toUpperCase(),
              style: ZeusTextStyles.micro.copyWith(
                color: ZeusColors.textMuted,
              ),
            ),
          ),
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const SizedBox(height: 4),
            _item(i, item),
          ],
          const Spacer(),
          for (final (i, item) in bottomItems.indexed)
            _item(items.length + i, item),
          const SizedBox(height: 12),
          _ProfileCard(
            name: userName,
            role: userRole,
            onLogout: onLogout,
            logoutTooltip: logoutTooltip,
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: ZeusColors.textPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const ZeusIcon(ZeusIcons.flash, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: ZeusTextStyles.heading2),
              Text(
                subtitle,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ZeusSidebarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = item.badge;
    final badgeColor = selected
        ? const Color(0x1FFFFFFF)
        : item.badgeAccent
        ? ZeusColors.statusAvailable
        : ZeusColors.surfaceInput;
    return Material(
      color: selected ? ZeusColors.textPrimary : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              ZeusIcon(
                item.icon,
                size: 22,
                color: selected
                    ? ZeusColors.brandCyan
                    : ZeusColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: selected
                      ? ZeusTextStyles.label.copyWith(
                          color: ZeusColors.surfaceCard,
                        )
                      : ZeusTextStyles.bodyMedium,
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badge,
                    style: ZeusTextStyles.captionSmall.copyWith(
                      color: selected || item.badgeAccent
                          ? ZeusColors.surfaceCard
                          : ZeusColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.role,
    required this.onLogout,
    required this.logoutTooltip,
  });

  final String name;
  final String role;
  final VoidCallback? onLogout;
  final String? logoutTooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const ZeusAvatar(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: ZeusTextStyles.label),
                Text(
                  role,
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onLogout != null)
            IconButton(
              tooltip: logoutTooltip,
              onPressed: onLogout,
              icon: const ZeusIcon(
                ZeusIcons.logout,
                color: ZeusColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
