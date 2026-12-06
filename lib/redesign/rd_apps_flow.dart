// Uygulama merkezi kabuğunun ortak akış ekranları (app_hub.dart'ın parçası):
// ana sayfa aşağı kaydırma (Kategoriler, Tüm uygulamalar, Merkeze özel
// alanlar: Son Açılanlar ve Kategori Filtresi Koleksiyon / Keşfet
// sekmelerine iner), Uygulamalar tam listesi, kategori sayfaları, Arama /
// Sonuç bulunamadı, Menü, Ayarlar, Dil Seçimi, Mağaza, Geri Yükleme, Gizlilik (uygulama
// içi metin), Gizlilik (reklam) tercihleri, Geri Bildirim, Verileri Sil ve
// araç başına Giriş ve Kontroller. Sayılar merkezin gerçek kataloğundan.
part of '../apps/app_hub.dart';

extension _RdAppFlow on _RdAppShellState {
  String _ft(String key, [List<Object> args = const []]) => rdFlowTx(key, lang, args);

  Widget _flowBadge() => d.appArt?.logo != null ? RdKitIcon(d.appArt!.logo, config.icon, size: 34) : const RdHubBadge(size: 34);

  Widget _flowFrame({
    required String title,
    String? sub,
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
          hubTitle: config.localized(config.title, lang),
          badge: _flowBadge(),
          onMenu: menu ? () => _push((c) => _flowMenuPage()) : null,
          children: rows(c),
        ),
      ),
    );
  }

  List<AppTool> _catTools(AppCategory c) => [for (final t in config.tools) if (t.category == c.id) t];

  Widget _catArt(AppCategory cat, double s) {
    final img = d.appArt?.icons['c:${cat.id}'];
    final tools = _catTools(cat);
    final fb = tools.isEmpty ? RdFlowIcon(cat.icon, size: s) : _art(tools.first, s);
    final logo = d.appArt?.logo;
    if (img != null) return RdKitImage(img, width: s, height: s, fallback: fb);
    if (logo != null) return RdKitImage(logo, width: s, height: s, fallback: fb);
    return fb;
  }

  /// Ana sayfa aşağı kaydırma.
  List<Widget> _flowHome() {
    final cats = _cats;
    return [
      RdFlowSectionHead(rx.t('categories'), onMenu: () => _push((c) => _flowMenuPage())),
      RdFlowGrid([
        for (var k = 0; k < cats.length; k++)
          RdFlowCategoryCard(
            cardKey: ValueKey('rd-cat-${cats[k].id}'),
            title: config.localized(cats[k].title, lang),
            count: _ft('n_items', [_catTools(cats[k]).length]),
            art: (s) => _catArt(cats[k], s),
            accent: k == 0 ? p.border : kRdFlowAccents[k % kRdFlowAccents.length],
            onTap: () => _push((c) => _flowCategoryPage(cats[k])),
          ),
      ]),
      RdFlowRow(
        rowKey: const ValueKey('rd-all-apps'),
        icon: Icons.grid_view_rounded,
        title: _ft('all_apps'),
        sub: _ft('full_catalog'),
        onTap: () => _push((c) => _flowCatalogPage()),
      ),
      RdFlowRow(
        rowKey: const ValueKey('rd-to-special'),
        icon: Icons.south_rounded,
        title: _ft('to_special'),
        onTap: () => _push((c) => _flowAreasPage()),
      ),
    ];
  }

  Widget _toolRow(AppTool t) => RdFlowRow(
        rowKey: ValueKey('rd-flow-tool-${t.id}'),
        art: _art(t, 46),
        title: _title(t),
        sub: _tagline(t),
        onTap: () => _push((c) => _detailPage(t)),
      );

  Widget _flowCatalogPage() => _flowFrame(
        pageKey: 'rd-flow-catalog',
        title: _ft('apps'),
        sub: _ft('n_items', [config.tools.length]),
        rows: (c) => [
          RdFlowRow(
            rowKey: const ValueKey('rd-flow-search-row'),
            icon: Icons.search_rounded,
            title: _ft('search_catalog'),
            onTap: () => _push((c) => _flowSearchPage()),
          ),
          for (final t in config.tools) _toolRow(t),
        ],
      );

  Widget _flowCategoryPage(AppCategory cat) {
    final tools = _catTools(cat);
    return _flowFrame(
      pageKey: 'rd-flow-category-${cat.id}',
      title: config.localized(cat.title, lang),
      sub: _ft('n_items', [tools.length]),
      rows: (c) => [for (final t in tools) _toolRow(t)],
    );
  }

  Widget _flowSearchPage() {
    var q = '';
    return StatefulBuilder(builder: (c, set) {
      final query = q.trim().toLowerCase();
      final hits = query.isEmpty
          ? const <AppTool>[]
          : [
              for (final t in config.tools)
                if (_title(t).toLowerCase().contains(query) ||
                    _tagline(t).toLowerCase().contains(query) ||
                    t.keywords.any((k) => k.toLowerCase().contains(query)))
                  t,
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
          for (final t in hits) _toolRow(t),
        ],
      );
    });
  }

  // ------------------------------------------------------------ özel alanlar

  Widget _flowAreasPage() => _flowFrame(
        pageKey: 'rd-flow-areas',
        title: _ft('special_areas'),
        sub: _ft('special_areas_sub'),
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-area-recent'),
              icon: Icons.history_rounded,
              title: _ft('recent'),
              sub: _ft('open_area'),
              onTap: () => _toCollection(c, RdTab.recent)),
          RdFlowRow(
              rowKey: const ValueKey('rd-area-filter'),
              icon: Icons.filter_list_rounded,
              title: _ft('cat_filter'),
              sub: _ft('open_area'),
              onTap: () => _toExplore(c)),
        ],
      );

  // ------------------------------------------------------------ menü ve profil

  void _toHome(BuildContext c) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    _setTab(0);
  }

  bool _menuHas(Set<RdMenu> ms) => d.menu.any((m) => ms.contains(m.$1));

  void _toCollection(BuildContext c, RdTab tab) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    _rdSet(() {
      _tab = 2;
      _colTab = math.max(0, d.tabs.indexWhere((t) => t.$1 == tab));
    });
  }

  void _toExplore(BuildContext c) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    _setTab(1);
  }

  void _toProfile(BuildContext c) {
    Navigator.of(c).popUntil((r) => r.isFirst);
    _setTab(3);
  }

  Widget _flowMenuPage() => _flowFrame(
        pageKey: 'rd-flow-menu-page',
        title: _ft('menu'),
        sub: _ft('menu_sub'),
        menu: false,
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-settings'),
              icon: Icons.settings_rounded,
              image: d.appArt?.icons['m:settings'],
              title: _ft('settings'),
              sub: _ft('settings_row'),
              onTap: () => _push((c) => _flowSettingsPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-shop'),
              icon: Icons.storefront_rounded,
              title: _ft('shop'),
              sub: _ft('shop_row'),
              onTap: () => _push((c) => _flowShopPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-fm-privacy'),
              icon: Icons.shield_rounded,
              image: d.appArt?.icons['m:privacy'],
              title: _ft('privacy'),
              sub: _ft('privacy_row'),
              onTap: () => _push((c) => _flowPrivacyPage())),
        ],
      );

  /// Profil sekmesindeki referans satırları.
  List<Widget> _flowProfileRows() => [
        // Profildeki tasarım menüsünde aynı hedef varsa satır tekrarlanmaz.
        if (!_menuHas({RdMenu.settings, RdMenu.sound, RdMenu.notifications, RdMenu.theme}))
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-settings'),
            icon: Icons.settings_rounded,
            title: _ft('settings'),
            sub: _ft('settings_profile'),
            onTap: () => _push((c) => _flowSettingsPage())),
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
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-ads'),
            icon: Icons.tune_rounded,
            title: _ft('ad_prefs'),
            sub: _ft('ad_prefs_sub'),
            onTap: () => _push((c) => _flowPrefsPage())),
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-feedback'),
            icon: Icons.forum_rounded,
            title: _ft('feedback'),
            sub: _ft('feedback_row'),
            onTap: () => _push((c) => _flowFeedbackPage())),
        RdFlowRow(
            rowKey: const ValueKey('rd-fp-delete'),
            icon: Icons.delete_forever_rounded,
            title: _ft('delete'),
            sub: _ft('delete_row'),
            onTap: () => _push((c) => _flowDeletePage())),
      ];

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
              rowKey: const ValueKey('rd-flow-all-settings'),
              icon: Icons.settings_rounded,
              title: _ft('all_settings'),
              onTap: () => _push((c) => _settingsPage())),
          RdFlowRow(rowKey: const ValueKey('rd-flow-back-profile'), icon: Icons.person_rounded, title: _ft('back_profile'), onTap: () => _toProfile(c)),
        ],
      );

  Widget _flowLanguagePage() => _flowFrame(
        pageKey: 'rd-flow-language',
        title: _ft('lang_title'),
        sub: _ft('lang_sub'),
        rows: (c) => rdLanguageRows(
          c,
          lang,
          (l) async {
            await services.setLanguage(l);
            if (c.mounted) Navigator.of(c).popUntil((r) => r.isFirst);
          },
          deviceLabel: _ft('device_lang'),
          deviceOn: services.language == null,
          onDevice: () async {
            await services.setLanguage(null);
            if (c.mounted) Navigator.of(c).popUntil((r) => r.isFirst);
          },
        ),
      );

  Widget _flowShopPage() => StatefulBuilder(builder: (c, set) {
        final t = Strings(lang);
        Widget product(String id, String title, String desc) {
          final owned = services.entitlements.contains(id);
          return RdFlowRow(
            rowKey: ValueKey('rd-flow-product-$id'),
            icon: id == Products.premium ? Icons.workspace_premium_rounded : Icons.block_rounded,
            title: title,
            sub: desc,
            trailing: owned ? Text(core('owned'), style: TextStyle(color: p.accent, fontWeight: FontWeight.w800)) : null,
            onTap: owned || !services.purchases.available ? null : () => services.buy(id),
          );
        }

        return _flowFrame(
          pageKey: 'rd-flow-shop',
          title: _ft('shop'),
          sub: _ft('shop_sub'),
          rows: (c) => [
            product(Products.removeAds, t.t('remove_ads'), t.t('remove_ads_desc')),
            product(Products.premium, t.t('premium_pack'), t.t('premium_desc')),
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-restore'),
                icon: Icons.restore_rounded,
                title: _ft('restore'),
                sub: _ft('results_conn'),
                onTap: () => _push((c) => _flowRestorePage())),
            RdFlowRow(rowKey: const ValueKey('rd-flow-shop-profile'), icon: Icons.person_rounded, title: _ft('back_profile'), onTap: () => _toProfile(c)),
          ],
        );
      });

  Widget _flowRestorePage() {
    var state = 0;
    var started = false;
    return StatefulBuilder(builder: (c, set) {
      Future<void> run() async {
        set(() => state = 0);
        if (!services.purchases.available) {
          if (c.mounted) set(() => state = 3);
          return;
        }
        final before = {...services.entitlements};
        try {
          await services.restore().timeout(const Duration(seconds: 20));
          await Future<void>.delayed(const Duration(seconds: 3));
        } catch (_) {
          if (c.mounted) set(() => state = 3);
          return;
        }
        final now = services.entitlements;
        if (c.mounted) set(() => state = now.isNotEmpty && now.length >= before.length ? 1 : 2);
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
              onTap: () => _push((c) => _flowSettingsPage())),
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-privacy-prefs'),
              icon: Icons.tune_rounded,
              title: _ft('ad_prefs'),
              sub: _ft('ad_prefs_sub'),
              onTap: () => _push((c) => _flowPrefsPage())),
          if (rdPolicyText(config.hubId).isNotEmpty) RdFlowPolicyText(rdPolicyText(config.hubId)),
        ],
      );

  Widget _flowPrefsPage() => StatefulBuilder(builder: (c, set) {
        final granted = services.consent == 'granted';
        Widget mark(bool on) => on ? Icon(Icons.check_circle_rounded, color: p.button.first, size: 28) : const SizedBox(width: 28);
        return _flowFrame(
          pageKey: 'rd-flow-prefs',
          title: _ft('prefs'),
          sub: _ft('prefs_sub'),
          rows: (c) => [
            RdFlowRow(
                rowKey: const ValueKey('rd-flow-accept-all'),
                icon: Icons.check_rounded,
                title: _ft('accept_all'),
                sub: _ft('to_home'),
                selected: granted,
                trailing: mark(granted),
                onTap: () async {
                  await services.setConsent(true);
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
                  await services.setConsent(false);
                  if (c.mounted) _toHome(c);
                }),
            RdFlowRow(rowKey: const ValueKey('rd-flow-policy'), icon: Icons.policy_rounded, title: _ft('privacy_policy'), onTap: () => _push((c) => _flowPrivacyPage())),
          ],
        );
      });

  Widget _flowFeedbackPage() => _flowFrame(
        pageKey: 'rd-flow-feedback',
        title: _ft('feedback'),
        sub: _ft('feedback_sub'),
        rows: (c) => [
          RdFlowRow(
              rowKey: const ValueKey('rd-flow-send-feedback'),
              icon: Icons.forum_rounded,
              title: _ft('send_feedback'),
              sub: _ft('feedback_row'),
              onTap: () => openFeedback(c, lang: lang, appName: config.localized(config.title, 'tr'), backend: services.backend)),
          RdFlowRow(rowKey: const ValueKey('rd-flow-feedback-profile'), icon: Icons.person_rounded, title: _ft('back_profile'), onTap: () => _toProfile(c)),
        ],
      );

  Widget _flowDeletePage() {
    var deleted = false;
    return StatefulBuilder(builder: (c, set) => _flowFrame(
          pageKey: 'rd-flow-delete',
          title: _ft('delete'),
          sub: deleted ? '${_ft('after_delete')} · ${_ft('empty_profile')}' : _ft('delete_sub'),
          rows: (c) => [
            if (!deleted) ...[
              RdFlowRow(rowKey: const ValueKey('rd-flow-delete-cancel'), icon: Icons.close_rounded, title: _ft('cancel'), onTap: () => Navigator.of(c).maybePop()),
              RdFlowRow(
                  rowKey: const ValueKey('rd-flow-delete-now'),
                  icon: Icons.delete_forever_rounded,
                  title: _ft('delete_now'),
                  sub: _ft('delete_row'),
                  onTap: () async {
                    final before = _log.length + services.favorites.length + services.recents.length;
                    await _confirmDelete(c);
                    final after = _log.length + services.favorites.length + services.recents.length;
                    if (after < before || after == 0) set(() => deleted = true);
                  }),
            ] else
              RdFlowRow(rowKey: const ValueKey('rd-flow-delete-profile'), icon: Icons.person_rounded, title: _ft('back_profile'), onTap: () => _toProfile(c)),
          ],
        ));
  }

  // ------------------------------------------------------------ giriş ve kontroller

  Widget _flowSetupPage(AppTool t) => _flowFrame(
        pageKey: 'rd-flow-setup-${t.id}',
        title: _ft('setup_tool'),
        sub: '${_title(t)} · ${_tagline(t)}',
        nav: 1,
        rows: (c) => [
          for (final ctl in rdControlsFor(config.localized(t.title, 'tr'), t.id, tool: true))
            RdFlowRow(icon: ctl.icon, title: ctl.label.of(lang), trailing: const SizedBox.shrink()),
          RdFlowButton(_ft('continue'), primary: true, buttonKey: const ValueKey('rd-flow-setup-continue'), onTap: () => _open(t)),
          RdFlowButton(_ft('back_catalog'), buttonKey: const ValueKey('rd-flow-setup-catalog'), onTap: () {
            Navigator.of(c).popUntil((r) => r.isFirst);
            _push((c) => _flowCatalogPage());
          }),
        ],
      );
}

/// Test ve ekran görüntüsü için akış ekranlarını açar.
extension _RdAppFlowDebug on _RdAppShellState {
  void _flowDebug(String name, AppTool t) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    _setTab(0);
    final cats = _cats;
    final Widget? page = switch (name) {
      'catalog' => _flowCatalogPage(),
      'category' => cats.isEmpty ? null : _flowCategoryPage(cats.first),
      'search' || 'noresult' => _flowSearchPage(),
      'areas' => _flowAreasPage(),
      'menu' => _flowMenuPage(),
      'settings' => _flowSettingsPage(),
      'language' => _flowLanguagePage(),
      'shop' => _flowShopPage(),
      'restore' => _flowRestorePage(),
      'privacy' => _flowPrivacyPage(),
      'prefs' => _flowPrefsPage(),
      'feedback' => _flowFeedbackPage(),
      'delete' => _flowDeletePage(),
      'setup' => _flowSetupPage(t),
      _ => null,
    };
    if (page == null) return;
    final Widget w = page;
    unawaited(_push((c) => w));
  }
}
