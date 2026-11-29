import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/core/privacy_mode.dart';
import 'package:studio_core/core/privacy_texts.dart';
import 'package:studio_core/core/strings.dart';
import 'package:studio_core/online/online.dart' as net;
import 'package:studio_core/online/online_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => PrivacyMode.debugSet(false));

  test('33 dilde metin', () {
    for (final e in kPrivacyTx.entries) {
      expect(e.value.length, Strings.languages.length, reason: e.key);
    }
  });

  test('şifreli yedek: aç/kapa, yanlış parola, bozuk veri, her seferinde farklı', () async {
    final blobs = {'oyun-a': '{"level":12}', 'oyun-b': 'ğüşİ 中文 العربية'};
    final a = await sealBackup(blobs, 'gizli parola', iterations: 2000);
    final b = await sealBackup(blobs, 'gizli parola', iterations: 2000);
    expect(isSealed(a), isTrue);
    expect(a, isNot(b), reason: 'rastgele tuz ve nonce');
    expect(a.contains('level'), isFalse);
    expect(await openBackup(a, 'gizli parola', iterations: 2000), blobs);
    expect(await openBackup(a, 'yanlış parola', iterations: 2000), isNull);
    final broken = '${a.substring(0, a.length - 6)}AAAAAA';
    expect(await openBackup(broken, 'gizli parola', iterations: 2000), isNull);
    expect(await openBackup('SB1.xx', 'p'), isNull);
    expect(await openBackup('düz metin', 'p'), isNull);
  });

  test('yalnız bu cihazda: kalıcı, çevrimiçi katman kapanır', () async {
    expect(await PrivacyMode.load(), isFalse);
    await PrivacyMode.setDeviceOnly(true);
    expect((await SharedPreferences.getInstance()).getBool('privacy.device_only'), isTrue);
    final server = net.MemoryServer();
    Online.instance.useBackend(net.MemoryBackend(server, 'ben'));
    expect(Online.instance.available, isFalse);
    await PrivacyMode.setDeviceOnly(false);
    expect(Online.instance.available, isTrue);
  });

  test('uçtan uca şifreli taşıma: sunucu düz veri görmez, parola sorulur', () async {
    final server = net.MemoryServer();
    final old = net.MemoryBackend(server, 'eski');
    await old.signIn();
    Online.instance.useBackend(old);
    Map<String, String>? imported;
    Online.instance.exportAll = () async => {'oyun-a': 'GIZLI-KAYIT'};
    Online.instance.importAll = (b) async => imported = b;
    final code = await Online.instance.createTransfer(password: 'uzun parola 1');
    expect(code, isNotNull);
    final stored = server.transfers[code]!.$2;
    expect(stored.keys, ['sealed']);
    expect(stored.values.single.contains('GIZLI'), isFalse);

    final fresh = net.MemoryBackend(server, 'yeni');
    await fresh.signIn();
    Online.instance.useBackend(fresh);
    await expectLater(Online.instance.claimTransfer(code!), throwsA(isA<TransferNeedsPassword>()));
    await expectLater(
      Online.instance.claimTransfer(code, password: 'yanlış parola'),
      throwsA(isA<TransferNeedsPassword>().having((e) => e.wrong, 'wrong', isTrue)),
    );
    expect(await Online.instance.claimTransfer(code, password: 'uzun parola 1'), isTrue);
    expect(imported, {'oyun-a': 'GIZLI-KAYIT'});

    // Parolasız taşıma eskisi gibi çalışır.
    Online.instance.useBackend(old);
    final plain = await Online.instance.createTransfer();
    Online.instance.useBackend(fresh);
    imported = null;
    expect(await Online.instance.claimTransfer(plain!), isTrue);
    expect(imported, {'oyun-a': 'GIZLI-KAYIT'});
  });
}
