/// Oyun içi ayar ekranı ve ev kuralları (EK6 madde 8).
///
/// Her oyun [GameConfig.options] ile kendi seçeneklerini bildirir (ör. Konken:
/// 51 açılış, 4 joker, 13/14 kart). Hazır kataloglar [HouseRules.presets]'te.
/// Seçimler oyuna özgü olarak [SaveData.ext]`['rules']['<gameId>']` altında
/// saklanır; oyun motoru [PlayContext.extras] üzerinden okur. Değişiklik bir
/// sonraki elde geçerlidir (oynanan el bozulmaz). Çevrimiçi maçta ev kuralı
/// uygulanmaz: masadaki herkes varsayılan kuralla oynar.
library;

import '../core/save_data.dart';

/// Tek bir ev kuralı. [choices] bool ise anahtar, sayı ise seçim düğmeleri.
class RuleOption {
  final String id;

  /// Başlık ve (isteğe bağlı) açıklama metin anahtarları (`xpTx`).
  final String label;
  final String? hint;
  final List<Object> choices;
  final Object def;

  const RuleOption(this.id, this.label, this.choices, this.def, {this.hint});

  const RuleOption.toggle(this.id, this.label, bool d, {this.hint})
      : choices = const [false, true],
        def = d;

  bool get isToggle => def is bool;

  /// Kayıttan gelen değer geçersizse varsayılan.
  Object sanitize(Object? v) => choices.contains(v) ? v! : def;
}

class HouseRules {
  /// Oyun kimliği → ev kuralları. Kimlik ön eki eşleşir (ör. `oyun-batak`
  /// kataloğu `oyun-batak-cesit-esli` için de geçerlidir).
  static const Map<String, List<RuleOption>> presets = {
    'oyun-konken': [
      RuleOption('openMin', 'hr_open_min', [40, 51], 40),
      RuleOption('jokers', 'hr_jokers', [2, 4], 2),
      RuleOption('handSize', 'hr_hand_size', [10, 13, 14], 10),
      RuleOption.toggle('jokerSwap', 'hr_joker_swap', true, hint: 'hr_joker_swap_sub'),
      RuleOption.toggle('konkenDouble', 'hr_konken_double', true, hint: 'hr_konken_double_sub'),
    ],
    'oyun-101-okey': [
      RuleOption.toggle('risingOpen', 'hr_rising_open', false, hint: 'hr_rising_open_sub'),
      RuleOption.toggle('partners', 'hr_partners', false),
      RuleOption.toggle('colorOkey', 'hr_color_okey', false, hint: 'hr_color_okey_sub'),
    ],
    'oyun-okey': [
      RuleOption.toggle('colorOkey', 'hr_color_okey', false, hint: 'hr_color_okey_sub'),
      RuleOption.toggle('doubleFinish', 'hr_double_finish', true),
    ],
    'oyun-batak': [
      RuleOption('variant', 'hr_variant', ['ihaleli', 'esli', 'koz_maca'], 'ihaleli'),
      RuleOption('penalty', 'hr_bat_penalty', ['bid', 'double'], 'bid'),
    ],
    'oyun-king': [
      RuleOption.toggle('rifkiForced', 'hr_rifki_forced', true, hint: 'hr_rifki_forced_sub'),
    ],
    'oyun-tavla': [
      RuleOption('matchLength', 'hr_match_len', [1, 3, 5, 7], 1),
      RuleOption.toggle('crawford', 'hr_crawford', true, hint: 'hr_crawford_sub'),
      RuleOption.toggle('cube', 'hr_cube', false, hint: 'hr_cube_sub'),
      RuleOption.toggle('doublesBonus', 'hr_doubles', true, hint: 'hr_doubles_sub'),
      RuleOption.toggle('mars', 'hr_mars', true),
    ],
    'oyun-pisti': [
      RuleOption.toggle('jackPisti', 'hr_jack_pisti', true, hint: 'hr_jack_pisti_sub'),
      RuleOption('target', 'hr_target', [101, 151, 251], 151),
    ],
  };

  /// Bu kataloglar yalnız aynı kimlikli oyuna uygulanır: aynı ön ekli
  /// çeşitler (ör. `oyun-batak-cesit-esli`) kendi kuralıyla gelir.
  static const Set<String> exactOnly = {'oyun-batak', 'oyun-tavla'};

  /// Kataloğu hazır, motoru henüz okumayan oyunlar: motor
  /// [fromMechanics] ile kuralı uyguladığında [presets]'e taşınır. Ayar
  /// ekranında yalnız [presets] görünür (çalışmayan ayar gösterilmez).
  static const Map<String, List<RuleOption>> planned = {};

  /// [gameId] için katalog (tam eşleşme, yoksa en uzun ön ek).
  static List<RuleOption> forGame(String gameId) {
    final exact = presets[gameId];
    if (exact != null) return exact;
    String? best;
    for (final k in presets.keys) {
      if (exactOnly.contains(k)) continue;
      if (gameId.startsWith('$k-') && (best == null || k.length > best.length)) best = k;
    }
    return best == null ? const [] : presets[best]!;
  }

  static Map<String, Object?> _all(SaveData s) {
    final r = s.ext['rules'];
    if (r is Map<String, Object?>) return r;
    final m = r is Map ? Map<String, Object?>.from(r) : <String, Object?>{};
    s.ext['rules'] = m;
    return m;
  }

  /// Geçerli seçimler (varsayılanlarla tamamlanmış).
  static Map<String, Object> read(SaveData s, String gameId, List<RuleOption> options) {
    final raw = _all(s)[gameId];
    final m = raw is Map ? raw : const {};
    return {for (final o in options) o.id: o.sanitize(m[o.id])};
  }

  static void write(SaveData s, String gameId, String optionId, Object value) {
    final all = _all(s);
    final cur = all[gameId] is Map ? Map<String, Object?>.from(all[gameId] as Map) : <String, Object?>{};
    cur[optionId] = value;
    all[gameId] = cur;
  }

  static void reset(SaveData s, String gameId) => _all(s).remove(gameId);

  static const _prefix = 'hr:';

  /// Bölüm tanımına (LevelSpec.mechanics) eklenecek kural satırları:
  /// motor, eli dağıtırken (GameRules.generate) [fromMechanics] ile okur.
  /// Yalnız varsayılandan farklı kurallar yazılır.
  static List<String> toMechanics(Map<String, Object> values, List<RuleOption> options) => [
        for (final o in options)
          if (values[o.id] != null && values[o.id] != o.def) '$_prefix${o.id}=${values[o.id]}',
      ];

  /// [toMechanics] satırlarını geri çözer (sayı, true/false ya da metin).
  static Map<String, Object> fromMechanics(Iterable<String> mechanics) {
    final out = <String, Object>{};
    for (final m in mechanics) {
      if (!m.startsWith(_prefix)) continue;
      final eq = m.indexOf('=');
      if (eq < 0) continue;
      final k = m.substring(_prefix.length, eq), v = m.substring(eq + 1);
      out[k] = int.tryParse(v) ?? (v == 'true' ? true : (v == 'false' ? false : v));
    }
    return out;
  }

  static List<String> stripMechanics(Iterable<String> mechanics) => [for (final m in mechanics) if (!m.startsWith(_prefix)) m];

  /// Varsayılandan farklı en az bir kural seçili mi (ana ekranda rozet).
  static bool customized(SaveData s, String gameId, List<RuleOption> options) {
    final v = read(s, gameId, options);
    return options.any((o) => v[o.id] != o.def);
  }
}
