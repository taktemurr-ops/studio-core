/// Ödüllü turnuva ekranları (yeni tasarım dili: rd_ui / rd_design):
/// liste (süren / yaklaşan / biten), detay (kurallar, ödüller, canlı
/// sıralama, kayıt ve maç arama), sonuç/ödül ve kupalarım (rozet, unvan,
/// kozmetik, sezon sıralaması).
///
/// Giriş ücretsizdir; ödüllerin parasal değeri yoktur (her ekranda yazar).
/// Çocuk merkezinde turnuva yoktur.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../app/scoped_route.dart';
import '../experience/profile.dart' show studioHubId;
import '../redesign/rd_design.dart';
import '../redesign/rd_ui.dart';
import 'online_service.dart';
import 'online_ui.dart' show avatarOf;
import 'server_api.dart';
import 'tournament_models.dart';
import 'tournament_service.dart';
import 'tournament_texts.dart';

/// Turnuva maçı aç: hızlı eşleşme (turnuva havuzu) ve bekleme odası.
typedef TourneyPlay = Future<void> Function(BuildContext context, TourneyInfo t);

/// Merkezin tasarımı (yoksa kart oyunları merkezininki).
RdDesign tourneyDesign([String? hubId]) =>
    rdDesignFor(hubId ?? studioHubId) ?? rdDesignFor('merkez-kart-oyunlari') ?? rdDesigns.values.first;

/// Bu merkezde turnuva açılabilir mi (çocuk merkezinde yok).
bool tourneyAllowedHere([String? hubId]) {
  final id = hubId ?? studioHubId;
  if (id.contains('cocuk')) return false;
  return !(rdDesignFor(id)?.kids ?? false);
}

/// Evre ve kalan süre hesabı için şimdiki an (UTC).
DateTime _now() => DateTime.now().toUtc();

String _kindName(TourneyInfo t, String lang) => tnx(lang, t.weekly ? 'Weekly tournament' : 'Daily tournament');

Color _badgeColor(String badge) => switch (badge) {
      'gold' => const Color(0xFFFFC83A),
      'silver' => const Color(0xFFCFD8E3),
      'bronze' => const Color(0xFFD98C4A),
      'top10' => const Color(0xFF7FD6FF),
      _ => const Color(0xFF9BE58A),
    };

IconData _badgeIcon(String badge) => switch (badge) {
      'gold' || 'silver' || 'bronze' => Icons.emoji_events_rounded,
      'top10' => Icons.military_tech_rounded,
      _ => Icons.verified_rounded,
    };

/// "Ödüllerin parasal değeri yoktur" notu (bütün turnuva ekranlarında).
class TourneyNoCashNote extends StatelessWidget {
  final String lang;
  const TourneyNoCashNote(this.lang, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Padding(
      key: const ValueKey('tourney-nocash'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, color: p.sub, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            tnx(lang, 'Prizes have no monetary value. They cannot be bought, sold or exchanged for money.'),
            style: TextStyle(color: p.sub, fontSize: 12, height: 1.25, fontWeight: FontWeight.w600),
          ),
        ),
      ]),
    );
  }
}

/// Ortak sayfa: merkez tasarımı, zemin, üst çubuk (geri düğmesi).
class _TourneyPage extends StatelessWidget {
  final String lang;
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;
  final Key? pageKey;
  const _TourneyPage({required this.lang, required this.title, this.subtitle, this.actions = const [], required this.body, this.pageKey});

  @override
  Widget build(BuildContext context) {
    final d = tourneyDesign();
    return RdScope(
      design: d,
      lang: lang,
      child: Builder(
        builder: (c) => Scaffold(
          key: pageKey,
          backgroundColor: d.p.bg.last,
          body: RdBackdrop(
            colors: d.p.bg,
            child: SafeArea(
              child: Column(children: [
                RdTopBar(
                  leading: RdIconBtn(
                    Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(c).backButtonTooltip,
                    onTap: () => Navigator.of(c).maybePop(),
                  ),
                  title: title,
                  subtitle: subtitle,
                  actions: actions,
                ),
                Expanded(child: body),
                // Ödüllerin parasal değeri yoktur: kaydırmadan bağımsız, hep görünür.
                TourneyNoCashNote(lang),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Günlük/haftalık simgesi.
class _KindArt extends StatelessWidget {
  final TourneyInfo t;
  const _KindArt(this.t);

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: p.button),
        boxShadow: [BoxShadow(color: p.button.last.withValues(alpha: 0.4), blurRadius: 8)],
      ),
      child: Icon(t.weekly ? Icons.date_range_rounded : Icons.today_rounded, color: p.onButton, size: 26),
    );
  }
}

// --------------------------------------------------------------------- liste

class TourneyListScreen extends StatefulWidget {
  /// Gösterilecek oyunlar (boş: sunucudaki bütün turnuva oyunları).
  final List<String> gameIds;
  final String lang;
  final String Function(String gameId) gameTitle;
  final TourneyPlay onPlay;
  const TourneyListScreen({super.key, required this.gameIds, required this.lang, required this.gameTitle, required this.onPlay});

  @override
  State<TourneyListScreen> createState() => _TourneyListScreenState();
}

class _TourneyListScreenState extends State<TourneyListScreen> {
  List<TourneyInfo>? _items;
  bool _failed = false;
  int _tab = 0;
  Timer? _tick;

  String get lang => widget.lang;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    List<TourneyInfo>? l;
    try {
      l = await TourneyService.instance.list(widget.gameIds);
    } catch (_) {
      l = null;
    }
    if (!mounted) return;
    setState(() {
      _items = l ?? const [];
      _failed = l == null;
    });
  }

  List<TourneyInfo> _of(TourneyPhase ph) {
    final now = _now();
    final l = [for (final t in _items ?? const <TourneyInfo>[]) if (t.phase(now) == ph) t];
    switch (ph) {
      case TourneyPhase.live:
        l.sort((a, b) => a.end.compareTo(b.end));
      case TourneyPhase.upcoming:
        l.sort((a, b) => a.start.compareTo(b.start));
      case TourneyPhase.ended:
        l.sort((a, b) => b.end.compareTo(a.end));
    }
    return l;
  }

  Future<void> _open(TourneyInfo t) async {
    await Navigator.of(context).push(scopedRoute<void>(
      context,
      (_) => TourneyDetailScreen(info: t, lang: lang, gameTitle: widget.gameTitle, onPlay: widget.onPlay),
    ));
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [tnx(lang, 'Live'), tnx(lang, 'Upcoming'), tnx(lang, 'Finished')];
    return _TourneyPage(
      pageKey: const ValueKey('tourney-list'),
      lang: lang,
      title: tnx(lang, 'Prize Tournaments'),
      subtitle: tnx(lang, 'Free entry'),
      actions: [
        Builder(
          builder: (c) => RdIconBtn(
            Icons.workspace_premium_rounded,
            tooltip: tnx(lang, 'My trophies'),
            onTap: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => TrophyScreen(lang: lang, gameTitle: widget.gameTitle))),
          ),
        ),
      ],
      body: Builder(builder: (c) {
        final items = _items;
        final now = _now();
        final shown = _of(TourneyPhase.values[[1, 0, 2][_tab]]);
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
            RdTabs(labels: tabs, selected: _tab, onSelect: (i) => setState(() => _tab = i)),
            if (items == null)
              const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
            else if (_failed)
              RdEmpty(tnx(lang, 'Tournaments are not available right now.'), icon: Icons.cloud_off_rounded)
            else if (shown.isEmpty)
              RdEmpty(tnx(lang, 'No tournaments right now. Check back soon.'), icon: Icons.emoji_events_outlined)
            else
              for (final t in shown)
                RdRow(
                  rowKey: ValueKey('tourney-${t.id}'),
                  art: _KindArt(t),
                  title: '${widget.gameTitle(t.gameId)} · ${_kindName(t, lang)}',
                  sub: '${tourneyWhen(t, now, lang)} · ${tnx(lang, '{0} players', [t.players])}',
                  trailing: t.me == null ? null : _PtsPill(t.me!.pts),
                  onTap: () => _open(t),
                ),
          ]),
        );
      }),
    );
  }
}

class _PtsPill extends StatelessWidget {
  final int pts;
  const _PtsPill(this.pts);

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(colors: p.button)),
      child: Text('$pts', style: TextStyle(color: p.onButton, fontSize: 15, fontWeight: FontWeight.w900)),
    );
  }
}

// --------------------------------------------------------------------- detay

class TourneyDetailScreen extends StatefulWidget {
  final TourneyInfo info;
  final String lang;
  final String Function(String gameId) gameTitle;
  final TourneyPlay onPlay;
  const TourneyDetailScreen({super.key, required this.info, required this.lang, required this.gameTitle, required this.onPlay});

  @override
  State<TourneyDetailScreen> createState() => _TourneyDetailScreenState();
}

class _TourneyDetailScreenState extends State<TourneyDetailScreen> {
  late TourneyInfo _t = widget.info;
  int _tab = 0;
  List<TourneyEntry>? _rows;
  bool _busy = false;
  String? _note;
  Timer? _tick;

  String get lang => widget.lang;
  TourneyService get svc => TourneyService.instance;

  @override
  void initState() {
    super.initState();
    svc.remember(_t);
    svc.addListener(_onReport);
    _tab = _t.phase(_now()) == TourneyPhase.ended ? 2 : 0;
    unawaited(_loadStandings());
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    svc.removeListener(_onReport);
    _tick?.cancel();
    super.dispose();
  }

  /// Turnuva maçı bitti: sonucu göster, tabloyu yenile.
  void _onReport() {
    final r = svc.lastReport;
    if (!mounted || r == null || svc.lastReportTid != _t.id) return;
    svc.clearReport();
    setState(() => _note = r.counted ? tnx(lang, 'Match counted: +{0} points', [r.gained]) : tnx(lang, 'This match did not count for the tournament.'));
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      final l = await svc.list([_t.gameId]);
      final fresh = l?.where((x) => x.id == _t.id).firstOrNull;
      if (fresh != null && mounted) setState(() => _t = fresh);
    } catch (_) {}
    await _loadStandings();
  }

  Future<void> _loadStandings() async {
    List<TourneyEntry> l;
    try {
      l = await svc.api.standings(_t.id);
    } catch (_) {
      l = const [];
    }
    if (mounted) setState(() => _rows = l);
  }

  Future<void> _join() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _note = null;
    });
    String? err;
    try {
      await svc.api.join(_t.id);
    } on ServerRejected catch (e) {
      final noName = (Online.instance.profile?.name ?? '').trim().isEmpty;
      err = switch (e.code) {
        'failed-precondition' => noName ? tnx(lang, 'Set a player name in your online profile first.') : tnx(lang, 'Registration is closed.'),
        _ => tnx(lang, 'Tournaments are not available right now.'),
      };
    } catch (_) {
      err = tnx(lang, 'Tournaments are not available right now.');
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = err;
    });
    if (err == null) await _refresh();
  }

  Future<void> _play() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _note = null;
    });
    try {
      await widget.onPlay(context, _t);
    } catch (_) {
      if (mounted) setState(() => _note = tnx(lang, 'Tournaments are not available right now.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reward() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TourneyResultScreen(info: _t, lang: lang, gameTitle: widget.gameTitle),
    ));
  }

  Widget _action() {
    final now = _now();
    final ph = _t.phase(now);
    if (ph == TourneyPhase.ended) {
      if (_t.joined && _t.finalized) {
        return RdButton(tnx(lang, 'Your reward'), icon: Icons.emoji_events_rounded, buttonKey: const ValueKey('tourney-reward'), onTap: _reward);
      }
      return RdButton(tnx(lang, 'Finished'), icon: Icons.flag_rounded, secondary: true, onTap: null);
    }
    if (!_t.joined) {
      return RdButton(tnx(lang, 'Join for free'), icon: Icons.how_to_reg_rounded, buttonKey: const ValueKey('tourney-join'), onTap: _busy ? null : _join);
    }
    if (ph == TourneyPhase.upcoming) {
      return RdButton(tnx(lang, 'You are registered'), icon: Icons.check_circle_rounded, secondary: true, onTap: null);
    }
    return RdButton(tnx(lang, 'Find a tournament match'), icon: Icons.bolt_rounded, buttonKey: const ValueKey('tourney-play'), onTap: _busy ? null : _play);
  }

  Widget _hero(RdPalette p) {
    final me = _t.me;
    final now = _now();
    return RdCard(
      padding: const EdgeInsets.all(14),
      colors: p.heroBg,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _KindArt(_t),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_kindName(_t, lang), style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w900)),
              Text('${tourneyWhen(_t, now, lang)} · ${tnx(lang, '{0} players', [_t.players])}',
                  style: TextStyle(color: p.cardText.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
        if (_t.phase(now) == TourneyPhase.live)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: RdBar(1 - _t.end.difference(now).inSeconds / _t.end.difference(_t.start).inSeconds.clamp(1, 1 << 30)),
          ),
        if (me != null) ...[
          const SizedBox(height: 10),
          Row(children: [
            for (final (label, value) in [
              (tnx(lang, 'Points'), '${me.pts}'),
              (tnx(lang, 'Matches'), '${me.n}'),
              (tnx(lang, 'Wins'), '${me.w}'),
              if (me.rank != null) (tnx(lang, 'Standings'), '#${me.rank}'),
            ]) ...[
              Expanded(
                child: Column(children: [
                  FittedBox(child: Text(value, style: TextStyle(color: p.cardText, fontSize: 22, fontWeight: FontWeight.w900))),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.cardText.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
            ],
          ]),
          if (me.n < _t.rules.minGames)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(tnx(lang, 'Not ranked yet (play at least {0} matches)', [_t.rules.minGames]),
                  style: TextStyle(color: p.cardText.withValues(alpha: 0.85), fontSize: 12.5, fontWeight: FontWeight.w600)),
            ),
        ],
      ]),
    );
  }

  Widget _rules(RdPalette p) {
    final r = _t.rules;
    final lines = [
      tnx(lang, 'Free entry'),
      tnx(lang, 'Win: {0} pts · Draw: {1} · Loss: {2}', [r.win, r.draw, r.loss]),
      tnx(lang, '+{0} point for every match you finish', [r.play]),
      tnx(lang, 'Play as many matches as you like until the tournament ends; your points add up on the table. Up to {0} matches count.', [r.maxGames]),
      tnx(lang, 'At most {0} matches against the same opponent count.', [r.maxPerOpp]),
      tnx(lang, 'Play at least {0} matches to be ranked.', [r.minGames]),
      tnx(lang, 'Ties are broken by wins, then by the strength of your opponents.'),
      tnx(lang, 'Only matches against real players from the tournament pool count. Leaving a match counts as a loss.'),
    ];
    return RdCard(
      key: const ValueKey('tourney-rules'),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: Icon(Icons.check_rounded, color: p.accent, size: 18)),
              const SizedBox(width: 8),
              Expanded(child: Text(l, style: TextStyle(color: p.cardText, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600))),
            ]),
          ),
      ]),
    );
  }

  List<Widget> _prizes() => [
        for (final z in _t.prizes)
          RdRow(
            art: Icon(_badgeIcon(z.badge), color: _badgeColor(z.badge), size: 34),
            title: z.band(lang),
            sub: z.items(lang).join(' · '),
            trailing: const SizedBox.shrink(),
          ),
      ];

  List<Widget> _standings(RdPalette p) {
    final rows = _rows;
    if (rows == null) return const [Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))];
    if (rows.isEmpty) return [RdEmpty(tnx(lang, 'Nothing here yet.'), icon: Icons.leaderboard_rounded)];
    final me = svc.api.uid;
    return [
      for (var i = 0; i < rows.length; i++)
        RdRow(
          rowKey: ValueKey('tourney-row-$i'),
          selected: rows[i].uid == me,
          art: SizedBox(
            width: 72,
            child: Row(children: [
              SizedBox(
                width: 30,
                child: Text('${rows[i].rank ?? i + 1}',
                    textAlign: TextAlign.center, style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w900)),
              ),
              Text(avatarOf(rows[i].avatar), style: const TextStyle(fontSize: 28)),
            ]),
          ),
          title: rows[i].name.isEmpty ? '—' : rows[i].name,
          sub: '${tnx(lang, 'Matches')}: ${rows[i].n} · ${tnx(lang, 'Wins')}: ${rows[i].w}',
          trailing: _PtsPill(rows[i].pts),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [tnx(lang, 'Rules'), tnx(lang, 'Prizes'), tnx(lang, 'Standings')];
    return _TourneyPage(
      pageKey: const ValueKey('tourney-detail'),
      lang: lang,
      title: widget.gameTitle(_t.gameId),
      subtitle: tnx(lang, 'Prize Tournaments'),
      body: Builder(builder: (c) {
        final p = RdScope.p(c);
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
            _hero(p),
            Padding(padding: const EdgeInsets.fromLTRB(14, 6, 14, 2), child: _action()),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(tnx(lang, 'Free entry'), style: TextStyle(color: p.sub, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ),
            ),
            if (_note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Text(_note!, key: const ValueKey('tourney-note'), textAlign: TextAlign.center, style: TextStyle(color: p.text, fontSize: 14, fontWeight: FontWeight.w800)),
              ),
            RdTabs(labels: tabs, selected: _tab, onSelect: (i) => setState(() => _tab = i)),
            if (_tab == 0) _rules(p),
            if (_tab == 1) ..._prizes(),
            if (_tab == 2) ..._standings(p),
          ]),
        );
      }),
    );
  }
}

// ----------------------------------------------------------- sonuç ve ödül

class TourneyResultScreen extends StatefulWidget {
  final TourneyInfo info;
  final String lang;
  final String Function(String gameId) gameTitle;
  const TourneyResultScreen({super.key, required this.info, required this.lang, required this.gameTitle});

  @override
  State<TourneyResultScreen> createState() => _TourneyResultScreenState();
}

class _TourneyResultScreenState extends State<TourneyResultScreen> {
  TrophyItem? _item;
  bool _loaded = false;

  String get lang => widget.lang;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    TrophyItem? it;
    try {
      final l = await TourneyService.instance.api.trophyItems();
      it = l.where((x) => x.tid == widget.info.id).firstOrNull;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _item = it;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.info.me;
    return _TourneyPage(
      pageKey: const ValueKey('tourney-result'),
      lang: lang,
      title: tnx(lang, 'Your reward'),
      subtitle: '${widget.gameTitle(widget.info.gameId)} · ${_kindName(widget.info, lang)}',
      body: Builder(builder: (c) {
        final p = RdScope.p(c);
        final it = _item;
        final rank = it?.rank ?? me?.rank;
        return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
          const SizedBox(height: 8),
          Center(child: RdTrophy(icon: _badgeIcon(it?.badge ?? ''), color: _badgeColor(it?.badge ?? 'gold'), size: 130)),
          RdRibbon(tnx(lang, it != null ? 'Congratulations!' : 'Thanks for playing!')),
          if (rank != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(tnx(lang, 'Your rank: {0}', [it != null && it.of > 0 ? '$rank / ${it.of}' : '$rank']),
                  textAlign: TextAlign.center, style: rdTitle(p, 22)),
            ),
          if (me != null)
            RdBoxRow([
              RdBoxTile(icon: Icons.stars_rounded, label: tnx(lang, 'Tournament points'), value: '${me.pts}'),
              RdBoxTile(icon: Icons.sports_esports_rounded, label: tnx(lang, 'Matches'), value: '${me.n}'),
              RdBoxTile(icon: Icons.thumb_up_alt_rounded, label: tnx(lang, 'Wins'), value: '${me.w}'),
            ]),
          if (!_loaded)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
          else if (it != null) ...[
            RdHeader(tnx(lang, 'Your reward'), icon: Icons.card_giftcard_rounded),
            for (final line in it.prize.items(lang))
              RdRow(art: Icon(Icons.check_circle_rounded, color: p.accent, size: 28), title: line, trailing: const SizedBox.shrink()),
          ] else if (me != null && me.n < widget.info.rules.minGames)
            RdEmpty(tnx(lang, 'Not ranked yet (play at least {0} matches)', [widget.info.rules.minGames]), icon: Icons.hourglass_empty_rounded),
        ]);
      }),
    );
  }
}

// ---------------------------------------------------------------- kupalarım

/// Kupalarım: rozetler, unvanlar, kozmetikler ve sezon sıralaması.
class TrophyScreen extends StatefulWidget {
  final String lang;
  final String Function(String gameId) gameTitle;
  const TrophyScreen({super.key, required this.lang, required this.gameTitle});

  /// Şu anki sezon (Türkiye saatiyle ay): 2026-12.
  static String seasonNow([DateTime? now]) {
    final t = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 3));
    return '${t.year}-${t.month.toString().padLeft(2, '0')}';
  }

  @override
  State<TrophyScreen> createState() => _TrophyScreenState();
}

class _TrophyScreenState extends State<TrophyScreen> {
  TrophyCase? _case;
  List<TourneyEntry>? _season;
  final String _key = TrophyScreen.seasonNow();

  String get lang => widget.lang;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final api = TourneyService.instance.api;
    TrophyCase c;
    List<TourneyEntry> s;
    try {
      c = await api.trophies();
    } catch (_) {
      c = const TrophyCase();
    }
    try {
      s = await api.season('${_key}_all', limit: 50);
    } catch (_) {
      s = const [];
    }
    if (!mounted) return;
    setState(() {
      _case = c;
      _season = s;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _TourneyPage(
      pageKey: const ValueKey('tourney-trophies'),
      lang: lang,
      title: tnx(lang, 'My trophies'),
      subtitle: tnx(lang, 'Season {0}', [_key]),
      body: Builder(builder: (c) {
        final p = RdScope.p(c);
        final tc = _case;
        if (tc == null) return const Center(child: CircularProgressIndicator());
        final me = TourneyService.instance.api.uid;
        final season = _season ?? const <TourneyEntry>[];
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
            RdHeader(tnx(lang, 'Badges'), icon: Icons.military_tech_rounded),
            RdBoxRow([
              for (final b in const ['gold', 'silver', 'bronze'])
                RdBoxTile(icon: _badgeIcon(b), iconColor: _badgeColor(b), label: badgeName(b, lang), value: '${tc.badges[b] ?? 0}'),
            ]),
            RdBoxRow([
              for (final b in const ['top10', 'finisher'])
                RdBoxTile(icon: _badgeIcon(b), iconColor: _badgeColor(b), label: badgeName(b, lang), value: '${tc.badges[b] ?? 0}'),
              RdBoxTile(icon: Icons.stars_rounded, label: tnx(lang, 'Tournament points'), value: '${tc.season[_key] ?? 0}'),
            ]),
            RdHeader(tnx(lang, 'Titles'), icon: Icons.workspace_premium_rounded),
            if (tc.titles.isEmpty)
              RdEmpty(tnx(lang, 'Nothing here yet.'), icon: Icons.workspace_premium_outlined)
            else
              for (final t in tc.titles) RdRow(art: Icon(Icons.workspace_premium_rounded, color: _badgeColor('gold'), size: 30), title: titleName(t, lang), trailing: const SizedBox.shrink()),
            RdHeader(tnx(lang, 'Cosmetics'), icon: Icons.palette_rounded),
            if (tc.cosmetics.isEmpty)
              RdEmpty(tnx(lang, 'Nothing here yet.'), icon: Icons.palette_outlined)
            else
              for (final x in tc.cosmetics) RdRow(art: Icon(Icons.auto_awesome_rounded, color: p.accent, size: 30), title: cosmeticName(x, lang), trailing: const SizedBox.shrink()),
            RdHeader(tnx(lang, 'Season ranking'), icon: Icons.leaderboard_rounded),
            if (season.isEmpty)
              RdEmpty(tnx(lang, 'Nothing here yet.'), icon: Icons.leaderboard_outlined)
            else
              for (var i = 0; i < season.length; i++)
                RdRow(
                  selected: season[i].uid == me,
                  art: SizedBox(
                    width: 72,
                    child: Row(children: [
                      SizedBox(
                        width: 30,
                        child: Text('${i + 1}', textAlign: TextAlign.center, style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w900)),
                      ),
                      Text(avatarOf(season[i].avatar), style: const TextStyle(fontSize: 28)),
                    ]),
                  ),
                  title: season[i].name.isEmpty ? '—' : season[i].name,
                  trailing: _PtsPill(season[i].pts),
                ),
          ]),
        );
      }),
    );
  }
}
