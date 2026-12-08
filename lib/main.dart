import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/permissions/photo_permission_service.dart';
import 'features/gallery/data/device_gallery_repository.dart';

void main() {
  // The one place where the REAL services are created.
  runApp(
    SnapSortApp(
      permissionService: DevicePhotoPermissionService(),
      galleryRepository: DeviceGalleryRepository(),
    ),
  );
}
