/// Oyun motorlarının tema kancası: merkezin yeni tasarım paleti ve oyuncunun
/// turnuva kozmetikleri (trophies/{uid}.cosmetics: masa, kart arkası).
///
/// Yeni tasarımlı kabuk ([ApprovedHubShell]) açılışta [GameSkin.current]'i
/// merkez paletiyle kurar, kozmetikler yüklenince günceller. Motorlar
/// (kart-motoru, masa-motoru …) yalnız görünüm için okur; kural, puan ve oyun
/// akışı değişmez. Tanımlı değilse (eski görünüm, testler) motor kendi
/// varsayılan renklerini kullanır.
library;

import 'package:flutter/painting.dart';

class GameSkin {
  /// Masa/çuha zemini (açık, orta, koyu) — merkez paletinden.
  final List<Color> felt;

  /// Kakma / süsleme / vurgu rengi (merkezin düğme rengi).
  final Color trim;

  /// Tahta ve masa çerçevesi (açık, koyu).
  final List<Color> frame;

  /// Kozmetik kart arkası (iki renk) ve deseni; yoksa oyunun kendi sırtı.
  final List<Color>? cardBack;
  final int? backPattern;

  /// "Altın masa" kozmetiği: altın çerçeve ve kakma.
  final bool goldTable;

  /// Oyuncunun sahip olduğu kozmetik kimlikleri.
  final Set<String> cosmetics;

  /// Zengin görsel paketli merkez (tasarımdaki oyun ekranı): sade çuha
  /// (kenarsız, ortada soluk maça) ve alt araç çubuğu (Yeni, İpucu, Geri Al…).
  final bool plainTable;
  final bool toolbar;

  const GameSkin({
    required this.felt,
    required this.trim,
    required this.frame,
    this.cardBack,
    this.backPattern,
    this.goldTable = false,
    this.cosmetics = const {},
    this.plainTable = false,
    this.toolbar = false,
  });

  /// Kabuğun kurduğu geçerli tema (uygulamada tek merkez çalışır).
  static GameSkin? current;

  static const gold = [Color(0xFFF2D38A), Color(0xFF9A7426)];

  /// Merkez paletinden (zemin degradesi, vurgu) ve kozmetiklerden tema kurar.
  factory GameSkin.of({required List<Color> background, required Color accent, Iterable<String> cosmetics = const [], bool rich = false}) {
    final set = cosmetics.toSet();
    final bg = background.isEmpty ? const [Color(0xFF1C6143)] : background;
    final mid = bg[bg.length ~/ 2];
    final felt = [Color.lerp(mid, const Color(0xFFFFFFFF), 0.12)!, mid, Color.lerp(bg.last, const Color(0xFF000000), 0.35)!];
    final goldTable = set.contains('table_gold');
    final frame = goldTable ? gold : [Color.lerp(accent, const Color(0xFF5A3A22), 0.55)!, Color.lerp(accent, const Color(0xFF000000), 0.7)!];
    List<Color>? back;
    int? pattern;
    // Öncelik: yıldız > gümüş > bronz.
    if (set.contains('cardback_star')) {
      back = const [Color(0xFF1E2A5A), Color(0xFFF2D38A)];
      pattern = 7;
    } else if (set.contains('cardback_silver')) {
      back = const [Color(0xFF5E6873), Color(0xFFDDE3EA)];
      pattern = 3;
    } else if (set.contains('cardback_bronze')) {
      back = const [Color(0xFF6E3E1C), Color(0xFFD69A5C)];
      pattern = 0;
    }
    return GameSkin(
      felt: felt,
      trim: goldTable ? gold.first : accent,
      frame: frame,
      cardBack: back,
      backPattern: pattern,
      goldTable: goldTable,
      cosmetics: set,
      plainTable: rich,
      toolbar: rich,
    );
  }
}
