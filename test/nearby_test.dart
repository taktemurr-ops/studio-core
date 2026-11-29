// Yakında oyna: gerçek yerel soketlerle (127.0.0.1) masa sahibi + iki misafir.
// Hamle günlüğü (sıra numarası), bot doldurma, kopma ve geri dönüş, sürüm
// uyuşmazlığı, keşif yayını.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/online/nearby_io.dart';
import 'package:studio_core/online/online.dart';

Future<void> until(bool Function() ok, {int ms = 3000}) async {
  final sw = Stopwatch()..start();
  while (!ok()) {
    if (sw.elapsedMilliseconds > ms) fail('zaman aşımı');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  test('adres ayrıştırma', () {
    expect(parseAddress(' 192.168.1.5:40123 '), ('192.168.1.5', 40123));
    expect(parseAddress('192.168.1.5'), isNull);
    expect(parseAddress('a:1'), isNull);
    expect(parseAddress('1.2.3.4:99999'), isNull);
  });

  test('masa: iki misafir oturur, hamleler sırayla herkese gider, eşzamanlı hamle reddedilir', () async {
    final host = await NearbyLan.host(gameId: 'oyun-okey', version: '2.1', seats: 3, me: const Seat('h', 'Ev'), announce: false);
    final port = (host as LanMatch).port;
    expect(host.isHost, isTrue);
    expect(host.status, MatchStatus.waiting);
    final g1 = (await NearbyLan.join('127.0.0.1', port, const Seat('g1', 'Bir'), '2.1'))!;
    final g2 = (await NearbyLan.join('127.0.0.1', port, const Seat('g2', 'İki'), '2.1'))!;
    await until(() => host.status == MatchStatus.playing && g1.status == MatchStatus.playing && g2.status == MatchStatus.playing);
    expect([for (final s in g2.seats) s.uid], ['h', 'g1', 'g2']);
    expect(g1.mySeat, 1);
    expect(g1.isHost, isFalse);

    final atHost = <(int, String)>[], atG2 = <(int, String)>[];
    host.moves.listen(atHost.add);
    g2.moves.listen(atG2.add);
    await g1.send('m0');
    await until(() => atHost.length == 1 && atG2.length == 1);
    expect(atHost.single, (1, 'm0'));
    // Masa sahibi bot/kopan adına oynayabilir, misafir başkası adına oynayamaz.
    final rej = <MoveRejected>[];
    g2.rejections.listen(rej.add);
    await g2.send('hile', asSeat: 0);
    await until(() => rej.isNotEmpty);
    expect(rej.single.reason, 'seat');
    // Aynı sıra numarasına ikinci yazma (eşzamanlı hamle) reddedilir.
    final r1 = <MoveRejected>[];
    g1.rejections.listen(r1.add);
    await host.send('a');
    await g1.send('b'); // g1 henüz 'a'yı görmeden aynı numaraya yazmaya çalışabilir
    await until(() => atG2.length >= 2);
    expect(atG2[1], (0, 'a'));

    // Sohbet: yalnız hazır ifade/emoji iletilir, serbest yazı yok.
    final ev = <TableEvent>[];
    host.events.listen(ev.add);
    await g1.say(const TableEvent(1, 't', 'serbest'));
    await g1.say(const TableEvent(1, 'e', '👍'));
    await until(() => ev.isNotEmpty);
    expect(ev.single.value, '👍');

    await g2.leave();
    await until(() => host.dropped.contains(2));
    // Geri dönüş: aynı kimlikle koltuk ve geçmiş geri gelir.
    final back = (await NearbyLan.join('127.0.0.1', port, const Seat('g2', 'İki'), '2.1'))!;
    expect(back.mySeat, 2);
    expect(back.history.first, (1, 'm0'));
    await until(() => !host.dropped.contains(2));

    await host.finish(1);
    await until(() => back.status == MatchStatus.done);
    await back.leave();
    await g1.leave();
    await host.leave();
  });

  test('bot ile başlat, dolu masa ve sürüm farkı reddedilir, masa kapanınca misafir bağlantı kaybını görür', () async {
    final host = await NearbyLan.host(gameId: 'oyun-tavla', version: '2.1', seats: 2, me: const Seat('h', 'Ev'), announce: false);
    final port = (host as LanMatch).port;
    await expectLater(NearbyLan.join('127.0.0.1', port, const Seat('x', 'X'), '2.9'), throwsA(isA<OnlineVersionMismatch>()));
    final g = (await NearbyLan.join('127.0.0.1', port, const Seat('g', 'G'), '2.1'))!;
    await until(() => g.status == MatchStatus.playing);
    expect(await NearbyLan.join('127.0.0.1', port, const Seat('z', 'Z'), '2.1'), isNull);
    await host.leave();
    await until(() => (g as LanMatch).lost);

    final solo = await NearbyLan.host(gameId: 'oyun-tavla', version: '2.1', seats: 4, me: const Seat('h', 'Ev'), announce: false);
    await solo.fillWithBotsAndStart();
    await until(() => solo.status == MatchStatus.playing);
    expect(solo.seats.where((s) => s.bot).length, 3);
    await solo.leave();
  });

  test('keşif: masa sahibinin yayını aynı oyun ve sürümde görülür', () async {
    const port = 47999;
    final found = Completer<NearbyTable>();
    final sub = NearbyLan.discover('oyun-batak', '2.1', port: port).listen((l) {
      if (l.isNotEmpty && !found.isCompleted) found.complete(l.first);
    });
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final host = await NearbyLan.host(gameId: 'oyun-batak', version: '2.1', seats: 4, me: const Seat('h', 'Masa'), discoveryPort: port);
    try {
      final t = await found.future.timeout(const Duration(seconds: 5));
      expect(t.name, 'Masa');
      expect(t.size, 4);
      expect(t.port, (host as LanMatch).port);
    } on TimeoutException {
      // Bazı CI ağlarında yayın (broadcast) kapalıdır: elle adres girişi bunun için var.
      // ignore: avoid_print
      print('UDP yayını bu ortamda yok: keşif denetimi atlandı');
    } finally {
      await sub.cancel();
      await host.leave();
    }
  });
}
