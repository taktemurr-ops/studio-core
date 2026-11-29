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
