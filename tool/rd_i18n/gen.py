#!/usr/bin/env python3
"""Yeni kabuk metinlerinin (T('tr', 'en')) 31 ek dildeki çevirilerinden
lib/redesign/rd_i18n.dart dosyasını üretir.

Kaynak: tool/rd_i18n/en.txt (İngilizce anahtarlar, satır satır) ve her dil
için aynı sırada <dil>.txt. Yeni bir T(...) eklendiğinde en.txt'ye ve bütün
dil dosyalarına aynı satıra çevirisi eklenmeli; test/rd_i18n_test.dart eksik
anahtarı CI'da yakalar.

Kullanım: python3 tool/rd_i18n/gen.py
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
# Strings.languages sırası (tr ve en hariç).
LANGS = ['de', 'es', 'fr', 'ar', 'fa', 'he', 'ur', 'ru', 'uk', 'pl', 'cs', 'ro', 'hu', 'el', 'it', 'pt',
         'nl', 'sv', 'da', 'nb', 'fi', 'ja', 'ko', 'zh', 'hi', 'bn', 'id', 'ms', 'th', 'vi', 'fil']


def read(name):
    with open(os.path.join(HERE, name + '.txt'), encoding='utf-8') as f:
        return f.read().rstrip('\n').split('\n')


def q(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('$', '\\$') + '"'


keys = read('en')
cols = {l: read(l) for l in LANGS}
for l, v in cols.items():
    if len(v) != len(keys):
        raise SystemExit(f'{l}.txt: {len(v)} satır, en.txt: {len(keys)}')
out = ['// ÜRETİLMİŞ DOSYA: tool/rd_i18n/gen.py ile üretilir; elle düzenlemeyin.',
       '// Yeni kabuk metinlerinin (T) tr ve en dışındaki 31 dildeki karşılıkları,',
       '// Strings.languages sırasıyla (de, es, fr, ar, …, fil).',
       '',
       'const List<String> kRdI18nLangs = [' + ', '.join(q(l) for l in LANGS) + '];',
       '',
       'const Map<String, List<String>> kRdI18n = {']
for i, k in enumerate(keys):
    out.append('  ' + q(k) + ': [' + ', '.join(q(cols[l][i]) for l in LANGS) + '],')
out.append('};')
with open(os.path.join(ROOT, 'lib', 'redesign', 'rd_i18n.dart'), 'w', encoding='utf-8') as f:
    f.write('\n'.join(out) + '\n')
print('ok', len(keys), 'anahtar,', len(LANGS), 'dil')
