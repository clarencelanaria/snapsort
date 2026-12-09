import 'package:flutter_test/flutter_test.dart';
import 'package:snapsort/features/screenshots/data/screenshot_album_matcher.dart';

void main() {
  group('isScreenshotAlbumName', () {
    test('matches common screenshot folder names', () {
      for (final name in [
        'Screenshots',
        'Screenshot',
        'screenshots',
        'Screen Shots',
        'Screen_Shots',
        'screen-shots',
        'Screencaps',
      ]) {
        expect(isScreenshotAlbumName(name), isTrue, reason: name);
      }
    });

    test('ignores other albums', () {
      for (final name in [
        'Camera',
        'Recent',
        'Download',
        'WhatsApp Images',
        'Pictures',
        '',
      ]) {
        expect(isScreenshotAlbumName(name), isFalse, reason: name);
      }
    });
  });
}
