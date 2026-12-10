// Yeni merkez tasarımı: 22 merkezin her biri için Giriş ve 9 kabuk ekranı
// (Ana Sayfa, Keşfet, Detay, Seçim, Sonuç, merkeze özel ekran, Koleksiyon,
// Profil; uygulamalarda araç ekranı da) hatasız ve taşmadan açılır.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/app/approved_hub.dart';
import 'package:studio_core/app/game_api.dart';
import 'package:studio_core/app/hub.dart';
import 'package:studio_core/app/services/ads.dart';
import 'package:studio_core/app/services/audio.dart';
import 'package:studio_core/app/services/prefs_backend.dart';
import 'package:studio_core/app/services/purchases.dart';
import 'package:studio_core/apps/apps.dart';
import 'package:studio_core/core/save_store.dart';
import 'package:studio_core/core/telemetry.dart';
import 'package:studio_core/redesign/rd_design.dart';
import 'package:studio_core/redesign/rd_legal.dart';
import 'package:studio_core/redesign/rd_terms.dart';
import 'package:studio_core/redesign/rd_ui.dart';

import 'sample_rules.dart';

GameConfig _game(String id, String tr, Color c) => GameConfig(
      gameId: id,
      title: [tr, tr],
      tagline: const ['Kısa açıklama', 'Short tagline'],
      seedColor: c,
      icon: Icons.extension,
      rules: BlockRules(),
      buildPlay: (_) => const SizedBox(),
      tutorial: const [],
    );

HubConfig _hub(String id) => HubConfig(
      hubId: id,
      title: const ['Deneme Merkezi', 'Test Hub'],
      tagline: const ['Kısa açıklama', 'Short tagline'],
      seedColor: Colors.indigo,
      icon: Icons.extension,
      games: [
        _game('oyun-a', 'Çiftlik', Colors.green),
        _game('oyun-b', 'Şehir Kurma', Colors.blue),
        _game('oyun-c', 'Fabrika', Colors.orange),
        _game('oyun-d', 'Arı Kovanı', Colors.amber),
        _game('oyun-e', 'Çay Bahçesi', Colors.teal),
        _game('oyun-f', 'Uzun Adlı Bir Deneme Oyunu', Colors.purple),
      ],
      sections: const [
        HubSection(title: ['Doğa', 'Nature'], ids: ['oyun-a', 'oyun-d']),
        HubSection(title: ['Kasaba', 'Town'], ids: ['oyun-b', 'oyun-c']),
        HubSection(title: ['Mutfak', 'Kitchen'], ids: ['oyun-e', 'oyun-f']),
      ],
      starters: const ['oyun-a', 'oyun-b'],
    );

Future<HubServices> _services() async {
  SharedPreferences.setMockInitialValues({'hub.consent': 'granted', 'hub.guide.v1': '1'});
  final backend = await PrefsBackend.create();
  final s = HubServices(
    backend: backend,
    errors: ErrorJournal(backend),
    analytics: AnalyticsQueue(backend),
    emergency: EmergencyConfig(),
    perf: PerformanceMonitor(),
    ads: NoAdsService(),
    purchases: NoPurchaseService(),
    audio: AudioService(),
  );
  await s.loadShared();
  return s;
}

AppTool _tool(String id, String tr, {String cat = 'calc'}) => AppTool(
      id: id,
      title: [tr, tr],
      tagline: const ['Kısa', 'Short'],
      icon: Icons.calculate_rounded,
      color: Colors.teal,
      category: cat,
      keywords: const ['math'],
      builder: (context, tool) => Center(child: Text('body-$id')),
    );

AppHubConfig _apps(String id) => AppHubConfig(
      hubId: id,
      title: const ['Araç Kutusu', 'Toolbox'],
      tagline: const ['Günlük araçlar', 'Everyday tools'],
      icon: Icons.handyman_rounded,
      style: const ApprovedHubStyle(),
      categories: const [
        AppCategory(id: 'calc', title: ['Hesap', 'Calc'], icon: Icons.calculate_rounded),
        AppCategory(id: 'measure', title: ['Ölçüm', 'Measure'], icon: Icons.straighten_rounded),
      ],
      tools: [
        _tool('hesap', 'Hesap Makinesi'),
        _tool('cetvel', 'Cetvel', cat: 'measure'),
        _tool('nabiz', 'Nabız'),
        _tool('kronometre', 'Kronometre', cat: 'measure'),
        _tool('su', 'Su Terazisi', cat: 'measure'),
        _tool('birim', 'Birim Çevirici'),
      ],
      featured: const ['hesap', 'cetvel'],
    );

const _gameHubs = [
  'merkez-blok-oyunlari', 'merkez-kart-oyunlari', 'merkez-masa-oyunlari', 'merkez-bulmaca-oyunlari',
  'merkez-eslestirme-oyunlari', 'merkez-arcade-klasikleri', 'merkez-kelime-oyunlari', 'merkez-zihin-antrenmani',
  'merkez-bilgi-yarismasi', 'merkez-muzik-ve-ritim', 'merkez-parti-ve-aile', 'merkez-ozgun-oyunlar',
  'merkez-bosta-ve-simulasyon', 'merkez-strateji-ve-roguelike', 'merkez-egitici-ve-cocuk',
];
const _appHubs = [
  'merkez-verimlilik', 'merkez-kisisellestirme', 'merkez-arac-kutusu', 'merkez-saglik-ve-spor',
  'merkez-egitim-ve-yasam', 'merkez-finans-ve-hesaplama', 'merkez-fotograf-video-ve-ses',
];

/// Ses eklentisinin test ortamındaki olay kanalı hatası sayılmaz.
void _noError(WidgetTester tester, String screen) {
  final e = tester.takeException();
  if (e is MissingPluginException) return;
  expect(e, isNull, reason: screen);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  test('22 merkezin tasarımı tanımlı, Taktemurr yazısı yok', () {
    expect(rdDesigns.length, 22);
    for (final id in [..._gameHubs, ..._appHubs]) {
      final d = rdDesignFor(id);
      expect(d, isNotNull, reason: id);
      expect(d!.splashSub.tr.toLowerCase().contains('taktemur'), isFalse, reason: id);
      for (final t in [d.selectTitle, d.resultHead, d.resultBanner, d.specialTitle, ...d.menu.map((m) => m.$2)]) {
        expect(t.tr.toLowerCase().contains('taktemur'), isFalse, reason: id);
        expect(t.en.toLowerCase().contains('taktemur'), isFalse, reason: id);
        expect(t.tr.isNotEmpty && t.en.isNotEmpty, isTrue, reason: id);
      }
    }
    expect(rdDesignFor('merkez-egitici-ve-cocuk')!.kids, isTrue);
    expect(rdDesignFor('merkez-deneme'), isNull);
  });

  for (final id in [_gameHubs.first, 'merkez-bulmaca-oyunlari', 'merkez-egitici-ve-cocuk', _appHubs.first]) {
    testWidgets('Giriş ekranı: $id', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      var started = false;
      await tester.pumpWidget(MaterialApp(
        home: RdScope(
          design: rdDesignFor(id)!,
          lang: 'tr',
          child: RdSplashPage(
            title: 'Blok Oyunları',
            arts: [for (final c in [Colors.red, Colors.blue, Colors.green]) (double s) => RdArt(color: c, icon: Icons.star, size: s)],
            onStart: () => started = true,
          ),
        ),
      ));
      await tester.pump();
      expect(find.text('Başla'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rd-start')));
      expect(started, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  test('koşullar ve KVKK metni 22 merkezde; kabul kaydı sürüme bağlı', () async {
    for (final id in [..._gameHubs, ..._appHubs]) {
      expect(rdTerms[id], contains('Kullanım ve Gizlilik Koşulları'), reason: id);
      expect(rdKvkk[id], isNotNull, reason: id);
    }
    final b = MemoryBackend();
    expect(await RdTermsRecord.needed(b), isTrue);
    await RdTermsRecord.accept(b, rdPackageOf('merkez-blok-oyunlari'));
    expect(await RdTermsRecord.needed(b), isFalse);
    final r = (await RdTermsRecord.read(b))!;
    expect(r.app, 'com.gamestudio100.merkez_blok_oyunlari');
    expect(r.version, rdTermsVersion);
    await b.write(RdTermsRecord.key, '${r.app}|0.9|1');
    expect(await RdTermsRecord.needed(b), isTrue);
    for (final e in kRdLegalTx.entries) {
      expect(e.value.length, 33, reason: e.key);
    }
  });

  testWidgets('kabul ekranı: yalnız düğmeyle kabul, geri tuşu kaydetmez, tam metin açılır', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    var accepted = 0;
    await tester.pumpWidget(MaterialApp(
      home: RdScope(
        design: rdDesignFor('merkez-kart-oyunlari')!,
        lang: 'en',
        child: RdTermsPage(hubId: 'merkez-kart-oyunlari', appName: 'Kart', privacyUrl: 'https://example.org', onAccept: () async => accepted++),
      ),
    ));
    await tester.pump();
    expect(find.text('Accept and Continue'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(accepted, 0);
    expect(find.byKey(const ValueKey('rd-terms')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rd-terms-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('rd-terms-text')), findsOneWidget);
    expect(find.text('The Turkish text is binding.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rd-terms-accept')));
    await tester.pump();
    expect(accepted, 1);
  });

  testWidgets('çocuk merkezinde kabul ekranı ebeveyn kapısının arkasında', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: RdScope(
        design: rdDesignFor('merkez-egitici-ve-cocuk')!,
        lang: 'tr',
        child: RdTermsPage(hubId: 'merkez-egitici-ve-cocuk', appName: 'Eğitici', privacyUrl: '', kids: true, onAccept: () async {}),
      ),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('rd-terms-accept')), findsNothing);
    expect(find.byKey(const ValueKey('rd-terms-parent')), findsOneWidget);
  });

  testWidgets('Diğer uygulamalarımız: 21 merkez, iki bölüm, Yakında rozeti', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: RdScope(design: rdDesignFor('merkez-blok-oyunlari')!, lang: 'tr', child: const RdMoreAppsPage(hubId: 'merkez-blok-oyunlari')),
    ));
    await tester.pump();
    expect(find.text('Oyunlarımız'), findsOneWidget);
    expect(find.byKey(const ValueKey('rd-app-merkez-blok-oyunlari')), findsNothing);
    expect(find.byKey(const ValueKey('rd-app-merkez-egitici-ve-cocuk')), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('rd-app-merkez-verimlilik')), 300);
    expect(find.text('Yakında'), findsWidgets);
    expect(rdMoreAppsAvailable(rdDesignFor('merkez-egitici-ve-cocuk')!), isFalse);
  });

  for (final id in _gameHubs) {
    for (final lang in ['tr', 'en']) {
      testWidgets('oyun merkezi ekranları ($id, $lang)', (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final services = (await tester.runAsync(_services))!;
        await tester.pumpWidget(MaterialApp(
          home: ApprovedHubShell(hub: _hub(id), style: const ApprovedHubStyle(), services: services, lang: lang),
        ));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await _settle(tester);
        expect(find.byKey(const ValueKey('rd-home')), findsOneWidget);
        expect(find.textContaining('Taktemur'), findsNothing);
        // İlk açılışta ses eklentisinin (test ortamında olmayan) olay kanalı
        // hataları birikir; ekran denetimi bundan sonra başlar.
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await _settle(tester);
        tester.takeException();
        final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
        for (final screen in ['explore', 'collection', 'profile', 'home']) {
          await rdDebugOpen(ctx, screen);
          await _settle(tester);
          expect(find.byKey(ValueKey('rd-$screen')), findsOneWidget, reason: screen);
          _noError(tester, screen);
        }
        // 15 merkezde aynı düzen: ana sayfa başlığı merkezin adı, sağ üstte
        // yalnız Mağaza; öne çıkan + en çok 4 oyun.
        final home = find.byKey(const ValueKey('rd-home'));
        expect(find.descendant(of: home, matching: find.text(lang == 'tr' ? 'Deneme Merkezi' : 'Test Hub')), findsOneWidget);
        expect(find.byKey(const ValueKey('rd-shop-top')), findsOneWidget);
        expect(find.descendant(of: home, matching: find.byIcon(Icons.notifications_rounded)), findsNothing);
        expect(find.descendant(of: home, matching: find.byIcon(Icons.search_rounded)), findsNothing);
        final homeTiles = find.descendant(
            of: home, matching: find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('rd-tile-')));
        expect(homeTiles.evaluate().length, inInclusiveRange(1, 4));
        // Keşfet: Popüler + Tümü; kalp dokununca favori ekler.
        await rdDebugOpen(ctx, 'explore');
        await _settle(tester);
        expect(find.text(lang == 'tr' ? 'Popüler' : 'Popular'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('rd-tile-oyun-a-fav')).first);
        await _settle(tester);
        // Koleksiyon: sekmesiz tek liste (kalple kaydedilenler).
        await rdDebugOpen(ctx, 'collection');
        await _settle(tester);
        expect(find.byType(RdTabs), findsNothing);
        expect(find.byKey(const ValueKey('rd-saved-oyun-a')), findsOneWidget);
        // Profil: aynı satırlar aynı sırayla; ayarlar yalnız dişliden.
        await rdDebugOpen(ctx, 'profile');
        await _settle(tester);
        expect(find.byKey(const ValueKey('rd-settings-top')), findsOneWidget);
        const rows = [
          'rd-shop-row', 'rd-missions-row', 'rd-achievements-row', 'rd-tournament-row',
          'rd-account-row', 'rd-legal-row', 'rd-more-apps-row',
        ];
        final kidsHub = id == 'merkez-egitici-ve-cocuk';
        for (final k in rows) {
          final want = k == 'rd-account-row' || (kidsHub && k == 'rd-more-apps-row') ? findsNothing : findsOneWidget;
          expect(find.byKey(ValueKey(k)), want, reason: k);
        }
        var y = -1.0;
        for (final k in rows) {
          final f = find.byKey(ValueKey(k));
          if (f.evaluate().isEmpty) continue;
          final dy = tester.getTopLeft(f).dy;
          expect(dy, greaterThan(y), reason: k);
          y = dy;
        }
        await rdDebugOpen(ctx, 'home');
        await _settle(tester);
        _noError(tester, 'layout');
        for (final screen in ['detail', 'select', 'result', 'special']) {
          await tester.runAsync(() => rdDebugOpen(ctx, screen));
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await _settle(tester);
          _noError(tester, screen);
          await rdDebugOpen(ctx, 'home');
          await _settle(tester);
        }
      });
    }
  }

  for (final id in _appHubs) {
    for (final lang in ['tr', 'en']) {
      testWidgets('uygulama merkezi ekranları ($id, $lang)', (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final s = AppServices(hubId: id, backend: MemoryBackend(), ads: NoAdsService(), purchases: NoPurchaseService());
        await s.load();
        await s.setConsent(false);
        await tester.pumpWidget(MaterialApp(home: AppHubShell(config: _apps(id), services: s, lang: lang)));
        await _settle(tester);
        expect(find.byKey(const ValueKey('rd-home')), findsOneWidget);
        expect(find.textContaining('Taktemur'), findsNothing);
        final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
        for (final screen in ['explore', 'collection', 'profile', 'home']) {
          await rdAppDebugOpen(ctx, screen);
          await _settle(tester);
          expect(find.byKey(ValueKey('rd-$screen')), findsOneWidget, reason: screen);
          _noError(tester, screen);
        }
        for (final screen in ['detail', 'select', 'tool', 'result', 'special']) {
          await rdAppDebugOpen(ctx, screen);
          await _settle(tester);
          _noError(tester, screen);
          if (screen == 'tool') expect(find.text('body-hesap'), findsOneWidget);
          await rdAppDebugOpen(ctx, 'home');
          await _settle(tester);
        }
      });
    }
  }
}
