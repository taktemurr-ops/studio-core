/// Sesli komut düğmesi ve mikrofon izni (EK6 madde 17).
///
/// Konuşma tanıma eklentisi motor paketinde durur ve [speechInput]'u atar;
/// böylece mikrofon izni yalnız sesli komutu olan merkezlerde gerekir.
/// Kullanıcı sesli komutu Erişilebilirlik ayarından açmadıkça mikrofon
/// hiç istenmez; açarken önce [VoiceGate.enable] neden gerektiğini anlatır.
library;

import 'package:flutter/material.dart';

import 'a11y.dart';
import 'extras.dart';
import 'xp_texts.dart';

class VoiceGate {
  /// Açıklama penceresi, ardından işletim sisteminin izin sorusu. Kullanıcı
  /// vazgeçer ya da izin vermezse false (ayar kapalı kalır).
  static Future<bool> enable(BuildContext context, String lang) async {
    if (!speechInput.available) return false;
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.mic_rounded),
        title: Text(xpTx('x_mic_title', lang)),
        content: Text(xpTx('x_mic_body', lang)),
        actions: [
          TextButton(
              key: const ValueKey('mic_no'),
              onPressed: () => Navigator.pop(c, false),
              child: Text(xpTx('x_not_now', lang))),
          FilledButton(
              key: const ValueKey('mic_go'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(xpTx('x_mic_go', lang))),
        ],
      ),
    );
    if (go != true) return false;
    final ok = await speechInput.prepare();
    if (!ok && context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(xpTx('x_mic_denied', lang))));
    }
    return ok;
  }
}

/// Oyun içi mikrofon düğmesi: yalnız sesli komut açıksa ve cihazda konuşma
/// tanıma varsa görünür. Duyulan cümle [VoiceCommandParser] ile çözülür ve
/// [onCommand]'a verilir; motor komutu yasal bir hamleye çevirir ve
/// yapabildiyse true döner. Olmazsa kısa bir "anlaşılmadı" notu gösterilir.
class VoiceButton extends StatefulWidget {
  final PlayExtras extras;
  final bool enabled;
  final bool Function(VoiceCommand cmd) onCommand;
  final double size;
  const VoiceButton({super.key, required this.extras, required this.onCommand, this.enabled = true, this.size = 44});

  /// Düğme bu oyunda gösterilir mi.
  static bool wanted(PlayExtras x) => x.prefs.voiceCommands && speechInput.available;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  bool _listening = false;

  Future<void> _go() async {
    if (_listening) return;
    final lang = widget.extras.lang;
    setState(() => _listening = true);
    String? heard;
    try {
      heard = await speechInput.listen(lang);
    } catch (_) {
      heard = null;
    }
    if (!mounted) return;
    setState(() => _listening = false);
    if (heard == null || heard.trim().isEmpty) return;
    final cmd = widget.extras.voice.parse(heard);
    if (cmd != null && widget.onCommand(cmd)) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      duration: const Duration(seconds: 2),
      content: Text(xpTx('x_voice_unknown', lang, {'t': heard.trim()})),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (!VoiceButton.wanted(widget.extras)) return const SizedBox.shrink();
    final lang = widget.extras.lang;
    final label = _listening ? xpTx('x_listening', lang) : xpTx('x_voice', lang);
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          key: const ValueKey('voice_btn'),
          shape: const CircleBorder(),
          color: _listening ? cs.error : Colors.black.withValues(alpha: 0.35),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.enabled ? _go : null,
            child: SizedBox.square(
              dimension: widget.size < widget.extras.minTarget ? widget.extras.minTarget : widget.size,
              child: Icon(_listening ? Icons.graphic_eq_rounded : Icons.mic_rounded, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
