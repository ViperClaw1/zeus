import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/auth_header.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/digits_field.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/terms_checkbox.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Supported numbers (contract `Phone`): code and digits after it.
enum PhoneCountry {
  kz('+7', 10),
  kg('+996', 9);

  const PhoneCountry(this.code, this.digits);

  final String code;
  final int digits;

  String label(AppLocalizations l10n) => switch (this) {
    kz => l10n.countryKz,
    kg => l10n.countryKg,
  };
}

/// Step 1 of login. One login for everyone: the server decides whether the
/// number is a client or a partner bound by the admin (spec auth).
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _digits = TextEditingController();
  PhoneCountry _country = PhoneCountry.kz;
  AppFailure? _failure;
  bool _agreed = false;

  bool get _complete => _digits.text.length == _country.digits;
  bool get _canSubmit => _complete && _agreed;
  String get _phone => '${_country.code}${_digits.text}';

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  void _setCountry(PhoneCountry country) => setState(() {
    _country = country;
    _failure = null;
    final text = _digits.text;
    if (text.length > country.digits) {
      _digits.text = text.substring(0, country.digits);
    }
  });

  Future<void> _submit() async {
    final failure = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(_phone);
    if (!mounted) return;
    setState(() => _failure = failure);
    if (failure != null) return;
    await context.push(
      Uri(path: '/login/code', queryParameters: {'phone': _phone}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;

    return AuthLayout(
      title: l10n.phoneTitle,
      subtitle: Text(l10n.phoneSubtitle),
      field: DigitsField(
        fieldKey: const Key('phone'),
        controller: _digits,
        length: _country.digits,
        prefix: PopupMenuButton<PhoneCountry>(
          key: const Key('country'),
          initialValue: _country,
          onSelected: _setCountry,
          itemBuilder: (_) => [
            for (final c in PhoneCountry.values)
              PopupMenuItem(
                value: c,
                child: Text('${c.code} ${c.label(l10n)}'),
              ),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_country.code),
              const Icon(Icons.arrow_drop_down, color: ZeusColors.textPrimary),
            ],
          ),
        ),
        autofillHints: const [AutofillHints.telephoneNumberNational],
        errorText: _failure?.message(l10n),
        onChanged: (_) => setState(() => _failure = null),
        onSubmitted: (_) => _canSubmit ? _submit() : null,
      ),
      footer: [
        TermsCheckbox(
          value: _agreed,
          onChanged: (v) => setState(() => _agreed = v),
        ),
        const SizedBox(height: 16),
        ZeusButton(
          label: l10n.next,
          loading: busy,
          onPressed: _canSubmit ? _submit : null,
        ),
      ],
    );
  }
}
