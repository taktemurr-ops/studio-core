// Oyun merkezi kabuğunun ortak akış ekranları (approved_hub.dart'ın parçası):
// ana sayfa aşağı kaydırma (Kategoriler, Tüm oyunlar, Merkeze özel alanlar),
// Oyunlar tam listesi, kategori ve grup sayfaları, Arama / Sonuç bulunamadı,
// Menü, Görevler, Günün Bulmacası, Aile Turnuvası, İlerleme, Sıralama,
// Ayarlar, Dil Seçimi, Mağaza, Geri Yükleme, Gizlilik (uygulama içi metin),
// Gizlilik Tercihleri, Günlük Ödül, oyun başına Kurulum ve Kontroller.
// Sayılar ve listeler merkezin gerçek kataloğundan ve kayıtlarından gelir.
part of '../app/approved_hub.dart';

/// Merkeze özel alanlar (referans setindeki "Ana sayfa · Özel Alanlar").
const Map<String, List<String>> _kRdHubAreas = {
  'merkez-blok-oyunlari': ['progress'],
  'merkez-masa-oyunlari': ['weekly'],
  'merkez-bulmaca-oyunlari': ['daily', 'progress'],
  'merkez-eslestirme-oyunlari': ['reward'],
  'merkez-arcade-klasikleri': ['reward'],
  'merkez-kelime-oyunlari': ['daily'],
  'merkez-zihin-antrenmani': ['challenge', 'daily', 'mind_stats'],
  'merkez-bilgi-yarismasi': ['weekly_quiz', 'quiz_cats', 'score_rank', 'play_now'],
  'merkez-parti-ve-aile': ['family', 'weekly'],
  'merkez-bosta-ve-simulasyon': ['resources', 'growth'],
  'merkez-strateji-ve-roguelike': ['campaigns'],
  'merkez-egitici-ve-cocuk': ['reward', 'progress', 'parent'],
};

const Map<String, T> _kRdAreaTx = {
  'weekly': T('Haftalık Görev', 'Weekly Mission'),
  'challenge': T('Günün Meydan Okuması', 'Challenge of the Day'),
  'mind_stats': T('Zihin İstatistikleri', 'Mind Statistics'),
  'weekly_quiz': T('Haftalık Yarışma', 'Weekly Quiz'),
  'quiz_cats': T('Yarışma Kategorileri', 'Quiz Categories'),
  'score_rank': T('Puan ve Sıralama', 'Score and Ranking'),
  'play_now': T('Hemen Oyna', 'Play Now'),
  'resources': T('Kaynaklar', 'Resources'),
  'growth': T('Büyüme', 'Growth'),
  'campaigns': T('Seferler', 'Campaigns'),
};

extension _RdGameFlow on _RdGameShellState {
  String _ft(String key, [List<Object> args = const []]) => rdFlowTx(key, lang, args);

  Widget _flowBadge() {
    final hubArt = _pack?.icon('hub') ?? d.art?.icon('hub');
    return hubArt != null ? RdKitIcon(hubArt, d.icon, size: 34) : const RdHubBadge(size: 34);
  }

  /// Akış sayfası iskeleti (alt gezinme: Ana Sayfa).
  Widget _flowFrame({
    required String title,
    String? sub,
    String? note,
    required List<Widget> Function(BuildContext c) rows,
    String? pageKey,
    int nav = 0,
    bool menu = true,
  }) {
    return _frame(
      nav: nav,
      body: Builder(
        builder: (c) => RdFlowPage(
          listKey: pageKey == null ? null : ValueKey(pageKey),
          title: title,
          subtitle: sub,
          note: note,
          hubTitle: hub.localized(hub.title, lang),
          badge: _flowBadge(),
          onMenu: menu ? () => _push((c) => _flowMenuPage()) : null,
          children: rows(c),
        ),
      ),
    );
  }

  String _flowIcon(String name) => 'm:$name';

  // ------------------------------------------------------------ katalog

  /// Bölümün girdileri (oyun ya da grup; referanstaki sayı bu girdilerdir).
  List<(GameConfig?, HubGroup?)> _sectionEntries(int i) {
    final out = <(GameConfig?, HubGroup?)>[];
    if (i < 0 || i >= hub.sections.length) return out;
    for (final id in hub.sections[i].ids) {
      final g = _game(id);
      if (g != null) {
        out.add((g, null));
        continue;
      }
      for (final gr in hub.groups) {
        if (gr.id == id && gr.games.isNotEmpty) out.add((null, gr));
      }
    }
    return out;
  }

  Widget _categoryArt(int i, double s) {
    final img = _pack?.icon('cat$i') ?? d.art?.icon('cat$i');
    final entries = _sectionEntries(i);
    final first = entries.isEmpty ? null : (entries.first.$1 ?? entries.first.$2!.games.first);
    final fb = first == null ? RdFlowIcon(d.icon, size: s) : _art(first, s);
    if (img != null) return RdKitImage(img, width: s, height: s, fit: BoxFit.cover, fallback: fb);
    final hubArt = _pack?.icon('hub') ?? d.art?.icon('hub');
    if (hubArt != null) return RdKitImage(hubArt, width: s, height: s, fit: BoxFit.cover, fallback: fb);
    return fb;
  }

  /// Ana sayfa aşağı kaydırma: Kategoriler, Tüm oyunlar, Merkeze özel alanlar.
  List<Widget> _flowHome() {
    final cats = [for (var i = 0; i < hub.sections.length; i++) if (_sectionEntries(i).isNotEmpty) i];
    final areas = _flowAreas();
    return [
      RdFlowSectionHead(rx.t('categories'), onMenu: () => _push((c) => _flowMenuPage())),
      if (cats.isNotEmpty)
        RdFlowGrid([
          for (var k = 0; k < cats.length; k++)
            RdFlowCategoryCard(
              cardKey: ValueKey('rd-cat-${cats[k]}'),
              title: hub.localized(hub.sections[cats[k]].title, lang),
              count: _ft('n_items', [_sectionEntries(cats[k]).length]),
              art: (s) => _categoryArt(cats[k], s),
              accent: k == 0 ? p.border : kRdFlowAccents[k % kRdFlowAccents.length],
              onTap: () => _push((c) => _flowCategoryPage(cats[k])),
            ),
        ]),
      RdFlowRow(
        rowKey: const ValueKey('rd-all-games'),
        icon: Icons.grid_view_rounded,
        image: _pack?.icon(_flowIcon('all')),
        title: _ft('all_games'),
        sub: _ft('full_catalog'),
        onTap: () => _push((c) => _flowCatalogPage()),
      ),
      if (areas.isNotEmpty)
        RdFlowRow(
          rowKey: const ValueKey('rd-to-special'),
          icon: Icons.south_rounded,
          title: _ft('to_special'),
          onTap: () => _push((c) => _flowAreasPage()),
        ),
    ];
  }

  Widget _gameRow(GameConfig g) => RdFlowRow(
        rowKey: ValueKey('rd-flow-game-${g.gameId}'),
        art: _art(g, 46),
        title: _title(g),
        sub: _tagline(g),
        onTap: () => _push((c) => _detailPage(g)),
      );

  Widget _flowCatalogPage() {
    final list = hub.allGames;
    return _flowFrame(
      pageKey: 'rd-flow-catalog',
      title: _ft('games'),
      sub: _ft('n_items', [list.length]),
      rows: (c) => [
        RdFlowRow(
          rowKey: const ValueKey('rd-flow-search-row'),
          icon: Icons.search_rounded,
          title: _ft('search_catalog'),
          onTap: () => _push((c) => _flowSearchPage()),
        ),
        for (final g in list) _gameRow(g),
      ],
    );
  }

  Widget _flowCategoryPage(int i) {
    final entries = _sectionEntries(i);
    return _flowFrame(
      pageKey: 'rd-flow-category-$i',
      title: hub.localized(hub.sections[i].title, lang),
      sub: _ft('n_items', [entries.length]),
      rows: (c) => [
        for (final e in entries)
          if (e.$1 != null)
            _gameRow(e.$1!)
          else
            RdFlowRow(
              rowKey: ValueKey('rd-flow-group-${e.$2!.id}'),
              art: _art(e.$2!.games.first, 46),
              title: hub.localized(e.$2!.title, lang),
              sub: hub.localized(e.$2!.tagline, lang),
              onTap: () => _push((c) => _flowGroupPage(e.$2!)),
            ),
      ],
    );
  }

  Widget _flowGroupPage(HubGroup gr) => _flowFrame(
        pageKey: 'rd-flow-group',
        title: hub.localized(gr.title, lang),
        sub: _ft('n_items', [gr.games.length]),
        rows: (c) => [for (final g in gr.games) _gameRow(g)],
      );

  Widget _flowSearchPage() {
    var q = '';
    return StatefulBuilder(builder: (c, set) {
      final query = q.trim().toLowerCase();
      final hits = query.isEmpty
          ? const <GameConfig>[]
          : [
              for (final g in hub.allGames)
                if (_title(g).toLowerCase().contains(query) || _tagline(g).toLowerCase().contains(query)) g,
            ];
      final none = query.isNotEmpty && hits.isEmpty;
      return _flowFrame(
        pageKey: 'rd-flow-search',
        title: none ? _ft('no_result') : _ft('search'),
        sub: none ? _ft('no_result_sub') : _ft('search_sub'),
        rows: (c) => [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
            child: TextField(
              key: const ValueKey('rd-flow-search-field'),
              autofocus: true,
              controller: TextEditingController(text: q)..selection = TextSelection.collapsed(offset: q.length),
              onChanged: (v) => set(() => q = v),
              style: TextStyle(color: p.lightBg ? p.text : Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: rx.t('search'),
                hintStyle: TextStyle(color: p.sub),
                prefixIcon: Icon(Icons.search_rounded, color: p.sub),
                filled: true,
                fillColor: p.lightBg ? Colors.white : Colors.white.withValues(alpha: 0.08),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: p.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: p.border.withValues(alpha: 0.6))),
              ),
            ),
          ),
          if (none)
            RdFlowRow(
              rowKey: const ValueKey('rd-flow-clear-search'),
              icon: Icons.search_off_rounded,
              title: _ft('clear_search'),
              sub: _ft('back_catalog'),
              onTap: () => set(() => q = ''),
            ),
          for (final g in hits) _gameRow(g),
        ],
      );
    });
  }

  // ------------------------------------------------------------ özel alanlar

  List<String> _flowAreas() {
    final out = [...?_kRdHubAreas[hub.hubId]];
    if (kids) out.removeWhere((a) => a == 'score_rank');
    return out;
  }

  (IconData, String) _areaInfo(String a) => switch (a) {
        'progress' => (Icons.insights_rounded, rx.t('progress')),
        'daily' => (Icons.today_rounded, _ft('daily')),
        'reward' => (Icons.card_giftcard_rounded, _ft('daily_reward')),
        'family' => (Icons.emoji_events_rounded, _ft('family')),
        'parent' => (Icons.family_restroom_rounded, _ft('parent_gate')),
        _ => (d.specialIcon, (_kRdAreaTx[a] ?? d.specialTitle).of(lang)),
      };

  Future<void> _openArea(String a) async {
    switch (a) {
      case 'progress':
      case 'mind_stats':
        await _push((c) => _flowProgressPage());
        break;
      case 'daily':
        await _push((c) => _flowDailyPage());
        break;
      case 'weekly':
        await _push((c) => _missionsPage());
        break;
      case 'reward':
        await _push((c) => _flowRewardPage());
        break;
      case 'family':
        await _push((c) => _flowFamilyPage());
        break;
      case 'score_rank':
        await _push((c) => _flowRankingPage());
        break;
      case 'quiz_cats':
        await _push((c) => _flowCatalogPage());
        break;
      case 'play_now':
        final f = _featured();
        if (f.isNotEmpty) await _push((c) => _detailPage(f.first));
        break;
      case 'parent':
        if (!await parentalGateFor(context, lang) || !mounted) return;
        await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ParentDashboard(lang: lang, gameTitle: _gameTitle(hub, lang))));
        break;
      default:
        await _push((c) => _specialPage());
    }
  }

  Widget _flowAreasPage() => _flowFrame(
        pageKey: 'rd-flow-areas',
        title: _ft('special_areas'),
        sub: _ft('special_areas_sub'),
        rows: (c) => [
          for (final a in _flowAreas())
            RdFlowRow(
              rowKey: ValueKey('rd-area-$a'),
              icon: _areaInfo(a).$1,
              image: _pack?.icon(_flowIcon(a)),
              title: _areaInfo(a).$2,
              sub: _ft('open_area'),
              onTap: () => _openArea(a),
            ),
        ],
      );

  // ------------------------------------------------------------ menü ve sayfalar

  Widget _flowMenuPage() => _flowFrame(
        pageKey: 'rd-flow-menu-page',
        title: _ft('menu'),
        sub: _ft('menu_sub'),
        menu: false,
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-missions'),
              icon: Icons.flag_rounded,
              image: _pack?.icon(_flowIcon('missions')),
              title: _ft('missions'),
              sub: _ft('missions_row'),
              onTap: () => _push((c) => _flowMissionsPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-daily'),
              icon: Icons.today_rounded,
              image: _pack?.icon(_flowIcon('daily')),
              title: _ft('daily'),
              sub: _ft('daily_row'),
              onTap: () => _push((c) => _flowDailyPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-family'),
              icon: Icons.emoji_events_rounded,
              image: _pack?.icon(_flowIcon('family')),
              title: _ft('family'),
              sub: _ft('family_row'),
              onTap: () => _push((c) => _flowFamilyPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-ranking'),
              icon: Icons.leaderboard_rounded,
              image: _pack?.icon(_flowIcon('ranking')),
              title: _ft('ranking'),
              sub: _ft('ranking_row'),
              onTap: () => _push((c) => _flowRankingPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-settings'),
              icon: Icons.settings_rounded,
              image: _pack?.icon(_flowIcon('settings')),
              title: _ft('settings'),
              sub: _ft('settings_row'),
              onTap: _flowOpenSettings),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-shop'),
              icon: Icons.storefront_rounded,
              image: _pack?.icon(_flowIcon('shop')),
              title: _ft('shop'),
              sub: _ft('shop_row'),
              onTap: () => _push((c) => _flowShopPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-privacy'),
              icon: Icons.shield_rounded,
              image: _pack?.icon(_flowIcon('privacy')),
              title: _ft('privacy'),
              sub: _ft('privacy_row'),
              onTap: () => _push((c) => _flowPrivacyPage())),
        ],
      );

  /// Profil sekmesindeki referans satırları (Ayarlar, Mağaza, Gizlilik).
  bool _menuHas(Set<RdMenu> ms) => d.menu.any((m) => ms.contains(m.$1));

  /// Tasarım menüsünde aynı hedef (ayarlar / gizlilik) varsa satır tekrarlanmaz.
  List<Widget> _flowProfileRows() => [
        if (!_menuHas({RdMenu.settings, RdMenu.sound, RdMenu.notifications}))
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-settings'),
            icon: Icons.settings_rounded,
            title: _ft('settings'),
            sub: _ft('settings_profile'),
            onTap: _flowOpenSettings),
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-shop'),
            icon: Icons.storefront_rounded,
            title: _ft('shop'),
            sub: _ft('shop_profile'),
            onTap: () => _push((c) => _flowShopPage())),
        if (!_menuHas({RdMenu.privacy}))
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-privacy'),
            icon: Icons.shield_rounded,
            title: _ft('privacy'),
            sub: _ft('privacy_profile'),
            onTap: () => _push((c) => _flowPrivacyPage())),
      ];

  void _toProfile(BuildContext c) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    _rdSet(() => _tab = 3);
  }

  void _toHome(BuildContext c) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    _rdSet(() => _tab = 0);
  }

  Widget _flowMissionsPage() => _flowFrame(
        pageKey: 'rd-flow-missions',
        title: _ft('missions'),
        sub: _ft('missions_sub'),
        rows: (c) {
          final a = _anchor;
          final ms = a == null ? const <Mission>[] : a.session.dailyMissions;
          final done = a == null ? 0 : ms.where((m) => m.done(a.save)).length;
          return [
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-weekly'),
                icon: Icons.flag_rounded,
                title: _ft('weekly'),
                sub: ms.isEmpty ? _ft('weekly_sub') : '${_ft('weekly_sub')} · $done/${ms.length}',
                onTap: () => _push((c) => _missionsPage())),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-daily-row'),
                icon: Icons.today_rounded,
                title: _ft('daily'),
                sub: _ft('daily_joined'),
                onTap: () => _push((c) => _flowDailyPage())),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-family-row'),
                icon: Icons.emoji_events_rounded,
                title: _ft('family'),
                sub: _ft('same_device'),
                onTap: () => _push((c) => _flowFamilyPage())),
          ];
        },
      );

  Widget _flowDailyPage() => _flowFrame(
        pageKey: 'rd-flow-daily',
        title: _ft('daily'),
        sub: _ft('daily_sub'),
        rows: (c) {
          final global = _dailyGames;
          final a = _anchor;
          final g = global.isNotEmpty ? global.first : (a == null ? null : _game(a.config.gameId));
          return [
            if (g != null)
              RdFlowRow(
                  rowKey: const ValueKey('rd-flow-daily-game'),
                  art: _art(g, 46),
                  title: _title(g),
                  sub: _ft('to_game'),
                  onTap: () => _push((c) => _dailyPage())),
            if (global.length > 1)
              RdFlowRow(
                  rowKey: const ValueKey('rd-flow-daily-global'),
                  icon: Icons.public_rounded,
                  title: playTx('gd_title', lang),
                  sub: '${_ft('daily_joined')} · ${global.length}',
                  onTap: _openGlobalDaily),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-daily-ranking'),
                icon: Icons.leaderboard_rounded,
                title: _ft('ranking'),
                sub: _ft('results_conn'),
                onTap: () => _push((c) => _flowRankingPage())),
          ];
        },
      );

  Widget _flowFamilyPage() => _flowFrame(
        pageKey: 'rd-flow-family',
        title: _ft('family'),
        sub: _ft('family_sub'),
        rows: (c) {
          final f = _featured();
          return [
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-family-pick'),
                icon: Icons.groups_rounded,
                title: _ft('pick_game'),
                sub: _ft('go_catalog'),
                onTap: _openTournament),
            if (f.isNotEmpty)
              RdFlowRow(
                  rowKey: const ValueKey('rd-flow-family-sample'),
                  art: _art(f.first, 46),
                  title: _ft('sample_game'),
                  sub: '${_title(f.first)} · ${_ft('sample_game_sub')}',
                  onTap: () => _push((c) => _detailPage(f.first))),
          ];
        },
      );

  Widget _flowProgressPage() => _flowFrame(
        pageKey: 'rd-flow-progress',
        title: rx.t('progress'),
        sub: _ft('progress_sub'),
        rows: (c) {
          final played = [for (final g in hub.allGames) if (_sums.containsKey(g.gameId)) g];
          final a = _anchor;
          final ms = a == null ? const <Mission>[] : a.session.dailyMissions;
          return [
            RdBoxRow([
              RdBoxTile(icon: Icons.check_circle_rounded, label: rx.t('completed'), value: '$_totalCompleted'),
              RdBoxTile(icon: Icons.star_rounded, label: rx.t('stars'), value: '$_totalStars', iconColor: const Color(0xFFFFC83A)),
              RdBoxTile(icon: Icons.sports_esports_rounded, label: _ft('games'), value: '${played.length}/${hub.allGames.length}'),
            ]),
            for (var i = 0; i < hub.sections.length; i++)
              if (_sectionGames(i).isNotEmpty)
                RdCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(children: [
                    SizedBox(
                      width: 130,
                      child: Text(hub.localized(hub.sections[i].title, lang),
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.cardText, fontSize: 13, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RdBar(_sectionGames(i).where((g) => (_sums[g.gameId]?.completed ?? 0) > 0).length / _sectionGames(i).length,
                          color: p.accent),
                    ),
                  ]),
                ),
            if (a != null)
              for (final m in ms) _missionRow(a, m, (f) => _rdSet(f)),
            for (final g in played)
              RdFlowRow(
                art: _art(g, 46),
                title: _title(g),
                sub: '★ ${_sums[g.gameId]!.stars} · ${rx.t('completed')}: ${_sums[g.gameId]!.completed}',
                onTap: () => _push((c) => _detailPage(g)),
              ),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-progress-games'),
                icon: Icons.grid_view_rounded,
                title: _ft('games'),
                sub: _ft('back_catalog'),
                onTap: () => _push((c) => _flowCatalogPage())),
          ];
        },
      );

  Widget _flowRankingPage() {
    return StatefulBuilder(builder: (c, set) {
      final best = <String, int>{};
      for (final l in _log) {
        if (_game(l.g) == null) continue;
        best[l.g] = math.max(best[l.g] ?? 0, l.sc);
      }
      final ranked = best.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
      return _flowFrame(
        pageKey: 'rd-flow-ranking',
        title: _ft('ranking'),
        sub: _ft('ranking_sub'),
        rows: (c) => [
          if (!kids && !d.kids && Online.instance.available)
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-global-lb'),
                icon: Icons.public_rounded,
                title: _ft('global_lb'),
                sub: _ft('results_conn'),
                onTap: _openLeaderboard),
          if (ranked.isEmpty) RdEmpty(_ft('no_scores'), icon: Icons.leaderboard_rounded),
          for (var i = 0; i < ranked.length; i++)
            RdFlowRow(
              art: SizedBox(
                width: 46,
                child: Center(
                  child: Text('${i + 1}',
                      style: TextStyle(color: i < 3 ? const Color(0xFFFFC83A) : p.cardText, fontSize: 22, fontWeight: FontWeight.w900)),
                ),
              ),
              title: _title(_game(ranked[i].key)!),
              sub: _ft('best_n', [ranked[i].value]),
              onTap: () => _push((c) => _detailPage(_game(ranked[i].key)!)),
            ),
          if (ranked.isEmpty)
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-ranking-retry'),
                icon: Icons.refresh_rounded,
                title: _ft('retry'),
                sub: _ft('daily'),
                onTap: () => _push((c) => _flowDailyPage())),
        ],
      );
    });
  }

  Widget _flowRewardPage() => StatefulBuilder(
        builder: (c, set) => _flowFrame(
          pageKey: 'rd-flow-reward',
          title: _ft('daily_reward'),
          sub: _ft('daily_reward_sub'),
          rows: (c) => [
            Center(child: RdTrophy(icon: Icons.card_giftcard_rounded, size: 120, color: p.button.first)),
            _giftCard(set),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-reward-home'),
                icon: Icons.home_rounded,
                title: _ft('back_home'),
                onTap: () => _toHome(c)),
          ],
        ),
      );

  // ------------------------------------------------------------ ayarlar ve yasal

  Future<void> _flowOpenSettings() async {
    // Çocuk merkezinde ayarlar ebeveyn kapısının arkasındadır.
    if (kids && !await parentalGateFor(context, lang)) return;
    if (!mounted) return;
    await _push((c) => _flowSettingsPage());
  }

  Widget _flowSettingsPage() => _flowFrame(
        pageKey: 'rd-flow-settings',
        title: _ft('settings'),
        sub: _ft('settings_sub'),
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-lang'),
              icon: Icons.language_rounded,
              title: _ft('lang_pick'),
              sub: '${_ft('lang_list')} · ${Strings.languageNames[lang] ?? lang}',
              onTap: () => _push((c) => _flowLanguagePage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-privacy-row'),
              icon: Icons.shield_rounded,
              title: _ft('privacy'),
              sub: _ft('privacy_row'),
              onTap: () => _push((c) => _flowPrivacyPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-prefs-row'),
              icon: Icons.tune_rounded,
              title: _ft('prefs'),
              sub: _ft('ad_prefs_sub'),
              onTap: () => _push((c) => _flowPrefsPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-all-settings'),
              icon: Icons.settings_rounded,
              title: _ft('all_settings'),
              sub: _ft('all_settings_sub'),
              onTap: () => _withAnchor((a) => _gamePage(a, const SettingsScreen()))),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-back-profile'),
              icon: Icons.person_rounded,
              title: _ft('back_profile'),
              onTap: () => _toProfile(c)),
        ],
      );

  Widget _flowLanguagePage() => StatefulBuilder(
        builder: (c, set) => _flowFrame(
          pageKey: 'rd-flow-language',
          title: _ft('lang_title'),
          sub: _ft('lang_sub'),
          rows: (c) => rdLanguageRows(
            c,
            lang,
            (l) async {
              await _b.write('hub.lang', l);
              rdHubLang.value = l;
              if (c.mounted) Navigator.of(c).popUntil((r) => r.isFirst);
            },
            deviceLabel: _ft('device_lang'),
            deviceOn: rdHubLang.value == null,
            onDevice: () async {
              await _b.write('hub.lang', '');
              rdHubLang.value = null;
              if (c.mounted) Navigator.of(c).popUntil((r) => r.isFirst);
            },
          ),
        ),
      );

  Widget _flowShopPage() => _flowFrame(
        pageKey: 'rd-flow-shop',
        title: _ft('shop'),
        sub: _ft('shop_sub'),
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-open-shop'),
              icon: Icons.storefront_rounded,
              title: _ft('open_shop'),
              sub: _ft('open_shop_sub'),
              onTap: _openShop),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-restore'),
              icon: Icons.restore_rounded,
              title: _ft('restore'),
              sub: _ft('results_conn'),
              onTap: () async {
                final a = _anchor;
                // Çocuk merkezinde satın alma işlemleri ebeveyn kapısının arkasında.
                if (a != null && !await parentalGate(context, a)) return;
                if (mounted) await _push((c) => _flowRestorePage());
              }),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-shop-profile'),
              icon: Icons.person_rounded,
              title: _ft('back_profile'),
              onTap: () => _toProfile(c)),
        ],
      );

  Widget _flowRestorePage() {
    // 0: sürüyor, 1: geri yüklendi, 2: bulunamadı, 3: bağlantı yok.
    var state = 0;
    var started = false;
    return StatefulBuilder(builder: (c, set) {
      Future<void> run() async {
        set(() => state = 0);
        final ps = widget.services.purchases;
        if (!ps.available) {
          if (c.mounted) set(() => state = 3);
          return;
        }
        final before = {...widget.services.entitlements};
        try {
          await ps.restore().timeout(const Duration(seconds: 20));
          await Future<void>.delayed(const Duration(seconds: 3));
        } catch (_) {
          if (c.mounted) set(() => state = 3);
          return;
        }
        final now = widget.services.entitlements;
        if (c.mounted) set(() => state = now.isNotEmpty && (now.length >= before.length) ? 1 : 2);
      }

      if (!started) {
        started = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => run());
      }
      final (icon, text) = switch (state) {
        0 => (Icons.hourglass_top_rounded, _ft('restoring')),
        1 => (Icons.check_circle_rounded, _ft('restore_ok')),
        2 => (Icons.inventory_2_outlined, _ft('restore_none')),
        _ => (Icons.cloud_off_rounded, _ft('restore_err')),
      };
      return _flowFrame(
        pageKey: 'rd-flow-restore-page',
        title: _ft('restore_title'),
        sub: _ft('restore_sub'),
        rows: (c) => [
          RdCard(
            key: ValueKey('rd-restore-state-$state'),
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(icon, color: state == 1 ? const Color(0xFF2FC45A) : p.button.first, size: 34),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w800))),
            ]),
          ),
          RdFlowRow(rowKey: const ValueKey('rd-flow-restore-retry'), icon: Icons.refresh_rounded, title: _ft('retry'), onTap: state == 0 ? null : run),
          RdFlowRow(rowKey: const ValueKey('rd-flow-restore-profile'), icon: Icons.person_rounded, title: _ft('back_profile'), onTap: () => _toProfile(c)),
        ],
      );
    });
  }

  Widget _flowPrivacyPage() => _flowFrame(
        pageKey: 'rd-flow-privacy',
        title: _ft('privacy'),
        sub: _ft('privacy_sub'),
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-privacy-settings'),
              icon: Icons.settings_rounded,
              title: _ft('back_settings'),
              onTap: () => Navigator.of(c).maybePop()),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-privacy-prefs'),
              icon: Icons.tune_rounded,
              title: _ft('prefs'),
              sub: _ft('ad_prefs_sub'),
              onTap: () => _push((c) => _flowPrefsPage())),
          if (rdPolicyText(hub.hubId).isNotEmpty) RdFlowPolicyText(rdPolicyText(hub.hubId)),
        ],
      );

  Widget _flowPrefsPage() => StatefulBuilder(builder: (c, set) {
        final granted = widget.services.consent == 'granted';
        Widget mark(bool on) => on ? Icon(Icons.check_circle_rounded, color: p.button.first, size: 28) : const SizedBox(width: 28);
        return _flowFrame(
          pageKey: 'rd-flow-prefs',
          title: _ft('prefs'),
          sub: _ft('prefs_sub'),
          rows: (c) => [
            // Çocuk merkezi (Aileler politikası): reklamlar hiç kişiselleştirilmez.
            if (kids || d.kids)
              RdCard(
                key: const ValueKey('rd-flow-kids-ads'),
                child: Row(children: [
                  Icon(Icons.child_care_rounded, color: p.button.first, size: 30),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_ft('kids_ads'), style: TextStyle(color: p.cardText, fontSize: 15, fontWeight: FontWeight.w700))),
                ]),
              )
            else
              RdFlowRow(
                  rowKey: const ValueKey('rd-flow-accept-all'),
                  icon: Icons.check_rounded,
                  title: _ft('accept_all'),
                  sub: _ft('to_home'),
                  selected: granted,
                  trailing: mark(granted),
                  onTap: () async {
                    await widget.services.setConsent(true);
                    if (c.mounted) _toHome(c);
                  }),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-essential'),
                icon: Icons.shield_outlined,
                title: _ft('essential'),
                sub: _ft('to_home'),
                selected: !granted,
                trailing: mark(!granted),
                onTap: () async {
                  await widget.services.setConsent(false);
                  if (c.mounted) _toHome(c);
                }),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-policy'),
                icon: Icons.policy_rounded,
                title: _ft('privacy_policy'),
                onTap: () => _push((c) => _flowPrivacyPage())),
          ],
        );
      });

  // ------------------------------------------------------------ kurulum ve kontroller

  Widget _flowSetupPage(GameConfig g) => _flowFrame(
        pageKey: 'rd-flow-setup-${g.gameId}',
        title: _ft('setup'),
        sub: '${_title(g)} · ${_tagline(g)}',
        nav: 1,
        rows: (c) => [
          for (final ctl in rdControlsFor(hub.localized(g.title, 'tr'), g.gameId))
            RdFlowRow(icon: ctl.icon, title: ctl.label.of(lang), trailing: const SizedBox.shrink()),
          RdFlowButton(_ft('continue'), primary: true, buttonKey: const ValueKey('rd-flow-setup-continue'), onTap: () => _push((c) => _selectPage(g))),
          RdFlowButton(_ft('back_catalog'), buttonKey: const ValueKey('rd-flow-setup-catalog'), onTap: () {
            Navigator.of(c).popUntil((r) => r.isFirst);
            _push((c) => _flowCatalogPage());
          }),
        ],
      );

  Widget _flowSetupButton(GameConfig g) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: RdButton(_ft('review_controls'),
            icon: Icons.sports_esports_rounded,
            secondary: true,
            height: 46,
            fontSize: 16,
            buttonKey: const ValueKey('rd-detail-controls'),
            onTap: () => _push((c) => _flowSetupPage(g))),
      );
}

/// Test ve ekran görüntüsü için akış ekranlarını açar.
extension _RdGameFlowDebug on _RdGameShellState {
  Future<void> _flowDebug(String name, GameConfig g) async {
    Navigator.of(context).popUntil((r) => r.isFirst);
    _rdSet(() => _tab = 0);
    final first = [for (var i = 0; i < hub.sections.length; i++) if (_sectionEntries(i).isNotEmpty) i];
    final Widget? page = switch (name) {
      'catalog' => _flowCatalogPage(),
      'category' => first.isEmpty ? null : _flowCategoryPage(first.first),
      'search' || 'noresult' => _flowSearchPage(),
      'areas' => _flowAreasPage(),
      'menu' => _flowMenuPage(),
      'missions' => _flowMissionsPage(),
      'daily' => _flowDailyPage(),
      'family' => _flowFamilyPage(),
      'progress' => _flowProgressPage(),
      'ranking' => _flowRankingPage(),
      'settings' => _flowSettingsPage(),
      'language' => _flowLanguagePage(),
      'shop' => _flowShopPage(),
      'restore' => _flowRestorePage(),
      'privacy' => _flowPrivacyPage(),
      'prefs' => _flowPrefsPage(),
      'reward' => _flowRewardPage(),
      'setup' => _flowSetupPage(g),
      _ => null,
    };
    if (page == null) return;
    final Widget w = page;
    unawaited(_push((c) => w));
  }
}
