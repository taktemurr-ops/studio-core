/// Davet bağlantılarının uygulama içi karşılığı. Android App Links / iOS
/// Universal Links (ya da özel şema) uygulamayı `/m/<oyun>/<KOD>` gibi bir
/// yolla açar; Flutter bu yolu Navigator'a "rota" olarak verir. Merkezin
/// MaterialApp'i [DeepLinks.onGenerateRoute] ile bu rotaları yakalar (boş,
/// kendiliğinden kapanan bir sayfa döner) ve bağlantı kuyruğa girer;
/// [DeepLinks.attach] kuyruktakileri işler: masaya oturur, sıra bekletmeli
/// maça katılır ya da arkadaş ekler. Soğuk açılışta ilk yol
/// `PlatformDispatcher.defaultRouteName` ile okunur.
///
/// Yerel ayar (intent-filter, associated domains) merkezin platform
/// yamasındadır: studio-core/tool/deeplink_platforms.py.
library;

import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/widgets.dart';
import '../core/strings.dart';
import 'online_service.dart';
import 'online_ui.dart';
import 'social.dart';
import 'social_ui.dart';

class DeepLinks {
  DeepLinks._();
  static final List<InviteLink> _queue = [];
  static final _ctl = StreamController<void>.broadcast();
  static bool _initialRead = false;
  static StreamSubscription<void>? _sub;

  /// Test ve yerel deneme: bağlantıyı kuyruğa ekler.
  static void push(InviteLink l) {
    _queue.add(l);
    _ctl.add(null);
  }

  @visibleForTesting
  static List<InviteLink> get pending => List.unmodifiable(_queue);

  @visibleForTesting
  static void reset() {
    _queue.clear();
    _initialRead = false;
    _sub?.cancel();
    _sub = null;
  }

  /// MaterialApp.onGenerateRoute: davet yollarını yakalar, diğerlerine null.
  static Route<void>? onGenerateRoute(RouteSettings s) {
    final l = InviteLink.parse(s.name);
    if (l == null) return null;
    push(l);
    return PageRouteBuilder<void>(
      settings: s,
      opaque: false,
      pageBuilder: (context, _, __) => const _SelfClosing(),
    );
  }

  static void _readInitial() {
    if (_initialRead) return;
    _initialRead = true;
    final l = InviteLink.parse(PlatformDispatcher.instance.defaultRouteName);
    if (l != null) _queue.add(l);
  }

  /// Merkez açıldıktan sonra bir kez (OnlineHost.attach içinden) bağlanır.
  static void attach(BuildContext context, Strings s, OpenForGame open) {
    _readInitial();
    _sub?.cancel();
    _sub = _ctl.stream.listen((_) {
      if (context.mounted) unawaited(_drain(context, s, open));
    });
    unawaited(_drain(context, s, open));
  }

  static bool _draining = false;

  static Future<void> _drain(BuildContext context, Strings s, OpenForGame open) async {
    if (_draining) return;
    _draining = true;
    try {
      while (_queue.isNotEmpty && context.mounted) {
        final l = _queue.removeAt(0);
        await handle(context, s, l, open);
      }
    } finally {
      _draining = false;
    }
  }

  /// Bir bağlantıyı işler. Masa/maç: oyun bu merkezdeyse açılıp masaya
  /// oturulur. Arkadaş: kod eklenir (çevrimiçi kapalıysa bilgi verilir).
  static Future<void> handle(BuildContext context, Strings s, InviteLink l, OpenForGame open) async {
    if (l.target == LinkTarget.friend) {
      if (!await Online.instance.start()) {
        if (context.mounted) showToast(context, s.t('online_unavailable'));
        return;
      }
      if (!context.mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FriendsScreen(lang: s.lang, initialCode: l.code)));
      return;
    }
    final ok = await open(l.gameId, (c, app) => joinByInvite(c, app, l.code));
    if (!ok && context.mounted) showToast(context, s.t('code_not_found'));
  }
}

class _SelfClosing extends StatefulWidget {
  const _SelfClosing();
  @override
  State<_SelfClosing> createState() => _SelfClosingState();
}

class _SelfClosingState extends State<_SelfClosing> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
