import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapsort/app/theme.dart';
import 'package:snapsort/core/permissions/photo_permission_service.dart';
import 'package:snapsort/features/gallery/presentation/gallery_screen.dart';
import 'package:snapsort/features/gallery/presentation/photo_tile.dart';

import '../../fakes/fake_gallery_repository.dart';
import '../../fakes/fake_photo_permission_service.dart';

Future<void> pumpGallery(
  WidgetTester tester, {
  required FakePhotoPermissionService permission,
  FakeGalleryRepository? repository,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: GalleryScreen(
        permissionService: permission,
        repository: repository ?? FakeGalleryRepository(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows photo tiles when access is already granted', (
    tester,
  ) async {
    await pumpGallery(tester, permission: FakePhotoPermissionService());

    expect(find.byType(PhotoTile), findsNWidgets(3));
    expect(find.text('Allow photo access'), findsNothing);
  });

  testWidgets('explains limited access', (tester) async {
    await pumpGallery(
      tester,
      permission: FakePhotoPermissionService(
        current: PhotoPermissionStatus.limited,
      ),
    );

    expect(find.byType(PhotoTile), findsNWidgets(3));
    expect(
      find.text('You allowed access to selected photos only.'),
      findsOneWidget,
    );
  });

  testWidgets('asks for permission when denied, then shows photos', (
    tester,
  ) async {
    final permission = FakePhotoPermissionService(
      current: PhotoPermissionStatus.denied,
    );
    await pumpGallery(tester, permission: permission);

    expect(find.text('Photo access needed'), findsOneWidget);

    await tester.tap(find.text('Allow photo access'));
    await tester.pumpAndSettle();

    expect(permission.requestCount, 1);
    expect(find.byType(PhotoTile), findsNWidgets(3));
  });

  testWidgets('offers Settings when the request is denied', (tester) async {
    final permission = FakePhotoPermissionService(
      current: PhotoPermissionStatus.denied,
      afterRequest: PhotoPermissionStatus.denied,
    );
    await pumpGallery(tester, permission: permission);

    // Before asking, there is no Settings button.
    expect(find.text('Open Settings'), findsNothing);

    await tester.tap(find.text('Allow photo access'));
    await tester.pumpAndSettle();

    expect(find.text('Open Settings'), findsOneWidget);

    await tester.tap(find.text('Open Settings'));
    await tester.pumpAndSettle();

    expect(permission.openedSettings, isTrue);
  });

  testWidgets('shows a retry button when loading fails', (tester) async {
    await pumpGallery(
      tester,
      permission: FakePhotoPermissionService(),
      repository: FakeGalleryRepository(shouldFail: true),
    );

    expect(find.text('Try again'), findsOneWidget);
    expect(find.byType(PhotoTile), findsNothing);
  });

  testWidgets('shows a message when there are no photos', (tester) async {
    await pumpGallery(
      tester,
      permission: FakePhotoPermissionService(),
      repository: FakeGalleryRepository(photoCount: 0),
    );

    expect(find.text('No photos found.'), findsOneWidget);
  });

  testWidgets('loads the next page when scrolling near the bottom', (
    tester,
  ) async {
    final repository = FakeGalleryRepository(photoCount: 150);
    await pumpGallery(
      tester,
      permission: FakePhotoPermissionService(),
      repository: repository,
    );

    // Only the first page is requested at the start.
    expect(repository.requestedPages, [0]);

    await tester.drag(find.byType(GridView), const Offset(0, -5000));
    await tester.pumpAndSettle();

    expect(repository.requestedPages, contains(1));
  });
}
