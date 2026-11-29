// HUAWEI ID ile giriş (AppGallery sürümü). Firebase Authentication HUAWEI ID'yi
// doğrudan desteklemez: istemci Account Kit'ten aldığı ID jetonunu gönderir,
// burada Huawei'nin tokeninfo uç noktasıyla doğrulanır ve hesap eşlenir:
//   huaweiLinks/{openId} = { uid }   (yalnız sunucu okur/yazar)
//   links/{uid} = { huawei: true }   (sahibi okur)
// Bağlama: anonim hesap bu HUAWEI ID'ye bağlanır. Giriş (yeni cihaz):
// eşlenen hesap için özel Firebase jetonu döner.
import { getAuth } from 'firebase-admin/auth';

import { db, fail, rateLimit, str } from './common';

export type HuaweiClaims = { sub: string; aud: string; exp: number };
export type TokenChecker = (idToken: string) => Promise<HuaweiClaims | null>;

/** Huawei tokeninfo: geçerli jetonun iddiaları, değilse null. */
export const huaweiTokenInfo: TokenChecker = async (idToken) => {
  const r = await fetch('https://oauth-login.cloud.huawei.com/oauth2/v3/tokeninfo', {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ id_token: idToken }).toString(),
  });
  if (!r.ok) return null;
  const j = (await r.json()) as Partial<HuaweiClaims>;
  if (typeof j.sub !== 'string' || typeof j.aud !== 'string') return null;
  return { sub: j.sub, aud: j.aud, exp: Number(j.exp ?? 0) };
};

/** Jetonun bu uygulamaya (HUAWEI_CLIENT_ID; virgülle birden çok) ait ve süresi geçmemiş olması. */
export function claimsOk(c: HuaweiClaims | null, clientIds: string[], nowSec: number): c is HuaweiClaims {
  return !!c && clientIds.includes(c.aud) && c.exp > nowSec && /^[A-Za-z0-9_-]{1,128}$/.test(c.sub);
}

export async function huaweiLink(
  uid: string,
  data: { idToken: unknown; signIn: unknown },
  check: TokenChecker = huaweiTokenInfo,
  clientIds: string[] = (process.env.HUAWEI_CLIENT_ID ?? '').split(',').map((s) => s.trim()).filter(Boolean),
): Promise<{ linked?: boolean; inUse?: boolean; token?: string }> {
  const idToken = str(data.idToken, /^[A-Za-z0-9._-]{20,4096}$/, 'idToken');
  if (clientIds.length === 0) fail('failed-precondition', 'HUAWEI_CLIENT_ID');
  await rateLimit(uid, 'huawei', 20, 3600_000);
  const c = await check(idToken);
  if (!claimsOk(c, clientIds, Math.floor(Date.now() / 1000))) fail('unauthenticated', 'idToken');
  const ref = db().collection('huaweiLinks').doc(c.sub);
  const cur = (await ref.get()).get('uid') as string | undefined;
  if (data.signIn === true) {
    if (!cur) {
      await ref.set({ uid });
      await db().collection('links').doc(uid).set({ huawei: true }, { merge: true });
      return { linked: true };
    }
    return { token: await getAuth().createCustomToken(cur) };
  }
  if (cur && cur !== uid) return { inUse: true };
  await ref.set({ uid });
  await db().collection('links').doc(uid).set({ huawei: true }, { merge: true });
  return { linked: true };
}
