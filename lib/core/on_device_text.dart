/// Cihazda metin üretimi (pilot): küçük bir dil modeliyle ipucu açıklaması,
/// serbest masal, sohbet pratiği. Model isteğe bağlı indirilir (~0,5–1,5 GB)
/// ve tamamen çevrimdışı çalışır.
///
/// studio-core yalnız arayüzü taşır; MediaPipe LLM Inference uygulaması ayrı
/// pakettedir (studio-llm) ve yalnız onu ekleyen uygulamaya girer, böylece
/// diğer uygulamaların boyutu değişmez. Kurallar:
/// * sağlayıcı yoksa ya da model indirilmemişse özellik görünmez;
/// * çocuk modunda hiç açılmaz;
/// * her üretilen metnin yanında "uygunsuz içerik bildir" düğmesi bulunur
///   (Google Play üretken yapay zekâ politikası).
library;

/// Model indirme durumu.
enum ModelState { absent, downloading, ready }

abstract class OnDeviceTextProvider {
  ModelState get state;

  /// İndirilen model boyutu (bayt), bilgi için.
  int get modelBytes;

  /// Modeli indirir; [progress] 0..1.
  Future<bool> download({void Function(double progress)? progress});

  /// Modeli cihazdan siler.
  Future<void> remove();

  /// Metni parça parça üretir.
  Stream<String> generate(String prompt, {int maxTokens = 256, double temperature = 0.7});
}

class OnDeviceText {
  OnDeviceText._();

  /// İsteğe bağlı paket (studio-llm) main() içinde atar.
  static OnDeviceTextProvider? provider;

  /// Bildirilen içerik (uygulama bağlar: çevrimiçi şikâyet ya da e-posta).
  static Future<void> Function(String prompt, String output, String reason)? onReport;

  /// Paket var mı (indirme düğmesi göstermek için)? Çocuk modunda hayır.
  static bool canOffer({required bool kids}) => !kids && provider != null;

  /// Özellik kullanılabilir mi: paket var, model inmiş, çocuk modu değil.
  static bool usable({required bool kids}) => canOffer(kids: kids) && provider!.state == ModelState.ready;

  /// Üretim; kullanılamıyorsa boş akış.
  static Stream<String> generate(String prompt, {required bool kids, int maxTokens = 256}) {
    if (!usable(kids: kids)) return const Stream.empty();
    return provider!.generate(clampPrompt(prompt), maxTokens: maxTokens);
  }

  /// İstem 2000 karakterle sınırlanır; denetim karakterleri atılır.
  static String clampPrompt(String p) {
    final s = p.replaceAll(RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F]'), '');
    return s.length <= 2000 ? s : s.substring(0, 2000);
  }

  static Future<void> report(String prompt, String output, String reason) async {
    await onReport?.call(clampPrompt(prompt), output.length > 4000 ? output.substring(0, 4000) : output, reason);
  }
}
