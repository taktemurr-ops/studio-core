/// Telefon kumanda protokolü (ağdan bağımsız, web'de de derlenir).
///
/// Telefon → televizyon, WebSocket metin iletisi (JSON):
///  * `{"k":"up"}` yön ve tek tuşlar (up, down, left, right, ok, back, menu)
///  * `{"k":"ok","a":"d"}` / `{"k":"ok","a":"u"}` tamam tuşuna basma/bırakma
///    (basılı tutma kart/taş sürükler)
///  * `"r":1` basılı tutulan yön tuşunun tekrarı (imleç hızlanır)
/// Televizyon → telefon: `{"t":"hello","n":"<ad>","k":"<anahtar>"}` (bağlantı kabul).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'tv.dart' show TvKey;

/// Televizyonun keşif yayınının UDP bağlantı noktası (Yakında oyna 47913).
const kTvRemotePort = 47914;

/// Televizyonun tercih ettiği HTTP/WebSocket bağlantı noktası (doluysa rastgele).
const kTvRemoteHttpPort = 47915;

/// Aynı anda bağlanabilecek telefon sayısı.
const kTvRemoteMaxPhones = 4;

/// Bu kadar yanlış kod denemesinden sonra kod yenilenir.
const kTvRemoteMaxTries = 5;

/// Yayın imzası (başka uygulamaların yayınları süzülür).
const kTvRemoteSig = 'gs100-tv';

const _names = <String, TvKey>{
  'up': TvKey.up,
  'down': TvKey.down,
  'left': TvKey.left,
  'right': TvKey.right,
  'ok': TvKey.ok,
  'back': TvKey.back,
  'menu': TvKey.menu,
};

/// Telefonun iletisini çözer; geçersizse null.
(TvKey, bool)? decodeRemoteKey(String msg) {
  if (msg.length > 64) return null;
  try {
    final j = jsonDecode(msg);
    if (j is! Map) return null;
    final k = _names[j['k']];
    if (k == null) return null;
    final repeat = j['r'] == 1;
    if (k == TvKey.ok) {
      final a = j['a'];
      if (a == 'd') return (TvKey.okDown, false);
      if (a == 'u') return (TvKey.okUp, false);
    }
    return (k, repeat && const {TvKey.up, TvKey.down, TvKey.left, TvKey.right}.contains(k));
  } catch (_) {
    return null;
  }
}

/// Telefonun göndereceği ileti.
String encodeRemoteKey(TvKey k, {bool repeat = false}) {
  final m = <String, Object>{};
  switch (k) {
    case TvKey.okDown:
      m['k'] = 'ok';
      m['a'] = 'd';
    case TvKey.okUp:
      m['k'] = 'ok';
      m['a'] = 'u';
    default:
      m['k'] = k.name;
      if (repeat) m['r'] = 1;
  }
  return jsonEncode(m);
}

/// 6 haneli eşleme kodu (baştaki sıfırlar korunur).
String makePairCode([math.Random? r]) => (r ?? math.Random.secure()).nextInt(1000000).toString().padLeft(6, '0');

/// QR'da gösterilecek anahtar (128 bit, onaltılık).
String makePairToken([math.Random? r]) {
  final rr = r ?? math.Random.secure();
  return List.generate(16, (_) => rr.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// Telefon kamerasıyla okutulunca tarayıcıda kumanda sayfasını açan adres.
String remoteUrl(String host, int port, String token) => 'http://$host:$port/?k=$token';

/// Sabit sürede karşılaştırma (kod/anahtar tahmininde zamanlama sızmasın).
bool sameSecret(String a, String b) {
  if (a.length != b.length) return false;
  var d = 0;
  for (var i = 0; i < a.length; i++) {
    d |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return d == 0;
}

/// Kullanıcının yazdığı kodu sadeleştirir ("123 456" → "123456"); geçersizse null.
String? normalizeCode(String s) {
  final d = s.replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^\d{6}$').hasMatch(d) ? d : null;
}

/// "192.168.1.5:47915" ya da yalnız "192.168.1.5" (varsayılan bağlantı noktası).
(String, int)? parseTvAddress(String s) {
  final m = RegExp(r'^\s*(\d{1,3}(?:\.\d{1,3}){3})(?::(\d{2,5}))?\s*$').firstMatch(s);
  if (m == null) return null;
  if (m.group(1)!.split('.').any((x) => int.parse(x) > 255)) return null;
  final p = m.group(2) == null ? kTvRemoteHttpPort : int.parse(m.group(2)!);
  if (p <= 0 || p > 65535) return null;
  return (m.group(1)!, p);
}

/// Ağda görülen televizyon.
class TvFound {
  final String host, name;
  final int port;
  final DateTime seen;
  const TvFound(this.host, this.port, this.name, this.seen);
  String get address => '$host:$port';
}

/// Bağlantı kurulamadı.
class TvRemoteError implements Exception {
  /// 'code' (yanlış kod/anahtar), 'full' (çok telefon), 'unreachable'.
  final String reason;
  const TvRemoteError(this.reason);
  @override
  String toString() => 'TvRemoteError($reason)';
}

/// Telefonun televizyona bağlantısı (TvRemoteClient; testlerde sahte).
abstract class TvRemoteLink {
  String get host;
  int get port;

  /// Televizyonun adı ve yeniden bağlanma anahtarı.
  String get name;
  String get token;
  ValueListenable<bool> get connected;
  void send(TvKey k, {bool repeat = false});
  Future<void> close();
}
