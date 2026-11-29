/// Uygulama içi geri bildirim: Hata bildir / Öneri / Şikâyet.
///
/// Gönderim Firestore `feedback` koleksiyonuna yazılır (kurallar: boyut ve
/// kişi başına dakikada bir); `feedbackMail` işlevi mesajı geliştiriciye
/// e-postayla iletir. Geliştirici adresi uygulamada yoktur (yalnızca sunucu
/// gizli değişkeninde). Kullanıcı e-posta verdiyse yanıt adresi o olur.
///
/// Sunucu yolu kapalıysa (FIREBASE_FUNCTIONS verilmemiş) ya da cihaz
/// çevrimdışıysa mesaj cihazda kuyrukta bekler, sonra gönderilir. Paylaşım
/// menüsüne ya da e-posta uygulamasına yedek yol yoktur.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../core/feedback_texts.dart';
import '../core/save_store.dart';
import '../core/telemetry.dart';
import '../online/server_api.dart';
import 'services/store_backend.dart';

enum FeedbackKind { bug, idea, complaint }

/// Merkezin adı ve kimliği (konu satırı "[Merkez adı] [Tür] Başlık" için).
/// Merkez açılışında ayarlanır; tek oyunlu uygulamada oyunun adı.
class FeedbackHost {
  FeedbackHost._();
  static String appName = '';
  static String appId = '';
}

class FeedbackDraft {
  final FeedbackKind kind;
  final String title, body, email, app, appId, lang;
  final bool kids;
  final Map<String, String>? device;

  /// PNG ekran görüntüsü (base64), en çok [maxShot] karakter.
  final String? shot;

  static const maxShot = 680000;

  const FeedbackDraft({
    required this.kind,
    required this.title,
    required this.body,
    this.email = '',
    required this.app,
    this.appId = '',
    required this.lang,
    this.kids = false,
    this.device,
    this.shot,
  });

  /// Firestore belgesi (ts sunucu saatiyle gönderimde eklenir).
  Map<String, Object?> toJson() => {
        'kind': kind.name,
        'title': title,
        'body': body,
        if (email.isNotEmpty && !kids) 'email': email,
        'app': app,
        if (appId.isNotEmpty) 'appId': appId,
        'lang': lang,
        if (kids) 'kids': true,
        if (device != null) 'device': device,
        if (shot != null && shot!.length <= maxShot) 'shot': shot,
      };

  static final _email = RegExp(r'^[^@\s<>()",;:]{1,64}@[A-Za-z0-9.-]{1,190}\.[A-Za-z]{2,24}$');
  static bool validEmail(String v) => _email.hasMatch(v.trim());
}

/// Gönderim: true = sunucuya yazıldı; false = kuyrukta kalsın.
typedef FeedbackTransport = Future<bool> Function(Map<String, Object?> doc);

Future<bool> firestoreFeedbackTransport(Map<String, Object?> doc) async {
  if (!ServerApi.feedbackEnabled) return false;
  try {
    await ServerApi.ensureReady().timeout(const Duration(seconds: 15));
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) await auth.signInAnonymously().timeout(const Duration(seconds: 15));
    final uid = auth.currentUser!.uid;
    final db = FirebaseFirestore.instance;
    final b = db.batch()
      ..set(db.collection('fbRate').doc(uid), {'ts': FieldValue.serverTimestamp()})
      ..set(db.collection('feedback').doc(), {...doc, 'uid': uid, 'ts': FieldValue.serverTimestamp()});
    await b.commit().timeout(const Duration(seconds: 20));
    return true;
  } catch (_) {
    return false;
  }
}

/// Cihazdaki gönderim kuyruğu (en çok [maxItems] mesaj; eskisi düşer).
class FeedbackQueue {
  final KeyValueBackend backend;
  final FeedbackTransport transport;
  FeedbackQueue(this.backend, {FeedbackTransport? transport}) : transport = transport ?? firestoreFeedbackTransport;

  static const key = 'gs100.feedback.queue';
  static const maxItems = 10;

  Future<List<Map<String, Object?>>> items() async {
    try {
      final raw = await backend.read(key);
      final l = raw == null || raw.isEmpty ? const [] : jsonDecode(raw) as List;
      return [for (final e in l) if (e is Map) e.cast<String, Object?>()];
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<Map<String, Object?>> l) => backend.write(key, jsonEncode(l));

  Future<void> add(FeedbackDraft d) async {
    final l = await items();
    l.add(d.toJson());
    while (l.length > maxItems) {
      l.removeAt(0);
    }
    // Yerel depolamayı şişirmesin: en yeni mesajın dışındakilerin görüntüsü düşer.
    for (var i = 0; i < l.length - 1; i++) {
      l[i].remove('shot');
    }
    await _save(l);
  }

  /// En eski mesajı gönderir (sunucu kişi başına dakikada birine izin verir).
  /// Gönderilen mesaj sayısı (0 ya da 1).
  Future<int> flush() async {
    final l = await items();
    if (l.isEmpty) return 0;
    if (!await transport(l.first)) return 0;
    l.removeAt(0);
    await _save(l);
    return 1;
  }
}

/// Gönderilecek cihaz bilgisi (kullanıcıya aynen gösterilir).
Map<String, String> feedbackDeviceInfo(BuildContext context, String lang) {
  final mq = MediaQuery.maybeOf(context);
  final size = mq?.size ?? Size.zero;
  return {
    'version': const String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0'),
    'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
    'store': StoreFlavor.current.name,
    'screen': '${size.width.round()}x${size.height.round()} @${(mq?.devicePixelRatio ?? 1).toStringAsFixed(1)}',
    'textScale': (mq?.textScaler.scale(1) ?? 1).toStringAsFixed(2),
    'locale': ui.PlatformDispatcher.instance.locale.toLanguageTag(),
    'appLang': lang,
  };
}

/// Formu açan ekranın görüntüsü (PNG, base64). Yoksa null.
Future<String?> captureScreenBase64(BuildContext context) async {
  RenderRepaintBoundary? top;
  RenderObject? r = context.findRenderObject();
  while (r != null) {
    if (r is RenderRepaintBoundary) top = r;
    r = r.parent;
  }
  final b = top;
  if (b == null || !b.hasSize || b.size.isEmpty || b.debugNeedsPaint) return null;
  for (final width in const [540.0, 400.0, 300.0]) {
    try {
      final img = await b.toImage(pixelRatio: (width / b.size.width).clamp(0.1, 2.0));
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      if (data == null) return null;
      final s = base64Encode(data.buffer.asUint8List());
      if (s.length <= FeedbackDraft.maxShot) return s;
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// Geri bildirim formunu açar. [kids]: çocuk uygulaması (e-posta alanı yok;
/// çağıran ebeveyn kapısından geçirmiş olmalı).
Future<void> openFeedback(
  BuildContext context, {
  required String lang,
  required String appName,
  required KeyValueBackend backend,
  bool kids = false,
  FeedbackKind kind = FeedbackKind.bug,
  FeedbackTransport? transport,
}) async {
  final shot = await captureScreenBase64(context);
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => FeedbackScreen(
      lang: lang,
      appName: FeedbackHost.appName.isNotEmpty ? FeedbackHost.appName : appName,
      appId: FeedbackHost.appId,
      kids: kids,
      initialKind: kind,
      screenshot: shot,
      queue: FeedbackQueue(backend, transport: transport),
    ),
  ));
}

/// Bekleyen mesajları göndermeyi dener (açılışta; sessiz).
Future<void> flushFeedback(KeyValueBackend backend, {FeedbackTransport? transport}) async {
  try {
    await FeedbackQueue(backend, transport: transport).flush();
  } catch (_) {}
}

/// Önceki açılış yarıda kaldıysa (çökme) bir kez "sorunu bildir" önerilir.
class FeedbackCrashPrompt {
  FeedbackCrashPrompt._();
  static const _key = 'gs100.feedback.crashPrompted';
  static bool _shownThisRun = false;

  @visibleForTesting
  static void debugReset() => _shownThisRun = false;

  static Future<bool> shouldOffer(ErrorJournal errors) async {
    if (_shownThisRun || errors.pendingLaunchFailures <= 0) return false;
    final last = int.tryParse(await errors.backend.read(_key) ?? '') ?? 0;
    // Aynı gün içinde bir kez.
    return DateTime.now().millisecondsSinceEpoch - last > 86400000;
  }

  /// Öneriyi gösterir; kabul edilirse true.
  static Future<bool> offer(BuildContext context, ErrorJournal errors, String lang) async {
    if (!await shouldOffer(errors) || !context.mounted) return false;
    _shownThisRun = true;
    await errors.backend.write(_key, '${DateTime.now().millisecondsSinceEpoch}');
    if (!context.mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const ValueKey('feedback-crash-offer'),
        icon: const Icon(Icons.bug_report_rounded),
        title: Text(fbTx(lang, 'Report a problem')),
        content: Text(fbTx(lang, 'The app closed unexpectedly last time. Would you like to tell us what happened?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(fbTx(lang, 'Not now'))),
          FilledButton(
            key: const ValueKey('feedback-crash-yes'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(fbTx(lang, 'Report a problem')),
          ),
        ],
      ),
    );
    return ok == true;
  }
}

class FeedbackScreen extends StatefulWidget {
  final String lang, appName, appId;
  final bool kids;
  final FeedbackKind initialKind;
  final String? screenshot;
  final FeedbackQueue queue;

  const FeedbackScreen({
    super.key,
    required this.lang,
    required this.appName,
    this.appId = '',
    this.kids = false,
    this.initialKind = FeedbackKind.bug,
    this.screenshot,
    required this.queue,
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  late FeedbackKind _kind = widget.initialKind;
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _email = TextEditingController();
  bool _withShot = false;
  bool _withDevice = true;
  bool _sending = false;
  String? _error;

  String t(String en, [List<Object?> a = const []]) => fbTx(widget.lang, en, a);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final title = _title.text.trim();
    final email = _email.text.trim();
    if (title.isEmpty) {
      setState(() => _error = t('Please enter a title.'));
      return;
    }
    if (email.isNotEmpty && !FeedbackDraft.validEmail(email)) {
      setState(() => _error = t('Please enter a valid email address or leave it empty.'));
      return;
    }
    setState(() {
      _error = null;
      _sending = true;
    });
    final d = FeedbackDraft(
      kind: _kind,
      title: title.length > 120 ? title.substring(0, 120) : title,
      body: _body.text.length > 4000 ? _body.text.substring(0, 4000) : _body.text,
      email: widget.kids ? '' : email,
      app: widget.appName.length > 64 ? widget.appName.substring(0, 64) : widget.appName,
      appId: widget.appId,
      lang: widget.lang,
      kids: widget.kids,
      device: _withDevice ? feedbackDeviceInfo(context, widget.lang) : null,
      shot: _withShot ? widget.screenshot : null,
    );
    await widget.queue.add(d);
    final before = (await widget.queue.items()).length;
    final sent = before == 1 && await widget.queue.flush() == 1;
    if (!mounted) return;
    setState(() => _sending = false);
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        key: const ValueKey('feedback-thanks'),
        icon: const Icon(Icons.check_circle_rounded, size: 40),
        content: Text(
          sent ? t('Thanks! Your message has been sent.') : t('Thanks! Your message is saved and will be sent when you are online.'),
          textAlign: TextAlign.center,
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final device = feedbackDeviceInfo(context, widget.lang);
    final shot = widget.screenshot;
    return Scaffold(
      appBar: AppBar(title: Text(t('Send feedback'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              key: const ValueKey('feedback-form'),
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (k, label, icon) in [
                    (FeedbackKind.bug, t('Bug report'), Icons.bug_report_rounded),
                    (FeedbackKind.idea, t('Suggestion'), Icons.lightbulb_rounded),
                    (FeedbackKind.complaint, t('Complaint'), Icons.report_rounded),
                  ])
                    ChoiceChip(
                      key: ValueKey('feedback-kind-${k.name}'),
                      avatar: Icon(icon, size: 18),
                      label: Text(label),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ]),
                const SizedBox(height: 16),
                TextField(
                  key: const ValueKey('feedback-title'),
                  controller: _title,
                  maxLength: 120,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: t('Title'), border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('feedback-body'),
                  controller: _body,
                  maxLength: 4000,
                  minLines: 4,
                  maxLines: 10,
                  decoration: InputDecoration(labelText: t('Description'), border: const OutlineInputBorder(), alignLabelWithHint: true),
                ),
                if (!widget.kids) ...[
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('feedback-email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: InputDecoration(labelText: t('Your email so we can reply (optional)'), border: const OutlineInputBorder()),
                  ),
                ],
                const SizedBox(height: 8),
                if (shot != null)
                  CheckboxListTile(
                    key: const ValueKey('feedback-shot'),
                    contentPadding: EdgeInsets.zero,
                    value: _withShot,
                    onChanged: (v) => setState(() => _withShot = v ?? false),
                    title: Text(t('Attach a screenshot')),
                    secondary: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(base64Decode(shot), width: 44, height: 66, fit: BoxFit.cover, gaplessPlayback: true),
                    ),
                  ),
                CheckboxListTile(
                  key: const ValueKey('feedback-device'),
                  contentPadding: EdgeInsets.zero,
                  value: _withDevice,
                  onChanged: (v) => setState(() => _withDevice = v ?? false),
                  title: Text(t('Include app version and device info')),
                  subtitle: _withDevice
                      ? Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            t('What will be sent: {0}', [device.entries.map((e) => '${e.key} ${e.value}').join(' · ')]),
                            key: const ValueKey('feedback-device-summary'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 4),
                Text(t('Your message goes only to the developer. Do not write passwords or card numbers.'),
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, key: const ValueKey('feedback-error'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('feedback-send'),
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send_rounded),
                  label: Text(t('Send')),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
