import 'dart:typed_data';

import 'gallery_photo.dart';

/// How many photos we load at a time.
const int defaultPageSize = 60;

/// What the gallery screen can ask for. It lists WHAT, not HOW, so tests can
/// supply fake photos instead of a real phone (same idea as the permission
/// service in Step 3).
abstract class GalleryRepository {
  /// Loads one page of photos, newest first. Page 0 is the newest.
  /// A page shorter than [pageSize] (or empty) means "no more photos".
  Future<List<GalleryPhoto>> loadPage({
    required int page,
    int pageSize = defaultPageSize,
  });

  /// Loads one page of screenshots, newest first, in the same way as
  /// [loadPage]. Page 0 is the newest.
  Future<List<GalleryPhoto>> loadScreenshotsPage({
    required int page,
    int pageSize = defaultPageSize,
  });

  /// Loads a small square preview image (JPEG bytes) for one photo.
  /// Returns null if the photo can't be read, for example if it was deleted.
  Future<Uint8List?> loadThumbnail(GalleryPhoto photo, {int size = 300});
}
