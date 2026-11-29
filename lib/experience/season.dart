/// Studio Pass sezon yolu (EK6 madde 14).
///
/// Yalnız kozmetik ödüller (masa örtüsü, kart sırtı, avatar çerçevesi, tema,
/// rozet). Bütün kademeler ve ödülleri sezon başından görünür ve sabittir;
/// rastgelelik, şans kutusu ya da satın alınabilir kademe atlama yoktur.
/// Kademeler oynayarak kazanılan sezon XP'siyle açılır. Ücretsiz şerit
/// herkese açıktır; premium şerit Premium sahiplerine (aynı kademelerde ek
/// kozmetik) açılır. Sezon 8 haftadır; takvim belirlenimcidir.
library;

import '../core/save_data.dart';

enum PassRewardKind { table, cardBack, frame, theme, badge }

extension PassRewardKindX on PassRewardKind {
  String get textKey => const ['x_rw_table', 'x_rw_back', 'x_rw_frame', 'x_rw_theme', 'x_rw_badge'][index];
}

class PassReward {
  final PassRewardKind kind;

  /// Koleksiyon kimliği (ör. `pass1_back_3`); [SaveData.collection]'a girer.
  final String id;

  /// Önizleme rengi (ARGB).
  final int color;
  const PassReward(this.kind, this.id, this.color);
}

class PassTier {
  final int tier;
  final int xpNeeded;
  final PassReward free;
  final PassReward premium;
  const PassTier(this.tier, this.xpNeeded, this.free, this.premium);
}

class StudioPass {
  static const int tiers = 30;
  static const int xpPerTier = 150;
  static const Duration seasonLength = Duration(days: 56);

  /// Sezon 1'in başladığı gün (UTC).
  static final DateTime epoch = DateTime.utc(2026, 12, 1);

  static const _palette = [
    0xFF2E9E78, 0xFF2F7BD9, 0xFFD9822B, 0xFF7B4FD6, 0xFFC23D7A, 0xFF1B998B,
    0xFF3C6E8F, 0xFFB5523B, 0xFF5C6BC0, 0xFF8D6E63, 0xFFE0A100, 0xFF00897B,
  ];

  /// [now] anındaki sezon numarası (1'den); epoch öncesi sezon 1 sayılır.
  static int seasonAt(DateTime now) {
    final d = now.toUtc().difference(epoch).inDays;
    return d < 0 ? 1 : d ~/ seasonLength.inDays + 1;
  }

  static DateTime seasonEnd(int season) => epoch.add(seasonLength * season);

  static int daysLeft(DateTime now) {
    final end = seasonEnd(seasonAt(now));
    final d = end.difference(now.toUtc()).inHours;
    return (d / 24).ceil().clamp(0, seasonLength.inDays);
  }

  /// Sezonun sabit ödül tablosu (aynı sezon her cihazda aynı).
  static List<PassTier> table(int season) {
    const freeKinds = [PassRewardKind.badge, PassRewardKind.cardBack, PassRewardKind.frame, PassRewardKind.table, PassRewardKind.theme];
    const premKinds = [PassRewardKind.cardBack, PassRewardKind.table, PassRewardKind.frame, PassRewardKind.theme, PassRewardKind.badge];
    return [
      for (var t = 1; t <= tiers; t++)
        PassTier(
          t,
          t * xpPerTier,
          PassReward(freeKinds[(t - 1) % 5], 'pass${season}_f$t', _palette[(t + season) % _palette.length]),
          PassReward(premKinds[(t - 1) % 5], 'pass${season}_p$t', _palette[(t * 5 + season) % _palette.length]),
        ),
    ];
  }

  static Map<String, Object?> _m(SaveData s, int season) {
    final r = s.ext['pass'];
    if (r is Map<String, Object?> && r['season'] == season) return r;
    var m = r is Map ? Map<String, Object?>.from(r) : <String, Object?>{};
    if (m['season'] != season) m = {'season': season, 'xp': 0, 'claimed': <String>[]};
    s.ext['pass'] = m;
    return m;
  }

  static int xp(SaveData s, DateTime now) => ((_m(s, seasonAt(now))['xp'] as num?) ?? 0).toInt();

  static int tierReached(SaveData s, DateTime now) => (xp(s, now) ~/ xpPerTier).clamp(0, tiers);

  static void addXp(SaveData s, int amount, DateTime now) {
    if (amount <= 0) return;
    final m = _m(s, seasonAt(now));
    m['xp'] = ((m['xp'] as num?) ?? 0).toInt() + amount;
  }

  static Set<String> claimed(SaveData s, DateTime now) =>
      {...((_m(s, seasonAt(now))['claimed'] as List?) ?? const []).map((e) => '$e')};

  static bool canClaim(SaveData s, DateTime now, PassTier t, {required bool premiumTrack}) {
    if (tierReached(s, now) < t.tier) return false;
    if (premiumTrack && !s.premium) return false;
    final id = premiumTrack ? t.premium.id : t.free.id;
    return !claimed(s, now).contains(id);
  }

  /// Ödülü koleksiyona ekler; olmuyorsa false.
  static bool claim(SaveData s, DateTime now, PassTier t, {required bool premiumTrack}) {
    if (!canClaim(s, now, t, premiumTrack: premiumTrack)) return false;
    final r = premiumTrack ? t.premium : t.free;
    final m = _m(s, seasonAt(now));
    m['claimed'] = [...claimed(s, now), r.id];
    s.collection.add(r.id);
    return true;
  }
}
