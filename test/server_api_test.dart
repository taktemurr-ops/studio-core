import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/app/services/purchases.dart';
import 'package:studio_core/core/monetization.dart';
import 'package:studio_core/core/save_data.dart';
import 'package:studio_core/online/online.dart';
import 'package:studio_core/online/online_service.dart';
import 'package:studio_core/online/server_api.dart';

class _Svc implements PurchaseService {
  bool inited = false, disposed = false;
  @override
  bool get available => true;
  @override
  List<StoreProduct> get products => const [StoreProduct('remove_ads', '1 ₺')];
  @override
  Future<void> init(void Function(PurchaseEvent e) onEvent) async => inited = true;
  @override
  Future<bool> buy(String productId) async => true;
  @override
  Future<void> restore() async {}
  @override
  void dispose() => disposed = true;
}

void main() {
  tearDown(() {
    ServerApi.debugUse(null);
    ServerApi.debugRevoked = null;
  });

  group('ServerApi', () {
    test('yapılandırma yoksa kapalı: çağrı null (eski yol)', () async {
      expect(ServerApi.enabled, isFalse);
      expect(ServerApi.purchasesEnabled, isFalse);
      expect(await ServerApi.call('scoreSubmit', {'board': 'x', 'score': 1}), isNull);
      expect(await ServerApi.verifyPurchase(platform: 'google', productId: 'remove_ads', token: 't'), isNull);
    });

    test('işlev dağıtılmamış (not-found / unavailable): null, ret: ServerRejected', () async {
      ServerApi.debugUse((name, data) async => throw const ServerRejected('not-found'));
      expect(await ServerApi.call('scoreSubmit', const {}), isNull);
      ServerApi.debugUse((name, data) async => throw const ServerRejected('unavailable'));
      expect(await ServerApi.call('scoreSubmit', const {}), isNull);
      ServerApi.debugUse((name, data) async => throw const ServerRejected('resource-exhausted'));
      expect(() => ServerApi.call('scoreSubmit', const {}), throwsA(isA<ServerRejected>()));
    });

    test('satın alma: sunucunun yanıtı geçerlilik; ret = geçersiz; yok = yerel denetim', () async {
      final seen = <String, Object?>{};
      ServerApi.debugUse((name, data) async {
        seen.addAll(data);
        return {'valid': data['token'] == 'iyi', 'state': 'valid'};
      });
      expect(await ServerApi.verifyPurchase(platform: 'samsung', pkg: 'com.ornek', productId: 'remove_ads', token: 'iyi'), isTrue);
      expect(seen['platform'], 'samsung');
      expect(seen['pkg'], 'com.ornek');
      expect(seen.containsKey('userId'), isFalse);
      expect(await ServerApi.verifyPurchase(platform: 'amazon', productId: 'remove_ads', token: 'kotu', userId: 'u1'), isFalse);
      expect(seen['userId'], 'u1');
      ServerApi.debugUse((name, data) async => throw const ServerRejected('invalid-argument'));
      expect(await ServerApi.verifyPurchase(platform: 'google', productId: 'remove_ads', token: 'x'), isFalse);
      ServerApi.debugUse((name, data) async => throw const ServerRejected('not-found'));
      expect(await ServerApi.verifyPurchase(platform: 'google', productId: 'remove_ads', token: 'x'), isNull);
    });
  });

  group('lig puanı ve hediye sunucu yolu', () {
    late MemoryServer server;
    setUp(() async {
      server = MemoryServer();
      ServerApi.debugRevoked = () async => const [];
      Online.instance.useBackend(MemoryBackend(server, 'ben'));
      Online.instance.profile = null;
      expect(await Online.instance.start(), isTrue);
    });

    test('maç sonucu: puanı sunucu verir, istemci Elo hesaplamaz', () async {
      final calls = <String>[];
      ServerApi.debugUse((name, data) async {
        calls.add('$name ${data['matchId']} ${(data['outcome'] as num).toInt()}');
        return {'status': 'rated', 'rating': 1037};
      });
      await Online.instance.applyResult('oyun-xox', [1000], 1, matchId: 'm1');
      expect(calls, ['matchResult m1 1']);
      expect(Online.instance.profile!.ratingFor('oyun-xox'), 1037);
    });

    test('sunucu reddederse puan değişmez; işlev yoksa eski Elo yolu', () async {
      ServerApi.debugUse((name, data) async => throw const ServerRejected('permission-denied'));
      await Online.instance.applyResult('oyun-xox', [1000], 1, matchId: 'm1');
      expect(Online.instance.profile!.ratingFor('oyun-xox'), 1000);
      ServerApi.debugUse((name, data) async => throw const ServerRejected('not-found'));
      await Online.instance.applyResult('oyun-xox', [1000], 1, matchId: 'm1');
      expect(Online.instance.profile!.ratingFor('oyun-xox'), eloUpdate(1000, 1000, 1));
    });

    test('hediye: sunucu iletti → true; sunucu yolu yok → false (eski yol)', () async {
      expect(await Online.instance.sendGift('m1', 1, 'rose'), isFalse);
      Map<String, Object?>? sent;
      ServerApi.debugUse((name, data) async {
        sent = {'name': name, ...data};
        return {'ok': true};
      });
      expect(await Online.instance.sendGift('m1', 1, 'rose'), isTrue);
      expect(sent, {'name': 'giftSend', 'matchId': 'm1', 'toSeat': 1, 'gift': 'rose'});
    });
  });

  group('iade (geri ödeme)', () {
    test('sunucu listesi açılışta deftere "refunded" olarak gelir; bir kez uygulanır', () async {
      ServerApi.debugRevoked = () async => const [(id: 'GPA.1', product: 'remove_ads')];
      final inner = _Svc();
      final svc = RevocationAwarePurchases(inner);
      final events = <PurchaseEvent>[];
      await svc.init(events.add);
      await Future<void>.delayed(Duration.zero);
      expect(inner.inited, isTrue);
      expect(events.map((e) => '${e.productId} ${e.purchaseId} ${e.status}'), ['remove_ads GPA.1 refunded']);
      expect(svc.available, isTrue);
      expect(svc.products.single.id, 'remove_ads');

      final s = SaveData();
      expect(PurchaseLedger.apply(s, productId: 'remove_ads', purchaseId: 'GPA.0', state: PurchaseState.purchased, verified: true), 'purchase_ok');
      expect(s.removeAds, isTrue);
      expect(PurchaseLedger.apply(s, productId: 'remove_ads', purchaseId: 'GPA.0', state: PurchaseState.refunded, verified: true), 'purchase_refunded');
      expect(s.removeAds, isFalse);
      // Yeniden satın alındı; eski iade bir daha uygulanmaz.
      expect(PurchaseLedger.apply(s, productId: 'remove_ads', purchaseId: 'GPA.2', state: PurchaseState.purchased, verified: true), 'purchase_ok');
      PurchaseLedger.apply(s, productId: 'remove_ads', purchaseId: 'GPA.0', state: PurchaseState.refunded, verified: true);
      expect(s.removeAds, isTrue);
      svc.dispose();
      expect(inner.disposed, isTrue);
    });
  });
}
