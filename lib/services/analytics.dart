import 'dart:math';

import 'storage.dart';

/// Web build: NO tracking. This keeps only a random install id (kept in this browser) that
/// the Worker needs for its own rate limits (AI, support, account delete). Nothing is
/// counted, queued or sent: no events, no screen views, no usage numbers, no device key.
class Analytics {
  Analytics._();
  static final Analytics I = Analytics._();
  static const kIid = 'granth-iid';
  String? _iid;

  String get iid {
    var v = _iid ?? Store.I.getString(kIid);
    if (v == null || v.isEmpty) {
      final r = Random.secure();
      v = 'i${List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join()}';
      Store.I.setString(kIid, v);
    }
    return _iid = v;
  }

  Future<void> rotateInstallId() async {
    _iid = null;
    await Store.I.remove(kIid);
  }

  // Every call below is intentionally a no-op.
  void fb(String name, [Map<String, String?> params = const {}]) {}
  void named(String name, {String? id, String? text, String? reason, Map<String, String?> extra = const {}}) {}
  void start() {}
  void syncResult(bool ok, [String kind = 'other']) {}
  void pdfResult(bool ok, [String kind = 'other']) {}
  void aiAsked() {}
  void aiAnswered() {}
  void aiFailed(String question, String reason) {}
  void aiCiteTap([String? granthId]) {}
  static String kindOf(Object e) => 'other';
}
