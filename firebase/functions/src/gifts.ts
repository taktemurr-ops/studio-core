// Hediye ekonomisi: masadaki bir oyuncuya hediye. Sayaç (users/{uid}.gifts)
// ve masa olayı yalnızca sunucuda yazılır; günlük sınırlar burada.
import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { db, fail, int, rateLimit, str } from './common';

/** İstemcideki giftCatalog (lib/online/online.dart) ile aynı kimlikler. */
export const GIFTS: Record<string, number> = { coffee: 0, tea: 0, applause: 0, rose: 5, cake: 10, trophy: 20, crown: 50 };
export const GIFTS_PER_DAY = 40;
export const GIFTS_PER_FRIEND_PER_DAY = 10;

export async function sendGift(uid: string, data: { matchId: unknown; toSeat: unknown; gift: unknown }): Promise<{ ok: true }> {
  const matchId = str(data.matchId, /^[A-Za-z0-9]{1,64}$/, 'matchId');
  const gift = str(data.gift, /^[a-z]{1,16}$/, 'gift');
  if (!(gift in GIFTS)) fail('invalid-argument', 'gift');
  const mref = db().collection('matches').doc(matchId);
  const m = await mref.get();
  if (!m.exists) fail('not-found', 'match');
  const seats = (m.get('seats') as { uid: string }[] | undefined) ?? [];
  const toSeat = int(data.toSeat, 0, seats.length, 'toSeat');
  const from = seats.findIndex((s) => s.uid === uid);
  const to = seats[toSeat].uid;
  if (from < 0) fail('permission-denied', 'member');
  if (to === '' || to === uid) fail('invalid-argument', 'toSeat');
  const blocked = ((await db().collection('users').doc(to).get()).get('blocked') as string[] | undefined) ?? [];
  if (blocked.includes(uid)) return { ok: true }; // engelleyene sessizce iletilmez
  await rateLimit(uid, 'gift', GIFTS_PER_DAY, 86400_000);
  await rateLimit(uid, `gift_${to}`, GIFTS_PER_FRIEND_PER_DAY, 86400_000);
  const b = db().batch();
  b.set(db().collection('users').doc(to), { gifts: { [gift]: FieldValue.increment(1) } }, { merge: true });
  b.create(mref.collection('events').doc(), {
    seat: from, kind: 'g', value: gift, to: toSeat, by: uid, ts: FieldValue.serverTimestamp(),
    expireAt: Timestamp.fromMillis(Date.now() + 2 * 86400_000 - 60_000),
  });
  await b.commit();
  return { ok: true };
}

/**
 * Telefon değişimi: eski hesabın (transfers/{code}.by) lig puanları ve
 * hediyeleri sunucudaki profilinden okunur ve yeni hesaba en büyüğü alınarak
 * taşınır (istemcinin yazdığı anlık kopyaya güvenilmez).
 */
export async function claimTransferStats(uid: string, data: { code: unknown }): Promise<{ ok: boolean }> {
  const code = str(data.code, /^[A-Z0-9]{12}$/, 'code');
  await rateLimit(uid, 'transfer', 10, 3600_000);
  const t = await db().collection('transfers').doc(code).get();
  const by = t.get('by') as string | undefined;
  if (!t.exists || !by || by === uid) return { ok: false };
  const old = await db().collection('users').doc(by).get();
  if (!old.exists) return { ok: false };
  const meRef = db().collection('users').doc(uid);
  await db().runTransaction(async (tx) => {
    const me = await tx.get(meRef);
    const rating: Record<string, number> = { ...((me.get('rating') as Record<string, number>) ?? {}) };
    for (const [k, v] of Object.entries((old.get('rating') as Record<string, number>) ?? {})) {
      if (typeof v === 'number') rating[k] = Math.max(rating[k] ?? 0, v);
    }
    const gifts: Record<string, number> = { ...((me.get('gifts') as Record<string, number>) ?? {}) };
    for (const [k, v] of Object.entries((old.get('gifts') as Record<string, number>) ?? {})) {
      if (k in GIFTS && typeof v === 'number') gifts[k] = Math.max(gifts[k] ?? 0, v);
    }
    tx.set(meRef, { rating, gifts }, { merge: true });
  });
  return { ok: true };
}
