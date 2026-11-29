// Sıra bekletmeli maç: sıra bir insan oyuncuya geçince o oyuncunun
// cihazlarına "sıra sende" bildirimi (FCM). Belirteçler pushTokens/{uid}
// belgesinde (yalnız sahibi yazar/okur; istemci: lib/online/push.dart).
import { getMessaging } from 'firebase-admin/messaging';

import { db } from './common';

type Seat = { uid?: string; name?: string };
type Match = { async?: boolean; status?: string; turn?: number; seats?: Seat[]; gameId?: string };

export type TurnPush = { uid: string; matchId: string; gameId: string; rival: string };

/** Sıra yeni bir insan koltuğuna geçti mi: kime bildirim gider (yoksa null). */
export function turnChange(id: string, before: Match | undefined, after: Match | undefined): TurnPush | null {
  if (!after || after.async !== true || after.status !== 'playing') return null;
  const turn = after.turn;
  if (typeof turn !== 'number' || turn < 0) return null;
  if (before && before.turn === turn && before.status === 'playing') return null;
  const seats = after.seats ?? [];
  const uid = seats[turn]?.uid ?? '';
  if (!uid) return null; // bot koltuğu
  const rival = seats.filter((s, i) => i !== turn && (s.uid ?? '') !== '').map((s) => s.name ?? '').join(', ');
  return { uid, matchId: id, gameId: after.gameId ?? '', rival };
}

/** Bildirim metni (cihaz dili; tr dışı İngilizce). */
export function turnText(lang: string, rival: string): { title: string; body: string } {
  return lang.startsWith('tr')
    ? { title: 'Sıra sende', body: rival ? `${rival} hamlesini yaptı.` : 'Rakibin hamlesini yaptı.' }
    : { title: 'Your turn', body: rival ? `${rival} has played.` : 'Your opponent has played.' };
}

export type PushSender = (token: string, msg: { title: string; body: string; data: Record<string, string> }) => Promise<boolean>;

export const fcmSender: PushSender = async (token, msg) => {
  try {
    await getMessaging().send({
      token,
      notification: { title: msg.title, body: msg.body },
      data: msg.data,
      android: { collapseKey: msg.data.matchId, priority: 'normal' },
      apns: { headers: { 'apns-collapse-id': msg.data.matchId } },
    });
    return true;
  } catch (e) {
    const code = (e as { code?: string }).code ?? '';
    // Geçersiz/eskimiş belirteç: silinmesi için false.
    if (code.includes('registration-token-not-registered') || code.includes('invalid-argument')) return false;
    return true;
  }
};

/** Bildirimi gönderir; geçersiz belirteçleri siler. Gönderilen sayısı. */
export async function deliverTurn(p: TurnPush, send: PushSender = fcmSender): Promise<number> {
  const ref = db().collection('pushTokens').doc(p.uid);
  const doc = await ref.get();
  const tokens = (doc.get('tokens') as { t: string; lang?: string }[] | undefined) ?? [];
  if (tokens.length === 0 || doc.get('off') === true) return 0;
  let sent = 0;
  const keep: { t: string; lang?: string }[] = [];
  for (const tk of tokens.slice(0, 10)) {
    const ok = await send(tk.t, { ...turnText(tk.lang ?? 'en', p.rival), data: { kind: 'turn', matchId: p.matchId, gameId: p.gameId } });
    if (ok) {
      keep.push(tk);
      sent++;
    }
  }
  if (keep.length !== tokens.length) await ref.set({ tokens: keep }, { merge: true });
  return sent;
}
