import 'package:flutter/material.dart';
import 'package:zeus_admin/app/adaptive.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Form dialog (656:16920): title, fields, «Отмена» and [submitLabel].
/// [onSubmit] null — the form isn't ready. Closes once it is done;
/// a failure stays inside, so nothing typed is lost.
/// A step of a longer form: [onNext] instead of [onSubmit], [onBack] instead
/// of «Отмена». [confirm] — asked before [onSubmit] for an action that can't
/// be taken back; a «no» keeps the form open.
class FormDialog extends StatefulWidget {
  const FormDialog({
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.onSubmit,
    required this.child,
    this.confirm,
    this.onNext,
    this.onBack,
    this.width = 720,
    super.key,
  });

  final String title;
  final String subtitle;
  final String submitLabel;
  final Future<void> Function()? onSubmit;
  final Future<bool> Function()? confirm;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final Widget child;
  final double width;

  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
  bool _busy = false;
  AppFailure? _failure;

  Future<void> _submit() async {
    if (widget.confirm case final ask? when !await ask()) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await widget.onSubmit!();
      if (mounted) Navigator.of(context).pop();
    } on AppFailure catch (f) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failure = f;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pad = Adaptive.isPhone(context) ? 20.0 : 28.0;
    return Dialog(
      // A phone: almost the whole width.
      insetPadding: Adaptive.isPhone(context)
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 24)
          : null,
      backgroundColor: ZeusColors.surfaceCard,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SizedBox(
        width: widget.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(pad, 24, pad, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(widget.title, style: ZeusTextStyles.heading1),
                    Text(
                      widget.subtitle,
                      style: ZeusTextStyles.body.copyWith(
                        color: ZeusColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    widget.child,
                    if (_failure case final f?) ...[
                      const SizedBox(height: 16),
                      Text(
                        f.message(l),
                        style: ZeusTextStyles.body.copyWith(
                          color: ZeusColors.statusError,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              color: ZeusColors.surfaceInput,
              padding: EdgeInsets.symmetric(horizontal: pad, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 12,
                children: [
                  ZeusAdminButton(
                    label: widget.onBack == null ? l.cancel : l.back,
                    type: ZeusAdminButtonType.secondary,
                    onPressed:
                        widget.onBack ?? () => Navigator.of(context).pop(),
                  ),
                  Flexible(
                    child: ZeusAdminButton(
                      label: widget.submitLabel,
                      onPressed:
                          widget.onNext ??
                          (_busy || widget.onSubmit == null ? null : _submit),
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

/// Caption above a field, [error] under it.
class LabeledField extends StatelessWidget {
  const LabeledField({
    required this.label,
    required this.child,
    this.error,
    super.key,
  });

  final String label;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Text(label, style: ZeusTextStyles.label),
      child,
      if (error case final text?)
        Text(
          text,
          style: ZeusTextStyles.caption.copyWith(color: ZeusColors.statusError),
        ),
    ],
  );
}
