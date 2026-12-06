// Ortak akış ekranları (referans setindeki Menü, Kategoriler, Oyunlar /
// Uygulamalar listesi, kategori sayfası, Arama / Sonuç bulunamadı, Görevler,
// Günün Bulmacası, Aile Turnuvası, İlerleme, Sıralama, Ayarlar, Dil Seçimi,
// Mağaza, Geri Yükleme, Gizlilik, Gizlilik Tercihleri, Günlük Ödül, Geri
// Bildirim, Verileri Sil, Kurulum ve Kontroller): 22 merkezde hatasız ve
// taşmadan açılır; GitHub bağlantısı yoktur; kontrol listesi referanstan.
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
import 'package:studio_core/redesign/rd_controls.dart';
import 'package:studio_core/redesign/rd_flow.dart';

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
        _game('oyun-blok-sudoku', 'Blok Sudoku', Colors.green),
        _game('oyun-b', 'Şehir Kurma', Colors.blue),
        _game('oyun-c', 'Fabrika', Colors.orange),
        _game('oyun-d', 'Arı Kovanı', Colors.amber),
      ],
      groups: [
        HubGroup(
          id: 'grup-x',
          title: const ['Çeşitler', 'Variants'],
          tagline: const ['tahta ve parça çeşidi', 'boards and pieces'],
          seedColor: Colors.teal,
          icon: Icons.extension,
          games: [_game('oyun-g1', 'Çeşit Bir', Colors.teal), _game('oyun-g2', 'Çeşit İki', Colors.cyan)],
        ),
      ],
      sections: const [
        HubSection(title: ['Yerleştir ve temizle', 'Place and clear'], ids: ['oyun-blok-sudoku', 'oyun-b', 'grup-x']),
        HubSection(title: ['Düşen bloklar', 'Falling blocks'], ids: ['oyun-c', 'oyun-d']),
      ],
      starters: const ['oyun-blok-sudoku'],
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
        AppCategory(id: 'calc', title: ['Hesaplama', 'Calculation'], icon: Icons.calculate_rounded),
        AppCategory(id: 'measure', title: ['Ölçüm', 'Measure'], icon: Icons.straighten_rounded),
      ],
      tools: [
        _tool('uyg-hesap-makinesi', 'Hesap Makinesi'),
        _tool('cetvel', 'Cetvel', cat: 'measure'),
        _tool('birim', 'Birim Çevirici'),
      ],
      featured: const ['uyg-hesap-makinesi'],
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

const _gameScreens = {
  'catalog': 'rd-flow-catalog',
  'category': 'rd-flow-category-0',
  'search': 'rd-flow-search',
  'areas': 'rd-flow-areas',
  'menu': 'rd-flow-menu-page',
  'missions': 'rd-flow-missions',
  'daily': 'rd-flow-daily',
  'family': 'rd-flow-family',
  'progress': 'rd-flow-progress',
  'ranking': 'rd-flow-ranking',
  'settings': 'rd-flow-settings',
  'language': 'rd-flow-language',
  'shop': 'rd-flow-shop',
  'restore': 'rd-flow-restore-page',
  'privacy': 'rd-flow-privacy',
  'prefs': 'rd-flow-prefs',
  'reward': 'rd-flow-reward',
  'setup': 'rd-flow-setup-oyun-blok-sudoku',
};

const _appScreens = {
  'catalog': 'rd-flow-catalog',
  'category': 'rd-flow-category-calc',
  'search': 'rd-flow-search',
  'areas': 'rd-flow-areas',
  'menu': 'rd-flow-menu-page',
  'settings': 'rd-flow-settings',
  'language': 'rd-flow-language',
  'shop': 'rd-flow-shop',
  'restore': 'rd-flow-restore-page',
  'privacy': 'rd-flow-privacy',
  'prefs': 'rd-flow-prefs',
  'feedback': 'rd-flow-feedback',
  'delete': 'rd-flow-delete',
  'setup': 'rd-flow-setup-uyg-hesap-makinesi',
};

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

  test('kontrol listeleri referanstan: Blok Sudoku ve Hesap Makinesi', () {
    expect([for (final c in rdControlsFor('Blok Sudoku', 'oyun-blok-sudoku')) c.label.tr], ['Hücre seç', 'Değer gir', 'Sil']);
    expect([for (final c in rdControlsFor('Hesap Makinesi', 'uyg-hesap-makinesi', tool: true)) c.label.tr], ['Değer gir', 'Hesapla', 'Temizle']);
    expect(rdControlsFor('Bilinmeyen Oyun', 'oyun-yok').length, 3);
    expect(rdFold('Düşen Bloklar'), 'dusen_bloklar');
  });

  for (final id in _gameHubs) {
    testWidgets('oyun merkezi akış ekranları ($id)', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final services = (await tester.runAsync(_services))!;
      await tester.pumpWidget(MaterialApp(
        home: ApprovedHubShell(hub: _hub(id), style: const ApprovedHubStyle(), services: services, lang: 'tr'),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await _settle(tester);
      tester.takeException();
      // Ana sayfa aşağı kaydırma: Kategoriler (gerçek bölüm adı ve sayısı), Tüm oyunlar.
      await tester.scrollUntilVisible(find.byKey(const ValueKey('rd-all-games')), 300, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const ValueKey('rd-cat-0')), findsOneWidget);
      expect(find.text('Yerleştir ve temizle'), findsWidgets);
      expect(find.text('3 içerik'), findsOneWidget);
      _noError(tester, 'home');
      final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
      for (final e in _gameScreens.entries) {
        await tester.runAsync(() => rdDebugOpen(ctx, 'flow:${e.key}'));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await _settle(tester);
        expect(find.byKey(ValueKey(e.value)), findsOneWidget, reason: '$id ${e.key}');
        expect(find.textContaining('GitHub'), findsNothing, reason: '$id ${e.key}');
        _noError(tester, '$id ${e.key}');
      }
      // Arama: eşleşme yoksa "Sonuç bulunamadı" ve "Aramayı temizle".
      await tester.runAsync(() => rdDebugOpen(ctx, 'flow:search'));
      await _settle(tester);
      await tester.enterText(find.byKey(const ValueKey('rd-flow-search-field')), 'zzzqqq');
      await _settle(tester);
      expect(find.text('Sonuç bulunamadı'), findsOneWidget);
      expect(find.byKey(const ValueKey('rd-flow-clear-search')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('rd-flow-search-field')), 'Fabri');
      await _settle(tester);
      expect(find.byKey(const ValueKey('rd-flow-game-oyun-c')), findsOneWidget);
      // Kurulum ve Kontroller: referanstaki kontroller.
      await tester.runAsync(() => rdDebugOpen(ctx, 'flow:setup'));
      await _settle(tester);
      expect(find.text('Hücre seç'), findsOneWidget);
      // Menü: görevler, günün bulmacası, aile turnuvası, sıralama, mağaza (ayarlar profilde, gizlilik ayarlarda; her hedefe tek yol).
      await tester.runAsync(() => rdDebugOpen(ctx, 'flow:menu'));
      await _settle(tester);
      for (final k in ['missions', 'daily', 'family', 'ranking', 'shop']) {
        await tester.scrollUntilVisible(find.byKey(ValueKey('rd-fm-$k')), 200, scrollable: find.byType(Scrollable).last);
        expect(find.byKey(ValueKey('rd-fm-$k')), findsOneWidget, reason: '$id menü $k');
      }
      _noError(tester, '$id son');
    });
  }

  testWidgets('çocuk merkezinde gizlilik tercihlerinde "Tümünü kabul et" yok', (tester) async {
    final services = (await tester.runAsync(_services))!;
    await tester.pumpWidget(MaterialApp(
      home: ApprovedHubShell(hub: _hub('merkez-egitici-ve-cocuk'), style: const ApprovedHubStyle(), services: services, lang: 'tr'),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await _settle(tester);
    tester.takeException();
    final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
    await tester.runAsync(() => rdDebugOpen(ctx, 'flow:prefs'));
    await _settle(tester);
    expect(find.byKey(const ValueKey('rd-flow-accept-all')), findsNothing);
    expect(find.byKey(const ValueKey('rd-flow-kids-ads')), findsOneWidget);
    tester.takeException();
  });

  for (final id in _appHubs) {
    testWidgets('uygulama merkezi akış ekranları ($id)', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppServices(hubId: id, backend: MemoryBackend(), ads: NoAdsService(), purchases: NoPurchaseService());
      await s.load();
      await s.setConsent(false);
      await tester.pumpWidget(MaterialApp(home: AppHubShell(config: _apps(id), services: s, lang: 'tr')));
      await _settle(tester);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('rd-all-apps')), 300, scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const ValueKey('rd-cat-calc')), findsOneWidget);
      expect(find.text('2 içerik'), findsOneWidget);
      _noError(tester, 'home');
      final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
      for (final e in _appScreens.entries) {
        await rdAppDebugOpen(ctx, 'flow:${e.key}');
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await _settle(tester);
        expect(find.byKey(ValueKey(e.value)), findsOneWidget, reason: '$id ${e.key}');
        expect(find.textContaining('GitHub'), findsNothing, reason: '$id ${e.key}');
        _noError(tester, '$id ${e.key}');
      }
      await rdAppDebugOpen(ctx, 'flow:setup');
      await _settle(tester);
      expect(find.text('Hesapla'), findsOneWidget);
      _noError(tester, '$id son');
    });
  }
}
