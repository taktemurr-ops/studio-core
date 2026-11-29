/// Çocuk merkezi için günlük oyun süresi sınırı ve ebeveyn paneli.
///
/// Süre yalnızca uygulama ön plandayken sayılır; kayıtlar (son 14 gün, gün
/// ve oyun başına saniye) SharedPreferences'ta, yalnızca bu cihazda tutulur.
/// Sınır dolunca çocuk ekranı kilitlenir; açmak, süre eklemek ya da ayarı
/// değiştirmek ebeveyn kapısının arkasındadır.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/strings.dart';
import 'kids_time_texts.dart';
import 'parental_gate.dart';

String ktTx(String key, String lang, [int? n]) {
  final s = Strings.pick(kKidsTimeTx[key] ?? [key], lang);
  return n == null ? s : s.replaceAll('{n}', '$n');
}

/// Seçilebilir günlük sınırlar (dakika; 0 = sınır yok).
const kKidsLimits = [0, 20, 30, 45, 60, 90, 120];

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Gün gün kullanım: {gün: {oyun: saniye}}. Saf model, testte doğrudan kullanılır.
class KidsUsage {
  final Map<String, Map<String, int>> days;
  KidsUsage([Map<String, Map<String, int>>? d]) : days = d ?? {};

  int secondsOn(String day) => (days[day] ?? const {}).values.fold(0, (a, b) => a + b);

  void add(String day, String game, int seconds) {
    if (seconds <= 0) return;
    final m = days.putIfAbsent(day, () => {});
    m[game] = (m[game] ?? 0) + seconds;
  }

  /// En eski günleri atar (en çok [keep] gün).
  void prune(int keep) {
    final keys = days.keys.toList()..sort();
    while (keys.length > keep) {
      days.remove(keys.removeAt(0));
    }
  }

  String encode() => jsonEncode(days);

  static KidsUsage decode(String? raw) {
    if (raw == null || raw.isEmpty) return KidsUsage();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return KidsUsage({
        for (final e in j.entries)
          e.key: {for (final g in (e.value as Map<String, dynamic>).entries) g.key: (g.value as num).toInt()},
      });
    } catch (_) {
      return KidsUsage();
    }
  }
}

/// Uygulama genelinde tek sayaç.
class KidsTime extends ChangeNotifier with WidgetsBindingObserver {
  KidsTime._();
  static final KidsTime instance = KidsTime._();

  static const _kLimit = 'kids_time.limit';
  static const _kUsage = 'kids_time.usage';
  static const _kBonus = 'kids_time.bonus';

  /// Testte saat değiştirilebilir.
  static DateTime Function() now = DateTime.now;

  int limitMinutes = 0;
  KidsUsage usage = KidsUsage();
  Map<String, int> _bonus = {};
  String? Function()? currentGame;
  Timer? _timer;
  DateTime? _since;
  bool _started = false;

  String get today => _day(now());
  int get bonusToday => _bonus[today] ?? 0;
  int get usedSecondsToday => usage.secondsOn(today) + _pending();
  int get allowedSeconds => (limitMinutes + bonusToday) * 60;
  bool get exceeded => limitMinutes > 0 && usedSecondsToday >= allowedSeconds;
  int get minutesLeft => limitMinutes == 0 ? -1 : math.max(0, (allowedSeconds - usedSecondsToday) ~/ 60);

  int _pending() {
    final s = _since;
    // Sayaç 20 sn'de bir yazılır; daha uzun boşluk cihazın uyuduğu anlamına
    // gelir ve sayılmaz (en çok 90 sn).
    return s == null ? 0 : now().difference(s).inSeconds.clamp(0, 90);
  }

  Future<void> start({String? Function()? game}) async {
    currentGame = game ?? currentGame;
    if (_started) return;
    _started = true;
    final p = await SharedPreferences.getInstance();
    limitMinutes = p.getInt(_kLimit) ?? 0;
    usage = KidsUsage.decode(p.getString(_kUsage));
    try {
      _bonus = {for (final e in (jsonDecode(p.getString(_kBonus) ?? '{}') as Map<String, dynamic>).entries) e.key: (e.value as num).toInt()};
    } catch (_) {
      _bonus = {};
    }
    WidgetsBinding.instance.addObserver(this);
    _resume();
    notifyListeners();
  }

  void _resume() {
    _since = now();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => flush());
  }

  /// Bekleyen süreyi kayda geçirir (ön planda her 20 sn'de bir ve arka plana geçişte).
  Future<void> flush({bool pause = false}) async {
    final s = _since;
    if (s != null) {
      final secs = _pending();
      final g = currentGame?.call() ?? 'hub';
      // Gece yarısını geçen oturum yeni güne yazılır (basit ve yeterli).
      usage.add(today, g, secs);
      usage.prune(14);
      _since = pause ? null : now();
    }
    if (pause) {
      _timer?.cancel();
      _timer = null;
    }
    final p = await SharedPreferences.getInstance();
    await p.setString(_kUsage, usage.encode());
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_timer == null) _resume();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      unawaited(flush(pause: true));
    }
  }

  Future<void> setLimit(int minutes) async {
    limitMinutes = minutes;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kLimit, minutes);
    notifyListeners();
  }

  Future<void> addBonus(int minutes) async {
    _bonus = {today: bonusToday + minutes};
    final p = await SharedPreferences.getInstance();
    await p.setString(_kBonus, jsonEncode(_bonus));
    notifyListeners();
  }

  Future<void> clear() async {
    usage = KidsUsage();
    _bonus = {};
    _since = _timer == null ? null : now();
    final p = await SharedPreferences.getInstance();
    await p.remove(_kUsage);
    await p.remove(_kBonus);
    notifyListeners();
  }

  @visibleForTesting
  void debugReset() {
    _timer?.cancel();
    _timer = null;
    _since = null;
    if (_started) WidgetsBinding.instance.removeObserver(this);
    _started = false;
    limitMinutes = 0;
    usage = KidsUsage();
    _bonus = {};
  }
}

/// Çocuk merkezini sarar: sınır dolunca ekranın üstüne dinlenme sayfası koyar.
class KidsTimeGate extends StatefulWidget {
  final Widget child;
  final String lang;
  final String Function(String gameId)? gameTitle;
  const KidsTimeGate({super.key, required this.child, required this.lang, this.gameTitle});

  @override
  State<KidsTimeGate> createState() => _KidsTimeGateState();
}

class _KidsTimeGateState extends State<KidsTimeGate> {
  final _k = KidsTime.instance;

  @override
  void initState() {
    super.initState();
    _k.addListener(_changed);
  }

  @override
  void dispose() {
    _k.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_k.exceeded) return widget.child;
    return Stack(children: [
      ExcludeSemantics(child: AbsorbPointer(child: widget.child)),
      Positioned.fill(child: KidsRestScreen(lang: widget.lang, gameTitle: widget.gameTitle)),
    ]);
  }
}

class KidsRestScreen extends StatelessWidget {
  final String lang;
  final String Function(String gameId)? gameTitle;
  const KidsRestScreen({super.key, required this.lang, this.gameTitle});

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('kids-rest'),
      color: const Color(0xFF1B2A4A),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.bedtime_rounded, size: 96, color: Color(0xFFFFD54F)),
                const SizedBox(height: 20),
                Text(ktTx('kt_done_title', lang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Text(ktTx('kt_done_body', lang),
                    textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 18, height: 1.35)),
                const SizedBox(height: 36),
                OutlinedButton.icon(
                  key: const ValueKey('kids-rest-parent'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, minimumSize: const Size(48, 48)),
                  onPressed: () async {
                    if (!await parentalGateFor(context, lang) || !context.mounted) return;
                    await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => ParentDashboard(lang: lang, gameTitle: gameTitle),
                    ));
                  },
                  icon: const Icon(Icons.lock_rounded),
                  label: Text(ktTx('kt_parent', lang)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ebeveyn paneli: günlük sınır, bugünkü süre, son 7 gün, en çok oynananlar.
/// Bu sayfaya yalnızca ebeveyn kapısından geçilerek gelinir.
class ParentDashboard extends StatefulWidget {
  final String lang;
  final String Function(String gameId)? gameTitle;
  const ParentDashboard({super.key, required this.lang, this.gameTitle});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  final _k = KidsTime.instance;
  String get lang => widget.lang;

  @override
  void initState() {
    super.initState();
    _k.addListener(_changed);
  }

  @override
  void dispose() {
    _k.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  String _mins(int secs) => ktTx('kt_min', lang, (secs / 60).round());

  @override
  Widget build(BuildContext context) {
    final now = KidsTime.now();
    final week = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    final secs = [for (final d in week) _k.usage.secondsOn(_day(d)) + (_isToday(d) ? _k.usedSecondsToday - _k.usage.secondsOn(_k.today) : 0)];
    final maxS = math.max(60, secs.fold(0, math.max));
    final todayGames = (_k.usage.days[_k.today] ?? const <String, int>{}).entries.where((e) => e.key != 'hub').toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final loc = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(ktTx('kt_title', lang))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(ktTx('kt_limit', lang), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in kKidsLimits)
            ChoiceChip(
              key: ValueKey('kt-limit-$m'),
              label: Text(m == 0 ? ktTx('kt_off', lang) : ktTx('kt_min', lang, m)),
              selected: _k.limitMinutes == m,
              onSelected: (_) => _k.setLimit(m),
            ),
        ]),
        const SizedBox(height: 16),
        Card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ListTile(
              leading: const Icon(Icons.timer_rounded),
              title: Text('${ktTx('kt_today', lang)}: ${_mins(_k.usedSecondsToday)}'),
              subtitle: _k.limitMinutes > 0 ? Text(ktTx('kt_left', lang, _k.minutesLeft)) : null,
            ),
            if (_k.limitMinutes > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: OutlinedButton.icon(
                  key: const ValueKey('kt-extra'),
                  onPressed: () => _k.addBonus(15),
                  icon: const Icon(Icons.more_time_rounded),
                  label: Text(ktTx('kt_extra', lang), textAlign: TextAlign.center),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Text(ktTx('kt_week', lang), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 150,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var j = 0; j < 7; j++)
              Expanded(
                child: Semantics(
                  label: '${loc.formatShortDate(week[j])}: ${_mins(secs[j])}',
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text('${(secs[j] / 60).round()}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 2),
                    Container(
                      height: 100 * secs[j] / maxS + 2,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: j == 6 ? const Color(0xFFFFB74D) : const Color(0xFF64B5F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(loc.narrowWeekdays[week[j].weekday % 7], style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Text(ktTx('kt_top', lang), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        if (todayGames.isEmpty)
          Padding(padding: const EdgeInsets.all(8), child: Text(ktTx('kt_none', lang)))
        else
          for (final e in todayGames.take(5))
            ListTile(
              dense: true,
              leading: const Icon(Icons.videogame_asset_rounded),
              title: Text(widget.gameTitle?.call(e.key) ?? e.key),
              trailing: Text(_mins(e.value)),
            ),
        const SizedBox(height: 16),
        Row(children: [
          const Icon(Icons.phone_android_rounded, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(ktTx('kt_local', lang), style: const TextStyle(fontSize: 13))),
        ]),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('kt-reset'),
            onPressed: _k.clear,
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(ktTx('kt_reset', lang)),
          ),
        ),
      ]),
    );
  }

  bool _isToday(DateTime d) => _day(d) == _k.today;
}
