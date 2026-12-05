// Ödüllü turnuvalar (çevrimiçi kart/masa oyunları; genellenebilir).
//
// Biçim: belirli süre (gün/hafta) içinde turnuva havuzunda oynanan maçlardan
// puan tablosu (eleme ağacı yok). Eşit puanda galibiyet, sonra Buchholz
// (rakiplerin puan toplamı), sonra daha az maç, sonra erken kayıt.
//
// Giriş ÜCRETSİZDİR. Ödüller yalnız oyun içidir ve satın alınamaz, nakde
// çevrilemez, aktarılamaz: rozet, unvan, kozmetik (masa, kart arkası, avatar
// çerçevesi), turnuva/sezon puanı. Jeton, gerçek para, çekiliş ya da şansa
// bağlı ödül YOKTUR.
//
// Eşleştirme mevcut çok oyunculu yolu kullanır: istemci hızlı eşleşmede
// sürüm anahtarına havuz etiketi ekler (`<sürüm>~t<etiket>`); aynı etiketi
// taşımayan (eski ya da turnuvasız) istemciler bu masalara oturamaz. Sonucu
// yalnız sunucu yazar: kazanan matchResult ile aynı yoldan (hamle günlüğü /
// değişmezler) bulunur, istemcinin iddiası puana çevrilmez.
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { db, fail, flag, GAME_ID, rateLimit, seatInfo, str, suspended, weekKey } from './common';
import { reportMatchResult } from './match';

// ------------------------------------------------------------------ türler
export type Kind = 'd' | 'w';

export interface TRules {
  /** Galibiyet / beraberlik / yenilgi puanı. */
  win: number;
  draw: number;
  loss: number;
  /** Maçı sonuna kadar oynayana katılım puanı (masadan kaçana verilmez). */
  play: number;
  /** Aynı rakiple sayılan en çok maç (anlaşmalı maçlara karşı). */
  maxPerOpp: number;
  /** Turnuvada sayılan en çok maç. */
  maxGames: number;
  /** Sayılması için en az hamle sayısı ve süre (saniye). */
  minMoves: number;
  minSec: number;
  /** Sıralama ödülü için en az maç. */
  minGames: number;
}

/** Ödül bandı. [from]..[to] sıra (1'den), ya da [pct]: ilk yüzde dilim. */
export interface Prize {
  from: number;
  to: number;
  pct?: number;
  badge: string;
  title?: string;
  cosmetic?: string;
  /** Sezon sıralamasına eklenen turnuva puanı. */
  season: number;
}

export interface TourneyGame {
  gameId: string;
  seats: number;
  daily?: boolean;
  weekly?: boolean;
}

export interface Row {
  uid: string;
  name: string;
  avatar: number;
  pts: number;
  w: number;
  d: number;
  l: number;
  n: number;
  at: number;
  bh: number;
}

export interface TView {
  gameId: string;
  seats: number;
  start: number;
  end: number;
  tag: string;
  status: string;
}

export interface MatchView {
  gameId: string;
  size: number;
  private: boolean;
  v: string;
  created: number;
  uids: string[];
  seats: { uid: string }[];
}

// ------------------------------------------------------------- sabitler
/** Turnuva günü/haftası Türkiye saatine göre (UTC+3, yaz saati yok). */
export const TZ_OFFSET_MIN = Number(process.env.TOURNEY_TZ_OFFSET_MIN ?? 180);
/** Bitişten sonra sonucu bildirmek için tanınan süre (finalize bundan sonra). */
export const GRACE_MS = 30 * 60_000;
/** Turnuva belgeleri bitişten bu kadar sonra TTL ile silinir. */
export const KEEP_MS = 60 * 86400_000;

/** Varsayılan turnuva oyunları (config/tournaments.games ile değiştirilebilir). */
export const DEFAULT_GAMES: TourneyGame[] = [
  { gameId: 'oyun-101-okey', seats: 4, daily: true, weekly: true },
  { gameId: 'oyun-batak', seats: 4, daily: true, weekly: true },
  { gameId: 'oyun-pisti', seats: 2, daily: true, weekly: true },
];

export const DEFAULT_RULES: Record<Kind, TRules> = {
  d: { win: 3, draw: 1, loss: 0, play: 1, maxPerOpp: 3, maxGames: 30, minMoves: 8, minSec: 45, minGames: 3 },
  w: { win: 3, draw: 1, loss: 0, play: 1, maxPerOpp: 5, maxGames: 120, minMoves: 8, minSec: 45, minGames: 5 },
};

/** Ödül bantları: ilk eşleşen bant verilir (sıra → yüzde → katılım). */
export function prizesFor(kind: Kind): Prize[] {
  if (kind === 'w') {
    return [
      { from: 1, to: 1, badge: 'gold', title: 'title_weekly_champion', cosmetic: 'table_gold', season: 90 },
      { from: 2, to: 2, badge: 'silver', cosmetic: 'cardback_silver', season: 60 },
      { from: 3, to: 3, badge: 'bronze', cosmetic: 'cardback_bronze', season: 45 },
      { from: 4, to: 1_000_000, pct: 10, badge: 'top10', cosmetic: 'cardback_star', season: 24 },
      { from: 1, to: 1_000_000, badge: 'finisher', season: 6 },
    ];
  }
  return [
    { from: 1, to: 1, badge: 'gold', title: 'title_daily_champion', cosmetic: 'frame_laurel', season: 30 },
    { from: 2, to: 2, badge: 'silver', cosmetic: 'frame_silver', season: 20 },
    { from: 3, to: 3, badge: 'bronze', cosmetic: 'frame_bronze', season: 15 },
    { from: 4, to: 1_000_000, pct: 10, badge: 'top10', season: 8 },
    { from: 1, to: 1_000_000, badge: 'finisher', season: 2 },
  ];
}

// ------------------------------------------------------------ dönemler
const pad = (n: number): string => String(n).padStart(2, '0');

/** [now] anının içinde bulunduğu gün/hafta: anahtar ve UTC sınırları (ms). */
export function periodOf(kind: Kind, now: number, offsetMin = TZ_OFFSET_MIN): { key: string; start: number; end: number } {
  const off = offsetMin * 60_000;
  const local = new Date(now + off);
  const y = local.getUTCFullYear(), m = local.getUTCMonth(), d = local.getUTCDate();
  if (kind === 'd') {
    const start = Date.UTC(y, m, d) - off;
    return { key: `${y}-${pad(m + 1)}-${pad(d)}`, start, end: start + 86400_000 };
  }
  const wd = local.getUTCDay() || 7; // Pazartesi 1 … Pazar 7
  const mondayUtc = Date.UTC(y, m, d - (wd - 1));
  const start = mondayUtc - off;
  return { key: weekKey(new Date(mondayUtc)), start, end: start + 7 * 86400_000 };
}

export const TID = /^(d|w)_([0-9]{4}-[0-9]{2}-[0-9]{2}|[0-9]{4}-W[0-9]{2})_([a-z0-9-]{1,64})$/;

export function tournamentId(kind: Kind, key: string, gameId: string): string {
  return `${kind}_${key}_${gameId}`;
}

/** Havuz etiketi: turnuva kimliğinin FNV-1a özeti (36 tabanı, ≤7 karakter). */
export function poolTag(tid: string): string {
  let h = 0x811c9dc5;
  for (let i = 0; i < tid.length; i++) {
    h ^= tid.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h.toString(36);
}

/** Masanın sürüm anahtarındaki havuz etiketi (yoksa null). */
export function poolOf(v: string): string | null {
  const i = v.lastIndexOf('~t');
  return i < 0 ? null : v.slice(i + 2) || null;
}

/** Sezon: turnuvanın bittiği ay (yerel saat), ör. 2026-12. */
export function seasonKey(endMs: number, offsetMin = TZ_OFFSET_MIN): string {
  const t = new Date(endMs - 1 + offsetMin * 60_000);
  return `${t.getUTCFullYear()}-${pad(t.getUTCMonth() + 1)}`;
}

// ---------------------------------------------------------- puan/sıralama
/** Bir maçın puanı: sonuç (1/0.5/0) ve katılım (masadan kaçılmadıysa). */
export function matchPoints(r: TRules, score: number, forfeited: boolean): number {
  const base = score >= 1 ? r.win : score >= 0.5 ? r.draw : r.loss;
  return base + (forfeited ? 0 : r.play);
}

/** Buchholz: rakiplerin (her karşılaşma için) puanlarının toplamı. */
export function buchholz(opp: Record<string, number>, ptsOf: (uid: string) => number): number {
  let s = 0;
  for (const [u, k] of Object.entries(opp)) s += k * ptsOf(u);
  return s;
}

/** Sıralama: puan, galibiyet, Buchholz, az maç, erken kayıt, kimlik. */
export function standings(rows: Row[]): Row[] {
  return [...rows].sort(
    (a, b) => b.pts - a.pts || b.w - a.w || b.bh - a.bh || a.n - b.n || a.at - b.at || (a.uid < b.uid ? -1 : a.uid > b.uid ? 1 : 0),
  );
}

export interface Award { uid: string; rank: number; prize: Prize | null }

/**
 * Sıralamadan ödüller. Sıra ödülü için en az [TRules.minGames] maç ve
 * pozitif puan gerekir; uygun olmayan oyuncular sıra almaz (eşik altı).
 * Yüzde bandı uygun oyuncu sayısı üzerinden hesaplanır.
 */
export function awards(sorted: Row[], prizes: Prize[], r: TRules): Award[] {
  const eligible = sorted.filter((x) => x.n >= r.minGames && x.pts > 0);
  const out: Award[] = [];
  eligible.forEach((x, i) => {
    const rank = i + 1;
    const prize =
      prizes.find((p) => rank >= p.from && rank <= p.to && (p.pct === undefined || rank <= Math.max(1, Math.ceil((eligible.length * p.pct) / 100)))) ??
      null;
    out.push({ uid: x.uid, rank, prize });
  });
  return out;
}

/** Turnuva maçı denetimi (saf): uygunsa null, değilse neden. */
export function checkMatch(t: TView, m: MatchView, uid: string): string | null {
  if (t.status !== 'open') return 'closed';
  if (!m.uids.includes(uid)) return 'member';
  if (m.gameId !== t.gameId) return 'game';
  if (m.size !== t.seats) return 'size';
  if (m.private) return 'private';
  if (poolOf(m.v) !== t.tag) return 'pool';
  if (!(m.created >= t.start - 60_000 && m.created < t.end)) return 'time';
  if (m.seats.filter((s) => s.uid !== '').length < 2) return 'humans';
  return null;
}

// ------------------------------------------------------------- ayarlar
let cfg: { at: number; games: TourneyGame[] } | null = null;

/** config/tournaments: { games: [{gameId, seats, daily, weekly}] } (isteğe bağlı). */
export async function tourneyGames(): Promise<TourneyGame[]> {
  if (!cfg || Date.now() - cfg.at > 300_000) {
    const s = await db().collection('config').doc('tournaments').get();
    const raw = s.get('games');
    const games: TourneyGame[] = [];
    if (Array.isArray(raw)) {
      for (const g of raw) {
        if (!g || typeof g !== 'object') continue;
        const o = g as Record<string, unknown>;
        if (typeof o.gameId !== 'string' || !GAME_ID.test(o.gameId)) continue;
        const seats = typeof o.seats === 'number' && Number.isInteger(o.seats) && o.seats >= 2 && o.seats <= 8 ? o.seats : 0;
        if (!seats) continue;
        games.push({ gameId: o.gameId, seats, daily: o.daily !== false, weekly: o.weekly !== false });
      }
    }
    cfg = { at: Date.now(), games: s.exists && Array.isArray(raw) ? games : DEFAULT_GAMES };
  }
  return cfg.games;
}

export function resetTourneyCache(): void {
  cfg = null;
}

// ---------------------------------------------------------- Firestore
const tref = (tid: string) => db().collection('tournaments').doc(tid);
const ms = (v: unknown): number => (v instanceof Timestamp ? v.toMillis() : typeof v === 'number' ? v : 0);

function rowOf(uid: string, d: FirebaseFirestore.DocumentData | undefined): Row {
  const n = (k: string): number => (typeof d?.[k] === 'number' ? (d[k] as number) : 0);
  return { uid, name: String(d?.name ?? '').slice(0, 16), avatar: n('avatar'), pts: n('pts'), w: n('w'), d: n('d'), l: n('l'), n: n('n'), at: ms(d?.at), bh: n('bh') };
}

/** Turnuva belgesi (yoksa oluşturur; varsa dokunmaz). */
export async function ensureTournament(kind: Kind, g: TourneyGame, at: number): Promise<string> {
  const p = periodOf(kind, at);
  const tid = tournamentId(kind, p.key, g.gameId);
  try {
    await tref(tid).create({
      gameId: g.gameId,
      seats: g.seats,
      kind,
      period: p.key,
      start: Timestamp.fromMillis(p.start),
      end: Timestamp.fromMillis(p.end),
      status: 'open',
      players: 0,
      games: 0,
      rules: DEFAULT_RULES[kind],
      prizes: prizesFor(kind),
      season: seasonKey(p.end),
      tag: poolTag(tid),
      // Ödüllerin parasal değeri yoktur: istemci bu işareti ekranda gösterir.
      noCash: true,
      created: FieldValue.serverTimestamp(),
      expireAt: Timestamp.fromMillis(p.end + KEEP_MS),
    });
  } catch (e) {
    if ((e as { code?: number }).code !== 6) throw e; // 6 = ALREADY_EXISTS
  }
  return tid;
}

/** Zamanlanmış: bu ve bir sonraki gün/hafta turnuvaları hazır olsun. */
export async function scheduleTournaments(now = Date.now()): Promise<string[]> {
  const out: string[] = [];
  for (const g of await tourneyGames()) {
    if (g.daily !== false) {
      out.push(await ensureTournament('d', g, now));
      out.push(await ensureTournament('d', g, periodOf('d', now).end + 1));
    }
    if (g.weekly !== false) {
      out.push(await ensureTournament('w', g, now));
      out.push(await ensureTournament('w', g, periodOf('w', now).end + 1));
    }
  }
  return out;
}

function tview(tid: string, s: FirebaseFirestore.DocumentSnapshot): TView & { kind: Kind; rules: TRules; prizes: Prize[] } {
  const kind = (s.get('kind') === 'w' ? 'w' : 'd') as Kind;
  return {
    gameId: String(s.get('gameId') ?? ''),
    seats: Number(s.get('seats') ?? 0),
    start: ms(s.get('start')),
    end: ms(s.get('end')),
    tag: String(s.get('tag') ?? poolTag(tid)),
    status: String(s.get('status') ?? ''),
    kind,
    rules: { ...DEFAULT_RULES[kind], ...((s.get('rules') as Partial<TRules> | undefined) ?? {}) },
    prizes: (s.get('prizes') as Prize[] | undefined) ?? prizesFor(kind),
  };
}

// ---------------------------------------------------------------- liste
export interface ListIn { gameIds?: unknown }

function publicView(tid: string, s: FirebaseFirestore.DocumentSnapshot): Record<string, unknown> {
  const t = tview(tid, s);
  return {
    id: tid,
    gameId: t.gameId,
    seats: t.seats,
    kind: t.kind,
    period: String(s.get('period') ?? ''),
    start: t.start,
    end: t.end,
    status: t.status === 'finalizing' ? 'open' : t.status,
    players: Number(s.get('players') ?? 0),
    games: Number(s.get('games') ?? 0),
    rules: t.rules,
    prizes: t.prizes,
    season: String(s.get('season') ?? ''),
    tag: t.tag,
    noCash: true,
    top: ((s.get('final') as unknown[] | undefined) ?? []).slice(0, 10),
  };
}

/**
 * Oyunların yaklaşan, süren ve son 8 gün içinde biten turnuvaları; oturum
 * açan kullanıcının kaydı ve (sürenlerde) anlık sırası ile.
 */
export async function listTournaments(uid: string, data: ListIn, now = Date.now()): Promise<{ now: number; items: Record<string, unknown>[] }> {
  const raw = Array.isArray(data.gameIds) ? data.gameIds : [];
  if (raw.length > 30) fail('invalid-argument', 'gameIds');
  const ids = raw.map((g) => str(g, GAME_ID, 'gameIds'));
  await rateLimit(uid, 'tlist', 120, 3600_000, now);
  const known = new Set((await tourneyGames()).map((g) => g.gameId));
  const wanted = ids.length ? ids.filter((g) => known.has(g)) : [...known];
  const items: Record<string, unknown>[] = [];
  for (let i = 0; i < wanted.length; i += 10) {
    const q = await db()
      .collection('tournaments')
      .where('gameId', 'in', wanted.slice(i, i + 10))
      .where('end', '>=', Timestamp.fromMillis(now - 8 * 86400_000))
      .orderBy('end')
      .limit(200)
      .get();
    for (const s of q.docs) {
      if (ms(s.get('start')) > now + 8 * 86400_000) continue;
      items.push(publicView(s.id, s));
    }
  }
  // Benim kaydım ve anlık sıram.
  const refs = items.map((t) => tref(String(t.id)).collection('entries').doc(uid));
  const mine = refs.length ? await db().getAll(...refs) : [];
  for (let i = 0; i < items.length; i++) {
    const e = mine[i];
    if (!e?.exists) continue;
    const r = rowOf(uid, e.data());
    const me: Record<string, unknown> = { pts: r.pts, w: r.w, d: r.d, l: r.l, n: r.n };
    if (typeof e.get('rank') === 'number') me.rank = e.get('rank');
    else if (items[i].status === 'open' && r.pts > 0) {
      const c = await tref(String(items[i].id)).collection('entries').where('pts', '>', r.pts).count().get();
      me.rank = c.data().count + 1;
    }
    items[i].me = me;
  }
  return { now, items };
}

// ---------------------------------------------------------------- kayıt
export interface JoinIn { tid: unknown }

/** Ücretsiz kayıt. Profil adı gerekir; askıdaki hesap katılamaz. */
export async function joinTournament(uid: string, data: JoinIn, now = Date.now()): Promise<{ joined: boolean; tag: string }> {
  const tid = str(data.tid, TID, 'tid');
  await rateLimit(uid, 'tjoin', 30, 3600_000, now);
  const s = await tref(tid).get();
  if (!s.exists) fail('not-found', 'tournament');
  const t = tview(tid, s);
  if (t.status !== 'open' || now >= t.end) fail('failed-precondition', 'closed');
  if (await suspended(uid)) fail('permission-denied', 'suspended');
  const who = await seatInfo(uid);
  if (!who.name) fail('failed-precondition', 'profile');
  const eref = tref(tid).collection('entries').doc(uid);
  const joined = await db().runTransaction(async (tx) => {
    const e = await tx.get(eref);
    if (e.exists) return false;
    tx.create(eref, { uid, name: who.name, avatar: who.avatar, pts: 0, w: 0, d: 0, l: 0, n: 0, at: FieldValue.serverTimestamp(), expireAt: Timestamp.fromMillis(t.end + KEEP_MS) });
    tx.update(tref(tid), { players: FieldValue.increment(1) });
    return true;
  });
  return { joined, tag: t.tag };
}

// ---------------------------------------------------------- maç bildirimi
export interface ReportIn { tid: unknown; matchId: unknown }
export interface ReportOut {
  status: 'counted' | 'done' | 'pending' | 'invalid' | 'unrated' | 'capped' | 'flagged' | 'late' | 'notjoined';
  reason?: string;
  gained?: number;
  pts?: number;
  n?: number;
}

/**
 * Turnuva maçını sayar. Maç havuzdan, süre içinde, en az iki gerçek oyuncuyla
 * oynanmış olmalı; sonuç matchResult ile aynı doğrulamadan (hamle günlüğü,
 * şüpheli işaret) gelir. Her oyuncu için bir kez sayılır (tekrar çağrı
 * aynı sonucu döndürür).
 */
export async function reportTournamentMatch(uid: string, data: ReportIn, now = Date.now()): Promise<ReportOut> {
  const tid = str(data.tid, TID, 'tid');
  const matchId = str(data.matchId, /^[A-Za-z0-9]{1,64}$/, 'matchId');
  await rateLimit(uid, 'treport', 60, 3600_000, now);
  const ts = await tref(tid).get();
  if (!ts.exists) fail('not-found', 'tournament');
  const t = tview(tid, ts);
  if (now > t.end + GRACE_MS) return { status: 'late' };

  const eref = tref(tid).collection('entries').doc(uid);
  const gref = tref(tid).collection('games').doc(matchId);
  const prev = await gref.get();
  if (prev.get(`credited.${uid}`) !== undefined) {
    const e = rowOf(uid, (await eref.get()).data());
    return { status: 'done', gained: Number(prev.get(`credited.${uid}`)), pts: e.pts, n: e.n };
  }
  if (!(await eref.get()).exists) return { status: 'notjoined' };

  const mref = db().collection('matches').doc(matchId);
  const m = await mref.get();
  if (!m.exists) fail('not-found', 'match');
  const mv: MatchView = {
    gameId: String(m.get('gameId') ?? ''),
    size: Number(m.get('size') ?? 0),
    private: m.get('private') !== false,
    v: String(m.get('v') ?? ''),
    created: ms(m.get('created')),
    uids: (m.get('uids') as string[] | undefined) ?? [],
    seats: ((m.get('seats') as { uid?: string }[] | undefined) ?? []).map((s) => ({ uid: String(s?.uid ?? '') })),
  };
  const bad = checkMatch(t, mv, uid);
  if (bad === 'member') fail('permission-denied', 'member');
  if (bad) return { status: bad === 'humans' ? 'unrated' : 'invalid', reason: bad };

  // Kazanan ve bu koltuğun sonucu: lig puanıyla aynı doğrulama (idempotent).
  const r = await reportMatchResult(uid, { matchId });
  if (r.status === 'pending') return { status: 'pending' };
  if (r.status === 'invalid' || r.status === 'unrated') return { status: r.status === 'invalid' ? 'invalid' : 'unrated', reason: 'result' };
  const res = await db().collection('results').doc(matchId).get();
  const score = res.get(`rated.${uid}`);
  if (typeof score !== 'number') return { status: 'invalid', reason: 'result' };
  const beats = (m.get('beats') as Record<string, unknown> | undefined) ?? {};
  const beat = beats[uid];
  const forfeited = beat instanceof Timestamp && beat.toMillis() === 0;

  // Çok kısa maç (anlaşmalı/boş maç): sayılmaz, incelemeye düşer.
  const moves = await mref.collection('moves').count().get();
  const last = await mref.collection('moves').orderBy('n', 'desc').limit(1).get();
  const lastAt = last.empty ? 0 : ms(last.docs[0].get('ts'));
  const secs = lastAt > 0 && mv.created > 0 ? (lastAt - mv.created) / 1000 : 0;
  if (!forfeited && (moves.data().count < t.rules.minMoves || secs < t.rules.minSec)) {
    await flag(uid, 'tourney-short', { tid, matchId, moves: moves.data().count, secs: Math.round(secs) });
    await gref.set({ credited: { [uid]: 0 }, reason: { [uid]: 'short' }, expireAt: Timestamp.fromMillis(t.end + KEEP_MS) }, { merge: true });
    return { status: 'invalid', reason: 'short' };
  }
  if (await suspended(uid)) return { status: 'flagged' };

  const opps = mv.seats.map((s) => s.uid).filter((u) => u !== '' && u !== uid);
  const pref = db().collection('tourneyPrivate').doc(`${tid}_${uid}`);
  const gained = matchPoints(t.rules, score, forfeited);
  return db().runTransaction(async (tx) => {
    const [g, e, p] = await Promise.all([tx.get(gref), tx.get(eref), tx.get(pref)]);
    if (g.get(`credited.${uid}`) !== undefined) {
      const row = rowOf(uid, e.data());
      return { status: 'done', gained: Number(g.get(`credited.${uid}`)), pts: row.pts, n: row.n } as ReportOut;
    }
    const row = rowOf(uid, e.data());
    const opp = ((p.get('opp') as Record<string, number> | undefined) ?? {});
    const keep = { expireAt: Timestamp.fromMillis(t.end + KEEP_MS) };
    const capped = row.n >= t.rules.maxGames ? 'games' : opps.some((o) => (opp[o] ?? 0) >= t.rules.maxPerOpp) ? 'opponent' : null;
    if (capped) {
      tx.set(gref, { credited: { [uid]: 0 }, reason: { [uid]: capped }, ...keep }, { merge: true });
      return { status: 'capped', reason: capped, gained: 0, pts: row.pts, n: row.n } as ReportOut;
    }
    if (!g.exists) tx.update(tref(tid), { games: FieldValue.increment(1) });
    tx.set(gref, { credited: { [uid]: gained }, gameId: t.gameId, at: FieldValue.serverTimestamp(), ...keep }, { merge: true });
    tx.update(eref, {
      pts: FieldValue.increment(gained),
      n: FieldValue.increment(1),
      [score >= 1 ? 'w' : score >= 0.5 ? 'd' : 'l']: FieldValue.increment(1),
      last: FieldValue.serverTimestamp(),
    });
    const inc: Record<string, unknown> = {};
    for (const o of opps) inc[o] = FieldValue.increment(1);
    tx.set(pref, { uid, tid, opp: inc, ...keep }, { merge: true });
    return { status: 'counted', gained, pts: row.pts + gained, n: row.n + 1 } as ReportOut;
  });
}

// ------------------------------------------------------------- bitiş
/** Bitmiş (süresi + bildirim payı geçmiş) turnuvaları sonuçlandırır. */
export async function finalizeDue(now = Date.now(), limit = 20): Promise<string[]> {
  const q = await db()
    .collection('tournaments')
    .where('status', 'in', ['open', 'finalizing'])
    .where('end', '<=', Timestamp.fromMillis(now - GRACE_MS))
    .orderBy('end')
    .limit(limit)
    .get();
  const done: string[] = [];
  for (const s of q.docs) {
    if (await finalizeTournament(s.id, now)) done.push(s.id);
  }
  return done;
}

/**
 * Tek turnuvayı sonuçlandırır (idempotent): sıralama, Buchholz, ödüller,
 * sezon puanı. Ödül her oyuncuya bir kez verilir (trophies/{uid}/items/{tid}
 * varsa atlanır); yarıda kesilirse sonraki çalıştırma kaldığı yerden sürer.
 */
export async function finalizeTournament(tid: string, now = Date.now()): Promise<boolean> {
  const ref = tref(tid);
  const lease = await db().runTransaction(async (tx) => {
    const s = await tx.get(ref);
    if (!s.exists) return false;
    const st = String(s.get('status') ?? '');
    if (st === 'done') return false;
    if (ms(s.get('end')) + GRACE_MS > now) return false;
    if (st === 'finalizing' && ms(s.get('lease')) > now) return false;
    tx.update(ref, { status: 'finalizing', lease: Timestamp.fromMillis(now + 5 * 60_000) });
    return true;
  });
  if (!lease) return false;
  const ts = await ref.get();
  const t = tview(tid, ts);
  const season = String(ts.get('season') ?? seasonKey(t.end));
  const kind = t.kind;

  const es = await ref.collection('entries').limit(10_000).get();
  const pts = new Map<string, number>();
  for (const e of es.docs) pts.set(e.id, rowOf(e.id, e.data()).pts);
  const privs = es.empty ? [] : await db().getAll(...es.docs.map((e) => db().collection('tourneyPrivate').doc(`${tid}_${e.id}`)));
  const rows: Row[] = [];
  for (let i = 0; i < es.docs.length; i++) {
    const e = es.docs[i];
    const r = rowOf(e.id, e.data());
    r.bh = buchholz((privs[i]?.get('opp') as Record<string, number> | undefined) ?? {}, (u) => pts.get(u) ?? 0);
    // Askıdaki hesaplar sıralamaya girmez.
    if (r.n >= t.rules.minGames && r.pts > 0 && (await suspended(r.uid))) continue;
    rows.push(r);
  }
  const sorted = standings(rows);
  const list = awards(sorted, t.prizes, t.rules);
  const byUid = new Map(list.map((a) => [a.uid, a]));

  // Sıra ve Buchholz her kayda (sonuç ekranı için).
  let batch = db().batch();
  let k = 0;
  for (const r of sorted) {
    const a = byUid.get(r.uid);
    batch.update(ref.collection('entries').doc(r.uid), { bh: r.bh, rank: a ? a.rank : null });
    if (++k % 400 === 0) {
      await batch.commit();
      batch = db().batch();
    }
  }
  await batch.commit();

  const total = list.length;
  for (const a of list) {
    if (!a.prize) continue;
    const r = sorted.find((x) => x.uid === a.uid)!;
    await grant(a.uid, tid, t, kind, season, a.rank, total, r, a.prize);
  }

  const top = list.slice(0, 20).map((a) => {
    const r = sorted.find((x) => x.uid === a.uid)!;
    return { uid: r.uid, name: r.name, avatar: r.avatar, pts: r.pts, w: r.w, n: r.n, rank: a.rank, badge: a.prize?.badge ?? null };
  });
  await ref.update({ status: 'done', final: top, ranked: total, finalAt: FieldValue.serverTimestamp(), lease: FieldValue.delete() });
  return true;
}

/** Ödülü bir kez verir: rozet, unvan, kozmetik, sezon puanı. */
async function grant(uid: string, tid: string, t: TView, kind: Kind, season: string, rank: number, of: number, r: Row, p: Prize): Promise<void> {
  const troph = db().collection('trophies').doc(uid);
  const item = troph.collection('items').doc(tid);
  const boards = [`${season}_${t.gameId}`, `${season}_all`].map((b) => db().collection('seasons').doc(b).collection('standings').doc(uid));
  await db().runTransaction(async (tx) => {
    const s = await tx.get(item);
    if (s.exists) return;
    tx.create(item, {
      tid, gameId: t.gameId, kind, rank, of, pts: r.pts, badge: p.badge, title: p.title ?? null, cosmetic: p.cosmetic ?? null,
      season: p.season, seasonKey: season, at: FieldValue.serverTimestamp(),
    });
    const up: Record<string, unknown> = {
      uid,
      badges: { [p.badge]: FieldValue.increment(1) },
      season: { [season]: FieldValue.increment(p.season) },
      last: tid,
      at: FieldValue.serverTimestamp(),
    };
    if (p.title) up.titles = FieldValue.arrayUnion(p.title);
    if (p.cosmetic) up.cosmetics = FieldValue.arrayUnion(p.cosmetic);
    tx.set(troph, up, { merge: true });
    for (const b of boards) {
      tx.set(b, { uid, name: r.name, avatar: r.avatar, pts: FieldValue.increment(p.season), ts: FieldValue.serverTimestamp() }, { merge: true });
    }
  });
}

/** Hesap silinince: turnuva kayıtları, ödüller, sezon satırları. */
export async function forgetTournaments(uid: string): Promise<void> {
  const d = db();
  for (const x of (await d.collectionGroup('entries').where('uid', '==', uid).get()).docs) await x.ref.delete();
  for (const x of (await d.collectionGroup('standings').where('uid', '==', uid).get()).docs) await x.ref.delete();
  for (const x of (await d.collection('tourneyPrivate').where('uid', '==', uid).get()).docs) await x.ref.delete();
  await d.recursiveDelete(d.collection('trophies').doc(uid));
}
