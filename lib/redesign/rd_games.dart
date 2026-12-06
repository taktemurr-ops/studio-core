// Yeni tasarımlı oyun merkezi kabuğu (approved_hub.dart'ın parçası: aynı
// hizmetleri, oyun açma, çevrimiçi katman, mağaza, ebeveyn kapısı ve TV
// kumandası mantığını kullanır). Ekranlar: Ana Sayfa · Keşfet · Koleksiyon ·
// Profil sekmeleri; Detay, Seçim, Sonuç, merkeze özel ekran ve geçmiş
// sayfaları. Bütün sayılar gerçek kayıtlardan (oyun kayıtları, merkez özeti,
// bu kabuğun kullanım günlüğü) gelir.
part of '../app/approved_hub.dart';

/// Kabuğun kendi kullanım günlüğü (geçmiş, haftalık etkinlik, en iyi puan).
class _RdLog {
  final String g;
  final int t;
  final bool w;
  final int st;
  final int sc;
  final int sec;
  const _RdLog(this.g, this.t, this.w, this.st, this.sc, this.sec);

  Map<String, Object> toJson() => {'g': g, 't': t, 'w': w, 'st': st, 'sc': sc, 'sec': sec};

  static _RdLog? from(Object? o) {
    if (o is! Map) return null;
    return _RdLog(
      o['g'] as String? ?? '',
      (o['t'] as num?)?.toInt() ?? 0,
      o['w'] == true,
      (o['st'] as num?)?.toInt() ?? 0,
      (o['sc'] as num?)?.toInt() ?? 0,
      (o['sec'] as num?)?.toInt() ?? 0,
    );
  }

  DateTime get time => DateTime.fromMillisecondsSinceEpoch(t);
}

/// Seçim ekranında hazırlanan el.
class _RdPlan {
  final GameConfig game;
  final LevelSpec Function(AppState) spec;
  final int players;
  const _RdPlan(this.game, this.spec, {this.players = 0});
}

/// Bir elin sonucu (Sonuç ekranı).
class _RdOutcome {
  final GameConfig game;
  final RoundResult r;
  final LevelSpec spec;
  final _RdPlan plan;
  const _RdOutcome(this.game, this.r, this.spec, this.plan);
}

ApprovedHubStyle rdLookStyle(RdDesign d, ApprovedHubStyle base) {
  final p = d.p;
  final bg = p.lightBg ? (p.splash ?? p.heroBg) : p.bg;
  final card = p.lightCard ? Color.lerp(bg.first, Colors.white, 0.12)! : p.card.first;
  // Oyun içi ve ayar ekranları koyu zeminli: açık kartlı merkezlerde kart
  // degradesi koyu zeminden türetilir.
  final cards = p.lightCard
      ? [Color.lerp(bg.first, Colors.white, 0.16)!, Color.lerp(bg.last, Colors.white, 0.06)!]
      : p.card;
  return ApprovedHubStyle(
    background: bg.length >= 2 ? bg : [bg.first, bg.first],
    accent: p.active,
    card: card,
    play: p.button.last,
    number: p.button.first,
    heroAsset: base.heroAsset,
    heroTitle: base.heroTitle,
    blocks: base.blocks,
    featuredKey: base.featuredKey,
    featured: base.featured,
    tileArt: base.tileArt,
    tilesPerPage: base.tilesPerPage,
    growthLabel: base.growthLabel,
    categoriesLabel: base.categoriesLabel,
    categoryTiles: base.categoryTiles,
    challengeGameId: base.challengeGameId,
    questTarget: base.questTarget,
    rdButton: p.button,
    rdOnButton: p.onButton,
    rdCard: cards,
    rdBorder: p.lightCard ? Colors.white.withValues(alpha: 0.45) : p.border.withValues(alpha: 0.7),
    rdItalic: d.italic,
    rdPattern: _rdPatterns[d.hubId] ?? 'dots',
    rdFont: (d.kit ?? d.art)?.font ?? d.appArt?.font,
  );
}

/// Oyun zemininin dokusu (tasarımdaki oyun ekranı örneklerine göre).
const _rdPatterns = {
  'merkez-kart-oyunlari': 'felt',
  'merkez-masa-oyunlari': 'felt',
  'merkez-blok-oyunlari': 'grid',
  'merkez-arcade-klasikleri': 'grid',
  'merkez-bulmaca-oyunlari': 'grid',
  'merkez-eslestirme-oyunlari': 'dots',
  'merkez-kelime-oyunlari': 'paper',
  'merkez-egitim-ve-yasam': 'paper',
  'merkez-ozgun-oyunlar': 'paper',
  'merkez-verimlilik': 'paper',
  'merkez-bosta-ve-simulasyon': 'felt',
  'merkez-strateji-ve-roguelike': 'grid',
};

/// Giriş (açılış) ekranı: büyük merkez adı, çizim, alt başlık, "Başla".
class RdSplashPage extends StatelessWidget {
  final String title;
  final List<Widget Function(double)> arts;
  final VoidCallback onStart;

  /// "Başla"nın altındaki ek düğmeler (ör. Google ile devam et).
  final List<Widget> Function(BuildContext)? extra;
  const RdSplashPage({super.key, required this.title, required this.arts, required this.onStart, this.extra});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final p = d.p;
    final rx = RdTx(RdScope.of(context).lang);
    if (d.kit != null) return _kitSplash(context, d.kit!, rx);
    if (d.art != null) return _artSplash(context, d.art!, rx);
    final words = title.split(' ');
    final titleColor = Colors.white;
    // Uygulama merkezi çizim paketi: amblem (başlığın üstünde ya da solunda),
    // büyük çizim başlığın altında ya da üstünde (referans ekranındaki sıra).
    final emblem = d.appArt?.emblem ?? d.appArt?.logo;
    final appArtFirst = d.appArt?.splashArtFirst ?? false;
    return Scaffold(
      key: const ValueKey('rd-splash'),
      body: RdBackdrop(
        colors: p.splashBg,
        child: SafeArea(
          child: LayoutBuilder(builder: (c, box) {
            final artSize = math.min(box.maxWidth * 0.8, box.maxHeight * 0.4);
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const SizedBox(height: 8),
                    if (appArtFirst) RdSplashArt(arts: arts, size: artSize),
                    Column(children: [
                      if (emblem != null && !appArtFirst)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ExcludeSemantics(
                            child: RdKitImage(emblem, width: math.min(240, box.maxWidth * 0.6), height: math.min(130, box.maxWidth * 0.32)),
                          ),
                        ),
                      _rdSplashTitleRow(
                        appArtFirst ? emblem : null,
                        math.min(110, box.maxWidth * 0.26),
                        Semantics(
                        header: true,
                        // Uzun tek sözcüklü satırlar (ör. Kişiselleştirme) bölünmeden sığar.
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text.rich(
                          TextSpan(children: [
                            for (var i = 0; i < words.length; i++)
                              TextSpan(
                                text: '${words[i]}${i == words.length - 1 ? '' : (i == (words.length / 2).ceil() - 1 ? '\n' : ' ')}',
                                style: TextStyle(
                                  color: i >= (words.length / 2).ceil() ? p.button.first : titleColor,
                                ),
                              ),
                          ]),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: math.min(60, box.maxWidth * 0.15),
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            fontStyle: d.italic ? FontStyle.italic : FontStyle.normal,
                            shadows: const [Shadow(blurRadius: 10, color: Color(0x99000000), offset: Offset(0, 3))],
                          ),
                        )),
                      )),
                      const SizedBox(height: 10),
                      if (d.splashSub.tr.isNotEmpty)
                        Text(d.splashSub.of(RdScope.of(context).lang),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.3, fontWeight: FontWeight.w600)),
                    ]),
                    const SizedBox(height: 12),
                    if (!appArtFirst) RdSplashArt(arts: arts, size: artSize),
                    const SizedBox(height: 12),
                    Column(children: [
                      RdButton(rx.t('start'), onTap: onStart, height: 60, fontSize: 24, buttonKey: const ValueKey('rd-start')),
                      if (extra != null) ...extra!(context),
                      if (d.splashBoxes.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Row(children: [
                          for (final (i, b) in d.splashBoxes.indexed)
                            Expanded(
                              child: Column(children: [
                                RdKitIcon(d.appArt?.icons['box$i'], b.icon, color: p.button.first, size: 30),
                                const SizedBox(height: 4),
                                Text(b.label.of(RdScope.of(context).lang),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                              ]),
                            ),
                        ]),
                      ],
                    ]),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

extension _RdKitSplash on RdSplashPage {
  /// Zengin görsel paketli giriş: amblem, iki satır altın başlık, takım
  /// simgeleri, kart yelpazesi + fişler, parlak "Başla".
  Widget _kitSplash(BuildContext context, RdKit k, RdTx rx) {
    final p = RdScope.p(context);
    final words = title.split(' ');
    final split = (words.length / 2).ceil();
    final line1 = words.take(split).join(' ');
    final line2 = words.skip(split).join(' ');
    return Scaffold(
      key: const ValueKey('rd-splash'),
      body: RdBackdrop(
        colors: p.splashBg,
        child: Stack(children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.45),
                    radius: 0.9,
                    colors: [const Color(0xFF3FCB6E).withValues(alpha: 0.35), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(builder: (c, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              final logo = math.min(w * 0.66, h * 0.26);
              final fs = math.min(84.0, w * 0.2);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(children: [
                        SizedBox(height: h * 0.03),
                        RdKitImage(k.logo, width: logo, height: logo, fit: BoxFit.contain),
                        Transform.translate(
                          offset: Offset(0, -logo * 0.16),
                          child: Semantics(
                            header: true,
                            label: title,
                            child: ExcludeSemantics(
                              child: Column(children: [
                                FittedBox(fit: BoxFit.scaleDown, child: RdDisplayText(line1, size: fs, gold: true, align: TextAlign.center, maxLines: 1, family: k.titleFont)),
                                if (line2.isNotEmpty)
                                  FittedBox(fit: BoxFit.scaleDown, child: RdDisplayText(line2, size: fs, gold: true, align: TextAlign.center, maxLines: 1, family: k.titleFont)),
                              ]),
                            ),
                          ),
                        ),
                        Transform.translate(offset: Offset(0, -logo * 0.1), child: RdKitImage(k.suits, width: w * 0.42, height: w * 0.09)),
                      ]),
                      RdKitImage(k.splashHero, width: w * 0.96, height: math.min(w * 0.82, h * 0.34)),
                      Column(children: [
                        RdGlossButton(rx.t('start'), onTap: onStart, height: 66, fontSize: 32, buttonKey: const ValueKey('rd-start')),
                        if (extra != null) ...extra!(context),
                      ]),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ]),
      ),
    );
  }
}

extension _RdArtSplash on RdSplashPage {
  /// Görsel paketli giriş (genel düzen): üstte amblem ve iki satır başlık,
  /// alt başlık; altta sahne çizimi zemine yayılır, önünde "Başla" ve
  /// (varsa) üç küçük kutu.
  Widget _artSplash(BuildContext context, RdKit k, RdTx rx) {
    final d = RdScope.d(context);
    final p = d.p;
    final lang = RdScope.of(context).lang;
    final words = title.split(' ');
    final split = (words.length / 2).ceil();
    final line1 = words.take(split).join(' ');
    final line2 = words.skip(split).join(' ');
    return Scaffold(
      key: const ValueKey('rd-splash'),
      body: RdBackdrop(
        colors: p.splashBg,
        child: LayoutBuilder(builder: (c, outer) {
          final w = outer.maxWidth;
          final h = outer.maxHeight;
          return Stack(children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.5),
                      radius: 0.85,
                      colors: [p.border.withValues(alpha: 0.32), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            if (k.splashBand != null)
              Positioned(
                left: 0,
                right: 0,
                top: h * k.splashBand![0],
                height: h * k.splashBand![1],
                child: IgnorePointer(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
                      stops: [0, 0.08, 0.9, 1],
                    ).createShader(r),
                    child: RdKitImage(k.splashHero, width: w, height: h * k.splashBand![1], fit: BoxFit.cover),
                  ),
                ),
              )
            else
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: h * 0.6,
              child: IgnorePointer(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black, Colors.black],
                    stops: [0, 0.16, 1],
                  ).createShader(r),
                  child: RdKitImage(k.splashHero, width: w, height: h * 0.6, fit: BoxFit.cover),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(builder: (c, box) {
                final logo = math.min(w * 0.62, box.maxHeight * 0.24);
                final logoH = k.logoAspect == 1 ? logo : math.min(logo, w * 0.62 / k.logoAspect);
                final logoW = k.logoAspect == 1 ? logo : logoH * k.logoAspect;
                final fs = math.min(64.0, w * 0.15);
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Column(children: [
                          SizedBox(height: box.maxHeight * 0.02),
                          if (k.logo.isNotEmpty) RdKitImage(k.logo, width: logoW, height: logoH) else SizedBox(height: box.maxHeight * 0.04),
                          Transform.translate(
                            offset: Offset(0, k.logo.isEmpty ? 0 : (k.logoAspect == 1 ? -logoH * 0.08 : 4)),
                            child: Semantics(
                              header: true,
                              label: title,
                              child: ExcludeSemantics(
                                child: Column(children: [
                                  FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: RdDisplayText(line1, size: fs, align: TextAlign.center, maxLines: 1, family: k.titleFont, italic: d.italic)),
                                  if (line2.isNotEmpty)
                                    FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: RdDisplayText(line2, size: fs, gold: true, align: TextAlign.center, maxLines: 1, family: k.titleFont, italic: d.italic)),
                                ]),
                              ),
                            ),
                          ),
                          if (d.splashSub.tr.isNotEmpty)
                            Text(d.splashSub.of(lang),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: p.lightBg && p.splash == null ? p.text : Colors.white,
                                    fontSize: 17,
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                    shadows: const [Shadow(blurRadius: 8, color: Color(0x99000000))])),
                        ]),
                        SizedBox(height: box.maxHeight * 0.3),
                        Column(children: [
                          RdGlossButton(rx.t('start'), onTap: onStart, height: 64, fontSize: 30, buttonKey: const ValueKey('rd-start')),
                          if (extra != null) ...extra!(context),
                          if (d.splashBoxes.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              for (final b in d.splashBoxes)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Semantics(
                                    label: b.label.of(lang),
                                    child: Container(
                                      width: 60,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.card),
                                        border: Border.all(color: p.border.withValues(alpha: 0.7), width: 1.4),
                                      ),
                                      child: Icon(b.icon, color: p.button.first, size: 30),
                                    ),
                                  ),
                                ),
                            ]),
                          ],
                        ]),
                      ]),
                    ),
                  ),
                );
              }),
            ),
          ]);
        }),
      ),
    );
  }
}

class _RdGameShellState extends State<ApprovedHubShell> {
  final _pager = PageController();
  int _tab = 0;
  int _heroPage = 0;
  int _chip = 0;
  int _colTab = 0;
  String _query = '';
  bool _searchOpen = false;
  String? _opening;
  final Map<String, _Sum> _sums = {};
  final List<String> _favs = [];
  final List<String> _recent = [];
  final List<_RdLog> _log = [];
  String _name = '';
  String _giftDay = '';

  /// Turnuva kozmetiği: avatar çerçevesi (trophies/{uid}.cosmetics).
  String? _avatarFrame;
  AppState? _anchor;

  HubConfig get hub => widget.hub;
  RdDesign get d => rdDesignFor(hub.hubId)!;

  /// Akış ekranları (rd_games_flow.dart) için durum güncellemesi.
  void _rdSet(VoidCallback f) => setState(f);
  RdPalette get p => d.p;

  /// Görsel paketi: kart pilotunun tam paketi ya da genel düzende görseller.
  RdKit? get _pack => d.kit ?? d.art;
  String get lang => widget.lang;
  RdTx get rx => RdTx(lang);
  ApprovedHubStyle get style => widget.style;
  bool get kids => _kidsHub(hub);
  PrefsBackend get _b => widget.services.backend;

  @override
  void initState() {
    super.initState();
    // Oyun içi pencereler (devam et, duraklat, ipucu …) merkezin tasarımıyla.
    RdDialogs.attach(d, lang);
    unawaited(_load());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Giriş ekranı karşılamayı üstlenir; eski tanıtım bir daha açılmaz.
      unawaited(_b.write('hub.guide.v1', '1'));
      if (kids) return;
      unawaited(_quickSignIn());
      unawaited(OnlineHost.attach(context, Strings(lang), (id) {
        final g = _game(id);
        return g == null ? id : hub.localized(g.title, lang);
      }, _openFor));
    });
  }

  @override
  void didUpdateWidget(ApprovedHubShell old) {
    super.didUpdateWidget(old);
    if (old.lang != widget.lang || old.hub.hubId != widget.hub.hubId) RdDialogs.attach(d, lang);
  }

  @override
  void dispose() {
    RdDialogs.detach(d);
    _pager.dispose();
    super.dispose();
  }

  /// Açılışta (koşullar kabul edildikten sonra) sessiz / tek dokunuşla giriş:
  /// Android'de Credential Manager telefondaki Google hesabını önerir, tek
  /// dokunuşla anonim hesaba bağlanır (hesap yoksa Firebase'de oluşur).
  /// Vazgeçilirse misafir sürer, bir daha sessiz denenmez ve bu açılışta
  /// başka giriş önerisi gösterilmez; aksi halde bir kez logolu öneri açılır.
  Future<void> _quickSignIn() async {
    final quick = socialQuickSignIn;
    if (quick != null && Online.instance.available && await SocialPrefs.read('signin.quick.off') == null) {
      if (await Online.instance.start()) {
        final r = await quick(silent: true);
        if (r == LinkResult.linked || r == LinkResult.switched) {
          await CloudSync.sync(ask: (l, c) async => mounted ? askCloudConflict(context, lang, l, c) : null).catchError((Object _) => null);
          return;
        }
        if (r == LinkResult.cancelled) {
          await SocialPrefs.write('signin.quick.off', '1');
          return;
        }
      }
    }
    if (mounted) await maybeOfferSignIn(context, lang, kids: kids);
  }

  // ---------------------------------------------------------------- veri

  GameConfig? _game(String id) {
    for (final g in hub.allGames) {
      if (g.gameId == id) return g;
    }
    return null;
  }

  static List<String> _split(String? raw) => raw == null || raw.isEmpty ? <String>[] : raw.split(',');

  Future<void> _load() async {
    for (final g in hub.allGames) {
      final s = _Sum.parse(await _b.read('hub.sum.${g.gameId}'));
      if (s != null) _sums[g.gameId] = s;
    }
    await GlobalDailyStore.of(_b).load();
    _favs
      ..clear()
      ..addAll(_split(await _b.read('rd.fav')).where((id) => _game(id) != null));
    _recent
      ..clear()
      ..addAll(_split(await _b.read('rd.recent')).where((id) => _game(id) != null));
    _log.clear();
    try {
      final raw = await _b.read('rd.log');
      if (raw != null && raw.isNotEmpty) {
        for (final o in jsonDecode(raw) as List) {
          final l = _RdLog.from(o);
          if (l != null) _log.add(l);
        }
      }
    } catch (_) {}
    _name = await _b.read('rd.name') ?? '';
    // Oyun motorları masa/çerçeve/vurgu rengini merkez paletinden alır.
    GameSkin.current = GameSkin.of(background: d.p.bg, accent: d.p.button.first, rich: d.kit != null);
    if (!kids && Online.instance.available) unawaited(_loadCosmetics());
    _giftDay = await _b.read('hub.gift') ?? '';
    final last = await _b.read('hub.last');
    final feat = _featured();
    final anchor = _game(last ?? '') ?? (feat.isNotEmpty ? feat.first : (hub.allGames.isNotEmpty ? hub.allGames.first : null));
    if (anchor != null) {
      final st = await widget.services.stateFor(anchor);
      if (mounted) _anchor = st;
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadCosmetics() async {
    try {
      if (!await Online.instance.start()) return;
      final c = await TourneyService.instance.api.trophies().timeout(const Duration(seconds: 8));
      final f = [for (final x in c.cosmetics) if (x.startsWith('frame_')) x];
      // Masa ve kart arkası kozmetikleri oyun motorlarına (GameSkin).
      GameSkin.current = GameSkin.of(background: d.p.bg, accent: d.p.button.first, cosmetics: c.cosmetics, rich: d.kit != null);
      if (f.isNotEmpty && mounted) setState(() => _avatarFrame = f.first);
    } catch (_) {/* çevrimdışı: varsayılan çerçeve */}
  }

  Future<void> _saveLists() async {
    await _b.write('rd.fav', _favs.join(','));
    await _b.write('rd.recent', _recent.join(','));
  }

  Future<void> _toggleFav(GameConfig g) async {
    if (!_favs.remove(g.gameId)) _favs.insert(0, g.gameId);
    await _saveLists();
    if (mounted) setState(() {});
  }

  Future<void> _touch(GameConfig g) async {
    _recent
      ..remove(g.gameId)
      ..insert(0, g.gameId);
    if (_recent.length > 20) _recent.removeRange(20, _recent.length);
    await _saveLists();
  }

  Future<void> _addLog(GameConfig g, RoundResult? r) async {
    _log.insert(0, _RdLog(g.gameId, DateTime.now().millisecondsSinceEpoch, r?.won ?? false, r?.stars ?? 0, r?.score ?? 0, r?.seconds ?? 0));
    if (_log.length > 300) _log.removeRange(300, _log.length);
    await _b.write('rd.log', jsonEncode([for (final l in _log) l.toJson()]));
  }

  List<GameConfig> _sectionGames(int i) {
    if (i < 0 || i >= hub.sections.length) return const [];
    final out = <GameConfig>[];
    for (final id in hub.sections[i].ids) {
      final g = _game(id);
      if (g != null) {
        out.add(g);
      } else {
        for (final gr in hub.groups) {
          if (gr.id == id) out.addAll(gr.games);
        }
      }
    }
    return out;
  }

  int _sectionOf(GameConfig g) {
    for (var i = 0; i < hub.sections.length; i++) {
      if (_sectionGames(i).any((x) => x.gameId == g.gameId)) return i;
    }
    return -1;
  }

  /// Öne çıkanlar: stildeki liste, başlangıç oyunları, sonra bölüm sırası.
  List<GameConfig> _featured() {
    final out = <GameConfig>[];
    final seen = <String>{};
    void add(GameConfig? g) {
      if (g != null && seen.add(g.gameId)) out.add(g);
    }

    for (final id in _pack?.homeGames ?? const <String>[]) {
      add(_game(id));
    }
    for (final id in style.featured) {
      add(_game(id));
    }
    for (final id in hub.starters) {
      add(_game(id));
    }
    for (var i = 0; i < hub.sections.length; i++) {
      final s = _sectionGames(i);
      if (s.isNotEmpty) add(s.first);
    }
    for (final g in hub.allGames) {
      add(g);
    }
    return out;
  }

  /// Çip etiketleri ve bağlı bölümleri (yalnız oyunu olan bölümler).
  List<(String, int)> get _chips {
    final out = <(String, int)>[(rx.t('all'), -1)];
    if (d.chips.isNotEmpty) {
      final used = <int>{};
      for (final c in d.chips) {
        if (c.section < hub.sections.length && _sectionGames(c.section).isNotEmpty && used.add(c.section)) {
          out.add((c.label.of(lang), c.section));
        }
      }
    }
    if (out.length == 1) {
      for (var i = 0; i < hub.sections.length; i++) {
        if (_sectionGames(i).isNotEmpty) out.add((hub.localized(hub.sections[i].title, lang), i));
      }
    }
    return out;
  }

  List<GameConfig> _filtered() {
    final chips = _chips;
    final sec = _chip < chips.length ? chips[_chip].$2 : -1;
    var list = sec < 0 ? hub.allGames : _sectionGames(sec);
    // Zengin paket: tasarımdaki oyunlar önde (aynı sırayla).
    final order = _pack?.homeGames ?? const <String>[];
    if (order.isNotEmpty) {
      int rank(GameConfig g) {
        final i = order.indexOf(g.gameId);
        return i < 0 ? order.length : i;
      }
      final idx = {for (var i = 0; i < list.length; i++) list[i].gameId: i};
      list = [...list]..sort((a, b) {
          final r = rank(a).compareTo(rank(b));
          return r != 0 ? r : idx[a.gameId]!.compareTo(idx[b.gameId]!);
        });
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = [
        for (final g in hub.allGames)
          if (hub.localized(g.title, lang).toLowerCase().contains(q) || hub.localized(g.tagline, lang).toLowerCase().contains(q)) g,
      ];
    }
    return list;
  }

  String _title(GameConfig g) => hub.localized(g.title, lang);
  String _tagline(GameConfig g) => hub.localized(g.tagline, lang);

  String _about(GameConfig g) {
    for (final s in g.tutorial) {
      final t = Strings.pick(s.text, lang);
      if (t.isNotEmpty) return t;
    }
    return _tagline(g);
  }

  int get _totalCompleted => _sums.values.fold(0, (a, s) => a + s.completed);
  int get _totalStars => _sums.values.fold(0, (a, s) => a + s.stars);
  int get _totalXp => _sums.values.fold(0, (a, s) => a + s.xp);
  int get _bestScore => _log.fold(0, (a, l) => math.max(a, l.sc));
  int get _activeDays => {for (final l in _log) _day(l.time)}.length;
  String get _playerName => _name.isNotEmpty ? _name : rx.t('player');

  // ---------------------------------------------------------------- görseller

  Widget _art(GameConfig g, double size, {double? radius, bool asset = false}) {
    final r = radius ?? size * 0.18;
    final a = _pack?.tileFor(g.gameId) ?? (asset ? style.tileArt[g.gameId] : null);
    final fallback = RdArt(cover: hub.coverFor(g.gameId), color: g.seedColor, icon: g.icon, size: size, radius: r);
    if (a == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: Image.asset(a, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback),
    );
  }

  Widget _scoped(Widget child) => RdScope(design: d, lang: lang, child: child);

  /// Sayfa iskeleti: zemin, güvenli alan, alt gezinme (isteğe bağlı).
  Widget _frame({required Widget body, int? nav, bool dark = false}) {
    // Açık temalı merkezlerin sonuç ekranı tasarımdaki gibi koyu zeminlidir.
    final design = dark
        ? RdDesign(
            hubId: d.hubId,
            p: RdPalette(
              bg: p.splashBg,
              card: [Colors.white.withValues(alpha: 0.14), Colors.white.withValues(alpha: 0.08)],
              border: Colors.white70,
              button: p.button,
              onButton: p.onButton,
              active: p.active,
              accent: p.accent,
            ),
            icon: d.icon,
            splashSub: d.splashSub,
            detailBoxes: d.detailBoxes,
            select: d.select,
            selectTitle: d.selectTitle,
            resultHead: d.resultHead,
            resultBanner: d.resultBanner,
            special: d.special,
            specialTitle: d.specialTitle,
            tabs: d.tabs,
            stats: d.stats,
            menu: d.menu,
            italic: d.italic,
            resultIcon: d.resultIcon,
            kids: d.kids,
            art: d.art,
          )
        : d;
    final pal = design.p;
    return RdScope(design: design, lang: lang, child: Builder(builder: (c) {
      return Scaffold(
        backgroundColor: pal.bg.last,
        body: RdBackdrop(colors: pal.bg, floor: pal.floor, child: SafeArea(bottom: nav == null, child: body)),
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

  List<String> get _navLabels => [rx.t('home'), rx.t('explore'), rx.core('collection'), rx.core('profile')];

  Future<R?> _push<R>(Widget Function(BuildContext) page) =>
      Navigator.of(context).push<R>(MaterialPageRoute<R>(builder: page));

  Widget _back(BuildContext c) => RdIconBtn(Icons.arrow_back_rounded,
      tooltip: MaterialLocalizations.of(c).backButtonTooltip, onTap: () => Navigator.of(c).maybePop());

  // ---------------------------------------------------------------- oyun açma

  /// Oyunun kendi ekranı (bütün modlar, mağaza, çevrimiçi, ek modlar).
  Future<void> _open(GameConfig g) async {
    if (_opening != null) return;
    setState(() => _opening = g.gameId);
    try {
      final state = await widget.services.stateFor(g);
      if (!mounted) return;
      state.onResumed();
      widget.services.active = state;
      await _touch(g);
      if (!mounted) return;
      await tvGame(() => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => HubGamePage(state: state, backLabel: rx.t('home'), cover: hub.coverFor(g.gameId)),
          )));
      widget.services.active = null;
      state.onPaused();
      await _record(g, state);
      await _addLog(g, null);
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  Future<void> _record(GameConfig g, AppState st) async {
    final s = st.save;
    final sum = _Sum(s.completedLevels, s.totalStars, s.totalXp, _day(DateTime.now()));
    _sums[g.gameId] = sum;
    _anchor = st;
    await _b.write('hub.sum.${g.gameId}', jsonEncode(sum.toJson()));
    await _b.write('hub.last', g.gameId);
  }

  Future<bool> _openFor(String gameId, Future<void> Function(BuildContext, AppState) action) async {
    final g = _game(gameId);
    if (g == null || !mounted) return false;
    Navigator.of(context).popUntil((r) => r.isFirst);
    final state = await widget.services.stateFor(g);
    state.pendingOnline = (c) => action(c, state);
    if (!mounted) return false;
    _opening = null;
    unawaited(_open(g));
    return true;
  }

  /// Oyunun ekranını açıp içinde bir mod başlatır (çevrimiçi, arkadaşla).
  Future<void> _openMode(GameConfig g, GameModeId mode) async {
    final state = await widget.services.stateFor(g);
    state.pendingOnline = (c) async => openMode(c, state, mode);
    if (!mounted) return;
    await _open(g);
  }

  /// Tek eli kabuktan oynatır ve Sonuç ekranını açar.
  Future<void> _play(BuildContext from, _RdPlan plan) async {
    if (_opening != null) return;
    final g = plan.game;
    setState(() => _opening = g.gameId);
    RoundResult? r;
    LevelSpec? spec;
    AppState? st;
    try {
      st = await widget.services.stateFor(g);
      if (!mounted) return;
      spec = plan.spec(st);
      await _touch(g);
      st.onResumed();
      widget.services.active = st;
      st.lastOutcome = null;
      final s = st;
      final sp = spec;
      if (!from.mounted) return;
      r = await tvGame(() => Navigator.of(from).push<RoundResult>(MaterialPageRoute<RoundResult>(
            builder: (_) => ProviderScope(
              overrides: [appStateProvider.overrideWith((ref) => s)],
              child: PlayScreen(spec: sp, players: plan.players, external: true),
            ),
          )));
      widget.services.active = null;
      st.onPaused();
      await _record(g, st);
      await _addLog(g, r);
    } finally {
      if (mounted) setState(() => _opening = null);
    }
    if (r == null || !mounted || !from.mounted) return;
    final out = _RdOutcome(g, r, spec, plan);
    final next = await Navigator.of(from).push<String>(MaterialPageRoute<String>(builder: (_) => _resultPage(out)));
    // Oyun arası reklam (çocuk oyunlarında hiç yok; kurallar AppState'te).
    final o = st.lastOutcome;
    if (o != null) await st.maybeInterstitial(o);
    if (!mounted || !from.mounted) return;
    switch (next) {
      case 'next':
        await _play(from, _RdPlan(g, (a) => a.session.nextCampaignSpec, players: plan.players));
        break;
      case 'again':
        await _play(from, plan);
        break;
      case 'home':
        Navigator.of(from).popUntil((route) => route.isFirst);
        setState(() => _tab = 0);
        break;
    }
  }

  Future<void> _withAnchor(Future<void> Function(AppState a) f) async {
    final a = _anchor;
    if (a == null) return;
    await f(a);
    if (mounted) setState(() {});
  }

  Future<void> _gamePage(AppState a, Widget page) async {
    widget.services.active = a;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ProviderScope(overrides: [appStateProvider.overrideWith((ref) => a)], child: page)),
    );
    widget.services.active = null;
    if (mounted) setState(() {});
  }

  Future<void> _gameScreen(GameConfig g, Widget page) async {
    final a = await widget.services.stateFor(g);
    if (!mounted) return;
    await _gamePage(a, page);
  }

  Future<void> _openShop() => _withAnchor((a) => _gamePage(a, const ShopScreen()));

  Future<void> _openSettings() => _withAnchor((a) async {
        // Çocuk merkezinde ayarlar ebeveyn kapısının arkasındadır.
        if (!await parentalGate(context, a) || !mounted) return;
        await _gamePage(a, const SettingsScreen());
      });

  List<GameConfig> get _dailyGames => GlobalDailyHubPage.eligible(hub.allGames);

  Future<RoundResult?> _playExternal(AppState st, LevelSpec spec, int players) async {
    st.onResumed();
    widget.services.active = st;
    final r = await tvGame(() => Navigator.of(context).push<RoundResult>(MaterialPageRoute<RoundResult>(
          builder: (_) => ProviderScope(
            overrides: [appStateProvider.overrideWith((ref) => st)],
            child: PlayScreen(spec: spec, players: players, external: true),
          ),
        )));
    widget.services.active = null;
    st.onPaused();
    final g = _game(st.config.gameId);
    if (g != null) {
      await _record(g, st);
      await _addLog(g, r);
    }
    if (mounted) setState(() {});
    return r;
  }

  Future<void> _openGlobalDaily() async {
    final games = _dailyGames;
    if (games.isEmpty) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GlobalDailyHubPage(
        games: games,
        stateFor: widget.services.stateFor,
        play: _playExternal,
        backend: _b,
        lang: lang,
        titleOf: _title,
        art: (g, s) => _art(g, s),
      ),
    ));
    if (mounted) setState(() {});
  }

  Future<void> _openTournament() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TournamentPage(
        games: hub.allGames,
        stateFor: widget.services.stateFor,
        play: _playExternal,
        backend: _b,
        lang: lang,
        titleOf: _title,
        art: (g, s) => _art(g, s),
      ),
    ));
    if (mounted) setState(() {});
  }

  Future<void> _openLeaderboard() async {
    final a = _anchor;
    if (a == null || kids || !Online.instance.available) return;
    if (!await Online.instance.start()) return;
    if (!mounted) return;
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LeaderboardScreen(app: a)));
  }

  /// Yasal Bilgiler: koşullar (kabul edilen sürüm), gizlilik politikası, KVKK
  /// aydınlatma metni, hesap silme (çevrimiçi hesap varsa hesap ekranı, yoksa
  /// ayarlardaki veri silme; çocuk merkezinde ebeveyn kapısı arkasında).
  Future<void> _openLegal() async {
    final rec = await RdTermsRecord.read(_b);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (c) => _scoped(RdLegalPage(
        hubId: hub.hubId,
        privacyUrl: hubPrivacyUrl,
        accepted: rec,
        onDeleteAccount: () async {
          if (!kids && Online.instance.available) {
            await Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => AccountScreen(lang: lang)));
          } else {
            await _openSettings();
          }
        },
      )),
    ));
  }

  /// Ödüllü turnuvalar (yalnız Kart ve Masa merkezleri, çocuk merkezinde yok).
  bool get _tourneys =>
      !kids && Online.instance.available && const {'merkez-kart-oyunlari', 'merkez-masa-oyunlari'}.contains(hub.hubId);

  Future<void> _openTourneys() async {
    final ids = [for (final g in hub.allGames) g.gameId];
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TourneyListScreen(
        gameIds: ids,
        lang: lang,
        gameTitle: (id) => _game(id) == null ? id : _title(_game(id)!),
        // Maç oyunun kendi ekranında açılır (çevrimiçi katman orada).
        onPlay: (c, t) async {
          await _openFor(t.gameId, (c2, st) => playTournamentMatch(c2, st, t));
        },
      ),
    ));
  }

  Widget _tourneyCard() {
    return RdCard(
      key: const ValueKey('rd-tourney-card'),
      onTap: _openTourneys,
      semantics: tnx(lang, 'Prize Tournaments'),
      colors: [Color.lerp(p.button.first, p.card.first, 0.55)!, p.card.last],
      child: Row(children: [
        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFC83A), size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tnx(lang, 'Prize Tournaments'), style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w900)),
            Text(tnx(lang, 'Free entry'), style: TextStyle(color: p.cardText.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: p.cardText),
      ]),
    );
  }

  Future<void> _openMoreApps() async {
    // Çocuk merkezinde çapraz tanıtım yok.
    if (kids || d.kids) return;
    await _openMoreAppsPage();
  }

  Future<void> _openMoreAppsPage() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => _scoped(RdMoreAppsPage(hubId: hub.hubId)),
      ));

  Future<void> _claimGift() async {
    final today = _day(DateTime.now());
    if (_giftDay == today) return;
    await _withAnchor((a) async {
      a.save.coins += 50;
      a.changed(saveNow: true);
      _giftDay = today;
      await _b.write('hub.gift', today);
    });
  }

  // ---------------------------------------------------------------- iskelet

  void _setTab(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    // Açılan oyunlar merkezin dilinde çalışır (cihaz dili yerine).
    widget.services.lang = lang;
    final body = switch (_tab) {
      1 => _exploreTab(),
      2 => _collectionTab(),
      3 => _profileTab(),
      _ => _homeTab(),
    };
    return _scoped(Scaffold(
      key: const ValueKey('rd-shell'),
      backgroundColor: p.bg.last,
      body: RdBackdrop(colors: p.bg, floor: p.floor, child: SafeArea(bottom: false, child: body)),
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
    final k = d.kit;
    final ak = d.art;
    if (k == null && ak != null && t == RdTop.crown && ak.icon('crown') != null) {
      return IconButton(tooltip: rx.core('shop'), onPressed: _openShop, icon: RdKitIcon(ak.icon('crown'), Icons.workspace_premium_rounded, size: 34));
    }
    if (k == null && ak != null && t == RdTop.gift && ak.icon('gift') != null) {
      return IconButton(
          tooltip: rx.t('claim'), onPressed: () => _push((c) => _missionsPage()), icon: RdKitIcon(ak.icon('gift'), Icons.card_giftcard_rounded, size: 34));
    }
    if (k != null && (t == RdTop.crown || t == RdTop.bell)) {
      final crown = t == RdTop.crown;
      return IconButton(
        tooltip: crown ? rx.core('shop') : d.specialTitle.of(lang),
        onPressed: crown ? _openShop : () => _push((c) => _specialPage()),
        icon: crown
            ? RdKitIcon(k.icon('crown'), Icons.workspace_premium_rounded, size: 34)
            : const Icon(Icons.notifications_rounded, color: Color(0xFFFFC83A), size: 32),
      );
    }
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
        return RdIconBtn(Icons.workspace_premium_rounded,
            tooltip: rx.core('shop'), color: const Color(0xFFFFC83A), fill: Colors.transparent, onTap: _openShop);
      case RdTop.gift:
        return RdIconBtn(Icons.card_giftcard_rounded,
            tooltip: rx.t('claim'), color: const Color(0xFFFFC83A), fill: Colors.transparent, onTap: () => _push((c) => _missionsPage()));
    }
  }

  // ---------------------------------------------------------------- Ana Sayfa

  Widget _homeTab() {
    if (d.kit != null) return _kitHome(d.kit!);
    final feat = _featured();
    final pager = [for (final id in d.art?.pagerGames ?? const <String>[]) if (_game(id) != null) _game(id)!];
    final hero = pager.isEmpty || feat.isEmpty ? feat.take(3).toList() : [feat.first, ...pager.where((g) => g.gameId != feat.first.gameId)];
    final rest = pager.isEmpty
        ? feat.skip(hero.length).toList()
        : feat.skip(1).where((g) => !hero.any((h) => h.gameId == g.gameId)).toList();
    final title = switch (d.title) {
      RdTitle.hub => hub.localized(hub.title, lang),
      RdTitle.home => rx.t('home'),
      RdTitle.greet => rx.t('hello'),
    };
    final leading = switch (d.title) {
      RdTitle.hub => d.art?.icon('hub') != null ? RdKitIcon(d.art!.icon('hub'), d.icon, size: 40) : const RdHubBadge(),
      RdTitle.home => Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: p.button)),
          child: Icon(Icons.home_rounded, color: p.onButton, size: 26),
        ),
      RdTitle.greet => const RdAvatar('', size: 44),
    };
    return ListView(key: const ValueKey('rd-home'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(leading: leading, title: title, size: 21, actions: [for (final t in d.top) _topIcon(t)]),
      if (hero.isNotEmpty) _heroPager(hero),
      if (hero.isNotEmpty && d.art != null) const SizedBox(height: 4),
      ..._homeGrid(rest),
      if (_tourneys) _tourneyCard(),
      // Aşağı kaydırma: Kategoriler, Tüm oyunlar, Merkeze özel alanlar.
      ..._flowHome(),
    ]);
  }

  /// Zengin görsel paketli ana sayfa (tasarımdaki gibi): büyük kahraman
  /// kartı, resimli 2 sütun ızgara, geniş kart.
  Widget _kitHome(RdKit k) {
    final feat = _featured();
    final hero = feat.isNotEmpty ? feat.first : null;
    final rest = feat.skip(1).toList();
    final grid = rest.take(4).toList();
    final wide = rest.length > 4 ? rest[4] : null;
    return ListView(key: const ValueKey('rd-home'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: RdKitIcon(k.icon('spade'), Icons.style_rounded, size: 40),
        title: hub.localized(hub.title, lang),
        size: 26,
        italic: false,
        actions: [for (final t in d.top) _topIcon(t)],
      ),
      if (hero != null) _kitHero(k, hero),
      const SizedBox(height: 6),
      _gridOf(grid, aspect: 1.16),
      if (wide != null) _wideTile(wide),
      if (_tourneys) _tourneyCard(),
      ..._flowHome(),
    ]);
  }

  /// İki satırlık kahraman başlığı: en uzun sözcük satıra sığacak boyut.
  static double _wrapSize(String title, double? width) {
    if (width == null) return 34;
    // İki satıra en dengeli bölünüşte en uzun satır (üç ve daha çok
    // sözcüklü başlıklar da kesilmeden iki satıra sığar).
    final words = title.split(' ');
    var longest = words.fold<int>(1, (a, w) => math.max(a, w.length));
    if (words.length > 2) {
      var best = title.length;
      for (var i = 1; i < words.length; i++) {
        final a = words.take(i).join(' ').length;
        final b = words.skip(i).join(' ').length;
        best = math.min(best, math.max(a, b));
      }
      longest = math.max(longest, best);
    }
    return (width / (longest * 0.72)).clamp(20.0, 34.0);
  }

  Widget _kitHero(RdKit k, GameConfig g) {
    final ts = MediaQuery.textScalerOf(context).scale(1);
    // heroArt tanımlıysa kart görselin oranındadır ve yazı, çizimin başladığı
    // noktanın solunda kalır (çizim yazının altına girmez).
    final fit = k.heroArt != null;
    final w = MediaQuery.sizeOf(context).width - 28;
    final h = (fit ? w / k.heroAspect : 268.0) + 40 * (ts - 1).clamp(0.0, 1.5);
    final shown = math.max(w, h * k.heroAspect);
    final textW = fit ? math.max(w * 0.36, k.heroArt! * shown - (shown - w) - 24) : null;
    Widget textBox(Widget child) => textW != null
        ? SizedBox(width: textW, child: child)
        : FractionallySizedBox(widthFactor: 0.56, alignment: Alignment.centerLeft, child: child);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Semantics(
        button: true,
        label: _title(g),
        child: Container(
          key: ValueKey('rd-hero-${g.gameId}'),
          height: h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(color: (d.kit != null ? const Color(0xFF5CFF8A) : p.border).withValues(alpha: 0.25), blurRadius: 18),
              BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 12, offset: const Offset(0, 6)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _push((c) => _detailPage(g)),
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(k.homeHero, fit: BoxFit.cover, alignment: Alignment.centerRight,
                      errorBuilder: (_, __, ___) => ColoredBox(color: p.card.first)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 12, 16),
                    // Kart pilotu (tasarımdaki uzun kahraman): yazı ve düğme
                    // birlikte sol altta, çizim sağ üstte.
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: d.kit != null && fit ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
                        children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        textBox(k.heroWrap
                            ? RdDisplayText(_title(g), size: _wrapSize(_title(g), textW), maxLines: 2)
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: RdDisplayText(_title(g), size: 38, maxLines: 1),
                              )),
                        const SizedBox(height: 6),
                        textBox(
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(k.heroSub?.of(lang) ?? k.taglines[g.gameId]?.of(lang) ?? _tagline(g),
                                maxLines: 1,
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500,
                                    shadows: [Shadow(blurRadius: 6, color: Color(0xAA000000))])),
                          ),
                        ),
                      ]),
                      if (d.kit != null && fit) const SizedBox(height: 16),
                      SizedBox(
                        width: textW == null ? 186.0 : math.min(186.0, math.max(textW, w * 0.46)),
                        child: RdGlossButton(d.play.of(lang), height: math.min(52.0, h * 0.26), fontSize: 23, onTap: () => _push((c) => _detailPage(g))),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroPager(List<GameConfig> hero) {
    final ts = MediaQuery.textScalerOf(context).scale(1);
    final art = d.art;
    return Column(children: [
      SizedBox(
        height: (art == null
                ? 200.0
                : art.heroArt != null
                    ? (MediaQuery.sizeOf(context).width - 28) / art.heroAspect + 12
                    : 280.0) +
            40 * (ts - 1).clamp(0.0, 1.5),
        child: PageView.builder(
          controller: _pager,
          itemCount: hero.length,
          onPageChanged: (i) => setState(() => _heroPage = i),
          itemBuilder: (c, i) {
            final g = hero[i];
            if (art != null && i == 0 && art.homeHero.isNotEmpty) return _kitHero(art, g);
            return RdHero(
              title: _title(g),
              subtitle: _tagline(g),
              button: d.play.of(lang),
              art: (s) => _art(g, s, radius: s * 0.16, asset: true),
              onTap: () => _push((c) => _detailPage(g)),
            );
          },
        ),
      ),
      const SizedBox(height: 4),
      RdDots(hero.length, _heroPage),
    ]);
  }

  /// Görsel paketinin referans ölçüsü ([RdKit.sizes]).
  double? _size(String k) => _pack?.sizes[k];

  Widget _gridOf(List<GameConfig> list, {int cols = 2, double aspect = 1.0, bool hearts = false, bool bare = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: LayoutBuilder(builder: (c, box) {
        final ts = MediaQuery.textScalerOf(c).scale(1);
        final w = (box.maxWidth - 10 * (cols - 1)) / cols;
        final h = w / aspect + 18 * (ts - 1).clamp(0.0, 1.5);
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final g in list)
            SizedBox(
              width: w,
              height: h,
              child: _pack?.tileFor(g.gameId) != null
                  ? RdArtTile(
                      tileKey: ValueKey('rd-tile-${g.gameId}'),
                      image: _pack!.tileFor(g.gameId)!,
                      title: _title(g),
                      bare: bare,
                      fav: hearts ? _favs.contains(g.gameId) : null,
                      onTap: () => _push((c) => _detailPage(g)),
                    )
                  : RdTile(
                tileKey: ValueKey('rd-tile-${g.gameId}'),
                tint: g.seedColor,
                art: (s) => _art(g, s),
                title: _title(g),
                busy: _opening == g.gameId,
                fav: hearts ? _favs.contains(g.gameId) : null,
                onTap: () => _push((c) => _detailPage(g)),
              ),
            ),
        ]);
      }),
    );
  }

  Widget _wideTile(GameConfig g) {
    final wide = _pack?.wide[g.gameId];
    if (wide != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
        child: AspectRatio(
          aspectRatio: _size('wide') ?? 1600 / 520,
          child: RdArtTile(
            tileKey: ValueKey('rd-wide-${g.gameId}'),
            image: wide,
            title: _title(g),
            textAlign: Alignment.centerRight,
            fontScale: 0.75,
            onTap: () => _push((c) => _detailPage(g)),
          ),
        ),
      );
    }
    return RdCard(
      onTap: () => _push((c) => _detailPage(g)),
      semantics: _title(g),
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        _art(g, 64),
        const SizedBox(width: 14),
        Expanded(
          child: Text(_title(g),
              maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.cardText, fontSize: 20, fontWeight: FontWeight.w900)),
        ),
        Icon(Icons.chevron_right_rounded, color: p.cardText),
      ]),
    );
  }

  List<Widget> _homeGrid(List<GameConfig> rest) {
    List<GameConfig> take(int n, [int skip = 0]) => rest.skip(skip).take(n).toList();
    switch (d.home) {
      case RdHome.grid4:
        return [_gridOf(take(4), aspect: _size('tile') ?? 1.0)];
      case RdHome.grid4wide:
        return [_gridOf(take(4), aspect: _size('tile') ?? 1.0), if (rest.length > 4) _wideTile(rest[4])];
      case RdHome.grid2wide:
        return [_gridOf(take(2)), if (rest.length > 2) _wideTile(rest[2])];
      case RdHome.big2small3:
        return [_gridOf(take(2), hearts: true, aspect: _size('tile') ?? 1.0), _gridOf(take(3, 2), cols: 3, aspect: _size('quick') ?? 0.82)];
      case RdHome.grid3quick:
        return [
          _gridOf(take(3), cols: 3, aspect: _size('tile') ?? 0.78),
          RdHeader(d.quickTitle?.of(lang) ?? rx.t('popular'),
              icon: Icons.local_fire_department_rounded, action: rx.t('all'), onAction: () => setState(() => _tab = 1)),
          _gridOf(take(3, 3), cols: 3, aspect: _size('quick') ?? 0.9, bare: _size('quick') != null),
        ];
    }
  }

  // ---------------------------------------------------------------- Keşfet

  Widget _exploreTab() {
    final list = _filtered();
    final chips = _chips;
    final body = <Widget>[];
    if (list.isEmpty) {
      body.add(RdEmpty(rx.t('no_results'), icon: Icons.search_off_rounded));
    } else {
      switch (d.explore) {
        case RdExplore.list:
        case RdExplore.popularList:
          for (final g in list) {
            body.add(RdRow(
              rowKey: ValueKey('rd-row-${g.gameId}'),
              art: _art(g, 56),
              title: _title(g),
              sub: _tagline(g),
              trailing: d.p.lightCard ? const RdPlayDot() : null,
              onTap: () => _push((c) => _detailPage(g)),
            ));
          }
          break;
        case RdExplore.featuredCats:
          final f = list.first;
          body.add(RdHeader(rx.t('featured'), icon: Icons.local_fire_department_rounded, action: rx.t('see_all'), onAction: () {
            setState(() => _chip = 0);
          }));
          body.add(SizedBox(
            height: 190,
            child: RdHero(
              title: _title(f),
              subtitle: _tagline(f),
              button: d.play.of(lang),
              art: (s) => _art(f, s, asset: true),
              onTap: () => _push((c) => _detailPage(f)),
            ),
          ));
          body.add(RdHeader(rx.t('categories'), icon: Icons.settings_suggest_rounded));
          body.add(_gridOf(list.skip(1).toList(), cols: 3, aspect: 0.82));
          break;
        case RdExplore.grid:
          body.add(_gridOf(list, hearts: d.kit == null, aspect: d.kit != null ? 0.8 : 0.95));
          break;
      }
    }
    return ListView(key: const ValueKey('rd-explore'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [p.hero?.first ?? p.card.first, p.border])),
          child: const Icon(Icons.explore_rounded, color: Colors.white, size: 26),
        ),
        title: rx.t('explore'),
        subtitle: d.exploreSub?.of(lang),
        actions: [
          RdIconBtn(_searchOpen ? Icons.close_rounded : Icons.search_rounded,
              tooltip: rx.t('search'),
              onTap: () => setState(() {
                    _searchOpen = !_searchOpen;
                    if (!_searchOpen) _query = '';
                  })),
        ],
      ),
      if (_searchOpen) _searchField(),
      if (_query.trim().isEmpty) RdChips(labels: [for (final c in chips) c.$1], selected: _chip.clamp(0, chips.length - 1), onSelect: (i) => setState(() => _chip = i)),
      ...body,
    ]);
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      child: TextField(
        key: const ValueKey('rd-search'),
        autofocus: true,
        onChanged: (v) => setState(() => _query = v),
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
    );
  }

  // ---------------------------------------------------------------- Detay

  Widget _detailPage(GameConfig g) {
    if (d.kit != null) return _kitDetail(d.kit!, g);
    return StatefulBuilder(builder: (c, set) {
      final fav = _favs.contains(g.gameId);
      final bleed = d.art?.detailBleed ?? false;
      return _frame(
        nav: 1,
        body: Builder(builder: (c) {
          return ListView(key: ValueKey('rd-detail-${g.gameId}'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(
              leading: _back(c),
              title: bleed ? _title(g) : '',
              actions: [
                RdIconBtn(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    tooltip: rx.t('favorites'),
                    color: fav ? const Color(0xFFFF4F7A) : null,
                    onTap: () async {
                      await _toggleFav(g);
                      set(() {});
                    }),
              ],
            ),
            if (bleed) ..._bleedDetail(c, g) else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                _art(g, 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_title(g), style: rdTitle(p, 26, italic: d.italic)),
                    const SizedBox(height: 4),
                    Text(_tagline(g), style: TextStyle(color: p.sub, fontSize: 14, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: p.border, width: 2),
                  boxShadow: [BoxShadow(color: p.border.withValues(alpha: 0.4), blurRadius: 18)],
                ),
                child: d.art?.detailArt[g.gameId] != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: RdKitImage(d.art!.detailArt[g.gameId]!,
                            width: MediaQuery.sizeOf(c).width - 40, height: (MediaQuery.sizeOf(c).width - 40) / (_size('detail') ?? 1 / 0.62), fit: BoxFit.cover),
                      )
                    : _art(g, math.min(MediaQuery.sizeOf(c).width - 60, 300), radius: 20, asset: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
              child: Text(_about(g), textAlign: TextAlign.center, style: TextStyle(color: p.text, fontSize: 15, height: 1.35)),
            ),
            if (d.art?.previews[g.gameId] != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.border.withValues(alpha: 0.8), width: 1.6),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(aspectRatio: 2, child: RdKitImage(d.art!.previews[g.gameId]!, fit: BoxFit.cover)),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: RdButton(d.play.of(lang), buttonKey: const ValueKey('rd-detail-play'), onTap: () => _push((c) => _selectPage(g))),
            ),
            RdBoxRow([
              for (final b in d.detailBoxes)
                RdBoxTile(icon: b.icon, label: b.label.of(lang), iconColor: b.color, onTap: () => _detailAct(c, g, b.act)),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: RdButton(rx.t('game_menu'), icon: Icons.apps_rounded, secondary: true, height: 46, fontSize: 16, onTap: () => _open(g)),
            ),
            // Referanstaki oyun önizlemesi (yalnız görsel).
            if (d.art?.previews[g.gameId] != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: ExcludeSemantics(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.border.withValues(alpha: 0.7), width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: AspectRatio(aspectRatio: 562 / 170, child: RdKitImage(d.art!.previews[g.gameId]!, fit: BoxFit.cover)),
                    ),
                  ),
                ),
              ),
            ],
            _flowSetupButton(g),
          ]);
        }),
      );
    });
  }

  /// Detay (görsel paketi, kenardan kenara çizim): büyük çizim, altında
  /// (varsa alt zemin renginde) açıklama, kutular, "Oyna", oyun menüsü.
  List<Widget> _bleedDetail(BuildContext c, GameConfig g) {
    final w = MediaQuery.sizeOf(c).width;
    final big = d.art!.detailArt[g.gameId];
    final floor = p.floor;
    final ink = floor != null ? p.cardText : p.text;
    final panel = Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 6),
        child: Text(_about(g), textAlign: TextAlign.center, style: TextStyle(color: ink, fontSize: 17, height: 1.35, fontWeight: FontWeight.w500)),
      ),
      RdBoxRow([
        for (var i = 0; i < d.detailBoxes.length; i++)
          RdBoxTile(
              icon: d.detailBoxes[i].icon,
              label: d.detailBoxes[i].label.of(lang),
              iconColor: d.detailBoxes[i].color,
              image: d.art!.icon('box$i'),
              onTap: () => _detailAct(c, g, d.detailBoxes[i].act)),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: RdButton(d.play.of(lang), buttonKey: const ValueKey('rd-detail-play'), onTap: () => _push((c) => _selectPage(g))),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: RdButton(rx.t('game_menu'), icon: Icons.apps_rounded, secondary: true, height: 46, fontSize: 16, onTap: () => _open(g)),
      ),
    ]);
    return [
      if (big != null)
        RdKitImage(big, width: w, height: w * 0.9, fit: BoxFit.cover)
      else
        Center(child: _art(g, math.min(w - 60, 300), radius: 20, asset: true)),
      if (floor == null)
        panel
      else
        Transform.translate(
          offset: const Offset(0, -28),
          child: Container(
            decoration: BoxDecoration(
              color: floor,
              borderRadius: const BorderRadius.vertical(top: Radius.elliptical(220, 34)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: panel,
          ),
        ),
    ];
  }

  /// Zengin görsel paketli detay: büyük çizim, ortalı başlık, önizleme,
  /// açıklama, parlak "Oyna"; tasarımda olmayan işlevler altta korunur.
  Widget _kitDetail(RdKit k, GameConfig g) {
    return StatefulBuilder(builder: (c, set) {
      final fav = _favs.contains(g.gameId);
      final w = MediaQuery.sizeOf(c).width;
      final big = k.detailArt[g.gameId];
      final tile = k.tileFor(g.gameId);
      final preview = k.previews[g.gameId];
      return _frame(
        body: Builder(builder: (c) {
          return ListView(key: ValueKey('rd-detail-${g.gameId}'), padding: const EdgeInsets.only(bottom: 18), children: [
            RdTopBar(
              leading: _back(c),
              title: '',
              actions: [
                RdIconBtn(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    tooltip: rx.t('favorites'),
                    color: fav ? const Color(0xFFFF4F7A) : null,
                    onTap: () async {
                      await _toggleFav(g);
                      set(() {});
                    }),
                const SizedBox(width: 6),
                RdIconBtn(Icons.more_horiz_rounded, tooltip: rx.t('more'), onTap: () => _detailMore(c, g)),
              ],
            ),
            Center(
              child: big != null
                  ? RdKitImage(big, width: w * 0.94, height: w * 0.68)
                  : tile != null
                      ? SizedBox(width: w * 0.62, height: w * 0.62, child: RdArtTile(image: tile, title: '', onTap: () {}))
                      : _art(g, math.min(w - 80, 260), radius: 20, asset: true),
            ),
            const SizedBox(height: 4),
            Center(child: RdDisplayText(_title(g), size: 40, align: TextAlign.center, maxLines: 1)),
            const SizedBox(height: 4),
            Text(k.taglines[g.gameId]?.of(lang) ?? _tagline(g),
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
            if (preview != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: RdKitImage(preview, width: w - 32, height: (w - 32) * 0.72, fit: BoxFit.cover),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 6),
              child: Text(k.abouts[g.gameId]?.of(lang) ?? _about(g), textAlign: TextAlign.center, style: TextStyle(color: p.text, fontSize: 17, height: 1.4)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
              child: RdGlossButton(d.play.of(lang), buttonKey: const ValueKey('rd-detail-play'), onTap: () => _push((c) => _selectPage(g))),
            ),
          ]);
        }),
      );
    });
  }

  /// Detay sayfasının ek eylemleri (Nasıl Oynanır, İstatistik, Başarımlar,
  /// Oyun Menüsü): zengin paketli merkezde "…" düğmesinden açılır.
  Future<void> _detailMore(BuildContext c, GameConfig g) => showModalBottomSheet<void>(
        context: c,
        backgroundColor: p.card.last,
        showDragHandle: true,
        builder: (sc) => _scoped(SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final b in d.detailBoxes)
              ListTile(
                leading: Icon(b.icon, color: const Color(0xFFFFC83A)),
                title: Text(b.label.of(lang), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(sc);
                  _detailAct(c, g, b.act);
                },
              ),
            ListTile(
              leading: const Icon(Icons.apps_rounded, color: Color(0xFFFFC83A)),
              title: Text(rx.t('game_menu'), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(sc);
                _open(g);
              },
            ),
            ListTile(
              key: const ValueKey('rd-detail-controls'),
              leading: const Icon(Icons.sports_esports_rounded, color: Color(0xFFFFC83A)),
              title: Text(rdFlowTx('review_controls', lang), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(sc);
                _push((c) => _flowSetupPage(g));
              },
            ),
          ]),
        )),
      );

  Future<void> _detailAct(BuildContext c, GameConfig g, RdAct act) async {
    switch (act) {
      case RdAct.tutorial:
        final a = await widget.services.stateFor(g);
        if (c.mounted) await showTutorial(c, a);
        break;
      case RdAct.stats:
        await _gameScreen(g, const ProfileScreen());
        break;
      case RdAct.achievements:
        await _gameScreen(g, const AchievementsScreen());
        break;
      case RdAct.levels:
      case RdAct.select:
        await _push((c) => _selectPage(g));
        break;
      case RdAct.endless:
        final a = await widget.services.stateFor(g);
        final modes = a.config.rules.modes;
        final m = modes.contains(GameModeId.endless)
            ? GameModeId.endless
            : modes.contains(GameModeId.zen)
                ? GameModeId.zen
                : modes.contains(GameModeId.timeAttack)
                    ? GameModeId.timeAttack
                    : GameModeId.campaign;
        if (!c.mounted) return;
        await _play(c, _RdPlan(g, (s) => _modeSpec(s, m, 1)));
        break;
      case RdAct.daily:
        if (!c.mounted) return;
        await _play(c, _RdPlan(g, (s) => s.session.planner.daily(s.dayKey())));
        break;
      case RdAct.versus:
        await _push((c) => _selectPage(g, forcePlayers: true));
        break;
      case RdAct.collection:
        await _gameScreen(g, const CollectionScreen());
        break;
      case RdAct.info:
        break;
    }
  }

  // ---------------------------------------------------------------- Seçim

  static const _diffRun = [3, 5, 7, 8, 9];

  LevelSpec _modeSpec(AppState a, GameModeId m, int diff) {
    final p = a.session.planner;
    switch (m) {
      case GameModeId.campaign:
        final s = a.session.nextCampaignSpec;
        return diff >= 2 && diff != 5 ? s.copyWith(difficulty: math.min(10, s.difficulty + diff)) : s;
      case GameModeId.daily:
        return p.daily(a.dayKey());
      case GameModeId.weekly:
        return p.weekly(a.save.weeklyKey);
      default:
        final run = a.save.stat('run_${m.name}') + 1;
        a.save.stats['run_${m.name}'] = run;
        return p.run(m, run, difficulty: _diffRun[(diff == 5 ? 1 : diff).clamp(0, _diffRun.length - 1)]);
    }
  }

  /// Zorluk seçimi gerçek ayara yazılır: Kolay = rahat mod, Orta = uyarlanır,
  /// Zor ve üstü = uyarlanır kapalı + daha zor bölüm.
  void _applyDifficulty(AppState a, int diff) {
    a.updateSettings((s) {
      final pr = PlayPrefs.of(s);
      pr.relaxed = diff == 0;
      pr.adaptive = diff <= 1;
      pr.writeTo(s);
      // 5: Orta (sabit, uyarlanmayan zorluk; zengin paketli seçim ekranı).
      s.stats['rd_diff'] = diff;
    });
  }

  int _currentDifficulty(AppState a) {
    final pr = PlayPrefs.of(a.save);
    if (pr.relaxed) return 0;
    if (pr.adaptive) return 1;
    return a.save.stat('rd_diff') == 5 ? 5 : 2;
  }

  Widget _selectPage(GameConfig g, {bool forcePlayers = false}) {
    return FutureBuilder<AppState>(
      future: widget.services.stateFor(g),
      builder: (c, snap) {
        final a = snap.data;
        if (a == null) return _frame(body: const Center(child: CircularProgressIndicator()));
        return _RdSelect(shell: this, game: g, app: a, forcePlayers: forcePlayers);
      },
    );
  }

  // ---------------------------------------------------------------- Sonuç

  Widget _resultPage(_RdOutcome o) {
    if (d.kit != null) return _kitResult(d.kit!, o);
    return _frame(dark: p.lightBg && p.splash != null, body: Builder(builder: (c) {
      final r = o.r;
      final campaign = o.spec.mode == GameModeId.campaign;
      // Açık temalı merkezde sonuç zemini koyu olabilir: yazılar zemine göre okunaklı renkte.
      final fp = RdScope.p(c);
      final under = Color.alphaBlend(fp.bg.last, Colors.black);
      final onBg = rdReadableOn(p.text, fp.bg, under: under);
      final onCard = rdReadableOn(p.cardText, fp.card, under: under);
      final onCardIcon = rdReadableOn(fp.accent, fp.card, under: under, min: 2);
      final banner = r.won ? d.resultBanner.of(lang) : rx.t('lost');
      final mm = (r.seconds ~/ 60).toString().padLeft(2, '0');
      final ss = (r.seconds % 60).toString().padLeft(2, '0');
      final checks = <(String, bool)>[
        (campaign ? rx.t('level_done') : rx.core('mode_${o.spec.mode.name}'), r.won),
        (rx.t('no_hint_used'), r.won && r.hintsUsed == 0),
        (rx.t('three_stars'), r.stars >= 3),
      ];
      return ListView(key: const ValueKey('rd-result'), padding: const EdgeInsets.only(bottom: 20), children: [
        RdTopBar(leading: _back(c), title: d.resultHead.of(lang), center: true, actions: const [SizedBox(width: 44)]),
        Center(
            child: d.art != null
                ? RdKitImage(d.art!.trophy,
                    width: _size('trophy') != null ? MediaQuery.sizeOf(c).width - 24 : 260,
                    height: _size('trophy') ?? 200,
                    fallback: RdTrophy(icon: d.resultIcon, size: 150))
                : RdTrophy(icon: d.resultIcon, size: 150)),
        RdRibbon(banner),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Text(r.won ? '${_title(o.game)} · ${r.headline ?? rx.t('good_game')}' : rx.t('try_again_d'),
              textAlign: TextAlign.center, style: TextStyle(color: onBg, fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        RdBoxRow([
          RdBoxTile(icon: Icons.timer_rounded, label: rx.t('time'), value: '$mm:$ss', iconColor: onCardIcon),
          RdBoxTile(icon: Icons.star_rounded, label: rx.t('stars'), value: '${r.stars}', iconColor: const Color(0xFFFFC83A)),
          if (r.score > 0)
            RdBoxTile(icon: Icons.bolt_rounded, label: rx.t('score'), value: '${r.score}', iconColor: onCardIcon)
          else
            RdBoxTile(icon: Icons.swap_horiz_rounded, label: rx.t('moves'), value: '${r.moves}', iconColor: onCardIcon),
        ]),
        RdCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(children: [
            for (final ch in checks)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Icon(ch.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      color: ch.$2 ? const Color(0xFF2FC45A) : onCard.withValues(alpha: 0.5), size: 26),
                  const SizedBox(width: 10),
                  Expanded(child: Text(ch.$1, style: TextStyle(color: onCard, fontSize: 15, fontWeight: FontWeight.w700))),
                ]),
              ),
          ]),
        ),
        if (r.won && (d.art?.resultItems.isNotEmpty ?? false))
          RdCard(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFC83A), size: 24),
                const SizedBox(width: 8),
                Text(rx.core('reward'), style: TextStyle(color: onCard, fontSize: 16, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Row(children: [
                  for (final it in d.art!.resultItems)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AspectRatio(aspectRatio: 1, child: RdKitImage(it, fit: BoxFit.contain)),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: RdButton(
            campaign && r.won ? rx.t('next_level') : rx.t('new_game'),
            buttonKey: const ValueKey('rd-result-next'),
            onTap: () => Navigator.of(c).pop(campaign && r.won ? 'next' : 'again'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(children: [
            Expanded(child: RdButton(rx.t('play_again'), icon: Icons.replay_rounded, secondary: true, height: 48, fontSize: 16, onTap: () => Navigator.of(c).pop('again'))),
            const SizedBox(width: 10),
            Expanded(child: RdButton(rx.t('home'), icon: Icons.home_rounded, secondary: true, height: 48, fontSize: 16, onTap: () => Navigator.of(c).pop('home'))),
          ]),
        ),
      ]);
    }));
  }

  /// Zengin paketli sonuç: büyük kupa, altın kurdele, istatistik satırları.
  Widget _kitResult(RdKit k, _RdOutcome o) {
    return _frame(body: Builder(builder: (c) {
      final r = o.r;
      final campaign = o.spec.mode == GameModeId.campaign;
      final banner = r.won ? d.resultBanner.of(lang) : rx.t('lost');
      final mm = (r.seconds ~/ 60).toString().padLeft(2, '0');
      final ss = (r.seconds % 60).toString().padLeft(2, '0');
      final w = MediaQuery.sizeOf(c).width;
      final rows = <(String?, IconData, String, String)>[
        (k.icon('time'), Icons.timer_rounded, rx.t('time'), '$mm:$ss'),
        (k.icon('moves'), Icons.swap_horiz_rounded, rx.t('moves'), '${r.moves}'),
        if (r.score > 0) (k.icon('points'), Icons.star_rounded, rx.t('score'), MaterialLocalizations.of(c).formatDecimal(r.score)) else (k.icon('points'), Icons.star_rounded, rx.t('stars'), '${r.stars}'),
      ];
      return ListView(key: const ValueKey('rd-result'), padding: const EdgeInsets.only(bottom: 20), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0E4A25),
                border: Border.all(color: const Color(0xFFFFD86A), width: 1.5),
              ),
              child: RdKitIcon(k.icon('spade'), Icons.style_rounded, size: 28),
            ),
            const SizedBox(width: 10),
            Flexible(child: RdDisplayText(d.resultHead.of(lang), size: 30, maxLines: 1)),
          ]),
        ),
        Center(child: RdKitImage(k.trophy, width: w * 0.98, height: w * 0.78)),
        Transform.translate(offset: const Offset(0, -18), child: _goldRibbon(banner, w)),
        Text(r.won ? rx.t('game_done') : rx.t('try_again_d'),
            textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        RdCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(children: [
                  RdKitIcon(rows[i].$1, rows[i].$2, size: 30),
                  const SizedBox(width: 12),
                  Expanded(child: Text(rows[i].$3, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600))),
                  Text(rows[i].$4, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                ]),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: RdButton(
            rx.t('new_game'),
            buttonKey: const ValueKey('rd-result-next'),
            onTap: () => Navigator.of(c).pop(campaign && r.won ? 'next' : 'again'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: RdButton(rx.t('to_menu'), icon: Icons.home_outlined, secondary: true, height: 56, fontSize: 21, onTap: () => Navigator.of(c).pop('home')),
        ),
      ]);
    }));
  }

  /// Altın kurdele (iki uçlu bant) ve üstünde koyu italik yazı.
  Widget _goldRibbon(String text, double w) {
    return SizedBox(
      height: 78,
      child: Stack(alignment: Alignment.center, children: [
        for (final side in const [-1.0, 1.0])
          Align(
            alignment: Alignment(side * 0.86, 0.5),
            child: Transform(
              transform: Matrix4.skewY(side * -0.18),
              child: Container(
                width: w * 0.16,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(colors: [Color(0xFF9A6A0A), Color(0xFFD99A12)]),
                ),
              ),
            ),
          ),
        Container(
          width: w * 0.78,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF0A0), Color(0xFFFFCC33), Color(0xFFE09A0C)],
            ),
            border: Border.all(color: const Color(0xFFFFF6C8), width: 1.5),
            boxShadow: [
              BoxShadow(color: const Color(0xFFFFC83A).withValues(alpha: 0.5), blurRadius: 18),
              BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FittedBox(fit: BoxFit.scaleDown, child: RdDisplayText(text, size: 38, color: const Color(0xFF3A2400), maxLines: 1)),
          ),
        ),
      ]),
    );
  }

  // ---------------------------------------------------------------- Merkeze özel

  Widget _specialPage() {
    switch (d.special) {
      case RdSpecial.missions:
        return _missionsPage();
      case RdSpecial.daily:
        return _dailyPage();
      case RdSpecial.game:
        final g = _game(d.specialGame ?? '');
        return g == null ? _dailyPage() : _featureGamePage(g);
      case RdSpecial.tournament:
        return _tournamentPage();
      case RdSpecial.album:
        return _albumPage();
      case RdSpecial.gallery:
        return _galleryPage();
      case RdSpecial.tree:
        return _treePage();
      case RdSpecial.program:
        return _programPage();
      case RdSpecial.history:
      case RdSpecial.weekly:
      case RdSpecial.categories:
      case RdSpecial.today:
      case RdSpecial.saved:
        return _historyPage();
    }
  }

  Widget _specialHead(BuildContext c, {Widget? art}) {
    return Column(children: [
      RdTopBar(
        leading: _back(c),
        title: d.specialTitle.of(lang),
        subtitle: d.specialSub?.of(lang),
      ),
      art ??
          Center(
              child: d.art?.special != null
                  ? RdKitImage(d.art!.special!,
                      width: _size('special') != null ? MediaQuery.sizeOf(c).width - 24 : 240,
                      height: _size('special') ?? 170,
                      fallback: RdTrophy(icon: d.specialIcon, size: 130))
                  : RdTrophy(icon: d.specialIcon, size: 130)),
    ]);
  }

  Widget _anchorRow(BuildContext c, void Function(void Function()) set) {
    final a = _anchor;
    if (a == null) return const SizedBox.shrink();
    final g = _game(a.config.gameId);
    return RdRow(
      art: g == null ? null : _art(g, 44),
      title: g == null ? a.config.gameId : _title(g),
      sub: rx.core('daily_missions'),
      trailing: Icon(Icons.swap_horiz_rounded, color: p.cardText),
      onTap: () async {
        await _pickAnchor(c);
        set(() {});
      },
    );
  }

  Future<void> _pickAnchor(BuildContext c) async {
    final played = [for (final g in hub.allGames) if (_sums.containsKey(g.gameId)) g];
    final list = played.isEmpty ? hub.allGames : played;
    final chosen = await showModalBottomSheet<GameConfig>(
      context: c,
      showDragHandle: true,
      builder: (s) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final g in list)
            ListTile(leading: _art(g, 40), title: Text(_title(g)), onTap: () => Navigator.pop(s, g)),
        ]),
      ),
    );
    if (chosen == null) return;
    final st = await widget.services.stateFor(chosen);
    if (mounted) setState(() => _anchor = st);
  }

  Widget _giftCard(void Function(void Function()) set) {
    final claimed = _giftDay == _day(DateTime.now());
    return RdCard(
      onTap: claimed
          ? null
          : () async {
              await _claimGift();
              set(() {});
            },
      semantics: rx.t('claim'),
      colors: claimed ? null : [Color.lerp(p.button.first, p.card.first, 0.55)!, p.card.last],
      child: Row(children: [
        const Icon(Icons.card_giftcard_rounded, color: Color(0xFFFF5F7A), size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Text(claimed ? rx.core('come_back_tomorrow') : '${rx.t('claim')} · +50',
              style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w900)),
        ),
        Icon(claimed ? Icons.check_circle_rounded : Icons.chevron_right_rounded, color: claimed ? const Color(0xFF2FC45A) : p.cardText),
      ]),
    );
  }

  Widget _missionsPage() {
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 0,
        body: Builder(builder: (c) {
          final a = _anchor;
          final missions = a == null ? const <Mission>[] : a.session.dailyMissions;
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            _specialHead(c),
            _anchorRow(c, set),
            for (final m in missions)
              _missionRow(a!, m, set),
            _giftCard(set),
          ]);
        }),
      );
    });
  }

  Widget _missionRow(AppState a, Mission m, void Function(void Function()) set) {
    final prog = m.progress(a.save).clamp(0, m.target);
    final claimed = m.claimed(a.save);
    final done = m.done(a.save);
    return RdCard(
      onTap: done && !claimed
          ? () {
              final r = a.session.claimMission(m);
              if (r != null) a.changed(saveNow: true);
              set(() {});
            }
          : null,
      semantics: missionTitle(a, m),
      child: Row(children: [
        Icon(Icons.flag_rounded, color: p.button.first, size: 30),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(missionTitle(a, m), style: TextStyle(color: p.cardText, fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: RdBar(m.target == 0 ? 0 : prog / m.target, color: const Color(0xFF3BE07A))),
              const SizedBox(width: 8),
              Text('$prog/${m.target}', style: TextStyle(color: p.cardText, fontSize: 13, fontWeight: FontWeight.w700)),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        Icon(
          claimed ? Icons.check_circle_rounded : (done ? Icons.card_giftcard_rounded : Icons.radio_button_unchecked_rounded),
          color: claimed ? const Color(0xFF2FC45A) : (done ? p.button.first : p.cardText.withValues(alpha: 0.5)),
          size: 30,
        ),
      ]),
    );
  }

  List<bool> _weekDays() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final days = {for (final l in _log) _day(l.time)};
    return [for (var i = 0; i < 7; i++) days.contains(_day(start.add(Duration(days: i))))];
  }

  Widget _dailyPage() {
    if (d.kit != null) return _kitDaily(d.kit!);
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 0,
        body: Builder(builder: (c) {
          final global = _dailyGames;
          final store = GlobalDailyStore.of(_b);
          final today = GlobalDaily.utcDay(DateTime.now());
          final a = _anchor;
          final g = global.isNotEmpty ? global.first : (a == null ? null : _game(a.config.gameId));
          final days = _weekDays();
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            _specialHead(c),
            RdCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(global.isNotEmpty ? '${playTx('gd_title', lang)} #${GlobalDaily.number(today)}' : rx.t('today_challenge'),
                    style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                if (g != null)
                  Row(children: [
                    _art(g, 48),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_title(g), style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w800))),
                  ]),
                if (global.isNotEmpty && store.solvedOn(today) > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(playTx('gd_count', lang, {'n': store.solvedOn(today)}), style: TextStyle(color: p.cardText.withValues(alpha: 0.8))),
                  ),
                const SizedBox(height: 10),
                RdButton(rx.t('solve'), buttonKey: const ValueKey('rd-daily-solve'), height: 48, onTap: g == null
                    ? null
                    : () async {
                        if (global.isNotEmpty) {
                          await _openGlobalDaily();
                        } else {
                          await _play(c, _RdPlan(g, (s) => s.session.planner.daily(s.dayKey())));
                        }
                        set(() {});
                      }),
              ]),
            ),
            RdCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF8A1E), size: 26),
                  const SizedBox(width: 6),
                  Text(rx.t('daily_streak'), style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  if (global.isNotEmpty)
                    Text(playTx('gd_streak', lang, {'n': store.streak(today)}), style: TextStyle(color: p.cardText, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 10),
                RdStreak(days),
              ]),
            ),
            _giftCard(set),
          ]);
        }),
      );
    });
  }

  /// Zengin paketli Günlük Dağıtım: takvim çizimi, bugünün dağıtımı kartı,
  /// "Oyna", günlük seri daireleri (tasarımdaki sırayla).
  Widget _kitDaily(RdKit k) {
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        body: Builder(builder: (c) {
          final global = _dailyGames;
          final a = _anchor;
          final g = global.isNotEmpty ? global.first : (a == null ? null : _game(a.config.gameId));
          final days = _weekDays();
          final w = MediaQuery.sizeOf(c).width;
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(children: [
                _back(c),
                const SizedBox(width: 10),
                RdKitIcon(k.icon('calendar'), Icons.calendar_month_rounded, size: 34),
                const SizedBox(width: 8),
                Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: RdDisplayText(d.specialTitle.of(lang), size: 30, maxLines: 1))),
              ]),
            ),
            Text(g != null ? rx.t('daily_sub', [_title(g)]) : (d.specialSub?.of(lang) ?? ''),
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
            Center(child: RdKitImage(k.calendar, width: w * 0.86, height: w * 0.62)),
            RdCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  RdKitIcon(k.icon('spade'), Icons.style_rounded, size: 34),
                  const SizedBox(width: 10),
                  Expanded(child: RdDisplayText(rx.t('todays_deal'), size: 25, maxLines: 1)),
                ]),
                Divider(height: 18, color: Colors.white.withValues(alpha: 0.12)),
                for (final row in [
                  (k.icon('gift'), Icons.card_giftcard_rounded, rx.t('special_deal')),
                  (k.icon('target'), Icons.track_changes_rounded, rx.t('daily_challenge')),
                  (k.icon('calendar'), Icons.calendar_month_rounded, rx.t('keep_streak')),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      RdKitIcon(row.$1, row.$2, size: 30),
                      const SizedBox(width: 14),
                      Expanded(child: Text(row.$3, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500))),
                    ]),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(48, 10, 48, 10),
              child: RdButton(d.play.of(lang), buttonKey: const ValueKey('rd-daily-solve'), onTap: g == null
                  ? null
                  : () async {
                      if (global.isNotEmpty) {
                        await _openGlobalDaily();
                      } else {
                        await _play(c, _RdPlan(g, (s) => s.session.planner.daily(s.dayKey())));
                      }
                      set(() {});
                    }),
            ),
            RdCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  RdKitIcon(k.icon('flame'), Icons.local_fire_department_rounded, size: 32),
                  const SizedBox(width: 8),
                  Text(rx.t('daily_streak'), style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 12),
                RdStreak(days),
              ]),
            ),
          ]);
        }),
      );
    });
  }

  Widget _featureGamePage(GameConfig g) {
    return _frame(
      nav: 0,
      body: Builder(builder: (c) {
        return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
          _specialHead(c,
              art: d.art?.specialScene == true && d.art?.special != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: RdKitImage(d.art!.special!,
                            width: MediaQuery.sizeOf(c).width - 24, height: (MediaQuery.sizeOf(c).width - 24) * 0.78, fit: BoxFit.contain),
                      ),
                    )
                  : Center(child: Padding(padding: const EdgeInsets.all(8), child: _art(g, 190, asset: true)))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Text(_about(g), textAlign: TextAlign.center, style: TextStyle(color: p.text, fontSize: 15, height: 1.35)),
          ),
          RdBoxRow([
            RdBoxTile(icon: Icons.calendar_month_rounded, label: rx.core('mode_daily'), onTap: () => _detailAct(c, g, RdAct.daily)),
            RdBoxTile(icon: Icons.emoji_events_rounded, label: rx.core('achievements'), onTap: () => _detailAct(c, g, RdAct.achievements)),
            RdBoxTile(icon: Icons.history_rounded, label: rx.core('stats'), onTap: () => _detailAct(c, g, RdAct.stats)),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: RdButton(d.play.of(lang), buttonKey: const ValueKey('rd-special-play'), onTap: () => _push((c) => _selectPage(g))),
          ),
          _giftCard((f) => setState(f)),
        ]);
      }),
    );
  }

  Widget _tournamentPage() {
    final played = _log.length;
    return _frame(
      nav: 0,
      body: Builder(builder: (c) {
        return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
          _specialHead(c),
          RdBoxRow([
            RdBoxTile(icon: Icons.event_note_rounded, label: rx.t('rounds'), value: '$played'),
            RdBoxTile(icon: Icons.star_rounded, label: rx.t('score'), value: '${_totalStars}', iconColor: const Color(0xFFFFC83A)),
            RdBoxTile(icon: Icons.military_tech_rounded, label: rx.t('champion'), value: '${_log.where((l) => l.w).length}'),
          ]),
          RdCard(
            child: Row(children: [
              Icon(Icons.groups_rounded, color: p.button.first, size: 30),
              const SizedBox(width: 10),
              Expanded(child: Text(playTx('tn_body', lang), style: TextStyle(color: p.cardText, fontSize: 15, fontWeight: FontWeight.w700))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: RdButton(rx.t('start_tournament'), buttonKey: const ValueKey('rd-special-play'), onTap: _openTournament),
          ),
        ]);
      }),
    );
  }

  Widget _albumPage() {
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 2,
        body: Builder(builder: (c) {
          final games = hub.allGames;
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(leading: _back(c), title: d.specialTitle.of(lang), subtitle: rx.t('sticker_hint')),
            RdCard(
              colors: const [Color(0xFFFFF6E6), Color(0xFFF6E7C8)],
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Text(rx.t('stickers'), style: const TextStyle(color: Color(0xFF8A2A1A), fontSize: 24, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                LayoutBuilder(builder: (c, box) {
                  final w = (box.maxWidth - 20) / 3;
                  return Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final (gi, g) in games.indexed)
                      SizedBox(
                        width: w,
                        height: w,
                        child: Semantics(
                          label: (_sums[g.gameId]?.completed ?? 0) > 0 ? _title(g) : rx.t('locked'),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: const Color(0xFFFFFBF2),
                              border: Border.all(color: const Color(0xFFE8D8B8)),
                            ),
                            alignment: Alignment.center,
                            child: (_sums[g.gameId]?.completed ?? 0) > 0
                                ? ((d.art?.stickers.isNotEmpty ?? false)
                                    ? Padding(
                                        padding: EdgeInsets.all(w * 0.08),
                                        child: RdKitImage(d.art!.stickers[gi % d.art!.stickers.length], fallback: _art(g, w * 0.8)))
                                    : _art(g, w * 0.8))
                                : const Icon(Icons.help_rounded, color: Color(0xFFBFB6A8), size: 40),
                          ),
                        ),
                      ),
                  ]);
                }),
              ]),
            ),
          ]);
        }),
      );
    });
  }

  Widget _galleryPage() {
    return StatefulBuilder(builder: (c, set) {
      var tab = 0;
      return StatefulBuilder(builder: (c, set2) {
        return _frame(
          nav: 2,
          body: Builder(builder: (c) {
            final played = [for (final g in hub.allGames) if (_sums.containsKey(g.gameId)) g];
            final favs = [for (final id in _favs) if (_game(id) != null) _game(id)!];
            final list = [played, favs, hub.allGames][tab];
            return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
              RdTopBar(leading: _back(c), title: d.specialTitle.of(lang)),
              RdTabs(
                labels: [rx.t('games_played'), rx.t('favorites'), rx.t('explore')],
                selected: tab,
                onSelect: (i) => set2(() => tab = i),
              ),
              if (tab == 0 && (d.art?.themeArt.isNotEmpty ?? false) && _anchor != null) ..._galleryPatterns(set2),
              if (list.isEmpty) RdEmpty(rx.t(tab == 1 ? 'empty_saved' : 'empty_recent')) else _gridOf(list, aspect: 0.95),
            ]);
          }),
        );
      });
    });
  }

  /// Galeri: oyunun açılmış desenleri (referanstaki eser görselleri);
  /// dokununca etkin desen olur, kilitliler karartılır.
  List<Widget> _galleryPatterns(void Function(void Function()) set) {
    final a = _anchor!;
    final owned = {for (final id in a.save.collection) if (id.startsWith('theme_')) id};
    final all = [for (var i = 0; i < Palettes.themes.length; i++) 'theme_$i'];
    return [
      RdHeader(rx.t('theme'), icon: Icons.palette_rounded),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: LayoutBuilder(builder: (c, box) {
          final w = (box.maxWidth - 10) / 2;
          return Wrap(spacing: 10, runSpacing: 10, children: [
            for (final id in all)
              Semantics(
                button: owned.contains(id),
                selected: a.save.activeTheme == id,
                label: owned.contains(id) ? '${rx.t('theme')} ${Palettes.themeIndex(id) + 1}' : rx.t('locked'),
                child: GestureDetector(
                  onTap: owned.contains(id)
                      ? () {
                          a.save.activeTheme = id;
                          a.changed(saveNow: true);
                          set(() {});
                        }
                      : null,
                  child: Container(
                    width: w,
                    height: w * 0.8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: p.card.first,
                      image: _rdThemeImage(d, id),
                      border: Border.all(color: a.save.activeTheme == id ? p.button.first : Colors.white38, width: a.save.activeTheme == id ? 3 : 1.4),
                    ),
                    child: owned.contains(id)
                        ? null
                        : DecoratedBox(
                            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(14)),
                            child: const Center(child: Icon(Icons.lock_rounded, color: Colors.white70)),
                          ),
                  ),
                ),
              ),
          ]);
        }),
      ),
    ];
  }

  Widget _treePage() {
    var tab = 0;
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 2,
        body: Builder(builder: (c) {
          final secs = [for (var i = 0; i < hub.sections.length; i++) if (_sectionGames(i).isNotEmpty) i];
          final sec = secs.isEmpty ? -1 : secs[tab.clamp(0, secs.length - 1)];
          final games = sec < 0 ? hub.allGames : _sectionGames(sec);
          final points = _sums.values.where((s) => s.completed > 0).length;
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(leading: _back(c), title: d.specialTitle.of(lang)),
            if (secs.length > 1)
              RdTabs(
                labels: [for (final i in secs.take(3)) hub.localized(hub.sections[i].title, lang).split(' ').first],
                selected: tab.clamp(0, math.min(2, secs.length - 1)),
                onSelect: (i) => set(() => tab = i),
              ),
            const SizedBox(height: 8),
            for (var i = 0; i < games.length; i++) ...[
              Center(child: _treeNode(games[i])),
              if (i < games.length - 1)
                Center(child: Container(width: 4, height: 18, color: (_sums[games[i].gameId]?.completed ?? 0) > 0 ? p.button.first : p.sub.withValues(alpha: 0.4))),
            ],
            RdCard(
              child: Row(children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFC83A), size: 28),
                const SizedBox(width: 8),
                Expanded(child: Text(rx.t('tree_points'), style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w800))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(14)),
                  child: Text('$points', style: TextStyle(color: p.button.first, fontSize: 18, fontWeight: FontWeight.w900)),
                ),
              ]),
            ),
          ]);
        }),
      );
    });
  }

  Widget _treeNode(GameConfig g) {
    final open = (_sums[g.gameId]?.completed ?? 0) > 0;
    return Semantics(
      button: true,
      label: open ? _title(g) : '${_title(g)} · ${rx.t('locked')}',
      child: GestureDetector(
        onTap: () => _push((c) => _detailPage(g)),
        child: Column(children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: open ? p.button.first : p.sub.withValues(alpha: 0.5), width: 3),
              boxShadow: open ? [BoxShadow(color: p.button.first.withValues(alpha: 0.5), blurRadius: 14)] : null,
            ),
            alignment: Alignment.center,
            child: Opacity(
              opacity: open ? 1 : 0.45,
              child: ClipOval(child: _art(g, 64, radius: 32)),
            ),
          ),
          SizedBox(
            width: 140,
            child: Text(_title(g),
                textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }

  Widget _programPage() {
    return StatefulBuilder(builder: (c, set) {
      return _frame(
        nav: 0,
        body: Builder(builder: (c) {
          final today = _day(DateTime.now());
          final program = <GameConfig>[
            for (final id in hub.starters)
              if (_game(id) != null) _game(id)!,
          ];
          if (program.isEmpty) program.addAll(_featured().take(3));
          final done = program.where((g) => _sums[g.gameId]?.day == today).length;
          return ListView(key: const ValueKey('rd-special'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(leading: _back(c), title: d.specialTitle.of(lang)),
            RdCard(
              colors: p.heroBg,
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d.specialTitle.of(lang), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    Text(d.specialSub?.of(lang) ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ]),
                ),
                d.art?.special != null
                    ? RdKitImage(d.art!.special!, width: 76, height: 76, fallback: const Icon(Icons.event_available_rounded, color: Colors.white, size: 44))
                    : const Icon(Icons.event_available_rounded, color: Colors.white, size: 44),
              ]),
            ),
            for (final g in program.take(3))
              RdRow(
                art: _art(g, 48),
                title: _title(g),
                sub: _tagline(g),
                trailing: Icon(_sums[g.gameId]?.day == today ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: _sums[g.gameId]?.day == today ? p.button.first : p.cardText, size: 30),
                onTap: () async {
                  await _push((c) => _selectPage(g));
                  set(() {});
                },
              ),
            RdCard(
              child: Row(children: [
                const Icon(Icons.card_giftcard_rounded, color: Color(0xFFFF5F7A), size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(rx.t('program_hint'), style: TextStyle(color: p.cardText, fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    RdBar(done / math.max(1, math.min(3, program.length))),
                    const SizedBox(height: 4),
                    Text('$done / ${math.min(3, program.length)}', style: TextStyle(color: p.cardText.withValues(alpha: 0.8))),
                  ]),
                ),
              ]),
            ),
          ]);
        }),
      );
    });
  }

  Widget _historyPage() {
    return _frame(
      nav: 3,
      body: Builder(builder: (c) {
        final now = DateTime.now();
        final today = _day(now);
        final yest = _day(now.subtract(const Duration(days: 1)));
        final groups = <String, List<_RdLog>>{};
        for (final l in _log) {
          final k = _day(l.time) == today ? rx.t('today') : (_day(l.time) == yest ? rx.t('yesterday') : rx.t('earlier'));
          groups.putIfAbsent(k, () => []).add(l);
        }
        return ListView(key: const ValueKey('rd-history'), padding: const EdgeInsets.only(bottom: 16), children: [
          RdTopBar(
              leading: _back(c),
              title: d.menu.firstWhere((m) => m.$1 == RdMenu.history, orElse: () => (RdMenu.history, const T('Oyun Geçmişi', 'Play History'))).$2.of(lang)),
          if (_log.isEmpty) RdEmpty(rx.t('empty_history'), icon: Icons.history_rounded),
          for (final e in groups.entries) ...[
            RdHeader(e.key, icon: Icons.calendar_today_rounded),
            for (final l in e.value.take(40))
              if (_game(l.g) != null)
                RdRow(
                  art: _art(_game(l.g)!, 44),
                  title: _title(_game(l.g)!),
                  sub: '${l.time.hour.toString().padLeft(2, '0')}:${l.time.minute.toString().padLeft(2, '0')}'
                      '${l.sec > 0 ? ' · ${(l.sec ~/ 60).toString().padLeft(2, '0')}:${(l.sec % 60).toString().padLeft(2, '0')}' : ''}'
                      '${l.st > 0 ? ' · ${'★' * l.st.clamp(0, 3)}' : ''}',
                  trailing: Icon(l.w ? Icons.check_circle_rounded : Icons.play_circle_rounded,
                      color: l.w ? const Color(0xFF2FC45A) : p.cardText.withValues(alpha: 0.7), size: 28),
                  onTap: () => _push((c) => _detailPage(_game(l.g)!)),
                ),
          ],
        ]);
      }),
    );
  }

  // ---------------------------------------------------------------- Koleksiyon

  Widget _collectionTab() {
    final tabs = d.tabs;
    final i = _colTab.clamp(0, tabs.length - 1);
    final kind = tabs[i].$1;
    final body = <Widget>[];
    switch (kind) {
      case RdTab.saved:
        // Kaydedilenler; yoksa oynananlar, o da yoksa öne çıkanlar (kalple kaydedilir).
        final mine = <GameConfig>[for (final id in _favs) if (_game(id) != null) _game(id)!];
        for (final g in hub.allGames) {
          if (_sums.containsKey(g.gameId) && !mine.contains(g)) mine.add(g);
        }
        if (mine.isEmpty) {
          if (d.art?.savedList != true) body.add(RdHeader(rx.t('featured'), icon: Icons.favorite_border_rounded));
          mine.addAll(_featured().take(d.art?.savedList == true ? 5 : 6));
        }
        if (d.art?.savedList == true) {
          // Referanstaki kayıtlı liste: çizim, ad, kayıt işareti (dokununca
          // kaydeder/çıkarır), detaya ok.
          for (final g in mine) {
            final saved = _favs.contains(g.gameId);
            body.add(RdRow(
              rowKey: ValueKey('rd-saved-${g.gameId}'),
              art: _art(g, 52, radius: 10),
              title: _title(g),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: rx.t('favorites'),
                  onPressed: () async {
                    await _toggleFav(g);
                    setState(() {});
                  },
                  icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: p.button.last, size: 26),
                ),
                Icon(Icons.chevron_right_rounded, color: p.cardText),
              ]),
              onTap: () => _push((c) => _detailPage(g)),
            ));
          }
          break;
        }
        body.add(_gridOf(mine, cols: 3, aspect: 0.8, hearts: true));
        body.addAll(_recentSection(3));
        break;
      case RdTab.recent:
        body.addAll(_recentSection(20, header: false));
        break;
      case RdTab.all when d.kit != null:
        // Tasarımdaki gibi: Kayıtlı Oyunlar (kalpli kartlar) + Son Açılanlar.
        final saved = <GameConfig>[for (final id in _favs) if (_game(id) != null) _game(id)!];
        for (final g in hub.allGames) {
          if (_sums.containsKey(g.gameId) && !saved.contains(g)) saved.add(g);
        }
        body.add(RdHeader(rx.t('saved_games'), icon: Icons.star_rounded));
        if (saved.isEmpty) {
          body.add(RdEmpty(rx.t('empty_saved'), icon: Icons.favorite_border_rounded));
        } else {
          body.add(_gridOf(saved.take(6).toList(), cols: 3, aspect: 0.82, hearts: true));
        }
        body.addAll(_recentSection(3));
        break;
      case RdTab.all:
        body.addAll(_badgeRow());
        final played = [for (final g in hub.allGames) if (_sums.containsKey(g.gameId) || _favs.contains(g.gameId)) g];
        if (played.isEmpty) {
          body.add(RdEmpty(rx.t('empty_recent')));
        } else {
          body.add(_gridOf(played, cols: 3, aspect: 0.8, hearts: true));
        }
        break;
      case RdTab.achievements:
        body.addAll(_badgeRow());
        final played = [for (final g in hub.allGames) if (_sums.containsKey(g.gameId)) g];
        if (played.isEmpty) body.add(RdEmpty(rx.t('empty_recent'), icon: Icons.emoji_events_outlined));
        for (final g in played) {
          final s = _sums[g.gameId]!;
          body.add(RdRow(
            art: _art(g, 48),
            title: _title(g),
            sub: '★ ${s.stars} · ${rx.t('completed')}: ${s.completed}',
            trailing: const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFC83A)),
            onTap: () => _gameScreen(g, const AchievementsScreen()),
          ));
        }
        break;
      case RdTab.themes:
        final a = _anchor;
        if (a != null) {
          final owned = [for (final id in a.save.collection) if (id.startsWith('theme_')) id];
          body.add(RdCard(
            onTap: () => _gamePage(a, const CollectionScreen()),
            semantics: rx.core('collection'),
            child: Wrap(spacing: 10, runSpacing: 10, children: [
              for (final id in owned)
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(colors: Palettes.theme(Palettes.themeIndex(id))),
                    image: _rdThemeImage(d, id),
                    border: Border.all(color: a.save.activeTheme == id ? p.button.first : Colors.white24, width: a.save.activeTheme == id ? 3 : 1),
                  ),
                ),
            ]),
          ));
        }
        break;
      case RdTab.cards:
        // Kart yüzü / sırt görünümleri (mağazadan açılan parça paletleri).
        final a = _anchor;
        if (a != null) {
          final owned = {'skin_0', for (final id in a.save.collection) if (id.startsWith('skin_')) id}.toList();
          body.add(RdCard(
            onTap: () => _gamePage(a, const CollectionScreen()),
            semantics: rx.core('collection'),
            child: Wrap(spacing: 10, runSpacing: 10, children: [
              for (final id in owned)
                Container(
                  width: 52,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Palettes.skin(Palettes.themeIndex(id)).take(2).toList()),
                    border: Border.all(color: a.save.activeSkin == id ? p.button.first : Colors.white24, width: a.save.activeSkin == id ? 3 : 1),
                  ),
                ),
            ]),
          ));
        }
        break;
      case RdTab.sections:
        for (var s = 0; s < hub.sections.length; s++) {
          final games = _sectionGames(s);
          if (games.isEmpty) continue;
          body.add(RdRow(
            art: _art(games.first, 48),
            title: hub.localized(hub.sections[s].title, lang),
            sub: rx.t('games_n', [games.length]),
            onTap: () => setState(() {
              _tab = 1;
              final idx = _chips.indexWhere((c) => c.$2 == s);
              _chip = idx < 0 ? 0 : idx;
            }),
          ));
        }
        break;
    }
    return ListView(key: const ValueKey('rd-collection'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: Icon(Icons.layers_rounded, color: p.button.first, size: 34),
        title: rx.core('collection'),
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
      if (tabs.length > 1)
        RdTabs(labels: [for (final t in tabs) t.$2.of(lang)], selected: i, onSelect: (k) => setState(() => _colTab = k)),
      ...body,
    ]);
  }

  /// Rozet şeridi (görsel paketi): oyunda bir bölüm tamamlanınca kazanılır;
  /// kazanılmamış rozet soluk ve kilitli; dokununca oyunun detayı açılır.
  List<Widget> _badgeRow() {
    final b = d.art?.badges ?? const <String, String>{};
    final list = [for (final e in b.entries) if (_game(e.key) != null) (_game(e.key)!, e.value)];
    if (list.isEmpty) return const [];
    return [
      RdHeader(rx.core('achievements'), icon: Icons.workspace_premium_rounded),
      RdBoxRow([
        for (final (g, img) in list)
          Builder(builder: (c) {
            final won = (_sums[g.gameId]?.completed ?? 0) > 0;
            return RdCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
              radius: 16,
              semantics: '${_title(g)}: ${won ? rx.t('completed') : '-'}',
              onTap: () => _push((c) => _detailPage(g)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Stack(alignment: Alignment.bottomRight, children: [
                  Opacity(opacity: won ? 1 : 0.35, child: RdKitImage(img, width: 58, height: 58)),
                  if (!won) Icon(Icons.lock_rounded, color: p.cardText.withValues(alpha: 0.8), size: 18),
                ]),
                const SizedBox(height: 6),
                Text(_title(g),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.cardText, fontSize: 13, height: 1.1, fontWeight: FontWeight.w800)),
              ]),
            );
          }),
      ]),
    ];
  }

  List<Widget> _recentSection(int n, {bool header = true}) {
    final rec = [for (final id in _recent) if (_game(id) != null) _game(id)!];
    return [
      if (header) RdHeader(const T('Son Açılanlar', 'Recently Opened').of(lang), icon: Icons.history_rounded),
      if (rec.isEmpty) RdEmpty(rx.t('empty_recent'), icon: Icons.history_rounded),
      for (final g in rec.take(n))
        RdRow(
            art: d.art?.rowArt[g.gameId] != null
                ? ClipRRect(borderRadius: BorderRadius.circular(10), child: RdKitImage(d.art!.rowArt[g.gameId]!, width: 76, height: 44, fit: BoxFit.cover))
                : _art(g, d.kit != null ? 58 : 48, radius: d.kit != null ? 10 : null),
            title: _title(g),
            sub: d.kit != null ? null : _tagline(g),
            trailing: const RdPlayDot(),
            onTap: () => _push((c) => _detailPage(g))),
    ];
  }

  // ---------------------------------------------------------------- Profil

  String _statValue(RdStat s) {
    final a = _anchor;
    switch (s) {
      case RdStat.completed:
        return '$_totalCompleted';
      case RdStat.stars:
        return '$_totalStars';
      case RdStat.streak:
        return rx.t('streak_days', [a?.save.loginStreak ?? 0]);
      case RdStat.played:
        return '${_sums.length}';
      case RdStat.level:
        return '${a?.session.playerLevel ?? 1}';
      case RdStat.best:
        return '$_bestScore';
      case RdStat.favorites:
        return '${_favs.length}';
      case RdStat.uses:
        return '${_log.length}';
      case RdStat.days:
        return '$_activeDays';
      case RdStat.tools:
        return '${_sums.length}';
      case RdStat.achievements:
        return '${a?.save.achievements.length ?? 0}';
      case RdStat.xp:
        return '$_totalXp';
    }
  }

  (IconData, String) _statLabel(RdStat s) => switch (s) {
        RdStat.completed => (Icons.check_circle_rounded, rx.t('completed')),
        RdStat.stars => (Icons.star_rounded, rx.t('stars')),
        RdStat.streak => (Icons.local_fire_department_rounded, rx.t('daily_streak')),
        RdStat.played => (Icons.sports_esports_rounded, rx.t('games_played')),
        RdStat.level => (Icons.military_tech_rounded, rx.core('player_level')),
        RdStat.best => (Icons.emoji_events_rounded, rx.t('best_score')),
        RdStat.favorites => (Icons.favorite_rounded, rx.t('favorites')),
        RdStat.uses => (Icons.bar_chart_rounded, rx.t('uses')),
        RdStat.days => (Icons.calendar_month_rounded, rx.t('active_days')),
        RdStat.tools => (Icons.apps_rounded, rx.t('games_played')),
        RdStat.achievements => (Icons.workspace_premium_rounded, rx.core('achievements')),
        RdStat.xp => (Icons.auto_awesome_rounded, rx.t('xp')),
      };

  IconData _menuIcon(RdMenu m) => switch (m) {
        RdMenu.achievements => Icons.emoji_events_rounded,
        RdMenu.stats => Icons.bar_chart_rounded,
        RdMenu.history => Icons.history_rounded,
        RdMenu.settings => Icons.settings_rounded,
        RdMenu.theme => Icons.palette_rounded,
        RdMenu.notifications => Icons.notifications_rounded,
        RdMenu.sound => Icons.volume_up_rounded,
        RdMenu.about => Icons.info_outline_rounded,
        RdMenu.help => Icons.help_outline_rounded,
        RdMenu.privacy => Icons.shield_outlined,
        RdMenu.favorites => Icons.bookmark_rounded,
        RdMenu.collection => Icons.layers_rounded,
        RdMenu.goals => Icons.track_changes_rounded,
        RdMenu.missions => Icons.flag_rounded,
      };

  /// Profil satırındaki anahtar (referanstaki gibi; [RdKit.sizes]
  /// 'switches'): Bildirimler = günlük hatırlatma bildirimi, Ses = ses
  /// efektleri. Gerçek tercihleri değiştirir; oyun durumu yoksa anahtar yok.
  Widget? _menuSwitch(RdMenu m) {
    if ((d.kit ?? d.art)?.sizes['switches'] == null) return null;
    if (m != RdMenu.notifications && m != RdMenu.sound) return null;
    final a = _anchor;
    if (a == null) return null;
    final on = m == RdMenu.sound ? a.save.sound : a.save.reminders;
    return Switch(
      value: on,
      activeThumbColor: p.onButton,
      activeTrackColor: p.button.first,
      onChanged: (_) => _toggleMenu(m),
    );
  }

  Future<void> _toggleMenu(RdMenu m) async {
    final a = _anchor;
    if (a == null) return;
    if (m == RdMenu.sound) {
      final v = !a.save.sound;
      // Ses merkez genelidir: yüklü tüm oyunlara uygulanır (ortak ses servisi).
      for (final st in {a, ...widget.services.loadedStates}) {
        st.updateSettings((x) => x.sound = v);
      }
    } else {
      final v = !a.save.reminders;
      final ok = await Reminders.set(v, title: a.t('reminder_title'), body: a.t('reminder_body'));
      for (final st in {a, ...widget.services.loadedStates}) {
        st.updateSettings((x) => x.reminders = v && ok);
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _menu(RdMenu m) async {
    switch (m) {
      case RdMenu.achievements:
        await _withAnchor((a) => _gamePage(a, const AchievementsScreen()));
        break;
      case RdMenu.stats:
        await _withAnchor((a) => _gamePage(a, const ProfileScreen()));
        break;
      case RdMenu.history:
        await _push((c) => _historyPage());
        break;
      case RdMenu.settings:
      case RdMenu.notifications:
      case RdMenu.sound:
      case RdMenu.privacy:
        await _openSettings();
        break;
      case RdMenu.theme:
        await _withAnchor((a) => _gamePage(a, const CollectionScreen()));
        break;
      case RdMenu.about:
        showAboutDialog(
          context: context,
          applicationName: hub.localized(hub.title, lang),
          applicationIcon: _scoped(const RdHubBadge(size: 48)),
          children: [Text(hub.localized(hub.tagline, lang))],
        );
        break;
      case RdMenu.help:
        await _withAnchor((a) => showTutorial(context, a));
        break;
      case RdMenu.favorites:
      case RdMenu.collection:
        setState(() {
          _tab = 2;
          _colTab = math.max(0, d.tabs.indexWhere((t) => t.$1 == RdTab.saved));
        });
        break;
      case RdMenu.goals:
      case RdMenu.missions:
        await _push((c) => _missionsPage());
        break;
    }
  }

  Future<void> _editName() async {
    final v = await rdAskText(context,
        design: d, lang: lang, title: rx.t('edit_name'), initial: _name, ok: rx.core('ok'), cancel: rx.core('cancel'));
    if (v == null) return;
    _name = v;
    await _b.write('rd.name', v);
    if (mounted) setState(() {});
  }

  /// Zengin paketli profil başı: büyük altın amblem, ad, ilerleme kartı ve
  /// oyun geçmişi (son açılan oyunlar).
  List<Widget> _kitProfileHead(RdKit k, double prog, AppState? a) {
    final rec = [for (final id in _recent) if (_game(id) != null) _game(id)!];
    // Oyuncu seviyesi içindeki ilerleme (XP).
    var lvProg = prog;
    if (a != null) {
      final xp = a.save.totalXp;
      final lv = PlayerProgression.levelForXp(xp);
      final base = PlayerProgression.totalXpFor(lv);
      final need = PlayerProgression.xpForNext(lv);
      if (need > 0) lvProg = ((xp - base) / need).clamp(0.0, 1.0);
    }
    return [
      RdCard(
        colors: p.heroBg,
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Column(children: [
          Row(children: [
            Container(
              width: 92,
              height: 92,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [Color(0xFF1E7A3E), Color(0xFF0A3A1C)]),
                border: Border.all(color: const Color(0xFFFFD86A), width: 4),
                boxShadow: [BoxShadow(color: const Color(0xFFFFC83A).withValues(alpha: 0.5), blurRadius: 16)],
              ),
              child: RdKitIcon(k.icon('spade'), Icons.style_rounded, size: 60),
            ),
            const SizedBox(width: 14),
            Expanded(child: RdDisplayText(_playerName, size: 28, maxLines: 1)),
            IconButton(tooltip: rx.t('edit_name'), onPressed: _editName, icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 22)),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.black.withValues(alpha: 0.18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(children: [
              Row(children: [
                Expanded(child: Text(rx.t('progress'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
                Text(a == null ? '%${(prog * 100).round()}' : rx.t('player_level', [a.session.playerLevel]),
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              RdBar(lvProg, color: const Color(0xFF3BE07A), height: 14),
            ]),
          ),
        ]),
      ),
      RdHeader(const T('Oyun Geçmişi', 'Play History').of(lang), icon: Icons.history_rounded),
      if (rec.isEmpty)
        RdEmpty(rx.t('empty_recent'), icon: Icons.history_rounded)
      else
        RdCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Column(children: [
            for (var i = 0; i < math.min(3, rec.length); i++) ...[
              if (i > 0) Divider(height: 1, color: Colors.white.withValues(alpha: 0.1)),
              ListTile(
                dense: true,
                leading: k.icon('g:${rec[i].gameId}') != null
                    ? RdKitIcon(k.icon('g:${rec[i].gameId}'), Icons.style_rounded, size: 34)
                    : _art(rec[i], 34, radius: 8),
                title: Text(_title(rec[i]), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white),
                onTap: () => _push((c) => _detailPage(rec[i])),
              ),
            ],
          ]),
        ),
      const SizedBox(height: 4),
    ];
  }

  /// Profilin "Diğer" bölümü (tasarımda olmayan ama uygulamada olan
  /// özellikler). Zengin paketli merkezde profilin dişli düğmesiyle açılır.
  List<Widget> _profileExtras() => [
      if (d.kit != null)
        RdBoxRow([
          for (final s in d.stats) RdBoxTile(icon: _statLabel(s).$1, label: _statLabel(s).$2, value: _statValue(s)),
        ]),
      // Tasarımda yer almayan ama uygulamada olan özellikler: aynı dille burada.
      if (d.kit != null) StatefulBuilder(builder: (c, set) => _giftCard(set)),
      if (_dailyGames.isNotEmpty)
        RdRow(art: Icon(Icons.public_rounded, color: p.button.first), title: playTx('gd_title', lang), onTap: _openGlobalDaily),
      if (hub.allGames.isNotEmpty && d.special != RdSpecial.tournament)
        RdRow(art: Icon(Icons.emoji_events_rounded, color: p.button.first), title: playTx('tn_title', lang), onTap: _openTournament),
      if (d.special != RdSpecial.missions)
        RdRow(art: Icon(Icons.flag_rounded, color: p.button.first), title: rx.core('daily_missions'), onTap: () => _push((c) => _missionsPage())),
      RdRow(art: Icon(d.specialIcon, color: p.button.first), title: d.specialTitle.of(lang), onTap: () => _push((c) => _specialPage())),
      if (Online.instance.available && !kids)
        RdRow(art: Icon(Icons.leaderboard_rounded, color: p.button.first), title: rx.core('leaderboards'), onTap: _openLeaderboard),
      if (tvRemoteAvailable(hub.hubId, tv: TvMode.isTv, platform: defaultTargetPlatform))
        RdRow(
          rowKey: const ValueKey('drawer-tv-remote'),
          art: Icon(TvMode.isTv ? Icons.phonelink_rounded : Icons.settings_remote_rounded, color: p.button.first),
          title: tvTx(lang, TvMode.isTv ? 'Use phone as remote' : 'TV remote'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => TvMode.isTv ? TvRemoteHostScreen(lang: lang, name: hub.localized(hub.title, lang)) : TvRemotePadScreen(lang: lang),
          )),
        ),
      if (kids)
        RdRow(
          rowKey: const ValueKey('drawer-parent-dashboard'),
          art: Icon(Icons.family_restroom_rounded, color: p.button.first),
          title: ktTx('kt_title', lang),
          onTap: () async {
            if (!await parentalGateFor(context, lang) || !mounted) return;
            await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ParentDashboard(lang: lang, gameTitle: _gameTitle(hub, lang))));
          },
        ),
      if (_tourneys)
        RdRow(
          rowKey: const ValueKey('rd-tourney-row'),
          art: Icon(Icons.emoji_events_rounded, color: p.button.first),
          title: tnx(lang, 'Prize Tournaments'),
          sub: tnx(lang, 'Free entry'),
          onTap: _openTourneys,
        ),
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
          onTap: _openMoreApps,
        ),
      ];

  Future<void> _openExtras() => _push((c) => _frame(
        body: Builder(
          builder: (c) => ListView(key: const ValueKey('rd-more'), padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(leading: _back(c), title: rx.t('more')),
            ..._profileExtras(),
          ]),
        ),
      ));

  Widget _profileTab() {
    final center = d.art?.profileCenter ?? false;
    final total = hub.allGames.length;
    final prog = total == 0 ? 0.0 : _sums.length / total;
    final a = _anchor;
    return ListView(key: const ValueKey('rd-profile'), padding: const EdgeInsets.only(bottom: 16), children: [
      RdTopBar(
        leading: Icon(Icons.person_rounded, color: p.button.first, size: 34),
        title: rx.core('profile'),
        actions: [RdIconBtn(Icons.settings_rounded, tooltip: d.kit != null ? rx.t('more') : rx.core('settings'), onTap: d.kit != null ? _openExtras : _openSettings)],
      ),
      if (d.kit != null) ..._kitProfileHead(d.kit!, prog, a) else RdCard(
        colors: p.heroBg,
        padding: const EdgeInsets.all(14),
        child: Flex(
            direction: center ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: center ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
            children: [
          Center(
            child: d.art?.avatar != null && _avatarFrame == null
                ? RdKitImage(d.art!.avatar!, width: center ? 120 : 80, height: center ? 120 : 80, fallback: RdAvatar(_playerName, size: 72))
                : RdAvatar(_playerName, size: center ? 104 : 72, frame: _avatarFrame),
          ),
          SizedBox(width: center ? 0 : 14, height: center ? 8 : 0),
          Flexible(
            flex: center ? 0 : 1,
            fit: center ? FlexFit.loose : FlexFit.tight,
            child: Column(crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
                Flexible(
                  child: Text(_playerName,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                ),
                IconButton(tooltip: rx.t('edit_name'), onPressed: _editName, icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 20)),
              ]),
              Text(d.profileTag?.of(lang) ?? hub.localized(hub.title, lang),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                Flexible(
                  child: Text(rx.t('progress'),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 6),
                const Spacer(),
                Flexible(
                  child: Text(a == null ? '%${(prog * 100).round()}' : rx.t('player_level', [a.session.playerLevel]),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ]),
              const SizedBox(height: 4),
              SizedBox(width: double.infinity, child: RdBar(prog, color: const Color(0xFF3BE07A))),
            ]),
          ),
        ]),
      ),
      if (d.kit == null)
        RdBoxRow([
          for (final s in d.stats) RdBoxTile(icon: _statLabel(s).$1, label: _statLabel(s).$2, value: _statValue(s)),
        ]),
      if (d.kids) ...[
        RdHeader(rx.t('progress'), icon: Icons.workspace_premium_rounded),
        for (var i = 0; i < hub.sections.length; i++)
          if (_sectionGames(i).isNotEmpty)
            RdCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(children: [
                SizedBox(
                  width: 120,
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
      ],
      if (d.kit != null)
        RdCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Column(children: [
            for (var i = 0; i < d.menu.length; i++) ...[
              if (i > 0) Divider(height: 1, color: Colors.white.withValues(alpha: 0.1)),
              ListTile(
                key: ValueKey('rd-menu-${d.menu[i].$1.name}'),
                leading: Icon(_menuIcon(d.menu[i].$1),
                    color: const [Colors.white, Color(0xFFFFD9A0), Color(0xFFFFC83A)][i % 3], size: 30),
                title: Text(d.menu[i].$2.of(lang), style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white),
                onTap: () => _menu(d.menu[i].$1),
              ),
            ],
          ]),
        )
      else
      for (final m in d.menu)
        RdRow(
          rowKey: ValueKey('rd-menu-${m.$1.name}'),
          art: RdKitIcon(d.art?.icon('m:${m.$1.name}'), _menuIcon(m.$1), size: 30, color: p.button.first),
          title: m.$2.of(lang),
          trailing: _menuSwitch(m.$1),
          onTap: _menuSwitch(m.$1) != null ? () => _toggleMenu(m.$1) : () => _menu(m.$1),
        ),
      // Referanstaki profil satırları: Ayarlar, Mağaza, Gizlilik, Menü.
      ..._flowProfileRows(),
      if (d.kit == null) ..._profileExtras(),
    ]);
  }
}

/// Seçim ekranı (oyunun gerçek modları, zorluğu, ev kuralları ve temaları).
class _RdSelect extends StatefulWidget {
  final _RdGameShellState shell;
  final GameConfig game;
  final AppState app;
  final bool forcePlayers;
  const _RdSelect({required this.shell, required this.game, required this.app, this.forcePlayers = false});

  @override
  State<_RdSelect> createState() => _RdSelectState();
}

class _RdSelectState extends State<_RdSelect> {
  _RdGameShellState get s => widget.shell;
  AppState get a => widget.app;
  RdDesign get d => s.d;
  RdPalette get p => d.p;
  String get lang => s.lang;
  RdTx get rx => s.rx;

  late int _diff = s._currentDifficulty(a);
  late GameModeId _mode = _modes.first;
  late int _level = a.save.currentLevel;
  late int _page = (a.save.currentLevel - 1) ~/ _perPage;
  late GameConfig _pick = widget.game;
  int _chip = 0;
  bool _hardTab = false;
  late int _players = math.max(2, math.min(4, a.config.rules.localPlayers));
  int _opp = 1;

  int get _perPage => d.select == RdSelect.map ? 10 : 15;

  /// Kart çekme sayısı seçimi (yalnız Klondike: 1 ya da 3 kart).
  bool get _drawGame => d.kit != null && widget.game.gameId == 'oyun-klondike-solitaire';
  late int _draw = a.save.stat('rd_draw') == 3 ? 3 : 1;

  /// Zengin paketli zorluk seçimi: tasarımdaki dört satır ve kart çekme.
  List<Widget> _kitDifficulty(RdKit k) {
    final rows = <(int, String, String, String)>[
      (1, rx.t('standard'), _drawGame ? rx.t('classic_n', [s._title(widget.game)]) : rx.t('standard_d'), 'crown'),
      (0, rx.t('easy'), rx.t('easy_d'), 'leaf'),
      (5, rx.t('medium'), rx.t('medium_d'), 'bars'),
      (2, rx.t('hard'), rx.t('hard_d'), 'bolt'),
    ];
    Widget row(Key key, String? icon, IconData fb, String title, String? sub, bool on, VoidCallback tap) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
          child: Semantics(
            button: true,
            selected: on,
            label: sub == null ? title : '$title, $sub',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: key,
                borderRadius: BorderRadius.circular(18),
                onTap: tap,
                child: Ink(
                  padding: const EdgeInsets.fromLTRB(14, 15, 14, 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.card.first, p.card.last]),
                    border: Border.all(color: on ? const Color(0xFFFFD233) : Colors.white.withValues(alpha: 0.14), width: on ? 2.4 : 1.2),
                    boxShadow: on ? [BoxShadow(color: const Color(0xFFFFC83A).withValues(alpha: 0.45), blurRadius: 14)] : null,
                  ),
                  child: Row(children: [
                    RdKitIcon(icon, fb, size: 44),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w700)),
                        if (sub != null) Text(sub, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
                      ]),
                    ),
                    RdRadio(on),
                  ]),
                ),
              ),
            ),
          ),
        );
    return [
      for (final r in rows)
        row(ValueKey('rd-diff-${r.$1}'), k.icon(r.$4), Icons.star_rounded, r.$2, r.$3, _diff == r.$1, () => setState(() => _diff = r.$1)),
      if (_drawGame) ...[
        const SizedBox(height: 12),
        for (final n in const [1, 3])
          row(ValueKey('rd-draw-$n'), k.icon(n == 1 ? 'cards1' : 'cards3'), Icons.style_rounded, rx.t('draw_n', [n]), null, _draw == n,
              () => setState(() => _draw = n)),
      ],
    ];
  }

  List<GameModeId> get _modes {
    final m = a.config.rules.modes;
    final out = <GameModeId>[
      for (final x in const [GameModeId.campaign, GameModeId.endless, GameModeId.timeAttack, GameModeId.zen, GameModeId.practice, GameModeId.daily])
        if (x == GameModeId.campaign || m.contains(x)) x,
    ];
    return out;
  }

  RdSelect get _kind {
    if (widget.forcePlayers && a.config.rules.localPlayers >= 2) return RdSelect.players;
    final k = d.select;
    if (k == RdSelect.players && a.config.rules.localPlayers < 2) return RdSelect.difficulty;
    if (k == RdSelect.categories) return RdSelect.difficulty;
    return k;
  }

  void _go() {
    switch (_kind) {
      case RdSelect.levels:
      case RdSelect.map:
        final lv = _level;
        final hard = _hardTab;
        s._applyDifficulty(a, _diff);
        unawaited(s._play(context, _RdPlan(widget.game, (st) {
          final sp = st.session.campaignSpec(lv);
          return hard ? sp.copyWith(difficulty: math.min(10, sp.difficulty + 2)) : sp;
        })));
        break;
      case RdSelect.opponent:
        switch (_opp) {
          case 0:
          case 3:
            unawaited(s._openMode(widget.game, GameModeId.online));
            break;
          case 2:
            final n = _players;
            unawaited(s._play(context, _RdPlan(widget.game, (st) => st.session.planner.run(GameModeId.versus, st.save.stat('run_versus') + 1, difficulty: 4), players: n)));
            break;
          default:
            s._applyDifficulty(a, _diff);
            final diff = _diff;
            unawaited(s._play(context, _RdPlan(widget.game, (st) => s._modeSpec(st, GameModeId.campaign, diff))));
        }
        break;
      case RdSelect.players:
        final n = _players;
        unawaited(s._play(context, _RdPlan(widget.game, (st) => st.session.planner.run(GameModeId.versus, st.save.stat('run_versus') + 1, difficulty: 4), players: n)));
        break;
      case RdSelect.gameList:
      case RdSelect.sectionGrid:
      case RdSelect.learning:
        s._applyDifficulty(a, _diff);
        final diff = _diff;
        unawaited(s._play(context, _RdPlan(_pick, (st) => s._modeSpec(st, GameModeId.campaign, diff))));
        break;
      case RdSelect.themes:
      case RdSelect.difficulty:
      case RdSelect.categories:
        s._applyDifficulty(a, _diff);
        final m = _mode;
        final diff = _diff;
        final draw = _drawGame ? _draw : 0;
        if (draw > 0) {
          a.save.stats['rd_draw'] = draw;
          a.changed(saveNow: true);
        }
        unawaited(s._play(context, _RdPlan(widget.game, (st) {
          final sp = s._modeSpec(st, m, diff);
          // Klondike: 3 kart çekme oyunun zorluk 7+ kuralıdır (kart-motoru).
          if (draw == 3) return sp.copyWith(difficulty: math.max(7, sp.difficulty));
          if (draw == 1) return sp.copyWith(difficulty: math.min(6, sp.difficulty));
          return sp;
        })));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    final body = <Widget>[];
    switch (kind) {
      case RdSelect.levels:
        body.addAll(_levels(false));
        break;
      case RdSelect.map:
        body.addAll(_levels(true));
        break;
      case RdSelect.difficulty:
      case RdSelect.categories:
        body.addAll(d.kit != null ? _kitDifficulty(d.kit!) : _difficulty());
        break;
      case RdSelect.opponent:
        body.addAll(_opponent());
        break;
      case RdSelect.players:
        body.addAll(_playersBody());
        break;
      case RdSelect.gameList:
        body.addAll(_gameList(false));
        break;
      case RdSelect.sectionGrid:
        body.addAll(_gameList(true));
        break;
      case RdSelect.learning:
        body.addAll(_learning());
        break;
      case RdSelect.themes:
        body.addAll(_themes());
        break;
    }
    return s._frame(
      body: Builder(builder: (c) {
        final kit = d.kit;
        return Column(children: [
          if (kit != null && kind == RdSelect.difficulty) ...[
            Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: s._back(c))),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(children: [
                Container(
                  width: 62,
                  height: 62,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0E4A25),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.5),
                  ),
                  child: RdKitIcon(kit.icon('spade'), Icons.style_rounded, size: 40),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    RdDisplayText(d.selectTitle.of(lang), size: 30, maxLines: 1),
                    Text(rx.t('mode_for', [s._title(widget.game)]),
                        maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                  ]),
                ),
              ]),
            ),
          ] else
          RdTopBar(
            leading: s._back(c),
            title: kind == d.select ? d.selectTitle.of(lang) : (kind == RdSelect.players ? rx.t('players') : rx.t('mode')),
            subtitle: kind == d.select ? d.selectSub?.of(lang) : s._title(widget.game),
          ),
          Expanded(child: ListView(key: const ValueKey('rd-select'), padding: const EdgeInsets.only(bottom: 8), children: body)),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12 + MediaQuery.paddingOf(c).bottom),
            child: RdButton(
              kind == d.select ? d.selectGo.of(lang) : d.play.of(lang),
              icon: kind == RdSelect.themes || kind == RdSelect.sectionGrid ? Icons.check_rounded : Icons.play_arrow_rounded,
              buttonKey: const ValueKey('rd-select-go'),
              onTap: s._opening != null ? null : _go,
            ),
          ),
        ]);
      }),
    );
  }

  // ---- bölümler (ızgara ya da harita)
  List<Widget> _levels(bool map) {
    final cur = a.save.currentLevel;
    final start = _page * _perPage + 1;
    final levels = [for (var i = start; i < start + _perPage; i++) i];
    Widget cell(int lv) {
      final open = lv <= cur;
      final st = a.save.starsFor(lv);
      final sel = lv == _level;
      return Semantics(
        button: open,
        selected: sel,
        label: open ? rx.t('level_n', [lv]) : '${rx.t('level_n', [lv])} · ${rx.t('locked')}',
        child: GestureDetector(
          onTap: open ? () => setState(() => _level = lv) : null,
          child: Container(
            decoration: BoxDecoration(
              shape: map ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: map ? null : BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: open ? (sel ? p.button : p.card) : [Colors.black26, Colors.black38],
              ),
              border: Border.all(color: sel ? Colors.white : p.border.withValues(alpha: 0.6), width: sel ? 2.5 : 1),
            ),
            alignment: Alignment.center,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('$lv', style: TextStyle(color: sel ? p.onButton : (open ? p.cardText : Colors.white70), fontSize: 18, fontWeight: FontWeight.w900)),
              if (!open)
                const Icon(Icons.lock_rounded, color: Colors.white70, size: 16)
              else if (st > 0)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var k = 0; k < 3; k++) Icon(Icons.star_rounded, size: 11, color: k < st ? const Color(0xFFFFC83A) : Colors.white24),
                ]),
            ]),
          ),
        ),
      );
    }

    return [
      if (!map)
        Center(
            child: (d.kit ?? d.art)?.selectArt != null
                ? RdKitImage((d.kit ?? d.art)!.selectArt!,
                    width: (d.kit ?? d.art)!.sizes['select'] != null ? MediaQuery.sizeOf(context).width - 24 : 220,
                    height: (d.kit ?? d.art)!.sizes['select'] ?? 150,
                    fallback: RdTrophy(size: 110))
                : RdTrophy(size: 110)),
      if (!map) RdSegmented(labels: [rx.t('levels'), rx.t('hard_mode')], selected: _hardTab ? 1 : 0, onSelect: (i) => setState(() => _hardTab = i == 1)),
      if (map)
        Container(
          margin: (d.kit ?? d.art)?.selectArt != null ? const EdgeInsets.symmetric(horizontal: 12) : EdgeInsets.zero,
          decoration: (d.kit ?? d.art)?.selectArt != null
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(image: AssetImage((d.kit ?? d.art)!.selectArt!), fit: BoxFit.cover, onError: (_, __) {}),
                )
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
          child: Column(children: [
            for (var r = levels.length - 1; r >= 0; r--)
              Align(
                alignment: Alignment(math.sin(r * 1.1) * 0.75, 0),
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: SizedBox(width: 62, height: 62, child: cell(levels[r]))),
              ),
          ]),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: GridView.count(
            crossAxisCount: 5,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.9,
            children: [for (final lv in levels) cell(lv)],
          ),
        ),
      if ((d.kit ?? d.art)?.sizes['levelDots'] != null)
        // Referanstaki gibi: oklar kenarlarda, ortada sayfa noktaları (en az
        // dört sayfa; açılan bölüm ilerledikçe sayfa eklenir).
        Builder(builder: (c) {
          final pages = math.max(4, (cur - 1) ~/ _perPage + 1);
          return Semantics(
            label: rx.t('level_n', ['$start–${start + _perPage - 1}']),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Row(children: [
                RdIconBtn(Icons.chevron_left_rounded,
                    tooltip: MaterialLocalizations.of(context).previousPageTooltip, onTap: _page > 0 ? () => setState(() => _page--) : null),
                Expanded(child: RdDots(math.min(pages, 8), math.min(_page, 7))),
                RdIconBtn(Icons.chevron_right_rounded,
                    tooltip: MaterialLocalizations.of(context).nextPageTooltip, onTap: _page < pages - 1 ? () => setState(() => _page++) : null),
              ]),
            ),
          );
        })
      else
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        RdIconBtn(Icons.chevron_left_rounded, tooltip: MaterialLocalizations.of(context).previousPageTooltip, onTap: _page > 0 ? () => setState(() => _page--) : null),
        const SizedBox(width: 16),
        Text(rx.t('level_n', ['$start–${start + _perPage - 1}']), style: TextStyle(color: p.text, fontWeight: FontWeight.w800)),
        const SizedBox(width: 16),
        RdIconBtn(Icons.chevron_right_rounded, tooltip: MaterialLocalizations.of(context).nextPageTooltip, onTap: () => setState(() => _page++)),
      ]),
    ];
  }

  // ---- zorluk + mod + ev kuralları + tema
  List<Widget> _difficulty() {
    final labels = d.hubId == 'merkez-bulmaca-oyunlari'
        ? [rx.t('easy'), rx.t('medium'), rx.t('hard'), rx.t('expert'), rx.t('master')]
        : [rx.t('easy'), rx.t('standard'), rx.t('hard')];
    final subs = d.hubId == 'merkez-bulmaca-oyunlari' ? null : [rx.t('easy_d'), rx.t('standard_d'), rx.t('hard_d')];
    final opts = a.config.ruleOptions;
    final rules = HouseRules.read(a.save, a.config.gameId, opts);
    final owned = [for (final id in a.save.collection) if (id.startsWith('theme_')) id];
    final kit = d.kit;
    // Zengin paket: tasarımdaki sıra ve parlak simgeler (Standart taç, Kolay
    // yaprak, Zor şimşek). Zorluk seçenekleri oyunun gerçek ayarlarıdır.
    final order = kit != null && labels.length == 3 ? const [1, 0, 2] : [for (var i = 0; i < labels.length; i++) i];
    const kitIcons = ['leaf', 'crown', 'bolt'];
    return [
      for (final i in order)
        RdRow(
          rowKey: ValueKey('rd-diff-$i'),
          selected: _diff == i,
          art: kit != null && labels.length == 3
              ? RdKitIcon(kit.icon(kitIcons[i]), Icons.star_rounded, size: 40)
              : Row(mainAxisSize: MainAxisSize.min, children: [
            for (var k = 0; k < 3; k++)
              Container(
                width: 6,
                height: 8.0 + k * 6,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: k <= (i * 3 ~/ labels.length) ? [const Color(0xFF2FC45A), const Color(0xFF2F8CF0), const Color(0xFF8A4CF0), const Color(0xFFFF4F9A), const Color(0xFFE0533D)][i] : Colors.grey.withValues(alpha: 0.4),
                ),
              ),
          ]),
          title: labels[i],
          sub: subs?[i],
          trailing: RdRadio(_diff == i),
          onTap: () => setState(() => _diff = i),
        ),
      if (_modes.length > 1) ...[
        RdHeader(rx.t('mode'), icon: Icons.sports_esports_rounded),
        RdChips(
          labels: [for (final m in _modes) rx.core('mode_${m.name}')],
          selected: _modes.indexOf(_mode),
          onSelect: (i) => setState(() => _mode = _modes[i]),
        ),
      ],
      if (opts.isNotEmpty) RdHeader(rx.t('options'), icon: Icons.tune_rounded),
      for (final o in opts)
        if (o.isToggle)
          RdCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(xpTx(o.label, lang), style: TextStyle(color: p.cardText, fontWeight: FontWeight.w700)),
              value: rules[o.id] == true,
              activeThumbColor: p.button.first,
              onChanged: (v) {
                HouseRules.write(a.save, a.config.gameId, o.id, v);
                a.changed(saveNow: true);
                setState(() {});
              },
            ),
          )
        else
          RdCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(xpTx(o.label, lang), style: TextStyle(color: p.cardText, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 6, children: [
                for (final ch in o.choices)
                  ChoiceChip(
                    label: Text(ch is String ? xpTx('hr_v_$ch', lang) : '$ch'),
                    selected: rules[o.id] == ch,
                    onSelected: (_) {
                      HouseRules.write(a.save, a.config.gameId, o.id, ch);
                      a.changed(saveNow: true);
                      setState(() {});
                    },
                  ),
              ]),
            ]),
          ),
      if (owned.length > 1) ...[
        RdHeader(rx.t('theme'), icon: Icons.palette_rounded),
        _swatches(owned),
      ],
    ];
  }

  Widget _swatches(List<String> ids, {double size = 44}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Wrap(spacing: 10, runSpacing: 10, children: [
        for (final id in ids)
          Semantics(
            button: true,
            selected: a.save.activeTheme == id,
            label: '${rx.t('theme')} ${Palettes.themeIndex(id) + 1}',
            child: GestureDetector(
              onTap: () {
                a.save.activeTheme = id;
                a.changed(saveNow: true);
                setState(() {});
              },
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.28),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Palettes.theme(Palettes.themeIndex(id))),
                  image: _rdThemeImage(d, id),
                  border: Border.all(color: a.save.activeTheme == id ? p.button.first : Colors.white30, width: a.save.activeTheme == id ? 3 : 1),
                ),
                child: a.save.activeTheme == id ? const Icon(Icons.check_rounded, color: Colors.white) : null,
              ),
            ),
          ),
      ]),
    );
  }

  // ---- rakip
  List<Widget> _opponent() {
    final rules = a.config.rules;
    final online = !s.kids && Online.instance.available && (rules.onlineSeatChoices.isNotEmpty || rules.localPlayers >= 2 || rules.modes.contains(GameModeId.online));
    final local = rules.localPlayers >= 2;
    final rows = <(int, IconData, String, String)>[
      if (online) (0, Icons.public_rounded, rx.t('opp_online'), rx.t('opp_online_d')),
      (1, Icons.memory_rounded, rx.t('opp_ai'), rx.t('opp_ai_d')),
      if (local) (2, Icons.people_alt_rounded, rx.t('opp_local'), rx.t('opp_local_d')),
      if (online) (3, Icons.link_rounded, rx.t('opp_invite'), rx.t('opp_invite_d')),
    ];
    if (!rows.any((r) => r.$1 == _opp)) _opp = 1;
    return [
      for (final r in rows)
        RdRow(
          rowKey: ValueKey('rd-opp-${r.$1}'),
          selected: _opp == r.$1,
          art: Icon(r.$2, color: p.button.first, size: 30),
          title: r.$3,
          sub: r.$4,
          trailing: RdRadio(_opp == r.$1),
          onTap: () => setState(() => _opp = r.$1),
        ),
      if (_opp == 1) ...[
        RdHeader(rx.t('difficulty_level')),
        RdSegmented(labels: [rx.t('easy'), rx.t('medium'), rx.t('hard')], selected: _diff.clamp(0, 2), onSelect: (i) => setState(() => _diff = i)),
      ],
      if (_opp == 2) ..._playersStepper(),
    ];
  }

  // ---- oyuncular / takımlar
  List<Widget> _playersStepper() {
    final max = math.max(2, a.config.rules.localPlayers);
    return [
      RdCard(
        child: Row(children: [
          Expanded(child: Text(rx.t('players'), style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w800))),
          RdIconBtn(Icons.remove_rounded, tooltip: '-', onTap: _players > 2 ? () => setState(() => _players--) : null),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('$_players', style: TextStyle(color: p.cardText, fontSize: 20, fontWeight: FontWeight.w900))),
          RdIconBtn(Icons.add_rounded, tooltip: '+', onTap: _players < max ? () => setState(() => _players++) : null),
        ]),
      ),
    ];
  }

  List<Widget> _playersBody() {
    final max = math.max(2, a.config.rules.localPlayers);
    const colors = [Color(0xFFFF4F5E), Color(0xFFFFA43A), Color(0xFF3BC4FF), Color(0xFF3BE07A), Color(0xFFB45CFF), Color(0xFFFFD23A), Color(0xFFFF7AD9), Color(0xFF2FE0C0)];
    return [
      for (var i = 0; i < _players; i++)
        RdCard(
          child: Row(children: [
            Container(width: 22, height: 22, decoration: BoxDecoration(shape: BoxShape.circle, color: colors[i % colors.length])),
            const SizedBox(width: 10),
            Expanded(child: Text(rx.t('team_n', [i + 1]), style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w900))),
            if (_players > 2 && i == _players - 1)
              RdIconBtn(Icons.remove_rounded, tooltip: '-', fill: const Color(0xFFE0334A), color: Colors.white, onTap: () => setState(() => _players--)),
          ]),
        ),
      if (_players < max)
        RdCard(
          onTap: () => setState(() => _players++),
          semantics: rx.t('add_team'),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_rounded, color: p.cardText),
            const SizedBox(width: 6),
            Text(rx.t('add_team'), style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w800)),
          ]),
        ),
      RdRow(
        art: Icon(Icons.settings_rounded, color: p.button.first),
        title: rx.t('options'),
        onTap: () => s._gamePage(a, const SettingsScreen()),
      ),
    ];
  }

  // ---- oyun listesi / kategori ızgarası
  List<Widget> _gameList(bool grid) {
    final chips = s._chips;
    final sec = _chip == 0 ? s._sectionOf(widget.game) : chips[_chip.clamp(0, chips.length - 1)].$2;
    final list = sec < 0 ? s.hub.allGames : s._sectionGames(sec);
    return [
      RdChips(labels: [for (final c in chips) c.$1], selected: _chip.clamp(0, chips.length - 1), onSelect: (i) => setState(() => _chip = i)),
      if (grid)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: LayoutBuilder(builder: (c, box) {
            final w = (box.maxWidth - 20) / 3;
            return Wrap(spacing: 10, runSpacing: 10, children: [
              for (final g in list)
                SizedBox(
                  width: w,
                  height: w * 1.15 + 16 * (MediaQuery.textScalerOf(c).scale(1) - 1).clamp(0.0, 1.5),
                  child: Stack(children: [
                    Positioned.fill(
                      child: RdTile(art: (sz) => s._art(g, sz), title: s._title(g), onTap: () => setState(() => _pick = g)),
                    ),
                    Positioned(right: 4, top: 4, child: IgnorePointer(child: RdRadio(_pick.gameId == g.gameId))),
                  ]),
                ),
            ]);
          }),
        )
      else
        for (final g in list)
          RdRow(
            selected: _pick.gameId == g.gameId,
            art: d.art?.rowArt[g.gameId] != null
                ? ClipRRect(borderRadius: BorderRadius.circular(10), child: RdKitImage(d.art!.rowArt[g.gameId]!, width: 80, height: 46, fit: BoxFit.cover))
                : s._art(g, 52),
            title: s._title(g),
            sub: s._tagline(g),
            trailing: RdRadio(_pick.gameId == g.gameId),
            onTap: () => setState(() => _pick = g),
          ),
    ];
  }

  // ---- çocuk: öğrenme alanı
  List<Widget> _learning() {
    const pastel = [
      [Color(0xFFF3D9FF), Color(0xFFE2B8FA)],
      [Color(0xFFD8F7D0), Color(0xFFB4EAA6)],
      [Color(0xFFD6ECFF), Color(0xFFB0D8FA)],
      [Color(0xFFFFE0E6), Color(0xFFFFC0CC)],
      [Color(0xFFFFF1C8), Color(0xFFFFE08A)],
      [Color(0xFFD6F6F2), Color(0xFFA8E8DE)],
    ];
    final secs = [for (var i = 0; i < s.hub.sections.length; i++) if (s._sectionGames(i).isNotEmpty) i];
    final sel = s._sectionOf(_pick);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: LayoutBuilder(builder: (c, box) {
          final w = (box.maxWidth - 10) / 2;
          return Wrap(spacing: 10, runSpacing: 10, children: [
            for (final i in secs)
              SizedBox(
                width: w,
                height: w * 0.85 + 20 * (MediaQuery.textScalerOf(c).scale(1) - 1).clamp(0.0, 1.5),
                child: RdCard(
                  margin: EdgeInsets.zero,
                  selected: i == sel,
                  colors: pastel[i % pastel.length],
                  semantics: s.hub.localized(s.hub.sections[i].title, lang),
                  onTap: () => setState(() => _pick = s._sectionGames(i).first),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Flexible(child: s._art(s._sectionGames(i).first, w * 0.36)),
                    const SizedBox(height: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: w - 28,
                          child: Text(s.hub.localized(s.hub.sections[i].title, lang),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFF123C6E), fontSize: 15, fontWeight: FontWeight.w900)),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
          ]);
        }),
      ),
      if (sel >= 0) ...[
        RdHeader(s.hub.localized(s.hub.sections[sel].title, lang)),
        for (final g in s._sectionGames(sel))
          RdRow(
            selected: _pick.gameId == g.gameId,
            art: s._art(g, 48),
            title: s._title(g),
            trailing: RdRadio(_pick.gameId == g.gameId),
            onTap: () => setState(() => _pick = g),
          ),
      ],
    ];
  }

  // ---- temalar (desen)
  List<Widget> _themes() {
    final owned = {for (final id in a.save.collection) if (id.startsWith('theme_')) id};
    final all = [for (var i = 0; i < Palettes.themes.length; i++) 'theme_$i'];
    return [
      RdChips(
        labels: [for (final m in _modes) rx.core('mode_${m.name}')],
        selected: _modes.indexOf(_mode),
        onSelect: (i) => setState(() => _mode = _modes[i]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: LayoutBuilder(builder: (c, box) {
          final w = (box.maxWidth - 20) / 3;
          return Wrap(spacing: 10, runSpacing: 10, children: [
            for (final id in all)
              Semantics(
                button: owned.contains(id),
                selected: a.save.activeTheme == id,
                label: owned.contains(id) ? '${rx.t('theme')} ${Palettes.themeIndex(id) + 1}' : rx.t('locked'),
                child: GestureDetector(
                  onTap: owned.contains(id)
                      ? () {
                          a.save.activeTheme = id;
                          a.changed(saveNow: true);
                          setState(() {});
                        }
                      : null,
                  child: Container(
                    width: w,
                    height: w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Palettes.theme(Palettes.themeIndex(id))),
                      image: _rdThemeImage(d, id),
                      border: Border.all(color: a.save.activeTheme == id ? p.button.first : Colors.white24, width: a.save.activeTheme == id ? 3 : 1),
                    ),
                    child: Stack(children: [
                      if (_rdThemeImage(d, id) == null) Positioned.fill(child: CustomPaint(painter: _SwirlPainter(Palettes.themeIndex(id)))),
                      if (!owned.contains(id) && _rdThemeImage(d, id) != null) Positioned.fill(child: ColoredBox(color: Colors.black.withValues(alpha: 0.45))),
                      if (!owned.contains(id)) const Center(child: Icon(Icons.lock_rounded, color: Colors.white70)),
                      if (a.save.activeTheme == id) Positioned(right: 4, top: 4, child: RdRadio(true)),
                    ]),
                  ),
                ),
              ),
          ]);
        }),
      ),
    ];
  }
}

/// Tema kutusundaki desen (ebru benzeri kıvrımlar).
class _SwirlPainter extends CustomPainter {
  final int seed;
  _SwirlPainter(this.seed);

  @override
  void paint(Canvas canvas, Size s) {
    final rnd = math.Random(seed * 31 + 7);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withValues(alpha: 0.35);
    for (var i = 0; i < 4; i++) {
      final path = Path()..moveTo(0, s.height * rnd.nextDouble());
      for (var k = 1; k <= 4; k++) {
        path.quadraticBezierTo(
            s.width * (k - 0.5) / 4, s.height * rnd.nextDouble(), s.width * k / 4, s.height * rnd.nextDouble());
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_SwirlPainter o) => o.seed != seed;
}

/// Test ve tasarım karşılaştırması için: yeni kabukta bir ekranı açar
/// (home, explore, collection, profile, detail, select, play, result, special).
/// Sonuç ekranı örnek bir el sonucuyla açılır; uygulamada kullanılmaz.
/// [gameId]: öne çıkan ilk oyun yerine bu oyun (oyun duman testi).
@visibleForTesting
Future<void> rdDebugOpen(BuildContext context, String screen, {String? gameId}) async {
  final s = context.findAncestorStateOfType<_RdGameShellState>();
  if (s == null) return;
  await s._debugOpen(screen, gameId: gameId);
}

extension _RdDebug on _RdGameShellState {
  Future<void> _debugOpen(String screen, {String? gameId}) async {
    final feat = _featured();
    final pick = gameId == null ? null : _game(gameId);
    if (pick != null) feat.insert(0, pick);
    if (feat.isEmpty) return;
    final g = feat.first;
    // Ortak akış ekranları (rd_games_flow.dart): 'flow:<ad>'.
    if (screen.startsWith('flow:')) {
      await _flowDebug(screen.substring(5), g);
      return;
    }
    switch (screen) {
      case 'home':
      case 'explore':
      case 'collection':
      case 'profile':
        Navigator.of(context).popUntil((r) => r.isFirst);
        _setTab(const ['home', 'explore', 'collection', 'profile'].indexOf(screen));
        break;
      case 'detail':
        unawaited(_push((c) => _detailPage(g)));
        break;
      case 'select':
        unawaited(_push((c) => _selectPage(g)));
        break;
      case 'special':
        unawaited(_push((c) => _specialPage()));
        break;
      case 'play':
      case 'play2':
        final st = await widget.services.stateFor(screen == 'play2' && feat.length > 1 ? feat[1] : g);
        if (!mounted) return;
        unawaited(Navigator.of(context).push(MaterialPageRoute<RoundResult>(
          builder: (_) => ProviderScope(
            overrides: [appStateProvider.overrideWith((ref) => st)],
            child: PlayScreen(spec: st.session.nextCampaignSpec, external: true),
          ),
        )));
        break;
      // Tasarımda karşılığı olmayan ekranlar (aynı tasarım diliyle çizilir).
      case 'shop':
        unawaited(_openShop());
        break;
      case 'settings':
        final a = _anchor ?? await widget.services.stateFor(g);
        if (!mounted) return;
        unawaited(_gamePage(a, const SettingsScreen()));
        break;
      case 'achievements':
        unawaited(_gameScreen(g, const AchievementsScreen()));
        break;
      case 'stats':
        unawaited(_gameScreen(g, const ProfileScreen()));
        break;
      case 'daily':
        unawaited(_gameScreen(g, const DailyScreen()));
        break;
      case 'items':
        unawaited(_gameScreen(g, const CollectionScreen()));
        break;
      case 'gamehome':
        unawaited(_open(g));
        break;
      case 'missions':
        unawaited(_push((c) => _missionsPage()));
        break;
      case 'history':
        unawaited(_push((c) => _historyPage()));
        break;
      case 'moreapps':
        unawaited(_openMoreApps());
        break;
      case 'tourneys':
        unawaited(_openTourneys());
        break;
      case 'legalinfo':
        unawaited(_openLegal());
        break;
      case 'terms':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => _scoped(RdTermsPage(
              hubId: hub.hubId, appName: hub.localized(hub.title, lang), privacyUrl: hubPrivacyUrl, kids: kids, onAccept: () async {})),
        )));
        break;
      case 'termstext':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _scoped(RdTermsTextPage(hubId: hub.hubId)))));
        break;
      case 'kvkk':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _scoped(RdTermsTextPage(hubId: hub.hubId, kvkk: true)))));
        break;
      case 'tournament':
        unawaited(_openTournament());
        break;
      case 'globaldaily':
        unawaited(_openGlobalDaily());
        break;
      case 'parents':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ParentDashboard(lang: lang, gameTitle: _gameTitle(hub, lang)))));
        break;
      case 'gate':
        unawaited(parentalGateFor(context, lang));
        break;
      case 'tv':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TvRemotePadScreen(lang: lang))));
        break;
      case 'feedback':
        unawaited(openFeedback(context, lang: lang, appName: hub.localized(hub.title, 'tr'), backend: _b, kids: kids));
        break;
      case 'consent':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => _ConsentPage(hub: hub, style: style, lang: lang, onChoice: (_) async {}))));
        break;
      case 'legal':
        unawaited(Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => LegalScreen(lang: lang, kids: kids, background: style.background, onAccept: () async {}))));
        break;
      case 'result':
        final st = await widget.services.stateFor(g);
        if (!mounted) return;
        final spec = st.session.nextCampaignSpec;
        const r = RoundResult(won: true, score: 1640, stars: 3, seconds: 204, moves: 112);
        unawaited(_push((c) => _resultPage(_RdOutcome(g, r, spec, _RdPlan(g, (a) => spec)))));
        break;
    }
  }
}

/// Giriş başlığı; [emblem] verilirse solunda amblemle bir satır.
Widget _rdSplashTitleRow(String? emblem, double size, Widget title) {
  if (emblem == null) return title;
  return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
    ExcludeSemantics(child: RdKitImage(emblem, width: size, height: size)),
    const SizedBox(width: 8),
    // Sözcük ortasından bölünmesin: sığmazsa küçülür.
    Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: title)),
  ]);
}

/// Temanın desen çizimi ([RdKit.themeArt]) kutu zemini olarak.
DecorationImage? _rdThemeImage(RdDesign d, String id) {
  final art = (d.kit ?? d.art)?.themeFor(Palettes.themeIndex(id));
  return art == null ? null : DecorationImage(image: AssetImage(art), fit: BoxFit.cover, onError: (_, __) {});
}
