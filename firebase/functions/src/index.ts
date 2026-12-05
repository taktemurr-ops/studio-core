// Studio sunucu işlevleri (Cloud Functions 2. nesil).
//
// İstemci (studio_core lib/online/server_api.dart) bu işlevleri yalnızca
// derlemede FIREBASE_FUNCTIONS=1 verildiyse çağırır; verilmemişse ya da işlev
// dağıtılmamışsa eski doğrudan yazma yoluna (yalnız eski kurallarla çalışır)
// sessizce döner. Dağıtım: ek6_kullanici.md.
import { initializeApp } from 'firebase-admin/app';
import { onDocumentCreated, onDocumentUpdated } from 'firebase-functions/v2/firestore';
import { CallableRequest, HttpsError, onCall, onRequest } from 'firebase-functions/v2/https';
import { setGlobalOptions } from 'firebase-functions/v2/options';
import { onMessagePublished } from 'firebase-functions/v2/pubsub';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { defineSecret } from 'firebase-functions/params';
import * as v1 from 'firebase-functions/v1';
import { GoogleAuth } from 'google-auth-library';

import { forgetUser, rateLimit, str } from './common';
import { deliverFeedback, extensionSender, smtpSender } from './feedback';
import { claimTransferStats, sendGift } from './gifts';
import { golgeAct as golgeActImpl, golgeDeal } from './golge';
import { reportMatchResult } from './match';
import { huaweiLink as huaweiLinkImpl } from './huawei_auth';
import { deliverTurn, turnChange } from './push';
import { appleNotification, appleTx } from './purchases/apple';
import { Deps, allowedPackages, recheck, revokeApple, revokeToken, verify } from './purchases/ledger';
import { PLATFORMS, Platform, googleVoided } from './purchases/stores';
import { compactDaily, submitDaily, submitScore } from './scores';
import { finalizeDue, joinTournament, listTournaments, reportTournamentMatch, scheduleTournaments } from './tournament';

initializeApp();
setGlobalOptions({ region: process.env.FUNCTIONS_REGION || 'europe-west1', maxInstances: 20 });

// App Check zorunlu (varsayılan). Yalnızca kayıt/deneme sürecinde geçici
// olarak functions/.env içinde APP_CHECK_ENFORCE=false verilebilir.
const enforceAppCheck = process.env.APP_CHECK_ENFORCE !== 'false';

const FEEDBACK_TO = defineSecret('FEEDBACK_TO');
const SMTP_PASS = defineSecret('SMTP_PASS');
const APPLE_IAP_KEY = defineSecret('APPLE_IAP_KEY');
const HUAWEI_CLIENT_SECRET = defineSecret('HUAWEI_CLIENT_SECRET');
const AMAZON_SHARED_SECRET = defineSecret('AMAZON_SHARED_SECRET');
const storeSecrets = [APPLE_IAP_KEY, HUAWEI_CLIENT_SECRET, AMAZON_SHARED_SECRET];

function uidOf(req: CallableRequest<unknown>): string {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'auth');
  return uid;
}
const body = (req: CallableRequest<unknown>): Record<string, unknown> =>
  req.data && typeof req.data === 'object' ? (req.data as Record<string, unknown>) : {};

const opts = { enforceAppCheck, memory: '256MiB' as const, timeoutSeconds: 30 };

export const scoreSubmit = onCall(opts, (req) => submitScore(uidOf(req), body(req) as never));
export const dailySubmit = onCall(opts, (req) => submitDaily(uidOf(req), body(req) as never));
export const matchResult = onCall(opts, (req) => reportMatchResult(uidOf(req), body(req) as never));
export const giftSend = onCall(opts, (req) => sendGift(uidOf(req), body(req) as never));
export const transferClaim = onCall(opts, (req) => claimTransferStats(uidOf(req), body(req) as never));
// Köylüler ve Gölgeler: roller ve gece/gündüz çözümü sunucuda (golge.ts).
// App Check istenmez: GMS'siz mağaza derlemeleri de aynı masada oynamalı
// (yoksa masa ayrışır); oturum, koltuk üyeliği ve hız sınırı yeterli.
export const golgeAct = onCall({ ...opts, enforceAppCheck: false }, (req) => golgeActImpl(uidOf(req), body(req) as never));
// Eski istemciler için: artık sıra vermez (reddeder; istemci cihaz içi moda döner).
export const golgeDealRoles = onCall({ ...opts, enforceAppCheck: false }, (req) => golgeDeal(uidOf(req), body(req) as never));

// --------------------------------------------------------- ödüllü turnuva
// Ücretsiz giriş; ödüller yalnız oyun içi (rozet, unvan, kozmetik, sezon
// puanı): satın alınamaz, nakde çevrilemez. Sonucu yalnız sunucu yazar.
export const tournamentList = onCall(opts, (req) => listTournaments(uidOf(req), body(req) as never));
export const tournamentJoin = onCall(opts, (req) => joinTournament(uidOf(req), body(req) as never));
export const tournamentReportMatch = onCall(opts, (req) => reportTournamentMatch(uidOf(req), body(req) as never));
/** Saatte bir: bugünün/yarının günlük ve bu/gelecek haftanın haftalık turnuvaları. */
export const tournamentSchedule = onSchedule({ schedule: 'every 60 minutes', timeoutSeconds: 120 }, async () => {
  await scheduleTournaments();
});
/** 15 dakikada bir: süresi dolan turnuvaların sıralaması ve ödülleri (idempotent). */
export const tournamentFinalize = onSchedule({ schedule: 'every 15 minutes', timeoutSeconds: 540, memory: '512MiB' }, async () => {
  await finalizeDue();
});

// ------------------------------------------------------------- satın alma
let auth: GoogleAuth | null = null;
function deps(): Deps {
  const env = { ...process.env, APPLE_IAP_KEY: APPLE_IAP_KEY.value(), HUAWEI_CLIENT_SECRET: HUAWEI_CLIENT_SECRET.value(), AMAZON_SHARED_SECRET: AMAZON_SHARED_SECRET.value() };
  auth ??= new GoogleAuth({ scopes: ['https://www.googleapis.com/auth/androidpublisher'] });
  return {
    env,
    http: (url, init) => fetch(url, { ...init, signal: AbortSignal.timeout(15_000) }),
    googleToken: async () => String((await auth!.getAccessToken()) ?? ''),
    appleTx: (r) => appleTx(r, env),
  };
}

// App Check istenmez: GMS'siz mağazalarda (AppGallery, Amazon) kanıtlanamaz;
// makbuzun gerçekliğini mağaza doğrular. Hız sınırı hesap ya da IP başına.
export const purchaseVerify = onCall({ ...opts, enforceAppCheck: false, secrets: storeSecrets }, async (req) => {
  const d = body(req);
  await rateLimit(req.auth?.uid ?? `ip_${String(req.rawRequest.ip ?? 'x').replace(/[^0-9a-f.:]/gi, '')}`, 'purchase', 30, 3600_000);
  const platform = str(d.platform, /^[a-z]{1,10}$/, 'platform') as Platform;
  if (!PLATFORMS.includes(platform)) throw new HttpsError('invalid-argument', 'platform');
  const r = {
    platform,
    pkg: d.pkg === undefined || d.pkg === '' ? '' : str(d.pkg, /^[A-Za-z0-9._-]{3,150}$/, 'pkg'),
    productId: str(d.productId, /^[a-z0-9_.]{1,100}$/, 'productId'),
    token: str(d.token, /^[A-Za-z0-9._:\-+/=]{1,4000}$/, 'token'),
    userId: typeof d.userId === 'string' ? d.userId : undefined,
  };
  const out = await verify(req.auth?.uid ?? null, r, deps());
  return { valid: out.valid, state: out.state };
});

/** App Store Server Notifications v2 adresi (App Store Connect > Uygulama > App Store Server Notifications). */
export const appleNotify = onRequest({ secrets: storeSecrets, memory: '256MiB' }, async (req, res) => {
  try {
    const sp = (req.body as { signedPayload?: unknown } | undefined)?.signedPayload;
    if (req.method !== 'POST' || typeof sp !== 'string' || sp.length > 100_000) {
      res.status(400).end();
      return;
    }
    const n = await appleNotification(sp, deps().env);
    if (!n) {
      res.status(503).end(); // imza denetlenemedi: Apple yeniden dener; günlük denetim de yakalar
      return;
    }
    if ((n.type === 'REFUND' || n.type === 'REVOKE') && n.transactionId) await revokeApple(n.transactionId);
    res.status(200).end();
  } catch {
    res.status(400).end();
  }
});

/** Google Play gerçek zamanlı geliştirici bildirimleri (Pub/Sub konusu). */
export const playNotify = onMessagePublished({ topic: process.env.PLAY_RTDN_TOPIC || 'play-rtdn' }, async (ev) => {
  const j = (ev.data.message.json ?? {}) as { voidedPurchaseNotification?: { purchaseToken?: string } };
  const tok = j.voidedPurchaseNotification?.purchaseToken;
  if (typeof tok === 'string' && tok) await revokeToken('google', tok);
});

/** Her gün: iade edilen makbuzlar (Google iptal listesi + bütün mağazalarda yeniden sorgu). */
export const purchaseRecheck = onSchedule({ schedule: 'every day 03:17', timeZone: 'Europe/Istanbul', secrets: storeSecrets, timeoutSeconds: 540 }, async () => {
  const d = deps();
  for (const pkg of allowedPackages(d.env)) {
    if (!pkg.includes('.')) continue;
    try {
      for (const tok of await googleVoided(pkg, Date.now() - 3 * 86400_000, d.http, d.googleToken)) await revokeToken('google', tok);
    } catch {
      // Paket Play'de değil ya da hizmet hesabı yetkisiz: diğerlerine devam.
    }
  }
  await recheck(d);
});

/** Saatte bir: günlük sıralama özetleri (leaderboards/{tablo}). */
export const dailyBoards = onSchedule({ schedule: 'every 60 minutes', timeoutSeconds: 300 }, async () => {
  await compactDaily();
});

// ------------------------------------------------------------ geri bildirim
export const feedbackMail = onDocumentCreated({ document: 'feedback/{id}', secrets: [FEEDBACK_TO, SMTP_PASS] }, async (ev) => {
  const d = ev.data?.data();
  if (!d) return;
  const e = {
    FEEDBACK_TO: FEEDBACK_TO.value(), MAIL_MODE: process.env.MAIL_MODE, SMTP_HOST: process.env.SMTP_HOST,
    SMTP_PORT: process.env.SMTP_PORT, SMTP_USER: process.env.SMTP_USER, SMTP_PASS: SMTP_PASS.value(),
  };
  await deliverFeedback(ev.params.id, d, e, e.MAIL_MODE === 'extension' ? extensionSender : smtpSender(e));
});

// ------------------------------------------------------------- hesap silme
// Uygulamada "Hesabı sil" Firebase Auth hesabını siler; sunucu kayıtları da gider.
export const userDeleted = v1.region(process.env.FUNCTIONS_REGION || 'europe-west1').auth.user().onDelete((u) => forgetUser(u.uid));

// Sıra bekletmeli maç: sıra bir oyuncuya geçince telefonuna bildirim (FCM).
export const asyncTurnPush = onDocumentUpdated({ document: 'matches/{id}', memory: '256MiB' }, async (ev) => {
  const p = turnChange(ev.params.id, ev.data?.before.data(), ev.data?.after.data());
  if (p) await deliverTurn(p);
});

// HUAWEI ID ile hesap bağlama / giriş (AppGallery; GMS yok, App Check istenmez:
// kimliği Huawei'nin imzalı jetonu kanıtlar). Ortam: HUAWEI_CLIENT_ID.
export const huaweiLink = onCall({ memory: '256MiB', timeoutSeconds: 30 }, (req) => huaweiLinkImpl(uidOf(req), body(req) as never));
