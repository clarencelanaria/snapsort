import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapsort/app/theme.dart';
import 'package:snapsort/core/permissions/photo_permission_service.dart';
import 'package:snapsort/features/gallery/presentation/photo_tile.dart';
import 'package:snapsort/features/screenshots/presentation/screenshots_screen.dart';

import '../../fakes/fake_gallery_repository.dart';
import '../../fakes/fake_photo_permission_service.dart';

Future<void> pumpScreenshots(
  WidgetTester tester, {
  required FakePhotoPermissionService permission,
  FakeGalleryRepository? repository,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: ScreenshotsScreen(
        permissionService: permission,
        repository: repository ?? FakeGalleryRepository(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows only screenshots, not regular photos', (tester) async {
    await pumpScreenshots(
      tester,
      permission: FakePhotoPermissionService(),
      repository: FakeGalleryRepository(photoCount: 5, screenshotCount: 2),
    );

    // 2 screenshots, even though the fake phone holds 5 photos.
    expect(find.byType(PhotoTile), findsNWidgets(2));
  });

  testWidgets('shows a message when there are no screenshots', (tester) async {
    await pumpScreenshots(
      tester,
      permission: FakePhotoPermissionService(),
      repository: FakeGalleryRepository(screenshotCount: 0),
    );

    expect(find.text('No screenshots found.'), findsOneWidget);
  });

  testWidgets('asks for permission with screenshot-specific wording', (
    tester,
  ) async {
    final permission = FakePhotoPermissionService(
      current: PhotoPermissionStatus.denied,
    );
    await pumpScreenshots(tester, permission: permission);

    expect(
      find.text(
        'SnapSort needs permission to find your screenshots. They stay on your device.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Allow photo access'));
    await tester.pumpAndSettle();

    expect(permission.requestCount, 1);
    expect(find.byType(PhotoTile), findsNWidgets(2));
  });
}
