import 'dart:async';

import '../../online/server_api.dart';
import 'store_backend.dart';

/// Store product shown in the shop.
class StoreProduct {
  final String id;
  final String price;
  const StoreProduct(this.id, this.price);
}

/// Purchase update forwarded to [PurchaseLedger].
class PurchaseEvent {
  final String productId;
  final String purchaseId;
  final String status; // pending, purchased, restored, error, canceled
  final bool verified;
  const PurchaseEvent(this.productId, this.purchaseId, this.status, this.verified);
}

/// Google Play Billing / StoreKit through `in_app_purchase`, HMS IAP in
/// AppGallery builds (see [StoreBackends]). No-op on Web.
abstract class PurchaseService {
  bool get available;
  List<StoreProduct> get products;

  Future<void> init(void Function(PurchaseEvent e) onEvent);
  Future<bool> buy(String productId);
  Future<void> restore();
  void dispose();

  static PurchaseService create() => RevocationAwarePurchases(StoreBackends.current.createPurchases());
}

/// Sunucunun iade/geri ödeme listesi (entitlements/{uid}): çevrimiçi oturum
/// açılınca [PurchaseRevocations.add] ile gelir, satın alma olayı olarak
/// ('refunded') deftere iletilir. Defter aynı iadeyi bir kez uygular.
class PurchaseRevocations {
  PurchaseRevocations._();
  static final _c = StreamController<PurchaseEvent>.broadcast();
  static Stream<PurchaseEvent> get stream => _c.stream;
  static void add(String productId, String purchaseId) => _c.add(PurchaseEvent(productId, purchaseId, 'refunded', true));
}

/// Herhangi bir mağaza hizmetine iade olaylarını ekler.
class RevocationAwarePurchases implements PurchaseService {
  final PurchaseService inner;
  StreamSubscription<PurchaseEvent>? _sub;
  RevocationAwarePurchases(this.inner);

  @override
  bool get available => inner.available;
  @override
  List<StoreProduct> get products => inner.products;
  @override
  Future<void> init(void Function(PurchaseEvent e) onEvent) async {
    _sub ??= PurchaseRevocations.stream.listen(onEvent);
    await inner.init(onEvent);
    // Açılışta sunucunun iade listesi (oturum varsa).
    unawaited(ServerApi.revoked().then((l) {
      for (final r in l) {
        PurchaseRevocations.add(r.product, r.id);
      }
    }));
  }

  @override
  Future<bool> buy(String productId) => inner.buy(productId);
  @override
  Future<void> restore() => inner.restore();
  @override
  void dispose() {
    _sub?.cancel();
    _sub = null;
    inner.dispose();
  }
}

class NoPurchaseService implements PurchaseService {
  @override
  bool get available => false;
  @override
  List<StoreProduct> get products => const [];
  @override
  Future<void> init(void Function(PurchaseEvent e) onEvent) async {}
  @override
  Future<bool> buy(String productId) async => false;
  @override
  Future<void> restore() async {}
  @override
  void dispose() {}
}
