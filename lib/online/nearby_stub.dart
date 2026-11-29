/// Web: yerel ağ soketi yoktur; "Yakında oyna" gizlenir.
library;

import 'online.dart';

const kNearbyPort = 47913;

class NearbyTable {
  final String host, gameId, version, name, code;
  final int port, taken, size, avatar;
  final DateTime seen;
  const NearbyTable(this.host, this.port, this.gameId, this.version, this.name, this.code, this.taken, this.size, this.avatar, this.seen);
  String get address => '$host:$port';
}

(String, int)? parseAddress(String s) => null;

class NearbyLan {
  static bool get supported => false;
  static Future<List<String>> localAddresses() async => const [];
  static Stream<List<NearbyTable>> discover(String gameId, String version, {int port = kNearbyPort}) => const Stream.empty();
  static Future<OnlineMatch> host(
          {required String gameId, required String version, required int seats, required Seat me, bool announce = true, int discoveryPort = kNearbyPort}) =>
      throw UnsupportedError('nearby');
  static Future<OnlineMatch?> join(String host, int port, Seat me, String version, {Duration timeout = const Duration(seconds: 6)}) async => null;
}
