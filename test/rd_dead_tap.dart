// Ölü düğme denetimi (ortak kod; testler rd_dead_tap*_test.dart): 22 merkez tasarımının her ekranında (ana sayfa,
// keşfet, koleksiyon, profil, detay, seçim, sonuç, özel ekran; uygulamalarda
// ayarlar ve mağaza da) dokunulabilir her öğeye tek tek dokunulur ve bir şey
// olduğu (gezinme, durum değişimi, pencere) doğrulanır. Ayrıca:
// - dokunulur görünüp işleyicisi olmayan öğe (eylem kutusu, oklu satır,
//   düğme) yok;
// - aynı ekranda aynı hedefe giden iki ayrı giriş yok (iç içe öğeler, ör.
//   kahraman kartı ve üstündeki düğmesi, tek giriş sayılır);
// - profilde alt gezinme sekmelerini (Ana Sayfa, Keşfet, Koleksiyon) açan
//   satır yok.
// Ekran çok uzun bir görünümle açılır; böylece listelerin tamamı kaydırmadan
// görünür ve dokunulabilir.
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
        _tool('su', 'Su Terazisi', cat: 'measure'),
      ],
      featured: const ['hesap', 'cetvel'],
    );

const deadTapGameHubs = [
  'merkez-blok-oyunlari', 'merkez-kart-oyunlari', 'merkez-masa-oyunlari', 'merkez-bulmaca-oyunlari',
  'merkez-eslestirme-oyunlari', 'merkez-arcade-klasikleri', 'merkez-kelime-oyunlari', 'merkez-zihin-antrenmani',
  'merkez-bilgi-yarismasi', 'merkez-muzik-ve-ritim', 'merkez-parti-ve-aile', 'merkez-ozgun-oyunlar',
  'merkez-bosta-ve-simulasyon', 'merkez-strateji-ve-roguelike', 'merkez-egitici-ve-cocuk',
];
const deadTapAppHubs = [
  'merkez-verimlilik', 'merkez-kisisellestirme', 'merkez-arac-kutusu', 'merkez-saglik-ve-spor',
  'merkez-egitim-ve-yasam', 'merkez-finans-ve-hesaplama', 'merkez-fotograf-video-ve-ses',
];

const _tabs = ['home', 'explore', 'collection', 'profile'];

class _Nav extends NavigatorObserver {
  int events = 0;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => events++;
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => events++;
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => events++;
}

/// Ekranın görünür durumunun özeti (yazılar, simgeler, seçimler, süslemeler).
String _fingerprint(WidgetTester tester) {
  final b = StringBuffer();
  for (final w in tester.allWidgets) {
    if (w is Text) {
      b.write('T:${w.data ?? w.textSpan?.toPlainText()}|');
    } else if (w is RichText) {
      b.write('R:${w.text.toPlainText()}|');
    } else if (w is Icon) {
      b.write('I:${w.icon?.codePoint}:${w.color?.toARGB32()}|');
    } else if (w is RdRadio) {
      b.write('O:${w.on}|');
    } else if (w is RdCard) {
      b.write('C:${w.selected}|');
    } else if (w is RdChips) {
      b.write('Q:${w.selected}|');
    } else if (w is RdTabs) {
      b.write('W:${w.selected}|');
    } else if (w is Container) {
      b.write('D:${w.decoration}|');
    } else if (w is DecoratedBox) {
      b.write('E:${w.decoration}|');
    } else if (w is Switch) {
      b.write('S:${w.value}|');
    } else if (w is Checkbox) {
      b.write('K:${w.value}|');
    } else if (w is EditableText) {
      b.write('X:${w.controller.text}|');
    } else if (w is Opacity) {
      b.write('P:${w.opacity}|');
    }
  }
  return b.toString();
}

/// Dokunulduğunda açılan ekranın kimliği: üstteki (dokunulabilir) ekranda
/// görünen yazılar.
String _visibleTexts(WidgetTester tester) {
  final out = <String>{};
  for (final e in find.byType(Text).hitTestable().evaluate()) {
    final t = e.widget as Text;
    final s = t.data ?? t.textSpan?.toPlainText() ?? '';
    if (s.trim().isNotEmpty) out.add(s);
  }
  return (out.toList()..sort()).join(' / ');
}

bool _tappable(Widget w) =>
    (w is InkResponse && (w.onTap != null || w.onTapDown != null)) || (w is GestureDetector && (w.onTap != null || w.onTapDown != null || w.onTapUp != null));

/// Öğenin okunur adı (içindeki ilk yazılar ya da anlam etiketi).
String _label(Element e) {
  final texts = <String>[];
  String? sem;
  void visit(Element c) {
    final w = c.widget;
    if (w is Text && texts.length < 2) {
      final s = w.data ?? w.textSpan?.toPlainText() ?? '';
      if (s.trim().isNotEmpty) texts.add(s);
    }
    if (w is Icon && texts.isEmpty && sem == null) sem = 'simge ${w.icon?.codePoint.toRadixString(16)}';
    c.visitChildren(visit);
  }

  visit(e);
  e.visitAncestorElements((a) {
    final w = a.widget;
    if (w is Semantics && w.properties.label != null && texts.isEmpty) {
      sem = w.properties.label;
      return false;
    }
    if (w is Tooltip && texts.isEmpty) {
      sem = w.message;
      return false;
    }
    return true;
  });
  return texts.isNotEmpty ? texts.join(' · ') : (sem ?? e.widget.runtimeType.toString());
}

bool _inNavBar(Element e) {
  var inside = false;
  e.visitAncestorElements((a) {
    if (a.widget is RdNavBar) {
      inside = true;
      return false;
    }
    return true;
  });
  return inside;
}

String? _tabShown(WidgetTester tester) {
  for (final t in _tabs) {
    if (find.byKey(ValueKey('rd-$t')).hitTestable().evaluate().isNotEmpty) return t;
  }
  return null;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 110));
  }
}

class _Target {
  final Rect rect;
  final String label;
  final bool nav;

  /// Ad + aynı adlılar arasındaki sıra.
  String id = '';

  /// Seçili bir öğenin (radyo satırı, seçili kart) içinde.
  bool selected = false;

  /// Çip / sekme grubu (grubun konumu): seçili olana yeniden dokunmak bir
  /// şey değiştirmez; grupta en çok bir öğe "etkisiz" olabilir.
  final String? group;
  bool get selectable => group != null;

  /// Geri düğmesi (her ekranda aynı yere döner; tekrar sayılmaz).
  final bool back;
  _Target(this.rect, this.label, this.nav, this.group, this.back);
}

String? _group(Element e) {
  String? g;
  e.visitAncestorElements((a) {
    final w = a.widget;
    if (w is RdChips || w is RdTabs || w is RdSegmented) {
      final ro = a.renderObject;
      g = ro is RenderBox && ro.hasSize ? '${w.runtimeType}@${ro.localToGlobal(Offset.zero)}' : '${w.runtimeType}';
      return false;
    }
    return true;
  });
  return g;
}

/// Dokunulur görünüp işleyicisi olmayan öğeler.
List<String> _inertLooking(WidgetTester tester) {
  final out = <String>[];
  for (final e in find.byType(RdBoxTile).hitTestable().evaluate()) {
    final w = e.widget as RdBoxTile;
    if (w.onTap == null && w.value == null) out.add('işlevsiz kutu: ${w.label}');
  }
  for (final e in find.byType(RdRow).hitTestable().evaluate()) {
    final w = e.widget as RdRow;
    if (w.onTap == null && w.trailing == null) out.add('işlevsiz oklu satır: ${w.title}');
  }
  for (final e in find.byType(RdButton).hitTestable().evaluate()) {
    final w = e.widget as RdButton;
    if (w.onTap == null) out.add('işlevsiz düğme: ${w.label}');
  }
  for (final e in find.byType(RdPill).hitTestable().evaluate()) {
    final w = e.widget as RdPill;
    if (w.onTap == null) out.add('işlevsiz düğme: ${w.label}');
  }
  return out;
}

List<_Target> _collect(WidgetTester tester) {
  final targets = <_Target>[];
  final view = tester.view.physicalSize / tester.view.devicePixelRatio;
  for (final e in find.byWidgetPredicate(_tappable).hitTestable().evaluate()) {
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.hasSize || ro.size.isEmpty) continue;
    final r = ro.localToGlobal(Offset.zero) & ro.size;
    // Bütün ekranı kaplayan dokunma alanı (klavyeyi kapatma vb.) bir öğe değildir.
    if (r.width * r.height > view.width * view.height * 0.5) continue;
    if (targets.any((t) => (t.rect.center - r.center).distance < 2)) continue;
    final label = _label(e);
    final t = _Target(r, label, _inNavBar(e), _group(e), label == 'Back' || label == 'Geri');
    t.id = '$label#${targets.where((x) => x.label == label).length}';
    e.visitAncestorElements((a) {
      final w = a.widget;
      if ((w is RdCard && w.selected) || (w is Semantics && w.properties.selected == true)) {
        t.selected = true;
        return false;
      }
      return true;
    });
    targets.add(t);
  }
  return targets;
}

/// Bir ekranı denetler; bulguları [findings]'e ekler.
Future<void> _audit(
  WidgetTester tester,
  _Nav nav,
  String hub,
  String screen,
  Future<void> Function() open,
  List<String> findings,
) async {
  Future<void> reopen() async {
    // Önceki dokunuşun geç gelen gezinmesi (eşzamansız yükleme) önce
    // tamamlansın, sonra ekran baştan açılsın.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pump(const Duration(milliseconds: 50));
    // Önceki dokunuşun bildirimi (SnackBar) bir sonrakinin etkisini gizlemesin.
    for (final m in tester.stateList<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))) {
      m.clearSnackBars();
    }
    await open();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await _settle(tester);
    tester.takeException();
  }

  await reopen();
  for (final f in _inertLooking(tester)) {
    findings.add('$hub / $screen / $f');
  }
  // Hedefler: ekrandaki dokunulabilir öğeler (iç içe olanlar aynı giriş
  // sayılır). Her dokunuştan önce ekran baştan açılır ve hedef adıyla (ve
  // aynı adlılar arasındaki sırasıyla) yeniden bulunur; böylece önceki
  // dokunuşun kalıcı etkisi (son açılanlar, favoriler) konumları kaydırsa da
  // doğru öğeye dokunulur.
  final targets = _collect(tester);
  final dest = <int, String>{};
  final idle = <String, List<String>>{};
  for (var i = 0; i < targets.length; i++) {
    await reopen();
    final now = _collect(tester).where((x) => x.id == targets[i].id).firstOrNull;
    if (now == null) continue;
    final t = now;
    final tabBefore = _tabShown(tester);
    final before = _fingerprint(tester);
    final ev = nav.events;
    await tester.tapAt(t.rect.center);
    await tester.pump();
    // Eşzamansız işler (oyun durumunun yüklenmesi vb.) için gerçek zamanla bekle.
    // Gezinme olduysa ardından gelen ikinci gezinme (ör. sonuçtan çıkıp
    // sonraki bölümü açma) için biraz daha beklenir.
    var extra = -1;
    for (var k = 0; k < 8; k++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump(const Duration(milliseconds: 120));
      if (nav.events != ev && extra < 0) extra = 3;
      if (extra >= 0 && extra-- == 0) break;
      // Ekranda değişiklik olduysa (gezinmesiz) beklemeye gerek yok.
      if (extra < 0 && k >= 1 && _fingerprint(tester) != before) break;
    }
    await _settle(tester);
    final err = tester.takeException();
    if (err != null && err is! MissingPluginException) {
      findings.add('$hub / $screen / "${t.label}" → hata: $err');
    }
    final after = _fingerprint(tester);
    final tabAfter = _tabShown(tester);
    if (tabBefore == null && const ['home', 'explore', 'collection', 'profile'].contains(screen)) {
      findings.add('$hub / $screen / ekran açılamadı');
      break;
    }
    if (nav.events != ev) {
      dest[i] = 'ekran: ${_visibleTexts(tester)}';
    } else if (tabAfter != tabBefore && tabAfter != null) {
      dest[i] = 'sekme: $tabAfter';
      if (!t.nav && const {'profile', 'flow:menu', 'settings', 'flow:settings', 'shop'}.contains(screen)) findings.add('$hub / $screen / "${t.label}" → alt gezinme sekmesini tekrar ediyor ($tabAfter)');
    } else if (after == before && t.selected) {
      // Seçili öğeye yeniden dokunmak bir şey değiştirmez.
    } else if (after == before && t.selectable) {
      idle.putIfAbsent(t.group!, () => []).add(t.label);
    } else if (after == before && !t.nav) {
      findings.add('$hub / $screen / "${t.label}" → dokununca hiçbir şey olmuyor');
    }
  }
  for (final g in idle.values) {
    if (g.isNotEmpty) findings.add('$hub / $screen / ${g.map((l) => '"$l"').join(', ')} → seçince hiçbir şey değişmiyor');
  }
  // Aynı hedefe giden iki ayrı giriş (iç içe olmayan öğeler).
  final seen = <String, int>{};
  for (final e in dest.entries) {
    final t = targets[e.key];
    // Sonuç ekranında "Tekrar Oyna" ve "Sonraki Bölüm" aynı oyun ekranını
    // (farklı bölümle) açar; tekrar sayılmaz.
    if (t.nav || t.back || screen == 'result') continue;
    final prev = seen[e.value];
    // Aynı içerik iki bölümde (ör. Popüler ve Tüm Araçlar listesi) aynı
    // adla görünebilir; bu bir gezinme tekrarı değildir.
    if (prev != null && targets[prev].label == t.label) continue;
    if (prev != null) {
      final p = targets[prev];
      final nested = p.rect.intersect(t.rect).width > 0 && p.rect.intersect(t.rect).height > 0;
      if (!nested) findings.add('$hub / $screen / "${p.label}" ve "${t.label}" → aynı hedefe iki giriş (${e.value.length > 80 ? e.value.substring(0, 80) : e.value})');
    } else {
      seen[e.value] = e.key;
    }
  }
  // Ekranı kapat.
  await reopen();
}

/// [games] ve [apps] merkezleri için ölü düğme testlerini tanımlar (CI'da
/// paralel koşsun diye üç dosyaya bölünür).
void deadTapTests({List<String> games = const [], List<String> apps = const []}) {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  for (final id in games) {
    testWidgets('ölü düğme yok: $id', (tester) async {
      tester.view.physicalSize = const Size(1080, 9000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final services = (await tester.runAsync(_services))!;
      final nav = _Nav();
      await tester.pumpWidget(MaterialApp(
        navigatorObservers: [nav],
        home: ApprovedHubShell(hub: _hub(id), style: const ApprovedHubStyle(), services: services, lang: 'tr'),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await _settle(tester);
      tester.takeException();
      final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
      final findings = <String>[];
      for (final screen in [..._tabs, 'detail', 'select', 'result', 'special', 'flow:menu', 'flow:settings']) {
        await _audit(tester, nav, id, screen, () async {
          await rdDebugOpen(ctx, 'home');
          await tester.pump();
          if (screen != 'home') await tester.runAsync(() => rdDebugOpen(ctx, screen));
        }, findings);
      }
      await rdDebugOpen(ctx, 'home');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      tester.takeException();
      // ignore: avoid_print
      for (final f in findings) print('BULGU $f');
      expect(findings, isEmpty);
    });
  }

  for (final id in apps) {
    testWidgets('ölü düğme yok: $id', (tester) async {
      tester.view.physicalSize = const Size(1080, 9000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppServices(hubId: id, backend: MemoryBackend(), ads: NoAdsService(), purchases: NoPurchaseService());
      await s.load();
      await s.setConsent(false);
      final nav = _Nav();
      await tester.pumpWidget(MaterialApp(navigatorObservers: [nav], home: AppHubShell(config: _apps(id), services: s, lang: 'tr')));
      await _settle(tester);
      tester.takeException();
      final ctx = tester.element(find.byKey(const ValueKey('rd-shell')));
      final findings = <String>[];
      for (final screen in [..._tabs, 'detail', 'select', 'result', 'special', 'flow:menu', 'settings', 'shop']) {
        await _audit(tester, nav, id, screen, () async {
          await rdAppDebugOpen(ctx, 'home');
          await tester.pump();
          if (screen != 'home') await rdAppDebugOpen(ctx, screen);
        }, findings);
      }
      await rdAppDebugOpen(ctx, 'home');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      tester.takeException();
      // ignore: avoid_print
      for (final f in findings) print('BULGU $f');
      expect(findings, isEmpty);
    });
  }
}
