import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Партнёр / Пункт списка» (458:1493): icon tile, title, caption, «›» when
/// it can be tapped. [trailing] replaces the chevron.
class PartnerItem extends StatelessWidget {
  const PartnerItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor = ZeusColors.textPrimary,
    this.titleColor,
    this.darkIcon = false,
    super.key,
  });

  final ZeusIcons icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color iconColor;
  final Color? titleColor;

  /// Cyan on black: a charge in progress.
  final bool darkIcon;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceCard,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: darkIcon
                      ? ZeusColors.textPrimary
                      : ZeusColors.surfaceInput,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ZeusIcon(
                  icon,
                  color: darkIcon ? ZeusColors.brandCyan : iconColor,
                ),
              ),
              Expanded(child: _text()),
              if (trailing case final t?)
                t
              else if (onTap != null)
                const ZeusIcon(ZeusIcons.chevronRight, size: 14),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _text() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 2,
    children: [
      Text(
        title,
        style: ZeusTextStyles.bodyMedium.copyWith(color: titleColor),
      ),
      if (subtitle case final text?)
        Text(
          text,
          style: ZeusTextStyles.caption.copyWith(
            color: ZeusColors.textSecondary,
          ),
        ),
    ],
  );
}

/// Bottom sheet «Перезагрузить ZEUS #24?» / «Выйти из аккаунта?» (496:23393,
/// 496:24166): grip, icon, title, text, then [actions].
class PartnerSheet extends StatelessWidget {
  const PartnerSheet({
    required this.icon,
    required this.title,
    required this.text,
    required this.actions,
    this.danger = false,
    super.key,
  });

  final Widget icon;
  final String title;
  final String text;
  final List<Widget> actions;
  final bool danger;

  /// [enableDrag] false: a swipe closes the sheet past any PopScope.
  static Future<T?> show<T>(
    BuildContext context,
    WidgetBuilder builder, {
    bool enableDrag = true,
  }) => showModalBottomSheet<T>(
    context: context,
    enableDrag: enableDrag,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: ZeusColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: builder,
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: ZeusColors.borderDefault,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Container(
            width: 62,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: danger ? const Color(0x1FD64545) : ZeusColors.textPrimary,
              borderRadius: BorderRadius.circular(danger ? 20 : 40),
            ),
            child: icon,
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.heading2,
          ),
          Text(
            text,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.body.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
          ...actions,
        ],
      ),
    ),
  );
}
