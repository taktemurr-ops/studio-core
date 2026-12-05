// Köylüler ve Gölgeler: gizli roller sunucuda.
//
// Roller sunucunun rastgeleliğiyle dağıtılır ve oyunun tamamı burada yürür:
// tam durum (roller, gece eylemleri, ebenin son koruduğu, falcının
// öğrendikleri) istemcilerin okuyamadığı matchSecrets/{maç} belgesindedir.
// Masaya yalnız herkesin bilmesi gereken özet yazılır: maçın moves akışına
// koltuk -1 ile 'G{json}' hamlesi (evre, gece, yaşayanlar, gündüz oyları,
// olaylar, ölenlerin rolü; oyun bitince bütün roller). Her oyuncu kendi
// rolünü ve rolünün bildiklerini (gölge: diğer gölgeler ve seçimleri; falcı:
// sorgu sonuçları; ebe: dün gece koruduğu) yalnız golgeAct yanıtında alır.
//
// Kurallar parti-motoru lib/src/kinds/golge_logic.dart ile birebir aynıdır
// (rol indeksleri GRole sırası). İşlev yoksa istemci eski cihaz içi moda döner.
import { randomInt } from 'node:crypto';

import { FieldValue, Timestamp, Transaction } from 'firebase-admin/firestore';

import { db, fail, rateLimit, str } from './common';

export const GOLGE_GAME = 'oyun-koylu-vampir';
export const DECK = 12;

/** GRole sırası. */
export const R = { koylu: 0, golge: 1, ebe: 2, falci: 3, avci: 4, deli: 5, muhtar: 6 } as const;

/** 0..n-1'in düzgün dağılımlı karışık sırası (Fisher–Yates, kriptografik). */
export function shuffledOrder(n = DECK, rnd: (max: number) => number = randomInt): number[] {
  const a = Array.from({ length: n }, (_, i) => i);
  for (let i = n - 1; i > 0; i--) {
    const j = rnd(i + 1);
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

/** [n] kişilik masanın rol dizisi (dağıtım öncesi). */
export function golgeRoles(n: number): number[] {
  const shadows = n <= 6 ? 1 : n <= 9 ? 2 : 3;
  const r: number[] = [];
  for (let i = 0; i < shadows; i++) r.push(R.golge);
  r.push(R.ebe);
  if (n >= 6) r.push(R.falci);
  if (n >= 7) r.push(R.avci);
  if (n >= 8) r.push(R.deli);
  if (n >= 10) r.push(R.muhtar);
  while (r.length < n) r.push(R.koylu);
  return r;
}

/** Dağıtım: [order] 0..11 karışık sıra. */
export function dealRoles(n: number, order: number[]): number[] {
  const base = golgeRoles(n);
  const seats = order.filter((x) => x < n);
  const r = new Array<number>(n).fill(R.koylu);
  for (let k = 0; k < n; k++) r[seats[k]] = base[k];
  return r;
}

export const team = (r: number): number => (r === R.golge ? 1 : r === R.deli ? 2 : 0);

export type Phase = 'night' | 'hunter' | 'day' | 'over';

/** Tam oyun durumu (yalnız sunucuda). */
export interface GState {
  roles: number[];
  alive: boolean[];
  phase: Phase;
  night: number;
  /** Gece eylemleri: [koltuk, hedef] (eklenme sırasıyla). */
  acts: [number, number][];
  /** Gündüz oyları: [koltuk, hedef] (-1 çekimser). */
  votes: [number, number][];
  lastHealed: number;
  /** Falcının öğrendikleri: [hedef, gölge mi]. */
  seen: [number, boolean][];
  hunter: number;
  after: 'day' | 'night';
  winner: number;
  /** Olaylar: [tür, koltuk, gece]. */
  log: [string, number, number][];
  /** Evrenin (ya da oyların) son değiştiği an (ms): botların gündüz beklemesi. */
  changedAt: number;
  botAt: number;
}

export function newState(roles: number[], now = 0): GState {
  return {
    roles,
    alive: roles.map(() => true),
    phase: 'night',
    night: 1,
    acts: [],
    votes: [],
    lastHealed: -1,
    seen: [],
    hunter: -1,
    after: 'day',
    winner: -1,
    log: [],
    changedAt: now,
    botAt: 0,
  };
}

const get = (l: [number, number][], s: number): number | undefined => l.find((e) => e[0] === s)?.[1];
const has = (l: [number, unknown][], s: number): boolean => l.some((e) => e[0] === s);

export const living = (g: GState): number[] => g.alive.flatMap((a, i) => (a ? [i] : []));
export const isAlive = (g: GState, s: number): boolean => s >= 0 && s < g.roles.length && g.alive[s];

export function nightTargets(g: GState, s: number): number[] {
  switch (g.roles[s]) {
    case R.golge:
      return living(g).filter((i) => g.roles[i] !== R.golge);
    case R.ebe:
      return living(g).filter((i) => i !== g.lastHealed);
    case R.falci:
      return living(g).filter((i) => i !== s && !has(g.seen, i));
    default:
      return [];
  }
}

export const nightActors = (g: GState): number[] =>
  living(g).filter((i) => (g.roles[i] === R.golge || g.roles[i] === R.ebe || g.roles[i] === R.falci) && nightTargets(g, i).length > 0);

export const needsNight = (g: GState, s: number): boolean => g.phase === 'night' && nightActors(g).includes(s) && !has(g.acts, s);
export const nightDone = (g: GState): boolean => g.phase === 'night' && nightActors(g).every((s) => has(g.acts, s));

/** Gölgelerin ortak kurbanı: en çok seçilen; eşitlikte en küçük koltuklu gölgenin seçimi. */
export function shadowTarget(g: GState): number {
  const tally = new Map<number, number>();
  let first = -1;
  for (const s of nightActors(g)) {
    if (g.roles[s] !== R.golge) continue;
    const t = get(g.acts, s);
    if (t === undefined) continue;
    if (first < 0) first = t;
    tally.set(t, (tally.get(t) ?? 0) + 1);
  }
  if (tally.size === 0) return -1;
  const best = Math.max(...tally.values());
  const top = [...tally.entries()].filter((e) => e[1] === best).map((e) => e[0]);
  return top.length === 1 ? top[0] : top.includes(first) ? first : top[0];
}

export function nightAct(g: GState, s: number, target: number, now = 0): boolean {
  if (!needsNight(g, s) || !nightTargets(g, s).includes(target)) return false;
  g.acts.push([s, target]);
  if (g.roles[s] === R.falci) g.seen.push([target, g.roles[target] === R.golge]);
  if (nightDone(g)) resolveNight(g, now);
  return true;
}

function resolveNight(g: GState, now: number): void {
  const victim = shadowTarget(g);
  let healed = -1;
  for (const s of nightActors(g)) {
    if (g.roles[s] === R.ebe) healed = get(g.acts, s) ?? -1;
  }
  g.lastHealed = healed;
  g.acts = [];
  g.changedAt = now;
  if (victim >= 0 && victim === healed) {
    g.log.push(['saved', victim, g.night]);
    g.log.push(['dawn', -1, g.night]);
  } else {
    g.log.push(['dawn', victim, g.night]);
    if (victim >= 0) g.alive[victim] = false;
  }
  if (checkWin(g)) return;
  if (victim >= 0 && victim !== healed && g.roles[victim] === R.avci) {
    g.hunter = victim;
    g.after = 'day';
    g.phase = 'hunter';
    return;
  }
  g.phase = 'day';
  g.votes = [];
}

export const needsVote = (g: GState, s: number): boolean => g.phase === 'day' && isAlive(g, s) && !has(g.votes, s);
export const voteDone = (g: GState): boolean => g.phase === 'day' && living(g).every((s) => has(g.votes, s));

export function vote(g: GState, s: number, target: number, now = 0): boolean {
  if (!needsVote(g, s)) return false;
  if (target !== -1 && (!isAlive(g, target) || target === s)) return false;
  g.votes.push([s, target]);
  g.changedAt = now;
  if (voteDone(g)) exile(g, voteLeader(g), now);
  return true;
}

/** Oy sayımı (muhtarın oyu iki). */
export function tally(g: GState): Map<number, number> {
  const t = new Map<number, number>();
  for (const [s, v] of g.votes) {
    if (v < 0) continue;
    t.set(v, (t.get(v) ?? 0) + (g.roles[s] === R.muhtar ? 2 : 1));
  }
  return t;
}

export function voteLeader(g: GState): number {
  const t = tally(g);
  if (t.size === 0) return -1;
  const best = Math.max(...t.values());
  const top = [...t.entries()].filter((e) => e[1] === best).map((e) => e[0]);
  if (top.length !== 1) return -1;
  let abstain = 0;
  for (const [s, v] of g.votes) if (v < 0) abstain += g.roles[s] === R.muhtar ? 2 : 1;
  return best > abstain ? top[0] : -1;
}

function exile(g: GState, out: number, now: number): void {
  g.votes = [];
  g.changedAt = now;
  g.log.push(['out', out, g.night]);
  if (out >= 0) {
    g.alive[out] = false;
    if (g.roles[out] === R.deli) {
      win(g, 2);
      return;
    }
  }
  if (checkWin(g)) return;
  if (out >= 0 && g.roles[out] === R.avci) {
    g.hunter = out;
    g.after = 'night';
    g.phase = 'hunter';
    return;
  }
  nextNight(g);
}

function nextNight(g: GState): void {
  g.night++;
  g.phase = 'night';
  g.acts = [];
}

export const hunterTargets = (g: GState): number[] => living(g).filter((i) => i !== g.hunter);

export function shoot(g: GState, s: number, target: number, now = 0): boolean {
  if (g.phase !== 'hunter' || s !== g.hunter || !hunterTargets(g).includes(target)) return false;
  g.alive[target] = false;
  g.log.push(['shot', target, g.night]);
  g.hunter = -1;
  g.changedAt = now;
  if (checkWin(g)) return true;
  if (g.after === 'day') {
    g.phase = 'day';
    g.votes = [];
  } else {
    nextNight(g);
  }
  return true;
}

function checkWin(g: GState): boolean {
  let sh = 0;
  let other = 0;
  for (const i of living(g)) {
    if (g.roles[i] === R.golge) sh++;
    else other++;
  }
  if (sh === 0) return win(g, 0);
  if (sh >= other) return win(g, 1);
  return false;
}

function win(g: GState, t: number): boolean {
  g.winner = t;
  g.phase = 'over';
  g.log.push(['win', t, g.night]);
  return true;
}

export const owes = (g: GState, s: number): boolean => needsNight(g, s) || needsVote(g, s) || (g.phase === 'hunter' && s === g.hunter);

/** Bot hamlesi (yalnız açık bilgi ve kendi rolünün bildikleriyle); parti-motoru botMove ile aynı. */
export function botMove(g: GState, s: number, rnd: (max: number) => number = randomInt): [string, number] | null {
  if (!owes(g, s)) return null;
  const pick = (l: number[]): number => l[rnd(l.length)];
  switch (g.phase) {
    case 'night': {
      const ts = nightTargets(g, s);
      if (ts.length === 0) return null;
      if (g.roles[s] === R.golge) {
        for (const o of nightActors(g)) {
          const x = get(g.acts, o);
          if (o !== s && g.roles[o] === R.golge && x !== undefined && ts.includes(x)) return ['n', x];
        }
      }
      if (g.roles[s] === R.ebe && rnd(3) === 0 && ts.includes(s)) return ['n', s];
      return ['n', pick(ts)];
    }
    case 'day': {
      const others = living(g).filter((i) => i !== s);
      if (g.roles[s] === R.golge) {
        const ok = others.filter((i) => g.roles[i] !== R.golge);
        return ['v', ok.length === 0 ? -1 : pick(ok)];
      }
      if (g.roles[s] === R.falci) {
        for (const i of others) if (g.seen.some((e) => e[0] === i && e[1])) return ['v', i];
      }
      const lead = voteLeader(g);
      if (lead >= 0 && lead !== s && rnd(3) > 0) return ['v', lead];
      if (rnd(4) === 0) return ['v', -1];
      return ['v', pick(others)];
    }
    case 'hunter': {
      const ts = hunterTargets(g);
      return ts.length === 0 ? null : ['h', pick(ts)];
    }
    default:
      return null;
  }
}

export function apply(g: GState, s: number, op: string, t: number, now = 0): boolean {
  switch (op) {
    case 'n':
      return nightAct(g, s, t, now);
    case 'v':
      return vote(g, s, t, now);
    case 'h':
      return shoot(g, s, t, now);
    default:
      return false;
  }
}

/** Gündüz botlar insanların konuşabilmesi için bekler; sonra her istekte bir oy. */
export const DAY_WAIT_MS = 4000;
export const BOT_GAP_MS = 1200;

/**
 * Bot koltuklarının (ve [auto] içindeki kopmuş koltukların) borçlu oldukları
 * hamleleri oynar. Gece ve avcı atışı hemen; gündüz yalnız [tick] isteğinde,
 * bekleme süresinden sonra ve istek başına tek oy. Durum değiştiyse true.
 */
export function playBots(g: GState, auto: (s: number) => boolean, tick: boolean, now: number, rnd: (max: number) => number = randomInt): boolean {
  let changed = false;
  for (let guard = 0; guard < 200; guard++) {
    let moved = false;
    if (g.phase === 'night' || g.phase === 'hunter') {
      for (let s = 0; s < g.roles.length && !moved; s++) {
        if (!auto(s) || !owes(g, s)) continue;
        const mv = botMove(g, s, rnd);
        if (mv && apply(g, s, mv[0], mv[1], now)) moved = true;
      }
    } else if (g.phase === 'day' && tick && now - g.changedAt >= DAY_WAIT_MS && now - g.botAt >= BOT_GAP_MS) {
      for (let s = 0; s < g.roles.length && !moved; s++) {
        if (!auto(s) || !owes(g, s)) continue;
        const mv = botMove(g, s, rnd);
        if (mv && apply(g, s, mv[0], mv[1], now)) {
          moved = true;
          g.botAt = now;
        }
      }
      if (moved) changed = true;
      break; // gündüz istek başına tek oy
    }
    if (!moved) break;
    changed = true;
  }
  return changed;
}

/** Masaya yazılan herkese açık özet. */
export function publicView(g: GState): Record<string, unknown> {
  const rv: Record<string, number> = {};
  g.roles.forEach((r, i) => {
    if (g.phase === 'over' || !g.alive[i]) rv[String(i)] = r;
  });
  return {
    ph: g.phase,
    nt: g.night,
    al: g.alive.map((a) => (a ? 1 : 0)),
    vt: g.phase === 'day' ? g.votes : [],
    hu: g.hunter,
    w: g.winner,
    ev: g.log,
    rv,
  };
}

/** Yalnız [s] koltuğunun görmesi gereken bilgi. */
export function privateView(g: GState, s: number): Record<string, unknown> {
  const role = g.roles[s];
  const out: Record<string, unknown> = {
    seat: s,
    role,
    night: g.night,
    ph: g.phase,
    acted: g.phase === 'night' && has(g.acts, s),
  };
  if (role === R.golge) {
    const mates = g.roles.flatMap((r, i) => (r === R.golge && i !== s ? [i] : []));
    out.mates = mates;
    out.picks = g.phase === 'night' ? g.acts.filter(([a]) => mates.includes(a)) : [];
  }
  if (role === R.falci) out.seen = g.seen;
  if (role === R.ebe) out.lastHealed = g.lastHealed;
  return out;
}

// ------------------------------------------------------------------ işlev

const OPS = new Set(['join', 'state', 'tick', 'n', 'v', 'h']);

type Seat = { uid: string };

/** Koltuk kopmuş mu: kalp atışı yok, 0 (masadan kalktı) ya da 40 sn'den eski. */
export function droppedSeat(seat: Seat, beats: Record<string, unknown> | undefined, now: number): boolean {
  if (!seat.uid) return false;
  const b = beats?.[seat.uid];
  const ms = b instanceof Timestamp ? b.toMillis() : typeof b === 'number' ? b : null;
  return ms === null || ms === 0 || now - ms > 40_000;
}

async function lastMoveN(tx: Transaction, matchId: string): Promise<number> {
  const q = await tx.get(db().collection('matches').doc(matchId).collection('moves').orderBy('n', 'desc').limit(1));
  return q.empty ? -1 : Number(q.docs[0].get('n'));
}

/**
 * golgeAct: op 'join' (masayı sunucuda kurar ya da sürdürür), 'state'
 * (özel bilgiyi yeniler), 'n'/'v'/'h' (gece eylemi, gündüz oyu, avcı atışı;
 * yalnız kendi koltuğu), 'tick' (bot ve kopmuş koltukların sırası; masadaki
 * herkes isteyebilir). Yanıt: { me: özel bilgi, ok?: hamle kabul edildi mi }.
 */
export async function golgeAct(
  uid: string,
  data: { matchId: unknown; op: unknown; target?: unknown; seat?: unknown },
  now: () => number = () => Date.now(),
): Promise<Record<string, unknown>> {
  const matchId = str(data.matchId, /^[A-Za-z0-9]{1,64}$/, 'matchId');
  const op = str(data.op, /^[a-z]{1,5}$/, 'op');
  if (!OPS.has(op)) fail('invalid-argument', 'op');
  let target = 0;
  if (op === 'n' || op === 'v' || op === 'h') {
    const t = data.target;
    if (typeof t !== 'number' || !Number.isInteger(t) || t < -1 || t >= DECK) fail('invalid-argument', 'target');
    target = t;
  }
  const light = op === 'tick' || op === 'state';
  await rateLimit(uid, light ? 'golgeTick' : 'golgeAct', light ? 2400 : 600, 3600_000);
  const mref = db().collection('matches').doc(matchId);
  const sref = db().collection('matchSecrets').doc(matchId);
  return db().runTransaction(async (tx) => {
    const m = await tx.get(mref);
    if (!m.exists) fail('not-found', 'match');
    if (m.get('gameId') !== GOLGE_GAME) fail('failed-precondition', 'game');
    const seats = (m.get('seats') as Seat[] | undefined) ?? [];
    if (seats.length < 5 || seats.length > DECK) fail('failed-precondition', 'size');
    const me = seats.findIndex((s) => s.uid === uid);
    if (me < 0) fail('permission-denied', 'member');
    // İstemcinin sandığı koltuk (isteğe bağlı): uyuşmazsa eski masa görüntüsü.
    if (data.seat !== undefined && data.seat !== me) fail('failed-precondition', 'seat');
    const playing = m.get('status') === 'playing';
    const sec = await tx.get(sref);
    const raw = sec.get('st') as string | undefined;
    const t = now();
    let g: GState;
    let changed = false;
    if (raw) {
      g = JSON.parse(raw) as GState;
    } else {
      if (!playing) fail('failed-precondition', 'status');
      g = newState(dealRoles(seats.length, shuffledOrder()), t);
      changed = true;
    }
    let ok: boolean | undefined;
    if (op === 'n' || op === 'v' || op === 'h') {
      if (!playing) fail('failed-precondition', 'status');
      ok = apply(g, me, op, target, t);
      changed = changed || ok;
    }
    if (playing && g.phase !== 'over') {
      const beats = m.get('beats') as Record<string, unknown> | undefined;
      const auto = (s: number): boolean => seats[s].uid === '' || (op === 'tick' && s !== me && droppedSeat(seats[s], beats, t));
      if (playBots(g, auto, op === 'tick', t)) changed = true;
    }
    if (changed) {
      const n = (await lastMoveN(tx, matchId)) + 1;
      tx.create(mref.collection('moves').doc(String(n).padStart(6, '0')), {
        n,
        seat: -1,
        move: 'G' + JSON.stringify(publicView(g)),
        by: 'server',
        ts: FieldValue.serverTimestamp(),
        expireAt: Timestamp.fromMillis(t + 2 * 86400_000),
      });
      tx.set(sref, {
        st: JSON.stringify(g),
        gameId: GOLGE_GAME,
        at: FieldValue.serverTimestamp(),
        expireAt: Timestamp.fromMillis(t + 3 * 86400_000),
      });
    }
    const out: Record<string, unknown> = { me: privateView(g, me) };
    if (ok !== undefined) out.ok = ok;
    return out;
  });
}

/**
 * Eski istemcilerin işlevi (bütün dağıtım sırasını döndürüyordu; sıra
 * istemcide olunca masadaki herkes bütün rolleri bilir). Artık reddedilir:
 * eski istemci tohumlu cihaz içi dağıtıma döner, yeni istemci golgeAct kullanır.
 */
export async function golgeDeal(_uid: string, data: { matchId: unknown }): Promise<never> {
  str(data.matchId, /^[A-Za-z0-9]{1,64}$/, 'matchId');
  fail('failed-precondition', 'private');
}
