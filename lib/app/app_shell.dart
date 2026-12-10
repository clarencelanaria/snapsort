import 'package:flutter/material.dart';

import '../core/permissions/photo_permission_service.dart';
import '../core/widgets/placeholder_screen.dart';
import '../features/gallery/data/gallery_repository.dart';
import '../features/gallery/presentation/gallery_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/screenshots/presentation/screenshots_screen.dart';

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

  // Tabs the user has opened at least once. Unvisited tabs are not built,
  // so nothing runs (no permission check, no photo loading) until needed.
  final Set<int> _visited = {0};

  Widget _buildTab(int index) {
    // An empty box stands in for tabs that haven't been opened yet.
    if (!_visited.contains(index)) return const SizedBox.shrink();

    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return GalleryScreen(
          permissionService: widget.permissionService,
          repository: widget.galleryRepository,
        );
      case 2:
        return ScreenshotsScreen(
          permissionService: widget.permissionService,
          repository: widget.galleryRepository,
        );
      default:
        return const PlaceholderScreen(
          icon: Icons.settings_outlined,
          title: 'Settings',
          description: 'App preferences will live here in a future milestone.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps visited tabs alive and shows only the selected
      // one, so each tab keeps its loaded photos and scroll position.
      body: IndexedStack(
        index: _currentIndex,
        children: [for (var i = 0; i < 4; i++) _buildTab(i)],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
            _visited.add(index);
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
