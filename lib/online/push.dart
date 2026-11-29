/// Sıra bekletmeli maçta uygulama kapalıyken "sıra sende" bildirimi (FCM).
///
/// Açık olduğu koşullar: Firebase yapılandırılmış, sunucu işlevleri açık
/// (`FIREBASE_FUNCTIONS=1`; tetikleyici `asyncTurnPush`), mobil cihaz,
/// Android'de Google Play hizmetleri (GMS'siz mağaza derlemelerinde kapalı),
/// çocuk modu değil. Aksi halde eski yol: uygulama açıkken
/// [AsyncTurnWatcher] bildirir.
///
/// İzin yalnız kullanıcı ilk sıra bekletmeli maçını açınca ya da kabul edince
/// istenir. Belirteç `pushTokens/{uid}` belgesine (yalnız sahibi okur/yazar)
/// cihaz diliyle yazılır; hesap silinince belge de silinir.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../app/services/store_backend.dart';
import 'firebase_backend.dart';
import 'online_service.dart';
import 'server_api.dart';

class PushTurns {
  PushTurns._();

  @visibleForTesting
  static bool? debugEnabled;

  /// Bu derlemede ve cihazda kapalıyken bildirim gönderilebilir mi.
  static bool get supported {
    final d = debugEnabled;
    if (d != null) return d;
    if (kIsWeb || !ServerApi.enabled) return false;
    if (defaultTargetPlatform == TargetPlatform.android) return StoreFlavor.spec.gms;
    return defaultTargetPlatform == TargetPlatform.iOS;
  }

  static bool _registered = false;
  static StreamSubscription<String>? _refresh;

  /// Bildirim izni ister ve belirteci kaydeder (bir kez). [lang]: bildirim dili.
  static Future<bool> register(String lang, {bool kids = false}) async {
    if (kids || !supported || _registered) return _registered;
    if (Online.instance.backend is! FirebaseBackend) return false;
    try {
      final fm = FirebaseMessaging.instance;
      final perm = await fm.requestPermission(alert: true, badge: true, sound: true);
      if (perm.authorizationStatus == AuthorizationStatus.denied) return false;
      final token = await fm.getToken();
      if (token == null) return false;
      await _save(token, lang);
      _refresh ??= fm.onTokenRefresh.listen((t) => unawaited(_save(t, lang).catchError((Object _) {})));
      _registered = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _save(String token, String lang) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final ref = FirebaseFirestore.instance.collection('pushTokens').doc(uid);
    await FirebaseFirestore.instance.runTransaction((t) async {
      final s = await t.get(ref);
      final list = [
        for (final e in (s.data()?['tokens'] as List?) ?? const [])
          if (e is Map && e['t'] != token) {'t': '${e['t']}', 'lang': '${e['lang'] ?? 'en'}'},
      ];
      list.insert(0, {'t': token, 'lang': lang});
      t.set(ref, {'tokens': list.take(10).toList(), 'ts': FieldValue.serverTimestamp()});
    });
  }

  /// Bildirime dokunulup uygulama açıldıysa ilgili maç: (oyun, maç kimliği).
  static Future<(String, String)?> openedFrom() async {
    if (!supported) return null;
    try {
      final m = await FirebaseMessaging.instance.getInitialMessage();
      return _parse(m);
    } catch (_) {
      return null;
    }
  }

  /// Uygulama arka plandayken bildirime dokunuldu.
  static Stream<(String, String)> get opened {
    if (!supported) return const Stream.empty();
    return FirebaseMessaging.onMessageOpenedApp.map(_parse).where((x) => x != null).cast<(String, String)>();
  }

  static (String, String)? _parse(RemoteMessage? m) {
    final d = m?.data ?? const {};
    if (d['kind'] != 'turn') return null;
    final id = '${d['matchId'] ?? ''}', g = '${d['gameId'] ?? ''}';
    return id.isEmpty || g.isEmpty ? null : (g, id);
  }

  /// Hesap silinirken belirteçler de silinir.
  static Future<void> forget() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || !supported) return;
    await FirebaseFirestore.instance.collection('pushTokens').doc(uid).delete().catchError((Object _) {});
    _registered = false;
  }
}
