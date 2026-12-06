// Sosyal ekranlar: tüm ekran boyutlarında (küçük telefon → yatay tablet),
// büyük yazı ve sağdan sola dilde taşmasız; temel akışlar (arkadaş ekleme,
// şikâyet, çakışma seçimi, onay ekranı, giriş önerisi, yakında oyna).
// SHOTS_DIR verilince telefon/tablet × tr/ar/ja görüntüleri yazar.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/app/app_state.dart';
import 'package:studio_core/app/approved_hub.dart';
import 'package:studio_core/app/bootstrap.dart';
import 'package:studio_core/app/game_api.dart';
import 'package:studio_core/app/hub.dart';
import 'package:studio_core/app/screens/home.dart';
import 'package:studio_core/app/services/ads.dart';
import 'package:studio_core/app/services/audio.dart';
import 'package:studio_core/app/services/prefs_backend.dart';
import 'package:studio_core/app/services/purchases.dart';
import 'package:studio_core/app/studio_look.dart';
import 'package:studio_core/core/save_store.dart' as kv;
import 'package:studio_core/core/telemetry.dart';
import 'package:studio_core/online/deep_links.dart';
import 'package:studio_core/online/legal.dart';
import 'package:studio_core/online/online.dart' as net;
import 'package:studio_core/online/online_service.dart';
import 'package:studio_core/online/social.dart';
import 'package:studio_core/online/social_ui.dart';

import 'layout_check.dart';
import 'sample_rules.dart';

final issues = LayoutIssues();
const _out = String.fromEnvironment('SHOTS_DIR');
final _shotsDir = _out.isNotEmpty ? _out : (Platform.environment['SHOTS_DIR'] ?? '');
final _key = GlobalKey();

const _hubStyle = ApprovedHubStyle(
  background: [Color(0xFF6E1A2A), Color(0xFF4A1020), Color(0xFF2A0812)],
  accent: Color(0xFFFFB347),
  card: Color(0xFF8A2238),
  play: Color(0xFFFF8A1F),
);

class _SocialRules extends BlockRules {
  @override
  int get localPlayers => 2;
  @override
  bool get asyncPlay => true;
  @override
  bool get spectate => true;
}

GameConfig _game() => GameConfig(
      gameId: 'oyun-tavla',
      title: const ['Tavla Masası', 'Backgammon Table'],
      tagline: const ['Kısa açıklama', 'Short tagline'],
      seedColor: Colors.brown,
      icon: Icons.casino,
      rules: _SocialRules(),
      buildPlay: (_) => const ColoredBox(color: Color(0xFF1D6B45)),
      tutorial: const [],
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
    audio: _SilentAudio(),
  );
  await s.loadShared();
  return s;
}

/// Ses oynatıcısı açılmaz (testte yerel eklenti yok).
class _SilentAudio extends AudioService {
  @override
  Future<void> init() async {}
}

bool _phoneLandscape(Size s) => s.width > s.height && s.shortestSide < 600;

/// Çevrimiçi dünya: ben + iki arkadaş (biri Arapça adlı, masada), engellenen
/// biri, iki sıra bekletmeli maç (biri sırası bende).
Future<(net.MemoryServer, net.MemoryBackend)> _world() async {
  final server = net.MemoryServer();
  final me = net.MemoryBackend(server, 'ben'), a = net.MemoryBackend(server, 'a'), b = net.MemoryBackend(server, 'b'), c = net.MemoryBackend(server, 'c');
  Online.instance.useBackend(me);
  final p = await me.signIn();
  p
    ..name = 'UzunAdlıOyuncu99'
    ..terms = 99;
  Online.instance.profile = p;
  final pa = await a.signIn();
  pa.name = 'نسر ذهبي جدا';
  final pb = await b.signIn();
  pb.name = 'ŞanslıKurt17';
  (await c.signIn()).name = 'KötüNiyetli';
  await me.addFriend(pa.code);
  await me.addFriend(pb.code);
  await me.block('c');
  final t = await a.createMatch('oyun-tavla', 2);
  await b.joinByCode(t.code);
  pa.active = t.id;
  final m1 = await me.createAsync('oyun-tavla', 2, 2);
  await a.joinByCode(m1.code);
  await a.setTurn(m1.id, 0);
  final m2 = await me.createAsync('oyun-tavla', 2, 2);
  await b.joinByCode(m2.code);
  await me.setTurn(m2.id, 1);
  Online.instance.exportAll = () async => {'oyun-tavla': '{"completedLevels": 12, "totalXp": 340, "coins": 90}'};
  return (server, me);
}

Future<void> _shot(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 300));
  if (_shotsDir.isEmpty) return;
  final ro = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await t.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 1);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    File('$_shotsDir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
    // Japonca (CJK) görüntüler için.
    for (final f in ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc', '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc']) {
      final file = File(f);
      if (!file.existsSync()) continue;
      final l = FontLoader('Noto Sans CJK')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      await l.load();
    }
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
    // Ses eklentisinin oynatıcı başına açtığı olay kanalları (rastgele adlı)
    // testte yanıtsız kalmasın: hepsi boş başarıyla yanıtlanır.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.allMessagesHandler = (channel, handler, message) {
      if (channel.startsWith('xyz.luan/audioplayers')) {
        return Future.value(const StandardMethodCodec().encodeSuccessEnvelope(null));
      }
      return handler?.call(message);
    };
    SocialPrefs.backend = kv.MemoryBackend();
  });
  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.allMessagesHandler = null;
    issues.printSummary('studio_core_sosyal');
  });

  final screens = <String, Widget Function(AppState st)>{
    'arkadaslar': (st) => FriendsScreen(lang: st.strings.lang, app: st),
    'hesap': (st) => AccountScreen(lang: st.strings.lang),
    'sira_maclari': (st) => AsyncGamesScreen(app: st),
    'yakinda': (st) => NearbyLobby(app: st),
    'gizlilik_onay': (st) => LegalScreen(lang: st.strings.lang, onAccept: () async {}),
    'gizlilik_cocuk': (st) => LegalScreen(lang: st.strings.lang, kids: true, onAccept: () async {}),
  };

  for (final name in screens.keys) {
    testWidgets('sosyal ekran tüm boyutlarda: $name', (tester) async {
      final s = (await tester.runAsync(_services))!;
      final st = (await tester.runAsync(() => s.stateFor(_game())))!;
      st.startup = null;
      st.save.ageGateDone = true;
      st.save.adConsent = 'denied';
      await tester.runAsync(_world);
      await sweep(tester, issues, name, skip: _phoneLandscape, langScales: const [('tr', 1.0), ('tr', 1.3), ('ar', 1.3), ('ja', 1.0)], (lang) async {
        st.save.language = lang;
        await tester.pumpWidget(ProviderScope(
          overrides: [appStateProvider.overrideWith((ref) => st)],
          child: fresh(StudioLookScope(look: _hubStyle.look, child: GameApp(state: st))),
        ));
        await tester.pump(const Duration(milliseconds: 100));
        final home = find.byType(HomeScreen);
        if (home.evaluate().isEmpty) return;
        Navigator.of(tester.element(home), rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => screens[name]!(st)));
      });
      expect(issues.items.where((i) => i.startsWith('SORUN|$name|')).toList(), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }

  Future<AppState> open(WidgetTester tester, String lang, Widget Function(AppState) screen) async {
    final s = (await tester.runAsync(_services))!;
    final st = (await tester.runAsync(() => s.stateFor(_game())))!;
    st.startup = null;
    st.save.ageGateDone = true;
    st.save.adConsent = 'denied';
    st.save.language = lang;
    await tester.pumpWidget(RepaintBoundary(
      key: _key,
      child: ProviderScope(
        overrides: [appStateProvider.overrideWith((ref) => st)],
        child: fresh(StudioLookScope(look: _hubStyle.look, child: GameApp(state: st))),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    Navigator.of(tester.element(find.byType(HomeScreen)), rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => screen(st)));
    await tester.pump(const Duration(milliseconds: 500));
    return st;
  }

  testWidgets('arkadaş: kodla ve bağlantıyla eklenir; izle ve sıra bekletmeli düğmeleri; engellenen listesi', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 2200);
    addTearDown(tester.view.reset);
    final (server, me) = (await tester.runAsync(_world))!;
    final d = net.MemoryBackend(server, 'd');
    final pd = (await tester.runAsync(d.signIn))!;
    await open(tester, 'tr', (st) => FriendsScreen(lang: 'tr', app: st));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(Online.instance.profile!.code), findsOneWidget);
    expect(find.byKey(const ValueKey('watch-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('watch-b')), findsNothing);
    expect(find.byKey(const ValueKey('async-b')), findsOneWidget);
    expect(find.text('KötüNiyetli'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('friend-code-field')), 'https://x.web.app/f/${pd.code.toLowerCase()}');
    await tester.tap(find.byKey(const ValueKey('friend-add')));
    await tester.pump(const Duration(milliseconds: 300));
    expect((await me.friends()).map((f) => f.uid), contains('d'));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('şikâyet: neden seçilir, gönderilir ve engellenir', (tester) async {
    final (server, me) = (await tester.runAsync(_world))!;
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) {
      ctx = c;
      return const Scaffold();
    })));
    final f = showReportSheet(ctx, 'ar', 'b', 'ŞanslıKurt17', matchId: 'm9', chatContext: 'satır');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reason-cheat')));
    await tester.tap(find.byKey(const ValueKey('report-send')));
    await tester.pumpAndSettle();
    expect(await f, isTrue);
    expect(server.reports.single['reason'], 'cheat');
    expect(server.reports.single['text'], 'satır');
    expect(me.me!.blocked, contains('b'));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('bulut çakışması: iki taraf gösterilir, buluttaki seçilince indirilir', (tester) async {
    final (_, me) = (await tester.runAsync(_world))!;
    var imported = <String, String>{};
    Online.instance.importAll = (b) async => imported = b;
    await tester.runAsync(() async {
      await me.saveCloud(summarize({'oyun-tavla': '{"completedLevels": 40}'}, device: 'iPad', at: 1), {'oyun-tavla': '{"completedLevels": 40}'}, expectRev: 0);
      await SocialPrefs.write('cloud.rev', '0');
      await SocialPrefs.write('cloud.hash', 'eski');
    });
    CloudMeta? seenLocal, seenCloud;
    final r = await tester.runAsync(() => CloudSync.sync(ask: (l, c) async {
          seenLocal = l;
          seenCloud = c;
          return true;
        }));
    expect(r, CloudDecision.download);
    expect(seenLocal!.levels, 12);
    expect(seenCloud!.levels, 40);
    expect(imported['oyun-tavla'], contains('40'));
    // Pencere: iki taraf, önerilen işaretli; seçim döner.
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) {
      ctx = c;
      return const Scaffold();
    })));
    final pick = askCloudConflict(ctx, 'tr', seenLocal!, seenCloud!);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cloud-conflict')), findsOneWidget);
    expect(find.text('Önerilen'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pick-cloud')));
    await tester.pumpAndSettle();
    expect(await pick, isTrue);
    expect(await tester.runAsync(() => SocialPrefs.read('cloud.rev')), '1');
  });

  testWidgets('onay ekranı: kabul sürüm ve tarihle saklanır; çocukta ebeveyn kapısı', (tester) async {
    SocialPrefs.backend = kv.MemoryBackend();
    var done = false;
    await tester.pumpWidget(MaterialApp(home: LegalScreen(lang: 'tr', onAccept: () async => done = true)));
    await tester.pump();
    expect(await tester.runAsync(LegalConsent.needed), isTrue);
    await tester.tap(find.byKey(const ValueKey('legal-terms')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('terms-page')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('legal-accept')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
    expect(done, isTrue);
    expect(await tester.runAsync(LegalConsent.needed), isFalse);
    expect((await tester.runAsync(LegalConsent.read))!.$1, kLegalVersion);

    SocialPrefs.backend = kv.MemoryBackend();
    var kidDone = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(home: LegalScreen(key: UniqueKey(), lang: 'tr', kids: true, onAccept: () async => kidDone = true)));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('legal-accept')));
    await tester.pumpAndSettle();
    expect(kidDone, isFalse, reason: 'ebeveyn kapısı geçilmeden kabul edilmez');
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('giriş önerisi bir kez; giriş türleri: iOS\'ta Google varsa Apple da var, Huawei\'de Google yok', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 2000);
    addTearDown(tester.view.reset);
    // Play derlemesi (STORE boş / google): Google en üstte, sonra e-posta.
    expect(visibleLinkKinds(platform: TargetPlatform.android).toList(), [LinkKind.google, LinkKind.email]);
    expect(visibleLinkKinds(platform: TargetPlatform.android, store: 'google').toList(), [LinkKind.google, LinkKind.email]);
    expect(visibleLinkKinds(platform: TargetPlatform.iOS, store: 'apple').toList(), [LinkKind.google, LinkKind.apple, LinkKind.email]);
    expect(visibleLinkKinds(platform: TargetPlatform.macOS), {LinkKind.apple, LinkKind.email});
    expect(visibleLinkKinds(platform: TargetPlatform.windows), {LinkKind.email});
    expect(visibleLinkKinds(platform: TargetPlatform.android, store: 'huawei'), {LinkKind.email});
    expect(visibleLinkKinds(platform: TargetPlatform.android, store: 'amazon'), {LinkKind.email});
    expect(visibleLinkKinds(platform: TargetPlatform.android, store: 'huawei', storeSignIn: true), {LinkKind.huawei, LinkKind.email});
    expect(visibleLinkKinds(platform: TargetPlatform.android, storeSignIn: true), {LinkKind.google, LinkKind.email});
    SocialPrefs.backend = kv.MemoryBackend();
    await tester.runAsync(_world);
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) {
      ctx = c;
      return const Scaffold();
    })));
    final f = maybeOfferSignIn(ctx, 'tr');
    for (var i = 0; i < 20 && find.byKey(const ValueKey('signin-offer')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('signin-offer')), findsOneWidget);
    expect(find.byKey(const ValueKey('signin-email')), findsOneWidget);
    // Logolu Google düğmesi en üstte.
    expect(find.byKey(const ValueKey('signin-google')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('signin-google')), matching: find.byType(GoogleGLogo)), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const ValueKey('signin-google'))).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('signin-email'))).dy));
    expect(find.text('Google ile devam et'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('signin-email')), matching: find.byIcon(Icons.mail_outline_rounded)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('signin-later')));
    await tester.pumpAndSettle();
    await f;
    await tester.runAsync(() => maybeOfferSignIn(ctx, 'tr'));
    await tester.pump();
    expect(find.byKey(const ValueKey('signin-offer')), findsNothing);
    // Çocuk modunda hiç açılmaz.
    SocialPrefs.backend = kv.MemoryBackend();
    await tester.runAsync(() => maybeOfferSignIn(ctx, 'tr', kids: true));
    await tester.pump();
    expect(find.byKey(const ValueKey('signin-offer')), findsNothing);
  });

  test('bağlantı yakalama: davet yolu kuyruğa girer, diğer yollar dokunulmaz', () {
    DeepLinks.reset();
    expect(DeepLinks.onGenerateRoute(const RouteSettings(name: '/ayarlar')), isNull);
    expect(DeepLinks.onGenerateRoute(const RouteSettings(name: '/m/oyun-tavla/ABC234')), isNotNull);
    expect(DeepLinks.pending.single, const InviteLink(LinkTarget.table, 'oyun-tavla', 'ABC234'));
    DeepLinks.reset();
  });

  // Görüntüler (SHOTS_DIR): telefon ve tablet; Türkçe, Arapça (RTL), Japonca (CJK).
  const sizes = {'telefon': Size(393, 852), 'tablet': Size(1280, 800)};
  for (final lang in ['tr', 'ar', 'ja']) {
    for (final sz in sizes.entries) {
      testWidgets('sosyal ekran görüntüleri: $lang ${sz.key}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = sz.value;
        addTearDown(tester.view.reset);
        final tag = '${lang}_${sz.key}';
        var i = 0;
        for (final e in screens.entries) {
          SocialPrefs.backend = kv.MemoryBackend();
          // Gerçek zamana geçilmez (runAsync): ses eklentisi olmayan test
          // ortamında oynatıcıların olay kanalı hataları yüzeye çıkmasın.
          await _world();
          await open(tester, lang, e.value);
          await tester.pump(const Duration(milliseconds: 300));
          await _shot(tester, '${tag}_${++i}_${e.key}');
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      });
    }
  }
}
