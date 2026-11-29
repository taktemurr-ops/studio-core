// Satın alma defteri: doğrulama, aynı makbuzun başka hesapta tekrar
// kullanılmasının engellenmesi, iade/geri ödemede hakkın geri alınması.
//
// purchases/{sha256(platform:token)}  { platform, pkg, productId, orderId, uid, state, consumable, at, checked }
// entitlements/{uid}                   { revoked: [{ id, product, platform, at }] }  (istemci okur; yalnız sunucu yazar)
import { createHash } from 'node:crypto';

import { FieldValue, Timestamp } from 'firebase-admin/firestore';

import { db } from '../common';
import * as st from './stores';

export interface Deps {
  env: st.Env;
  http: st.Http;
  googleToken: () => Promise<string>;
  /** Apple işlemi: App Store Server API'den imzalı işlem gövdesi (çözülmüş). */
  appleTx: (r: st.Receipt) => Promise<Record<string, unknown> | null>;
}

/** Tüketilebilir ürünler (istemcideki Products.consumable). */
export const CONSUMABLE = /^(coins_|hint_|starter_)/;

export const purchaseKey = (platform: string, token: string): string =>
  createHash('sha256').update(`${platform}:${token}`).digest('hex');

export function allowedPackages(env: st.Env): Set<string> {
  return new Set(String(env.ALLOWED_PACKAGES ?? '').split(',').map((s) => s.trim()).filter(Boolean));
}

export async function askStore(r: st.Receipt, deps: Deps): Promise<st.StoreAnswer> {
  switch (r.platform) {
    case 'google': return st.google(r, deps.http, deps.googleToken);
    case 'apple': {
      const tx = await deps.appleTx(r);
      return tx ? st.appleState(tx, r) : { state: 'invalid' };
    }
    case 'huawei': return st.huawei(r, deps.env, deps.http);
    case 'samsung': return st.samsung(r, deps.http);
    case 'amazon': return st.amazon(r, deps.env, deps.http);
  }
}

export interface VerifyOut { valid: boolean; state: st.StoreState | 'reused' | 'config' | 'error' }

export async function verify(uid: string | null, r: st.Receipt, deps: Deps): Promise<VerifyOut> {
  const pk = allowedPackages(deps.env);
  if (pk.size === 0) return { valid: false, state: 'config' };
  // iOS istemcisi bundle kimliğini bilmeyebilir: izinli Apple kimlikleri sırayla denenir.
  if (r.platform === 'apple' && !r.pkg) {
    for (const p of pk) {
      const out = await verify(uid, { ...r, pkg: p }, deps);
      if (out.state !== 'invalid' && out.state !== 'error') return out;
    }
    return { valid: false, state: 'invalid' };
  }
  if (!pk.has(r.pkg)) return { valid: false, state: 'invalid' };
  const key = purchaseKey(r.platform, r.token);
  const ref = db().collection('purchases').doc(key);
  const old = await ref.get();
  const consumable = CONSUMABLE.test(r.productId);
  if (old.exists) {
    if (old.get('productId') !== r.productId) return { valid: false, state: 'invalid' };
    if (old.get('state') === 'refunded') return { valid: false, state: 'refunded' };
    // Tüketilebilir makbuz başka bir hesapta ikinci kez ödül vermez.
    const owner = old.get('uid') as string | null;
    if (consumable && owner && uid && owner !== uid) return { valid: false, state: 'reused' };
  }
  let a: st.StoreAnswer;
  try {
    a = await askStore(r, deps);
  } catch (e) {
    if (e instanceof st.ConfigMissing) return { valid: false, state: 'config' };
    return { valid: false, state: 'error' };
  }
  await ref.set({
    platform: r.platform, pkg: r.pkg, productId: r.productId, orderId: a.orderId ?? '', state: a.state, consumable,
    test: a.test === true, uid: (old.get('uid') as string | undefined) ?? uid ?? null,
    ...(r.userId ? { userId: r.userId } : {}),
    token: r.token,
    at: old.exists ? old.get('at') : FieldValue.serverTimestamp(), checked: FieldValue.serverTimestamp(),
  }, { merge: true });
  if (a.state === 'refunded') await revokeDoc(key);
  return { valid: a.state === 'valid', state: a.state };
}

/** Makbuzu iade edildi say: purchases durumu ve sahibin entitlements listesi. */
export async function revokeDoc(key: string): Promise<boolean> {
  const ref = db().collection('purchases').doc(key);
  const s = await ref.get();
  if (!s.exists) return false;
  if (s.get('state') !== 'refunded') await ref.update({ state: 'refunded', refundedAt: FieldValue.serverTimestamp() });
  const uid = s.get('uid') as string | null;
  if (uid && s.get('revokedFor') !== uid) {
    await db().collection('entitlements').doc(uid).set({
      revoked: FieldValue.arrayUnion({ id: String(s.get('orderId') ?? ''), product: String(s.get('productId')), platform: String(s.get('platform')) }),
      updated: FieldValue.serverTimestamp(),
    }, { merge: true });
    await ref.update({ revokedFor: uid });
  }
  return true;
}

export const revokeToken = (platform: st.Platform, token: string): Promise<boolean> => revokeDoc(purchaseKey(platform, token));

/** Apple işlem kimliğine göre (bildirimde makbuz jetonu = transactionId). */
export const revokeApple = (transactionId: string): Promise<boolean> => revokeToken('apple', transactionId);

/**
 * Günlük yeniden denetim: son 90 günün geçerli makbuzları mağazaya yeniden
 * sorulur (iade bildirimi olmayan mağazalar — Samsung, Amazon, Huawei — ve
 * kaçan bildirimler için). Her çalışmada en çok [limit] makbuz.
 */
export async function recheck(deps: Deps, now = Date.now(), limit = 300): Promise<{ checked: number; revoked: number }> {
  const q = await db().collection('purchases')
    .where('state', '==', 'valid')
    .where('checked', '<', Timestamp.fromMillis(now - 86400_000))
    .orderBy('checked').limit(limit).get();
  let checked = 0, revoked = 0;
  for (const d of q.docs) {
    const at = d.get('at') as Timestamp | undefined;
    if (at && at.toMillis() < now - 90 * 86400_000) {
      await d.ref.update({ state: 'settled' });
      continue;
    }
    const r: st.Receipt = {
      platform: d.get('platform'), pkg: d.get('pkg'), productId: d.get('productId'), token: d.get('token'), userId: d.get('userId'),
    };
    try {
      const a = await askStore(r, deps);
      checked++;
      await d.ref.update({ checked: FieldValue.serverTimestamp(), ...(a.state === 'invalid' ? { state: 'invalid' } : {}) });
      if (a.state === 'refunded') {
        await revokeDoc(d.id);
        revoked++;
      }
    } catch {
      // Mağaza geçici olarak yanıt vermedi: sonraki çalışmada yeniden.
    }
  }
  return { checked, revoked };
}
