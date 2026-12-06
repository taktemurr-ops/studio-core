/// Firebase (Authentication + Cloud Firestore) arka ucu.
///
/// Veri düzeni (kurallar: firebase/firestore.rules):
///   users/{uid}                 profil (ad, avatar, 16+, kod, puanlar, hediyeler, engellenenler)
///   users/{uid}/friends/{fuid}  arkadaşlar
///   users/{uid}/invites/{auto}  arkadaşlardan masa davetleri
///   codes/{code}                arkadaş kodu → uid
///   saves/{uid}/blobs/{key}     bulut kayıt
///   boards/{board}/scores/{uid} skor tabloları
///   daily/{board}/results/{uid} Günün Bulmacası sonuçları (günün ilk sonucu; değiştirilemez)
///   matches/{id}                maç (oyun, koltuklar, tohum, durum, kalp atışları, sürüm v, rövanş next; TTL: expireAt)
///   matches/{id}/moves/{n}      hamleler (n: sıra numarası; aynı n'ye ikinci yazma reddedilir; TTL: expireAt)
///   matches/{id}/events/{auto}  sohbet ve hediyeler (TTL: expireAt)
///   matches/{id}/live/{s}_{k}   gerçek zamanlı kanal: koltuk s'nin k. halka yuvası (üzerine yazılır, TTL: expireAt)
///   matchCodes/{code}           masa kodu → maç kimliği (kodla katılım; özel maçlar listelenemez, TTL: expireAt)
///   transfers/{code}            telefon değişimi (12 karakter kod, TTL: expireAt)
///   reports/{auto}              şikâyetler (yalnızca yazılır; panelden okunur)
///   cloud/{uid}                 bulut kayıt anlık görüntüsü meta (rev, an, cihaz, özet)
///   cloud/{uid}/blobs/{oyun}    anlık görüntünün kayıtları
///   matches/{id}.async          sıra bekletmeli maç (humans, turn, at; TTL 30 gün)
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert' show utf8;

import 'package:cryptography/cryptography.dart' as cg;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../app/services/store_backend.dart';
import 'live_ring.dart';
import 'online.dart';
import 'social.dart';
import 'server_api.dart';

class FirebaseBackend implements OnlineBackend, SocialBackend {
  final FirebaseFirestore db;
  final FirebaseAuth auth;
  /// Arkadaş, masa ve telefon değişimi kodları tahmin edilemesin diye
  /// kriptografik rastgele kaynak (kod = erişim anahtarı).
  final math.Random _r = math.Random.secure();
  Profile? _me;

  FirebaseBackend({FirebaseFirestore? db, FirebaseAuth? auth})
      : db = db ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance {
    socialQuickSignIn = quickSignIn;
    socialRecordConsent = recordConsent;
  }

  /// Koşul kabulünü kullanıcının kendi belgesine yazar (yalnız bağlı hesap).
  Future<void> recordConsent(String app, String version, int atMs) async {
    final u = auth.currentUser;
    if (u == null || u.isAnonymous) return;
    await db.collection('users').doc(u.uid).collection('consents').doc(app).set({'app': app, 'version': version, 'at': atMs});
  }

  String get uid => auth.currentUser!.uid;

  /// Bu cihazda daha önce açılmış bir çevrimiçi hesap var mı.
  static Future<bool> hasSession() async =>
      (await FirebaseAuth.instance.authStateChanges().first.timeout(const Duration(seconds: 5), onTimeout: () => null)) != null;

  @override
  Profile? get me => _me;

  @override
  Future<Profile> signIn() async {
    if (auth.currentUser == null) await auth.signInAnonymously();
    final ref = db.collection('users').doc(uid);
    final snap = await ref.get();
    if (snap.exists) {
      await _readLinks();
      return _me = Profile.fromJson({...snap.data()!, 'uid': uid});
    }
    // Yeni hesap: otomatik ad ve benzersiz arkadaş kodu.
    String code;
    do {
      code = makeCode(_r);
    } while ((await db.collection('codes').doc(code).get()).exists);
    unawaited(_readLinks());
    final p = Profile(uid: uid, name: makeName(_r), code: code);
    await db.collection('codes').doc(code).set({'uid': uid});
    await ref.set({...p.toJson(), 'created': FieldValue.serverTimestamp()});
    return _me = p;
  }

  @override
  Future<void> saveProfile(Profile p) async {
    _me = p;
    final j = p.toJson();
    // Lig puanı ve hediye sayaçlarını yalnızca sunucu yazar (kurallar reddeder).
    if (ServerApi.enabled) {
      j.remove('rating');
      j.remove('gifts');
    }
    await db.collection('users').doc(p.uid).set(j, SetOptions(merge: true));
  }

  /// Sunucu işlevini çağırır: true = sunucu işledi (kabul ya da ret), false =
  /// işlev yok/kapalı (eski doğrudan yazma yolu denenir).
  Future<bool> _server(String name, Map<String, Object?> data) async {
    try {
      return await ServerApi.call(name, data) != null;
    } on ServerRejected {
      return true;
    }
  }

  @override
  Future<Profile?> profileOf(String id) async {
    final s = await db.collection('users').doc(id).get();
    return s.exists ? Profile.fromJson({...s.data()!, 'uid': id}) : null;
  }

  @override
  Future<Profile?> addFriend(String code) async {
    final c = await db.collection('codes').doc(code.toUpperCase()).get();
    final f = c.data()?['uid'] as String?;
    if (f == null || f == uid) return null;
    await db.collection('users').doc(uid).collection('friends').doc(f).set({'at': FieldValue.serverTimestamp()});
    await db.collection('users').doc(f).collection('friends').doc(uid).set({'at': FieldValue.serverTimestamp()});
    return profileOf(f);
  }

  @override
  Future<List<Profile>> friends() async {
    final q = await db.collection('users').doc(uid).collection('friends').limit(200).get();
    final out = <Profile>[];
    for (final d in q.docs) {
      final p = await profileOf(d.id);
      if (p != null) out.add(p);
    }
    return out;
  }

  @override
  Future<void> submitScore(String board, int score) async {
    // Lig tablosunu (r_) maç sonucundan sunucu yazar.
    if (board.startsWith('r_') && ServerApi.enabled) return;
    if (await _server('scoreSubmit', {'board': board, 'score': score})) return;
    final ref = db.collection('boards').doc(board).collection('scores').doc(uid);
    await db.runTransaction((t) async {
      final old = await t.get(ref);
      final prev = (old.data()?['score'] as num?)?.toInt() ?? -1;
      if (score > prev) {
        t.set(ref, {'score': score, 'name': _me?.name ?? '', 'avatar': _me?.avatar ?? 0, 'ts': FieldValue.serverTimestamp()});
      }
    });
  }

  @override
  Future<List<ScoreEntry>> top(String board, {int limit = 50}) async {
    final q = await db.collection('boards').doc(board).collection('scores').orderBy('score', descending: true).limit(limit).get();
    return [
      for (final d in q.docs)
        ScoreEntry(d.id, d.data()['name'] as String? ?? '', (d.data()['score'] as num).toInt(), (d.data()['avatar'] as num?)?.toInt() ?? 0)
    ];
  }

  @override
  Future<void> submitDailyResult(String board, DailyScore s) async {
    if (await _server('dailySubmit', {'board': board, 'ms': s.ms, 'moves': s.moves, 'score': s.score, 'm': s.mode})) return;
    final ref = db.collection('daily').doc(board).collection('results').doc(uid);
    // Kurallar güncellemeye izin vermez: yalnızca günün ilk sonucu yazılır.
    if ((await ref.get()).exists) return;
    await ref.set({
      'ms': s.ms,
      'moves': s.moves,
      'score': s.score,
      'm': s.mode,
      'k': s.key,
      'name': _me?.name ?? '',
      'avatar': _me?.avatar ?? 0,
      'at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<DailyScore>> dailyTop(String board, {int limit = 50}) async {
    final q = await db.collection('daily').doc(board).collection('results').orderBy('k').limit(limit).get();
    return [
      for (final d in q.docs)
        DailyScore(
          d.id,
          d.data()['name'] as String? ?? '',
          (d.data()['avatar'] as num?)?.toInt() ?? 0,
          (d.data()['ms'] as num?)?.toInt() ?? 0,
          (d.data()['moves'] as num?)?.toInt() ?? 0,
          (d.data()['score'] as num?)?.toInt() ?? 0,
          d.data()['m'] as String? ?? 't',
        )
    ];
  }

  @override
  Future<void> saveBlob(String key, String json) =>
      db.collection('saves').doc(uid).collection('blobs').doc(key).set({'v': json, 'ts': FieldValue.serverTimestamp()});

  @override
  Future<String?> loadBlob(String key) async =>
      (await db.collection('saves').doc(uid).collection('blobs').doc(key).get()).data()?['v'] as String?;

  Map<String, Object?> get _mySeat => {'uid': uid, 'name': _me?.name ?? '', 'avatar': _me?.avatar ?? 0, 'vip': _me?.vip ?? false};

  /// Masa ömrü: TTL ilkesi (matches.expireAt) terk edilmiş masaları siler.
  static const matchTtl = Duration(days: 1);

  @override
  Future<OnlineMatch> createMatch(String gameId, int seats, {bool private = true, String version = '', int asyncHumans = 0}) async {
    final ref = db.collection('matches').doc();
    // Masa kodu benzersiz olsun: kodla katılım matchCodes/{kod} üzerinden.
    String code;
    do {
      code = makeCode(_r);
    } while ((await db.collection('matchCodes').doc(code).get()).exists);
    await ref.set({
      'gameId': gameId,
      'size': seats,
      'seed': _r.nextInt(1 << 30),
      'code': code,
      'private': private,
      'host': uid,
      'status': 'waiting',
      'seats': [_mySeat],
      'uids': [uid],
      'rating': _me?.ratingFor(gameId) ?? 1000,
      'created': FieldValue.serverTimestamp(),
      'beats': {uid: FieldValue.serverTimestamp()},
      if (version.isNotEmpty) 'v': version,
      if (asyncHumans > 0) ...{'async': true, 'humans': asyncHumans, 'turn': 0, 'at': FieldValue.serverTimestamp()},
      'expireAt': Timestamp.fromDate(DateTime.now().add(asyncHumans > 0 ? asyncTtl : matchTtl)),
    });
    await db.collection('matchCodes').doc(code).set({
      'match': ref.id,
      'by': uid,
      'expireAt': Timestamp.fromDate(DateTime.now().add(asyncHumans > 0 ? asyncTtl : const Duration(days: 1))),
    });
    return _FsMatch.open(this, ref);
  }

  Future<OnlineMatch?> _join(DocumentReference<Map<String, dynamic>> ref, {String version = ''}) async {
    final ok = await db.runTransaction<bool>((t) async {
      final s = await t.get(ref);
      final d = s.data();
      if (d == null || d['status'] != 'waiting') return false;
      final tv = d['v'] as String? ?? '';
      if (version.isNotEmpty && tv != version) throw OnlineVersionMismatch(tv, version);
      final seats = List<Map<String, dynamic>>.from((d['seats'] as List).map((e) => Map<String, dynamic>.from(e as Map)));
      if (seats.length >= (d['size'] as num).toInt() || seats.any((x) => x['uid'] == uid)) return false;
      seats.add(Map<String, dynamic>.from(_mySeat));
      t.update(ref, {
        'seats': seats,
        'uids': FieldValue.arrayUnion([uid]),
        'beats.$uid': FieldValue.serverTimestamp(),
        if (seats.length == (d['size'] as num).toInt()) 'status': 'playing',
      });
      return true;
    });
    if (!ok) return null;
    final m = await _FsMatch.open(this, ref);
    // Sıra bekletmeli maç: davetli herkes oturduysa kalan koltuklara bot (katılan yazar).
    if (m.isAsync && m.status == MatchStatus.waiting && m.seats.length >= m.humans) {
      await m.fillWithBotsAndStart().catchError((Object _) {});
    }
    return m;
  }

  @override
  Future<OnlineMatch?> joinByCode(String code, {String version = ''}) async {
    final c = code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{4,12}$').hasMatch(c)) return null;
    final s = await db.collection('matchCodes').doc(c).get();
    final id = s.data()?['match'];
    if (id is! String || id.isEmpty) return null;
    return _join(db.collection('matches').doc(id), version: version);
  }

  /// Ev sahibinin kalp atışı taze mi (bekleyen masalar 15 sn'de bir atar).
  /// Listede sunucu saati yok: cihaz saatine göre geniş payla (90 sn) bakılır.
  static bool hostAlive(Map<String, dynamic> j, DateTime now) {
    final host = j['host'];
    final b = ((j['beats'] as Map?) ?? const {})[host];
    if (b is! Timestamp) return true;
    return now.difference(b.toDate()).inSeconds.abs() <= 90;
  }

  @override
  Future<List<TableInfo>> openTables(String gameId, int seats, {String version = ''}) async {
    final q = await db
        .collection('matches')
        .where('gameId', isEqualTo: gameId)
        .where('size', isEqualTo: seats)
        .where('private', isEqualTo: false)
        .where('status', isEqualTo: 'waiting')
        .orderBy('created')
        .limit(30)
        .get();
    final blocked = _me?.blocked ?? const <String>{};
    final out = <TableInfo>[];
    final now = DateTime.now();
    for (final d in q.docs) {
      final j = d.data();
      if (blocked.contains(j['host'])) continue;
      if ((j['v'] as String? ?? '') != version || !hostAlive(j, now)) continue;
      final seats0 = (j['seats'] as List?) ?? const [];
      if (seats0.isEmpty || seats0.length >= seats) continue;
      final h = Seat.fromJson(Map<String, dynamic>.from(seats0.first as Map));
      out.add(TableInfo(d.id, gameId, h.label, h.avatar, seats0.length, seats, (j['rating'] as num?)?.toInt() ?? 1000));
    }
    return out;
  }

  @override
  Future<OnlineMatch?> joinTable(String matchId, {String version = ''}) =>
      _join(db.collection('matches').doc(matchId), version: version);

  @override
  Future<OnlineMatch?> rejoin(String matchId, {bool ended = false}) async {
    final ref = db.collection('matches').doc(matchId);
    final d = (await ref.get()).data();
    final okStatus = d != null && (d['status'] == 'playing' || (ended && d['status'] == 'done'));
    if (d == null || !okStatus || !((d['uids'] as List?) ?? const []).contains(uid)) return null;
    // Masadan bilerek kalkan (yenik sayılan) oyuncu geri dönmez.
    final beat = ((d['beats'] as Map?) ?? const {})[uid];
    if (beat is Timestamp && beat.millisecondsSinceEpoch <= 0) return null;
    return _FsMatch.open(this, ref, replay: true);
  }

  @override
  Future<void> sendInvite(String toUid, Invite invite) =>
      db.collection('users').doc(toUid).collection('invites').add({...invite.toJson(), 'from': uid, 'ts': FieldValue.serverTimestamp()});

  @override
  Stream<Invite> invites() async* {
    final since = DateTime.now().millisecondsSinceEpoch - 10 * 60 * 1000;
    final q = db.collection('users').doc(uid).collection('invites').where('at', isGreaterThan: since);
    await for (final snap in q.snapshots()) {
      for (final c in snap.docChanges) {
        if (c.type != DocumentChangeType.added) continue;
        yield Invite.fromJson(c.doc.id, c.doc.data()!);
      }
    }
  }

  @override
  Future<void> deleteInvite(String id) => db.collection('users').doc(uid).collection('invites').doc(id).delete();

  @override
  Future<OnlineMatch> quickMatch(String gameId, int seats, int rating, {String version = ''}) async {
    final q = await db
        .collection('matches')
        .where('gameId', isEqualTo: gameId)
        .where('size', isEqualTo: seats)
        .where('private', isEqualTo: false)
        .where('status', isEqualTo: 'waiting')
        .orderBy('created')
        .limit(10)
        .get();
    final blocked = _me?.blocked ?? const <String>{};
    final now = DateTime.now();
    for (final d in q.docs) {
      final j = d.data();
      final r = (j['rating'] as num?)?.toInt() ?? 1000;
      if ((r - rating).abs() > 400 || blocked.contains(j['host'])) continue;
      if ((j['v'] as String? ?? '') != version || !hostAlive(j, now)) continue;
      final m = await _join(d.reference, version: version).catchError((Object _) => null);
      if (m != null) return m;
    }
    return createMatch(gameId, seats, private: false, version: version);
  }

  @override
  Future<void> report(String target, String reason, {String matchId = '', String text = ''}) =>
      db.collection('reports').add({'by': uid, 'target': target, 'reason': reason, 'match': matchId, 'text': text, 'ts': FieldValue.serverTimestamp()});

  @override
  Future<void> block(String target) async {
    _me?.blocked.add(target);
    await db.collection('users').doc(uid).update({'blocked': FieldValue.arrayUnion([target])});
  }

  @override
  Future<String> createTransfer(Map<String, String> blobs) async {
    final code = makeCode(_r, 12);
    final ref = db.collection('transfers').doc(code);
    await ref.set({
      'by': uid,
      'profile': _me?.toJson() ?? {},
      'created': FieldValue.serverTimestamp(),
      'expireAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 7))),
    });
    for (final e in blobs.entries) {
      await ref.collection('blobs').doc(e.key).set({'v': e.value});
    }
    return code;
  }

  @override
  Future<Map<String, String>?> claimTransfer(String code) async {
    final c = code.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{12}$').hasMatch(c)) return null;
    final ref = db.collection('transfers').doc(c);
    final s = await ref.get();
    if (!s.exists) return null;
    final old = Profile.fromJson({...Map<String, dynamic>.from(s.data()!['profile'] as Map), 'uid': uid});
    final me = _me!;
    me
      ..name = old.name
      ..avatar = old.avatar
      ..age16 = old.age16
      ..terms = old.terms;
    me.rating.addAll(old.rating);
    me.gifts.addAll(old.gifts);
    await saveProfile(me);
    // Sunucu yolu: lig puanı ve hediyeler eski hesabın sunucudaki profilinden
    // taşınır (anlık kopyadaki değerlere güvenilmez), sonra profil yenilenir.
    if (await _server('transferClaim', {'code': c})) {
      final fresh = await profileOf(uid);
      if (fresh != null) {
        me.rating
          ..clear()
          ..addAll(fresh.rating);
        me.gifts
          ..clear()
          ..addAll(fresh.gifts);
      }
    }
    final out = <String, String>{};
    final q = await ref.collection('blobs').get();
    for (final d in q.docs) {
      out[d.id] = d.data()['v'] as String;
      await saveBlob(d.id, out[d.id]!);
      await d.reference.delete();
    }
    await ref.delete();
    return out;
  }

  @override
  Future<void> deleteAccount() async {
    final me = _me;
    final friends = await db.collection('users').doc(uid).collection('friends').get();
    for (final f in friends.docs) {
      await db.collection('users').doc(f.id).collection('friends').doc(uid).delete().catchError((_) {});
      await f.reference.delete();
    }
    final inv = await db.collection('users').doc(uid).collection('invites').get();
    for (final i in inv.docs) {
      await i.reference.delete();
    }
    final blobs = await db.collection('saves').doc(uid).collection('blobs').get();
    for (final b in blobs.docs) {
      await b.reference.delete();
    }
    if (me != null) await db.collection('codes').doc(me.code).delete().catchError((_) {});
    await db.collection('users').doc(uid).delete();
    await auth.currentUser?.delete();
    _me = null;
  }

  @override
  Future<void> recordGift(String toUid, String gift) =>
      db.collection('users').doc(toUid).update({'gifts.$gift': FieldValue.increment(1)});

  // ---- SocialBackend ----

  static const _providerIds = {LinkKind.google: 'google.com', LinkKind.apple: 'apple.com', LinkKind.email: 'password'};

  /// HUAWEI ID bağlı mı (links/{uid}, sunucu yazar; signIn'de okunur).
  bool _huawei = false;

  Future<void> _readLinks() async {
    try {
      _huawei = (await db.collection('links').doc(uid).get()).data()?['huawei'] == true;
    } catch (_) {}
  }

  /// HUAWEI ID: jeton mağazadan, doğrulama ve eşleme sunucuda (huaweiLink).
  Future<LinkResult> _huaweiLink({required bool asSignIn}) async {
    final token = await StoreBackends.current.storeIdToken().catchError((Object _) => null);
    if (token == null) return LinkResult.cancelled;
    try {
      final r = await ServerApi.call('huaweiLink', {'idToken': token, 'signIn': asSignIn});
      if (r == null) return LinkResult.unavailable;
      if (r['inUse'] == true) return LinkResult.inUse;
      final ct = r['token'];
      if (asSignIn && ct is String && ct.isNotEmpty) {
        await auth.signInWithCustomToken(ct);
        _me = null;
        await signIn();
        return LinkResult.switched;
      }
      if (r['linked'] == true) {
        _huawei = true;
        return LinkResult.linked;
      }
      return LinkResult.failed;
    } on ServerRejected catch (e) {
      return e.code == 'unauthenticated' || e.code == 'invalid-argument' ? LinkResult.badCredentials : LinkResult.failed;
    } catch (_) {
      return LinkResult.failed;
    }
  }

  @override
  Set<LinkKind> get linked => {
        if (_huawei) LinkKind.huawei,
        for (final p in auth.currentUser?.providerData ?? const <UserInfo>[])
          for (final e in _providerIds.entries)
            if (e.value == p.providerId) e.key,
      };

  LinkResult _why(FirebaseAuthException e) => switch (e.code) {
        'credential-already-in-use' || 'email-already-in-use' || 'account-exists-with-different-credential' => LinkResult.inUse,
        'wrong-password' || 'invalid-credential' || 'invalid-email' || 'weak-password' || 'user-not-found' => LinkResult.badCredentials,
        'operation-not-allowed' || 'unimplemented' || 'invalid-api-key' || 'app-not-authorized' => LinkResult.unavailable,
        'web-context-canceled' || 'canceled' || 'user-cancelled' || 'popup-closed-by-user' => LinkResult.cancelled,
        'provider-already-linked' => LinkResult.linked,
        _ => LinkResult.failed,
      };

  AuthProvider _provider(LinkKind k) => k == LinkKind.google ? GoogleAuthProvider() : AppleAuthProvider();

  // ---- Yerel (tek dokunuşla) giriş -------------------------------------------

  /// Sunucu (web) istemci kimliği: Android'de boşsa google-services.json'daki
  /// default_web_client_id kullanılır.
  static const _serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID',
      defaultValue: '47358228923-p3sdvdeem6b29sp8g1j81cm7gsipgbb6.apps.googleusercontent.com');
  static bool _googleReady = false;

  /// Yalnız Google Play ve App Store derlemelerinde (AppGallery: HUAWEI ID,
  /// Amazon/diğer mağazalar: Google hizmeti yoksa misafir).
  bool get _nativeGoogle =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) &&
      (StoreFlavor.current == StoreKind.google || StoreFlavor.current == StoreKind.apple);
  bool get _nativeApple => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Google ID belirteci: Android'de Credential Manager (tek dokunuş /
  /// otomatik seçim), iOS'ta Google oturumu. Vazgeçilirse null.
  Future<AuthCredential?> _googleCredential({required bool silent}) async {
    final g = GoogleSignIn.instance;
    if (!_googleReady) {
      await g.initialize(serverClientId: _serverClientId.isEmpty ? null : _serverClientId);
      _googleReady = true;
    }
    final GoogleSignInAccount? a = silent ? await g.attemptLightweightAuthentication() : await g.authenticate();
    final id = a?.authentication.idToken;
    if (id == null) return null;
    return GoogleAuthProvider.credential(idToken: id);
  }

  /// Sign in with Apple (iOS, yerel sayfa); belirteç Firebase'e nonce ile gider.
  Future<AuthCredential?> _appleCredential() async {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final raw = List.generate(32, (_) => chars[_r.nextInt(chars.length)]).join();
    final hash = await cg.Sha256().hash(utf8.encode(raw));
    final hex = hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final c = await SignInWithApple.getAppleIDCredential(scopes: const [], nonce: hex);
    final t = c.identityToken;
    if (t == null) return null;
    return OAuthProvider('apple.com').credential(idToken: t, rawNonce: raw, accessToken: c.authorizationCode);
  }

  /// Belirteci anonim hesaba bağlar (ilerleme korunur). [switchIfUsed]: hesap
  /// başka bir kullanıcıya bağlıysa o hesaba geçer (yeniden kurulumda geri
  /// dönüş); cihazdaki yerel kayıtlar kalır.
  Future<LinkResult> _linkCredential(AuthCredential cred, {required bool switchIfUsed}) async {
    final u = auth.currentUser;
    try {
      if (u == null) {
        await auth.signInWithCredential(cred);
        _me = null;
        await signIn();
        return LinkResult.switched;
      }
      await u.linkWithCredential(cred);
      return LinkResult.linked;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'provider-already-linked') return LinkResult.linked;
      if (switchIfUsed && e.code == 'credential-already-in-use') {
        await auth.signInWithCredential(e.credential ?? cred);
        _me = null;
        await signIn();
        return LinkResult.switched;
      }
      return _why(e);
    }
  }

  /// Tek dokunuşla Google girişi ([socialQuickSignIn]).
  Future<LinkResult> quickSignIn({bool silent = true}) async {
    if (!_nativeGoogle) return LinkResult.unavailable;
    final l = linked;
    if (l.contains(LinkKind.google) || l.contains(LinkKind.apple)) return LinkResult.linked;
    try {
      final cred = await _googleCredential(silent: silent);
      if (cred == null) return LinkResult.cancelled;
      return await _linkCredential(cred, switchIfUsed: true);
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled ? LinkResult.cancelled : LinkResult.unavailable;
    } on SignInWithAppleAuthorizationException {
      return LinkResult.cancelled;
    } catch (_) {
      return LinkResult.failed;
    }
  }

  /// Yerel giriş sayfasıyla belirteç (Google: Android/iOS, Apple: iOS); yoksa null.
  Future<AuthCredential?> _nativeCredential(LinkKind kind) async {
    if (kind == LinkKind.google && _nativeGoogle) return _googleCredential(silent: false);
    if (kind == LinkKind.apple && _nativeApple) return _appleCredential();
    throw UnsupportedError('web');
  }

  bool _hasNative(LinkKind kind) => (kind == LinkKind.google && _nativeGoogle) || (kind == LinkKind.apple && _nativeApple);

  @override
  Future<LinkResult> link(LinkKind kind, {String email = '', String password = ''}) async {
    final u = auth.currentUser;
    if (u == null) return LinkResult.failed;
    if (kind == LinkKind.huawei) return _huaweiLink(asSignIn: false);
    try {
      if (kind == LinkKind.email) {
        await u.linkWithCredential(EmailAuthProvider.credential(email: email.trim(), password: password));
      } else if (_hasNative(kind)) {
        final cred = await _nativeCredential(kind);
        if (cred == null) return LinkResult.cancelled;
        return await _linkCredential(cred, switchIfUsed: false);
      } else {
        await u.linkWithProvider(_provider(kind));
      }
      return LinkResult.linked;
    } on FirebaseAuthException catch (e) {
      return _why(e);
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled ? LinkResult.cancelled : LinkResult.unavailable;
    } on SignInWithAppleAuthorizationException {
      return LinkResult.cancelled;
    } catch (_) {
      return LinkResult.failed;
    }
  }

  @override
  Future<LinkResult> signInWith(LinkKind kind, {String email = '', String password = ''}) async {
    if (kind == LinkKind.huawei) return _huaweiLink(asSignIn: true);
    try {
      if (kind == LinkKind.email) {
        await auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      } else if (_hasNative(kind)) {
        final cred = await _nativeCredential(kind);
        if (cred == null) return LinkResult.cancelled;
        await auth.signInWithCredential(cred);
      } else {
        await auth.signInWithProvider(_provider(kind));
      }
      _me = null;
      await signIn();
      return LinkResult.switched;
    } on FirebaseAuthException catch (e) {
      return _why(e);
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled ? LinkResult.cancelled : LinkResult.unavailable;
    } on SignInWithAppleAuthorizationException {
      return LinkResult.cancelled;
    } catch (_) {
      return LinkResult.failed;
    }
  }

  @override
  Future<bool> resetPassword(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (_) {
      return false;
    }
  }

  DocumentReference<Map<String, dynamic>> get _cloud => db.collection('cloud').doc(uid);

  @override
  Future<CloudMeta?> cloudMeta() async {
    final d = (await _cloud.get()).data();
    return d == null ? null : CloudMeta.fromJson(d);
  }

  @override
  Future<Map<String, String>> loadCloud() async {
    final q = await _cloud.collection('blobs').get();
    return {for (final d in q.docs) d.id: d.data()['v'] as String? ?? ''};
  }

  @override
  Future<bool> saveCloud(CloudMeta meta, Map<String, String> blobs, {required int expectRev}) async {
    // Önce kayıtlar, sonra meta (işlemle: arada başka cihaz yazdıysa vazgeç).
    final cur = (await _cloud.get()).data();
    if (((cur?['rev'] as num?)?.toInt() ?? 0) != expectRev) return false;
    for (final e in blobs.entries) {
      await _cloud.collection('blobs').doc(e.key).set({'v': e.value, 'ts': FieldValue.serverTimestamp()});
    }
    return db.runTransaction<bool>((t) async {
      final s = await t.get(_cloud);
      final rev = (s.data()?['rev'] as num?)?.toInt() ?? 0;
      if (rev != expectRev) return false;
      t.set(_cloud, {...meta.withRev(rev + 1, meta.at).toJson(), 'ts': FieldValue.serverTimestamp()});
      return true;
    });
  }

  @override
  Future<void> deleteCloud() async {
    final q = await _cloud.collection('blobs').get();
    for (final d in q.docs) {
      await d.reference.delete();
    }
    await _cloud.delete();
  }

  @override
  Future<Map<String, Object?>> exportMyData() async {
    final fr = await friends().catchError((Object _) => <Profile>[]);
    final asyncs = await myAsyncGames().catchError((Object _) => <AsyncInfo>[]);
    return {
      'profile': _me?.toJson() ?? {},
      'friends': [for (final f in fr) {'uid': f.uid, 'name': f.name}],
      'cloud': await loadCloud().catchError((Object _) => <String, String>{}),
      'asyncGames': [for (final a in asyncs) {'id': a.id, 'gameId': a.gameId, 'rivals': a.rivals}],
      'linked': [for (final k in linked) k.name],
    };
  }

  @override
  Future<void> removeFriend(String f) async {
    await db.collection('users').doc(uid).collection('friends').doc(f).delete();
    await db.collection('users').doc(f).collection('friends').doc(uid).delete().catchError((_) {});
  }

  @override
  Future<void> unblock(String target) async {
    _me?.blocked.remove(target);
    await db.collection('users').doc(uid).update({'blocked': FieldValue.arrayRemove([target])});
  }

  @override
  Future<OnlineMatch> createAsync(String gameId, int seats, int humans, {String version = ''}) =>
      createMatch(gameId, seats, private: true, version: version, asyncHumans: humans.clamp(2, seats));

  @override
  Future<List<AsyncInfo>> myAsyncGames() async {
    final q = await db
        .collection('matches')
        .where('uids', arrayContains: uid)
        .where('async', isEqualTo: true)
        .where('status', whereIn: ['waiting', 'playing'])
        .limit(50)
        .get();
    final out = <AsyncInfo>[];
    for (final d in q.docs) {
      final j = d.data();
      final seats = [for (final x in (j['seats'] as List? ?? const [])) Seat.fromJson(Map<String, dynamic>.from(x as Map))];
      final at = j['at'];
      out.add(AsyncInfo(
        d.id,
        j['gameId'] as String? ?? '',
        j['code'] as String? ?? '',
        seats,
        seats.indexWhere((s) => s.uid == uid),
        (j['turn'] as num?)?.toInt() ?? -1,
        at is Timestamp ? at.millisecondsSinceEpoch : 0,
        j['status'] == 'playing' ? MatchStatus.playing : MatchStatus.waiting,
      ));
    }
    out.sort((a, b) => b.atMs.compareTo(a.atMs));
    return out;
  }

  @override
  Future<void> setTurn(String matchId, int seat) => db.collection('matches').doc(matchId).update({
        'turn': seat,
        'at': FieldValue.serverTimestamp(),
        'expireAt': Timestamp.fromDate(DateTime.now().add(asyncTtl)),
      });

  @override
  Future<OnlineMatch?> watch(String matchId) async {
    final ref = db.collection('matches').doc(matchId);
    final d = (await ref.get()).data();
    if (d == null || d['status'] != 'playing') return null;
    return _FsMatch.open(this, ref, replay: true, spectator: true);
  }
}

class _FsMatch implements OnlineMatch, RealtimeMatch, ServerTimedMatch {
  /// Hamlelerin sunucu zamanı (ms) ve sunucu saatinin yerel saate farkı
  /// (kendi hamlemiz sunucuda yazılınca ölçülür).
  final Map<int, int> _times = {};
  int _offset = 0;

  @override
  int? moveServerMs(int n) => _times[n];

  @override
  int get serverNowMs => DateTime.now().millisecondsSinceEpoch + _offset;

  void _noteTime(Map<String, dynamic> x, {bool mine = false}) {
    final ts = x['ts'];
    if (ts is! Timestamp) return;
    final n = (x['n'] as num).toInt();
    _times[n] = ts.millisecondsSinceEpoch;
    if (mine) _offset = ts.millisecondsSinceEpoch - DateTime.now().millisecondsSinceEpoch;
  }

  final FirebaseBackend b;
  final DocumentReference<Map<String, dynamic>> ref;
  Map<String, dynamic> _d = {};
  final _changes = StreamController<void>.broadcast();
  final _moves = BufferedBroadcast<(int, String)>();
  final _events = BufferedBroadcast<TableEvent>();
  final _rejections = StreamController<MoveRejected>.broadcast();
  final List<StreamSubscription<Object?>> _subs = [];
  Timer? _beat;

  /// Bu istemcinin gördüğü ya da gönderdiği hamle sayısı (sıra numarası).
  int _ply = 0;

  /// Sunucuda görülen en büyük hamle sıra numarası.
  int _maxSeen = -1;

  /// Geri dönüşte yeniden oynanacak hamleler; bunların sıra numarasının
  /// altındakiler canlı akışta tekrar verilmez.
  @override
  final List<(int, String)> history = [];
  int _replayed = 0;

  _FsMatch(this.b, this.ref);

  @override
  bool get isAsync => _d['async'] == true;

  @override
  Future<void> setTurn(int seat) async {
    if (isAsync && !spectating && mySeat >= 0) await b.setTurn(ref.id, seat);
  }
  int get humans => (_d['humans'] as num?)?.toInt() ?? size;
  @override
  bool spectating = false;

  static Future<_FsMatch> open(FirebaseBackend b, DocumentReference<Map<String, dynamic>> ref,
      {bool replay = false, bool spectator = false}) async {
    final m = _FsMatch(b, ref)..spectating = spectator;
    m._d = (await ref.get()).data() ?? {};
    if (replay) {
      final q = await ref.collection('moves').orderBy('n').get();
      for (final d in q.docs) {
        final x = d.data();
        m.history.add(((x['seat'] as num).toInt(), x['move'] as String));
        m._noteTime(x);
      }
      m._replayed = m.history.length;
      m._ply = m.history.length;
      m._maxSeen = m.history.length - 1;
      // Geri döndüğümüzü hemen bildir: ev sahibi koltuğumuzu bota bırakmasın.
      if (!spectator) unawaited(ref.update({'beats.${b.uid}': FieldValue.serverTimestamp()}).catchError((_) {}));
    }
    m._subs.add(ref.snapshots().listen((s) {
      m._d = s.data() ?? m._d;
      m._changes.add(null);
    }));
    m._subs.add(ref.collection('moves').orderBy('n').snapshots().listen((q) {
      for (final c in q.docChanges) {
        // Sunucu zamanı: kendi hamlemizde yazma onaylanınca (değişiklik olarak) gelir.
        if (!c.doc.metadata.hasPendingWrites) m._noteTime(c.doc.data()!, mine: c.doc.data()!['by'] == b.uid && c.type == DocumentChangeType.modified);
        if (c.type != DocumentChangeType.added) continue;
        final x = c.doc.data()!;
        final n = (x['n'] as num).toInt();
        if (n >= m._ply) m._ply = n + 1;
        if (!c.doc.metadata.hasPendingWrites && n > m._maxSeen) m._maxSeen = n;
        if (n < m._replayed) continue;
        // Bekleyen (henüz sunucuya ulaşmamış) belge kendi yazdığımızdır.
        if (x['by'] != b.uid) m._moves.add(((x['seat'] as num).toInt(), x['move'] as String));
      }
    }));
    m._subs.add(ref.collection('events').orderBy('ts').snapshots().listen((q) {
      for (final c in q.docChanges) {
        if (c.type != DocumentChangeType.added || c.doc.metadata.hasPendingWrites) continue;
        final x = c.doc.data()!;
        m._events.add(TableEvent((x['seat'] as num).toInt(), x['kind'] as String, x['value'] as String, (x['to'] as num?)?.toInt() ?? -1));
      }
    }));
    if (spectator) return m;
    m._beat = Timer.periodic(const Duration(seconds: 15),
        (_) => ref.update({'beats.${b.uid}': FieldValue.serverTimestamp()}).catchError((Object _) {}));
    return m;
  }

  /// Hamle/olay belgelerinin TTL'i (masa belgesiyle aynı ömür).
  Timestamp get _expire => Timestamp.fromDate(DateTime.now().add(isAsync ? asyncTtl : FirebaseBackend.matchTtl));

  @override
  String get id => ref.id;
  @override
  String get gameId => _d['gameId'] as String? ?? '';
  @override
  String get code => _d['code'] as String? ?? '';
  @override
  String get version => _d['v'] as String? ?? '';
  @override
  String get next => _d['next'] as String? ?? '';
  @override
  Stream<MoveRejected> get rejections => _rejections.stream;

  @override
  Future<String> offerRematch(String matchId) => b.db.runTransaction<String>((t) async {
        final s = await t.get(ref);
        final cur = s.data()?['next'] as String? ?? '';
        if (cur.isNotEmpty) return cur;
        final v = '$mySeat|$matchId';
        t.update(ref, {'next': v});
        return v;
      });
  @override
  bool get private => _d['private'] == true;
  @override
  int get size => (_d['size'] as num?)?.toInt() ?? seats.length;
  @override
  int get seed => (_d['seed'] as num?)?.toInt() ?? 0;
  @override
  List<Seat> get seats => [for (final x in (_d['seats'] as List? ?? const [])) Seat.fromJson(Map<String, dynamic>.from(x as Map))];
  @override
  int get mySeat => seats.indexWhere((s) => s.uid == b.uid);
  @override
  String get hostUid => _d['host'] as String? ?? '';

  /// Ev sahibi: kopmamış ilk insan koltuğu (asıl ev sahibi düşerse sıradaki devralır).
  @override
  bool get isHost => mySeat >= 0 && hostSeatIs(seats, _stale, mySeat);

  @override
  MatchStatus get status => switch (_d['status']) {
        'playing' => MatchStatus.playing,
        'done' => MatchStatus.done,
        _ => MatchStatus.waiting,
      };
  @override
  Stream<void> get changes => _changes.stream;
  @override
  Stream<(int, String)> get moves => _moves.stream;
  @override
  Stream<TableEvent> get events => _events.stream;

  /// Kalp atışı masadaki en tazesinden 45 saniye geri kalan insan koltukları
  /// (sunucu saatine göre; bkz. [droppedSeats]).
  @override
  Set<int> get dropped => isAsync ? const {} : _stale;

  Set<int> get _stale {
    final beats = (_d['beats'] as Map?) ?? const {};
    return droppedSeats(seats, {
      for (final e in beats.entries) '${e.key}': e.value is Timestamp ? (e.value as Timestamp).millisecondsSinceEpoch : null,
    }, mySeat);
  }

  /// Hamle yazar. Aynı sıra numarasına başka bir istemci önce yazdıysa
  /// (eşzamanlı hamle) ya da kurallar reddettiyse hata fırlatılmaz:
  /// [rejections] akışına düşer, masa ekranı maçı geçmişten yeniden kurar.
  @override
  Future<void> send(String move, {int? asSeat}) async {
    final n = _ply++;
    try {
      await ref.collection('moves').doc(n.toString().padLeft(6, '0')).set({
        'n': n,
        'seat': asSeat ?? mySeat,
        'move': move,
        'by': b.uid,
        'ts': FieldValue.serverTimestamp(),
        'expireAt': _expire,
      });
      if (isAsync) unawaited(ref.update({'at': FieldValue.serverTimestamp()}).catchError((Object _) {}));
    } on FirebaseException catch (e) {
      // Boşluk bırakma: sıradaki yazma sunucuda görülen en büyük numaradan sürer.
      _ply = _maxSeen + 1;
      _rejections.add(MoveRejected(n, e.code));
    }
  }

  // ---- gerçek zamanlı kanal (matches/{id}/live, bkz. live_ring.dart) ----

  late final StreamController<(int, String)> _pulses = StreamController.broadcast(onListen: _listenPulses);
  bool _pulsesOn = false;
  bool _liveClosed = false;
  final LiveWriter _liveW = LiveWriter();
  late final LiveReader _liveR = LiveReader(b.uid, writer: _liveW);

  CollectionReference<Map<String, dynamic>> get _live => ref.collection('live');

  void _listenPulses() {
    if (_pulsesOn) return;
    _pulsesOn = true;
    _subs.add(_live.snapshots().listen((q) {
      final docs = <LiveDoc>[];
      for (final c in q.docChanges) {
        if (c.type == DocumentChangeType.removed || c.doc.metadata.hasPendingWrites) continue;
        final d = LiveDoc.parse(c.doc.data());
        if (d != null) docs.add(d);
      }
      for (final p in _liveR.take(docs)) {
        _pulses.add(p);
      }
    }, onError: (Object _) {}));
  }

  @override
  Stream<(int, String)> get pulses => _pulses.stream;

  @override
  Future<void> pulse(String data, {int? asSeat}) async {
    if (_liveClosed) return;
    final (id, d) = _liveW.next(asSeat ?? mySeat, data, b.uid, DateTime.now());
    await _live.doc(id).set({...d.toMap(), 'expireAt': Timestamp.fromDate(d.expireAt)});
  }

  /// Maç bitti: canlı belgeleri sil (TTL ilkesi kalanları zaten temizler).
  Future<void> _clearLive() async {
    _liveClosed = true;
    final q = await _live.get();
    if (q.docs.isEmpty) return;
    final batch = b.db.batch();
    for (final d in q.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  @override
  Future<void> say(TableEvent e) async {
    _events.add(e); // kendi mesajını hemen göster
    await ref.collection('events').add(
        {'seat': e.seat, 'kind': e.kind, 'value': e.value, 'to': e.to, 'by': b.uid, 'ts': FieldValue.serverTimestamp(), 'expireAt': _expire});
  }

  @override
  Future<void> finish(int winner) async {
    await ref.update({'status': 'done', 'winner': winner});
    // Yalnızca gerçek zamanlı kanalı kullanan maçlarda (sıra tabanlı maçlar okuma yapmaz).
    if (_pulsesOn || _liveW.used) await _clearLive().catchError((Object _) {});
  }

  @override
  Future<void> leave({bool forfeit = false}) async {
    _beat?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    if (forfeit && status == MatchStatus.playing) {
      // Kalp atışı 0: koltuk hemen bota geçer, kurallar da bu koltuk adına
      // diğerlerinin (ev sahibinin) hamle yazmasına izin verir.
      await ref.update({'beats.${b.uid}': Timestamp.fromMillisecondsSinceEpoch(0)}).catchError((Object _) {});
    } else if (!isAsync && status == MatchStatus.waiting && isHost && seats.length == 1) {
      await ref.update({'status': 'done'}).catchError((Object _) {});
    }
  }

  @override
  Future<void> fillWithBotsAndStart() async {
    // İşlem içinde: bu arada biri oturduysa onun koltuğu korunur.
    await b.db.runTransaction((t) async {
      final d = (await t.get(ref)).data();
      if (d == null || d['status'] != 'waiting') return;
      final s = [for (final x in (d['seats'] as List? ?? const [])) Map<String, dynamic>.from(x as Map)];
      final size = (d['size'] as num?)?.toInt() ?? s.length;
      while (s.length < size) {
        s.add(const Seat('', '').toJson());
      }
      t.update(ref, {'seats': s, 'status': 'playing'});
    });
  }
}
