/// Ödüllü turnuva (çevrimiçi): istemci modelleri ve saf yardımcılar.
///
/// Sunucu: firebase/functions/src/tournament.ts (tournamentList,
/// tournamentJoin, tournamentReportMatch, tournamentSchedule,
/// tournamentFinalize). Giriş ücretsizdir; ödüller yalnız oyun içidir
/// (rozet, unvan, kozmetik, sezon puanı) ve parasal değeri yoktur.
///
/// Flutter'sız: birim testleriyle denetlenir.
library;

import 'tournament_texts.dart';

/// Turnuva havuzu: hızlı eşleşmede sürüm anahtarına eklenen etiket. Aynı
/// etiketi taşımayan istemciler (eski sürüm, turnuvasız masa) bu masalara
/// oturamaz; sunucu da yalnız bu etiketli masaları sayar.
String tourneyVersion(String base, String tag) => '$base~t$tag';

/// Sürüm anahtarındaki havuz etiketi (yoksa null).
String? tourneyTagOf(String version) {
  final i = version.lastIndexOf('~t');
  if (i < 0 || i + 2 >= version.length) return null;
  return version.substring(i + 2);
}

/// Turnuva kuralları (sunucudan gelir).
class TourneyRules {
  final int win, draw, loss, play, maxPerOpp, maxGames, minGames;
  const TourneyRules({
    this.win = 3,
    this.draw = 1,
    this.loss = 0,
    this.play = 1,
    this.maxPerOpp = 3,
    this.maxGames = 30,
    this.minGames = 3,
  });

  static int _i(Object? v, int d) => v is num ? v.toInt() : d;

  factory TourneyRules.fromJson(Object? j) {
    final m = j is Map ? j : const {};
    return TourneyRules(
      win: _i(m['win'], 3),
      draw: _i(m['draw'], 1),
      loss: _i(m['loss'], 0),
      play: _i(m['play'], 1),
      maxPerOpp: _i(m['maxPerOpp'], 3),
      maxGames: _i(m['maxGames'], 30),
      minGames: _i(m['minGames'], 3),
    );
  }
}

/// Ödül bandı: sıra aralığı ya da ilk yüzde dilim; rozet, unvan, kozmetik ve
/// sezon puanı. Jeton/para/şansa bağlı ödül yoktur.
class TourneyPrize {
  final int from, to;
  final int? pct;
  final String badge;
  final String? title;
  final String? cosmetic;
  final int season;
  const TourneyPrize({required this.from, required this.to, this.pct, required this.badge, this.title, this.cosmetic, this.season = 0});

  factory TourneyPrize.fromJson(Map<dynamic, dynamic> j) => TourneyPrize(
        from: (j['from'] as num?)?.toInt() ?? 1,
        to: (j['to'] as num?)?.toInt() ?? 1,
        pct: (j['pct'] as num?)?.toInt(),
        badge: '${j['badge'] ?? ''}',
        title: j['title'] as String?,
        cosmetic: j['cosmetic'] as String?,
        season: (j['season'] as num?)?.toInt() ?? 0,
      );

  /// Bandın adı: "1. sıra", "4–10. sıra", "İlk %10", "Sıralamaya giren herkes".
  String band(String lang) {
    if (pct != null) return tnx(lang, 'Top {0}%', [pct]);
    if (from == to) return tnx(lang, 'Rank {0}', [from]);
    if (to >= 100000) return tnx(lang, 'Everyone ranked');
    return tnx(lang, 'Ranks {0}–{1}', [from, to]);
  }

  /// Ödülün maddeleri (rozet, unvan, kozmetik, sezon puanı) yerel dilde.
  List<String> items(String lang) => [
        badgeName(badge, lang),
        if (title != null) titleName(title!, lang),
        if (cosmetic != null) cosmeticName(cosmetic!, lang),
        if (season > 0) tnx(lang, '+{0} season points', [season]),
      ];
}

String badgeName(String id, String lang) => switch (id) {
      'gold' => tnx(lang, 'Gold badge'),
      'silver' => tnx(lang, 'Silver badge'),
      'bronze' => tnx(lang, 'Bronze badge'),
      'top10' => tnx(lang, 'Top 10% badge'),
      _ => tnx(lang, 'Finisher badge'),
    };

String titleName(String id, String lang) =>
    id == 'title_weekly_champion' ? tnx(lang, 'Title: Weekly Champion') : tnx(lang, 'Title: Daily Champion');

String cosmeticName(String id, String lang) => switch (id) {
      'frame_laurel' => tnx(lang, 'Laurel avatar frame'),
      'frame_silver' => tnx(lang, 'Silver avatar frame'),
      'frame_bronze' => tnx(lang, 'Bronze avatar frame'),
      'table_gold' => tnx(lang, 'Golden table'),
      'cardback_silver' => tnx(lang, 'Silver card back'),
      'cardback_bronze' => tnx(lang, 'Bronze card back'),
      'cardback_star' => tnx(lang, 'Star card back'),
      _ => id,
    };

/// Turnuva tablosunda bir satır.
class TourneyEntry {
  final String uid;
  final String name;
  final int avatar;
  final int pts, w, d, l, n;
  final int? rank;
  final String? badge;
  const TourneyEntry({
    required this.uid,
    this.name = '',
    this.avatar = 0,
    this.pts = 0,
    this.w = 0,
    this.d = 0,
    this.l = 0,
    this.n = 0,
    this.rank,
    this.badge,
  });

  factory TourneyEntry.fromJson(String uid, Map<dynamic, dynamic> j) => TourneyEntry(
        uid: uid.isNotEmpty ? uid : '${j['uid'] ?? ''}',
        name: '${j['name'] ?? ''}',
        avatar: (j['avatar'] as num?)?.toInt() ?? 0,
        pts: (j['pts'] as num?)?.toInt() ?? 0,
        w: (j['w'] as num?)?.toInt() ?? 0,
        d: (j['d'] as num?)?.toInt() ?? 0,
        l: (j['l'] as num?)?.toInt() ?? 0,
        n: (j['n'] as num?)?.toInt() ?? 0,
        rank: (j['rank'] as num?)?.toInt(),
        badge: j['badge'] as String?,
      );
}

enum TourneyPhase { upcoming, live, ended }

/// Turnuva (liste ve detay ekranı).
class TourneyInfo {
  final String id;
  final String gameId;
  final int seats;

  /// 'd' günlük, 'w' haftalık.
  final String kind;
  final String period;
  final DateTime start, end;
  final String status;
  final int players, games;
  final TourneyRules rules;
  final List<TourneyPrize> prizes;
  final String season;
  final String tag;
  final List<TourneyEntry> top;

  /// Kullanıcının kaydı (kayıtlı değilse null).
  final TourneyEntry? me;

  const TourneyInfo({
    required this.id,
    required this.gameId,
    required this.seats,
    required this.kind,
    this.period = '',
    required this.start,
    required this.end,
    this.status = 'open',
    this.players = 0,
    this.games = 0,
    this.rules = const TourneyRules(),
    this.prizes = const [],
    this.season = '',
    required this.tag,
    this.top = const [],
    this.me,
  });

  bool get weekly => kind == 'w';
  bool get joined => me != null;

  TourneyPhase phase(DateTime now) {
    if (status == 'done' || !now.isBefore(end)) return TourneyPhase.ended;
    if (now.isBefore(start)) return TourneyPhase.upcoming;
    return TourneyPhase.live;
  }

  /// Kayıt açık mı (yaklaşan ya da süren, bitmemiş).
  bool canJoin(DateTime now) => phase(now) != TourneyPhase.ended;

  /// Maç aranabilir mi (süren ve kayıtlı).
  bool canPlay(DateTime now) => joined && phase(now) == TourneyPhase.live;

  /// Sonuçlandı mı (ödüller dağıtıldı).
  bool get finalized => status == 'done';

  TourneyInfo withMe(TourneyEntry? e) => TourneyInfo(
        id: id, gameId: gameId, seats: seats, kind: kind, period: period, start: start, end: end, status: status,
        players: players + (me == null && e != null ? 1 : 0), games: games, rules: rules, prizes: prizes, season: season,
        tag: tag, top: top, me: e,
      );

  static DateTime _t(Object? v) => DateTime.fromMillisecondsSinceEpoch(v is num ? v.toInt() : 0, isUtc: true);

  factory TourneyInfo.fromJson(Map<dynamic, dynamic> j) {
    final me = j['me'];
    return TourneyInfo(
      id: '${j['id'] ?? ''}',
      gameId: '${j['gameId'] ?? ''}',
      seats: (j['seats'] as num?)?.toInt() ?? 2,
      kind: j['kind'] == 'w' ? 'w' : 'd',
      period: '${j['period'] ?? ''}',
      start: _t(j['start']),
      end: _t(j['end']),
      status: '${j['status'] ?? 'open'}',
      players: (j['players'] as num?)?.toInt() ?? 0,
      games: (j['games'] as num?)?.toInt() ?? 0,
      rules: TourneyRules.fromJson(j['rules']),
      prizes: [for (final p in (j['prizes'] as List?) ?? const []) if (p is Map) TourneyPrize.fromJson(p)],
      season: '${j['season'] ?? ''}',
      tag: '${j['tag'] ?? ''}',
      top: [for (final r in (j['top'] as List?) ?? const []) if (r is Map) TourneyEntry.fromJson('${r['uid'] ?? ''}', r)],
      me: me is Map ? TourneyEntry.fromJson('', me) : null,
    );
  }
}

/// Kazanılan ödüller (trophies/{uid}): rozet sayıları, unvanlar, kozmetikler,
/// sezon puanları. Yalnız sunucu yazar.
class TrophyCase {
  final Map<String, int> badges;
  final List<String> titles;
  final List<String> cosmetics;
  final Map<String, int> season;
  const TrophyCase({this.badges = const {}, this.titles = const [], this.cosmetics = const [], this.season = const {}});

  bool get isEmpty => badges.isEmpty && titles.isEmpty && cosmetics.isEmpty;

  factory TrophyCase.fromJson(Map<dynamic, dynamic>? j) {
    if (j == null) return const TrophyCase();
    Map<String, int> ints(Object? o) => {
          if (o is Map)
            for (final e in o.entries)
              if (e.value is num) '${e.key}': (e.value as num).toInt(),
        };
    return TrophyCase(
      badges: ints(j['badges']),
      titles: [for (final t in (j['titles'] as List?) ?? const []) '$t'],
      cosmetics: [for (final c in (j['cosmetics'] as List?) ?? const []) '$c'],
      season: ints(j['season']),
    );
  }
}

/// Bir ödül kaydı (trophies/{uid}/items/{tid}).
class TrophyItem {
  final String tid, gameId, kind, badge;
  final String? title, cosmetic;
  final int rank, of, pts, season;
  const TrophyItem({
    required this.tid,
    required this.gameId,
    required this.kind,
    required this.badge,
    this.title,
    this.cosmetic,
    this.rank = 0,
    this.of = 0,
    this.pts = 0,
    this.season = 0,
  });

  factory TrophyItem.fromJson(String id, Map<dynamic, dynamic> j) => TrophyItem(
        tid: id,
        gameId: '${j['gameId'] ?? ''}',
        kind: j['kind'] == 'w' ? 'w' : 'd',
        badge: '${j['badge'] ?? ''}',
        title: j['title'] as String?,
        cosmetic: j['cosmetic'] as String?,
        rank: (j['rank'] as num?)?.toInt() ?? 0,
        of: (j['of'] as num?)?.toInt() ?? 0,
        pts: (j['pts'] as num?)?.toInt() ?? 0,
        season: (j['season'] as num?)?.toInt() ?? 0,
      );

  TourneyPrize get prize => TourneyPrize(from: rank, to: rank, badge: badge, title: title, cosmetic: cosmetic, season: season);
}

/// Maç bildiriminin sonucu (tournamentReportMatch).
class TourneyReport {
  final String status;
  final String? reason;
  final int gained, pts, n;
  const TourneyReport(this.status, {this.reason, this.gained = 0, this.pts = 0, this.n = 0});

  bool get counted => status == 'counted' || (status == 'done' && gained > 0);

  /// Henüz sonuç yok (maç bitmedi): bir süre sonra yeniden sorulur.
  bool get pending => status == 'pending';

  factory TourneyReport.fromJson(Map<dynamic, dynamic> j) => TourneyReport(
        '${j['status'] ?? ''}',
        reason: j['reason'] as String?,
        gained: (j['gained'] as num?)?.toInt() ?? 0,
        pts: (j['pts'] as num?)?.toInt() ?? 0,
        n: (j['n'] as num?)?.toInt() ?? 0,
      );
}

/// Kalan süre: "2 gün 3 sa", "3 sa 20 dk", "12 dk".
String tourneyDuration(Duration d, String lang) {
  if (d.isNegative) d = Duration.zero;
  final days = d.inDays, hours = d.inHours % 24, mins = d.inMinutes % 60;
  if (days > 0) return '${tnx(lang, '{0} d', [days])} ${tnx(lang, '{0} h', [hours])}';
  if (hours > 0) return '${tnx(lang, '{0} h', [hours])} ${tnx(lang, '{0} min', [mins])}';
  return tnx(lang, '{0} min', [mins < 1 ? 1 : mins]);
}

/// Turnuva satırının zaman yazısı: "3 sa sonra bitiyor" / "1 gün sonra başlıyor".
String tourneyWhen(TourneyInfo t, DateTime now, String lang) => switch (t.phase(now)) {
      TourneyPhase.upcoming => tnx(lang, 'Starts in {0}', [tourneyDuration(t.start.difference(now), lang)]),
      TourneyPhase.live => tnx(lang, 'Ends in {0}', [tourneyDuration(t.end.difference(now), lang)]),
      TourneyPhase.ended => tnx(lang, 'Finished'),
    };
