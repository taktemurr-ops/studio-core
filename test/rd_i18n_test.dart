// Yeni kabuğun (lib/redesign) bütün T('tr', 'en') metinleri 33 dilde dolu
// olmalı: kaynakta yeni bir metin eklenip tool/rd_i18n dosyalarına ve
// rd_i18n.dart'a çevirisi eklenmezse bu test CI'da düşer.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/core/strings.dart';
import 'package:studio_core/redesign/rd_design.dart';
import 'package:studio_core/redesign/rd_i18n.dart';
import 'package:studio_core/redesign/rd_legal.dart';

const _q = r"""(?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")""";
final _pat = RegExp(r'\bT\(\s*' + _q + r'\s*,\s*' + _q + r'\s*\)');

String _unq(String s) => s.replaceAll(r"\'", "'").replaceAll(r'\"', '"');

/// Kaynaktaki bütün T(...) metinleri: İngilizce -> Türkçe.
Map<String, String> _sourceTexts() {
  final out = <String, String>{};
  for (final f in Directory('lib/redesign').listSync().whereType<File>()) {
    if (!f.path.endsWith('.dart') || f.path.endsWith('rd_i18n.dart')) continue;
    for (final m in _pat.allMatches(f.readAsStringSync())) {
      final tr = _unq(m.group(1) ?? m.group(2)!);
      final en = _unq(m.group(3) ?? m.group(4)!);
      out[en] = tr;
    }
  }
  return out;
}

void main() {
  test('tablo dilleri Strings.languages sırasında (tr, en hariç)', () {
    expect(kRdI18nLangs, Strings.languages.skip(2).toList());
    expect(Strings.languages.length, 33);
  });

  test('kaynaktaki her T metni 33 dilde dolu', () {
    final texts = _sourceTexts();
    expect(texts.length, greaterThan(300));
    final missing = <String>[];
    for (final e in texts.entries) {
      if (e.key.isEmpty) continue;
      final row = kRdI18n[e.key];
      if (row == null || row.length != kRdI18nLangs.length || row.any((s) => s.trim().isEmpty)) {
        missing.add(e.key);
        continue;
      }
      // Yer tutucu ({0}) her dilde korunmalı.
      if (e.key.contains('{0}')) {
        for (var i = 0; i < row.length; i++) {
          if (!row[i].contains('{0}')) missing.add('${e.key} [${kRdI18nLangs[i]}]');
        }
      }
    }
    expect(missing, isEmpty, reason: 'Çevirisi eksik metinler (tool/rd_i18n/*.txt + gen.py): $missing');
  });

  test('T.of her dilde boş olmayan ve tablodaki metni verir', () {
    final texts = _sourceTexts();
    for (final e in texts.entries.where((e) => e.key.isNotEmpty).take(80)) {
      final t = T(e.value, e.key);
      expect(t.of('tr'), e.value);
      expect(t.of('en'), e.key);
      for (var i = 0; i < kRdI18nLangs.length; i++) {
        expect(t.of(kRdI18nLangs[i]), kRdI18n[e.key]![i]);
      }
    }
  });

  test('yasal metin anahtarları 33 dilde dolu', () {
    for (final e in kRdLegalTx.entries) {
      expect(e.value.length, 33, reason: e.key);
      expect(e.value.every((s) => s.trim().isNotEmpty), isTrue, reason: e.key);
    }
  });
}
