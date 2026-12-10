import 'package:flutter/material.dart';

import '../widgets/placeholder_screen.dart';
import 'photo_permission_service.dart';

/// Shows its child only when the app may read photos.
///
/// While checking it shows a spinner, and when access is missing it shows
/// the "Photo access needed" screen with Allow / Open Settings buttons.
/// Once access exists it calls [builder] to build the real screen.
class PhotoAccessGate extends StatefulWidget {
  const PhotoAccessGate({
    super.key,
    required this.permissionService,
    required this.builder,
    this.deniedDescription =
        'SnapSort needs permission to show your photos. They stay on your device.',
  });

  final PhotoPermissionService permissionService;

  /// Builds the screen to show once access is granted or limited.
  final Widget Function(BuildContext context, PhotoPermissionStatus status)
  builder;

  /// The explanation shown before the user has been asked.
  final String deniedDescription;

  @override
  State<PhotoAccessGate> createState() => _PhotoAccessGateState();
}

class _PhotoAccessGateState extends State<PhotoAccessGate>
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
            : widget.deniedDescription,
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

    return widget.builder(context, status);
  }
}

/// A small banner explaining Android 14's "selected photos only" mode.
class LimitedAccessNote extends StatelessWidget {
  const LimitedAccessNote({super.key});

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
