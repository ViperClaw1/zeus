import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// «Admin / Button» (340:1816) types.
enum ZeusAdminButtonType { primary, secondary, danger, accent }

/// Compact admin button: 46 px, radius 14, optional leading [icon]
/// («Перезагрузить» in the stations table). `onPressed == null` → disabled.
class ZeusAdminButton extends StatelessWidget {
  const ZeusAdminButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.type = ZeusAdminButtonType.primary,
    this.compact = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ZeusIcons? icon;
  final ZeusAdminButtonType type;

  /// 40 px table-row variant («Перезагрузить» in a row); 46 px otherwise.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, iconColor) = switch (type) {
      ZeusAdminButtonType.primary => (
        ZeusColors.textPrimary,
        ZeusColors.surfaceCard,
        ZeusColors.brandCyan,
      ),
      ZeusAdminButtonType.secondary => (
        ZeusColors.surfaceCard,
        ZeusColors.textPrimary,
        ZeusColors.textPrimary,
      ),
      ZeusAdminButtonType.danger => (
        const Color(0x1AD64545),
        ZeusColors.statusError,
        ZeusColors.statusError,
      ),
      ZeusAdminButtonType.accent => (
        ZeusColors.brandCyan,
        ZeusColors.textPrimary,
        ZeusColors.textPrimary,
      ),
    };
    final glyph = icon;
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: ZeusColors.surfaceInput,
        disabledForegroundColor: ZeusColors.textMuted,
        minimumSize: Size(0, compact ? 40 : 46),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
        textStyle: ZeusTextStyles.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: type == ZeusAdminButtonType.secondary
              ? const BorderSide(color: ZeusColors.borderDefault)
              : BorderSide.none,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            ZeusIcon(
              glyph,
              color: onPressed == null ? ZeusColors.textMuted : iconColor,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
    if (type != ZeusAdminButtonType.primary || onPressed == null) return button;
    // Figma drop shadow: y 8, blur 10, black 14 %.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            offset: Offset(0, 8),
            blurRadius: 10,
          ),
        ],
      ),
      child: button,
    );
  }
}

/// «Admin / Icon button» (341:1480): 38×38 grey square for table actions;
/// [selected] — dark with a white glyph (the filter button with a filter on);
/// [danger] — red (deletion).
class ZeusAdminIconButton extends StatelessWidget {
  const ZeusAdminIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.danger = false,
    super.key,
  });

  final ZeusIcons icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? ZeusColors.textPrimary
            : danger
            ? const Color(0x1AD64545)
            : ZeusColors.surfaceInput,
        fixedSize: const Size.square(38),
        minimumSize: const Size.square(38),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: ZeusIcon(
        icon,
        color: selected
            ? ZeusColors.surfaceCard
            : danger
            ? ZeusColors.statusError
            : ZeusColors.textPrimary,
      ),
    );
  }
}

/// «Admin / Status» (340:1829) tones.
enum ZeusStatusTone { online, charging, offline, error }

/// Status pill: tinted background, 8 px dot and label in the tone's colour.
class ZeusStatusChip extends StatelessWidget {
  const ZeusStatusChip({required this.label, required this.tone, super.key});

  final String label;
  final ZeusStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, dot, text) = switch (tone) {
      ZeusStatusTone.online => (
        const Color(0x293DBE7A),
        ZeusColors.statusAvailable,
        ZeusColors.statusSuccessText,
      ),
      ZeusStatusTone.charging => (
        const Color(0x2E45E0FF),
        ZeusColors.brandCyan,
        ZeusColors.actionLink,
      ),
      ZeusStatusTone.offline => (
        const Color(0x3394A5B0),
        ZeusColors.textMuted,
        ZeusColors.textSecondary,
      ),
      ZeusStatusTone.error => (
        const Color(0x1FD64545),
        ZeusColors.statusError,
        ZeusColors.statusError,
      ),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: ZeusTextStyles.caption.copyWith(
              fontWeight: FontWeight.w500,
              color: text,
            ),
          ),
        ],
      ),
    );
  }
}

/// «Admin / KPI tile» (340:1767): dark, radius 20, value 24 bold, cyan
/// 28 px [icon], [label] and an optional cyan [trend] line.
class ZeusKpiTile extends StatelessWidget {
  const ZeusKpiTile({
    required this.value,
    required this.label,
    required this.icon,
    this.trend,
    super.key,
  });

  final String value;
  final String label;
  final ZeusIcons icon;
  final String? trend;

  @override
  Widget build(BuildContext context) {
    final line = trend;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        color: ZeusColors.textPrimary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZeusTextStyles.heading1.copyWith(
                    color: ZeusColors.surfaceCard,
                  ),
                ),
              ),
              ZeusIcon(icon, size: 28, color: ZeusColors.brandCyan),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textMuted),
          ),
          if (line != null) ...[
            const SizedBox(height: 10),
            Text(
              line,
              style: ZeusTextStyles.captionSmall.copyWith(
                color: ZeusColors.brandCyan,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
