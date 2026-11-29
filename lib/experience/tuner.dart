/// Uyarlanır zorluk ve rahat mod (EK6 madde 10).
///
/// [AdaptiveDifficulty] son 8 sonuca göre bölüm zorluğunu -2..+1 kaydırır.
/// [DifficultyTuner] buna ek olarak rakip (bot) gücünü 0..1 arasında,
/// yalnızca [minStrength]..[maxStrength] sınırı içinde ayarlar; böylece oyun
/// hiçbir zaman "bedava" ya da "imkânsız" olmaz. Rahat modda bölüm zorluğu
/// en alt kaydırmada, bot gücü alt sınırda ve süre baskısı kapalıdır.
library;

import '../core/level_plan.dart';
import 'prefs.dart';

class DifficultyTuner {
  static const double minStrength = 0.55;
  static const double maxStrength = 1.0;
  static const double neutral = 0.85;

  /// Hedef kazanma oranı: oyuncu ~%55 kazanınca güç sabit kalır.
  static const double targetWinRate = 0.55;

  final PlayPrefs prefs;
  final List<bool> recent;

  DifficultyTuner(this.prefs, this.recent);

  /// Bölüm zorluğu kaydırması (planlayıcıya verilir).
  int get levelOffset {
    if (prefs.relaxed) return -2;
    if (!prefs.adaptive) return 0;
    return AdaptiveDifficulty(recent).offset;
  }

  /// Rakip gücü (0..1). Motorlar bunu bot arama derinliği / hata payı ile
  /// eşler: 1.0 en güçlü, [minStrength] en yumuşak.
  double get botStrength {
    if (prefs.relaxed) return minStrength;
    if (!prefs.adaptive || recent.length < 3) return neutral;
    final rate = recent.where((w) => w).length / recent.length;
    // Oran hedefin 0.45 altına inince alt sınıra, 0.45 üstüne çıkınca üst
    // sınıra doğrusal yaklaşır.
    final v = neutral + (rate - targetWinRate) / 0.45 * (maxStrength - minStrength);
    return v.clamp(minStrength, maxStrength).toDouble();
  }

  /// Süre sınırlı oyunlarda süre çarpanı (rahat modda süre baskısı yok).
  double get timeFactor => prefs.relaxed ? double.infinity : 1.0;

  /// Yüzde olarak gösterim (ayar ekranı).
  int get strengthPercent => (botStrength * 100).round();
}
