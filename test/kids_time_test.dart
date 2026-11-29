import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/app/kids_time.dart';
import 'package:studio_core/app/kids_time_texts.dart';
import 'package:studio_core/core/strings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime clock;
  Future<void> play(int minutes) async {
    for (var i = 0; i < minutes * 3; i++) {
      clock = clock.add(const Duration(seconds: 20));
      await KidsTime.instance.flush();
    }
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = DateTime(2026, 11, 29, 10);
    KidsTime.now = () => clock;
    KidsTime.instance.debugReset();
  });

  test('33 dilde metin', () {
    for (final e in kKidsTimeTx.entries) {
      expect(e.value.length, Strings.languages.length, reason: e.key);
      expect(e.value.every((s) => s.trim().isNotEmpty), isTrue, reason: e.key);
      if (e.key == 'kt_min' || e.key == 'kt_left') expect(e.value.every((s) => s.contains('{n}')), isTrue);
    }
    expect(ktTx('kt_min', 'tr', 30), '30 dk');
  });

  test('kullanım kaydı: toplama, budama, kodlama', () {
    final u = KidsUsage();
    for (var d = 1; d <= 20; d++) {
      u.add('2026-11-${d.toString().padLeft(2, '0')}', 'g', d * 60);
    }
    u.add('2026-11-20', 'h', 30);
    u.prune(14);
    expect(u.days.length, 14);
    expect(u.days.containsKey('2026-11-06'), isFalse);
    expect(u.secondsOn('2026-11-20'), 20 * 60 + 30);
    final back = KidsUsage.decode(u.encode());
    expect(back.secondsOn('2026-11-20'), 1230);
    expect(KidsUsage.decode('bozuk').days, isEmpty);
  });

  test('sınır dolunca kilit, ebeveyn 15 dk ekler, ertesi gün sıfırlanır', () async {
    final k = KidsTime.instance;
    var game = 'oyun-a';
    await k.start(game: () => game);
    await k.setLimit(20);
    expect(k.exceeded, isFalse);
    await play(12);
    game = 'oyun-b';
    await play(9);
    expect(k.usage.days[k.today]!['oyun-a'], 12 * 60);
    expect(k.exceeded, isTrue);
    expect(k.minutesLeft, 0);
    await k.addBonus(15);
    expect(k.exceeded, isFalse);
    expect(k.minutesLeft, 14);
    await k.flush(pause: true);
    clock = DateTime(2026, 11, 30, 9);
    expect(k.bonusToday, 0);
    expect(k.usedSecondsToday, 0);
    // Uyku/arka plan boşluğu sayılmaz (en çok 90 sn).
    k.didChangeAppLifecycleState(AppLifecycleState.resumed);
    clock = clock.add(const Duration(hours: 3));
    await k.flush();
    expect(k.usedSecondsToday, lessThanOrEqualTo(90));
    // Ayar kalıcı.
    final p = await SharedPreferences.getInstance();
    expect(p.getInt('kids_time.limit'), 20);
    k.debugReset();
  });

  Future<void> pumpAt(WidgetTester tester, Widget w, String lang, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: Locale(lang),
      supportedLocales: Strings.languages.map(Locale.new).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: w,
    ));
    await tester.pump();
  }

  for (final (lang, size) in [
    ('tr', const Size(786, 1704)),
    ('ar', const Size(786, 1704)),
    ('ja', const Size(2560, 1600)),
    ('de', const Size(640, 1136)),
  ]) {
    testWidgets('dinlenme ekranı ve ebeveyn paneli: $lang ${size.width.toInt()}', (tester) async {
      final k = KidsTime.instance;
      await tester.runAsync(() async {
        await k.start(game: () => 'oyun-a');
        await k.setLimit(20);
        await play(25);
      });
      await pumpAt(tester, KidsTimeGate(lang: lang, child: const Scaffold(body: Text('hub'))), lang, size);
      expect(find.byKey(const ValueKey('kids-rest')), findsOneWidget);
      expect(find.text(ktTx('kt_done_title', lang)), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpAt(tester, ParentDashboard(lang: lang, gameTitle: (id) => 'Oyun A'), lang, size);
      expect(find.byKey(const ValueKey('kt-limit-60')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('kt-extra')));
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Oyun A'), 200);
      expect(find.text('Oyun A'), findsOneWidget);
      expect(tester.takeException(), isNull);
      k.debugReset();
    });
  }

  testWidgets('sınır yoksa çocuk ekranı açık', (tester) async {
    await pumpAt(tester, KidsTimeGate(lang: 'tr', child: const Scaffold(body: Text('hub'))), 'tr', const Size(786, 1704));
    expect(find.text('hub'), findsOneWidget);
    expect(find.byKey(const ValueKey('kids-rest')), findsNothing);
  });
}
