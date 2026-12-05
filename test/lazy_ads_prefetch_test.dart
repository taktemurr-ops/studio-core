import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/app/services/ads.dart';
import 'package:studio_core/app/services/gen_runner_io.dart';
import 'package:studio_core/app/services/lazy_ads.dart';
import 'package:studio_core/app/services/level_prefetch.dart';
import 'package:studio_core/core/game_rules.dart';
import 'package:studio_core/core/game_session.dart';
import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/privacy_mode.dart';
import 'package:studio_core/core/save_store.dart';
import 'sample_rules.dart';

/// Gerçek SDK yerine sayaçlı sahte reklam hizmeti.
class _FakeAds implements AdsService, RewardedReadiness {
  final List<Map<String, bool>> inits = [];
  bool ready = false;
  bool initOk = true;
  int rewardedShown = 0;
  int interstitialShown = 0;
  int loadTicks = 2;

  @override
  bool get available => ready;
  @override
  int get failures => 0;
  @override
  bool get rewardedReady {
    if (!ready) return false;
    // İlk birkaç yoklamada reklam henüz yüklenmemiş gibi davran.
    if (loadTicks > 0) {
      loadTicks--;
      return false;
    }
    return true;
  }

  @override
  Future<bool> init({required bool underAge, required bool personalized, bool child = false}) async {
    inits.add({'underAge': underAge, 'personalized': personalized, 'child': child});
    ready = initOk;
    return initOk;
  }

  @override
  Future<bool> showInterstitial() async {
    interstitialShown++;
    return ready;
  }

  @override
  Future<bool> showRewarded() async {
    if (!ready) return false;
    rewardedShown++;
    return true;
  }

  @override
  Future<void> openPrivacyOptions() async {}
}

void main() {
  group('LazyAdsService', () {
    test('çocuk modu: açılışta SDK başlatılmaz, ilk ödüllü istekte başlatılır', () async {
      final fake = _FakeAds();
      final ads = LazyAdsService(fake, idle: (_) async {});
      expect(await ads.init(underAge: true, personalized: false, child: true), isFalse);
      // Birkaç olay döngüsü sonra bile SDK'ya dokunulmamış olmalı.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fake.inits, isEmpty);
      expect(ads.started, isFalse);
      // Ödüllü reklam düğmesi gösterilebilir (ebeveyn kapısından sonra başlar).
      expect(ads.available, isTrue);
      // Geçiş reklamı çocuk modunda hiç yok ve SDK'yı başlatmaz.
      expect(await ads.showInterstitial(), isFalse);
      expect(fake.inits, isEmpty);
      // Merkezde her oyun açılışı init'i yeniden çağırır: yine dokunulmaz.
      await ads.init(underAge: true, personalized: false, child: true);
      expect(fake.inits, isEmpty);

      expect(await ads.showRewarded(), isTrue);
      expect(fake.inits, hasLength(1));
      expect(fake.inits.single['child'], isTrue);
      expect(fake.inits.single['personalized'], isFalse);
      expect(fake.rewardedShown, 1);
      // İkinci istekte yeniden başlatma yok.
      expect(await ads.showRewarded(), isTrue);
      expect(fake.inits, hasLength(1));
    });

    test('çocuk modu: başlatma başarısızsa reklam bir daha önerilmez', () async {
      final fake = _FakeAds()..initOk = false;
      final ads = LazyAdsService(fake, idle: (_) async {});
      await ads.init(underAge: true, personalized: false, child: true);
      expect(ads.available, isTrue);
      expect(await ads.showRewarded(), isFalse);
      expect(ads.available, isFalse);
      expect(fake.rewardedShown, 0);
    });

    test('çocuk dışı: ilk kareden sonra bir kez başlatılır; aynı ayarla tekrar başlatılmaz', () async {
      final fake = _FakeAds();
      final gate = Completer<void>();
      final ads = LazyAdsService(fake, idle: (_) => gate.future);
      expect(await ads.init(underAge: false, personalized: true), isFalse);
      await ads.init(underAge: false, personalized: true);
      await Future<void>.delayed(Duration.zero);
      expect(fake.inits, isEmpty, reason: 'ilk kare/bekleme bitmeden SDK başlamaz');
      expect(ads.available, isFalse);
      gate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(fake.inits, hasLength(1));
      expect(fake.inits.single['personalized'], isTrue);
      expect(ads.available, isTrue);
      expect(await ads.showInterstitial(), isTrue);
      // Merkezde başka oyun açıldı: aynı ayarlar, yeniden başlatma yok.
      expect(await ads.init(underAge: false, personalized: true), isTrue);
      expect(fake.inits, hasLength(1));
      // İzin değişti: yeni ayarlarla hemen uygulanır.
      await ads.init(underAge: false, personalized: false);
      expect(fake.inits, hasLength(2));
      expect(fake.inits.last['personalized'], isFalse);
    });

    test('yalnız bu cihazda: reklam kişiselleştirilmez, anahtar değişince hemen uygulanır', () async {
      addTearDown(() => PrivacyMode.debugSet(false));
      final fake = _FakeAds();
      final ads = LazyAdsService(fake, idle: (_) async {});
      PrivacyMode.debugSet(true);
      await ads.init(underAge: false, personalized: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(fake.inits, hasLength(1));
      expect(fake.inits.single['personalized'], isFalse);
      // Mod kapandı: kullanıcının izni (kişiselleştirilmiş) geri gelir.
      PrivacyMode.debugSet(false);
      await LazyAdsService.privacyChanged();
      expect(fake.inits, hasLength(2));
      expect(fake.inits.last['personalized'], isTrue);
      // Mod yeniden açıldı.
      PrivacyMode.debugSet(true);
      await LazyAdsService.privacyChanged();
      expect(fake.inits.last['personalized'], isFalse);
    });

    test('karışık merkez: çocuk oyununda reklam yetişkin ayarıyla gösterilmez', () async {
      final fake = _FakeAds()..loadTicks = 0;
      final ads = LazyAdsService(fake, idle: (_) async {});
      await ads.init(underAge: false, personalized: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(fake.inits, hasLength(1));
      await ads.init(underAge: true, personalized: false, child: true);
      expect(await ads.showInterstitial(), isFalse);
      expect(fake.interstitialShown, 0);
      expect(await ads.showRewarded(), isTrue);
      expect(fake.inits.last['child'], isTrue);
    });

    test('gösterim isteği ilk kareden önce gelirse SDK hemen başlatılır', () async {
      final fake = _FakeAds()..loadTicks = 0;
      final ads = LazyAdsService(fake, idle: (_) => Completer<void>().future);
      await ads.init(underAge: false, personalized: false);
      expect(await ads.showRewarded(), isTrue);
      expect(fake.inits, hasLength(1));
      expect(await ads.showRewarded(), isTrue);
      expect(fake.inits, hasLength(1));
    });

    test('reklamsız hizmetler sarılmaz', () {
      final none = NoAdsService();
      expect(identical(LazyAdsService.wrap(none), none), isTrue);
      final lazy = LazyAdsService(_FakeAds());
      expect(identical(LazyAdsService.wrap(lazy), lazy), isTrue);
      expect(LazyAdsService.wrap(_FakeAds()), isA<LazyAdsService>());
    });
  });

  group('LevelPrefetcher', () {
    final rules = BlockRules();
    final planner = LevelPlanner(gameId: rules.gameId, optionalMechanics: rules.optionalMechanics);
    LevelSpec spec(int n) => planner.spec(n);

    test('sonraki bölüm saklanır ve aynı tanımla alınır', () async {
      var started = 0;
      final p = LevelPrefetcher((r, s) {
        started++;
        return PrefetchJob(Future.value(r.build(s)), () {});
      });
      p.prefetch(rules, spec(2));
      p.prefetch(rules, spec(2));
      expect(started, 1);
      expect(p.take(rules, spec(3)), isNull, reason: 'farklı bölüm eşleşmez');
      final g = await p.take(rules, spec(2))!;
      expect(g.spec.levelId, 2);
      expect(p.length, 0);
      expect(p.take(rules, spec(2)), isNull);
    });

    test('zorluk farklıysa saklanan bölüm kullanılmaz', () {
      final p = LevelPrefetcher((r, s) => PrefetchJob(Completer<GeneratedLevel>().future, () {}));
      p.prefetch(rules, spec(5));
      expect(p.take(rules, spec(5).copyWith(difficulty: spec(5).difficulty == 1 ? 2 : 1)), isNull);
    });

    test('bellek sınırlı: en eski iptal edilir; cancelAll ve dispose hepsini durdurur', () {
      final cancelled = <int>[];
      final p = LevelPrefetcher(
          (r, s) => PrefetchJob(Completer<GeneratedLevel>().future, () => cancelled.add(s.levelId)),
          capacity: 2);
      p.prefetch(rules, spec(2));
      p.prefetch(rules, spec(3));
      p.prefetch(rules, spec(4));
      expect(p.length, 2);
      expect(cancelled, [2]);
      p.cancelAll();
      expect(cancelled, [2, 3, 4]);
      expect(p.length, 0);
      p.dispose();
      p.prefetch(rules, spec(5));
      expect(p.length, 0, reason: 'kapatıldıktan sonra yeni iş başlamaz');
    });

    test('üretim hatası kaydı düşürür, işlenmemiş hata bırakmaz', () async {
      final p = LevelPrefetcher((r, s) => PrefetchJob(Future<GeneratedLevel>.error(StateError('x')), () {}));
      p.prefetch(rules, spec(2));
      await Future<void>.delayed(Duration.zero);
      expect(p.length, 0);
    });

    test('başlatıcı null dönerse (web/test) önceden üretim yok', () {
      final p = LevelPrefetcher((r, s) => null);
      p.prefetch(rules, spec(2));
      expect(p.length, 0);
      expect(startBackgroundBuild(rules, spec(2)), isNull, reason: 'testte ana iş parçacığında üretilmez');
    });

    test('ayrı iş parçacığında üretim, ana iş parçacığındakiyle aynı bölümü verir', () async {
      final job = startBackgroundBuild(rules, spec(7), inTests: true)!;
      final g = await job.future.timeout(const Duration(seconds: 60));
      final direct = rules.build(spec(7));
      expect(g.spec.toJson(), direct.spec.toJson());
      expect(g.attempts, direct.attempts);
    });

    test('ayrı iş parçacığı iptal edilebilir', () async {
      final job = startBackgroundBuild(rules, spec(9), inTests: true)!;
      job.cancel();
      await expectLater(job.future, throwsA(isA<StateError>()));
    });
  });

  group('predictNextAfterWin', () {
    test('kazanınca açılacak bölümle aynı tanımı verir', () async {
      final rules = BlockRules();
      final session = GameSession(rules: rules, store: SaveStore(MemoryBackend()));
      await session.start();
      for (var i = 0; i < 12; i++) {
        final playing = session.nextCampaignSpec;
        final predicted = session.predictNextAfterWin(playing)!;
        session.completeRound(playing, RoundResult(won: true, stars: 3, seconds: 20, score: 100 + i));
        expect(predicted.toJson(), session.nextCampaignSpec.toJson(), reason: 'bölüm ${playing.levelId}');
      }
      // Eski bir bölüm yeniden oynanırsa "Sonraki" güncel bölümdür.
      final old = session.campaignSpec(3);
      final predicted = session.predictNextAfterWin(old)!;
      session.completeRound(old, const RoundResult(won: true, stars: 3, seconds: 20, score: 10));
      expect(predicted.toJson(), session.nextCampaignSpec.toJson());
      // Kampanya dışı modlarda tahmin yok.
      expect(session.predictNextAfterWin(session.planner.daily('2026-11-29')), isNull);
    });
  });

  group('LazyAdsService geri çekilme', () {
    test('başlatma başarısızsa her oyun açılışında ve geçiş reklamında yeniden denenmez; süre dolunca ya da ödüllü istekte denenir', () async {
      final fake = _FakeAds()..initOk = false;
      var t = DateTime(2026, 12, 5, 12);
      final ads = LazyAdsService(fake, idle: (_) async {}, now: () => t, rewardedWait: Duration.zero);
      await ads.init(underAge: false, personalized: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fake.inits.length, 1);
      // Merkezde başka oyunlar açılıyor, geçiş reklamı fırsatları geliyor.
      for (var i = 0; i < 5; i++) {
        await ads.init(underAge: false, personalized: true);
        expect(await ads.showInterstitial(), isFalse);
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fake.inits.length, 1);
      // Kullanıcı ödüllü reklam isterse hemen yeniden denenir.
      expect(await ads.showRewarded(), isFalse);
      expect(fake.inits.length, 2);
      // Süre dolunca bir sonraki açılışta yeniden denenir; başarı geri çekilmeyi kaldırır.
      t = t.add(const Duration(minutes: 11));
      fake.initOk = true;
      await ads.init(underAge: false, personalized: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fake.inits.length, 3);
      expect(ads.started, isTrue);
      await ads.init(underAge: false, personalized: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fake.inits.length, 3);
    });
  });
}
