import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Barrier button next to the station name (Figma 248:398, 58×56).
class BarrierButton extends StatelessWidget {
  const BarrierButton({required this.phones, super.key});

  final List<String> phones;

  static const _radius = BorderRadius.all(Radius.circular(16.7));

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: _radius,
      // Figma: y 10.3, blur σ 17.9 (Flutter blurRadius = 2σ), black 5 %.
      boxShadow: [
        BoxShadow(
          color: Color(0x0D000000),
          offset: Offset(0, 10.3),
          blurRadius: 35.8,
        ),
      ],
    ),
    child: Material(
      color: ZeusColors.surfaceCard,
      borderRadius: _radius,
      child: InkWell(
        borderRadius: _radius,
        onTap: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: ZeusColors.surfaceCard,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => BarrierSheet(phones: phones),
        ),
        child: Semantics(
          button: true,
          label: AppLocalizations.of(context).barrierOpen,
          child: const SizedBox(
            width: 58,
            height: 56,
            child: Center(child: ZeusIcon(ZeusIcons.barrier, size: 34)),
          ),
        ),
      ),
    ),
  );
}

/// «Открыть шлагбаум» (Figma 248:638 several numbers — a tap calls,
/// 248:951 one number + «Позвонить», 248:783 no number yet). A neutral phone
/// icon instead of the operator logo (decided 2026-12-12).
class BarrierSheet extends StatelessWidget {
  const BarrierSheet({required this.phones, super.key});

  final List<String> phones;

  static Future<void> _call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: phone));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final single = phones.length == 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 72.5,
                height: 3,
                decoration: BoxDecoration(
                  color: ZeusColors.borderDefault,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.barrierOpen, style: ZeusTextStyles.heading2),
            const SizedBox(height: 4),
            Text(
              l10n.barrierHint,
              style: ZeusTextStyles.body.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: phones.isEmpty
                  ? const Align(
                      alignment: Alignment.topCenter,
                      child: _NoPhone(),
                    )
                  : ListView.separated(
                      itemCount: phones.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _PhoneRow(
                        phone: phones[i],
                        // One number has its own «Позвонить» button.
                        onTap: single ? null : () => _call(phones[i]),
                      ),
                    ),
            ),
            if (single) ...[
              const SizedBox(height: 16),
              ZeusButton(
                label: l10n.call,
                trailing: const ZeusIcon(
                  ZeusIcons.phone,
                  color: ZeusColors.brandCyan,
                ),
                onPressed: () => _call(phones.single),
              ),
            ],
            const SizedBox(height: 16),
            ZeusButton(
              label: l10n.cancel,
              type: ZeusButtonType.outline,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// «+77001234567» → «+7 700 123 45 67»; anything else as is.
String formatPhone(String p) {
  final m = RegExp(r'^\+7(\d{3})(\d{3})(\d{2})(\d{2})$').firstMatch(p);
  return m == null ? p : '+7 ${m[1]} ${m[2]} ${m[3]} ${m[4]}';
}

class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.phone, required this.onTap});

  final String phone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: ZeusColors.surfaceInput,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 24,
              child: Center(child: ZeusIcon(ZeusIcons.phone)),
            ),
            const SizedBox(width: 8),
            Text(
              formatPhone(phone),
              style: ZeusTextStyles.bodyLarge.copyWith(
                fontSize: 17,
                height: 22 / 17,
                color: ZeusColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NoPhone extends StatelessWidget {
  const _NoPhone();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.barrierNoPhoneTitle, style: ZeusTextStyles.bodyLarge),
          const SizedBox(height: 4),
          Text(
            l10n.barrierNoPhone,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
