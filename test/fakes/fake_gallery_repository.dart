import 'dart:typed_data';

import 'package:snapsort/features/gallery/data/gallery_photo.dart';
import 'package:snapsort/features/gallery/data/gallery_repository.dart';

/// Pretend photos for tests.
class FakeGalleryRepository implements GalleryRepository {
  FakeGalleryRepository({this.photoCount = 3, this.shouldFail = false});

  final int photoCount;
  final bool shouldFail;

  @override
  Future<List<GalleryPhoto>> loadPage({
    required int page,
    int pageSize = defaultPageSize,
  }) async {
    if (shouldFail) throw Exception('fake failure');
    if (page > 0) return []; // only one page of fake photos
    return List.generate(
      photoCount,
      (i) => GalleryPhoto(
        id: 'photo-$i',
        createdAt: DateTime(2026, 1, 1).add(Duration(days: i)),
        width: 1000,
        height: 1000,
      ),
    );
  }

  @override
  Future<Uint8List?> loadThumbnail(
    GalleryPhoto photo, {
    int size = 300,
  }) async => null;
}
