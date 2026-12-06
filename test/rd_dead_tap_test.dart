// Ölü düğme denetimi, 1/3: ilk sekiz oyun merkezi (ayrıntı: rd_dead_tap.dart).
import 'rd_dead_tap.dart';

void main() => deadTapTests(games: deadTapGameHubs.take(8).toList());
