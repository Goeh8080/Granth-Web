import 'package:flutter/foundation.dart';

/// Web build: no system notifications.
class PdfNotify {
  PdfNotify._();
  static final PdfNotify I = PdfNotify._();
  final ValueNotifier<int> hint = ValueNotifier(0);
  void attach() {}
  Future<void> ensurePermission() async {}
  Future<void> openSettings() async {}
  void done(Object job, Object? uri) {}
  void failed(Object job) {}
}
