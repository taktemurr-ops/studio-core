// Oyuncu deneyimi (EK6 madde 8–17): mantık testleri.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/core/daily.dart';
import 'package:studio_core/core/game_session.dart';
import 'package:studio_core/core/save_data.dart';
import 'package:studio_core/core/save_store.dart';
import 'package:studio_core/core/strings.dart';
import 'package:studio_core/experience/a11y.dart';
import 'package:studio_core/experience/extras.dart';
import 'package:studio_core/experience/gif.dart';
import 'package:studio_core/experience/house_rules.dart';
import 'package:studio_core/experience/live_events.dart';
import 'package:studio_core/experience/prefs.dart';
import 'package:studio_core/experience/profile.dart';
import 'package:studio_core/experience/puzzle_code.dart';
import 'package:studio_core/experience/replay.dart';
import 'package:studio_core/experience/season.dart';
import 'package:studio_core/experience/tuner.dart';
import 'package:studio_core/experience/xp_texts.dart';

import 'sample_rules.dart';

// Tek çözümlü bilinen Sudoku.
const _sudoku = '530070000600195000098000060800060003400803001700020006060000280000419005000080079';
const _solution = '534678912672195348198342567859761423426853791713924856961537284287419635345286179';
List<int> _cells(String s) => [for (final c in s.split('')) int.parse(c)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('metinler', () {
    test('her anahtar 33 dilde dolu ve yer tutucular aynı', () {
      expect(Strings.languages.length, 33);
      final re = RegExp(r'\{\w+\}');
      for (final e in kXpTx.entries) {
        expect(e.value.length, 33, reason: e.key);
        final ph = re.allMatches(e.value[1]).map((m) => m.group(0)).toSet();
        for (var i = 0; i < 33; i++) {
          expect(e.value[i].trim(), isNotEmpty, reason: '${e.key}/${Strings.languages[i]}');
          expect(re.allMatches(e.value[i]).map((m) => m.group(0)).toSet(), ph, reason: '${e.key}/${Strings.languages[i]}');
        }
      }
    });

    test('kodda kullanılan bütün anahtarlar tabloda', () {
      final keys = <String>{
        for (final l in [...HouseRules.presets.values, ...HouseRules.planned.values])
          for (final o in l) ...[o.label, if (o.hint != null) o.hint!, for (final c in o.choices) if (c is String) 'hr_v_$c'],
        for (final s in GameSpeed.values) s.textKey,
        for (final c in ColorVision.values) c.textKey,
        for (final g in MoveGrade.values) g.textKey,
        for (final k in PassRewardKind.values) k.textKey,
        for (final p in PuzzleCheck.values) p.textKey,
        for (final e in LiveEvents.builtIn()) e.titleKey!,
      };
      for (final k in keys) {
        expect(kXpTx.containsKey(k), isTrue, reason: k);
      }
    });

    test('yapay zekâ/üretici ifadesi yok', () {
      final bad = RegExp(r'[Cc]laude|[Aa]nthropic|ChatGPT|[Yy]apay zek|\bAI\b');
      for (final e in kXpTx.entries) {
        for (final v in e.value) {
          expect(bad.hasMatch(v), isFalse, reason: '${e.key}: $v');
        }
      }
    });
  });

  group('ev kuralları (8)', () {
    test('katalog, ön ek eşleşmesi, kayıt ve geçersiz değer', () {
      expect(HouseRules.forGame('oyun-konken').map((o) => o.id), ['openMin', 'jokers', 'handSize', 'jokerSwap', 'konkenDouble']);
      expect(HouseRules.forGame('oyun-batak').first.id, 'variant');
      // Batak çeşitleri kendi kuralıyla gelir; Okey çeşitleri Okey kataloğunu alır.
      expect(HouseRules.forGame('oyun-batak-cesit-esli'), isEmpty);
      expect(HouseRules.forGame('oyun-tavla-cesit-fevga'), isEmpty);
      expect(HouseRules.forGame('oyun-okey-cesit-esli').map((o) => o.id), ['colorOkey', 'doubleFinish']);
      for (final id in ['oyun-101-okey', 'oyun-okey', 'oyun-batak', 'oyun-king', 'oyun-pisti', 'oyun-tavla']) {
        expect(HouseRules.forGame(id), isNotEmpty, reason: id);
        expect(HouseRules.planned.containsKey(id), isFalse, reason: id);
      }
      expect(HouseRules.forGame('oyun-sudoku'), isEmpty);
      final s = SaveData();
      final o = HouseRules.forGame('oyun-konken');
      expect(HouseRules.read(s, 'oyun-konken', o), {'openMin': 40, 'jokers': 2, 'handSize': 10, 'jokerSwap': true, 'konkenDouble': true});
      HouseRules.write(s, 'oyun-konken', 'jokers', 4);
      HouseRules.write(s, 'oyun-konken', 'handSize', 99); // katalogda yok
      final back = SaveData.decode(s.encode());
      expect(HouseRules.read(back, 'oyun-konken', o), {'openMin': 40, 'jokers': 4, 'handSize': 10, 'jokerSwap': true, 'konkenDouble': true});
      expect(HouseRules.customized(back, 'oyun-konken', o), isTrue);
      HouseRules.reset(back, 'oyun-konken');
      expect(HouseRules.customized(back, 'oyun-konken', o), isFalse);
    });

    test('bölüm tanımına yazılır ve motor geri okur', () {
      final o = HouseRules.forGame('oyun-tavla');
      final m = HouseRules.toMechanics({'matchLength': 7, 'crawford': false, 'doublesBonus': true, 'mars': true}, o);
      expect(m, ['hr:matchLength=7', 'hr:crawford=false']);
      expect(HouseRules.fromMechanics(['shape', ...m]), {'matchLength': 7, 'crawford': false});
      expect(HouseRules.stripMechanics(['shape', ...m]), ['shape']);
      expect(HouseRules.fromMechanics(['hr:variant=esli'])['variant'], 'esli');
    });

    test('motor tarafı: PlayExtras.rule tür güvenli', () {
      final x = PlayExtras(rules: const {'jokers': 4, 'crawford': true});
      expect(x.rule('jokers', 2), 4);
      expect(x.rule('crawford', false), isTrue);
      expect(x.rule<String>('jokers', 'yok'), 'yok');
      expect(x.rule('missing', 7), 7);
    });
  });

  group('hız, sürükleme, tek el (9)', () {
    test('tercihler kaydedilir; hız süreleri ölçekler', () {
      final s = SaveData();
      final p = PlayPrefs.of(s)
        ..speed = GameSpeed.fast
        ..oneHand = true
        ..dragToPlay = false
        ..colorVision = ColorVision.tritanopia;
      p.writeTo(s);
      final q = PlayPrefs.of(SaveData.decode(s.encode()));
      expect(q.speed, GameSpeed.fast);
      expect(q.oneHand, isTrue);
      expect(q.dragToPlay, isFalse);
      expect(q.colorVision, ColorVision.tritanopia);
      const base = Duration(milliseconds: 600);
      expect(GameSpeed.slow.scale(base), greaterThan(base));
      expect(GameSpeed.fast.scale(base), const Duration(milliseconds: 300));
      expect(GameSpeed.instant.scale(base), Duration.zero);
      expect(PlayPrefs(largeTargets: true).minTarget, 64);
    });
  });

  group('uyarlanır zorluk (10)', () {
    test('rakip gücü sınır içinde; rahat modda en yumuşak', () {
      final p = PlayPrefs();
      expect(DifficultyTuner(p, []).botStrength, DifficultyTuner.neutral);
      final lose = DifficultyTuner(p, List.filled(8, false));
      final win = DifficultyTuner(p, List.filled(8, true));
      expect(lose.botStrength, DifficultyTuner.minStrength);
      expect(win.botStrength, DifficultyTuner.maxStrength);
      expect(lose.levelOffset, -2);
      final relaxed = DifficultyTuner(PlayPrefs(relaxed: true), List.filled(8, true));
      expect(relaxed.botStrength, DifficultyTuner.minStrength);
      expect(relaxed.levelOffset, -2);
      expect(DifficultyTuner(PlayPrefs(adaptive: false), List.filled(8, false)).levelOffset, 0);
    });

    test('oturum bölüm zorluğunda rahat modu uygular', () async {
      final session = GameSession(rules: BlockRules(), store: SaveStore(MemoryBackend()));
      await session.start();
      final normal = session.campaignSpec(40).difficulty;
      PlayPrefs(relaxed: true).writeTo(session.save);
      final relaxed = session.campaignSpec(40).difficulty;
      expect(relaxed, lessThanOrEqualTo(normal));
    });
  });

  group('tekrar ve koç (11)', () {
    test('isabet, en büyük 3 hata ve ipucu', () {
      final r = MatchRecorder(scale: 10);
      r.record(const MoveRecord(seat: 0, move: 'a', label: 'Kupa 7', played: 10, best: 10));
      r.record(const MoveRecord(seat: 1, move: 'b', label: 'Karo 3'));
      r.record(const MoveRecord(seat: 0, move: 'c', label: 'Maça 2', played: 0, best: 12, bestLabel: 'Maça As', tip: 'Kozu sakla'));
      r.record(const MoveRecord(seat: 0, move: 'd', label: 'Sinek 4', played: 5, best: 8, bestLabel: 'Sinek 9'));
      r.record(const MoveRecord(seat: 0, move: 'e', label: 'Kupa 9', played: 6, best: 7));
      final rep = Coach.analyze(r.moves, seat: 0, scale: r.scale);
      expect(rep.movesAnalyzed, 4);
      expect(rep.topMistakes.first.move.label, 'Maça 2');
      expect(rep.topMistakes.first.grade, MoveGrade.blunder);
      expect(rep.topMistakes.length, 2);
      expect(rep.tips, ['Kozu sakla']);
      expect(rep.accuracy, inInclusiveRange(60, 70));
      expect(Coach.delta(12), '+12');
      expect(Coach.delta(0.25), '+0.3');
      expect(Coach.analyze(const [], seat: 0).accuracy, isNull);
      final json = r.toJson();
      expect(MoveRecord.fromJson(json[2]).bestLabel, 'Maça As');
    });
  });

  group('anı paylaş (12)', () {
    test('GIF kodlayıcı geçerli, çok kareli, döngülü dosya üretir', () async {
      GifFrame frame(int r, int g, int b) {
        final px = Uint8List(16 * 8 * 4);
        for (var i = 0; i < px.length; i += 4) {
          px[i] = r;
          px[i + 1] = g;
          px[i + 2] = b;
          px[i + 3] = 255;
        }
        return GifFrame(16, 8, px);
      }

      final bytes = GifEncoder.encode([frame(255, 0, 0), frame(0, 0, 255), frame(10, 200, 30)], delayCs: 25);
      expect(String.fromCharCodes(bytes.sublist(0, 6)), 'GIF89a');
      expect(bytes.last, 0x3B);
      final codec = await ui.instantiateImageCodec(bytes);
      expect(codec.frameCount, 3);
      final f = await codec.getNextFrame();
      expect(f.image.width, 16);
      final data = await f.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(data!.getUint8(0), 255);
      expect(data.getUint8(2), 0);
    });

    test('LZW sözlük taşmasında (4096) da doğru kodlar', () async {
      // Rastgele benzeri içerik sözlüğü doldurur.
      final px = Uint8List(200 * 120 * 4);
      var x = 7;
      for (var i = 0; i < px.length; i++) {
        x = (x * 1103515245 + 12345) & 0x7FFFFFFF;
        px[i] = (x >> 16) & 0xFF;
      }
      final bytes = GifEncoder.encode([GifFrame(200, 120, px)]);
      final codec = await ui.instantiateImageCodec(bytes);
      final f = await codec.getNextFrame();
      final d = (await f.image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      for (final i in [0, 997, 12345, 23999]) {
        final p = i * 4;
        final want = GifEncoder.palette.sublist(GifEncoder.index(px[p], px[p + 1], px[p + 2]) * 3);
        expect([d.getUint8(p), d.getUint8(p + 1), d.getUint8(p + 2)], want.sublist(0, 3), reason: 'piksel $i');
      }
    });
  });

  group('profil, seri koruma (13)', () {
    test('7 günde bir hak; bir gün kaçırınca seri sürer, iki hak yoksa sıfırlanır', () {
      final s = SaveData();
      final d = DailySystems('t');
      var day = DateTime(2027, 1, 1, 10);
      for (var i = 0; i < 7; i++) {
        d.registerVisit(s, day);
        day = day.add(const Duration(days: 1));
      }
      expect(s.loginStreak, 7);
      expect(StreakGuard.freezes(s), 1);
      day = day.add(const Duration(days: 1)); // bir gün kaçtı
      d.registerVisit(s, day);
      expect(s.loginStreak, 8);
      expect(StreakGuard.freezes(s), 0);
      day = day.add(const Duration(days: 3));
      d.registerVisit(s, day);
      expect(s.loginStreak, 1);
    });

    test('ortak profil merkezdeki oyunları toplar, bulutla kayıpsız birleşir', () async {
      final b = MemoryBackend();
      await StudioProfile.record(b, hubId: 'merkez-kart', gameId: 'oyun-batak', xp: 100, won: true);
      final p = await StudioProfile.record(b, hubId: 'merkez-kart', gameId: 'oyun-pisti', xp: 50, won: false);
      expect(p.totalXp, 150);
      expect(p.gamesPlayed, 2);
      expect(p.rounds, 2);
      expect(p.wins, 1);
      p.mergeRemote({'hubs': {'merkez-kart': 120, 'merkez-masa': 300}, 'rounds': 9, 'wins': 4});
      expect(p.hubs, {'merkez-kart': 150, 'merkez-masa': 300});
      expect(p.totalXp, 450);
      expect(p.level, greaterThan(1));
      expect(p.toCloud().containsKey('games'), isFalse);
    });
  });

  group('sezon yolu (14)', () {
    test('sabit tablo, sıralı kademe, premium şerit yalnız Premium ile', () {
      final now = DateTime.utc(2027, 1, 10);
      final season = StudioPass.seasonAt(now);
      expect(StudioPass.table(season).map((t) => t.free.id), StudioPass.table(season).map((t) => t.free.id));
      expect(StudioPass.table(season).length, StudioPass.tiers);
      final s = SaveData();
      final t1 = StudioPass.table(season).first;
      expect(StudioPass.claim(s, now, t1, premiumTrack: false), isFalse);
      StudioPass.addXp(s, StudioPass.xpPerTier, now);
      expect(StudioPass.tierReached(s, now), 1);
      expect(StudioPass.claim(s, now, t1, premiumTrack: false), isTrue);
      expect(StudioPass.claim(s, now, t1, premiumTrack: false), isFalse);
      expect(s.collection.contains(t1.free.id), isTrue);
      expect(StudioPass.claim(s, now, t1, premiumTrack: true), isFalse);
      s.premium = true;
      expect(StudioPass.claim(s, now, t1, premiumTrack: true), isTrue);
      // Yeni sezonda ilerleme sıfırlanır, koleksiyon kalır.
      final later = StudioPass.seasonEnd(season).add(const Duration(days: 1));
      expect(StudioPass.xp(s, later), 0);
      expect(s.collection.contains(t1.free.id), isTrue);
    });
  });

  group('canlı etkinlikler (15)', () {
    test('gömülü takvim: yılbaşı ve 23 Nisan etkin', () {
      final all = LiveEvents.builtIn();
      expect(LiveEvents.activeAt(all, DateTime.utc(2026, 12, 25)).map((e) => e.titleKey), contains('ev_newyear'));
      expect(LiveEvents.activeAt(all, DateTime.utc(2027, 4, 23)).map((e) => e.titleKey), contains('ev_children'));
      expect(LiveEvents.activeAt(all, DateTime.utc(2027, 2, 20)).map((e) => e.titleKey), contains('ev_ramadan'));
      expect(LiveEvents.activeAt(all, DateTime.utc(2027, 10, 10)), isEmpty);
    });

    test('uzak yapılandırma ekler, kapatır; bozuk olan yok sayılır', () async {
      const remote = '{"v":1,"off":["summer"],"events":[{"id":"bahar27","start":"2027-03-20","end":"2027-03-27",'
          '"color":"FF2E9E78","title":{"tr":"Bahar Şenliği","en":"Spring Fest"}},{"id":"bad","start":"x"}]}';
      final m = LiveEvents.merge(remote);
      final spring = LiveEvents.activeAt(m, DateTime.utc(2027, 3, 21));
      expect(spring.single.title('tr', (k) => k), 'Bahar Şenliği');
      expect(spring.single.title('de', (k) => k), 'Spring Fest');
      expect(LiveEvents.activeAt(m, DateTime.utc(2027, 7, 10)), isEmpty);
      expect(LiveEvents.merge('{bozuk').length, LiveEvents.builtIn().length);
      expect(LiveEvents.merge('{"v":2}').length, LiveEvents.builtIn().length);
      final b = MemoryBackend();
      expect(await LiveEvents.store(b, 'değil json'), isFalse);
      expect(await LiveEvents.store(b, remote), isTrue);
      expect((await LiveEvents.load(b)).any((e) => e.id == 'bahar27'), isTrue);
    });
  });

  group('bulmaca yap (16)', () {
    test('Sudoku: tek çözüm, kod gidiş-dönüş, bozuk kod reddi', () {
      final p = SudokuPuzzle(_cells(_sudoku));
      expect(p.check(), PuzzleCheck.ok);
      final code = p.encode();
      expect(code.startsWith('SD-'), isTrue);
      expect(SudokuPuzzle.decode(code)!.cells, p.cells);
      expect(SudokuPuzzle.decode(code.toLowerCase())!.cells, p.cells);
      final broken = code.substring(0, code.length - 2) + (code.endsWith('A') ? 'BB' : 'AA');
      expect(SudokuPuzzle.decode(broken), isNull);
      // İpucu silinince birden çok çözüm.
      // Çözümde bütün 8 ve 9'lar silinirse ikisi yer değiştirebilir: 2 çözüm.
      final fewer = [for (final v in _cells(_solution)) v >= 8 ? 0 : v];
      expect(SudokuPuzzle.countSolutions(fewer), 2);
      expect(SudokuPuzzle(fewer).check(), PuzzleCheck.multiple);
      final bad = _cells(_sudoku)..[2] = 5; // satırda iki 5
      expect(SudokuPuzzle(bad).check(), PuzzleCheck.noSolution);
      expect(() => SudokuPuzzle(fewer).encode(), throwsStateError);
    });

    test('Nonogram: tek çözümlü resim kodlanır, belirsiz resim reddedilir', () {
      // Artı işareti tek çözümlüdür.
      final plus = [for (var i = 0; i < 25; i++) i ~/ 5 == 2 || i % 5 == 2];
      final p = NonogramPuzzle(5, 5, plus);
      expect(p.check(), PuzzleCheck.ok);
      expect(NonogramPuzzle.decode(p.encode())!.image, plus);
      // Çapraz iki nokta: ipuçları iki çözüme izin verir.
      final diag = List.filled(4, false)..[0] = true..[3] = true;
      expect(NonogramPuzzle(2, 2, diag).check(), PuzzleCheck.multiple);
      expect(NonogramPuzzle(3, 3, List.filled(9, false)).check(), PuzzleCheck.invalid);
    });

    test('Kelime avı: her sözcük tam bir kez; süzgeç', () {
      const g = 'KEDIXXXX'
          'XXXXXXXX'
          'XKUSXXXX'
          'XXXXXXXX'
          'XXXXXXXX'
          'XXXXXXXX'
          'XXXXXXXX'
          'XXXXXXXX';
      final letters = g.split('');
      expect(WordSearchPuzzle(8, letters, ['KEDI', 'KUS']).check(), PuzzleCheck.ok);
      final code = WordSearchPuzzle(8, letters, ['KEDI', 'KUS']).encode();
      expect(WordSearchPuzzle.decode(code)!.words, ['KEDI', 'KUS']);
      expect(WordSearchPuzzle(8, letters, ['BALIK']).check(), PuzzleCheck.noSolution);
      expect(WordSearchPuzzle(8, letters, ['XXX']).check(), PuzzleCheck.multiple);
      expect(WordSearchPuzzle(8, letters, ['SHIT']).check(), PuzzleCheck.blocked);
    });

    test('base32 ve CRC', () {
      final data = [0, 1, 2, 250, 255, 128, 77];
      expect(Base32.decode(Base32.encode(data))!.sublist(0, data.length), data);
      expect(PuzzleCode.unwrap('XX-'), isNull);
      expect(PuzzleCode.unwrap('SD-!!!!'), isNull);
    });
  });

  group('erişilebilirlik (17)', () {
    test('kart, taş ve kare adları', () {
      expect(A11yLabels('tr').card(Suit.hearts, 7), 'Kupa 7');
      expect(A11yLabels('tr').card(Suit.spades, 13), 'Maça Papaz');
      expect(A11yLabels('en').card(Suit.diamonds, 1), 'Ace of diamonds');
      expect(A11yLabels('tr').tile(0, 5), 'Kırmızı 5');
      expect(A11yLabels('tr').tile(0, 5, fakeOkey: true), 'Sahte okey');
      expect(A11yLabels('en').square(4, 3, piece: 0, white: true), 'e4: White king');
      expect(A11yLabels('tr').square(0, 0), 'a1: boş');
      expect(A11yLabels('tr').cell(2, 4, '7'), 'Satır 3, sütun 5: 7');
      for (final l in Strings.languages) {
        expect(A11yLabels(l).card(Suit.clubs, 12), isNot(contains('{')), reason: l);
        expect(A11yLabels(l).square(7, 7, piece: 5, white: false), isNot(contains('{')), reason: l);
      }
    });

    test('sesli komut: tr, en, ar, ja, kare ve çek/pas', () {
      final tr = VoiceCommandParser('tr');
      expect(tr.parse('kupa yedi at').toString(), 'play hearts 7');
      expect(tr.parse('maça papaz oyna').toString(), 'play spades 13');
      expect(tr.parse('karo 10').toString(), 'play diamonds 10');
      expect(tr.parse('çek')!.action, VoiceAction.draw);
      expect(tr.parse('pas')!.action, VoiceAction.pass);
      expect(tr.parse('e4')!.square, 'e4');
      expect(tr.parse('merhaba'), isNull);
      expect(VoiceCommandParser('en').parse('play the queen of spades').toString(), 'play spades 12');
      expect(VoiceCommandParser('en').parse('seven of hearts').toString(), 'play hearts 7');
      expect(VoiceCommandParser('ar').parse('سبعة كبة').toString(), 'play hearts 7');
      expect(VoiceCommandParser('ja').parse('ハートの7を出す').toString(), 'play hearts 7');
      expect(VoiceCommandParser('tr').example(), 'Kupa 7 at');
      expect(speechInput.available, isFalse);
    });

    test('renk körlüğü paletleri ayırt edilir', () {
      expect(A11yPalettes.pieces(ColorVision.none), isNull);
      for (final v in [ColorVision.deuteranopia, ColorVision.protanopia, ColorVision.tritanopia]) {
        final p = A11yPalettes.pieces(v)!;
        expect(p.toSet().length, p.length);
        expect(p.length, greaterThanOrEqualTo(8));
      }
    });
  });

  test('SaveData.ext gidiş-dönüş ve eski kayıt uyumu', () {
    final s = SaveData()..ext['x'] = {'a': 1, 'b': [1, 2]};
    final d = SaveData.decode(s.encode());
    expect(d.ext['x'], {'a': 1, 'b': [1, 2]});
    final old = SaveData.fromJson({'coins': 5});
    expect(old.ext, isEmpty);
  });
}
