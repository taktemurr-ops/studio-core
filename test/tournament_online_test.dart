// Ödüllü turnuva (çevrimiçi): modeller, 33 dil metinleri, ekran akışları
// (liste → detay → ücretsiz kayıt → maç ara → maç sayıldı → sonuç/ödül),
// kupalarım, küçük ekran + büyük yazı + sağdan sola dilde taşmasızlık.
// Ödüllerin parasal değeri yoktur notu her ekranda görünür.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/core/strings.dart';
import 'package:studio_core/experience/profile.dart' show studioHubId;
import 'package:studio_core/online/tournament_models.dart';
import 'package:studio_core/online/tournament_service.dart';
import 'package:studio_core/online/tournament_texts.dart';
import 'package:studio_core/online/tournament_ui.dart';

TourneyInfo _t(String id, {String kind = 'd', required DateTime start, required DateTime end, String status = 'open', TourneyEntry? me, String tag = 'abc12'}) =>
    TourneyInfo(
      id: id,
      gameId: 'oyun-pisti',
      seats: 2,
      kind: kind,
      start: start,
      end: end,
      status: status,
      players: 12,
      tag: tag,
      rules: const TourneyRules(),
      prizes: const [
        TourneyPrize(from: 1, to: 1, badge: 'gold', title: 'title_daily_champion', cosmetic: 'frame_laurel', season: 30),
        TourneyPrize(from: 2, to: 2, badge: 'silver', cosmetic: 'frame_silver', season: 20),
        TourneyPrize(from: 3, to: 3, badge: 'bronze', cosmetic: 'frame_bronze', season: 15),
        TourneyPrize(from: 4, to: 1000000, pct: 10, badge: 'top10', season: 8),
        TourneyPrize(from: 1, to: 1000000, badge: 'finisher', season: 2),
      ],
      me: me,
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _app(Widget home, {String lang = 'en', double scale = 1}) => MaterialApp(
      locale: Locale(lang),
      supportedLocales: [Locale(lang)],
      localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: home,
    );

void main() {
  final now = DateTime.now().toUtc();
  late MemoryTourneyApi mem;
  late List<TourneyInfo> played;

  setUp(() {
    studioHubId = 'merkez-kart-oyunlari';
    played = [];
    mem = MemoryTourneyApi(
      items: [
        _t('d_live_oyun-pisti', start: now.subtract(const Duration(hours: 2)), end: now.add(const Duration(hours: 5))),
        _t('w_next_oyun-pisti', kind: 'w', tag: 'nx1', start: now.add(const Duration(days: 2)), end: now.add(const Duration(days: 9))),
        _t('d_old_oyun-pisti',
            start: now.subtract(const Duration(days: 2)),
            end: now.subtract(const Duration(days: 1)),
            status: 'done',
            tag: 'old1',
            me: const TourneyEntry(uid: 'me', name: 'Ben', pts: 14, w: 3, n: 5, rank: 1)),
      ],
      tables: {
        'd_live_oyun-pisti': [
          const TourneyEntry(uid: 'a', name: 'Ayşe', avatar: 2, pts: 9, w: 2, n: 3),
          const TourneyEntry(uid: 'b', name: 'Can', avatar: 5, pts: 4, w: 1, n: 2),
        ],
      },
      won: [const TrophyItem(tid: 'd_old_oyun-pisti', gameId: 'oyun-pisti', kind: 'd', badge: 'gold', title: 'title_daily_champion', cosmetic: 'frame_laurel', rank: 1, of: 40, pts: 14, season: 30)],
      trophyCase: const TrophyCase(badges: {'gold': 1, 'finisher': 3}, titles: ['title_daily_champion'], cosmetics: ['frame_laurel']),
    );
    TourneyService.instance.useApi(mem);
    TourneyService.instance.clearReport();
  });

  group('modeller', () {
    test('havuz etiketi sürüm anahtarına eklenir ve geri okunur', () {
      final v = tourneyVersion('3.12', 'k3x9z1');
      expect(v, '3.12~tk3x9z1');
      expect(v.length <= 32, isTrue);
      expect(tourneyTagOf(v), 'k3x9z1');
      expect(tourneyTagOf('3.12'), isNull);
      expect(tourneyTagOf('3.12~t'), isNull);
    });

    test('sunucu yanıtı çözülür; evreler doğru', () {
      final t = TourneyInfo.fromJson({
        'id': 'd_2026-12-05_oyun-batak',
        'gameId': 'oyun-batak',
        'seats': 4,
        'kind': 'd',
        'start': now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
        'end': now.add(const Duration(hours: 1)).millisecondsSinceEpoch,
        'status': 'open',
        'players': 7,
        'rules': {'win': 3, 'draw': 1, 'loss': 0, 'play': 1, 'maxPerOpp': 3, 'maxGames': 30, 'minGames': 3},
        'prizes': [
          {'from': 1, 'to': 1, 'badge': 'gold', 'title': 'title_daily_champion', 'season': 30}
        ],
        'tag': 'zz9',
        'me': {'pts': 5, 'w': 1, 'n': 2, 'rank': 4},
      });
      expect(t.seats, 4);
      expect(t.phase(now), TourneyPhase.live);
      expect(t.canPlay(now), isTrue);
      expect(t.me!.rank, 4);
      expect(t.prizes.single.items('tr'), ['Altın rozet', 'Unvan: Günün Şampiyonu', '+30 sezon puanı']);
      expect(t.phase(now.add(const Duration(hours: 2))), TourneyPhase.ended);
      expect(t.phase(now.subtract(const Duration(hours: 2))), TourneyPhase.upcoming);
    });

    test('ödül bantları ve kalan süre yazısı', () {
      expect(const TourneyPrize(from: 1, to: 1, badge: 'gold').band('tr'), '1. sıra');
      expect(const TourneyPrize(from: 4, to: 1000000, pct: 10, badge: 'top10').band('tr'), 'İlk %10');
      expect(const TourneyPrize(from: 1, to: 1000000, badge: 'finisher').band('en'), 'Everyone ranked');
      expect(tourneyDuration(const Duration(hours: 26, minutes: 5), 'tr'), '1 gün 2 sa');
      expect(tourneyDuration(const Duration(minutes: 75), 'en'), '1 h 15 min');
      expect(tourneyDuration(Duration.zero, 'tr'), '1 dk');
    });

    test('33 dil: her metnin 32 çevirisi var, yer tutucular korunur', () {
      expect(kTourneyLangs.length, 32);
      expect({...kTourneyLangs, 'en'}, Strings.languages.toSet());
      final ph = RegExp(r'\{\d\}');
      for (final e in kTourneyTx.entries) {
        expect(e.value.length, 32, reason: e.key);
        final want = ph.allMatches(e.key).map((m) => m[0]).toSet();
        for (var i = 0; i < 32; i++) {
          expect(e.value[i].trim(), isNotEmpty, reason: '${kTourneyLangs[i]}: ${e.key}');
          expect(ph.allMatches(e.value[i]).map((m) => m[0]).toSet(), want, reason: '${kTourneyLangs[i]}: ${e.key}');
        }
      }
    });

    test('çocuk merkezinde turnuva yok', () {
      expect(tourneyAllowedHere('merkez-egitici-ve-cocuk'), isFalse);
      expect(tourneyAllowedHere('merkez-kart-oyunlari'), isTrue);
      expect(tourneyAllowedHere('merkez-masa-oyunlari'), isTrue);
    });

    test('turnuva masası bitince sunucuya bildirilir (yalnız havuz etiketliyse)', () async {
      final svc = TourneyService.instance;
      await svc.list(const ['oyun-pisti']);
      expect(await svc.afterMatch('m1', '3.1'), isNull);
      final r = await svc.afterMatch('m2', tourneyVersion('3.1', 'abc12'));
      expect(r!.counted, isTrue);
      expect(mem.reported.last, ('d_live_oyun-pisti', 'm2'));
      expect(svc.lastReportTid, 'd_live_oyun-pisti');
    });
  });

  group('ekranlar', () {
    Widget list({String lang = 'en'}) => TourneyListScreen(
          gameIds: const ['oyun-pisti'],
          lang: lang,
          gameTitle: (_) => 'Pişti',
          onPlay: (c, t) async => played.add(t),
        );

    testWidgets('liste → detay → ücretsiz kayıt → maç ara → maç sayıldı', (tester) async {
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(list()));
      await _settle(tester);
      expect(find.byKey(const ValueKey('tourney-list')), findsOneWidget);
      expect(find.byKey(const ValueKey('tourney-nocash')), findsOneWidget);
      expect(find.byKey(const ValueKey('tourney-d_live_oyun-pisti')), findsOneWidget);
      // Yaklaşan sekmesi.
      await tester.tap(find.text('Upcoming'));
      await _settle(tester);
      expect(find.byKey(const ValueKey('tourney-w_next_oyun-pisti')), findsOneWidget);
      await tester.tap(find.text('Live'));
      await _settle(tester);

      await tester.tap(find.byKey(const ValueKey('tourney-d_live_oyun-pisti')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('tourney-detail')), findsOneWidget);
      expect(find.byKey(const ValueKey('tourney-rules')), findsOneWidget);
      expect(find.byKey(const ValueKey('tourney-nocash')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tourney-join')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('tourney-play')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tourney-play')));
      await _settle(tester);
      expect(played.single.id, 'd_live_oyun-pisti');

      // Maç bitti: sunucu saydı, detay sonucu gösterir.
      await TourneyService.instance.afterMatch('m9', tourneyVersion('3.1', 'abc12'));
      await _settle(tester);
      expect(find.text('Match counted: +4 points'), findsOneWidget);

      // Ödüller ve sıralama sekmeleri.
      await tester.tap(find.text('Prizes'));
      await _settle(tester);
      expect(find.text('Rank 1', skipOffstage: false), findsOneWidget);
      expect(find.text('Top 10%', skipOffstage: false), findsOneWidget);
      await tester.tap(find.text('Standings').last);
      await _settle(tester);
      expect(find.text('Ayşe', skipOffstage: false), findsOneWidget);
    });

    testWidgets('biten turnuva: ödül ekranı ve kupalarım', (tester) async {
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(list()));
      await _settle(tester);
      await tester.tap(find.text('Finished'));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tourney-d_old_oyun-pisti')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tourney-reward')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('tourney-result')), findsOneWidget);
      expect(find.text('Congratulations!'), findsOneWidget);
      expect(find.text('Gold badge', skipOffstage: false), findsOneWidget);
      expect(find.text('Laurel avatar frame', skipOffstage: false), findsOneWidget);
      expect(find.byKey(const ValueKey('tourney-nocash')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(TrophyScreen(lang: 'en', gameTitle: (_) => 'Pişti')));
      await _settle(tester);
      expect(find.byKey(const ValueKey('tourney-trophies')), findsOneWidget);
      expect(find.text('Title: Daily Champion', skipOffstage: false), findsOneWidget);
      expect(find.byKey(const ValueKey('tourney-nocash')), findsOneWidget);
    });

    for (final (lang, size) in const [('ar', Size(320, 568)), ('tr', Size(320, 568)), ('de', Size(768, 1024))]) {
      testWidgets('taşmasız: $lang ${size.width.toInt()}x${size.height.toInt()} büyük yazı', (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(_app(list(lang: lang), lang: lang, scale: 1.3));
        await _settle(tester);
        await tester.tap(find.byKey(const ValueKey('tourney-d_live_oyun-pisti')));
        await _settle(tester);
        for (final tab in [tnx(lang, 'Prizes'), tnx(lang, 'Standings')]) {
          await tester.scrollUntilVisible(find.text(tab), 120, scrollable: find.byType(Scrollable).first);
          await tester.ensureVisible(find.text(tab));
          await tester.pump();
          await tester.tap(find.text(tab), warnIfMissed: false);
          await _settle(tester);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });
}
