/// Oyuncu deneyimi tercihleri (EK6 madde 9, 10, 17): oyun hızı, sürükleyerek
/// oynama, tek elle oynama, rahat mod, uyarlanır zorluk ve erişilebilirlik.
///
/// Değerler [SaveData.ext] içinde `prefs` anahtarı altında JSON olarak durur;
/// böylece bulut kayıt ek bir iş yapmadan taşır.
library;

import '../core/save_data.dart';

/// Botların ve animasyonların temposu.
enum GameSpeed { slow, normal, fast, instant }

extension GameSpeedX on GameSpeed {
  /// Bot düşünme ve kart/taş animasyon süresi çarpanı.
  double get factor => const [1.6, 1.0, 0.5, 0.0][index];

  /// [base] süreyi bu hıza göre ölçekler; "anında" sıfırdır.
  Duration scale(Duration base) => Duration(microseconds: (base.inMicroseconds * factor).round());

  String get textKey => const ['x_speed_slow', 'x_speed_normal', 'x_speed_fast', 'x_speed_instant'][index];
}

/// Renk körlüğü paletleri. [none]: oyunun kendi renkleri.
enum ColorVision { none, deuteranopia, protanopia, tritanopia }

extension ColorVisionX on ColorVision {
  String get textKey => const ['x_cb_none', 'x_cb_deut', 'x_cb_prot', 'x_cb_trit'][index];
}

class PlayPrefs {
  GameSpeed speed;
  bool dragToPlay;
  bool oneHand;
  bool relaxed;
  bool adaptive;
  bool highContrast;
  bool dyslexiaFont;
  bool largeTargets;
  ColorVision colorVision;
  bool voiceCommands;

  PlayPrefs({
    this.speed = GameSpeed.normal,
    this.dragToPlay = true,
    this.oneHand = false,
    this.relaxed = false,
    this.adaptive = true,
    this.highContrast = false,
    this.dyslexiaFont = false,
    this.largeTargets = false,
    this.colorVision = ColorVision.none,
    this.voiceCommands = false,
  });

  static const _key = 'prefs';

  static T _enum<T extends Enum>(List<T> values, Object? v, T d) =>
      values.firstWhere((e) => e.name == v, orElse: () => d);

  factory PlayPrefs.fromJson(Object? raw) {
    final j = raw is Map ? raw : const {};
    bool b(String k, bool d) => j[k] is bool ? j[k] as bool : d;
    return PlayPrefs(
      speed: _enum(GameSpeed.values, j['speed'], GameSpeed.normal),
      dragToPlay: b('drag', true),
      oneHand: b('oneHand', false),
      relaxed: b('relaxed', false),
      adaptive: b('adaptive', true),
      highContrast: b('contrast', false),
      dyslexiaFont: b('dyslexia', false),
      largeTargets: b('largeTargets', false),
      colorVision: _enum(ColorVision.values, j['cv'], ColorVision.none),
      voiceCommands: b('voice', false),
    );
  }

  Map<String, Object?> toJson() => {
        'speed': speed.name,
        'drag': dragToPlay,
        'oneHand': oneHand,
        'relaxed': relaxed,
        'adaptive': adaptive,
        'contrast': highContrast,
        'dyslexia': dyslexiaFont,
        'largeTargets': largeTargets,
        'cv': colorVision.name,
        'voice': voiceCommands,
      };

  static PlayPrefs of(SaveData s) => PlayPrefs.fromJson(s.ext[_key]);

  void writeTo(SaveData s) => s.ext[_key] = toJson();

  /// En küçük dokunma hedefi (dp): normalde 48, büyük hedefte 64.
  double get minTarget => largeTargets ? 64 : 48;
}
