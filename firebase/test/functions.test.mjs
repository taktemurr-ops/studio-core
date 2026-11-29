// Cloud Functions emülatör testleri: App Check zorunluluğu, skor/günlük/maç/
// hediye doğrulaması, hız sınırı, şüpheli işaret, satın alma defteri (iade),
// geri bildirim e-postası. Gerçek projeye bağlanmaz (demo-* proje).
// Çalıştırma: cd firebase && npm ci && (cd functions && npm ci && npm run build) && npm run test:functions
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { after, before, beforeEach, describe, it } from 'node:test';

const require = createRequire(new URL('../functions/package.json', import.meta.url));
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

const PROJECT = 'demo-studio-core';
const REGION = 'europe-west1';
const FN = `http://127.0.0.1:5001/${PROJECT}/${REGION}`;
const AUTH = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
initializeApp({ projectId: PROJECT });
const db = getFirestore();
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// Emülatör App Check jetonunu imzasız çözer: sahte ama biçimli bir JWT.
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const APP_CHECK = `${b64({ alg: 'none', typ: 'JWT' })}.${b64({ sub: '1:123:android:abc', aud: [`projects/${PROJECT}`], iss: 'https://firebaseappcheck.googleapis.com/123', exp: 9999999999 })}.x`;

async function signUp() {
  const r = await fetch(`${AUTH}/accounts:signUp?key=fake`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: '{"returnSecureToken":true}' });
  const j = await r.json();
  return { uid: j.localId, token: j.idToken };
}

async function call(name, data, user, { appCheck = true } = {}) {
  const headers = { 'content-type': 'application/json' };
  if (user) headers.authorization = `Bearer ${user.token}`;
  if (appCheck) headers['x-firebase-appcheck'] = APP_CHECK;
  const r = await fetch(`${FN}/${name}`, { method: 'POST', headers, body: JSON.stringify({ data }) });
  const j = await r.json().catch(() => ({}));
  if (j.error) return { error: j.error.status };
  return j.result;
}

async function clear() {
  await fetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`, { method: 'DELETE' });
}

const today = new Date().toISOString().slice(0, 10);
let A, B, C;
before(async () => {
  // İşlevlerin yüklenmesini bekle.
  for (let i = 0; i < 60; i++) {
    const r = await fetch(`${FN}/scoreSubmit`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: '{"data":{}}' }).catch(() => null);
    if (r && r.status !== 404) break;
    await sleep(1000);
  }
  [A, B, C] = [await signUp(), await signUp(), await signUp()];
});
beforeEach(async () => {
  await clear();
  for (const [u, name] of [[A, 'Ali'], [B, 'Ayse'], [C, 'Can']]) await db.doc(`users/${u.uid}`).set({ uid: u.uid, name, avatar: 3, rating: {}, gifts: {} });
});
after(async () => {
  await clear();
});

describe('App Check ve oturum', () => {
  it('App Check jetonu olmayan istek reddedilir', async () => {
    const r = await call('scoreSubmit', { board: `d_oyun-2048_${today}`, score: 10 }, A, { appCheck: false });
    assert.equal(r.error, 'UNAUTHENTICATED');
  });
  it('oturumsuz istek reddedilir', async () => {
    const r = await call('scoreSubmit', { board: `d_oyun-2048_${today}`, score: 10 }, null);
    assert.equal(r.error, 'UNAUTHENTICATED');
  });
});

describe('scoreSubmit', () => {
  it('geçerli skor yazılır (ad profilden), düşük skor yazılmaz', async () => {
    const b = `d_oyun-2048_${today}`;
    assert.deepEqual(await call('scoreSubmit', { board: b, score: 500 }, A), { accepted: true, best: 500 });
    const s = await db.doc(`boards/${b}/scores/${A.uid}`).get();
    assert.equal(s.get('score'), 500);
    assert.equal(s.get('name'), 'Ali');
    assert.deepEqual(await call('scoreSubmit', { board: b, score: 100 }, A), { accepted: false, best: 500 });
  });
  it('lig tablosu, eski/gelecek dönem, sınır dışı skor reddedilir', async () => {
    assert.equal((await call('scoreSubmit', { board: 'r_oyun-okey', score: 2000 }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('scoreSubmit', { board: 'd_oyun-2048_2020-01-01', score: 5 }, A)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('scoreSubmit', { board: `d_oyun-2048_${today}`, score: 1e9 }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('scoreSubmit', { board: `d_oyun-2048_${today}`, score: 'çok' }, A)).error, 'INVALID_ARGUMENT');
  });
  it('aykırı skor yayımlanmaz, işaretlenir; 3 işaretten sonra askıya alınır', async () => {
    const b = `d_oyun-2048_${today}`;
    await db.doc(`boards/${b}/scores/${B.uid}`).set({ score: 200, name: 'Ayse', avatar: 0 });
    const r = await call('scoreSubmit', { board: b, score: 50000 }, A);
    assert.equal(r.flagged, true);
    assert.equal((await db.doc(`boards/${b}/scores/${A.uid}`).get()).exists, false);
    const f = await db.collection('flags').where('uid', '==', A.uid).get();
    assert.equal(f.size, 1);
    await db.doc(`mod/${A.uid}`).set({ flags: 3 });
    assert.equal((await call('scoreSubmit', { board: b, score: 300 }, A)).flagged, true);
    await db.doc(`mod/${A.uid}`).set({ cleared: true }, { merge: true });
    assert.equal((await call('scoreSubmit', { board: b, score: 300 }, A)).accepted, true);
  });
  it('hız sınırı: dakikada 30 gönderim', async () => {
    const b = `w_oyun-2048_${await weekKey()}`;
    let last;
    for (let i = 1; i <= 31; i++) last = await call('scoreSubmit', { board: b, score: i }, C);
    assert.equal(last.error, 'RESOURCE_EXHAUSTED');
  });
});

async function weekKey() {
  const { weekKey: wk } = require('./lib/common.js');
  return wk(new Date());
}

describe('dailySubmit', () => {
  const board = `oyun-sudoku_${today}`;
  it('günün ilk sonucu yazılır, ikincisi yok sayılır; sıralama anahtarı sunucuda', async () => {
    assert.deepEqual(await call('dailySubmit', { board, ms: 83000, moves: 41, score: 0, m: 't' }, A), { accepted: true });
    const r = await db.doc(`daily/${board}/results/${A.uid}`).get();
    assert.equal(r.get('k'), 83000 * 1000 + 41);
    assert.equal(r.get('name'), 'Ali');
    assert.deepEqual(await call('dailySubmit', { board, ms: 5000, moves: 3, score: 0, m: 't' }, A), { accepted: false });
    assert.equal((await db.doc(`daily/${board}`).get()).get('day'), today);
  });
  it('günlük sıralama özeti: ilk sıralar tek belgede, askıya alınan çıkarılır', async () => {
    await call('dailySubmit', { board, ms: 90000, moves: 10, score: 0, m: 't' }, A);
    await call('dailySubmit', { board, ms: 60000, moves: 10, score: 0, m: 't' }, B);
    await call('dailySubmit', { board, ms: 70000, moves: 10, score: 0, m: 't' }, C);
    await db.doc(`mod/${C.uid}`).set({ flags: 3 });
    const { compactDaily } = require('./lib/scores.js');
    assert.equal(await compactDaily(), 1);
    const lb = await db.doc(`leaderboards/${board}`).get();
    assert.deepEqual(lb.get('rows').map((r) => r.name), ['Ayse', 'Ali']);
  });
  it('insanca olmayan kısa süre işaretlenir; eski gün reddedilir', async () => {
    assert.equal((await call('dailySubmit', { board, ms: 1200, moves: 3, score: 0, m: 't' }, B)).flagged, true);
    assert.equal((await call('dailySubmit', { board: 'oyun-sudoku_2020-01-01', ms: 83000, moves: 4, score: 0, m: 't' }, B)).error, 'FAILED_PRECONDITION');
  });
});

async function xoxMatch(id, moves, { winner, seats } = {}) {
  const cell = (i) => String((0 << 10) | i);
  await db.doc(`matches/${id}`).set({
    gameId: 'oyun-xox', size: 2, status: 'done', winner: winner ?? 0,
    seats: seats ?? [{ uid: A.uid, name: 'Ali' }, { uid: B.uid, name: 'Ayse' }],
    uids: (seats ?? [{ uid: A.uid }, { uid: B.uid }]).map((s) => s.uid).filter(Boolean),
    beats: {},
  });
  for (let n = 0; n < moves.length; n++) {
    await db.doc(`matches/${id}/moves/${String(n).padStart(6, '0')}`).set({ n, seat: n % 2, move: cell(moves[n]), by: n % 2 ? B.uid : A.uid });
  }
}

describe('matchResult (hamle günlüğünden yeniden oynatma)', () => {
  it('kazanan sunucuda hesaplanır, Elo ve r_ tablosu yazılır; ikinci çağrı tekrar puanlamaz', async () => {
    await xoxMatch('m1', [0, 1, 4, 2, 8]);
    assert.deepEqual(await call('matchResult', { matchId: 'm1' }, A), { status: 'rated', rating: 1012, winner: 0 });
    assert.deepEqual(await call('matchResult', { matchId: 'm1' }, B), { status: 'rated', rating: 988, winner: 0 });
    assert.equal((await call('matchResult', { matchId: 'm1' }, A)).status, 'done');
    assert.equal((await db.doc(`users/${A.uid}`).get()).get('rating')['oyun-xox'], 1012);
    assert.equal((await db.doc(`boards/r_oyun-xox/scores/${B.uid}`).get()).get('score'), 988);
  });
  it('yanlış bildirilen kazanan düzeltilir ve işaretlenir; yasa dışı hamle maçı geçersiz kılar', async () => {
    await xoxMatch('m2', [0, 1, 4, 2, 8], { winner: 1 });
    const r = await call('matchResult', { matchId: 'm2' }, B);
    assert.equal(r.winner, 0);
    assert.equal(r.rating, 988);
    assert.ok((await db.collection('flags').where('kind', '==', 'match-winner').get()).size >= 1);
    await xoxMatch('m3', [0, 0, 4]);
    assert.equal((await call('matchResult', { matchId: 'm3' }, A)).status, 'invalid');
    assert.equal((await db.collection('flags').where('kind', '==', 'match-replay').get()).size, 1);
  });
  it('masada olmayan reddedilir; yalnız botlu masa puanlanmaz', async () => {
    await xoxMatch('m4', [0, 1, 4, 2, 8]);
    assert.equal((await call('matchResult', { matchId: 'm4' }, C)).error, 'PERMISSION_DENIED');
    await db.doc('matches/m5').set({ gameId: 'oyun-xox', size: 2, status: 'done', winner: 0, seats: [{ uid: A.uid }, { uid: '' }], uids: [A.uid], beats: {} });
    assert.equal((await call('matchResult', { matchId: 'm5' }, A)).status, 'unrated');
  });
  it('kural kopyası olmayan oyun: izinli sonuç dışındaki iddia işaretlenir', async () => {
    await db.doc('matches/m6').set({ gameId: 'oyun-okey', size: 2, status: 'done', winner: 0, seats: [{ uid: A.uid }, { uid: B.uid }], uids: [A.uid, B.uid], beats: {} });
    await db.doc('matches/m6/moves/000000').set({ n: 0, seat: 0, move: 'x', by: A.uid });
    const r = await call('matchResult', { matchId: 'm6', outcome: 1 }, B);
    assert.equal(r.rating, 988);
    assert.ok((await db.collection('flags').where('kind', '==', 'match-claim').get()).size >= 1);
    assert.equal((await call('matchResult', { matchId: 'm6', outcome: 1 }, A)).rating, 1012);
  });
  it('maç sürerken: bırakan yenik sayılır, diğerleri beklemede', async () => {
    await db.doc('matches/m7').set({ gameId: 'oyun-okey', size: 2, status: 'playing', seats: [{ uid: A.uid }, { uid: B.uid }], uids: [A.uid, B.uid], beats: { [A.uid]: Timestamp.fromMillis(0) } });
    assert.equal((await call('matchResult', { matchId: 'm7' }, B)).status, 'pending');
    assert.equal((await call('matchResult', { matchId: 'm7' }, A)).rating, 988);
  });
});

describe('giftSend', () => {
  it('sayaç ve masa olayı sunucuda; masada olmayan gönderemez; günlük kişi sınırı', async () => {
    await db.doc('matches/g1').set({ gameId: 'oyun-okey', size: 3, status: 'playing', seats: [{ uid: A.uid }, { uid: B.uid }, { uid: '' }], uids: [A.uid, B.uid] });
    assert.deepEqual(await call('giftSend', { matchId: 'g1', toSeat: 1, gift: 'rose' }, A), { ok: true });
    assert.equal((await db.doc(`users/${B.uid}`).get()).get('gifts').rose, 1);
    const ev = await db.collection('matches/g1/events').get();
    assert.equal(ev.size, 1);
    assert.equal(ev.docs[0].get('kind'), 'g');
    assert.equal((await call('giftSend', { matchId: 'g1', toSeat: 1, gift: 'diamond' }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('giftSend', { matchId: 'g1', toSeat: 2, gift: 'tea' }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('giftSend', { matchId: 'g1', toSeat: 0, gift: 'tea' }, C)).error, 'PERMISSION_DENIED');
    for (let i = 0; i < 9; i++) await call('giftSend', { matchId: 'g1', toSeat: 1, gift: 'tea' }, A);
    assert.equal((await call('giftSend', { matchId: 'g1', toSeat: 1, gift: 'tea' }, A)).error, 'RESOURCE_EXHAUSTED');
  });
});

describe('golgeDealRoles (Köylüler ve Gölgeler rol dağıtımı)', () => {
  it('masadaki herkes aynı sunucu sırasını alır; sıra istemciye açık belgede yok', async () => {
    const seats = [{ uid: A.uid }, { uid: B.uid }, { uid: '' }, { uid: '' }, { uid: '' }];
    await db.doc('matches/k1').set({ gameId: 'oyun-koylu-vampir', size: 5, status: 'playing', seed: 42, seats, uids: [A.uid, B.uid] });
    const a = await call('golgeDealRoles', { matchId: 'k1' }, A);
    const b = await call('golgeDealRoles', { matchId: 'k1' }, B);
    assert.equal(a.order.length, 12);
    assert.deepEqual([...a.order].sort((x, y) => x - y), Array.from({ length: 12 }, (_, i) => i));
    assert.deepEqual(b.order, a.order);
    assert.deepEqual((await db.doc('matchSecrets/k1').get()).get('order'), a.order);
    assert.equal((await db.doc('matches/k1').get()).get('order'), undefined);
  });
  it('masada olmayan, başka oyun, küçük masa ve bozuk kimlik reddedilir', async () => {
    const seats = [{ uid: A.uid }, { uid: '' }, { uid: '' }, { uid: '' }, { uid: '' }];
    await db.doc('matches/k2').set({ gameId: 'oyun-koylu-vampir', size: 5, status: 'playing', seats, uids: [A.uid] });
    await db.doc('matches/k3').set({ gameId: 'oyun-okey', size: 4, status: 'playing', seats: seats.slice(0, 4), uids: [A.uid] });
    await db.doc('matches/k4').set({ gameId: 'oyun-koylu-vampir', size: 3, status: 'playing', seats: seats.slice(0, 3), uids: [A.uid] });
    assert.equal((await call('golgeDealRoles', { matchId: 'k2' }, C)).error, 'PERMISSION_DENIED');
    assert.equal((await call('golgeDealRoles', { matchId: 'k3' }, A)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('golgeDealRoles', { matchId: 'k4' }, A)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('golgeDealRoles', { matchId: 'yok' }, A)).error, 'NOT_FOUND');
    assert.equal((await call('golgeDealRoles', { matchId: '../x' }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('golgeDealRoles', { matchId: 'k2' }, null)).error, 'UNAUTHENTICATED');
    // App Check istenmez (GMS'siz mağaza derlemeleri de aynı sırayı almalı).
    assert.equal((await call('golgeDealRoles', { matchId: 'k2' }, A, { appCheck: false })).order.length, 12);
  });
});

describe('transferClaim', () => {
  it('eski hesabın lig puanı ve hediyeleri sunucudaki profilden taşınır', async () => {
    await db.doc(`users/${B.uid}`).set({ rating: { 'oyun-okey': 1400 }, gifts: { crown: 2 } }, { merge: true });
    await db.doc('transfers/ABCDEFGH2345').set({ by: B.uid, profile: { rating: { 'oyun-okey': 9999 } } });
    assert.deepEqual(await call('transferClaim', { code: 'ABCDEFGH2345' }, A), { ok: true });
    const u = await db.doc(`users/${A.uid}`).get();
    assert.equal(u.get('rating')['oyun-okey'], 1400);
    assert.equal(u.get('gifts').crown, 2);
  });
});

describe('purchaseVerify ve defter', () => {
  it('izinli olmayan paket geçersiz; mağazaya ulaşılamazsa onaylanmaz', async () => {
    assert.deepEqual(await call('purchaseVerify', { platform: 'google', pkg: 'com.baska.uygulama', productId: 'remove_ads', token: 't1' }, A), { valid: false, state: 'invalid' });
    const r = await call('purchaseVerify', { platform: 'samsung', pkg: 'com.ornek.kart', productId: 'remove_ads', token: 'p1' }, A);
    assert.equal(r.valid, false);
    assert.equal((await call('purchaseVerify', { platform: 'nokia', pkg: 'com.ornek.kart', productId: 'remove_ads', token: 'p1' }, A)).error, 'INVALID_ARGUMENT');
  });
  it('iade: hak entitlements listesine düşer; tüketilebilir makbuz başka hesapta yeniden ödül vermez', async () => {
    const L = require('./lib/purchases/ledger.js');
    const answers = { state: 'valid', orderId: 'GPA.1' };
    const deps = { env: { ALLOWED_PACKAGES: 'com.ornek.kart' }, http: null, googleToken: null, appleTx: null };
    const stores = require('./lib/purchases/stores.js');
    const orig = stores.google;
    stores.google = async () => answers;
    try {
      assert.deepEqual(await L.verify(A.uid, { platform: 'google', pkg: 'com.ornek.kart', productId: 'coins_large', token: 'c1' }, deps), { valid: true, state: 'valid' });
      assert.deepEqual(await L.verify(B.uid, { platform: 'google', pkg: 'com.ornek.kart', productId: 'coins_large', token: 'c1' }, deps), { valid: false, state: 'reused' });
      assert.equal((await L.verify(A.uid, { platform: 'google', pkg: 'com.ornek.kart', productId: 'remove_ads', token: 'n1' }, deps)).valid, true);
      assert.equal(await L.revokeToken('google', 'n1'), true);
      const e = await db.doc(`entitlements/${A.uid}`).get();
      assert.deepEqual(e.get('revoked'), [{ id: 'GPA.1', product: 'remove_ads', platform: 'google' }]);
      assert.equal((await L.verify(A.uid, { platform: 'google', pkg: 'com.ornek.kart', productId: 'remove_ads', token: 'n1' }, deps)).state, 'refunded');
      // Günlük yeniden denetim: mağaza artık iade diyor.
      answers.state = 'refunded';
      await db.doc(`purchases/${L.purchaseKey('google', 'c1')}`).update({ checked: Timestamp.fromMillis(Date.now() - 2 * 86400_000) });
      assert.deepEqual(await L.recheck(deps), { checked: 1, revoked: 1 });
    } finally {
      stores.google = orig;
    }
  });
});

describe('hesap silme', () => {
  it('sunucudaki kişiye bağlı kayıtlar silinir, makbuz kişiden ayrılır', async () => {
    await db.doc(`mod/${A.uid}`).set({ flags: 2 });
    await db.doc(`entitlements/${A.uid}`).set({ revoked: [] });
    await db.doc(`limits/${A.uid}_score`).set({ n: 1 });
    await db.doc(`limits/${B.uid}_score`).set({ n: 1 });
    await db.doc('purchases/p1').set({ uid: A.uid, state: 'valid' });
    await db.collection('flags').add({ uid: A.uid, kind: 'x' });
    const { forgetUser } = require('./lib/common.js');
    await forgetUser(A.uid);
    assert.equal((await db.doc(`mod/${A.uid}`).get()).exists, false);
    assert.equal((await db.doc(`entitlements/${A.uid}`).get()).exists, false);
    assert.equal((await db.doc(`limits/${A.uid}_score`).get()).exists, false);
    assert.equal((await db.doc(`limits/${B.uid}_score`).get()).exists, true);
    assert.equal((await db.doc('purchases/p1').get()).get('uid'), null);
    assert.equal((await db.collection('flags').where('uid', '==', A.uid).get()).size, 0);
  });
});

describe('feedbackMail', () => {
  it('geri bildirim e-postası: konu, Reply-To; ekran görüntüsü sunucuda tutulmaz', async () => {
    await db.doc('feedback/f1').set({
      uid: A.uid, kind: 'bug', title: 'Kart takıldı', body: 'Üçüncü elde kart oynanmadı.', app: 'Kart Oyunları',
      email: 'oyuncu@example.com', lang: 'tr', shot: Buffer.from('jpg').toString('base64'), ts: new Date(),
    });
    let mail;
    for (let i = 0; i < 40 && !mail; i++) {
      await sleep(500);
      const q = await db.collection('mail').get();
      mail = q.docs[0]?.data();
    }
    assert.ok(mail, 'e-posta kuyruğa yazılmadı');
    assert.equal(mail.message.subject, '[Kart Oyunları] [Hata] Kart takıldı');
    assert.equal(mail.replyTo, 'oyuncu@example.com');
    assert.equal(mail.to, 'gelistirici@example.org');
    assert.equal(mail.message.attachments.length, 1);
    const f = await db.doc('feedback/f1').get();
    assert.equal(f.get('status'), 'sent');
    assert.equal(f.get('shot'), undefined);
  });
});
