import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/app/parental_gate.dart';

/// Ebeveyn kapısı: üç yanlıştan sonra 60 sn kilit (deneme yoluyla geçme yok).
void main() {
  var clock = DateTime(2026, 1, 1, 12);
  setUp(() {
    clock = DateTime(2026, 1, 1, 12);
    ParentalGateLock.now = () => clock;
    ParentalGateLock.reset();
  });

  test('kilit 60 sn sürer', () {
    expect(ParentalGateLock.locked, isFalse);
    ParentalGateLock.lock();
    expect(ParentalGateLock.locked, isTrue);
    clock = clock.add(const Duration(seconds: 59));
    expect(ParentalGateLock.locked, isTrue);
    clock = clock.add(const Duration(seconds: 2));
    expect(ParentalGateLock.locked, isFalse);
  });

  testWidgets('üç yanlış → kapı kapanır ve kilitlenir; kilitliyken doğru cevap da sorulmaz', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await parentalGateFor(context, 'tr'),
          child: const Text('aç'),
        ),
      ),
    ));
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    expect(find.textContaining('×'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      // 6..9 × 6..9 hiçbir zaman 1 değildir.
      await tester.tap(find.text('1'));
      await tester.tap(find.byIcon(Icons.check_rounded));
      await tester.pumpAndSettle();
    }
    expect(result, isFalse);
    expect(ParentalGateLock.locked, isTrue);

    result = null;
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('parental-gate-locked')), findsOneWidget);
    expect(find.textContaining('×'), findsNothing);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    clock = clock.add(const Duration(seconds: 61));
    await tester.tap(find.text('aç'));
    await tester.pumpAndSettle();
    expect(find.textContaining('×'), findsOneWidget);
  });
}
