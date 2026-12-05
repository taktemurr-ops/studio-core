// Ortak yardımcılar: hata, girdi denetimi, hız sınırı, şüpheli kayıt, ayarlar.
import { getFirestore, FieldPath, FieldValue, Firestore, Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';

export const db = (): Firestore => getFirestore();

export function fail(code: 'invalid-argument' | 'permission-denied' | 'not-found' | 'failed-precondition' | 'resource-exhausted' | 'unauthenticated', msg: string): never {
  throw new HttpsError(code, msg);
}

export function int(v: unknown, lo: number, hi: number, name: string): number {
  if (typeof v !== 'number' || !Number.isInteger(v) || v < lo || v >= hi) fail('invalid-argument', name);
  return v;
}

export function str(v: unknown, re: RegExp, name: string): string {
  if (typeof v !== 'string' || !re.test(v)) fail('invalid-argument', name);
  return v;
}

export const GAME_ID = /^[a-z0-9-]{1,64}$/;

// ------------------------------------------------------------------ tarih
export function dayKey(t: Date): string {
  return t.toISOString().slice(0, 10);
}

/** ISO-8601 hafta anahtarı (istemcideki DateKeys.week ile aynı biçim: 2026-W47). */
export function weekKey(t: Date): string {
  const d = new Date(Date.UTC(t.getUTCFullYear(), t.getUTCMonth(), t.getUTCDate()));
  const wd = d.getUTCDay() || 7;
  d.setUTCDate(d.getUTCDate() + 4 - wd);
  const y = d.getUTCFullYear();
  const jan1 = new Date(Date.UTC(y, 0, 1));
  const wk = Math.ceil(((d.getTime() - jan1.getTime()) / 86400000 + 1) / 7);
  return `${y}-W${String(wk).padStart(2, '0')}`;
}

/** Yerel saatle üretilmiş gün anahtarları: UTC gününün bir önce/sonrası da kabul. */
export function nearDays(now: Date): Set<string> {
  return new Set([-1, 0, 1].map((k) => dayKey(new Date(now.getTime() + k * 86400000))));
}
export function nearWeeks(now: Date): Set<string> {
  return new Set([-1, 0, 1].map((k) => weekKey(new Date(now.getTime() + k * 86400000))));
}

// ------------------------------------------------------------ hız sınırı
/**
 * Sabit pencereli sayaç: limits/{uid}_{key} belgesinde pencere başlangıcı ve
 * sayı. Sınır aşılırsa resource-exhausted. İstemci bu koleksiyonu okuyamaz.
 */
export async function rateLimit(uid: string, key: string, max: number, windowMs: number, now = Date.now()): Promise<void> {
  const ref = db().collection('limits').doc(`${uid}_${key}`);
  const ok = await db().runTransaction(async (t) => {
    const s = await t.get(ref);
    const start = (s.get('start') as number | undefined) ?? 0;
    const n = (s.get('n') as number | undefined) ?? 0;
    const fresh = now - start >= windowMs;
    if (!fresh && n >= max) return false;
    t.set(ref, {
      start: fresh ? now : start,
      n: fresh ? 1 : n + 1,
      expireAt: Timestamp.fromMillis(now + windowMs + 86400000),
    });
    return true;
  });
  if (!ok) fail('resource-exhausted', 'rate');
}

// ---------------------------------------------------------- şüpheli kayıt
export const SUSPEND_AFTER = 3;

/**
 * Şüpheli gönderimi flags/ koleksiyonuna yazar (Firebase konsolundan
 * incelenir) ve kullanıcının mod/{uid} sayacını artırır. Sayaç
 * SUSPEND_AFTER'a ulaşınca kullanıcının sıralama gönderimleri sessizce
 * yayımlanmaz (konsolda mod/{uid}.cleared = true ile geri açılır).
 */
export async function flag(uid: string, kind: string, detail: Record<string, unknown>): Promise<void> {
  const d = db();
  await d.collection('flags').add({ uid, kind, ...detail, at: FieldValue.serverTimestamp(), expireAt: Timestamp.fromMillis(Date.now() + 30 * 86400_000) });
  await d.collection('mod').doc(uid).set({ flags: FieldValue.increment(1), last: FieldValue.serverTimestamp() }, { merge: true });
}

export async function suspended(uid: string): Promise<boolean> {
  const s = await db().collection('mod').doc(uid).get();
  if (!s.exists || s.get('cleared') === true) return false;
  return ((s.get('flags') as number | undefined) ?? 0) >= SUSPEND_AFTER;
}

// ---------------------------------------------------------------- ayarlar
export interface GameLimits {
  /** Bölüm skoru üst sınırı (üstü reddedilir). */
  maxScore: number;
  /** Günün Bulmacası için insanca en kısa süre (altı şüpheli). */
  minDailyMs: number;
  /** Tablodaki birincinin kaç katı şüpheli sayılır (0: kapalı). */
  outlierFactor: number;
}
export const DEFAULT_LIMITS: GameLimits = { maxScore: 100_000_000, minDailyMs: 3000, outlierFactor: 10 };

let cache: { at: number; v: Record<string, Partial<GameLimits>> } | null = null;

/** config/limits belgesi: { default: {...}, games: { "oyun-x": {...} } } (isteğe bağlı). */
export async function limitsFor(gameId: string): Promise<GameLimits> {
  if (!cache || Date.now() - cache.at > 300_000) {
    const s = await db().collection('config').doc('limits').get();
    const g = (s.get('games') as Record<string, Partial<GameLimits>> | undefined) ?? {};
    cache = { at: Date.now(), v: { ...g, '*': (s.get('default') as Partial<GameLimits> | undefined) ?? {} } };
  }
  // Dil ekli günlük tablo (oyun-sudoku-tr) ayarı yoksa temel oyunun ayarı.
  const own = cache.v[gameId] ?? cache.v[gameId.replace(/-[a-z]{2,3}$/, '')] ?? {};
  return { ...DEFAULT_LIMITS, ...cache.v['*'], ...own };
}

export function resetLimitsCache(): void {
  cache = null;
}

/** Profil adı/avatarı (sıralama satırı için; istemci gönderemez). */
export async function seatInfo(uid: string): Promise<{ name: string; avatar: number }> {
  const p = await db().collection('users').doc(uid).get();
  const name = String(p.get('name') ?? '').slice(0, 16);
  const a = p.get('avatar');
  return { name, avatar: typeof a === 'number' && a >= 0 && a < 1000 ? a : 0 };
}

/**
 * Hesap silinince sunucudaki kişiye bağlı kayıtlar: işaret sayacı, iade
 * listesi, hız sınırı sayaçları silinir; satın alma defterindeki kimlik
 * boşaltılır (makbuz mağaza iadesi için kalır, kişiye bağlanmaz).
 */
export async function forgetUser(uid: string): Promise<void> {
  const d = db();
  await d.collection('mod').doc(uid).delete();
  await d.collection('entitlements').doc(uid).delete();
  await d.collection('pushTokens').doc(uid).delete();
  await d.collection('links').doc(uid).delete();
  for (const x of (await d.collection('huaweiLinks').where('uid', '==', uid).get()).docs) await x.ref.delete();
  await d.recursiveDelete(d.collection('cloud').doc(uid));
  const lim = await d.collection('limits').where(FieldPath.documentId(), '>=', `${uid}_`).where(FieldPath.documentId(), '<', `${uid}_\uf8ff`).get();
  for (const x of lim.docs) await x.ref.delete();
  const p = await d.collection('purchases').where('uid', '==', uid).get();
  for (const x of p.docs) await x.ref.update({ uid: null });
  const f = await d.collection('flags').where('uid', '==', uid).get();
  for (const x of f.docs) await x.ref.delete();
  // Turnuva kayıtları, ödüller ve sezon satırları (döngüsel içe aktarma olmasın diye geç yüklenir).
  const { forgetTournaments } = await import('./tournament');
  await forgetTournaments(uid);
}
