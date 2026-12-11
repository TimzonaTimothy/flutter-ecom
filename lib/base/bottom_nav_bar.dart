import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../cart/controllers/cart_controller.dart';
import '../cart/views/cart_screen.dart';
import '../home/views/home_screen.dart';
import '../profile/views/profile_screen.dart';
import '../wishlist/controllers/wishlist_controller.dart';
import '../wishlist/views/wishlist.dart';
import 'res/styles/app_styles.dart';
import 'widgets/app_badge.dart';
import '../auth/service/auth_gate.dart';
import '../auth/service/auth_service.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  // The wishlist needs an account; guests see why and how to sign in.
  // Profile handles the signed-out case itself (it keeps Help, Terms…).
  Widget _screen(int index, bool signedIn) {
    switch (index) {
      case 1:
        return signedIn
            ? const WishListScreen()
            : const _SignedOutTab(
                title: 'My Wishlist',
                child: SignedOutState(
                  icon: Icons.favorite_border,
                  title: 'Save what you love',
                  message:
                      'Sign in to keep a wishlist and get told when prices drop.',
                ),
              );
      case 2:
        // Guests have a cart on the device; sign-in is asked at checkout.
        return const CartScreen();
      case 3:
        return const ProfileScreen();
      default:
        return const HomeScreen();
    }
  }

  //change index
  int _selectedindex = 0;
  final CartController cartController = CartController.to;
  final WishlistController wishlistController = Get.put(WishlistController());

  @override
  void initState() {
    super.initState();
    cartController.fetchCartItems();
    wishlistController.fetchWishlist();
  }

  void _onItemTapped(int index) {
    if (index != _selectedindex) HapticFeedback.selectionClick();
    setState(() {
      _selectedindex = index;
    });
  }

  // Handle back button press
  Future<bool> _onWillPop() async {
    if (_selectedindex == 0) {
      bool exit = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Exit'),
          content: const Text('Do you want to exit the app?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Yes'),
            ),
          ],
        ),
      );
      return exit ?? false;
    } else {
      // If not on home screen, navigate to home screen
      setState(() {
        _selectedindex = 0;
      });
      return false; // Prevent default back behavior
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppStyles.bgColor,
        body: Obx(() =>
            _screen(_selectedindex, AuthService.instance.isAuthenticated)),
        bottomNavigationBar: Obx(() {
          final cartCount = cartController.cartItemCount;
          final wishListCount = wishlistController.wishlistCount;
          return _NavBar(
            selectedIndex: _selectedindex,
            onTap: _onItemTapped,
            items: [
              const _NavItemData(
                label: 'Home',
                icon: FluentSystemIcons.ic_fluent_home_regular,
                activeIcon: FluentSystemIcons.ic_fluent_home_filled,
              ),
              _NavItemData(
                label: 'Wishlist',
                icon: FluentSystemIcons.ic_fluent_heart_regular,
                activeIcon: FluentSystemIcons.ic_fluent_heart_filled,
                badge: wishListCount,
              ),
              _NavItemData(
                label: 'Cart',
                icon: Icons.shopping_bag_outlined,
                activeIcon: Icons.shopping_bag,
                badge: cartCount,
              ),
              const _NavItemData(
                label: 'Profile',
                icon: FluentSystemIcons.ic_fluent_person_regular,
                activeIcon: FluentSystemIcons.ic_fluent_person_filled,
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SignedOutTab extends StatelessWidget {
  const _SignedOutTab({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(title: Text(title), automaticallyImplyLeading: false),
      body: child,
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badge;
}

/// Bottom bar: the active tab expands into an accent pill with its label;
/// the others are quiet icons. Badges share one style ([AppBadge]).
class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  final List<_NavItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppStyles.surface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppStyles.radiusLg)),
        boxShadow: AppStyles.elevation2,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  flex: i == selectedIndex ? 3 : 2,
                  child: _NavItem(
                    data: items[i],
                    selected: i == selectedIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = AppBadge(
      count: data.badge,
      onAccent: selected,
      child: Icon(
        selected ? data.activeIcon : data.icon,
        size: 22,
        color: selected ? AppStyles.ink : AppStyles.inkTertiary,
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: data.badge > 0 ? '${data.label}, ${data.badge} items' : data.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: selected ? AppStyles.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(AppStyles.radiusPill),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              if (selected) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    data.label,
                    style: AppType.label,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
