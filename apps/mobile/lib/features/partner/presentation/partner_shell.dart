import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/app/widgets/bottom_gap.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The four tabs of the cabinet and «Партнёр / Таб-бар» (458:1413) floating
/// over them.
class PartnerShell extends StatelessWidget {
  const PartnerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = [
      (ZeusIcons.home, l10n.partnerTabHome),
      (ZeusIcons.flash, l10n.partnerTabStations),
      (ZeusIcons.walletMoney, l10n.partnerTabFinance),
      (ZeusIcons.user, l10n.profile),
    ];
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(20, 0, 20, bottomGap(context, 16)),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: ZeusColors.textPrimary,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E000000),
                offset: Offset(0, 10),
                blurRadius: 24,
              ),
            ],
          ),
          child: Row(
            spacing: 4,
            children: [
              for (final (i, (icon, label)) in tabs.indexed)
                Expanded(
                  child: _Tab(
                    icon: icon,
                    label: label,
                    selected: i == shell.currentIndex,
                    onTap: () => shell.goBranch(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ZeusIcons icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? ZeusColors.brandCyan : const Color(0x8CFFFFFF);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? const Color(0x14FFFFFF) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                spacing: 3,
                children: [
                  ZeusIcon(icon, size: 22, color: color),
                  Text(
                    label,
                    style: ZeusTextStyles.captionSmall.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
