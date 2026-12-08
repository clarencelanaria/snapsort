import 'dart:typed_data';

import 'package:photo_manager/photo_manager.dart';

import 'gallery_photo.dart';
import 'gallery_repository.dart';

/// The real repository: reads photos from the phone via photo_manager.
class DeviceGalleryRepository implements GalleryRepository {
  // The plugin's own objects for photos we've listed. We keep them so a
  // thumbnail can be requested later without searching for the photo again.
  final Map<String, AssetEntity> _assets = {};

  // The album that contains every photo on the phone ("Recent" / "All").
  AssetPathEntity? _allPhotos;

  Future<AssetPathEntity?> _findAllPhotosAlbum() async {
    if (_allPhotos != null) return _allPhotos;

    // Newest photos first.
    final filter = FilterOptionGroup()
      ..addOrderOption(
        const OrderOption(type: OrderOptionType.createDate, asc: false),
      );

    final albums = await PhotoManager.getAssetPathList(
      onlyAll: true, // just the "all photos" album, not every folder
      type: RequestType.image, // photos only, no videos
      filterOption: filter,
    );
    _allPhotos = albums.isEmpty ? null : albums.first;
    return _allPhotos;
  }

  @override
  Future<List<GalleryPhoto>> loadPage({
    required int page,
    int pageSize = defaultPageSize,
  }) async {
    // Reloading from the top should notice newly taken photos, so forget
    // the album we remembered.
    if (page == 0) _allPhotos = null;

    final album = await _findAllPhotosAlbum();
    if (album == null) return [];

    final assets = await album.getAssetListPaged(page: page, size: pageSize);

    for (final asset in assets) {
      _assets[asset.id] = asset;
    }

    return [
      for (final asset in assets)
        GalleryPhoto(
          id: asset.id,
          createdAt: asset.createDateTime,
          width: asset.width,
          height: asset.height,
        ),
    ];
  }

  @override
  Future<Uint8List?> loadThumbnail(GalleryPhoto photo, {int size = 300}) async {
    final asset = _assets[photo.id] ?? await AssetEntity.fromId(photo.id);
    if (asset == null) return null;
    return asset.thumbnailDataWithSize(ThumbnailSize.square(size));
  }
}
