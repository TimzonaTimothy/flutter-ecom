/// App-wide facts shown in Settings, Invite Friends and the legal pages.
/// Keep [version] in sync with `version:` in pubspec.yaml.
class AppInfo {
  AppInfo._();

  static const name = 'Zona Shop';
  static const version = '1.0.0';
  static const build = '1';

  /// Where friends can get the app (store listing or landing page).
  /// Empty until the app is published; invites then go out without a link.
  static const shareUrl = '';

  /// Support channels shown in Help Center > Contact Us. Each one is hidden
  /// while empty, so nothing fake is ever shown to customers.
  static const supportEmail = '';
  static const supportPhone = ''; // e.g. '+2348012345678'
  static const supportWhatsApp = ''; // digits only, e.g. '2348012345678'
}
