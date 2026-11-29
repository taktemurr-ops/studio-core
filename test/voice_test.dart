// Sesli komut: izin açıklaması, mikrofon düğmesi ve komutun motora gidişi.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/experience/a11y.dart';
import 'package:studio_core/experience/extras.dart';
import 'package:studio_core/experience/prefs.dart';
import 'package:studio_core/experience/voice.dart';
import 'package:studio_core/experience/xp_texts.dart';

class _FakeSpeech implements SpeechInput {
  bool granted;
  String heard;
  int prepared = 0;
  _FakeSpeech({this.granted = true, this.heard = 'kupa yedi at'});
  @override
  bool get available => true;
  @override
  Future<bool> prepare() async {
    prepared++;
    return granted;
  }

  @override
  Future<String?> listen(String lang) async => heard;
}

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  tearDown(() => speechInput = const _Off());

  testWidgets('açıklama: "Şimdi değil" izin istemez, "Devam" ister', (t) async {
    final f = _FakeSpeech();
    speechInput = f;
    bool? result;
    await t.pumpWidget(_host(Builder(
        builder: (c) => TextButton(onPressed: () async => result = await VoiceGate.enable(c, 'tr'), child: const Text('aç')))));
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    expect(find.text(xpTx('x_mic_title', 'tr')), findsOneWidget);
    expect(find.textContaining('Ses kaydedilmez'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('mic_no')));
    await t.pumpAndSettle();
    expect(result, isFalse);
    expect(f.prepared, 0);
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mic_go')));
    await t.pumpAndSettle();
    expect(result, isTrue);
    expect(f.prepared, 1);
  });

  testWidgets('izin verilmezse ayar kapalı kalır ve not gösterilir', (t) async {
    speechInput = _FakeSpeech(granted: false);
    bool? result;
    await t.pumpWidget(_host(Builder(
        builder: (c) => TextButton(onPressed: () async => result = await VoiceGate.enable(c, 'en'), child: const Text('on')))));
    await t.tap(find.text('on'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('mic_go')));
    await t.pumpAndSettle();
    expect(result, isFalse);
    expect(find.text(xpTx('x_mic_denied', 'en')), findsOneWidget);
  });

  testWidgets('düğme yalnız ayar açıkken görünür; komut motora gider', (t) async {
    speechInput = _FakeSpeech();
    VoiceCommand? got;
    final off = PlayExtras(lang: 'tr', prefs: PlayPrefs());
    await t.pumpWidget(_host(VoiceButton(extras: off, onCommand: (c) => true)));
    expect(find.byKey(const ValueKey('voice_btn')), findsNothing);
    final on = PlayExtras(lang: 'tr', prefs: PlayPrefs(voiceCommands: true));
    await t.pumpWidget(_host(VoiceButton(
        extras: on,
        onCommand: (c) {
          got = c;
          return true;
        })));
    expect(find.bySemanticsLabel(xpTx('x_voice', 'tr')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('voice_btn')));
    await t.pumpAndSettle();
    expect(got?.toString(), 'play hearts 7');
  });

  testWidgets('anlaşılmayan cümlede kısa not', (t) async {
    speechInput = _FakeSpeech(heard: 'merhaba dünya');
    final on = PlayExtras(lang: 'tr', prefs: PlayPrefs(voiceCommands: true));
    await t.pumpWidget(_host(VoiceButton(extras: on, onCommand: (c) => true)));
    await t.tap(find.byKey(const ValueKey('voice_btn')));
    await t.pumpAndSettle();
    expect(find.textContaining('merhaba dünya'), findsOneWidget);
  });
}

class _Off implements SpeechInput {
  const _Off();
  @override
  bool get available => false;
  @override
  Future<bool> prepare() async => false;
  @override
  Future<String?> listen(String lang) async => null;
}
