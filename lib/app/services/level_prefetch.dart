import 'dart:collection';
import 'dart:convert';

import '../../core/game_rules.dart';
import '../../core/level_plan.dart';

/// Bir bölümün iptal edilebilir arka plan üretimi.
class PrefetchJob {
  final Future<GeneratedLevel> future;
  final void Function() cancel;
  PrefetchJob(this.future, this.cancel);
}

/// Arka plan üreticisi: null dönerse (web, test, gönderilemeyen kurallar)
/// önceden üretim yapılmaz.
typedef PrefetchStarter = PrefetchJob? Function(GameRules rules, LevelSpec spec);

/// Sonraki bölümü arka planda önceden üretir ve saklar (yavaş üreticili
/// türlerde "Sonraki" beklemesiz açılsın).
///
/// * Bellek sınırlı: en fazla [capacity] bölüm; fazlası en eskiden iptal
///   edilip atılır.
/// * Aynı tanım (seed, zorluk, mekanikler, sürüm, mod) eşleşmezse saklanan
///   bölüm kullanılmaz; [take] null döner ve çağıran normal üretir.
/// * [cancelAll] (ekrandan çıkınca) bütün işleri durdurur.
class LevelPrefetcher {
  final PrefetchStarter start;
  final int capacity;
  final LinkedHashMap<String, PrefetchJob> _jobs = LinkedHashMap();
  bool _disposed = false;

  LevelPrefetcher(this.start, {this.capacity = 1}) : assert(capacity >= 1);

  static String keyOf(GameRules rules, LevelSpec spec) =>
      '${rules.runtimeType}#${identityHashCode(rules)}|${jsonEncode(spec.toJson())}';

  /// Bekleyen/saklanan bölüm sayısı.
  int get length => _jobs.length;

  bool has(GameRules rules, LevelSpec spec) => _jobs.containsKey(keyOf(rules, spec));

  /// [spec] için arka plan üretimini başlatır (zaten varsa bir şey yapmaz).
  void prefetch(GameRules rules, LevelSpec spec) {
    if (_disposed) return;
    final key = keyOf(rules, spec);
    if (_jobs.containsKey(key)) return;
    final PrefetchJob? job;
    try {
      job = start(rules, spec);
    } catch (_) {
      return;
    }
    if (job == null) return;
    // Hata olursa yalnızca bu kayıt düşer; işlenmemiş hata sayılmaz.
    job.future.then((_) {}, onError: (Object _) {
      if (identical(_jobs[key], job)) _jobs.remove(key);
    });
    _jobs[key] = job;
    while (_jobs.length > capacity) {
      final oldest = _jobs.keys.first;
      _jobs.remove(oldest)!.cancel();
    }
  }

  /// Saklanan (ya da hâlâ üretilen) bölümü alır ve kayıttan çıkarır.
  /// Eşleşme yoksa null: çağıran bölümü kendisi üretir.
  Future<GeneratedLevel>? take(GameRules rules, LevelSpec spec) {
    final job = _jobs.remove(keyOf(rules, spec));
    return job?.future;
  }

  /// Bütün işleri iptal eder ve saklananları atar.
  void cancelAll() {
    final jobs = _jobs.values.toList();
    _jobs.clear();
    for (final j in jobs) {
      j.cancel();
    }
  }

  void dispose() {
    _disposed = true;
    cancelAll();
  }
}
