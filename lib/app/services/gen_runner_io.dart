import 'dart:async';
import 'dart:io' show Platform;
import 'dart:isolate';

import '../../core/game_rules.dart';
import '../../core/level_plan.dart';
import 'level_prefetch.dart';

/// Telefon/tablet: bölüm üretimi (çözücüyle doğrulama) ayrı iş parçacığında,
/// ekran donmaz. Testlerde ve gönderilemeyen kurallarda doğrudan üretilir.
Future<GeneratedLevel> runBuild(GameRules rules, LevelSpec spec) async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return rules.build(spec);
  try {
    return await Isolate.run(() => rules.build(spec));
  } on ArgumentError {
    return rules.build(spec);
  }
}

/// Sonraki bölümü önceden üretmek için ayrı bir iş parçacığı başlatır.
/// Ana iş parçacığında asla üretmez (ekranı dondurmamak için): kurallar
/// gönderilemezse ya da testte/iş parçacığı yoksa null döner.
PrefetchJob? startBackgroundBuild(GameRules rules, LevelSpec spec, {bool inTests = false}) {
  if (!inTests && Platform.environment.containsKey('FLUTTER_TEST')) return null;
  final port = RawReceivePort();
  final done = Completer<GeneratedLevel>();
  Isolate? iso;
  var cancelled = false;
  void finish(Object? e, [GeneratedLevel? g]) {
    port.close();
    if (done.isCompleted) return;
    if (g != null) {
      done.complete(g);
    } else {
      done.completeError(e ?? StateError('background build stopped'));
    }
  }

  port.handler = (Object? msg) {
    if (msg is GeneratedLevel) {
      finish(null, msg);
    } else {
      finish(msg is List && msg.isNotEmpty ? StateError('${msg.first}') : StateError('background build failed'));
    }
  };
  Isolate.spawn<(SendPort, GameRules, LevelSpec)>(_buildEntry, (port.sendPort, rules, spec),
          onExit: port.sendPort, onError: port.sendPort, errorsAreFatal: true)
      .then((i) {
    iso = i;
    if (cancelled) i.kill(priority: Isolate.immediate);
  }, onError: (Object e) => finish(e));
  // Hata olarak tamamlanan gelecek beklenmezse işlenmemiş hata sayılmasın.
  done.future.ignore();
  return PrefetchJob(done.future, () {
    cancelled = true;
    iso?.kill(priority: Isolate.immediate);
    finish(StateError('cancelled'));
  });
}

void _buildEntry((SendPort, GameRules, LevelSpec) m) {
  final (port, rules, spec) = m;
  Isolate.exit(port, rules.build(spec));
}
