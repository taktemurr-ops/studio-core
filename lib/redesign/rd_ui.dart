/// Yeni merkez tasarımının ortak yapı taşları: zemin, üst çubuk, düğmeler,
/// çipler, kartlar, kutular, satırlar, alt gezinme, kupa ve şerit çizimleri.
/// Renkler [RdDesign.p] paletinden gelir; boyutlar tasarım PNG'lerindeki
/// oranlara göre (259×623 telefon çerçevesi → 360 dp genişlik) seçildi.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:url_launcher/url_launcher.dart';

import '../app/covers.dart';
import '../app/services/store_backend.dart';
import '../app/studio_apps.dart';
import '../core/strings.dart';
import 'rd_design.dart';

/// Ortak metinler (33 dil: çekirdek anahtarı varsa onu, yoksa tr/en +
/// ifade tablosu).
class RdTx {
  final String lang;
  const RdTx(this.lang);

  static const _t = <String, T>{
    'start': T('Başla', 'Start'),
    'explore': T('Keşfet', 'Explore'),
    'home': T('Ana Sayfa', 'Home'),
    'hello': T('Merhaba!', 'Hello!'),
    'all': T('Tümü', 'All'),
    'see_all': T('Tümünü Gör', 'See All'),
    'featured': T('Öne Çıkanlar', 'Featured'),
    'popular': T('Popüler', 'Popular'),
    'categories': T('Kategoriler', 'Categories'),
    'search': T('Ara…', 'Search…'),
    'no_results': T('Sonuç bulunamadı', 'No results'),
    'how_to': T('Nasıl Oynanır?', 'How to Play?'),
    'about_game': T('Oyun Hakkında', 'About the Game'),
    'game_menu': T('Oyun Menüsü', 'Game Menu'),
    'options': T('Oyun Seçenekleri', 'Game Options'),
    'difficulty': T('Zorluk', 'Difficulty'),
    'difficulty_level': T('Zorluk Seviyesi', 'Difficulty Level'),
    'mode': T('Oyun Modu', 'Game Mode'),
    'theme': T('Tema', 'Theme'),
    'easy': T('Kolay', 'Easy'),
    'medium': T('Orta', 'Medium'),
    'hard': T('Zor', 'Hard'),
    'expert': T('Uzman', 'Expert'),
    'master': T('Usta', 'Master'),
    'standard': T('Standart', 'Standard'),
    'easy_d': T('Daha rahat oyun', 'A more relaxed game'),
    'medium_d': T('Dengeli zorluk', 'Balanced difficulty'),
    'hard_d': T('Gerçek meydan okuma', 'A real challenge'),
    'standard_d': T('Uyarlanır zorluk', 'Adaptive difficulty'),
    'classic_n': T('Klasik {0}', 'Classic {0}'),
    'draw_n': T('{0} Kart Çek', 'Draw {0}'),
    'mode_for': T('{0} için oyun modunu seç', 'Choose the game mode for {0}'),
    'levels': T('Bölümler', 'Levels'),
    'hard_mode': T('Zor Mod', 'Hard Mode'),
    'level_n': T('Bölüm {0}', 'Level {0}'),
    'opp_online': T('Çevrimiçi Rakip', 'Online Opponent'),
    'opp_online_d': T('Anlık maç yap', 'Play a live match'),
    'opp_ai': T('Bilgisayara Karşı', 'Against Computer'),
    'opp_ai_d': T('Zorluk seç', 'Choose difficulty'),
    'opp_local': T('Aynı Cihazda', 'Same Device'),
    'opp_local_d': T('Arkadaşınla oyna', 'Play with a friend'),
    'opp_invite': T('Davet Et', 'Invite'),
    'opp_invite_d': T('Bağlantı ile maç başlat', 'Start a match with a link'),
    'players': T('Oyuncu Sayısı', 'Players'),
    'team_n': T('{0}. Takım', 'Team {0}'),
    'add_team': T('Takım Ekle', 'Add Team'),
    'auto': T('Otomatik', 'Automatic'),
    'manual': T('Manuel', 'Manual'),
    'new_game': T('Yeni Oyun', 'New Game'),
    'to_menu': T('Menüye Dön', 'Back to Menu'),
    'game_done': T('Oyunu Tamamladınız', 'You completed the game'),
    'daily_sub': T('Her gün yeni bir {0} mücadelesi', 'A new {0} challenge every day'),
    'todays_deal': T('Bugünün Dağıtımı', "Today's Deal"),
    'special_deal': T('Özel dağıtım', 'Special deal'),
    'daily_challenge': T('Günlük meydan okuma', 'Daily challenge'),
    'keep_streak': T('Serini koru', 'Keep your streak'),
    'saved_games': T('Kayıtlı Oyunlar', 'Saved Games'),
    'play_again': T('Tekrar Oyna', 'Play Again'),
    'next_level': T('Sonraki Bölüm', 'Next Level'),
    'continue': T('Devam Et', 'Continue'),
    'back_home': T('Ana Sayfaya Dön', 'Back to Home'),
    'level_done': T('Bölüm tamamlandı', 'Level completed'),
    'no_hint_used': T('İpucu kullanmadan', 'Without hints'),
    'three_stars': T('3 yıldız', '3 stars'),
    'won': T('Kazandın!', 'You won!'),
    'lost': T('Bu sefer olmadı', 'Not this time'),
    'try_again_d': T('Bir daha dene, daha iyisini yaparsın!', 'Try again, you can do better!'),
    'good_game': T('Güzel bir oyundu!', 'That was a good game!'),
    'stars_earned': T('Kazanılan Yıldız', 'Stars Earned'),
    'time': T('Süre', 'Time'),
    'moves': T('Hamle', 'Moves'),
    'score': T('Puan', 'Score'),
    'hints': T('İpucu', 'Hints'),
    'today': T('Bugün', 'Today'),
    'yesterday': T('Dün', 'Yesterday'),
    'this_week': T('Bu Hafta', 'This Week'),
    'earlier': T('Daha Önce', 'Earlier'),
    'daily_streak': T('Günlük Seri', 'Daily Streak'),
    'today_challenge': T('Bugünün Meydan Okuması', "Today's Challenge"),
    'solve': T('Çöz', 'Solve'),
    'claim': T('Ödülü Al', 'Claim Reward'),
    'claimed': T('Alındı', 'Claimed'),
    'progress': T('İlerleme', 'Progress'),
    'player': T('Oyuncu', 'Player'),
    'edit_name': T('Adını değiştir', 'Change name'),
    'more': T('Diğer', 'More'),
    'shop': T('Mağaza', 'Shop'),
    'feedback': T('Geri bildirim gönder', 'Send feedback'),
    'other_apps': T('Diğer uygulamalarımız', 'More of our apps'),
    'parents': T('Ebeveyn paneli', 'Parent panel'),
    'tournament': T('Aile Turnuvası', 'Family Tournament'),
    'leaderboard': T('Sıralama', 'Leaderboard'),
    'tv_remote': T('TV kumandası', 'TV remote'),
    'empty_saved': T('Detay ekranındaki kalple oyunları kaydet.', 'Save games with the heart on the detail screen.'),
    'empty_saved_tools': T('Detay ekranındaki kalple araçları kaydet.', 'Save tools with the heart on the detail screen.'),
    'empty_recent': T('Henüz bir şey açmadın.', "You haven't opened anything yet."),
    'empty_history': T('Geçmiş, kullandıkça burada birikir.', 'Your history builds up here as you use the app.'),
    'played_n': T('{0} kez', '{0} times'),
    'games_played': T('Oynanan Oyunlar', 'Games Played'),
    'completed': T('Tamamlanan', 'Completed'),
    'stars': T('Yıldız', 'Stars'),
    'streak_days': T('{0} gün', '{0} days'),
    'player_level': T('Seviye {0}', 'Level {0}'),
    'best_score': T('En Yüksek Puan', 'Best Score'),
    'favorites': T('Favoriler', 'Favourites'),
    'uses': T('Kullanım', 'Uses'),
    'tools_used': T('Kullanılan Araç', 'Tools Used'),
    'active_days': T('Aktif Gün', 'Active Days'),
    'xp': T('Deneyim', 'Experience'),
    'achievements_n': T('Başarım', 'Achievements'),
    'tools_n': T('{0} araç', '{0} tools'),
    'games_n': T('{0} oyun', '{0} games'),
    'locked': T('Kilitli', 'Locked'),
    'tree_points': T('Ustalık Puanı', 'Mastery Points'),
    'week_goal': T('Haftalık Hedef', 'Weekly Goal'),
    'days_of_7': T('{0} / 7 gün', '{0} / 7 days'),
    'daily_goal': T('Günlük İlerleme', 'Daily Progress'),
    'goal_tools': T('Bugün {0} farklı araç kullan', 'Use {0} different tools today'),
    'usage_time': T('Kullanım süresi', 'Time used'),
    'opened_n': T('Toplam açılış', 'Total opens'),
    'reopen': T('Yeniden Aç', 'Open Again'),
    'select_n': T('{0} seçildi', '{0} selected'),
    'tools': T('Araçlar', 'Tools'),
    'stickers': T('Çıkartmalar', 'Stickers'),
    'sticker_hint': T('Bir oyunu bitirince çıkartması açılır.', 'Finish a game to unlock its sticker.'),
    'program_hint': T('Bugünkü egzersizleri tamamla', "Complete today's exercises"),
    'rounds': T('Turlar', 'Rounds'),
    'champion': T('Şampiyon', 'Champion'),
    'start_tournament': T('Turnuvayı Başlat', 'Start Tournament'),
    'duel_play': T('Eşleş ve Oyna', 'Match and Play'),
    'mins': T('{0} dk', '{0} min'),
    'secs': T('{0} sn', '{0} s'),
    'mode_select': T('Mod', 'Mode'),
    'apply': T('Uygula', 'Apply'),
    'disclaimer_note': T('Bilgilendirme amaçlıdır.', 'For information only.'),
    'game_hubs': T('Oyunlarımız', 'Our Games'),
    'app_hubs': T('Uygulamalarımız', 'Our Apps'),
    'soon': T('Yakında', 'Coming soon'),
    'get': T('Mağazada Aç', 'Open in Store'),
    'more_apps_sub': T('Stüdyomuzun bütün oyun ve uygulama merkezleri', "All of our studio's game and app hubs"),
  };

  String t(String key, [List<Object?> args = const []]) {
    final v = _t[key];
    if (v == null) return key;
    var s = v.of(lang);
    for (var i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }

  /// Çekirdek metin (33 dil).
  String core(String key, [Map<String, Object> p = const {}]) => Strings(lang).t(key, p);
}

/// Tasarım ve dil kapsamı.
class RdScope extends InheritedWidget {
  final RdDesign design;
  final String lang;
  const RdScope({super.key, required this.design, required this.lang, required super.child});

  static RdScope of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<RdScope>()!;
  static RdDesign d(BuildContext c) => of(c).design;
  static RdPalette p(BuildContext c) => of(c).design.p;

  @override
  bool updateShouldNotify(RdScope old) => old.design != design || old.lang != lang;
}

TextStyle rdTitle(RdPalette p, double size, {bool italic = false, Color? color, FontWeight w = FontWeight.w900}) =>
    TextStyle(
      color: color ?? p.text,
      fontSize: size,
      height: 1.1,
      fontWeight: w,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      shadows: (color ?? p.text).computeLuminance() > 0.5
          ? const [Shadow(blurRadius: 6, color: Color(0x66000000), offset: Offset(0, 2))]
          : null,
    );

/// Zemin: degrade + yumuşak parıltı.
class RdBackdrop extends StatelessWidget {
  final List<Color> colors;
  final Widget child;
  const RdBackdrop({super.key, required this.colors, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.75),
            radius: 1.1,
            colors: [Colors.white.withValues(alpha: colors.first.computeLuminance() > 0.45 ? 0.0 : 0.07), Colors.transparent],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Yuvarlak, yarı saydam simge düğmesi (geri, bildirim, arama, kalp, paylaş).
class RdIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;
  final Color? color;
  final Color? fill;
  final double size;
  const RdIconBtn(this.icon, {super.key, this.onTap, required this.tooltip, this.color, this.fill, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final light = p.lightBg;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkResponse(
          onTap: onTap,
          radius: size * 0.7,
          child: Container(
            width: math.max(size, 44),
            height: math.max(size, 44),
            alignment: Alignment.center,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill ?? (light ? Colors.white : Colors.white.withValues(alpha: 0.10)),
                border: Border.all(color: light ? p.border : Colors.white.withValues(alpha: 0.18)),
                boxShadow: light ? [BoxShadow(color: p.text.withValues(alpha: 0.10), blurRadius: 6)] : null,
              ),
              child: Icon(icon, color: color ?? p.text, size: size * 0.55),
            ),
          ),
        ),
      ),
    );
  }
}

/// Üst çubuk: sol öğe (geri ya da merkez simgesi), başlık, alt başlık, sağ düğmeler.
class RdTopBar extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool center;
  final double size;
  final bool? italic;
  const RdTopBar(
      {super.key, this.leading, required this.title, this.subtitle, this.actions = const [], this.center = false, this.size = 22, this.italic});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final kit = d.kit != null;
    final ts = kit ? (italic == false ? size : math.max(size, 30.0)) : size;
    final it = italic ?? d.italic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
      child: Row(children: [
        if (leading != null) leading!,
        if (leading != null) const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  maxLines: kit ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: center ? TextAlign.center : TextAlign.start,
                  style: kit
                      ? TextStyle(
                          color: Colors.white,
                          fontSize: ts,
                          height: 1.05,
                          fontWeight: it ? FontWeight.w900 : FontWeight.w700,
                          fontStyle: it ? FontStyle.italic : FontStyle.normal,
                          shadows: const [Shadow(blurRadius: 8, color: Color(0xAA000000), offset: Offset(0, 2))])
                      : rdTitle(d.p, size, italic: d.italic)),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: center ? TextAlign.center : TextAlign.start,
                      style: kit
                          ? const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)
                          : TextStyle(color: d.p.sub, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
        ),
        ...actions,
      ]),
    );
  }
}

/// Merkez simgesi rozeti (Taktemurr logosu yerine).
class RdHubBadge extends StatelessWidget {
  final double size;
  const RdHubBadge({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final logo = d.appArt?.logo;
    if (logo != null) return RdKitImage(logo, width: size * 1.15, height: size * 1.15, fallback: _plain(d));
    return _plain(d);
  }

  Widget _plain(RdDesign d) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(d.iconColor, Colors.white, 0.25)!, Color.lerp(d.iconColor, Colors.black, 0.25)!],
        ),
        boxShadow: [BoxShadow(color: d.iconColor.withValues(alpha: 0.45), blurRadius: size * 0.3)],
      ),
      child: Icon(d.icon, color: Colors.white, size: size * 0.66),
    );
  }
}

/// Ana düğme (sarı/turuncu/yeşil degrade, büyük yuvarlak).
class RdButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool secondary;
  final double height;
  final double fontSize;
  final Key? buttonKey;
  const RdButton(this.label,
      {super.key, this.icon = Icons.play_arrow_rounded, this.onTap, this.secondary = false, this.height = 54, this.fontSize = 20, this.buttonKey});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    // Zengin görsel paketli merkez: parlak düğme (kartta altın, görsel
    // paketli merkezlerde merkez renginde).
    if (RdScope.d(context).kit != null || RdScope.d(context).art != null) {
      return RdGlossButton(label,
          icon: icon, onTap: onTap, height: height < 50 ? height : height + 4, fontSize: fontSize + (height < 50 ? 0 : 3), buttonKey: buttonKey, secondary: secondary);
    }
    final fg = secondary ? (p.lightBg ? p.text : Colors.white) : p.onButton;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        key: buttonKey,
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(height / 2),
          onTap: onTap,
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height / 2),
              gradient: secondary
                  ? null
                  : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.button),
              color: secondary ? (p.lightBg ? Colors.white : Colors.white.withValues(alpha: 0.08)) : null,
              border: Border.all(
                  color: secondary ? (p.lightBg ? p.border : Colors.white.withValues(alpha: 0.25)) : Color.lerp(p.button.first, Colors.white, 0.4)!,
                  width: 1.5),
              boxShadow: secondary ? null : [BoxShadow(color: p.button.last.withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 4))],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (icon != null) Icon(icon, color: fg, size: fontSize * 1.3),
                    if (icon != null) const SizedBox(width: 8),
                    Text(label, style: TextStyle(color: fg, fontSize: fontSize, fontWeight: FontWeight.w900)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Küçük "Oyna" hapı (kahraman kartında).
class RdPill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  const RdPill(this.label, {super.key, this.onTap, this.icon = Icons.play_arrow_rounded});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.button),
            boxShadow: [BoxShadow(color: p.button.last.withValues(alpha: 0.5), blurRadius: 10)],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: p.onButton, size: 22),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.onButton, fontSize: 17, fontWeight: FontWeight.w900)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Çip sırası (yatay kaydırmalı).
class RdChips extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  const RdChips({super.key, required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (c, i) {
          final on = i == selected;
          return Semantics(
            button: true,
            selected: on,
            label: labels[i],
            child: GestureDetector(
              onTap: () => onSelect(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: on ? LinearGradient(colors: p.button) : null,
                  color: on ? null : (p.lightBg ? Colors.white : Colors.white.withValues(alpha: 0.08)),
                  border: Border.all(
                      color: on ? Color.lerp(p.button.first, Colors.white, 0.5)! : (p.lightBg ? p.border : Colors.white.withValues(alpha: 0.22)),
                      width: on ? 2 : 1),
                ),
                child: Text(labels[i],
                    style: TextStyle(
                        color: on ? p.onButton : (p.lightBg ? p.text : Colors.white),
                        fontSize: 13,
                        fontWeight: on ? FontWeight.w900 : FontWeight.w700)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Sekme hapları (Koleksiyon: Oyunlarım / Son Oynananlar …).
class RdTabs extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  const RdTabs({super.key, required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: labels[i],
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: i == selected ? LinearGradient(colors: p.button) : null,
                    color: i == selected ? null : (p.lightBg ? Colors.white : Colors.white.withValues(alpha: 0.08)),
                    border: Border.all(color: p.lightBg ? p.border : Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(labels[i],
                        style: TextStyle(
                            color: i == selected ? p.onButton : (p.lightBg ? p.text : Colors.white),
                            fontSize: 14,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

/// Kart zemini (degrade + ince parlak çerçeve).
class RdCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final List<Color>? colors;
  final double radius;
  final bool selected;
  final String? semantics;
  const RdCard(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(12),
      this.margin = const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      this.colors,
      this.radius = 18,
      this.selected = false,
      this.semantics});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final c = colors ?? p.card;
    final deco = BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: c),
        border: Border.all(
            color: selected ? p.button.first : (p.lightCard ? p.border : p.border.withValues(alpha: 0.55)),
            width: selected ? 2.5 : 1.2),
        boxShadow: [
          if (selected) BoxShadow(color: p.button.first.withValues(alpha: 0.5), blurRadius: 14),
          if (!selected) BoxShadow(color: (p.lightCard ? p.text : p.border).withValues(alpha: p.lightCard ? 0.08 : 0.18), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      );
    // İçerik (görseller dahil) kartın yuvarlak köşelerinden taşmaz.
    final inner = ClipRRect(
      borderRadius: BorderRadius.circular(math.max(0, radius - (selected ? 2.5 : 1.2))),
      child: Padding(padding: padding, child: child),
    );
    Widget box;
    if (onTap != null) {
      box = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Ink(decoration: deco, child: inner),
        ),
      );
    } else {
      box = Container(decoration: deco, child: inner);
    }
    if (semantics != null) box = Semantics(button: onTap != null, label: semantics, child: box);
    return Padding(padding: margin, child: box);
  }
}

/// Oyun/araç görseli: çekirdek kapağı (CoverArt) ya da degrade simge.
class RdArt extends StatelessWidget {
  final GameCover? cover;
  final Color color;
  final IconData icon;
  final double size;
  final double radius;
  const RdArt({super.key, this.cover, required this.color, required this.icon, required this.size, this.radius = 14});

  @override
  Widget build(BuildContext context) {
    if (cover != null) return CoverArt(cover: cover!, color: color, size: size, radius: radius);
    // Parlama dairesi simgenin yuvarlak köşelerinden dışarı taşmasın diye kırpılır.
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.18)!, Color.lerp(color, Colors.black, 0.35)!],
        ),
      ),
      child: Stack(children: [
        Positioned(
          right: -size * 0.12,
          top: -size * 0.12,
          child: Container(
            width: size * 0.6,
            height: size * 0.6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12)),
          ),
        ),
        Center(child: Icon(icon, color: Colors.white, size: size * 0.55)),
      ]),
      ),
    );
  }
}

/// Izgara kutusu: büyük görsel, altında ad; isteğe bağlı kalp.
class RdTile extends StatelessWidget {
  final Widget Function(double size) art;
  final String title;
  final VoidCallback onTap;
  final bool? fav;

  /// Kalbe dokununca favori ekler/çıkarır (verilmezse kalp yalnız gösterge).
  final VoidCallback? onFav;
  final bool busy;
  final bool textOnArt;
  final Key? tileKey;

  /// Oyun rengi: tasarım kutu zeminini bu renkle boyar ([RdDesign.tint]).
  final Color? tint;
  const RdTile(
      {super.key,
      required this.art,
      required this.title,
      required this.onTap,
      this.fav,
      this.onFav,
      this.busy = false,
      this.textOnArt = false,
      this.tileKey,
      this.tint});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final p = d.p;
    final mode = tint == null ? RdTint.none : d.tint;
    final bg = switch (mode) {
      RdTint.strong => [Color.lerp(tint!, Colors.white, 0.12)!, Color.lerp(tint!, Colors.black, 0.25)!],
      RdTint.pastel => [Color.lerp(tint!, Colors.white, 0.78)!, Color.lerp(tint!, Colors.white, 0.62)!],
      RdTint.none => p.card,
    };
    final fg = mode == RdTint.strong ? Colors.white : p.cardText;
    return Semantics(
      button: true,
      label: title,
      child: Material(
        key: tileKey,
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bg),
              border: Border.all(
                  color: mode != RdTint.none ? Colors.white.withValues(alpha: 0.8) : (p.lightCard ? p.border : p.border.withValues(alpha: 0.6)),
                  width: 1.3),
              boxShadow: [BoxShadow(color: (p.lightCard ? p.text : p.border).withValues(alpha: p.lightCard ? 0.08 : 0.22), blurRadius: 10)],
            ),
            // Görsel, kalp ve yazı kutunun yuvarlak köşelerinden taşmaz.
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.7),
              child: LayoutBuilder(builder: (c, box) {
              final w = box.maxWidth;
              final artSize = math.max(24.0, math.min(w - 20, box.maxHeight - 44));
              return Stack(children: [
                Column(children: [
                  const SizedBox(height: 10),
                  Center(child: Stack(alignment: Alignment.center, children: [
                    art(artSize),
                    if (busy) const CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  ])),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: w - 12,
                            child: Text(title,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: fg, fontSize: 15, height: 1.1, fontWeight: FontWeight.w900)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
                if (fav != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: onFav == null
                        ? Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(fav! ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: fav! ? const Color(0xFFFF4F7A) : p.cardText.withValues(alpha: 0.8), size: 20),
                          )
                        : IconButton(
                            key: tileKey == null ? null : ValueKey('${(tileKey as ValueKey).value}-fav'),
                            tooltip: fav! ? 'Favorilerden çıkar' : 'Favorilere ekle',
                            visualDensity: VisualDensity.compact,
                            onPressed: onFav,
                            icon: Icon(fav! ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: fav! ? const Color(0xFFFF4F7A) : p.cardText.withValues(alpha: 0.8), size: 22),
                          ),
                  ),
              ]);
            }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Liste satırı: görsel, ad, alt yazı, sağ öğe.
class RdRow extends StatelessWidget {
  final Widget? art;
  final String title;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  final Key? rowKey;
  const RdRow({super.key, this.art, required this.title, this.sub, this.trailing, this.onTap, this.selected = false, this.rowKey});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return RdCard(
      key: rowKey,
      onTap: onTap,
      selected: selected,
      semantics: title,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(children: [
        if (art != null) art!,
        if (art != null) const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RdScope.d(context).kit != null
                    ? const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)
                    : TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w900)),
            if (sub != null && sub!.isNotEmpty)
              Text(sub!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.cardText.withValues(alpha: 0.78), fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
        if (trailing != null) const SizedBox(width: 8),
        trailing ?? Icon(Icons.chevron_right_rounded, color: p.cardText.withValues(alpha: 0.85), size: 28),
      ]),
    );
  }
}

/// Sarı yuvarlak oynat düğmesi (liste satırı sağında).
class RdPlayDot extends StatelessWidget {
  final double size;
  const RdPlayDot({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: p.button)),
      child: Icon(Icons.play_arrow_rounded, color: p.onButton, size: size * 0.7),
    );
  }
}

/// Radyo düğmesi (seçili: sarı dolu + onay).
class RdRadio extends StatelessWidget {
  final bool on;
  const RdRadio(this.on, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: on ? LinearGradient(colors: p.button) : null,
        border: Border.all(color: on ? Colors.white : p.cardText.withValues(alpha: 0.7), width: 2),
      ),
      child: on ? Icon(Icons.check_rounded, color: p.onButton, size: 18) : null,
    );
  }
}

/// İstatistik / eylem kutusu: simge, etiket, (isteğe bağlı) değer.
class RdBoxTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Color? iconColor;
  const RdBoxTile({super.key, required this.icon, required this.label, this.value, this.onTap, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return RdCard(
      onTap: onTap,
      semantics: value == null ? label : '$label: $value',
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      radius: 16,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: iconColor ?? p.accent, size: 28),
        const SizedBox(height: 4),
        Text(label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.cardText.withValues(alpha: 0.9), fontSize: 12, height: 1.1, fontWeight: FontWeight.w700)),
        if (value != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value!, style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ),
      ]),
    );
  }
}

/// Kutu sırası (eşit genişlik).
class RdBoxRow extends StatelessWidget {
  final List<Widget> children;
  const RdBoxRow(this.children, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: children[i]),
          ],
        ]),
      ),
    );
  }
}

/// İlerleme çubuğu.
class RdBar extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;
  const RdBar(this.value, {super.key, this.color, this.height = 12});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height),
          color: p.lightCard ? const Color(0x1A000000) : Colors.black.withValues(alpha: 0.35),
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: v,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height),
              gradient: LinearGradient(colors: [color ?? p.accent, Color.lerp(color ?? p.accent, Colors.white, 0.3)!]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sayfa noktaları.
class RdDots extends StatelessWidget {
  final int count;
  final int index;
  const RdDots(this.count, this.index, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == index ? p.button.first : (p.lightBg ? p.sub.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.35)),
          ),
        ),
    ]);
  }
}

/// Bölüm başlığı (simge, yazı, "Tümü >").
class RdHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? action;
  final VoidCallback? onAction;
  const RdHeader(this.title, {super.key, this.icon, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 2),
      child: Row(children: [
        if (icon != null) Icon(icon, color: p.button.first, size: RdScope.d(context).kit != null ? 28 : 22),
        if (icon != null) const SizedBox(width: 6),
        Expanded(
          child: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RdScope.d(context).kit != null
                  ? const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)
                  : TextStyle(color: p.text, fontSize: 18, fontWeight: FontWeight.w900)),
        ),
        if (onAction != null)
          Semantics(
            button: true,
            label: action,
            child: InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(action ?? '', style: TextStyle(color: p.text, fontSize: 13, fontWeight: FontWeight.w700)),
                  Icon(Icons.chevron_right_rounded, color: p.text, size: 20),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Alt gezinme: Ana Sayfa · Keşfet · Koleksiyon · Profil.
class RdNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<String> labels;
  const RdNavBar({super.key, required this.index, required this.onTap, required this.labels});

  static const _icons = [Icons.home_rounded, Icons.explore_rounded, Icons.layers_rounded, Icons.person_rounded];
  static const _outline = [Icons.home_outlined, Icons.explore_outlined, Icons.layers_outlined, Icons.person_outline_rounded];

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final light = p.lightBg;
    if (RdScope.d(context).kit != null) return _kit(context, p);
    return Container(
      margin: EdgeInsets.fromLTRB(10, 0, 10, 8 + MediaQuery.paddingOf(context).bottom),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: light ? Colors.white : Color.lerp(p.bg.last, Colors.black, 0.35)!.withValues(alpha: 0.92),
        border: Border.all(color: light ? p.border : Colors.white.withValues(alpha: 0.12)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: light ? 0.08 : 0.35), blurRadius: 14)],
      ),
      child: Row(children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              label: labels[i],
              child: InkWell(
                key: ValueKey('rd-nav-$i'),
                borderRadius: BorderRadius.circular(18),
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(i == index ? _icons[i] : _outline[i],
                        color: i == index ? p.active : (light ? p.sub : Colors.white.withValues(alpha: 0.85)), size: 26),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(labels[i],
                          maxLines: 1,
                          style: TextStyle(
                              color: i == index ? p.active : (light ? p.sub : Colors.white.withValues(alpha: 0.85)),
                              fontSize: 12,
                              fontWeight: i == index ? FontWeight.w900 : FontWeight.w600)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

extension _RdNavKit on RdNavBar {
  /// Zengin paket: tam genişlik koyu çubuk, ince üst çizgi, Keşfet büyüteç.
  Widget _kit(BuildContext context, RdPalette p) {
    const icons = [Icons.home_rounded, Icons.search_rounded, Icons.layers_rounded, Icons.person_rounded];
    const outline = [Icons.home_outlined, Icons.search_rounded, Icons.layers_outlined, Icons.person_outline_rounded];
    return Container(
      padding: EdgeInsets.fromLTRB(4, 8, 4, 6 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0A3A1C).withValues(alpha: 0.96), const Color(0xFF041C0D)],
        ),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.14))),
      ),
      child: Row(children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              label: labels[i],
              child: InkWell(
                key: ValueKey('rd-nav-$i'),
                borderRadius: BorderRadius.circular(18),
                onTap: () => onTap(i),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(i == index ? icons[i] : outline[i], color: i == index ? const Color(0xFFFFC83A) : Colors.white, size: 30),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(labels[i],
                        maxLines: 1,
                        style: TextStyle(
                            color: i == index ? const Color(0xFFFFC83A) : Colors.white,
                            fontSize: 14,
                            fontWeight: i == index ? FontWeight.w700 : FontWeight.w500)),
                  ),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Segmentli seçici (Kolay · Orta · Zor).
class RdSegmented extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  const RdSegmented({super.key, required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: p.lightBg ? Colors.white : Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: p.lightBg ? p.border : Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == selected,
              label: labels[i],
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: i == selected ? LinearGradient(colors: p.button) : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(labels[i],
                        style: TextStyle(
                            color: i == selected ? p.onButton : (p.lightBg ? p.text : Colors.white),
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Seri noktaları (7 gün; tamamlanan günler onaylı).
class RdStreak extends StatelessWidget {
  final List<bool> days;
  const RdStreak(this.days, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final kit = RdScope.d(context).kit != null;
    final sz = kit ? 40.0 : 28.0;
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      for (final on in days)
        Container(
          width: sz,
          height: sz,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? const Color(0xFF2FC45A) : (kit ? Colors.black.withValues(alpha: 0.25) : Colors.transparent),
            gradient: on && kit ? const RadialGradient(center: Alignment(-0.3, -0.4), colors: [Color(0xFF9CF5A0), Color(0xFF2BB34A), Color(0xFF0B6A22)]) : null,
            border: Border.all(color: on ? Colors.white : p.cardText.withValues(alpha: kit ? 0.35 : 0.5), width: 2),
            boxShadow: on && kit ? [BoxShadow(color: const Color(0xFF5CFF7A).withValues(alpha: 0.45), blurRadius: 8)] : null,
          ),
          child: on ? Icon(Icons.check_rounded, color: Colors.white, size: sz * 0.62) : null,
        ),
    ]);
  }
}

/// Kupa / yıldız + defne dalları + konfeti (sonuç ve özel ekranlar).
class RdTrophy extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;
  const RdTrophy({super.key, this.icon = Icons.emoji_events_rounded, this.size = 150, this.color});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final c = color ?? const Color(0xFFFFC83A);
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 1.5,
        height: size,
        child: CustomPaint(
          painter: _LaurelPainter(c, p.button.last),
          child: Center(
            child: Stack(alignment: Alignment.center, children: [
              Container(
                width: size * 0.75,
                height: size * 0.75,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [c.withValues(alpha: 0.55), Colors.transparent]),
                ),
              ),
              ShaderMask(
                shaderCallback: (r) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(c, Colors.white, 0.45)!, c, Color.lerp(c, const Color(0xFFB0600A), 0.55)!],
                ).createShader(r),
                child: Icon(icon, size: size * 0.68, color: Colors.white),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _LaurelPainter extends CustomPainter {
  final Color c;
  final Color confetti;
  _LaurelPainter(this.c, this.confetti);

  @override
  void paint(Canvas canvas, Size s) {
    final leaf = Paint()..color = Color.lerp(c, const Color(0xFFB07A10), 0.3)!;
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 6; i++) {
        final t = i / 5;
        final a = math.pi * (0.62 + 0.55 * t);
        final cx = s.width / 2 + side * math.cos(a) * s.height * -0.42;
        final cy = s.height * 0.52 - math.sin(a) * s.height * 0.36 + t * s.height * 0.08;
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(side * (0.6 - t * 1.1));
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: s.height * 0.075, height: s.height * 0.16), leaf);
        canvas.restore();
      }
    }
    final rnd = math.Random(7);
    final colors = [c, confetti, const Color(0xFF3BC4FF), const Color(0xFFFF4F9A), const Color(0xFF6AE04A)];
    for (var i = 0; i < 18; i++) {
      final paint = Paint()..color = colors[i % colors.length];
      final x = rnd.nextDouble() * s.width;
      final y = rnd.nextDouble() * s.height * 0.6;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rnd.nextDouble() * math.pi);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -2, 8, 4), const Radius.circular(1)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LaurelPainter o) => o.c != c;
}

/// Şerit başlık ("Harika!", "Tebrikler!", "Bölüm Tamamlandı!").
class RdRibbon extends StatelessWidget {
  final String text;
  const RdRibbon(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final base = p.lightBg ? const Color(0xFF7A3CF0) : Color.lerp(p.border, const Color(0xFFB0207A), 0.45)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: CustomPaint(
        painter: _RibbonPainter(base),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  shadows: [Shadow(blurRadius: 6, color: Color(0x88000000), offset: Offset(0, 2))],
                )),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  final Color c;
  _RibbonPainter(this.c);

  @override
  void paint(Canvas canvas, Size s) {
    final dark = Paint()..color = Color.lerp(c, Colors.black, 0.35)!;
    final h = s.height;
    for (final side in [0.0, 1.0]) {
      final x = side == 0 ? 0.0 : s.width;
      final dir = side == 0 ? 1.0 : -1.0;
      final path = Path()
        ..moveTo(x, h * 0.25)
        ..lineTo(x + dir * 30, h * 0.25)
        ..lineTo(x + dir * 30, h * 1.05)
        ..lineTo(x, h * 1.05)
        ..lineTo(x + dir * 12, h * 0.65)
        ..close();
      canvas.drawPath(path, dark);
    }
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(14, 0, s.width - 28, h * 0.92), const Radius.circular(10));
    canvas.drawRRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(c, Colors.white, 0.25)!, c],
          ).createShader(r.outerRect));
    canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFFFFD86A));
  }

  @override
  bool shouldRepaint(_RibbonPainter o) => o.c != c;
}

/// Yuvarlak ad baş harfi avatarı.
class RdAvatar extends StatelessWidget {
  final String name;
  final double size;

  /// Turnuva kozmetiği: avatar çerçevesi ('frame_laurel', 'frame_silver',
  /// 'frame_bronze'); null: merkezin düğme rengi.
  final String? frame;
  const RdAvatar(this.name, {super.key, this.size = 64, this.frame});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color.lerp(d.iconColor, Colors.white, 0.3)!, Color.lerp(d.iconColor, Colors.black, 0.3)!]),
        border: Border.all(color: _frameColor ?? d.p.button.first, width: frame == null ? 3 : 5),
        boxShadow: [BoxShadow(color: (_frameColor ?? d.p.button.first).withValues(alpha: 0.5), blurRadius: frame == null ? 12 : 18)],
      ),
      child: Icon(d.icon, color: Colors.white, size: size * 0.55),
    );
  }
}

extension on RdAvatar {
  Color? get _frameColor => switch (frame) {
        'frame_laurel' => const Color(0xFFFFC83A),
        'frame_silver' => const Color(0xFFD9DEE8),
        'frame_bronze' => const Color(0xFFCD8A4A),
        _ => null,
      };
}

/// Boş liste yazısı.
class RdEmpty extends StatelessWidget {
  final String text;
  final IconData icon;
  const RdEmpty(this.text, {super.key, this.icon = Icons.inbox_rounded});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Icon(icon, color: p.sub, size: 40),
        const SizedBox(height: 8),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// Giriş ekranı çizimi: merkez simgesi parıltılı rozet içinde, çevresinde
/// öne çıkan oyun/araç kapakları ve yıldızlar.
class RdSplashArt extends StatelessWidget {
  final List<Widget Function(double)> arts;
  final double size;
  const RdSplashArt({super.key, required this.arts, this.size = 240});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final s = size;
    final splash = d.appArt?.splash;
    if (splash != null) {
      return ExcludeSemantics(child: RdKitImage(splash, width: s * 1.2, height: s * 1.05));
    }
    final pos = [const Offset(-0.36, 0.22), const Offset(0.36, 0.18), const Offset(0.0, 0.40)];
    return ExcludeSemantics(
      child: SizedBox(
        width: s * 1.3,
        height: s,
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          Container(
            width: s * 0.95,
            height: s * 0.95,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [d.iconColor.withValues(alpha: 0.45), d.iconColor.withValues(alpha: 0.0)]),
            ),
          ),
          for (var i = 0; i < arts.length && i < 3; i++)
            Align(
              alignment: Alignment(pos[i].dx * 2.2, pos[i].dy * 2.0),
              child: Transform.rotate(
                angle: (i - 1) * 0.16,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s * 0.07),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 6))],
                  ),
                  child: arts[i](s * 0.42),
                ),
              ),
            ),
          Align(
            alignment: const Alignment(0, -0.55),
            child: Container(
              width: s * 0.52,
              height: s * 0.52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * 0.12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(d.iconColor, Colors.white, 0.3)!, Color.lerp(d.iconColor, Colors.black, 0.3)!],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 2),
                boxShadow: [BoxShadow(color: d.iconColor.withValues(alpha: 0.7), blurRadius: 30)],
              ),
              child: Icon(d.icon, color: Colors.white, size: s * 0.36),
            ),
          ),
          for (final o in const [Offset(-0.55, -0.7), Offset(0.6, -0.55), Offset(-0.7, 0.1), Offset(0.72, 0.3)])
            Align(alignment: Alignment(o.dx, o.dy), child: Icon(Icons.auto_awesome, color: Colors.white.withValues(alpha: 0.85), size: s * 0.08)),
        ]),
      ),
    );
  }
}

/// Büyük kahraman kartı (ad, kısa açıklama, düğme, sağda çizim).
class RdHero extends StatelessWidget {
  final String title;
  final String subtitle;
  final String button;
  final Widget Function(double) art;
  final VoidCallback onTap;
  final bool wideButton;
  const RdHero(
      {super.key, required this.title, required this.subtitle, required this.button, required this.art, required this.onTap, this.wideButton = false});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final p = d.p;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: p.heroBg),
        border: Border.all(color: p.lightBg ? Colors.white : p.border.withValues(alpha: 0.8), width: 1.5),
        boxShadow: [BoxShadow(color: p.border.withValues(alpha: 0.35), blurRadius: 16)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: LayoutBuilder(builder: (c, box) {
          final w = box.maxWidth;
          // Görsel sağda, kartın içinde, her kenardan eşit boşlukla durur;
          // yazılar solda kalan alana sığar (görselle çakışmaz).
          const pad = 14.0;
          final h = box.maxHeight.isFinite ? box.maxHeight : math.min(w * 0.42, 190.0) + 2 * pad;
          final artSize = math.max(0.0, math.min(math.min(w * 0.42, 190.0), h - 2 * pad));
          final textW = math.max(60.0, w - artSize - pad - 16 - 10);
          return Stack(children: [
            PositionedDirectional(
              end: pad,
              top: (h - artSize) / 2,
              width: artSize,
              height: artSize,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(artSize * 0.2),
                child: Center(child: FittedBox(fit: BoxFit.contain, child: Opacity(opacity: 0.95, child: art(artSize)))),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 16, artSize + pad + 10, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Yazılar kalan yüksekliğe sığar; düğme hep altta görünür.
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // Uzun ad ve büyük yazıda metin kesilmez, sığacak kadar küçülür.
                    Flexible(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.topStart,
                        child: SizedBox(
                          width: textW,
                          child: Text(title, maxLines: 3, style: rdTitle(p, 28, italic: d.italic, color: Colors.white)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      flex: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.topStart,
                        child: SizedBox(
                          width: textW,
                          child: Text(subtitle,
                              maxLines: 4,
                              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.25, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 8),
                if (wideButton)
                  SizedBox(width: double.infinity, child: RdButton(button, onTap: onTap, height: 48, fontSize: 18))
                else
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: RdPill(button, onTap: onTap)),
              ]),
            ),
          ]);
        }),
      ),
    );
  }
}


/// "Diğer uygulamalarımız" ekranı var mı: çocuk merkezinde yok (Aileler
/// politikası, çapraz tanıtım yok); yalnız Android ve web.
bool rdMoreAppsAvailable(RdDesign d) =>
    !d.kids && (kIsWeb || defaultTargetPlatform == TargetPlatform.android);

/// Stüdyonun diğer merkezlerini [studioApps]'ten (tek veri kaynağı) gösterir:
/// oyun ve uygulama merkezleri ayrı bölümlerde; yayında olmayanlar
/// "Yakında" rozetiyle, bağlantısız.
class RdMoreAppsPage extends StatelessWidget {
  final String hubId;

  /// Bağlantıyı açmadan önce sorulacak kapı (ör. ebeveyn kapısı); null: yok.
  final Future<bool> Function(BuildContext)? gate;
  const RdMoreAppsPage({super.key, required this.hubId, this.gate});

  static Future<void> open(StudioApp a) async {
    if (!a.released) return;
    if (StoreFlavor.current == StoreKind.google) {
      try {
        if (await launchUrl(a.marketUrl, mode: LaunchMode.externalApplication)) return;
      } catch (_) {/* Play yüklü değil: web adresi */}
      await launchUrl(a.webUrl, mode: LaunchMode.externalApplication);
      return;
    }
    await launchUrl(a.storeUrl, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final sc = RdScope.of(context);
    final p = sc.design.p;
    final lang = sc.lang;
    final rx = RdTx(lang);
    final others = [for (final a in studioApps) if (a.hubId != hubId && !a.kids) a];
    Widget card(StudioApp a) {
      final title = Strings.pick(a.title, lang);
      return RdCard(
        key: ValueKey('rd-app-${a.hubId}'),
        onTap: a.released
            ? () async {
                final g = gate;
                if (g != null && !await g(context)) return;
                await open(a);
              }
            : null,
        semantics: a.released ? title : '$title · ${rx.t('soon')}',
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(a.color, Colors.white, 0.2)!, Color.lerp(a.color, Colors.black, 0.3)!],
              ),
              boxShadow: [BoxShadow(color: a.color.withValues(alpha: 0.45), blurRadius: 10)],
            ),
            child: Icon(a.icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.cardText, fontSize: 16, fontWeight: FontWeight.w900)),
              if (a.tagline.isNotEmpty)
                Text(Strings.pick(a.tagline, lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.cardText.withValues(alpha: 0.78), fontSize: 12.5, fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(width: 8),
          if (a.released)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: p.button)),
              child: Icon(Icons.download_rounded, color: p.onButton, size: 20),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: p.lightCard ? const Color(0x14000000) : Colors.white.withValues(alpha: 0.12),
                border: Border.all(color: p.cardText.withValues(alpha: 0.35)),
              ),
              child: Text(rx.t('soon'), style: TextStyle(color: p.cardText, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
        ]),
      );
    }

    return Scaffold(
      key: const ValueKey('rd-more-apps'),
      backgroundColor: p.bg.last,
      body: RdBackdrop(
        colors: p.bg,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
            RdTopBar(
              leading: RdIconBtn(Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip, onTap: () => Navigator.of(context).maybePop()),
              title: rx.t('other_apps'),
              subtitle: rx.t('more_apps_sub'),
            ),
            RdHeader(rx.t('game_hubs'), icon: Icons.sports_esports_rounded),
            for (final a in others.where((a) => a.kind == StudioKind.game)) card(a),
            RdHeader(rx.t('app_hubs'), icon: Icons.apps_rounded),
            for (final a in others.where((a) => a.kind == StudioKind.app)) card(a),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- zengin görsel paketi (RdKit)

/// Kit görseli (merkez uygulamasının varlığı); yüklenemezse [fallback].
class RdKitImage extends StatelessWidget {
  final String path;
  final double? width, height;
  final BoxFit fit;
  final Widget? fallback;
  const RdKitImage(this.path, {super.key, this.width, this.height, this.fit = BoxFit.contain, this.fallback});

  @override
  Widget build(BuildContext context) => Image.asset(path,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => fallback ?? SizedBox(width: width, height: height));
}

/// Başlık metni: ağır italik, isteğe bağlı altın degrade dolgu ve gölge.
class RdDisplayText extends StatelessWidget {
  final String text;
  final double size;
  final bool gold;
  final TextAlign align;
  final int maxLines;
  final Color color;
  final String? family;
  final bool italic;
  const RdDisplayText(this.text,
      {super.key,
      required this.size,
      this.gold = false,
      this.align = TextAlign.start,
      this.maxLines = 2,
      this.color = Colors.white,
      this.family,
      this.italic = true});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: family,
      fontSize: size,
      height: 1.02,
      fontWeight: FontWeight.w900,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: gold ? Colors.white : color,
      letterSpacing: family == null ? -0.3 : 0,
      shadows: const [Shadow(blurRadius: 10, color: Color(0xAA000000), offset: Offset(0, 3))],
    );
    final t = Text(text, textAlign: align, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: style);
    if (!gold) return t;
    // Altın başlık: koyu kahve kontur + krem→altın degrade dolgu + gölge.
    return Stack(children: [
      t,
      Text(text,
          textAlign: align,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontFamily: family,
              fontSize: size,
              height: 1.02,
              fontWeight: FontWeight.w900,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              letterSpacing: style.letterSpacing,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = size * 0.07
                ..strokeJoin = StrokeJoin.round
                ..color = const Color(0xFF5A3604))),
      ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFDF2), Color(0xFFFFF0C2), Color(0xFFF3C766), Color(0xFFD99A2B)],
          stops: [0, 0.4, 0.75, 1],
        ).createShader(r),
        child: Text(text, textAlign: align, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: style.copyWith(shadows: const [])),
      ),
    ]);
  }
}

/// Parlak altın düğme: degrade, iç parlama, dış ışıma ve gölge.
class RdGlossButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;
  final double fontSize;
  final Key? buttonKey;
  final bool secondary;

  /// Merkez renginden bağımsız parlak altın düğme (oyun içi pencerelerin
  /// birincil eylemi).
  final bool gold;

  /// Dört duraklı degrade (üst parıltı → alt gölge) ve üstündeki yazı rengi;
  /// verilirse merkez/altın renginin yerine geçer (ör. kırmızı "Çık").
  final List<Color>? colors;
  final Color? foreground;

  /// Simge rengi (ör. altın sikke); yoksa yazı rengi.
  final Color? iconColor;
  const RdGlossButton(this.label,
      {super.key,
      this.icon = Icons.play_arrow_rounded,
      this.onTap,
      this.height = 58,
      this.fontSize = 24,
      this.buttonKey,
      this.secondary = false,
      this.gold = false,
      this.colors,
      this.foreground,
      this.iconColor});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final r = BorderRadius.circular(height / 2);
    // Görsel paketli (kart dışı) merkez: düğme degradesi ve yazısı paletten.
    final own = RdScope.d(context).kit == null && !gold && colors == null;
    final fg = foreground ??
        (secondary ? (own && p.lightBg ? p.text : Colors.white) : (own ? p.onButton : const Color(0xFF2A1A00)));
    final glow = colors != null ? colors![1] : (own ? p.button.first : const Color(0xFFFFC83A));
    return Semantics(
      button: true,
      label: label,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: secondary
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))]
              : [
                  BoxShadow(color: glow.withValues(alpha: 0.45), blurRadius: 22, spreadRadius: 1),
                  BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 10, offset: const Offset(0, 5)),
                ],
        ),
        child: Material(
          key: buttonKey,
          color: Colors.transparent,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: r,
                gradient: secondary
                    ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.card.first, p.card.last])
                    : colors != null
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: colors!,
                            stops: const [0, 0.35, 0.8, 1],
                          )
                        : own
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color.lerp(p.button.first, Colors.white, 0.45)!,
                              p.button.first,
                              p.button.last,
                              Color.lerp(p.button.last, Colors.black, 0.12)!,
                            ],
                            stops: const [0, 0.35, 0.8, 1],
                          )
                        : const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFF0A0), Color(0xFFFFD233), Color(0xFFF2A60C), Color(0xFFE08E00)],
                            stops: [0, 0.35, 0.8, 1],
                          ),
                border: Border.all(
                    color: secondary
                        ? p.border.withValues(alpha: 0.6)
                        : colors != null
                            ? Color.lerp(colors!.first, Colors.white, 0.5)!
                            : (own ? Color.lerp(p.button.first, Colors.white, 0.6)! : const Color(0xFFFFF3B0)),
                    width: 1.6),
              ),
              child: Stack(children: [
                if (!secondary)
                  Positioned(
                    left: height * 0.4,
                    right: height * 0.4,
                    top: 3,
                    height: height * 0.36,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(height),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white.withValues(alpha: 0.65), Colors.white.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (icon != null) Icon(icon, color: iconColor ?? fg, size: fontSize * 1.35),
                        if (icon != null) const SizedBox(width: 8),
                        Text(label,
                            style: TextStyle(
                                color: fg,
                                fontSize: fontSize,
                                fontWeight: FontWeight.w800,
                                shadows: secondary ? null : const [Shadow(blurRadius: 2, color: Color(0x66FFFFFF), offset: Offset(0, 1))])),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Resimli oyun kartı: kit görseli tüm kutuyu kaplar, ad altta görselin
/// üstünde (kalın italik), isteğe bağlı kalp.
class RdArtTile extends StatelessWidget {
  final String image;
  final String title;
  final VoidCallback onTap;
  final bool? fav;

  /// Kalbe dokununca favori ekler/çıkarır (verilmezse kalp yalnız gösterge).
  final VoidCallback? onFav;
  final Key? tileKey;
  final double radius;
  final Alignment textAlign;
  final double fontScale;
  const RdArtTile(
      {super.key,
      required this.image,
      required this.title,
      required this.onTap,
      this.fav,
      this.onFav,
      this.tileKey,
      this.radius = 16,
      this.textAlign = Alignment.bottomCenter,
      this.fontScale = 1});

  @override
  Widget build(BuildContext context) {
    // Açık (pastel) kutulu görsel paketli merkez: koyu yazı, beyaz kontur.
    final light = RdScope.d(context).kit == null && RdScope.p(context).lightCard;
    final ink = RdScope.p(context).cardText;
    return Semantics(
      button: true,
      label: title,
      child: LayoutBuilder(builder: (c, box) {
        final fs = (box.maxWidth * 0.15).clamp(15.0, 28.0) * fontScale;
        return Container(
          key: tileKey,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Stack(fit: StackFit.expand, children: [
                  RdKitImage(image, fit: BoxFit.cover, fallback: const ColoredBox(color: Color(0xFF14522A))),
                  if (!light)
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0x00000000), Color(0x99000000)],
                        stops: [0, 0.55, 1],
                      ),
                    ),
                  ),
                  Align(
                    alignment: textAlign,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(8, 8, textAlign == Alignment.centerRight ? fs : 8, fav != null ? fs * 1.5 : fs * 0.55),
                      child: Stack(children: [
                        Text(title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fs,
                              height: 1.0,
                              fontWeight: FontWeight.w800,
                              foreground: Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = fs * 0.16
                                ..strokeJoin = StrokeJoin.round
                                ..color = light ? Colors.white : const Color(0xE6101A12),
                            )),
                        Text(title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: light ? ink : Colors.white,
                              fontSize: fs,
                              height: 1.0,
                              fontWeight: FontWeight.w800,
                              shadows: light ? null : const [Shadow(blurRadius: 8, color: Color(0xDD000000), offset: Offset(0, 2))],
                            )),
                      ]),
                    ),
                  ),
                  if (fav != null && onFav == null)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Icon(fav! ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: fav! ? const Color(0xFFFF4D5E) : Colors.white, size: 22, shadows: const [Shadow(blurRadius: 6, color: Colors.black)]),
                    ),
                  if (fav != null && onFav != null)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: IconButton(
                        key: tileKey is ValueKey ? ValueKey('${(tileKey as ValueKey).value}-fav') : null,
                        tooltip: fav! ? 'Favorilerden çıkar' : 'Favorilere ekle',
                        visualDensity: VisualDensity.compact,
                        onPressed: onFav,
                        icon: Icon(fav! ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: fav! ? const Color(0xFFFF4D5E) : Colors.white, size: 22, shadows: const [Shadow(blurRadius: 6, color: Colors.black)]),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Kit simgesi kutusu (24-48 px; parlak 3B simge).
class RdKitIcon extends StatelessWidget {
  final String? path;
  final IconData fallback;
  final double size;
  final Color color;
  const RdKitIcon(this.path, this.fallback, {super.key, this.size = 32, this.color = const Color(0xFFFFC83A)});

  @override
  Widget build(BuildContext context) => path == null
      ? Icon(fallback, size: size, color: color)
      : RdKitImage(path!, width: size, height: size, fallback: Icon(fallback, size: size, color: color));
}
