import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/app/feedback.dart';
import 'package:studio_core/core/feedback_texts.dart';
import 'package:studio_core/core/save_store.dart';
import 'package:studio_core/core/strings.dart';
import 'package:studio_core/core/strings_phrases.dart';
import 'package:studio_core/core/telemetry.dart';

FeedbackDraft draft({String email = '', bool kids = false, String? shot, String title = 'Kart takıldı'}) => FeedbackDraft(
      kind: FeedbackKind.bug,
      title: title,
      body: 'Üçüncü elde kart oynanmadı.',
      email: email,
      app: 'Kart Oyunları',
      lang: 'tr',
      kids: kids,
      shot: shot,
    );

Future<void> pumpForm(WidgetTester t, {required String lang, required FeedbackQueue queue, Size size = const Size(393, 852), bool kids = false, String? shot}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    locale: Locale(lang),
    builder: (c, w) => Directionality(textDirection: const {'ar', 'fa', 'he', 'ur'}.contains(lang) ? TextDirection.rtl : TextDirection.ltr, child: w!),
    home: Builder(
      builder: (c) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(
              builder: (_) => FeedbackScreen(lang: lang, appName: 'Kart Oyunları', kids: kids, queue: queue, screenshot: shot),
            )),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ));
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  group('metinler (33 dil)', () {
    test('her satırda 31 çeviri; boş yok; Türkçe karşılığı var', () {
      expect(Strings.languages.length, 33);
      for (final e in kFeedbackPhrases.entries) {
        expect(e.value.length, kPhraseLanguages.length, reason: e.key);
        expect(e.value.every((s) => s.trim().isNotEmpty), isTrue, reason: e.key);
        expect(kFeedbackTr.containsKey(e.key), isTrue, reason: e.key);
        if (e.key.contains('{0}')) expect(e.value.every((s) => s.contains('{0}')), isTrue, reason: e.key);
      }
      expect(kFeedbackTr.keys.toSet(), kFeedbackPhrases.keys.toSet());
    });

    test('dil seçimi ve yer tutucu', () {
      expect(fbTx('tr', 'Send feedback'), 'Geri bildirim gönder');
      expect(fbTx('en', 'Send feedback'), 'Send feedback');
      expect(fbTx('ar', 'Send'), 'إرسال');
      expect(fbTx('ja', 'Send'), '送信');
      expect(fbTx('tl', 'Send'), 'Ipadala'); // takma ad
      expect(fbTx('tr', 'What will be sent: {0}', ['x']), 'Gönderilecek bilgi: x');
      for (final l in Strings.languages) {
        expect(fbTx(l, 'Report a problem'), isNotEmpty);
      }
    });
  });

  group('taslak ve kuyruk', () {
    test('çocukta e-posta gönderilmez; büyük görüntü düşer', () {
      expect(draft(email: 'a@example.com').toJson()['email'], 'a@example.com');
      expect(draft(email: 'a@example.com', kids: true).toJson().containsKey('email'), isFalse);
      expect(draft(kids: true).toJson()['kids'], isTrue);
      expect(draft(shot: 'x' * (FeedbackDraft.maxShot + 1)).toJson().containsKey('shot'), isFalse);
      expect(draft(shot: 'abc').toJson()['shot'], 'abc');
      expect(FeedbackDraft.validEmail('oyuncu@example.com'), isTrue);
      expect(FeedbackDraft.validEmail('oyuncu@'), isFalse);
    });

    test('çevrimdışı: kuyrukta bekler, bağlanınca sırayla gider; en çok 10', () async {
      final be = MemoryBackend();
      var online = false;
      final sent = <Map<String, Object?>>[];
      final q = FeedbackQueue(be, transport: (d) async {
        if (online) sent.add(d);
        return online;
      });
      await q.add(draft(title: 'bir', shot: 'aaa'));
      expect(await q.flush(), 0);
      await q.add(draft(title: 'iki', shot: 'bbb'));
      final l = await q.items();
      expect(l.map((e) => e['title']), ['bir', 'iki']);
      expect(l.first.containsKey('shot'), isFalse); // yalnızca en yenisinin görüntüsü saklanır
      online = true;
      expect(await q.flush(), 1);
      expect(await q.flush(), 1);
      expect(await q.flush(), 0);
      expect(sent.map((e) => e['title']), ['bir', 'iki']);
      for (var i = 0; i < 12; i++) {
        await q.add(draft(title: 'm$i'));
      }
      expect((await q.items()).length, FeedbackQueue.maxItems);
      expect((await q.items()).first['title'], 'm2');
    });
  });

  group('form', () {
    for (final (lang, size) in [('tr', const Size(393, 852)), ('ar', const Size(393, 852)), ('ja', const Size(1280, 800)), ('en', const Size(360, 640))]) {
      testWidgets('$lang ${size.width.toInt()}×${size.height.toInt()}: gönderilir, teşekkür gösterilir', (t) async {
        Map<String, Object?>? got;
        final q = FeedbackQueue(MemoryBackend(), transport: (d) async {
          got = d;
          return true;
        });
        await pumpForm(t, lang: lang, queue: q, size: size, shot: base64Encode(_png));
        expect(find.byKey(const ValueKey('feedback-email')), findsOneWidget);
        expect(find.byKey(const ValueKey('feedback-device-summary')), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('feedback-kind-idea')));
        await t.ensureVisible(find.byKey(const ValueKey('feedback-title')));
        await t.enterText(find.byKey(const ValueKey('feedback-title')), 'Gece modu');
        await t.ensureVisible(find.byKey(const ValueKey('feedback-body')));
        await t.enterText(find.byKey(const ValueKey('feedback-body')), 'Koyu tema olsun.');
        await t.ensureVisible(find.byKey(const ValueKey('feedback-email')));
        await t.enterText(find.byKey(const ValueKey('feedback-email')), 'oyuncu@example.com');
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pumpAndSettle();
        final shotBox = find.descendant(of: find.byKey(const ValueKey('feedback-shot')), matching: find.byType(Checkbox));
        await t.ensureVisible(shotBox);
        await t.pumpAndSettle();
        await t.tap(shotBox);
        await t.pump();
        expect(t.widget<Checkbox>(shotBox).value, isTrue);
        await t.ensureVisible(find.byKey(const ValueKey('feedback-send')));
        await t.tap(find.byKey(const ValueKey('feedback-send')));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('feedback-thanks')), findsOneWidget);
        expect(find.text(fbTx(lang, 'Thanks! Your message has been sent.')), findsOneWidget);
        expect(t.takeException(), isNull);
        expect(got!['kind'], 'idea');
        expect(got!['title'], 'Gece modu');
        expect(got!['email'], 'oyuncu@example.com');
        expect(got!['app'], 'Kart Oyunları');
        expect((got!['device'] as Map)['appLang'], lang);
        expect(got!['shot'], isNotNull);
        await t.tap(find.text('OK'));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('feedback-form')), findsNothing);
      });
    }

    testWidgets('başlıksız ve geçersiz e-posta uyarılır; çevrimdışı mesaj kaydedilir', (t) async {
      final be = MemoryBackend();
      final q = FeedbackQueue(be, transport: (_) async => false);
      await pumpForm(t, lang: 'tr', queue: q);
      await t.ensureVisible(find.byKey(const ValueKey('feedback-send')));
      await t.tap(find.byKey(const ValueKey('feedback-send')));
      await t.pump();
      expect(find.text('Lütfen bir başlık yaz.'), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('feedback-title')));
        await t.enterText(find.byKey(const ValueKey('feedback-title')), 'Ses yok');
      await t.ensureVisible(find.byKey(const ValueKey('feedback-email')));
        await t.enterText(find.byKey(const ValueKey('feedback-email')), 'adres');
      await t.ensureVisible(find.byKey(const ValueKey('feedback-send')));
      await t.tap(find.byKey(const ValueKey('feedback-send')));
      await t.pump();
      expect(find.text('Geçerli bir e-posta adresi yaz ya da boş bırak.'), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('feedback-email')));
        await t.enterText(find.byKey(const ValueKey('feedback-email')), '');
      // Cihaz bilgisi kapatılabilir.
      await t.ensureVisible(find.byKey(const ValueKey('feedback-device')));
      await t.tap(find.byKey(const ValueKey('feedback-device')));
      await t.pump();
      expect(find.byKey(const ValueKey('feedback-device-summary')), findsNothing);
      await t.ensureVisible(find.byKey(const ValueKey('feedback-send')));
      await t.tap(find.byKey(const ValueKey('feedback-send')));
      await t.pumpAndSettle();
      expect(find.text('Teşekkürler! Mesajın kaydedildi, internete bağlanınca gönderilecek.'), findsOneWidget);
      final l = await q.items();
      expect(l.single['title'], 'Ses yok');
      expect(l.single.containsKey('device'), isFalse);
    });

    testWidgets('çocuk uygulaması: e-posta alanı yok', (t) async {
      await pumpForm(t, lang: 'tr', queue: FeedbackQueue(MemoryBackend(), transport: (_) async => true), kids: true);
      expect(find.byKey(const ValueKey('feedback-email')), findsNothing);
      expect(find.byKey(const ValueKey('feedback-title')), findsOneWidget);
    });
  });

  group('çökme sonrası öneri', () {
    testWidgets('önceki açılış yarıda kaldıysa bir kez sorulur', (t) async {
      FeedbackCrashPrompt.debugReset();
      final errors = ErrorJournal(MemoryBackend())..pendingLaunchFailures = 1;
      final clean = ErrorJournal(MemoryBackend());
      expect(await FeedbackCrashPrompt.shouldOffer(clean), isFalse);
      bool? answer;
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async => answer = await FeedbackCrashPrompt.offer(c, errors, 'tr'),
            child: const Text('go'),
          ),
        ),
      ));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('feedback-crash-offer')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('feedback-crash-yes')));
      await t.pumpAndSettle();
      expect(answer, isTrue);
      expect(await FeedbackCrashPrompt.shouldOffer(errors), isFalse);
    });
  });
}

// 1×1 PNG
const _png = [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
  0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0, 0x1F, 0x00, 0x05, 0x00,
  0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];
