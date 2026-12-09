import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/gallery_photo.dart';
import '../data/gallery_repository.dart';
import 'photo_tile.dart';

/// A scrolling grid of photo thumbnails that loads more as you scroll.
///
/// It is reusable: it doesn't know where photos come from, only the two
/// functions it is given. The Gallery uses it now, Screenshots will later.
class PhotoGrid extends StatefulWidget {
  const PhotoGrid({
    super.key,
    required this.loadPage,
    required this.loadThumbnail,
    this.onPhotoTap,
    this.pageSize = defaultPageSize,
    this.emptyMessage = 'No photos found.',
  });

  /// Loads one page of photos (page 0 is the newest).
  final Future<List<GalleryPhoto>> Function(int page) loadPage;

  /// Loads the preview image for one photo.
  final Future<Uint8List?> Function(GalleryPhoto photo) loadThumbnail;

  /// Called when a photo is tapped. Optional; Step 9 uses it.
  final void Function(GalleryPhoto photo)? onPhotoTap;

  final int pageSize;
  final String emptyMessage;

  @override
  State<PhotoGrid> createState() => _PhotoGridState();
}

class _PhotoGridState extends State<PhotoGrid> {
  final ScrollController _controller = ScrollController();
  final List<GalleryPhoto> _photos = [];

  int _nextPage = 0;
  bool _isLoading = false; // a request is in flight
  bool _hasMore = true; // there may be more pages
  bool _firstLoadDone = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    // extentAfter = how many pixels are still hidden below the screen.
    // When fewer than 600 remain, start loading the next page.
    if (_controller.position.extentAfter < 600) _load();
  }

  /// Loads the next page, or, with refresh: true, starts over from page 0.
  Future<void> _load({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh && !_hasMore) return;
    _isLoading = true;

    final pageNumber = refresh ? 0 : _nextPage;
    try {
      final page = await widget.loadPage(pageNumber);
      if (!mounted) return;
      setState(() {
        if (refresh) _photos.clear();
        _photos.addAll(page);
        _nextPage = pageNumber + 1;
        // A short page means we reached the end.
        _hasMore = page.length >= widget.pageSize;
        _failed = false;
        _firstLoadDone = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        // Only show the big retry screen if there is nothing to look at.
        _failed = _photos.isEmpty;
        _firstLoadDone = true;
      });
    } finally {
      _isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (!_firstLoadDone) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_failed) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Couldn't load your photos.",
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _load(),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_photos.isEmpty) {
      // A scrollable list so pull-to-refresh still works on an empty grid.
      return RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            Text(
              widget.emptyMessage,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: GridView.builder(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(4),
        // Tiles are at most 130 wide; the grid fits as many columns as it
        // can. Phones get 3, tablets and landscape get more.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 130,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: _photos.length,
        itemBuilder: (context, index) {
          final photo = _photos[index];
          return PhotoTile(
            key: ValueKey(photo.id),
            photo: photo,
            loadThumbnail: widget.loadThumbnail,
            onTap: widget.onPhotoTap == null
                ? null
                : () => widget.onPhotoTap!(photo),
          );
        },
      ),
    );
  }
}
