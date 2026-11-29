// Skor tabloları (boards/) ve Günün Bulmacası (daily/) — yalnız sunucu yazar.
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { db, fail, flag, GAME_ID, int, limitsFor, nearDays, nearWeeks, rateLimit, seatInfo, str, suspended } from './common';

export interface ScoreIn { board: unknown; score: unknown }
export interface ScoreOut { accepted: boolean; flagged?: boolean; best: number }

const BOARD = /^(d|w)_([a-z0-9-]{1,64})_([0-9]{4}-[0-9]{2}-[0-9]{2}|[0-9]{4}-W[0-9]{2})$/;

/**
 * Bölüm skoru: d_{oyun}_{gün} ya da w_{oyun}_{hafta}. Lig tabloları (r_)
 * istemciden yazılamaz (maç sonucundan sunucu yazar).
 */
export async function submitScore(uid: string, data: ScoreIn, now = new Date()): Promise<ScoreOut> {
  const board = str(data.board, BOARD, 'board');
  const m = BOARD.exec(board)!;
  const [, kind, gameId, key] = m;
  if (kind === 'd' ? !nearDays(now).has(key) : !nearWeeks(now).has(key)) fail('failed-precondition', 'period');
  const lim = await limitsFor(gameId);
  const score = int(data.score, 1, lim.maxScore + 1, 'score');
  await rateLimit(uid, 'score', 30, 60_000);

  const ref = db().collection('boards').doc(board).collection('scores').doc(uid);
  const old = await ref.get();
  const prev = (old.get('score') as number | undefined) ?? 0;
  if (score <= prev) return { accepted: false, best: prev };

  // Aykırı değer: tablonun birincisinin outlierFactor katından büyük skor
  // yayımlanmaz, incelemeye düşer.
  if (lim.outlierFactor > 0) {
    const top = await db().collection('boards').doc(board).collection('scores').orderBy('score', 'desc').limit(1).get();
    const best = top.empty ? 0 : (top.docs[0].get('score') as number);
    if (top.docs[0]?.id !== uid && best >= 100 && score > best * lim.outlierFactor) {
      await flag(uid, 'score-outlier', { board, score, top: best });
      return { accepted: false, flagged: true, best: prev };
    }
  }
  if (await suspended(uid)) return { accepted: false, flagged: true, best: prev };
  const who = await seatInfo(uid);
  await ref.set({ score, name: who.name, avatar: who.avatar, ts: FieldValue.serverTimestamp() });
  return { accepted: true, best: score };
}

export interface DailyIn { board: unknown; ms: unknown; moves: unknown; score: unknown; m: unknown }

const DAILY = /^([a-z0-9-]{1,80})_([0-9]{4})-([0-9]{2})-([0-9]{2})$/;

/** Günün Bulmacası: günün ilk sonucu; sıralama anahtarı sunucuda hesaplanır. */
export async function submitDaily(uid: string, data: DailyIn, now = new Date()): Promise<{ accepted: boolean; flagged?: boolean }> {
  const board = str(data.board, DAILY, 'board');
  const [, game, y, mo, d] = DAILY.exec(board)!;
  const start = Date.UTC(Number(y), Number(mo) - 1, Number(d));
  if (now.getTime() < start - 3600_000 || now.getTime() >= start + 4 * 86400_000) fail('failed-precondition', 'period');
  const ms = int(data.ms, 1000, 86400001, 'ms');
  const moves = int(data.moves, 0, 100001, 'moves');
  const score = int(data.score, 0, 1_000_000_000, 'score');
  const mode = data.m === 's' ? 's' : data.m === 't' ? 't' : fail('invalid-argument', 'm');
  await rateLimit(uid, 'daily', 20, 60_000);

  if (!GAME_ID.test(game)) fail('invalid-argument', 'board');
  const lim = await limitsFor(game);
  const ref = db().collection('daily').doc(board).collection('results').doc(uid);
  if ((await ref.get()).exists) return { accepted: false };
  if (ms < lim.minDailyMs || score > lim.maxScore) {
    await flag(uid, 'daily-fast', { board, ms, moves, score });
    return { accepted: false, flagged: true };
  }
  if (await suspended(uid)) return { accepted: false, flagged: true };
  const who = await seatInfo(uid);
  const k = mode === 't' ? ms * 1000 + Math.min(moves, 999) : 1_000_000_000 - score;
  try {
    await ref.create({ ms, moves, score, m: mode, k, name: who.name, avatar: who.avatar < 100 ? who.avatar : 0, at: FieldValue.serverTimestamp() });
  } catch {
    return { accepted: false }; // eşzamanlı ikinci gönderim
  }
  await markDailyBoard(board);
  return { accepted: true };
}

/**
 * Günlük sıralama özeti: dünün (ve bugünün) tablolarının ilk 100'ü tek
 * belgeye (leaderboards/{board}) yazılır; askıya alınmış kullanıcılar
 * çıkarılır. İstemci tek okuma ile sıralamayı gösterir.
 */
export async function compactDaily(now = new Date(), limit = 100): Promise<number> {
  const days = [new Date(now.getTime() - 86400_000), now].map((t) => t.toISOString().slice(0, 10));
  let n = 0;
  for (const day of days) {
    const boards = await db().collection('daily').where('day', '==', day).select().get();
    for (const b of boards.docs) {
      const q = await b.ref.collection('results').orderBy('k').limit(limit * 2).get();
      const rows: Record<string, unknown>[] = [];
      for (const r of q.docs) {
        if (rows.length >= limit) break;
        if (await suspended(r.id)) continue;
        rows.push({ uid: r.id, name: r.get('name'), avatar: r.get('avatar'), ms: r.get('ms'), moves: r.get('moves'), score: r.get('score'), m: r.get('m') });
      }
      await db().collection('leaderboards').doc(b.id).set({ day, rows, at: FieldValue.serverTimestamp(), expireAt: Timestamp.fromMillis(now.getTime() + 30 * 86400_000) });
      n++;
    }
  }
  return n;
}

/** daily/{board} üst belgesini günüyle işaretler (compactDaily sorgusu için). */
export async function markDailyBoard(board: string): Promise<void> {
  const m = DAILY.exec(board);
  if (!m) return;
  await db().collection('daily').doc(board).set({ day: `${m[2]}-${m[3]}-${m[4]}` }, { merge: true });
}
