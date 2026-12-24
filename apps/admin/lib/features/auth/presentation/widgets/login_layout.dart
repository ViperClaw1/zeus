import 'package:flutter/material.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Admin Web · 00 Вход» (356:3814, 356:3923): hero on the left, the white
/// form card on the right. [top] sits in the card's top row («Назад»),
/// [form] in its vertical middle.
///
/// Not built from the mockup: the carousel dots (one slide), the demo pins
/// and «24 станции онлайн» card over the photo (made-up numbers), the
/// language picker (browser locale), the support phone and the help link
/// (no contacts yet). Narrower than [Adaptive.desktop] — the card alone.
class LoginLayout extends StatelessWidget {
  const LoginLayout({required this.form, this.top, super.key});

  final Widget form;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final desktop = Adaptive.isDesktop(context);
    final phone = Adaptive.isPhone(context);
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (desktop) const Expanded(flex: 1100, child: _Hero()),
          Expanded(
            flex: 820,
            child: Padding(
              padding: desktop
                  ? const EdgeInsets.fromLTRB(0, 40, 40, 40)
                  : EdgeInsets.all(phone ? 12 : 40),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ZeusColors.surfaceCard,
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      offset: Offset(0, 24),
                      blurRadius: 60,
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: phone ? 20 : 72,
                    vertical: phone ? 24 : 56,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: top ?? const SizedBox(height: 36),
                      ),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(child: form),
                        ),
                      ),
                      Text(
                        l.copyright(DateTime.now().year),
                        style: ZeusTextStyles.caption.copyWith(
                          color: ZeusColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(96, 72, 40, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ZeusLogo is 90 px wide; the login logo is 123 px.
          Transform.scale(
            scale: 123 / 90,
            alignment: Alignment.topLeft,
            child: const ZeusLogo(),
          ),
          const SizedBox(height: 64 + 10),
          Text(
            l.loginHeadline,
            style: ZeusTextStyles.display.copyWith(
              fontSize: 60,
              height: 68 / 60,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l.loginTagline,
            style: ZeusTextStyles.bodyLarge.copyWith(
              fontSize: 20,
              height: 30 / 20,
              color: ZeusColors.textSecondary,
            ),
          ),
          const SizedBox(height: 40),
          Expanded(
            // The photo's own ratio: a low window shrinks it, never crops
            // the car.
            child: Align(
              alignment: Alignment.bottomLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 560),
                child: AspectRatio(
                  aspectRatio: 1928 / 1120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.asset(
                      'assets/login_hero.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Headline block of both login steps: optional badge, title, subtitle.
class LoginTitle extends StatelessWidget {
  const LoginTitle({
    required this.title,
    required this.subtitle,
    this.badge,
    super.key,
  });

  final String title;
  final Widget subtitle;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final chip = badge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chip != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0x2E45E0FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ZeusIcon(
                  ZeusIcons.shieldTick,
                  size: 16,
                  color: ZeusColors.actionLink,
                ),
                const SizedBox(width: 8),
                Text(
                  chip,
                  style: ZeusTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w500,
                    color: ZeusColors.actionLink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          title,
          style: ZeusTextStyles.display.copyWith(
            fontSize: 40,
            height: 48 / 40,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 12),
        DefaultTextStyle.merge(
          style: ZeusTextStyles.bodyLarge.copyWith(
            fontSize: 18,
            height: 26 / 18,
            color: ZeusColors.textSecondary,
          ),
          child: subtitle,
        ),
      ],
    );
  }
}
