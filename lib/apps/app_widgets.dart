/// Araç ekranlarında ortak kullanılan sade yapı taşları. Renkler merkezin
/// onaylı tasarımından ([ApprovedHubStyle]) gelir; [AppLook] ile aktarılır.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/approved_hub.dart' show ApprovedHubStyle;
import 'app_tx.dart';

/// Merkezin görünümünü araç ekranlarına taşır.
class AppLook extends InheritedWidget {
  final ApprovedHubStyle style;
  const AppLook({super.key, required this.style, required super.child});

  static ApprovedHubStyle of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLook>()?.style ?? const ApprovedHubStyle();

  @override
  bool updateShouldNotify(AppLook oldWidget) => oldWidget.style != style;
}

/// Koyu degrade zemin (oyun merkezleriyle aynı).
class AppBackdrop extends StatelessWidget {
  final Widget child;
  const AppBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final s = AppLook.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: s.background),
      ),
      child: child,
    );
  }
}

/// Yarı saydam yuvarlak kart.
class AppPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  const AppPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final s = AppLook.of(context);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: s.rdCard ?? [Color.lerp(s.card, Colors.white, 0.06)!, Color.lerp(s.card, Colors.black, 0.30)!],
        ),
        border: Border.all(color: s.rdBorder ?? s.accent.withValues(alpha: 0.35), width: s.rdBorder == null ? 1 : 1.2),
        boxShadow: s.rdBorder == null ? null : [BoxShadow(color: s.rdBorder!.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: child,
    );
  }
}

/// Bölüm başlığı.
class AppHeading extends StatelessWidget {
  final String text;
  final IconData? icon;
  const AppHeading(this.text, {super.key, this.icon});

  @override
  Widget build(BuildContext context) {
    final s = AppLook.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(children: [
        if (icon != null) ...[Icon(icon, color: s.rdButton?.first ?? s.accent, size: 20), const SizedBox(width: 8)],
        Expanded(
          child: Text(text,
              style: TextStyle(
                  color: Colors.white, fontSize: 17, fontWeight: s.rdButton == null ? FontWeight.w800 : FontWeight.w900)),
        ),
      ]),
    );
  }
}

/// Sayı girişi (ondalık için virgül de kabul edilir).
class AppNumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final bool decimal;
  final bool signed;
  final ValueChanged<String>? onChanged;
  const AppNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.decimal = true,
    this.signed = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal, signed: signed),
        style: const TextStyle(color: Colors.white, fontSize: 18),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.07),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: AppLook.of(context).accent, width: 1.6)),
        ),
      ),
    );
  }
}

/// Sayı gösteriminde kullanılan dil. Araç sayfası açılınca [AppToolPage]
/// ayarlar; varsayılan 'en' (nokta). Ondalık ayırıcısı virgül olan dillerde
/// [formatNumber] ve [localizeDecimal] virgül yazar.
class NumberLocale {
  NumberLocale._();
  static String lang = 'en';

  /// Ondalık ayırıcısı nokta olan diller (CLDR); diğerlerinde virgül.
  static const Set<String> dotLangs = {'en', 'he', 'ja', 'ko', 'zh', 'hi', 'bn', 'th', 'ms', 'fil', 'ur', 'ar', 'fa'};

  static bool get comma => !dotLangs.contains(lang);
  static String get decimal => comma ? ',' : '.';
}

/// "12.5" gibi makine biçimindeki sayı metnini yerel ondalık ayırıcıyla yazar.
String localizeDecimal(String s) => NumberLocale.comma ? s.replaceAll('.', ',') : s;

extension LocalDecimal on String {
  /// [localizeDecimal] kısayolu: `x.toStringAsFixed(2).dec`.
  String get dec => localizeDecimal(this);
}

const String _arabicIndic = '٠١٢٣٤٥٦٧٨٩', _persian = '۰۱۲۳۴۵۶۷۸۹';

/// Metindeki sayıyı okur: "1.234,5", "1,234.5", "1.000.000", "١٢٫٥" ve
/// "۱۲" biçimlerini anlar. Tek ayırıcıdan sonra tam 3 rakam varsa (ör.
/// "1.000") yerel ayara göre binlik sayılır: virgüllü dillerde nokta,
/// noktalı dillerde virgül binliktir.
double? parseNumber(String raw) {
  var s = raw.trim().replaceAll(RegExp('[\\s   \']'), '');
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(_arabicIndic[i], '$i').replaceAll(_persian[i], '$i');
  }
  s = s.replaceAll('٫', '.').replaceAll('٬', ',').replaceAll('−', '-');
  if (s.isEmpty) return null;
  final commas = ','.allMatches(s).length, dots = '.'.allMatches(s).length;
  final comma = s.lastIndexOf(',');
  final dot = s.lastIndexOf('.');
  bool thousandsTail(int i) {
    final tail = s.substring(i + 1);
    final head = s.substring(0, i).replaceAll('-', '').replaceAll('+', '');
    return RegExp(r'^\d{3}$').hasMatch(tail) && head.isNotEmpty && !head.startsWith('0');
  }

  if (comma >= 0 && dot >= 0) {
    if (comma > dot) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '');
    }
  } else if (dots > 1) {
    s = s.replaceAll('.', '');
  } else if (commas > 1) {
    s = s.replaceAll(',', '');
  } else if (comma >= 0) {
    s = !NumberLocale.comma && thousandsTail(comma) ? s.replaceAll(',', '') : s.replaceAll(',', '.');
  } else if (dot >= 0 && NumberLocale.comma && thousandsTail(dot)) {
    s = s.replaceAll('.', '');
  }
  return double.tryParse(s);
}

/// Sayıyı okunur biçimde yazar (en fazla [digits] ondalık, sondaki sıfırlar
/// atılır); ondalık ayırıcı [NumberLocale]'a göredir.
String formatNumber(double v, {int digits = 6}) {
  if (v.isNaN || v.isInfinite) return '—';
  if (v != 0 && (v.abs() >= 1e12 || v.abs() < 1e-6)) return localizeDecimal(v.toStringAsExponential(4));
  var s = v.toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  if (s == '-0') s = '0';
  return localizeDecimal(s);
}

/// Kopyalanabilir sonuç satırı.
class AppResult extends StatelessWidget {
  final String label;
  final String value;
  final String lang;
  final bool big;
  const AppResult({super.key, required this.label, required this.value, required this.lang, this.big = false});

  @override
  Widget build(BuildContext context) {
    final s = AppLook.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onLongPress: () => _copy(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 15))),
          Flexible(child: _value(s)),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: appTx('copied', lang),
            icon: const Icon(Icons.copy_rounded, size: 18, color: Colors.white60),
            onPressed: () => _copy(context),
          ),
        ]),
      ),
    );
  }

  /// Sayı/tarih gibi sağdan sola harf içermeyen değerler RTL dillerde de
  /// soldan sağa yazılır ("19.06.1448 AH" → "AH 8 … 144" olmasın); büyük
  /// değerler satır kırılmadan sığacak kadar küçültülür.
  Widget _value(ApprovedHubStyle s) {
    final ltr = !RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]').hasMatch(value);
    final text = Text(value,
        textAlign: TextAlign.end,
        textDirection: ltr ? TextDirection.ltr : null,
        maxLines: big ? 1 : null,
        softWrap: !big,
        style: TextStyle(
            color: big ? s.number : Colors.white, fontSize: big ? 28 : 18, fontWeight: big ? FontWeight.w900 : FontWeight.w700));
    if (!big) return text;
    return FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: text);
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(appTx('copied', lang))));
  }
}

/// "Bu cihazda yok" ya da "web'de yok" bilgisi.
class AppInfoCard extends StatelessWidget {
  final String text;
  final IconData icon;
  const AppInfoCard(this.text, {super.key, this.icon = Icons.info_outline_rounded});

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      child: Row(children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(color: Colors.white70))),
      ]),
    );
  }
}

/// Ana eylem düğmesi.
class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  const AppButton({super.key, required this.label, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final s = AppLook.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: s.rdButton == null ? s.play : Colors.transparent,
            // Yeni tasarım: merkezin düğme degradesi.
            backgroundBuilder: s.rdButton == null
                ? null
                : (c, states, child) => DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: states.contains(WidgetState.disabled)
                            ? null
                            : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: s.rdButton!),
                        color: states.contains(WidgetState.disabled) ? Colors.white.withValues(alpha: 0.10) : null,
                      ),
                      child: child,
                    ),
            foregroundColor: s.rdOnButton ?? (1.05 / (s.play.computeLuminance() + 0.05) >= 3 ? Colors.white : Colors.black),
            padding: const EdgeInsets.symmetric(vertical: 14),
            minimumSize: const Size.fromHeight(52),
            elevation: s.rdButton == null ? 4 : 0,
            shadowColor: s.play.withValues(alpha: 0.6),
            shape: const StadiumBorder(),
          ),
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.play_arrow_rounded),
          label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}
