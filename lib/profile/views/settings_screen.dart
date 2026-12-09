import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/app_routes.dart';
import '../../base/utils/app_settings.dart';
import '../../base/utils/snackbar.dart';
import 'profile_tiles.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _clearImageCache() {
    final cache = PaintingBinding.instance.imageCache;
    final mb = cache.currentSizeBytes / (1024 * 1024);
    cache
      ..clear()
      ..clearLiveImages();
    showSuccessSnackbar(mb >= 0.1
        ? 'Cleared ${mb.toStringAsFixed(1)} MB of cached images'
        : 'Image cache is already empty');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          const ProfileSectionHeader('Account'),
          ProfileGroup(children: [
            ProfileTile(
              icon: Icons.person_outline,
              title: 'Edit profile',
              onTap: () => Get.toNamed(RouteNames.editProfile),
            ),
            ProfileTile(
              icon: Icons.lock_outline,
              title: 'Change password',
              onTap: () => Get.toNamed(RouteNames.passwordManager),
            ),
            ProfileTile(
              icon: Icons.location_on_outlined,
              title: 'Shipping addresses',
              onTap: () => Get.toNamed(RouteNames.addresses),
            ),
          ]),
          const ProfileSectionHeader('Preferences'),
          ProfileGroup(children: [
            ProfileTile(
              icon: Icons.notifications_none,
              title: 'Notifications',
              onTap: () => Get.toNamed(RouteNames.notificationSettings),
            ),
            Obx(() => ProfileTile(
                  icon: Icons.vibration,
                  title: 'Haptic feedback',
                  subtitle: 'Vibrate on alerts and confirmations',
                  trailing: Switch.adaptive(
                    activeTrackColor: AppStyles.primaryColor,
                    value: AppSettings.haptics.value,
                    onChanged: AppSettings.setHaptics,
                  ),
                  onTap: () => AppSettings.setHaptics(!AppSettings.haptics.value),
                )),
          ]),
          const ProfileSectionHeader('Storage'),
          ProfileGroup(children: [
            ProfileTile(
              icon: Icons.cleaning_services_outlined,
              title: 'Clear image cache',
              subtitle: 'Reloads product photos fresh',
              trailing: const SizedBox.shrink(),
              onTap: _clearImageCache,
            ),
          ]),
          const ProfileSectionHeader('About'),
          ProfileGroup(children: [
            ProfileTile(
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              onTap: () => Get.toNamed(RouteNames.terms),
            ),
            ProfileTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () => Get.toNamed(RouteNames.privacyPolicy),
            ),
            const ProfileTile(
              icon: Icons.info_outline,
              title: 'App version',
              trailing: Text('${AppInfo.version} (${AppInfo.build})'),
            ),
          ]),
        ],
      ),
    );
  }
}
