import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../res/styles/app_styles.dart';

/// One-time-code entry: a single hidden text field drawn as [length] boxes.
///
/// Unlike one field per box, this supports pasting the whole code, iOS/Android
/// one-time-code autofill from email or SMS, and backspace across boxes.
/// [onCompleted] fires when every box is filled.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    this.length = 4,
    this.onCompleted,
    this.autofocus = true,
    this.enabled = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;
  final bool enabled;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final code = widget.controller.text;
    if (code.length == widget.length && _focus.hasFocus) {
      widget.onCompleted?.call(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return Semantics(
      label: 'Verification code, ${widget.length} digits',
      textField: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _focus.requestFocus(),
        child: Stack(
          children: [
            // The real input: invisible, but focusable, pasteable and
            // autofillable.
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  enabled: widget.enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  showCursor: false,
                  enableInteractiveSelection: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    counterText: '',
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: Row(
                children: [
                  for (var i = 0; i < widget.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _box(i, code)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(int i, String code) {
    final filled = i < code.length;
    final active = _focus.hasFocus &&
        (i == code.length || (code.length == widget.length && i == widget.length - 1));
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppStyles.surface,
        borderRadius: BorderRadius.circular(AppStyles.radiusMd),
        border: Border.all(
          color: active ? AppStyles.ink : AppStyles.hairline,
          width: active ? 1.6 : 1,
        ),
        boxShadow: filled ? AppStyles.elevation1 : null,
      ),
      child: Text(
        filled ? code[i] : '',
        style: AppType.section.copyWith(fontSize: 24),
      ),
    );
  }
}

/// Counts down after a code is sent so users know when they can ask again.
class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({
    super.key,
    required this.onResend,
    this.cooldown = const Duration(seconds: 60),
    this.startCoolingDown = true,
  });

  /// Returns true when a new code was requested.
  final Future<bool> Function() onResend;
  final Duration cooldown;
  final bool startCoolingDown;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

class _ResendCodeButtonState extends State<ResendCodeButton> {
  int _left = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    if (widget.startCoolingDown) _start();
  }

  void _start() {
    _left = widget.cooldown.inSeconds;
    _tick();
  }

  void _tick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted || _left <= 0) return;
      setState(() => _left--);
      _tick();
    });
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    final ok = await widget.onResend();
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (ok) _start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _left > 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Didn't get a code? ",
            style: AppType.label.copyWith(
                color: AppStyles.inkSecondary, fontWeight: FontWeight.w500)),
        TextButton(
          onPressed: waiting || _sending ? null : _resend,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            disabledForegroundColor: AppStyles.inkTertiary,
          ),
          child: Text(
            _sending
                ? 'Sending…'
                : waiting
                    ? 'Resend in 0:${_left.toString().padLeft(2, '0')}'
                    : 'Resend code',
            style: AppType.label.copyWith(
              decoration: waiting ? null : TextDecoration.underline,
              color: waiting || _sending ? AppStyles.inkTertiary : AppStyles.ink,
            ),
          ),
        ),
      ],
    );
  }
}
