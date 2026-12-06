// Ölü düğme denetimi, 2/3: kalan yedi oyun merkezi (ayrıntı: rd_dead_tap.dart).
import 'rd_dead_tap.dart';

void main() => deadTapTests(games: deadTapGameHubs.skip(8).toList());
