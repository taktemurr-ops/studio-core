/// Telefon kumanda (ikinci ekran): televizyon yerel ağda küçük bir HTTP +
/// WebSocket sunucusu açar; telefon aynı Wi-Fi'den bağlanır.
///
///  * Eşleme: televizyon ekranında QR (http://ip:port/?k=<128 bit anahtar>)
///    ve 6 haneli kod. QR telefon kamerasıyla okutulunca tarayıcıda kumanda
///    sayfası açılır (uygulama gerekmez). Uygulamadaki kumanda ekranı
///    televizyonu UDP yayınıyla bulur ([kTvRemotePort]) ve kodu sorar;
///    yayın engelliyse adres elle yazılır.
///  * Yanlış kod [kTvRemoteMaxTries] kez denenince kod yenilenir; en çok
///    [kTvRemoteMaxPhones] telefon bağlanır. Yalnız yön/tamam/geri/menü
///    tuşları taşınır; başka veri alınmaz, internete çıkılmaz.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'tv.dart';
import 'tv_remote_proto.dart';

class TvRemoteNet {
  static bool get supported => true;

  /// Bu cihazın yerel ağ adresleri (IPv4, döngü hariç). Özel ağ adresleri önce.
  static Future<List<String>> localAddresses() async {
    try {
      final l = await NetworkInterface.list(type: InternetAddressType.IPv4);
      final out = [
        for (final i in l)
          for (final a in i.addresses)
            if (!a.isLoopback && !a.isLinkLocal) a.address,
      ];
      int rank(String a) => a.startsWith('192.168.') ? 0 : (a.startsWith('10.') || a.startsWith('172.') ? 1 : 2);
      out.sort((a, b) => rank(a).compareTo(rank(b)));
      return out;
    } catch (_) {
      return const [];
    }
  }
}

/// Televizyon tarafı.
class TvRemoteServer {
  final HttpServer _http;
  final String name;
  final String token;
  final Map<String, String> pageTexts;
  final String lang;
  final void Function(TvKey key, bool repeat) onKey;

  /// Ekranda gösterilen kod (yanlış denemelerden sonra değişir).
  final ValueNotifier<String> code;

  /// Bağlı telefon sayısı.
  final ValueNotifier<int> phones = ValueNotifier<int>(0);

  final _sockets = <WebSocket>{};
  final math.Random _rnd;
  int _fails = 0;
  RawDatagramSocket? _udp;
  Timer? _beacon;
  bool _closed = false;

  TvRemoteServer._(this._http, this.name, this.token, String code, this.onKey, this._rnd, this.pageTexts, this.lang)
      : code = ValueNotifier<String>(code);

  int get port => _http.port;
  bool get closed => _closed;

  /// Sunucuyu açar. [port] verilmezse önce [kTvRemoteHttpPort], doluysa rastgele.
  static Future<TvRemoteServer> start({
    required String name,
    int? port,
    bool announce = true,
    int discoveryPort = kTvRemotePort,
    void Function(TvKey key, bool repeat)? onKey,
    InternetAddress? address,
    Map<String, String> pageTexts = const {},
    String lang = 'en',
    math.Random? random,
  }) async {
    final bindTo = address ?? InternetAddress.anyIPv4;
    HttpServer http;
    try {
      http = await HttpServer.bind(bindTo, port ?? kTvRemoteHttpPort);
    } on SocketException {
      if (port != null && port != 0) rethrow;
      http = await HttpServer.bind(bindTo, 0);
    }
    http.idleTimeout = const Duration(seconds: 20);
    final r = random ?? math.Random.secure();
    final srv = TvRemoteServer._(http, name, makePairToken(r), makePairCode(r),
        onKey ?? ((k, rep) => TvRemoteBus.dispatch(k, repeat: rep)), r, pageTexts, lang);
    http.listen(srv._handle, onError: (Object _) {});
    if (announce) await srv._announce(discoveryPort);
    return srv;
  }

  Future<void> _announce(int discoveryPort) async {
    try {
      _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _udp!.broadcastEnabled = true;
    } catch (_) {
      return;
    }
    // Yayında kod/anahtar yoktur: yalnız ad ve bağlantı noktası.
    final data = utf8.encode(jsonEncode({'s': kTvRemoteSig, 'n': name, 'p': port}));
    void send() {
      try {
        _udp?.send(data, InternetAddress('255.255.255.255'), discoveryPort);
      } catch (_) {}
    }

    send();
    _beacon = Timer.periodic(const Duration(seconds: 1), (_) => send());
  }

  bool _codeOk(String c) {
    final ok = sameSecret(c, code.value);
    if (ok) {
      _fails = 0;
      return true;
    }
    if (++_fails >= kTvRemoteMaxTries) {
      _fails = 0;
      code.value = makePairCode(_rnd);
    }
    return false;
  }

  Future<void> _handle(HttpRequest r) async {
    final res = r.response;
    try {
      res.headers.set('Cache-Control', 'no-store');
      res.headers.set('X-Content-Type-Options', 'nosniff');
      if (r.method != 'GET') {
        res.statusCode = HttpStatus.methodNotAllowed;
      } else if (r.uri.path == '/ws') {
        final k = r.uri.queryParameters['k'];
        final c = r.uri.queryParameters['c'];
        final ok = (k != null && sameSecret(k, token)) || (c != null && _codeOk(c));
        if (!ok) {
          // Kaba kuvvet denemesini yavaşlat.
          await Future<void>.delayed(const Duration(milliseconds: 300));
          res.statusCode = HttpStatus.forbidden;
        } else if (_sockets.length >= kTvRemoteMaxPhones) {
          res.statusCode = HttpStatus.serviceUnavailable;
        } else if (!WebSocketTransformer.isUpgradeRequest(r)) {
          res.statusCode = HttpStatus.badRequest;
        } else {
          _accept(await WebSocketTransformer.upgrade(r));
          return;
        }
      } else if (r.uri.path == '/' || r.uri.path == '/index.html') {
        res.headers.contentType = ContentType.html;
        res.headers.set('Content-Security-Policy', "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src ws: wss:");
        res.headers.set('Referrer-Policy', 'no-referrer');
        res.write(remotePage(name, lang, pageTexts));
      } else {
        res.statusCode = HttpStatus.notFound;
      }
      await res.close();
    } catch (_) {
      try {
        await res.close();
      } catch (_) {}
    }
  }

  void _accept(WebSocket ws) {
    if (_closed) {
      unawaited(ws.close());
      return;
    }
    ws.pingInterval = const Duration(seconds: 5);
    _sockets.add(ws);
    phones.value = _sockets.length;
    ws.add(jsonEncode({'t': 'hello', 'n': name, 'k': token}));
    // Saniyede en çok 40 ileti (takılan bir istemci arayüzü boğmasın).
    var windowStart = DateTime.now();
    var count = 0;
    void gone() {
      if (_sockets.remove(ws)) phones.value = _sockets.length;
    }

    ws.listen((m) {
      if (m is! String || _closed) return;
      final now = DateTime.now();
      if (now.difference(windowStart).inMilliseconds > 1000) {
        windowStart = now;
        count = 0;
      }
      if (++count > 40) return;
      final k = decodeRemoteKey(m);
      if (k != null) onKey(k.$1, k.$2);
    }, onDone: gone, onError: (Object _) => gone(), cancelOnError: true);
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _beacon?.cancel();
    _udp?.close();
    for (final s in _sockets.toList()) {
      try {
        await s.close();
      } catch (_) {}
    }
    _sockets.clear();
    phones.value = 0;
    await _http.close(force: true);
  }
}

/// Telefon tarafı.
class TvRemoteClient implements TvRemoteLink {
  final WebSocket _ws;
  @override
  final String host;
  @override
  final int port;

  /// Televizyonun adı ve yeniden bağlanma anahtarı (hello iletisi).
  @override
  String name = '';
  @override
  String token = '';
  @override
  final ValueNotifier<bool> connected = ValueNotifier<bool>(true);

  TvRemoteClient._(this._ws, this.host, this.port);

  /// Kodla ya da anahtarla bağlanır. Yanlış kod: [TvRemoteError] ('code').
  static Future<TvRemoteClient> connect(String host, int port,
      {String? code, String? token, Duration timeout = const Duration(seconds: 5)}) async {
    final q = token != null ? 'k=${Uri.encodeQueryComponent(token)}' : 'c=${Uri.encodeQueryComponent(code ?? '')}';
    final uri = Uri.parse('http://$host:$port/ws?$q');
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.getUrl(uri).timeout(timeout);
      final key = base64.encode(List<int>.generate(16, (_) => math.Random.secure().nextInt(256)));
      req.headers
        ..set(HttpHeaders.connectionHeader, 'Upgrade')
        ..set(HttpHeaders.upgradeHeader, 'websocket')
        ..set('Sec-WebSocket-Key', key)
        ..set('Sec-WebSocket-Version', '13');
      final res = await req.close().timeout(timeout);
      if (res.statusCode == HttpStatus.forbidden) throw const TvRemoteError('code');
      if (res.statusCode == HttpStatus.serviceUnavailable) throw const TvRemoteError('full');
      if (res.statusCode != HttpStatus.switchingProtocols) throw const TvRemoteError('unreachable');
      final sock = await res.detachSocket();
      final ws = WebSocket.fromUpgradedSocket(sock, serverSide: false, compression: CompressionOptions.compressionOff);
      final c = TvRemoteClient._(ws, host, port);
      final hello = Completer<Map<String, dynamic>>();
      ws.listen((m) {
        if (hello.isCompleted || m is! String) return;
        try {
          hello.complete(jsonDecode(m) as Map<String, dynamic>);
        } catch (_) {
          hello.completeError(const TvRemoteError('unreachable'));
        }
      }, onDone: () {
        c.connected.value = false;
        if (!hello.isCompleted) hello.completeError(const TvRemoteError('unreachable'));
      }, onError: (Object _) {
        c.connected.value = false;
      }, cancelOnError: true);
      final h = await hello.future.timeout(timeout);
      if (h['t'] != 'hello') {
        await c.close();
        throw const TvRemoteError('unreachable');
      }
      c.name = '${h['n'] ?? ''}';
      c.token = '${h['k'] ?? ''}';
      return c;
    } on TvRemoteError {
      rethrow;
    } catch (_) {
      throw const TvRemoteError('unreachable');
    } finally {
      client.close();
    }
  }

  /// Tuş gönderir (bağlantı koptuysa sessizce yok sayılır).
  @override
  void send(TvKey k, {bool repeat = false}) {
    if (!connected.value) return;
    try {
      _ws.add(encodeRemoteKey(k, repeat: repeat));
    } catch (_) {
      connected.value = false;
    }
  }

  @override
  Future<void> close() async {
    connected.value = false;
    try {
      await _ws.close();
    } catch (_) {}
  }

  /// Ağdaki televizyonları dinler. Akış kapatılınca soket kapanır.
  static Stream<List<TvFound>> discover({int port = kTvRemotePort}) {
    late StreamController<List<TvFound>> ctl;
    RawDatagramSocket? sock;
    Timer? prune;
    final found = <String, TvFound>{};
    void emit() => ctl.add(found.values.toList()..sort((a, b) => a.name.compareTo(b.name)));
    ctl = StreamController<List<TvFound>>(onListen: () async {
      try {
        sock = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port,
            reuseAddress: true, reusePort: !Platform.isWindows && !Platform.isAndroid);
      } catch (_) {
        try {
          sock = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port, reuseAddress: true);
        } catch (_) {
          ctl.add(const []);
          return;
        }
      }
      sock!.broadcastEnabled = true;
      sock!.listen((ev) {
        if (ev != RawSocketEvent.read) return;
        final dg = sock!.receive();
        if (dg == null) return;
        try {
          final j = jsonDecode(utf8.decode(dg.data)) as Map<String, dynamic>;
          if (j['s'] != kTvRemoteSig) return;
          final t = TvFound(dg.address.address, (j['p'] as num).toInt(), '${j['n']}', DateTime.now());
          found[t.address] = t;
          emit();
        } catch (_) {}
      });
      prune = Timer.periodic(const Duration(seconds: 2), (_) {
        final before = found.length;
        found.removeWhere((_, t) => DateTime.now().difference(t.seen).inSeconds > 5);
        if (found.length != before) emit();
      });
      emit();
    }, onCancel: () {
      prune?.cancel();
      sock?.close();
    });
    return ctl.stream;
  }
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

/// Tarayıcı kumanda sayfası (QR ile açılır). Kendi içinde, dış kaynak yok.
String remotePage(String name, String lang, Map<String, String> t) {
  String tx(String k, String def) => _esc(t[k] ?? def);
  const rtl = {'ar', 'fa', 'he', 'ur'};
  final dir = rtl.contains(lang) ? 'rtl' : 'ltr';
  return '''<!DOCTYPE html>
<html lang="${_esc(lang)}" dir="$dir"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<title>${_esc(name)}</title>
<style>
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent;user-select:none;-webkit-user-select:none}
body{margin:0;min-height:100vh;background:#14161c;color:#f2f2f2;font:16px system-ui,sans-serif;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:22px;padding:20px;touch-action:manipulation}
h1{font-size:18px;font-weight:700;margin:0;opacity:.85}
#st{font-size:14px;opacity:.7;min-height:1.2em;text-align:center}
.pad{position:relative;width:min(78vw,320px);height:min(78vw,320px);border-radius:50%;background:#262a33;box-shadow:inset 0 0 0 2px #3a3f4b}
.pad button{position:absolute;border:0;background:transparent;color:#f2f2f2;font-size:34px;width:34%;height:34%}
.pad button:active{background:#ffffff22;border-radius:18px}
#up{left:33%;top:0}#down{left:33%;bottom:0}#left{left:0;top:33%}#right{right:0;top:33%}
#ok{left:30%;top:30%;width:40%;height:40%;border-radius:50%!important;background:#ff9f1c!important;color:#14161c;font-size:22px;font-weight:800}
.row{display:flex;gap:18px}
.row button{border:0;border-radius:16px;background:#262a33;color:#f2f2f2;font-size:16px;padding:14px 22px;min-width:120px;min-height:52px}
#pair{display:none;flex-direction:column;align-items:center;gap:12px}
#pair input{font-size:30px;letter-spacing:8px;width:220px;text-align:center;border-radius:12px;border:2px solid #3a3f4b;background:#0e1014;color:#fff;padding:10px;direction:ltr}
#pair button{border:0;border-radius:12px;background:#ff9f1c;color:#14161c;font-weight:800;font-size:18px;padding:12px 28px}
#remote{display:none;flex-direction:column;align-items:center;gap:22px}
</style></head><body>
<h1>${_esc(name)}</h1>
<div id="pair"><label for="code">${tx('code', 'Enter the code shown on the TV')}</label>
<input id="code" inputmode="numeric" maxlength="6" autocomplete="one-time-code" placeholder="000000">
<button id="go">${tx('connect', 'Connect')}</button></div>
<div id="remote"><div class="pad" dir="ltr">
<button id="up" aria-label="up">&#9650;</button><button id="left" aria-label="left">&#9664;</button>
<button id="ok" aria-label="OK">OK</button>
<button id="right" aria-label="right">&#9654;</button><button id="down" aria-label="down">&#9660;</button></div>
<div class="row"><button id="back">&#8617; ${tx('back', 'Back')}</button><button id="menu">&#10021; ${tx('cursor', 'Cursor')}</button></div>
<div style="font-size:13px;opacity:.65;text-align:center;max-width:320px">${tx('hold', 'Hold OK to pick up, press again to drop.')}</div></div>
<div id="st"></div>
<script>
(function(){
var q=new URLSearchParams(location.search),key=q.get('k'),ws=null,ok=false,rep=null;
function el(i){return document.getElementById(i)}
function show(p){el('pair').style.display=p?'flex':'none';el('remote').style.display=p?'none':'flex'}
function send(o){if(ws&&ws.readyState===1)ws.send(JSON.stringify(o));if(navigator.vibrate)navigator.vibrate(8)}
function conn(p){
 ws=new WebSocket('ws://'+location.host+'/ws?'+p);
 ws.onmessage=function(e){try{var m=JSON.parse(e.data);if(m.t==='hello'){ok=true;key=m.k;show(false);el('st').textContent=''}}catch(_){}};
 ws.onclose=function(){if(ok){el('st').textContent='\\u2026';setTimeout(function(){conn('k='+encodeURIComponent(key))},1500)}else{show(true);el('st').textContent=${jsonEncode(t['wrong'] ?? 'Wrong code. Check the TV and try again.').replaceAll('<', r'\u003c')}}};
}
['up','down','left','right'].forEach(function(d){var b=el(d);
 b.addEventListener('pointerdown',function(e){e.preventDefault();send({k:d});clearInterval(rep);rep=setInterval(function(){send({k:d,r:1})},140)});
 ['pointerup','pointercancel','pointerleave'].forEach(function(t){b.addEventListener(t,function(){clearInterval(rep)})});
});
el('ok').addEventListener('pointerdown',function(e){e.preventDefault();send({k:'ok',a:'d'})});
el('ok').addEventListener('pointerup',function(){send({k:'ok',a:'u'})});
el('back').addEventListener('click',function(){send({k:'back'})});
el('menu').addEventListener('click',function(){send({k:'menu'})});
el('go').addEventListener('click',function(){var c=el('code').value.replace(/\\D/g,'');if(c.length===6){el('st').textContent='';conn('c='+c)}});
if(key){conn('k='+encodeURIComponent(key))}else{show(true)}
})();
</script></body></html>''';
}
