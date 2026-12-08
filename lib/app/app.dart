import 'package:flutter/material.dart';

import '../core/permissions/photo_permission_service.dart';
import '../features/gallery/data/gallery_repository.dart';
import 'app_shell.dart';
import 'theme.dart';

/// The root widget of SnapSort. It receives the services the app needs
/// (so tests can pass fakes) and hands them to the shell.
class SnapSortApp extends StatelessWidget {
  const SnapSortApp({
    super.key,
    required this.permissionService,
    required this.galleryRepository,
  });

  final PhotoPermissionService permissionService;
  final GalleryRepository galleryRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapSort',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AppShell(
        permissionService: permissionService,
        galleryRepository: galleryRepository,
      ),
    );
  }
}
