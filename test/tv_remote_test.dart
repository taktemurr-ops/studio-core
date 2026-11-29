// Telefon kumanda (ikinci ekran): gerçek yerel soketlerle (127.0.0.1)
// televizyon sunucusu + telefon istemcisi; kod/anahtar eşleme, yanlış kodda
// kod yenileme, telefon sınırı, tarayıcı sayfası, keşif yayını; tv.dart
// katmanına gelen tuşlar (imleç, odak gezintisi, geri) ve ekranlar.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/app/tv.dart';
import 'package:studio_core/app/tv_remote.dart';

import 'layout_check.dart';

const _out = String.fromEnvironment('SHOTS_DIR');
final _shotsDir = _out.isNotEmpty ? _out : (Platform.environment['SHOTS_DIR'] ?? '');
final _key = GlobalKey();
final issues = LayoutIssues();

Future<void> until(bool Function() ok, {int ms = 3000}) async {
  final sw = Stopwatch()..start();
  while (!ok()) {
    if (sw.elapsedMilliseconds > ms) fail('zaman aşımı');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

Future<TvRemoteServer> _server(List<(TvKey, bool)> got, {String name = 'Salon TV'}) => TvRemoteServer.start(
      name: name,
      port: 0,
      announce: false,
      address: InternetAddress.loopbackIPv4,
      onKey: (k, r) => got.add((k, r)),
    );

Future<(int, String, HttpHeaders)> _get(int port, String path, {String method = 'GET'}) async {
  final c = HttpClient();
  try {
    final req = await c.openUrl(method, Uri.parse('http://127.0.0.1:$port$path'));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    return (res.statusCode, body, res.headers);
  } finally {
    c.close(force: true);
  }
}

/// Sahte bağlantı (ekran testleri).
class _FakeLink implements TvRemoteLink {
  @override
  final String host = '192.168.1.20';
  @override
  final int port = kTvRemoteHttpPort;
  @override
  final String name;
  @override
  final String token = 'ab';
  @override
  final ValueNotifier<bool> connected = ValueNotifier<bool>(true);
  final sent = <(TvKey, bool)>[];
  _FakeLink(this.name);
  @override
  void send(TvKey k, {bool repeat = false}) => sent.add((k, repeat));
  @override
  Future<void> close() async => connected.value = false;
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

final _theme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8A1F), brightness: Brightness.dark),
  useMaterial3: true,
  fontFamily: 'Roboto',
  fontFamilyFallback: const ['Noto Naskh Arabic', 'Noto Sans CJK', 'Noto Color Emoji'],
);

Widget _app(Widget home, String lang, {bool tv = false}) => RepaintBoundary(
      key: _key,
      child: fresh(MaterialApp(
        theme: _theme,
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        builder: (c, child) => Directionality(
          textDirection: const {'ar', 'fa', 'he', 'ur'}.contains(lang) ? TextDirection.rtl : TextDirection.ltr,
          child: TvScope(enabled: tv, child: child!),
        ),
        home: home,
      )),
    );

void main() {
  tearDown(() {
    TvMode.debugIsTv = false;
    TvMode.gameDepth.value = 0;
  });

  group('protokol', () {
    test('tuş iletileri gidip gelir; geçersizler reddedilir', () {
      for (final k in TvKey.values) {
        expect(decodeRemoteKey(encodeRemoteKey(k)), (k, false), reason: k.name);
      }
      expect(decodeRemoteKey(encodeRemoteKey(TvKey.left, repeat: true)), (TvKey.left, true));
      // Tekrar yalnız yön tuşlarında anlamlı.
      expect(decodeRemoteKey('{"k":"back","r":1}'), (TvKey.back, false));
      expect(decodeRemoteKey('{"k":"jump"}'), isNull);
      expect(decodeRemoteKey('not json'), isNull);
      expect(decodeRemoteKey('[1,2]'), isNull);
      expect(decodeRemoteKey('{"k":"up","x":"${'a' * 80}"}'), isNull);
    });

    test('kod, anahtar, adres', () {
      final c = makePairCode();
      expect(RegExp(r'^\d{6}$').hasMatch(c), isTrue);
      expect(makePairToken().length, 32);
      expect(makePairToken() == makePairToken(), isFalse);
      expect(normalizeCode(' 123 456 '), '123456');
      expect(normalizeCode('12-34-56'), '123456');
      expect(normalizeCode('12345'), isNull);
      expect(normalizeCode('abcdef'), isNull);
      expect(sameSecret('abc', 'abc'), isTrue);
      expect(sameSecret('abc', 'abd'), isFalse);
      expect(sameSecret('abc', 'abcd'), isFalse);
      expect(parseTvAddress('192.168.1.5:40123'), ('192.168.1.5', 40123));
      expect(parseTvAddress(' 10.0.0.2 '), ('10.0.0.2', kTvRemoteHttpPort));
      expect(parseTvAddress('300.1.1.1'), isNull);
      expect(parseTvAddress('tv.local:1'), isNull);
      expect(remoteUrl('192.168.1.5', 47915, 'ab'), 'http://192.168.1.5:47915/?k=ab');
    });

    test('33 dil: her metnin 32 çevirisi var, boş yok, yer tutucu korunur', () {
      expect(kTvRemoteLangs.length, 32);
      for (final e in kTvRemoteTx.entries) {
        expect(e.value.length, 32, reason: e.key);
        for (final v in e.value) {
          expect(v.trim(), isNotEmpty, reason: e.key);
          if (e.key.contains('{0}')) expect(v.contains('{0}'), isTrue, reason: '${e.key}: $v');
        }
      }
      expect(tvTx('tr', 'TV remote'), 'TV kumandası');
      expect(tvTx('en', 'TV remote'), 'TV remote');
      expect(tvTx('iw', 'Connect'), tvTx('he', 'Connect'));
      expect(tvTx('de', 'Phones connected: {0}', 2), 'Verbundene Handys: 2');
    });

    test('yalnız televizyon merkezlerinde, mobil ya da TV', () {
      expect(tvRemoteAvailable('merkez-kart-oyunlari', tv: false, platform: TargetPlatform.android), isTrue);
      expect(tvRemoteAvailable('merkez-masa-oyunlari', tv: false, platform: TargetPlatform.iOS), isTrue);
      expect(tvRemoteAvailable('merkez-masa-oyunlari', tv: true, platform: TargetPlatform.android), isTrue);
      expect(tvRemoteAvailable('merkez-masa-oyunlari', tv: false, platform: TargetPlatform.windows), isFalse);
      expect(tvRemoteAvailable('merkez-arcade-klasikleri', tv: false, platform: TargetPlatform.android), isFalse);
      expect(tvRemoteAvailable('merkez-egitici-ve-cocuk', tv: true, platform: TargetPlatform.android), isFalse);
      for (final h in TvMode.tvHubs) {
        expect(tvRemoteAvailable(h, tv: false, platform: TargetPlatform.android), isTrue, reason: h);
      }
    });
  });

  group('gerçek soketler', () {
    // Widget test bağlaması HttpClient'ı sahteler (her istek 400 döner); bu
    // testler gerçek yerel soket kullanır.
    setUp(() => HttpOverrides.global = null);
    test('kodla eşleşir, tuşlar sırayla televizyona gelir', () async {
      final got = <(TvKey, bool)>[];
      final srv = await _server(got);
      try {
        expect(srv.phones.value, 0);
        final c = await TvRemoteClient.connect('127.0.0.1', srv.port, code: srv.code.value);
        expect(c.name, 'Salon TV');
        expect(c.token, srv.token);
        await until(() => srv.phones.value == 1);
        c.send(TvKey.right);
        c.send(TvKey.right, repeat: true);
        c.send(TvKey.okDown);
        c.send(TvKey.okUp);
        c.send(TvKey.back);
        c.send(TvKey.menu);
        await until(() => got.length == 6);
        expect(got, [
          (TvKey.right, false),
          (TvKey.right, true),
          (TvKey.okDown, false),
          (TvKey.okUp, false),
          (TvKey.back, false),
          (TvKey.menu, false),
        ]);
        await c.close();
        await until(() => srv.phones.value == 0);
        expect(c.connected.value, isFalse);
      } finally {
        await srv.close();
      }
    });

    test('yanlış kod reddedilir; 5 yanlıştan sonra kod yenilenir', () async {
      final srv = await _server([]);
      String other(String c) => c == '000000' ? '111111' : '000000';
      try {
        final first = srv.code.value;
        await expectLater(TvRemoteClient.connect('127.0.0.1', srv.port, code: other(first)),
            throwsA(isA<TvRemoteError>().having((e) => e.reason, 'reason', 'code')));
        expect(srv.code.value, first);
        for (var i = 1; i < kTvRemoteMaxTries; i++) {
          await expectLater(TvRemoteClient.connect('127.0.0.1', srv.port, code: other(first)), throwsA(isA<TvRemoteError>()));
        }
        // Kod yenilendi: eski kod artık geçmez (tahmin denemesi boşa çıkar).
        expect(srv.code.value, isNot(first));
        await expectLater(TvRemoteClient.connect('127.0.0.1', srv.port, code: first), throwsA(isA<TvRemoteError>()));
        // Yeni kod ve QR anahtarı çalışır.
        final c = await TvRemoteClient.connect('127.0.0.1', srv.port, code: srv.code.value);
        final k = await TvRemoteClient.connect('127.0.0.1', srv.port, token: srv.token);
        await until(() => srv.phones.value == 2);
        await c.close();
        await k.close();
      } finally {
        await srv.close();
      }
    });

    test('en çok 4 telefon; sunucu kapanınca telefon kopar', () async {
      final srv = await _server([]);
      final cs = <TvRemoteClient>[];
      try {
        for (var i = 0; i < kTvRemoteMaxPhones; i++) {
          cs.add(await TvRemoteClient.connect('127.0.0.1', srv.port, token: srv.token));
        }
        await until(() => srv.phones.value == kTvRemoteMaxPhones);
        await expectLater(TvRemoteClient.connect('127.0.0.1', srv.port, token: srv.token),
            throwsA(isA<TvRemoteError>().having((e) => e.reason, 'reason', 'full')));
      } finally {
        await srv.close();
      }
      await until(() => cs.every((c) => !c.connected.value));
    });

    test('ulaşılamayan televizyon', () async {
      final s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = s.port;
      await s.close();
      await expectLater(TvRemoteClient.connect('127.0.0.1', port, code: '123456', timeout: const Duration(seconds: 2)),
          throwsA(isA<TvRemoteError>().having((e) => e.reason, 'reason', 'unreachable')));
    });

    test('tarayıcı sayfası (QR): kendi içinde, adı kaçışlı, güvenlik başlıkları', () async {
      final srv = await _server([], name: 'Salon <TV>');
      try {
        final (code, body, h) = await _get(srv.port, '/?k=${srv.token}');
        expect(code, 200);
        expect(body, contains('Salon &lt;TV&gt;'));
        expect(body, isNot(contains('<TV>')));
        expect(body, contains("new WebSocket('ws://'+location.host+'/ws?'"));
        expect(body, isNot(contains('http://')), reason: 'dış kaynak yok');
        expect(h.value('content-security-policy'), contains("default-src 'none'"));
        expect(h.value('cache-control'), 'no-store');
        expect((await _get(srv.port, '/yok')).$1, 404);
        expect((await _get(srv.port, '/', method: 'POST')).$1, 405);
        // Anahtar doğru ama WebSocket isteği değil.
        expect((await _get(srv.port, '/ws?k=${srv.token}')).$1, 400);
        expect((await _get(srv.port, '/ws?k=yanlis')).$1, 403);
      } finally {
        await srv.close();
      }
    });

    test('sunucu varsayılan olarak tuşları TvRemoteBus\'a verir', () async {
      final srv = await TvRemoteServer.start(name: 'TV', port: 0, announce: false, address: InternetAddress.loopbackIPv4);
      final got = <(TvKey, bool)>[];
      final sub = TvRemoteBus.keys.listen(got.add);
      try {
        final c = await TvRemoteClient.connect('127.0.0.1', srv.port, code: srv.code.value);
        c.send(TvKey.up);
        await until(() => got.isNotEmpty);
        expect(got.single, (TvKey.up, false));
        await c.close();
      } finally {
        await sub.cancel();
        await srv.close();
      }
    });

    test('keşif: televizyonun yayını görülür (kod yayında yok)', () async {
      const port = 47998;
      final found = Completer<TvFound>();
      final sub = TvRemoteClient.discover(port: port).listen((l) {
        if (l.isNotEmpty && !found.isCompleted) found.complete(l.first);
      });
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final srv = await TvRemoteServer.start(name: 'Oturma Odası', port: 0, discoveryPort: port, onKey: (_, __) {});
      try {
        final t = await found.future.timeout(const Duration(seconds: 5));
        expect(t.name, 'Oturma Odası');
        expect(t.port, srv.port);
        final c = await TvRemoteClient.connect(t.host, t.port, code: srv.code.value);
        expect(c.name, 'Oturma Odası');
        await c.close();
      } on TimeoutException {
        // Bazı CI ağlarında yayın (broadcast) kapalıdır: elle adres girişi bunun için var.
        // ignore: avoid_print
        print('UDP yayını bu ortamda yok: keşif denetimi atlandı');
      } finally {
        await sub.cancel();
        await srv.close();
      }
    });
  });

  group('televizyon katmanı', () {
    testWidgets('oyun ekranında telefonun OK tuşu imleç konumuna dokunur, uzun basış sürükler', (tester) async {
      var taps = 0;
      final moves = <Offset>[];
      await tester.pumpWidget(MaterialApp(
        builder: (c, child) => TvScope(enabled: true, child: child!),
        home: Scaffold(
          body: Center(
            child: GestureDetector(
              onTap: () => taps++,
              onPanUpdate: (d) => moves.add(d.delta),
              child: const SizedBox(width: 300, height: 300, child: ColoredBox(color: Colors.red)),
            ),
          ),
        ),
      ));
      TvMode.gameDepth.value = 1;
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.ok);
      await tester.pumpAndSettle();
      expect(taps, 1);
      final layer = tester.state<TvCursorLayerState>(find.byType(TvCursorLayer));
      expect(layer.position, isNotNull);
      final start = layer.position!;
      TvRemoteBus.dispatch(TvKey.right);
      TvRemoteBus.dispatch(TvKey.right, repeat: true);
      await tester.pump();
      expect(layer.position!.dx, greaterThan(start.dx));
      // Kısa basış (aşağı + yukarı) dokunur.
      TvRemoteBus.dispatch(TvKey.okDown);
      await tester.pump(const Duration(milliseconds: 100));
      TvRemoteBus.dispatch(TvKey.okUp);
      await tester.pumpAndSettle();
      expect(taps, 2);
      // Uzun basış sürükler, yön tuşu taşır, ikinci basış bırakır.
      TvRemoteBus.dispatch(TvKey.okDown);
      await tester.pump(const Duration(milliseconds: 600));
      expect(layer.dragging, isTrue);
      TvRemoteBus.dispatch(TvKey.okUp);
      await tester.pump();
      expect(layer.dragging, isTrue);
      TvRemoteBus.dispatch(TvKey.down);
      TvRemoteBus.dispatch(TvKey.down);
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.okDown);
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.okUp);
      await tester.pumpAndSettle();
      expect(layer.dragging, isFalse);
      expect(moves, isNotEmpty);
      expect(taps, 2);
    });

    testWidgets('merkez ekranında telefon yön tuşları odakta gezer, OK seçer, Geri kapatır', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(MaterialApp(
        builder: (c, child) => TvScope(enabled: true, child: child!),
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      FilledButton(onPressed: () => pressed.add('a'), child: const Text('A')),
                      const SizedBox(height: 40),
                      FilledButton(onPressed: () => pressed.add('b'), child: const Text('B')),
                    ]),
                  ),
                )),
                child: const Text('Aç'),
              ),
            ),
          ),
        ),
      ));
      // İlk yön tuşu ilk öğeyi odaklar, OK açar.
      TvRemoteBus.dispatch(TvKey.down);
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.ok);
      await tester.pumpAndSettle();
      expect(find.text('A'), findsOneWidget);
      TvRemoteBus.dispatch(TvKey.down);
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.down);
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.okDown);
      TvRemoteBus.dispatch(TvKey.okUp);
      await tester.pumpAndSettle();
      expect(pressed, isNotEmpty);
      expect(pressed.last, 'b');
      TvRemoteBus.dispatch(TvKey.up);
      await tester.pump();
      TvRemoteBus.dispatch(TvKey.ok);
      await tester.pumpAndSettle();
      expect(pressed.last, 'a');
      // Geri: sayfa kapanır.
      TvRemoteBus.dispatch(TvKey.back);
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      expect(find.text('Aç'), findsOneWidget);
      // Menü tuşu imleci açar.
      final layer = tester.state<TvCursorLayerState>(find.byType(TvCursorLayer));
      TvRemoteBus.dispatch(TvKey.menu);
      await tester.pump();
      expect(layer.active, isTrue);
    });

    testWidgets('telefonda (TvScope kapalı) gelen tuşlar bir şey yapmaz', (tester) async {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        builder: (c, child) => TvScope(enabled: false, child: child!),
        home: Scaffold(body: Center(child: FilledButton(onPressed: () => taps++, child: const Text('x')))),
      ));
      TvRemoteBus.dispatch(TvKey.down);
      TvRemoteBus.dispatch(TvKey.ok);
      await tester.pumpAndSettle();
      expect(taps, 0);
    });
  });

  group('ekranlar', () {
    setUpAll(() async {
      await loadRealFonts();
      // Japonca (CJK) görüntüler için.
      for (final f in ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc', '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc']) {
        final file = File(f);
        if (!file.existsSync()) continue;
        await (FontLoader('Noto Sans CJK')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
      }
    });
    tearDownAll(() => issues.printSummary('tv_remote'));

    testWidgets('telefon: bul, kodu gir, kumanda et', (tester) async {
      final disc = StreamController<List<TvFound>>();
      final link = _FakeLink('Salon TV');
      final calls = <String?>[];
      await tester.pumpWidget(_app(
          TvRemotePadScreen(
            lang: 'tr',
            discovery: disc.stream,
            connector: (h, p, {code, token}) async {
              calls.add(code);
              if (code != '482913') throw const TvRemoteError('code');
              return link;
            },
          ),
          'tr'));
      await tester.pump();
      expect(find.text('Bu Wi-Fi ağında televizyon aranıyor…'), findsOneWidget);
      disc.add([TvFound('192.168.1.20', kTvRemoteHttpPort, 'Salon TV', DateTime.now())]);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('tv-found-192.168.1.20:$kTvRemoteHttpPort')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('tv-remote-code-field')), '111111');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tv-remote-error')), findsOneWidget);
      expect(find.text('Kod yanlış. Televizyona bakıp yeniden dene.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('tv-remote-code-field')), '482913');
      await tester.pumpAndSettle();
      expect(calls, ['111111', '482913']);
      expect(find.byKey(const ValueKey('tv-pad-ok')), findsOneWidget);
      // Yön tuşu basılı tutulunca yinelenir; OK basma/bırakma ayrı gider.
      final g = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('tv-pad-left'))));
      await tester.pump(const Duration(milliseconds: 330));
      await g.up();
      await tester.tap(find.byKey(const ValueKey('tv-pad-ok')));
      await tester.tap(find.byKey(const ValueKey('tv-remote-back')));
      await tester.tap(find.byKey(const ValueKey('tv-remote-menu')));
      await tester.pump();
      expect(link.sent.first, (TvKey.left, false));
      expect(link.sent.where((e) => e == (TvKey.left, true)).length, 2);
      expect(link.sent.sublist(3), [(TvKey.okDown, false), (TvKey.okUp, false), (TvKey.back, false), (TvKey.menu, false)]);
      await tester.tap(find.byKey(const ValueKey('tv-remote-disconnect')));
      // Arama ekranındaki dönen gösterge durmaz: pumpAndSettle değil.
      await tester.pump(const Duration(milliseconds: 300));
      expect(link.connected.value, isFalse);
      expect(find.byKey(const ValueKey('tv-pad-ok')), findsNothing);
      await disc.close();
    });

    testWidgets('telefon: elle adres girilir', (tester) async {
      final hosts = <String>[];
      await tester.pumpWidget(_app(
          TvRemotePadScreen(
            lang: 'en',
            discovery: const Stream.empty(),
            connector: (h, p, {code, token}) async {
              hosts.add('$h:$p');
              return _FakeLink('TV');
            },
          ),
          'en'));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('tv-remote-address')), '10.0.0.7');
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('tv-remote-code-field')), '123456');
      await tester.pumpAndSettle();
      expect(hosts, ['10.0.0.7:$kTvRemoteHttpPort']);
    });

    testWidgets('ekran boyutları: kumanda ve eşleme ekranları taşmaz', (tester) async {
      final link = _FakeLink('Salon TV');
      await sweep(tester, issues, 'tv_kumanda', (lang) async {
        await tester.pumpWidget(_app(
            TvRemotePadScreen(lang: lang, discovery: const Stream.empty(), connector: (h, p, {code, token}) async => link), lang));
        await tester.pump();
        await tester.enterText(find.byKey(const ValueKey('tv-remote-address')), '10.0.0.7');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        await tester.enterText(find.byKey(const ValueKey('tv-remote-code-field')), '123456');
        await tester.pump();
      }, langScales: const [('tr', 1.0), ('tr', 1.3), ('ar', 1.3), ('ja', 1.0)]);
      expect(issues.items.where((i) => i.startsWith('SORUN|tv_kumanda|')).toList(), isEmpty);
    });

    testWidgets('görüntüler: televizyon eşleme ekranı ve telefon kumandası (tr / ar / ja)', (tester) async {
      final srv = (await tester.runAsync(() => TvRemoteServer.start(
          name: 'Kart Oyunları', port: 0, announce: false, address: InternetAddress.loopbackIPv4, onKey: (_, __) {})))!;
      addTearDown(() => tester.runAsync(srv.close));
      for (final lang in const ['tr', 'ar', 'ja', 'en']) {
        // Televizyon: 1080p ekran (mantıksal 960x540) ve 720p (1280x720).
        for (final (sz, size) in const [('tv1080', Size(960, 540)), ('tv720', Size(1280, 720))]) {
          setScreen(tester, size);
          await tester.pumpWidget(_app(
              TvRemoteHostScreen(lang: lang, name: 'Kart Oyunları', server: srv, addresses: const ['192.168.1.20']), lang,
              tv: true));
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(const ValueKey('tv-remote-code')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await _shot(tester, 'tv_eslesme_${sz}_$lang');
        }
        for (final (sz, size) in const [('telefon', Size(393, 852)), ('tablet', Size(1280, 800))]) {
          setScreen(tester, size);
          final disc = StreamController<List<TvFound>>();
          await tester.pumpWidget(_app(
              TvRemotePadScreen(
                  lang: lang, discovery: disc.stream, connector: (h, p, {code, token}) async => _FakeLink('Kart Oyunları')),
              lang));
          disc.add([
            TvFound('192.168.1.20', kTvRemoteHttpPort, 'Kart Oyunları', DateTime.now()),
            TvFound('192.168.1.31', kTvRemoteHttpPort, 'Masa Oyunları', DateTime.now()),
          ]);
          await tester.pump(const Duration(milliseconds: 300));
          await _shot(tester, 'telefon_ara_${sz}_$lang');
          await tester.tap(find.byKey(const ValueKey('tv-found-192.168.1.20:$kTvRemoteHttpPort')));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.enterText(find.byKey(const ValueKey('tv-remote-code-field')), '4829');
          await tester.pump(const Duration(milliseconds: 300));
          await _shot(tester, 'telefon_kod_${sz}_$lang');
          await tester.enterText(find.byKey(const ValueKey('tv-remote-code-field')), '482913');
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(const ValueKey('tv-pad-ok')), findsOneWidget);
          await _shot(tester, 'telefon_kumanda_${sz}_$lang');
          await disc.close();
        }
      }
      await tester.pumpWidget(const SizedBox());
      tester.view.reset();
    });
  });
}
