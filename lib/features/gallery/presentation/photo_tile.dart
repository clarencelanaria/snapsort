import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/gallery_photo.dart';

/// One square thumbnail in the grid.
///
/// It asks for its own small preview image when it first appears on screen.
class PhotoTile extends StatefulWidget {
  const PhotoTile({
    super.key,
    required this.photo,
    required this.loadThumbnail,
    this.onTap,
  });

  final GalleryPhoto photo;

  /// How to get this photo's preview bytes. The tile doesn't know or care
  /// where they come from.
  final Future<Uint8List?> Function(GalleryPhoto photo) loadThumbnail;

  /// Called when the tile is tapped. Optional; Step 9 uses it.
  final VoidCallback? onTap;

  @override
  State<PhotoTile> createState() => _PhotoTileState();
}

class _PhotoTileState extends State<PhotoTile> {
  // We start loading ONCE, here, and keep the result. If we called
  // loadThumbnail inside build(), every rebuild would reload the image.
  late final Future<Uint8List?> _thumbnail;

  @override
  void initState() {
    super.initState();
    _thumbnail = widget.loadThumbnail(widget.photo);
  }

  String _label(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return 'Photo from ${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      label: _label(widget.photo.createdAt),
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          // Shown while the thumbnail is loading.
          color: colors.surface,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List?>(
                future: _thumbnail,
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes != null) {
                    return Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      // Avoids a flash if the image is rebuilt.
                      gaplessPlayback: true,
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.done) {
                    // Finished but no image: the photo could not be read.
                    return Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: colors.onSurface.withValues(alpha: 0.5),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              // A see-through layer on top that gives the tap ripple.
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: widget.onTap),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
