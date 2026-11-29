/// Oyun motoruna giden deneyim paketi: ev kuralları, hız, sürükleme, tek el,
/// rakip gücü, hamle kaydı (tekrar ve koç) ve erişilebilirlik adları.
/// [PlayContext.extras] ile okunur; eski motorlar hiç dokunmasa da çalışır.
library;

import 'a11y.dart';
import 'prefs.dart';
import 'replay.dart';

class PlayExtras {
  /// Bu el için geçerli ev kuralları (çevrimiçi maçta boş).
  final Map<String, Object> rules;
  final PlayPrefs prefs;

  /// Rakip gücü 0..1 (bkz. tuner.dart).
  final double botStrength;
  final MatchRecorder recorder;
  final String lang;

  PlayExtras({
    this.rules = const {},
    PlayPrefs? prefs,
    this.botStrength = 0.85,
    MatchRecorder? recorder,
    this.lang = 'en',
  })  : prefs = prefs ?? PlayPrefs(),
        recorder = recorder ?? MatchRecorder();

  static final PlayExtras fallback = PlayExtras();

  /// Ev kuralı değeri; yoksa ya da türü uymuyorsa [fallback].
  T rule<T>(String id, T fallback) {
    final v = rules[id];
    return v is T ? v : fallback;
  }

  /// Bot bekleme / animasyon süresini oyun hızına göre ölçekler.
  Duration delay(Duration base) => prefs.speed.scale(base);

  bool get instant => prefs.speed == GameSpeed.instant;
  bool get dragToPlay => prefs.dragToPlay;
  bool get oneHand => prefs.oneHand;
  bool get relaxed => prefs.relaxed;
  double get minTarget => prefs.minTarget;

  A11yLabels get labels => A11yLabels(lang);
  VoiceCommandParser get voice => VoiceCommandParser(lang);
}
