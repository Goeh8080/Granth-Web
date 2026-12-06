/// Web build: Firebase Auth only (Google sign-in with the web popup). No Analytics, no
/// Crashlytics, no push. The Firebase web config is injected at build time with
/// `--dart-define` (see HOSTING.md); nothing secret-like is committed to the repo.
library;

import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../util/log.dart';
import 'analytics.dart';
import 'local_data_wipe.dart';
import 'storage.dart';
import 'support.dart';

const String kFbApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const String kFbAuthDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
const String kFbProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'granth-management');
const String kFbStorageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
const String kFbSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
const String kFbAppId = String.fromEnvironment('FIREBASE_APP_ID');

const String kSignInFailed = 'Sign-in failed, try again';

/// Kept only so the Settings screen compiles; the web build never subscribes to push.
class PushTopics {
  static const all = 'all';
  static const newPraman = 'new_praman';
  static const newTopic = 'new_topic';
  static const trending = 'trending';
  static const daily = 'daily';
  static const toggles = [daily, newPraman, newTopic, trending];
  static const every = [all, ...toggles];
}

class AccountInfo {
  const AccountInfo({required this.email, this.name = '', this.photo = ''});
  final String email, name, photo;
  Map<String, String> toJson() => {'email': email, 'name': name, 'photo': photo};
  static AccountInfo? fromJson(Object? j) =>
      j is Map && j['email'] is String && (j['email'] as String).isNotEmpty ? AccountInfo(email: j['email'] as String, name: '${j['name'] ?? ''}', photo: '${j['photo'] ?? ''}') : null;
}

class FirebaseBridge extends ChangeNotifier {
  FirebaseBridge._();
  static final FirebaseBridge I = FirebaseBridge._();

  static const kAccount = 'granth-account';
  static const kPush = 'granth-push-topics';

  bool ready = false;
  bool busy = false;
  String? error;
  String? stage;
  AccountInfo? _account;

  AccountInfo? get account => _account ??= AccountInfo.fromJson(_decode(Store.I.getString(kAccount)));
  bool get signedIn => account != null;

  String? get uid {
    if (!signedIn || !ready) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static Object? _decode(String? s) {
    try {
      return s == null ? null : jsonDecode(s);
    } catch (_) {
      return null;
    }
  }

  Future<void> init() async {
    if (ready) return;
    if (kFbApiKey.isEmpty || kFbAppId.isEmpty) {
      log('firebase: web config missing (build without --dart-define values)');
      return;
    }
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: kFbApiKey,
          appId: kFbAppId,
          messagingSenderId: kFbSenderId,
          projectId: kFbProjectId,
          authDomain: kFbAuthDomain,
          storageBucket: kFbStorageBucket,
        ),
      ).timeout(const Duration(seconds: 8));
      ready = true;
    } catch (e) {
      log('firebase: init: $e');
      return;
    }
    try {
      // The signed-in Firebase user wins over the cached copy.
      final u = await FirebaseAuth.instance.authStateChanges().first.timeout(const Duration(seconds: 4));
      if (u == null && _account != null) await _setAccount(null);
      if (u != null && u.email != null) await _setAccount(AccountInfo(email: u.email!, name: u.displayName ?? '', photo: u.photoURL ?? ''));
    } catch (_) {}
    notifyListeners();
  }

  /// No crash reporting on web.
  void recordError(Object e, StackTrace? st) {}

  Future<void> _setAccount(AccountInfo? a) async {
    _account = a;
    if (a == null) {
      await Store.I.remove(kAccount);
    } else {
      await Store.I.setString(kAccount, jsonEncode(a.toJson()));
    }
    notifyListeners();
  }

  void _stage(String s) {
    stage = s;
    notifyListeners();
  }

  /// Google sign-in through the Firebase web popup. Returns null on success, or a Hindi message.
  Future<String?> signIn() async {
    if (busy) return null;
    busy = true;
    error = null;
    _stage('Google से जुड़ रहे हैं…');
    try {
      if (!ready) await init();
      if (!ready) return error = 'लॉगिन अभी उपलब्ध नहीं है (Firebase चालू नहीं)।';
      final provider = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
      final cred = await FirebaseAuth.instance.signInWithPopup(provider);
      final u = cred.user;
      if (u == null) return error = kSignInFailed;
      await _setAccount(AccountInfo(email: u.email ?? '', name: u.displayName ?? '', photo: u.photoURL ?? ''));
      return null;
    } on FirebaseAuthException catch (e) {
      log('firebase auth sign-in failed: ${e.code}');
      if (e.code == 'popup-closed-by-user' || e.code == 'cancelled-popup-request') return error = 'लॉगिन रद्द हो गया।';
      if (e.code == 'popup-blocked') return error = 'ब्राउज़र ने popup रोक दिया है — popup की अनुमति दें और दोबारा कोशिश करें।';
      if (e.code == 'unauthorized-domain') return error = 'यह वेबसाइट अभी Firebase में जोड़ी नहीं गई है (Authorized domains)।';
      return error = 'लॉगिन नहीं हो सका (${e.code})। कृपया दोबारा प्रयास करें।';
    } catch (e) {
      log('sign-in failed: $e');
      return error = 'Google लॉगिन नहीं हो सका। कृपया दोबारा प्रयास करें।';
    } finally {
      busy = false;
      stage = null;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      if (ready) await FirebaseAuth.instance.signOut();
    } catch (e) {
      log('sign-out: $e');
    }
    busy = false;
    error = null;
    stage = null;
    await Store.I.remove(Store.kLoginSeen);
    await _setAccount(null);
  }

  /// Account deletion is just an API call to the Worker (POST /account/delete).
  Future<String?> deleteAccount() async {
    if (!ready) return 'खाता अभी हटाया नहीं जा सकता (Firebase चालू नहीं)।';
    final deletingUid = uid;
    busy = true;
    error = null;
    _stage('खाता हटाया जा रहा है…');
    try {
      final tok = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      var r = await SupportService.I.deleteAccountData(tok, appInstanceId: null);
      if (r.status != 200) {
        log('account delete: server ${r.status} ${r.code}');
        return error = SupportService.deleteErrorText(r.status, r.code, dataDeleted: r.dataDeleted);
      }
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      await Analytics.I.rotateInstallId();
      await LocalDataWipe.afterAccountDelete(uid: deletingUid);
      await Store.I.remove(Store.kLoginSeen);
      await _setAccount(null);
      return null;
    } catch (e) {
      log('account delete failed: $e');
      return error = 'खाता हटाया नहीं जा सका। कृपया फिर कोशिश करें।';
    } finally {
      busy = false;
      stage = null;
      notifyListeners();
    }
  }

  /// A Firebase ID token for the Worker, or null.
  Future<String?> idToken() async {
    try {
      return ready ? await FirebaseAuth.instance.currentUser?.getIdToken() : null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> googleIdToken({bool forceRefresh = false}) async {
    try {
      if (!ready || !signedIn) return null;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || !user.providerData.any((p) => p.providerId == 'google.com')) return null;
      final result = await user.getIdTokenResult(forceRefresh);
      return result.signInProvider == 'google.com' ? result.token : null;
    } catch (_) {
      return null;
    }
  }

  // Push topics: remembered as a setting only, never subscribed on web.
  Set<String> get topics => {...PushTopics.every};
  bool subscribed(String t) => topics.contains(t);
  Future<void> setTopic(String t, bool on) async {}
  Future<void> syncTopics() async {}

  static String? linkFor(Map<String, dynamic> data) => null;
}
