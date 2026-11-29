/// Ortak oyuncu profili ve seri koruma (EK6 madde 13).
///
/// Başarımlar ve günlük/haftalık görevler zaten her oyunda var
/// (`core/achievements.dart`, `core/missions.dart`). Bu dosya ekler:
/// * [StreakGuard]: 7 günlük seride bir "seri koruma" hakkı (en çok 2);
///   bir ya da iki gün kaçırılırsa hak harcanır, seri bozulmaz.
/// * [StudioProfile]: merkezdeki bütün oyunların XP'sini toplayan ortak
///   profil ve seviye. Aynı cihazdaki merkezin bütün oyunları aynı kaydı
///   paylaşır; 22 merkez uygulaması arasında bulut hesabıyla birleşir
///   ([mergeRemote]: merkez başına en büyük değer, veri kaybı olmaz).
library;

import 'dart:convert';

import '../core/progression.dart';
import '../core/save_data.dart';
import '../core/save_store.dart';

class StreakGuard {
  static const int maxFreezes = 2;
  static const int earnEvery = 7;

  static Map<String, Object?> _m(SaveData s) {
    final r = s.ext['streak'];
    if (r is Map<String, Object?>) return r;
    final m = r is Map ? Map<String, Object?>.from(r) : <String, Object?>{};
    s.ext['streak'] = m;
    return m;
  }

  static int freezes(SaveData s) => ((_m(s)['freezes'] as num?) ?? 0).toInt();

  /// Son korumanın kullanıldığı gün (ör. bildirim/rozet için).
  static String lastSavedDay(SaveData s) => '${_m(s)['saved'] ?? ''}';

  /// [gap] gün sonra giriş: kaçırılan gün sayısı kadar hak varsa harcar.
  static bool protect(SaveData s, int gap, String today) {
    if (gap < 2 || s.loginStreak <= 0) return false;
    final missed = gap - 1;
    final f = freezes(s);
    if (missed > f) return false;
    final m = _m(s);
    m['freezes'] = f - missed;
    m['saved'] = today;
    m['savedCount'] = ((m['savedCount'] as num?) ?? 0).toInt() + 1;
    return true;
  }

  /// Seri her 7 günde bir hak kazandırır (en çok [maxFreezes]).
  static void award(SaveData s) {
    final m = _m(s);
    final lastAward = ((m['awardAt'] as num?) ?? 0).toInt();
    if (s.loginStreak > 0 && s.loginStreak % earnEvery == 0 && s.loginStreak != lastAward) {
      m['awardAt'] = s.loginStreak;
      m['freezes'] = (freezes(s) + 1).clamp(0, maxFreezes);
    }
  }
}

/// Bu uygulamanın merkez kimliği (merkez açılışında atanır; tek oyunlu
/// uygulamada oyun kimliği kullanılır).
String studioHubId = '';

class StudioProfile {
  static const storageKey = 'studio_profile_v1';

  /// Merkez kimliği → o merkezde kazanılan toplam XP.
  final Map<String, int> hubs;

  /// Bu merkezdeki oyun → XP.
  final Map<String, int> games;
  int rounds;
  int wins;

  StudioProfile({Map<String, int>? hubs, Map<String, int>? games, this.rounds = 0, this.wins = 0})
      : hubs = hubs ?? {},
        games = games ?? {};

  int get totalXp => hubs.values.fold(0, (a, b) => a + b);
  int get level => PlayerProgression.levelForXp(totalXp);
  double get progress => PlayerProgression.progressInLevel(totalXp);
  int get gamesPlayed => games.length;

  static Map<String, int> _mi(Object? v) =>
      v is Map ? {for (final e in v.entries) '${e.key}': (e.value as num?)?.toInt() ?? 0} : {};

  factory StudioProfile.fromJson(Map j) => StudioProfile(
        hubs: _mi(j['hubs']),
        games: _mi(j['games']),
        rounds: (j['rounds'] as num?)?.toInt() ?? 0,
        wins: (j['wins'] as num?)?.toInt() ?? 0,
      );

  Map<String, Object?> toJson() => {'hubs': hubs, 'games': games, 'rounds': rounds, 'wins': wins};

  static Future<StudioProfile> load(KeyValueBackend b) async {
    try {
      final raw = await b.read(storageKey);
      if (raw == null) return StudioProfile();
      return StudioProfile.fromJson(jsonDecode(raw) as Map);
    } catch (_) {
      return StudioProfile();
    }
  }

  Future<void> save(KeyValueBackend b) => b.write(storageKey, jsonEncode(toJson()));

  void addRound({required String hubId, required String gameId, required int xp, required bool won}) {
    if (xp > 0) {
      hubs[hubId] = (hubs[hubId] ?? 0) + xp;
      games[gameId] = (games[gameId] ?? 0) + xp;
    }
    rounds++;
    if (won) wins++;
  }

  /// Bulut profilini birleştirir: her merkez için büyük olan değer kalır
  /// (iki cihazda oynanan merkez XP'si toplanmaz, kaybolmaz da).
  void mergeRemote(Map remote) {
    final r = StudioProfile.fromJson(remote);
    r.hubs.forEach((k, v) {
      if (v > (hubs[k] ?? 0)) hubs[k] = v;
    });
    if (r.rounds > rounds) rounds = r.rounds;
    if (r.wins > wins) wins = r.wins;
  }

  /// Buluta giden özet: yalnız sayılar (oyun adı bile yok).
  Map<String, Object?> toCloud() => {'hubs': hubs, 'rounds': rounds, 'wins': wins};

  /// Kayıt ekledikten sonra yükle–ekle–yaz (aynı merkezdeki oyunlar ortak).
  static Future<StudioProfile> record(KeyValueBackend b,
      {required String hubId, required String gameId, required int xp, required bool won}) async {
    final p = await load(b);
    p.addRound(hubId: hubId, gameId: gameId, xp: xp, won: won);
    await p.save(b);
    return p;
  }
}
