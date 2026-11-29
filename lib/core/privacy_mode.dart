/// "Yalnız bu cihazda" gizlilik modu ve uçtan uca şifreli yedek.
///
/// * [PrivacyMode.deviceOnly] açıkken çevrimiçi katman (Online.available),
///   bulut yedek/taşıma, aile paylaşımı, ölçüm ve çökme raporu kapalıdır.
/// * [sealBackup]/[openBackup]: yedek bu cihazda parolayla şifrelenir
///   (PBKDF2-HMAC-SHA256 + AES-256-GCM); sunucu yalnız şifreli metni görür.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'privacy_texts.dart';
import 'strings.dart';

String pvTx(String key, String lang) => Strings.pick(kPrivacyTx[key] ?? [key], lang);

class PrivacyMode {
  PrivacyMode._();
  static const _key = 'privacy.device_only';
  static bool _deviceOnly = false;
  static bool _loaded = false;

  static bool get deviceOnly => _deviceOnly;

  /// Açılışta bir kez okunur (CloudTelemetry.init ve Online bunu çağırır).
  static Future<bool> load() async {
    if (_loaded) return _deviceOnly;
    try {
      final p = await SharedPreferences.getInstance();
      _deviceOnly = p.getBool(_key) ?? false;
    } catch (_) {}
    _loaded = true;
    return _deviceOnly;
  }

  static Future<void> setDeviceOnly(bool on) async {
    _deviceOnly = on;
    _loaded = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_key, on);
  }

  static void debugSet(bool on) {
    _deviceOnly = on;
    _loaded = true;
  }
}

/// Şifreli yedek biçimi: "SB1." + base64url(tuz[16] | nonce[12] | şifreli | etiket[16]).
const kSealPrefix = 'SB1.';
const kSealIterations = 150000;

bool isSealed(String s) => s.startsWith(kSealPrefix);

Future<SecretKey> _derive(String pass, List<int> salt, int iterations) =>
    Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256)
        .deriveKeyFromPassword(password: pass, nonce: salt);

List<int> _random(int n) {
  final r = math.Random.secure();
  return [for (var i = 0; i < n; i++) r.nextInt(256)];
}

/// Kayıtları (anahtar → metin) parolayla şifreler.
Future<String> sealBackup(Map<String, String> blobs, String pass, {int iterations = kSealIterations}) async {
  final salt = _random(16);
  final key = await _derive(pass, salt, iterations);
  final box = await AesGcm.with256bits().encrypt(utf8.encode(jsonEncode(blobs)), secretKey: key, nonce: _random(12));
  final out = BytesBuilder()
    ..add(salt)
    ..add(box.nonce)
    ..add(box.cipherText)
    ..add(box.mac.bytes);
  return '$kSealPrefix${base64Url.encode(out.toBytes())}';
}

/// Şifreyi çözer; parola yanlış ya da veri bozuksa null.
Future<Map<String, String>?> openBackup(String sealed, String pass, {int iterations = kSealIterations}) async {
  if (!isSealed(sealed)) return null;
  try {
    final b = base64Url.decode(sealed.substring(kSealPrefix.length));
    if (b.length < 16 + 12 + 16) return null;
    final salt = b.sublist(0, 16), nonce = b.sublist(16, 28);
    final cipher = b.sublist(28, b.length - 16), mac = b.sublist(b.length - 16);
    final key = await _derive(pass, salt, iterations);
    final clear = await AesGcm.with256bits().decrypt(SecretBox(cipher, nonce: nonce, mac: Mac(mac)), secretKey: key);
    final j = jsonDecode(utf8.decode(clear)) as Map<String, dynamic>;
    return {for (final e in j.entries) e.key: e.value as String};
  } catch (_) {
    return null;
  }
}
