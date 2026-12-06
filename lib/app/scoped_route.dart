// Rotayı itildiği yerin Riverpod kapsamında tutan yardımcılar.
//
// Merkezlerde (approved_hub, redesign) MaterialApp bir ProviderScope içinde
// değildir; oyun ekranları rota başına kendi ProviderScope'larıyla itilir.
// Bu ekranların içinden yapılan Navigator.push / showDialog yeni rotayı
// merkezin kök Navigator'ına ekler ve rota o kapsamın dışında kalır; içinde
// Consumer / ref kullanan bir şey varsa "No ProviderScope found" ile çöker.
// Buradaki yardımcılar çağıranın kapsamını (container'ını) yeni rotaya
// taşır. Kapsam yoksa (ör. tek oyunluk uygulamada zaten kökte ise de
// zararsızdır) çocuk olduğu gibi döner.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// [context]'in üstündeki en yakın Riverpod container'ı; yoksa null.
/// Bağımlılık kaydetmez (yalnız okur).
ProviderContainer? scopeContainerOf(BuildContext context) {
  final scope = context.getElementForInheritedWidgetOfExactType<UncontrolledProviderScope>()?.widget;
  return scope is UncontrolledProviderScope ? scope.container : null;
}

/// Kapsam yoksa [child]'ı aynen döndürür; varsa onu aynı container ile sarar.
Widget scopeWith(ProviderContainer? container, Widget child) =>
    container == null ? child : UncontrolledProviderScope(container: container, child: child);

/// [child]'ı [context]'in Riverpod kapsamıyla sarar (kapsam yoksa aynen döner).
Widget keepScope(BuildContext context, Widget child) => scopeWith(scopeContainerOf(context), child);

/// Çağıranın kapsamını taşıyan [MaterialPageRoute]. Container itme anında
/// [context]'ten okunur (oluşturucu daha sonra Navigator'ın altında çalışır).
MaterialPageRoute<T> scopedRoute<T>(BuildContext context, WidgetBuilder builder) {
  final container = scopeContainerOf(context);
  return MaterialPageRoute<T>(builder: (c) => scopeWith(container, builder(c)));
}
