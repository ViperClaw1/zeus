import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/failure_message.dart';
import 'package:zeus_mobile/features/auth/presentation/widgets/auth_header.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Step 2 of login: SMS code, resend after 60 s (spec auth). A successful
/// verify updates the session and the router redirect leaves this screen.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({required this.phone, required this.mode, super.key});

  static const codeLength = 6;
  static const resendDelay = Duration(seconds: 60);

  final String phone;
  final Role mode;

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
    final failure = await _auth.verify(widget.phone, _code.text, widget.mode);
    if (mounted) setState(() => _failure = failure);
  }

  Future<void> _resend() async {
    final failure = await _auth.requestOtp(widget.phone, widget.mode);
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
    final masked =
        '+7 ••• ••• •• ${widget.phone.substring(widget.phone.length - 2)}';
    final failed = _failure != null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AuthHeader(
              title: l10n.codeTitle,
              subtitle: Column(
                children: [
                  Text(l10n.codeSubtitle(masked)),
                  _LinkButton(label: l10n.changeNumber, onTap: context.pop),
                ],
              ),
            ),
            const SizedBox(height: 40),
            TextField(
              key: const Key('code'),
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              textAlign: TextAlign.center,
              style: ZeusTextStyles.heading1.copyWith(
                letterSpacing: 16,
                color: failed ? ZeusColors.statusError : ZeusColors.textPrimary,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(CodeScreen.codeLength),
              ],
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                counterText: '',
              ),
              onChanged: (_) {
                setState(() => _failure = null);
                if (_complete && !busy) unawaited(_verify());
              },
            ),
            if (failed)
              Text(
                _failure!.message(l10n),
                textAlign: TextAlign.center,
                style: ZeusTextStyles.caption.copyWith(
                  color: ZeusColors.statusError,
                ),
              ),
            const SizedBox(height: 32),
            _ResendRow(
              secondsLeft: _secondsLeft,
              onResend: busy ? null : _resend,
            ),
            const SizedBox(height: 12),
            ZeusButton(
              label: l10n.next,
              loading: busy,
              onPressed: _complete ? _verify : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.secondsLeft, required this.onResend});

  final int secondsLeft;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = ZeusTextStyles.caption.copyWith(
      color: ZeusColors.textSecondary,
    );
    if (secondsLeft > 0) {
      return Text(
        l10n.resendIn(secondsLeft),
        textAlign: TextAlign.center,
        style: style,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.noCode, style: style),
        _LinkButton(label: l10n.resend, onTap: onResend),
      ],
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text(
      label,
      style: ZeusTextStyles.caption.copyWith(color: ZeusColors.actionLink),
    ),
  );
}
