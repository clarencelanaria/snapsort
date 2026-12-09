import 'dart:math' as math;
import 'dart:typed_data';

import 'package:photo_manager/photo_manager.dart';

import '../../screenshots/data/screenshot_album_matcher.dart';
import 'gallery_photo.dart';
import 'gallery_repository.dart';

/// The real repository: reads photos from the phone via photo_manager.
class DeviceGalleryRepository implements GalleryRepository {
  // The plugin's own objects for photos we've listed. We keep them so a
  // thumbnail can be requested later without searching for the photo again.
  final Map<String, AssetEntity> _assets = {};

  // The album that contains every photo on the phone ("Recent" / "All").
  AssetPathEntity? _allPhotos;

  // All screenshots, newest first. Built when page 0 is requested.
  List<AssetEntity>? _screenshots;

  GalleryPhoto _toPhoto(AssetEntity asset) {
    _assets[asset.id] = asset;
    return GalleryPhoto(
      id: asset.id,
      createdAt: asset.createDateTime,
      width: asset.width,
      height: asset.height,
    );
  }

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
    return assets.map(_toPhoto).toList();
  }

  /// Finds every album whose name looks like a screenshot folder and merges
  /// their photos into one list, newest first.
  ///
  /// Some phones keep screenshots in more than one folder, which is why we
  /// merge instead of picking a single album. The objects here are only
  /// descriptions of photos (no pixels), so thousands are still cheap.
  Future<List<AssetEntity>> _findScreenshots() async {
    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      hasAll: false, // skip the combined "Recent" album; we want folders
    );

    // A map by id so a photo that appears in two albums is kept once.
    final byId = <String, AssetEntity>{};
    for (final album in albums.where((a) => isScreenshotAlbumName(a.name))) {
      final count = await album.assetCountAsync;
      if (count == 0) continue;
      final assets = await album.getAssetListRange(start: 0, end: count);
      for (final asset in assets) {
        byId[asset.id] = asset;
      }
    }

    return byId.values.toList()
      ..sort((a, b) => b.createDateTime.compareTo(a.createDateTime));
  }

  @override
  Future<List<GalleryPhoto>> loadScreenshotsPage({
    required int page,
    int pageSize = defaultPageSize,
  }) async {
    // Page 0 means "start fresh", so look for screenshots again.
    if (page == 0 || _screenshots == null) {
      _screenshots = await _findScreenshots();
    }
    final all = _screenshots!;

    final start = page * pageSize;
    if (start >= all.length) return [];
    final end = math.min(start + pageSize, all.length);

    return all.sublist(start, end).map(_toPhoto).toList();
  }

  @override
  Future<Uint8List?> loadThumbnail(GalleryPhoto photo, {int size = 300}) async {
    final asset = _assets[photo.id] ?? await AssetEntity.fromId(photo.id);
    if (asset == null) return null;
    return asset.thumbnailDataWithSize(ThumbnailSize.square(size));
  }
}
