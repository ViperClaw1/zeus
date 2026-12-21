import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// «Admin / Topbar» (340:1733): section title and subtitle on the left,
/// [actions] (search, profile) on the right, 16 px apart; [leading] — the
/// menu button of a narrow window, [below] — what moves under the title
/// there (search).
class ZeusTopbar extends StatelessWidget {
  const ZeusTopbar({
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.below,
    this.padding = 40,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? below;

  /// Left and right; the page content keeps the same.
  final double padding;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return Padding(
      padding: EdgeInsets.fromLTRB(padding, 28, padding, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            children: [
              if (leading case final l?) ...[l, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ZeusTextStyles.heading1,
                    ),
                    if (sub != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        style: ZeusTextStyles.body.copyWith(
                          color: ZeusColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              for (final action in actions) ...[
                const SizedBox(width: 16),
                action,
              ],
            ],
          ),
          ?below,
        ],
      ),
    );
  }
}

/// Topbar «Пользователь» chip: avatar, name, chevron. Opens the profile menu.
/// [compact] — the avatar alone, for a phone.
class ZeusProfileButton extends StatelessWidget {
  const ZeusProfileButton({
    required this.name,
    required this.onPressed,
    this.compact = false,
    super.key,
  });

  final String name;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.fromLTRB(6, 6, compact ? 6 : 14, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZeusAvatar(semanticLabel: compact ? name : null),
              if (!compact) ...[
                const SizedBox(width: 10),
                Text(name, style: ZeusTextStyles.label),
                const SizedBox(width: 10),
                const ZeusIcon(
                  ZeusIcons.arrowDown,
                  size: 16,
                  color: ZeusColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Round dark avatar with the white user glyph (sidebar 40 px, topbar 36 px).
class ZeusAvatar extends StatelessWidget {
  const ZeusAvatar({this.size = 36, this.semanticLabel, super.key});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: ZeusColors.textPrimary,
        shape: BoxShape.circle,
      ),
      child: Semantics(
        label: semanticLabel,
        child: const ZeusIcon(ZeusIcons.user, color: ZeusColors.surfaceCard),
      ),
    );
  }
}
