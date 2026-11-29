/// Telefon kumanda (ikinci ekran): televizyonda eşleme ekranı (QR + 6 haneli
/// kod), telefonda kumanda ekranı (yön tuşları, tamam, geri, imleç).
///
/// Ağ katmanı tv_remote_io.dart (web'de tv_remote_stub.dart); tuşlar
/// [TvRemoteBus] ile tv.dart'taki kumanda katmanına gelir. Yalnız aynı yerel
/// ağda çalışır, internete bir şey gönderilmez.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../online/social_ui.dart' show QrView;
import 'tv.dart';
import 'tv_remote_proto.dart';
import 'tv_remote_stub.dart' if (dart.library.io) 'tv_remote_io.dart';

export 'tv_remote_proto.dart';
export 'tv_remote_stub.dart' if (dart.library.io) 'tv_remote_io.dart';

// Metinler: İngilizce anahtar -> [tr, de, es, fr, ar, fa, he, ur, ru, uk, pl,
// cs, ro, hu, el, it, pt, nl, sv, da, nb, fi, ja, ko, zh, hi, bn, id, ms, th,
// vi, fil] (33 dil, İngilizce anahtarın kendisi).
const kTvRemoteLangs = <String>['tr', 'de', 'es', 'fr', 'ar', 'fa', 'he', 'ur', 'ru', 'uk', 'pl', 'cs', 'ro', 'hu', 'el', 'it', 'pt', 'nl', 'sv', 'da', 'nb', 'fi', 'ja', 'ko', 'zh', 'hi', 'bn', 'id', 'ms', 'th', 'vi', 'fil'];

// ignore_for_file: lines_longer_than_80_chars
const Map<String, List<String>> kTvRemoteTx = {
  'TV remote': ['TV kumandası', 'TV-Fernbedienung', 'Mando de TV', 'Télécommande TV', 'جهاز التحكم بالتلفاز', 'کنترل تلویزیون', 'שלט לטלוויזיה', 'ٹی وی ریموٹ', 'Пульт для ТВ', 'Пульт для ТБ', 'Pilot do TV', 'Ovladač TV', 'Telecomandă TV', 'TV-távirányító', 'Τηλεχειριστήριο TV', 'Telecomando TV', 'Controle da TV', 'Tv-afstandsbediening', 'TV-fjärrkontroll', 'TV-fjernbetjening', 'TV-fjernkontroll', 'TV-kaukosäädin', 'テレビリモコン', 'TV 리모컨', '电视遥控器', 'टीवी रिमोट', 'টিভি রিমোট', 'Remote TV', 'Alat kawalan TV', 'รีโมตทีวี', 'Điều khiển TV', 'TV remote'],
  'Use phone as remote': ['Telefonu kumanda yap', 'Handy als Fernbedienung', 'Usar el móvil como mando', 'Téléphone comme télécommande', 'استخدم الهاتف كجهاز تحكم', 'گوشی به‌عنوان کنترل', 'הטלפון כשלט', 'فون کو ریموٹ بنائیں', 'Телефон как пульт', 'Телефон як пульт', 'Telefon jako pilot', 'Telefon jako ovladač', 'Telefonul ca telecomandă', 'Telefon távirányítóként', 'Το κινητό ως τηλεχειριστήριο', 'Telefono come telecomando', 'Celular como controle', 'Telefoon als afstandsbediening', 'Mobilen som fjärrkontroll', 'Telefonen som fjernbetjening', 'Mobilen som fjernkontroll', 'Puhelin kaukosäätimeksi', 'スマホをリモコンに', '휴대폰을 리모컨으로', '用手机当遥控器', 'फ़ोन को रिमोट बनाएँ', 'ফোনকে রিমোট বানান', 'Ponsel sebagai remote', 'Telefon sebagai alat kawalan', 'ใช้โทรศัพท์เป็นรีโมต', 'Dùng điện thoại làm điều khiển', 'Gawing remote ang phone'],
  'Scan with your phone camera': ['Telefonunun kamerasıyla okut', 'Mit der Handykamera scannen', 'Escanéalo con la cámara del móvil', 'Scanne avec l’appareil photo du téléphone', 'امسحه بكاميرا هاتفك', 'با دوربین گوشی اسکن کن', 'סרקו במצלמת הטלפון', 'فون کے کیمرے سے اسکین کریں', 'Отсканируй камерой телефона', 'Відскануй камерою телефона', 'Zeskanuj aparatem telefonu', 'Naskenuj fotoaparátem telefonu', 'Scanează cu camera telefonului', 'Olvasd be a telefon kamerájával', 'Σάρωσε με την κάμερα του κινητού', 'Inquadra con la fotocamera del telefono', 'Escaneie com a câmera do celular', 'Scan met de camera van je telefoon', 'Skanna med mobilkameran', 'Scan med telefonens kamera', 'Skann med mobilkameraet', 'Skannaa puhelimen kameralla', 'スマホのカメラで読み取ってください', '휴대폰 카메라로 스캔하세요', '用手机相机扫描', 'फ़ोन के कैमरे से स्कैन करें', 'ফোনের ক্যামেরা দিয়ে স্ক্যান করুন', 'Pindai dengan kamera ponsel', 'Imbas dengan kamera telefon', 'สแกนด้วยกล้องโทรศัพท์', 'Quét bằng camera điện thoại', 'I-scan gamit ang camera ng phone'],
  'Or open this app on your phone, choose TV remote in the menu and enter this code:': ['Ya da telefonda bu uygulamayı aç, menüden TV kumandasını seç ve bu kodu gir:', 'Oder öffne diese App auf dem Handy, wähle im Menü TV-Fernbedienung und gib diesen Code ein:', 'O abre esta app en el móvil, elige Mando de TV en el menú e introduce este código:', 'Ou ouvre cette appli sur le téléphone, choisis Télécommande TV dans le menu et saisis ce code :', 'أو افتح هذا التطبيق على هاتفك واختر جهاز التحكم بالتلفاز من القائمة وأدخل هذا الرمز:', 'یا این برنامه را در گوشی باز کن، از منو کنترل تلویزیون را بزن و این کد را وارد کن:', 'או פתחו את האפליקציה בטלפון, בחרו בתפריט שלט לטלוויזיה והזינו את הקוד:', 'یا فون پر یہ ایپ کھولیں، مینو سے ٹی وی ریموٹ چنیں اور یہ کوڈ درج کریں:', 'Или открой это приложение на телефоне, выбери в меню «Пульт для ТВ» и введи код:', 'Або відкрий цей застосунок на телефоні, вибери в меню «Пульт для ТБ» і введи код:', 'Albo otwórz tę aplikację na telefonie, wybierz w menu Pilot do TV i wpisz ten kod:', 'Nebo otevři tuto aplikaci v telefonu, v nabídce zvol Ovladač TV a zadej tento kód:', 'Sau deschide aplicația pe telefon, alege Telecomandă TV din meniu și introdu codul:', 'Vagy nyisd meg ezt az alkalmazást a telefonon, a menüben válaszd a TV-távirányítót, és írd be ezt a kódot:', 'Ή άνοιξε την εφαρμογή στο κινητό, διάλεξε Τηλεχειριστήριο TV από το μενού και πληκτρολόγησε τον κωδικό:', 'Oppure apri questa app sul telefono, scegli Telecomando TV nel menu e inserisci questo codice:', 'Ou abra este app no celular, escolha Controle da TV no menu e digite este código:', 'Of open deze app op je telefoon, kies Tv-afstandsbediening in het menu en voer deze code in:', 'Eller öppna appen i mobilen, välj TV-fjärrkontroll i menyn och ange koden:', 'Eller åbn appen på telefonen, vælg TV-fjernbetjening i menuen, og indtast koden:', 'Eller åpne appen på mobilen, velg TV-fjernkontroll i menyen og skriv inn koden:', 'Tai avaa tämä sovellus puhelimessa, valitse valikosta TV-kaukosäädin ja anna tämä koodi:', 'またはスマホでこのアプリを開き、メニューの「テレビリモコン」でこのコードを入力:', '또는 휴대폰에서 이 앱을 열고 메뉴에서 TV 리모컨을 선택한 뒤 이 코드를 입력하세요:', '或在手机上打开本应用，在菜单中选择“电视遥控器”并输入此代码：', 'या फ़ोन पर यह ऐप खोलें, मेनू में टीवी रिमोट चुनें और यह कोड डालें:', 'অথবা ফোনে এই অ্যাপ খুলে মেনু থেকে টিভি রিমোট বেছে নিন এবং এই কোড দিন:', 'Atau buka aplikasi ini di ponsel, pilih Remote TV di menu, lalu masukkan kode ini:', 'Atau buka aplikasi ini di telefon, pilih Alat kawalan TV dalam menu dan masukkan kod ini:', 'หรือเปิดแอปนี้บนโทรศัพท์ เลือก รีโมตทีวี ในเมนู แล้วใส่รหัสนี้:', 'Hoặc mở ứng dụng này trên điện thoại, chọn Điều khiển TV trong menu và nhập mã này:', 'O buksan ang app na ito sa phone, piliin ang TV remote sa menu at ilagay ang code na ito:'],
  'Phones connected: {0}': ['Bağlı telefon: {0}', 'Verbundene Handys: {0}', 'Móviles conectados: {0}', 'Téléphones connectés : {0}', 'الهواتف المتصلة: {0}', 'گوشی‌های وصل: {0}', 'טלפונים מחוברים: {0}', 'منسلک فون: {0}', 'Подключено телефонов: {0}', 'Під’єднано телефонів: {0}', 'Połączone telefony: {0}', 'Připojené telefony: {0}', 'Telefoane conectate: {0}', 'Csatlakozott telefonok: {0}', 'Συνδεδεμένα κινητά: {0}', 'Telefoni collegati: {0}', 'Celulares conectados: {0}', 'Verbonden telefoons: {0}', 'Anslutna mobiler: {0}', 'Forbundne telefoner: {0}', 'Tilkoblede mobiler: {0}', 'Yhdistetyt puhelimet: {0}', '接続中のスマホ: {0}', '연결된 휴대폰: {0}', '已连接手机：{0}', 'जुड़े फ़ोन: {0}', 'যুক্ত ফোন: {0}', 'Ponsel terhubung: {0}', 'Telefon disambung: {0}', 'โทรศัพท์ที่เชื่อมต่อ: {0}', 'Điện thoại đã kết nối: {0}', 'Nakakonektang phone: {0}'],
  'Phone and TV must be on the same Wi-Fi.': ['Telefon ve televizyon aynı Wi-Fi ağında olmalı.', 'Handy und Fernseher müssen im selben WLAN sein.', 'El móvil y la tele deben estar en la misma wifi.', 'Le téléphone et la TV doivent être sur le même Wi-Fi.', 'يجب أن يكون الهاتف والتلفاز على شبكة Wi-Fi نفسها.', 'گوشی و تلویزیون باید به یک Wi-Fi وصل باشند.', 'הטלפון והטלוויזיה צריכים להיות באותה רשת Wi-Fi.', 'فون اور ٹی وی ایک ہی Wi-Fi پر ہونے چاہئیں۔', 'Телефон и телевизор должны быть в одной сети Wi-Fi.', 'Телефон і телевізор мають бути в одній мережі Wi-Fi.', 'Telefon i telewizor muszą być w tej samej sieci Wi-Fi.', 'Telefon a televize musí být ve stejné Wi-Fi.', 'Telefonul și televizorul trebuie să fie în aceeași rețea Wi-Fi.', 'A telefon és a TV ugyanazon a Wi-Fi-n legyen.', 'Κινητό και τηλεόραση πρέπει να είναι στο ίδιο Wi-Fi.', 'Telefono e TV devono essere sulla stessa rete Wi-Fi.', 'O celular e a TV precisam estar no mesmo Wi-Fi.', 'Telefoon en tv moeten op hetzelfde wifi-netwerk zitten.', 'Mobilen och TV:n måste vara på samma wifi.', 'Telefon og TV skal være på samme wi-fi.', 'Mobilen og TV-en må være på samme wifi.', 'Puhelimen ja television on oltava samassa Wi-Fi-verkossa.', 'スマホとテレビを同じWi-Fiにつないでください。', '휴대폰과 TV가 같은 Wi-Fi에 있어야 합니다.', '手机和电视需连接同一 Wi-Fi。', 'फ़ोन और टीवी एक ही Wi-Fi पर होने चाहिए।', 'ফোন আর টিভি একই Wi-Fi-তে থাকতে হবে।', 'Ponsel dan TV harus di Wi-Fi yang sama.', 'Telefon dan TV mesti pada Wi-Fi yang sama.', 'โทรศัพท์และทีวีต้องอยู่ใน Wi-Fi เดียวกัน', 'Điện thoại và TV phải cùng mạng Wi-Fi.', 'Dapat nasa iisang Wi-Fi ang phone at TV.'],
  'Looking for TVs on this Wi-Fi…': ['Bu Wi-Fi ağında televizyon aranıyor…', 'Suche Fernseher in diesem WLAN…', 'Buscando teles en esta wifi…', 'Recherche de TV sur ce Wi-Fi…', 'جارٍ البحث عن تلفاز على هذه الشبكة…', 'در حال جست‌وجوی تلویزیون در این Wi-Fi…', 'מחפש טלוויזיות ברשת הזו…', 'اس Wi-Fi پر ٹی وی تلاش ہو رہا ہے…', 'Ищем телевизоры в этой сети…', 'Шукаємо телевізори в цій мережі…', 'Szukam telewizorów w tej sieci…', 'Hledám televize v této Wi-Fi…', 'Se caută televizoare în această rețea…', 'TV keresése ezen a Wi-Fi-n…', 'Αναζήτηση τηλεοράσεων σε αυτό το Wi-Fi…', 'Cerco TV su questa rete…', 'Procurando TVs neste Wi-Fi…', 'Tv’s zoeken op dit netwerk…', 'Letar efter TV-apparater på det här wifi…', 'Leder efter TV på dette wi-fi…', 'Ser etter TV-er på dette wifi…', 'Etsitään televisioita tästä verkosta…', 'このWi-Fiでテレビを探しています…', '이 Wi-Fi에서 TV를 찾는 중…', '正在此 Wi-Fi 中查找电视…', 'इस Wi-Fi पर टीवी खोज रहे हैं…', 'এই Wi-Fi-তে টিভি খোঁজা হচ্ছে…', 'Mencari TV di Wi-Fi ini…', 'Mencari TV di Wi-Fi ini…', 'กำลังค้นหาทีวีใน Wi-Fi นี้…', 'Đang tìm TV trong mạng Wi-Fi này…', 'Naghahanap ng TV sa Wi-Fi na ito…'],
  'Enter the code shown on the TV': ['Televizyondaki kodu gir', 'Gib den Code vom Fernseher ein', 'Introduce el código que ves en la tele', 'Saisis le code affiché sur la TV', 'أدخل الرمز الظاهر على التلفاز', 'کد روی تلویزیون را وارد کن', 'הזינו את הקוד שמוצג בטלוויזיה', 'ٹی وی پر دکھایا گیا کوڈ درج کریں', 'Введи код с экрана телевизора', 'Введи код з екрана телевізора', 'Wpisz kod z ekranu telewizora', 'Zadej kód z obrazovky televize', 'Introdu codul afișat pe televizor', 'Írd be a TV-n látható kódot', 'Πληκτρολόγησε τον κωδικό της τηλεόρασης', 'Inserisci il codice mostrato sulla TV', 'Digite o código que aparece na TV', 'Voer de code op de tv in', 'Ange koden som visas på TV:n', 'Indtast koden fra TV’et', 'Skriv inn koden som vises på TV-en', 'Anna televisiossa näkyvä koodi', 'テレビに表示されたコードを入力', 'TV에 표시된 코드를 입력하세요', '输入电视上显示的代码', 'टीवी पर दिखा कोड डालें', 'টিভিতে দেখানো কোড দিন', 'Masukkan kode yang tampil di TV', 'Masukkan kod yang dipaparkan pada TV', 'ใส่รหัสที่แสดงบนทีวี', 'Nhập mã hiển thị trên TV', 'Ilagay ang code na nasa TV'],
  'Connect': ['Bağlan', 'Verbinden', 'Conectar', 'Connecter', 'اتصال', 'اتصال', 'התחברות', 'جوڑیں', 'Подключить', 'Під’єднати', 'Połącz', 'Připojit', 'Conectează', 'Csatlakozás', 'Σύνδεση', 'Collega', 'Conectar', 'Verbinden', 'Anslut', 'Forbind', 'Koble til', 'Yhdistä', '接続', '연결', '连接', 'जोड़ें', 'যুক্ত করুন', 'Hubungkan', 'Sambung', 'เชื่อมต่อ', 'Kết nối', 'Kumonekta'],
  'Wrong code. Check the TV and try again.': ['Kod yanlış. Televizyona bakıp yeniden dene.', 'Falscher Code. Schau auf den Fernseher und versuch es erneut.', 'Código incorrecto. Mira la tele e inténtalo otra vez.', 'Code incorrect. Vérifie la TV et réessaie.', 'الرمز خاطئ. تحقق من التلفاز وحاول مجددًا.', 'کد اشتباه است. تلویزیون را ببین و دوباره امتحان کن.', 'קוד שגוי. בדקו בטלוויזיה ונסו שוב.', 'غلط کوڈ۔ ٹی وی دیکھ کر دوبارہ کوشش کریں۔', 'Неверный код. Проверь телевизор и попробуй снова.', 'Неправильний код. Перевір телевізор і спробуй ще раз.', 'Zły kod. Sprawdź telewizor i spróbuj ponownie.', 'Špatný kód. Podívej se na televizi a zkus to znovu.', 'Cod greșit. Verifică televizorul și încearcă din nou.', 'Hibás kód. Nézd meg a TV-t, és próbáld újra.', 'Λάθος κωδικός. Δες την τηλεόραση και ξαναδοκίμασε.', 'Codice errato. Controlla la TV e riprova.', 'Código errado. Confira a TV e tente de novo.', 'Verkeerde code. Kijk op de tv en probeer het opnieuw.', 'Fel kod. Titta på TV:n och försök igen.', 'Forkert kode. Tjek TV’et, og prøv igen.', 'Feil kode. Sjekk TV-en og prøv igjen.', 'Väärä koodi. Tarkista televisio ja yritä uudelleen.', 'コードが違います。テレビを確認してもう一度お試しください。', '코드가 틀렸습니다. TV를 확인하고 다시 시도하세요.', '代码错误，请查看电视后重试。', 'कोड गलत है। टीवी देखकर फिर कोशिश करें।', 'কোড ভুল। টিভি দেখে আবার চেষ্টা করুন।', 'Kode salah. Lihat TV lalu coba lagi.', 'Kod salah. Semak TV dan cuba lagi.', 'รหัสไม่ถูกต้อง ดูที่ทีวีแล้วลองอีกครั้ง', 'Sai mã. Hãy xem lại TV và thử lại.', 'Mali ang code. Tingnan ang TV at subukan ulit.'],
  'Could not reach the TV.': ['Televizyona ulaşılamadı.', 'Fernseher nicht erreichbar.', 'No se pudo conectar con la tele.', 'Impossible de joindre la TV.', 'تعذر الوصول إلى التلفاز.', 'دسترسی به تلویزیون ممکن نشد.', 'לא ניתן להתחבר לטלוויזיה.', 'ٹی وی تک رسائی نہیں ہو سکی۔', 'Не удалось связаться с телевизором.', 'Не вдалося з’єднатися з телевізором.', 'Nie można połączyć się z telewizorem.', 'Televize není dostupná.', 'Televizorul nu poate fi accesat.', 'A TV nem érhető el.', 'Δεν ήταν δυνατή η σύνδεση με την τηλεόραση.', 'Impossibile raggiungere la TV.', 'Não foi possível conectar à TV.', 'Tv niet bereikbaar.', 'Kunde inte nå TV:n.', 'Kunne ikke nå TV’et.', 'Fikk ikke kontakt med TV-en.', 'Televisioon ei saatu yhteyttä.', 'テレビに接続できませんでした。', 'TV에 연결할 수 없습니다.', '无法连接到电视。', 'टीवी से जुड़ नहीं सके।', 'টিভিতে পৌঁছানো যায়নি।', 'Tidak dapat menjangkau TV.', 'TV tidak dapat dicapai.', 'เชื่อมต่อทีวีไม่ได้', 'Không kết nối được với TV.', 'Hindi maabot ang TV.'],
  'TV address': ['Televizyon adresi', 'Adresse des Fernsehers', 'Dirección de la tele', 'Adresse de la TV', 'عنوان التلفاز', 'نشانی تلویزیون', 'כתובת הטלוויזיה', 'ٹی وی کا پتا', 'Адрес телевизора', 'Адреса телевізора', 'Adres telewizora', 'Adresa televize', 'Adresa televizorului', 'TV címe', 'Διεύθυνση τηλεόρασης', 'Indirizzo della TV', 'Endereço da TV', 'Adres van de tv', 'TV:ns adress', 'TV’ets adresse', 'TV-ens adresse', 'Television osoite', 'テレビのアドレス', 'TV 주소', '电视地址', 'टीवी का पता', 'টিভির ঠিকানা', 'Alamat TV', 'Alamat TV', 'ที่อยู่ทีวี', 'Địa chỉ TV', 'Address ng TV'],
  'Hold OK to pick up, press again to drop.': ['Tutmak için OK’e basılı tut, bırakmak için yeniden bas.', 'OK gedrückt halten zum Aufnehmen, erneut drücken zum Ablegen.', 'Mantén OK para coger y pulsa otra vez para soltar.', 'Maintiens OK pour prendre, appuie à nouveau pour poser.', 'اضغط مطولًا على OK للالتقاط واضغط مجددًا للإفلات.', 'برای برداشتن OK را نگه دار و برای رها کردن دوباره بزن.', 'החזיקו OK כדי להרים, לחצו שוב כדי להניח.', 'اٹھانے کے لیے OK دبائے رکھیں، رکھنے کے لیے دوبارہ دبائیں۔', 'Удерживай OK, чтобы взять, нажми ещё раз, чтобы положить.', 'Утримуй OK, щоб узяти, натисни ще раз, щоб покласти.', 'Przytrzymaj OK, by podnieść, naciśnij ponownie, by upuścić.', 'Podrž OK pro zvednutí, znovu stiskni pro položení.', 'Ține apăsat OK pentru a lua, apasă din nou pentru a lăsa.', 'Tartsd nyomva az OK-t a felvételhez, nyomd meg újra a lerakáshoz.', 'Κράτα πατημένο το OK για να πιάσεις, πάτα ξανά για να αφήσεις.', 'Tieni premuto OK per prendere, premi di nuovo per lasciare.', 'Segure OK para pegar e toque de novo para soltar.', 'Houd OK ingedrukt om op te pakken, druk nogmaals om neer te leggen.', 'Håll in OK för att ta upp, tryck igen för att släppa.', 'Hold OK nede for at tage op, tryk igen for at slippe.', 'Hold inne OK for å plukke opp, trykk igjen for å slippe.', 'Pidä OK pohjassa poimiaksesi, paina uudelleen pudottaaksesi.', 'OKを長押しでつかみ、もう一度押すと置きます。', 'OK를 길게 눌러 집고, 다시 눌러 놓으세요.', '长按 OK 拿起，再按一次放下。', 'उठाने के लिए OK दबाए रखें, रखने के लिए फिर दबाएँ।', 'তুলতে OK চেপে ধরুন, রাখতে আবার চাপুন।', 'Tahan OK untuk mengambil, tekan lagi untuk melepas.', 'Tahan OK untuk angkat, tekan lagi untuk lepaskan.', 'กด OK ค้างไว้เพื่อหยิบ กดอีกครั้งเพื่อวาง', 'Giữ OK để nhặt, nhấn lần nữa để thả.', 'Pindutin nang matagal ang OK para damputin, pindutin ulit para ibaba.'],
  'Cursor': ['İmleç', 'Zeiger', 'Cursor', 'Curseur', 'المؤشر', 'نشانگر', 'סמן', 'کرسر', 'Курсор', 'Курсор', 'Kursor', 'Kurzor', 'Cursor', 'Kurzor', 'Δείκτης', 'Cursore', 'Cursor', 'Cursor', 'Markör', 'Markør', 'Markør', 'Osoitin', 'カーソル', '커서', '光标', 'कर्सर', 'কার্সর', 'Kursor', 'Kursor', 'เคอร์เซอร์', 'Con trỏ', 'Cursor'],
  'Disconnect': ['Bağlantıyı kes', 'Trennen', 'Desconectar', 'Déconnecter', 'قطع الاتصال', 'قطع اتصال', 'ניתוק', 'منقطع کریں', 'Отключить', 'Від’єднати', 'Rozłącz', 'Odpojit', 'Deconectează', 'Leválasztás', 'Αποσύνδεση', 'Disconnetti', 'Desconectar', 'Verbreken', 'Koppla från', 'Afbryd', 'Koble fra', 'Katkaise', '切断', '연결 해제', '断开', 'डिस्कनेक्ट करें', 'সংযোগ বিচ্ছিন্ন', 'Putuskan', 'Putuskan sambungan', 'ตัดการเชื่อมต่อ', 'Ngắt kết nối', 'Idiskonekta'],
  'Too many phones are connected.': ['Çok fazla telefon bağlı.', 'Zu viele Handys verbunden.', 'Hay demasiados móviles conectados.', 'Trop de téléphones connectés.', 'عدد كبير من الهواتف متصل.', 'گوشی‌های زیادی وصل هستند.', 'יותר מדי טלפונים מחוברים.', 'بہت زیادہ فون منسلک ہیں۔', 'Подключено слишком много телефонов.', 'Під’єднано забагато телефонів.', 'Połączono zbyt wiele telefonów.', 'Je připojeno příliš mnoho telefonů.', 'Sunt conectate prea multe telefoane.', 'Túl sok telefon csatlakozik.', 'Είναι συνδεδεμένα πάρα πολλά κινητά.', 'Troppi telefoni collegati.', 'Há celulares demais conectados.', 'Te veel telefoons verbonden.', 'För många mobiler är anslutna.', 'For mange telefoner er forbundet.', 'For mange mobiler er koblet til.', 'Liian monta puhelinta yhdistetty.', '接続しているスマホが多すぎます。', '연결된 휴대폰이 너무 많습니다.', '已连接的手机过多。', 'बहुत सारे फ़ोन जुड़े हैं।', 'অনেক বেশি ফোন যুক্ত।', 'Terlalu banyak ponsel terhubung.', 'Terlalu banyak telefon disambung.', 'มีโทรศัพท์เชื่อมต่ออยู่มากเกินไป', 'Có quá nhiều điện thoại đang kết nối.', 'Masyadong maraming phone ang nakakonekta.'],
  'Back': ['Geri', 'Zurück', 'Atrás', 'Retour', 'رجوع', 'بازگشت', 'חזרה', 'واپس', 'Назад', 'Назад', 'Wstecz', 'Zpět', 'Înapoi', 'Vissza', 'Πίσω', 'Indietro', 'Voltar', 'Terug', 'Tillbaka', 'Tilbage', 'Tilbake', 'Takaisin', '戻る', '뒤로', '返回', 'वापस', 'ফিরে যান', 'Kembali', 'Kembali', 'ย้อนกลับ', 'Quay lại', 'Bumalik'],
  'No TV found yet. You can also type the address shown on the TV.': ['Henüz televizyon bulunamadı. Televizyonda yazan adresi de girebilirsin.', 'Noch kein Fernseher gefunden. Du kannst auch die Adresse vom Fernseher eingeben.', 'Aún no hay ninguna tele. También puedes escribir la dirección que aparece en la tele.', 'Aucune TV trouvée pour l’instant. Tu peux aussi saisir l’adresse affichée sur la TV.', 'لم يُعثر على تلفاز بعد. يمكنك أيضًا كتابة العنوان الظاهر على التلفاز.', 'هنوز تلویزیونی پیدا نشد. می‌توانی نشانی روی تلویزیون را هم وارد کنی.', 'עדיין לא נמצאה טלוויזיה. אפשר גם להקליד את הכתובת שמוצגת בטלוויזיה.', 'ابھی کوئی ٹی وی نہیں ملا۔ آپ ٹی وی پر دکھایا گیا پتا بھی لکھ سکتے ہیں۔', 'Телевизор пока не найден. Можно ввести адрес с экрана телевизора.', 'Телевізор поки не знайдено. Можна ввести адресу з екрана телевізора.', 'Nie znaleziono jeszcze telewizora. Możesz też wpisać adres z ekranu telewizora.', 'Zatím nebyla nalezena žádná televize. Můžeš zadat i adresu z obrazovky televize.', 'Încă nu s-a găsit niciun televizor. Poți introduce și adresa afișată pe televizor.', 'Még nincs TV. A TV-n látható címet is beírhatod.', 'Δεν βρέθηκε ακόμη τηλεόραση. Μπορείς να γράψεις και τη διεύθυνση που δείχνει η τηλεόραση.', 'Nessuna TV trovata per ora. Puoi anche inserire l’indirizzo mostrato sulla TV.', 'Nenhuma TV encontrada ainda. Você também pode digitar o endereço que aparece na TV.', 'Nog geen tv gevonden. Je kunt ook het adres op de tv invoeren.', 'Ingen TV hittad än. Du kan också skriva adressen som visas på TV:n.', 'Intet TV fundet endnu. Du kan også skrive adressen fra TV’et.', 'Ingen TV funnet ennå. Du kan også skrive inn adressen som vises på TV-en.', 'Televisiota ei vielä löytynyt. Voit myös kirjoittaa television näyttämän osoitteen.', 'まだテレビが見つかりません。テレビに表示されたアドレスを入力することもできます。', '아직 TV를 찾지 못했습니다. TV에 표시된 주소를 입력해도 됩니다.', '尚未找到电视。也可以输入电视上显示的地址。', 'अभी कोई टीवी नहीं मिला। आप टीवी पर दिखा पता भी लिख सकते हैं।', 'এখনও কোনো টিভি পাওয়া যায়নি। টিভিতে দেখানো ঠিকানাও লিখতে পারেন।', 'Belum ada TV ditemukan. Kamu juga bisa mengetik alamat yang tampil di TV.', 'Belum ada TV ditemui. Anda juga boleh menaip alamat yang dipaparkan pada TV.', 'ยังไม่พบทีวี คุณพิมพ์ที่อยู่ที่แสดงบนทีวีได้เช่นกัน', 'Chưa tìm thấy TV. Bạn cũng có thể nhập địa chỉ hiển thị trên TV.', 'Wala pang nahanap na TV. Puwede mo ring i-type ang address na nasa TV.'],
};

const _aliases = {'iw': 'he', 'in': 'id', 'tl': 'fil', 'no': 'nb', 'nn': 'nb'};

/// Kumanda metni: [en] İngilizce anahtar; {0} [arg] ile dolar.
String tvTx(String lang, String en, [Object? arg]) {
  var s = en;
  final i = kTvRemoteLangs.indexOf(_aliases[lang] ?? lang);
  final row = kTvRemoteTx[en];
  assert(row != null, 'eksik kumanda metni: $en');
  if (i >= 0 && row != null && i < row.length) s = row[i];
  return arg == null ? s : s.replaceAll('{0}', '$arg');
}

/// Kumandanın gösterileceği merkezler: televizyon merkezleri, mobil ya da TV.
bool tvRemoteAvailable(String hubId, {required bool tv, required TargetPlatform platform}) {
  if (!TvRemoteNet.supported || !TvMode.tvHubs.contains(hubId)) return false;
  return tv || platform == TargetPlatform.android || platform == TargetPlatform.iOS;
}

/// Televizyondaki sunucu: bir kez açılır, ekran kapansa da çalışır (oyun
/// sırasında telefon kumanda etmeye devam eder). "Bağlantıyı kes" kapatır.
class TvRemoteHost {
  TvRemoteHost._();
  static TvRemoteServer? _srv;
  static Future<TvRemoteServer>? _starting;

  static TvRemoteServer? get current => (_srv == null || _srv!.closed) ? null : _srv;

  static Future<TvRemoteServer> ensure(String name, String lang) {
    final c = current;
    if (c != null) return Future.value(c);
    return _starting ??= TvRemoteServer.start(name: name, lang: lang, pageTexts: {
      'code': tvTx(lang, 'Enter the code shown on the TV'),
      'connect': tvTx(lang, 'Connect'),
      'back': tvTx(lang, 'Back'),
      'cursor': tvTx(lang, 'Cursor'),
      'hold': tvTx(lang, 'Hold OK to pick up, press again to drop.'),
      'wrong': tvTx(lang, 'Wrong code. Check the TV and try again.'),
    }).then((s) {
      _srv = s;
      return s;
    }).whenComplete(() => _starting = null);
  }

  static Future<void> stop() async {
    final s = _srv;
    _srv = null;
    await s?.close();
  }
}

/// Televizyon: QR, 6 haneli kod, adres ve bağlı telefon sayısı.
class TvRemoteHostScreen extends StatefulWidget {
  final String lang;
  final String name;

  /// Testler için: hazır sunucu ve adres (verilmezse açılır/okunur).
  final TvRemoteServer? server;
  final List<String>? addresses;
  const TvRemoteHostScreen({super.key, required this.lang, required this.name, this.server, this.addresses});

  @override
  State<TvRemoteHostScreen> createState() => _TvRemoteHostScreenState();
}

class _TvRemoteHostScreenState extends State<TvRemoteHostScreen> {
  TvRemoteServer? _srv;
  List<String> _ips = const [];
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _srv = widget.server;
    _ips = widget.addresses ?? const [];
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      _srv ??= await TvRemoteHost.ensure(widget.name, widget.lang);
      if (widget.addresses == null) _ips = await TvRemoteNet.localAddresses();
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final theme = Theme.of(context);
    final srv = _srv;
    final ip = _ips.isEmpty ? null : _ips.first;
    return Scaffold(
      appBar: AppBar(title: Text(tvTx(l, 'Use phone as remote'))),
      body: SafeArea(
        child: Center(
          child: _failed
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(tvTx(l, 'Could not reach the TV.'), style: theme.textTheme.titleMedium),
                )
              : srv == null
                  ? const CircularProgressIndicator()
                  : LayoutBuilder(builder: (context, c) {
                      final wide = c.maxWidth >= 700;
                      final qrSize = (wide ? c.maxHeight * 0.48 : c.maxWidth * 0.55).clamp(140.0, 300.0);
                      final qr = Column(mainAxisSize: MainAxisSize.min, children: [
                        if (ip != null)
                          QrView(remoteUrl(ip, srv.port, srv.token), size: qrSize)
                        else
                          SizedBox.square(dimension: qrSize, child: const Icon(Icons.wifi_off_rounded, size: 64)),
                        const SizedBox(height: 10),
                        Text(tvTx(l, 'Scan with your phone camera'), style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                      ]);
                      final info = Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                        children: [
                          Text(tvTx(l, 'Or open this app on your phone, choose TV remote in the menu and enter this code:'),
                              style: theme.textTheme.titleMedium, textAlign: wide ? TextAlign.start : TextAlign.center),
                          const SizedBox(height: 14),
                          ValueListenableBuilder<String>(
                            valueListenable: srv.code,
                            builder: (_, code, __) => Directionality(
                              textDirection: TextDirection.ltr,
                              child: Container(
                                key: const ValueKey('tv-remote-code'),
                                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: theme.colorScheme.primary, width: 2),
                                ),
                                child: Text('${code.substring(0, 3)} ${code.substring(3)}',
                                    style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 6)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (ip != null)
                            Text('${tvTx(l, 'TV address')}: \u2066$ip:${srv.port}\u2069', style: theme.textTheme.bodyLarge),
                          const SizedBox(height: 8),
                          ValueListenableBuilder<int>(
                            valueListenable: srv.phones,
                            builder: (_, n, __) => Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(n > 0 ? Icons.check_circle_rounded : Icons.hourglass_top_rounded,
                                  color: n > 0 ? Colors.greenAccent : theme.colorScheme.onSurfaceVariant),
                              const SizedBox(width: 8),
                              Text(tvTx(l, 'Phones connected: {0}', n), style: theme.textTheme.titleMedium),
                            ]),
                          ),
                          const SizedBox(height: 14),
                          Text(tvTx(l, 'Phone and TV must be on the same Wi-Fi.'),
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            key: const ValueKey('tv-remote-stop'),
                            icon: const Icon(Icons.link_off_rounded),
                            label: Text(tvTx(l, 'Disconnect')),
                            onPressed: () async {
                              final nav = Navigator.of(context);
                              if (widget.server == null) await TvRemoteHost.stop();
                              if (mounted) nav.maybePop();
                            },
                          ),
                        ],
                      );
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: wide
                            ? Row(mainAxisSize: MainAxisSize.min, children: [
                                qr,
                                const SizedBox(width: 40),
                                Flexible(child: info),
                              ])
                            : Column(mainAxisSize: MainAxisSize.min, children: [qr, const SizedBox(height: 24), info]),
                      );
                    }),
        ),
      ),
    );
  }
}

/// Telefon: televizyonu bul, kodu gir, kumanda et.
class TvRemotePadScreen extends StatefulWidget {
  final String lang;

  /// Testler için keşif akışı ve bağlanma işlevi.
  final Stream<List<TvFound>>? discovery;
  final Future<TvRemoteLink> Function(String host, int port, {String? code, String? token})? connector;
  const TvRemotePadScreen({super.key, required this.lang, this.discovery, this.connector});

  @override
  State<TvRemotePadScreen> createState() => TvRemotePadScreenState();
}

class TvRemotePadScreenState extends State<TvRemotePadScreen> {
  StreamSubscription<List<TvFound>>? _disc;
  List<TvFound> _found = const [];
  (String, int)? _target;
  String? _targetName;
  TvRemoteLink? _client;
  String? _error;
  bool _busy = false;
  final _code = TextEditingController();
  final _addr = TextEditingController();

  @visibleForTesting
  TvRemoteLink? get client => _client;

  @override
  void initState() {
    super.initState();
    _disc = (widget.discovery ?? TvRemoteClient.discover()).listen((l) {
      if (mounted) setState(() => _found = l);
    });
  }

  @override
  void dispose() {
    _disc?.cancel();
    _client?.connected.removeListener(_lost);
    unawaited(_client?.close());
    _code.dispose();
    _addr.dispose();
    super.dispose();
  }

  Future<TvRemoteLink> _connect(String host, int port, {String? code, String? token}) {
    final f = widget.connector;
    if (f != null) return f(host, port, code: code, token: token);
    return TvRemoteClient.connect(host, port, code: code, token: token);
  }

  void _pick(String host, int port, String? name) => setState(() {
        _target = (host, port);
        _targetName = name;
        _error = null;
        _code.clear();
      });

  Future<void> _pair() async {
    final t = _target;
    final code = normalizeCode(_code.text);
    if (t == null || code == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final c = await _connect(t.$1, t.$2, code: code);
      c.connected.addListener(_lost);
      if (!mounted) {
        unawaited(c.close());
        return;
      }
      setState(() => _client = c);
      unawaited(HapticFeedback.mediumImpact());
    } on TvRemoteError catch (e) {
      if (mounted) {
        setState(() => _error = switch (e.reason) {
              'code' => tvTx(widget.lang, 'Wrong code. Check the TV and try again.'),
              'full' => tvTx(widget.lang, 'Too many phones are connected.'),
              _ => tvTx(widget.lang, 'Could not reach the TV.'),
            });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Bağlantı koptu: anahtarla bir kez yeniden dener, olmazsa aramaya döner.
  Future<void> _lost() async {
    final c = _client;
    if (c == null || c.connected.value) return;
    c.connected.removeListener(_lost);
    try {
      final again = await _connect(c.host, c.port, token: c.token);
      again.connected.addListener(_lost);
      if (mounted) setState(() => _client = again);
    } catch (_) {
      if (mounted) {
        setState(() {
          _client = null;
          _error = tvTx(widget.lang, 'Could not reach the TV.');
        });
      }
    }
  }

  Future<void> _disconnect() async {
    final c = _client;
    c?.connected.removeListener(_lost);
    setState(() {
      _client = null;
      _target = null;
    });
    await c?.close();
  }

  void _send(TvKey k, {bool repeat = false}) {
    _client?.send(k, repeat: repeat);
    if (!repeat) unawaited(HapticFeedback.selectionClick());
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang;
    final c = _client;
    return Scaffold(
      appBar: AppBar(
        title: Text(c != null && c.name.isNotEmpty ? c.name : tvTx(l, 'TV remote')),
        actions: [
          if (c != null)
            IconButton(
              key: const ValueKey('tv-remote-disconnect'),
              tooltip: tvTx(l, 'Disconnect'),
              icon: const Icon(Icons.link_off_rounded),
              onPressed: _disconnect,
            ),
        ],
      ),
      body: SafeArea(
        child: c != null
            ? _pad(context)
            : Align(
                alignment: Alignment.topCenter,
                // Tablette satırlar ekranın iki ucuna yayılmasın.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: _target != null ? _pairView(context) : _searchView(context),
                ),
              ),
      ),
    );
  }

  Widget _searchView(BuildContext context) {
    final l = widget.lang;
    final theme = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [
        const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
        const SizedBox(width: 14),
        Expanded(child: Text(tvTx(l, 'Looking for TVs on this Wi-Fi…'), style: theme.textTheme.titleMedium)),
      ]),
      const SizedBox(height: 6),
      Text(tvTx(l, 'Phone and TV must be on the same Wi-Fi.'),
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 16),
      for (final t in _found)
        Card(
          child: ListTile(
            key: ValueKey('tv-found-${t.address}'),
            leading: const Icon(Icons.tv_rounded, size: 32),
            title: Text(t.name),
            subtitle: Text(t.address, textDirection: TextDirection.ltr),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pick(t.host, t.port, t.name),
          ),
        ),
      if (_found.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(tvTx(l, 'No TV found yet. You can also type the address shown on the TV.'), style: theme.textTheme.bodyLarge),
        ),
      if (_error != null) _errorText(context),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: TextField(
            key: const ValueKey('tv-remote-address'),
            controller: _addr,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: tvTx(l, 'TV address'), hintText: '192.168.1.20:$kTvRemoteHttpPort'),
            onSubmitted: (_) => _manual(),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(onPressed: _manual, child: Text(tvTx(l, 'Connect'))),
      ]),
    ]);
  }

  void _manual() {
    final a = parseTvAddress(_addr.text);
    if (a == null) return;
    _pick(a.$1, a.$2, null);
  }

  Widget _errorText(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(Icons.error_outline_rounded, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: 8),
          Expanded(child: Text(_error!, key: const ValueKey('tv-remote-error'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
        ]),
      );

  Widget _pairView(BuildContext context) {
    final l = widget.lang;
    final theme = Theme.of(context);
    final t = _target!;
    return ListView(padding: const EdgeInsets.all(24), children: [
      Row(children: [
        const Icon(Icons.tv_rounded, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Text(_targetName ?? '${t.$1}:${t.$2}', style: theme.textTheme.titleLarge, overflow: TextOverflow.ellipsis),
        ),
        TextButton(onPressed: () => setState(() => _target = null), child: Text(tvTx(l, 'Back'))),
      ]),
      const SizedBox(height: 24),
      Text(tvTx(l, 'Enter the code shown on the TV'), style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      Center(
        child: SizedBox(
          width: 260,
          child: TextField(
            key: const ValueKey('tv-remote-code-field'),
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 10, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(hintText: '000000', counterText: ''),
            onChanged: (s) {
              if (s.length == 6) unawaited(_pair());
            },
            onSubmitted: (_) => _pair(),
          ),
        ),
      ),
      if (_error != null) _errorText(context),
      const SizedBox(height: 16),
      Center(
        child: FilledButton.icon(
          key: const ValueKey('tv-remote-connect'),
          icon: _busy
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.link_rounded),
          label: Text(tvTx(l, 'Connect')),
          onPressed: _busy ? null : _pair,
        ),
      ),
    ]);
  }

  Widget _pad(BuildContext context) {
    final l = widget.lang;
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, c) {
      final size = (c.biggest.shortestSide * 0.82).clamp(220.0, 420.0);
      final pad = Directionality(
        // Yön tuşları fiziksel yöndür: sağdan sola dillerde de sol soldadır.
        textDirection: TextDirection.ltr,
        child: _DPad(size: size, onKey: _send),
      );
      final buttons = Wrap(spacing: 16, runSpacing: 12, alignment: WrapAlignment.center, children: [
        _BigButton(
            key: const ValueKey('tv-remote-back'),
            icon: Icons.undo_rounded,
            label: tvTx(l, 'Back'),
            onTap: () => _send(TvKey.back)),
        _BigButton(
            key: const ValueKey('tv-remote-menu'),
            icon: Icons.ads_click_rounded,
            label: tvTx(l, 'Cursor'),
            onTap: () => _send(TvKey.menu)),
      ]);
      final hint = Text(tvTx(l, 'Hold OK to pick up, press again to drop.'),
          textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant));
      if (c.maxWidth > c.maxHeight * 1.2) {
        return Center(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            pad,
            SizedBox(width: 280, child: Column(mainAxisSize: MainAxisSize.min, children: [buttons, const SizedBox(height: 20), hint])),
          ]),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(children: [pad, const SizedBox(height: 28), buttons, const SizedBox(height: 18), hint]),
      );
    });
  }
}

class _BigButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BigButton({super.key, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        child: FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size(132, 56)),
          icon: Icon(icon),
          label: Text(label),
          onPressed: onTap,
        ),
      );
}

/// Dairesel yön tuşu: basılı tutulan yön 140 ms'de bir yinelenir; OK basma
/// ve bırakma ayrı gönderilir (uzun basış televizyonda sürükleme başlatır).
class _DPad extends StatefulWidget {
  final double size;
  final void Function(TvKey k, {bool repeat}) onKey;
  const _DPad({required this.size, required this.onKey});

  @override
  State<_DPad> createState() => _DPadState();
}

class _DPadState extends State<_DPad> {
  Timer? _rep;
  TvKey? _down;

  @override
  void dispose() {
    _rep?.cancel();
    super.dispose();
  }

  void _press(TvKey k) {
    setState(() => _down = k);
    if (k == TvKey.ok) {
      widget.onKey(TvKey.okDown);
      return;
    }
    widget.onKey(k);
    _rep?.cancel();
    _rep = Timer.periodic(const Duration(milliseconds: 140), (_) => widget.onKey(k, repeat: true));
  }

  void _release() {
    _rep?.cancel();
    if (_down == TvKey.ok) widget.onKey(TvKey.okUp);
    if (mounted) setState(() => _down = null);
  }

  Widget _btn(TvKey k, Widget child, {required double w, required double h, BoxShape shape = BoxShape.rectangle, Color? color}) {
    final theme = Theme.of(context);
    final pressed = _down == k;
    return Semantics(
      button: true,
      label: k.name,
      child: Listener(
        key: ValueKey('tv-pad-${k.name}'),
        onPointerDown: (_) => _press(k),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          width: w,
          height: h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.rectangle ? BorderRadius.circular(w * 0.2) : null,
            color: pressed
                ? (color ?? theme.colorScheme.onSurface).withValues(alpha: color != null ? 0.8 : 0.18)
                : (color ?? Colors.transparent),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final theme = Theme.of(context);
    final arrow = s * 0.14;
    final b = s * 0.32;
    final ok = s * 0.36;
    final onSurface = theme.colorScheme.onSurface;
    return SizedBox.square(
      dimension: s,
      child: Stack(children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surfaceContainerHighest,
              border: Border.all(color: theme.colorScheme.outlineVariant, width: 2),
              boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 18, offset: Offset(0, 6))],
            ),
          ),
        ),
        Positioned(left: (s - b) / 2, top: 0, child: _btn(TvKey.up, Icon(Icons.keyboard_arrow_up_rounded, size: arrow, color: onSurface), w: b, h: b)),
        Positioned(left: (s - b) / 2, bottom: 0, child: _btn(TvKey.down, Icon(Icons.keyboard_arrow_down_rounded, size: arrow, color: onSurface), w: b, h: b)),
        Positioned(left: 0, top: (s - b) / 2, child: _btn(TvKey.left, Icon(Icons.keyboard_arrow_left_rounded, size: arrow, color: onSurface), w: b, h: b)),
        Positioned(right: 0, top: (s - b) / 2, child: _btn(TvKey.right, Icon(Icons.keyboard_arrow_right_rounded, size: arrow, color: onSurface), w: b, h: b)),
        Positioned(
          left: (s - ok) / 2,
          top: (s - ok) / 2,
          child: _btn(
            TvKey.ok,
            Text('OK', style: TextStyle(fontSize: ok * 0.3, fontWeight: FontWeight.w900, color: theme.colorScheme.onPrimary)),
            w: ok,
            h: ok,
            shape: BoxShape.circle,
            color: theme.colorScheme.primary,
          ),
        ),
      ]),
    );
  }
}
