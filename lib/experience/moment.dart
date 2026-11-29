/// En iyi anı paylaş (EK6 madde 12): oyun alanının son 10 saniyesi kısa bir
/// GIF olarak ve skor kartı görseli olarak sistem paylaşımıyla gönderilir.
///
/// Kayıt yalnızca bellekte, küçük çözünürlükte (en çok 240 px genişlik,
/// saniyede 4 kare, 40 kare) tutulur; paylaşılmazsa hiçbir yere yazılmaz.
/// Ekranın yalnızca oyun alanı (RepaintBoundary) yakalanır: bildirimler,
/// klavye ya da başka uygulama görüntüsü giremez.
library;

import 'dart:collection';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'gif.dart';

class MomentRecorder {
  final GlobalKey boundaryKey = GlobalKey(debugLabel: 'moment');
  final int fps;
  final int seconds;
  final double maxWidth;
  final Queue<GifFrame> _frames = Queue();
  final Stopwatch _since = Stopwatch();
  bool _running = false;
  bool _busy = false;

  MomentRecorder({this.fps = 4, this.seconds = 10, this.maxWidth = 240});

  int get capacity => fps * seconds;
  int get frameCount => _frames.length;
  bool get running => _running;

  /// Zamanlayıcı kullanılmaz: kareler, oyun zaten bir kare çizdiğinde
  /// ([maybeCapture]) en çok saniyede [fps] kez alınır. Böylece duran
  /// ekran için ek çizim ya da pil tüketimi olmaz.
  void start() {
    _running = true;
    _since.start();
  }

  void stop() {
    _running = false;
    _since.stop();
  }

  void clear() => _frames.clear();

  void dispose() {
    stop();
    clear();
  }

  /// Çizilen her karenin sonunda çağrılır; süresi geldiyse yakalar.
  void maybeCapture() {
    if (!_running || _busy) return;
    if (_frames.isNotEmpty && _since.elapsedMilliseconds < 1000 ~/ fps) return;
    _since
      ..reset()
      ..start();
    capture();
  }

  /// Bir kare yakalar (zamanlayıcı çağırır; testler doğrudan çağırabilir).
  Future<void> capture() async {
    if (_busy) return;
    final ro = boundaryKey.currentContext?.findRenderObject();
    if (ro is! RenderRepaintBoundary || !ro.hasSize || ro.size.width < 1) return;
    _busy = true;
    try {
      final ratio = (maxWidth / ro.size.width).clamp(0.05, 1.0);
      final img = await ro.toImage(pixelRatio: ratio);
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      final w = img.width, h = img.height;
      img.dispose();
      if (data == null) return;
      add(GifFrame(w, h, data.buffer.asUint8List()));
    } catch (_) {
      // Yakalama başarısızsa (ör. arka planda) sessizce geç.
    } finally {
      _busy = false;
    }
  }

  void add(GifFrame f) {
    // Boyut değişince (döndürme) eski kareler atılır: GIF tek boyutludur.
    if (_frames.isNotEmpty && (_frames.last.width != f.width || _frames.last.height != f.height)) _frames.clear();
    _frames.addLast(f);
    while (_frames.length > capacity) {
      _frames.removeFirst();
    }
  }

  /// Son anların GIF'i; kare yoksa null.
  Uint8List? gif() {
    if (_frames.isEmpty) return null;
    return GifEncoder.encode(_frames.toList(), delayCs: 100 ~/ fps);
  }
}

/// Oyun alanını sarar; [recorder] buradan yakalar.
class MomentCapture extends StatefulWidget {
  final MomentRecorder recorder;
  final bool enabled;
  final Widget child;
  const MomentCapture({super.key, required this.recorder, required this.child, this.enabled = true});

  @override
  State<MomentCapture> createState() => _MomentCaptureState();
}

class _MomentCaptureState extends State<MomentCapture> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.enabled) {
      widget.recorder.start();
      SchedulerBinding.instance.addPostFrameCallback(_onFrame);
    }
  }

  // Kare sonu geri çağrısı yeni kare istemez (pumpAndSettle ve pil dostu).
  void _onFrame(Duration _) {
    if (!mounted) return;
    widget.recorder.maybeCapture();
    SchedulerBinding.instance.addPostFrameCallback(_onFrame);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (!widget.enabled) return;
    s == AppLifecycleState.resumed ? widget.recorder.start() : widget.recorder.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.recorder.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(key: widget.recorder.boundaryKey, child: widget.child);
}

/// Bir widget'ı PNG'ye çevirir (skor kartı).
Future<Uint8List?> renderPng(GlobalKey key, {double pixelRatio = 2}) async {
  final ro = key.currentContext?.findRenderObject();
  if (ro is! RenderRepaintBoundary) return null;
  final img = await ro.toImage(pixelRatio: pixelRatio);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return data?.buffer.asUint8List();
}
