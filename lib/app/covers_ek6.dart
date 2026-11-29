part of 'covers.dart';

/// 6. tur oyun kapakları (100×100 tuval).
bool _paintEk6Cover(Canvas c, GameCover cover, Color seed) {
  final v = cover.v;
  RRect box(Offset o, double w, double h, [double r = 4]) =>
      RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: w, height: h), Radius.circular(r));
  void glyph(String s, Offset o, double size, Color col) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size, color: col, fontWeight: FontWeight.w800, height: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  }

  switch (cover.kind) {
    case 'ek6destan': // Destan Kartları: yelpaze kartlar, tek gözlü dev, hilal
      _bg(c, seed, tint: const Color(0xFF3B2A4F));
      c.drawCircle(const Offset(78, 20), 9, _p(const Color(0xFFF1D58A)));
      c.drawCircle(const Offset(82, 17), 8, _p(const Color(0xFF3B2A4F)));
      for (var k = 0; k < 3; k++) {
        c.save();
        c.translate(50, 86);
        c.rotate((k - 1) * 0.32);
        final r = box(const Offset(0, -34), 30, 44, 4);
        _shadowRRect(c, r);
        c.drawRRect(r, _p(const [Color(0xFFB5452E), Color(0xFFE8D7B0), Color(0xFF2F6E73)][(k + v) % 3]));
        c.drawRRect(r, _stroke(const Color(0xFFD9A441), 1.6));
        c.restore();
      }
      // Tepegöz: ortadaki kartın üstünde tek göz
      c.drawCircle(const Offset(50, 50), 9, _p(const Color(0xFFF4F1EA)));
      c.drawCircle(const Offset(50, 50), 4.5, _p(const Color(0xFF7A2E1E)));
      c.drawCircle(const Offset(51.5, 48.5), 1.4, _p(Colors.white));
    case 'ek6bridge': // Köprü Ustası: iki yamaç, kafes köprü, gerilme renkleri, kamyon
      _bg(c, seed, tint: const Color(0xFF7FB7D9));
      c.drawPath(Path()..addPolygon(const [Offset(0, 58), Offset(22, 58), Offset(22, 100), Offset(0, 100)], true), _p(const Color(0xFF7A5C3E)));
      c.drawPath(Path()..addPolygon(const [Offset(78, 58), Offset(100, 58), Offset(100, 100), Offset(78, 100)], true), _p(const Color(0xFF7A5C3E)));
      c.drawRect(const Rect.fromLTWH(22, 84, 56, 16), _p(const Color(0xFF3F7FB0)));
      const top = [Offset(22, 58), Offset(36, 44), Offset(50, 40), Offset(64, 44), Offset(78, 58)];
      const deck = [Offset(22, 58), Offset(36, 58), Offset(50, 58), Offset(64, 58), Offset(78, 58)];
      const cols = [Color(0xFF4CAF50), Color(0xFFF2C94C), Color(0xFFE4572E), Color(0xFFF2C94C)];
      for (var i = 0; i < 4; i++) {
        c.drawLine(top[i], top[i + 1], _stroke(cols[(i + v) % 4], 3));
        c.drawLine(deck[i], deck[i + 1], _stroke(const Color(0xFF5B4636), 3.5));
        c.drawLine(deck[i], top[i + 1], _stroke(cols[(i + 1 + v) % 4], 2));
      }
      for (var i = 1; i < 4; i++) {
        c.drawLine(deck[i], top[i], _stroke(const Color(0xFF4CAF50), 2));
      }
      c.drawRRect(box(const Offset(42, 52), 14, 8, 2), _p(const Color(0xFFE76F51)));
      c.drawRRect(box(const Offset(48, 50), 6, 6, 1.5), _p(const Color(0xFFBFE3F2)));
      c.drawCircle(const Offset(38, 57), 2.4, _p(const Color(0xFF2B2B2B)));
      c.drawCircle(const Offset(47, 57), 2.4, _p(const Color(0xFF2B2B2B)));
    case 'ek6escape': // Kaçış Odası: kapı, asma kilit, anahtar, şifre çarkları
      _bg(c, seed, tint: const Color(0xFF2E3A46));
      c.drawRRect(box(const Offset(40, 54), 40, 66, 3), _p(const Color(0xFF8A5A36)));
      c.drawRRect(box(const Offset(40, 54), 32, 58, 2), _stroke(const Color(0xFF6A4228), 2));
      c.drawCircle(const Offset(54, 58), 2.6, _p(const Color(0xFFD9A441)));
      // asma kilit
      c.drawArc(Rect.fromCenter(center: const Offset(76, 44), width: 16, height: 18), math.pi, math.pi, false,
          _stroke(const Color(0xFFB0B7C0), 3));
      c.drawRRect(box(const Offset(76, 54), 22, 18, 3), _p(const Color(0xFFD9A441)));
      for (var k = 0; k < 3; k++) {
        c.drawRRect(box(Offset(69 + k * 7.0, 54), 6, 10, 1.5), _p(const Color(0xFF2E3A46)));
        glyph('${(k * 3 + v + 4) % 10}', Offset(69 + k * 7.0, 54), 7, Colors.white);
      }
      // anahtar
      c.drawCircle(const Offset(72, 80), 5, _stroke(const Color(0xFFF2C94C), 2.4));
      c.drawLine(const Offset(77, 80), const Offset(92, 80), _stroke(const Color(0xFFF2C94C), 2.4));
      c.drawLine(const Offset(88, 80), const Offset(88, 85), _stroke(const Color(0xFFF2C94C), 2.4));
    case 'ek6silk': // İpek Yolu Tüccarları: kum tepeleri, deve kervanı, ipek topları, sikke
      _bg(c, seed, tint: const Color(0xFFE0A458));
      c.drawCircle(const Offset(76, 22), 10, _p(const Color(0xFFFFE6A3)));
      c.drawPath(
          Path()
            ..moveTo(0, 70)
            ..quadraticBezierTo(30, 56, 60, 68)
            ..quadraticBezierTo(80, 74, 100, 64)
            ..lineTo(100, 100)
            ..lineTo(0, 100)
            ..close(),
          _p(const Color(0xFFC98A3E)));
      for (var k = 0; k < 3; k++) {
        final x = 18 + k * 24.0;
        c.drawOval(Rect.fromCenter(center: Offset(x, 60), width: 16, height: 9), _p(const Color(0xFF6B4A2E)));
        c.drawCircle(Offset(x - 2, 54), 3.5, _p(const Color(0xFF6B4A2E)));
        c.drawLine(Offset(x + 6, 60), Offset(x + 11, 52), _stroke(const Color(0xFF6B4A2E), 3));
        c.drawCircle(Offset(x + 12, 50), 2.6, _p(const Color(0xFF6B4A2E)));
        c.drawLine(Offset(x - 5, 63), Offset(x - 5, 72), _stroke(const Color(0xFF6B4A2E), 2));
        c.drawLine(Offset(x + 5, 63), Offset(x + 5, 72), _stroke(const Color(0xFF6B4A2E), 2));
        c.drawRRect(box(Offset(x - 1, 55), 8, 6, 2),
            _p(const [Color(0xFFB5452E), Color(0xFF2F6E73), Color(0xFF7B4FA0)][(k + v) % 3]));
      }
      for (var k = 0; k < 3; k++) {
        c.drawCircle(Offset(20 + k * 7.0, 86 - k * 2.0), 5, _p(const Color(0xFFF2C94C)));
        c.drawCircle(Offset(20 + k * 7.0, 86 - k * 2.0), 5, _stroke(const Color(0xFFB8860B), 1));
      }
    case 'ek6knuckle': // Aşık Oyunu: dört aşık kemiği (dört yüz), nişan çizgisi
      _bg(c, seed, tint: const Color(0xFF6E8B5A));
      c.drawLine(const Offset(10, 30), const Offset(90, 30), _stroke(const Color(0x99F4F1EA), 1.5));
      void knuckle(Offset o, double a, int face) {
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(a);
        final body = Path()
          ..moveTo(-12, -5)
          ..quadraticBezierTo(-14, -11, -6, -9)
          ..quadraticBezierTo(0, -4, 6, -9)
          ..quadraticBezierTo(14, -11, 12, -5)
          ..quadraticBezierTo(15, 4, 8, 9)
          ..quadraticBezierTo(0, 6, -8, 9)
          ..quadraticBezierTo(-15, 4, -12, -5)
          ..close();
        c.drawShadow(body, Colors.black, 2, false);
        c.drawPath(body, _p(const Color(0xFFF1E6CF)));
        c.drawPath(body, _stroke(const Color(0xFFB59A6E), 1.2));
        switch (face % 4) {
          case 0:
            c.drawOval(const Rect.fromLTWH(-4, -3, 8, 6), _p(const Color(0xFFC9B48D)));
          case 1:
            c.drawLine(const Offset(-6, 0), const Offset(6, 0), _stroke(const Color(0xFFB59A6E), 2));
          case 2:
            c.drawCircle(Offset.zero, 2.5, _p(const Color(0xFFB5452E)));
          default:
            c.drawPath(Path()..addPolygon(const [Offset(-4, 3), Offset(0, -4), Offset(4, 3)], true), _p(const Color(0xFFC9B48D)));
        }
        c.restore();
      }
      knuckle(const Offset(28, 52), -0.3, v);
      knuckle(const Offset(66, 48), 0.4, v + 1);
      knuckle(const Offset(40, 78), 0.1, v + 2);
      knuckle(const Offset(74, 78), -0.5, v + 3);
      c.drawCircle(const Offset(50, 20), 6, _p(const Color(0xFFB5452E)));
      c.drawCircle(const Offset(50, 20), 6, _stroke(Colors.white, 1.2));
    case 'ek6marble': // Ebru Sanatı: suda dalgalı renk katmanları, damla, tarak izi
      _bg(c, seed, tint: const Color(0xFF1F4E6B));
      const cols = [Color(0xFFE76F51), Color(0xFFF4E3B2), Color(0xFF2A9D8F), Color(0xFFE9C46A), Color(0xFF8E5AA8)];
      for (var k = 0; k < 5; k++) {
        final y = 18.0 + k * 16;
        final p = Path()..moveTo(0, y);
        for (var x = 0; x <= 100; x += 10) {
          p.quadraticBezierTo(x + 5.0, y + ((x ~/ 10 + k + v).isEven ? -9 : 9), x + 10.0, y);
        }
        p
          ..lineTo(100, y + 14)
          ..lineTo(0, y + 14)
          ..close();
        c.drawPath(p, _p(cols[(k + v) % 5].withValues(alpha: 0.85)));
      }
      for (final (o, r) in const [(Offset(30, 40), 9.0), (Offset(66, 62), 11.0)]) {
        c.drawCircle(o, r, _p(const Color(0xFFF4F1EA)));
        c.drawCircle(o, r * 0.6, _p(const Color(0xFFB5452E)));
        c.drawCircle(o, r * 0.25, _p(const Color(0xFFF4F1EA)));
      }
    case 'ek6street': // Mahalle Futbolu: asfalt, tebeşir kale, iki taş direk, top, iki oyuncu
      _bg(c, seed, tint: const Color(0xFF5E6670));
      c.drawRect(const Rect.fromLTWH(0, 70, 100, 30), _p(const Color(0xFF4A5058)));
      c.drawLine(const Offset(50, 0), const Offset(50, 100), _stroke(const Color(0x88FFFFFF), 1.6));
      c.drawCircle(const Offset(50, 50), 13, _stroke(const Color(0x88FFFFFF), 1.6));
      for (final x in const [6.0, 94.0]) {
        c.drawRRect(box(Offset(x, 36), 8, 6, 2), _p(const Color(0xFFB0A48F)));
        c.drawRRect(box(Offset(x, 64), 8, 6, 2), _p(const Color(0xFFB0A48F)));
      }
      void kid(Offset o, Color shirt) {
        c.drawCircle(o + const Offset(0, -9), 4.5, _p(const Color(0xFFE0B48A)));
        c.drawRRect(box(o, 10, 12, 3), _p(shirt));
        c.drawLine(o + const Offset(-3, 6), o + const Offset(-5, 14), _stroke(const Color(0xFF2B2B2B), 2.4));
        c.drawLine(o + const Offset(3, 6), o + const Offset(6, 13), _stroke(const Color(0xFF2B2B2B), 2.4));
      }
      kid(const Offset(32, 48), v.isEven ? const Color(0xFFE4572E) : const Color(0xFF2F80ED));
      kid(const Offset(70, 54), v.isEven ? const Color(0xFF2F80ED) : const Color(0xFFE4572E));
      c.drawCircle(const Offset(46, 66), 5, _p(Colors.white));
      c.drawCircle(const Offset(46, 66), 5, _stroke(const Color(0xFF2B2B2B), 1));
      c.drawCircle(const Offset(46, 66), 1.8, _p(const Color(0xFF2B2B2B)));
    case 'ek6wordtrip': // Sözcük Gezgini: çapraz harf ızgarası, pusula, uçak izi
      _bg(c, seed, tint: const Color(0xFF3D8BB8));
      final path = Path()
        ..moveTo(10, 86)
        ..quadraticBezierTo(40, 50, 88, 18);
      c.drawPath(path, _stroke(const Color(0x88FFFFFF), 1.6));
      const cells = [(1, 0), (1, 1), (1, 2), (1, 3), (0, 1), (2, 1), (3, 1), (3, 2)];
      const word = 'ROMA';
      for (var i = 0; i < cells.length; i++) {
        final (x, y) = cells[i];
        final o = Offset(24 + x * 15.0, 30 + y * 15.0);
        c.drawRRect(box(o, 13, 13, 2.5), _p(const Color(0xFFF4F1EA)));
        if (x == 1) glyph(word[y], o, 8, const Color(0xFF1F4E6B));
      }
      c.drawCircle(const Offset(78, 74), 12, _p(const Color(0xFFF4F1EA)));
      c.drawCircle(const Offset(78, 74), 12, _stroke(const Color(0xFFD9A441), 2));
      c.drawPath(Path()..addPolygon(const [Offset(78, 64), Offset(81, 74), Offset(78, 84), Offset(75, 74)], true), _p(const Color(0xFFB5452E)));
    case 'ek6palace': // Hafıza Sarayı: sütunlu saray, odalarda parlayan eşyalar, yol
      _bg(c, seed, tint: const Color(0xFF4B3F72));
      c.drawPath(Path()..addPolygon(const [Offset(12, 34), Offset(50, 12), Offset(88, 34)], true), _p(const Color(0xFFE8DCC2)));
      c.drawRect(const Rect.fromLTWH(14, 34, 72, 6), _p(const Color(0xFFD5C6A6)));
      for (var k = 0; k < 5; k++) {
        c.drawRect(Rect.fromLTWH(18 + k * 15.0, 40, 6, 38), _p(const Color(0xFFE8DCC2)));
      }
      c.drawRect(const Rect.fromLTWH(10, 78, 80, 6), _p(const Color(0xFFD5C6A6)));
      const items = [Color(0xFFF2C94C), Color(0xFFE76F51), Color(0xFF2A9D8F), Color(0xFF8ECAE6)];
      for (var k = 0; k < 4; k++) {
        final o = Offset(28.5 + k * 15.0, 58);
        c.drawCircle(o, 5.5, _p(items[(k + v) % 4].withValues(alpha: 0.35)));
        c.drawCircle(o, 3, _p(items[(k + v) % 4]));
        glyph('${k + 1}', o + const Offset(0, -11), 6, const Color(0xFFF4F1EA));
      }
      c.drawLine(const Offset(28.5, 92), const Offset(73.5, 92), _stroke(const Color(0xFFF2C94C), 1.6));
    case 'ek6beat': // Beat Yapıcı: 4×8 adım ızgarası, açık hücreler, oynatma çizgisi
      _bg(c, seed, tint: const Color(0xFF1E1B2E));
      const rows = [Color(0xFFE4572E), Color(0xFFF2C94C), Color(0xFF2A9D8F), Color(0xFF8E5AA8)];
      const on = [
        [0, 4],
        [2, 6],
        [0, 1, 2, 3, 4, 5, 6, 7],
        [3, 7]
      ];
      for (var r = 0; r < 4; r++) {
        for (var s = 0; s < 8; s++) {
          final lit = on[r].contains((s + v) % 8);
          c.drawRRect(box(Offset(14 + s * 10.3, 26 + r * 14.0), 8.5, 11, 2),
              _p(lit ? rows[r] : const Color(0xFF34304A)));
        }
      }
      final px = 14 + ((v + 2) % 8) * 10.3;
      c.drawRect(Rect.fromLTWH(px - 5, 18, 10, 64), _p(const Color(0x33FFFFFF)));
      c.drawPath(Path()..addPolygon(const [Offset(42, 86), Offset(42, 96), Offset(51, 91)], true), _p(const Color(0xFFF4F1EA)));
    case 'ek6talemaker': // Masal Yapıcı: açık kitap, kale, yıldız, karakter
      _bg(c, seed, tint: const Color(0xFF6FA8DC));
      for (final o in const [Offset(18, 16), Offset(84, 22), Offset(70, 10)]) {
        c.drawCircle(o, 2, _p(const Color(0xFFFFF3B0)));
      }
      final left = Path()
        ..moveTo(50, 78)
        ..quadraticBezierTo(30, 70, 10, 76)
        ..lineTo(10, 46)
        ..quadraticBezierTo(30, 40, 50, 48)
        ..close();
      final right = Path()
        ..moveTo(50, 78)
        ..quadraticBezierTo(70, 70, 90, 76)
        ..lineTo(90, 46)
        ..quadraticBezierTo(70, 40, 50, 48)
        ..close();
      c.drawPath(left, _p(const Color(0xFFFFF8E7)));
      c.drawPath(right, _p(const Color(0xFFFFF1D6)));
      c.drawLine(const Offset(50, 48), const Offset(50, 78), _stroke(const Color(0xFFC9A27A), 1.5));
      for (var k = 0; k < 3; k++) {
        c.drawLine(Offset(58, 54.0 + k * 6), Offset(82, 54.0 + k * 6), _stroke(const Color(0xFFC9B48D), 1.4));
      }
      // kale (sol sayfadan yükselir)
      c.drawRect(const Rect.fromLTWH(20, 28, 20, 20), _p(const Color(0xFFE76F51)));
      for (var k = 0; k < 3; k++) {
        c.drawRect(Rect.fromLTWH(20 + k * 8.0, 23, 4, 5), _p(const Color(0xFFE76F51)));
      }
      c.drawRect(const Rect.fromLTWH(27, 38, 6, 10), _p(const Color(0xFF7A3B2E)));
      c.drawLine(const Offset(30, 23), const Offset(30, 12), _stroke(const Color(0xFF5B4636), 1.2));
      c.drawPath(Path()..addPolygon(const [Offset(30, 12), Offset(38, 15), Offset(30, 18)], true),
          _p(v.isEven ? const Color(0xFFF2C94C) : const Color(0xFF2A9D8F)));
      // karakter
      c.drawCircle(const Offset(70, 32), 6, _p(const Color(0xFFE0B48A)));
      c.drawPath(Path()..addPolygon(const [Offset(62, 48), Offset(70, 36), Offset(78, 48)], true), _p(const Color(0xFF8E5AA8)));
    case 'ek6shadow': // Köylüler ve Gölgeler: köy evleri, ay, uzayan gölgeler, fener
      _bg(c, seed, tint: const Color(0xFF22284A));
      c.drawCircle(const Offset(74, 22), 11, _p(const Color(0xFFE8E0C8)));
      for (var k = 0; k < 3; k++) {
        final x = 14 + k * 26.0;
        c.drawRect(Rect.fromLTWH(x, 54, 20, 18), _p(const Color(0xFF5B4E6E)));
        c.drawPath(Path()..addPolygon([Offset(x - 3, 54), Offset(x + 10, 42), Offset(x + 23, 54)], true), _p(const Color(0xFF3B3150)));
        c.drawRect(Rect.fromLTWH(x + 7, 59, 6, 6), _p(k == (v % 3) ? const Color(0xFFF2C94C) : const Color(0xFF2A2440)));
      }
      c.drawRect(const Rect.fromLTWH(0, 72, 100, 28), _p(const Color(0xFF2E3A2E)));
      for (var k = 0; k < 4; k++) {
        final x = 18 + k * 20.0;
        c.drawCircle(Offset(x, 80), 3.5, _p(const Color(0xFF14121E)));
        c.drawRRect(box(Offset(x, 88), 7, 9, 2), _p(const Color(0xFF14121E)));
        c.drawLine(Offset(x, 93), Offset(x + 10, 99), _stroke(const Color(0x66000000), 4));
      }
      c.drawCircle(const Offset(38, 80), 1, _p(const Color(0xFFE4572E)));
      c.drawCircle(const Offset(40, 80), 1, _p(const Color(0xFFE4572E)));
    default:
      return false;
  }
  return true;
}
