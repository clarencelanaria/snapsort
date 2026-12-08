import 'package:flutter/material.dart';

import '../../../core/permissions/photo_permission_service.dart';
import '../../../core/widgets/placeholder_screen.dart';
import '../data/gallery_photo.dart';
import '../data/gallery_repository.dart';

/// The Gallery tab. It decides what to show based on photo permission:
/// a spinner while checking, a request screen when access is missing,
/// and the photos once access is granted.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({
    super.key,
    required this.permissionService,
    required this.repository,
  });

  final PhotoPermissionService permissionService;
  final GalleryRepository repository;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen>
    with WidgetsBindingObserver {
  // null means "still checking".
  PhotoPermissionStatus? _status;

  // True after the user has pressed Allow and still ended up without access.
  bool _askedAndDenied = false;

  List<GalleryPhoto> _photos = const [];
  bool _loaded = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    // Lets us hear when the user returns to the app (for example from Settings).
    WidgetsBinding.instance.addObserver(this);
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If we showed the "access needed" screen and the user came back from
    // Settings, check again quietly.
    if (state == AppLifecycleState.resumed &&
        _status == PhotoPermissionStatus.denied) {
      _checkPermission();
    }
  }

  Future<void> _checkPermission() async {
    final status = await widget.permissionService.check();
    // The screen may have been closed while we were waiting.
    if (!mounted) return;
    setState(() => _status = status);
    if (status != PhotoPermissionStatus.denied) await _loadPhotos();
  }

  Future<void> _requestPermission() async {
    final status = await widget.permissionService.request();
    if (!mounted) return;
    setState(() {
      _status = status;
      _askedAndDenied = status == PhotoPermissionStatus.denied;
    });
    if (status != PhotoPermissionStatus.denied) await _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    setState(() {
      _loadFailed = false;
      _loaded = false;
    });
    try {
      final photos = await widget.repository.loadPage(page: 0);
      if (!mounted) return;
      setState(() {
        _photos = photos;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;

    if (status == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (status == PhotoPermissionStatus.denied) {
      return PlaceholderScreen(
        icon: Icons.photo_library_outlined,
        title: 'Photo access needed',
        description: _askedAndDenied
            ? 'Access was not granted. You can try again, or turn it on in Settings.'
            : 'SnapSort needs permission to show your photos. They stay on your device.',
        actions: [
          FilledButton(
            onPressed: _requestPermission,
            child: const Text('Allow photo access'),
          ),
          if (_askedAndDenied) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: widget.permissionService.openSettings,
              child: const Text('Open Settings'),
            ),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: _buildPhotos(status),
    );
  }

  Widget _buildPhotos(PhotoPermissionStatus status) {
    final textTheme = Theme.of(context).textTheme;

    if (_loadFailed) {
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
                onPressed: _loadPhotos,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    // Temporary content: Step 6 replaces this with the thumbnail grid.
    final count = _photos.length;
    final noun = count == 1 ? 'photo' : 'photos';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Loaded $count $noun',
              style: textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            if (status == PhotoPermissionStatus.limited) ...[
              const SizedBox(height: 12),
              Text(
                'You allowed access to selected photos only.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
