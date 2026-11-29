/// Canlı etkinlik takvimini Firestore `config/live_events` belgesinden
/// (`json` alanı) okur. Firebase kurulu değilse ya da çevrimdışıysa null:
/// uygulama gömülü takvimle sürer.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../experience/live_events.dart';

class FirestoreLiveEventSource implements LiveEventSource {
  @override
  Future<String?> fetch() async {
    if (Firebase.apps.isEmpty) return null;
    try {
      final d = await FirebaseFirestore.instance
          .doc('config/live_events')
          .get()
          .timeout(const Duration(seconds: 6));
      final j = d.data()?['json'];
      return j is String ? j : null;
    } catch (_) {
      return null;
    }
  }
}
