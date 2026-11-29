/// Saf Dart GIF89a kodlayıcı (EK6 madde 12): son 10 saniyenin kısa, döngülü
/// animasyonu. Sabit 6×7×6 renk küpü + 4 gri (256 renk) kullanır: hızlıdır,
/// karelere göre palet hesaplamaz, sonucu belirlenimcidir.
library;

import 'dart:typed_data';

class GifFrame {
  final int width, height;

  /// RGBA, satır satır (width*height*4 bayt).
  final Uint8List rgba;
  const GifFrame(this.width, this.height, this.rgba);
}

class GifEncoder {
  static final Uint8List palette = _buildPalette();

  static Uint8List _buildPalette() {
    final p = Uint8List(768);
    var i = 0;
    for (var r = 0; r < 6; r++) {
      for (var g = 0; g < 7; g++) {
        for (var b = 0; b < 6; b++) {
          p[i++] = r * 255 ~/ 5;
          p[i++] = g * 255 ~/ 6;
          p[i++] = b * 255 ~/ 5;
        }
      }
    }
    // 252..255: ara griler.
    for (final v in const [64, 128, 192, 224]) {
      p[i++] = v;
      p[i++] = v;
      p[i++] = v;
    }
    return p;
  }

  /// RGB → palet dizini.
  static int index(int r, int g, int b) {
    final ri = (r * 5 + 127) ~/ 255, gi = (g * 6 + 127) ~/ 255, bi = (b * 5 + 127) ~/ 255;
    return ri * 42 + gi * 6 + bi;
  }

  /// Kareleri [delayCs] (yüzde bir saniye) aralıkla, sonsuz döngüde kodlar.
  /// Bütün kareler ilk karenin boyutunda olmalıdır.
  static Uint8List encode(List<GifFrame> frames, {int delayCs = 25}) {
    if (frames.isEmpty) throw ArgumentError('no frames');
    final w = frames.first.width, h = frames.first.height;
    final out = BytesBuilder(copy: false);
    void u16(int v) => out.add([v & 0xFF, (v >> 8) & 0xFF]);
    out.add('GIF89a'.codeUnits);
    u16(w);
    u16(h);
    out.add([0xF7, 0, 0]);
    out.add(palette);
    // NETSCAPE2.0: sonsuz döngü.
    out.add([0x21, 0xFF, 0x0B, ...'NETSCAPE2.0'.codeUnits, 0x03, 0x01, 0x00, 0x00, 0x00]);
    final idx = Uint8List(w * h);
    for (final f in frames) {
      if (f.width != w || f.height != h) throw ArgumentError('frame size mismatch');
      final px = f.rgba;
      for (var i = 0, p = 0; i < idx.length; i++, p += 4) {
        idx[i] = index(px[p], px[p + 1], px[p + 2]);
      }
      out.add([0x21, 0xF9, 0x04, 0x00]);
      u16(delayCs);
      out.add([0x00, 0x00]);
      out.add([0x2C]);
      u16(0);
      u16(0);
      u16(w);
      u16(h);
      out.add([0x00, 0x08]);
      final data = lzw(idx, 8);
      for (var o = 0; o < data.length; o += 255) {
        final n = (data.length - o).clamp(0, 255);
        out.addByte(n);
        out.add(Uint8List.sublistView(data, o, o + n));
      }
      out.addByte(0);
    }
    out.addByte(0x3B);
    return out.toBytes();
  }

  /// GIF LZW sıkıştırma (değişken kod boyu, 4096'da sözlük sıfırlanır).
  static Uint8List lzw(Uint8List indices, int minCodeSize) {
    final out = BytesBuilder(copy: false);
    final clear = 1 << minCodeSize, eoi = clear + 1;
    var codeSize = minCodeSize + 1, next = eoi + 1;
    var acc = 0, bits = 0;
    final buf = <int>[];
    void emit(int code) {
      acc |= code << bits;
      bits += codeSize;
      while (bits >= 8) {
        buf.add(acc & 0xFF);
        acc >>= 8;
        bits -= 8;
      }
      if (buf.length >= 4096) {
        out.add(buf);
        buf.clear();
      }
    }

    final table = <int, int>{};
    emit(clear);
    if (indices.isEmpty) {
      emit(eoi);
    } else {
      var cur = indices[0];
      for (var i = 1; i < indices.length; i++) {
        final k = indices[i];
        final key = (cur << 8) | k;
        final hit = table[key];
        if (hit != null) {
          cur = hit;
          continue;
        }
        emit(cur);
        if (next == 4096) {
          emit(clear);
          next = eoi + 1;
          codeSize = minCodeSize + 1;
          table.clear();
        } else {
          if (next >= (1 << codeSize)) codeSize++;
          table[key] = next++;
        }
        cur = k;
      }
      emit(cur);
      emit(eoi);
    }
    if (bits > 0) buf.add(acc & 0xFF);
    out.add(buf);
    return out.toBytes();
  }
}
