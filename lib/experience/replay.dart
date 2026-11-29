/// Tekrar izleme ve maç analizi (EK6 madde 11): cihazda çalışan koç.
///
/// Motor, her hamleden sonra [MatchRecorder.record] çağırır; botu hamle
/// anındaki konumda bütün yasal hamleleri değerlendirdiyse oynananın ve en
/// iyisinin değerini de verir. El/maç bitince [Coach.analyze] oyuncunun
/// hamlelerini puanlar: isabet yüzdesi, en büyük 3 hata ("şu hamle +X daha
/// iyiydi") ve motorun öğretici ipucu. Hiçbir veri cihazdan çıkmaz.
library;

import 'package:flutter/widgets.dart';

enum MoveGrade { best, good, inaccuracy, mistake, blunder }

extension MoveGradeX on MoveGrade {
  String get textKey => const ['x_g_best', 'x_g_good', 'x_g_inacc', 'x_g_mistake', 'x_g_blunder'][index];
}

class MoveRecord {
  final int seat;

  /// Motorun kodladığı hamle (ör. `p:H7`) ve oyuncuya gösterilen adı
  /// (ör. "Kupa 7"; motor yerelleştirir).
  final String move;
  final String label;

  /// Oynanan ve en iyi hamlenin motor değerlendirmesi (yüksek = iyi; oyunun
  /// kendi birimi: puan, piyon, pip …). Değerlendirme yoksa null.
  final double? played;
  final double? best;
  final String? bestLabel;

  /// Bu durum için kısa öğretici ipucu (motor yerelleştirir).
  final String? tip;

  const MoveRecord({
    required this.seat,
    required this.move,
    required this.label,
    this.played,
    this.best,
    this.bestLabel,
    this.tip,
  });

  bool get evaluated => played != null && best != null;
  double get loss => evaluated ? (best! - played!).clamp(0, double.infinity).toDouble() : 0;

  Map<String, Object?> toJson() =>
      {'s': seat, 'm': move, 'l': label, 'p': played, 'b': best, 'bl': bestLabel, 't': tip};

  factory MoveRecord.fromJson(Map j) => MoveRecord(
        seat: (j['s'] as num).toInt(),
        move: '${j['m']}',
        label: '${j['l']}',
        played: (j['p'] as num?)?.toDouble(),
        best: (j['b'] as num?)?.toDouble(),
        bestLabel: j['bl'] as String?,
        tip: j['t'] as String?,
      );
}

/// Bir el/maçın hamle günlüğü. [boardAt] verilirse tekrar ekranı her
/// adımdaki tahtayı çizer (motor kendi görünümünü salt okunur verir).
class MatchRecorder extends ChangeNotifier {
  final List<MoveRecord> moves = [];

  /// Oyunun değerlendirme ölçeği: bu kadar kayıp "büyük hata" sayılır
  /// (ör. kartta 10 puan, satrançta 3 piyon, tavlada 0,25 kazanma oranı).
  double scale;

  /// Adım (0 = başlangıç, n = n. hamleden sonra) için salt okunur tahta.
  Widget Function(BuildContext context, int step)? boardAt;

  MatchRecorder({this.scale = 10});

  /// Kayıt tutulur mu (çocuk modu dahil açık; veri cihazda kalır).
  bool enabled = true;

  static const int maxMoves = 2000;

  void record(MoveRecord m) {
    if (!enabled || moves.length >= maxMoves) return;
    moves.add(m);
    notifyListeners();
  }

  void clear() {
    moves.clear();
    boardAt = null;
    notifyListeners();
  }

  bool get hasContent => moves.isNotEmpty;
  bool get hasAnalysis => moves.any((m) => m.evaluated);

  List<Map<String, Object?>> toJson() => [for (final m in moves) m.toJson()];
}

class CoachMistake {
  final int index;
  final MoveRecord move;
  final MoveGrade grade;
  const CoachMistake(this.index, this.move, this.grade);
}

class CoachReport {
  /// 0..100; değerlendirilmiş hamle yoksa null.
  final int? accuracy;
  final List<CoachMistake> topMistakes;
  final Map<MoveGrade, int> counts;
  final List<String> tips;
  final int movesAnalyzed;
  const CoachReport(this.accuracy, this.topMistakes, this.counts, this.tips, this.movesAnalyzed);
}

class Coach {
  static MoveGrade grade(MoveRecord m, double scale) {
    if (!m.evaluated) return MoveGrade.good;
    final l = m.loss;
    if (l <= 1e-9) return MoveGrade.best;
    if (l >= scale) return MoveGrade.blunder;
    if (l >= scale / 2) return MoveGrade.mistake;
    if (l >= scale / 5) return MoveGrade.inaccuracy;
    return MoveGrade.good;
  }

  /// [seat] oyuncusunun hamlelerini puanlar.
  static CoachReport analyze(List<MoveRecord> moves, {int seat = 0, double scale = 10}) {
    final mine = <(int, MoveRecord)>[
      for (var i = 0; i < moves.length; i++)
        if (moves[i].seat == seat && moves[i].evaluated) (i, moves[i]),
    ];
    final counts = {for (final g in MoveGrade.values) g: 0};
    if (mine.isEmpty) return CoachReport(null, const [], counts, const [], 0);
    var penalty = 0.0;
    final bad = <CoachMistake>[];
    for (final (i, m) in mine) {
      final g = grade(m, scale);
      counts[g] = counts[g]! + 1;
      penalty += (m.loss / scale).clamp(0, 1);
      if (g.index >= MoveGrade.inaccuracy.index) bad.add(CoachMistake(i, m, g));
    }
    bad.sort((a, b) => b.move.loss.compareTo(a.move.loss));
    final top = bad.take(3).toList();
    final tips = <String>[
      for (final c in top)
        if (c.move.tip != null && c.move.tip!.isNotEmpty) c.move.tip!,
    ].toSet().toList();
    final acc = (100 * (1 - penalty / mine.length)).round().clamp(0, 100);
    return CoachReport(acc, top, counts, tips, mine.length);
  }

  /// "+X" farkı: tam sayıya yakınsa tam, değilse bir ondalık.
  static String delta(double d) {
    final r = (d * 10).round() / 10;
    return r == r.roundToDouble() ? '+${r.toInt()}' : '+${r.toStringAsFixed(1)}';
  }
}
