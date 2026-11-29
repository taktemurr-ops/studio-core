// Oyuncu deneyimi ekranları (EK6 madde 8–17): bütün ekran boyutlarında,
// büyük yazıda, sağdan sola ve CJK dilde taşmadan açılır; temel etkileşimler
// kayda geçer. SHOTS_DIR verilirse telefon/tablet görüntüleri PNG yazılır.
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
import 'package:studio_core/core/game_rules.dart';
import 'package:studio_core/core/telemetry.dart';
import 'package:studio_core/experience/house_rules.dart';
import 'package:studio_core/experience/moment.dart';
import 'package:studio_core/experience/prefs.dart';
import 'package:studio_core/experience/puzzle_editor.dart';
import 'package:studio_core/experience/season.dart';
import 'package:studio_core/experience/xp_screens.dart';

import 'layout_check.dart';
import 'sample_rules.dart';

final issues = LayoutIssues();
const _out = String.fromEnvironment('SHOTS_DIR');
final _shotsDir = _out.isNotEmpty ? _out : (Platform.environment['SHOTS_DIR'] ?? '');
final _key = GlobalKey();

const _hubStyle = ApprovedHubStyle(
  background: [Color(0xFF1A3A6E), Color(0xFF10204A), Color(0xFF08122A)],
  accent: Color(0xFFFFB347),
  card: Color(0xFF22508A),
  play: Color(0xFFFF8A1F),
);

GameConfig _game() => GameConfig(
      gameId: 'oyun-konken',
      title: const ['Konken', 'Konken'],
      tagline: const ['Kart oyunu', 'Card game'],
      seedColor: Colors.teal,
      icon: Icons.style,
      rules: BlockRules(),
      buildPlay: (_) => const SizedBox(),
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
    audio: AudioService(),
  );
  await s.loadShared();
  return s;
}

MatchRecorder _sampleRecorder() {
  final r = MatchRecorder(scale: 10);
  const labels = ['Kupa 7', 'Karo 3', 'Maça 2', 'Sinek 4', 'Kupa Papaz', 'Maça As'];
  for (var i = 0; i < 12; i++) {
    r.record(MoveRecord(
      seat: i % 3,
      move: 'm$i',
      label: labels[i % labels.length],
      played: i % 3 == 0 ? (i == 3 ? 0 : 8) : null,
      best: i % 3 == 0 ? 10 : null,
      bestLabel: i % 3 == 0 ? 'Maça As' : null,
      tip: i == 3 ? 'Kozları sona sakla; rakip maçada kesiyor.' : null,
    ));
  }
  r.boardAt = (c, step) => Container(
        color: const Color(0xFF1D6B45),
        alignment: Alignment.center,
        child: Text('$step', style: const TextStyle(fontSize: 40, color: Colors.white)),
      );
  return r;
}

Future<void> _shot(WidgetTester t, String name) async {
  if (_shotsDir.isEmpty) return;
  await t.pump(const Duration(milliseconds: 200));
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
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });
  tearDownAll(() => issues.printSummary('experience'));

  final now = DateTime.utc(2026, 12, 24, 12);
  final screens = <String, Widget Function(AppState st)>{
    'oyun_ayarlari': (st) => GameSettingsScreen(app: st),
    'erisilebilirlik': (st) => A11ySettingsScreen(app: st),
    'sezon_yolu': (st) => SeasonPassScreen(app: st, now: now),
    'analiz': (st) => ReplayScreen(app: st, recorder: _sampleRecorder()),
    'bulmaca_yap': (st) => PuzzleEditorScreen(lang: st.strings.lang),
    'etkinlik_ve_skor': (st) => Scaffold(
          body: ListView(children: [
            LiveEventBanner(app: st, now: now, onPlay: (_) {}),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ScoreCard(app: st, result: const RoundResult(won: true, score: 1250, stars: 3)),
            ),
          ]),
        ),
  };

  Future<AppState> state(WidgetTester tester) async {
    final s = (await tester.runAsync(_services))!;
    final st = (await tester.runAsync(() => s.stateFor(_game())))!;
    st.startup = null;
    st.save.ageGateDone = true;
    st.save.adConsent = 'denied';
    return st;
  }

  Future<void> open(WidgetTester tester, AppState st, Widget Function(AppState) b, String lang) async {
    st.save.language = lang;
    await tester.pumpWidget(RepaintBoundary(
      key: _key,
      child: ProviderScope(
        overrides: [appStateProvider.overrideWith((ref) => st)],
        child: fresh(StudioLookScope(look: _hubStyle.look, child: GameApp(state: st))),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    final home = find.byType(HomeScreen);
    if (home.evaluate().isEmpty) return;
    Navigator.of(tester.element(home), rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => b(st)));
  }

  for (final e in screens.entries) {
    testWidgets('deneyim ekranı tüm boyutlarda: ${e.key}', (tester) async {
      final st = await state(tester);
      StudioPass.addXp(st.save, StudioPass.xpPerTier * 3 + 40, now);
      await sweep(tester, issues, e.key, skip: (s) => s.width > s.height && s.shortestSide < 600,
          langScales: const [('tr', 1.0), ('tr', 1.3), ('ar', 1.3), ('ja', 1.0)], (lang) => open(tester, st, e.value, lang));
      expect(issues.items.where((i) => i.startsWith('SORUN|${e.key}|')).toList(), isEmpty);
    });
  }

  testWidgets('görüntüler: telefon ve tablet, tr / ar / ja', (tester) async {
    // Görüntü alınırken gerçek zamanlı bekleme ses eklentisinin olay
    // kanallarını açar; test ortamında eklenti yok, bu hata yok sayılır.
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exception is MissingPluginException) return;
      prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    final st = await state(tester);
    StudioPass.addXp(st.save, StudioPass.xpPerTier * 3 + 40, now);
    for (final (sz, size) in const [('telefon', Size(393, 852)), ('tablet', Size(1280, 800))]) {
      for (final lang in const ['tr', 'ar', 'ja']) {
        for (final e in screens.entries) {
          setScreen(tester, size);
          await open(tester, st, e.value, lang);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          await _shot(tester, '${e.key}_${sz}_$lang');
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    tester.view.reset();
    FlutterError.onError = prev;
  });

  testWidgets('oyun ayarları: hız, rahat mod ve ev kuralı kaydedilir', (tester) async {
    final st = await state(tester);
    setScreen(tester, const Size(393, 852));
    await open(tester, st, (s) => GameSettingsScreen(app: s), 'tr');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('speed_fast')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('relaxed')));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('4'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(PlayPrefs.of(st.save).speed, GameSpeed.fast);
    expect(PlayPrefs.of(st.save).relaxed, isTrue);
    expect(HouseRules.read(st.save, 'oyun-konken', st.config.ruleOptions)['jokers'], 4);
    await tester.pumpWidget(const SizedBox());
    tester.view.reset();
  });

  testWidgets('sezon yolu: açılan kademe alınır ve koleksiyona girer', (tester) async {
    final st = await state(tester);
    StudioPass.addXp(st.save, StudioPass.xpPerTier, now);
    setScreen(tester, const Size(393, 852));
    await open(tester, st, (s) => SeasonPassScreen(app: s, now: now), 'tr');
    await tester.pumpAndSettle();
    final t1 = StudioPass.table(StudioPass.seasonAt(now)).first;
    await tester.tap(find.byKey(ValueKey('claim_${t1.free.id}')));
    await tester.pump();
    expect(st.save.collection, contains(t1.free.id));
    expect(find.byKey(ValueKey('claim_${t1.premium.id}')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    tester.view.reset();
  });

  testWidgets('bulmaca yap: nonogram çiz, denetle, kod çıkar', (tester) async {
    final st = await state(tester);
    setScreen(tester, const Size(800, 1280));
    await open(tester, st, (s) => PuzzleEditorScreen(lang: 'tr', kinds: const [EditorKind.nonogram]), 'tr');
    await tester.pumpAndSettle();
    await tester.tap(find.text('5×5'));
    await tester.pump();
    // Artı işareti.
    final cells = find.descendant(of: find.byType(GridView), matching: find.byType(GestureDetector));
    for (var i = 0; i < 25; i++) {
      if (i ~/ 5 == 2 || i % 5 == 2) await tester.tap(cells.at(i));
    }
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('check')));
    await tester.tap(find.byKey(const ValueKey('check')));
    await tester.pump();
    expect(find.byKey(const ValueKey('code_out')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    tester.view.reset();
  });

  testWidgets('anı kaydı oyun alanını yakalar ve GIF üretir', (tester) async {
    final rec = MomentRecorder(fps: 50);
    await tester.pumpWidget(MaterialApp(
      home: MomentCapture(recorder: rec, enabled: false, child: Container(color: Colors.red, width: 300, height: 300)),
    ));
    await tester.runAsync(() => rec.capture());
    expect(rec.frameCount, 1);
    final gif = rec.gif()!;
    expect(String.fromCharCodes(gif.sublist(0, 6)), 'GIF89a');
    await tester.pumpWidget(const SizedBox());
    expect(rec.running, isFalse);
  });
}
