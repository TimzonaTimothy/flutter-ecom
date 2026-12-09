import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-level app preferences (not synced to the account).
class AppSettings {
  AppSettings._();

  static const _hapticsKey = 'settings_haptics_enabled';

  /// Vibration feedback on toasts and other interactions.
  static final haptics = true.obs;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    haptics.value = prefs.getBool(_hapticsKey) ?? true;
  }

  static Future<void> setHaptics(bool enabled) async {
    haptics.value = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, enabled);
  }
}
