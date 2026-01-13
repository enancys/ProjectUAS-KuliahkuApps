// features/main/view/main_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kuliahku_app/features/home/view/home_page.dart';
import 'package:kuliahku_app/features/profile/view/profile_page.dart';
import 'package:kuliahku_app/modules/menu/views/menu_page.dart';
// Import halaman tanpa bottom nav

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final RxInt _currentIndex = 1.obs; // Home sebagai default

  final List<Widget> _pages = const [MenuPage(), HomePage(), ProfilePage()];

  void _onItemTapped(int index) {
    if (_currentIndex.value == index) return;
    _currentIndex.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Obx(() {
      return Scaffold(
        body: _pages[_currentIndex.value],
        bottomNavigationBar: Container(
          height: 56 + bottomPadding,
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.grey.shade900 : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
            border: Border(
              top: BorderSide(
                color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300,
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _CompactNavItem(
                    icon: Icons.apps_outlined,
                    activeIcon: Icons.apps_rounded,
                    label: 'Menu',
                    isActive: _currentIndex.value == 0,
                    color: const Color(0xFF7E57C2),
                    onTap: () => _onItemTapped(0),
                  ),
                  _CompactNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    isActive: _currentIndex.value == 1,
                    color: const Color(0xFF5E35B1),
                    onTap: () => _onItemTapped(1),
                  ),
                  _CompactNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person_rounded,
                    label: 'Profil',
                    isActive: _currentIndex.value == 2,
                    color: const Color(0xFFAB47BC),
                    onTap: () => _onItemTapped(2),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _CompactNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _CompactNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isActive ? 20 : 0,
              height: 2,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? color.withOpacity(0.08) : Colors.transparent,
              ),
              child: Center(
                child: Icon(
                  isActive ? activeIcon : icon,
                  size: isActive ? 20 : 18,
                  color: isActive
                      ? color
                      : isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? color
                    : isDarkMode
                    ? Colors.grey.shade400
                    : Colors.grey.shade600,
                letterSpacing: isActive ? 0.1 : 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
