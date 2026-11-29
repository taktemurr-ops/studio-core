// Çevrimiçi maçta hamlelerin sunucu zamanı (satranç saati gibi süreler).
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/app/game_api.dart';
import 'package:studio_core/online/online_service.dart';
import 'package:studio_core/online/online_testing.dart';

void main() {
  test('hamleler sunucu zamanıyla yazılır; iki istemci aynı zamanı görür', () async {
    final t = await OnlineTestTable.open(gameId: 'oyun-test', seats: 2, humans: 2);
    final a = OnlineMatchLink(t.matches[0]), b = OnlineMatchLink(t.matches[1]);
    expect(a, isA<ServerClockLink>());
    final t0 = a.serverNowMs;
    await a.send('s:0');
    t.advance(const Duration(seconds: 7));
    await b.send('12');
    t.advance(const Duration(milliseconds: 1500));
    await a.send('34');
    await Future<void>.delayed(Duration.zero);
    for (final l in [a, b]) {
      expect(l.moveServerMs(0), t0);
      expect(l.moveServerMs(1), t0 + 7000);
      expect(l.moveServerMs(2), t0 + 8500);
      expect(l.moveServerMs(3), isNull);
      expect(l.serverNowMs, t0 + 8500);
    }
  });
}
