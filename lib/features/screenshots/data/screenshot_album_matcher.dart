/// Decides whether a photo album (a folder on the phone) holds screenshots,
/// based only on its name.
///
/// Android phones name the folder slightly differently: "Screenshots",
/// "Screenshot", "Screen Shots", "Screen_Shots" and so on. We lowercase the
/// name and remove spaces, underscores and dashes, then look for known words.
bool isScreenshotAlbumName(String albumName) {
  final simplified = albumName.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  return simplified.contains('screenshot') || simplified.contains('screencap');
}
