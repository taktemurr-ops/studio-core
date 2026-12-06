// Oyun içi pencereler (devam et, ipucu, duraklat, nasıl oynanır, çıkış
// onayı, sonuç sayfası) ve merkez onay pencereleri yeni tasarım dilinde:
// her oyun merkezinde hatasız ve taşmadan açılır, küçük ekranda kaydırılır;
// çocuk merkezinde reklam düğmesi yoktur; yetersiz altında düğme devre dışı
// ve nedeni yazılıdır. Yeni kabuk kapanınca eski görünüme dönülür.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/app/approved_hub.dart';
import 'package:studio_core/app/game_api.dart';
import 'package:studio_core/app/hub.dart';
import 'package:studio_core/app/screens/play.dart' show playDebugDialog;
import 'package:studio_core/app/services/ads.dart';
import 'package:studio_core/app/services/audio.dart';
import 'package:studio_core/app/services/prefs_backend.dart';
import 'package:studio_core/app/services/purchases.dart';
import 'package:studio_core/core/telemetry.dart';
import 'package:studio_core/redesign/rd_design.dart';
import 'package:studio_core/redesign/rd_dialogs.dart';

import 'layout_check.dart';
import 'sample_rules.dart';

/// Ekran görüntüleri shots/rd_dialogs/ altına yazılsın mı (yerel inceleme).
const _shots = true;

class _AdsOn extends NoAdsService {
  @override
  bool get available => true;
}

GameConfig _game(String id, String tr, Color c) => GameConfig(
      gameId: id,
      title: [tr, tr],
      tagline: const ['Kısa açıklama', 'Short tagline'],
      seedColor: c,
      icon: Icons.extension,
      rules: BlockRules(),
      buildPlay: (_) => const SizedBox(),
      tutorial: const [
        TutorialStep(Icons.touch_app_rounded, ['Şeritlere dokunarak ilerle', 'Tap to move forward']),
        TutorialStep(Icons.directions_car_rounded, ['Arabalara çarpma', 'Avoid the cars']),
      ],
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
      ],
      sections: const [
        HubSection(title: ['Doğa', 'Nature'], ids: ['oyun-a', 'oyun-d']),
        HubSection(title: ['Kasaba', 'Town'], ids: ['oyun-b', 'oyun-c']),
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
    ads: _AdsOn(),
    purchases: NoPurchaseService(),
    audio: AudioService(),
  );
  await s.loadShared();
  return s;
}

const _gameHubs = [
  'merkez-blok-oyunlari', 'merkez-kart-oyunlari', 'merkez-masa-oyunlari', 'merkez-bulmaca-oyunlari',
  'merkez-eslestirme-oyunlari', 'merkez-arcade-klasikleri', 'merkez-kelime-oyunlari', 'merkez-zihin-antrenmani',
  'merkez-bilgi-yarismasi', 'merkez-muzik-ve-ritim', 'merkez-parti-ve-aile', 'merkez-ozgun-oyunlar',
  'merkez-bosta-ve-simulasyon', 'merkez-strateji-ve-roguelike', 'merkez-egitici-ve-cocuk',
];

void _noError(WidgetTester tester, String what) {
  final e = tester.takeException();
  if (e is MissingPluginException) return;
  expect(e, isNull, reason: what);
}

final _key = GlobalKey();

Future<void> _settle(WidgetTester tester, [int ms = 150]) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  if (!_shots) return;
  await tester.runAsync(() async {
    final b = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 0.8);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final f = File('shots/rd_dialogs/$name.png');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// Açık pencereleri/alt sayfaları kapatır (oyun ekranı kalır).
void _closePopups(WidgetTester tester) {
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
  nav.popUntil((r) => r is! PopupRoute);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (_shots) await loadRealFonts();
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  tearDownAll(() {
    final dir = Directory('shots/rd_dialogs');
    if (!dir.existsSync()) return;
    for (final f in dir.listSync().whereType<File>()) {
      if (!const ['arcade', 'egitici', 'kart-', 'bulmaca', 'zihin'].any((k) => f.path.contains(k))) continue;
      // ignore: avoid_print
      print('RDSHOT ${f.uri.pathSegments.last} ${base64Encode(f.readAsBytesSync())}');
    }
  });

  for (final id in _gameHubs) {
    testWidgets('oyun içi pencereler yeni tasarımda ($id)', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final services = (await tester.runAsync(_services))!;
      final kids = rdDesignFor(id)!.kids;
      await tester.pumpWidget(RepaintBoundary(
        key: _key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ApprovedHubShell(hub: _hub(id), style: const ApprovedHubStyle(), services: services, lang: 'tr'),
        ),
      ));
      await _settle(tester, 100);
      tester.takeException();
      expect(RdDialogs.current?.hubId, id);
      final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
      final short = id.replaceFirst('merkez-', '');
      for (final small in [false, true]) {
        if (small) {
          // Küçük telefon (320×568): içerik kaydırılır, hiçbir şey taşmaz.
          tester.view.physicalSize = const Size(640, 1136);
          tester.view.devicePixelRatio = 2;
        }
        await tester.runAsync(() => rdDebugOpen(ctx, 'play'));
        await _settle(tester, 300);
        tester.takeException();
        for (final dl in const ['continue', 'hint', 'pause', 'tutorial', 'leave', 'result_lose', 'result_win']) {
          _closePopups(tester);
          await _settle(tester, 50);
          unawaited(playDebugDialog(dl));
          await _settle(tester);
          _noError(tester, '$id $dl${small ? ' (küçük)' : ''}');
          switch (dl) {
            case 'continue':
              expect(find.byKey(const ValueKey('rd-continue-dialog')), findsOneWidget);
              expect(find.byType(AlertDialog), findsNothing);
              // Çocuk merkezinde reklam düğmesi yok.
              expect(find.byKey(const ValueKey('rd-continue-ad')), kids ? findsNothing : findsOneWidget);
              expect(find.byKey(const ValueKey('rd-continue-coins')), findsOneWidget);
              expect(find.byKey(const ValueKey('rd-continue-quit')), findsOneWidget);
              // Altın bakiyesi hapta; 200'den azsa düğme devre dışı ve nedeni yazılı.
              final pill = find.textContaining(RegExp(r'^Altın: \d+$'));
              expect(pill, findsOneWidget);
              final coins = int.parse((tester.widget<Text>(pill).data ?? '').split(': ').last);
              expect(find.text('Yeterli altının yok ($coins/200)'), coins < 200 ? findsOneWidget : findsNothing);
              break;
            case 'hint':
              expect(find.byKey(const ValueKey('rd-hint-dialog')), findsOneWidget);
              break;
            case 'pause':
              expect(find.byKey(const ValueKey('rd-pause-dialog')), findsOneWidget);
              break;
            case 'tutorial':
              expect(find.byKey(const ValueKey('rd-tutorial-dialog')), findsOneWidget);
              break;
            case 'leave':
              expect(find.byKey(const ValueKey('leave-match-dialog')), findsOneWidget);
              expect(find.byKey(const ValueKey('leave-match-yes')), findsOneWidget);
              break;
          }
          await _shot(tester, '${short}_${small ? 'kucuk_' : ''}$dl');
        }
        _closePopups(tester);
        await rdDebugOpen(ctx, 'home');
        await _settle(tester, 50);
      }
      // Merkez onay pencereleri (oyuncu adı, verileri sil).
      final d = rdDesignFor(id)!;
      unawaited(rdAskText(ctx, design: d, lang: 'tr', title: 'Adını düzenle', initial: 'Oyuncu', ok: 'Tamam', cancel: 'İptal'));
      await _settle(tester);
      _noError(tester, '$id ad');
      expect(find.byKey(const ValueKey('rd-text-dialog')), findsOneWidget);
      await _shot(tester, '${short}_kucuk_ad');
      _closePopups(tester);
      await _settle(tester, 50);
      unawaited(rdConfirm(ctx,
          design: d,
          lang: 'tr',
          icon: Icons.delete_forever_rounded,
          color: const Color(0xFFE0533D),
          title: 'Tüm verilerimi sil',
          message: 'Tüm ilerlemen kalıcı olarak silinecek. Emin misin?',
          yes: 'Sil',
          no: 'İptal',
          danger: true));
      await _settle(tester);
      _noError(tester, '$id sil');
      await _shot(tester, '${short}_kucuk_sil');
      _closePopups(tester);
      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 50);
      // Kabuk kapandı: eski görünüme dönülür.
      expect(RdDialogs.current, isNull);
    });
  }
}
