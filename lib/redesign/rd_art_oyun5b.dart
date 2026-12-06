// Beş oyun merkezinin (Parti ve Aile, Özgün Oyunlar, Boşta ve Simülasyon,
// Strateji ve Roguelike, Eğitici Çocuk Oyunları) görsel paketleri: genel
// düzende (RdDesign.art) kullanılır. Görseller merkez uygulamasının assets/rd
// klasöründedir (kodla çizilmiş yüksek çözünürlüklü çizimler); başlık yazı
// tipi RdTitle (merkezin pubspec'inde, OFL lisanslı).
import 'rd_design.dart';

const _hero = 'assets/rd/home_hero.webp';

/// Parti ve Aile.
const rdPartiArt = RdKit(
  font: 'RdFira',
  titleFont: 'RdTitle',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: _hero,
  heroAspect: 1200 / 880,
  heroArt: 0.5,
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/trophy.webp',
  special: 'assets/rd/trophy.webp',
  tiles: {
    'oyun-sessiz-sinema': 'assets/rd/tile_sessiz_sinema.webp',
    'oyun-aile-bilgi-yarismasi': 'assets/rd/tile_aile_bilgi.webp',
    'oyun-yasakli-kelime': 'assets/rd/tile_yasakli_kelime.webp',
    'oyun-iki-dogru-bir-yalan': 'assets/rd/tile_iki_dogru.webp',
    'oyun-kim-en-cok': 'assets/rd/tile_kim_en_cok.webp',
    'oyun-hangisini-secerdin': 'assets/rd/tile_hangisini.webp',
    'oyun-ben-kimim': 'assets/rd/tile_ben_kimim.webp',
    'oyun-ciz-tahmin': 'assets/rd/tile_ciz_tahmin.webp',
  },
  detailArt: {'oyun-sessiz-sinema': _hero},
  homeGames: [
    'oyun-sessiz-sinema',
    'oyun-aile-bilgi-yarismasi',
    'oyun-yasakli-kelime',
    'oyun-iki-dogru-bir-yalan',
    'oyun-kim-en-cok',
    'oyun-hangisini-secerdin',
    'oyun-ben-kimim',
    'oyun-ciz-tahmin',
  ],
);

/// Özgün Oyunlar.
const rdOzgunArt = RdKit(
  font: 'RdFira',
  titleFont: 'RdTitle',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: _hero,
  heroAspect: 1200 / 880,
  heroArt: 0.52,
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/trophy.webp',
  tiles: {
    'oyun-ebru-atolyesi': 'assets/rd/tile_ebru.webp',
    'oyun-kilim-dokuma': 'assets/rd/tile_kilim.webp',
    'oyun-cini-ustasi': 'assets/rd/tile_cini.webp',
    'oyun-hat-izi': 'assets/rd/tile_hat.webp',
    'oyun-golge-perdesi': 'assets/rd/tile_golge.webp',
    'oyun-kundekari': 'assets/rd/tile_kundekari.webp',
    'oyun-tezhip': 'assets/rd/tile_tezhip.webp',
    'oyun-lale-bahcesi': 'assets/rd/tile_lale.webp',
  },
  detailArt: {'oyun-ebru-atolyesi': _hero},
  homeGames: [
    'oyun-ebru-atolyesi',
    'oyun-kilim-dokuma',
    'oyun-cini-ustasi',
    'oyun-hat-izi',
    'oyun-golge-perdesi',
    'oyun-kundekari',
    'oyun-tezhip',
    'oyun-lale-bahcesi',
  ],
  icons: {'hub': 'assets/rd/ic_hub.png'},
);

/// Boşta ve Simülasyon.
const rdBostaArt = RdKit(
  font: 'RdFira',
  titleFont: 'RdTitle',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: _hero,
  heroAspect: 1200 / 880,
  heroArt: 0.5,
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/special.webp',
  special: 'assets/rd/special.webp',
  tiles: {
    'oyun-bosta-fabrika': 'assets/rd/tile_fabrika.webp',
    'oyun-bosta-madencilik': 'assets/rd/tile_maden.webp',
    'oyun-mahalle-bakkali': 'assets/rd/tile_pazar.webp',
    'oyun-ciftlik': 'assets/rd/tile_ciftlik.webp',
    'oyun-kervansaray-isletmesi': 'assets/rd/tile_kervansaray.webp',
    'oyun-bosta-uzay': 'assets/rd/tile_uzay.webp',
    'oyun-restoran-isletme': 'assets/rd/tile_restoran.webp',
  },
  detailArt: {'oyun-bosta-fabrika': _hero},
  homeGames: [
    'oyun-bosta-fabrika',
    'oyun-bosta-madencilik',
    'oyun-mahalle-bakkali',
    'oyun-ciftlik',
    'oyun-kervansaray-isletmesi',
    'oyun-bosta-uzay',
    'oyun-restoran-isletme',
  ],
);

/// Strateji ve Roguelike.
const rdStratejiArt = RdKit(
  font: 'RdFira',
  titleFont: 'RdSerif',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: _hero,
  heroAspect: 1200 / 880,
  heroArt: 0.5,
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/trophy.webp',
  tiles: {
    'oyun-zindan-kesfi': 'assets/rd/tile_zindan.webp',
    'oyun-deste-kurma': 'assets/rd/tile_deste.webp',
    'oyun-hayatta-kalma': 'assets/rd/tile_kiyi.webp',
    'oyun-zar-macerasi': 'assets/rd/tile_zar.webp',
    'oyun-altigen-savas-oyunu': 'assets/rd/tile_altigen.webp',
    'oyun-kale-kusatmasi': 'assets/rd/tile_kale.webp',
    'oyun-sira-tabanli-taktik': 'assets/rd/tile_taktik.webp',
  },
  detailArt: {'oyun-zindan-kesfi': _hero},
  homeGames: [
    'oyun-zindan-kesfi',
    'oyun-deste-kurma',
    'oyun-hayatta-kalma',
    'oyun-zar-macerasi',
    'oyun-altigen-savas-oyunu',
    'oyun-kale-kusatmasi',
    'oyun-sira-tabanli-taktik',
  ],
);

/// Eğitici Çocuk Oyunları (açık tema, pastel kutular).
const rdEgiticiArt = RdKit(
  font: 'RdFira',
  titleFont: 'RdTitle',
  logo: 'assets/rd/logo.webp',
  splashHero: 'assets/rd/splash_hero.webp',
  suits: '',
  homeHero: _hero,
  heroAspect: 1200 / 880,
  heroArt: 0.5,
  trophy: 'assets/rd/trophy.webp',
  calendar: 'assets/rd/trophy.webp',
  tiles: {
    'oyun-alfabe-ogrenme': 'assets/rd/tile_alfabe.webp',
    'oyun-harf-izleme': 'assets/rd/tile_harf.webp',
    'oyun-hece-okuma': 'assets/rd/tile_hece.webp',
    'oyun-cocuk-piyanosu': 'assets/rd/tile_piyano.webp',
    'oyun-geometri-sekilleri': 'assets/rd/tile_geometri.webp',
    'oyun-sayi-ogrenme': 'assets/rd/tile_sayi.webp',
    'oyun-sekil-ve-renk-esleme': 'assets/rd/tile_renk.webp',
    'oyun-hayvanlar-ve-sesleri': 'assets/rd/tile_hayvan.webp',
    'oyun-mevsimler-ve-hava': 'assets/rd/tile_mevsim.webp',
    'oyun-cocuk-labirenti-ve-yapbozu': 'assets/rd/tile_yapboz.webp',
  },
  detailArt: {'oyun-alfabe-ogrenme': _hero},
  homeGames: [
    'oyun-alfabe-ogrenme',
    'oyun-harf-izleme',
    'oyun-hece-okuma',
    'oyun-cocuk-piyanosu',
    'oyun-geometri-sekilleri',
    'oyun-sayi-ogrenme',
    'oyun-sekil-ve-renk-esleme',
    'oyun-hayvanlar-ve-sesleri',
    'oyun-mevsimler-ve-hava',
    'oyun-cocuk-labirenti-ve-yapbozu',
  ],
);
