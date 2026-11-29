/// Seviye editörü ekranı (EK6 madde 16): Sudoku, Nonogram ve kelime avı
/// tasarla → tek çözüm denetimi → paylaşım kodu; koddan bulmaca aç ve oyna.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/adaptive.dart';
import '../app/studio_look.dart';
import '../app/studio_ui.dart';
import 'a11y.dart';
import 'puzzle_code.dart';
import 'xp_texts.dart';

enum EditorKind { sudoku, nonogram, words }

/// Oyunun editör türleri (ayarlarda "Bulmaca yap" yalnız bunlarda görünür).
List<EditorKind> editorKindsFor(String gameId) => [
      if (gameId.contains('sudoku')) EditorKind.sudoku,
      if (gameId.contains('nonogram')) EditorKind.nonogram,
      if (gameId.contains('kelime-avi') || gameId.contains('kelime-bulmaca')) EditorKind.words,
    ];

class PuzzleEditorScreen extends StatefulWidget {
  final String lang;
  final List<EditorKind> kinds;
  const PuzzleEditorScreen({super.key, required this.lang, this.kinds = EditorKind.values});

  @override
  State<PuzzleEditorScreen> createState() => _PuzzleEditorScreenState();
}

class _PuzzleEditorScreenState extends State<PuzzleEditorScreen> {
  late EditorKind _kind = widget.kinds.first;
  final List<int> _sudoku = List.filled(81, 0);
  int _sel = 0;
  int _ngSize = 10;
  late List<bool> _ng = List.filled(100, false);
  final TextEditingController _words = TextEditingController();
  final TextEditingController _code = TextEditingController();
  static const _wsSize = 8;
  List<String> _ws = List.filled(_wsSize * _wsSize, '');
  PuzzleCheck? _check;
  String? _out;

  String _t(String k, [Map<String, Object> p = const {}]) => xpTx(k, widget.lang, p);

  @override
  void dispose() {
    _words.dispose();
    _code.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
        _check = null;
        _out = null;
      });

  void _runCheck() {
    PuzzleCheck c;
    String? code;
    switch (_kind) {
      case EditorKind.sudoku:
        final p = SudokuPuzzle(_sudoku);
        c = p.check();
        if (c == PuzzleCheck.ok) code = p.encode();
      case EditorKind.nonogram:
        final p = NonogramPuzzle(_ngSize, _ngSize, _ng);
        c = p.check();
        if (c == PuzzleCheck.ok) code = p.encode();
      case EditorKind.words:
        final words = _words.text.split(',').map((w) => w.trim().toUpperCase()).where((w) => w.isNotEmpty).toList();
        if (_ws.any((x) => x.isEmpty)) {
          c = PuzzleCheck.invalid;
        } else {
          final p = WordSearchPuzzle(_wsSize, _ws, words);
          c = p.check();
          if (c == PuzzleCheck.ok) code = p.encode();
        }
    }
    setState(() {
      _check = c;
      _out = code;
    });
  }

  void _openCode() {
    final c = _code.text;
    final s = SudokuPuzzle.decode(c), n = NonogramPuzzle.decode(c), w = WordSearchPuzzle.decode(c);
    if (s == null && n == null && w == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('x_code_bad'))));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CodePuzzlePlayScreen(lang: widget.lang, sudoku: s, nonogram: n, words: w)));
  }

  Widget _kindPills() => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final k in widget.kinds)
          StudioPill(
            key: ValueKey('kind_${k.name}'),
            label: _t(const {EditorKind.sudoku: 'x_ed_sudoku', EditorKind.nonogram: 'x_ed_nonogram', EditorKind.words: 'x_ed_words'}[k]!),
            selected: _kind == k,
            onTap: () => setState(() {
              _kind = k;
              _check = null;
              _out = null;
            }),
          ),
      ]);

  Widget _sudokuGrid() {
    final labels = A11yLabels(widget.lang);
    return Column(children: [
      AspectRatio(
        aspectRatio: 1,
        child: GridView.count(
          crossAxisCount: 9,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < 81; i++)
              Semantics(
                button: true,
                selected: _sel == i,
                label: labels.cell(i ~/ 9, i % 9, _sudoku[i] == 0 ? '' : '${_sudoku[i]}'),
                child: GestureDetector(
                  onTap: () => setState(() => _sel = i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _sel == i ? StudioLook.gold.withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.06),
                      border: Border(
                        left: BorderSide(color: Colors.white, width: i % 3 == 0 ? 2 : 0.4),
                        top: BorderSide(color: Colors.white, width: (i ~/ 9) % 3 == 0 ? 2 : 0.4),
                        right: BorderSide(color: Colors.white, width: i % 9 == 8 ? 2 : 0),
                        bottom: BorderSide(color: Colors.white, width: i ~/ 9 == 8 ? 2 : 0),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(_sudoku[i] == 0 ? '' : '${_sudoku[i]}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      _NumberPad(onDigit: (d) {
        setState(() => _sudoku[_sel] = d);
        _reset();
      }),
    ]);
  }

  Widget _nonogramGrid() => Column(children: [
        Wrap(spacing: 8, children: [
          for (final s in const [5, 10, 15])
            StudioPill(
              label: '$s×$s',
              selected: _ngSize == s,
              onTap: () => setState(() {
                _ngSize = s;
                _ng = List.filled(s * s, false);
                _check = null;
                _out = null;
              }),
            ),
        ]),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(
            crossAxisCount: _ngSize,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < _ng.length; i++)
                Semantics(
                  button: true,
                  toggled: _ng[i],
                  label: A11yLabels(widget.lang).cell(i ~/ _ngSize, i % _ngSize, _ng[i] ? '■' : ''),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _ng[i] = !_ng[i]);
                      _reset();
                    },
                    child: Container(
                      margin: const EdgeInsets.all(0.6),
                      color: _ng[i] ? Colors.white : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ]);

  Widget _wordsGrid() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          key: const ValueKey('words'),
          controller: _words,
          decoration: InputDecoration(helperText: _t('x_ed_words_hint'), helperMaxLines: 3),
          onChanged: (_) => _reset(),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(
            crossAxisCount: _wsSize,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < _ws.length; i++)
                Padding(
                  padding: const EdgeInsets.all(1),
                  child: TextField(
                    key: ValueKey('ws_$i'),
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(counterText: '', contentPadding: EdgeInsets.zero),
                    onChanged: (v) {
                      _ws[i] = v.toUpperCase();
                      _reset();
                    },
                  ),
                ),
            ],
          ),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final grid = switch (_kind) {
      EditorKind.sudoku => _sudokuGrid(),
      EditorKind.nonogram => _nonogramGrid(),
      EditorKind.words => _wordsGrid(),
    };
    return StudioScaffold(
      title: _t('x_editor'),
      icon: Icons.edit_square,
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          StudioPanel(child: Text(_t('x_editor_sub'))),
          StudioPanel(child: _kindPills()),
          StudioPanel(child: grid),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(
                child: StudioButton(
                    key: const ValueKey('check'), icon: Icons.verified_rounded, label: _t('x_check'), onPressed: _runCheck),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StudioButton(
                  tone: StudioButtonTone.ghost,
                  icon: Icons.backspace_rounded,
                  label: _t('x_clear'),
                  onPressed: () => setState(() {
                    _sudoku.fillRange(0, 81, 0);
                    _ng = List.filled(_ngSize * _ngSize, false);
                    _ws = List.filled(_wsSize * _wsSize, '');
                    _words.clear();
                    _check = null;
                    _out = null;
                  }),
                ),
              ),
            ]),
          ),
          if (_check != null)
            StudioPanel(
              key: const ValueKey('check_result'),
              borderColor: _check == PuzzleCheck.ok ? StudioLook.good : StudioLook.bad,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(_t(_check!.textKey), style: const TextStyle(fontWeight: FontWeight.w800)),
                if (_out != null) ...[
                  const SizedBox(height: 8),
                  Text(_t('x_code'), style: const TextStyle(color: Colors.white70)),
                  SelectableText(_out!, key: const ValueKey('code_out'), style: const TextStyle(fontFamily: 'monospace')),
                  const SizedBox(height: 8),
                  StudioButton(
                    tone: StudioButtonTone.gold,
                    icon: Icons.copy_rounded,
                    label: _t('x_code_copy'),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _out!));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('x_copied'))));
                      }
                    },
                  ),
                ],
              ]),
            ),
          StudioSectionHeader(icon: Icons.qr_code_rounded, title: _t('x_code_enter')),
          StudioPanel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(key: const ValueKey('code_in'), controller: _code, autocorrect: false),
              const SizedBox(height: 8),
              StudioButton(icon: Icons.play_arrow_rounded, label: _t('x_code_play'), onPressed: _openCode),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  final void Function(int d) onDigit;
  const _NumberPad({required this.onDigit});
  @override
  Widget build(BuildContext context) => Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
        for (var d = 1; d <= 9; d++)
          SizedBox(
            width: 48,
            height: 48,
            child: FilledButton.tonal(
                key: ValueKey('digit_$d'), onPressed: () => onDigit(d), child: Text('$d', style: const TextStyle(fontSize: 18))),
          ),
        SizedBox(
          width: 48,
          height: 48,
          child: IconButton.filledTonal(onPressed: () => onDigit(0), icon: const Icon(Icons.backspace_outlined)),
        ),
      ]);
}

/// Koddan açılan bulmacayı oynatır (basit, tam kurallı oynanış).
class CodePuzzlePlayScreen extends StatefulWidget {
  final String lang;
  final SudokuPuzzle? sudoku;
  final NonogramPuzzle? nonogram;
  final WordSearchPuzzle? words;
  const CodePuzzlePlayScreen({super.key, required this.lang, this.sudoku, this.nonogram, this.words});

  @override
  State<CodePuzzlePlayScreen> createState() => _CodePuzzlePlayScreenState();
}

class _CodePuzzlePlayScreenState extends State<CodePuzzlePlayScreen> {
  late final List<int> _grid = List.of(widget.sudoku?.cells ?? const []);
  late final List<bool> _fill = List.filled(widget.nonogram?.image.length ?? 0, false);
  final Set<String> _found = {};
  int? _a;
  int _sel = 0;

  bool get _solved {
    final s = widget.sudoku, n = widget.nonogram, w = widget.words;
    if (s != null) return !_grid.contains(0) && SudokuPuzzle.countSolutions(_grid, limit: 1) == 1;
    if (n != null) {
      final rc = NonogramPuzzle(n.width, n.height, _fill);
      return _listEq(rc.rowClues, n.rowClues) && _listEq(rc.colClues, n.colClues);
    }
    if (w != null) return _found.length == w.words.length;
    return false;
  }

  static bool _listEq(List<List<int>> a, List<List<int>> b) =>
      a.length == b.length && [for (var i = 0; i < a.length; i++) a[i].join(',') == b[i].join(',')].every((x) => x);

  void _tapWord(int i) {
    final w = widget.words!;
    if (_a == null) {
      setState(() => _a = i);
      return;
    }
    final a = _a!;
    final r0 = a ~/ w.size, c0 = a % w.size, r1 = i ~/ w.size, c1 = i % w.size;
    final dr = (r1 - r0).sign, dc = (c1 - c0).sign;
    final len = ((r1 - r0).abs() > (c1 - c0).abs() ? (r1 - r0).abs() : (c1 - c0).abs()) + 1;
    final straight = r0 == r1 || c0 == c1 || (r1 - r0).abs() == (c1 - c0).abs();
    if (straight) {
      final word = [for (var k = 0; k < len; k++) w.letters[(r0 + dr * k) * w.size + c0 + dc * k]].join();
      for (final x in w.words) {
        if (x.toUpperCase() == word || x.toUpperCase() == word.split('').reversed.join()) _found.add(x);
      }
    }
    setState(() => _a = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = (String k) => xpTx(k, widget.lang);
    final s = widget.sudoku, n = widget.nonogram, w = widget.words;
    Widget body;
    if (s != null) {
      body = Column(children: [
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(crossAxisCount: 9, physics: const NeverScrollableScrollPhysics(), children: [
            for (var i = 0; i < 81; i++)
              GestureDetector(
                onTap: s.cells[i] == 0 ? () => setState(() => _sel = i) : null,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _sel == i ? StudioLook.gold.withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.06),
                    border: Border.all(color: Colors.white38, width: 0.5),
                  ),
                  child: Text(_grid[i] == 0 ? '' : '${_grid[i]}',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: s.cells[i] != 0 ? FontWeight.w900 : FontWeight.w500,
                          color: s.cells[i] != 0 ? Colors.white : const Color(0xFF9FE7FF))),
                ),
              ),
          ]),
        ),
        _NumberPad(onDigit: (d) {
          if (s.cells[_sel] == 0) setState(() => _grid[_sel] = d);
        }),
      ]);
    } else if (n != null) {
      body = AspectRatio(
        aspectRatio: 1,
        child: GridView.count(crossAxisCount: n.width, physics: const NeverScrollableScrollPhysics(), children: [
          for (var i = 0; i < _fill.length; i++)
            GestureDetector(
              onTap: () => setState(() => _fill[i] = !_fill[i]),
              child: Container(margin: const EdgeInsets.all(0.6), color: _fill[i] ? Colors.white : Colors.white12),
            ),
        ]),
      );
    } else {
      body = Column(children: [
        Wrap(spacing: 8, children: [
          for (final x in w!.words)
            Text(x,
                style: TextStyle(
                    decoration: _found.contains(x) ? TextDecoration.lineThrough : null, fontWeight: FontWeight.w700)),
        ]),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(crossAxisCount: w.size, physics: const NeverScrollableScrollPhysics(), children: [
            for (var i = 0; i < w.letters.length; i++)
              GestureDetector(
                onTap: () => _tapWord(i),
                child: Container(
                  alignment: Alignment.center,
                  color: _a == i ? StudioLook.gold.withValues(alpha: 0.4) : Colors.white10,
                  child: Text(w.letters[i], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
              ),
          ]),
        ),
      ]);
    }
    return StudioScaffold(
      title: t('x_code_play'),
      icon: Icons.extension_rounded,
      body: ContentWidth(
        child: ListView(children: [
          StudioPanel(child: body),
          if (_solved)
            StudioPanel(
              key: const ValueKey('solved'),
              borderColor: StudioLook.good,
              child: const Icon(Icons.check_circle_rounded, color: StudioLook.good, size: 40),
            ),
        ]),
      ),
    );
  }
}
