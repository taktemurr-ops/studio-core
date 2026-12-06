/// Sosyal katmanın saf mantığı (Flutter'sız, test edilebilir):
///
///  * Davet bağlantısı: `https://<alan>/m/<oyun>/<KOD>` (masa), `/a/...`
///    (sıra bekletmeli maç), `/f/<KOD>` (arkadaş). Uygulama yüklüyse doğrudan
///    açılır (Android App Links / iOS Universal Links), değilse sayfa mağazaya
///    yönlendirir (firebase/hosting/public). QR kod aynı bağlantıyı taşır:
///    telefonun kamerası okutunca uygulama açılır, ayrı tarayıcı gerekmez.
///  * Bulut kayıt: anlık görüntü meta bilgisi ve çakışma kararı.
///  * KVKK/GDPR: kullanıcının bütün verisinin okunur dışa aktarımı.
///  * Şikâyet nedenleri, genişletilmiş hazır ifadeler ve emoji tepkileri.
///  * [SocialBackend]: hesap bağlama, bulut, sıra bekletmeli maç, izleme.
library;

import 'dart:convert';

import 'online.dart';

// ---- Davet bağlantısı ---------------------------------------------------------------

/// Bağlantı türü: masa daveti, sıra bekletmeli maç daveti, arkadaş ekleme.
enum LinkTarget { table, async, friend }

class InviteLink {
  final LinkTarget target;
  final String gameId;
  final String code;
  const InviteLink(this.target, this.gameId, this.code);

  static const _seg = {LinkTarget.table: 'm', LinkTarget.async: 'a', LinkTarget.friend: 'f'};

  /// Bağlantı metni; [base] boşsa (alan adı yapılandırılmamış) boş döner.
  /// Uygulama yüklü değilse davet sayfası doğru mağazaya yönlendirsin diye
  /// paket adı (`p`) ve App Store kimliği (`i`) eklenir ([StoreIds]).
  String url(String base, {String? pkg, String? ios}) {
    if (base.isEmpty) return '';
    final b = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final p = pkg ?? StoreIds.androidPackage, i = ios ?? StoreIds.iosAppId;
    final q = [
      if (RegExp(r'^[A-Za-z][A-Za-z0-9_.]{1,150}$').hasMatch(p)) 'p=$p',
      if (RegExp(r'^[0-9]{5,15}$').hasMatch(i)) 'i=$i',
    ].join('&');
    final path = target == LinkTarget.friend ? '$b/f/$code' : '$b/${_seg[target]}/$gameId/$code';
    return q.isEmpty ? path : '$path?$q';
  }

  /// Yol kısmı (`/m/oyun-tavla/ABC123`): uygulama içi yönlendirme bununla gelir.
  String get path => target == LinkTarget.friend ? '/f/$code' : '/${_seg[target]}/$gameId/$code';

  /// Tam bağlantı, yol ya da yapıştırılan metin içinden bağlantıyı bulur.
  /// Kod büyük harfe çevrilir; oyun kimliği küçük harf, rakam ve tire olmalı.
  static InviteLink? parse(String? raw) {
    if (raw == null) return null;
    final m = RegExp(r'(?:^|/)(m|a|w)/([a-z0-9][a-z0-9-]{0,63})/([A-Za-z0-9]{4,24})(?=[/?#\s!.,]|$)').firstMatch(raw.trim());
    if (m != null) {
      final t = m.group(1) == 'a' ? LinkTarget.async : LinkTarget.table;
      return InviteLink(t, m.group(2)!, m.group(3)!.toUpperCase());
    }
    final f = RegExp(r'(?:^|/)f/([A-Za-z0-9]{4,12})(?=[/?#\s!.,]|$)').firstMatch(raw.trim());
    if (f != null) return InviteLink(LinkTarget.friend, '', f.group(1)!.toUpperCase());
    return null;
  }

  @override
  bool operator ==(Object o) => o is InviteLink && o.target == target && o.gameId == gameId && o.code == code;
  @override
  int get hashCode => Object.hash(target, gameId, code);
  @override
  String toString() => 'InviteLink($path)';
}

/// Bağlantı alanı: `--dart-define=SOCIAL_LINK_BASE=https://ornek.web.app`
/// verilmişse o, yoksa Firebase projesinin barındırma adresi
/// (`https://<proje>.web.app`). İkisi de yoksa bağlantı paylaşımı kapalıdır
/// (yalnızca kod gösterilir).
String linkBase({String override = const String.fromEnvironment('SOCIAL_LINK_BASE'), String projectId = const String.fromEnvironment('FIREBASE_PROJECT_ID')}) {
  if (override.isNotEmpty) return override;
  if (projectId.isNotEmpty) return 'https://$projectId.web.app';
  return '';
}

/// Mağaza kimlikleri (davet sayfasının "Uygulamayı indir" düğmesi için).
/// Android paket adı merkezin kimliğinden türetilir (`flutter create --org
/// com.gamestudio100`); `--dart-define=APP_PACKAGE` ile değiştirilebilir.
/// App Store kimliği `--dart-define=IOS_APP_STORE_ID` ile verilir.
class StoreIds {
  StoreIds._();
  static String androidPackage = const String.fromEnvironment('APP_PACKAGE');
  static String iosAppId = const String.fromEnvironment('IOS_APP_STORE_ID');

  /// Merkez/uygulama kimliğinden (ör. merkez-kart-oyunlari) varsayılan paket adı.
  static void deriveFrom(String appId) {
    if (androidPackage.isNotEmpty || appId.isEmpty) return;
    androidPackage = 'com.gamestudio100.${appId.replaceAll('-', '_')}';
  }
}

/// WhatsApp paylaşım adresi (uygulama yoksa WhatsApp'ın web sayfası açılır).
Uri whatsAppUri(String text) => Uri.https('wa.me', '/', {'text': text});

// ---- Bulut kayıt -----------------------------------------------------------------------

/// Buluttaki anlık görüntünün özeti (çakışma ekranında gösterilir).
class CloudMeta {
  /// Yazma sayacı: her yüklemede bir artar.
  final int rev;

  /// Yüklendiği an (ms, cihaz saati; yalnız gösterim için).
  final int at;

  /// Yükleyen cihazın kısa adı (ör. "Android telefon", "iPad").
  final String device;

  /// Kayıtların özeti: oyun sayısı, toplam tamamlanan bölüm, toplam XP, jeton.
  final int games, levels, xp, coins;

  /// Kayıtların parmak izi: aynıysa iki taraf eşit.
  final String hash;

  const CloudMeta({
    required this.rev,
    required this.at,
    required this.device,
    this.games = 0,
    this.levels = 0,
    this.xp = 0,
    this.coins = 0,
    this.hash = '',
  });

  Map<String, Object?> toJson() =>
      {'rev': rev, 'at': at, 'device': device, 'games': games, 'levels': levels, 'xp': xp, 'coins': coins, 'hash': hash};

  static CloudMeta fromJson(Map<String, dynamic> j) => CloudMeta(
        rev: (j['rev'] as num?)?.toInt() ?? 0,
        at: (j['at'] as num?)?.toInt() ?? 0,
        device: j['device'] as String? ?? '',
        games: (j['games'] as num?)?.toInt() ?? 0,
        levels: (j['levels'] as num?)?.toInt() ?? 0,
        xp: (j['xp'] as num?)?.toInt() ?? 0,
        coins: (j['coins'] as num?)?.toInt() ?? 0,
        hash: j['hash'] as String? ?? '',
      );

  CloudMeta withRev(int r, int atMs) =>
      CloudMeta(rev: r, at: atMs, device: device, games: games, levels: levels, xp: xp, coins: coins, hash: hash);

  /// Kabaca ilerleme ölçüsü: hangi tarafın "daha ileride" olduğunu önermek için.
  int get progress => levels * 100 + xp;
}

/// Kayıtlardan (oyun kimliği → SaveData JSON) özet çıkarır. Bozuk ya da
/// tanınmayan kayıtlar yalnız oyun sayısına girer.
CloudMeta summarize(Map<String, String> blobs, {required String device, int rev = 0, int at = 0}) {
  var levels = 0, xp = 0, coins = 0;
  final keys = blobs.keys.toList()..sort();
  for (final k in keys) {
    if (k.startsWith('_')) continue;
    try {
      final j = jsonDecode(blobs[k]!);
      if (j is! Map) continue;
      levels += (j['completedLevels'] as num?)?.toInt() ?? 0;
      xp += (j['totalXp'] as num?)?.toInt() ?? 0;
      coins += (j['coins'] as num?)?.toInt() ?? 0;
    } catch (_) {}
  }
  return CloudMeta(rev: rev, at: at, device: device, games: blobs.keys.where((k) => !k.startsWith('_')).length, levels: levels, xp: xp, coins: coins, hash: blobHash(blobs));
}

/// Kayıtların sıra bağımsız parmak izi (FNV-1a 64, onaltılık). Şifreleme
/// amaçlı değildir; yalnızca "değişti mi" sorusu için.
String blobHash(Map<String, String> blobs) {
  // 64 bit çarpım iki 32 bitlik yarıyla yapılır: web'de (JavaScript sayıları)
  // de aynı sonucu verir.
  const m = 4294967296;
  var hi = 0xcbf29ce4, lo = 0x84222325;
  final keys = blobs.keys.toList()..sort();
  for (final k in keys) {
    for (final c in utf8.encode('$k\u0000${blobs[k]}\u0001')) {
      final low = lo % 256;
      lo = lo - low + (low ^ c);
      final t = lo * 0x1b3;
      final carry = t ~/ m;
      hi = (hi * 0x1b3 + lo * 0x100 + carry) % m;
      lo = t - carry * m;
    }
  }
  return hi.toRadixString(16).padLeft(8, '0') + lo.toRadixString(16).padLeft(8, '0');
}

/// Eşitleme kararı.
enum CloudDecision {
  /// İki taraf aynı; bir şey yapma.
  upToDate,

  /// Bulutta kayıt yok ya da yalnız bu cihaz değişti: yükle.
  upload,

  /// Yalnız bulut değişti (başka cihazda oynandı): indir.
  download,

  /// İki taraf da son eşitlemeden beri değişti: kullanıcıya sor.
  conflict,
}

/// [local]: bu cihazdaki kayıtların özeti; [cloud]: buluttaki (yoksa null);
/// [lastRev]/[lastHash]: bu cihazın son eşitlediği bulut sürümü ve o anki
/// yerel parmak izi (hiç eşitlenmediyse 0 ve boş).
CloudDecision decideCloud({required CloudMeta local, required CloudMeta? cloud, required int lastRev, required String lastHash}) {
  if (cloud == null) return local.games == 0 ? CloudDecision.upToDate : CloudDecision.upload;
  if (cloud.hash.isNotEmpty && cloud.hash == local.hash) return CloudDecision.upToDate;
  final localChanged = local.hash != lastHash;
  final cloudChanged = cloud.rev != lastRev;
  if (!cloudChanged) return localChanged ? CloudDecision.upload : CloudDecision.upToDate;
  // Bu cihaz hiç eşitlenmemiş ve yerelde kayda değer ilerleme yok: buluttan al.
  if (lastHash.isEmpty && local.progress == 0) return CloudDecision.download;
  if (!localChanged) return CloudDecision.download;
  return CloudDecision.conflict;
}

/// Çakışmada önerilen taraf: ilerlemesi büyük olan (eşitse en yeni).
bool suggestCloud(CloudMeta local, CloudMeta cloud) =>
    cloud.progress != local.progress ? cloud.progress > local.progress : cloud.at > local.at;

// ---- KVKK / GDPR ---------------------------------------------------------------------

/// Kullanıcının verisi: okunur JSON (dışa aktarma dosyası). Sunucudaki
/// profil, arkadaş listesi, sıra bekletmeli maçlar ve bulut kayıtları ile bu
/// cihazdaki kayıtlar. Şikâyet edilen kişiler ve başkalarının verisi yoktur.
String buildDataExport({
  required Map<String, Object?> profile,
  required List<Map<String, Object?>> friends,
  required Map<String, String> cloudSaves,
  required Map<String, String> deviceSaves,
  List<Map<String, Object?>> asyncGames = const [],
  List<String> linked = const [],
  required int atMs,
}) {
  Object? decode(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return s;
    }
  }

  return const JsonEncoder.withIndent('  ').convert({
    'format': 'studio-data-export/1',
    'exportedAt': DateTime.fromMillisecondsSinceEpoch(atMs, isUtc: true).toIso8601String(),
    'profile': profile,
    'linkedSignIns': linked,
    'friends': friends,
    'asyncGames': asyncGames,
    'cloudSaves': {for (final e in cloudSaves.entries) e.key: decode(e.value)},
    'deviceSaves': {for (final e in deviceSaves.entries) e.key: decode(e.value)},
  });
}

// ---- Hesap bağlama --------------------------------------------------------------------

enum LinkKind { google, apple, email, huawei }

enum LinkResult {
  /// Bu (anonim) hesaba bağlandı; ilerleme aynı hesapta kalır.
  linked,

  /// Bağlı hesaba geçildi (ör. yeni cihazda eski hesap açıldı).
  switched,

  /// Bu giriş başka bir hesaba bağlı: kullanıcıya "o hesaba geç" sorulur.
  inUse,

  /// E-posta/parola yanlış ya da parola zayıf.
  badCredentials,

  /// Kullanıcı vazgeçti.
  cancelled,

  /// Bu giriş türü bu derlemede ya da Firebase projesinde açık değil.
  unavailable,

  /// Ağ ya da başka hata.
  failed,
}

/// Hangi giriş türleri derlemede açık. Google, Apple ve e-posta varsayılan
/// olarak açıktır (Firebase'de sağlayıcılar ve uygulama parmak izleri
/// tanımlı); `--dart-define=AUTH_GOOGLE=false` / `AUTH_APPLE=false` /
/// `AUTH_EMAIL=false` ile kapatılır. Platform ve mağaza süzgeci
/// [visibleLinkKinds]'tadır (bkz. ship/ek6_kullanici.md).
Set<LinkKind> enabledLinkKinds({
  bool google = const bool.fromEnvironment('AUTH_GOOGLE', defaultValue: true),
  bool apple = const bool.fromEnvironment('AUTH_APPLE', defaultValue: true),
  bool email = const bool.fromEnvironment('AUTH_EMAIL', defaultValue: true),
  bool appleDevice = false,
}) =>
    {
      if (google) LinkKind.google,
      if (apple) LinkKind.apple,
      if (email) LinkKind.email,
    };

// ---- Güvenli iletişim --------------------------------------------------------------

/// Şikâyet nedenleri (kimlik → metin anahtarı, social_texts.dart).
const reportReasons = ['abuse', 'cheat', 'name', 'spam', 'child', 'other'];

/// Sohbet balonu olmadan gönderilen emoji tepkileri (her dilde aynı).
const emojiReactions = ['👍', '👏', '😀', '😂', '😮', '😢', '🤔', '🔥', '❤️', '🙏', '🎉', '😎'];

/// Hazır ifadeler: [presetMessages] (eski 8) + yenileri. Yenilerin metni
/// social_texts.dart'ta (33 dil). Kimlikler masada da sunucuda da aynıdır.
const extraPresets = ['chat_nice_move', 'chat_lucky', 'chat_think', 'chat_one_more', 'chat_brb', 'chat_good_luck', 'chat_well_played_all', 'chat_sorry'];

/// Bir olay metni gösterilebilir mi: 't' (serbest yazı) yalnızca 16+
/// beyanlı ve çocuk modunda olmayan alıcıya, engellenen/susturulandan hiçbiri.
bool showEvent(TableEvent e, {required bool age16, required bool kids, required bool blocked, required bool muted}) {
  if (blocked) return false;
  if (muted && e.kind != 'g') return false;
  if (e.kind == 't' && (!age16 || kids)) return false;
  if (e.kind == 'e' && !emojiReactions.contains(e.value)) return false;
  if (e.kind == 'p' && !presetMessages.contains(e.value) && !extraPresets.contains(e.value)) return false;
  return true;
}

// ---- Sıra bekletmeli maç ---------------------------------------------------------

/// Sıra bekletmeli maçlar en çok bu kadar süre hamlesiz kalabilir (sonra TTL siler).
const asyncTtl = Duration(days: 30);

/// Bir oyuncu sırasını en çok bu kadar bekletebilir; sonra rakip maçı kazanmış sayılabilir.
const asyncTurnLimit = Duration(days: 7);

/// Liste satırı: sürmekte olan sıra bekletmeli maç.
class AsyncInfo {
  final String id, gameId, code;
  final List<Seat> seats;
  final int mySeat;

  /// Sıradaki koltuk (-1 bilinmiyor).
  final int turn;

  /// Son hamle anı (ms).
  final int atMs;
  final MatchStatus status;
  final int winner;
  const AsyncInfo(this.id, this.gameId, this.code, this.seats, this.mySeat, this.turn, this.atMs, this.status, [this.winner = -1]);

  bool get myTurn => status == MatchStatus.playing && turn == mySeat;

  /// Rakip(ler)in adları (kendisi ve botlar hariç).
  String get rivals => [for (var i = 0; i < seats.length; i++) if (i != mySeat && !seats[i].bot) seats[i].label].join(', ');

  /// Sırasını [asyncTurnLimit]'ten uzun bekleten rakip: maç kazanılmış sayılabilir.
  bool claimable(DateTime now) =>
      status == MatchStatus.playing && turn >= 0 && turn != mySeat && !seats[turn].bot && now.millisecondsSinceEpoch - atMs > asyncTurnLimit.inMilliseconds;
}

/// Sıradaki insan koltuğu ([from]'dan sonraki ilk bot olmayan koltuk). Motor
/// sırayı bildirmezse yaklaşık sıra budur (2 kişilik oyunlarda kesin).
int nextHumanSeat(List<Seat> seats, int from) {
  for (var k = 1; k <= seats.length; k++) {
    final i = (from + k) % seats.length;
    if (!seats[i].bot) return i;
  }
  return from;
}

/// Tek dokunuşla / sessiz giriş (Android: Credential Manager ile Google ID;
/// iOS: Google). Firebase arka ucu kurulunca atanır; anonim hesabın
/// ilerlemesi linkWithCredential ile korunur. [silent]: açılışta kullanıcıya
/// sorulmadan (ya da tek dokunuşluk hesap seçiciyle) dener.
Future<LinkResult> Function({bool silent})? socialQuickSignIn;

/// Kullanım ve Gizlilik Koşulları kabul kaydını giriş yapmış kullanıcının
/// kendi belgesi altına yazar (`users/{uid}/consents/{app}`); anonim ya da
/// çevrimdışıysa yazmaz. Firebase arka ucu kurulunca atanır.
Future<void> Function(String app, String version, int atMs)? socialRecordConsent;

/// Hesap, bulut, sıra bekletmeli maç ve izleyici için arka uç. [OnlineBackend]
/// uygulayıcıları bunu da uygular ([Online.social] ile erişilir).
abstract class SocialBackend {
  // 1. Hesap bağlama
  Set<LinkKind> get linked;
  Future<LinkResult> link(LinkKind kind, {String email = '', String password = ''});

  /// Bağlı hesapla giriş yapar (yeni cihaz ya da [LinkResult.inUse] sonrası).
  /// Bu cihazdaki anonim hesap bırakılır; yerel kayıtlar cihazda kalır.
  Future<LinkResult> signInWith(LinkKind kind, {String email = '', String password = ''});
  Future<bool> resetPassword(String email);

  // 1/6. Bulut kayıt
  Future<CloudMeta?> cloudMeta();
  Future<Map<String, String>> loadCloud();

  /// Kayıtları yazar; [expectRev] buluttaki sürüm değilse (arada başka cihaz
  /// yazdıysa) yazmaz ve false döner.
  Future<bool> saveCloud(CloudMeta meta, Map<String, String> blobs, {required int expectRev});
  Future<void> deleteCloud();

  // KVKK
  Future<Map<String, Object?>> exportMyData();

  // 2/3. Arkadaşlar ve güvenlik
  Future<void> removeFriend(String uid);
  Future<void> unblock(String uid);

  // 4. Sıra bekletmeli maç
  Future<OnlineMatch> createAsync(String gameId, int seats, int humans, {String version = ''});
  Future<List<AsyncInfo>> myAsyncGames();
  Future<void> setTurn(String matchId, int seat);

  // 5. İzleyici
  Future<OnlineMatch?> watch(String matchId);
}

/// [TableEvent.kind] 'e': emoji tepkisi (hazır, dil bağımsız).
const kEmojiEvent = 'e';

/// Yakındaki (yerel ağ) masanın bilgisi: masa sahibinin bağlantı noktası ve
/// misafirin bağlantısı koptu mu.
abstract class LanInfo {
  int get port;
  bool get lost;
}
