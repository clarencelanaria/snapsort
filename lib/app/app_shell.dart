import 'package:flutter/material.dart';

import '../core/permissions/photo_permission_service.dart';
import '../core/widgets/placeholder_screen.dart';
import '../features/gallery/data/gallery_repository.dart';
import '../features/gallery/presentation/gallery_screen.dart';
import '../features/home/presentation/home_screen.dart';

/// The frame around the whole app: the current screen plus the
/// bottom navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.permissionService,
    required this.galleryRepository,
  });

  final PhotoPermissionService permissionService;
  final GalleryRepository galleryRepository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Index of the selected tab: 0 = Home, 1 = Gallery, 2 = Screenshots,
  // 3 = Settings. The order matches the destinations list below.
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps every tab alive and only shows the selected one,
      // so the Gallery keeps its loaded photos when you switch tabs.
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const HomeScreen(),
          GalleryScreen(
            permissionService: widget.permissionService,
            repository: widget.galleryRepository,
          ),
          const PlaceholderScreen(
            icon: Icons.screenshot_outlined,
            title: 'Screenshots',
            description:
                'Your screenshots will be sorted here in a future milestone.',
          ),
          const PlaceholderScreen(
            icon: Icons.settings_outlined,
            title: 'Settings',
            description:
                'App preferences will live here in a future milestone.',
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Gallery',
          ),
          NavigationDestination(
            icon: Icon(Icons.screenshot_outlined),
            selectedIcon: Icon(Icons.screenshot),
            label: 'Screenshots',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
