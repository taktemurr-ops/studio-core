// Merkezde (MaterialApp bir ProviderScope içinde değil) rota başına
// ProviderScope ile açılan oyun ekranlarının içinden yapılan push, kök
// Navigator'a eklenen yeni rotada da aynı kapsamı görmeli; yoksa Consumer
// ekranlar "Bad state: No ProviderScope found" ile çöker (Crashlytics).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/app/app_state.dart';
import 'package:studio_core/app/game_api.dart';
import 'package:studio_core/app/hub.dart';
import 'package:studio_core/app/scoped_route.dart';
import 'package:studio_core/app/screens/collection.dart';
import 'package:studio_core/app/screens/profile.dart';
import 'package:studio_core/app/services/ads.dart';
import 'package:studio_core/app/services/audio.dart';
import 'package:studio_core/app/services/prefs_backend.dart';
import 'package:studio_core/app/services/purchases.dart';
import 'package:studio_core/app/studio_look.dart';
import 'package:studio_core/core/telemetry.dart';

import 'sample_rules.dart';

final _word = Provider<String>((ref) => 'kök');

/// Merkezdeki gibi: rota kendi ProviderScope'uyla itilir.
class _GamePage extends StatelessWidget {
  final bool scoped;
  const _GamePage({required this.scoped});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: TextButton(
          onPressed: () {
            Widget page(BuildContext _) => Consumer(builder: (c, ref, _) => Text('alt:${ref.watch(_word)}'));
            Navigator.push(context, scoped ? scopedRoute<void>(context, page) : MaterialPageRoute<void>(builder: page));
          },
          child: const Text('kısayol'),
        ),
      );
}

Widget _hub({required bool scoped}) => MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProviderScope(
                  overrides: [_word.overrideWithValue('oyun')],
                  child: _GamePage(scoped: scoped),
                ),
              ),
            ),
            child: const Text('oyunu aç'),
          ),
        ),
      ),
    );

GameConfig _game() => GameConfig(
      gameId: 'oyun-blok',
      title: const ['Blok Bulmaca', 'Block Puzzle'],
      tagline: const ['Kısa açıklama', 'Short tagline'],
      seedColor: Colors.teal,
      icon: Icons.extension,
      rules: BlockRules(),
      buildPlay: (_) => const SizedBox(),
      tutorial: const [],
    );

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({'hub.consent': 'granted'});
  final backend = await PrefsBackend.create();
  final s = HubServices(
    backend: backend,
    errors: ErrorJournal(backend),
    analytics: AnalyticsQueue(backend),
    emergency: EmergencyConfig(),
    perf: PerformanceMonitor(),
    ads: NoAdsService(),
    purchases: NoPurchaseService(),
    audio: AudioService(),
  );
  await s.loadShared();
  final st = await s.stateFor(_game());
  st.save.language = 'tr';
  st.startup = null;
  return st;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  testWidgets('kapsam yoksa keepScope çocuğu aynen döndürür', (tester) async {
    late Widget out;
    const child = Text('x');
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) {
        out = keepScope(c, child);
        return out;
      }),
    ));
    expect(identical(out, child), isTrue);
  });

  testWidgets('düz push merkezde kapsam dışına düşer (hatanın kendisi)', (tester) async {
    await tester.pumpWidget(_hub(scoped: false));
    await tester.tap(find.text('oyunu aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kısayol'));
    await tester.pump();
    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('scopedRoute ile açılan rota oyunun kapsamını görür', (tester) async {
    await tester.pumpWidget(_hub(scoped: true));
    await tester.tap(find.text('oyunu aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kısayol'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('alt:oyun'), findsOneWidget);
  });

  testWidgets('merkezde ProfileScreen kısayolu (Koleksiyon) çökmeden açılır', (tester) async {
    final st = (await tester.runAsync(_state))!;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final look = StudioLook.fromSeed(Colors.teal);
    await tester.pumpWidget(MaterialApp(
      theme: buildStudioTheme(look),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProviderScope(
                  overrides: [appStateProvider.overrideWith((ref) => st)],
                  child: const Scaffold(body: ProfileScreen()),
                ),
              ),
            ),
            child: const Text('profil'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('profil'));
    await _settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
    final shortcut = find.text(st.t('collection')).last;
    await tester.ensureVisible(shortcut);
    await _settle(tester);
    await tester.tap(shortcut);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(CollectionScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
