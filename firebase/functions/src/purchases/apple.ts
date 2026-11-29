// Apple App Store Server API ve Bildirimler (v2).
import { AppStoreServerAPIClient, Environment, SignedDataVerifier } from '@apple/app-store-server-library';

import type { Env, Receipt } from './stores';
import { ConfigMissing, jwsPayload } from './stores';

const env = (e: Env): Environment => (e.APPLE_ENV === 'SANDBOX' ? Environment.SANDBOX : Environment.PRODUCTION);

/** APPLE_ROOT_CA_B64: virgüllü, base64 DER kök sertifikaları (AppleRootCA-G3.cer …). */
export function roots(e: Env): Buffer[] {
  return String(e.APPLE_ROOT_CA_B64 ?? '').split(',').map((s) => s.trim()).filter(Boolean).map((s) => Buffer.from(s, 'base64'));
}

/** APPLE_APP_IDS: "bundle=appAppleId,…" (üretim ortamında imza denetimi için). */
function appleId(e: Env, bundle: string): number | undefined {
  for (const p of String(e.APPLE_APP_IDS ?? '').split(',')) {
    const [b, id] = p.split('=').map((s) => s.trim());
    if (b === bundle && id) return Number(id);
  }
  return undefined;
}

function verifier(e: Env, bundle: string): SignedDataVerifier | null {
  const r = roots(e);
  if (!r.length) return null;
  return new SignedDataVerifier(r, true, env(e), bundle, appleId(e, bundle));
}

export async function appleTx(r: Receipt, e: Env): Promise<Record<string, unknown> | null> {
  if (!/^[0-9]{1,32}$/.test(r.token)) return null;
  const key = e.APPLE_IAP_KEY, kid = e.APPLE_KEY_ID, iss = e.APPLE_ISSUER_ID;
  if (!key || key === '-' || !kid || !iss) throw new ConfigMissing('APPLE_IAP_KEY');
  const client = new AppStoreServerAPIClient(key, kid, iss, r.pkg, env(e));
  const info = await client.getTransactionInfo(r.token);
  const jws = info.signedTransactionInfo ?? '';
  const v = verifier(e, r.pkg);
  // Kök sertifika verilmişse imza zinciri denetlenir; yoksa yanıt kendi
  // anahtarımızla imzalı TLS isteğinden geldiği için gövde çözülür.
  if (v) return (await v.verifyAndDecodeTransaction(jws)) as unknown as Record<string, unknown>;
  return jwsPayload(jws);
}

/**
 * App Store Server Notifications v2: REFUND / REVOKE bildiriminin işlem
 * kimliği. İmza denetlenemiyorsa (kök sertifika yok) null: iade günlük
 * yeniden denetimde yakalanır.
 */
export async function appleNotification(signedPayload: string, e: Env): Promise<{ type: string; transactionId: string } | null> {
  const raw = jwsPayload(signedPayload);
  const bundle = String((raw.data as Record<string, unknown> | undefined)?.bundleId ?? '');
  const allowed = new Set(String(e.ALLOWED_PACKAGES ?? '').split(',').map((s) => s.trim()));
  if (!allowed.has(bundle)) return null;
  const v = verifier(e, bundle);
  if (!v) return null;
  const n = await v.verifyAndDecodeNotification(signedPayload);
  const st = n.data?.signedTransactionInfo;
  if (!st) return { type: String(n.notificationType ?? ''), transactionId: '' };
  const tx = await v.verifyAndDecodeTransaction(st);
  return { type: String(n.notificationType ?? ''), transactionId: String(tx.transactionId ?? '') };
}
