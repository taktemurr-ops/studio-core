/// Yakında (aynı Wi-Fi / erişim noktası) internetsiz çok oyunculu: biri masayı
/// açar (bu cihaz sunucu olur), diğerleri aynı ağda masayı bulup oturur.
///
///  * Keşif: masa sahibi saniyede bir UDP yayını yapar (bağlantı noktası
///    [kNearbyPort]); yayın engelliyse masanın adresi (IP:port) ve QR kodu
///    ekranda yazar, elle girilir.
///  * Oyun: TCP üstünde satır başına bir JSON ileti. Masa sahibi hamle
///    günlüğünün tek yetkilisidir (sıra numarası; aynı numaraya ikinci hamle
///    reddedilir), botları ve bağlantısı kopan koltukları o oynatır. Kopan
///    oyuncu aynı kimlikle dönünce koltuğunu geri alır.
///  * [OnlineMatch] uygulanır: motorların çevrimiçi kodu (MatchLink) aynen çalışır.
///
/// Bluetooth/Nearby Connections ya da Multipeer gerekmez; Android'de telefonun
/// erişim noktası (hotspot) açıkken de çalışır.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'online.dart';
import 'social.dart';

/// Keşif yayınlarının UDP bağlantı noktası.
const kNearbyPort = 47913;

/// Yayın imzası (başka uygulamaların yayınları süzülür).
const _sig = 'gs100-masa';

/// Ağda görülen masa.
class NearbyTable {
  final String host, gameId, version, name, code;
  final int port, taken, size, avatar;
  final DateTime seen;
  const NearbyTable(this.host, this.port, this.gameId, this.version, this.name, this.code, this.taken, this.size, this.avatar, this.seen);
  String get address => '$host:$port';
}

/// Masanın adresini (IP:port) ayrıştırır ("192.168.1.5:40123").
(String, int)? parseAddress(String s) {
  final m = RegExp(r'^\s*(\d{1,3}(?:\.\d{1,3}){3}):(\d{2,5})\s*$').firstMatch(s);
  if (m == null) return null;
  final p = int.parse(m.group(2)!);
  if (p <= 0 || p > 65535) return null;
  return (m.group(1)!, p);
}

class NearbyLan {
  static bool get supported => true;

  /// Bu cihazın yerel ağ adresleri (IPv4, döngü hariç): masa ekranında gösterilir.
  static Future<List<String>> localAddresses() async {
    try {
      final l = await NetworkInterface.list(type: InternetAddressType.IPv4);
      return [
        for (final i in l)
          for (final a in i.addresses)
            if (!a.isLoopback) a.address,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Ağdaki masaları dinler ([gameId] ve [version] uyanlar). Akış kapatılınca soket kapanır.
  static Stream<List<NearbyTable>> discover(String gameId, String version, {int port = kNearbyPort}) {
    late StreamController<List<NearbyTable>> ctl;
    RawDatagramSocket? sock;
    Timer? prune;
    final found = <String, NearbyTable>{};
    void emit() => ctl.add(found.values.toList()..sort((a, b) => a.name.compareTo(b.name)));
    ctl = StreamController<List<NearbyTable>>(onListen: () async {
      try {
        sock = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port, reuseAddress: true, reusePort: !Platform.isWindows && !Platform.isAndroid);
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
          if (j['s'] != _sig || j['g'] != gameId || j['v'] != version) return;
          final t = NearbyTable(dg.address.address, (j['p'] as num).toInt(), gameId, version, '${j['n']}', '${j['c']}',
              (j['k'] as num).toInt(), (j['z'] as num).toInt(), (j['a'] as num?)?.toInt() ?? 0, DateTime.now());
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

  /// Masa aç: bu cihaz sunucu olur. [announce] false ise keşif yayını yapılmaz (testler).
  static Future<OnlineMatch> host({
    required String gameId,
    required String version,
    required int seats,
    required Seat me,
    bool announce = true,
    int discoveryPort = kNearbyPort,
  }) async {
    final srv = await LanServer.start(gameId, version, seats, me, announce: announce, discoveryPort: discoveryPort);
    return srv.local;
  }

  /// Ağdaki masaya otur. Masa dolu, sürümü farklı ya da ulaşılamıyorsa null.
  static Future<OnlineMatch?> join(String host, int port, Seat me, String version, {Duration timeout = const Duration(seconds: 6)}) async {
    try {
      final s = await Socket.connect(host, port, timeout: timeout);
      s.setOption(SocketOption.tcpNoDelay, true);
      unawaited(s.done.catchError((Object _) {}));
      var open = true;
      final m = LanMatch._(me.uid, (j) {
        if (!open) return;
        try {
          s.write('${jsonEncode(j)}\n');
        } catch (_) {
          open = false;
        }
      }, () {
        open = false;
        s.destroy();
      });
      s.cast<List<int>>().transform(utf8.decoder).transform(const LineSplitter()).listen(
            (line) => m._recv(jsonDecode(line) as Map<String, dynamic>),
            onDone: () {
              open = false;
              m._lost();
            },
            onError: (Object _) {
              open = false;
              m._lost();
            },
            cancelOnError: true,
          );
      m._out({'t': 'hello', 'seat': me.toJson(), 'v': version});
      final ok = await m._ready.future.timeout(timeout, onTimeout: () => 'timeout');
      if (ok == 'version') throw OnlineVersionMismatch('?', version);
      if (ok != 'ok') {
        s.destroy();
        return null;
      }
      return m;
    } on OnlineVersionMismatch {
      rethrow;
    } catch (_) {
      return null;
    }
  }
}

/// Masa sahibinin sunucusu. Bütün durumun tek yetkilisi.
class LanServer {
  final String gameId, version, code;
  final int size, seed;
  final ServerSocket _sock;
  final List<Seat> seats = [];
  final moves = <(int, String, String)>[]; // koltuk, hamle, gönderen uid
  final events = <TableEvent>[];
  MatchStatus status = MatchStatus.waiting;
  int winner = -2;
  final _conns = <String, void Function(Map<String, Object?>)>{};
  final _sockets = <Socket>[];
  RawDatagramSocket? _udp;
  Timer? _beacon;
  late final LanMatch local;
  final int discoveryPort;

  LanServer._(this.gameId, this.version, this.size, this.seed, this.code, this._sock, this.discoveryPort);

  int get port => _sock.port;

  static Future<LanServer> start(String gameId, String version, int size, Seat me,
      {bool announce = true, int discoveryPort = kNearbyPort}) async {
    final r = math.Random.secure();
    final sock = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
    final srv = LanServer._(gameId, version, size, r.nextInt(1 << 30), makeCode(r), sock, discoveryPort);
    srv.seats.add(me);
    srv.local = LanMatch._(me.uid, (j) => srv._handle(me.uid, j, null), srv.close, server: srv);
    srv._conns[me.uid] = srv.local._recv;
    srv.local._recv(srv._stateMsg());
    sock.listen(srv._accept, onError: (Object _) {});
    if (announce) await srv._announce();
    return srv;
  }

  Future<void> _announce() async {
    try {
      _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _udp!.broadcastEnabled = true;
    } catch (_) {
      return;
    }
    void send() {
      if (status != MatchStatus.waiting) return;
      final h = seats.first;
      final data = utf8.encode(jsonEncode({'s': _sig, 'g': gameId, 'v': version, 'n': h.name, 'a': h.avatar, 'p': port, 'c': code, 'k': seats.length, 'z': size}));
      try {
        _udp?.send(data, InternetAddress('255.255.255.255'), discoveryPort);
      } catch (_) {}
    }

    send();
    _beacon = Timer.periodic(const Duration(seconds: 1), (_) => send());
  }

  void _accept(Socket s) {
    if (_closed) {
      s.destroy();
      return;
    }
    _sockets.add(s);
    s.setOption(SocketOption.tcpNoDelay, true);
    // Karşı taraf kapandıysa yazma hatası (kırık bağlantı) burada yutulur.
    unawaited(s.done.catchError((Object _) {}));
    var open = true;
    String? uid;
    void out(Map<String, Object?> j) {
      if (!open || _closed) return;
      try {
        s.write('${jsonEncode(j)}\n');
      } catch (_) {
        open = false;
      }
    }

    s.cast<List<int>>().transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
      Map<String, dynamic> j;
      try {
        j = jsonDecode(line) as Map<String, dynamic>;
      } catch (_) {
        return;
      }
      if (uid == null) {
        if (j['t'] != 'hello') return;
        if (j['v'] != version) {
          out({'t': 'nope', 'why': 'version'});
          return;
        }
        final seat = Seat.fromJson(Map<String, dynamic>.from(j['seat'] as Map));
        if (seat.uid.isEmpty || seat.uid.length > 64) return;
        final at = seats.indexWhere((x) => x.uid == seat.uid);
        if (at < 0 && (status != MatchStatus.waiting || seats.length >= size)) {
          out({'t': 'nope', 'why': 'full'});
          return;
        }
        uid = seat.uid;
        if (at < 0) {
          seats.add(Seat(seat.uid, seat.name.length > 16 ? seat.name.substring(0, 16) : seat.name, seat.avatar));
          if (seats.length == size) status = MatchStatus.playing;
        }
        _conns[uid!] = out;
        _broadcast(_stateMsg());
        return;
      }
      _handle(uid!, j, out);
    }, onDone: () {
      open = false;
      if (_closed) return;
      if (uid != null && _conns[uid] == out) {
        _conns.remove(uid);
        _broadcast(_stateMsg());
      }
    }, onError: (Object _) {}, cancelOnError: true);
  }

  /// Bağlı olmayan insan koltukları (masa sahibi bunlar yerine bot oynatır).
  Set<int> get dropped => {
        for (var i = 0; i < seats.length; i++)
          if (!seats[i].bot && !_conns.containsKey(seats[i].uid)) i,
      };

  Map<String, Object?> _stateMsg() => {
        't': 'state',
        'g': gameId,
        'v': version,
        'code': code,
        'size': size,
        'seed': seed,
        'status': status.name,
        'winner': winner,
        'seats': [for (final s in seats) s.toJson()],
        'dropped': dropped.toList(),
        'moves': [for (final m in moves) [m.$1, m.$2, m.$3]],
      };

  void _broadcast(Map<String, Object?> j) {
    for (final o in _conns.values.toList()) {
      o(j);
    }
  }

  bool _seatOk(String uid, int seat) {
    if (seat < 0 || seat >= seats.length) return false;
    final s = seats[seat];
    if (s.uid == uid) return true;
    // Yalnız masa sahibi botlar ve kopanlar adına oynar.
    return uid == seats.first.uid && (s.bot || dropped.contains(seat));
  }

  void _handle(String uid, Map<String, dynamic> j, void Function(Map<String, Object?>)? out) {
    final reply = out ?? _conns[uid];
    switch (j['t']) {
      case 'move':
        final n = (j['n'] as num?)?.toInt() ?? -1;
        final seat = (j['seat'] as num?)?.toInt() ?? -1;
        final mv = '${j['m']}';
        if (status != MatchStatus.playing || n != moves.length || !_seatOk(uid, seat) || mv.length > 4000) {
          reply?.call({'t': 'reject', 'n': n, 'why': n != moves.length ? 'exists' : 'seat'});
          return;
        }
        moves.add((seat, mv, uid));
        _broadcast({'t': 'move', 'n': n, 'seat': seat, 'm': mv, 'by': uid});
      case 'ev':
        final seat = (j['seat'] as num?)?.toInt() ?? -1;
        if (seat < 0 || seat >= seats.length || seats[seat].uid != uid) return;
        final kind = '${j['k']}';
        if (!['p', 'e', 'g'].contains(kind)) return; // yakında serbest yazı yok
        _broadcast({'t': 'ev', 'seat': seat, 'k': kind, 'val': '${j['val']}', 'to': (j['to'] as num?)?.toInt() ?? -1});
      case 'bots':
        if (uid != seats.first.uid || status != MatchStatus.waiting) return;
        while (seats.length < size) {
          seats.add(const Seat('', ''));
        }
        status = MatchStatus.playing;
        _broadcast(_stateMsg());
      case 'finish':
        if (status != MatchStatus.playing) return;
        status = MatchStatus.done;
        winner = (j['w'] as num?)?.toInt() ?? -1;
        _broadcast(_stateMsg());
      case 'leave':
        if (status == MatchStatus.waiting) {
          final i = seats.indexWhere((s) => s.uid == uid);
          if (i > 0) seats.removeAt(i);
        }
        _conns.remove(uid);
        _broadcast(_stateMsg());
    }
  }

  bool _closed = false;

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _beacon?.cancel();
    _udp?.close();
    for (final s in _sockets) {
      s.destroy();
    }
    await _sock.close();
  }
}

/// Bir cihazın masası (masa sahibi de kendi sunucusuna bununla bağlıdır).
class LanMatch implements OnlineMatch, LanInfo {
  final String _uid;
  final void Function(Map<String, Object?>) _out;
  final void Function() _close;
  final LanServer? server;
  final _ready = Completer<String>();
  Map<String, dynamic> _s = const {};
  final _changes = StreamController<void>.broadcast();
  final _moves = BufferedBroadcast<(int, String)>();
  final _events = BufferedBroadcast<TableEvent>();
  final _rejections = StreamController<MoveRejected>.broadcast();
  int _known = 0;
  int _ply = 0;
  bool _gone = false;
  @override
  final List<(int, String)> history = [];

  LanMatch._(this._uid, this._out, this._close, {this.server});

  /// Masa sahibiyle bağlantı koptu mu (misafir tarafı).
  @override
  bool get lost => _gone;

  @override
  int get port => server?.port ?? 0;

  void _recv(Map<String, dynamic> j) {
    switch (j['t']) {
      case 'state':
        final first = _s.isEmpty;
        _s = j;
        final ms = (j['moves'] as List? ?? const []);
        if (first) {
          // Geri dönüşte o ana kadarki hamleler yeniden oynanır.
          for (final m in ms) {
            history.add(((m[0] as num).toInt(), '${m[1]}'));
          }
          _known = ms.length;
          _ply = ms.length;
        }
        if (!_ready.isCompleted) _ready.complete('ok');
        _changes.add(null);
      case 'move':
        final n = (j['n'] as num).toInt();
        if (n < _known) return;
        _known = n + 1;
        if (_ply < _known) _ply = _known;
        if (j['by'] != _uid) _moves.add(((j['seat'] as num).toInt(), '${j['m']}'));
      case 'reject':
        _ply = _known;
        _rejections.add(MoveRejected((j['n'] as num?)?.toInt() ?? -1, '${j['why']}'));
      case 'ev':
        _events.add(TableEvent((j['seat'] as num).toInt(), '${j['k']}', '${j['val']}', (j['to'] as num?)?.toInt() ?? -1));
      case 'nope':
        if (!_ready.isCompleted) _ready.complete('${j['why']}');
    }
  }

  void _lost() {
    if (_gone) return;
    _gone = true;
    if (!_ready.isCompleted) _ready.complete('lost');
    _changes.add(null);
  }

  @override
  String get id => 'lan-$code';
  @override
  String get gameId => _s['g'] as String? ?? '';
  @override
  String get code => _s['code'] as String? ?? '';
  @override
  int get size => (_s['size'] as num?)?.toInt() ?? 2;
  @override
  String get version => _s['v'] as String? ?? '';
  @override
  String get next => '';
  @override
  Future<String> offerRematch(String matchId) async => '';
  @override
  Stream<MoveRejected> get rejections => _rejections.stream;
  @override
  bool get private => true;
  @override
  int get seed => (_s['seed'] as num?)?.toInt() ?? 0;
  @override
  List<Seat> get seats => [for (final x in (_s['seats'] as List? ?? const [])) Seat.fromJson(Map<String, dynamic>.from(x as Map))];
  @override
  int get mySeat => seats.indexWhere((s) => s.uid == _uid);
  @override
  String get hostUid => seats.isEmpty ? '' : seats.first.uid;
  @override
  bool get isHost => server != null;
  @override
  MatchStatus get status => switch (_s['status']) {
        'playing' => MatchStatus.playing,
        'done' => MatchStatus.done,
        _ => MatchStatus.waiting,
      };
  @override
  Stream<void> get changes => _changes.stream;
  @override
  Stream<(int, String)> get moves => _moves.stream;
  @override
  Stream<TableEvent> get events => _events.stream;
  @override
  Set<int> get dropped => {for (final x in (_s['dropped'] as List? ?? const [])) (x as num).toInt()};
  @override
  bool get isAsync => false;

  @override
  Future<void> setTurn(int seat) async {}
  @override
  bool get spectating => false;

  @override
  Future<void> send(String move, {int? asSeat}) async {
    final n = _ply++;
    _out({'t': 'move', 'n': n, 'seat': asSeat ?? mySeat, 'm': move});
  }

  @override
  Future<void> say(TableEvent e) async => _out({'t': 'ev', 'seat': e.seat, 'k': e.kind, 'val': e.value, 'to': e.to});

  @override
  Future<void> finish(int winner) async => _out({'t': 'finish', 'w': winner});

  @override
  Future<void> leave({bool forfeit = false}) async {
    _out({'t': 'leave'});
    final srv = server;
    if (srv != null) {
      await srv.close();
    } else {
      _close();
    }
  }

  /// Masa sahibi masayı kapatır (bütün bağlantılar kopar).
  Future<void> closeTable() async => server?.close();

  @override
  Future<void> fillWithBotsAndStart() async => _out({'t': 'bots'});
}
