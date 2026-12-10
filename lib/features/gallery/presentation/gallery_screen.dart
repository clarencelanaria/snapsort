import 'package:flutter/material.dart';

import '../../../core/permissions/photo_access_gate.dart';
import '../../../core/permissions/photo_permission_service.dart';
import '../data/gallery_repository.dart';
import 'photo_grid.dart';

/// The Gallery tab: all of the user's photos, newest first.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({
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
      builder: (context, status) {
        return Scaffold(
          appBar: AppBar(title: const Text('Gallery')),
          body: Column(
            children: [
              if (status == PhotoPermissionStatus.limited)
                const LimitedAccessNote(),
              Expanded(
                // The key keeps the grid (and its scroll position) alive if
                // the note above appears or disappears.
                key: const ValueKey('gallery-grid'),
                child: PhotoGrid(
                  loadPage: (page) => repository.loadPage(page: page),
                  loadThumbnail: (photo) => repository.loadThumbnail(photo),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
