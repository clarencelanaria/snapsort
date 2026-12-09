import 'package:flutter/material.dart';

import '../../../core/permissions/photo_permission_service.dart';
import '../../../core/widgets/placeholder_screen.dart';
import '../data/gallery_repository.dart';
import 'photo_grid.dart';

/// The Gallery tab. It decides what to show based on photo permission:
/// a spinner while checking, a request screen when access is missing,
/// and the photo grid once access is granted.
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
  }

  Future<void> _requestPermission() async {
    final status = await widget.permissionService.request();
    if (!mounted) return;
    setState(() {
      _status = status;
      _askedAndDenied = status == PhotoPermissionStatus.denied;
    });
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
      body: Column(
        children: [
          if (status == PhotoPermissionStatus.limited)
            const _LimitedAccessNote(),
          Expanded(
            // The key keeps the grid (and its scroll position) alive if the
            // note above appears or disappears.
            key: const ValueKey('gallery-grid'),
            child: PhotoGrid(
              loadPage: (page) => widget.repository.loadPage(page: page),
              loadThumbnail: (photo) => widget.repository.loadThumbnail(photo),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small banner explaining Android 14's "selected photos only" mode.
class _LimitedAccessNote extends StatelessWidget {
  const _LimitedAccessNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        'You allowed access to selected photos only.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
