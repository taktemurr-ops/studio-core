/// Yeni tasarım dilinde oyun içi pencereler (oyun bitti / devam et, duraklat,
/// ipucu, çıkış onayı, nasıl oynanır) ve merkezlerin onay pencereleri.
///
/// Görünüm yalnız redesign tasarımı tanımlı merkezlerde devreye girer:
/// yeni kabuk açılışta [RdDialogs.current]'i kendi tasarımıyla kurar,
/// kapanınca temizler. Tanımlı değilse (eski tek oyunluk kabuk, testler)
/// çağıran taraf eski Material pencerelerini kullanır.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'rd_design.dart';
import 'rd_ui.dart';

class RdDialogs {
  RdDialogs._();

  /// Yeni kabuğun tasarımı ve dili (uygulamada tek merkez çalışır).
  static RdDesign? current;
  static String? lang;

  /// Pencerenin çizileceği tasarım: bağlamda [RdScope] varsa o, yoksa
  /// yeni kabuğun kurduğu geçerli tasarım; ikisi de yoksa null (eski görünüm).
  static RdDesign? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RdScope>()?.design ?? current;

  /// Kabuk açılırken çağrılır.
  static void attach(RdDesign design, String language) {
    current = design;
    lang = language;
  }

  /// Kabuk kapanırken çağrılır (yalnız kendi kurduğu tasarımı temizler).
  static void detach(RdDesign design) {
    if (identical(current, design) || current?.hubId == design.hubId) {
      current = null;
      lang = null;
    }
  }
}

/// Pencere düğmesinin önemi.
enum RdActionKind {
  /// Parlak altın, tam genişlik (ör. "Reklam izle, devam et").
  primary,

  /// Çerçeveli, yarı saydam (ör. "200 altınla devam et").
  secondary,

  /// Sade yazı düğmesi (ör. "Çık", "İptal").
  plain,

  /// Kırmızı parlak (geri alınamaz eylem: "Sil", "Maçtan çık").
  danger,
}

class RdDialogAction {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final RdActionKind kind;

  /// Null ise düğme devre dışı görünür; [note] nedenini söyler.
  final VoidCallback? onTap;
  final String? note;
  final Key? key;
  const RdDialogAction(this.label,
      {this.icon, this.iconColor, this.kind = RdActionKind.secondary, this.onTap, this.note, this.key});
}

/// Pencereyi yeni tasarımla açar. [design] verilmezse [RdDialogs.of].
Future<T?> showRdDialog<T>(
  BuildContext context, {
  RdDesign? design,
  String? lang,
  bool dismissible = true,
  required Widget Function(BuildContext) builder,
}) {
  final d = design ?? RdDialogs.of(context)!;
  final l = lang ?? RdDialogs.lang ?? Localizations.maybeLocaleOf(context)?.languageCode ?? 'tr';
  return showDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    builder: (c) => RdScope(design: d, lang: l, child: Builder(builder: builder)),
  );
}

/// Panel renkleri: açık zeminli merkezde koyu giriş zemini (varsa), üstüne
/// kart tonu; yarı saydam renkler katı renge karıştırılır (oyun alanı
/// pencerenin arkasından görünmez).
List<Color> rdPanelColors(RdPalette p) {
  final base = p.lightBg ? p.splashBg : p.bg;
  final top = Color.alphaBlend(p.card.first, Color.alphaBlend(base.first, Colors.black));
  final bottom = Color.alphaBlend(p.card.last, Color.alphaBlend(base.last, Colors.black));
  return [top, bottom];
}

/// Koyu panel (açık zeminli merkezde merkezin seçili rengi koyulaştırılır):
/// beyaz yazılı eski içeriği taşıyan sonuç sayfası için.
List<Color> rdDarkPanelColors(RdPalette p) {
  final c = rdPanelColors(p);
  if (c.first.computeLuminance() < 0.3) return c;
  return [Color.lerp(p.active, Colors.black, 0.45)!, Color.lerp(p.active, Colors.black, 0.72)!];
}

/// Ortalanmış büyük başlık, parlak çizim, kısa açıklama ve alt alta tam
/// genişlikte düğmelerden oluşan pencere gövdesi.
class RdDialog extends StatelessWidget {
  final Widget? art;
  final String title;
  final String? message;

  /// Açıklamanın altındaki küçük bilgi hapları (ör. altın bakiyesi).
  final List<Widget> info;

  /// İsteğe bağlı içerik (adımlar, metin kutusu, menü satırları).
  final Widget? body;
  final List<RdDialogAction> actions;
  const RdDialog(
      {super.key, this.art, required this.title, this.message, this.info = const [], this.body, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final p = d.p;
    final panel = rdPanelColors(p);
    final fg = rdReadableOn(Colors.white, panel);
    final sub = fg.withValues(alpha: 0.78);
    final pack = d.kit ?? d.art;
    final glow = rdDialogGlow(d);
    final radius = BorderRadius.circular(28);
    final size = MediaQuery.sizeOf(context);
    final small = size.height < 640;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: small ? 12 : 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: panel),
            border: Border.all(color: glow.withValues(alpha: 0.85), width: 2),
            boxShadow: [
              BoxShadow(color: glow.withValues(alpha: 0.38), blurRadius: 30, spreadRadius: 1),
              BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(children: [
              // Üstte yumuşak parıltı (çizimin arkası).
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 200,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.9),
                        radius: 0.9,
                        colors: [glow.withValues(alpha: 0.22), Colors.transparent],
                      ),
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(22, small ? 18 : 24, 22, 20),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (art != null) Center(child: art),
                  if (art != null) SizedBox(height: small ? 8 : 12),
                  Semantics(
                    header: true,
                    child: Center(
                      child: RdDisplayText(title,
                          size: small ? 26 : 30,
                          align: TextAlign.center,
                          maxLines: 3,
                          color: fg,
                          gold: d.kit != null,
                          family: pack?.titleFont ?? pack?.font,
                          italic: d.italic),
                    ),
                  ),
                  if (message != null && message!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: sub, fontSize: 15, height: 1.3, fontWeight: FontWeight.w600)),
                  ],
                  if (info.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: info),
                  ],
                  if (body != null) ...[
                    const SizedBox(height: 14),
                    body!,
                  ],
                  if (actions.isNotEmpty) SizedBox(height: small ? 14 : 20),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) SizedBox(height: actions[i].kind == RdActionKind.plain ? 4 : 12),
                    RdDialogButton(actions[i], fg: fg),
                  ],
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Pencere çerçevesinin parıltı rengi: zengin paketli merkezde altın, diğerlerinde
/// merkezin vurgu rengi (zemine karışmayacak kadar parlak).
Color rdDialogGlow(RdDesign d) {
  if (d.kit != null) return const Color(0xFFFFD86A);
  final p = d.p;
  final c = p.accent;
  return c.computeLuminance() < 0.18 ? Color.lerp(c, Colors.white, 0.35)! : c;
}

/// Pencere düğmesi (önemine göre).
class RdDialogButton extends StatelessWidget {
  final RdDialogAction a;
  final Color fg;
  const RdDialogButton(this.a, {super.key, required this.fg});

  static const _red = [Color(0xFFFF9C8A), Color(0xFFF2563F), Color(0xFFD23A26), Color(0xFFB02A18)];

  @override
  Widget build(BuildContext context) {
    final enabled = a.onTap != null;
    Widget b;
    switch (a.kind) {
      case RdActionKind.primary:
      case RdActionKind.danger:
        b = RdGlossButton(a.label,
            buttonKey: a.key,
            icon: a.icon,
            iconColor: a.iconColor,
            onTap: a.onTap,
            height: 56,
            fontSize: 19,
            gold: a.kind == RdActionKind.primary,
            colors: a.kind == RdActionKind.danger ? _red : null,
            foreground: a.kind == RdActionKind.danger ? Colors.white : null);
        break;
      case RdActionKind.secondary:
        b = _Outline(a, fg: fg);
        break;
      case RdActionKind.plain:
        b = SizedBox(
          height: 48,
          child: TextButton.icon(
            key: a.key,
            style: TextButton.styleFrom(
              foregroundColor: fg.withValues(alpha: 0.82),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            onPressed: a.onTap,
            icon: a.icon == null ? const SizedBox.shrink() : Icon(a.icon, size: 20),
            label: Text(a.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        );
        break;
    }
    if (!enabled && a.kind != RdActionKind.plain) {
      b = Opacity(opacity: 0.45, child: IgnorePointer(child: b));
    }
    final note = a.note;
    if (note == null || note.isEmpty) return b;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      b,
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.info_outline_rounded, size: 16, color: fg.withValues(alpha: 0.75)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(note,
                textAlign: TextAlign.center,
                style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    ]);
  }
}

class _Outline extends StatelessWidget {
  final RdDialogAction a;
  final Color fg;
  const _Outline(this.a, {required this.fg});

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final glow = rdDialogGlow(d);
    final light = fg.computeLuminance() < 0.3;
    const h = 52.0;
    final r = BorderRadius.circular(h / 2);
    return Semantics(
      button: true,
      enabled: a.onTap != null,
      label: a.label,
      excludeSemantics: true,
      child: Material(
        key: a.key,
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: a.onTap,
          child: Ink(
            height: h,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: light
                    ? [Colors.black.withValues(alpha: 0.04), Colors.black.withValues(alpha: 0.09)]
                    : [Colors.white.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0.06)],
              ),
              border: Border.all(color: glow.withValues(alpha: 0.75), width: 1.6),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (a.icon != null) Icon(a.icon, color: a.iconColor ?? fg, size: 24),
                    if (a.icon != null) const SizedBox(width: 8),
                    Text(a.label, style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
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

/// Büyük, parlak yuvarlak amblem: dış hale, degrade dolgu, parlak kenar,
/// üst parıltı ve küçük yıldız pırıltıları.
class RdDialogArt extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const RdDialogArt(this.icon, {super.key, required this.color, this.size = 92});

  @override
  Widget build(BuildContext context) {
    final c = color;
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 1.6,
        height: size * 1.25,
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          Container(
            width: size * 1.5,
            height: size * 1.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c.withValues(alpha: 0.45), c.withValues(alpha: 0.0)]),
            ),
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(c, Colors.white, 0.45)!, c, Color.lerp(c, Colors.black, 0.35)!],
                stops: const [0, 0.5, 1],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 3),
              boxShadow: [
                BoxShadow(color: c.withValues(alpha: 0.65), blurRadius: 26, spreadRadius: 2),
                BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 5)),
              ],
            ),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(
                top: size * 0.08,
                left: size * 0.2,
                right: size * 0.2,
                height: size * 0.32,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white.withValues(alpha: 0.55), Colors.white.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              Icon(icon,
                  size: size * 0.56,
                  color: Colors.white,
                  shadows: [Shadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 2))]),
            ]),
          ),
          for (final s in const [(-0.62, -0.55, 0.22), (0.66, -0.32, 0.16), (-0.5, 0.62, 0.13)])
            Align(
              alignment: Alignment(s.$1 * 1.2, s.$2),
              child: Transform.rotate(
                angle: math.pi / 12,
                child: Icon(Icons.auto_awesome_rounded, size: size * s.$3 * 1.4, color: const Color(0xFFFFE08A)),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Küçük bilgi hapı (ör. altın bakiyesi, skor).
class RdInfoPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  const RdInfoPill({super.key, required this.icon, required this.text, this.iconColor = const Color(0xFFFFC83A)});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final fg = rdReadableOn(Colors.white, rdPanelColors(p));
    final light = fg.computeLuminance() < 0.3;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: light ? Colors.black.withValues(alpha: 0.07) : Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: iconColor.withValues(alpha: 0.6)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w800))),
      ]),
    );
  }
}

/// Pencere içi menü satırı (duraklat menüsü: yeniden başla, nasıl oynanır, ses).
class RdDialogRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Key? rowKey;
  final int maxLines;
  const RdDialogRow(
      {super.key,
      required this.icon,
      required this.color,
      required this.label,
      this.onTap,
      this.trailing,
      this.rowKey,
      this.maxLines = 2});

  @override
  Widget build(BuildContext context) {
    final p = RdScope.p(context);
    final fg = rdReadableOn(Colors.white, rdPanelColors(p));
    final light = fg.computeLuminance() < 0.3;
    final r = BorderRadius.circular(18);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        key: rowKey,
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: r,
              color: light ? Colors.black.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.08),
              border: Border.all(color: fg.withValues(alpha: 0.14)),
            ),
            child: Row(children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(color, Colors.white, 0.3)!, color]),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    maxLines: maxLines, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              if (trailing != null) trailing! else Icon(Icons.chevron_right_rounded, color: fg.withValues(alpha: 0.6)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Yeni tasarımın kısa metinleri (33 dil: tool/rd_i18n).
class RdDialogTx {
  RdDialogTx._();
  static const continueSub = T('Kaldığın yerden devam edebilirsin', 'Pick up right where you left off');
  static const notEnough = T('Yeterli altının yok ({0}/{1})', 'Not enough coins ({0}/{1})');
  static const hintSub = T('İpucu almak için bir yol seç', 'Choose a way to get a hint');
  static const hintCoins = T('{0} altınla ipucu al', 'Get a hint for {0} coins');
  static const pauseSub = T('Oyun duraklatıldı', 'The game is paused');

  static String t(T text, String lang, [List<Object> args = const []]) {
    var s = text.of(lang);
    for (var i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }
}

/// Onay penceresi (ör. verileri sil). [danger] ise onay düğmesi kırmızı.
Future<bool> rdConfirm(
  BuildContext context, {
  required RdDesign design,
  required String lang,
  required IconData icon,
  required Color color,
  required String title,
  String? message,
  required String yes,
  required String no,
  bool danger = false,
  Key? key,
}) async {
  final ok = await showRdDialog<bool>(context,
      design: design,
      lang: lang,
      builder: (c) => RdDialog(
            key: key,
            art: RdDialogArt(icon, color: color),
            title: title,
            message: message,
            actions: [
              RdDialogAction(yes,
                  kind: danger ? RdActionKind.danger : RdActionKind.primary,
                  icon: danger ? Icons.delete_forever_rounded : Icons.check_rounded,
                  onTap: () => Navigator.pop(c, true)),
              RdDialogAction(no, kind: RdActionKind.plain, onTap: () => Navigator.pop(c, false)),
            ],
          ));
  return ok == true;
}

/// Tek satırlık metin sorusu (ör. oyuncu adı). Vazgeçilirse null.
Future<String?> rdAskText(
  BuildContext context, {
  required RdDesign design,
  required String lang,
  required String title,
  required String initial,
  required String ok,
  required String cancel,
  int maxLength = 20,
}) {
  return showRdDialog<String>(context,
      design: design,
      lang: lang,
      builder: (c) => _RdTextAsk(title: title, initial: initial, ok: ok, cancel: cancel, maxLength: maxLength));
}

class _RdTextAsk extends StatefulWidget {
  final String title, initial, ok, cancel;
  final int maxLength;
  const _RdTextAsk({required this.title, required this.initial, required this.ok, required this.cancel, required this.maxLength});

  @override
  State<_RdTextAsk> createState() => _RdTextAskState();
}

class _RdTextAskState extends State<_RdTextAsk> {
  late final TextEditingController _ctl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _ctl.text.trim());

  @override
  Widget build(BuildContext context) {
    final d = RdScope.d(context);
    final fg = rdReadableOn(Colors.white, rdPanelColors(d.p));
    final glow = rdDialogGlow(d);
    final light = fg.computeLuminance() < 0.3;
    OutlineInputBorder border(Color c, double w) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: c, width: w));
    return RdDialog(
      key: const ValueKey('rd-text-dialog'),
      art: const RdDialogArt(Icons.edit_rounded, color: Color(0xFF5B8DEF)),
      title: widget.title,
      body: TextField(
        controller: _ctl,
        autofocus: true,
        maxLength: widget.maxLength,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _done(),
        style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w700),
        cursorColor: glow,
        decoration: InputDecoration(
          filled: true,
          fillColor: light ? Colors.black.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.10),
          counterStyle: TextStyle(color: fg.withValues(alpha: 0.6)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: border(fg.withValues(alpha: 0.25), 1.2),
          focusedBorder: border(glow, 2),
        ),
      ),
      actions: [
        RdDialogAction(widget.ok, kind: RdActionKind.primary, icon: Icons.check_rounded, onTap: _done),
        RdDialogAction(widget.cancel, kind: RdActionKind.plain, onTap: () => Navigator.pop(context)),
      ],
    );
  }
}
