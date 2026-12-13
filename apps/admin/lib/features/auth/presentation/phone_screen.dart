import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/auth/presentation/auth_controller.dart';
import 'package:zeus_admin/features/auth/presentation/widgets/login_layout.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Login step 1 (356:3814): `+7` and 10 digits (spec auth). No terms
/// checkbox — the spec requires it for client and partner only.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _digits = TextEditingController();
  AppFailure? _failure;

  bool get _complete => _digits.text.length == 10;

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = '+7${_digits.text}';
    final failure = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(phone);
    if (!mounted) return;
    setState(() => _failure = failure);
    if (failure == null) {
      await context.push(
        Uri(path: '/login/code', queryParameters: {'phone': phone}).toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    final digitsStyle = ZeusTextStyles.heading1.copyWith(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.88,
    );
    return LoginLayout(
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoginTitle(
            badge: l.loginBadge,
            title: l.phoneTitle,
            subtitle: Text(l.phoneSubtitle),
          ),
          const SizedBox(height: 28),
          Text(
            l.phoneLabel,
            style: ZeusTextStyles.label.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('phone'),
            controller: _digits,
            autofocus: true,
            keyboardType: TextInputType.phone,
            style: digitsStyle,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 20,
              ),
              prefixIcon: _CountryCode(style: digitsStyle),
              hintText: '700 000 00 00',
              hintStyle: digitsStyle.copyWith(color: const Color(0xFFC9CED2)),
              border: _border(Colors.transparent),
              enabledBorder: _border(Colors.transparent),
              focusedBorder: _border(ZeusColors.textPrimary),
            ),
            onChanged: (_) => setState(() => _failure = null),
            onSubmitted: (_) => _complete && !busy ? _submit() : null,
          ),
          const SizedBox(height: 10),
          // Under the field, flush left (the decoration's helper is indented).
          Text(
            _failure?.message(l) ?? l.phoneHint,
            style: ZeusTextStyles.caption.copyWith(
              color: _failure == null
                  ? ZeusColors.textMuted
                  : ZeusColors.statusError,
            ),
          ),
          const SizedBox(height: 28),
          ZeusButton(
            label: l.getCode,
            loading: busy,
            trailing: const ZeusIcon(
              ZeusIcons.arrowCircleRight,
              size: 22,
              color: ZeusColors.surfaceCard,
            ),
            onPressed: _complete ? _submit : null,
          ),
        ],
      ),
    );
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: color, width: 1.5),
  );
}

/// `+7 |` before the digits; the mockup's country picker is +996 only.
class _CountryCode extends StatelessWidget {
  const _CountryCode({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 22, right: 4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('+7', style: style),
        const SizedBox(width: 18),
        Container(width: 1, height: 32, color: ZeusColors.borderDefault),
      ],
    ),
  );
}
