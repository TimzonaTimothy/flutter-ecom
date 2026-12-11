import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/service/auth_gate.dart';
import '../../auth/service/auth_service.dart';
import '../../auth/service/logout_helper.dart';
import '../../base/widgets/primary_button.dart';
import '../../base/res/app_info.dart';
import '../../base/res/styles/app_styles.dart';
import '../../base/utils/app_routes.dart';
import '../../order/views/my_returns_screen.dart';
import '../controllers/profile_controller.dart';
import 'profile_tiles.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(title: const Text('Profile')),
      body: Obx(() {
        if (!AuthService.instance.isAuthenticated) return const _GuestProfile();
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style:
                        AppType.label.copyWith(color: AppStyles.inkSecondary)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.fetchUserProfile,
                  child: const Text('Retry'),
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            GestureDetector(
              onTap: () => Get.toNamed(RouteNames.editProfile),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppStyles.surface,
                  borderRadius: BorderRadius.circular(AppStyles.radiusLg),
                  boxShadow: AppStyles.elevation1,
                ),
                child: Row(
                  children: [
                    _Avatar(url: user?.profilePicture, name: name),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name.isEmpty ? 'User' : name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.section),
                          const SizedBox(height: 2),
                          Text(user?.email ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.meta),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppStyles.surfaceSunken,
                        borderRadius:
                            BorderRadius.circular(AppStyles.radiusPill),
                      ),
                      child: Text('Edit', style: AppType.label),
                    ),
                  ],
                ),
              ),
            ),
            const ProfileSectionHeader('Account'),
            ProfileGroup(children: [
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
                icon: Icons.assignment_return_outlined,
                title: 'Returns & Refunds',
                onTap: () => Get.to(() => const MyReturnsScreen()),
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
            ]),
            const ProfileSectionHeader('Preferences'),
            ProfileGroup(children: [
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
            ]),
            const ProfileSectionHeader('Support'),
            ProfileGroup(children: [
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
            ]),
            const SizedBox(height: 24),
            ProfileGroup(children: [
              ProfileTile(
                icon: Icons.logout_rounded,
                title: 'Log out',
                color: AppStyles.danger,
                trailing: const SizedBox.shrink(),
                onTap: () => _confirmLogout(context),
              ),
            ]),
            const SizedBox(height: 20),
            Center(
              child: Text('${AppInfo.name} v${AppInfo.version}',
                  style: AppType.meta),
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
          title: const Text('Log out?'),
          content: const Text('You can sign back in at any time.'),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppStyles.danger),
                    onPressed: () async {
                      Navigator.of(context).pop(true);
                      await AuthHelpers.logout();
                    },
                    child: const Text('Log out'),
                  ),
                ),
              ],
            ),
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
      radius: 30,
      backgroundColor: AppStyles.accentTint,
      foregroundImage: hasPhoto ? NetworkImage(url!) : null,
      onForegroundImageError: hasPhoto ? (_, __) {} : null,
      child: Text(_initials,
          style: AppType.section.copyWith(color: AppStyles.ink)),
    );
  }
}

/// Profile tab for shoppers who haven't signed in: one clear call to action,
/// plus the pages that don't need an account (help, policies).
class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppStyles.surface,
            borderRadius: BorderRadius.circular(AppStyles.radiusLg),
            boxShadow: AppStyles.elevation1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome to ${AppInfo.name}', style: AppType.section),
              const SizedBox(height: 6),
              Text(
                'Sign in to check out, track orders and keep your wishlist on every device.',
                style: AppType.label.copyWith(
                    color: AppStyles.inkTertiary, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(text: 'Sign in', onTap: AuthGate.signIn),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Create an account',
                  isBorder: true,
                  onTap: () => AuthGate.signIn(createAccount: true),
                ),
              ),
            ],
          ),
        ),
        const ProfileSectionHeader('Support'),
        ProfileGroup(children: [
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
        ]),
        const SizedBox(height: 20),
        Center(
          child:
              Text('${AppInfo.name} v${AppInfo.version}', style: AppType.meta),
        ),
      ],
    );
  }
}
