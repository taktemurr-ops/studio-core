// Mağaza makbuzu doğrulayıcıları. Her biri mağazanın sunucu API'sine sorar
// ve tek tip sonuç döndürür. Ağ erişimi `http` ile verilir (testlerde sahte).
//
// Gizli değişkenler (Secret Manager / functions .env; bkz. ek6_kullanici.md):
//   ALLOWED_PACKAGES       virgüllü paket/bundle kimlikleri (zorunlu)
//   Google:  varsayılan hizmet hesabı Play Console'da yetkili olmalı
//   Apple:   APPLE_IAP_KEY (p8), APPLE_KEY_ID, APPLE_ISSUER_ID, APPLE_ENV=SANDBOX|PRODUCTION
//   Huawei:  HUAWEI_CLIENT_ID, HUAWEI_CLIENT_SECRET (AppGallery Connect > Proje > Uygulama)
//   Samsung: ek anahtar gerekmez (purchaseID ile makbuz sorgusu)
//   Amazon:  AMAZON_SHARED_SECRET, AMAZON_SANDBOX=true (isteğe bağlı)

export type Platform = 'google' | 'apple' | 'huawei' | 'samsung' | 'amazon';
export const PLATFORMS: Platform[] = ['google', 'apple', 'huawei', 'samsung', 'amazon'];

export interface Receipt {
  platform: Platform;
  /** Uygulama paket adı / bundle kimliği. */
  pkg: string;
  productId: string;
  /** Google/Huawei: purchaseToken; Apple: transactionId; Samsung: purchaseID; Amazon: receiptId. */
  token: string;
  /** Amazon kullanıcı kimliği (RVS isteği için). */
  userId?: string;
}

export type StoreState = 'valid' | 'pending' | 'refunded' | 'invalid';
export interface StoreAnswer {
  state: StoreState;
  /** Mağazanın işlem kimliği (sipariş no.); istemcinin purchaseId'siyle eşleşir. */
  orderId?: string;
  test?: boolean;
}

export interface Http {
  (url: string, init?: { method?: string; headers?: Record<string, string>; body?: string }): Promise<{ status: number; json(): Promise<unknown> }>;
}

export interface Env { [k: string]: string | undefined }

export class ConfigMissing extends Error {}

const need = (env: Env, k: string): string => {
  const v = env[k];
  // "-": kullanılmayan mağazanın gizli değişkeni (dağıtım için boş yer tutucu).
  if (!v || v === '-') throw new ConfigMissing(k);
  return v;
};

type J = Record<string, unknown>;
const obj = async (r: { json(): Promise<unknown> }): Promise<J> => {
  const v = await r.json().catch(() => ({}));
  return v && typeof v === 'object' ? (v as J) : {};
};

// ------------------------------------------------------------------ Google
export async function google(r: Receipt, http: Http, accessToken: () => Promise<string>): Promise<StoreAnswer> {
  const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${encodeURIComponent(r.pkg)}` +
    `/purchases/products/${encodeURIComponent(r.productId)}/tokens/${encodeURIComponent(r.token)}`;
  const res = await http(url, { headers: { authorization: `Bearer ${await accessToken()}` } });
  if (res.status === 404 || res.status === 400 || res.status === 410) return { state: 'invalid' };
  if (res.status !== 200) throw new Error(`google ${res.status}`);
  const d = await obj(res);
  // purchaseState: 0 satın alındı, 1 iptal, 2 beklemede
  const ps = Number(d.purchaseState ?? -1);
  const state: StoreState = ps === 0 ? 'valid' : ps === 2 ? 'pending' : ps === 1 ? 'refunded' : 'invalid';
  return { state, orderId: typeof d.orderId === 'string' ? d.orderId : undefined, test: d.purchaseType === 0 };
}

/** Play: iade edilen/geri alınan satın almaların jetonları (son 30 gün). */
export async function googleVoided(pkg: string, sinceMs: number, http: Http, accessToken: () => Promise<string>): Promise<string[]> {
  const out: string[] = [];
  let page = '';
  for (let i = 0; i < 20; i++) {
    const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${encodeURIComponent(pkg)}` +
      `/purchases/voidedpurchases?startTime=${sinceMs}&maxResults=1000${page ? `&token=${encodeURIComponent(page)}` : ''}`;
    const res = await http(url, { headers: { authorization: `Bearer ${await accessToken()}` } });
    if (res.status !== 200) throw new Error(`google voided ${res.status}`);
    const d = await obj(res);
    for (const v of (d.voidedPurchases as J[] | undefined) ?? []) if (typeof v.purchaseToken === 'string') out.push(v.purchaseToken);
    page = String(((d.tokenPagination as J | undefined) ?? {}).nextPageToken ?? '');
    if (!page) break;
  }
  return out;
}

// ------------------------------------------------------------------- Apple
/** JWS gövdesini çözer (imza denetimi apple.ts'de SignedDataVerifier ile). */
export function jwsPayload(jws: string): J {
  const part = String(jws || '').split('.')[1] ?? '';
  try {
    return JSON.parse(Buffer.from(part, 'base64url').toString('utf8')) as J;
  } catch {
    return {};
  }
}

export function appleState(tx: J, r: Receipt): StoreAnswer {
  if (tx.bundleId !== r.pkg || tx.productId !== r.productId) return { state: 'invalid' };
  if (tx.revocationDate) return { state: 'refunded', orderId: String(tx.transactionId ?? '') };
  return { state: 'valid', orderId: String(tx.transactionId ?? ''), test: tx.environment === 'Sandbox' };
}

// ------------------------------------------------------------------ Huawei
export async function huaweiToken(env: Env, http: Http): Promise<string> {
  const body = new URLSearchParams({ grant_type: 'client_credentials', client_id: need(env, 'HUAWEI_CLIENT_ID'), client_secret: need(env, 'HUAWEI_CLIENT_SECRET') });
  const res = await http('https://oauth-login.cloud.huawei.com/oauth2/v3/token', {
    method: 'POST', headers: { 'content-type': 'application/x-www-form-urlencoded' }, body: body.toString(),
  });
  const d = await obj(res);
  if (res.status !== 200 || typeof d.access_token !== 'string') throw new Error(`huawei oauth ${res.status}`);
  return d.access_token;
}

export async function huawei(r: Receipt, env: Env, http: Http): Promise<StoreAnswer> {
  const at = await huaweiToken(env, http);
  const res = await http('https://orders-drcn.iap.cloud.huawei.com/applications/purchases/tokens/verify', {
    method: 'POST',
    headers: { 'content-type': 'application/json; charset=UTF-8', authorization: `Basic ${Buffer.from(`APPAT:${at}`).toString('base64')}` },
    body: JSON.stringify({ purchaseToken: r.token, productId: r.productId }),
  });
  if (res.status !== 200) throw new Error(`huawei ${res.status}`);
  const d = await obj(res);
  if (String(d.responseCode) !== '0' || typeof d.purchaseTokenData !== 'string') return { state: 'invalid' };
  let p: J = {};
  try {
    p = JSON.parse(d.purchaseTokenData) as J;
  } catch {
    return { state: 'invalid' };
  }
  if ((p.packageName && p.packageName !== r.pkg) || (p.productId && p.productId !== r.productId)) return { state: 'invalid' };
  // purchaseState: 0 satın alındı, 1 iptal, 2 iade
  const ps = Number(p.purchaseState ?? 0);
  return { state: ps === 0 ? 'valid' : ps === 1 || ps === 2 ? 'refunded' : 'invalid', orderId: String(p.orderId ?? ''), test: Number(p.purchaseType) === 0 };
}

// ----------------------------------------------------------------- Samsung
export async function samsung(r: Receipt, http: Http): Promise<StoreAnswer> {
  const res = await http(`https://iap.samsungapps.com/iap/v6/receipt?purchaseID=${encodeURIComponent(r.token)}`);
  if (res.status !== 200) throw new Error(`samsung ${res.status}`);
  const raw = await obj(res);
  // Alan adlarının büyük/küçük harfi sürüme göre değişebiliyor.
  const d: J = {};
  for (const [k, v] of Object.entries(raw)) d[k.toLowerCase()] = v;
  const status = String(d.status ?? '').toLowerCase();
  if (status === 'fail' || !status) return { state: 'invalid' };
  if (d.itemid !== r.productId || d.packagename !== r.pkg) return { state: 'invalid' };
  // Kimlik: istemcinin purchaseId'si (Samsung purchaseID).
  if (status === 'cancel' || d.canceldate) return { state: 'refunded', orderId: r.token };
  return { state: status === 'success' ? 'valid' : 'invalid', orderId: r.token, test: String(d.mode ?? '').toUpperCase() === 'TEST' };
}

// ------------------------------------------------------------------ Amazon
export async function amazon(r: Receipt, env: Env, http: Http): Promise<StoreAnswer> {
  if (!r.userId || !/^[A-Za-z0-9._=-]{1,200}$/.test(r.userId)) return { state: 'invalid' };
  const base = env.AMAZON_SANDBOX === 'true' ? 'https://appstore-sdk.amazon.com/sandbox' : 'https://appstore-sdk.amazon.com';
  const url = `${base}/version/1.0/verifyReceiptId/developer/${encodeURIComponent(need(env, 'AMAZON_SHARED_SECRET'))}` +
    `/user/${encodeURIComponent(r.userId)}/receiptId/${encodeURIComponent(r.token)}`;
  const res = await http(url);
  // 400 geçersiz makbuz, 410 artık geçerli değil, 496 sır, 497 kullanıcı
  if (res.status === 400 || res.status === 410 || res.status === 497) return { state: 'invalid' };
  if (res.status !== 200) throw new Error(`amazon ${res.status}`);
  const d = await obj(res);
  if (d.productId !== r.productId) return { state: 'invalid' };
  if (d.cancelDate) return { state: 'refunded', orderId: r.token };
  return { state: 'valid', orderId: r.token, test: d.testTransaction === true };
}
