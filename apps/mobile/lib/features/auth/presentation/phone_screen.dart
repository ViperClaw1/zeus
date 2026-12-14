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

/// Step 1 of login. [mode]: `client` (default) or `partner` — a separate
/// endpoint, the code is not sent to numbers without a partner (spec auth).
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({required this.mode, super.key});

  final Role mode;

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _digits = TextEditingController();
  AppFailure? _failure;
  bool _agreed = false;

  bool get _complete => _digits.text.length == 10;
  bool get _canSubmit => _complete && _agreed;
  String get _phone => '+7${_digits.text}';

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final failure = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(_phone, widget.mode);
    if (!mounted) return;
    setState(() => _failure = failure);
    if (failure != null) return;
    await context.push(
      Uri(
        path: '/login/code',
        queryParameters: {'phone': _phone, 'mode': widget.mode.name},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    final partner = widget.mode == Role.partner;

    return AuthLayout(
      title: partner ? l10n.phoneTitlePartner : l10n.phoneTitle,
      subtitle: Text(l10n.phoneSubtitle),
      field: DigitsField(
        fieldKey: const Key('phone'),
        controller: _digits,
        length: 10,
        prefix: '+7',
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
        TextButton(
          onPressed: () => context.go(partner ? '/login' : '/login/partner'),
          child: Text(partner ? l10n.switchToClient : l10n.switchToPartner),
        ),
      ],
    );
  }
}
