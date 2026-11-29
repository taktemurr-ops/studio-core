// Maç sonucu ve lig puanı: istemci yalnızca "maç bitti" der; kazanan hamle
// günlüğünden (kural kopyası olan oyunlarda) ya da maç belgesinin
// değişmezlerinden çıkarılır, Elo sunucuda hesaplanır ve users/{uid}.rating
// ile r_{oyun} tablosuna yalnızca sunucu yazar.
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { db, fail, flag, int, rateLimit, str } from './common';
import { LoggedMove, replay, rulesFor } from './replay/rules';

export function eloUpdate(me: number, opp: number, score: number, k = 24): number {
  const expected = 1 / (1 + Math.pow(10, (opp - me) / 400));
  return Math.round(me + k * (score - expected));
}

interface Seat { uid: string; name?: string }

export interface ResultIn { matchId: unknown; outcome?: unknown }
export interface ResultOut {
  status: 'rated' | 'pending' | 'unrated' | 'invalid' | 'done';
  rating?: number;
  winner?: number;
}

/** Bir koltuğa izin verilen sonuçlar (1 kazandı, 0.5 berabere, 0 kaybetti). */
export function allowedOutcomes(winner: number, seat: number, size: number): Set<number> {
  const out = new Set<number>([0]);
  if (winner === -1) out.add(0.5);
  // Eşli oyunlar (4 koltuk, karşılıklı ortaklar): ortağın kazanması da kazanmadır.
  if (winner === seat || (size === 4 && winner >= 0 && winner % 2 === seat % 2)) out.add(1);
  return out;
}

const beatMs = (b: unknown): number | null => (b instanceof Timestamp ? b.toMillis() : null);

export async function reportMatchResult(uid: string, data: ResultIn): Promise<ResultOut> {
  const matchId = str(data.matchId, /^[A-Za-z0-9]{1,64}$/, 'matchId');
  const claim = data.outcome === undefined ? undefined : int(Math.round(Number(data.outcome) * 2), 0, 3, 'outcome') / 2;
  const mref = db().collection('matches').doc(matchId);
  const m = await mref.get();
  if (!m.exists) fail('not-found', 'match');
  const uids = (m.get('uids') as string[] | undefined) ?? [];
  if (!uids.includes(uid)) fail('permission-denied', 'member');
  const seats = (m.get('seats') as Seat[] | undefined) ?? [];
  const seat = seats.findIndex((s) => s.uid === uid);
  const gameId = String(m.get('gameId') ?? '');
  const status = String(m.get('status') ?? '');
  const beats = (m.get('beats') as Record<string, unknown> | undefined) ?? {};
  const forfeited = beatMs(beats[uid]) === 0;
  if (seat < 0 || !/^[a-z0-9-]{1,64}$/.test(gameId)) fail('failed-precondition', 'match');
  if (status !== 'done' && !(forfeited && status === 'playing')) return { status: 'pending' };

  const rref = db().collection('results').doc(matchId);
  const prev = await rref.get();
  if (prev.get(`rated.${uid}`) !== undefined) {
    const r = (await db().collection('users').doc(uid).get()).get(`rating.${gameId}`) as number | undefined;
    return { status: 'done', rating: r, winner: prev.get('winner') as number | undefined };
  }
  const humans = seats.filter((s, i) => i !== seat && s.uid !== '');
  if (humans.length === 0) {
    // Yalnız botlara karşı oynanan masa lig puanını etkilemez (puan çiftliği olmasın).
    await rref.set({ rated: { [uid]: 'bots' } }, { merge: true });
    return { status: 'unrated' };
  }
  await rateLimit(uid, `rated_${gameId}`, 60, 86400_000);

  // ---- kazanan
  let winner = prev.exists && typeof prev.get('winner') === 'number' ? (prev.get('winner') as number) : undefined;
  const claimed = m.get('winner');
  if (winner === undefined) {
    const rules = rulesFor(gameId);
    const mq = await mref.collection('moves').orderBy('n').limit(5000).get();
    const log: LoggedMove[] = mq.docs.map((d) => ({ n: d.get('n') as number, seat: d.get('seat') as number, move: String(d.get('move') ?? '') }));
    if (rules) {
      const r = replay(rules, log);
      if (!r.ok) {
        const by = mq.docs[r.at]?.get('by') as string | undefined;
        await flag(by ?? uid, 'match-replay', { matchId, gameId, reason: r.reason, at: r.at });
        await rref.set({ invalid: r.reason, rated: { [uid]: 'invalid' } }, { merge: true });
        return { status: 'invalid' };
      }
      if (r.over) {
        winner = r.winner;
        if (typeof claimed === 'number' && claimed !== winner) {
          await flag(uid, 'match-winner', { matchId, gameId, claimed, replay: winner });
        }
      } else if (status === 'done') {
        // Oyun tahtada bitmeden kapandı: yalnızca bırakan rakip varsa kalanın zaferi.
        const left = seats.map((s, i) => (s.uid !== '' && beatMs(beats[s.uid]) === 0 ? i : -1)).filter((i) => i >= 0);
        winner = typeof claimed === 'number' && left.length > 0 && !left.includes(claimed) ? claimed : undefined;
      }
    } else if (status === 'done') {
      // Kural kopyası olmayan oyun: değişmezler.
      if (typeof claimed === 'number' && Number.isInteger(claimed) && claimed >= -1 && claimed < seats.length && log.length >= 1) {
        for (let i = 0; i < log.length; i++) {
          if (log[i].n !== i || !(log[i].seat >= 0 && log[i].seat < seats.length)) {
            await flag(uid, 'match-log', { matchId, gameId, at: i });
            return { status: 'invalid' };
          }
        }
        winner = claimed;
      }
    }
    if (winner !== undefined) await rref.set({ winner, gameId }, { merge: true });
  }

  // ---- bu koltuğun sonucu
  let score: number;
  if (forfeited) {
    score = 0;
  } else {
    if (winner === undefined) {
      await rref.set({ rated: { [uid]: 'invalid' } }, { merge: true });
      return { status: 'invalid' };
    }
    const ok = allowedOutcomes(winner, seat, seats.length);
    const rulesKnown = rulesFor(gameId) !== null;
    score = rulesKnown ? (winner === -1 ? 0.5 : winner === seat ? 1 : 0) : claim ?? (winner === -1 ? 0.5 : winner === seat ? 1 : 0);
    if (!ok.has(score)) {
      await flag(uid, 'match-claim', { matchId, gameId, claim: score, winner });
      score = winner === -1 ? 0.5 : 0;
    }
  }

  // ---- Elo: rakiplerin ortalamasına karşı (botlar 1000)
  const opp: number[] = [];
  for (let i = 0; i < seats.length; i++) {
    if (i === seat) continue;
    if (seats[i].uid === '') {
      opp.push(1000);
      continue;
    }
    const p = await db().collection('users').doc(seats[i].uid).get();
    opp.push((p.get(`rating.${gameId}`) as number | undefined) ?? 1000);
  }
  const avg = Math.floor(opp.reduce((a, b) => a + b, 0) / opp.length);

  const uref = db().collection('users').doc(uid);
  const rating = await db().runTransaction(async (t) => {
    const r = await t.get(rref);
    if (r.get(`rated.${uid}`) !== undefined) return null;
    const u = await t.get(uref);
    const mine = (u.get(`rating.${gameId}`) as number | undefined) ?? 1000;
    const next = Math.max(0, Math.min(99_999, eloUpdate(mine, avg, score)));
    t.set(uref, { rating: { [gameId]: next } }, { merge: true });
    t.set(rref, { rated: { [uid]: score }, at: FieldValue.serverTimestamp(), expireAt: Timestamp.fromMillis(Date.now() + 30 * 86400_000) }, { merge: true });
    t.set(db().collection('boards').doc(`r_${gameId}`).collection('scores').doc(uid), {
      score: next, name: String(u.get('name') ?? '').slice(0, 16), avatar: (u.get('avatar') as number | undefined) ?? 0, ts: FieldValue.serverTimestamp(),
    });
    return next;
  });
  if (rating === null) return { status: 'done', winner };
  return { status: 'rated', rating, winner };
}
