/// Erişilebilirlik paketi (EK6 madde 17).
///
/// * Ekran okuyucu (TalkBack/VoiceOver): kart, taş ve tahta karesi adları
///   33 dilde ([A11yLabels]); motorlar `Semantics(label: ...)` ile kullanır.
/// * Sesli komut: "kupa yedi at", "seven of hearts", "çek", "pas" gibi
///   cümleleri ayrıştırır ([VoiceCommandParser]). Konuşmayı yazıya çeviren
///   katman cihazın konuşma tanımasıdır ([SpeechInput]); yoksa özellik gizli.
/// * Disleksi dostu yazı, yüksek karşıtlık, büyük dokunma hedefi ve renk
///   körlüğü paletleri bütün oyunlara [A11yScope] ile uygulanır.
library;

import 'package:flutter/material.dart';

import 'prefs.dart';
import 'xp_texts.dart';

enum Suit { hearts, diamonds, clubs, spades }

class A11yLabels {
  final String lang;
  const A11yLabels(this.lang);

  /// Liste öğesinin görünen adı ('/' sonrası konuşma eş anlamlıları).
  List<String> _list(String key) => xpTx(key, lang).split(',').map((e) => e.split('/').first.trim()).toList();

  String suit(Suit s) => _list('v_suits')[s.index];

  /// 1 = As, 11 = Vale, 12 = Kız, 13 = Papaz; diğerleri rakamla.
  String rank(int r) {
    final names = _list('v_ranks');
    switch (r) {
      case 1:
      case 14:
        return names[0];
      case 11:
        return names[1];
      case 12:
        return names[2];
      case 13:
        return names[3];
    }
    return '$r';
  }

  String card(Suit s, int r) => xpTx('v_card_fmt', lang, {'suit': suit(s), 'rank': rank(r)});

  String joker() => xpTx('v_joker', lang);

  /// Okey taşı: renk 0 kırmızı, 1 mavi, 2 siyah, 3 sarı.
  String tile(int color, int n, {bool fakeOkey = false}) =>
      fakeOkey ? xpTx('v_fake_okey', lang) : xpTx('v_tile_fmt', lang, {'color': _list('v_colors')[color % 4], 'n': n});

  /// Satranç/dama karesi: [file] 0..7 (a..h), [rank] 0..7 (1..8).
  /// [piece] 0 şah .. 5 piyon, [white] taş rengi; boş kare için piece null.
  String square(int file, int rank, {int? piece, bool white = true}) {
    final sq = '${String.fromCharCode(97 + file)}${rank + 1}';
    if (piece == null) return xpTx('v_square_fmt', lang, {'sq': sq, 'p': xpTx('v_empty', lang)});
    final p = '${_list('v_sides')[white ? 0 : 1]} ${_list('v_chess')[piece]}';
    return xpTx('v_square_fmt', lang, {'sq': sq, 'p': p});
  }

  /// Genel ızgara hücresi (bulmaca): "Satır 3, sütun 5: 7".
  String cell(int row, int col, String value) =>
      xpTx('v_cell_fmt', lang, {'r': row + 1, 'c': col + 1, 'v': value.isEmpty ? xpTx('v_empty', lang) : value});
}

enum VoiceAction { play, draw, pass }

class VoiceCommand {
  final VoiceAction action;
  final Suit? suit;
  final int? rank;

  /// Tahta oyunları için kare adı ("e4").
  final String? square;
  const VoiceCommand(this.action, {this.suit, this.rank, this.square});

  @override
  String toString() => '${action.name} ${suit?.name ?? ''} ${rank ?? ''} ${square ?? ''}'.trim();
}

class VoiceCommandParser {
  final String lang;
  VoiceCommandParser(this.lang);

  static const _noSpaces = {'ja', 'ko', 'zh', 'th'};

  List<String> _list(String key, [String? l]) =>
      xpTx(key, l ?? lang).split(',').map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty).toList();

  /// [w] metinde geçiyor mu: boşluklu dillerde sözcük başı eşleşmesi.
  bool _has(String text, String w, {bool whole = false}) {
    if (w.isEmpty) return false;
    if (_noSpaces.contains(lang)) return text.contains(w);
    final end = whole ? r'($|[\s,.!?])' : '';
    return RegExp('(^|[\\s,.!?])${RegExp.escape(w)}$end', unicode: true).hasMatch(text);
  }

  int? _rank(String text) {
    final sq = RegExp(r'\b([a-h])\s?([1-8])\b').firstMatch(text);
    final digits = RegExp(r'\d{1,2}').allMatches(sq == null ? text : text.replaceRange(sq.start, sq.end, ''));
    for (final m in digits) {
      final v = int.parse(m.group(0)!);
      if (v >= 1 && v <= 13) return v;
    }
    final names = _list('v_ranks');
    const values = [1, 11, 12, 13];
    for (var i = 0; i < names.length && i < 4; i++) {
      for (final alt in names[i].split('/')) {
        if (_has(text, alt, whole: true)) return values[i];
      }
    }
    final nums = _list('v_nums');
    // Uzun sözcükler önce ("on bir" yerine "on" yakalanmasın diye).
    final order = [for (var i = 0; i < nums.length; i++) i]..sort((a, b) => nums[b].length.compareTo(nums[a].length));
    for (final i in order) {
      if (_has(text, nums[i], whole: true)) return i + 1;
    }
    return null;
  }

  VoiceCommand? parse(String heard) {
    final text = heard.toLowerCase().trim();
    if (text.isEmpty) return null;
    final suits = _list('v_suits');
    Suit? suit;
    for (var i = 0; i < suits.length && i < 4; i++) {
      for (final alt in suits[i].split('/')) {
        if (_has(text, alt)) suit = Suit.values[i];
      }
    }
    final rank = _rank(text);
    final sq = RegExp(r'\b([a-h])\s?([1-8])\b').firstMatch(text);
    if (suit != null && rank != null) return VoiceCommand(VoiceAction.play, suit: suit, rank: rank);
    if (sq != null) return VoiceCommand(VoiceAction.play, square: '${sq.group(1)}${sq.group(2)}');
    for (final w in _list('v_draw')) {
      if (_has(text, w, whole: true)) return const VoiceCommand(VoiceAction.draw);
    }
    for (final w in _list('v_pass')) {
      if (_has(text, w, whole: true)) return const VoiceCommand(VoiceAction.pass);
    }
    return null;
  }

  /// Ayar ekranındaki örnek cümle ("Kupa 7 at").
  String example() {
    final a = A11yLabels(lang);
    final play = xpTx('v_play', lang).split(',').first.trim();
    return xpTx('v_example_fmt', lang, {'card': a.card(Suit.hearts, 7), 'verb': play});
  }
}

/// Konuşma tanıma kaynağı. Cihazda yoksa [available] false; ayar gizlenir.
abstract class SpeechInput {
  /// Eklenti bu yapıda ve platformda var mı (izin istemeden bilinir).
  bool get available;

  /// Mikrofon ve konuşma tanıma iznini ister, tanıyıcıyı hazırlar. Kullanıcı
  /// sesli komutu Erişilebilirlik ayarından açınca bir kez çağrılır.
  Future<bool> prepare();

  /// Birkaç saniye dinler, duyduğunu yazı olarak verir (cihazda tanıma
  /// önceliklidir). Duyulmadıysa null.
  Future<String?> listen(String lang);
}

/// Varsayılan: konuşma tanıma yok (eklenti bağlanınca değiştirilir).
SpeechInput speechInput = const _NoSpeech();

class _NoSpeech implements SpeechInput {
  const _NoSpeech();
  @override
  bool get available => false;
  @override
  Future<bool> prepare() async => false;
  @override
  Future<String?> listen(String lang) async => null;
}

class A11yPalettes {
  /// Renk körlüğü türüne göre ayırt edilebilir taş/kart renkleri.
  /// Okabe–Ito paleti kırmızı–yeşil türleri için; mavi–sarı (tritanopi) için
  /// kırmızı/turkuaz/siyah/pembe ayrımı.
  static List<Color>? pieces(ColorVision v) => switch (v) {
        ColorVision.none => null,
        ColorVision.deuteranopia || ColorVision.protanopia => const [
            Color(0xFFE69F00), Color(0xFF56B4E9), Color(0xFF009E73), Color(0xFFF0E442),
            Color(0xFF0072B2), Color(0xFFD55E00), Color(0xFFCC79A7), Color(0xFF000000),
          ],
        ColorVision.tritanopia => const [
            Color(0xFFD7263D), Color(0xFF1B998B), Color(0xFF2E294E), Color(0xFFF46036),
            Color(0xFFC5D86D), Color(0xFF8E7DBE), Color(0xFF6B4226), Color(0xFFFFFFFF),
          ],
      };
}

/// Uygulama ağacına erişilebilirlik tercihlerini uygular.
class A11yScope extends StatelessWidget {
  final PlayPrefs prefs;
  final Widget child;
  const A11yScope({super.key, required this.prefs, required this.child});

  /// Disleksi dostu yazı: geniş harf/sözcük aralığı, yüksek satır, eğik yok.
  static TextTheme dyslexiaText(TextTheme t) {
    TextStyle? f(TextStyle? s) =>
        s?.copyWith(letterSpacing: 0.7, wordSpacing: 2.5, height: 1.45, fontStyle: FontStyle.normal);
    return t.copyWith(
      displayLarge: f(t.displayLarge), displayMedium: f(t.displayMedium), displaySmall: f(t.displaySmall),
      headlineLarge: f(t.headlineLarge), headlineMedium: f(t.headlineMedium), headlineSmall: f(t.headlineSmall),
      titleLarge: f(t.titleLarge), titleMedium: f(t.titleMedium), titleSmall: f(t.titleSmall),
      bodyLarge: f(t.bodyLarge), bodyMedium: f(t.bodyMedium), bodySmall: f(t.bodySmall),
      labelLarge: f(t.labelLarge), labelMedium: f(t.labelMedium), labelSmall: f(t.labelSmall),
    );
  }

  static ThemeData apply(ThemeData base, PlayPrefs p) {
    var t = base;
    if (p.dyslexiaFont) t = t.copyWith(textTheme: dyslexiaText(t.textTheme));
    if (p.largeTargets) {
      t = t.copyWith(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: const VisualDensity(horizontal: 2, vertical: 2),
        iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: Size.square(p.minTarget))),
      );
    }
    if (p.highContrast) {
      t = t.copyWith(
        colorScheme: t.colorScheme.copyWith(
          onSurface: Colors.white,
          outline: Colors.white,
          onPrimary: t.colorScheme.primary.computeLuminance() > 0.4 ? Colors.black : Colors.white,
        ),
        dividerColor: Colors.white,
      );
    }
    return t;
  }

  @override
  Widget build(BuildContext context) {
    if (!prefs.dyslexiaFont && !prefs.largeTargets && !prefs.highContrast) return child;
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(highContrast: prefs.highContrast || mq.highContrast),
      child: Theme(data: apply(Theme.of(context), prefs), child: child),
    );
  }
}
