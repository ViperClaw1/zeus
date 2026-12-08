import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Logo + title + subtitle on top of both login screens (Figma «Вход»).
class AuthHeader extends StatelessWidget {
  const AuthHeader({required this.title, required this.subtitle, super.key});

  final String title;
  final Widget subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ponytail: text instead of the logo asset — export it from Figma
        // (node 79:11022) when the MCP quota allows.
        Text('ZEUS', style: ZeusTextStyles.heading1),
        const SizedBox(height: 12),
        Text(
          title,
          style: ZeusTextStyles.heading2,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        DefaultTextStyle(
          style: ZeusTextStyles.caption.copyWith(
            color: ZeusColors.textSecondary,
          ),
          textAlign: TextAlign.center,
          child: subtitle,
        ),
      ],
    );
  }
}
