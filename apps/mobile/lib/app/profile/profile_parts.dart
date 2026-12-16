import 'package:flutter/material.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_card_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Grey page of the profile screens (Figma `217:7110`): «Назад» + title,
/// then cards 12 apart.
class ProfilePage extends StatelessWidget {
  const ProfilePage({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ZeusColors.backgroundApp,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Row(
            children: [
              const CardBackButton(),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: ZeusTextStyles.heading3)),
            ],
          ),
          for (final c in children) ...[const SizedBox(height: 12), c],
        ],
      ),
    ),
  );
}

/// White rounded card.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    required this.child,
    this.radius = 18,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(radius),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}

/// «Настройки» / «История зарядок» / «О приложении» (`314:10960`).
class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    super.key,
  });

  final ZeusIcons icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ProfileCard(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ZeusColors.surfaceInput,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ZeusIcon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: ZeusTextStyles.body.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const ZeusIcon(ZeusIcons.chevronRight, size: 14.4),
          ],
        ),
      ),
    ),
  );
}

/// One row of a settings card: title, optional trailing, tap.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.title,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(title, style: ZeusTextStyles.bodyMedium)),
          if (trailing case final t?) t,
        ],
      ),
    ),
  );
}

/// Divider between [SettingsRow]s (`219:8808`).
const settingsDivider = Divider(
  height: 1,
  thickness: 1,
  color: Color(0x73DADADA),
);

/// Value + «›» on the right of a [SettingsRow] (`219:8765`).
Widget valueChevron(String value) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(
      value,
      style: ZeusTextStyles.body.copyWith(color: ZeusColors.textSecondary),
    ),
    const SizedBox(width: 12),
    const ZeusIcon(ZeusIcons.chevronRight, size: 14.4),
  ],
);

/// Localized names for the language picker.
String languageName(AppLocalizations l10n, String code) =>
    code == 'kk' ? l10n.languageKk : l10n.languageRu;

/// Calls [onShown] once, the first time a lazy list lays it out: put it after
/// the last row to load the next page.
class LoadMoreTrigger extends StatefulWidget {
  const LoadMoreTrigger({required this.onShown, super.key});

  final VoidCallback onShown;

  @override
  State<LoadMoreTrigger> createState() => _LoadMoreTriggerState();
}

class _LoadMoreTriggerState extends State<LoadMoreTrigger> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onShown());
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 1);
}
