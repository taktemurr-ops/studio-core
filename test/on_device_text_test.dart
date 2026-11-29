import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/core/on_device_text.dart';

class _Fake implements OnDeviceTextProvider {
  @override
  ModelState state = ModelState.absent;
  String? last;
  @override
  int get modelBytes => 1;
  @override
  Future<bool> download({void Function(double progress)? progress}) async {
    progress?.call(1);
    state = ModelState.ready;
    return true;
  }

  @override
  Future<void> remove() async => state = ModelState.absent;
  @override
  Stream<String> generate(String prompt, {int maxTokens = 256, double temperature = 0.7}) {
    last = prompt;
    return Stream.fromIterable(['Bir ', 'varmış']);
  }
}

void main() {
  tearDown(() {
    OnDeviceText.provider = null;
    OnDeviceText.onReport = null;
  });

  test('paket yoksa gizli; model yoksa yalnız indirme önerilir; çocuk modunda kapalı', () async {
    expect(OnDeviceText.canOffer(kids: false), isFalse);
    expect(await OnDeviceText.generate('x', kids: false).toList(), isEmpty);
    final f = _Fake();
    OnDeviceText.provider = f;
    expect(OnDeviceText.canOffer(kids: false), isTrue);
    expect(OnDeviceText.usable(kids: false), isFalse);
    await f.download();
    expect(OnDeviceText.usable(kids: false), isTrue);
    expect(OnDeviceText.usable(kids: true), isFalse);
    expect(OnDeviceText.canOffer(kids: true), isFalse);
    expect(await OnDeviceText.generate('x', kids: true).toList(), isEmpty);
    expect((await OnDeviceText.generate('masal', kids: false).toList()).join(), 'Bir varmış');
    await f.remove();
    expect(OnDeviceText.usable(kids: false), isFalse);
  });

  test('istem sınırı ve içerik bildirimi', () async {
    final f = _Fake()..state = ModelState.ready;
    OnDeviceText.provider = f;
    await OnDeviceText.generate('a\u0000b${'x' * 3000}', kids: false).toList();
    expect(f.last!.length, 2000);
    expect(f.last!.startsWith('ab'), isTrue);
    String? reason;
    OnDeviceText.onReport = (p, o, r) async => reason = r;
    await OnDeviceText.report('p', 'o', 'uygunsuz');
    expect(reason, 'uygunsuz');
  });
}
