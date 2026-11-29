/// Canlı etkinlikler (EK6 madde 15): Ramazan, Kurban Bayramı, Yılbaşı,
/// 23 Nisan, yaz turnuvası. Takvim uygulamaya gömülüdür (çevrimdışı da
/// çalışır); uzak yapılandırma (Firestore `live/events` belgesi, Remote
/// Config ile aynı JSON) uygulama güncellemesi olmadan etkinlik ekler,
/// tarih/temayı değiştirir ya da bir etkinliği kapatır.
///
/// JSON biçimi:
/// ```json
/// {"v":1,"off":["summer"],"events":[{"id":"spring27","start":"2027-03-20",
///  "end":"2027-03-27","color":"FF2E9E78","seed":42,"board":true,
///  "title":{"tr":"Bahar Şenliği","en":"Spring Fest"}}]}
/// ```
/// Geçersiz ya da çok büyük yapılandırma yok sayılır; gömülü takvim kalır.
library;

import 'dart:convert';

import '../core/save_store.dart';
import '../core/strings.dart';

class LiveEvent {
  final String id;
  final DateTime start, end; // UTC, end hariç
  final int color;

  /// Yerleşik başlık anahtarı (`xpTx`) ya da uzak yapılandırmadaki diller.
  final String? titleKey;
  final Map<String, String> titles;

  /// Etkinlik bölümünün tohumu (herkese aynı bölüm).
  final int seed;

  /// Etkinlik sıralaması var mı.
  final bool board;

  const LiveEvent({
    required this.id,
    required this.start,
    required this.end,
    required this.color,
    this.titleKey,
    this.titles = const {},
    this.seed = 0,
    this.board = true,
  });

  bool activeAt(DateTime now) {
    final t = now.toUtc();
    return !t.isBefore(start) && t.isBefore(end);
  }

  int daysLeft(DateTime now) => (end.difference(now.toUtc()).inHours / 24).ceil().clamp(0, 999);

  String title(String lang, String Function(String key) tx) {
    if (titles.isNotEmpty) return titles[lang] ?? titles['en'] ?? titles.values.first;
    return titleKey == null ? id : tx(titleKey!);
  }

  int get effectiveSeed => seed != 0 ? seed : id.codeUnits.fold(17, (a, c) => (a * 31 + c) & 0x7FFFFFFF);
}

class LiveEvents {
  static DateTime _d(int y, int m, int d) => DateTime.utc(y, m, d);

  /// Gömülü takvim. Dini bayram tarihleri Diyanet takvimine göre (±1 gün;
  /// uzak yapılandırma düzeltebilir).
  static List<LiveEvent> builtIn() {
    final list = <LiveEvent>[];
    const ramadan = {2027: (2, 7, 3, 12), 2028: (1, 27, 3, 1), 2029: (1, 15, 2, 17), 2030: (1, 5, 2, 8)};
    const adha = {2027: (5, 15, 5, 20), 2028: (5, 4, 5, 9), 2029: (4, 23, 4, 28), 2030: (4, 12, 4, 17)};
    ramadan.forEach((y, r) => list.add(LiveEvent(
        id: 'ramadan$y', start: _d(y, r.$1, r.$2), end: _d(y, r.$3, r.$4), color: 0xFF1B998B, titleKey: 'ev_ramadan')));
    adha.forEach((y, r) => list.add(LiveEvent(
        id: 'adha$y', start: _d(y, r.$1, r.$2), end: _d(y, r.$3, r.$4), color: 0xFFB5523B, titleKey: 'ev_adha')));
    for (var y = 2026; y <= 2030; y++) {
      list.add(LiveEvent(id: 'newyear$y', start: _d(y, 12, 20), end: _d(y + 1, 1, 4), color: 0xFF2F7BD9, titleKey: 'ev_newyear'));
      if (y >= 2027) {
        list.add(LiveEvent(id: 'children$y', start: _d(y, 4, 20), end: _d(y, 4, 27), color: 0xFFE0A100, titleKey: 'ev_children'));
        list.add(LiveEvent(id: 'summer$y', start: _d(y, 7, 1), end: _d(y, 9, 1), color: 0xFFD9822B, titleKey: 'ev_summer'));
      }
    }
    return list;
  }

  static const cacheKey = 'live_events_v1';
  static const maxBytes = 32 * 1024;

  /// Gömülü takvim + uzak yapılandırma. [remote] null/geçersizse yalnız gömülü.
  static List<LiveEvent> merge(String? remote) {
    final base = builtIn();
    if (remote == null || remote.isEmpty || remote.length > maxBytes) return base;
    try {
      final j = jsonDecode(remote);
      if (j is! Map || j['v'] != 1) return base;
      final off = {...((j['off'] as List?) ?? const []).map((e) => '$e')};
      final extra = <String, LiveEvent>{};
      for (final e in (j['events'] as List?) ?? const []) {
        final ev = _parse(e);
        if (ev != null) extra[ev.id] = ev;
      }
      return [
        for (final b in base)
          if (!off.contains(b.id) && !off.contains(b.titleKey?.substring(3)) && !extra.containsKey(b.id)) b,
        ...extra.values.where((e) => !off.contains(e.id)),
      ];
    } catch (_) {
      return base;
    }
  }

  static LiveEvent? _parse(Object? e) {
    if (e is! Map) return null;
    final id = e['id'], s = DateTime.tryParse('${e['start']}'), en = DateTime.tryParse('${e['end']}');
    if (id is! String || id.isEmpty || id.length > 40 || s == null || en == null || !en.isAfter(s)) return null;
    if (en.difference(s).inDays > 120) return null;
    final titles = <String, String>{};
    final t = e['title'];
    if (t is Map) {
      for (final x in t.entries) {
        final l = '${x.key}', v = '${x.value}';
        if (Strings.languages.contains(l) && v.isNotEmpty && v.length <= 60) titles[l] = v;
      }
    }
    final key = e['key'];
    if (titles.isEmpty && (key is! String || !key.startsWith('ev_'))) return null;
    final c = int.tryParse('${e['color'] ?? ''}', radix: 16) ?? 0xFF2E9E78;
    return LiveEvent(
      id: id,
      start: DateTime.utc(s.year, s.month, s.day),
      end: DateTime.utc(en.year, en.month, en.day),
      color: c | 0xFF000000,
      titleKey: titles.isEmpty ? key as String : null,
      titles: titles,
      seed: (e['seed'] as num?)?.toInt() ?? 0,
      board: e['board'] != false,
    );
  }

  static List<LiveEvent> activeAt(List<LiveEvent> all, DateTime now) =>
      [for (final e in all) if (e.activeAt(now)) e]..sort((a, b) => a.end.compareTo(b.end));

  /// Önbellekteki uzak yapılandırmayla etkin etkinlikler (çevrimdışı açılış).
  static Future<List<LiveEvent>> load(KeyValueBackend b) async {
    String? raw;
    try {
      raw = await b.read(cacheKey);
    } catch (_) {}
    return merge(raw);
  }

  /// Yeni uzak yapılandırma geldiğinde önbelleğe yazar (geçerliyse).
  static Future<bool> store(KeyValueBackend b, String remote) async {
    if (remote.length > maxBytes) return false;
    try {
      final j = jsonDecode(remote);
      if (j is! Map || j['v'] != 1) return false;
    } catch (_) {
      return false;
    }
    await b.write(cacheKey, remote);
    return true;
  }
}

/// Uzak yapılandırma kaynağı (Firestore / Remote Config); yoksa null döner.
abstract class LiveEventSource {
  Future<String?> fetch();
}
