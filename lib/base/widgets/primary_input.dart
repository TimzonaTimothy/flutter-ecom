import 'package:flutter/material.dart';

import '../res/styles/app_styles.dart';

class PrimaryInput extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final double? horizontalPadding;
  final double? verticalPadding;
  final bool hasBackground;
  final TextInputType keyboardType;
  final int? maxLength;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final TextCapitalization textCapitalization;

  const PrimaryInput({
    super.key,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.horizontalPadding,
    this.verticalPadding,
    this.hasBackground = true,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<PrimaryInput> createState() => _PrimaryInputState();
}

class _PrimaryInputState extends State<PrimaryInput> {
  late bool _obscureText;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  void _toggleObscure() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

   void _validate(String value) {
    if (widget.validator != null) {
      setState(() {
        _errorText = widget.validator!(value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Styling comes from the app's InputDecorationTheme (filled surface,
    // hairline border, ink focus ring).
    return TextFormField(
      textAlignVertical: TextAlignVertical.center,
      validator: widget.validator,
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autocorrect: !widget.obscureText &&
          widget.keyboardType != TextInputType.emailAddress,
      enableSuggestions: !widget.obscureText,
      onFieldSubmitted: widget.onSubmitted,
      style: AppType.label.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        counterText: '',
        hintText: widget.hintText,
        suffixIcon: widget.obscureText
            ? IconButton(
                tooltip: _obscureText ? 'Show password' : 'Hide password',
                icon: Icon(
                  _obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppStyles.inkSecondary,
                ),
                onPressed: _toggleObscure,
              )
            : null,
      ),
      onChanged: _validate,
      onEditingComplete: () => _validate(widget.controller.text),
    );
  }
}
