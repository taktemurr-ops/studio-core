// Beş oyun merkezinin (Arcade Klasikleri, Kelime Oyunları, Zihin Antrenmanı,
// Bilgi Yarışması, Müzik ve Ritim) görsel paketleri: genel düzende
// (RdDesign.art) kullanılır. Görseller merkez uygulamasının assets/rd
// klasöründedir (kodla çizilmiş yüksek çözünürlüklü çizimler).
import 'rd_design.dart';

/// Arcade Klasikleri.
const rdArcadeArt = RdKit(
  font: 'RdFira',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  tiles: {
    'oyun-tugla-kirma': 'assets/rd/tile_tugla.webp',
    'oyun-yilan': 'assets/rd/tile_yilan.webp',
    'oyun-uzay-atisi': 'assets/rd/tile_uzay.webp',
    'oyun-raket-duellosu': 'assets/rd/tile_raket.webp',
    'oyun-yol-gecme': 'assets/rd/tile_yol.webp',
    'oyun-asteroit': 'assets/rd/tile_asteroit.webp',
  },
  wide: {
    'oyun-asteroit': 'assets/rd/wide_asteroit.webp',
  },
  detailArt: {
    'oyun-tugla-kirma': 'assets/rd/detail_tugla.webp',
  },
  homeGames: [
    'oyun-tugla-kirma',
    'oyun-uzay-istilacilari',
    'oyun-pinbol',
    'oyun-yilan',
    'oyun-uzay-atisi',
    'oyun-raket-duellosu',
    'oyun-yol-gecme',
    'oyun-asteroit',
  ],
  icons: {'hub': 'assets/rd/ic_hub.png'},
);

/// Kelime Oyunları (çizimler görsel referans ekranlarından kesildi).
const rdKelimeArt = RdKit(
  font: 'RdFira',
  logo: 'assets/rd/logo.png',
  logoAspect: 630 / 236,
  splashHero: 'assets/rd/splash_hero.webp',
  splashBand: [0.40, 0.42],
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  heroAspect: 1164 / 904,
  heroArt: 0.6,
  heroWrap: true,
  trophy: 'assets/rd/trophy.png',
  calendar: 'assets/rd/special.png',
  special: 'assets/rd/special.png',
  avatar: 'assets/rd/avatar.png',
  detailBleed: true,
  tiles: {
    'oyun-kelime-merdiveni': 'assets/rd/tile_merdiven.webp',
    'oyun-dort-resim-bir-kelime': 'assets/rd/tile_dort.webp',
    'oyun-kelime-zinciri': 'assets/rd/tile_zincir.webp',
    'oyun-kelime-sudoku': 'assets/rd/tile_sudoku.webp',
    'oyun-es-zit-anlam-eslestirme': 'assets/rd/tile_anlam.webp',
    'oyun-kelime-avi': 'assets/rd/tile_avi.webp',
  },
  detailArt: {
    'oyun-kelime-merdiveni': 'assets/rd/detail_merdiven.webp',
  },
  homeGames: [
    'oyun-kelime-merdiveni',
    'oyun-dort-resim-bir-kelime',
    'oyun-kelime-zinciri',
    'oyun-kelime-sudoku',
    'oyun-es-zit-anlam-eslestirme',
    'oyun-kelime-avi',
    'oyun-5-harfli-kelime-tahmini',
    'oyun-adam-asmaca',
  ],
  pagerGames: ['oyun-kelime-merdiveni'],
  icons: {
    'hub': 'assets/rd/ic_hub.png',
    'crown': 'assets/rd/ic_crown.png',
    'box0': 'assets/rd/box_ipucu.png',
    'box1': 'assets/rd/box_asamali.png',
    'box2': 'assets/rd/box_hizli.png',
    'm:history': 'assets/rd/m_history.png',
    'm:achievements': 'assets/rd/m_ach.png',
    'm:favorites': 'assets/rd/m_saved.png',
    'm:settings': 'assets/rd/m_settings.png',
  },
);

/// Zihin Antrenmanı.
const rdZihinArt = RdKit(
  font: 'RdFira',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  tiles: {
    'oyun-hafiza-sarayi': 'assets/rd/tile_saray.webp',
    'oyun-hafiza-dizisi': 'assets/rd/tile_dizi.webp',
    'oyun-gunluk-beyin-egzersizi-programi': 'assets/rd/tile_program.webp',
    'oyun-tepki-ve-odak': 'assets/rd/tile_tepki.webp',
    'oyun-oruntu-tamamlama': 'assets/rd/tile_oruntu.webp',
    'oyun-gorsel-hafiza-izgarasi': 'assets/rd/tile_kup.webp',
    'oyun-gorsel-arama': 'assets/rd/tile_arama.webp',
  },
  detailArt: {
    'oyun-hafiza-sarayi': 'assets/rd/detail_saray.webp',
  },
  homeGames: [
    'oyun-hafiza-sarayi',
    'oyun-schulte-tablosu',
    'oyun-n-geri',
    'oyun-hafiza-dizisi',
    'oyun-gunluk-beyin-egzersizi-programi',
    'oyun-tepki-ve-odak',
    'oyun-oruntu-tamamlama',
    'oyun-gorsel-hafiza-izgarasi',
    'oyun-gorsel-arama',
  ],
  icons: {'hub': 'assets/rd/ic_hub.png'},
);

/// Bilgi Yarışması.
const rdBilgiArt = RdKit(
  font: 'RdFira',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  tiles: {
    'oyun-genel-kultur': 'assets/rd/tile_genel.webp',
    'oyun-bilgi-duellosu': 'assets/rd/tile_duello.webp',
    'oyun-dunya-haritasi-yerlestirme': 'assets/rd/tile_harita.webp',
    'oyun-tahmin-ustasi': 'assets/rd/tile_tahmin.webp',
    'oyun-hangisi-daha': 'assets/rd/tile_hangisi.webp',
  },
  detailArt: {
    'oyun-genel-kultur': 'assets/rd/detail_genel.webp',
  },
  homeGames: [
    'oyun-genel-kultur',
    'oyun-dogru-mu-uydurma-mi',
    'oyun-sirala-bakalim',
    'oyun-bilgi-duellosu',
    'oyun-dunya-haritasi-yerlestirme',
    'oyun-tahmin-ustasi',
    'oyun-hangisi-daha',
  ],
  icons: {'hub': 'assets/rd/ic_hub.png'},
);

/// Müzik ve Ritim.
const rdMuzikArt = RdKit(
  font: 'RdFira',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: 'assets/rd/home_hero.webp',
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  tiles: {
    'oyun-nota-karolari': 'assets/rd/tile_nota.webp',
    'oyun-gunluk-ritim': 'assets/rd/tile_gunluk.webp',
    'oyun-ritim-vurusu': 'assets/rd/tile_vurus.webp',
    'oyun-davul-dersi': 'assets/rd/tile_davul.webp',
    'oyun-ezgi-bahcesi': 'assets/rd/tile_ezgi.webp',
    'oyun-melodi-bulmacasi': 'assets/rd/tile_melodi.webp',
  },
  detailArt: {
    'oyun-nota-karolari': 'assets/rd/detail_nota.webp',
  },
  homeGames: [
    'oyun-nota-karolari',
    'oyun-kulak-egitimi',
    'oyun-melodi-hafizasi',
    'oyun-gunluk-ritim',
    'oyun-ritim-vurusu',
    'oyun-davul-dersi',
    'oyun-ezgi-bahcesi',
    'oyun-melodi-bulmacasi',
  ],
  icons: {'hub': 'assets/rd/ic_hub.png'},
);
