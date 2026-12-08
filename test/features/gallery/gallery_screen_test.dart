import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapsort/app/theme.dart';
import 'package:snapsort/core/permissions/photo_permission_service.dart';
import 'package:snapsort/features/gallery/presentation/gallery_screen.dart';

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
  testWidgets('loads photos when access is already granted', (tester) async {
    await pumpGallery(tester, permission: FakePhotoPermissionService());

    expect(find.text('Loaded 3 photos'), findsOneWidget);
    expect(find.text('Allow photo access'), findsNothing);
  });

  testWidgets('explains limited access', (tester) async {
    await pumpGallery(
      tester,
      permission: FakePhotoPermissionService(
        current: PhotoPermissionStatus.limited,
      ),
    );

    expect(find.text('Loaded 3 photos'), findsOneWidget);
    expect(
      find.text('You allowed access to selected photos only.'),
      findsOneWidget,
    );
  });

  testWidgets('asks for permission when denied, then loads photos', (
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
    expect(find.text('Loaded 3 photos'), findsOneWidget);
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
    expect(find.text('Loaded 3 photos'), findsNothing);
  });
}
