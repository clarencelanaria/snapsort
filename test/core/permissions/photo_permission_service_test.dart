import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:snapsort/core/permissions/photo_permission_service.dart';

void main() {
  group('photoPermissionStatusFrom', () {
    test('full access becomes granted', () {
      expect(
        photoPermissionStatusFrom(PermissionState.authorized),
        PhotoPermissionStatus.granted,
      );
    });

    test('partial access becomes limited', () {
      expect(
        photoPermissionStatusFrom(PermissionState.limited),
        PhotoPermissionStatus.limited,
      );
    });

    test('everything else becomes denied', () {
      expect(
        photoPermissionStatusFrom(PermissionState.denied),
        PhotoPermissionStatus.denied,
      );
      expect(
        photoPermissionStatusFrom(PermissionState.notDetermined),
        PhotoPermissionStatus.denied,
      );
    });
  });
}
