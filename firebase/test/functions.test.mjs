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

describe('golgeAct (Köylüler ve Gölgeler: gizli roller sunucuda)', () => {
  const GAME = 'oyun-koylu-vampir';
  let D, E;
  before(async () => {
    [D, E] = [await signUp(), await signUp()];
  });
  const seat = (u) => ({ uid: u ? u.uid : '', name: '', avatar: 0, vip: false });
  async function table(id, users) {
    const beats = Object.fromEntries(users.filter(Boolean).map((u) => [u.uid, Timestamp.now()]));
    await db.doc(`matches/${id}`).set({
      gameId: GAME, size: users.length, status: 'playing', seed: 42,
      seats: users.map(seat), uids: users.filter(Boolean).map((u) => u.uid), beats,
    });
  }
  const st = async (id) => JSON.parse((await db.doc(`matchSecrets/${id}`).get()).get('st'));
  const pubs = async (id) => {
    const q = await db.collection(`matches/${id}/moves`).orderBy('n').get();
    return q.docs.map((d) => d.data());
  };
  const living = (g) => g.alive.flatMap((a, i) => (a ? [i] : []));

  it('her oyuncu yalnız kendi rolünü alır; masaya yalnız açık özet yazılır; oyun sunucuda biter', async () => {
    const users = [A, B, C, D, E];
    await table('k1', users);
    const views = [];
    for (const u of users) {
      const r = await call('golgeAct', { matchId: 'k1', op: 'join' }, u, { appCheck: false });
      assert.ok(r.me, JSON.stringify(r));
      views.push(r.me);
    }
    const g0 = await st('k1');
    views.forEach((v, i) => {
      assert.equal(v.seat, i);
      assert.equal(v.role, g0.roles[i]);
      assert.equal(JSON.stringify(v).includes('roles'), false);
      if (v.role !== 1) assert.equal(v.mates, undefined, 'gölge olmayan ortak görmez');
    });
    assert.equal((await db.doc('matches/k1').get()).get('roles'), undefined);
    let p = await pubs('k1');
    assert.equal(p.length, 1, 'ilk katılım masayı bir kez kurar');
    assert.equal(p[0].seat, -1);
    assert.equal(p[0].by, 'server');
    const pub0 = JSON.parse(p[0].move.slice(1));
    assert.deepEqual(pub0.rv, {});
    assert.equal(pub0.ph, 'night');
    // Başkasının koltuğu adına ya da geçersiz hamle kabul edilmez.
    const g = await st('k1');
    const notActor = g.roles.findIndex((r) => r === 0);
    assert.equal((await call('golgeAct', { matchId: 'k1', op: 'n', target: 0 }, users[notActor])).ok, false);
    // Oyunu sunucunun durumuna bakarak geçerli hamlelerle sonuna kadar oyna.
    for (let step = 0; step < 80; step++) {
      const s = await st('k1');
      if (s.phase === 'over') break;
      const alive = living(s);
      let done = false;
      for (const i of alive.concat(s.phase === 'hunter' ? [s.hunter] : [])) {
        const actedN = s.acts.some((e) => e[0] === i);
        const voted = s.votes.some((e) => e[0] === i);
        let op = null, t = null;
        if (s.phase === 'night' && !actedN && [1, 2, 3].includes(s.roles[i])) {
          const ts = alive.filter((x) => (s.roles[i] === 1 ? s.roles[x] !== 1 : s.roles[i] === 2 ? x !== s.lastHealed : x !== i && !s.seen.some((e) => e[0] === x)));
          if (ts.length) [op, t] = ['n', ts[0]];
        } else if (s.phase === 'day' && !voted) {
          const golge = alive.find((x) => s.roles[x] === 1);
          [op, t] = ['v', i === golge ? alive.find((x) => x !== i) : golge];
        } else if (s.phase === 'hunter' && i === s.hunter) {
          [op, t] = ['h', alive.find((x) => x !== i)];
        }
        if (op === null) continue;
        const r = await call('golgeAct', { matchId: 'k1', op, target: t }, users[i]);
        assert.equal(r.ok, true, `${op}:${t} koltuk ${i} ${JSON.stringify(s)}`);
        if (op === 'n' && s.roles[i] === 3) assert.deepEqual(r.me.seen.at(-1), [t, s.roles[t] === 1], 'falcı sonucunu yalnız kendi yanıtında görür');
        done = true;
        break;
      }
      assert.ok(done, 'her adımda bir oyuncu oynayabilmeli');
    }
    const end = await st('k1');
    assert.equal(end.phase, 'over');
    p = await pubs('k1');
    for (const x of p) {
      const v = JSON.parse(x.move.slice(1));
      if (v.ph !== 'over') for (const k of Object.keys(v.rv)) assert.equal(v.al[Number(k)], 0, 'yalnız ölenin rolü açılır');
    }
    const last = JSON.parse(p.at(-1).move.slice(1));
    assert.equal(last.ph, 'over');
    assert.deepEqual(Object.values(last.rv), end.roles);
    assert.equal(last.w, end.winner);
    p.forEach((x, n) => assert.equal(x.n, n, 'sıra numaraları kesintisiz'));
  });

  it('botlar sunucuda oynar: gece hemen, gündüz tick ile ve beklemeden sonra', async () => {
    await table('k5', [A, null, null, null, null]);
    let r = await call('golgeAct', { matchId: 'k5', op: 'join' }, A);
    let s = await st('k5');
    if (s.phase === 'night') {
      const alive = living(s);
      const ts = alive.filter((x) => (s.roles[0] === 1 ? s.roles[x] !== 1 : s.roles[0] === 2 ? true : x !== 0));
      r = await call('golgeAct', { matchId: 'k5', op: 'n', target: ts[0] }, A);
      assert.equal(r.ok, true);
      s = await st('k5');
    }
    if (s.phase !== 'day') return; // gece bitti, oyun bitti ya da avcı: bu örnekte gündüz yok
    const n0 = s.votes.length;
    await call('golgeAct', { matchId: 'k5', op: 'tick' }, A);
    assert.equal((await st('k5')).votes.length, n0, 'gündüzün başında botlar bekler');
    await sleep(4300);
    await call('golgeAct', { matchId: 'k5', op: 'tick' }, A);
    assert.equal((await st('k5')).votes.length, n0 + 1, 'beklemeden sonra bir bot oyu');
  });

  it('masada olmayan, başka oyun, küçük masa, bozuk istek reddedilir; App Check istenmez; eski dağıtım işlevi sıra vermez', async () => {
    await table('k2', [A, null, null, null, null]);
    await db.doc('matches/k3').set({ gameId: 'oyun-okey', size: 4, status: 'playing', seats: [seat(A), seat(), seat(), seat()], uids: [A.uid] });
    await db.doc('matches/k4').set({ gameId: GAME, size: 3, status: 'playing', seats: [seat(A), seat(), seat()], uids: [A.uid] });
    assert.equal((await call('golgeAct', { matchId: 'k2', op: 'join' }, C)).error, 'PERMISSION_DENIED');
    assert.equal((await call('golgeAct', { matchId: 'k3', op: 'join' }, A)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('golgeAct', { matchId: 'k4', op: 'join' }, A)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('golgeAct', { matchId: 'yok', op: 'join' }, A)).error, 'NOT_FOUND');
    assert.equal((await call('golgeAct', { matchId: '../x', op: 'join' }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('golgeAct', { matchId: 'k2', op: 'peek' }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('golgeAct', { matchId: 'k2', op: 'n', target: 99 }, A)).error, 'INVALID_ARGUMENT');
    assert.equal((await call('golgeAct', { matchId: 'k2', op: 'join', seat: 1 }, A)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('golgeAct', { matchId: 'k2', op: 'join', seat: 0 }, A)).me.seat, 0);
    assert.equal((await call('golgeAct', { matchId: 'k2', op: 'join' }, null)).error, 'UNAUTHENTICATED');
    assert.equal(typeof (await call('golgeAct', { matchId: 'k2', op: 'state' }, A, { appCheck: false })).me.role, 'number');
    assert.equal((await call('golgeDealRoles', { matchId: 'k2' }, A)).error, 'FAILED_PRECONDITION');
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

describe('ödüllü turnuva (ücretsiz giriş, sonuç sunucuda)', () => {
  const T = () => require('./lib/tournament.js');
  let tid, tag;
  async function pistiMatch(id, { moves = 10, v, createdAgo = 120, winner = 0, seats = [A, B], priv = false } = {}) {
    const now = Date.now();
    await db.doc(`matches/${id}`).set({
      gameId: 'oyun-pisti', size: 2, status: 'done', winner, private: priv, v: v ?? `3.1~t${tag}`,
      created: Timestamp.fromMillis(now - createdAgo * 1000),
      seats: seats.map((u) => ({ uid: u.uid })), uids: seats.map((u) => u.uid), beats: {},
    });
    for (let n = 0; n < moves; n++) {
      await db.doc(`matches/${id}/moves/${String(n).padStart(6, '0')}`).set({
        n, seat: n % 2, move: 'k', by: seats[n % 2].uid, ts: Timestamp.fromMillis(now - (moves - n) * 1000),
      });
    }
  }
  beforeEach(async () => {
    const ids = await T().scheduleTournaments();
    tid = ids.find((x) => x.startsWith('d_') && x.endsWith('_oyun-pisti'));
    tag = (await db.doc(`tournaments/${tid}`).get()).get('tag');
  });

  it('zamanlama: günlük/haftalık (bugün + sonraki) turnuvalar bir kez oluşur; liste döner', async () => {
    const again = await T().scheduleTournaments();
    assert.equal(again.length, 12);
    assert.equal((await db.collection('tournaments').get()).size, 12);
    const r = await call('tournamentList', { gameIds: ['oyun-pisti'] }, A);
    assert.ok(r.items.some((t) => t.id === tid && t.noCash === true && t.prizes.length === 5));
    assert.ok(r.items.every((t) => t.gameId === 'oyun-pisti'));
    assert.equal((await call('tournamentList', { gameIds: ['../x'] }, A)).error, 'INVALID_ARGUMENT');
  });

  it('kayıt ücretsiz ve bir kez; profilsiz kayıt reddedilir', async () => {
    assert.deepEqual(await call('tournamentJoin', { tid }, A), { joined: true, tag });
    assert.deepEqual(await call('tournamentJoin', { tid }, A), { joined: false, tag });
    assert.equal((await db.doc(`tournaments/${tid}`).get()).get('players'), 1);
    await db.doc(`users/${C.uid}`).set({ uid: C.uid, name: '', avatar: 0, rating: {}, gifts: {} });
    assert.equal((await call('tournamentJoin', { tid }, C)).error, 'FAILED_PRECONDITION');
    assert.equal((await call('tournamentJoin', { tid: 'd_2020-01-01_oyun-pisti' }, A)).error, 'NOT_FOUND');
  });

  it('maç: havuzdan ve sunucu doğrulamasıyla sayılır, bir kez; kısa/havuz dışı/özel maç sayılmaz', async () => {
    await call('tournamentJoin', { tid }, A);
    await call('tournamentJoin', { tid }, B);
    await pistiMatch('t1');
    assert.deepEqual(await call('tournamentReportMatch', { tid, matchId: 't1' }, A), { status: 'counted', gained: 4, pts: 4, n: 1 });
    assert.equal((await call('tournamentReportMatch', { tid, matchId: 't1' }, A)).status, 'done');
    assert.deepEqual(await call('tournamentReportMatch', { tid, matchId: 't1' }, B), { status: 'counted', gained: 1, pts: 1, n: 1 });
    const ea = (await db.doc(`tournaments/${tid}/entries/${A.uid}`).get()).data();
    assert.equal(ea.pts, 4);
    assert.equal(ea.w, 1);
    assert.equal((await db.doc(`tournaments/${tid}`).get()).get('games'), 1);
    // Kayıtsız, havuz dışı, özel masa, kısa maç.
    assert.equal((await call('tournamentReportMatch', { tid, matchId: 't1' }, C)).status, 'notjoined');
    await pistiMatch('t2', { v: '3.1' });
    assert.equal((await call('tournamentReportMatch', { tid, matchId: 't2' }, A)).reason, 'pool');
    await pistiMatch('t3', { priv: true });
    assert.equal((await call('tournamentReportMatch', { tid, matchId: 't3' }, A)).reason, 'private');
    await pistiMatch('t4', { moves: 3 });
    assert.equal((await call('tournamentReportMatch', { tid, matchId: 't4' }, A)).reason, 'short');
    assert.ok((await db.collection('flags').where('kind', '==', 'tourney-short').get()).size >= 1);
  });

  it('aynı rakiple sınır; bitişte sıralama ve ödüller bir kez (idempotent)', async () => {
    await call('tournamentJoin', { tid }, A);
    await call('tournamentJoin', { tid }, B);
    for (const id of ['c1', 'c2', 'c3', 'c4']) {
      await pistiMatch(id);
      await call('tournamentReportMatch', { tid, matchId: id }, A);
      await call('tournamentReportMatch', { tid, matchId: id }, B);
    }
    const capped = await call('tournamentReportMatch', { tid, matchId: 'c4' }, A);
    assert.equal(capped.status, 'done');
    assert.equal(capped.gained, 0);
    const ea = (await db.doc(`tournaments/${tid}/entries/${A.uid}`).get()).data();
    assert.equal(ea.n, 3);
    assert.equal(ea.pts, 12);

    // Süre doldu: sonuçlandır.
    const past = Date.now() - 2 * 3600_000;
    await db.doc(`tournaments/${tid}`).update({ start: Timestamp.fromMillis(past - 86400_000), end: Timestamp.fromMillis(past) });
    assert.equal(await T().finalizeTournament(tid), true);
    assert.equal(await T().finalizeTournament(tid), false);
    const t = (await db.doc(`tournaments/${tid}`).get()).data();
    assert.equal(t.status, 'done');
    assert.equal(t.final[0].uid, A.uid);
    assert.equal(t.final[0].badge, 'gold');
    const ta = (await db.doc(`trophies/${A.uid}`).get()).data();
    assert.equal(ta.badges.gold, 1);
    assert.ok(ta.titles.includes('title_daily_champion'));
    assert.ok(ta.cosmetics.includes('frame_laurel'));
    assert.equal((await db.doc(`trophies/${B.uid}`).get()).get('badges').silver, 1);
    assert.equal((await db.doc(`trophies/${A.uid}/items/${tid}`).get()).get('rank'), 1);
    const season = t.season;
    assert.equal((await db.doc(`seasons/${season}_all/standings/${A.uid}`).get()).get('pts'), 30);
    assert.equal((await db.doc(`seasons/${season}_oyun-pisti/standings/${B.uid}`).get()).get('pts'), 20);
    // Bitmiş turnuvaya maç sayılmaz.
    await pistiMatch('c5');
    assert.equal((await call('tournamentReportMatch', { tid, matchId: 'c5' }, A)).status, 'late');
    // Hesap silinince turnuva kayıtları ve ödüller gider.
    const { forgetUser } = require('./lib/common.js');
    await forgetUser(A.uid);
    assert.equal((await db.doc(`tournaments/${tid}/entries/${A.uid}`).get()).exists, false);
    assert.equal((await db.doc(`trophies/${A.uid}`).get()).exists, false);
    assert.equal((await db.doc(`seasons/${season}_all/standings/${A.uid}`).get()).exists, false);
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
