import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/auth_header.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/digits_field.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Step 2 of login: SMS code, resend after 60 s (spec auth). A successful
/// verify updates the session and the router redirect leaves this screen.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({required this.phone, super.key});

  static const codeLength = 6;
  static const resendDelay = Duration(seconds: 60);

  final String phone;

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _code = TextEditingController();
  AppFailure? _failure;
  Timer? _timer;
  int _secondsLeft = 0;

  AuthController get _auth => ref.read(authControllerProvider.notifier);
  bool get _complete => _code.text.length == CodeScreen.codeLength;

  @override
  void initState() {
    super.initState();
    _startCountdown(CodeScreen.resendDelay);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown(Duration duration) {
    _timer?.cancel();
    setState(() => _secondsLeft = duration.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _verify() async {
    final failure = await _auth.verify(widget.phone, _code.text);
    if (mounted) setState(() => _failure = failure);
  }

  Future<void> _resend() async {
    final failure = await _auth.requestOtp(
      widget.phone,
      AppLocalizations.of(context).localeName,
    );
    if (!mounted) return;
    setState(() => _failure = failure);
    _startCountdown(switch (failure) {
      RateLimitedFailure(:final retryAfter) => retryAfter,
      _ => CodeScreen.resendDelay,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    final phone = widget.phone;
    final code = phone.startsWith('+996') ? '+996' : '+7';
    final masked = '$code ••• ••• •• ${phone.substring(phone.length - 2)}';

    return AuthLayout(
      title: l10n.codeTitle,
      subtitle: Column(
        children: [
          _highlighted(
            l10n.codeSubtitle(masked),
            masked,
            const TextStyle(fontWeight: FontWeight.w600),
          ),
          GestureDetector(
            onTap: context.pop,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                l10n.changeNumber,
                style: ZeusTextStyles.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ZeusColors.actionLink,
                  decoration: TextDecoration.underline,
                  decorationColor: ZeusColors.actionLink,
                ),
              ),
            ),
          ),
        ],
      ),
      field: DigitsField(
        fieldKey: const Key('code'),
        controller: _code,
        length: CodeScreen.codeLength,
        gap: 17.23,
        autofillHints: const [AutofillHints.oneTimeCode],
        errorText: _failure?.message(l10n),
        onChanged: (_) {
          setState(() => _failure = null);
          if (_complete && !busy) unawaited(_verify());
        },
      ),
      footer: [
        SizedBox(
          height: 30,
          child: Center(
            child: _ResendRow(
              secondsLeft: _secondsLeft,
              onResend: busy ? null : _resend,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ZeusButton(
          label: l10n.next,
          loading: busy,
          onPressed: _complete ? _verify : null,
        ),
      ],
    );
  }
}

/// [text] with its first [part] in [accent] (Figma: the phone, the seconds).
Widget _highlighted(String text, String part, TextStyle accent) {
  final at = text.indexOf(part);
  if (at < 0) return Text(text, textAlign: TextAlign.center);
  return Text.rich(
    TextSpan(
      children: [
        TextSpan(text: text.substring(0, at)),
        TextSpan(text: part, style: accent),
        TextSpan(text: text.substring(at + part.length)),
      ],
    ),
    textAlign: TextAlign.center,
  );
}

class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.secondsLeft, required this.onResend});

  final int secondsLeft;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = ZeusTextStyles.caption.copyWith(
      color: const Color(0xFF6E6E76),
    );
    final link = ZeusTextStyles.caption.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: ZeusColors.actionLink,
    );
    if (secondsLeft > 0) {
      return DefaultTextStyle(
        style: style,
        child: _highlighted(
          l10n.resendIn(secondsLeft),
          l10n.secondsShort(secondsLeft),
          link,
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${l10n.noCode} ', style: style),
        GestureDetector(
          onTap: onResend,
          child: Text(l10n.resend, style: link),
        ),
      ],
    );
  }
}
