import 'package:flutter/material.dart';

import '../../../core/permissions/photo_access_gate.dart';
import '../../../core/permissions/photo_permission_service.dart';
import '../../gallery/data/gallery_repository.dart';
import '../../gallery/presentation/photo_grid.dart';

/// The Screenshots tab: the same grid as the Gallery, but fed with only the
/// photos found in screenshot folders.
class ScreenshotsScreen extends StatelessWidget {
  const ScreenshotsScreen({
    super.key,
    required this.permissionService,
    required this.repository,
  });

  final PhotoPermissionService permissionService;
  final GalleryRepository repository;

  @override
  Widget build(BuildContext context) {
    return PhotoAccessGate(
      permissionService: permissionService,
      deniedDescription:
          'SnapSort needs permission to find your screenshots. They stay on your device.',
      builder: (context, status) {
        return Scaffold(
          appBar: AppBar(title: const Text('Screenshots')),
          body: Column(
            children: [
              if (status == PhotoPermissionStatus.limited)
                const LimitedAccessNote(),
              Expanded(
                key: const ValueKey('screenshots-grid'),
                child: PhotoGrid(
                  loadPage: (page) =>
                      repository.loadScreenshotsPage(page: page),
                  loadThumbnail: (photo) => repository.loadThumbnail(photo),
                  emptyMessage: 'No screenshots found.',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
