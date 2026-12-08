import 'package:snapsort/core/permissions/photo_permission_service.dart';

/// A pretend permission service for tests. No phone involved.
class FakePhotoPermissionService implements PhotoPermissionService {
  FakePhotoPermissionService({
    this.current = PhotoPermissionStatus.granted,
    this.afterRequest = PhotoPermissionStatus.granted,
  });

  /// What check() reports right now.
  PhotoPermissionStatus current;

  /// What the permission becomes if the user presses "Allow".
  final PhotoPermissionStatus afterRequest;

  int requestCount = 0;
  bool openedSettings = false;

  @override
  Future<PhotoPermissionStatus> check() async => current;

  @override
  Future<PhotoPermissionStatus> request() async {
    requestCount++;
    current = afterRequest;
    return current;
  }

  @override
  Future<void> openSettings() async {
    openedSettings = true;
  }
}
