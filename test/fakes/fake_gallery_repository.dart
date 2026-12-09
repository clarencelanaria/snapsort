import 'dart:typed_data';

import 'package:snapsort/features/gallery/data/gallery_photo.dart';
import 'package:snapsort/features/gallery/data/gallery_repository.dart';

/// Pretend photos for tests.
class FakeGalleryRepository implements GalleryRepository {
  FakeGalleryRepository({
    this.photoCount = 3,
    this.screenshotCount = 2,
    this.shouldFail = false,
  });

  final int photoCount;
  final int screenshotCount;
  final bool shouldFail;

  /// Every page number the app asked for, in order.
  final List<int> requestedPages = [];

  @override
  Future<List<GalleryPhoto>> loadPage({
    required int page,
    int pageSize = defaultPageSize,
  }) async {
    if (shouldFail) throw Exception('fake failure');
    requestedPages.add(page);
    return _makePhotos('photo', photoCount, page, pageSize);
  }

  @override
  Future<List<GalleryPhoto>> loadScreenshotsPage({
    required int page,
    int pageSize = defaultPageSize,
  }) async {
    if (shouldFail) throw Exception('fake failure');
    return _makePhotos('shot', screenshotCount, page, pageSize);
  }

  @override
  Future<Uint8List?> loadThumbnail(
    GalleryPhoto photo, {
    int size = 300,
  }) async => null;

  List<GalleryPhoto> _makePhotos(
    String prefix,
    int total,
    int page,
    int pageSize,
  ) {
    final start = page * pageSize;
    if (start >= total) return [];
    final end = start + pageSize < total ? start + pageSize : total;
    return [
      for (var i = start; i < end; i++)
        GalleryPhoto(
          id: '$prefix-$i',
          createdAt: DateTime(2026, 1, 1).add(Duration(days: i)),
          width: 1000,
          height: 1000,
        ),
    ];
  }
}
