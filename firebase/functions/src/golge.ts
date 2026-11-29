// Köylüler ve Gölgeler: rol dağıtımı sunucuda. Dağıtım sırası (0..11'in
// karışık dizilişi) maçın ilk isteğinde sunucunun rastgeleliğiyle bir kez
// üretilir ve istemcilerin okuyamadığı matchSecrets/{maç} belgesinde tutulur;
// sonraki her istek aynı sırayı alır. Böylece masayı kuran cihaz tohumu
// seçerek kendine rol ayarlayamaz ve roller masa dolmadan bilinemez.
// İstemci işlev yoksa eski tohumlu dağıtıma döner (parti-motoru golge.dart).
import { randomInt } from 'node:crypto';

import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { db, fail, rateLimit, str } from './common';

export const GOLGE_GAME = 'oyun-koylu-vampir';
export const DECK = 12;

/** 0..n-1'in düzgün dağılımlı karışık sırası (Fisher–Yates, kriptografik). */
export function shuffledOrder(n = DECK, rnd: (max: number) => number = randomInt): number[] {
  const a = Array.from({ length: n }, (_, i) => i);
  for (let i = n - 1; i > 0; i--) {
    const j = rnd(i + 1);
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

export async function golgeDeal(uid: string, data: { matchId: unknown }): Promise<{ order: number[] }> {
  const matchId = str(data.matchId, /^[A-Za-z0-9]{1,64}$/, 'matchId');
  await rateLimit(uid, 'golgeDeal', 120, 3600_000);
  const mref = db().collection('matches').doc(matchId);
  const sref = db().collection('matchSecrets').doc(matchId);
  return db().runTransaction(async (tx) => {
    const m = await tx.get(mref);
    if (!m.exists) fail('not-found', 'match');
    if (m.get('gameId') !== GOLGE_GAME) fail('failed-precondition', 'game');
    const seats = (m.get('seats') as { uid: string }[] | undefined) ?? [];
    if (seats.length < 5 || seats.length > DECK) fail('failed-precondition', 'size');
    if (!seats.some((s) => s.uid === uid)) fail('permission-denied', 'member');
    const s = await tx.get(sref);
    const old = s.get('order') as number[] | undefined;
    if (s.exists && Array.isArray(old) && old.length === DECK) return { order: old };
    const order = shuffledOrder();
    tx.set(sref, {
      order,
      gameId: GOLGE_GAME,
      at: FieldValue.serverTimestamp(),
      expireAt: Timestamp.fromMillis(Date.now() + 3 * 86400_000),
    });
    return { order };
  });
}
