/// Web build: there is no native side. Everything here is a harmless no-op.
class NativeBridge {
  static bool nativeImages = false;
  static Future<String?> copyToDownloads(String path, String name, String mime) async => null;
  static Future<String?> saveImageToAlbum(String path, String name, String mime) async => null;
  static Future<({int w, int h})?> prepareImage(String src, String out, {int maxSide = 4096, int quality = 95}) async => null;
  static Future<void> keepScreenOn(bool on) async {}
  static Future<Map<String, Object?>?> deviceInfo() async => null;
  static Future<Object?> pdfQuery(String method, Map<String, Object?> args) async => null;
  static Future<void> pdfNotice(String method, Map<String, Object?> args) async {}
  static Future<void> pagesNotice(String method, Map<String, Object?> args) async {}
  static Future<bool> openHighlighter(String url, {bool keepAwake = false}) async => false;
  static Future<int?> freeBytes() async => null;
  static Future<int?> pdfPageCount(String path) async => null;
  static Future<bool> renderPdfPage({required String path, required int page, required String out, int maxSide = 1600}) async => false;
  static Future<void> exitApp() async {}
}
