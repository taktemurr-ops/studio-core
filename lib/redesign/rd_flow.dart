/// Ortak akış ekranlarının yapı taşları (oyun ve uygulama merkezleri):
/// Menü, Kategoriler, tam liste, kategori sayfası, Arama / Sonuç bulunamadı,
/// Mağaza, Geri Yükleme, Gizlilik (uygulama içi metin), Gizlilik Tercihleri,
/// Dil Seçimi, Ayarlar, İlerleme, Görevler, Günün Bulmacası, Aile Turnuvası,
/// Sıralama, Favoriler, Son Açılanlar, Kategori Filtresi, Verileri Sil, Geri
/// Bildirim, Günlük Ödül, Kurulum ve Kontroller. Ekranların içerik ve gezinme
/// akışı kullanıcının referans setinden; görünüm merkezin parlak tasarım
/// dilinde (RdScope paleti, RdCard, parlak düğmeler, merkez çizimleri).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/strings.dart';
import 'rd_design.dart';
import 'rd_terms.dart';
import 'rd_ui.dart';

/// Merkezin seçili dili (Dil Seçimi). null: cihaz dili. Kabuk bu değeri
/// arka uçta 'hub.lang' anahtarında saklar; uygulama kökü dinler.
final ValueNotifier<String?> rdHubLang = ValueNotifier<String?>(null);

/// Akış metinleri (33 dil: tr/en burada, diğerleri tool/rd_i18n).
const Map<String, T> kRdFlowTx = {
  'menu': T('Menü', 'Menu'),
  'menu_sub': T('Merkezden bağlı ekranlara geç.', 'Jump to the screens of this hub.'),
  'all_games': T('Tüm oyunlar', 'All games'),
  'all_apps': T('Tüm uygulamalar', 'All apps'),
  'full_catalog': T('Eksiksiz katalog listesi', 'Complete catalog list'),
  'to_special': T('Merkeze özel alanlara in', 'Go to the hub areas'),
  'special_areas': T('Ana sayfa · Özel Alanlar', 'Home · Special Areas'),
  'special_areas_sub': T('Bu merkeze özel alanlar.', 'Areas made for this hub.'),
  'open_area': T('Alanı aç', 'Open area'),
  'games': T('Oyunlar', 'Games'),
  'apps': T('Uygulamalar', 'Apps'),
  'n_items': T('{0} içerik', '{0} items'),
  'search_catalog': T('Katalogda ara', 'Search the catalog'),
  'search': T('Arama', 'Search'),
  'search_sub': T('Arama alanına katalogdaki oyun veya aracın adını yaz.', 'Type the name of a game or tool from the catalog.'),
  'no_result': T('Sonuç bulunamadı', 'No results found'),
  'no_result_sub': T('Arama dizesine uygun kayıt bulunamadı.', 'Nothing matches your search.'),
  'clear_search': T('Aramayı temizle', 'Clear search'),
  'back_catalog': T('Kataloğa dön', 'Back to catalog'),
  'go_catalog': T('Kataloğa geç', 'Go to catalog'),
  'missions': T('Görevler', 'Missions'),
  'missions_sub': T('Günlük ve haftalık görev alanı.', 'Daily and weekly missions.'),
  'missions_row': T('Günlük ve haftalık görevler', 'Daily and weekly missions'),
  'weekly': T('Haftalık görev', 'Weekly mission'),
  'weekly_sub': T('Görev ilerlemesi', 'Mission progress'),
  'daily': T('Günün Bulmacası', 'Puzzle of the Day'),
  'daily_row': T('Günlük etkinlik', 'Daily activity'),
  'daily_sub': T('Her gün yeni bir meydan okuma açılır.', 'A new challenge opens every day.'),
  'daily_joined': T('Katılan oyunlar', 'Participating games'),
  'to_game': T('Oyun akışına geç', 'Go to the game'),
  'ranking': T('Sıralama', 'Ranking'),
  'ranking_row': T('Liderlik ekranı', 'Leaderboard screen'),
  'ranking_sub': T('En iyi sonuçların ve sıralaman.', 'Your best results and your rank.'),
  'results_conn': T('Sonuç ve bağlantı durumu', 'Results and connection status'),
  'retry': T('Yeniden dene', 'Try again'),
  'global_lb': T('Dünya sıralaması', 'World leaderboard'),
  'no_scores': T('Henüz sonuç yok. Bir oyun oyna, sıralaman burada görünsün.', 'No results yet. Play a game to see your rank here.'),
  'best_n': T('En iyi: {0}', 'Best: {0}'),
  'family': T('Aile Turnuvası', 'Family Tournament'),
  'family_row': T('Oyuncu ve oyun seçimi', 'Players and game selection'),
  'family_sub': T('Oyun ve oyuncu seçimi.', 'Choose the games and players.'),
  'same_device': T('Aynı cihazda sıra tabanlı akış', 'Turn by turn on one device'),
  'pick_game': T('Oyun seç', 'Choose a game'),
  'sample_game': T('Örnek oyun', 'Sample game'),
  'sample_game_sub': T('Oyun girişini incele', 'See the game intro'),
  'progress_sub': T('Oynanan içerikler ve görev durumu.', 'Played content and mission status.'),
  'continue': T('Devam et', 'Continue'),
  'settings': T('Ayarlar', 'Settings'),
  'settings_row': T('Merkez tercihleri', 'Hub preferences'),
  'settings_sub': T('Merkezin dil ve tercih alanı.', 'Language and preferences of this hub.'),
  'settings_profile': T('Dil, ses ve tercihler', 'Language, sound and preferences'),
  'lang_pick': T('Dil seç', 'Choose language'),
  'lang_list': T('Dil listesi', 'Language list'),
  'lang_title': T('Dil Seçimi', 'Language Selection'),
  'lang_sub': T('Uygulamanın dilini seç.', 'Choose the app language.'),
  'device_lang': T('Cihaz dili', 'Device language'),
  'all_settings': T('Tüm ayarlar', 'All settings'),
  'all_settings_sub': T('Ses, bildirim ve oyun tercihleri', 'Sound, notification and game preferences'),
  'back_profile': T('Profile dön', 'Back to profile'),
  'back_settings': T('Ayarlara dön', 'Back to settings'),
  'back_home': T('Ana sayfaya dön', 'Back to home'),
  'to_home': T('Ana sayfaya geç', 'Go to home'),
  'shop': T('Mağaza', 'Shop'),
  'shop_row': T('Satın alma seçenekleri', 'Purchase options'),
  'shop_sub': T('Satın alma ve geri yükleme girişleri.', 'Purchases and restoring them.'),
  'shop_profile': T('Satın alma ve geri yükleme', 'Purchase and restore'),
  'open_shop': T('Mağazayı aç', 'Open the shop'),
  'open_shop_sub': T('Ürünler ve fiyatlar', 'Products and prices'),
  'restore': T('Satın alımları geri yükle', 'Restore purchases'),
  'restore_title': T('Geri Yükleme', 'Restore'),
  'restore_sub': T('Önceki satın alımların mağazadan sorgulanır.', 'Your earlier purchases are checked with the store.'),
  'restoring': T('Mağazaya bağlanılıyor…', 'Connecting to the store…'),
  'restore_ok': T('Satın alımlar geri yüklendi', 'Purchases restored'),
  'restore_none': T('Geri yüklenecek satın alım bulunamadı', 'No purchases found to restore'),
  'restore_err': T('Mağazaya bağlanılamadı', 'Could not connect to the store'),
  'privacy': T('Gizlilik', 'Privacy'),
  'privacy_row': T('Politikayı göster', 'Show the policy'),
  'privacy_profile': T('Uygulama politikası', 'App policy'),
  'privacy_sub': T('Uygulama içindeki kullanım ve gizlilik metni.', 'The in-app terms and privacy text.'),
  'prefs': T('Gizlilik Tercihleri', 'Privacy Preferences'),
  'prefs_sub': T('Reklam ve ölçüm tercihini seç.', 'Choose your ads and measurement preference.'),
  'accept_all': T('Tümünü kabul et', 'Accept all'),
  'essential': T('Yalnızca gerekli olanlar', 'Only the essentials'),
  'privacy_policy': T('Gizlilik politikası', 'Privacy policy'),
  'kids_ads': T('Çocuk merkezinde reklamlar kişiselleştirilmez.', 'Ads are never personalised in the kids hub.'),
  'ad_prefs': T('Reklam tercihleri', 'Ad preferences'),
  'ad_prefs_sub': T('Onay seçenekleri', 'Consent options'),
  'feedback': T('Geri Bildirim', 'Feedback'),
  'feedback_row': T('Geri bildirim formu', 'Feedback form'),
  'feedback_sub': T('Görüşün ve önerin bize ulaşsın.', 'Send us your thoughts and ideas.'),
  'send_feedback': T('Geri bildirim gönder', 'Send feedback'),
  'delete': T('Verileri Sil', 'Delete Data'),
  'delete_row': T('Onay penceresi', 'Confirmation window'),
  'delete_sub': T('Silmeden önce onay penceresi gösterilir.', 'You will be asked to confirm before deleting.'),
  'cancel': T('Vazgeç', 'Cancel'),
  'delete_now': T('Verileri sil', 'Delete data'),
  'after_delete': T('Silme sonrası', 'After deletion'),
  'empty_profile': T('Boş profil durumu', 'Empty profile'),
  'recent': T('Son Açılanlar', 'Recently Opened'),
  'cat_filter': T('Kategori Filtresi', 'Category Filter'),
  'daily_reward': T('Günlük Ödül', 'Daily Reward'),
  'daily_reward_sub': T('Her gün bir hediye seni bekler.', 'A gift is waiting for you every day.'),
  'parent_gate': T('Ebeveyn Kapısı', 'Parental Gate'),
  'setup': T('Kurulum ve Kontroller', 'Setup and Controls'),
  'setup_tool': T('Giriş ve Kontroller', 'Input and Controls'),
  'review_controls': T('Kontrolleri incele', 'Review the controls'),
};

String rdFlowTx(String key, String lang, [List<Object> args = const []]) {
  var s = (kRdFlowTx[key] ?? T(key, key)).of(lang);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}

/// Kategori kartlarının çerçeve vurguları (referanstaki gibi kart kart değişir).
const List<Color> kRdFlowAccents = [
  Color(0xFF9B6BFF),
  Color(0xFF7C6CF2),
  Color(0xFFE5679A),
  Color(0xFF2FB59A),
  Color(0xFFE08A4A),
  Color(0xFF4A90D9),
];

/// Akış ekranı gövdesi: üstte geri, merkez rozeti ve adı, menü düğmesi;
/// büyük başlık, alt başlık; satırlar ve düğmeler.
class RdFlowPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? note;
  final String hubTitle;
  final Widget? badge;
  final VoidCallback? onMenu;
  final bool back;
  final List<Widget> children;
  final Key? listKey;
  const RdFlowPage({
    super.key,
    required this.title,
    this.subtitle,
    this.note,
    required this.hubTitle,
    this.badge,
    this.onMenu,
    this.back = true,
    required this.children,
    this.listKey,
  });

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final d = RdScope.d(context);
    final kit = d.kit != null;
    final head = kit ? Colors.white : p.text;
    return ListView(key: listKey, padding: const EdgeInsets.only(bottom: 20), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 6, 0),
        child: Row(children: [
          if (back)
            RdIconBtn(Icons.arrow_back_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip, onTap: () => Navigator.of(context).maybePop()),
          if (back) const SizedBox(width: 6),
          badge ?? const RdHubBadge(size: 34),
          const SizedBox(width: 8),
          Expanded(
            child: Text(hubTitle,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: head, fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          if (onMenu != null)
            RdIconBtn(Icons.menu_rounded,
                key: const ValueKey('rd-flow-menu'), tooltip: rdFlowTx('menu', RdScope.of(context).lang), color: p.button.first, onTap: onMenu),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 2),
        child: Text(title,
            style: kit
                ? const TextStyle(color: Colors.white, fontSize: 32, height: 1.1, fontWeight: FontWeight.w900,
                    shadows: [Shadow(blurRadius: 8, color: Color(0xAA000000), offset: Offset(0, 2))])
                : rdTitle(p, 30, italic: d.italic)),
      ),
      if (subtitle != null && subtitle!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
          child: Text(subtitle!, style: TextStyle(color: kit ? Colors.white70 : p.sub, fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      if (note != null && note!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
          child: Text(note!, style: TextStyle(color: kit ? Colors.white : p.text, fontSize: 16, height: 1.35, fontWeight: FontWeight.w600)),
        ),
      const SizedBox(height: 4),
      ...children,
    ]);
  }
}

/// Satır simgesi: merkez düğme renginde parlak kare (ya da merkez çizimi).
class RdFlowIcon extends StatelessWidget {
  final IconData icon;
  final String? image;
  final double size;
  const RdFlowIcon(this.icon, {super.key, this.image, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final glyph = Icon(icon, color: p.onButton, size: size * 0.58);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.button),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1),
        boxShadow: [BoxShadow(color: p.button.last.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(child: image == null ? glyph : RdKitImage(image!, width: size * 0.8, height: size * 0.8, fallback: glyph)),
    );
  }
}

/// Akış satırı (simge/çizim, başlık, alt başlık, sağda ok).
class RdFlowRow extends StatelessWidget {
  final IconData icon;
  final String? image;
  final Widget? art;
  final String title;
  final String? sub;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool selected;
  final Key? rowKey;
  const RdFlowRow(
      {super.key, this.icon = Icons.auto_awesome_rounded, this.image, this.art, required this.title, this.sub, this.onTap, this.trailing, this.selected = false, this.rowKey});

  @override
  Widget build(BuildContext context) =>
      RdRow(rowKey: rowKey, art: art ?? RdFlowIcon(icon, image: image), title: title, sub: sub, onTap: onTap, trailing: trailing, selected: selected);
}

/// Akış düğmesi (birincil: parlak merkez düğmesi; ikincil: çerçeveli).
class RdFlowButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback? onTap;
  final Key? buttonKey;
  const RdFlowButton(this.label, {super.key, this.primary = false, this.onTap, this.buttonKey});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 5, 14, 5),
        child: RdButton(label,
            icon: primary ? Icons.chevron_right_rounded : null, secondary: !primary, height: primary ? 52 : 48, fontSize: primary ? 19 : 17, onTap: onTap, buttonKey: buttonKey),
      );
}

/// Kategori kartı: çizim, ad, içerik sayısı; çerçeve rengi karta göre.
class RdFlowCategoryCard extends StatelessWidget {
  final String title;
  final String count;
  final Widget Function(double size) art;
  final Color accent;
  final VoidCallback onTap;
  final Key? cardKey;
  const RdFlowCategoryCard(
      {super.key, required this.title, required this.count, required this.art, required this.accent, required this.onTap, this.cardKey});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final kit = RdScope.d(context).kit != null;
    final fg = kit ? Colors.white : p.cardText;
    return Semantics(
      button: true,
      label: '$title, $count',
      child: Material(
        key: cardKey,
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.card),
              border: Border.all(color: accent.withValues(alpha: 0.9), width: 1.6),
              boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.28), blurRadius: 12, offset: const Offset(0, 3))],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: LayoutBuilder(builder: (c, box) {
                final s = (box.maxWidth * 0.42).clamp(40.0, 72.0);
                return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(s * 0.2), child: SizedBox(width: s, height: s, child: art(s))),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded, color: accent, size: 26),
                  ]),
                  const SizedBox(height: 8),
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w900, height: 1.15)),
                  const SizedBox(height: 4),
                  Text(count, style: TextStyle(color: fg.withValues(alpha: 0.78), fontSize: 12.5, fontWeight: FontWeight.w700)),
                ]);
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// İki sütunlu kategori ızgarası.
class RdFlowGrid extends StatelessWidget {
  final List<Widget> children;
  const RdFlowGrid(this.children, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: LayoutBuilder(builder: (c, box) {
          final w = (box.maxWidth - 10) / 2;
          return Wrap(spacing: 10, runSpacing: 10, children: [for (final ch in children) SizedBox(width: w, child: ch)]);
        }),
      );
}

/// Bölüm başlığı (ana sayfa aşağı kaydırma: "Kategoriler" + menü düğmesi).
class RdFlowSectionHead extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onMenu;
  const RdFlowSectionHead(this.title, {super.key, this.subtitle, this.onMenu});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final d = RdScope.d(context);
    final kit = d.kit != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 8, 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: kit
                    ? const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900,
                        shadows: [Shadow(blurRadius: 8, color: Color(0xAA000000), offset: Offset(0, 2))])
                    : rdTitle(p, 26, italic: d.italic)),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(subtitle!, style: TextStyle(color: kit ? Colors.white70 : p.sub, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
          ]),
        ),
        if (onMenu != null)
          RdIconBtn(Icons.menu_rounded,
              key: const ValueKey('rd-home-menu'), tooltip: rdFlowTx('menu', RdScope.of(context).lang), color: p.button.first, onTap: onMenu),
      ]),
    );
  }
}

/// Uygulama içi metin (koşullar / gizlilik): başlıklar ve paragraflar kart içinde.
class RdFlowPolicyText extends StatelessWidget {
  final String text;
  const RdFlowPolicyText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final blocks = <Widget>[];
    for (final raw in text.split('\n')) {
      final l = raw.trimRight();
      if (l.isEmpty) continue;
      if (l.startsWith('# ')) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(l.substring(2), style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w900)),
        ));
      } else if (blocks.isEmpty) {
        blocks.add(Text(l, style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w900)));
      } else {
        blocks.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(l, style: TextStyle(color: p.cardText.withValues(alpha: 0.92), fontSize: 14, height: 1.45)),
        ));
      }
    }
    return RdCard(key: const ValueKey('rd-privacy-text'), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: blocks));
  }
}

/// Merkezin uygulama içi koşul ve gizlilik metni (yoksa boş).
String rdPolicyText(String hubId) => rdTerms[hubId] ?? '';

/// Dil listesi satırları (33 dil; seçili olan işaretli).
List<Widget> rdLanguageRows(BuildContext context, String current, ValueChanged<String> onPick, {String? deviceLabel, VoidCallback? onDevice, bool deviceOn = false}) {
  final p = RdScope.p(context);
  return [
    if (onDevice != null)
      RdFlowRow(
        rowKey: const ValueKey('rd-lang-device'),
        icon: Icons.phone_android_rounded,
        title: deviceLabel ?? '',
        selected: deviceOn,
        trailing: deviceOn ? Icon(Icons.check_circle_rounded, color: p.button.first, size: 28) : const SizedBox(width: 28),
        onTap: onDevice,
      ),
    for (final l in Strings.languages)
      RdFlowRow(
        rowKey: ValueKey('rd-lang-$l'),
        icon: Icons.translate_rounded,
        title: Strings.languageNames[l] ?? l,
        selected: !deviceOn && l == current,
        trailing: !deviceOn && l == current ? Icon(Icons.check_circle_rounded, color: p.button.first, size: 28) : const SizedBox(width: 28),
        onTap: () => onPick(l),
      ),
  ];
}

/// Türkçe başlığı karşılaştırma anahtarına çevirir (küçük harf, ASCII, _).
String rdFold(String s) {
  const from = 'çğıöşüâîûÇĞİIÖŞÜÂÎÛ';
  const to = 'cgiosuaiucgiiosuaiu';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch.toLowerCase());
  }
  return b.toString().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
}
