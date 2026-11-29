/// İlk açılışta bir kez gösterilen "Gizlilik ve Kullanım Koşulları" onayı.
/// Kısa özet, gizlilik politikası bağlantısı, uygulama içi kullanım koşulları
/// sayfası ve "Kabul ediyorum". Kabul sürümü ve tarihi cihazda saklanır
/// ([LegalConsent]); [kLegalVersion] artınca yeniden sorulur. Ayarlar'dan her
/// zaman yeniden açılır ([LegalScreen.view]). Sıra: önce bu ekran, sonra
/// reklam onayı (UMP/GDPR). Çocuk merkezinde ekran ebeveyn kapısının
/// arkasındadır ve ebeveyne seslenir.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/game_api.dart';
import '../app/parental_gate.dart';
import '../core/strings.dart';
import 'social_texts.dart';
import 'social_ui.dart';

/// Koşulların ya da gizlilik politikasının sürümü: metin değişince artırılır.
const kLegalVersion = 1;

/// Uygulama içi kullanım koşulları (33 dil, social_texts.dart).
const kTermsParagraphs = [
  'These terms apply to the games and apps in this collection. By using them you accept these terms.',
  'Be fair and kind: no insults, cheating, spam or sharing personal information in names or chat. We may limit online features for accounts that break these rules.',
  'Coins, gems and items are for use inside the games only. They have no cash value and cannot be exchanged for money. There are no random paid rewards.',
  'Purchases are handled by your app store and follow its refund rules. You can restore them on a new device from the shop.',
  'The games are offered as they are. We work to keep them running, but features may change and online services may sometimes be unavailable.',
  'When these terms or the privacy policy change, we will ask you again before you continue.',
];

class LegalConsent {
  LegalConsent._();

  /// Tek oyunluk uygulama (merkez değil): onay ve giriş önerisi oyunun kendi
  /// kabuğunda gösterilir (bootstrap açar).
  static bool standalone = false;

  /// Kabul edilen sürüm ve an (ms); hiç kabul edilmediyse (0, 0).
  static Future<(int, int)> read() async {
    final v = await SocialPrefs.read('legal');
    final p = (v ?? '').split('|');
    if (p.length != 2) return (0, 0);
    return (int.tryParse(p[0]) ?? 0, int.tryParse(p[1]) ?? 0);
  }

  static Future<bool> needed() async => (await read()).$1 < kLegalVersion;

  static Future<void> accept([int? atMs]) =>
      SocialPrefs.write('legal', '$kLegalVersion|${atMs ?? DateTime.now().millisecondsSinceEpoch}');
}

/// Onay sayfası. [onAccept] verilirse ilk açılış kipidir (geri tuşu yok);
/// verilmezse görüntüleme kipidir (Ayarlar).
class LegalScreen extends StatefulWidget {
  final String lang;
  final bool kids;
  final Future<void> Function()? onAccept;
  final List<Color> background;
  const LegalScreen({super.key, required this.lang, this.kids = false, this.onAccept, this.background = const [Color(0xFF243B6B), Color(0xFF101A33)]});

  /// Ayarlar'dan aç.
  static Future<void> view(BuildContext context, String lang, {bool kids = false}) async {
    if (kids && !await parentalGateFor(context, lang)) return;
    if (!context.mounted) return;
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LegalScreen(lang: lang, kids: kids)));
  }

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  int _accepted = 0;
  bool _gateOk = false;
  String get lang => widget.lang;

  @override
  void initState() {
    super.initState();
    _gateOk = !widget.kids || widget.onAccept == null;
    LegalConsent.read().then((v) {
      if (mounted) setState(() => _accepted = v.$1 >= kLegalVersion ? v.$2 : 0);
    });
  }

  Future<void> _terms() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(sx(lang, 'Terms of use'))),
            body: ListView(key: const ValueKey('terms-page'), padding: const EdgeInsets.all(20), children: [
              for (final p in kTermsParagraphs) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(sx(lang, p), style: const TextStyle(height: 1.4))),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final first = widget.onAccept != null;
    final bullets = [
      'Your game progress is saved on this device.',
      if (widget.kids) 'Kids games collect no personal data, show no personalized ads and have no chat with strangers.' else 'Online play, friends and cloud save are optional. We keep only what they need.',
      'You can download or delete your data at any time in Settings.',
      if (!widget.kids) 'Ads may be shown. On the next screen you choose whether they can be personalized.',
    ];
    final privacy = hubPrivacyUrl;
    final body = ListView(
      key: const ValueKey('legal-screen'),
      padding: const EdgeInsets.all(24),
      shrinkWrap: true,
      children: [
        const Icon(Icons.shield_rounded, size: 64, color: Colors.white),
        const SizedBox(height: 12),
        Text(sx(lang, 'Privacy and Terms'),
            textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        if (widget.kids) ...[
          const SizedBox(height: 8),
          Text(sx(lang, 'This screen is for a parent. Please read it together with your child.'),
              textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        ],
        const SizedBox(height: 16),
        for (final b in bullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsetsDirectional.only(end: 8, top: 2), child: Icon(Icons.check_circle_rounded, color: Colors.white70, size: 18)),
              Expanded(child: Text(sx(lang, b), style: const TextStyle(color: Colors.white, height: 1.35))),
            ]),
          ),
        const SizedBox(height: 8),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          if (privacy.isNotEmpty)
            TextButton.icon(
              key: const ValueKey('legal-privacy'),
              icon: const Icon(Icons.policy_rounded),
              label: Text(sx(lang, 'Privacy policy')),
              onPressed: () async {
                if (widget.kids && !await parentalGateFor(context, lang)) return;
                await launchUrl(Uri.parse(privacy), mode: LaunchMode.externalApplication).catchError((Object _) => false);
              },
            ),
          TextButton.icon(
            key: const ValueKey('legal-terms'),
            icon: const Icon(Icons.description_rounded),
            label: Text(sx(lang, 'Terms of use')),
            onPressed: _terms,
          ),
        ]),
        const SizedBox(height: 16),
        if (first)
          FilledButton.icon(
            key: const ValueKey('legal-accept'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            icon: const Icon(Icons.check_rounded),
            label: Text(sx(lang, 'I agree')),
            onPressed: () async {
              if (!_gateOk) {
                _gateOk = await parentalGateFor(context, lang);
                if (!_gateOk) return;
              }
              await LegalConsent.accept();
              await widget.onAccept!();
            },
          )
        else if (_accepted > 0)
          Text(sx(lang, 'Accepted on {0}', [_day(_accepted)]), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
      ],
    );
    return Scaffold(
      appBar: first ? null : AppBar(title: Text(sx(lang, 'Privacy and Terms'))),
      body: Directionality(
        textDirection: Strings(lang).rtl ? TextDirection.rtl : TextDirection.ltr,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: widget.background)),
          child: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: body))),
        ),
      ),
    );
  }
}

String _day(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
