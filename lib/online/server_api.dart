/// Sunucu işlevleri (firebase/functions) için istemci.
///
/// Derlemede `--dart-define=FIREBASE_FUNCTIONS=1` ve Firebase yapılandırması
/// verilmişse skor, Günün Bulmacası sonucu, maç sonucu (lig puanı), hediye,
/// telefon değişimi ve satın alma doğrulaması sunucuya sorulur; App Check
/// jetonu (Android: Play Integrity, iOS: App Attest/DeviceCheck) eklenir.
///
/// Verilmemişse ya da işlev dağıtılmamışsa ([call] null döner) istemci eski
/// doğrudan yazma yoluna döner; o yol yalnızca eski güvenlik kurallarıyla
/// çalışır, yeni kurallar dağıtıldıysa sessizce reddedilir (oyun etkilenmez).
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../app/services/store_backend.dart';
import '../core/privacy_mode.dart';
import 'online_service.dart';

/// Sunucu isteği reddetti (geçersiz girdi, hız sınırı, yetki…).
class ServerRejected implements Exception {
  final String code;
  const ServerRejected(this.code);
  @override
  String toString() => 'ServerRejected($code)';
}

/// İşlevi çağırır; işlev yoksa null döner, reddederse [ServerRejected] fırlatır.
typedef ServerCaller = Future<Object?> Function(String name, Map<String, Object?> data);

class ServerApi {
  ServerApi._();

  static const bool _flag = bool.fromEnvironment('FIREBASE_FUNCTIONS');
  static const String region = String.fromEnvironment('FIREBASE_FUNCTIONS_REGION', defaultValue: 'europe-west1');

  /// reCAPTCHA v3 site anahtarı (yalnız web; yoksa web'de sunucu yolu kapalı).
  static const String _webKey = String.fromEnvironment('APP_CHECK_WEB_KEY');

  static ServerCaller? _test;
  static bool? _testEnabled;

  @visibleForTesting
  static void debugUse(ServerCaller? caller, {bool enabled = true}) {
    _test = caller;
    _testEnabled = caller == null ? null : enabled;
  }

  /// Sunucu yolu açık mı. App Check yalnızca Google Play hizmetli Android'de
  /// ve Apple'da kanıtlanabilir; GMS'siz mağaza derlemelerinde (AppGallery,
  /// Amazon…) App Check isteyen işlevler kapalıdır.
  static bool get enabled => _on(appCheck: true);

  /// Satın alma doğrulaması App Check istemez (makbuzu mağaza doğrular):
  /// GMS'siz mağazalarda da açık.
  static bool get purchasesEnabled => _on(appCheck: false);

  /// Geri bildirim (Firestore feedback + feedbackMail işlevi): kapalıysa
  /// mesajlar cihazda bekler.
  static bool get feedbackEnabled => !PrivacyMode.deviceOnly && _on(appCheck: false);

  static bool get _appCheckPossible => kIsWeb ? _webKey.isNotEmpty : StoreFlavor.spec.gms;

  static bool _on({required bool appCheck}) {
    final t = _testEnabled;
    if (t != null) return t;
    if (!_flag || !OnlineConfig.configured) return false;
    // "Yalnız bu cihazda" modunda skor/geri bildirim sunucuya gitmez
    // (geri bildirim cihazda bekler); makbuz doğrulaması açık kalır.
    if (appCheck && PrivacyMode.deviceOnly) return false;
    return !appCheck || _appCheckPossible;
  }

  static Future<void>? _ready;

  /// Firebase ve App Check'i bir kez başlatır.
  static Future<void> ensureReady() => _ready ??= _init();

  static Future<void> _init() async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: OnlineConfig.options);
    if (!_appCheckPossible) return;
    final ac = FirebaseAppCheck.instance;
    if (kIsWeb) {
      await ac.activate(providerWeb: ReCaptchaV3Provider(_webKey));
    } else {
      await ac.activate(
        providerAndroid: kDebugMode ? AndroidDebugProvider() : AndroidPlayIntegrityProvider(),
        providerApple: kDebugMode ? AppleDebugProvider() : AppleAppAttestWithDeviceCheckFallbackProvider(),
      );
    }
  }

  /// Satın alma doğrulamasından önce: oturum yoksa anonim hesap açılır
  /// (profil oluşturulmaz), iade olursa hak bu hesaba bağlı olarak geri alınır.
  static Future<void> ensureSignedIn() async {
    if (_test != null) return;
    await ensureReady();
    if (FirebaseAuth.instance.currentUser == null) await FirebaseAuth.instance.signInAnonymously();
  }

  @visibleForTesting
  static Future<List<({String id, String product})>> Function()? debugRevoked;

  /// Sunucunun iade/geri ödeme nedeniyle geri aldığı satın almalar
  /// (entitlements/{uid}); oturum yoksa ya da sunucu yolu kapalıysa boş.
  static Future<List<({String id, String product})>> revoked() async {
    final t = debugRevoked;
    if (t != null) return t();
    if (!purchasesEnabled) return const [];
    try {
      await ensureReady();
      final u = FirebaseAuth.instance.currentUser;
      if (u == null) return const [];
      final s = await FirebaseFirestore.instance.collection('entitlements').doc(u.uid).get();
      return [
        for (final e in (s.data()?['revoked'] as List?) ?? const [])
          if (e is Map) (id: '${e['id'] ?? ''}', product: '${e['product'] ?? ''}')
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Makbuzu sunucuda doğrular: true/false, ya da null (sunucu yolu yok;
  /// çağıran yerel denetime döner).
  static Future<bool?> verifyPurchase({
    required String platform,
    required String productId,
    required String token,
    String pkg = '',
    String userId = '',
  }) async {
    if (!purchasesEnabled || token.isEmpty) return null;
    try {
      await ensureSignedIn();
      final r = await call('purchaseVerify', {
        'platform': platform,
        'pkg': pkg,
        'productId': productId,
        'token': token,
        if (userId.isNotEmpty) 'userId': userId,
      });
      if (r == null) return null;
      return r['valid'] == true;
    } on ServerRejected {
      return false;
    } catch (_) {
      return null;
    }
  }

  /// İşlevi çağırır. Sunucu yolu kapalıysa, işlev dağıtılmamışsa ya da ağ
  /// yoksa null (çağıran eski yola döner); sunucu reddettiyse [ServerRejected].
  static Future<Map<String, Object?>?> call(String name, Map<String, Object?> data) async {
    // Satın alma ve HUAWEI ID bağlama App Check istemez (makbuzu/jetonu mağaza
    // doğrular); Köylüler ve Gölgeler masası da istemez (bütün mağaza
    // derlemeleri aynı masada oynamalı).
    if (!(kNoAppCheck.contains(name) ? purchasesEnabled : enabled)) return null;
    try {
      final Object? r;
      final t = _test;
      if (t != null) {
        r = await t(name, data);
      } else {
        await ensureReady();
        final res = await FirebaseFunctions.instanceFor(region: region)
            .httpsCallable(name, options: HttpsCallableOptions(timeout: const Duration(seconds: 20)))
            .call<Object?>(data);
        r = res.data;
      }
      if (r is Map) return {for (final e in r.entries) '${e.key}': e.value};
      return const {};
    } on FirebaseFunctionsException catch (e) {
      if (fallbackCodes.contains(e.code)) return null;
      throw ServerRejected(e.code);
    } on ServerRejected catch (e) {
      if (fallbackCodes.contains(e.code)) return null;
      rethrow;
    } on TimeoutException {
      return null;
    }
  }

  /// App Check istemeyen işlevler.
  static const kNoAppCheck = {'purchaseVerify', 'huaweiLink', 'golgeDealRoles', 'golgeAct'};

  /// İşlev yok / ulaşılamıyor: eski yola dönülür.
  static const fallbackCodes = {'not-found', 'unimplemented', 'unavailable', 'deadline-exceeded', 'internal', 'unknown'};
}
