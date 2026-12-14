import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Digit input of «Вход» (Figma 109, 116–118): typed digits, a blue caret,
/// then faint «0» placeholders up to [length]. A transparent [TextField]
/// underneath takes the input; the visible row is drawn on top of it.
/// Focus is kept while the screen is on top, so the keyboard stays.
class DigitsField extends StatefulWidget {
  const DigitsField({
    required this.fieldKey,
    required this.controller,
    required this.length,
    this.prefix,
    this.gap = 2.83,
    this.errorText,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.locked = false,
    super.key,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final int length;

  /// Left of the digits, in the digit style (the country code selector).
  final Widget? prefix;
  final double gap;

  /// Shown in red under the digits; also turns the digits red.
  final String? errorText;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Input is ignored but focus and the keyboard stay (`readOnly` would
  /// close the keyboard).
  final bool locked;

  @override
  State<DigitsField> createState() => _DigitsFieldState();
}

class _DigitsFieldState extends State<DigitsField> with WidgetsBindingObserver {
  static final TextStyle _style = ZeusTextStyles.heading1.copyWith(
    fontSize: 28.33,
    fontWeight: FontWeight.w500,
    height: 36 / 28.33,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  static const _placeholder = Color(0x1A0A0B0B);

  /// Same rhythm as the system text cursor.
  static const _blink = Duration(milliseconds: 500);

  final _focus = FocusNode();
  Timer? _blinkTimer;
  bool _caretOn = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_redraw);
    _focus.addListener(_keepFocus);
    WidgetsBinding.instance.addObserver(this);
    _restartBlink();
    // utofocus alone misses a cold start: the Android window gets input
    // focus after the first frame, so the keyboard request is dropped.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusAndShow());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _focusAndShow();
  }

  void _focusAndShow() {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (!_focus.hasFocus) return _focus.requestFocus();
    unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _blinkTimer?.cancel();
    widget.controller.removeListener(_redraw);
    _focus.dispose();
    super.dispose();
  }

  /// Typing shows the caret at once, then it blinks again.
  void _redraw() => setState(_restartBlink);

  void _restartBlink() {
    _caretOn = true;
    _blinkTimer?.cancel();
    _blinkTimer = Timer.periodic(
      _blink,
      (_) => setState(() => _caretOn = !_caretOn),
    );
  }

  void _keepFocus() {
    if (_focus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusAndShow());
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final error = widget.errorText;
    final color = error == null
        ? ZeusColors.textPrimary
        : ZeusColors.statusError;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.prefix case final prefix?) ...[
              DefaultTextStyle(
                style: _style.copyWith(color: color),
                child: prefix,
              ),
              const SizedBox(width: 22.67),
            ],
            _digits(text, color),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(
            error,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.statusError,
            ),
          ),
        ],
      ],
    );
  }

  Widget _digits(String text, Color color) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: TextField(
          key: widget.fieldKey,
          controller: widget.controller,
          focusNode: _focus,
          autofocus: true,
          expands: true,
          maxLines: null,
          showCursor: false,
          enableInteractiveSelection: false,
          keyboardType: TextInputType.number,
          autofillHints: widget.autofillHints,
          style: const TextStyle(color: Colors.transparent),
          inputFormatters: [
            TextInputFormatter.withFunction(
              (old, next) => widget.locked ? old : next,
            ),
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(widget.length),
          ],
          decoration: const InputDecoration.collapsed(hintText: null),
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
        ),
      ),
      IgnorePointer(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) SizedBox(width: widget.gap),
              if (i == text.length) ...[
                Container(
                  width: 2,
                  height: 34,
                  color: _caretOn ? ZeusColors.actionLink : Colors.transparent,
                ),
                SizedBox(width: widget.gap),
              ],
              Text(
                i < text.length ? text[i] : '0',
                style: _style.copyWith(
                  color: i < text.length ? color : _placeholder,
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
