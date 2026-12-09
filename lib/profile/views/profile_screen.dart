import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/service/logout_helper.dart';
import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/app_routes.dart';
import '../controllers/profile_controller.dart';
import 'profile_tiles.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        backgroundColor: AppStyles.bgColor,
        elevation: 0,
        title: Text("Profile", style: AppStyles.headLineStyle2),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
              child: CircularProgressIndicator(color: AppStyles.primaryColor));
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value,
                    style:
                        AppStyles.headLineStyle4.copyWith(color: Colors.red)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.fetchUserProfile,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppStyles.primaryColor),
                  child: Text('Retry',
                      style: AppStyles.headLineStyle4
                          .copyWith(color: AppStyles.whiteColor)),
                ),
              ],
            ),
          );
        }
        final user = controller.userProfile.value;
        final name = user == null
            ? 'User'
            : "${user.firstName ?? ''} ${user.lastName ?? ''}".trim();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          children: [
            GestureDetector(
              onTap: () => Get.toNamed(RouteNames.editProfile),
              child: Column(
                children: [
                  _Avatar(url: user?.profilePicture, name: name),
                  const SizedBox(height: 10),
                  Text(name.isEmpty ? 'User' : name,
                      style: AppStyles.headLineStyle2),
                  Text(
                    user?.email ?? '',
                    style:
                        AppStyles.textStyle.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const ProfileSectionHeader('Account'),
            ProfileTile(
              icon: Icons.person_outline,
              title: 'Your Profile',
              onTap: () => Get.toNamed(RouteNames.editProfile),
            ),
            ProfileTile(
              icon: Icons.shopping_bag_outlined,
              title: 'My Orders',
              onTap: () => Get.toNamed(RouteNames.orders),
            ),
            ProfileTile(
              icon: Icons.location_on_outlined,
              title: 'Shipping Addresses',
              onTap: () => Get.toNamed(RouteNames.addresses),
            ),
            ProfileTile(
              icon: Icons.favorite_border,
              title: 'Wishlist',
              onTap: () => Get.toNamed(RouteNames.wishlist),
            ),
            const ProfileSectionHeader('Preferences'),
            ProfileTile(
              icon: Icons.notifications_none,
              title: 'Notifications',
              onTap: () => Get.toNamed(RouteNames.notificationSettings),
            ),
            ProfileTile(
              icon: Icons.lock_outline,
              title: 'Password Manager',
              onTap: () => Get.toNamed(RouteNames.passwordManager),
            ),
            ProfileTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () => Get.toNamed(RouteNames.settings),
            ),
            const ProfileSectionHeader('Support'),
            ProfileTile(
              icon: Icons.help_outline,
              title: 'Help Center',
              onTap: () => Get.toNamed(RouteNames.helpCenter),
            ),
            ProfileTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () => Get.toNamed(RouteNames.privacyPolicy),
            ),
            ProfileTile(
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              onTap: () => Get.toNamed(RouteNames.terms),
            ),
            ProfileTile(
              icon: Icons.group_outlined,
              title: 'Invite Friends',
              onTap: () => Get.toNamed(RouteNames.inviteFriends),
            ),
            const SizedBox(height: 12),
            ProfileTile(
              icon: Icons.logout,
              title: 'Log out',
              color: Colors.red.shade400,
              trailing: const SizedBox.shrink(),
              onTap: () => _confirmLogout(context),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text('${AppInfo.name} v${AppInfo.version}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ),
          ],
        );
      }),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppStyles.bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          actionsPadding:
              const EdgeInsets.only(bottom: 20, right: 20, left: 20, top: 5),
          alignment: Alignment.center,
          title: const Center(child: Text("Logout?")),
          titleTextStyle: AppStyles.headLineStyle2,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(color: AppStyles.whiteSmokeColor.withOpacity(0.2)),
              Text(
                "Are you sure you want to log out?",
                style: AppStyles.headLineStyle4
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: ButtonStyle(
                      padding: WidgetStateProperty.all(
                          const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14)),
                      backgroundColor: WidgetStateProperty.all(
                          AppStyles.primaryColor.withOpacity(0.1)),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      side: WidgetStateProperty.all(
                        BorderSide(color: AppStyles.primaryColor, width: 0.5),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    child: Text(
                      'Cancel',
                      style: AppStyles.headLineStyle3
                          .copyWith(color: AppStyles.primaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.of(context).pop(true);
                      await AuthHelpers.logout();
                    },
                    label: Text(
                      "Logout",
                      style: AppStyles.headLineStyle3
                          .copyWith(color: AppStyles.whiteColor),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppStyles.primaryColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ),
              ],
            )
          ],
        );
      },
    );
  }
}

/// Profile photo, or the user's initials when there isn't one.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name});
  final String? url;
  final String name;

  String get _initials {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = url != null && url!.isNotEmpty;
    return CircleAvatar(
      radius: 50,
      backgroundColor: AppStyles.primaryColor.withValues(alpha: .18),
      foregroundImage: hasPhoto ? NetworkImage(url!) : null,
      onForegroundImageError: hasPhoto ? (_, __) {} : null,
      child: Text(_initials,
          style:
              AppStyles.headLineStyle1.copyWith(color: AppStyles.primaryColor)),
    );
  }
}
