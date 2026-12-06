/// Sosyal ekranlar: arkadaşlar (kod, QR, bağlantı, WhatsApp/paylaş), şikâyet,
/// hesap ve bulut kayıt (bağlama, eşitleme, çakışma, verimi indir/sil),
/// sıra bekletmeli maçlar, yakında oyna (yerel ağ), gizlilik ve koşullar
/// onayı, giriş önerisi. Metinler `social_texts.dart` (33 dil).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/adaptive.dart';
import '../app/app_state.dart';
import '../app/scoped_route.dart';
import '../app/screens/play.dart';
import '../app/services/prefs_backend.dart';
import '../app/services/store_backend.dart';
import '../app/turn_clock.dart';
import '../app/widgets.dart';
import '../core/level_plan.dart';
import '../core/save_store.dart' show KeyValueBackend;
import '../core/strings.dart';
import 'nearby.dart';
import 'online.dart';
import 'online_service.dart';
import 'online_ui.dart';
import 'push.dart';
import 'server_api.dart';
import 'social.dart';
import 'social_texts.dart';

// ---- Ortak --------------------------------------------------------------------------

/// Sosyal katmanın cihazdaki küçük kayıtları (eşitleme sürümü, onay, yerel kimlik).
class SocialPrefs {
  SocialPrefs._();
  static KeyValueBackend? _b;

  /// Merkez açılışta kendi deposunu verir; verilmezse SharedPreferences.
  static set backend(KeyValueBackend b) => _b = b;
  static Future<KeyValueBackend> get() async => _b ??= await PrefsBackend.create();
  static Future<String?> read(String k) async => (await get()).read('social.$k');
  static Future<void> write(String k, String v) async => (await get()).write('social.$k', v);
}

/// Hazır ifadenin metni (eski 8'i Strings'ten, yenileri buradan).
String presetText(String lang, String id) {
  const extra = {
    'chat_nice_move': 'Nice move!',
    'chat_lucky': 'Lucky!',
    'chat_think': 'Let me think…',
    'chat_one_more': 'One more game?',
    'chat_brb': 'Be right back',
    'chat_good_luck': 'Good luck!',
    'chat_well_played_all': 'Well played, everyone',
    'chat_sorry': 'Sorry!',
  };
  final e = extra[id];
  return e != null ? sx(lang, e) : Strings(lang).t(id);
}

String _date(int ms) {
  if (ms <= 0) return '—';
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}

/// QR kodu (saf Dart kodlayıcı, ağ ya da kamera izni gerekmez).
class QrView extends StatelessWidget {
  final String data;
  final double size;
  const QrView(this.data, {super.key, this.size = 220});

  @override
  Widget build(BuildContext context) {
    final img = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M));
    return Semantics(
      label: 'QR',
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: CustomPaint(size: Size.square(size), painter: _QrPainter(img)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final QrImage img;
  _QrPainter(this.img);
  @override
  void paint(Canvas canvas, Size size) {
    final n = img.moduleCount;
    final c = size.width / n;
    final p = Paint()..color = Colors.black;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (img.isDark(y, x)) canvas.drawRect(Rect.fromLTWH(x * c, y * c, c + 0.5, c + 0.5), p);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter o) => o.img != img;
}

/// Paylaşım satırı: bağlantı/kod, sistem paylaşımı, WhatsApp, QR, kopyala.
class ShareRow extends StatelessWidget {
  final String lang;
  final String text;
  final String link;
  final String code;
  const ShareRow({super.key, required this.lang, required this.text, required this.link, required this.code});

  @override
  Widget build(BuildContext context) {
    final payload = text;
    return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
      FilledButton.tonalIcon(
        key: const ValueKey('share-link'),
        icon: const Icon(Icons.share_rounded),
        label: Text(sx(lang, 'Share invite link')),
        onPressed: () => SharePlus.instance.share(ShareParams(text: payload)).catchError((Object _) => ShareResult.unavailable),
      ),
      OutlinedButton.icon(
        key: const ValueKey('share-whatsapp'),
        icon: const Icon(Icons.chat_rounded),
        label: Text(sx(lang, 'Send on WhatsApp')),
        onPressed: () => launchUrl(whatsAppUri(payload), mode: LaunchMode.externalApplication).catchError((Object _) => false),
      ),
      if (link.isNotEmpty)
        OutlinedButton.icon(
          key: const ValueKey('share-qr'),
          icon: const Icon(Icons.qr_code_2_rounded),
          label: Text(sx(lang, 'Show QR code')),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (c) => AlertDialog(
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                QrView(link),
                const SizedBox(height: 12),
                Text(sx(lang, "Scan this code with your friend's phone camera."), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                SelectableText(code, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 3)),
              ]),
              actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(Strings(lang).t('ok')))],
            ),
          ),
        ),
      IconButton(
        tooltip: code,
        icon: const Icon(Icons.copy_rounded),
        onPressed: () {
          Clipboard.setData(ClipboardData(text: link.isEmpty ? code : link));
          showToast(context, code);
        },
      ),
    ]);
  }
}

/// Masa davetinin paylaşım metni ve bağlantısı.
(String, String) tableInvite(String lang, String gameName, String gameId, String code, {bool async = false}) {
  final link = InviteLink(async ? LinkTarget.async : LinkTarget.table, gameId, code).url(linkBase());
  return (sx(lang, "Let's play {0}! Join with this link: {1}", [gameName, link.isEmpty ? code : link]), link);
}

// ---- Şikâyet --------------------------------------------------------------------------

const _reasonText = {
  'abuse': 'Insults or harassment',
  'cheat': 'Cheating',
  'name': 'Inappropriate name',
  'spam': 'Spam or ads',
  'child': 'Child safety concern',
  'other': 'Other',
};

/// Şikâyet: neden seçilir, isteğe bağlı engellenir. [context] son sohbet satırları.
Future<bool> showReportSheet(BuildContext context, String lang, String uid, String name,
    {String matchId = '', String chatContext = ''}) async {
  var reason = reportReasons.first;
  var alsoBlock = true;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: SingleChildScrollView(
          key: const ValueKey('report-sheet'),
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('${sx(lang, 'Report player')}: \u2068$name\u2069', style: Theme.of(c).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final r in reportReasons)
              RadioListTile<String>(
                key: ValueKey('reason-$r'),
                value: r,
                groupValue: reason,
                title: Text(sx(lang, _reasonText[r]!)),
                onChanged: (v) => set(() => reason = v ?? reason),
              ),
            CheckboxListTile(
              value: alsoBlock,
              title: Text(sx(lang, 'Also block this player')),
              onChanged: (v) => set(() => alsoBlock = v ?? true),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('report-send'),
              icon: const Icon(Icons.flag_rounded),
              label: Text(sx(lang, 'Send report')),
              onPressed: () => Navigator.pop(c, true),
            ),
          ]),
        ),
      ),
    ),
  );
  if (ok != true) return false;
  final b = Online.instance.backend;
  if (b == null) return false;
  await b.report(uid, reason, matchId: matchId, text: chatContext.length > 500 ? chatContext.substring(0, 500) : chatContext).catchError((Object _) {});
  if (alsoBlock) await b.block(uid).catchError((Object _) {});
  if (context.mounted) showToast(context, Strings(lang).t('reported'));
  return true;
}

// ---- Arkadaşlar --------------------------------------------------------------------

/// Arkadaşlar: kod ve QR, bağlantı paylaşımı, ekleme, liste (izle, sıra
/// bekletmeli maç, çıkar, engelle, şikâyet), engellenenler.
class FriendsScreen extends StatefulWidget {
  final String lang;

  /// Oyunun içinden açıldıysa: "sıra bekletmeli maç" ve "izle" bu oyun için.
  final AppState? app;

  /// Bağlantıyla gelen arkadaş kodu (eklemeye hazır).
  final String initialCode;
  const FriendsScreen({super.key, required this.lang, this.app, this.initialCode = ''});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  late final _code = TextEditingController(text: widget.initialCode);
  List<Profile>? _friends;
  List<Profile> _blocked = const [];
  String get lang => widget.lang;
  Strings get s => Strings(lang);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = Online.instance.backend;
    if (b == null) return;
    final f = await b.friends().catchError((Object _) => <Profile>[]);
    final me = Online.instance.profile;
    final bl = <Profile>[];
    for (final u in me?.blocked ?? const <String>{}) {
      final p = await b.profileOf(u).catchError((Object _) => null);
      bl.add(p ?? Profile(uid: u, name: u.length > 6 ? u.substring(0, 6) : u, code: ''));
    }
    if (!mounted) return;
    setState(() {
      _friends = f;
      _blocked = bl;
    });
  }

  Future<void> _add() async {
    final raw = _code.text.trim();
    final l = InviteLink.parse(raw);
    final code = l?.target == LinkTarget.friend ? l!.code : raw.toUpperCase();
    final f = await Online.instance.backend?.addFriend(code).catchError((Object _) => null);
    if (!mounted) return;
    showToast(context, s.t(f == null ? 'code_not_found' : 'friend_added'));
    if (f != null) {
      _code.clear();
      unawaited(_load());
    }
  }

  Future<void> _asyncWith(Profile f) async {
    final app = widget.app;
    if (app == null) return;
    await startAsyncWith(context, app, f);
  }

  Future<void> _watch(Profile f) async {
    final app = widget.app;
    final soc = Online.instance.social;
    if (app == null || soc == null) return;
    final m = await soc.watch(f.active).catchError((Object _) => null);
    if (!mounted) return;
    if (m == null) {
      showToast(context, sx(lang, 'This match has ended.'));
      return;
    }
    await openWatch(context, app, m);
  }

  @override
  Widget build(BuildContext context) {
    final p = Online.instance.profile;
    final gameId = widget.app?.config.gameId ?? '';
    final canWatch = widget.app?.config.rules.spectate ?? false;
    final canAsync = widget.app?.config.rules.asyncPlay ?? false;
    final link = p == null ? '' : InviteLink(LinkTarget.friend, '', p.code).url(linkBase());
    return Scaffold(
      appBar: AppBar(title: Text(sx(lang, 'Friends'))),
      body: p == null
          ? Center(child: Text(s.t('online_unavailable')))
          : ContentWidth(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(children: [
                        Text(sx(lang, 'Your friend code')),
                        SelectableText(p.code,
                            key: const ValueKey('my-friend-code'),
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 5)),
                        const SizedBox(height: 8),
                        ShareRow(lang: lang, text: sx(lang, 'Add me as a friend: {0}', [link.isEmpty ? p.code : link]), link: link, code: p.code),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('friend-code-field'),
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(labelText: sx(lang, 'Friend code or link')),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const ValueKey('friend-add'),
                      tooltip: s.t('add_friend'),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      onPressed: _add,
                    ),
                  ]),
                  const SizedBox(height: 16),
                  SectionTitle(sx(lang, 'Friends')),
                  if (_friends == null)
                    const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                  else if (_friends!.isEmpty)
                    Padding(padding: const EdgeInsets.all(12), child: Text(s.t('no_friends'), textAlign: TextAlign.center))
                  else
                    for (final f in _friends!)
                      Card(
                        child: ListTile(
                          leading: AvatarBox(f.avatar, size: 36),
                          title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: f.active.isNotEmpty ? Text(sx(lang, 'Playing now')) : null,
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            if (canWatch && f.active.isNotEmpty)
                              IconButton(
                                key: ValueKey('watch-${f.uid}'),
                                tooltip: sx(lang, 'Watch'),
                                icon: const Icon(Icons.visibility_rounded),
                                onPressed: () => _watch(f),
                              ),
                            if (canAsync && gameId.isNotEmpty)
                              IconButton(
                                key: ValueKey('async-${f.uid}'),
                                tooltip: sx(lang, 'Turn-based match'),
                                icon: const Icon(Icons.hourglass_bottom_rounded),
                                onPressed: () => _asyncWith(f),
                              ),
                            PopupMenuButton<String>(
                              onSelected: (v) async {
                                final b = Online.instance.backend!;
                                if (v == 'remove') {
                                  await Online.instance.social?.removeFriend(f.uid).catchError((Object _) {});
                                } else if (v == 'block') {
                                  await b.block(f.uid).catchError((Object _) {});
                                  if (context.mounted) showToast(context, s.t('blocked_msg'));
                                } else if (v == 'report') {
                                  if (context.mounted) await showReportSheet(context, lang, f.uid, f.name);
                                }
                                unawaited(_load());
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(value: 'remove', child: Text(sx(lang, 'Remove friend'))),
                                PopupMenuItem(value: 'block', child: Text(s.t('block'))),
                                PopupMenuItem(value: 'report', child: Text(sx(lang, 'Report player'))),
                              ],
                            ),
                          ]),
                        ),
                      ),
                  if (_blocked.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SectionTitle(sx(lang, 'Blocked players')),
                    for (final bp in _blocked)
                      ListTile(
                        leading: const Icon(Icons.block_rounded),
                        title: Text(bp.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: TextButton(
                          onPressed: () async {
                            await Online.instance.social?.unblock(bp.uid).catchError((Object _) {});
                            unawaited(_load());
                          },
                          child: Text(sx(lang, 'Unblock')),
                        ),
                      ),
                  ],
                ]),
              ),
            ),
    );
  }
}

// ---- İzleyici ve sıra bekletmeli maç ---------------------------------------------------

/// Arkadaşın masasını izler: eller kapalı, dokunma ve sohbet yok.
Future<void> openWatch(BuildContext context, AppState app, OnlineMatch m) async {
  final spec = app.session.planner.run(GameModeId.online, m.seed, difficulty: 4);
  await Navigator.push(context, scopedRoute(context, (_) => WatchTable(app: app, match: m, spec: spec)));
}

class WatchTable extends StatefulWidget {
  final AppState app;
  final OnlineMatch match;
  final LevelSpec spec;
  const WatchTable({super.key, required this.app, required this.match, required this.spec});
  @override
  State<WatchTable> createState() => _WatchTableState();
}

class _WatchTableState extends State<WatchTable> {
  late final OnlineMatchLink _link = OnlineMatchLink(widget.match);

  @override
  void initState() {
    super.initState();
    TurnClock.suspended = true;
  }

  @override
  void dispose() {
    TurnClock.suspended = false;
    unawaited(widget.match.leave().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.app.strings.lang;
    return Stack(children: [
      AbsorbPointer(child: PlayScreen(key: const ValueKey('watch-play'), spec: widget.spec, match: _link)),
      Positioned(
        top: MediaQuery.paddingOf(context).top + 6,
        left: 12,
        right: 12,
        child: Row(children: [
          Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: IconButton(
              key: const ValueKey('watch-close'),
              tooltip: Strings(lang).t('quit'),
              color: Colors.white,
              icon: const BackButtonIcon(),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              key: const ValueKey('watch-banner'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(16)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.visibility_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(sx(lang, 'Watching – cards and racks are hidden'),
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        ]),
      ),
    ]);
  }
}

/// Arkadaşla sıra bekletmeli maç açar ve davet gönderir (7 gün geçerli).
Future<void> startAsyncWith(BuildContext context, AppState app, Profile friend) async {
  final soc = Online.instance.social;
  if (soc == null) return;
  final rules = app.config.rules;
  final seats = rules.onlineSeatChoices.isNotEmpty ? rules.onlineSeatChoices.first : (rules.localPlayers < 2 ? 2 : rules.localPlayers);
  try {
    final m = await soc.createAsync(app.config.gameId, seats, 2, version: onlineVersionOf(app));
    await Online.instance.sendInvite(friend.uid, app.config.gameId, m.code, async: true);
    await m.leave();
    // Uygulama kapalıyken "sıra sende" bildirimi (izin burada istenir).
    unawaited(PushTurns.register(app.strings.lang, kids: app.config.kidsMode));
    if (context.mounted) showToast(context, Strings(app.strings.lang).t('invite_sent'));
  } catch (_) {
    if (context.mounted) showToast(context, sx(app.strings.lang, 'Something went wrong. Please try again.'));
  }
}

/// Süren sıra bekletmeli maçlar (bu oyunun): sırası gelenler üstte.
class AsyncGamesScreen extends StatefulWidget {
  final AppState app;
  const AsyncGamesScreen({super.key, required this.app});
  @override
  State<AsyncGamesScreen> createState() => _AsyncGamesScreenState();
}

class _AsyncGamesScreenState extends State<AsyncGamesScreen> {
  List<AsyncInfo>? _games;
  AppState get app => widget.app;
  String get lang => app.strings.lang;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final l = await Online.instance.social?.myAsyncGames().catchError((Object _) => <AsyncInfo>[]) ?? <AsyncInfo>[];
    final mine = [for (final g in l) if (g.gameId == app.config.gameId) g]..sort((a, b) => (b.myTurn ? 1 : 0) - (a.myTurn ? 1 : 0));
    if (mounted) setState(() => _games = mine);
  }

  Future<void> _open(AsyncInfo g) async {
    final b = Online.instance.backend;
    if (b == null) return;
    final m = g.status == MatchStatus.playing ? await b.rejoin(g.id).catchError((Object _) => null) : null;
    if (!mounted) return;
    if (m == null) {
      showToast(context, sx(lang, g.status == MatchStatus.waiting ? 'Waiting for your friend to join' : 'This match has ended.'));
      return;
    }
    await openTable(context, app, m);
    unawaited(_load());
  }

  Future<void> _new() async {
    final f = await Online.instance.backend?.friends().catchError((Object _) => <Profile>[]) ?? <Profile>[];
    if (!mounted) return;
    final pick = await showModalBottomSheet<Profile>(
      context: context,
      builder: (c) => SafeArea(
        child: f.isEmpty
            ? Padding(padding: const EdgeInsets.all(24), child: Text(Strings(lang).t('no_friends'), textAlign: TextAlign.center))
            : ListView(shrinkWrap: true, children: [
                ListTile(title: Text(sx(lang, 'Pick a friend'), style: const TextStyle(fontWeight: FontWeight.w800))),
                for (final x in f) ListTile(leading: AvatarBox(x.avatar, size: 34), title: Text(x.name), onTap: () => Navigator.pop(c, x)),
              ]),
      ),
    );
    if (pick == null || !mounted) return;
    await startAsyncWith(context, app, pick);
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(sx(lang, 'Turn-based matches'))),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('async-new'),
        onPressed: _new,
        icon: const Icon(Icons.add_rounded),
        label: Text(sx(lang, 'New turn-based match')),
      ),
      body: ContentWidth(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
            Text(sx(lang, 'Play a move whenever you like; the match can last for days. You will see when it is your turn.')),
            const SizedBox(height: 12),
            if (_games == null)
              const Center(child: CircularProgressIndicator())
            else
              for (final g in _games!)
                Card(
                  child: ListTile(
                    key: ValueKey('async-${g.id}'),
                    leading: Icon(g.myTurn ? Icons.notifications_active_rounded : Icons.hourglass_bottom_rounded,
                        color: g.myTurn ? Theme.of(context).colorScheme.primary : null),
                    title: Text(g.rivals.isEmpty ? '…' : g.rivals, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(g.status == MatchStatus.waiting
                        ? sx(lang, 'Waiting for your friend to join')
                        : (g.myTurn ? sx(lang, 'Your turn') : sx(lang, 'Waiting for the other player'))),
                    trailing: Text(_date(g.atMs), style: Theme.of(context).textTheme.bodySmall),
                    onTap: () => _open(g),
                  ),
                ),
          ]),
        ),
      ),
    );
  }
}

/// Uygulama açıkken sıra gelen maçları bildirir (açılışta, öne gelince ve
/// iki dakikada bir). Uygulama kapalıyken bildirim için sunucu tarafında
/// FCM gerekir (ship/ek6_kullanici.md).
class AsyncTurnWatcher with WidgetsBindingObserver {
  AsyncTurnWatcher._();
  static final instance = AsyncTurnWatcher._();
  Timer? _t;
  final _seen = <String, int>{};
  final _ctl = StreamController<AsyncInfo>.broadcast();
  bool _on = false;

  /// Sırası yeni gelen maçlar.
  Stream<AsyncInfo> get turns => _ctl.stream;

  void start() {
    if (_on) return;
    _on = true;
    WidgetsBinding.instance.addObserver(this);
    _t = Timer.periodic(const Duration(minutes: 2), (_) => check());
    unawaited(check());
  }

  void stop() {
    _on = false;
    _t?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) unawaited(check());
  }

  @visibleForTesting
  Future<List<AsyncInfo>> check() async {
    final soc = Online.instance.social;
    if (soc == null || !Online.instance.ready) return const [];
    final l = await soc.myAsyncGames().catchError((Object _) => <AsyncInfo>[]);
    final fresh = <AsyncInfo>[];
    for (final g in l) {
      if (!g.myTurn) continue;
      if ((_seen[g.id] ?? -1) >= g.atMs) continue;
      _seen[g.id] = g.atMs;
      fresh.add(g);
      _ctl.add(g);
    }
    return fresh;
  }
}

// ---- Hesap ve bulut kayıt ----------------------------------------------------------

/// Bulut eşitleme: bu cihazın kayıtları ([Online.exportAll]) ile buluttaki
/// anlık görüntüyü karşılaştırır; çakışmada kullanıcıya sorar.
class CloudSync {
  CloudSync._();

  static String get device => kIsWeb
      ? 'Web'
      : switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'iPhone / iPad',
          TargetPlatform.android => 'Android',
          TargetPlatform.macOS => 'Mac',
          TargetPlatform.windows => 'Windows',
          TargetPlatform.linux => 'Linux',
          _ => 'Device',
        };

  /// Eşitle. [ask] çakışmada çağrılır: true buluttakini al, false bu cihazdakini yükle, null vazgeç.
  static Future<CloudDecision?> sync({Future<bool?> Function(CloudMeta local, CloudMeta cloud)? ask}) async {
    final soc = Online.instance.social;
    final exp = Online.instance.exportAll;
    if (soc == null || exp == null || !Online.instance.ready) return null;
    final blobs = await _withLegal(await exp());
    final now = DateTime.now().millisecondsSinceEpoch;
    final local = summarize(blobs, device: device, at: now);
    final cloud = await soc.cloudMeta();
    final lastRev = int.tryParse(await SocialPrefs.read('cloud.rev') ?? '') ?? 0;
    final lastHash = await SocialPrefs.read('cloud.hash') ?? '';
    var d = decideCloud(local: local, cloud: cloud, lastRev: lastRev, lastHash: lastHash);
    if (d == CloudDecision.conflict) {
      final pick = ask == null ? null : await ask(local, cloud!);
      if (pick == null) return CloudDecision.conflict;
      d = pick ? CloudDecision.download : CloudDecision.upload;
    }
    switch (d) {
      case CloudDecision.upload:
        final ok = await soc.saveCloud(local, blobs, expectRev: cloud?.rev ?? 0);
        if (!ok) return CloudDecision.conflict;
        await _remember((cloud?.rev ?? 0) + 1, local.hash, now);
      case CloudDecision.download:
        final got = await soc.loadCloud();
        // Gizlilik/koşullar onayı da hesapla gelir (oyun kaydı değildir).
        final legal = got.remove(_legalKey);
        if (legal != null && legal.isNotEmpty) await SocialPrefs.write('legal', legal);
        await Online.instance.importAll?.call(got);
        await _remember(cloud!.rev, blobHash(await _withLegal(await exp())), now);
      case CloudDecision.upToDate:
        await _remember(cloud?.rev ?? lastRev, local.hash, now);
      case CloudDecision.conflict:
        break;
    }
    return d;
  }

  static const _legalKey = '_legal';

  static Future<Map<String, String>> _withLegal(Map<String, String> blobs) async {
    final l = await SocialPrefs.read('legal');
    return l == null || l.isEmpty ? blobs : {...blobs, _legalKey: l};
  }

  static Future<void> _remember(int rev, String hash, int at) async {
    await SocialPrefs.write('cloud.rev', '$rev');
    await SocialPrefs.write('cloud.hash', hash);
    await SocialPrefs.write('cloud.at', '$at');
  }

  static Future<int> lastSyncMs() async => int.tryParse(await SocialPrefs.read('cloud.at') ?? '') ?? 0;
}

/// Çakışma penceresi: iki tarafın özeti, önerilen işaretli.
Future<bool?> askCloudConflict(BuildContext context, String lang, CloudMeta local, CloudMeta cloud) {
  final cloudBetter = suggestCloud(local, cloud);
  Widget side(String title, CloudMeta m, bool suggested, bool value) => Card(
        child: ListTile(
          key: ValueKey(value ? 'pick-cloud' : 'pick-local'),
          leading: Icon(value ? Icons.cloud_rounded : Icons.phone_android_rounded),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${sx(lang, '{0} levels · {1} XP · {2} games', [m.levels, m.xp, m.games])}\n${m.device} · ${_date(m.at)}'),
          trailing: suggested ? Chip(label: Text(sx(lang, 'Suggested'))) : null,
          isThreeLine: true,
          onTap: () => Navigator.pop(context, value),
        ),
      );
  return showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      key: const ValueKey('cloud-conflict'),
      title: Text(sx(lang, 'Which progress do you want to keep?')),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          side(sx(lang, 'This device'), local, !cloudBetter, false),
          side(sx(lang, 'Cloud'), cloud, cloudBetter, true),
          const SizedBox(height: 8),
          Text(sx(lang, 'The other copy will be replaced. This cannot be undone.'), style: Theme.of(c).textTheme.bodySmall),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(Strings(lang).t('cancel')))],
    ),
  );
}

String _kindName(LinkKind k) => switch (k) { LinkKind.google => 'Google', LinkKind.apple => 'Apple', LinkKind.email => 'E-mail', LinkKind.huawei => 'HUAWEI ID' };

String _resultText(String lang, LinkResult r) => switch (r) {
      LinkResult.badCredentials => sx(lang, 'Wrong e-mail or password.'),
      LinkResult.unavailable => sx(lang, 'This sign-in method is not available yet.'),
      LinkResult.linked || LinkResult.switched => sx(lang, 'Progress is up to date.'),
      _ => sx(lang, 'Something went wrong. Please try again.'),
    };

/// Hangi giriş düğmeleri gösterilir: derleme ayarı + platform. Google yalnız
/// Android/iOS'ta (yerel hesap seçici); iOS'ta Google varsa Apple da
/// zorunludur (App Store 4.8); Huawei/Amazon sürümlerinde Google yok.
Set<LinkKind> visibleLinkKinds({TargetPlatform? platform, String store = const String.fromEnvironment('STORE'), bool? storeSignIn}) {
  final p = platform ?? defaultTargetPlatform;
  final k = enabledLinkKinds();
  final out = <LinkKind>{};
  final googleStore = store.isEmpty || store == 'google' || store == 'apple';
  final mobile = p == TargetPlatform.android || p == TargetPlatform.iOS;
  if (k.contains(LinkKind.google) && googleStore && mobile && !kIsWeb) out.add(LinkKind.google);
  if (k.contains(LinkKind.apple) && (p == TargetPlatform.iOS || p == TargetPlatform.macOS)) out.add(LinkKind.apple);
  if (out.contains(LinkKind.google) && (p == TargetPlatform.iOS || p == TargetPlatform.macOS) && !out.contains(LinkKind.apple)) {
    out.remove(LinkKind.google);
  }
  // AppGallery: HUAWEI ID (studio_huawei paketi kayıtlı ve sunucu işlevi açıksa).
  final hw = storeSignIn ?? (StoreBackends.current.storeSignIn && ServerApi.purchasesEnabled);
  if (store == 'huawei' && hw && p == TargetPlatform.android) out.add(LinkKind.huawei);
  if (k.contains(LinkKind.email)) out.add(LinkKind.email);
  return out;
}

/// Bir giriş türüyle bağla; başka hesaba aitse geçmeyi sorar, sonra eşitler.
Future<LinkResult> linkAccount(BuildContext context, String lang, LinkKind kind) async {
  final soc = Online.instance.social;
  if (soc == null || !await Online.instance.start()) return LinkResult.unavailable;
  var email = '', pass = '';
  if (kind == LinkKind.email) {
    if (!context.mounted) return LinkResult.cancelled;
    final got = await _askEmail(context, lang);
    if (got == null) return LinkResult.cancelled;
    (email, pass) = got;
  }
  var r = await soc.link(kind, email: email, password: pass);
  if (r == LinkResult.inUse && context.mounted) {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const ValueKey('switch-account'),
        content: Text(sx(lang, 'This sign-in already belongs to another account. Switch to that account?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(Strings(lang).t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(sx(lang, 'Switch account'))),
        ],
      ),
    );
    if (yes != true) return LinkResult.cancelled;
    r = await soc.signInWith(kind, email: email, password: pass);
    if (r == LinkResult.switched) await Online.instance.reloadProfile();
  }
  if ((r == LinkResult.linked || r == LinkResult.switched) && context.mounted) {
    await CloudSync.sync(ask: (l, c) => askCloudConflict(context, lang, l, c)).catchError((Object _) => null);
  }
  if (context.mounted && r != LinkResult.cancelled) showToast(context, _resultText(lang, r));
  return r;
}

Future<(String, String)?> _askEmail(BuildContext context, String lang) {
  final e = TextEditingController(), p = TextEditingController();
  return showDialog<(String, String)>(
    context: context,
    builder: (c) => AlertDialog(
      key: const ValueKey('email-dialog'),
      title: Text(sx(lang, 'Continue with e-mail')),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: e, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: InputDecoration(labelText: sx(lang, 'E-mail'))),
          TextField(controller: p, obscureText: true, autofillHints: const [AutofillHints.password], decoration: InputDecoration(labelText: sx(lang, 'Password (at least 6 characters)'))),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () async {
                final ok = await Online.instance.social?.resetPassword(e.text) ?? false;
                if (c.mounted) showToast(c, ok ? sx(lang, 'A reset link was sent to your e-mail.') : sx(lang, 'Wrong e-mail or password.'));
              },
              child: Text(sx(lang, 'Forgot password')),
            ),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(Strings(lang).t('cancel'))),
        FilledButton(onPressed: () => Navigator.pop(c, (e.text.trim(), p.text)), child: Text(Strings(lang).t('ok'))),
      ],
    ),
  );
}

/// Google'ın çok renkli "G" işareti (resmi g-logo.svg yolları, 48×48;
/// renk ve oran değiştirilmez).
class GoogleGLogo extends StatelessWidget {
  final double size;
  const GoogleGLogo({super.key, this.size = 20});
  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size, child: const CustomPaint(painter: _GoogleGPainter()));
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  static final List<(Color, Path)> _parts = [
    (const Color(0xFFEA4335), Path()
      ..moveTo(24, 9.5)
      ..cubicTo(27.54, 9.5, 30.71, 10.72, 33.21, 13.1)
      ..lineTo(40.06, 6.25)
      ..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)
      ..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)
      ..lineTo(10.54, 19.41)
      ..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5)
      ..close()
    ),
    (const Color(0xFF4285F4), Path()
      ..moveTo(46.98, 24.55)
      ..cubicTo(46.98, 22.98, 46.83, 21.46, 46.6, 20)
      ..lineTo(24, 20)
      ..lineTo(24, 29.02)
      ..lineTo(36.94, 29.02)
      ..cubicTo(36.36, 31.98, 34.68, 34.5, 32.16, 36.2)
      ..lineTo(39.89, 42.2)
      ..cubicTo(44.4, 38.02, 46.98, 31.84, 46.98, 24.55)
      ..close()
    ),
    (const Color(0xFFFBBC05), Path()
      ..moveTo(10.53, 28.59)
      ..cubicTo(10.05, 27.14, 9.77, 25.6, 9.77, 24)
      ..cubicTo(9.77, 22.4, 10.04, 20.86, 10.53, 19.41)
      ..lineTo(2.55, 13.22)
      ..cubicTo(0.92, 16.46, 0, 20.12, 0, 24)
      ..cubicTo(0, 27.88, 0.92, 31.54, 2.56, 34.78)
      ..lineTo(10.53, 28.59)
      ..close()
    ),
    (const Color(0xFF34A853), Path()
      ..moveTo(24, 48)
      ..cubicTo(30.48, 48, 35.93, 45.87, 39.89, 42.19)
      ..lineTo(32.16, 36.19)
      ..cubicTo(30.01, 37.64, 27.24, 38.49, 24, 38.49)
      ..cubicTo(17.74, 38.49, 12.43, 34.27, 10.53, 28.58)
      ..lineTo(2.55, 34.77)
      ..cubicTo(6.51, 42.62, 14.62, 48, 24, 48)
      ..close()
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    for (final (c, path) in _parts) {
      canvas.drawPath(path, Paint()..color = c..isAntiAlias = true);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Giriş türünün düğme metni (33 dil, social_texts.dart).
String signInLabel(String lang, LinkKind k) => sx(lang, switch (k) {
      LinkKind.google => 'Continue with Google',
      LinkKind.apple => 'Continue with Apple',
      LinkKind.email => 'Continue with e-mail',
      LinkKind.huawei => 'Continue with HUAWEI ID',
    });

/// Logolu giriş düğmesi: Google (beyaz/koyu zemin, "G" işareti; marka
/// yönergesi), Apple (siyah/beyaz zemin, Apple logosu), e-posta (zarf).
class SignInProviderButton extends StatelessWidget {
  final LinkKind kind;
  final String lang;
  final VoidCallback? onPressed;
  final Key? buttonKey;
  const SignInProviderButton({super.key, required this.kind, required this.lang, this.onPressed, this.buttonKey});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final label = Text(signInLabel(lang, kind), maxLines: 1, overflow: TextOverflow.ellipsis);
    const shape = StadiumBorder();
    const size = Size.fromHeight(50);
    const text = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    switch (kind) {
      case LinkKind.google:
        return OutlinedButton.icon(
          key: buttonKey,
          style: OutlinedButton.styleFrom(
            minimumSize: size,
            shape: shape,
            textStyle: text,
            backgroundColor: dark ? const Color(0xFF131314) : Colors.white,
            foregroundColor: dark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F),
            side: BorderSide(color: dark ? const Color(0xFF8E918F) : const Color(0xFF747775)),
          ),
          icon: const GoogleGLogo(),
          label: label,
          onPressed: onPressed,
        );
      case LinkKind.apple:
        return FilledButton.icon(
          key: buttonKey,
          style: FilledButton.styleFrom(
            minimumSize: size,
            shape: shape,
            textStyle: text,
            backgroundColor: dark ? Colors.white : Colors.black,
            foregroundColor: dark ? Colors.black : Colors.white,
          ),
          icon: const Icon(Icons.apple, size: 22),
          label: label,
          onPressed: onPressed,
        );
      case LinkKind.email:
      case LinkKind.huawei:
        return FilledButton.tonalIcon(
          key: buttonKey,
          style: FilledButton.styleFrom(minimumSize: size, shape: shape, textStyle: text),
          icon: Icon(kind == LinkKind.email ? Icons.mail_outline_rounded : Icons.account_circle_rounded),
          label: label,
          onPressed: onPressed,
        );
    }
  }
}

/// Giriş düğmeleri (öneri sayfası ve hesap ekranı ortak): Google en üstte,
/// sonra Apple (iOS/macOS), HUAWEI ID, e-posta.
class SignInButtons extends StatelessWidget {
  final String lang;
  final VoidCallback? onDone;
  const SignInButtons({super.key, required this.lang, this.onDone});

  @override
  Widget build(BuildContext context) {
    final kinds = visibleLinkKinds();
    final linked = Online.instance.social?.linked ?? const <LinkKind>{};
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final k in kinds)
        if (!linked.contains(k))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SignInProviderButton(
              kind: k,
              lang: lang,
              buttonKey: ValueKey('signin-${k.name}'),
              onPressed: () async {
                final r = await linkAccount(context, lang, k);
                if (r == LinkResult.linked || r == LinkResult.switched) onDone?.call();
              },
            ),
          ),
    ]);
  }
}

/// İlk açılıştan sonra bir kez: isteğe bağlı giriş önerisi. Çocuk modunda,
/// Firebase yapılandırılmamışsa ya da gösterilecek giriş türü yoksa açılmaz.
Future<void> maybeOfferSignIn(BuildContext context, String lang, {bool kids = false}) async {
  if (kids || !Online.instance.available || visibleLinkKinds().isEmpty) return;
  // v2: önceki sürümlerde öneri yalnız e-postayla açılmıştı; Google/Apple
  // düğmeleriyle bir kez daha gösterilir.
  if (await SocialPrefs.read('signin.offered.v2') != null) return;
  await SocialPrefs.write('signin.offered.v2', '1');
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('signin-offer'),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.cloud_done_rounded, size: 48),
          const SizedBox(height: 8),
          Text(sx(lang, 'Sign in to keep your scores, progress and purchases'),
              textAlign: TextAlign.center, style: Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(sx(lang, 'Everything works without signing in. With an account your progress follows you to your tablet, TV or computer.'),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          SignInButtons(lang: lang, onDone: () => Navigator.maybePop(c)),
          TextButton(key: const ValueKey('signin-later'), onPressed: () => Navigator.pop(c), child: Text(sx(lang, 'Not now'))),
        ]),
      ),
    ),
  );
}

/// Hesap ve bulut kayıt ekranı (Ayarlar ve profilden).
class AccountScreen extends StatefulWidget {
  final String lang;
  const AccountScreen({super.key, required this.lang});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  int _last = 0;
  bool _busy = false;
  String get lang => widget.lang;
  Strings get s => Strings(lang);

  @override
  void initState() {
    super.initState();
    CloudSync.lastSyncMs().then((v) {
      if (mounted) setState(() => _last = v);
    });
  }

  Future<void> _sync() async {
    setState(() => _busy = true);
    final d = await CloudSync.sync(ask: (l, c) => askCloudConflict(context, lang, l, c)).catchError((Object _) => null);
    final at = await CloudSync.lastSyncMs();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _last = at;
    });
    showToast(context, d == null || d == CloudDecision.conflict ? sx(lang, 'Something went wrong. Please try again.') : sx(lang, 'Progress is up to date.'));
  }

  Future<void> _export() async {
    final soc = Online.instance.social;
    final p = Online.instance.profile;
    final dev = await Online.instance.exportAll?.call() ?? const <String, String>{};
    final server = soc == null ? <String, Object?>{} : await soc.exportMyData().catchError((Object _) => <String, Object?>{});
    final json = buildDataExport(
      profile: p?.toJson() ?? {},
      friends: [for (final f in (server['friends'] as List? ?? const [])) Map<String, Object?>.from(f as Map)],
      cloudSaves: Map<String, String>.from(server['cloud'] as Map? ?? const {}),
      deviceSaves: dev,
      asyncGames: [for (final a in (server['asyncGames'] as List? ?? const [])) Map<String, Object?>.from(a as Map)],
      linked: [for (final k in (server['linked'] as List? ?? const [])) '$k'],
      atMs: DateTime.now().millisecondsSinceEpoch,
    );
    final file = XFile.fromData(Uint8List.fromList(utf8.encode(json)), mimeType: 'application/json', name: 'my-data.json');
    await SharePlus.instance.share(ShareParams(files: [file], fileNameOverrides: const ['my-data.json'])).catchError((Object _) => ShareResult.unavailable);
  }

  Future<bool> _confirm(String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.t('delete'))),
          ],
        ),
      ) ==
      true;

  @override
  Widget build(BuildContext context) {
    final soc = Online.instance.social;
    final linked = soc?.linked ?? const <LinkKind>{};
    final ready = Online.instance.ready;
    return Scaffold(
      appBar: AppBar(title: Text(sx(lang, 'Account and cloud save'))),
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            child: ListTile(
              leading: Icon(linked.isEmpty ? Icons.person_outline_rounded : Icons.verified_user_rounded),
              title: Text(linked.isEmpty ? sx(lang, 'Guest account (this device only)') : sx(lang, 'Signed in with: {0}', [linked.map(_kindName).join(', ')])),
              subtitle: Text(sx(lang, 'Last sync: {0}', [_date(_last)])),
            ),
          ),
          const SizedBox(height: 8),
          Text(sx(lang, 'Everything works without signing in. With an account your progress follows you to your tablet, TV or computer.')),
          const SizedBox(height: 12),
          SignInButtons(lang: lang, onDone: () => setState(() {})),
          FilledButton.icon(
            key: const ValueKey('cloud-sync'),
            icon: _busy ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.sync_rounded),
            label: Text(sx(lang, 'Sync now')),
            onPressed: _busy || !ready ? null : _sync,
          ),
          const SizedBox(height: 20),
          SectionTitle(s.t('privacy')),
          ListTile(
            key: const ValueKey('export-data'),
            leading: const Icon(Icons.download_rounded),
            title: Text(sx(lang, 'Download my data')),
            onTap: _export,
          ),
          ListTile(
            leading: const Icon(Icons.cloud_off_rounded),
            title: Text(sx(lang, 'Delete cloud save')),
            enabled: ready,
            onTap: () async {
              if (!await _confirm(sx(lang, 'The other copy will be replaced. This cannot be undone.'))) return;
              await soc?.deleteCloud().catchError((Object _) {});
              await SocialPrefs.write('cloud.rev', '0');
              if (mounted) showToast(context, s.t('cloud_done'));
            },
          ),
          ListTile(
            key: const ValueKey('delete-account'),
            leading: const Icon(Icons.delete_forever_rounded, color: Colors.red),
            title: Text(s.t('delete_account'), style: const TextStyle(color: Colors.red)),
            enabled: ready,
            onTap: () async {
              if (!await _confirm(s.t('delete_account_q'))) return;
              await soc?.deleteCloud().catchError((Object _) {});
              await PushTurns.forget().catchError((Object _) {});
              await Online.instance.deleteAccount().catchError((Object _) {});
              await SocialPrefs.write('cloud.rev', '0');
              if (mounted) Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }
}

// ---- Yakında oyna -------------------------------------------------------------------

/// Bu cihazın yerel ağ kimliği (internetsiz oyunda koltuk sahibi).
Future<Seat> nearbySeat() async {
  final p = Online.instance.profile;
  var id = await SocialPrefs.read('nearby.uid');
  if (id == null) {
    id = 'lan-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
    await SocialPrefs.write('nearby.uid', id);
  }
  return Seat(id, p?.name ?? (await SocialPrefs.read('nearby.name') ?? 'Oyuncu'), p?.avatar ?? 0);
}

class NearbyLobby extends StatefulWidget {
  final AppState app;
  const NearbyLobby({super.key, required this.app});
  @override
  State<NearbyLobby> createState() => _NearbyLobbyState();
}

class _NearbyLobbyState extends State<NearbyLobby> {
  StreamSubscription<List<NearbyTable>>? _sub;
  List<NearbyTable> _tables = const [];
  final _addr = TextEditingController();
  bool _busy = false;
  AppState get app => widget.app;
  String get lang => app.strings.lang;
  String get version => onlineVersionOf(app);

  @override
  void initState() {
    super.initState();
    _sub = NearbyLan.discover(app.config.gameId, version).listen((l) {
      if (mounted) setState(() => _tables = l);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  int get _seats {
    final r = app.config.rules;
    return r.onlineSeatChoices.isNotEmpty ? r.onlineSeatChoices.first : (r.localPlayers < 2 ? 2 : r.localPlayers);
  }

  Future<void> _host() async {
    setState(() => _busy = true);
    try {
      final m = await NearbyLan.host(gameId: app.config.gameId, version: version, seats: _seats, me: await nearbySeat());
      if (!mounted) return;
      await Navigator.push(context, scopedRoute(context, (_) => NearbyRoom(app: app, match: m)));
    } catch (_) {
      if (mounted) showToast(context, sx(lang, 'Something went wrong. Please try again.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join(String host, int port) async {
    setState(() => _busy = true);
    try {
      final m = await NearbyLan.join(host, port, await nearbySeat(), version);
      if (!mounted) return;
      if (m == null) {
        showToast(context, sx(lang, 'This table is full or closed.'));
        return;
      }
      await Navigator.push(context, scopedRoute(context, (_) => NearbyRoom(app: app, match: m)));
    } on OnlineVersionMismatch {
      if (mounted) showToast(context, Strings(lang).t('online_unavailable'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(sx(lang, 'Play nearby'))),
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(sx(lang, 'No internet needed: play with people on the same Wi-Fi or hotspot.')),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const ValueKey('nearby-host'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            icon: const Icon(Icons.wifi_tethering_rounded),
            label: Text(Strings(lang).t('open_table')),
            onPressed: _busy ? null : _host,
          ),
          const SizedBox(height: 16),
          Text(sx(lang, 'Tables nearby'), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          if (_tables.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Flexible(child: Text(sx(lang, 'Looking for tables…'))),
              ]),
            )
          else
            for (final x in _tables)
              Card(
                child: ListTile(
                  leading: AvatarBox(x.avatar, size: 36),
                  title: Text(x.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(Strings(lang).t('table_seats', {'n': x.taken, 'm': x.size})),
                  trailing: FilledButton(onPressed: _busy ? null : () => _join(x.host, x.port), child: Text(Strings(lang).t('join_table'))),
                ),
              ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                key: const ValueKey('nearby-addr'),
                controller: _addr,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: sx(lang, 'Table address'), hintText: '192.168.1.5:40000'),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () {
                      final a = parseAddress(_addr.text);
                      if (a == null) {
                        showToast(context, Strings(lang).t('code_not_found'));
                        return;
                      }
                      _join(a.$1, a.$2);
                    },
              child: Text(Strings(lang).t('join_table')),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Yakındaki masanın bekleme odası: masa adresi ve QR, oyuncular, botlarla başlat.
class NearbyRoom extends StatefulWidget {
  final AppState app;
  final OnlineMatch match;
  const NearbyRoom({super.key, required this.app, required this.match});
  @override
  State<NearbyRoom> createState() => _NearbyRoomState();
}

class _NearbyRoomState extends State<NearbyRoom> {
  StreamSubscription<void>? _sub;
  List<String> _ips = const [];
  bool _started = false;
  OnlineMatch get m => widget.match;
  String get lang => widget.app.strings.lang;

  @override
  void initState() {
    super.initState();
    _sub = m.changes.listen((_) => _check());
    if (m.isHost) {
      NearbyLan.localAddresses().then((l) {
        if (mounted) setState(() => _ips = l);
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted) return;
    setState(() {});
    if (m.status == MatchStatus.playing && !_started) {
      _started = true;
      final spec = widget.app.session.planner.run(GameModeId.online, m.seed, difficulty: 4);
      Navigator.pushReplacement(context, scopedRoute(context, (_) => NearbyTable2(app: widget.app, match: m, spec: spec)));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    if (!_started) unawaited(m.leave());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings(lang);
    final Object mm = m;
    final port = mm is LanInfo ? mm.port : 0;
    final addr = _ips.isEmpty || port == 0 ? '' : '${_ips.first}:$port';
    return Scaffold(
      appBar: AppBar(title: Text(s.t('waiting_players'))),
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (addr.isNotEmpty) ...[
            Text(sx(lang, 'Table address'), textAlign: TextAlign.center),
            SelectableText(addr,
                key: const ValueKey('nearby-address'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            Text(sx(lang, 'If the table does not appear, type this address on the other phone.'), textAlign: TextAlign.center),
            const SizedBox(height: 12),
          ],
          for (var i = 0; i < m.size; i++)
            ListTile(
              leading: i < m.seats.length ? AvatarBox(m.seats[i].avatar, size: 34) : const Icon(Icons.chair_alt_rounded),
              title: Text(i < m.seats.length ? (m.seats[i].bot ? '🤖' : m.seats[i].name) : s.t('empty_seat')),
            ),
          const SizedBox(height: 12),
          if (m.isHost)
            OutlinedButton.icon(
              key: const ValueKey('nearby-bots'),
              icon: const Icon(Icons.smart_toy),
              label: Text(s.t('start_with_bots')),
              onPressed: () => m.fillWithBotsAndStart(),
            ),
        ]),
      ),
    );
  }
}

/// Yakındaki masada oyun: motorun çevrimiçi kodu; bağlantı koparsa bildirir.
class NearbyTable2 extends StatefulWidget {
  final AppState app;
  final OnlineMatch match;
  final LevelSpec spec;
  const NearbyTable2({super.key, required this.app, required this.match, required this.spec});
  @override
  State<NearbyTable2> createState() => _NearbyTable2State();
}

class _NearbyTable2State extends State<NearbyTable2> {
  late final OnlineMatchLink _link = OnlineMatchLink(widget.match);
  StreamSubscription<void>? _sub;
  bool _warned = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.match.changes.listen((_) {
      final Object m = widget.match;
      final lost = m is LanInfo && m.lost;
      if (lost && !_warned && mounted) {
        _warned = true;
        showToast(context, sx(widget.app.strings.lang, 'Connection to the table was lost.'));
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    unawaited(widget.match.leave().catchError((Object _) {}));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PlayScreen(spec: widget.spec, match: _link);
}
