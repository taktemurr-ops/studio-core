/// "Mobil Uygulama Kullanım ve Gizlilik Koşulları" (Türkçe asıl metin,
/// 22 merkez). Metin değiştirilmez; diğer dillerde ekran başlıkları ve
/// düğmeler çevrilir, gövde "Türkçe metin esastır" notuyla Türkçe gösterilir.
library;

/// Sözleşme sürümü: metin değişince artırılır, kullanıcıdan yeniden kabul istenir.
const rdTermsVersion = '1.0';

/// Merkez kimliği → koşulların tam metni (markdown).
const Map<String, String> rdTerms = {
  'merkez-arac-kutusu': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Araç Kutusu · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Araç Kutusu (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-arcade-klasikleri': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Arcade Klasikleri · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Arcade Klasikleri (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-bilgi-yarismasi': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Bilgi Yarışması · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Bilgi Yarışması (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-blok-oyunlari': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Blok Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Blok Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-bosta-ve-simulasyon': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Boşta ve Simülasyon · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Boşta ve Simülasyon (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-bulmaca-oyunlari': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Bulmaca ve Sayı · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Bulmaca ve Sayı (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-egitici-ve-cocuk': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Eğitici Çocuk Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Eğitici Çocuk Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-egitim-ve-yasam': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Eğitim ve Yaşam · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Eğitim ve Yaşam (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-eslestirme-oyunlari': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Eşleştir ve Sırala · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Eşleştir ve Sırala (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-finans-ve-hesaplama': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Finans ve Hesaplama · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Finans ve Hesaplama (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-fotograf-video-ve-ses': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Fotoğraf, Video ve Ses · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Fotoğraf, Video ve Ses (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-kart-oyunlari': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Kart Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Kart Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-kelime-oyunlari': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Kelime Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Kelime Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-kisisellestirme': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Kişiselleştirme · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Kişiselleştirme (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-masa-oyunlari': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Masa Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Masa Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-muzik-ve-ritim': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Müzik ve Ritim · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Müzik ve Ritim (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-ozgun-oyunlar': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Özgün Oyunlar · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Özgün Oyunlar (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-parti-ve-aile': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Parti Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Parti Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-saglik-ve-spor': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Sağlık ve Spor · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Sağlık ve Spor (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-strateji-ve-roguelike': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Strateji Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Strateji Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-verimlilik': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Verimlilik · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Verimlilik (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
  'merkez-zihin-antrenmani': r'''Mobil Uygulama Kullanım ve Gizlilik Koşulları

Zihin Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Uygulama sağlayıcısı

Zihin Oyunları (“Uygulama”), Aslan Technology markası altında Tolga Aktemur (“Sağlayıcı”) tarafından sunulur. Bu koşullar, Sağlayıcı ile Uygulamayı kullanan kişi arasındaki kullanım ilişkisini düzenler. Destek ve gizlilik başvuruları için Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresini kullanabilirsiniz.

# 2. Elektronik kabul

Uygulama, bu koşulları kabulünüzden önce incelemenize sunar. “Kabul Et ve Devam Et” düğmesine dokunduğunuzda ekranda gösterilen sürümü elektronik ortamda kabul etmiş olursunuz. Koşulları kabul etmiyorsanız “Şimdi Değil” seçeneğiyle bu ekrandan çıkabilirsiniz. Kabul ettiğiniz metne Uygulamadaki “Yasal Bilgiler” bölümünden erişebilirsiniz.

# 3. Uygulamanın kullanımı

Uygulamayı ve içeriklerini sunulan işlevler kapsamında ve hukuka uygun olarak kullanabilirsiniz. Yetkisiz hesap veya sistem erişimi, başkasına ait kimlik veya erişim bilgilerinin izinsiz kullanımı ve Uygulamanın işleyişinin kasıtlı olarak engellenmesi yasaktır. Uygulama, marka ve içerik üzerindeki haklar ilgili hak sahiplerine aittir. Mevzuatın ve geçerli lisansların izin verdiği kullanımlar saklıdır.

# 4. Sınırlı erişimle paylaşılan gizli bilgiler

Gizlilik yükümlülüğü, size özel erişimle verilen ve gizli olduğu belirtilen veya niteliği gereği gizli olduğu açıkça anlaşılabilen bilgiler için geçerlidir. Bunlara yayın öncesi test sürümleri, halka açık olmayan demo bağlantıları, erişim anahtarları ve teknik belgeler dahildir. Bunları yalnızca erişim verilirken belirtilen amaçla kullanın ve Sağlayıcının yazılı izni olmadan üçüncü kişilere açıklamayın veya yayımlamayın. Bu yükümlülük, bilgi gizli kaldığı sürece devam eder. Hukuka uygun olarak kamuya açık bilgiler ve kanunen zorunlu açıklamalar istisnadır. Yetkili makamlara başvurma ve tüketici haklarınızı kullanma hakkınız saklıdır.

# 5. Kişisel veriler ve gizlilik

Kişisel verilerinizin işlenmesine ilişkin bilgiler “Yasal Bilgiler” bölümündeki Gizlilik Politikası ve KVKK Aydınlatma Metninde sunulur. Bir işlem için açık rıza gerekiyorsa bu işlem hakkında ayrıca bilgi verilir ve rıza ayrı bir seçimle istenir.

# 6. Güncellemeler ve yasal haklar

Kullanım veya gizlilik yükümlülüklerinizi esaslı biçimde değiştiren yeni sürümler, yürürlüğe girmeden önce Uygulamada gösterilir ve yeniden kabulünüze sunulur. Bu koşullar kapsamında emredici mevzuattan ve tüketici hukukundan doğan haklarınız saklıdır.
''',
};

/// KVKK Aydınlatma Metni (Türkçe asıl metin, 22 merkez; çocuk merkezi ayrı
/// içerik). Yalnız okunur: kabul ya da rıza gerektirmez.
const Map<String, String> rdKvkk = {
  'merkez-arac-kutusu': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Araç Kutusu · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Araç Kutusu (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-arcade-klasikleri': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Arcade Klasikleri · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Arcade Klasikleri (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-bilgi-yarismasi': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Bilgi Yarışması · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Bilgi Yarışması (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-blok-oyunlari': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Blok Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Blok Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-bosta-ve-simulasyon': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Boşta ve Simülasyon · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Boşta ve Simülasyon (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-bulmaca-oyunlari': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Bulmaca ve Sayı · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Bulmaca ve Sayı (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-egitici-ve-cocuk': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Eğitici Çocuk Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Eğitici Çocuk Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. Çocuklara yönelik özel hükümler

Uygulama çocuklara yöneliktir. Uygulamada hesap oluşturma, giriş yapma, çevrimiçi oyun, sohbet, arkadaş listesi, kişiselleştirilmiş reklam ve kullanım ölçümü yoktur. Çocuktan ad, e-posta, konum, fotoğraf veya iletişim bilgisi istenmez. Satın alma, ayarlar ve bağlantılar ebeveyn kapısının arkasındadır. Bu metin ebeveyn veya yasal temsilci için hazırlanmıştır; haklar ebeveyn veya yasal temsilci tarafından kullanılır.

# 3. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

# 4. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir. Çocuk uygulamasında reklamlar kişiselleştirilmez ve reklam kimliği işlenmez.

# 5. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

# 6. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 7. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 8. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 9. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-egitim-ve-yasam': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Eğitim ve Yaşam · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Eğitim ve Yaşam (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-eslestirme-oyunlari': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Eşleştir ve Sırala · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Eşleştir ve Sırala (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-finans-ve-hesaplama': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Finans ve Hesaplama · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Finans ve Hesaplama (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-fotograf-video-ve-ses': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Fotoğraf, Video ve Ses · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Fotoğraf, Video ve Ses (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-kart-oyunlari': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Kart Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Kart Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-kelime-oyunlari': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Kelime Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Kelime Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-kisisellestirme': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Kişiselleştirme · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Kişiselleştirme (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-masa-oyunlari': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Masa Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Masa Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-muzik-ve-ritim': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Müzik ve Ritim · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Müzik ve Ritim (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-ozgun-oyunlar': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Özgün Oyunlar · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Özgün Oyunlar (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-parti-ve-aile': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Parti Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Parti Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-saglik-ve-spor': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Sağlık ve Spor · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Sağlık ve Spor (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-strateji-ve-roguelike': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Strateji Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Strateji Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-verimlilik': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Verimlilik · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Verimlilik (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
  'merkez-zihin-antrenmani': r'''Kişisel Verilerin Korunması Aydınlatma Metni

Zihin Oyunları · Sürüm 1.0 · Yürürlük tarihi 05.12.2026

# 1. Veri sorumlusu

6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) uyarınca, Zihin Oyunları (“Uygulama”) kapsamında işlenen kişisel verileriniz bakımından veri sorumlusu, Aslan Technology markası altında faaliyet gösteren Tolga Aktemur’dur (“Veri Sorumlusu”). Bu metin, KVKK’nın 10. maddesi ve Aydınlatma Yükümlülüğünün Yerine Getirilmesinde Uyulacak Usul ve Esaslar Hakkında Tebliğ uyarınca hazırlanmıştır.

# 2. İşlenen kişisel veriler

İlerlemeniz ve ayarlarınız cihazınızda saklanır; Uygulama sizden ad, doğum tarihi, konum, kişi listesi veya fotoğraf istemez. Aşağıdaki veriler, ilgili özellik Uygulamada bulunduğunda ve (isteğe bağlı olanlar için) siz kullandığınızda işlenir. Ayarlardaki “Yalnız bu cihazda” modu açıkken çevrimiçi özellikler, kullanım ölçümü ve çökme raporları için cihazdan veri gönderilmez:

• İşlem güvenliği ve teknik veriler: cihaz modeli, işletim sistemi ve uygulama sürümü, hata ayrıntıları, rastgele kurulum kimliği (çökme raporları), cihaz bütünlük doğrulama jetonu, IP adresi.

• Müşteri işlem verileri: satın alma makbuzu (satın alma jetonu veya işlem kimliği, ürün, paket adı). Ödeme ve kart bilgileriniz Veri Sorumlusuna ulaşmaz; ödemeyi ilgili uygulama mağazası işler.

• Pazarlama ve kullanım verileri: ilk açılışta izin vermeniz halinde reklam kimliği ve anonim kullanım olayları (ör. “bölüm tamamlandı”).

• Kimlik ve iletişim verileri (isteğe bağlı): Google, Apple veya e-posta ile giriş yapmanız halinde e-posta adresi ve hesap kimliği; geri bildirim formunda kendi isteğinizle yazdığınız e-posta adresi.

• Çevrimiçi ve sosyal özellik verileri (isteğe bağlı): anonim hesap kimliği, takma ad, avatar, arkadaş kodu ve listesi, engellenen oyuncular, puan, lig ve skorlar, maç hamleleri, hazır masa mesajları ve (16 yaş üstü beyanınız varsa) serbest yazılı mesajlar, hediyeler, turnuva sonuçları, şikâyetler, bulut kayıt ve telefon değişimi verisi.

• Geri bildirim verileri: tür, başlık, açıklama, isteğe bağlı ekran görüntüsü ve onay vermeniz halinde uygulama sürümü, platform, ekran boyutu ve dil.

• Yasal kabul kayıtları: Kullanım ve Gizlilik Koşullarını kabul ettiğiniz sürüm ve zaman bilgisi.

# 3. İşleme amaçları

Kişisel verileriniz; Uygulamanın sunulması ve çalışması, isteğinize bağlı çevrimiçi özelliklerin (bulut kayıt, çevrimiçi oyun, arkadaşlar, skor tabloları, turnuvalar) sağlanması, satın almaların doğrulanması ve haklarınızın tanımlanması, hile ve kötüye kullanımın önlenmesi, uygulama hatalarının tespiti ve giderilmesi, talep ve şikâyetlerinizin yanıtlanması, reklam gösterimi, hukuki yükümlülüklerin yerine getirilmesi ve olası uyuşmazlıklarda delil olarak kullanılması amaçlarıyla işlenir.

# 4. Toplama yöntemi ve hukuki sebepler

Veriler, Uygulama ve Uygulamada kullanılan hizmet sağlayıcılarının yazılım geliştirme kitleri aracılığıyla elektronik ortamda, otomatik yollarla ve sizin girdiğiniz bilgilerle toplanır.

Hukuki sebepler (KVKK m.5): bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması (Uygulamanın, satın almaların ve istediğiniz özelliklerin sunulması); Veri Sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi (muhasebe ve mevzuat yükümlülükleri); bir hakkın tesisi, kullanılması veya korunması (kabul kayıtları, hile denetimi); temel hak ve özgürlüklerinize zarar vermemek kaydıyla Veri Sorumlusunun meşru menfaati (hata raporları, güvenlik).

Kişiselleştirilmiş reklam ve kullanım ölçümü ile bu verilerin yurt dışına aktarılması açık rızanıza dayanır. Rızanızı ilk açılışta verir veya vermezsiniz; istediğiniz zaman Ayarlar → Gizlilik bölümünden geri alabilirsiniz. Rıza vermemeniz Uygulamanın kullanımını engellemez.

# 5. Aktarım ve yurt dışına aktarım

Veriler, yukarıdaki amaçlarla sınırlı olarak hizmet aldığımız şu taraflara aktarılabilir: Google LLC ve bağlı şirketleri (Firebase Authentication, Cloud Firestore, Cloud Functions, Crashlytics, Analytics, App Check ve Google Mobile Ads/AdMob), uygulama mağazaları (Google Play, App Store, AppGallery, Galaxy Store, Amazon Appstore — satın alma doğrulaması için) ve talep halinde yetkili kamu kurum ve kuruluşları.

Sunucu verileri Google Cloud’un Avrupa Birliği’ndeki (Belçika) veri merkezlerinde tutulur; hizmet sağlayıcılar verileri başka ülkelerde de işleyebilir. Bu nedenle verileriniz yurt dışına aktarılır. Yurt dışına aktarım KVKK’nın 9. maddesine uygun olarak; hizmet sağlayıcıyla akdedilen standart sözleşme, sözleşmenin ifası için zorunlu olan haller veya gereken durumlarda açık rızanız esas alınarak yapılır.

# 6. Saklama süreleri

Cihazdaki veriler, Uygulamayı kaldırana veya Ayarlar → “Tüm verilerimi sil” seçeneğini kullanana kadar cihazınızda kalır. Hesap ve çevrimiçi veriler hesabınızı silene kadar saklanır ve silme talebinde silinir. Hile denetimi kayıtları en çok 30 gün, geri bildirim kayıtları en çok 90 gün, telefon değişimi verisi en çok 7 gün, sıra bekletmeli maç mesajları en çok 31 gün saklanır. Satın alma kayıtları ve yasal kabul kayıtları, ilgili mevzuattaki ve zamanaşımı sürelerince saklanır. Süre sonunda veriler silinir veya anonim hâle getirilir.

# 7. KVKK kapsamındaki haklarınız

KVKK’nın 11. maddesi uyarınca kişisel verilerinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi talep etme, işlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme, yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme, eksik veya yanlış işlenmişse düzeltilmesini, KVKK’nın 7. maddesindeki şartlar çerçevesinde silinmesini veya yok edilmesini ve bu işlemlerin aktarıldığı üçüncü kişilere bildirilmesini isteme, münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme haklarına sahipsiniz.

Hesabınızı ve çevrimiçi verilerinizi Uygulama içinden (Ayarlar → Hesap ve bulut kayıt → Hesabı sil) silebilir, verilerinizi JSON olarak indirebilirsiniz. Başvurularınızı, Veri Sorumlusuna Başvuru Usul ve Esasları Hakkında Tebliğ’e uygun olarak, kimliğinizi tespit edici bilgilerle birlikte Google Play mağaza sayfasında yer alan geliştirici iletişim e-posta adresine veya Uygulama içindeki geri bildirim formu üzerinden iletebilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz olarak sonuçlandırılır; işlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulunca belirlenen tarifedeki ücret alınabilir. Başvurunuzun reddedilmesi, cevabın yetersiz bulunması veya süresinde cevap verilmemesi halinde Kişisel Verileri Koruma Kuruluna şikâyette bulunabilirsiniz.

# 8. Güncellemeler

Bu metin, veri işleme faaliyetlerimizdeki değişikliklere göre güncellenebilir. Güncel sürüm Uygulamadaki “Yasal Bilgiler” bölümünde yer alır.
''',
};
