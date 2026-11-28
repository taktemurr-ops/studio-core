// Çevrimiçi ekranların görüntüleri (lobi, bekleme odası, masa + bağlantı
// şeridi, çıkış onayı, sonuç + rövanş) telefon/tablet × tr/ar. Yalnız
// SHOTS_DIR verilince PNG yazar (görüntü iş akışı); yoksa ekranları açıp
// hata olmadığını denetler.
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
import 'package:studio_core/core/level_plan.dart';
import 'package:studio_core/core/telemetry.dart';
import 'package:studio_core/online/online.dart' as net;
import 'package:studio_core/online/online_service.dart';
import 'package:studio_core/online/online_ui.dart';

import 'layout_check.dart';
import 'sample_rules.dart';

const _out = String.fromEnvironment('SHOTS_DIR');
final _shotsDir = _out.isNotEmpty ? _out : (Platform.environment['SHOTS_DIR'] ?? '');

const _hubStyle = ApprovedHubStyle(
  background: [Color(0xFF6E1A2A), Color(0xFF4A1020), Color(0xFF2A0812)],
  accent: Color(0xFFFFB347),
  card: Color(0xFF8A2238),
  play: Color(0xFFFF8A1F),
);

/// Oyun alanı: [finishAfterMs] verilirse o süre sonra eli bitirir (sonuç ekranı).
class _Board extends StatefulWidget {
  final PlayContext ctx;
  final int finishAfterMs;
  const _Board(this.ctx, this.finishAfterMs);
  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  @override
  void initState() {
    super.initState();
    if (widget.finishAfterMs > 0) {
      Future<void>.delayed(Duration(milliseconds: widget.finishAfterMs), () {
        if (mounted) widget.ctx.finish(RoundResult(won: true, score: 300, stars: 2, seconds: 95));
      });
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFF1D6B45),
        alignment: Alignment.center,
        child: Text('${widget.ctx.seatName(0)} · ${widget.ctx.seatName(1)} · ${widget.ctx.seatName(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 18)),
      );
}

int _finishAfter = 0;

GameConfig _game() => GameConfig(
      gameId: 'oyun-blok',
      title: const ['Okey Masası', 'Okey Table'],
      tagline: const ['Kısa açıklama', 'Short tagline'],
      seedColor: Colors.teal,
      icon: Icons.extension,
      rules: BlockRules(),
      buildPlay: (ctx) => _Board(ctx, _finishAfter),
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

final _key = GlobalKey();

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
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  const sizes = {'telefon': Size(393, 852), 'tablet': Size(1280, 800)};
  for (final lang in ['tr', 'ar']) {
    for (final sz in sizes.entries) {
      testWidgets('çevrimiçi ekran görüntüleri: $lang ${sz.key}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = sz.value;
        addTearDown(tester.view.reset);
        final tag = '${lang}_${sz.key}';
        Future<(AppState, net.MemoryServer, net.MemoryBackend, net.MemoryBackend, net.MemoryBackend)> setup() async {
          final s = (await tester.runAsync(_services))!;
          final st = (await tester.runAsync(() => s.stateFor(_game())))!;
          st.startup = null;
          st.save.ageGateDone = true;
          st.save.adConsent = 'denied';
          st.save.language = lang;
          final server = net.MemoryServer();
          final me = net.MemoryBackend(server, 'ben'), g1 = net.MemoryBackend(server, 'g1'), g2 = net.MemoryBackend(server, 'g2');
          await tester.runAsync(() async {
            Online.instance.useBackend(me);
            final p = await me.signIn();
            p
              ..name = 'MaviTilki42'
              ..terms = 99
              ..age16 = true;
            Online.instance.profile = p;
            (await g1.signIn()).name = 'نسر ذهبي';
            (await g2.signIn()).name = 'ŞanslıKurt17';
          });
          return (st, server, me, g1, g2);
        }

        Future<void> open(AppState st, Widget Function() screen) async {
          await tester.pumpWidget(RepaintBoundary(
            key: _key,
            child: ProviderScope(
              overrides: [appStateProvider.overrideWith((ref) => st)],
              child: fresh(StudioLookScope(look: _hubStyle.look, child: GameApp(state: st))),
            ),
          ));
          await tester.pump(const Duration(milliseconds: 200));
          final home = find.byType(HomeScreen);
          expect(home, findsOneWidget);
          Navigator.of(tester.element(home), rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => screen()));
          await tester.pump(const Duration(milliseconds: 500));
        }

        // 1) Lobi: açık masalar listesiyle.
        {
          final (st, _, me, g1, g2) = await setup();
          await tester.runAsync(() async {
            await g1.createMatch('oyun-blok', 4, private: false, version: net.onlineKey(1));
            await g2.createMatch('oyun-blok', 4, private: false, version: net.onlineKey(1));
          });
          await open(st, () => OnlineLobby(app: st));
          await _shot(tester, '${tag}_1_lobi');
        }
        // 2) Bekleme odası: 2/4 koltuk, Arapça ad.
        {
          final (st, _, me, g1, _) = await setup();
          final m = (await tester.runAsync(() async {
            final t = await me.createMatch('oyun-blok', 4, version: net.onlineKey(1));
            await g1.joinByCode(t.code, version: net.onlineKey(1));
            return t;
          }))!;
          await open(st, () => WaitingRoom(app: st, match: m));
          await _shot(tester, '${tag}_2_bekleme');
        }
        // 3) Masa: bir oyuncunun bağlantısı koptu (şerit), sohbet balonu; 4) çıkış onayı.
        {
          final (st, server, me, g1, g2) = await setup();
          var now = 1700000000000;
          server.clock = () => now;
          final m = (await tester.runAsync(() async {
            final t = await me.createMatch('oyun-blok', 3, version: net.onlineKey(1));
            await g1.joinByCode(t.code, version: net.onlineKey(1));
            final mg2 = await g2.joinByCode(t.code, version: net.onlineKey(1));
            await mg2!.say(const net.TableEvent(2, 'p', 'chat_gg'));
            return t;
          }))!;
          server.goOffline('g1');
          now += 60000;
          final spec = st.session.planner.run(GameModeId.online, m.seed, difficulty: 4);
          await open(st, () => OnlineTable(app: st, match: m, spec: spec));
          await tester.pump(const Duration(seconds: 2));
          await _shot(tester, '${tag}_3_masa_kopma');
          final pause = find.byIcon(Icons.pause_rounded);
          await tester.tap(pause.first);
          for (var i = 0; i < 10; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          await _shot(tester, '${tag}_3b_duraklat');
          final quit = find.byIcon(Icons.exit_to_app_rounded);
          if (quit.evaluate().isNotEmpty) {
            await tester.tap(quit.last);
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
          await _shot(tester, '${tag}_4_cikis_onayi');
          expect(find.byKey(const ValueKey('leave-match-dialog')), findsOneWidget);
          await tester.tap(find.text(st.t('cancel')).last);
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
        }
        // 5) Sonuç ekranı: Rövanş ve rakibin rövanş daveti.
        {
          final (st, _, me, g1, _) = await setup();
          final (m, mg1) = (await tester.runAsync(() async {
            final t = await me.createMatch('oyun-blok', 2, version: net.onlineKey(1));
            final j = await g1.joinByCode(t.code, version: net.onlineKey(1));
            return (t, j!);
          }))!;
          _finishAfter = 300;
          final spec = st.session.planner.run(GameModeId.online, m.seed, difficulty: 4);
          await open(st, () => OnlineTable(app: st, match: m, spec: spec));
          await tester.pump(const Duration(seconds: 1));
          await tester.runAsync(() async {
            await mg1.finish(0);
            final n = await g1.createMatch('oyun-blok', 2, version: net.onlineKey(1));
            await mg1.offerRematch(n.id);
          });
          await tester.pump(const Duration(seconds: 2));
          expect(find.byKey(const ValueKey('rematch')), findsOneWidget);
          await _shot(tester, '${tag}_5_sonuc_rovans');
          _finishAfter = 0;
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 5));
        }
        // Ses eklentisinin olay kanalı testte yok (MissingPluginException): yok sayılır.
        tester.takeException();
      });
    }
  }
}
