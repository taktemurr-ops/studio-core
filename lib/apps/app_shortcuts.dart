/// Ana ekran kısayolları (Android uygulama kısayolları / iOS Hızlı İşlemler):
/// simgeye uzun basınca sık kullanılan araçlar listelenir ve doğrudan açılır.
/// Sıra: favoriler, son kullanılanlar, öne çıkanlar (en çok 4).
library;

import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

import 'app_config.dart';

const kShortcutPrefix = 'tool:';
const kMaxShortcuts = 4;

/// Kısayola konacak araç kimlikleri (saf; testte doğrudan denenir).
List<String> pickShortcutTools(AppHubConfig config, Iterable<String> favorites, Iterable<String> recent) {
  final known = {for (final t in config.tools) t.id};
  final out = <String>[];
  for (final id in [...favorites, ...recent, ...config.featured, ...config.tools.map((t) => t.id)]) {
    if (known.contains(id) && !out.contains(id)) out.add(id);
    if (out.length == kMaxShortcuts) break;
  }
  return out;
}

/// Kısayol türünden araç kimliği; kısayol bu uygulamanın değilse null.
String? toolFromShortcut(String? type) =>
    type != null && type.startsWith(kShortcutPrefix) ? type.substring(kShortcutPrefix.length) : null;

class AppShortcuts {
  AppShortcuts._();
  static bool _init = false;

  static bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Kısayolları yazar; [onOpen] kısayolla açılışta araç kimliğiyle çağrılır.
  static Future<void> install(List<(String id, String title)> tools, void Function(String id) onOpen) async {
    if (!supported) return;
    const qa = QuickActions();
    try {
      if (!_init) {
        _init = true;
        await qa.initialize((type) {
          final id = toolFromShortcut(type);
          if (id != null) onOpen(id);
        });
      }
      await qa.setShortcutItems([
        for (final t in tools) ShortcutItem(type: '$kShortcutPrefix${t.$1}', localizedTitle: t.$2),
      ]);
    } catch (_) {
      // Eklenti yoksa (test, eski başlatıcı) sessizce geç.
    }
  }
}

/// Asistan / Siri / bağlantıyla gelen araç kimliği. Biçimler:
/// "/tool/<id>" (Flutter derin bağlantı yolu, ör. studioapps://open/tool/uyg-hesap-makinesi)
/// ya da "tool:<id>" (iOS App Shortcuts'un bıraktığı bekleyen istek).
String? toolFromRoute(String? route) {
  if (route == null || route.isEmpty) return null;
  final t = toolFromShortcut(route);
  if (t != null) return t;
  final u = Uri.tryParse(route);
  if (u == null) return null;
  final seg = u.pathSegments;
  final i = seg.indexOf('tool');
  if (i >= 0 && i + 1 < seg.length && RegExp(r'^[a-z0-9-]{3,64}$').hasMatch(seg[i + 1])) return seg[i + 1];
  final f = u.queryParameters['feature'];
  return f != null && RegExp(r'^[a-z0-9-]{3,64}$').hasMatch(f) ? f : null;
}

/// iOS App Shortcuts (Siri) isteği SharedPreferences'a 'pending_tool' olarak bırakır.
const kPendingToolKey = 'pending_tool';
