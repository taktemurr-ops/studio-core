import '../../core/game_rules.dart';
import '../../core/level_plan.dart';
import 'level_prefetch.dart';

/// Web: iş parçacığı yok, bölüm doğrudan üretilir.
Future<GeneratedLevel> runBuild(GameRules rules, LevelSpec spec) async => rules.build(spec);

/// Web'de iş parçacığı yok: önceden üretim yapılmaz (ekran donmasın).
PrefetchJob? startBackgroundBuild(GameRules rules, LevelSpec spec, {bool inTests = false}) => null;
