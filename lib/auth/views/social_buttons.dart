import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../base/res/styles/app_styles.dart';
import '../../base/utils/snackbar.dart';
import '../service/social_sign_in.dart';

const _googleLogo =
    '<svg viewBox="0 0 48 48"><path fill="#FFC107" d="M43.611 20.083H42V20H24v8h11.303c-1.649 4.657-6.08 8-11.303 8-6.627 0-12-5.373-12-12s5.373-12 12-12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 12.955 4 4 12.955 4 24s8.955 20 20 20 20-8.955 20-20c0-1.341-.138-2.65-.389-3.917z"/><path fill="#FF3D00" d="M6.306 14.691l6.571 4.819C14.655 15.108 18.961 12 24 12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 16.318 4 9.656 8.337 6.306 14.691z"/><path fill="#4CAF50" d="M24 44c5.166 0 9.86-1.977 13.409-5.192l-6.19-5.238A11.91 11.91 0 0 1 24 36c-5.202 0-9.619-3.317-11.283-7.946l-6.522 5.025C9.505 39.556 16.227 44 24 44z"/><path fill="#1976D2" d="M43.611 20.083H42V20H24v8h11.303a12.04 12.04 0 0 1-4.087 5.571l.003-.002 6.19 5.238C36.971 39.205 44 34 44 24c0-1.341-.138-2.65-.389-3.917z"/></svg>';

/// "or" divider plus Continue with Google (and Apple on iPhone/iPad).
/// Used on both sign-in and sign-up: the same buttons create the account
/// the first time.
class SocialSignInButtons extends StatefulWidget {
  const SocialSignInButtons({super.key, this.beforeSignIn});

  /// Runs before the provider opens (sign-up saves the invite code here).
  final Future<void> Function()? beforeSignIn;

  @override
  State<SocialSignInButtons> createState() => _SocialSignInButtonsState();
}

class _SocialSignInButtonsState extends State<SocialSignInButtons> {
  String? _busy; // 'google' | 'apple'

  Future<void> _run(String which, Future<String?> Function() signIn) async {
    if (_busy != null) return;
    setState(() => _busy = which);
    await widget.beforeSignIn?.call();
    final error = await signIn();
    if (!mounted) return;
    setState(() => _busy = null);
    if (error != null) showFailureSnackbar(error);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppStyles.hairline)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('or', style: AppType.meta),
            ),
            const Expanded(child: Divider(color: AppStyles.hairline)),
          ],
        ),
        const SizedBox(height: 14),
        _ProviderButton(
          label: 'Continue with Google',
          icon: SvgPicture.string(_googleLogo, width: 20, height: 20),
          busy: _busy == 'google',
          onTap: () => _run('google', SocialSignIn.google),
        ),
        if (SocialSignIn.showApple) ...[
          const SizedBox(height: 10),
          _ProviderButton(
            label: 'Continue with Apple',
            icon: const Icon(Icons.apple, size: 22, color: Colors.white),
            busy: _busy == 'apple',
            dark: true,
            onTap: () => _run('apple', SocialSignIn.apple),
          ),
        ],
      ],
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.icon,
    required this.busy,
    required this.onTap,
    this.dark = false,
  });

  final String label;
  final Widget icon;
  final bool busy;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : AppStyles.ink;
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: busy ? null : onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: dark ? Colors.black : AppStyles.surface,
          foregroundColor: fg,
          side: BorderSide(color: dark ? Colors.black : AppStyles.hairline),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radiusPill)),
        ),
        child: busy
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 10),
                  Text(label, style: AppType.label.copyWith(color: fg)),
                ],
              ),
      ),
    );
  }
}
