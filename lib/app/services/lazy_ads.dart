import 'dart:async';

import 'package:flutter/scheduler.dart';

import '../../core/privacy_mode.dart';
import 'ads.dart';
import 'portal.dart';

/// Ödüllü reklamın yüklenip yüklenmediğini bildiren reklam hizmetleri
/// (AdMob, Petal). [LazyAdsService] ilk istekte SDK'yı başlattıktan sonra
/// reklamın yüklenmesini bununla kısa süre bekler.
abstract class RewardedReadiness {
  bool get rewardedReady;
}

class _AdParams {
  final bool underAge;
  final bool personalized;
  final bool child;
  const _AdParams(this.underAge, this.personalized, this.child);
  @override
  bool operator ==(Object o) =>
      o is _AdParams && o.underAge == underAge && o.personalized == personalized && o.child == child;
  @override
  int get hashCode => Object.hash(underAge, personalized, child);
}

/// Reklam SDK'sını (Google Mobile Ads + UMP, Huawei Petal Ads) geç başlatır.
///
/// * Çocuk modu (`child: true`): açılışta SDK'ya hiç dokunulmaz (ağ trafiği
///   ve reklam WebView'i yok). SDK yalnızca ebeveyn kapısı geçilip ilk
///   ödüllü reklam istendiğinde ([showRewarded]) başlatılır.
/// * Diğer merkezler: SDK ilk kare çizildikten ve [startDelay] geçtikten
///   sonra arka planda başlatılır (açılış hızlanır). İzin akışı (UMP)
///   değişmez: gerçek hizmetin `init`'i SDK'dan önce izni sorar.
/// * `init` aynı ayarlarla tekrar çağrılırsa (merkezde her oyun açılışı)
///   SDK yeniden başlatılmaz; ayarlar değişirse (izin değişti, çocuk oyunu)
///   yeni ayarlarla yeniden uygulanır.
class LazyAdsService implements AdsService {
  final AdsService inner;

  /// Çocuk dışı merkezlerde başlatmadan önce beklenen süre (ilk kareden sonra).
  final Duration startDelay;

  /// İlk ödüllü istekte reklamın yüklenmesi için en fazla bekleme.
  final Duration rewardedWait;

  /// Testte değiştirilebilir: ilk kare + [startDelay] beklemesi.
  final Future<void> Function(Duration delay) idle;

  /// Başlatma başarısız olunca (ör. çevrimdışı, izin alınamadı) SDK ve
  /// izin isteği bu süre dolmadan kendiliğinden yeniden denenmez: merkezde
  /// her oyun açılışı ve her geçiş reklamı fırsatı yeniden izin isteği ve
  /// reklam WebView'i başlatmasın. Kullanıcının istediği ödüllü reklam
  /// beklemeden yeniden dener.
  final Duration retryAfter;

  /// Testte değiştirilebilir saat.
  final DateTime Function() now;

  LazyAdsService(this.inner,
      {this.startDelay = const Duration(seconds: 3),
      this.rewardedWait = const Duration(seconds: 8),
      this.retryAfter = const Duration(minutes: 10),
      DateTime Function()? now,
      Future<void> Function(Duration delay)? idle})
      : idle = idle ?? _afterFirstFrame,
        now = now ?? DateTime.now;

  /// Gerçek reklam hizmetini sarar; reklamsız (web, masaüstü, test) ve
  /// portal hizmetleri olduğu gibi kalır.
  static AdsService wrap(AdsService s) =>
      (s is NoAdsService || s is LazyAdsService || s is PortalAdsService)
          ? s
          : LazyAdsService(s);

  static Future<void> _afterFirstFrame(Duration delay) async {
    try {
      await SchedulerBinding.instance.endOfFrame;
    } catch (_) {/* bağlama yok */}
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  _AdParams? _wanted;
  _AdParams? _asked;

  static final List<LazyAdsService> _live = [];

  /// "Yalnız bu cihazda" anahtarı değişti: başlatılmış reklam hizmetleri
  /// kişiselleştirme ayarını hemen yeniden uygular.
  static Future<void> privacyChanged() async {
    for (final a in List.of(_live)) {
      final q = a._asked;
      if (q != null) await a.init(underAge: q.underAge, personalized: q.personalized, child: q.child);
    }
  }
  _AdParams? _applied;
  Future<bool>? _applying;
  bool _scheduled = false;
  bool _gaveUp = false;
  DateTime? _failedAt;

  /// Son başarısız denemeden beri [retryAfter] geçmedi mi.
  bool get _backingOff {
    final f = _failedAt;
    return f != null && now().difference(f) < retryAfter;
  }

  /// SDK başlatıldı mı (test ve tanılama için).
  bool get started => _applied != null;

  /// Gerçek hizmetin `init`'i kaç kez çağrıldı (test için).
  int initCalls = 0;

  bool get _current => _applied != null && _applied == _wanted;

  @override
  bool get available {
    if (_current) return inner.available;
    // Çocuk modunda reklam isteğe bağlı sunulur: ebeveyn kapısından sonra
    // ilk istekte başlatılır.
    final w = _wanted;
    return w != null && w.child && !_gaveUp;
  }

  @override
  int get failures => inner.failures;

  @override
  Future<bool> init({required bool underAge, required bool personalized, bool child = false}) async {
    _asked = _AdParams(underAge, personalized, child);
    if (!_live.contains(this)) _live.add(this);
    // "Yalnız bu cihazda" modunda reklamlar kişiselleştirilmez.
    final p = _AdParams(underAge, personalized && !PrivacyMode.deviceOnly, child);
    _wanted = p;
    if (_applied == p) return inner.available;
    if (child) {
      // Çocuk modu: ilk ödüllü isteğe kadar SDK'ya dokunulmaz.
      return false;
    }
    if (_applied != null) {
      // Zaten başlatılmış: yeni ayarlar (ör. izin değişti) hemen uygulanır.
      return _apply();
    }
    if (!_scheduled) {
      _scheduled = true;
      unawaited(idle(startDelay).then((_) {
        _scheduled = false;
        final w = _wanted;
        if (w != null && !w.child && _applied != w && !_backingOff) return _apply();
        return false;
      }));
    }
    return false;
  }

  Future<bool> _apply() {
    final running = _applying;
    if (running != null) {
      return running.then((_) => _applied == _wanted ? inner.available : _apply());
    }
    final p = _wanted;
    if (p == null) return Future.value(false);
    final f = () async {
      initCalls++;
      bool ok;
      try {
        ok = await inner.init(underAge: p.underAge, personalized: p.personalized, child: p.child);
      } catch (_) {
        ok = false;
      }
      // Başarısızlıkta çocuk dışı ayarlar bir sonraki istekte yeniden denenir;
      // çocuk modunda reklam bir daha önerilmez.
      _applied = (ok || p.child) ? p : null;
      _failedAt = ok ? null : now();
      if (!ok && p.child) _gaveUp = true;
      return ok;
    }();
    _applying = f;
    return f.whenComplete(() => _applying = null);
  }

  @override
  Future<bool> showInterstitial() async {
    final w = _wanted;
    if (w == null || w.child) return false;
    if (!_current) {
      if (!_backingOff) unawaited(_apply());
      return false;
    }
    return inner.showInterstitial();
  }

  @override
  Future<bool> showRewarded() async {
    if (_wanted == null) return false;
    if (!_current) {
      final ok = await _apply();
      if (!ok || !_current) return false;
      await _waitRewarded();
    }
    return inner.showRewarded();
  }

  Future<void> _waitRewarded() async {
    final r = inner;
    if (r is! RewardedReadiness) return;
    final sw = Stopwatch()..start();
    while (!(r as RewardedReadiness).rewardedReady && sw.elapsed < rewardedWait) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  @override
  Future<void> openPrivacyOptions() => inner.openPrivacyOptions();
}
