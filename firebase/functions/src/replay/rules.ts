// Masa motorunun (masa-motoru/lib/src) çevrimiçi oynanan, şanssız (zar/kart
// yok) iki kişilik oyunlarının kurallarının birebir sunucu kopyası. Hamle
// günlüğü (matches/{id}/moves) baştan oynatılır; yasa dışı hamle, sırası
// olmayan koltuğun hamlesi ya da bitmiş oyuna eklenen hamle maçı geçersiz
// kılar ve kazanan sunucuda hesaplanır.
//
// Hamle kodlaması (board_game.dart): mv(from, to, extra) =
//   (extra << 20) | ((from + 1) << 10) | to ; kPass = 1023.
// Çevrimiçi bölüm ayarı: online_ui.dart → difficulty 4, açılış hamlesi yok
// (board_levels.dart: _versus → opening 0), başlangıç sırası koltuk 0.
//
// Motor tarafında kural değişirse bu dosya ve test/replay.test.mjs
// güncellenmelidir (CI: functions işi).

export const kPass = 1023;
export const mvTo = (m: number): number => m & 1023;
export const mvFrom = (m: number): number => ((m >> 10) & 1023) - 1;
export const mv = (from: number, to: number, extra = 0): number => (extra << 20) | ((from + 1) << 10) | to;

export class Grid {
  turn = 0;
  ply = 0;
  last = -1;
  readonly vars: number[] = new Array(8).fill(0);
  constructor(readonly cols: number, readonly rows: number, readonly cells: number[]) {}
  inside(c: number, r: number): boolean {
    return c >= 0 && r >= 0 && c < this.cols && r < this.rows;
  }
}

export interface Rules {
  readonly id: string;
  readonly maxPly: number;
  initial(): Grid;
  moves(s: Grid): number[];
  apply(s: Grid, m: number): void;
  isOver(s: Grid): boolean;
  /** Kazanan koltuk; -1 berabere. */
  winner(s: Grid): number;
}

// ------------------------------------------------------------- Sıra oyunları
// LineRules: XOX (3×3, 3), Dörtle (7×6, 4, yerçekimi), Beşleme (11×11, 5).
export class LineRules implements Rules {
  constructor(readonly id: string, readonly cols: number, readonly rows: number, readonly k: number,
              readonly gravity = false, readonly exact = false) {}
  get maxPly(): number { return this.cols * this.rows + 1; }
  initial(): Grid { return new Grid(this.cols, this.rows, new Array(this.cols * this.rows).fill(-1)); }
  moves(s: Grid): number[] {
    if (this.isOver(s)) return [];
    const out: number[] = [];
    if (this.gravity) {
      for (let c = 0; c < this.cols; c++) {
        for (let r = this.rows - 1; r >= 0; r--) {
          if (s.cells[r * this.cols + c] < 0) {
            out.push(mv(-1, r * this.cols + c));
            break;
          }
        }
      }
      return out;
    }
    for (let i = 0; i < s.cells.length; i++) if (s.cells[i] < 0) out.push(mv(-1, i));
    return out;
  }
  apply(s: Grid, m: number): void {
    const cell = mvTo(m);
    const p = s.turn;
    s.cells[cell] = p;
    s.last = cell;
    s.ply++;
    if (this.winsAt(s, cell, p)) s.vars[0] = p + 1;
    else if (!s.cells.includes(-1)) s.vars[0] = 3;
    s.turn = 1 - p;
  }
  winsAt(s: Grid, cell: number, p: number): boolean {
    const c0 = cell % this.cols, r0 = Math.floor(cell / this.cols);
    for (const [dc, dr] of [[1, 0], [0, 1], [1, 1], [1, -1]]) {
      let n = 1;
      for (const sgn of [-1, 1]) {
        let c = c0 + dc * sgn, r = r0 + dr * sgn;
        while (s.inside(c, r) && s.cells[r * this.cols + c] === p) {
          n++;
          c += dc * sgn;
          r += dr * sgn;
        }
      }
      if (this.exact ? n === this.k : n >= this.k) return true;
    }
    return false;
  }
  isOver(s: Grid): boolean { return s.vars[0] !== 0; }
  winner(s: Grid): number { return s.vars[0] === 1 ? 0 : s.vars[0] === 2 ? 1 : -1; }
}

// ------------------------------------------------------------------ Reversi
const DIRS8 = [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]];
export class ReversiRules implements Rules {
  readonly id = 'reversi';
  constructor(readonly n = 8) {}
  get maxPly(): number { return this.n * this.n * 2; }
  initial(): Grid {
    const n = this.n;
    const s = new Grid(n, n, new Array(n * n).fill(-1));
    const h = n >> 1;
    s.cells[(h - 1) * n + h - 1] = 1;
    s.cells[h * n + h] = 1;
    s.cells[(h - 1) * n + h] = 0;
    s.cells[h * n + h - 1] = 0;
    return s;
  }
  flips(s: Grid, cell: number, p: number): number[] {
    const n = this.n;
    const out: number[] = [];
    const c0 = cell % n, r0 = Math.floor(cell / n);
    for (const [dc, dr] of DIRS8) {
      const line: number[] = [];
      let c = c0 + dc, r = r0 + dr;
      while (s.inside(c, r) && s.cells[r * n + c] === 1 - p) {
        line.push(r * n + c);
        c += dc;
        r += dr;
      }
      if (line.length && s.inside(c, r) && s.cells[r * n + c] === p) out.push(...line);
    }
    return out;
  }
  legal(s: Grid, p: number): number[] {
    const out: number[] = [];
    for (let i = 0; i < s.cells.length; i++) if (s.cells[i] < 0 && this.flips(s, i, p).length) out.push(mv(-1, i));
    return out;
  }
  moves(s: Grid): number[] {
    if (this.isOver(s)) return [];
    const l = this.legal(s, s.turn);
    return l.length ? l : [kPass];
  }
  apply(s: Grid, m: number): void {
    const p = s.turn;
    s.ply++;
    if (m === kPass) {
      s.vars[1]++;
      s.last = -1;
    } else {
      const cell = mvTo(m);
      for (const f of this.flips(s, cell, p)) s.cells[f] = p;
      s.cells[cell] = p;
      s.last = cell;
      s.vars[1] = 0;
    }
    s.turn = 1 - p;
    if (s.vars[1] >= 2 || !s.cells.includes(-1)) s.vars[0] = 1;
  }
  isOver(s: Grid): boolean { return s.vars[0] === 1; }
  count(s: Grid, p: number): number { return s.cells.filter((x) => x === p).length; }
  winner(s: Grid): number {
    const a = this.count(s, 0), b = this.count(s, 1);
    return a === b ? -1 : a > b ? 0 : 1;
  }
}

// ---------------------------------------------------------------------- Hex
const HEX_NB = [[1, 0], [-1, 0], [0, 1], [0, -1], [1, -1], [-1, 1]];
export class HexRules implements Rules {
  readonly id = 'hex';
  constructor(readonly n = 11) {}
  get maxPly(): number { return this.n * this.n + 1; }
  initial(): Grid { return new Grid(this.n, this.n, new Array(this.n * this.n).fill(-1)); }
  moves(s: Grid): number[] {
    if (this.isOver(s)) return [];
    const out: number[] = [];
    for (let i = 0; i < s.cells.length; i++) if (s.cells[i] < 0) out.push(mv(-1, i));
    return out;
  }
  apply(s: Grid, m: number): void {
    const cell = mvTo(m);
    const p = s.turn;
    s.cells[cell] = p;
    s.last = cell;
    s.ply++;
    if (this.dist(s, p) === 0) s.vars[0] = p + 1;
    s.turn = 1 - p;
  }
  /** 0-1 BFS: kendi taşı 0, boş 1, rakip geçilmez; kenardan kenara mesafe. */
  dist(s: Grid, p: number): number {
    const n = this.n;
    const inf = 1 << 20;
    const d = new Array(n * n).fill(inf);
    const dq: number[] = [];
    let head = 0;
    const push = (i: number, w: number): void => {
      const v = s.cells[i];
      if (v === 1 - p) return;
      const cost = w + (v === p ? 0 : 1);
      if (cost < d[i]) {
        d[i] = cost;
        dq.push(i);
      }
    };
    for (let k = 0; k < n; k++) push(p === 0 ? k : k * n, 0);
    let iter = 0;
    while (head < dq.length && iter++ < 20000) {
      const i = dq[head++];
      const c = i % n, r = Math.floor(i / n);
      for (const [dc, dr] of HEX_NB) {
        const nc = c + dc, nr = r + dr;
        if (nc < 0 || nr < 0 || nc >= n || nr >= n) continue;
        push(nr * n + nc, d[i]);
      }
    }
    let best = inf;
    for (let k = 0; k < n; k++) {
      const i = p === 0 ? (n - 1) * n + k : k * n + n - 1;
      if (d[i] < best) best = d[i];
    }
    return best;
  }
  isOver(s: Grid): boolean { return s.vars[0] !== 0; }
  winner(s: Grid): number { return s.vars[0] - 1; }
}

// -------------------------------------------------------- Noktalar ve kutular
export class DotsRules implements Rules {
  readonly id = 'dots';
  constructor(readonly w: number, readonly h: number) {}
  get hCount(): number { return this.w * (this.h + 1); }
  get vCount(): number { return (this.w + 1) * this.h; }
  get edges(): number { return this.hCount + this.vCount; }
  get maxPly(): number { return this.edges + 1; }
  hEdge(c: number, r: number): number { return r * this.w + c; }
  vEdge(c: number, r: number): number { return this.hCount + r * (this.w + 1) + c; }
  boxEdges(c: number, r: number): number[] { return [this.hEdge(c, r), this.hEdge(c, r + 1), this.vEdge(c, r), this.vEdge(c + 1, r)]; }
  edgeBoxes(e: number): number[] {
    const { w, h } = this;
    if (e < this.hCount) {
      const c = e % w, r = Math.floor(e / w);
      const out: number[] = [];
      if (r > 0) out.push((r - 1) * w + c);
      if (r < h) out.push(r * w + c);
      return out;
    }
    const x = e - this.hCount;
    const c = x % (w + 1), r = Math.floor(x / (w + 1));
    const out: number[] = [];
    if (c > 0) out.push(r * w + c - 1);
    if (c < w) out.push(r * w + c);
    return out;
  }
  sides(s: Grid, box: number): number {
    const c = box % this.w, r = Math.floor(box / this.w);
    return this.boxEdges(c, r).filter((e) => s.cells[e] >= 0).length;
  }
  initial(): Grid { return new Grid(this.w, this.h, new Array(this.edges + this.w * this.h).fill(-1)); }
  moves(s: Grid): number[] {
    if (this.isOver(s)) return [];
    const out: number[] = [];
    for (let e = 0; e < this.edges; e++) if (s.cells[e] < 0) out.push(mv(-1, e));
    return out;
  }
  apply(s: Grid, m: number): void {
    const e = mvTo(m);
    const p = s.turn;
    s.cells[e] = p;
    s.last = e;
    s.ply++;
    let made = 0;
    for (const b of this.edgeBoxes(e)) {
      if (this.sides(s, b) === 4 && s.cells[this.edges + b] < 0) {
        s.cells[this.edges + b] = p;
        s.vars[1 + p]++;
        made++;
      }
    }
    if (made === 0) s.turn = 1 - p;
    if (s.vars[1] + s.vars[2] === this.w * this.h) s.vars[0] = 1;
  }
  isOver(s: Grid): boolean { return s.vars[0] === 1; }
  winner(s: Grid): number { return s.vars[1] === s.vars[2] ? -1 : s.vars[1] > s.vars[2] ? 0 : 1; }
}

/**
 * Oyun kimliği → çevrimiçi kural takımı (presets.dart, difficulty 4).
 * Burada olmayan oyunlarda maç sonucu değişmezlerle denetlenir (match.ts).
 */
export function rulesFor(gameId: string): Rules | null {
  switch (gameId) {
    case 'oyun-xox': return new LineRules('xox', 3, 3, 3);
    case 'oyun-dortle': return new LineRules('dortle', 7, 6, 4, true);
    case 'oyun-besleme': return new LineRules('besleme', 11, 11, 5);
    case 'oyun-reversi': return new ReversiRules(8);
    case 'oyun-hex': return new HexRules(9);
    case 'oyun-noktalar-ve-kutular': return new DotsRules(4, 4);
    default: return null;
  }
}

export interface LoggedMove { n: number; seat: number; move: string }
export type ReplayResult =
  | { ok: true; winner: number; plies: number; over: boolean }
  | { ok: false; reason: string; at: number };

/**
 * Hamle günlüğünü baştan oynatır. Günlük n sırasına göre dizilmiş olmalı ve
 * boşluksuz olmalı (kurallar aynı n'ye ikinci yazmayı zaten reddeder).
 */
export function replay(rules: Rules, log: LoggedMove[]): ReplayResult {
  const s = rules.initial();
  for (let i = 0; i < log.length; i++) {
    const e = log[i];
    if (e.n !== i) return { ok: false, reason: 'gap', at: i };
    if (rules.isOver(s) || s.ply >= rules.maxPly) return { ok: false, reason: 'after-end', at: i };
    if (!/^[0-9]{1,8}$/.test(e.move)) return { ok: false, reason: 'format', at: i };
    const m = Number(e.move);
    if (e.seat !== s.turn) return { ok: false, reason: 'turn', at: i };
    if (!rules.moves(s).includes(m)) return { ok: false, reason: 'illegal', at: i };
    rules.apply(s, m);
  }
  const over = rules.isOver(s) || s.ply >= rules.maxPly;
  return { ok: true, winner: over ? rules.winner(s) : -2, plies: s.ply, over };
}
