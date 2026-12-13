import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/auth/presentation/auth_controller.dart';
import 'package:zeus_admin/features/auth/presentation/widgets/code_boxes.dart';
import 'package:zeus_admin/features/auth/presentation/widgets/login_layout.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Login step 2 (356:3923): SMS code, resend after 60 s (spec auth). A
/// successful verify flips the session and the router leaves this screen.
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
    final failure = await _auth.requestOtp(widget.phone);
    if (!mounted) return;
    setState(() => _failure = failure);
    _startCountdown(switch (failure) {
      RateLimitedFailure(:final retryAfter) => retryAfter,
      _ => CodeScreen.resendDelay,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;
    final p = widget.phone; // +7XXXXXXXXXX
    final masked = '+7 ${p.substring(2, 5)} ••• •• ${p.substring(10)}';
    final failure = _failure;
    return LoginLayout(
      top: _BackChip(label: l.back, onTap: context.pop),
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoginTitle(
            title: l.codeTitle,
            subtitle: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${l.codeSentTo(masked)} · '),
                InkWell(
                  onTap: context.pop,
                  child: Text(
                    l.changeNumber,
                    style: ZeusTextStyles.bodyLarge.copyWith(
                      fontSize: 18,
                      height: 26 / 18,
                      fontWeight: FontWeight.w600,
                      color: ZeusColors.actionLink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          CodeBoxes(
            controller: _code,
            error: failure != null,
            onChanged: (_) {
              setState(() => _failure = null);
              if (_complete && !busy) unawaited(_verify());
            },
          ),
          const SizedBox(height: 16),
          _Status(
            failure: failure?.message(l),
            secondsLeft: _secondsLeft,
            onResend: busy ? null : _resend,
          ),
          const SizedBox(height: 16),
          ZeusButton(
            label: l.signIn,
            loading: busy,
            trailing: const ZeusIcon(
              ZeusIcons.arrowCircleRight,
              size: 22,
              color: ZeusColors.surfaceCard,
            ),
            onPressed: _complete ? _verify : null,
          ),
          const SizedBox(height: 20),
          _Warning(text: l.codeWarning),
        ],
      ),
    );
  }
}

/// `0:54`.
String formatCountdown(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Under the cells: the error, else the resend countdown, else «Отправить
/// код повторно».
class _Status extends StatelessWidget {
  const _Status({
    required this.failure,
    required this.secondsLeft,
    required this.onResend,
  });

  final String? failure;
  final int secondsLeft;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = failure;
    final caption = ZeusTextStyles.caption.copyWith(
      color: ZeusColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (error != null)
          Text(
            error,
            style: caption.copyWith(color: ZeusColors.statusError),
          )
        else if (secondsLeft > 0)
          Text.rich(
            TextSpan(
              text: '${l.resendIn} ',
              children: [
                TextSpan(
                  text: formatCountdown(secondsLeft),
                  style: const TextStyle(color: ZeusColors.actionLink),
                ),
              ],
            ),
            style: caption,
          ),
        if (secondsLeft <= 0)
          TextButton(
            onPressed: onResend,
            child: Text(
              l.resend,
              style: ZeusTextStyles.label.copyWith(
                color: ZeusColors.actionLink,
              ),
            ),
          ),
      ],
    );
  }
}

class _BackChip extends StatelessWidget {
  const _BackChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onTap,
    style: TextButton.styleFrom(
      backgroundColor: ZeusColors.surfaceInput,
      foregroundColor: ZeusColors.textPrimary,
      textStyle: ZeusTextStyles.label,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    icon: const ZeusIcon(ZeusIcons.arrowLeft, size: 16),
    label: Text(label),
  );
}

class _Warning extends StatelessWidget {
  const _Warning({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: ZeusColors.surfaceInput,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const ZeusIcon(
          ZeusIcons.shieldTick,
          size: 16,
          color: ZeusColors.statusSuccessText,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
