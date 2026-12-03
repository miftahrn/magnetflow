import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../pages/downloads_page.dart';
import '../pages/explore_page.dart';
import '../pages/home_page.dart';
import '../pages/network_spots_page.dart';
import '../pages/profile_page.dart';
import '../widgets/page_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _accentColor = Color(0xFF00B8D9);

  int _selectedIndex = 0;
  late final List<Widget?> _pages = [const HomePage(), null, null, null, null];

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
      _pages[index] ??= switch (index) {
        1 => const DownloadsPage(),
        2 => const ExplorePage(),
        3 => const NetworkSpotsPage(),
        4 => const ProfilePage(),
        _ => const HomePage(),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final downloads = Get.find<DownloadController>();
          return Scaffold(
            body: SafeArea(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  for (final page in _pages) page ?? const SizedBox.shrink(),
                ],
              ),
            ),
            bottomNavigationBar: Obx(
              () => NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectPage,
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.space_dashboard_outlined),
                    selectedIcon: Icon(Icons.space_dashboard),
                    label: 'Beranda',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: downloads.activeCount > 0,
                      label: Text('${downloads.activeCount}'),
                      child: const Icon(Icons.downloading_outlined),
                    ),
                    selectedIcon: const Icon(Icons.downloading),
                    label: 'Unduhan',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore),
                    label: 'Jelajah',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.location_on_outlined),
                    selectedIcon: Icon(Icons.location_on),
                    label: 'Lokasi',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
