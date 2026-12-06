/// Yeni merkez tasarımı (22 merkez × 10 ekran): ortak kabuğun merkez başına
/// stil verisi. Akış: Giriş → Ana Sayfa → Keşfet → Detay → Seçim → Oyun /
/// Araç → Sonuç → Merkeze özel ekran → Koleksiyon → Profil.
///
/// Bu dosya yalnız veridir (renkler, metinler, düzen türleri); çizim
/// `rd_ui.dart`, oyun merkezi kabuğu `rd_games.dart`, uygulama merkezi kabuğu
/// `rd_apps.dart` içindedir. Merkez kimliğiyle ([rdDesignFor]) seçilir; tanımı
/// olmayan merkez eski görünümle açılır.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/strings.dart';
import 'rd_art_oyun5.dart';
import 'rd_art_oyun5b.dart';
import 'rd_i18n.dart';

/// Türkçe + İngilizce metin; diğer 31 dil üretilmiş [kRdI18n] tablosundan
/// (tool/rd_i18n/gen.py). Eksik çeviriyi test/rd_i18n_test.dart yakalar.
class T {
  final String tr;
  final String en;
  const T(this.tr, this.en);

  static const _alias = {'no': 'nb', 'iw': 'he', 'tl': 'fil'};

  /// tr ve en doğrudan; diğer 31 dil [kRdI18n] tablosundan (tool/rd_i18n),
  /// tabloda yoksa [Strings.tx] ifade tablosundan.
  String of(String lang) {
    if (lang == 'tr') return tr;
    if (lang == 'en') return en;
    final i = kRdI18nLangs.indexOf(_alias[lang] ?? lang);
    final row = kRdI18n[en];
    if (i >= 0 && row != null && i < row.length && row[i].isNotEmpty) return row[i];
    return Strings.tx(lang, tr, en);
  }
}

/// Merkezin renkleri (tasarım PNG'lerinden piksel örneklemesiyle).
class RdPalette {
  /// Zemin degradesi (yukarıdan aşağı).
  final List<Color> bg;

  /// Giriş ekranının zemini (çoğunda [bg]).
  final List<Color>? splash;

  /// Kart zemini (üst, alt).
  final List<Color> card;

  /// Kart çerçevesi / parıltısı.
  final Color border;

  /// Ana düğme degradesi ve üstündeki yazı.
  final List<Color> button;
  final Color onButton;

  /// Seçili çip / sekme / alt gezinme rengi.
  final Color active;

  /// Zemin üstündeki yazı ve ikincil yazı.
  final Color text;
  final Color sub;

  /// Kart üstündeki yazı (açık kartlarda koyu).
  final Color cardText;

  /// İlerleme çubuğu ve vurgular.
  final Color accent;

  /// Kahraman kartı degradesi.
  final List<Color>? hero;

  /// Alt zemin (ör. Kelime'nin krem alt zemini): zemin degradesi ekranın alt
  /// kısmında bu renge yumuşakça geçer; alt gezinme açık renkte çizilir.
  final Color? floor;

  const RdPalette({
    required this.bg,
    this.splash,
    required this.card,
    required this.border,
    required this.button,
    required this.onButton,
    required this.active,
    this.text = Colors.white,
    this.sub = const Color(0xFFCFC8E8),
    this.cardText = Colors.white,
    required this.accent,
    this.hero,
    this.floor,
  });

  bool get lightBg => bg.first.computeLuminance() > 0.45;
  bool get lightCard => card.first.computeLuminance() > 0.45;
  List<Color> get splashBg => splash ?? bg;
  List<Color> get heroBg => hero ?? [card.first, card.last];
}

/// İki rengin WCAG kontrast oranı (1–21).
double rdContrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [want] rengi [bg] zemini (degrade; yarı saydam renkler [under] üstüne
/// karıştırılır) üstünde okunaklı değilse (kontrast < [min]) beyaz ya da koyu
/// yazıdan hangisi daha okunaklıysa onu döndürür; okunaklıysa [want] kalır.
Color rdReadableOn(Color want, List<Color> bg, {Color under = Colors.black, double min = 3}) {
  final solid = [for (final c in bg) Color.alphaBlend(c, under)];
  double worst(Color fg) => solid.map((c) => rdContrast(fg, c)).reduce(math.min);
  if (worst(want) >= min) return want;
  const darkText = Color(0xFF1A1530);
  return worst(Colors.white) >= worst(darkText) ? Colors.white : darkText;
}

/// Ana sayfanın kahraman altındaki düzeni.
enum RdHome {
  /// 2×2 kutu.
  grid4,

  /// 2×2 + geniş kutu.
  grid4wide,

  /// 2 büyük + 3 küçük kutu.
  big2small3,

  /// 3 kutu satırı + "Hızlı …" başlığı ve 3 küçük kutu.
  grid3quick,

  /// 2 kutu + geniş kutu.
  grid2wide,
}

/// Ana sayfa üst çubuğu: merkez adı, "Ana Sayfa" ya da "Merhaba!".
enum RdTitle { hub, home, greet }

/// Üst çubuktaki küçük düğmeler.
enum RdTop { bell, search, crown, gift }

/// Keşfet gövdesi.
enum RdExplore {
  /// 2 sütun büyük kutular.
  grid,

  /// Satır listesi (simge, ad, alt yazı, ok).
  list,

  /// "Öne Çıkanlar" kartı + kategori kutuları (3 sütun).
  featuredCats,

  /// "Popüler" 3 kutu + "Tümü" listesi.
  popularList,
}

/// Seçim ekranı türü (oyunun gerçek ayarlarına bağlanır).
enum RdSelect {
  /// Bölüm ızgarası (yıldızlar, kilitler) + Bölümler/Zor sekmesi.
  levels,

  /// Zorluk listesi (radyo) + oyun seçenekleri + tema renkleri.
  difficulty,

  /// Yol haritası üzerinde bölümler.
  map,

  /// Rakip seçimi (çevrimiçi, bilgisayar, aynı cihaz, davet) + zorluk.
  opponent,

  /// Bölüm (kategori) ızgarası, onay kutulu.
  sectionGrid,

  /// Oyuncu / takım sayısı.
  players,

  /// Bölüm çipleri + oyun listesi (paket, atölye, sefer, egzersiz, ezgi).
  gameList,

  /// Tema (desen) ızgarası.
  themes,

  /// Uygulama merkezi: kategori listesi (radyo).
  categories,

  /// Çocuk merkezi: Öğrenme Alanı (bölüm kutuları).
  learning,
}

/// Merkeze özel ekran türü.
enum RdSpecial {
  /// Günlük görevler (oyunun gerçek görevleri, ödül alma).
  missions,

  /// Günün bulmacası / günlük meydan okuma (Günün Bulmacası ya da günlük mod).
  daily,

  /// Belirli bir oyunu tanıtan ekran ([RdDesign.specialGame]).
  game,

  /// Aile turnuvası.
  tournament,

  /// Çıkartma albümü (oynanan oyunlar çıkartma olur).
  album,

  /// Galeri (favoriler / oynananlar ızgarası).
  gallery,

  /// Ustalık ağacı (bölümler dal, oyunlar düğüm).
  tree,

  /// Günlük program (başlangıç oyunları, bugün oynananlar işaretli).
  program,

  /// Kullanım geçmişi (gün gruplu).
  history,

  /// Haftalık etkinlik (gün başına kullanım grafiği).
  weekly,

  /// Uygulama kategorileri listesi.
  categories,

  /// Bugünkü hedef (bugün kullanılan araçlar).
  today,

  /// Kaydedilenler (favori listesi, çipli).
  saved,
}

/// Koleksiyon sekmeleri.
enum RdTab { all, saved, recent, achievements, themes, sections, cards }

/// Profil menü satırları.
enum RdMenu {
  achievements,
  stats,
  history,
  settings,
  theme,
  notifications,
  sound,
  about,
  help,
  privacy,
  favorites,
  collection,
  goals,
  missions,
}

/// Profil istatistik kutuları.
enum RdStat { completed, stars, streak, played, level, best, favorites, uses, days, tools, achievements, xp }

/// Izgara kutularının zemini: kart rengi, oyun rengiyle canlı ya da pastel.
enum RdTint { none, strong, pastel }

/// Detay ekranındaki eylem kutusu.
enum RdAct { tutorial, stats, achievements, levels, endless, daily, versus, select, collection, info }

class RdBox {
  final IconData icon;
  final T label;
  final RdAct act;
  final Color? color;
  const RdBox(this.icon, this.label, [this.act = RdAct.info, this.color]);
}

/// Keşfet / koleksiyon çipi: etiket ve bağlandığı bölüm (oyunlar) ya da
/// kategori kimliği (uygulamalar).
class RdChip {
  final T label;
  final int section;
  final String? category;
  const RdChip(this.label, this.section, [this.category]);
}

class RdDesign {
  final String hubId;
  final RdPalette p;

  /// Merkezin kendi simgesi (Taktemurr logosu yerine).
  final IconData icon;
  final Color iconColor;

  /// Giriş ekranı alt başlığı ve (varsa) altındaki üç küçük kutu.
  final T splashSub;
  final List<RdBox> splashBoxes;

  /// Başlık italik mi (tasarımdaki yazı stili).
  final bool italic;

  final RdTitle title;
  final List<RdTop> top;
  final RdHome home;
  final T? quickTitle;

  final RdExplore explore;
  final T? exploreSub;
  final List<RdChip> chips;

  final List<RdBox> detailBoxes;
  final T play;

  final RdSelect select;
  final T selectTitle;
  final T? selectSub;
  final T selectGo;

  final T resultHead;
  final T resultBanner;
  final IconData resultIcon;

  final RdSpecial special;
  final T specialTitle;
  final T? specialSub;
  final IconData specialIcon;
  final String? specialGame;

  final T? collectionSub;
  final List<(RdTab, T)> tabs;

  final T? profileTag;
  final List<RdStat> stats;
  final List<(RdMenu, T)> menu;

  /// Çocuk merkezi (ebeveyn kapısı, kişiselleştirilmemiş reklam, geçiş reklamı yok).
  final bool kids;

  /// Izgara kutularının zemini.
  final RdTint tint;

  /// Zengin görsel paketi (yüksek çözünürlüklü çizimler + yazı tipi); merkez
  /// uygulamasının assets/ klasöründedir. Null ise programatik çizimler.
  final RdKit? kit;

  /// Uygulama merkezinin çizim paketi (araç çizimleri, amblem, giriş ve
  /// sonuç çizimleri); merkez uygulamasının assets/ klasöründedir. Null ise
  /// programatik simgeler.
  final RdAppArt? appArt;
  /// Merkez görsel paketi (yüksek çözünürlüklü çizimler + yazı tipi), genel
  /// düzende kullanılır: ekran düzenleri [RdDesign] alanlarına göre kalır,
  /// görseller (giriş, kahraman, resimli kutular, kupa, özel ekran çizimi)
  /// paketten gelir. [kit] tanımlıysa o önceliklidir.
  final RdKit? art;

  const RdDesign({
    required this.hubId,
    required this.p,
    required this.icon,
    this.iconColor = const Color(0xFFFFC83A),
    required this.splashSub,
    this.splashBoxes = const [],
    this.italic = true,
    this.title = RdTitle.hub,
    this.top = const [RdTop.bell],
    this.home = RdHome.grid4,
    this.quickTitle,
    this.explore = RdExplore.grid,
    this.exploreSub,
    this.chips = const [],
    required this.detailBoxes,
    this.play = const T('Oyna', 'Play'),
    required this.select,
    required this.selectTitle,
    this.selectSub,
    this.selectGo = const T('Oyna', 'Play'),
    required this.resultHead,
    required this.resultBanner,
    this.resultIcon = Icons.emoji_events_rounded,
    required this.special,
    required this.specialTitle,
    this.specialSub,
    this.specialIcon = Icons.event_available_rounded,
    this.specialGame,
    this.collectionSub,
    required this.tabs,
    this.profileTag,
    required this.stats,
    required this.menu,
    this.kids = false,
    this.tint = RdTint.none,
    this.kit,
    this.appArt,
    this.art,
  });
}

/// Merkezin zengin görsel paketi: tasarımdaki parlak 3B çizimlerin kodla
/// (SVG) yeniden çizilmiş yüksek çözünürlüklü PNG'leri ve paketli yazı tipi.
/// Yollar merkez uygulamasının varlıklarıdır (assets/rd/...).
class RdKit {
  /// Yazı tipi ailesi (pubspec fonts; ör. ağır italik başlıklar).
  final String? font;

  /// Giriş ekranı büyük başlığının yazı tipi (ör. ağır italik serifli).
  final String? titleFont;

  /// Giriş amblemi, giriş kahramanı, takım simgeleri şeridi.
  final String logo, splashHero, suits;

  /// Ana sayfa kahraman kartı görseli (öne çıkan oyun) ve kısa tanıtımı.
  final String homeHero;
  final T? heroSub;

  /// Sonuç kupası ve günlük takvim çizimi.
  final String trophy, calendar;

  /// Oyun kimliği -> kare resimli kart; geniş kart; detay önizlemesi.
  final Map<String, String> tiles;
  final Map<String, String> wide;
  final Map<String, String> previews;

  /// Oyun kimliği -> detay sayfasının büyük (zeminsiz) çizimi.
  final Map<String, String> detailArt;

  /// Oyun kimliği -> detay alt başlığı.
  final Map<String, T> taglines;

  /// Oyun kimliği -> detay sayfasının kısa açıklaması.
  final Map<String, T> abouts;

  /// Ana sayfadaki oyunlar (sırasıyla; ilki kahraman).
  final List<String> homeGames;

  /// Simgeler: crown, leaf, bars, bolt, cards1, cards3, spade, gift, target,
  /// calendar, flame, time, moves, points, history.
  final Map<String, String> icons;

  /// Merkeze özel ekranın başlık çizimi (yoksa kupa).
  final String? special;

  /// Kahraman görselinin en-boy oranı ve çizimin başladığı yatay oran.
  /// [heroArt] verilirse kahraman kartı görselin oranında çizilir ve başlık,
  /// alt başlık ve düğme çizimin solunda kalır (yazı çizimin üstüne binmez).
  final double heroAspect;
  final double? heroArt;

  /// Seçim ekranının başlık çizimi (bölüm ızgarası) ya da bölüm haritasının
  /// zemini; yoksa programatik kupa / düz zemin.
  final String? selectArt;

  /// Genel düzende kahraman sayfalarının 2. ve sonraki oyunları (verilirse
  /// ızgara kahramandan hemen sonraki oyunla başlar; bu oyunlar ızgaraya
  /// girmez). Boşsa ilk üç oyun kahramandır.
  final List<String> pagerGames;

  /// Kahraman başlığı sığmazsa iki satıra iner (küçülmek yerine).
  final bool heroWrap;

  /// Giriş amblemi en-boy oranı (ör. yatay yazı amblemi; 1 = kare).
  final double logoAspect;

  /// Giriş çiziminin dikey bandı [üst, yükseklik] (ekran oranı); null ise
  /// alttaki %60'ı kaplar.
  final List<double>? splashBand;

  /// Profil avatarı çizimi (yoksa ad baş harfi / merkez simgesi).
  final String? avatar;

  /// Profil kartı: avatar ortada, büyük (ad ve ilerleme altında).
  final bool profileCenter;

  /// Sonuç kurdelesinin rengi (yoksa paletten).
  final Color? ribbon;

  /// Koleksiyonun "kayıtlı" sekmesi liste düzeninde (çizim, ad, kayıt işareti).
  final bool savedList;

  /// Oyun özel ekranında (RdSpecial.game) oyun kutusu yerine [special] çizimi.
  final bool specialScene;

  /// Oyun kimliği -> liste satırı çizimi (seçim listesi, son açılanlar).
  final Map<String, String> rowArt;

  /// Rozetler: oyun kimliği -> rozet çizimi (oyunda bir bölüm tamamlanınca
  /// kazanılır; kazanılmamışlar soluk gösterilir).
  final Map<String, String> badges;

  /// Detay sayfası: başlık üst çubukta, büyük çizim kenardan kenara
  /// (çerçevesiz); merkez simgesi satırı yok.
  final bool detailBleed;

  /// Desen (tema) görselleri: 'theme_<i>' -> çizim (seçim ızgarası, galeri,
  /// koleksiyon); i, liste uzunluğuna göre döner. Boşsa degrade + kıvrım.
  final List<String> themeArt;

  /// Çıkartma albümü çizimleri: tamamlanan oyunun çıkartması (oyun sırasına
  /// göre döner); boşsa oyunun kutu çizimi.
  final List<String> stickers;

  /// Kazanılan turun sonuç sayfasında "Ödül" kartındaki eşya çizimleri.
  final List<String> resultItems;

  /// Kendi kutu çizimi olmayan oyunların ortak kutu görseli (merkezin
  /// referanstaki oyun kutusu); null ise oyunun kod çizimi kapağı.
  final String? tileFallback;

  /// Referans ekrana göre ölçüler (isteğe bağlı; yoksa ortak değerler):
  /// 'tile' (ana sayfa ilk ızgara kutusu en/boy), 'quick' (hızlı oyun
  /// kutuları en/boy; verilirse kutular yazısız çizim), 'detail' (detay
  /// büyük çizimi en/boy), 'select' / 'special' / 'trophy' (seçim, özel ekran
  /// ve sonuç çiziminin yüksekliği, dp; genişlik ekran), 'wide' (geniş kutu
  /// en/boy), 'levelDots' (seviye seçiminde sayfa noktaları ve kenar oklar), 'switches'
  /// (profilde Bildirimler / Ses satırları anahtarlı).
  final Map<String, double> sizes;

  const RdKit({
    this.font,
    this.titleFont,
    required this.logo,
    required this.splashHero,
    required this.suits,
    required this.homeHero,
    this.heroSub,
    required this.trophy,
    required this.calendar,
    this.tiles = const {},
    this.wide = const {},
    this.previews = const {},
    this.detailArt = const {},
    this.taglines = const {},
    this.abouts = const {},
    this.homeGames = const [],
    this.icons = const {},
    this.special,
    this.heroAspect = 1600 / 880,
    this.heroArt,
    this.selectArt,
    this.pagerGames = const [],
    this.heroWrap = false,
    this.logoAspect = 1,
    this.splashBand,
    this.avatar,
    this.detailBleed = false,
    this.profileCenter = false,
    this.ribbon,
    this.savedList = false,
    this.specialScene = false,
    this.rowArt = const {},
    this.badges = const {},
    this.tileFallback,
    this.sizes = const {},
    this.themeArt = const [],
    this.resultItems = const [],
    this.stickers = const [],
  });

  String? icon(String name) => icons[name];

  /// Oyunun kutu çizimi (yoksa ortak kutu görseli).
  String? tileFor(String gameId) => tiles[gameId] ?? tileFallback;

  /// Temanın desen çizimi (yoksa null).
  String? themeFor(int index) => themeArt.isEmpty ? null : themeArt[index % themeArt.length];
}

/// Uygulama merkezinin çizim paketi: tasarımdaki parlak 3B çizimlerin kodla
/// (SVG) yeniden çizilmiş PNG/WebP'leri. Yalnız uygulama merkezi kabuğu
/// (rd_apps.dart) ve ortak giriş/amblem kullanır; [RdKit]'in oyun merkezi
/// davranışlarını açmaz. Yollar merkez uygulamasının varlıklarıdır.
class RdAppArt {
  /// Merkez amblemi (üst çubuk rozeti, hakkında).
  final String? logo;

  /// Giriş ekranının büyük çizimi.
  final String? splash;

  /// Sonuç ekranının çizimi.
  final String? trophy;

  /// Araç kimliği -> şeffaf zeminli kare çizim (kutu, satır, detay, kahraman).
  final Map<String, String> tools;

  /// Ana sayfadaki araçlar (sırasıyla; ilk üçü kahraman kartı).
  final List<String> home;

  /// Paketli yazı tipi ailesi (pubspec fonts); null ise sistem yazı tipi.
  final String? font;

  /// Araç kimliği -> detay sayfasının ve kahraman kartının büyük çizimi
  /// (yoksa [tools] çizimi).
  final Map<String, String> detail;

  /// Merkeze özel ekranın alt çizimi (ör. takvim + saat) ve profil avatarı.
  final String? special;
  final String? avatar;

  /// Küçük simgeler: 'c:<kategori>' (Seçim / Koleksiyon), 'm:<menü>' (Profil),
  /// 'box<i>' (giriş kutuları), 'explore', 'collection', 'profile'.
  final Map<String, String> icons;

  /// Araç kimliği -> ana sayfa kahraman kartının çizimi (yoksa [detail], o da
  /// yoksa [tools] çizimi).
  final Map<String, String> hero;

  /// Giriş ekranında başlığın yanındaki/üstündeki amblem (yoksa [logo]).
  final String? emblem;

  /// Giriş ekranında büyük çizim başlığın üstünde, amblem başlığın solunda
  /// (ör. Araç Kutusu); false ise amblem en üstte, çizim alt başlığın altında.
  final bool splashArtFirst;

  /// Kendi çizimi olmayan araçların ortak kutu görseli (referanstaki araç
  /// kartı görseli).
  final String? toolFallback;

  const RdAppArt({
    this.logo,
    this.splash,
    this.trophy,
    this.tools = const {},
    this.home = const [],
    this.font,
    this.detail = const {},
    this.special,
    this.avatar,
    this.icons = const {},
    this.hero = const {},
    this.emblem,
    this.splashArtFirst = false,
    this.toolFallback,
  });

  String? toolFor(String id) => tools[id] ?? toolFallback;
}

// ---------------------------------------------------------------- görsel paketler

const _kartKit = RdKit(
  // Referans kahraman kartı (603x450): yazı solda, kartlar sağ üstte.
  heroAspect: 603 / 450,
  heroArt: 0.58,
  font: 'RdFira',
  titleFont: 'RdSerif',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: 'assets/rd/suits.png',
  homeHero: 'assets/rd/home_hero.webp',
  heroSub: T('Klasik Soliter Deneyimi', 'The classic solitaire experience'),
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/calendar.webp',
  tiles: {
    'oyun-klondike-solitaire': 'assets/rd/tile_klondike.webp',
    'oyun-spider-solitaire': 'assets/rd/tile_spider.webp',
    'oyun-freecell': 'assets/rd/tile_freecell.webp',
    'oyun-pyramid-solitaire': 'assets/rd/tile_pyramid.webp',
    'oyun-tripeaks-solitaire': 'assets/rd/tile_tripeaks.webp',
    'oyun-golf-solitaire': 'assets/rd/tile_golf.webp',
  },
  wide: {'oyun-golf-solitaire': 'assets/rd/wide_golf.webp'},
  previews: {'oyun-klondike-solitaire': 'assets/rd/preview_klondike.webp'},
  detailArt: {'oyun-klondike-solitaire': 'assets/rd/detail_klondike.webp'},
  taglines: {'oyun-klondike-solitaire': T('En popüler soliter oyunu', 'The most popular solitaire game')},
  abouts: {
    'oyun-klondike-solitaire': T('Klasik kurallarla kartları sıralayın ve desteleri tamamlayın.', 'Sort the cards by the classic rules and complete the piles.'),
  },
  homeGames: [
    'oyun-klondike-solitaire',
    'oyun-spider-solitaire',
    'oyun-freecell',
    'oyun-pyramid-solitaire',
    'oyun-tripeaks-solitaire',
    'oyun-golf-solitaire',
  ],
  icons: {
    'crown': 'assets/rd/ic_crown.png',
    'leaf': 'assets/rd/ic_leaf.png',
    'bars': 'assets/rd/ic_bars.png',
    'bolt': 'assets/rd/ic_bolt.png',
    'cards1': 'assets/rd/ic_cards1.png',
    'cards3': 'assets/rd/ic_cards3.png',
    'spade': 'assets/rd/ic_spade.png',
    'gift': 'assets/rd/ic_gift.png',
    'target': 'assets/rd/ic_target.png',
    'calendar': 'assets/rd/ic_calendar.png',
    'flame': 'assets/rd/ic_flame.png',
    'time': 'assets/rd/ic_time.png',
    'moves': 'assets/rd/ic_moves.png',
    'points': 'assets/rd/ic_star.png',
    'history': 'assets/rd/ic_clock.png',
    'spider': 'assets/rd/ic_spider.png',
    'g:oyun-klondike-solitaire': 'assets/rd/ic_suit.png',
    'g:oyun-spider-solitaire': 'assets/rd/ic_spider.png',
    'g:oyun-freecell': 'assets/rd/ic_crown.png',
  },
  sizes: {'wide': 603 / 164},
);

// Blok, Masa, Bulmaca ve Eşleştirme merkezlerinin çizim paketleri (genel
// düzen: ekranlar merkezin kendi düzeninde, görseller paketten).
const _blokArt = RdKit(
  heroWrap: true,
  pagerGames: ['oyun-blok-doldurma', 'oyun-poliomino-yerlestirme'],
  font: 'RdFira',
  // Referans kahraman kartı (603x429): yazı solda, bloklar sağda.
  heroAspect: 603 / 429,
  heroArt: 0.52,
  logo: 'assets/rd/logo.webp',
  logoAspect: 596 / 394,
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  heroSub: T('Klasik Blok Deneyimi', 'The classic block experience'),
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  selectArt: 'assets/rd/select.webp',
  avatar: 'assets/rd/avatar.webp',
  tiles: {
    'game-001-block-puzzle-master': 'assets/rd/tile_blokbulmaca.webp',
    'oyun-blok-sudoku': 'assets/rd/tile_sudoku.webp',
    'oyun-renk-ikilileri': 'assets/rd/tile_renk.webp',
    'oyun-blok-macerasi': 'assets/rd/tile_macera.webp',
    'oyun-dusen-bloklar': 'assets/rd/tile_dusen.webp',
    'oyun-altigen-blok': 'assets/rd/tile_altigen.webp',
    'oyun-kum-bloklari': 'assets/rd/tile_kum.webp',
  },
  detailArt: {'game-001-block-puzzle-master': 'assets/rd/detail_blokbulmaca.webp'},
  homeGames: [
    'game-001-block-puzzle-master',
    'oyun-blok-sudoku',
    'oyun-renk-ikilileri',
    'oyun-blok-macerasi',
    'oyun-dusen-bloklar',
    'oyun-altigen-blok',
    'oyun-kum-bloklari',
  ],
  icons: {'hub': 'assets/rd/ic_hub.png', 'crown': 'assets/rd/ic_crown.png'},
  sizes: {'tile': 186 / 281, 'quick': 186 / 166, 'detail': 561 / 534, 'select': 150, 'special': 170, 'trophy': 180, 'levelDots': 1},
);

const _masaArt = RdKit(
  pagerGames: ['oyun-tavla', 'oyun-dama'],
  font: 'RdFira',
  // Referans kahraman kartı (619x476): yazı solda, taşlar sağda.
  heroAspect: 619 / 476,
  heroArt: 0.49,
  logo: 'assets/rd/logo.webp',
  logoAspect: 407 / 255,
  splashHero: 'assets/rd/splash_hero.webp',
  splashBand: [0.5, 0.42],
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  heroSub: T('Strateji, plan ve öngörü', 'Strategy, planning and foresight'),
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  avatar: 'assets/rd/avatar.webp',
  tiles: {
    'oyun-satranc': 'assets/rd/tile_satranc.webp',
    'oyun-turk-damasi': 'assets/rd/tile_dama.webp',
    'oyun-reversi': 'assets/rd/tile_reversi.webp',
    'oyun-dortle': 'assets/rd/tile_dortle.webp',
    'oyun-hex': 'assets/rd/tile_hex.webp',
    'oyun-xox': 'assets/rd/tile_xox.webp',
    'oyun-satranc-bulmacalari': 'assets/rd/tile_bulmaca.webp',
  },
  detailArt: {'oyun-satranc': 'assets/rd/detail_satranc.webp'},
  previews: {'oyun-satranc': 'assets/rd/preview_satranc.webp'},
  homeGames: ['oyun-satranc', 'oyun-turk-damasi', 'oyun-reversi', 'oyun-dortle', 'oyun-hex', 'oyun-xox'],
  icons: {'hub': 'assets/rd/ic_hub.png'},
  sizes: {'tile': 292 / 275, 'quick': 192 / 244, 'detail': 634 / 398, 'special': 220, 'trophy': 170},
);

const _bulmacaArt = RdKit(
  pagerGames: ['oyun-killer-sudoku', 'oyun-sudoku-cesitleri'],
  font: 'RdFira',
  // Referans kahraman kartı (593x433): yazı solda, ızgara sağda.
  heroAspect: 593 / 433,
  heroArt: 0.47,
  logo: 'assets/rd/logo.webp',
  logoAspect: 490 / 455,
  splashHero: 'assets/rd/splash_hero.webp',
  splashBand: [0.8, 0.2],
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  heroSub: T('Klasik sayı bulmacası', 'The classic number puzzle'),
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  avatar: 'assets/rd/avatar.webp',
  tiles: {
    'oyun-sudoku': 'assets/rd/tile_sudoku.webp',
    'oyun-kakuro': 'assets/rd/tile_kakuro.webp',
    'oyun-2048': 'assets/rd/tile_2048.webp',
    'oyun-futoshiki': 'assets/rd/tile_futoshiki.webp',
    'oyun-nonogram': 'assets/rd/tile_nonogram.webp',
  },
  detailArt: {'oyun-sudoku': 'assets/rd/detail_sudoku.webp'},
  homeGames: ['oyun-sudoku', 'oyun-kakuro', 'oyun-2048', 'oyun-futoshiki', 'oyun-nonogram'],
  icons: {'hub': 'assets/rd/ic_hub.png'},
  sizes: {'tile': 286 / 282, 'detail': 571 / 405, 'special': 200, 'trophy': 180},
);

const _eslestirmeArt = RdKit(
  heroWrap: true,
  pagerGames: ['oyun-uclu-birlestirme', 'oyun-tas-cikarma'],
  font: 'RdFira',
  // Referans kahraman kartı (646x367): yazı solda, kalp/mücevher sağda.
  heroAspect: 646 / 367,
  heroArt: 0.52,
  logo: 'assets/rd/logo.webp',
  logoAspect: 186 / 146,
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  selectArt: 'assets/rd/map.webp',
  avatar: 'assets/rd/avatar.webp',
  tiles: {
    'oyun-uclu-eslestirme': 'assets/rd/tile_uclu.webp',
    'oyun-mucevher-degistirme': 'assets/rd/tile_mucevher.webp',
    'oyun-mahjong-solitaire': 'assets/rd/tile_mahjong.webp',
    'oyun-renk-doldurma': 'assets/rd/tile_renk.webp',
    'oyun-tas-eslestirme': 'assets/rd/tile_tas.webp',
    'oyun-meyve-birlestirme': 'assets/rd/tile_meyve.webp',
  },
  detailArt: {'oyun-uclu-eslestirme': 'assets/rd/detail_uclu.webp'},
  homeGames: ['oyun-uclu-eslestirme', 'oyun-mucevher-degistirme', 'oyun-mahjong-solitaire', 'oyun-renk-doldurma', 'oyun-tas-eslestirme'],
  icons: {'hub': 'assets/rd/ic_hub.png'},
  sizes: {'tile': 322 / 288, 'detail': 646 / 567, 'special': 170, 'trophy': 220},
);

// ---------------------------------------------------------------- ortak metin

const _tPlay = T('Oyna', 'Play');
const _tOpen = T('Aç', 'Open');
const _tTutorial = T('Nasıl Oynanır', 'How to Play');
const _tStats = T('İstatistik', 'Stats');
const _tAch = T('Başarımlar', 'Achievements');
const _tSettings = T('Ayarlar', 'Settings');
const _tHistory = T('Oyun Geçmişi', 'Play History');
const _tNotif = T('Bildirimler', 'Notifications');
const _tAbout = T('Hakkında', 'About');
const _tRecent = T('Son Açılanlar', 'Recently Opened');
const _tRecentPlayed = T('Son Oynananlar', 'Recently Played');
const _tSaved = T('Kaydedilenler', 'Saved');
const _tAll = T('Tümü', 'All');
const _tGames = T('Oyunlar', 'Games');
const _tMyGames = T('Oyunlarım', 'My Games');
const _tSavedGames = T('Kayıtlı Oyunlar', 'Saved Games');
const _tDailyMissions = T('Günlük Görevler', 'Daily Missions');
const _tFindAll = T('Tüm oyunları keşfet', 'Discover all games');

const _gold = [Color(0xFFFFE04A), Color(0xFFF7B500)];
const _onGold = Color(0xFF3A2400);

/// 22 merkezin tasarımı.
final Map<String, RdDesign> rdDesigns = {
  for (final d in _designs) d.hubId: d,
};

RdDesign? rdDesignFor(String hubId) => rdDesigns[hubId];

const List<RdDesign> _designs = [
  // 01 Blok Oyunları
  RdDesign(
    hubId: 'merkez-blok-oyunlari',
    p: RdPalette(
      bg: [Color(0xFF2E0F58), Color(0xFF1C063B), Color(0xFF2A0C52)],
      card: [Color(0xFF4A1F8A), Color(0xFF2C0E5C)],
      border: Color(0xFF9B6BFF),
      button: _gold,
      onButton: _onGold,
      active: Color(0xFFF7C007),
      accent: Color(0xFF3BE07A),
      hero: [Color(0xFF6A2BC8), Color(0xFF3A1280)],
    ),
    icon: Icons.view_quilt_rounded,
    splashSub: T('', ''),
    top: [RdTop.crown, RdTop.bell],
    home: RdHome.grid3quick,
    quickTitle: T('Hızlı Oyunlar', 'Quick Games'),
    explore: RdExplore.list,
    exploreSub: T('Yeni oyunlar keşfet', 'Discover new games'),
    chips: [RdChip(T('Bulmaca', 'Puzzle'), 0), RdChip(T('Klasik', 'Classic'), 1), RdChip(T('Strateji', 'Strategy'), 2), RdChip(T('3B', '3D'), 3)],
    detailBoxes: [
      RdBox(Icons.all_inclusive_rounded, T('Sınırsız Oyun', 'Endless Play'), RdAct.endless),
      RdBox(Icons.bar_chart_rounded, T('Seviye Modu', 'Level Mode'), RdAct.levels),
      RdBox(Icons.workspace_premium_rounded, T('Zorlu Bölümler', 'Hard Levels'), RdAct.achievements),
    ],
    select: RdSelect.levels,
    selectTitle: T('Seviye Seç', 'Select Level'),
    resultHead: T('Tur Sonucu', 'Round Result'),
    resultBanner: T('Harika!', 'Great!'),
    special: RdSpecial.missions,
    specialTitle: _tDailyMissions,
    specialSub: T('Günlük Görevleri Tamamla, Ödülünü Al!', 'Complete daily missions, claim your reward!'),
    specialIcon: Icons.event_note_rounded,
    tabs: [(RdTab.saved, _tMyGames), (RdTab.recent, _tRecentPlayed)],
    stats: [RdStat.completed, RdStat.stars, RdStat.streak],
    menu: [
      (RdMenu.stats, T('Tamamlanan Bölümler', 'Completed Levels')),
      (RdMenu.history, _tHistory),
      (RdMenu.achievements, T('Kazanılan Yıldızlar', 'Stars Earned')),
      (RdMenu.settings, _tSettings),
    ],
    art: _blokArt,
  ),
  // 02 Kart Oyunları
  RdDesign(
    hubId: 'merkez-kart-oyunlari',
    p: RdPalette(
      bg: [Color(0xFF0B4022), Color(0xFF02190C), Color(0xFF001909)],
      card: [Color(0xFF16592E), Color(0xFF0A3318)],
      border: Color(0xFFD4AF37),
      button: _gold,
      onButton: _onGold,
      active: Color(0xFFFFDC05),
      sub: Color(0xFFCFE3C8),
      accent: Color(0xFF44D46A),
      hero: [Color(0xFF1C6B36), Color(0xFF0A3A1C)],
    ),
    icon: Icons.style_rounded,
    splashSub: T('Kart Oyunları Merkezi', 'Card Games Hub'),
    top: [RdTop.crown, RdTop.bell],
    home: RdHome.grid4wide,
    exploreSub: T('Tüm kart oyunlarını keşfet', 'Discover all card games'),
    chips: [RdChip(T('Soliter', 'Solitaire'), 0), RdChip(T('Klasik', 'Classic'), 1), RdChip(T('Zeka', 'Brain'), 5), RdChip(T('Hızlı', 'Fast'), 4), RdChip(T('Aile', 'Family'), 2), RdChip(T('Remi', 'Rummy'), 3)],
    detailBoxes: [
      RdBox(Icons.menu_book_rounded, _tTutorial, RdAct.tutorial),
      RdBox(Icons.bar_chart_rounded, _tStats, RdAct.stats),
      RdBox(Icons.emoji_events_rounded, _tAch, RdAct.achievements),
    ],
    select: RdSelect.difficulty,
    selectTitle: T('Oyun Modu', 'Game Mode'),
    selectSub: T('Oyun modunu seç', 'Choose a game mode'),
    resultHead: T('El Sonucu', 'Hand Result'),
    resultBanner: T('Tebrikler!', 'Congratulations!'),
    special: RdSpecial.daily,
    specialTitle: T('Günlük Dağıtım', 'Daily Deal'),
    specialSub: T('Her gün yeni bir kart mücadelesi', 'A new card challenge every day'),
    specialIcon: Icons.calendar_month_rounded,
    collectionSub: T('Kaydettiğiniz oyunlar ve içerikler', 'Your saved games and items'),
    tabs: [(RdTab.all, _tAll), (RdTab.saved, _tGames), (RdTab.themes, T('Arka Plan', 'Backgrounds')), (RdTab.cards, T('Kart Yüzü', 'Card Faces'))],
    stats: [RdStat.level, RdStat.completed, RdStat.streak],
    menu: [(RdMenu.settings, _tSettings), (RdMenu.theme, T('Görünüm', 'Appearance')), (RdMenu.notifications, _tNotif)],
    kit: _kartKit,
  ),
  // 03 Masa Oyunları
  RdDesign(
    hubId: 'merkez-masa-oyunlari',
    p: RdPalette(
      bg: [Color(0xFF1E1530), Color(0xFF0B0C22), Color(0xFF080915)],
      card: [Color(0xFF2A2440), Color(0xFF14122A)],
      border: Color(0xFFC9A35E),
      button: [Color(0xFFFFD54A), Color(0xFFF2A81D)],
      onButton: _onGold,
      active: Color(0xFFFDD315),
      sub: Color(0xFFD6CDB8),
      accent: Color(0xFFFFC83A),
      hero: [Color(0xFF3A2A40), Color(0xFF16122A)],
    ),
    icon: Icons.castle_rounded,
    splashSub: T('Klasik masa oyunları tek uygulamada', 'Classic board games in one app'),
    home: RdHome.big2small3,
    exploreSub: T('Masa oyunlarını keşfet, favorine ekle', 'Discover board games, add favourites'),
    chips: [RdChip(T('Strateji', 'Strategy'), 0), RdChip(T('Klasik', 'Classic'), 2), RdChip(T('Mantık', 'Logic'), 1), RdChip(T('Taş', 'Tiles'), 3), RdChip(T('Spor', 'Sports'), 4)],
    detailBoxes: [
      RdBox(Icons.workspace_premium_rounded, T('Klasik Oyun', 'Classic Game'), RdAct.levels),
      RdBox(Icons.extension_rounded, T('Bulmaca', 'Puzzle'), RdAct.daily),
      RdBox(Icons.school_rounded, T('Alıştırma', 'Practice'), RdAct.tutorial),
    ],
    select: RdSelect.opponent,
    selectTitle: T('Rakip Seç', 'Choose Opponent'),
    selectSub: T('Rakibini belirle', 'Pick your opponent'),
    selectGo: T('Oynamaya Başla', 'Start Playing'),
    resultHead: T('Maç Sonucu', 'Match Result'),
    resultBanner: T('Kazandın!', 'You Won!'),
    special: RdSpecial.game,
    specialTitle: T('Satranç Bulmacaları', 'Chess Puzzles'),
    specialSub: T('Hamleleri bul, taktiklerini geliştir.', 'Find the moves, sharpen your tactics.'),
    specialIcon: Icons.extension_rounded,
    specialGame: 'oyun-satranc-bulmacalari',
    collectionSub: T('Kaydettiğin oyunlar ve içerikler', 'Your saved games and items'),
    tabs: [(RdTab.all, _tGames), (RdTab.sections, T('Bulmacalar', 'Puzzles')), (RdTab.saved, T('Favoriler', 'Favourites'))],
    stats: [RdStat.played, RdStat.completed, RdStat.stars, RdStat.level],
    menu: [(RdMenu.history, _tHistory), (RdMenu.achievements, _tAch), (RdMenu.settings, _tSettings)],
    art: _masaArt,
  ),
  // 04 Bulmaca ve Sayı (açık tema)
  RdDesign(
    hubId: 'merkez-bulmaca-oyunlari',
    tint: RdTint.strong,
    p: RdPalette(
      bg: [Color(0xFFFDFAF9), Color(0xFFF8F3F6), Color(0xFFF4EEF6)],
      splash: [Color(0xFF3A2AA8), Color(0xFF2A1B7A), Color(0xFF1B1350)],
      card: [Color(0xFFFFFFFF), Color(0xFFF7F4FC)],
      border: Color(0xFFE5DFEE),
      button: [Color(0xFFFFD83B), Color(0xFFFEB801)],
      onButton: Color(0xFF2C146C),
      active: Color(0xFF077CFE),
      text: Color(0xFF2C146C),
      sub: Color(0xFF6B5C8E),
      cardText: Color(0xFF2C146C),
      accent: Color(0xFF5B3FD1),
      hero: [Color(0xFF3B5BF0), Color(0xFF6A3BD8)],
    ),
    icon: Icons.grid_on_rounded,
    iconColor: Color(0xFF2F6BFF),
    splashSub: T('Bulmaca Oyunları Merkezi', 'Puzzle Games Hub'),
    italic: true,
    explore: RdExplore.featuredCats,
    chips: [RdChip(T('Sayı', 'Number'), 0), RdChip(T('Mantık', 'Logic'), 1), RdChip(T('Sırala', 'Sort'), 2), RdChip(T('Klasik', 'Classic'), 3)],
    detailBoxes: [
      RdBox(Icons.school_rounded, _tTutorial, RdAct.tutorial),
      RdBox(Icons.bar_chart_rounded, T('İstatistik Özeti', 'Stats Summary'), RdAct.stats),
      RdBox(Icons.emoji_events_rounded, _tAch, RdAct.achievements),
    ],
    select: RdSelect.difficulty,
    selectTitle: T('Zorluk Seç', 'Select Difficulty'),
    selectSub: T('Zorluk seviyesini belirle.', 'Choose the difficulty level.'),
    resultHead: T('Sonuç', 'Result'),
    resultBanner: T('Bulmaca Tamamlandı!', 'Puzzle Complete!'),
    special: RdSpecial.daily,
    specialTitle: T('Günün Bulmacası', 'Puzzle of the Day'),
    specialSub: T('Her gün yenilenen özel bulmacayı çöz, koleksiyonuna ekle.', 'Solve the special daily puzzle and add it to your collection.'),
    specialIcon: Icons.calendar_month_rounded,
    tabs: [(RdTab.saved, T('Kayıtlılar', 'Saved')), (RdTab.recent, _tRecent)],
    stats: [RdStat.completed, RdStat.best, RdStat.streak],
    menu: [
      (RdMenu.achievements, _tAch),
      (RdMenu.stats, T('İstatistikler', 'Statistics')),
      (RdMenu.history, _tHistory),
      (RdMenu.settings, _tSettings),
      (RdMenu.theme, T('Tema', 'Theme')),
    ],
    art: _bulmacaArt,
  ),
  // 05 Eşleştir ve Sırala
  RdDesign(
    hubId: 'merkez-eslestirme-oyunlari',
    tint: RdTint.strong,
    p: RdPalette(
      bg: [Color(0xFF6E1446), Color(0xFF8E2262), Color(0xFFB23C78)],
      card: [Color(0xFFFFEAF2), Color(0xFFFCD3E3)],
      border: Color(0xFFFFB3D1),
      button: [Color(0xFFFFE04A), Color(0xFFFDBE0A)],
      onButton: Color(0xFF5A1040),
      active: Color(0xFFFFD33A),
      sub: Color(0xFFFFD6E8),
      cardText: Color(0xFF5D144C),
      accent: Color(0xFF3BC46A),
      hero: [Color(0xFFB0307A), Color(0xFF6E1446)],
    ),
    icon: Icons.favorite_rounded,
    iconColor: Color(0xFFFF4F9A),
    splashSub: T('Eşleştir, sırala, kazan!', 'Match, sort, win!'),
    top: [RdTop.crown, RdTop.bell],
    explore: RdExplore.list,
    exploreSub: T('Yeni oyunları keşfet', 'Discover new games'),
    chips: [RdChip(T('Eşleştir', 'Match'), 0), RdChip(T('Mahjong', 'Mahjong'), 1), RdChip(T('Sırala', 'Sort'), 2), RdChip(T('Hafıza', 'Memory'), 3), RdChip(T('Hızlı', 'Quick'), 4)],
    detailBoxes: [
      RdBox(Icons.format_list_numbered_rounded, T('Bölümler', 'Levels'), RdAct.levels),
      RdBox(Icons.help_outline_rounded, _tTutorial, RdAct.tutorial),
      RdBox(Icons.card_giftcard_rounded, T('Ödüller', 'Rewards'), RdAct.achievements),
    ],
    select: RdSelect.map,
    selectTitle: T('Bölüm Haritası', 'Level Map'),
    resultHead: T('Sonuç', 'Result'),
    resultBanner: T('Bölüm Tamamlandı!', 'Level Complete!'),
    special: RdSpecial.missions,
    specialTitle: T('Günlük Hedefler', 'Daily Goals'),
    specialSub: T('Günlük görevlerini tamamla, ödülleri kazan!', 'Complete your daily missions and win rewards!'),
    specialIcon: Icons.event_available_rounded,
    collectionSub: T('Kaydettiğin oyunlar ve içerikler', 'Your saved games and items'),
    tabs: [(RdTab.saved, _tGames), (RdTab.themes, T('Temalar', 'Themes')), (RdTab.achievements, T('Rozetler', 'Badges'))],
    stats: [RdStat.level, RdStat.completed, RdStat.achievements, RdStat.streak],
    menu: [(RdMenu.history, _tHistory), (RdMenu.achievements, _tAch), (RdMenu.settings, _tSettings)],
    art: _eslestirmeArt,
  ),
  // 06 Arcade Klasikleri
  RdDesign(
    hubId: 'merkez-arcade-klasikleri',
    art: rdArcadeArt,
    p: RdPalette(
      bg: [Color(0xFF2E0E62), Color(0xFF150545), Color(0xFF0D042C)],
      card: [Color(0xFF3A1A7A), Color(0xFF1E0A4E)],
      border: Color(0xFF8A5CFF),
      button: [Color(0xFFFFD23A), Color(0xFFFBAB09)],
      onButton: _onGold,
      active: Color(0xFFFDD413),
      accent: Color(0xFF3BC4FF),
      hero: [Color(0xFF3A1490), Color(0xFF1A0850)],
    ),
    icon: Icons.videogame_asset_rounded,
    splashSub: T('Klasik arcade oyunları tek uygulamada!', 'Classic arcade games in one app!'),
    top: [RdTop.search, RdTop.bell],
    home: RdHome.grid4wide,
    exploreSub: T('Arcade klasiklerini keşfet', 'Discover arcade classics'),
    chips: [RdChip(T('Aksiyon', 'Action'), 0), RdChip(T('Koşu', 'Run'), 1), RdChip(T('Spor', 'Sports'), 2), RdChip(T('Beceri', 'Skill'), 3), RdChip(T('Nişan', 'Aim'), 4), RdChip(T('Labirent', 'Maze'), 5)],
    detailBoxes: [
      RdBox(Icons.person_rounded, T('Tek Oyuncu', 'Single Player'), RdAct.levels),
      RdBox(Icons.track_changes_rounded, T('Beceri', 'Skill'), RdAct.endless),
      RdBox(Icons.layers_rounded, T('Seviye', 'Level'), RdAct.stats),
    ],
    select: RdSelect.levels,
    selectTitle: T('Seviye Seç', 'Select Level'),
    resultHead: T('Tur Sonucu', 'Round Result'),
    resultBanner: T('Seviye Tamamlandı!', 'Level Complete!'),
    special: RdSpecial.missions,
    specialTitle: _tDailyMissions,
    specialSub: T('Oyna, görevleri tamamla, ödülleri kazan.', 'Play, complete missions, win rewards.'),
    specialIcon: Icons.calendar_month_rounded,
    collectionSub: T('Oyunların ve ilerlemelerin', 'Your games and progress'),
    tabs: [(RdTab.saved, _tMyGames), (RdTab.recent, _tRecentPlayed)],
    stats: [RdStat.played, RdStat.completed, RdStat.best],
    menu: [(RdMenu.history, T('Geçmiş', 'History')), (RdMenu.settings, _tSettings), (RdMenu.notifications, _tNotif), (RdMenu.sound, T('Ses', 'Sound'))],
  ),
  // 07 Kelime Oyunları
  RdDesign(
    hubId: 'merkez-kelime-oyunlari',
    art: rdKelimeArt,
    p: RdPalette(
      bg: [Color(0xFF1F4BC0), Color(0xFF173296), Color(0xFF12227A)],
      card: [Color(0xFFFFF8EE), Color(0xFFFBE7CF)],
      border: Color(0xFFFFE2B8),
      button: [Color(0xFFFFA43A), Color(0xFFF2781E)],
      onButton: Colors.white,
      active: Color(0xFFFF9A2E),
      sub: Color(0xFFD7E2FF),
      cardText: Color(0xFF1D2A6B),
      accent: Color(0xFFFF9A2E),
      hero: [Color(0xFF2E6AE0), Color(0xFF1B3FA6)],
      floor: Color(0xFFFAE6D9),
    ),
    icon: Icons.abc_rounded,
    iconColor: Color(0xFFFFB13A),
    splashSub: T('Kelime Oyunları Merkezi', 'Word Games Hub'),
    top: [RdTop.bell, RdTop.crown],
    chips: [RdChip(T('Klasik', 'Classic'), 0), RdChip(T('Bul', 'Find'), 1), RdChip(T('Tahmin', 'Guess'), 2), RdChip(T('Hızlı', 'Fast'), 3), RdChip(T('Anlam', 'Meaning'), 4), RdChip(T('Rakip', 'Rival'), 5)],
    detailBoxes: [
      RdBox(Icons.lightbulb_rounded, T('İpucu', 'Hints'), RdAct.tutorial),
      RdBox(Icons.signal_cellular_alt_rounded, T('Aşamalı', 'Stages'), RdAct.levels),
      RdBox(Icons.bolt_rounded, T('Hızlı', 'Fast'), RdAct.endless),
    ],
    select: RdSelect.gameList,
    selectTitle: T('Kelime Paketi', 'Word Pack'),
    resultHead: T('Sonuç', 'Result'),
    resultBanner: T('Tebrikler!', 'Congratulations!'),
    special: RdSpecial.daily,
    specialTitle: T('Günün Bulmacası', 'Puzzle of the Day'),
    specialSub: T('Her gün yeni bir kelime mücadelesi!', 'A new word challenge every day!'),
    specialIcon: Icons.calendar_month_rounded,
    tabs: [(RdTab.saved, _tSavedGames), (RdTab.recent, _tRecent)],
    profileTag: T('Kelime Ustası', 'Word Master'),
    stats: [RdStat.completed, RdStat.stars, RdStat.streak],
    menu: [(RdMenu.history, _tHistory), (RdMenu.achievements, _tAch), (RdMenu.favorites, _tSavedGames), (RdMenu.settings, _tSettings)],
  ),
  // 08 Zihin Antrenmanı
  RdDesign(
    hubId: 'merkez-zihin-antrenmani',
    art: rdZihinArt,
    p: RdPalette(
      bg: [Color(0xFF07364A), Color(0xFF011C24), Color(0xFF00141C)],
      card: [Color(0xFF0E4A5E), Color(0xFF07303E)],
      border: Color(0xFF2FD3A0),
      button: [Color(0xFFD2FF3A), Color(0xFFA6E800)],
      onButton: Color(0xFF0A2A10),
      active: Color(0xFFCFE513),
      sub: Color(0xFFBFE3DA),
      accent: Color(0xFFB8F03A),
      hero: [Color(0xFF125A6E), Color(0xFF07303E)],
    ),
    icon: Icons.psychology_rounded,
    iconColor: Color(0xFF2FE0A0),
    splashSub: T('Her gün zihnini çalıştır', 'Train your mind every day'),
    top: [RdTop.bell, RdTop.gift],
    chips: [RdChip(T('Hafıza', 'Memory'), 1), RdChip(T('Dikkat', 'Focus'), 2), RdChip(T('Mantık', 'Logic'), 3), RdChip(T('Hız', 'Speed'), 2)],
    detailBoxes: [
      RdBox(Icons.track_changes_rounded, T('Hafıza', 'Memory'), RdAct.tutorial),
      RdBox(Icons.view_in_ar_rounded, T('Görselleştirme', 'Visualise'), RdAct.levels),
      RdBox(Icons.bar_chart_rounded, T('Pekiştirme', 'Reinforce'), RdAct.stats),
    ],
    select: RdSelect.gameList,
    selectTitle: T('Egzersiz Seç', 'Choose Exercise'),
    selectGo: T('Egzersize Başla', 'Start Exercise'),
    resultHead: T('Egzersiz Sonucu', 'Exercise Result'),
    resultBanner: T('Başarılı!', 'Well Done!'),
    special: RdSpecial.program,
    specialTitle: T('Günlük Program', 'Daily Program'),
    specialSub: T('Beyin antrenmanına devam et', 'Keep up your brain training'),
    specialIcon: Icons.calendar_month_rounded,
    tabs: [(RdTab.saved, _tSavedGames), (RdTab.recent, _tRecent)],
    stats: [RdStat.streak, RdStat.completed, RdStat.achievements],
    menu: [(RdMenu.history, T('Egzersiz Geçmişi', 'Exercise History')), (RdMenu.stats, T('Gelişim Raporu', 'Progress Report')), (RdMenu.settings, _tSettings)],
  ),
  // 09 Bilgi Yarışması
  RdDesign(
    hubId: 'merkez-bilgi-yarismasi',
    art: rdBilgiArt,
    p: RdPalette(
      bg: [Color(0xFF3E0E62), Color(0xFF200760), Color(0xFF0B0331)],
      card: [Color(0xFF4A1A9A), Color(0xFF2A0C6A)],
      border: Color(0xFF9B6BFF),
      button: [Color(0xFFFFE04A), Color(0xFFFCC105)],
      onButton: _onGold,
      active: Color(0xFFFEE501),
      accent: Color(0xFF3BE07A),
      hero: [Color(0xFF5A1AAE), Color(0xFF2A0C6A)],
    ),
    icon: Icons.school_rounded,
    splashSub: T('Bilgini yarıştır', 'Put your knowledge to the test'),
    splashBoxes: [
      RdBox(Icons.emoji_events_rounded, T('Bilgi', 'Knowledge')),
      RdBox(Icons.bolt_rounded, T('Hız', 'Speed')),
      RdBox(Icons.groups_rounded, T('Rekabet', 'Rivalry')),
    ],
    explore: RdExplore.list,
    exploreSub: T('Oyunları keşfet, favorilerini ekle', 'Discover games, add favourites'),
    chips: [RdChip(T('Genel', 'General'), 0), RdChip(T('Dünya', 'World'), 1), RdChip(T('Bilim', 'Science'), 2), RdChip(T('Spor', 'Sports'), 3)],
    detailBoxes: [
      RdBox(Icons.menu_book_rounded, T('Çeşitli Konular', 'Many Topics'), RdAct.tutorial),
      RdBox(Icons.bolt_rounded, T('Hızlı Tempo', 'Fast Pace'), RdAct.endless),
      RdBox(Icons.sentiment_satisfied_alt_rounded, T('Eğlenceli Sorular', 'Fun Questions'), RdAct.stats),
    ],
    select: RdSelect.sectionGrid,
    selectTitle: T('Kategori Seç', 'Choose Category'),
    selectSub: T('Oynamak istediğin kategoriyi belirle', 'Choose the category you want to play'),
    selectGo: T('Seç ve Oyna', 'Choose and Play'),
    resultHead: T('Yarışma Sonucu', 'Quiz Result'),
    resultBanner: T('Tebrikler!', 'Congratulations!'),
    special: RdSpecial.game,
    specialTitle: T('Bilgi Düellosu', 'Quiz Duel'),
    specialSub: T('Rakibinle eş zamanlı cevapla, bilgine öne geç!', 'Answer at the same time as your rival and pull ahead!'),
    specialIcon: Icons.flash_on_rounded,
    specialGame: 'oyun-bilgi-duellosu',
    collectionSub: T('Kazandığın rozetler ve sana özel içerikler', 'Your badges and personal items'),
    tabs: [(RdTab.all, _tAll), (RdTab.achievements, T('Rozetler', 'Badges')), (RdTab.recent, _tRecent)],
    profileTag: T('Bilgi Meraklısı', 'Trivia Fan'),
    stats: [RdStat.level, RdStat.played, RdStat.achievements],
    menu: [(RdMenu.notifications, T('Bildirim Ayarları', 'Notification Settings')), (RdMenu.sound, T('Ses ve Müzik', 'Sound & Music')), (RdMenu.theme, T('Görünüm', 'Appearance')), (RdMenu.help, T('Yardım', 'Help'))],
  ),
  // 10 Müzik ve Ritim
  RdDesign(
    hubId: 'merkez-muzik-ve-ritim',
    art: rdMuzikArt,
    p: RdPalette(
      bg: [Color(0xFF2A0E5E), Color(0xFF17073E), Color(0xFF120739)],
      card: [Color(0xFF461680), Color(0xFF260A55)],
      border: Color(0xFFB04DFF),
      button: [Color(0xFFFFD23A), Color(0xFFFDA701)],
      onButton: _onGold,
      active: Color(0xFFFBDF0C),
      accent: Color(0xFF3BE07A),
      hero: [Color(0xFF5A1AAE), Color(0xFF2A0C6A)],
    ),
    icon: Icons.music_note_rounded,
    iconColor: Color(0xFFFF5FD2),
    splashSub: T('Müzik ve Ritim Merkezi', 'Music & Rhythm Hub'),
    exploreSub: T('Müzik ve ritim oyunlarını keşfet', 'Discover music and rhythm games'),
    chips: [RdChip(T('Her Gün', 'Daily'), 0), RdChip(T('Ritim', 'Rhythm'), 1), RdChip(T('Eğitici', 'Learn'), 2)],
    detailBoxes: [
      RdBox(Icons.grid_view_rounded, T('Ritim', 'Rhythm'), RdAct.endless),
      RdBox(Icons.music_note_rounded, T('Nota', 'Notes'), RdAct.tutorial),
      RdBox(Icons.bar_chart_rounded, T('Refleks', 'Reflex'), RdAct.stats),
      RdBox(Icons.school_rounded, T('Eğitici', 'Learn'), RdAct.achievements),
    ],
    select: RdSelect.gameList,
    selectTitle: T('Ezgi Seç', 'Choose a Tune'),
    resultHead: T('Ritim Sonucu', 'Rhythm Result'),
    resultBanner: T('Harika!', 'Great!'),
    resultIcon: Icons.star_rounded,
    special: RdSpecial.game,
    specialTitle: T('Günlük Ritim', 'Daily Rhythm'),
    specialSub: T('Her gün yeni bir ritim meydan okuması', 'A new rhythm challenge every day'),
    specialIcon: Icons.calendar_month_rounded,
    specialGame: 'oyun-gunluk-ritim',
    tabs: [(RdTab.saved, _tGames), (RdTab.recent, _tRecent), (RdTab.achievements, T('Rozetler', 'Badges'))],
    stats: [RdStat.played, RdStat.achievements, RdStat.level],
    menu: [(RdMenu.history, T('Ritim Geçmişi', 'Rhythm History')), (RdMenu.achievements, T('Başarılar', 'Achievements')), (RdMenu.settings, _tSettings)],
  ),
  // 11 Parti ve Aile
  RdDesign(
    hubId: 'merkez-parti-ve-aile',
    art: rdPartiArt,
    italic: false,
    p: RdPalette(
      bg: [Color(0xFF3E0A4C), Color(0xFF2A0438), Color(0xFF22032E)],
      card: [Color(0xFF6E1A6E), Color(0xFF420A4C)],
      border: Color(0xFFD45CC8),
      button: [Color(0xFFFFB43A), Color(0xFFFC8A06)],
      onButton: Colors.white,
      active: Color(0xFFFFB43A),
      sub: Color(0xFFF2D2EA),
      accent: Color(0xFFFFB43A),
      hero: [Color(0xFF8A2A86), Color(0xFF4A0C52)],
    ),
    icon: Icons.celebration_rounded,
    iconColor: Color(0xFFFF7AD9),
    splashSub: T('Aile ve Arkadaşlarla Eğlenceli Parti Oyunları', 'Fun party games with family and friends'),
    title: RdTitle.home,
    chips: [RdChip(T('Anlat', 'Describe'), 0), RdChip(T('Roller', 'Roles'), 1), RdChip(T('Aile', 'Family'), 2), RdChip(T('Sohbet', 'Talk'), 3), RdChip(T('Mini', 'Mini'), 4)],
    detailBoxes: [
      RdBox(Icons.theater_comedy_rounded, T('Anlat', 'Describe'), RdAct.tutorial),
      RdBox(Icons.groups_rounded, T('Takımın tahmin etsin', 'Your team guesses'), RdAct.versus),
      RdBox(Icons.emoji_events_rounded, T('Turlarda puan kazan', 'Score in rounds'), RdAct.stats),
    ],
    select: RdSelect.players,
    selectTitle: T('Takımları Kur', 'Set Up Teams'),
    selectSub: T('Oyun için takımları oluştur.', 'Create the teams for the game.'),
    selectGo: T('Başlat', 'Start'),
    resultHead: T('Tur Puanları', 'Round Scores'),
    resultBanner: T('Tur Tamamlandı!', 'Round Complete!'),
    special: RdSpecial.tournament,
    specialTitle: T('Aile Turnuvası', 'Family Tournament'),
    specialSub: T('Aile boyu rekabet, eğlence ve sürpriz oyunlarla turnuva heyecanı!', 'Family-wide rivalry, fun and surprise games!'),
    specialIcon: Icons.emoji_events_rounded,
    tabs: [(RdTab.saved, _tGames), (RdTab.sections, T('Listeler', 'Lists'))],
    stats: [RdStat.played, RdStat.completed, RdStat.days],
    menu: [(RdMenu.notifications, _tNotif), (RdMenu.settings, T('Oyun Ayarları', 'Game Settings')), (RdMenu.about, _tAbout)],
  ),
  // 12 Özgün Oyunlar
  RdDesign(
    hubId: 'merkez-ozgun-oyunlar',
    art: rdOzgunArt,
    italic: false,
    p: RdPalette(
      bg: [Color(0xFF102A40), Color(0xFF08182A), Color(0xFF04101F)],
      card: [Color(0xFF173A52), Color(0xFF0C2234)],
      border: Color(0xFFC9A35E),
      button: [Color(0xFFFFD047), Color(0xFFF3A21B)],
      onButton: Color(0xFF1A1200),
      active: Color(0xFFF2C14E),
      sub: Color(0xFFE3D3AB),
      accent: Color(0xFF2FC4C0),
      hero: [Color(0xFF1C4A66), Color(0xFF0C2234)],
    ),
    icon: Icons.local_florist_rounded,
    iconColor: Color(0xFFE0533D),
    splashSub: T("Anadolu'nun ilhamıyla özgün oyunlar", 'Original games inspired by Anatolia'),
    chips: [RdChip(T('El Sanatı', 'Crafts'), 1), RdChip(T('Kültür', 'Culture'), 2), RdChip(T('Mantık', 'Logic'), 3), RdChip(T('Mekanizma', 'Mechanics'), 4)],
    detailBoxes: [
      RdBox(Icons.water_drop_rounded, T('Nasıl Oynanır', 'How to Play'), RdAct.tutorial, Color(0xFFE0533D)),
      RdBox(Icons.straighten_rounded, T('Desen Ver', 'Patterns'), RdAct.select),
      RdBox(Icons.image_rounded, T('Eserlerim', 'My Works'), RdAct.collection),
    ],
    select: RdSelect.themes,
    selectTitle: T('Desen Seç', 'Choose a Pattern'),
    selectGo: T('Seç', 'Select'),
    resultHead: T('Eser Önizlemesi', 'Work Preview'),
    resultBanner: T('Eser Tamamlandı', 'Work Complete'),
    special: RdSpecial.gallery,
    specialTitle: T('Atölye Galerisi', 'Workshop Gallery'),
    specialIcon: Icons.photo_library_rounded,
    tabs: [(RdTab.saved, _tGames), (RdTab.themes, T('Eserler', 'Works')), (RdTab.achievements, _tAch)],
    stats: [RdStat.played, RdStat.achievements],
    menu: [(RdMenu.settings, _tSettings), (RdMenu.notifications, _tNotif), (RdMenu.privacy, T('Veri ve Gizlilik', 'Data & Privacy'))],
  ),
  // 13 Boşta ve Simülasyon
  RdDesign(
    hubId: 'merkez-bosta-ve-simulasyon',
    art: rdBostaArt,
    italic: false,
    p: RdPalette(
      bg: [Color(0xFF1E3A10), Color(0xFF0A270A), Color(0xFF051B07)],
      card: [Color(0xFF24501C), Color(0xFF0F2E0E)],
      border: Color(0xFFC9A35E),
      button: [Color(0xFFFFE04A), Color(0xFFFEC800)],
      onButton: _onGold,
      active: Color(0xFFF7E019),
      sub: Color(0xFFE2D8A7),
      accent: Color(0xFF6AE04A),
      hero: [Color(0xFF6A4A26), Color(0xFF2A1C0E)],
    ),
    icon: Icons.precision_manufacturing_rounded,
    iconColor: Color(0xFFFFB13A),
    splashSub: T('Kur, üret, büyüt!', 'Build, produce, grow!'),
    title: RdTitle.home,
    top: [RdTop.gift, RdTop.bell],
    explore: RdExplore.list,
    chips: [RdChip(T('Atölye', 'Workshop'), 0), RdChip(T('Doğa', 'Nature'), 1), RdChip(T('Kasaba', 'Town'), 2), RdChip(T('Mutfak', 'Kitchen'), 3)],
    detailBoxes: [
      RdBox(Icons.summarize_rounded, T('Özet', 'Overview'), RdAct.tutorial),
      RdBox(Icons.factory_rounded, T('Üretim', 'Production'), RdAct.stats),
      RdBox(Icons.trending_up_rounded, T('Geliştirme', 'Upgrades'), RdAct.achievements),
    ],
    select: RdSelect.gameList,
    selectTitle: T('Atölye Seç', 'Choose Workshop'),
    selectSub: T('Oynayacağın atölyeyi seç', 'Choose the workshop to play'),
    selectGo: T('Seç ve Oyna', 'Choose and Play'),
    resultHead: T('Üretim Özeti', 'Production Summary'),
    resultBanner: T('Üretim Tamamlandı', 'Production Complete'),
    special: RdSpecial.missions,
    specialTitle: T('Sipariş Panosu', 'Order Board'),
    specialSub: T('Siparişleri tamamla, özel ödüller kazan.', 'Complete orders, win special rewards.'),
    specialIcon: Icons.assignment_rounded,
    tabs: [(RdTab.saved, _tGames), (RdTab.sections, T('Atölyeler', 'Workshops')), (RdTab.recent, _tRecent)],
    stats: [RdStat.level, RdStat.played, RdStat.completed],
    menu: [(RdMenu.achievements, _tAch), (RdMenu.missions, T('Görevler', 'Missions')), (RdMenu.history, T('Kayıtlar', 'Records')), (RdMenu.help, T('Yardım', 'Help'))],
  ),
  // 14 Strateji ve Roguelike
  RdDesign(
    hubId: 'merkez-strateji-ve-roguelike',
    art: rdStratejiArt,
    p: RdPalette(
      bg: [Color(0xFF3E1020), Color(0xFF210911), Color(0xFF17060D)],
      card: [Color(0xFF4A1828), Color(0xFF2A0C16)],
      border: Color(0xFFB0603A),
      button: [Color(0xFFFFD23A), Color(0xFFFA9F10)],
      onButton: _onGold,
      active: Color(0xFFEFAF05),
      sub: Color(0xFFE6CDB8),
      accent: Color(0xFFFFC83A),
      hero: [Color(0xFF5A2030), Color(0xFF2A0C16)],
    ),
    icon: Icons.shield_rounded,
    iconColor: Color(0xFFFFC83A),
    splashSub: T('Strateji ve Roguelike Merkezi', 'Strategy & Roguelike Hub'),
    splashBoxes: [
      RdBox(Icons.menu_book_rounded, T('Rehber', 'Guide')),
      RdBox(Icons.emoji_events_rounded, _tAch),
      RdBox(Icons.settings_rounded, _tSettings),
    ],
    title: RdTitle.home,
    explore: RdExplore.list,
    chips: [RdChip(T('Roguelike', 'Roguelike'), 0), RdChip(T('Strateji', 'Strategy'), 1), RdChip(T('Kur', 'Build'), 2)],
    detailBoxes: [
      RdBox(Icons.sports_martial_arts_rounded, T('Savaş', 'Battle'), RdAct.levels),
      RdBox(Icons.style_rounded, T('Seçim', 'Choice'), RdAct.tutorial),
      RdBox(Icons.inventory_2_rounded, T('Ödül', 'Reward'), RdAct.achievements),
    ],
    select: RdSelect.gameList,
    selectTitle: T('Sefer Seç', 'Choose Run'),
    selectGo: T('Seferi Başlat', 'Start Run'),
    resultHead: T('Sefer Sonucu', 'Run Result'),
    resultBanner: T('Sefer Sonucu', 'Run Result'),
    resultIcon: Icons.inventory_2_rounded,
    special: RdSpecial.tree,
    specialTitle: T('Ustalık Ağacı', 'Mastery Tree'),
    specialIcon: Icons.account_tree_rounded,
    tabs: [(RdTab.all, _tAll), (RdTab.saved, _tGames), (RdTab.themes, T('Eşyalar', 'Items')), (RdTab.achievements, T('Kartlar', 'Cards'))],
    stats: [RdStat.completed, RdStat.stars, RdStat.achievements, RdStat.played],
    menu: [(RdMenu.history, T('Geçmiş', 'History')), (RdMenu.settings, _tSettings)],
  ),
  // 15 Eğitici Çocuk Oyunları (çocuk merkezi, açık tema)
  RdDesign(
    hubId: 'merkez-egitici-ve-cocuk',
    art: rdEgiticiArt,
    italic: false,
    tint: RdTint.pastel,
    p: RdPalette(
      bg: [Color(0xFF4CC4FB), Color(0xFF9FDDFB), Color(0xFFD7F1FE)],
      card: [Color(0xFFFFFFFF), Color(0xFFF2F8FF)],
      border: Color(0xFFBFE4FA),
      button: [Color(0xFFFFE33A), Color(0xFFFFC800)],
      onButton: Color(0xFF123C8E),
      active: Color(0xFF1E6FE0),
      text: Color(0xFF0E3B7A),
      sub: Color(0xFF3A5C8A),
      cardText: Color(0xFF123C6E),
      accent: Color(0xFFFFB800),
      hero: [Color(0xFF2E8CF0), Color(0xFF1B5FC8)],
    ),
    icon: Icons.child_care_rounded,
    iconColor: Color(0xFFFFB800),
    splashSub: T('Öğren, oyna, keşfet!', 'Learn, play, discover!'),
    title: RdTitle.greet,
    top: [RdTop.crown, RdTop.bell],
    chips: [RdChip(T('Okuma', 'Reading'), 0), RdChip(T('Matematik', 'Math'), 1), RdChip(T('Sanat', 'Art'), 2), RdChip(T('Dünya', 'World'), 3), RdChip(T('Mantık', 'Logic'), 4)],
    detailBoxes: [
      RdBox(Icons.volume_up_rounded, T('Dinle', 'Listen'), RdAct.tutorial, Color(0xFF2E8CF0)),
      RdBox(Icons.edit_rounded, T('İzle', 'Watch'), RdAct.stats, Color(0xFFFFB800)),
      RdBox(Icons.sports_esports_rounded, T('Oyna', 'Play'), RdAct.levels, Color(0xFF8A5CFF)),
    ],
    select: RdSelect.learning,
    selectTitle: T('Öğrenme Alanı', 'Learning Area'),
    resultHead: T('Sonuç', 'Result'),
    resultBanner: T('Tebrikler!', 'Well Done!'),
    resultIcon: Icons.star_rounded,
    special: RdSpecial.album,
    specialTitle: T('Çıkartma Albümü', 'Sticker Album'),
    specialIcon: Icons.star_rounded,
    tabs: [(RdTab.saved, _tMyGames), (RdTab.recent, _tRecent)],
    stats: [RdStat.played, RdStat.stars],
    menu: [(RdMenu.history, T('Oynanan Oyunlar', 'Games Played')), (RdMenu.settings, _tSettings)],
    kids: true,
  ),
  // 16 Verimlilik
  RdDesign(
    hubId: 'merkez-verimlilik',
    p: RdPalette(
      bg: [Color(0xFF0D3F2A), Color(0xFF02221A), Color(0xFF001A12)],
      card: [Color(0xFF145238), Color(0xFF0A3324)],
      border: Color(0xFF2FBF6A),
      button: [Color(0xFFFFE04A), Color(0xFFFDCE03)],
      onButton: _onGold,
      active: Color(0xFF48F160),
      sub: Color(0xFFC6E6D2),
      accent: Color(0xFF48F160),
      hero: [Color(0xFF1C6A48), Color(0xFF0A3324)],
    ),
    icon: Icons.task_alt_rounded,
    iconColor: Color(0xFF48F160),
    splashSub: T('Planla, not al, takip et, daha fazlasını başar.', 'Plan, take notes, track and achieve more.'),
    splashBoxes: [
      RdBox(Icons.fact_check_rounded, T('Planla', 'Plan')),
      RdBox(Icons.edit_rounded, T('Not Al', 'Take Notes')),
      RdBox(Icons.bar_chart_rounded, T('Takip Et', 'Track')),
    ],
    explore: RdExplore.list,
    exploreSub: T('Verimlilik araçlarını keşfet.', 'Discover productivity tools.'),
    detailBoxes: [
      RdBox(Icons.edit_rounded, T('Hızlı Not', 'Quick Note')),
      RdBox(Icons.folder_rounded, T('Klasör', 'Folder')),
      RdBox(Icons.sell_rounded, T('Etiket', 'Tag')),
      RdBox(Icons.cloud_rounded, T('Yedekle', 'Backup')),
    ],
    play: _tOpen,
    select: RdSelect.categories,
    selectTitle: T('Klasörler', 'Folders'),
    selectGo: T('Seç', 'Select'),
    resultHead: T('Kaydedildi', 'Saved'),
    resultBanner: T('Kaydedildi', 'Saved'),
    resultIcon: Icons.verified_rounded,
    special: RdSpecial.today,
    specialTitle: T('Bugünkü Görevler', "Today's Tasks"),
    specialSub: T('Bugün yapılacaklarını yönet.', "Manage today's to-dos."),
    specialIcon: Icons.fact_check_rounded,
    collectionSub: T('Kaydettiğin içeriklere hızlıca ulaş.', 'Reach your saved items quickly.'),
    tabs: [(RdTab.all, _tAll), (RdTab.saved, _tSaved), (RdTab.recent, _tRecent)],
    stats: [RdStat.uses, RdStat.days, RdStat.favorites],
    menu: [(RdMenu.settings, _tSettings), (RdMenu.privacy, T('Yedekleme', 'Backup')), (RdMenu.notifications, _tNotif), (RdMenu.theme, T('Görünüm', 'Appearance'))],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      special: 'assets/rd/special.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      toolFallback: 'assets/rd/tool_generic.webp',
      hero: {'uyg-not-defteri': 'assets/rd/d_uyg-not-defteri.webp'},
      emblem: 'assets/rd/logo.webp',
      splashArtFirst: true,
      home: ['uyg-not-defteri', 'uyg-ses-kaydedici', 'uyg-pdf-goruntuleyici', 'uyg-yapilacaklar-listesi', 'uyg-zaman-takibi', 'uyg-belge-tarayici', 'uyg-aliskanlik-takibi'],
      // Referans ekranlarından kesilmiş araç çizimleri; diğer araçlar ortak
      // araç görselini (toolFallback) kullanır.
      tools: {
        'uyg-aliskanlik-takibi': 'assets/rd/t_uyg-aliskanlik-takibi.webp',
        'uyg-belge-tarayici': 'assets/rd/t_uyg-belge-tarayici.webp',
        'uyg-not-defteri': 'assets/rd/t_uyg-not-defteri.webp',
        'uyg-okuma-listesi': 'assets/rd/t_uyg-okuma-listesi.webp',
        'uyg-yapilacaklar-listesi': 'assets/rd/t_uyg-yapilacaklar-listesi.webp',
        'uyg-zaman-takibi': 'assets/rd/t_uyg-zaman-takibi.webp',
      },
      detail: {
        'uyg-not-defteri': 'assets/rd/d_uyg-not-defteri.webp',
      },
      icons: {
        'c:all': 'assets/rd/c_all.webp',
        'c:docs': 'assets/rd/c_docs.webp',
        'c:lists': 'assets/rd/c_lists.webp',
        'c:money': 'assets/rd/c_money.webp',
        'c:tasks': 'assets/rd/c_tasks.webp',
        'c:time': 'assets/rd/c_time.webp',
        'c:voice': 'assets/rd/c_voice.webp',
        'c:write': 'assets/rd/c_write.webp',
        'm:notifications': 'assets/rd/m_notifications.webp',
        'm:privacy': 'assets/rd/m_privacy.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'm:theme': 'assets/rd/m_theme.webp',
        'box0': 'assets/rd/box0.png',
        'box1': 'assets/rd/box1.png',
        'box2': 'assets/rd/box2.png',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
  // 17 Kişiselleştirme
  RdDesign(
    hubId: 'merkez-kisisellestirme',
    p: RdPalette(
      bg: [Color(0xFF3A0F66), Color(0xFF1B013D), Color(0xFF10042F)],
      card: [Color(0xFF4A1A8A), Color(0xFF26085A)],
      border: Color(0xFFB45CFF),
      button: [Color(0xFFFFC23A), Color(0xFFFF9A0C)],
      onButton: Colors.white,
      active: Color(0xFFFFC107),
      accent: Color(0xFFFFC107),
      hero: [Color(0xFF2A1A6A), Color(0xFF120A3A)],
    ),
    icon: Icons.layers_rounded,
    iconColor: Color(0xFFFF9A3C),
    splashSub: T('Cihazını tarzına göre özelleştir', 'Personalise your device your way'),
    splashBoxes: [
      RdBox(Icons.wallpaper_rounded, T('Duvar Kağıdı', 'Wallpaper')),
      RdBox(Icons.palette_rounded, T('Tema', 'Theme')),
      RdBox(Icons.apps_rounded, T('İkon', 'Icons')),
    ],
    top: [RdTop.search, RdTop.bell],
    home: RdHome.grid2wide,
    exploreSub: T('Yeni temalar, duvar kağıtları ve daha fazlası', 'New themes, wallpapers and more'),
    detailBoxes: [
      RdBox(Icons.all_inclusive_rounded, T('Hareketli', 'Animated')),
      RdBox(Icons.touch_app_rounded, T('Etkileşimli', 'Interactive')),
      RdBox(Icons.eco_rounded, T('Düşük Pil', 'Low Battery')),
    ],
    play: T('Uygula', 'Apply'),
    select: RdSelect.categories,
    selectTitle: T('Tema Seç', 'Choose Theme'),
    selectSub: T('Cihazının genel görünümünü değiştir', "Change your device's overall look"),
    selectGo: T('Seç', 'Select'),
    resultHead: T('Tema Önizlemesi', 'Theme Preview'),
    resultBanner: T('Tema Hazır', 'Theme Ready'),
    resultIcon: Icons.check_circle_rounded,
    special: RdSpecial.saved,
    specialTitle: T('Favori Temalar', 'Favourite Themes'),
    specialSub: T('Beğendiğin tema ve içerikler', 'Themes and items you liked'),
    specialIcon: Icons.favorite_rounded,
    collectionSub: T('Kaydettiğin tüm içerikler', 'Everything you saved'),
    tabs: [(RdTab.all, _tAll), (RdTab.recent, _tRecent)],
    profileTag: T('Kişiselleştirme Ustası', 'Personalisation Master'),
    stats: [RdStat.uses, RdStat.favorites],
    menu: [(RdMenu.history, T('Geçmiş', 'History')), (RdMenu.settings, _tSettings), (RdMenu.about, T('Uygulama Bilgisi', 'App Info'))],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      home: ['uyg-canli-duvar-kagidi', 'uyg-estetik-ana-ekran', 'uyg-kilit-ekrani-saati', 'uyg-sarj-animasyonu', 'uyg-widget-paketi', 'uyg-ozgun-ikon-paketi'],
      toolFallback: 'assets/rd/tool_generic.webp',
      tools: {
        'uyg-arama-flasi': 'assets/rd/t_uyg-arama-flasi.webp',
        'uyg-bildirim-ve-zil-sesi-paketi': 'assets/rd/t_uyg-bildirim-ve-zil-sesi-paketi.webp',
        'uyg-canli-duvar-kagidi': 'assets/rd/t_uyg-canli-duvar-kagidi.webp',
        'uyg-dinamik-ada': 'assets/rd/t_uyg-dinamik-ada.webp',
        'uyg-estetik-ana-ekran': 'assets/rd/t_uyg-estetik-ana-ekran.webp',
        'uyg-her-zaman-acik-ekran': 'assets/rd/t_uyg-her-zaman-acik-ekran.webp',
        'uyg-kenar-isiklandirma': 'assets/rd/t_uyg-kenar-isiklandirma.webp',
        'uyg-kilit-ekrani-saati': 'assets/rd/t_uyg-kilit-ekrani-saati.webp',
        'uyg-ozgun-ikon-paketi': 'assets/rd/t_uyg-ozgun-ikon-paketi.webp',
        'uyg-renk-paleti-uretici': 'assets/rd/t_uyg-renk-paleti-uretici.webp',
        'uyg-sarj-animasyonu': 'assets/rd/t_uyg-sarj-animasyonu.webp',
        'uyg-sik-yazi-uretici': 'assets/rd/t_uyg-sik-yazi-uretici.webp',
        'uyg-widget-paketi': 'assets/rd/t_uyg-widget-paketi.webp',
      },
      hero: {
        'uyg-canli-duvar-kagidi': 'assets/rd/h_uyg-canli-duvar-kagidi.webp',
      },
      detail: {
        'uyg-canli-duvar-kagidi': 'assets/rd/d_uyg-canli-duvar-kagidi.webp',
      },
      icons: {
        'box0': 'assets/rd/box0.webp',
        'box1': 'assets/rd/box1.webp',
        'box2': 'assets/rd/box2.webp',
        'c:all': 'assets/rd/c_all.webp',
        'c:screen': 'assets/rd/c_screen.webp',
        'c:sound': 'assets/rd/c_sound.webp',
        'c:style': 'assets/rd/c_style.webp',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'm:about': 'assets/rd/m_about.webp',
        'm:history': 'assets/rd/m_history.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
  // 18 Araç Kutusu
  RdDesign(
    hubId: 'merkez-arac-kutusu',
    p: RdPalette(
      bg: [Color(0xFF0A3A22), Color(0xFF021815), Color(0xFF011410)],
      card: [Color(0xFF124A32), Color(0xFF0A2E20)],
      border: Color(0xFF8AE02A),
      button: [Color(0xFFD2FF3A), Color(0xFFA6E800)],
      onButton: Color(0xFF0A2A10),
      active: Color(0xFFC1F605),
      sub: Color(0xFFC8E6C8),
      accent: Color(0xFFA6E800),
      hero: [Color(0xFF16603A), Color(0xFF0A2E20)],
    ),
    icon: Icons.handyman_rounded,
    iconColor: Color(0xFFA6E800),
    splashSub: T('Günlük işler için pratik araçlar tek uygulamada', 'Handy everyday tools in one app'),
    top: [RdTop.bell, RdTop.search],
    explore: RdExplore.popularList,
    exploreSub: T('Tüm araçları keşfet, favorilerine ekle', 'Discover all tools, add favourites'),
    detailBoxes: [
      RdBox(Icons.bolt_rounded, T('Hızlı', 'Fast')),
      RdBox(Icons.gps_fixed_rounded, T('Pratik', 'Practical')),
      RdBox(Icons.layers_rounded, T('Günlük', 'Everyday')),
    ],
    play: _tOpen,
    select: RdSelect.categories,
    selectTitle: T('Araç Kategorileri', 'Tool Categories'),
    selectSub: T('Araçları kategoriye göre incele', 'Browse tools by category'),
    selectGo: T('Seç', 'Select'),
    resultHead: T('Kullanım Sonucu', 'Usage Result'),
    resultBanner: T('Tamamlandı!', 'Done!'),
    resultIcon: Icons.check_circle_rounded,
    special: RdSpecial.history,
    specialTitle: T('Kullanım Geçmişi', 'Usage History'),
    specialSub: T('Kullandığın araçlara hızlıca ulaş', 'Quickly reach the tools you used'),
    specialIcon: Icons.history_rounded,
    collectionSub: T('Kaydettiğin araçlar ve sık kullanılanlar', 'Your saved and frequent tools'),
    tabs: [(RdTab.saved, _tSaved), (RdTab.recent, _tRecent)],
    profileTag: T('Kullanım ilerlemesi', 'Usage progress'),
    stats: [RdStat.uses, RdStat.tools],
    menu: [(RdMenu.history, T('Kullanım Geçmişi', 'Usage History')), (RdMenu.favorites, T('Favori Araçlar', 'Favourite Tools')), (RdMenu.collection, T('Koleksiyon', 'Collection')), (RdMenu.settings, _tSettings)],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      splashArtFirst: true,
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      home: ['uyg-hesap-makinesi', 'uyg-bilimsel-hesap-makinesi', 'uyg-birim-cevirici', 'uyg-dokunmatik-ve-tus-testi', 'uyg-kronometre', 'uyg-cetvel-ve-olcum', 'uyg-aci-olcer'],
      toolFallback: 'assets/rd/tool_generic.webp',
      tools: {
        'uyg-aci-olcer': 'assets/rd/t_uyg-aci-olcer.webp',
        'uyg-alarm-saati': 'assets/rd/t_uyg-alarm-saati.webp',
        'uyg-bilimsel-hesap-makinesi': 'assets/rd/t_uyg-bilimsel-hesap-makinesi.webp',
        'uyg-birim-cevirici': 'assets/rd/t_uyg-birim-cevirici.webp',
        'uyg-buyutec': 'assets/rd/t_uyg-buyutec.webp',
        'uyg-cetvel-ve-olcum': 'assets/rd/t_uyg-cetvel-ve-olcum.webp',
        'uyg-dokunmatik-ve-tus-testi': 'assets/rd/t_uyg-dokunmatik-ve-tus-testi.webp',
        'uyg-doviz-cevirici': 'assets/rd/t_uyg-doviz-cevirici.webp',
        'uyg-dunya-saati': 'assets/rd/t_uyg-dunya-saati.webp',
        'uyg-el-feneri': 'assets/rd/t_uyg-el-feneri.webp',
        'uyg-geri-sayim': 'assets/rd/t_uyg-geri-sayim.webp',
        'uyg-hesap-makinesi': 'assets/rd/t_uyg-hesap-makinesi.webp',
        'uyg-karar-carki': 'assets/rd/t_uyg-karar-carki.webp',
        'uyg-kronometre': 'assets/rd/t_uyg-kronometre.webp',
        'uyg-maas-net-brut-hesaplayici': 'assets/rd/t_uyg-maas-net-brut-hesaplayici.webp',
        'uyg-metronom': 'assets/rd/t_uyg-metronom.webp',
        'uyg-pusula': 'assets/rd/t_uyg-pusula.webp',
        'uyg-qr-olusturucu': 'assets/rd/t_uyg-qr-olusturucu.webp',
        'uyg-qr-ve-barkod-okuyucu': 'assets/rd/t_uyg-qr-ve-barkod-okuyucu.webp',
        'uyg-sayac': 'assets/rd/t_uyg-sayac.webp',
        'uyg-ses-olcer': 'assets/rd/t_uyg-ses-olcer.webp',
        'uyg-su-terazisi': 'assets/rd/t_uyg-su-terazisi.webp',
        'uyg-yuzde-ve-kesir-hesaplayici': 'assets/rd/t_uyg-yuzde-ve-kesir-hesaplayici.webp',
        'uyg-zamanlayici': 'assets/rd/t_uyg-zamanlayici.webp',
        'uyg-zar-yazi-tura-rastgele-sayi': 'assets/rd/t_uyg-zar-yazi-tura-rastgele-sayi.webp',
      },
      hero: {
        'uyg-hesap-makinesi': 'assets/rd/h_uyg-hesap-makinesi.webp',
      },
      detail: {
        'uyg-hesap-makinesi': 'assets/rd/d_uyg-hesap-makinesi.webp',
      },
      icons: {
        'c:all': 'assets/rd/c_all.webp',
        'c:audio': 'assets/rd/c_audio.webp',
        'c:calc': 'assets/rd/c_calc.webp',
        'c:camera': 'assets/rd/c_camera.webp',
        'c:convert': 'assets/rd/c_convert.webp',
        'c:device': 'assets/rd/c_device.webp',
        'c:money': 'assets/rd/c_money.webp',
        'c:random': 'assets/rd/c_random.webp',
        'c:sensor': 'assets/rd/c_sensor.webp',
        'c:text': 'assets/rd/c_text.webp',
        'c:time': 'assets/rd/c_time.webp',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'm:collection': 'assets/rd/m_collection.webp',
        'm:favorites': 'assets/rd/m_favorites.webp',
        'm:history': 'assets/rd/m_history.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
  // 19 Sağlık ve Spor
  RdDesign(
    hubId: 'merkez-saglik-ve-spor',
    p: RdPalette(
      bg: [Color(0xFF12305A), Color(0xFF0A1729), Color(0xFF010F22)],
      card: [Color(0xFF173A60), Color(0xFF0C2240)],
      border: Color(0xFF2FA8D8),
      button: [Color(0xFFFFB43A), Color(0xFFFF8A0C)],
      onButton: Colors.white,
      active: Color(0xFFFFA901),
      sub: Color(0xFFC6D8EA),
      accent: Color(0xFF2FE0C0),
      hero: [Color(0xFF1E6A9A), Color(0xFF0C2A50)],
    ),
    icon: Icons.directions_run_rounded,
    iconColor: Color(0xFFFFB13A),
    splashSub: T('Sağlık ve Spor Merkezi', 'Health & Fitness Hub'),
    home: RdHome.grid3quick,
    quickTitle: T('Hızlı Başlat', 'Quick Start'),
    exploreSub: T('Sağlık ve spor araçlarını keşfet', 'Discover health and fitness tools'),
    detailBoxes: [
      RdBox(Icons.place_rounded, T('Kayıt', 'Log')),
      RdBox(Icons.bar_chart_rounded, T('Analiz', 'Analysis')),
      RdBox(Icons.emoji_events_rounded, T('Hedef Takibi', 'Goal Tracking')),
    ],
    play: T('Başlat', 'Start'),
    select: RdSelect.categories,
    selectTitle: T('Antrenman Seç', 'Choose Workout'),
    selectSub: T('Hedefine uygun bölümü seç', 'Pick the section that fits your goal'),
    selectGo: T('Başlat', 'Start'),
    resultHead: T('Özet', 'Summary'),
    resultBanner: T('Tamamlandı!', 'Complete!'),
    special: RdSpecial.weekly,
    specialTitle: T('Haftalık Aktivite', 'Weekly Activity'),
    specialIcon: Icons.bar_chart_rounded,
    tabs: [(RdTab.saved, _tSaved), (RdTab.recent, _tRecent)],
    profileTag: T('Sağlık ve Spor', 'Health & Fitness'),
    stats: [RdStat.uses, RdStat.tools, RdStat.days],
    menu: [(RdMenu.history, T('Geçmiş', 'History')), (RdMenu.goals, T('Hedefler', 'Goals')), (RdMenu.notifications, T('Hatırlatıcılar', 'Reminders')), (RdMenu.settings, _tSettings)],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      home: ['uyg-kosu-takibi', 'uyg-esneme-rutinleri', 'uyg-ev-egzersiz-programi', 'uyg-antrenman-zamanlayici', 'uyg-adim-sayar', 'uyg-su-icme-hatirlatici', 'uyg-nabiz-olcer', 'uyg-30-gun-meydan-okuma', 'uyg-yoga-akislari'],
      toolFallback: 'assets/rd/tool_generic.webp',
      tools: {
        'uyg-30-gun-meydan-okuma': 'assets/rd/t_uyg-30-gun-meydan-okuma.webp',
        'uyg-adim-sayar': 'assets/rd/t_uyg-adim-sayar.webp',
        'uyg-agirlik-antrenmani-gunlugu': 'assets/rd/t_uyg-agirlik-antrenmani-gunlugu.webp',
        'uyg-antrenman-zamanlayici': 'assets/rd/t_uyg-antrenman-zamanlayici.webp',
        'uyg-aralikli-oruc-takibi': 'assets/rd/t_uyg-aralikli-oruc-takibi.webp',
        'uyg-bisiklet-takibi': 'assets/rd/t_uyg-bisiklet-takibi.webp',
        'uyg-dis-fircalama-zamanlayici': 'assets/rd/t_uyg-dis-fircalama-zamanlayici.webp',
        'uyg-durus-hatirlatici': 'assets/rd/t_uyg-durus-hatirlatici.webp',
        'uyg-duvar-pilatesi': 'assets/rd/t_uyg-duvar-pilatesi.webp',
        'uyg-esneme-rutinleri': 'assets/rd/t_uyg-esneme-rutinleri.webp',
        'uyg-ev-egzersiz-programi': 'assets/rd/t_uyg-ev-egzersiz-programi.webp',
        'uyg-gorme-ve-renk-korlugu-testi': 'assets/rd/t_uyg-gorme-ve-renk-korlugu-testi.webp',
        'uyg-goz-egzersizi': 'assets/rd/t_uyg-goz-egzersizi.webp',
        'uyg-isitme-testi': 'assets/rd/t_uyg-isitme-testi.webp',
        'uyg-kafein-takibi': 'assets/rd/t_uyg-kafein-takibi.webp',
        'uyg-kalori-sayaci': 'assets/rd/t_uyg-kalori-sayaci.webp',
        'uyg-kilo-takibi': 'assets/rd/t_uyg-kilo-takibi.webp',
        'uyg-kosu-takibi': 'assets/rd/t_uyg-kosu-takibi.webp',
        'uyg-makro-besin-hesaplayici': 'assets/rd/t_uyg-makro-besin-hesaplayici.webp',
        'uyg-nabiz-olcer': 'assets/rd/t_uyg-nabiz-olcer.webp',
        'uyg-nefes-ve-meditasyon': 'assets/rd/t_uyg-nefes-ve-meditasyon.webp',
        'uyg-ruh-hali-gunlugu': 'assets/rd/t_uyg-ruh-hali-gunlugu.webp',
        'uyg-ruya-gunlugu': 'assets/rd/t_uyg-ruya-gunlugu.webp',
        'uyg-satranc-saati': 'assets/rd/t_uyg-satranc-saati.webp',
        'uyg-sigara-birakma': 'assets/rd/t_uyg-sigara-birakma.webp',
        'uyg-su-icme-hatirlatici': 'assets/rd/t_uyg-su-icme-hatirlatici.webp',
        'uyg-sukur-gunlugu': 'assets/rd/t_uyg-sukur-gunlugu.webp',
        'uyg-turnuva-fiksturu': 'assets/rd/t_uyg-turnuva-fiksturu.webp',
        'uyg-uyku-gunlugu': 'assets/rd/t_uyg-uyku-gunlugu.webp',
        'uyg-uyku-sesi-kaydi': 'assets/rd/t_uyg-uyku-sesi-kaydi.webp',
        'uyg-vucut-kitle-indeksi': 'assets/rd/t_uyg-vucut-kitle-indeksi.webp',
        'uyg-yoga-akislari': 'assets/rd/t_uyg-yoga-akislari.webp',
        'uyg-yuruyus-rotalari': 'assets/rd/t_uyg-yuruyus-rotalari.webp',
      },
      hero: {
        'uyg-kosu-takibi': 'assets/rd/h_uyg-kosu-takibi.webp',
      },
      detail: {
        'uyg-kosu-takibi': 'assets/rd/d_uyg-kosu-takibi.webp',
      },
      icons: {
        'c:all': 'assets/rd/c_all.webp',
        'c:check': 'assets/rd/c_check.webp',
        'c:food': 'assets/rd/c_food.webp',
        'c:mind': 'assets/rd/c_mind.webp',
        'c:move': 'assets/rd/c_move.webp',
        'c:sport': 'assets/rd/c_sport.webp',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'm:goals': 'assets/rd/m_goals.webp',
        'm:history': 'assets/rd/m_history.webp',
        'm:notifications': 'assets/rd/m_notifications.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
  // 20 Eğitim ve Yaşam
  RdDesign(
    hubId: 'merkez-egitim-ve-yasam',
    p: RdPalette(
      bg: [Color(0xFF3B1D74), Color(0xFF25184B), Color(0xFF1C1049)],
      card: [Color(0xFFFFF4DE), Color(0xFFF9E2BC)],
      border: Color(0xFFFFF0D0),
      button: [Color(0xFFFFE04A), Color(0xFFEFC20A)],
      onButton: Color(0xFF2A1A00),
      active: Color(0xFFF0D316),
      sub: Color(0xFFDCD2F2),
      cardText: Color(0xFF2E1C5A),
      accent: Color(0xFF7A4CF0),
      hero: [Color(0xFF5A2EA8), Color(0xFF2E1868)],
    ),
    icon: Icons.menu_book_rounded,
    iconColor: Color(0xFFFFC83A),
    splashSub: T('Eğitim • Plan • Yaşam Araçları', 'Learning • Planning • Life Tools'),
    exploreSub: T('Araçlar, içerikler ve rehberler', 'Tools, content and guides'),
    detailBoxes: [
      RdBox(Icons.timeline_rounded, T('Rehber', 'Guide')),
      RdBox(Icons.flag_rounded, T('Plan', 'Plan')),
      RdBox(Icons.description_rounded, T('Kartlar', 'Cards')),
    ],
    play: _tOpen,
    select: RdSelect.categories,
    selectTitle: T('Konu Seç', 'Choose Topic'),
    selectSub: T('İncelemek istediğin konuyu seç.', 'Choose the topic you want to explore.'),
    selectGo: T('Seç', 'Select'),
    resultHead: T('Özet', 'Summary'),
    resultBanner: T('Tamamlandı', 'Complete'),
    special: RdSpecial.saved,
    specialTitle: T('Kaydedilen Konular', 'Saved Topics'),
    specialSub: T('Daha sonra incelemek için kaydettiğin konular.', 'Topics you saved for later.'),
    specialIcon: Icons.bookmark_rounded,
    collectionSub: T('Tamamladığın içerikler ve rozetlerin.', 'Your completed content and badges.'),
    tabs: [(RdTab.achievements, T('Kazanılanlar', 'Earned')), (RdTab.recent, _tRecent)],
    stats: [RdStat.uses, RdStat.tools],
    menu: [(RdMenu.history, T('Geçmişim', 'My History')), (RdMenu.settings, _tSettings), (RdMenu.about, _tAbout)],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      emblem: 'assets/rd/emblem.webp',
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      home: ['uyg-tarih-zaman-cizelgesi', 'uyg-formul-kitabi', 'uyg-cevrimdisi-sozluk', 'uyg-ev-bakim-plani', 'uyg-dunya-atlasi', 'uyg-deneme-net-hesaplayici', 'uyg-arap-harfleri'],
      toolFallback: 'assets/rd/tool_generic.webp',
      tools: {
        'uyg-arap-harfleri': 'assets/rd/t_arap_harfleri.webp',
        'uyg-bilgi-kartlari': 'assets/rd/t_bilgi_kartlari.webp',
        'uyg-cevrimdisi-sozluk': 'assets/rd/t_cevrimdisi_sozluk.webp',
        'uyg-deneme-net-hesaplayici': 'assets/rd/t_deneme_net_hesaplayici.webp',
        'uyg-dunya-atlasi': 'assets/rd/t_dunya_atlasi.webp',
        'uyg-ev-bakim-plani': 'assets/rd/t_ev_bakim_plani.webp',
        'uyg-formul-kitabi': 'assets/rd/t_formul_kitabi.webp',
        'uyg-klavye-egitimi': 'assets/rd/t_klavye_egitimi.webp',
        'uyg-konu-takip-cizelgesi': 'assets/rd/t_konu_takip_cizelgesi.webp',
        'uyg-matematik-pratigi': 'assets/rd/t_matematik_pratigi.webp',
        'uyg-namaz-vakitleri': 'assets/rd/t_namaz_vakitleri.webp',
        'uyg-periyodik-tablo': 'assets/rd/t_periyodik_tablo.webp',
        'uyg-sinav-geri-sayimi': 'assets/rd/t_sinav_geri_sayimi.webp',
        'uyg-tarih-zaman-cizelgesi': 'assets/rd/t_tarih_zaman_cizelgesi.webp',
      },
      hero: {
        'uyg-tarih-zaman-cizelgesi': 'assets/rd/h_uyg-tarih-zaman-cizelgesi.webp',
      },
      detail: {
        'uyg-tarih-zaman-cizelgesi': 'assets/rd/d_uyg-tarih-zaman-cizelgesi.webp',
      },
      icons: {
        'c:all': 'assets/rd/c_all.webp',
        'c:faith': 'assets/rd/c_faith.webp',
        'c:home': 'assets/rd/c_home.webp',
        'c:learn': 'assets/rd/c_learn.webp',
        'c:science': 'assets/rd/c_science.webp',
        'c:travel': 'assets/rd/c_travel.webp',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'm:about': 'assets/rd/m_about.webp',
        'm:history': 'assets/rd/m_history.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
  // 21 Finans ve Hesaplama
  RdDesign(
    hubId: 'merkez-finans-ve-hesaplama',
    p: RdPalette(
      bg: [Color(0xFF0F3A22), Color(0xFF051B12), Color(0xFF00140D)],
      card: [Color(0xFF145034), Color(0xFF0A3222)],
      border: Color(0xFF3FAF5A),
      button: [Color(0xFFFFD84A), Color(0xFFF5B10A)],
      onButton: _onGold,
      active: Color(0xFFF9B80B),
      sub: Color(0xFFC9E0B5),
      accent: Color(0xFF3FD06A),
      hero: [Color(0xFF1C6A40), Color(0xFF0A3222)],
    ),
    icon: Icons.insights_rounded,
    iconColor: Color(0xFFFFC83A),
    splashSub: T('Günlük finans, hesaplama ve para araçları tek yerde.', 'Everyday finance, calculation and money tools in one place.'),
    exploreSub: T('Finans ve hesaplama araçlarını keşfet.', 'Discover finance and calculation tools.'),
    detailBoxes: [
      RdBox(Icons.bolt_rounded, T('Hızlı', 'Fast')),
      RdBox(Icons.swap_horiz_rounded, T('Pratik', 'Practical')),
      RdBox(Icons.bar_chart_rounded, T('Güncel', 'Up to date')),
    ],
    play: _tOpen,
    select: RdSelect.categories,
    selectTitle: T('Kategori Seç', 'Choose Category'),
    selectGo: T('Seç', 'Select'),
    resultHead: T('Sonuç', 'Result'),
    resultBanner: T('Tamamlandı', 'Done'),
    resultIcon: Icons.check_circle_rounded,
    special: RdSpecial.history,
    specialTitle: T('Hesap Geçmişi', 'Calculation History'),
    specialIcon: Icons.history_rounded,
    tabs: [(RdTab.saved, T('Kaydedilen Araçlar', 'Saved Tools')), (RdTab.recent, _tRecent)],
    stats: [RdStat.uses, RdStat.tools],
    menu: [(RdMenu.history, T('Kullanım Geçmişi', 'Usage History')), (RdMenu.goals, T('Hedeflerim', 'My Goals')), (RdMenu.settings, _tSettings), (RdMenu.about, _tAbout)],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      emblem: 'assets/rd/emblem.webp',
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      home: ['uyg-butce-ve-harcama-takibi', 'uyg-indirim-ve-kdv-hesaplayici', 'uyg-kredi-hesaplayici', 'uyg-altin-gunu', 'uyg-birikim-hedefi', 'uyg-abonelik-takibi', 'uyg-faiz-ve-birikim-hesaplayici'],
      toolFallback: 'assets/rd/tool_generic.webp',
      tools: {
        'uyg-abonelik-takibi': 'assets/rd/t_abonelik_takibi.webp',
        'uyg-altin-gunu': 'assets/rd/t_altin_gunu.webp',
        'uyg-birikim-hedefi': 'assets/rd/t_birikim_hedefi.webp',
        'uyg-borc-takibi': 'assets/rd/t_borc_takibi.webp',
        'uyg-butce-ve-harcama-takibi': 'assets/rd/t_butce_ve_harcama_takibi.webp',
        'uyg-faiz-ve-birikim-hesaplayici': 'assets/rd/t_faiz_ve_birikim_hesaplayici.webp',
        'uyg-fatura-hatirlatici': 'assets/rd/t_fatura_hatirlatici.webp',
        'uyg-hesap-bolusme-ve-bahsis': 'assets/rd/t_hesap_bolusme_ve_bahsis.webp',
        'uyg-indirim-ve-kdv-hesaplayici': 'assets/rd/t_indirim_ve_kdv_hesaplayici.webp',
        'uyg-kredi-hesaplayici': 'assets/rd/t_kredi_hesaplayici.webp',
      },
      icons: {
        'c:all': 'assets/rd/logo.webp',
        'c:loan': 'assets/rd/t_kredi_hesaplayici.webp',
        'c:shop': 'assets/rd/t_indirim_ve_kdv_hesaplayici.webp',
        'c:tax': 'assets/rd/t_faiz_ve_birikim_hesaplayici.webp',
        'c:track': 'assets/rd/t_butce_ve_harcama_takibi.webp',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'm:about': 'assets/rd/m_about.webp',
        'm:goals': 'assets/rd/m_goals.webp',
        'm:history': 'assets/rd/m_history.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
  // 22 Fotoğraf, Video ve Ses
  RdDesign(
    hubId: 'merkez-fotograf-video-ve-ses',
    p: RdPalette(
      bg: [Color(0xFF34103A), Color(0xFF19061F), Color(0xFF130519)],
      card: [Color(0xFF4A1448), Color(0xFF2A0A2E)],
      border: Color(0xFFE0559A),
      button: [Color(0xFFFF8A4A), Color(0xFFFA4A42)],
      onButton: Colors.white,
      active: Color(0xFFFCA039),
      sub: Color(0xFFEBCFE0),
      accent: Color(0xFFFF7A4A),
      hero: [Color(0xFF7A1A6A), Color(0xFF3A0A3A)],
    ),
    icon: Icons.play_circle_fill_rounded,
    iconColor: Color(0xFFFF7A4A),
    splashSub: T('Düzenle • Oluştur • Geliştir', 'Edit • Create • Enhance'),
    title: RdTitle.home,
    explore: RdExplore.list,
    detailBoxes: [
      RdBox(Icons.crop_rounded, T('Kırp', 'Crop')),
      RdBox(Icons.tune_rounded, T('Ayarla', 'Adjust')),
      RdBox(Icons.filter_vintage_rounded, T('Filtre', 'Filter')),
      RdBox(Icons.auto_awesome_rounded, T('Efekt', 'Effect')),
    ],
    play: _tOpen,
    select: RdSelect.categories,
    selectTitle: T('Medya Seç', 'Choose Media'),
    selectGo: T('Ekle', 'Add'),
    resultHead: T('Sonuç', 'Result'),
    resultBanner: T('Tamamlandı', 'Done'),
    resultIcon: Icons.movie_filter_rounded,
    special: RdSpecial.saved,
    specialTitle: T('Projelerim', 'My Projects'),
    specialIcon: Icons.folder_rounded,
    tabs: [(RdTab.saved, T('Kayıtlar', 'Saved')), (RdTab.recent, _tRecent)],
    profileTag: T('Medya Araçları', 'Media Tools'),
    stats: [RdStat.uses, RdStat.tools],
    menu: [(RdMenu.history, T('Geçmiş', 'History')), (RdMenu.settings, _tSettings), (RdMenu.about, T('Uygulama Hakkında', 'About the App'))],
    appArt: RdAppArt(
      logo: 'assets/rd/logo.webp',
      emblem: 'assets/rd/emblem.webp',
      splash: 'assets/rd/splash.webp',
      trophy: 'assets/rd/trophy.webp',
      avatar: 'assets/rd/avatar.webp',
      font: 'RdFira',
      home: ['uyg-fotograf-duzenleyici', 'uyg-filtreli-kamera', 'uyg-video-oynatici', 'uyg-podcast-kaydi', 'uyg-ekolayzir', 'uyg-zaman-atlamali-video', 'uyg-video-kirp-ve-birlestir'],
      toolFallback: 'assets/rd/tool_generic.webp',
      tools: {
        'uyg-arka-plan-silme': 'assets/rd/t_arka_plan_silme.webp',
        'uyg-ekolayzir': 'assets/rd/t_ekolayzir.webp',
        'uyg-filtreli-kamera': 'assets/rd/t_filtreli_kamera.webp',
        'uyg-fotograf-duzenleyici': 'assets/rd/t_fotograf_duzenleyici.webp',
        'uyg-fotograf-renklendirme': 'assets/rd/t_fotograf_renklendirme.webp',
        'uyg-fotograf-sikistirma': 'assets/rd/t_fotograf_sikistirma.webp',
        'uyg-gif-yapici': 'assets/rd/t_gif_yapici.webp',
        'uyg-kirp-ve-boyutlandir': 'assets/rd/t_kirp_ve_boyutlandir.webp',
        'uyg-kolaj': 'assets/rd/t_kolaj.webp',
        'uyg-muzik-calar': 'assets/rd/t_muzik_calar.webp',
        'uyg-podcast-kaydi': 'assets/rd/t_podcast_kaydi.webp',
        'uyg-ses-degistirici': 'assets/rd/t_ses_degistirici.webp',
        'uyg-ses-duzenleyici': 'assets/rd/t_ses_duzenleyici.webp',
        'uyg-slayt-gosterisi-video': 'assets/rd/t_slayt_gosterisi_video.webp',
        'uyg-video-kirp-ve-birlestir': 'assets/rd/t_video_kirp_ve_birlestir.webp',
        'uyg-video-oynatici': 'assets/rd/t_video_oynatici.webp',
        'uyg-zaman-atlamali-video': 'assets/rd/t_zaman_atlamali_video.webp',
      },
      hero: {
        'uyg-fotograf-duzenleyici': 'assets/rd/h_uyg-fotograf-duzenleyici.webp',
      },
      detail: {
        'uyg-fotograf-duzenleyici': 'assets/rd/d_uyg-fotograf-duzenleyici.webp',
      },
      icons: {
        'c:ai': 'assets/rd/t_arka_plan_silme.webp',
        'c:all': 'assets/rd/logo.webp',
        'c:audio': 'assets/rd/t_podcast_kaydi.webp',
        'c:design': 'assets/rd/c_design.webp',
        'c:music': 'assets/rd/t_ekolayzir.webp',
        'c:photo': 'assets/rd/t_fotograf_duzenleyici.webp',
        'c:video': 'assets/rd/t_video_kirp_ve_birlestir.webp',
        'collection': 'assets/rd/collection.webp',
        'explore': 'assets/rd/explore.webp',
        'm:about': 'assets/rd/m_about.webp',
        'm:history': 'assets/rd/m_history.webp',
        'm:settings': 'assets/rd/m_settings.webp',
        'profile': 'assets/rd/profile.webp',
      },
    ),
  ),
];

/// Tasarım sırası (PDF sayfaları) için kimlik listesi.
List<String> get rdHubOrder => [for (final d in _designs) d.hubId];

const T rdFindAll = _tFindAll;
const T rdPlayT = _tPlay;
