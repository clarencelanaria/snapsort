/// One photo, described by the few facts the app needs.
///
/// It holds no image data, only information about the photo. The pixels
/// are loaded separately, as small thumbnails, when a tile needs them.
class GalleryPhoto {
  const GalleryPhoto({
    required this.id,
    required this.createdAt,
    required this.width,
    required this.height,
  });

  /// The phone's own identifier for this photo.
  final String id;

  /// When the photo was taken or saved.
  final DateTime createdAt;

  /// Size in pixels. Useful later, for example to show the shape in a viewer.
  final int width;
  final int height;
}
