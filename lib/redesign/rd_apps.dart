// Yeni tasarımlı uygulama merkezi kabuğu (app_hub.dart'ın parçası). Araç
// açma, kısayollar, bağlantılar, reklam kuralları (yalnız araçtan çıkışta,
// en az 3 dakika arayla), satın alma ve gizlilik ayarları eski kabukla
// aynıdır; ekranlar tasarıma göre çizilir. Sayılar gerçek kullanımdan
// (favoriler, son kullanılanlar, bu kabuğun kullanım günlüğü) gelir.
part of '../apps/app_hub.dart';

class _RdUse {
  final String id;
  final int t;
  final int sec;
  const _RdUse(this.id, this.t, this.sec);

  Map<String, Object> toJson() => {'id': id, 't': t, 'sec': sec};

  static _RdUse? from(Object? o) {
    if (o is! Map) return null;
    return _RdUse(o['id'] as String? ?? '', (o['t'] as num?)?.toInt() ?? 0, (o['sec'] as num?)?.toInt() ?? 0);
  }

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(t);
}

String _rdDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class _RdAppShellState extends State<AppHubShell> {
  final _pager = PageController();
  int _tab = 0;
  int _heroPage = 0;
  int _chip = 0;
  int _colTab = 0;
  String _query = '';
  bool _searchOpen = false;
  final List<_RdUse> _log = [];
  String _name = '';
  StreamSubscription<AppNotice>? _sub;
  late final _LinkObserver _links = _LinkObserver.rd(this);

  AppHubConfig get config => widget.config;
  AppServices get services => widget.services;
  String get lang => widget.lang;
  RdDesign get d => rdDesignFor(config.hubId)!;
  RdPalette get p => d.p;
  RdTx get rx => RdTx(lang);
  String core(String key) => Strings(lang).t(key);

  @override
  void initState() {
    super.initState();
    _sub = services.notices.stream.listen((n) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(core(n.key))));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _shortcuts();
      _openRoute(WidgetsBinding.instance.platformDispatcher.defaultRouteName);
      unawaited(_pendingFromSiri());
    });
    WidgetsBinding.instance.addObserver(_links);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_links);
    _sub?.cancel();
    _pager.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _log.clear();
    try {
      final raw = await services.backend.read('${config.hubId}.rd.log');
      if (raw != null && raw.isNotEmpty) {
        for (final o in jsonDecode(raw) as List) {
          final u = _RdUse.from(o);
          if (u != null && config.tool(u.id) != null) _log.add(u);
        }
      }
    } catch (_) {}
    _name = await services.backend.read('${config.hubId}.rd.name') ?? '';
    if (mounted) setState(() {});
  }

  Future<void> _addLog(AppTool t, int sec) async {
    _log.insert(0, _RdUse(t.id, DateTime.now().millisecondsSinceEpoch, sec));
    if (_log.length > 400) _log.removeRange(400, _log.length);
    await services.backend.write('${config.hubId}.rd.log', jsonEncode([for (final u in _log) u.toJson()]));
  }

  void _openRoute(String? route) {
    final id = toolFromRoute(route);
    if (id == null || !mounted) return;
    for (final t in config.tools) {
      if (t.id == id) unawaited(_open(t));
    }
  }

  Future<void> _pendingFromSiri() async {
    try {
      final pr = await SharedPreferences.getInstance();
      final id = pr.getString(kPendingToolKey);
      if (id == null) return;
      await pr.remove(kPendingToolKey);
      _openRoute('$kShortcutPrefix$id');
    } catch (_) {}
  }

  void _shortcuts() {
    final ids = pickShortcutTools(config, services.favorites, services.recents);
    unawaited(AppShortcuts.install([
      for (final id in ids) (id, config.localized(config.tools.firstWhere((t) => t.id == id).title, lang)),
    ], (id) {
      if (!mounted) return;
      for (final t in config.tools) {
        if (t.id == id) unawaited(_open(t));
      }
    }));
  }

  // ---------------------------------------------------------------- yardımcılar

  String _title(AppTool t) => config.localized(t.title, lang);
  String _tagline(AppTool t) => config.localized(t.tagline, lang);
  Widget _art(AppTool t, double size, {double? radius}) {
    final plain = RdArt(color: t.color, icon: t.icon, size: size, radius: radius ?? size * 0.22);
    final img = d.appArt?.toolFor(t.id);
    return img == null ? plain : RdKitImage(img, width: size, height: size, fallback: plain);
  }
  Widget _scoped(Widget c) => RdScope(design: d, lang: lang, child: c);

  /// Çizim paketi: aracın büyük çizimi (detay, kahraman); yoksa kare çizimi.
  Widget _bigArt(AppTool t, double w, double h) {
    final img = d.appArt?.detail[t.id];
    final small = _art(t, math.min(w, h), radius: 28);
    return img == null ? small : RdKitImage(img, width: w, height: h, fallback: small);
  }

  /// Çizim paketi simgesi; yoksa malzeme simgesi (düğme renginde).
  Widget _aicon(String name, IconData fb, {double size = 28}) =>
      RdKitIcon(d.appArt?.icons[name], fb, size: size, color: p.button.first);
  List<String> get _navLabels => [rx.t('home'), rx.t('explore'), core('collection'), core('profile')];

  Future<R?> _push<R>(Widget Function(BuildContext) page) =>
      Navigator.of(context).push<R>(MaterialPageRoute<R>(builder: page));

  Widget _back(BuildContext c) => RdIconBtn(Icons.arrow_back_rounded,
      tooltip: MaterialLocalizations.of(c).backButtonTooltip, onTap: () => Navigator.of(c).maybePop());

  Widget _frame({required Widget body, int? nav}) {
    return _scoped(Builder(builder: (c) {
      return Scaffold(
        backgroundColor: p.bg.last,
        body: RdBackdrop(colors: p.bg, child: SafeArea(bottom: nav == null, child: body)),
        bottomNavigationBar: nav == null
            ? null
            : RdNavBar(
                index: nav,
                labels: _navLabels,
                onTap: (i) {
                  Navigator.of(c).popUntil((r) => r.isFirst);
                  if (mounted) setState(() => _tab = i);
                },
              ),
      );
    }));
  }

  List<AppTool> get _featured {
    final out = <AppTool>[];
    for (final id in [...?d.appArt?.home, ...config.featured]) {
      final t = config.tool(id);
      if (t != null && !out.contains(t)) out.add(t);
    }
    for (final t in config.tools) {
      if (!out.contains(t)) out.add(t);
    }
    return out;
  }

  List<AppCategory> get _cats => [for (final c in config.categories) if (config.tools.any((t) => t.category == c.id)) c];

  List<AppTool> _filtered() {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      return [
        for (final t in config.tools)
          if (_title(t).toLowerCase().contains(q) ||
              _tagline(t).toLowerCase().contains(q) ||
              t.keywords.any((k) => k.toLowerCase().contains(q)))
            t,
      ];
    }
    final cats = _cats;
    if (_chip <= 0 || _chip > cats.length) return config.tools;
    final id = cats[_chip - 1].id;
    return [for (final t in config.tools) if (t.category == id) t];
  }

  int _uses(AppTool t) => _log.where((u) => u.id == t.id).length;
  int get _distinct => {for (final u in _log) u.id}.length;
  int get _activeDays => {for (final u in _log) _rdDay(u.time)}.length;
  String get _playerName => _name.isNotEmpty ? _name : rx.t('player');

  // ---------------------------------------------------------------- araç açma

  Future<void> _open(AppTool tool) async {
    await services.touchRecent(tool.id);
    if (!mounted) return;
    final watch = Stopwatch()..start();
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => AppToolPage(config: config, tool: tool, services: services, lang: lang),
    ));
    final sec = watch.elapsed.inSeconds;
    await _addLog(tool, sec);
    if (!mounted) return;
    // Kısa bir bakıştan sonra sonuç ekranı açılmaz (araçtan hızla çıkılabilsin).
    String? next;
    if (sec >= 10) {
      next = await _push<String>((c) => _resultPage(tool, sec));
    }
    // Araçtan çıkış doğal bir aradır; kurallar uygunsa geçiş reklamı.
    await services.naturalBreak();
    if (!mounted) return;
    setState(() {});
    _shortcuts();
    if (next == 'again') unawaited(_open(tool));
  }

  // ---------------------------------------------------------------- iskelet

  void _setTab(int i) => setState(() => _tab = i);

  /// Akış ekranları (rd_apps_flow.dart) için durum güncellemesi.
  void _rdSet(VoidCallback f) => setState(f);

  @override
  Widget build(BuildContext context) {
    final body = switch (_tab) {
      1 => _exploreTab(),
      2 => _collectionTab(),
      3 => _profileTab(),
      _ => _homeTab(),
    };
    return _scoped(Scaffold(
      key: const ValueKey('rd-shell'),
      backgroundColor: p.bg.last,
      body: RdBackdrop(colors: p.bg, child: SafeArea(bottom: false, child: body)),
      bottomNavigationBar: RdNavBar(
        index: _tab,
        labels: _navLabels,
        onTap: (i) => setState(() {
          _tab = i;
          _searchOpen = false;
          _query = '';
        }),
      ),
    ));
  }

  Widget _topIcon(RdTop t) {
    switch (t) {
      case RdTop.bell:
        return RdIconBtn(Icons.notifications_rounded,
            tooltip: d.specialTitle.of(lang), color: p.button.first, onTap: () => _push((c) => _specialPage()));
      case RdTop.search:
        return RdIconBtn(Icons.search_rounded,
            tooltip: rx.t('search'),
            onTap: () => setState(() {
                  _tab = 1;
                  _searchOpen = true;
                }));
      case RdTop.crown:
      case RdTop.gift:
        return RdIconBtn(Icons.workspace_premium_rounded, tooltip: core('shop'), onTap: () => _push((c) => _settingsPage()));
    }
  }

  // ---------------------------------------------------------------- Ana Sayfa

  Widget _homeTab() {
    final feat = _featured;
    final hero = feat.take(3).toList();
    final rest = feat.skip(hero.length).toList();
    final title = switch (d.title) {
      RdTitle.hub => config.localized(config.title, lang),
      RdTitle.home => rx.t('home'),
      RdTitle.greet => rx.t('hello'),
    };
    return ListView(key: const ValueKey('rd-home'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: d.title == RdTitle.home
            ? Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: p.button)),
                child: Icon(Icons.home_rounded, color: p.onButton, size: 26),
              )
            : const RdHubBadge(),
        title: title,
        size: 21,
        actions: [for (final t in d.top) _topIcon(t)],
      ),
      if (hero.isNotEmpty) _heroPager(hero),
      ..._homeGrid(rest),
      // Aşağı kaydırma: Kategoriler, Tüm uygulamalar, Merkeze özel alanlar.
      ..._flowHome(),
    ]);
  }

  Widget _heroPager(List<AppTool> hero) {
    final ts = MediaQuery.textScalerOf(context).scale(1);
    return Column(children: [
      SizedBox(
        height: 200 + 40 * (ts - 1).clamp(0.0, 1.5),
        child: PageView.builder(
          controller: _pager,
          itemCount: hero.length,
          onPageChanged: (i) => setState(() => _heroPage = i),
          itemBuilder: (c, i) {
            final t = hero[i];
            return RdHero(
              title: _title(t),
              subtitle: _tagline(t),
              button: d.play.of(lang),
              art: (s) => d.appArt?.hero[t.id] != null
                  ? RdKitImage(d.appArt!.hero[t.id]!, width: s, height: s, fallback: _art(t, s * 0.9))
                  : d.appArt?.detail[t.id] != null
                      ? _bigArt(t, s, s)
                      : _art(t, s * 0.9),
              onTap: () => _push((c) => _detailPage(t)),
            );
          },
        ),
      ),
      const SizedBox(height: 4),
      RdDots(hero.length, _heroPage),
    ]);
  }

  Widget _gridOf(List<AppTool> list, {int cols = 2, double aspect = 1.0, bool hearts = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: LayoutBuilder(builder: (c, box) {
        final ts = MediaQuery.textScalerOf(c).scale(1);
        final w = (box.maxWidth - 10 * (cols - 1)) / cols;
        final h = w / aspect + 18 * (ts - 1).clamp(0.0, 1.5);
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final t in list)
            SizedBox(
              width: w,
              height: h,
              child: RdTile(
                tileKey: ValueKey('rd-tile-${t.id}'),
                art: (s) => _art(t, s * 0.8),
                title: _title(t),
                fav: hearts ? services.isFavorite(t.id) : null,
                onTap: () => _push((c) => _detailPage(t)),
              ),
            ),
        ]);
      }),
    );
  }

  Widget _wideTile(AppTool t) {
    return RdCard(
      onTap: () => _push((c) => _detailPage(t)),
      semantics: _title(t),
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        _art(t, 60),
        const SizedBox(width: 14),
        Expanded(
          child: Text(_title(t),
              maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.cardText, fontSize: 19, fontWeight: FontWeight.w900)),
        ),
        Icon(Icons.chevron_right_rounded, color: p.cardText),
      ]),
    );
  }

  List<Widget> _homeGrid(List<AppTool> rest) {
    List<AppTool> take(int n, [int skip = 0]) => rest.skip(skip).take(n).toList();
    switch (d.home) {
      case RdHome.grid4:
        return [_gridOf(take(4))];
      case RdHome.grid4wide:
        return [_gridOf(take(4)), if (rest.length > 4) _wideTile(rest[4])];
      case RdHome.grid2wide:
        return [_gridOf(take(2)), if (rest.length > 2) _wideTile(rest[2])];
      case RdHome.big2small3:
        return [_gridOf(take(2)), _gridOf(take(3, 2), cols: 3, aspect: 0.82)];
      case RdHome.grid3quick:
        return [
          _gridOf(take(3), cols: 3, aspect: 0.78),
          RdHeader(d.quickTitle?.of(lang) ?? rx.t('popular'), icon: Icons.bolt_rounded, action: rx.t('all'), onAction: () => setState(() => _tab = 1)),
          _gridOf(take(3, 3), cols: 3, aspect: 0.9),
        ];
    }
  }

  // ---------------------------------------------------------------- Keşfet

  Widget _exploreTab() {
    final list = _filtered();
    final cats = _cats;
    final body = <Widget>[];
    if (list.isEmpty) {
      body.add(RdEmpty(rx.t('no_results'), icon: Icons.search_off_rounded));
    } else {
      switch (d.explore) {
        case RdExplore.list:
          for (final t in list) {
            body.add(RdRow(
              rowKey: ValueKey('rd-row-${t.id}'),
              art: _art(t, 52),
              title: _title(t),
              sub: _tagline(t),
              onTap: () => _push((c) => _detailPage(t)),
            ));
          }
          break;
        case RdExplore.popularList:
          final pop = [...list]..sort((a, b) => _uses(b).compareTo(_uses(a)));
          body.add(RdHeader(const T('Popüler Araçlar', 'Popular Tools').of(lang), icon: Icons.local_fire_department_rounded));
          body.add(_gridOf(pop.take(3).toList(), cols: 3, aspect: 0.8, hearts: true));
          body.add(RdHeader(const T('Tüm Araçlar', 'All Tools').of(lang), icon: Icons.local_fire_department_rounded));
          for (final t in list) {
            body.add(RdRow(
              rowKey: ValueKey('rd-row-${t.id}'),
              art: _art(t, 44),
              title: _title(t),
              onTap: () => _push((c) => _detailPage(t)),
            ));
          }
          break;
        case RdExplore.featuredCats:
        case RdExplore.grid:
          body.add(_gridOf(list, hearts: true, aspect: 0.95));
          break;
      }
    }
    return ListView(key: const ValueKey('rd-explore'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: d.appArt?.icons['explore'] != null
            ? _aicon('explore', Icons.explore_rounded, size: 40)
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [p.hero?.first ?? p.card.first, p.border])),
                child: const Icon(Icons.explore_rounded, color: Colors.white, size: 26),
              ),
        title: rx.t('explore'),
        subtitle: d.exploreSub?.of(lang),
        actions: [
          RdIconBtn(Icons.grid_view_rounded, tooltip: d.selectTitle.of(lang), onTap: () => _push((c) => _selectPage())),
          RdIconBtn(_searchOpen ? Icons.close_rounded : Icons.search_rounded,
              tooltip: rx.t('search'),
              onTap: () => setState(() {
                    _searchOpen = !_searchOpen;
                    if (!_searchOpen) _query = '';
                  })),
        ],
      ),
      if (_searchOpen)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
          child: TextField(
            key: const ValueKey('rd-search'),
            autofocus: true,
            onChanged: (v) => setState(() => _query = v),
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: rx.t('search'),
              hintStyle: TextStyle(color: p.sub),
              prefixIcon: Icon(Icons.search_rounded, color: p.sub),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.08),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: p.border)),
            ),
          ),
        ),
      if (_query.trim().isEmpty)
        RdChips(
          labels: [rx.t('all'), for (final c in cats) config.localized(c.title, lang)],
          selected: _chip.clamp(0, cats.length),
          onSelect: (i) => setState(() => _chip = i),
        ),
      ...body,
    ]);
  }

  // ---------------------------------------------------------------- Detay

  Widget _detailPage(AppTool t) {
    return StatefulBuilder(builder: (c, set) {
      final fav = services.isFavorite(t.id);
      return _frame(
        nav: 1,
        body: Builder(builder: (c) {
          return ListView(key: ValueKey('rd-detail-${t.id}'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(
              leading: _back(c),
              title: '',
              actions: [
                RdIconBtn(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    tooltip: appTx(fav ? 'remove_fav' : 'add_fav', lang),
                    color: fav ? const Color(0xFFFF4F7A) : null,
                    onTap: () async {
                      await services.toggleFavorite(t.id);
                      set(() {});
                      if (mounted) setState(() {});
                    }),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                _art(t, 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_title(t), style: rdTitle(p, 26, italic: d.italic)),
                    const SizedBox(height: 4),
                    Text(_tagline(t), style: TextStyle(color: p.sub, fontSize: 14, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            Center(
              child: Container(
                decoration: d.appArt?.toolFor(t.id) != null
                    ? null
                    : BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(color: t.color.withValues(alpha: 0.5), blurRadius: 30)],
                      ),
                child: d.appArt?.detail[t.id] != null
                    ? _bigArt(t, MediaQuery.sizeOf(c).width - 32, math.min((MediaQuery.sizeOf(c).width - 32) * 0.8, 320))
                    : _art(t, math.min(MediaQuery.sizeOf(c).width * 0.6, 240), radius: 28),
              ),
            ),
            if (t.disclaimer != AppDisclaimer.none)
              Padding(padding: const EdgeInsets.only(top: 10), child: AppDisclaimerBanner(kind: t.disclaimer, lang: lang)),
            RdBoxRow([
              for (final b in d.detailBoxes) RdBoxTile(icon: b.icon, label: b.label.of(lang), iconColor: b.color),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: RdButton(d.play.of(lang), buttonKey: const ValueKey('rd-detail-play'), onTap: () => _open(t)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: RdButton(rdFlowTx('review_controls', lang),
                  icon: Icons.tune_rounded,
                  secondary: true,
                  height: 46,
                  fontSize: 16,
                  buttonKey: const ValueKey('rd-detail-controls'),
                  onTap: () => _push((c) => _flowSetupPage(t))),
            ),
            RdCard(
              child: Row(children: [
                Icon(Icons.info_outline_rounded, color: p.button.first),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${rx.t('uses')}: ${_uses(t)} · ${config.localized((_cats.where((c) => c.id == t.category).firstOrNull?.title) ?? config.title, lang)}',
                    style: TextStyle(color: p.cardText, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
          ]);
        }),
      );
    });
  }

  // ---------------------------------------------------------------- Seçim (kategori)

  Widget _selectPage() {
    var sel = _chip;
    return StatefulBuilder(builder: (c, set) {
      final cats = _cats;
      return _frame(
        body: Builder(builder: (c) {
          return Column(children: [
            RdTopBar(leading: _back(c), title: d.selectTitle.of(lang), subtitle: d.selectSub?.of(lang)),
            Expanded(
              child: ListView(key: const ValueKey('rd-select'), children: [
                for (var i = 0; i <= cats.length; i++)
                  RdRow(
                    rowKey: ValueKey('rd-cat-$i'),
                    selected: sel == i,
                    art: d.appArt?.icons[i == 0 ? 'c:all' : 'c:${cats[i - 1].id}'] != null
                        ? _aicon(i == 0 ? 'c:all' : 'c:${cats[i - 1].id}', Icons.apps_rounded, size: 48)
                        : Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(colors: [p.border, p.card.last])),
                            child: Icon(i == 0 ? Icons.apps_rounded : cats[i - 1].icon, color: Colors.white),
                          ),
                    title: i == 0 ? rx.t('all') : config.localized(cats[i - 1].title, lang),
                    sub: rx.t('tools_n', [i == 0 ? config.tools.length : config.tools.where((t) => t.category == cats[i - 1].id).length]),
                    trailing: RdRadio(sel == i),
                    onTap: () => set(() => sel = i),
                  ),
              ]),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12 + MediaQuery.paddingOf(c).bottom),
              child: RdButton(d.selectGo.of(lang), icon: Icons.check_rounded, buttonKey: const ValueKey('rd-select-go'), onTap: () {
                Navigator.of(c).popUntil((r) => r.isFirst);
                setState(() {
                  _chip = sel;
                  _tab = 1;
                });
              }),
            ),
          ]);
        }),
      );
    });
  }

  // ---------------------------------------------------------------- Sonuç

  Widget _resultPage(AppTool t, int sec) {
    return StatefulBuilder(builder: (c, set) => _frame(body: Builder(builder: (c) {
      final fav = services.isFavorite(t.id);
      return ListView(key: const ValueKey('rd-result'), padding: const EdgeInsets.only(bottom: 20), children: [
        RdTopBar(leading: _back(c), title: d.resultHead.of(lang), center: true, actions: const [SizedBox(width: 44)]),
        Center(
          child: d.appArt?.trophy != null
              ? RdKitImage(d.appArt!.trophy!, width: 230, height: 190, fallback: RdTrophy(icon: d.resultIcon, size: 140, color: const Color(0xFF3BE07A)))
              : RdTrophy(icon: d.resultIcon, size: 140, color: const Color(0xFF3BE07A)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(d.resultBanner.of(lang),
              textAlign: TextAlign.center, style: rdTitle(p, 32, italic: d.italic)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Text(_title(t), textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        RdCard(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _art(t, 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(rx.t('usage_time'), style: TextStyle(color: p.cardText.withValues(alpha: 0.8), fontSize: 13)),
                Text(sec >= 60 ? rx.t('mins', [(sec / 60).round()]) : rx.t('secs', [sec]),
                    style: TextStyle(color: p.cardText, fontSize: 28, fontWeight: FontWeight.w900)),
              ]),
            ),
          ]),
        ),
        RdBoxRow([
          RdBoxTile(icon: Icons.bar_chart_rounded, label: rx.t('opened_n'), value: '${_uses(t)}'),
          RdBoxTile(
            icon: fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            label: rx.t('favorites'),
            iconColor: const Color(0xFFFF4F7A),
            onTap: () async {
              await services.toggleFavorite(t.id);
              set(() {});
            },
          ),
          RdBoxTile(icon: Icons.history_rounded, label: d.specialTitle.of(lang), onTap: () => _push((c) => _specialPage())),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: RdButton(rx.t('reopen'), icon: Icons.refresh_rounded, buttonKey: const ValueKey('rd-result-next'), onTap: () => Navigator.of(c).pop('again')),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: RdButton(rx.t('home'), icon: Icons.home_rounded, secondary: true, height: 48, fontSize: 16, onTap: () => Navigator.of(c).pop('home')),
        ),
      ]);
    })));
  }

  // ---------------------------------------------------------------- Merkeze özel

  Widget _specialPage() {
    switch (d.special) {
      case RdSpecial.weekly:
        return _weeklyPage();
      case RdSpecial.today:
        return _todayPage();
      case RdSpecial.saved:
        return _savedPage();
      case RdSpecial.categories:
        return _selectPage();
      default:
        return _historyPage();
    }
  }

  Widget _historyPage() {
    return StatefulBuilder(builder: (c, set) {
      var chip = 0;
      return StatefulBuilder(builder: (c, set2) {
        return _frame(
          nav: 0,
          body: Builder(builder: (c) {
            final cats = _cats;
            final now = DateTime.now();
            final today = _rdDay(now);
            final yest = _rdDay(now.subtract(const Duration(days: 1)));
            final weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
            final groups = <String, List<_RdUse>>{};
            for (final u in _log) {
              final t = config.tool(u.id)!;
              if (chip > 0 && t.category != cats[chip - 1].id) continue;
              final k = _rdDay(u.time) == today
                  ? rx.t('today')
                  : _rdDay(u.time) == yest
                      ? rx.t('yesterday')
                      : (u.time.isAfter(weekStart) ? rx.t('this_week') : rx.t('earlier'));
              groups.putIfAbsent(k, () => []).add(u);
            }
            return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
              RdTopBar(leading: _back(c), title: d.specialTitle.of(lang), subtitle: d.specialSub?.of(lang)),
              RdChips(
                labels: [rx.t('all'), for (final c in cats) config.localized(c.title, lang)],
                selected: chip.clamp(0, cats.length),
                onSelect: (i) => set2(() => chip = i),
              ),
              if (groups.isEmpty) RdEmpty(rx.t('empty_history'), icon: Icons.history_rounded),
              for (final e in groups.entries) ...[
                RdHeader(e.key, icon: Icons.calendar_today_rounded),
                for (final u in e.value.take(50))
                  RdRow(
                    art: _art(config.tool(u.id)!, 40),
                    title: _title(config.tool(u.id)!),
                    sub: '${u.time.hour.toString().padLeft(2, '0')}:${u.time.minute.toString().padLeft(2, '0')}'
                        ' · ${u.sec >= 60 ? rx.t('mins', [(u.sec / 60).round()]) : rx.t('secs', [u.sec])}',
                    onTap: () => _push((c) => _detailPage(config.tool(u.id)!)),
                  ),
              ],
            ]);
          }),
        );
      });
    });
  }

  List<int> _weekCounts(DateTime start) {
    return [
      for (var i = 0; i < 7; i++)
        _log.where((u) => _rdDay(u.time) == _rdDay(start.add(Duration(days: i)))).length,
    ];
  }

  Widget _weeklyPage() {
    var offset = 0;
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 0,
        body: Builder(builder: (c) {
          final now = DateTime.now();
          final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1 + 7 * offset));
          final counts = _weekCounts(start);
          final maxC = math.max(1, counts.fold(0, math.max));
          final active = counts.where((n) => n > 0).length;
          final mins = _log
              .where((u) => !u.time.isBefore(start) && u.time.isBefore(start.add(const Duration(days: 7))))
              .fold(0, (a, u) => a + u.sec) ~/ 60;
          final loc = MaterialLocalizations.of(c);
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(leading: _back(c), title: d.specialTitle.of(lang)),
            RdCard(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(children: [
                RdIconBtn(Icons.chevron_left_rounded, tooltip: loc.previousPageTooltip, onTap: () => set(() => offset++)),
                Expanded(
                  child: Text(offset == 0 ? rx.t('this_week') : '${start.day}.${start.month} – ${start.add(const Duration(days: 6)).day}.${start.add(const Duration(days: 6)).month}',
                      textAlign: TextAlign.center, style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                RdIconBtn(Icons.chevron_right_rounded, tooltip: loc.nextPageTooltip, onTap: offset > 0 ? () => set(() => offset--) : null),
              ]),
            ),
            RdCard(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
              child: SizedBox(
                height: 160,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Semantics(
                        label: '${loc.narrowWeekdays[(i + 1) % 7]}: ${counts[i]}',
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                          Container(
                            height: 8 + 112.0 * counts[i] / maxC,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.accent, Color.lerp(p.accent, Colors.black, 0.3)!]),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(loc.narrowWeekdays[(i + 1) % 7], style: TextStyle(color: p.cardText, fontSize: 12, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
            RdBoxRow([
              RdBoxTile(icon: Icons.bar_chart_rounded, label: rx.t('uses'), value: '${counts.fold(0, (a, b) => a + b)}'),
              RdBoxTile(icon: Icons.timer_rounded, label: rx.t('usage_time'), value: rx.t('mins', [mins])),
              RdBoxTile(icon: Icons.calendar_month_rounded, label: rx.t('active_days'), value: '$active'),
            ]),
            RdCard(
              child: Row(children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(alignment: Alignment.center, children: [
                    CircularProgressIndicator(value: active / 7, strokeWidth: 7, color: p.accent, backgroundColor: Colors.black26),
                    Icon(Icons.directions_run_rounded, color: p.accent),
                  ]),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(rx.t('week_goal'), style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w900)),
                    Text(rx.t('days_of_7', [active]), style: TextStyle(color: p.cardText, fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    RdBar(active / 7),
                  ]),
                ),
              ]),
            ),
          ]);
        }),
      );
    });
  }

  Widget _todayPage() {
    return _frame(
      nav: 0,
      body: Builder(builder: (c) {
        final today = _rdDay(DateTime.now());
        final used = <String>[];
        for (final u in _log) {
          if (_rdDay(u.time) == today && !used.contains(u.id)) used.add(u.id);
        }
        const goal = 3;
        final todo = <AppTool>[
          for (final id in used)
            if (config.tool(id) != null) config.tool(id)!,
        ];
        for (final t in [for (final id in services.favorites) if (config.tool(id) != null) config.tool(id)!, ..._featured]) {
          if (todo.length >= math.max(goal, used.length) + 1) break;
          if (!todo.contains(t)) todo.add(t);
        }
        final done = math.min(goal, used.length);
        return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
          RdTopBar(leading: _back(c), title: d.specialTitle.of(lang), subtitle: d.specialSub?.of(lang)),
          RdCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(rx.t('daily_goal'), style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w900))),
                Text('%${(done * 100 / goal).round()}', style: TextStyle(color: p.accent, fontSize: 18, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 8),
              RdBar(done / goal),
              const SizedBox(height: 4),
              Text(rx.t('goal_tools', [goal]), style: TextStyle(color: p.cardText.withValues(alpha: 0.8), fontSize: 13)),
            ]),
          ),
          for (final t in todo)
            RdRow(
              art: Icon(used.contains(t.id) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  color: used.contains(t.id) ? const Color(0xFF2FC45A) : p.cardText, size: 30),
              title: _title(t),
              sub: _tagline(t),
              onTap: () => _open(t),
            ),
          if (d.appArt?.special != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                child: ExcludeSemantics(
                  child: RdKitImage(d.appArt!.special!, width: MediaQuery.sizeOf(c).width * 0.9, height: MediaQuery.sizeOf(c).width * 0.5),
                ),
              ),
            ),
        ]);
      }),
    );
  }

  Widget _savedPage() {
    var chip = 0;
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 2,
        body: Builder(builder: (c) {
          final cats = _cats;
          final favs = [
            for (final id in services.favorites)
              if (config.tool(id) != null && (chip == 0 || config.tool(id)!.category == cats[chip - 1].id)) config.tool(id)!,
          ];
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(leading: _back(c), title: d.specialTitle.of(lang), subtitle: d.specialSub?.of(lang)),
            RdChips(
              labels: [rx.t('all'), for (final c in cats) config.localized(c.title, lang)],
              selected: chip.clamp(0, cats.length),
              onSelect: (i) => set(() => chip = i),
            ),
            if (favs.isEmpty) RdEmpty(rx.t('empty_saved_tools'), icon: Icons.favorite_border_rounded) else _gridOf(favs, hearts: true, aspect: 0.95),
          ]);
        }),
      );
    });
  }

  // ---------------------------------------------------------------- Koleksiyon

  Widget _collectionTab() {
    final tabs = d.tabs;
    final i = _colTab.clamp(0, tabs.length - 1);
    final body = <Widget>[];
    final favs = [for (final id in services.favorites) if (config.tool(id) != null) config.tool(id)!];
    final recents = [for (final id in services.recents) if (config.tool(id) != null) config.tool(id)!];
    switch (tabs[i].$1) {
      case RdTab.all:
        final cats = _cats;
        body.add(_gridCats(cats));
        body.add(RdHeader(rx.t('favorites'), icon: Icons.favorite_rounded));
        body.add(favs.isEmpty
            ? RdEmpty(rx.t('empty_saved_tools'), icon: Icons.favorite_border_rounded)
            : _gridOf(favs, cols: 3, aspect: 0.8, hearts: true));
        body.add(RdHeader(const T('Son Açılanlar', 'Recently Opened').of(lang), icon: Icons.history_rounded));
        for (final t in recents.take(5)) {
          body.add(RdRow(art: _art(t, 44), title: _title(t), trailing: const RdPlayDot(), onTap: () => _open(t)));
        }
        break;
      case RdTab.saved:
      case RdTab.themes:
      case RdTab.cards:
      case RdTab.sections:
        if (favs.isEmpty) body.add(RdEmpty(rx.t('empty_saved_tools'), icon: Icons.favorite_border_rounded));
        for (final t in favs) {
          body.add(RdRow(
            art: _art(t, 48),
            title: _title(t),
            trailing: const Icon(Icons.favorite_rounded, color: Color(0xFF7CE04A)),
            onTap: () => _push((c) => _detailPage(t)),
          ));
        }
        break;
      case RdTab.recent:
        if (recents.isEmpty) body.add(RdEmpty(rx.t('empty_recent'), icon: Icons.history_rounded));
        for (final t in recents) {
          body.add(RdRow(art: _art(t, 48), title: _title(t), sub: _tagline(t), trailing: const RdPlayDot(), onTap: () => _open(t)));
        }
        break;
      case RdTab.achievements:
        final used = [for (final t in config.tools) if (_uses(t) > 0) t]..sort((a, b) => _uses(b).compareTo(_uses(a)));
        if (used.isEmpty) body.add(RdEmpty(rx.t('empty_recent'), icon: Icons.workspace_premium_outlined));
        body.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: LayoutBuilder(builder: (c, box) {
            final w = (box.maxWidth - 20) / 3;
            return Wrap(spacing: 10, runSpacing: 10, children: [
              for (final t in used)
                SizedBox(
                  width: w,
                  child: Semantics(
                    button: true,
                    label: '${_title(t)}: ${_uses(t)}',
                    child: GestureDetector(
                      onTap: () => _push((c) => _detailPage(t)),
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFFC83A), width: 3)),
                          child: ClipOval(child: _art(t, w * 0.62, radius: w)),
                        ),
                        const SizedBox(height: 4),
                        Text(_title(t),
                            maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontSize: 12, fontWeight: FontWeight.w800)),
                        Text(rx.t('played_n', [_uses(t)]), style: TextStyle(color: p.sub, fontSize: 11)),
                      ]),
                    ),
                  ),
                ),
            ]);
          }),
        ));
        body.add(RdHeader(const T('Son Açılanlar', 'Recently Opened').of(lang), icon: Icons.history_rounded));
        body.add(_gridOf(recents.take(3).toList(), cols: 3, aspect: 0.8));
        break;
    }
    return ListView(key: const ValueKey('rd-collection'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: _aicon('collection', Icons.layers_rounded, size: 34),
        title: core('collection'),
        subtitle: d.collectionSub?.of(lang),
        actions: [
          RdIconBtn(Icons.search_rounded,
              tooltip: rx.t('search'),
              onTap: () => setState(() {
                    _tab = 1;
                    _searchOpen = true;
                  })),
        ],
      ),
      if (tabs.length > 1) RdTabs(labels: [for (final t in tabs) t.$2.of(lang)], selected: i, onSelect: (k) => setState(() => _colTab = k)),
      ...body,
    ]);
  }

  Widget _gridCats(List<AppCategory> cats) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: LayoutBuilder(builder: (c, box) {
        final w = (box.maxWidth - 30) / 4;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (var i = 0; i < cats.length; i++)
            SizedBox(
              width: w,
              height: w * 1.1 + 14 * (MediaQuery.textScalerOf(c).scale(1) - 1).clamp(0.0, 1.5),
              child: RdCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(4),
                semantics: config.localized(cats[i].title, lang),
                onTap: () => setState(() {
                  _tab = 1;
                  _chip = i + 1;
                }),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _aicon('c:${cats[i].id}', cats[i].icon, size: 30),
                  const SizedBox(height: 4),
                  Text(config.localized(cats[i].title, lang),
                      maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.cardText, fontSize: 11, fontWeight: FontWeight.w800)),
                ]),
              ),
            ),
        ]);
      }),
    );
  }

  // ---------------------------------------------------------------- Profil

  String _statValue(RdStat s) => switch (s) {
        RdStat.uses => '${_log.length}',
        RdStat.tools => '$_distinct',
        RdStat.days => '$_activeDays',
        RdStat.favorites => '${services.favorites.length}',
        _ => '${_log.length}',
      };

  (IconData, String) _statLabel(RdStat s) => switch (s) {
        RdStat.uses => (Icons.bar_chart_rounded, rx.t('uses')),
        RdStat.tools => (Icons.apps_rounded, rx.t('tools_used')),
        RdStat.days => (Icons.calendar_month_rounded, rx.t('active_days')),
        RdStat.favorites => (Icons.favorite_rounded, rx.t('favorites')),
        _ => (Icons.bar_chart_rounded, rx.t('uses')),
      };

  IconData _menuIcon(RdMenu m) => switch (m) {
        RdMenu.history => Icons.history_rounded,
        RdMenu.settings => Icons.settings_rounded,
        RdMenu.theme => Icons.palette_rounded,
        RdMenu.notifications => Icons.notifications_rounded,
        RdMenu.about => Icons.info_outline_rounded,
        RdMenu.privacy => Icons.cloud_rounded,
        RdMenu.favorites => Icons.star_rounded,
        RdMenu.collection => Icons.layers_rounded,
        RdMenu.goals => Icons.track_changes_rounded,
        _ => Icons.chevron_right_rounded,
      };

  Future<void> _menu(RdMenu m) async {
    switch (m) {
      case RdMenu.history:
        await _push((c) => _historyPage());
        break;
      case RdMenu.favorites:
      case RdMenu.collection:
        setState(() {
          _tab = 2;
          _colTab = math.max(0, d.tabs.indexWhere((t) => t.$1 == RdTab.saved));
        });
        break;
      case RdMenu.goals:
        await _push((c) => d.special == RdSpecial.weekly ? _weeklyPage() : _todayPage());
        break;
      case RdMenu.about:
        showAboutDialog(
          context: context,
          applicationName: config.localized(config.title, lang),
          applicationIcon: _scoped(const RdHubBadge(size: 48)),
          children: [Text(config.localized(config.tagline, lang))],
        );
        break;
      default:
        await _push((c) => _settingsPage());
    }
  }

  /// Yasal Bilgiler: koşullar (kabul edilen sürüm), gizlilik politikası, KVKK
  /// aydınlatma metni, verileri silme.
  Future<void> _openLegal() async {
    final rec = await RdTermsRecord.read(services.backend);
    if (!mounted) return;
    await _push((c) => _scoped(RdLegalPage(
          hubId: config.hubId,
          privacyUrl: config.privacyUrl ?? '',
          accepted: rec,
          onDeleteAccount: () => _confirmDelete(c),
        )));
  }

  Future<void> _editName() async {
    final v = await rdAskText(context,
        design: d, lang: lang, title: rx.t('edit_name'), initial: _name, ok: core('ok'), cancel: core('cancel'));
    if (v == null) return;
    _name = v;
    await services.backend.write('${config.hubId}.rd.name', v);
    if (mounted) setState(() {});
  }

  Widget _profileTab() {
    final total = config.tools.length;
    final prog = total == 0 ? 0.0 : _distinct / total;
    return ListView(key: const ValueKey('rd-profile'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: _aicon('profile', Icons.person_rounded, size: 34),
        title: core('profile'),
        actions: [RdIconBtn(Icons.settings_rounded, tooltip: core('settings'), onTap: () => _push((c) => _settingsPage()))],
      ),
      RdCard(
        colors: p.heroBg,
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          if (d.appArt?.avatar != null)
            RdKitImage(d.appArt!.avatar!, width: 84, height: 84, fallback: RdAvatar(_playerName, size: 72))
          else
            RdAvatar(_playerName, size: 72),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(_playerName,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                ),
                IconButton(tooltip: rx.t('edit_name'), onPressed: _editName, icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 20)),
              ]),
              Text(d.profileTag?.of(lang) ?? config.localized(config.title, lang),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                Flexible(
                  child: Text(rx.t('progress'),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 6),
                const Spacer(),
                Text('$_distinct / $total', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 4),
              RdBar(prog, color: p.accent),
            ]),
          ),
        ]),
      ),
      RdBoxRow([for (final s in d.stats) RdBoxTile(icon: _statLabel(s).$1, label: _statLabel(s).$2, value: _statValue(s))]),
      for (final m in d.menu)
        RdRow(
          rowKey: ValueKey('rd-menu-${m.$1.name}'),
          art: _aicon('m:${m.$1.name}', _menuIcon(m.$1), size: 28),
          title: m.$2.of(lang),
          onTap: () => _menu(m.$1),
        ),
      // Referanstaki profil satırları: Ayarlar, Mağaza, Gizlilik, Reklam
      // tercihleri, Geri bildirim, Verileri sil.
      ..._flowProfileRows(),
      RdRow(art: Icon(d.specialIcon, color: p.button.first), title: d.specialTitle.of(lang), onTap: () => _push((c) => _specialPage())),
      RdRow(art: Icon(Icons.grid_view_rounded, color: p.button.first), title: d.selectTitle.of(lang), onTap: () => _push((c) => _selectPage())),
      RdRow(
        rowKey: const ValueKey('rd-legal-row'),
        art: Icon(Icons.gavel_rounded, color: p.button.first),
        title: rdLegalTx('legal', lang),
        onTap: _openLegal,
      ),
      if (rdMoreAppsAvailable(d))
        RdRow(
          rowKey: const ValueKey('rd-more-apps-row'),
          art: Icon(Icons.apps_rounded, color: p.button.first),
          title: rx.t('other_apps'),
          onTap: () => _push((c) => _scoped(RdMoreAppsPage(hubId: config.hubId))),
        ),
    ]);
  }

  /// Ayarlar: dil, reklam tercihleri, geri bildirim, gizlilik, mağaza,
  /// satın alımları geri yükleme, verileri silme, hakkında (eski Profil sekmesi).
  Widget _settingsPage() {
    return StatefulBuilder(builder: (c, set) {
      return _frame(body: Builder(builder: (c) {
        final t = Strings(lang);
        final owned = services.entitlements;
        Widget tile(IconData i, String title, {String? sub, VoidCallback? onTap, Widget? trailing, Key? key}) => RdRow(
              rowKey: key,
              art: Icon(i, color: p.button.first),
              title: title,
              sub: sub,
              trailing: trailing,
              onTap: onTap,
            );
        Widget product(String id, String title, String desc) {
          final isOwned = owned.contains(id);
          return tile(
            id == Products.premium ? Icons.workspace_premium_rounded : Icons.block_rounded,
            title,
            sub: desc,
            trailing: isOwned ? Text(core('owned'), style: TextStyle(color: p.accent, fontWeight: FontWeight.w800)) : null,
            onTap: isOwned || !services.purchases.available ? null : () => services.buy(id),
          );
        }

        return ListView(key: const ValueKey('rd-settings'), padding: const EdgeInsets.only(bottom: 24), children: [
          RdTopBar(leading: _back(c), title: t.t('settings')),
          tile(Icons.language_rounded, t.t('language'), sub: Strings.languageNames[lang] ?? lang, onTap: _pickLanguage),
          tile(Icons.privacy_tip_rounded, t.t('ad_settings'), onTap: () async {
            await services.ads.openPrivacyOptions();
            if (!c.mounted) return;
            await showRdDialog<void>(c,
                design: d,
                lang: lang,
                builder: (dc) => RdDialog(
                      key: const ValueKey('rd-consent-dialog'),
                      art: const RdDialogArt(Icons.privacy_tip_rounded, color: Color(0xFF2E9E78)),
                      title: t.t('consent_title'),
                      actions: [
                        RdDialogAction(t.t('accept_all'), kind: RdActionKind.primary, icon: Icons.check_rounded, onTap: () {
                          services.setConsent(true);
                          Navigator.pop(dc);
                        }),
                        RdDialogAction(t.t('essential_only'), icon: Icons.shield_outlined, onTap: () {
                          services.setConsent(false);
                          Navigator.pop(dc);
                        }),
                      ],
                    ));
          }),
          tile(Icons.forum_rounded, fbTx(lang, 'Send feedback'),
              key: const ValueKey('apps-feedback'),
              onTap: () => openFeedback(c, lang: lang, appName: config.localized(config.title, 'tr'), backend: services.backend)),
          RdHeader(t.t('shop'), icon: Icons.storefront_rounded),
          product(Products.removeAds, t.t('remove_ads'), t.t('remove_ads_desc')),
          product(Products.premium, t.t('premium_pack'), t.t('premium_desc')),
          tile(Icons.restore_rounded, t.t('restore_purchases'), onTap: services.purchases.available ? services.restore : null),
          if (!services.purchases.available)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(t.t('store_unavailable'), style: TextStyle(color: p.sub)),
            ),
          RdHeader(t.t('privacy'), icon: Icons.shield_outlined),
          tile(Icons.delete_forever_rounded, t.t('delete_data'), onTap: () async {
            await _confirmDelete(c);
            set(() {});
          }),
          tile(Icons.info_outline_rounded, t.t('about'), sub: config.localized(config.tagline, lang)),
        ]);
      }));
    });
  }

  Future<void> _pickLanguage() async {
    final picked = await showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(core('language')),
        children: [
          for (final l in Strings.languages)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, l),
              child: Text(Strings.languageNames[l] ?? l, style: TextStyle(fontWeight: l == lang ? FontWeight.w900 : FontWeight.w400)),
            ),
        ],
      ),
    );
    if (picked != null) await services.setLanguage(picked);
  }

  Future<void> _confirmDelete(BuildContext c) async {
    final ok = await rdConfirm(c,
        design: d,
        lang: lang,
        icon: Icons.delete_forever_rounded,
        color: StudioLook.bad,
        title: core('delete_data'),
        message: core('delete_confirm'),
        yes: core('delete'),
        no: core('cancel'),
        danger: true,
        key: const ValueKey('rd-delete-dialog'));
    if (!ok) return;
    await services.deleteAll(config.tools.map((t) => t.id));
    _log.clear();
    await services.backend.write('${config.hubId}.rd.log', '[]');
    if (mounted) setState(() {});
  }
}

/// Test ve tasarım karşılaştırması için: yeni kabukta bir ekranı açar
/// (home, explore, collection, profile, detail, select, tool, result, special).
@visibleForTesting
Future<void> rdAppDebugOpen(BuildContext context, String screen) async {
  final s = context.findAncestorStateOfType<_RdAppShellState>();
  if (s == null) return;
  final feat = s._featured;
  if (feat.isEmpty) return;
  final t = feat.first;
  // Ortak akış ekranları (rd_apps_flow.dart): 'flow:<ad>'.
  if (screen.startsWith('flow:')) {
    s._flowDebug(screen.substring(5), t);
    return;
  }
  switch (screen) {
    case 'home':
    case 'explore':
    case 'collection':
    case 'profile':
      Navigator.of(s.context).popUntil((r) => r.isFirst);
      s._setTab(const ['home', 'explore', 'collection', 'profile'].indexOf(screen));
      break;
    case 'detail':
      unawaited(s._push((c) => s._detailPage(t)));
      break;
    case 'select':
      unawaited(s._push((c) => s._selectPage()));
      break;
    case 'special':
      unawaited(s._push((c) => s._specialPage()));
      break;
    case 'tool':
      unawaited(Navigator.of(s.context).push(MaterialPageRoute<void>(
        builder: (_) => AppToolPage(config: s.config, tool: t, services: s.services, lang: s.lang),
      )));
      break;
    case 'result':
      unawaited(s._push((c) => s._resultPage(t, 754)));
      break;
    // Tasarımda karşılığı olmayan ekranlar (aynı tasarım diliyle çizilir).
    case 'settings':
      unawaited(s._push((c) => s._settingsPage()));
      break;
    case 'history':
      unawaited(s._push((c) => s._historyPage()));
      break;
    case 'language':
      unawaited(s._pickLanguage());
      break;
    case 'delete':
      unawaited(s._confirmDelete(s.context));
      break;
    case 'feedback':
      unawaited(openFeedback(s.context, lang: s.lang, appName: s.config.localized(s.config.title, 'tr'), backend: s.services.backend));
      break;
    case 'legalinfo':
      unawaited(s._openLegal());
      break;
    case 'terms':
      unawaited(s._push((c) => s._scoped(RdTermsPage(
          hubId: s.config.hubId, appName: s.config.localized(s.config.title, s.lang), privacyUrl: s.config.privacyUrl ?? '', onAccept: () async {}))));
      break;
    case 'termstext':
      unawaited(s._push((c) => s._scoped(RdTermsTextPage(hubId: s.config.hubId))));
      break;
    case 'kvkk':
      unawaited(s._push((c) => s._scoped(RdTermsTextPage(hubId: s.config.hubId, kvkk: true))));
      break;
    case 'moreapps':
      unawaited(s._push((c) => s._scoped(RdMoreAppsPage(hubId: s.config.hubId))));
      break;
    case 'consent':
      unawaited(Navigator.of(s.context).push(MaterialPageRoute<void>(
          builder: (_) => AppConsentPage(config: s.config, lang: s.lang, onChoice: (_) async {}))));
      break;
  }
}
