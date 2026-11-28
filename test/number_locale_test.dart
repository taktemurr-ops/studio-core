import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/apps/apps.dart';

void main() {
  tearDown(() => NumberLocale.lang = 'en');

  test('parseNumber: binlik ayırıcılar, Arapça-Hint ve Farsça rakamlar', () {
    expect(parseNumber('1.234,5'), 1234.5);
    expect(parseNumber('1,234.5'), 1234.5);
    expect(parseNumber('1.000.000'), 1000000);
    expect(parseNumber('1,000,000'), 1000000);
    expect(parseNumber('1 000 000,25'), 1000000.25);
    expect(parseNumber('١٢٫٥'), 12.5);
    expect(parseNumber('١٬٢٣٤٫٥'), 1234.5);
    expect(parseNumber('۱۲۳'), 123);
    expect(parseNumber('−5,5'), -5.5);
    expect(parseNumber('2,5'), 2.5);
    expect(parseNumber('0.125'), 0.125);
    expect(parseNumber(''), isNull);
    expect(parseNumber('abc'), isNull);
  });

  test('parseNumber: tek ayırıcı + 3 rakam yerel ayara göre', () {
    NumberLocale.lang = 'en';
    expect(parseNumber('1.000'), 1.0);
    expect(parseNumber('1,000'), 1000);
    NumberLocale.lang = 'tr';
    expect(parseNumber('1.000'), 1000);
    expect(parseNumber('1,000'), 1.0);
    expect(parseNumber('0.125'), 0.125);
    expect(parseNumber('2.5'), 2.5);
  });

  test('formatNumber yerel ondalık ayırıcıyla', () {
    expect(formatNumber(2.5), '2.5');
    NumberLocale.lang = 'tr';
    expect(formatNumber(2.5), '2,5');
    expect(formatNumber(1e-9), '1,0000e-9');
    expect(12.345.toStringAsFixed(2).dec, '12,35');
    expect(parseNumber(formatNumber(1234.5)), 1234.5);
    NumberLocale.lang = 'ja';
    expect(formatNumber(2.5), '2.5');
  });

  testWidgets('AppResult: sayı RTL dilde soldan sağa, büyük değer kırılmaz', (t) async {
    await t.pumpWidget(MaterialApp(
      home: AppLook(
        style: const ApprovedHubStyle(),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: SizedBox(width: 240, child: AppResult(label: 'هجري', value: '19.06.1448 AH', lang: 'ar', big: true))),
        ),
      ),
    ));
    final txt = t.widget<Text>(find.text('19.06.1448 AH'));
    expect(txt.textDirection, TextDirection.ltr);
    expect(txt.maxLines, 1);
    expect(find.byType(FittedBox), findsOneWidget);
  });
}
