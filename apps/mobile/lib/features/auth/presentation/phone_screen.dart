import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/auth_header.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/country_picker.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/digits_field.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/terms_checkbox.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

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
  bool _picking = false;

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
    _picking = false;
    _failure = null;
    final text = _digits.text;
    if (text.length > country.digits) {
      _digits.text = text.substring(0, country.digits);
    }
  });

  Future<void> _submit() async {
    final failure = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(_phone, AppLocalizations.of(context).localeName);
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
      // The field stays mounted (offstage) while picking: focus and the
      // keyboard stay.
      field: Stack(
        alignment: Alignment.center,
        children: [
          Visibility(
            visible: !_picking,
            maintainState: true,
            maintainAnimation: true,
            maintainFocusability: true,
            child: DigitsField(
              fieldKey: const Key('phone'),
              controller: _digits,
              length: _country.digits,
              locked: _picking,
              prefix: GestureDetector(
                key: const Key('country'),
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _picking = true),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_country.code),
                    const Icon(
                      Icons.arrow_drop_down,
                      color: ZeusColors.textPrimary,
                    ),
                  ],
                ),
              ),
              autofillHints: const [AutofillHints.telephoneNumberNational],
              errorText: _failure?.message(l10n),
              onChanged: (_) => setState(() => _failure = null),
              onSubmitted: (_) => _canSubmit ? _submit() : null,
            ),
          ),
          if (_picking)
            CountryPicker(selected: _country, onSelected: _setCountry),
        ],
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
