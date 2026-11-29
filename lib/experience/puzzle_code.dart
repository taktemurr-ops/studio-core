/// Kendi bulmacanı yap (EK6 madde 16): paylaşım kodu ve tek çözüm denetimi.
///
/// Kod biçimi: `<tür>-<base32 gövde>`; gövde = sürüm (1 bayt) + veri + CRC-16.
/// Crockford base32 (0/O, 1/I/L karışmaz; büyük–küçük harf fark etmez) ve
/// okunurluk için 4'lü gruplar. Kod yalnız bulmacayı taşır; kişisel veri yok.
///
/// Tür kodları: `SD` Sudoku, `NG` Nonogram, `KB` kelime bulmacası (kelime avı).
/// Bir kod yalnızca tek çözümlü ve (kelimede) içerik süzgecinden geçmiş
/// bulmaca için üretilir: [PuzzleCheck.ok] değilse [encode] hata verir.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../online/online.dart' show filterText;

enum PuzzleCheck { ok, noSolution, multiple, blocked, invalid }

extension PuzzleCheckX on PuzzleCheck {
  String get textKey => const ['x_unique_ok', 'x_unique_none', 'x_unique_many', 'x_filter_blocked', 'x_code_bad'][index];
}

class Base32 {
  static const _a = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  static String encode(List<int> bytes) {
    final sb = StringBuffer();
    var acc = 0, bits = 0;
    for (final b in bytes) {
      acc = (acc << 8) | b;
      bits += 8;
      while (bits >= 5) {
        bits -= 5;
        sb.write(_a[(acc >> bits) & 31]);
      }
      acc &= (1 << bits) - 1;
    }
    if (bits > 0) sb.write(_a[(acc << (5 - bits)) & 31]);
    return sb.toString();
  }

  static Uint8List? decode(String s) {
    final out = <int>[];
    var acc = 0, bits = 0;
    for (final ch in s.toUpperCase().replaceAll('O', '0').replaceAll(RegExp('[IL]'), '1').split('')) {
      final v = _a.indexOf(ch);
      if (v < 0) return null;
      acc = (acc << 5) | v;
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        out.add((acc >> bits) & 0xFF);
        acc &= (1 << bits) - 1;
      }
    }
    return Uint8List.fromList(out);
  }
}

int crc16(List<int> data) {
  var c = 0xFFFF;
  for (final b in data) {
    c ^= b << 8;
    for (var i = 0; i < 8; i++) {
      c = (c & 0x8000) != 0 ? ((c << 1) ^ 0x1021) & 0xFFFF : (c << 1) & 0xFFFF;
    }
  }
  return c;
}

class PuzzleCode {
  static const version = 1;

  static String wrap(String kind, List<int> payload) {
    final body = [version, ...payload];
    final c = crc16([...kind.codeUnits, ...body]);
    final s = Base32.encode([...body, c >> 8, c & 0xFF]);
    final groups = [for (var i = 0; i < s.length; i += 4) s.substring(i, (i + 4).clamp(0, s.length))];
    return '$kind-${groups.join('-')}';
  }

  /// (tür, veri) ya da geçersizse null.
  static (String, Uint8List)? unwrap(String code) {
    final t = code.trim().toUpperCase().replaceAll(RegExp(r'[\s]'), '');
    final dash = t.indexOf('-');
    if (dash != 2) return null;
    final kind = t.substring(0, 2);
    final bytes = Base32.decode(t.substring(3).replaceAll('-', ''));
    if (bytes == null || bytes.length < 3) return null;
    // Base32 dolgu bitleri yarım bayt üretebilir: CRC'yi tutan uzunluğu ara.
    for (var n = bytes.length; n >= 3; n--) {
      final body = bytes.sublist(0, n - 2);
      final c = (bytes[n - 2] << 8) | bytes[n - 1];
      if (crc16([...kind.codeUnits, ...body]) == c && body.isNotEmpty && body[0] == version) {
        return (kind, Uint8List.fromList(body.sublist(1)));
      }
    }
    return null;
  }
}

// ---- Sudoku -------------------------------------------------------------------

class SudokuPuzzle {
  /// 81 hücre, 0 = boş.
  final List<int> cells;
  SudokuPuzzle(List<int> cells) : cells = List.unmodifiable(cells) {
    if (cells.length != 81 || cells.any((v) => v < 0 || v > 9)) throw ArgumentError('sudoku');
  }

  /// En çok [limit] çözüm sayar (bitmaskeli geri izleme, en kısıtlı hücre).
  static int countSolutions(List<int> grid, {int limit = 2}) {
    final g = List<int>.of(grid);
    final rows = List.filled(9, 0), cols = List.filled(9, 0), boxes = List.filled(9, 0);
    for (var i = 0; i < 81; i++) {
      final v = g[i];
      if (v == 0) continue;
      final b = 1 << v, r = i ~/ 9, c = i % 9, x = (r ~/ 3) * 3 + c ~/ 3;
      if ((rows[r] | cols[c] | boxes[x]) & b != 0) return 0;
      rows[r] |= b;
      cols[c] |= b;
      boxes[x] |= b;
    }
    var count = 0;
    void solve() {
      if (count >= limit) return;
      var best = -1, bestMask = 0, bestN = 10;
      for (var i = 0; i < 81; i++) {
        if (g[i] != 0) continue;
        final r = i ~/ 9, c = i % 9, x = (r ~/ 3) * 3 + c ~/ 3;
        final m = ~(rows[r] | cols[c] | boxes[x]) & 0x3FE;
        var n = 0;
        for (var t = m; t != 0; t &= t - 1) {
          n++;
        }
        if (n < bestN) {
          best = i;
          bestMask = m;
          bestN = n;
          if (n <= 1) break;
        }
      }
      if (best < 0) {
        count++;
        return;
      }
      if (bestN == 0) return;
      final r = best ~/ 9, c = best % 9, x = (r ~/ 3) * 3 + c ~/ 3;
      for (var v = 1; v <= 9; v++) {
        final b = 1 << v;
        if (bestMask & b == 0) continue;
        g[best] = v;
        rows[r] |= b;
        cols[c] |= b;
        boxes[x] |= b;
        solve();
        rows[r] &= ~b;
        cols[c] &= ~b;
        boxes[x] &= ~b;
        g[best] = 0;
        if (count >= limit) return;
      }
    }

    solve();
    return count;
  }

  PuzzleCheck check() {
    if (cells.where((v) => v != 0).length < 17) return PuzzleCheck.multiple;
    final n = countSolutions(cells);
    return n == 0 ? PuzzleCheck.noSolution : (n == 1 ? PuzzleCheck.ok : PuzzleCheck.multiple);
  }

  String encode() {
    if (check() != PuzzleCheck.ok) throw StateError('not unique');
    final b = <int>[];
    for (var i = 0; i < 81; i += 2) {
      b.add((cells[i] << 4) | (i + 1 < 81 ? cells[i + 1] : 0));
    }
    return PuzzleCode.wrap('SD', b);
  }

  static SudokuPuzzle? decode(String code) {
    final u = PuzzleCode.unwrap(code);
    if (u == null || u.$1 != 'SD' || u.$2.length != 41) return null;
    final cells = <int>[];
    for (final b in u.$2) {
      cells
        ..add(b >> 4)
        ..add(b & 15);
    }
    cells.removeLast();
    if (cells.any((v) => v > 9)) return null;
    final p = SudokuPuzzle(cells);
    return p.check() == PuzzleCheck.ok ? p : null;
  }
}

// ---- Nonogram -----------------------------------------------------------------

class NonogramPuzzle {
  final int width, height;

  /// Satır satır dolu hücreler (çözüm resmi).
  final List<bool> image;
  NonogramPuzzle(this.width, this.height, List<bool> image) : image = List.unmodifiable(image) {
    if (width < 2 || height < 2 || width > 25 || height > 25 || image.length != width * height) {
      throw ArgumentError('nonogram');
    }
  }

  static List<int> clue(List<bool> line) {
    final out = <int>[];
    var run = 0;
    for (final c in line) {
      if (c) {
        run++;
      } else if (run > 0) {
        out.add(run);
        run = 0;
      }
    }
    if (run > 0) out.add(run);
    return out;
  }

  List<List<int>> get rowClues =>
      [for (var r = 0; r < height; r++) clue(image.sublist(r * width, (r + 1) * width))];
  List<List<int>> get colClues =>
      [for (var c = 0; c < width; c++) clue([for (var r = 0; r < height; r++) image[r * width + c]])];

  /// İpuçlarının en çok [limit] çözümünü sayar (satır çözücü + dallanma).
  static int countSolutions(int w, int h, List<List<int>> rows, List<List<int>> cols, {int limit = 2}) {
    // 0 bilinmiyor, 1 dolu, 2 boş.
    var count = 0;
    void solve(List<int> g) {
      if (count >= limit) return;
      final grid = List<int>.of(g);
      var changed = true;
      while (changed) {
        changed = false;
        for (var r = 0; r < h; r++) {
          final line = grid.sublist(r * w, (r + 1) * w);
          final res = _lineSolve(line, rows[r]);
          if (res == null) return;
          for (var c = 0; c < w; c++) {
            if (res[c] != line[c]) {
              grid[r * w + c] = res[c];
              changed = true;
            }
          }
        }
        for (var c = 0; c < w; c++) {
          final line = [for (var r = 0; r < h; r++) grid[r * w + c]];
          final res = _lineSolve(line, cols[c]);
          if (res == null) return;
          for (var r = 0; r < h; r++) {
            if (res[r] != line[r]) {
              grid[r * w + c] = res[r];
              changed = true;
            }
          }
        }
      }
      final u = grid.indexOf(0);
      if (u < 0) {
        count++;
        return;
      }
      for (final v in const [1, 2]) {
        grid[u] = v;
        solve(grid);
        if (count >= limit) return;
      }
    }

    solve(List.filled(w * h, 0));
    return count;
  }

  /// Satırın bilinen hücreleriyle uyumlu bütün yerleşimlerin kesişimi;
  /// uyumlu yerleşim yoksa null. (Sol/sağ DP ile, O(n·k·n).)
  static List<int>? _lineSolve(List<int> line, List<int> clue) {
    final n = line.length, k = clue.length;
    // canFrom[i][j]: i. hücreden itibaren j. bloktan sonrası yerleşebilir mi.
    final memo = <int, bool>{};
    bool can(int i, int j) {
      if (i > n) return false;
      final key = i * 64 + j;
      final m = memo[key];
      if (m != null) return m;
      bool res;
      if (j == k) {
        res = true;
        for (var t = i; t < n; t++) {
          if (line[t] == 1) {
            res = false;
            break;
          }
        }
      } else {
        res = false;
        if (i < n && line[i] != 1 && can(i + 1, j)) res = true;
        if (!res && _fits(line, i, clue[j]) && can(i + clue[j] + (j + 1 < k ? 1 : 0), j + 1)) {
          final end = i + clue[j];
          res = j + 1 < k ? (end < n && line[end] != 1) : true;
        }
      }
      memo[key] = res;
      return res;
    }

    if (!can(0, 0)) return null;
    final canFill = List.filled(n, false), canEmpty = List.filled(n, false);
    final seen = <int>{};
    void walk(int i, int j) {
      final key = i * 64 + j;
      if (!seen.add(key)) return;
      if (j == k) {
        for (var t = i; t < n; t++) {
          canEmpty[t] = true;
        }
        return;
      }
      if (i < n && line[i] != 1 && can(i + 1, j)) {
        canEmpty[i] = true;
        walk(i + 1, j);
      }
      final len = clue[j];
      final next = i + len + (j + 1 < k ? 1 : 0);
      if (_fits(line, i, len) && can(next, j + 1) && (j + 1 >= k || (i + len < n && line[i + len] != 1))) {
        for (var t = i; t < i + len; t++) {
          canFill[t] = true;
        }
        if (j + 1 < k) canEmpty[i + len] = true;
        walk(next, j + 1);
      }
    }

    walk(0, 0);
    return [
      for (var t = 0; t < n; t++) canFill[t] && canEmpty[t] ? 0 : (canFill[t] ? 1 : 2),
    ];
  }

  static bool _fits(List<int> line, int i, int len) {
    if (i + len > line.length) return false;
    for (var t = i; t < i + len; t++) {
      if (line[t] == 2) return false;
    }
    return true;
  }

  PuzzleCheck check() {
    if (!image.contains(true)) return PuzzleCheck.invalid;
    final n = countSolutions(width, height, rowClues, colClues);
    return n == 1 ? PuzzleCheck.ok : (n == 0 ? PuzzleCheck.noSolution : PuzzleCheck.multiple);
  }

  String encode() {
    if (check() != PuzzleCheck.ok) throw StateError('not unique');
    final b = <int>[width, height];
    for (var i = 0; i < image.length; i += 8) {
      var x = 0;
      for (var t = 0; t < 8; t++) {
        if (i + t < image.length && image[i + t]) x |= 0x80 >> t;
      }
      b.add(x);
    }
    return PuzzleCode.wrap('NG', b);
  }

  static NonogramPuzzle? decode(String code) {
    final u = PuzzleCode.unwrap(code);
    if (u == null || u.$1 != 'NG' || u.$2.length < 3) return null;
    final w = u.$2[0], h = u.$2[1];
    if (w < 2 || h < 2 || w > 25 || h > 25 || u.$2.length != 2 + (w * h + 7) ~/ 8) return null;
    final img = [for (var i = 0; i < w * h; i++) (u.$2[2 + i ~/ 8] & (0x80 >> (i % 8))) != 0];
    final p = NonogramPuzzle(w, h, img);
    return p.check() == PuzzleCheck.ok ? p : null;
  }
}

// ---- Kelime bulmacası (kelime avı) -----------------------------------------------

class WordSearchPuzzle {
  final int size;

  /// Satır satır harfler (büyük harf, tek karakter).
  final List<String> letters;
  final List<String> words;
  WordSearchPuzzle(this.size, List<String> letters, List<String> words)
      : letters = List.unmodifiable(letters),
        words = List.unmodifiable(words) {
    if (size < 4 || size > 15 || letters.length != size * size) throw ArgumentError('wordsearch');
  }

  static const _dirs = [(0, 1), (1, 0), (1, 1), (-1, 1), (0, -1), (-1, 0), (-1, -1), (1, -1)];

  /// Sözcüğün ızgarada kaç kez geçtiği (8 yön; tek harfli palindromlar hariç).
  int occurrences(String word) {
    final w = _chars(word.toUpperCase());
    var n = 0;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        for (final (dr, dc) in _dirs) {
          var ok = true;
          for (var i = 0; i < w.length; i++) {
            final rr = r + dr * i, cc = c + dc * i;
            if (rr < 0 || cc < 0 || rr >= size || cc >= size || letters[rr * size + cc] != w[i]) {
              ok = false;
              break;
            }
          }
          if (ok) n++;
        }
      }
    }
    // Palindrom her yerleşimi iki yönde sayar.
    if (w.length > 1 && w.join() == w.reversed.join()) n ~/= 2;
    return n;
  }

  PuzzleCheck check() {
    if (words.isEmpty || words.length > 20) return PuzzleCheck.invalid;
    for (final w in words) {
      if (w.length < 3 || w.length > size) return PuzzleCheck.invalid;
      if (filterText(w.toLowerCase()).contains('*')) return PuzzleCheck.blocked;
    }
    if (words.toSet().length != words.length) return PuzzleCheck.multiple;
    for (final w in words) {
      final n = occurrences(w);
      if (n == 0) return PuzzleCheck.noSolution;
      if (n > 1) return PuzzleCheck.multiple;
    }
    return PuzzleCheck.ok;
  }

  String encode() {
    if (check() != PuzzleCheck.ok) throw StateError('not unique');
    final body = utf8.encode('$size|${letters.join()}|${words.join(',')}');
    return PuzzleCode.wrap('KB', body);
  }

  static WordSearchPuzzle? decode(String code) {
    final u = PuzzleCode.unwrap(code);
    if (u == null || u.$1 != 'KB') return null;
    try {
      final parts = utf8.decode(u.$2).split('|');
      if (parts.length != 3) return null;
      final size = int.parse(parts[0]);
      final letters = _chars(parts[1]);
      final p = WordSearchPuzzle(size, letters, parts[2].split(','));
      return p.check() == PuzzleCheck.ok ? p : null;
    } catch (_) {
      return null;
    }
  }
}

List<String> _chars(String s) => s.runes.map(String.fromCharCode).toList();
