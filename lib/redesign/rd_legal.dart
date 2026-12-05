/// Kullanım ve Gizlilik Koşulları: ilk açılışta kabul ekranı, tam metin,
/// "Yasal Bilgiler" sayfası ve kabul kaydı (yeni tasarım dilinde).
///
/// Kabul yalnız "Kabul Et ve Devam Et" ile kaydedilir (geri tuşu ya da
/// kapatma kayıt oluşturmaz). Kayıt: paket adı, sözleşme sürümü, zaman
/// damgası; cihazda saklanır, giriş yapmış kullanıcıda ayrıca Firestore'da
/// kullanıcının kendi belgesi altına yazılır ([socialRecordConsent]). Sürüm
/// ([rdTermsVersion]) yükselince yeniden kabul istenir. Çocuk merkezinde ekran
/// ebeveyne seslenir ve ebeveyn kapısının arkasındadır.
library;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/parental_gate.dart';
import '../core/save_store.dart';
import '../core/strings.dart';
import '../online/social.dart' show socialRecordConsent;
import 'rd_design.dart';
import 'rd_terms.dart';
import 'rd_ui.dart';

/// Ekran başlıkları ve düğmeler (33 dil, [Strings.languages] sırası).
const Map<String, List<String>> kRdLegalTx = {
  'terms': ['Kullanım ve Gizlilik Koşulları', 'Terms of Use and Privacy', 'Nutzungs- und Datenschutzbedingungen', 'Condiciones de uso y privacidad', "Conditions d'utilisation et de confidentialité", 'شروط الاستخدام والخصوصية', 'شرایط استفاده و حریم خصوصی', 'תנאי שימוש ופרטיות', 'استعمال اور رازداری کی شرائط', 'Условия использования и конфиденциальности', 'Умови використання та конфіденційності', 'Warunki korzystania i prywatności', 'Podmínky použití a ochrany soukromí', 'Termeni de utilizare și confidențialitate', 'Felhasználási és adatvédelmi feltételek', 'Όροι χρήσης και απορρήτου', "Condizioni d'uso e privacy", 'Termos de uso e privacidade', 'Gebruiks- en privacyvoorwaarden', 'Användar- och integritetsvillkor', 'Brugs- og privatlivsvilkår', 'Bruks- og personvernvilkår', 'Käyttö- ja tietosuojaehdot', '利用規約とプライバシー', '이용 및 개인정보 약관', '使用与隐私条款', 'उपयोग और गोपनीयता की शर्तें', 'ব্যবহার ও গোপনীয়তার শর্তাবলি', 'Ketentuan Penggunaan dan Privasi', 'Terma Penggunaan dan Privasi', 'ข้อกำหนดการใช้งานและความเป็นส่วนตัว', 'Điều khoản sử dụng và quyền riêng tư', 'Mga Tuntunin ng Paggamit at Privacy'],
  'review': ['Devam etmek için Kullanım ve Gizlilik Koşullarını inceleyin.', 'Please review the Terms of Use and Privacy to continue.', 'Bitte lies die Nutzungs- und Datenschutzbedingungen, um fortzufahren.', 'Revisa las condiciones de uso y privacidad para continuar.', "Consultez les conditions d'utilisation et de confidentialité pour continuer.", 'يرجى مراجعة شروط الاستخدام والخصوصية للمتابعة.', 'برای ادامه، شرایط استفاده و حریم خصوصی را مطالعه کنید.', 'כדי להמשיך, עיינו בתנאי השימוש והפרטיות.', 'جاری رکھنے کے لیے استعمال اور رازداری کی شرائط دیکھیں۔', 'Чтобы продолжить, ознакомьтесь с условиями использования и конфиденциальности.', 'Щоб продовжити, ознайомтеся з умовами використання та конфіденційності.', 'Aby kontynuować, zapoznaj się z warunkami korzystania i prywatności.', 'Chcete-li pokračovat, přečtěte si podmínky použití a ochrany soukromí.', 'Pentru a continua, consultați termenii de utilizare și confidențialitate.', 'A folytatáshoz tekintsd át a felhasználási és adatvédelmi feltételeket.', 'Για να συνεχίσετε, διαβάστε τους όρους χρήσης και απορρήτου.', "Per continuare, leggi le condizioni d'uso e privacy.", 'Para continuar, leia os termos de uso e privacidade.', 'Lees de gebruiks- en privacyvoorwaarden om door te gaan.', 'Läs användar- och integritetsvillkoren för att fortsätta.', 'Læs brugs- og privatlivsvilkårene for at fortsætte.', 'Les bruks- og personvernvilkårene for å fortsette.', 'Lue käyttö- ja tietosuojaehdot jatkaaksesi.', '続行するには利用規約とプライバシーをご確認ください。', '계속하려면 이용 및 개인정보 약관을 확인하세요.', '如需继续，请查看使用与隐私条款。', 'जारी रखने के लिए उपयोग और गोपनीयता की शर्तें देखें।', 'চালিয়ে যেতে ব্যবহার ও গোপনীয়তার শর্তাবলি পড়ুন।', 'Untuk melanjutkan, tinjau Ketentuan Penggunaan dan Privasi.', 'Untuk meneruskan, semak Terma Penggunaan dan Privasi.', 'โปรดอ่านข้อกำหนดการใช้งานและความเป็นส่วนตัวเพื่อดำเนินการต่อ', 'Vui lòng xem Điều khoản sử dụng và quyền riêng tư để tiếp tục.', 'Pakisuri ang Mga Tuntunin ng Paggamit at Privacy para magpatuloy.'],
  'privacy': ['Gizlilik Politikası', 'Privacy Policy', 'Datenschutzerklärung', 'Política de privacidad', 'Politique de confidentialité', 'سياسة الخصوصية', 'سیاست حفظ حریم خصوصی', 'מדיניות פרטיות', 'رازداری کی پالیسی', 'Политика конфиденциальности', 'Політика конфіденційності', 'Polityka prywatności', 'Zásady ochrany soukromí', 'Politica de confidențialitate', 'Adatvédelmi irányelvek', 'Πολιτική απορρήτου', 'Informativa sulla privacy', 'Política de privacidade', 'Privacybeleid', 'Integritetspolicy', 'Privatlivspolitik', 'Personvernerklæring', 'Tietosuojakäytäntö', 'プライバシーポリシー', '개인정보 처리방침', '隐私政策', 'गोपनीयता नीति', 'গোপনীয়তা নীতি', 'Kebijakan Privasi', 'Dasar Privasi', 'นโยบายความเป็นส่วนตัว', 'Chính sách quyền riêng tư', 'Patakaran sa Privacy'],
  'kvkk': ['KVKK Aydınlatma Metni', 'KVKK Information Notice', 'KVKK-Informationstext', 'Aviso informativo KVKK', "Notice d'information KVKK", 'إشعار المعلومات KVKK', 'متن اطلاع‌رسانی KVKK', 'הודעת מידע KVKK', 'KVKK معلوماتی نوٹس', 'Информационное уведомление KVKK', 'Інформаційне повідомлення KVKK', 'Klauzula informacyjna KVKK', 'Informační oznámení KVKK', 'Notă de informare KVKK', 'KVKK tájékoztató', 'Ενημερωτικό σημείωμα KVKK', 'Informativa KVKK', 'Aviso informativo KVKK', 'KVKK-informatieverklaring', 'KVKK-informationstext', 'KVKK-oplysningstekst', 'KVKK-informasjonstekst', 'KVKK-tiedote', 'KVKK 情報通知', 'KVKK 고지문', 'KVKK 告知书', 'KVKK सूचना पत्र', 'KVKK তথ্য বিজ্ঞপ্তি', 'Pemberitahuan Informasi KVKK', 'Notis Maklumat KVKK', 'ประกาศข้อมูล KVKK', 'Thông báo thông tin KVKK', 'Abiso ng Impormasyon ng KVKK'],
  'accept': ['Kabul Et ve Devam Et', 'Accept and Continue', 'Akzeptieren und fortfahren', 'Aceptar y continuar', 'Accepter et continuer', 'قبول ومتابعة', 'پذیرفتن و ادامه', 'אישור והמשך', 'قبول کریں اور جاری رکھیں', 'Принять и продолжить', 'Прийняти й продовжити', 'Akceptuj i kontynuuj', 'Přijmout a pokračovat', 'Acceptă și continuă', 'Elfogadás és folytatás', 'Αποδοχή και συνέχεια', 'Accetta e continua', 'Aceitar e continuar', 'Accepteren en doorgaan', 'Godkänn och fortsätt', 'Accepter og fortsæt', 'Godta og fortsett', 'Hyväksy ja jatka', '同意して続ける', '동의하고 계속', '接受并继续', 'स्वीकार करें और जारी रखें', 'গ্রহণ করুন ও চালিয়ে যান', 'Terima dan Lanjutkan', 'Terima dan Teruskan', 'ยอมรับและดำเนินการต่อ', 'Chấp nhận và tiếp tục', 'Tanggapin at Magpatuloy'],
  'not_now': ['Şimdi Değil', 'Not Now', 'Nicht jetzt', 'Ahora no', 'Pas maintenant', 'ليس الآن', 'اکنون نه', 'לא עכשיו', 'ابھی نہیں', 'Не сейчас', 'Не зараз', 'Nie teraz', 'Teď ne', 'Nu acum', 'Most nem', 'Όχι τώρα', 'Non ora', 'Agora não', 'Niet nu', 'Inte nu', 'Ikke nu', 'Ikke nå', 'Ei nyt', '今はしない', '나중에', '暂不', 'अभी नहीं', 'এখন নয়', 'Jangan Sekarang', 'Bukan Sekarang', 'ไม่ใช่ตอนนี้', 'Để sau', 'Hindi Ngayon'],
  'tr_binding': ['Türkçe metin esastır.', 'The Turkish text is binding.', 'Maßgeblich ist der türkische Text.', 'El texto en turco es el vinculante.', 'Le texte turc fait foi.', 'النص التركي هو المعتمد.', 'متن ترکی ملاک است.', 'הנוסח הטורקי הוא המחייב.', 'ترکی متن ہی مستند ہے۔', 'Юридическую силу имеет текст на турецком языке.', 'Юридичну силу має текст турецькою мовою.', 'Wiążący jest tekst w języku tureckim.', 'Závazný je turecký text.', 'Textul în limba turcă este cel obligatoriu.', 'A török nyelvű szöveg az irányadó.', 'Δεσμευτικό είναι το τουρκικό κείμενο.', 'Fa fede il testo in turco.', 'O texto em turco é o que prevalece.', 'De Turkse tekst is bindend.', 'Den turkiska texten är bindande.', 'Den tyrkiske tekst er gældende.', 'Den tyrkiske teksten er gjeldende.', 'Turkinkielinen teksti on sitova.', 'トルコ語の本文が正本です。', '튀르키예어 원문이 우선합니다.', '以土耳其语文本为准。', 'तुर्की पाठ ही मान्य है।', 'তুর্কি পাঠই প্রামাণ্য।', 'Teks bahasa Turki yang berlaku.', 'Teks bahasa Turki adalah yang sah.', 'ข้อความภาษาตุรกีเป็นฉบับที่ใช้บังคับ', 'Văn bản tiếng Thổ Nhĩ Kỳ là bản có giá trị.', 'Ang tekstong Turkish ang may bisa.'],
  'legal': ['Yasal Bilgiler', 'Legal Information', 'Rechtliche Hinweise', 'Información legal', 'Informations légales', 'معلومات قانونية', 'اطلاعات حقوقی', 'מידע משפטי', 'قانونی معلومات', 'Правовая информация', 'Правова інформація', 'Informacje prawne', 'Právní informace', 'Informații juridice', 'Jogi információk', 'Νομικές πληροφορίες', 'Informazioni legali', 'Informações legais', 'Juridische informatie', 'Juridisk information', 'Juridiske oplysninger', 'Juridisk informasjon', 'Oikeudelliset tiedot', '法的情報', '법적 정보', '法律信息', 'कानूनी जानकारी', 'আইনি তথ্য', 'Informasi Hukum', 'Maklumat Undang-undang', 'ข้อมูลทางกฎหมาย', 'Thông tin pháp lý', 'Legal na Impormasyon'],
  'delete_account': ['Hesap silme', 'Delete account', 'Konto löschen', 'Eliminar cuenta', 'Supprimer le compte', 'حذف الحساب', 'حذف حساب', 'מחיקת חשבון', 'اکاؤنٹ حذف کریں', 'Удаление аккаунта', 'Видалення облікового запису', 'Usuwanie konta', 'Smazání účtu', 'Ștergerea contului', 'Fiók törlése', 'Διαγραφή λογαριασμού', 'Eliminazione account', 'Excluir conta', 'Account verwijderen', 'Radera konto', 'Slet konto', 'Slett konto', 'Tilin poistaminen', 'アカウントの削除', '계정 삭제', '删除账号', 'खाता हटाना', 'অ্যাকাউন্ট মুছুন', 'Hapus akun', 'Padam akaun', 'ลบบัญชี', 'Xóa tài khoản', 'Burahin ang account'],
  'version': ['Sürüm', 'Version', 'Version', 'Versión', 'Version', 'الإصدار', 'نسخه', 'גרסה', 'ورژن', 'Версия', 'Версія', 'Wersja', 'Verze', 'Versiune', 'Verzió', 'Έκδοση', 'Versione', 'Versão', 'Versie', 'Version', 'Version', 'Versjon', 'Versio', 'バージョン', '버전', '版本', 'संस्करण', 'সংস্করণ', 'Versi', 'Versi', 'เวอร์ชัน', 'Phiên bản', 'Bersyon'],
  'accepted': ['Kabul edildi', 'Accepted', 'Akzeptiert', 'Aceptado', 'Accepté', 'تم القبول', 'پذیرفته شد', 'אושר', 'قبول کیا گیا', 'Принято', 'Прийнято', 'Zaakceptowano', 'Přijato', 'Acceptat', 'Elfogadva', 'Αποδεκτό', 'Accettato', 'Aceito', 'Geaccepteerd', 'Godkänt', 'Accepteret', 'Godtatt', 'Hyväksytty', '同意済み', '동의함', '已接受', 'स्वीकार किया गया', 'গৃহীত', 'Diterima', 'Diterima', 'ยอมรับแล้ว', 'Đã chấp nhận', 'Tinanggap'],
  'parents_only': ['Bu bölüm ebeveynler içindir.', 'This section is for parents.', 'Dieser Bereich ist für Eltern.', 'Esta sección es para padres y madres.', 'Cette section est destinée aux parents.', 'هذا القسم مخصص للوالدين.', 'این بخش برای والدین است.', 'החלק הזה מיועד להורים.', 'یہ حصہ والدین کے لیے ہے۔', 'Этот раздел для родителей.', 'Цей розділ для батьків.', 'Ta sekcja jest dla rodziców.', 'Tato část je pro rodiče.', 'Această secțiune este pentru părinți.', 'Ez a rész a szülőknek szól.', 'Αυτή η ενότητα είναι για γονείς.', 'Questa sezione è per i genitori.', 'Esta seção é para os pais.', 'Dit gedeelte is voor ouders.', 'Den här delen är för föräldrar.', 'Denne del er for forældre.', 'Denne delen er for foreldre.', 'Tämä osio on vanhemmille.', 'このページは保護者向けです。', '이 부분은 보호자용입니다.', '此部分供家长查看。', 'यह भाग माता-पिता के लिए है।', 'এই অংশটি অভিভাবকদের জন্য।', 'Bagian ini untuk orang tua.', 'Bahagian ini untuk ibu bapa.', 'ส่วนนี้สำหรับผู้ปกครอง', 'Phần này dành cho cha mẹ.', 'Ang bahaging ito ay para sa mga magulang.'],
  'parents_open': ['Ebeveyn olarak devam et', 'Continue as a parent', 'Als Elternteil fortfahren', 'Continuar como madre o padre', 'Continuer en tant que parent', 'المتابعة كولي أمر', 'ادامه به عنوان والد', 'המשך כהורה', 'والدین کے طور پر جاری رکھیں', 'Продолжить как родитель', 'Продовжити як батьки', 'Kontynuuj jako rodzic', 'Pokračovat jako rodič', 'Continuă ca părinte', 'Folytatás szülőként', 'Συνέχεια ως γονέας', 'Continua come genitore', 'Continuar como responsável', 'Doorgaan als ouder', 'Fortsätt som förälder', 'Fortsæt som forælder', 'Fortsett som forelder', 'Jatka vanhempana', '保護者として続ける', '보호자로 계속', '以家长身份继续', 'माता-पिता के रूप में जारी रखें', 'অভিভাবক হিসেবে চালিয়ে যান', 'Lanjutkan sebagai orang tua', 'Teruskan sebagai ibu bapa', 'ดำเนินการต่อในฐานะผู้ปกครอง', 'Tiếp tục với tư cách cha mẹ', 'Magpatuloy bilang magulang'],
};

String rdLegalTx(String key, String lang) => Strings.pick(kRdLegalTx[key] ?? [key, key], lang);

/// Kabul kaydı (cihazda): `<paket>|<sürüm>|<ms>`.
class RdTermsRecord {
  static const key = 'rd.terms';
  final String app;
  final String version;
  final int atMs;
  const RdTermsRecord(this.app, this.version, this.atMs);

  static Future<RdTermsRecord?> read(KeyValueBackend b) async {
    final p = (await b.read(key) ?? '').split('|');
    if (p.length != 3) return null;
    return RdTermsRecord(p[0], p[1], int.tryParse(p[2]) ?? 0);
  }

  /// Bu sürüm kabul edilmemişse true.
  static Future<bool> needed(KeyValueBackend b) async => (await read(b))?.version != rdTermsVersion;

  /// Yalnız "Kabul Et ve Devam Et" ile çağrılır.
  static Future<RdTermsRecord> accept(KeyValueBackend b, String app) async {
    final r = RdTermsRecord(app, rdTermsVersion, DateTime.now().millisecondsSinceEpoch);
    await b.write(key, '${r.app}|${r.version}|${r.atMs}');
    await r.sync();
    return r;
  }

  /// Giriş yapmış kullanıcıda Firestore'a da yazar (yoksa sessizce geçer).
  Future<void> sync() async {
    final f = socialRecordConsent;
    if (f == null) return;
    try {
      await f(app, version, atMs);
    } catch (_) {/* çevrimdışı: bir sonraki açılışta yeniden denenir */}
  }

  String date(String lang) {
    final d = DateTime.fromMillisecondsSinceEpoch(atMs);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
  }
}

/// Koşulların tam metni (Türkçe asıl metin; başka dilde "Türkçe metin esastır").
class RdTermsTextPage extends StatelessWidget {
  final String hubId;

  /// true: KVKK Aydınlatma Metni (yalnız okunur, onay yok).
  final bool kvkk;
  const RdTermsTextPage({super.key, required this.hubId, this.kvkk = false});

  @override
  Widget build(BuildContext context) {
    final sc = RdScope.of(context);
    final p = sc.design.p;
    final lang = sc.lang;
    final text = (kvkk ? rdKvkk[hubId] : rdTerms[hubId]) ?? '';
    final blocks = <Widget>[];
    for (final raw in text.split('\n')) {
      final l = raw.trimRight();
      if (l.isEmpty) continue;
      if (l.startsWith('# ')) {
        blocks.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Text(l.substring(2), style: TextStyle(color: p.cardText, fontSize: 17, fontWeight: FontWeight.w900)),
        ));
      } else if (blocks.isEmpty) {
        blocks.add(Text(l, style: TextStyle(color: p.cardText, fontSize: 20, fontWeight: FontWeight.w900)));
      } else {
        blocks.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(l, style: TextStyle(color: p.cardText.withValues(alpha: 0.92), fontSize: 14.5, height: 1.45)),
        ));
      }
    }
    return Scaffold(
      key: ValueKey(kvkk ? 'rd-kvkk-text' : 'rd-terms-text'),
      backgroundColor: p.bg.last,
      body: RdBackdrop(
        colors: p.bg,
        child: SafeArea(
          child: Column(children: [
            RdTopBar(
              leading: RdIconBtn(Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip, onTap: () => Navigator.of(context).maybePop()),
              title: rdLegalTx(kvkk ? 'kvkk' : 'terms', lang),
              subtitle: '${rdLegalTx('version', lang)} $rdTermsVersion',
            ),
            if (lang != 'tr')
              RdCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(children: [
                  Icon(Icons.translate_rounded, color: p.button.first),
                  const SizedBox(width: 8),
                  Expanded(child: Text(rdLegalTx('tr_binding', lang), style: TextStyle(color: p.cardText, fontWeight: FontWeight.w800))),
                ]),
              ),
            Expanded(
              child: SingleChildScrollView(
                child: RdCard(
                  padding: const EdgeInsets.all(16),
                  // Sözleşme gövdesi Türkçedir (yön: soldan sağa).
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: blocks),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

Future<void> _openUrl(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// İlk açılıştaki kabul ekranı. [onAccept] yalnız "Kabul Et ve Devam Et" ile
/// çağrılır; geri tuşu ve kapatma hiçbir kayıt oluşturmaz. "Şimdi Değil"
/// uygulamadan çıkar (Android); çıkış olmayan platformda ekranda kalınır.
class RdTermsPage extends StatefulWidget {
  final String hubId;
  final String appName;
  final String privacyUrl;
  final bool kids;
  final Future<void> Function() onAccept;
  const RdTermsPage({super.key, required this.hubId, required this.appName, required this.privacyUrl, required this.onAccept, this.kids = false});

  @override
  State<RdTermsPage> createState() => _RdTermsPageState();
}

class _RdTermsPageState extends State<RdTermsPage> {
  late bool _parentOk = !widget.kids;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final sc = RdScope.of(context);
    final d = sc.design;
    final p = d.p;
    final lang = sc.lang;
    final kvkk = rdKvkk.containsKey(widget.hubId);
    Widget link(IconData icon, String title, VoidCallback onTap, String k) => RdRow(
          rowKey: ValueKey(k),
          art: Icon(icon, color: p.button.first, size: 26),
          title: title,
          onTap: onTap,
        );
    final body = !_parentOk
        ? [
            const SizedBox(height: 24),
            Center(child: RdTrophy(icon: Icons.family_restroom_rounded, size: 120)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(rdLegalTx('parents_only', lang),
                  textAlign: TextAlign.center, style: rdTitle(p, 22, italic: d.italic)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RdButton(rdLegalTx('parents_open', lang), icon: Icons.lock_open_rounded, buttonKey: const ValueKey('rd-terms-parent'), onTap: () async {
                if (await parentalGateFor(context, lang) && mounted) setState(() => _parentOk = true);
              }),
            ),
          ]
        : [
            const SizedBox(height: 8),
            Center(child: RdTrophy(icon: Icons.verified_user_rounded, size: 120)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(rdLegalTx('terms', lang), textAlign: TextAlign.center, style: rdTitle(p, 24, italic: d.italic)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Text('${widget.appName} · ${rdLegalTx('version', lang)} $rdTermsVersion',
                  textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(rdLegalTx('review', lang),
                  textAlign: TextAlign.center, style: TextStyle(color: p.text, fontSize: 16, height: 1.35, fontWeight: FontWeight.w600)),
            ),
            link(Icons.description_rounded, rdLegalTx('terms', lang),
                () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RdScope(design: d, lang: lang, child: RdTermsTextPage(hubId: widget.hubId)))),
                'rd-terms-open'),
            if (widget.privacyUrl.isNotEmpty) link(Icons.privacy_tip_rounded, rdLegalTx('privacy', lang), () => _openUrl(widget.privacyUrl), 'rd-terms-privacy'),
            if (kvkk)
              link(Icons.gavel_rounded, rdLegalTx('kvkk', lang),
                  () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => RdScope(design: d, lang: lang, child: RdTermsTextPage(hubId: widget.hubId, kvkk: true)))),
                  'rd-terms-kvkk'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: RdButton(rdLegalTx('accept', lang), icon: Icons.check_rounded, buttonKey: const ValueKey('rd-terms-accept'), onTap: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      await widget.onAccept();
                      if (mounted) setState(() => _busy = false);
                    }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: RdButton(rdLegalTx('not_now', lang), icon: null, secondary: true, height: 48, fontSize: 16, buttonKey: const ValueKey('rd-terms-later'), onTap: () {
                // Kabul olmadan ana içeriğe geçilmez: Android'de uygulama
                // kapanır, diğer platformlarda bu ekranda kalınır.
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) SystemNavigator.pop();
              }),
            ),
          ];
    return PopScope(
      canPop: false,
      child: Scaffold(
        key: const ValueKey('rd-terms'),
        backgroundColor: p.splashBg.last,
        body: RdBackdrop(colors: p.lightBg ? p.splashBg : p.bg, child: SafeArea(child: ListView(children: body))),
      ),
    );
  }
}

/// Profil > Diğer > Yasal Bilgiler.
class RdLegalPage extends StatelessWidget {
  final String hubId;
  final String privacyUrl;
  final RdTermsRecord? accepted;
  final VoidCallback onDeleteAccount;
  const RdLegalPage({super.key, required this.hubId, required this.privacyUrl, required this.accepted, required this.onDeleteAccount});

  @override
  Widget build(BuildContext context) {
    final sc = RdScope.of(context);
    final d = sc.design;
    final p = d.p;
    final lang = sc.lang;
    final kvkk = rdKvkk.containsKey(hubId);
    final a = accepted;
    return Scaffold(
      key: const ValueKey('rd-legal'),
      backgroundColor: p.bg.last,
      body: RdBackdrop(
        colors: p.bg,
        child: SafeArea(
          child: ListView(children: [
            RdTopBar(
              leading: RdIconBtn(Icons.arrow_back_rounded,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip, onTap: () => Navigator.of(context).maybePop()),
              title: rdLegalTx('legal', lang),
            ),
            RdRow(
              rowKey: const ValueKey('rd-legal-terms'),
              art: Icon(Icons.description_rounded, color: p.button.first, size: 26),
              title: rdLegalTx('terms', lang),
              sub: a == null
                  ? '${rdLegalTx('version', lang)} $rdTermsVersion'
                  : '${rdLegalTx('accepted', lang)}: ${rdLegalTx('version', lang)} ${a.version} · ${a.date(lang)}',
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => RdScope(design: d, lang: lang, child: RdTermsTextPage(hubId: hubId)))),
            ),
            if (privacyUrl.isNotEmpty)
              RdRow(
                art: Icon(Icons.privacy_tip_rounded, color: p.button.first, size: 26),
                title: rdLegalTx('privacy', lang),
                trailing: Icon(Icons.open_in_new_rounded, color: p.cardText, size: 18),
                onTap: () => _openUrl(privacyUrl),
              ),
            if (kvkk)
              RdRow(
                rowKey: const ValueKey('rd-legal-kvkk'),
                art: Icon(Icons.gavel_rounded, color: p.button.first, size: 26),
                title: rdLegalTx('kvkk', lang),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => RdScope(design: d, lang: lang, child: RdTermsTextPage(hubId: hubId, kvkk: true)))),
              ),
            RdRow(
              rowKey: const ValueKey('rd-legal-delete'),
              art: const Icon(Icons.person_remove_rounded, color: Color(0xFFFF5A5A), size: 26),
              title: rdLegalTx('delete_account', lang),
              onTap: onDeleteAccount,
            ),
          ]),
        ),
      ),
    );
  }
}

/// Merkezin paket adı (com.gamestudio100.<merkez>).
String rdPackageOf(String hubId) => 'com.gamestudio100.${hubId.replaceAll('-', '_')}';

/// Tasarım tanımı olan merkezde koşullar var mı.
bool rdHasTerms(RdDesign? d) => d != null && rdTerms.containsKey(d.hubId);
