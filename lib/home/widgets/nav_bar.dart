import 'package:e_commerce_app/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _getSelectedIndex(String location) {
    if (location.startsWith('/cartScreen')) {
      return 1;
    } else if (location.startsWith('/favoritesScreen')) {
      return 2;
    } else if (location.startsWith('/profileScreen')) {
      return 3;
    }
    return 0; // homeScreen
  }

  @override
  Widget build(BuildContext context) {
    int selectedIndex = 0;
    try {
      final String location = GoRouterState.of(context).uri.path;
      selectedIndex = _getSelectedIndex(location);
    } catch (e) {
      selectedIndex = 0; // Default to home if we can't get location
    }
    return Container(
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 2,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.whiteColor,
          selectedItemColor: AppColors.primaryColor,
          unselectedItemColor: Colors.grey.shade400,
          currentIndex: selectedIndex,
          elevation: 0,
          onTap: (index) {
            _handleNavigation(index);
          },
          items: [
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                index: 0,
              ),
              activeIcon: _buildNavItem(
                icon: Icons.home,
                label: 'Home',
                index: 0,
                isActive: true,
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.shopping_cart_outlined,
                label: 'Cart',
                index: 1,
              ),
              activeIcon: _buildNavItem(
                icon: Icons.shopping_cart,
                label: 'Cart',
                index: 1,
                isActive: true,
              ),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.favorite_outline,
                label: 'Favorites',
                index: 2,
              ),
              activeIcon: _buildNavItem(
                icon: Icons.favorite,
                label: 'Favorites',
                index: 2,
                isActive: true,
              ),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: _buildNavItem(
                icon: Icons.person_outline,
                label: 'Profile',
                index: 3,
              ),
              activeIcon: _buildNavItem(
                icon: Icons.person,
                label: 'Profile',
                index: 3,
                isActive: true,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  void _handleNavigation(int index) {
    if (index == 0) {
      GoRouter.of(context).go('/homeScreen');
    } else if (index == 1) {
      GoRouter.of(context).go('/cartScreen');
    } else if (index == 2) {
      GoRouter.of(context).go('/favoritesScreen');
    } else if (index == 3) {
      GoRouter.of(context).go('/profileScreen');
    }
  }
}


Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    bool isActive = false,
  }) {
    if (isActive) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: AppColors.whiteColor),
      );
    }
    return Icon(icon);
  }
