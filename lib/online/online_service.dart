/// Çevrimiçi hizmetin uygulama tarafı: Firebase yapılandırılmışsa açılır,
/// değilse bütün çevrimiçi düğmeler gizli kalır ve oyun çevrimdışı çalışır.
///
/// Yapılandırma derlemede `--dart-define` ile gelir (CI'da gizli değişkenlerden):
///   FIREBASE_PROJECT_ID, FIREBASE_API_KEY, FIREBASE_SENDER_ID,
///   FIREBASE_ANDROID_APP_ID, FIREBASE_IOS_APP_ID, FIREBASE_WEB_APP_ID
library;

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../app/game_api.dart';
import '../app/services/purchases.dart';
import '../core/global_daily.dart';
import '../core/privacy_mode.dart';
import 'firebase_backend.dart';
import 'online.dart';
import 'social.dart';
import 'server_api.dart';
import 'tournament_service.dart';

class OnlineConfig {
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const androidAppId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');

  static bool get configured => projectId.isNotEmpty && apiKey.isNotEmpty;

  static FirebaseOptions get options {
    final appId = kIsWeb
        ? webAppId
        : defaultTargetPlatform == TargetPlatform.iOS
            ? iosAppId
            : androidAppId;
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
      authDomain: '$projectId.firebaseapp.com',
      storageBucket: '$projectId.appspot.com',
    );
  }
}

/// Uygulama genelinde tek çevrimiçi hizmet.
/// Şifreli taşıma için parola gerekiyor ([wrong]: girilen parola yanlış).
class TransferNeedsPassword implements Exception {
  final bool wrong;
  const TransferNeedsPassword({this.wrong = false});
}

class Online extends ChangeNotifier {
  Online._();
  static final Online instance = Online._();

  OnlineBackend? _backend;
  Profile? profile;
  bool _starting = false;
  Object? lastError;

  /// Gizlilik modu değişince çevrimiçi düğmelerini yeniden çizdirir.
  void privacyChanged() => notifyListeners();

  /// Testler ve yerel deneme için arka uç verilebilir.
  @visibleForTesting
  void useBackend(OnlineBackend b) => _backend = b;

  /// "Yalnız bu cihazda" modunda çevrimiçi katman tamamen kapalıdır.
  bool get available => !PrivacyMode.deviceOnly && (_backend != null || OnlineConfig.configured);
  bool get ready => profile != null;
  OnlineBackend? get backend => _backend;

  /// Hesap bağlama, bulut, sıra bekletmeli maç, izleme (arka uç destekliyorsa).
  SocialBackend? get social {
    final b = _backend;
    return b is SocialBackend ? b as SocialBackend : null;
  }

  /// Hesap değişti (bağlı hesaba geçildi): profil yeniden okunur.
  Future<void> reloadProfile() async {
    final b = _backend;
    if (b == null) return;
    profile = await b.signIn();
    _listenInvites();
    notifyListeners();
  }

  /// Daha önce çevrimiçi oynamış kullanıcıyı açılışta sessizce bağlar
  /// (davetler gelsin, yarım kalan maç sorulsun). Hiç girmemişse dokunmaz.
  Future<bool> resumeSession() async {
    if (ready) return true;
    if (await PrivacyMode.load()) return false;
    if (_backend == null) {
      if (!OnlineConfig.configured) return false;
      try {
        if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: OnlineConfig.options);
        if (!await FirebaseBackend.hasSession()) return false;
      } catch (_) {
        return false;
      }
    }
    return start();
  }

  /// Gerekirse Firebase'i başlatır ve anonim oturum açar.
  Future<bool> start() async {
    if (ready) return true;
    if (!available || _starting) return false;
    _starting = true;
    try {
      if (_backend == null) {
        if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: OnlineConfig.options);
        _backend = FirebaseBackend();
      }
      profile = await _backend!.signIn();
      lastError = null;
      _listenInvites();
      unawaited(revokedPurchases().then((l) {
        for (final r in l) {
          PurchaseRevocations.add(r.product, r.id);
        }
      }));
      notifyListeners();
      return true;
    } catch (e) {
      lastError = e;
      return false;
    } finally {
      _starting = false;
    }
  }

  // ---- Arkadaş davetleri ve maça geri dönüş --------------------------------------

  StreamSubscription<Invite>? _invSub;
  final _invites = StreamController<Invite>.broadcast();

  /// Uygulama açıkken gelen davetler (engellenenlerden ve eskilerden süzülmüş).
  Stream<Invite> get invites => _invites.stream;

  void _listenInvites() {
    _invSub?.cancel();
    final b = _backend;
    if (b == null) return;
    _invSub = b.invites().listen((i) {
      final p = profile;
      if (p == null || p.blocked.contains(i.from) || !i.fresh(DateTime.now())) {
        unawaited(b.deleteInvite(i.id).catchError((_) {}));
        return;
      }
      _invites.add(i);
    }, onError: (_) {});
  }

  Future<void> sendInvite(String toUid, String gameId, String code, {bool async = false}) async {
    final p = profile;
    final b = _backend;
    if (p == null || b == null) return;
    await b.sendInvite(toUid, Invite('', p.uid, p.name, p.avatar, gameId, code, DateTime.now().millisecondsSinceEpoch, async ? 'a' : ''));
  }

  Future<void> dismissInvite(Invite i) async => _backend?.deleteInvite(i.id).catchError((_) {});

  /// Sürmekte olan maçı profile yazar (boş: maç bitti/çıkıldı).
  Future<void> setActive(String matchId) async {
    final p = profile;
    if (p == null || p.active == matchId) return;
    p.active = matchId;
    await saveProfile().catchError((_) {});
  }

  /// Beklenen masayı profile yazar (arkadaşlar "masasına otur" diyebilsin).
  Future<void> setTable(String v) async {
    final p = profile;
    if (p == null || p.table == v) return;
    p.table = v;
    await saveProfile().catchError((_) {});
  }

  /// Kapanmadan önce oynanan maç hâlâ sürüyorsa ona bağlanır.
  Future<OnlineMatch?> resumeActive() async {
    final p = profile;
    final b = _backend;
    if (p == null || b == null || p.active.isEmpty) return null;
    final m = await b.rejoin(p.active).catchError((_) => null);
    if (m == null) await setActive('');
    return m;
  }

  /// Merkez uygulaması bütün oyunların kayıtlarını buradan okur/yazar
  /// (telefon değişiminde hepsi birlikte taşınır).
  Future<Map<String, String>> Function()? exportAll;
  (String, Map<String, String>)? _pendingSealed;
  Future<void> Function(Map<String, String> blobs)? importAll;

  /// Telefon değişimi kodu. [password] verilirse kayıtlar bu cihazda
  /// şifrelenir (uçtan uca); sunucuya yalnız şifreli tek blob gider.
  Future<String?> createTransfer({String? password}) async {
    final b = _backend;
    if (b == null || exportAll == null) return null;
    var blobs = await exportAll!();
    if (password != null && password.isNotEmpty) blobs = {'sealed': await sealBackup(blobs, password)};
    return b.createTransfer(blobs);
  }

  /// Şifreli taşıma kodu parolasız alınırsa [TransferNeedsPassword] fırlatılır
  /// (kod sunucuda tek kullanımlık olduğundan blob saklanır, parola sorulur).
  Future<bool> claimTransfer(String code, {String? password}) async {
    final key = code.trim().toUpperCase();
    var blobs = _pendingSealed?.$1 == key ? _pendingSealed!.$2 : null;
    if (blobs == null) {
      final b = _backend;
      if (b == null) return false;
      blobs = await b.claimTransfer(code.trim());
    }
    if (blobs == null) return false;
    final sealed = blobs['sealed'];
    if (sealed != null && isSealed(sealed)) {
      if (password == null || password.isEmpty) {
        _pendingSealed = (key, blobs);
        throw const TransferNeedsPassword();
      }
      final open = await openBackup(sealed, password);
      if (open == null) {
        _pendingSealed = (key, blobs);
        throw const TransferNeedsPassword(wrong: true);
      }
      blobs = open;
    }
    _pendingSealed = null;
    await importAll?.call(blobs);
    notifyListeners();
    return true;
  }

  /// Hesabı ve sunucudaki verileri sil; çevrimiçi baştan başlar.
  Future<void> deleteAccount() async {
    await _backend?.deleteAccount();
    profile = null;
    notifyListeners();
  }

  /// Hediye gönderilebilir mi: Firebase'de yalnız sunucu işleviyle (giftSend;
  /// kurallar istemcinin hediye olayı yazmasına izin vermez). Bellek içi arka
  /// uçta (testler, yerel deneme) doğrudan yazılır.
  bool get giftsEnabled => ServerApi.enabled || (_backend != null && _backend is! FirebaseBackend);

  /// Masadaki bir oyuncuya hediye. true: sunucu iletti (masa olayı ve sayaç
  /// sunucuda yazıldı). false: sunucu yolu yok, çağıran eski yolu kullanır.
  Future<bool> sendGift(String matchId, int toSeat, String gift) async {
    if (!ServerApi.enabled) return false;
    try {
      return await ServerApi.call('giftSend', {'matchId': matchId, 'toSeat': toSeat, 'gift': gift}) != null;
    } on ServerRejected {
      return true;
    }
  }

  /// İade edilen satın almalar (sunucu entitlements/{uid}); sunucu yolu yoksa boş.
  Future<List<({String id, String product})>> revokedPurchases() => ServerApi.revoked();

  Future<void> saveProfile() async {
    final p = profile;
    if (p == null) return;
    await _backend!.saveProfile(p);
    notifyListeners();
  }

  /// Bölüm skoru: günlük ve haftalık tablolar (oyun başına) + toplam.
  Future<void> submitDaily(String gameId, String dayKey, String weekKey, int score) async {
    if (!ready || score <= 0) return;
    final b = _backend!;
    unawaited(b.submitScore('d_${gameId}_$dayKey', score).catchError((_) {}));
    unawaited(b.submitScore('w_${gameId}_$weekKey', score).catchError((_) {}));
  }

  /// Günün Bulmacası sonucunu gönderir; çevrimdışıysa ya da hata olursa
  /// false (sonuç yerelde bekler, [syncDaily] sonra gönderir).
  Future<bool> submitDailyResult(DailyEntry e) async {
    if (!ready || e.ms <= 0) return false;
    try {
      final p = profile!;
      await _backend!
          .submitDailyResult(GlobalDaily.board(e.gameId, e.day, lang: e.lang),
              DailyScore(p.uid, p.name, p.avatar, e.ms, e.moves, e.score, e.rank == DailyRank.score ? 's' : 't'))
          .timeout(const Duration(seconds: 15));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Bekleyen günlük sonuçları gönder (bağlantı geri gelince).
  Future<int> syncDaily(GlobalDailyStore store) async {
    if (!ready) return 0;
    return store.sync(submitDailyResult);
  }

  /// Lig puanını maç sonucuna göre güncelle. Sunucu yolu açıksa puanı
  /// sunucu hamle günlüğünden hesaplar ([matchId] gerekir); işlev yoksa eski
  /// yol (istemci Elo'su).
  Future<void> applyResult(String gameId, List<int> opponentRatings, double score, {String matchId = ''}) async {
    final p = profile;
    if (p == null) return;
    if (matchId.isNotEmpty && ServerApi.enabled) {
      try {
        final r = await ServerApi.call('matchResult', {'matchId': matchId, 'outcome': score});
        if (r != null) {
          final v = r['rating'];
          if (v is num) {
            p.rating[gameId] = v.toInt();
            notifyListeners();
          }
          return;
        }
      } on ServerRejected {
        return;
      }
    }
    if (opponentRatings.isEmpty) return;
    final avg = opponentRatings.reduce((a, b) => a + b) ~/ opponentRatings.length;
    p.rating[gameId] = eloUpdate(p.ratingFor(gameId), avg, score);
    await saveProfile();
    unawaited(_backend!.submitScore('r_$gameId', p.rating[gameId]!).catchError((_) {}));
  }
}

/// Çevrimiçi maçı oyun motorunun beklediği [MatchLink]'e çevirir.
class OnlineMatchLink implements MatchLink, RealtimeLink, TurnLink, SpectatorLink, ServerClockLink {
  final OnlineMatch m;
  OnlineMatchLink(this.m);

  @override
  int? moveServerMs(int index) {
    final Object x = m;
    return x is ServerTimedMatch ? x.moveServerMs(index) : null;
  }

  @override
  int get serverNowMs {
    final Object x = m;
    return x is ServerTimedMatch ? x.serverNowMs : DateTime.now().millisecondsSinceEpoch;
  }

  @override
  bool get spectating => m.spectating;

  /// Motorun son bildirdiği sıra (sıra bekletmeli maç); -1 bildirmedi.
  int _reported = -1;

  @override
  void reportTurn(int seat) {
    if (!m.isAsync || seat == _reported) return;
    _reported = seat;
    unawaited(m.setTurn(seat).catchError((Object _) {}));
  }

  RealtimeMatch? get _rt {
    final Object x = m;
    return x is RealtimeMatch ? x : null;
  }

  @override
  Stream<(int, String)> get pulses => _rt?.pulses ?? const Stream<(int, String)>.empty();

  @override
  Future<void> pulse(String data, {int? asSeat}) async {
    await _rt?.pulse(data, asSeat: asSeat);
  }

  @override
  int get mySeat => m.mySeat;
  @override
  int get seed => m.seed;
  @override
  List<String> get names => [for (final s in m.seats) s.bot ? '' : s.label];
  @override
  bool get isHost => m.isHost;
  @override
  Set<int> get dropped => m.dropped;
  @override
  Stream<(int, String)> get moves => m.moves;
  @override
  List<(int, String)> get history => m.history;
  @override
  Future<void> send(String move, {int? asSeat}) async {
    if (m.spectating) return;
    await m.send(move, asSeat: asSeat);
    // Motor sırayı bildirmiyorsa: hamleyi yapandan sonraki insan koltuğu.
    if (m.isAsync && _reported < 0) {
      unawaited(m.setTurn(nextHumanSeat(m.seats, asSeat ?? m.mySeat)).catchError((Object _) {}));
    }
  }
  /// Maç sürerken masadan bilerek kalkıldı: yenik sayılır (lig puanı düşer),
  /// koltuk hemen bota geçer, yarım kalan maç bir daha sorulmaz.
  Future<void> forfeit() async {
    if (finished || m.isAsync || m.spectating) return m.leave();
    finished = true;
    await m.leave(forfeit: true);
    unawaited(Online.instance.setActive(''));
    final ratings = await _opponentRatings();
    await Online.instance.applyResult(m.gameId, ratings, 0, matchId: m.id);
    // Turnuva masası: sunucu doğrular ve sayar (masadan kaçan yenik sayılır).
    unawaited(TourneyService.instance.afterMatch(m.id, m.version));
  }

  Future<List<int>> _opponentRatings() async {
    final b = Online.instance.backend;
    final ratings = <int>[];
    if (b == null) return ratings;
    for (var i = 0; i < m.seats.length; i++) {
      final s = m.seats[i];
      if (i == m.mySeat) continue;
      if (s.bot) {
        ratings.add(1000);
        continue;
      }
      final p = await b.profileOf(s.uid).catchError((_) => null);
      ratings.add(p?.ratingFor(m.gameId) ?? 1000);
    }
    return ratings;
  }

  /// Bu cihaz maç sonucunu bildirdi mi (masadan çıkış artık yenilgi değildir).
  bool finished = false;

  @override
  Future<void> finish(int winner, {bool? iWon}) async {
    if (finished || m.spectating) return;
    finished = true;
    await m.finish(winner);
    unawaited(Online.instance.setActive(''));
    // Lig puanı: rakiplerin ortalamasına göre Elo.
    if (Online.instance.backend == null) return;
    final ratings = await _opponentRatings();
    final score = winner < 0 ? 0.5 : ((iWon ?? winner == m.mySeat) ? 1.0 : 0.0);
    await Online.instance.applyResult(m.gameId, ratings, score, matchId: m.id);
    // Turnuva masası: sonucu sunucu hamle günlüğünden doğrular ve sayar.
    unawaited(TourneyService.instance.afterMatch(m.id, m.version));
  }
}
