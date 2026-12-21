import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Both login screens (Figma «Вход», 109 / 116–118): logo, title and
/// subtitle on the light background, then a white sheet with rounded top
/// corners holding [field] in the middle and [footer] at the bottom.
/// Scrolls only when the keyboard leaves too little room.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.subtitle,
    required this.field,
    required this.footer,
    super.key,
  });

  static const background = Color(0xFFF8FAFD);

  final String title;
  final Widget subtitle;
  final Widget field;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  AuthHeader(title: title, subtitle: subtitle),
                  const SizedBox(height: 12),
                  Expanded(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: ZeusColors.surfaceCard,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x0D000000),
                            offset: Offset(0, -7),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                      child: Padding(
                        // The card runs under the navigation bar; the
                        // button stays above it (0 once the keyboard is up).
                        padding: EdgeInsets.fromLTRB(
                          20,
                          16,
                          20,
                          16 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: Column(
                          children: [
                            Expanded(child: Center(child: field)),
                            const SizedBox(height: 16),
                            ...footer,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo + title + subtitle (Figma 79:11021).
class AuthHeader extends StatelessWidget {
  const AuthHeader({required this.title, required this.subtitle, super.key});

  final String title;
  final Widget subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 40, child: FittedBox(child: ZeusLogo())),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.heading2.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              height: 28 / 22,
              color: ZeusColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          DefaultTextStyle(
            style: ZeusTextStyles.caption.copyWith(
              color: const Color(0xFF515151),
              height: 15 / 12,
            ),
            textAlign: TextAlign.center,
            child: subtitle,
          ),
        ],
      ),
    );
  }
}
