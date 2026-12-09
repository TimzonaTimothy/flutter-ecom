/// Field validators shared by the auth screens.
class AuthValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  // Letters from any language (incl. accents such as Adébáyọ̀), spaces,
  // hyphens, apostrophes and dots: O'Brien, Ade-Ola, St. John.
  static final _name = RegExp(r"^[\p{L}\p{M}][\p{L}\p{M}' .\-]*$", unicode: true);

  /// Matches the backend's CustomPasswordValidator.
  static const minPasswordLength = 6;

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(v)) return 'Enter a valid email, like name@example.com';
    return null;
  }

  static String? name(String? value, String field) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your $field';
    if (!_name.hasMatch(v)) return 'Use letters only (hyphens and apostrophes are fine)';
    return null;
  }

  /// For sign-in: don't enforce rules, just require something.
  static String? requiredPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Enter your password' : null;

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Choose a password';
    if (value.length < minPasswordLength) {
      return 'Use at least $minPasswordLength characters';
    }
    return null;
  }

  static String? Function(String?) confirm(String Function() original) =>
      (value) => value != original() ? "Passwords don't match" : null;
}
