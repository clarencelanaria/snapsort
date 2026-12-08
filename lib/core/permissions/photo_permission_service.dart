import 'package:photo_manager/photo_manager.dart';

/// What the app is allowed to do with the user's photos.
enum PhotoPermissionStatus {
  /// The user allowed access to all photos.
  granted,

  /// The user chose "Select photos" (Android 14+), so the app can only
  /// see the photos they picked.
  limited,

  /// No access: the user said no, or has not been asked yet.
  denied,
}

/// Turns the plugin's [PermissionState] into our simpler three-way status.
///
/// This is a plain function (no phone needed), so it is easy to test.
PhotoPermissionStatus photoPermissionStatusFrom(PermissionState state) {
  switch (state) {
    case PermissionState.authorized:
      return PhotoPermissionStatus.granted;
    case PermissionState.limited:
      return PhotoPermissionStatus.limited;
    default:
      return PhotoPermissionStatus.denied;
  }
}

/// The things the rest of the app can ask about photo permission.
///
/// This is an abstract class: it lists WHAT can be done but not HOW.
/// Screens will depend on this list, so tests can later swap in a fake
/// version that never talks to a real phone.
abstract class PhotoPermissionService {
  /// Checks the current permission WITHOUT showing a dialog.
  Future<PhotoPermissionStatus> check();

  /// Shows Android's permission dialog (if Android still allows it)
  /// and returns the result.
  Future<PhotoPermissionStatus> request();

  /// Opens SnapSort's page in the phone's Settings app.
  Future<void> openSettings();
}

/// The real implementation, backed by the photo_manager plugin.
class DevicePhotoPermissionService implements PhotoPermissionService {
  // We only need images (no videos or audio), and we do not need the
  // photos' GPS location.
  static const PermissionRequestOption _imageOnly = PermissionRequestOption(
    androidPermission: AndroidPermission(
      type: RequestType.image,
      mediaLocation: false,
    ),
  );

  @override
  Future<PhotoPermissionStatus> check() async {
    final state = await PhotoManager.getPermissionState(
      requestOption: _imageOnly,
    );
    return photoPermissionStatusFrom(state);
  }

  @override
  Future<PhotoPermissionStatus> request() async {
    final state = await PhotoManager.requestPermissionExtend(
      requestOption: _imageOnly,
    );
    return photoPermissionStatusFrom(state);
  }

  @override
  Future<void> openSettings() => PhotoManager.openSetting();
}
