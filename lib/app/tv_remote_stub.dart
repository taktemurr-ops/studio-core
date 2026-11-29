/// Web: yerel ağ sunucusu/soketi yoktur; telefon kumanda gizlenir.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'tv.dart';
import 'tv_remote_proto.dart';

class TvRemoteNet {
  static bool get supported => false;
  static Future<List<String>> localAddresses() async => const [];
}

class TvRemoteServer {
  TvRemoteServer._();
  String get name => '';
  String get token => '';
  int get port => 0;
  bool get closed => true;
  final ValueNotifier<String> code = ValueNotifier<String>('');
  final ValueNotifier<int> phones = ValueNotifier<int>(0);

  static Future<TvRemoteServer> start({
    required String name,
    int? port,
    bool announce = true,
    int discoveryPort = kTvRemotePort,
    void Function(TvKey key, bool repeat)? onKey,
    Object? address,
    Map<String, String> pageTexts = const {},
    String lang = 'en',
    math.Random? random,
  }) =>
      throw UnsupportedError('tv remote');

  Future<void> close() async {}
}

class TvRemoteClient implements TvRemoteLink {
  TvRemoteClient._();
  @override
  String get host => '';
  @override
  int get port => 0;
  @override
  String get name => '';
  @override
  String get token => '';
  @override
  final ValueNotifier<bool> connected = ValueNotifier<bool>(false);

  static Future<TvRemoteClient> connect(String host, int port,
          {String? code, String? token, Duration timeout = const Duration(seconds: 5)}) async =>
      throw const TvRemoteError('unreachable');

  @override
  void send(TvKey k, {bool repeat = false}) {}
  @override
  Future<void> close() async {}
  static Stream<List<TvFound>> discover({int port = kTvRemotePort}) => const Stream.empty();
}

String remotePage(String name, String lang, Map<String, String> t) => '';
