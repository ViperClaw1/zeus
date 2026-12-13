import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// «Admin / Topbar» (340:1733): section title and subtitle on the left,
/// [actions] (search, profile) on the right, 16 px apart.
class ZeusTopbar extends StatelessWidget {
  const ZeusTopbar({
    required this.title,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 28, 40, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ZeusTextStyles.heading1),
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
          for (final action in actions) ...[const SizedBox(width: 16), action],
        ],
      ),
    );
  }
}

/// Topbar «Пользователь» chip: avatar, name, chevron. Opens the profile menu.
class ZeusProfileButton extends StatelessWidget {
  const ZeusProfileButton({
    required this.name,
    required this.onPressed,
    super.key,
  });

  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ZeusColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ZeusAvatar(),
              const SizedBox(width: 10),
              Text(name, style: ZeusTextStyles.label),
              const SizedBox(width: 10),
              const ZeusIcon(
                ZeusIcons.arrowDown,
                size: 16,
                color: ZeusColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round dark avatar with the white user glyph (sidebar 40 px, topbar 36 px).
class ZeusAvatar extends StatelessWidget {
  const ZeusAvatar({this.size = 36, super.key});

  final double size;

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
      child: const ZeusIcon(
        ZeusIcons.user,
        color: ZeusColors.surfaceCard,
      ),
    );
  }
}
