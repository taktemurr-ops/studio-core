/// Ödüllü turnuva servisi: sunucu işlevleri (tournamentList, tournamentJoin,
/// tournamentReportMatch) ve yalnız okunan Firestore belgeleri (sıralama,
/// kupalar, sezon). Turnuva sonucunu istemci hiçbir yere yazamaz.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'server_api.dart';
import 'tournament_models.dart';

/// Turnuva arka ucu (testlerde bellek içi sürümü verilir).
abstract class TourneyApi {
  /// Turnuvalar; sunucu yolu kapalıysa null.
  Future<List<TourneyInfo>?> list(List<String> gameIds);

  /// Ücretsiz kayıt; reddedilirse [ServerRejected] (closed, profile, suspended).
  Future<bool> join(String tid);

  /// Turnuva maçını bildir (sunucu doğrular ve sayar); sunucu yolu yoksa null.
  Future<TourneyReport?> report(String tid, String matchId);

  /// Anlık/son sıralama (puan, galibiyet).
  Future<List<TourneyEntry>> standings(String tid, {int limit = 100});

  Future<TrophyCase> trophies();
  Future<List<TrophyItem>> trophyItems({int limit = 50});

  /// Sezon sıralaması: [board] = "{sezon}_{oyun}" ya da "{sezon}_all".
  Future<List<TourneyEntry>> season(String board, {int limit = 100});

  /// Oturum açan kullanıcının kimliği (sıralamada "ben").
  String get uid;
}

class FirebaseTourneyApi implements TourneyApi {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Future<List<TourneyInfo>?> list(List<String> gameIds) async {
    final r = await ServerApi.call('tournamentList', {'gameIds': gameIds});
    if (r == null) return null;
    return [for (final t in (r['items'] as List?) ?? const []) if (t is Map) TourneyInfo.fromJson(t)];
  }

  @override
  Future<bool> join(String tid) async {
    final r = await ServerApi.call('tournamentJoin', {'tid': tid});
    if (r == null) throw const ServerRejected('unavailable');
    return true;
  }

  @override
  Future<TourneyReport?> report(String tid, String matchId) async {
    final r = await ServerApi.call('tournamentReportMatch', {'tid': tid, 'matchId': matchId});
    return r == null ? null : TourneyReport.fromJson(r);
  }

  @override
  Future<List<TourneyEntry>> standings(String tid, {int limit = 100}) async {
    final q = await _db
        .collection('tournaments')
        .doc(tid)
        .collection('entries')
        .orderBy('pts', descending: true)
        .orderBy('w', descending: true)
        .limit(limit)
        .get();
    return [for (final d in q.docs) TourneyEntry.fromJson(d.id, d.data())];
  }

  @override
  Future<TrophyCase> trophies() async {
    if (uid.isEmpty) return const TrophyCase();
    final s = await _db.collection('trophies').doc(uid).get();
    return TrophyCase.fromJson(s.data());
  }

  @override
  Future<List<TrophyItem>> trophyItems({int limit = 50}) async {
    if (uid.isEmpty) return const [];
    final q = await _db.collection('trophies').doc(uid).collection('items').orderBy('at', descending: true).limit(limit).get();
    return [for (final d in q.docs) TrophyItem.fromJson(d.id, d.data())];
  }

  @override
  Future<List<TourneyEntry>> season(String board, {int limit = 100}) async {
    final q = await _db.collection('seasons').doc(board).collection('standings').orderBy('pts', descending: true).limit(limit).get();
    return [for (final d in q.docs) TourneyEntry.fromJson(d.id, d.data())];
  }
}

/// Uygulama genelinde turnuva durumu: arka uç, oynanan turnuva masaları ve
/// son maç bildiriminin sonucu (ekranlar dinler).
class TourneyService extends ChangeNotifier {
  TourneyService._();
  static final TourneyService instance = TourneyService._();

  TourneyApi _api = FirebaseTourneyApi();
  TourneyApi get api => _api;

  @visibleForTesting
  void useApi(TourneyApi a) => _api = a;

  /// Turnuvası olan oyunlar (lobide düğme görünür). Varsayılan: 101 Okey,
  /// Batak, Pişti; sunucu listesinden gelen oyunlar da eklenir.
  static final Set<String> games = {'oyun-101-okey', 'oyun-batak', 'oyun-pisti'};

  static bool supports(String gameId) => games.contains(gameId);

  /// Havuz etiketi → turnuva kimliği (maç bitince bildirim için).
  final Map<String, String> _byTag = {};

  /// Son bildirilen turnuva maçının sonucu.
  TourneyReport? lastReport;
  String? lastReportTid;

  /// Turnuva listesini getirir; sunucu yolu yoksa null.
  Future<List<TourneyInfo>?> list(List<String> gameIds) async {
    final l = await _api.list(gameIds);
    if (l != null) {
      for (final t in l) {
        remember(t);
        games.add(t.gameId);
      }
    }
    return l;
  }

  /// Bu turnuvanın masalarında oynanan maçlar bildirilecek.
  void remember(TourneyInfo t) {
    if (t.tag.isNotEmpty) _byTag[t.tag] = t.id;
  }

  /// Sürüm anahtarı bir turnuva havuzuna aitse turnuva kimliği.
  String? tournamentOf(String version) {
    final tag = tourneyTagOf(version);
    return tag == null ? null : _byTag[tag];
  }

  /// Maç bitti (ya da masadan kalkıldı): turnuva masasıysa sunucuya bildir.
  /// Sonuç henüz yazılmadıysa birkaç kez yeniden sorulur.
  Future<TourneyReport?> afterMatch(String matchId, String version) async {
    final tid = tournamentOf(version);
    if (tid == null || matchId.isEmpty) return null;
    TourneyReport? r;
    for (var i = 0; i < 4; i++) {
      try {
        r = await _api.report(tid, matchId);
      } on ServerRejected catch (e) {
        r = TourneyReport('invalid', reason: e.code);
      } catch (_) {
        r = null;
      }
      if (r == null || !r.pending) break;
      await Future<void>.delayed(Duration(seconds: 3 * (i + 1)));
    }
    if (r != null) {
      lastReport = r;
      lastReportTid = tid;
      notifyListeners();
    }
    return r;
  }

  /// Ekran sonucu gösterdi.
  void clearReport() {
    lastReport = null;
    lastReportTid = null;
  }
}

/// Bellek içi arka uç (testler ve sunucusuz önizleme).
class MemoryTourneyApi implements TourneyApi {
  final List<TourneyInfo> items;
  final Map<String, List<TourneyEntry>> tables;
  TrophyCase trophyCase;
  final List<TrophyItem> won;
  final Map<String, List<TourneyEntry>> seasons;
  final List<(String, String)> reported = [];
  TourneyReport Function(String tid, String matchId)? onReport;
  @override
  final String uid;

  MemoryTourneyApi({
    List<TourneyInfo>? items,
    Map<String, List<TourneyEntry>>? tables,
    this.trophyCase = const TrophyCase(),
    List<TrophyItem>? won,
    Map<String, List<TourneyEntry>>? seasons,
    this.uid = 'me',
    this.onReport,
  })  : items = items ?? [],
        tables = tables ?? {},
        won = won ?? [],
        seasons = seasons ?? {};

  @override
  Future<List<TourneyInfo>?> list(List<String> gameIds) async =>
      [for (final t in items) if (gameIds.isEmpty || gameIds.contains(t.gameId)) t];

  @override
  Future<bool> join(String tid) async {
    final i = items.indexWhere((t) => t.id == tid);
    if (i < 0) throw const ServerRejected('not-found');
    if (items[i].me == null) {
      final e = TourneyEntry(uid: uid, name: 'Ben');
      items[i] = items[i].withMe(e);
      (tables[tid] ??= []).add(e);
    }
    return true;
  }

  @override
  Future<TourneyReport?> report(String tid, String matchId) async {
    reported.add((tid, matchId));
    return onReport?.call(tid, matchId) ?? const TourneyReport('counted', gained: 4, pts: 4, n: 1);
  }

  @override
  Future<List<TourneyEntry>> standings(String tid, {int limit = 100}) async => [...?tables[tid]]..sort((a, b) => b.pts.compareTo(a.pts));

  @override
  Future<TrophyCase> trophies() async => trophyCase;

  @override
  Future<List<TrophyItem>> trophyItems({int limit = 50}) async => won;

  @override
  Future<List<TourneyEntry>> season(String board, {int limit = 100}) async => seasons[board] ?? const [];
}
