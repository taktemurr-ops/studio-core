// Geri bildirim: istemci feedback/{id} belgesini yazar (kurallar: boyut ve
// dakikada bir sınırı), bu işlev geliştiriciye e-posta olarak iletir.
// Alıcı adresi yalnızca FEEDBACK_TO gizli değişkenindedir; kodda, depoda ve
// uygulamada yer almaz. Kullanıcı e-posta verdiyse Reply-To o adres olur.
import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import nodemailer from 'nodemailer';

import { db } from './common';

export const KIND_LABEL: Record<string, string> = { bug: 'Hata', idea: 'Öneri', complaint: 'Şikâyet' };
export const FEEDBACK_PER_DAY = 20;

const EMAIL = /^[^\s@<>()",;:]{1,64}@[A-Za-z0-9.-]{1,190}\.[A-Za-z]{2,24}$/;
const clean = (v: unknown, max: number): string => String(v ?? '').replace(/[\r\n\t]+/g, ' ').trim().slice(0, max);

export interface Mail {
  to: string;
  replyTo?: string;
  subject: string;
  text: string;
  attachments?: { filename: string; content: Buffer; contentType: string }[];
}

/** Belgeden e-posta: konu "[Merkez adı] [Tür] Başlık". */
export function buildMail(d: Record<string, unknown>, to: string): Mail {
  const kind = KIND_LABEL[String(d.kind)] ?? 'Geri bildirim';
  const app = clean(d.app, 64) || 'Uygulama';
  const title = clean(d.title, 120) || '(başlıksız)';
  const email = clean(d.email, 254);
  const lines = [String(d.body ?? '').slice(0, 4000), '', '---', `Uygulama: ${app}${d.appId ? ` (${clean(d.appId, 128)})` : ''}`, `Dil: ${clean(d.lang, 8)}`];
  const dev = d.device;
  if (dev && typeof dev === 'object') {
    for (const [k, v] of Object.entries(dev as Record<string, unknown>).slice(0, 12)) lines.push(`${clean(k, 24)}: ${clean(v, 120)}`);
  }
  if (d.kids === true) lines.push('Çocuk merkezi (ebeveyn kapısından gönderildi)');
  if (email && EMAIL.test(email)) lines.push(`Yanıt adresi: ${email}`);
  else lines.push('Kullanıcı yanıt adresi vermedi.');
  const m: Mail = { to, subject: `[${app}] [${kind}] ${title}`, text: lines.join('\n') };
  if (email && EMAIL.test(email) && d.kids !== true) m.replyTo = email;
  const shot = typeof d.shot === 'string' ? d.shot : '';
  if (shot) {
    const png = shot.startsWith('iVBOR');
    m.attachments = [{ filename: png ? 'ekran.png' : 'ekran.jpg', content: Buffer.from(shot, 'base64'), contentType: png ? 'image/png' : 'image/jpeg' }];
  }
  return m;
}

export interface MailEnv { FEEDBACK_TO: string; MAIL_MODE?: string; SMTP_HOST?: string; SMTP_PORT?: string; SMTP_USER?: string; SMTP_PASS?: string }

export type Sender = (m: Mail) => Promise<void>;

export function smtpSender(e: MailEnv): Sender {
  const port = Number(e.SMTP_PORT || 465);
  const t = nodemailer.createTransport({
    host: e.SMTP_HOST || 'smtp.gmail.com', port, secure: port === 465,
    auth: { user: e.SMTP_USER ?? '', pass: e.SMTP_PASS ?? '' },
  });
  return async (m) => {
    await t.sendMail({ from: e.SMTP_USER, ...m });
  };
}

/** Firebase "Trigger Email" uzantısı: mail/ koleksiyonuna yazılır. */
export const extensionSender: Sender = async (m) => {
  await db().collection('mail').add({
    to: m.to, ...(m.replyTo ? { replyTo: m.replyTo } : {}),
    message: {
      subject: m.subject, text: m.text,
      ...(m.attachments ? { attachments: m.attachments.map((a) => ({ filename: a.filename, content: a.content.toString('base64'), encoding: 'base64' })) } : {}),
    },
  });
};

/** feedback/{id} oluşturulunca çağrılır. */
export async function deliverFeedback(id: string, d: Record<string, unknown>, e: MailEnv, send: Sender, now = Date.now()): Promise<'sent' | 'limited' | 'config'> {
  const ref = db().collection('feedback').doc(id);
  if (!e.FEEDBACK_TO || !EMAIL.test(e.FEEDBACK_TO)) {
    await ref.update({ status: 'config' });
    return 'config';
  }
  const uid = String(d.uid ?? '');
  const lim = db().collection('limits').doc(`${uid}_feedback`);
  const ok = await db().runTransaction(async (t) => {
    const s = await t.get(lim);
    const start = (s.get('start') as number | undefined) ?? 0;
    const n = (s.get('n') as number | undefined) ?? 0;
    const fresh = now - start >= 86400_000;
    if (!fresh && n >= FEEDBACK_PER_DAY) return false;
    t.set(lim, { start: fresh ? now : start, n: fresh ? 1 : n + 1, expireAt: Timestamp.fromMillis(now + 2 * 86400_000) });
    return true;
  });
  if (!ok) {
    await ref.update({ status: 'limited', shot: FieldValue.delete() });
    return 'limited';
  }
  await send(buildMail(d, e.FEEDBACK_TO));
  // Ekran görüntüsü iletildikten sonra sunucuda tutulmaz; belge 90 günde silinir (TTL).
  await ref.update({ status: 'sent', sentAt: FieldValue.serverTimestamp(), shot: FieldValue.delete(), expireAt: Timestamp.fromMillis(now + 90 * 86400_000) });
  return 'sent';
}
