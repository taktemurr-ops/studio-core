// Sosyal katman kuralları: bulut anlık görüntüsü, sıra bekletmeli maç,
// izleyici okuma, sıra bekletmeli davet, emoji tepkisi.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  Timestamp, addDoc, collection, doc, getDoc, getDocs, query, serverTimestamp, setDoc, updateDoc, where,
} from 'firebase/firestore';

const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080').split(':');
let env;
const A = 'alice', B = 'bob', C = 'carol';
const db = (uid) => env.authenticatedContext(uid).firestore();
const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
const inDays = (d) => Timestamp.fromMillis(Date.now() + d * 86400 * 1000);
const seat = (uid, name) => ({ uid, name, avatar: 0, vip: false });

const asyncNew = (extra = {}) => ({
  gameId: 'oyun-tavla', size: 2, seed: 1, code: 'ASY234', private: true, host: A, status: 'waiting',
  seats: [seat(A, 'Ali')], uids: [A], rating: 1000, created: serverTimestamp(), beats: { [A]: serverTimestamp() },
  async: true, humans: 2, turn: 0, at: serverTimestamp(), expireAt: inDays(30), ...extra,
});
const asyncPlaying = (extra = {}) => ({
  ...asyncNew(), created: Timestamp.now(), at: Timestamp.now(), status: 'playing',
  seats: [seat(A, 'Ali'), seat(B, 'Bob')], uids: [A, B],
  beats: { [A]: Timestamp.fromMillis(Date.now() - 3600e3), [B]: Timestamp.fromMillis(Date.now() - 3600e3) }, ...extra,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-studio-core',
    firestore: { host, port: Number(port), rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(async () => { await env?.cleanup(); });
beforeEach(async () => { await env.clearFirestore(); });

describe('bulut anlık görüntüsü (cloud)', () => {
  const meta = (rev) => ({ rev, at: 1, device: 'Android', games: 2, levels: 10, xp: 50, coins: 9, hash: 'ab', ts: serverTimestamp() });
  it('yalnızca sahibi; rev tam 1 artar', async () => {
    await assertSucceeds(setDoc(doc(db(A), 'cloud', A), meta(1)));
    await assertFails(setDoc(doc(db(A), 'cloud', A), meta(3)));
    await assertSucceeds(setDoc(doc(db(A), 'cloud', A), meta(2)));
    await assertFails(getDoc(doc(db(B), 'cloud', A)));
    await assertFails(setDoc(doc(db(B), 'cloud', A), meta(3)));
    await assertSucceeds(setDoc(doc(db(A), 'cloud', A, 'blobs', 'oyun-tavla'), { v: '{}', ts: serverTimestamp() }));
    await assertFails(getDoc(doc(db(B), 'cloud', A, 'blobs', 'oyun-tavla')));
    await assertFails(setDoc(doc(db(A), 'cloud', A), { ...meta(3), extra: 1 }));
  });
});

describe('sıra bekletmeli maç (async)', () => {
  it('oluşturma: 30 günlük ömür yalnız async maçta', async () => {
    await assertSucceeds(setDoc(doc(db(A), 'matches', 'a1'), asyncNew()));
    await assertFails(setDoc(doc(db(A), 'matches', 'a2'), asyncNew({ expireAt: inDays(40) })));
    await assertFails(setDoc(doc(db(A), 'matches', 'a3'), asyncNew({ humans: 5 })));
    const { async: _a, humans: _h, turn: _t, at: _at, ...plain } = asyncNew();
    await assertFails(setDoc(doc(db(A), 'matches', 'a4'), plain));
  });

  it('kimse kopmuş rakibin yerine hamle yazamaz; kendi hamlesi 30 gün yaşar', async () => {
    await seed((s) => setDoc(doc(s, 'matches', 'a1'), asyncPlaying()));
    const mv = (n, seatNo, by) => ({ n, seat: seatNo, move: '1', by, ts: serverTimestamp(), expireAt: inDays(30) });
    await assertSucceeds(setDoc(doc(db(A), 'matches', 'a1', 'moves', '000000'), mv(0, 0, A)));
    await assertFails(setDoc(doc(db(A), 'matches', 'a1', 'moves', '000001'), mv(1, 1, A)));
    await assertSucceeds(setDoc(doc(db(B), 'matches', 'a1', 'moves', '000001'), mv(1, 1, B)));
  });

  it('sıra ve son hamle anı yalnız masadakilerce, async maçta yazılır', async () => {
    await seed(async (s) => {
      await setDoc(doc(s, 'matches', 'a1'), asyncPlaying());
      await setDoc(doc(s, 'matches', 'n1'), { ...asyncPlaying(), async: false });
    });
    await assertSucceeds(updateDoc(doc(db(A), 'matches', 'a1'), { turn: 1, at: serverTimestamp(), expireAt: inDays(30) }));
    await assertFails(updateDoc(doc(db(A), 'matches', 'a1'), { turn: 9 }));
    await assertFails(updateDoc(doc(db(C), 'matches', 'a1'), { turn: 0, at: serverTimestamp() }));
    await assertFails(updateDoc(doc(db(A), 'matches', 'n1'), { turn: 1, at: serverTimestamp() }));
  });

  it('kendi async maçlarını listeler, başkasınınkini listeleyemez', async () => {
    await seed((s) => setDoc(doc(s, 'matches', 'a1'), asyncPlaying()));
    const q = (u) => query(collection(db(u), 'matches'), where('uids', 'array-contains', u), where('async', '==', true),
      where('status', 'in', ['waiting', 'playing']));
    await assertSucceeds(getDocs(q(A)));
    await assertFails(getDocs(query(collection(db(C), 'matches'), where('async', '==', true))));
  });

  it('izleyici süren maçı ve hamleleri okur, yazamaz', async () => {
    await seed((s) => setDoc(doc(s, 'matches', 'a1'), asyncPlaying()));
    await assertSucceeds(getDoc(doc(db(C), 'matches', 'a1')));
    await assertSucceeds(getDocs(collection(db(C), 'matches', 'a1', 'moves')));
    await assertFails(setDoc(doc(db(C), 'matches', 'a1', 'moves', '000000'),
      { n: 0, seat: 0, move: '1', by: C, ts: serverTimestamp(), expireAt: inDays(1) }));
  });

  it('emoji tepkisi (e) masadakilerce yazılır', async () => {
    await seed((s) => setDoc(doc(s, 'matches', 'a1'), asyncPlaying()));
    const ev = (by, seatNo, kind, value) => ({ seat: seatNo, kind, value, to: -1, by, ts: serverTimestamp(), expireAt: inDays(30) });
    await assertSucceeds(addDoc(collection(db(A), 'matches', 'a1', 'events'), ev(A, 0, 'e', '👍')));
    await assertFails(addDoc(collection(db(C), 'matches', 'a1', 'events'), ev(C, 0, 'e', '👍')));
    await assertFails(addDoc(collection(db(A), 'matches', 'a1', 'events'), ev(A, 0, 'x', '👍')));
  });
});

describe('sıra bekletmeli davet', () => {
  it('arkadaş kind=a ile davet eder; tanımsız tür reddedilir', async () => {
    await seed((s) => setDoc(doc(s, 'users', B, 'friends', A), { at: Timestamp.now() }));
    const inv = (kind) => ({ from: A, name: 'Ali', avatar: 0, gameId: 'oyun-tavla', code: 'ASY234', at: Date.now(), ts: serverTimestamp(), kind });
    await assertSucceeds(addDoc(collection(db(A), 'users', B, 'invites'), inv('a')));
    await assertFails(addDoc(collection(db(A), 'users', B, 'invites'), inv('zz')));
    await assertFails(addDoc(collection(db(C), 'users', B, 'invites'), { ...inv('a'), from: C }));
  });
});

describe('bildirim belirteçleri (pushTokens)', () => {
  it('yalnızca sahibi; en çok 10 cihaz', async () => {
    const d = (n) => ({ tokens: Array.from({ length: n }, (_, i) => ({ t: `tok${i}`, lang: 'tr' })), ts: serverTimestamp() });
    await assertSucceeds(setDoc(doc(db(A), 'pushTokens', A), d(2)));
    await assertFails(setDoc(doc(db(A), 'pushTokens', A), d(11)));
    await assertFails(getDoc(doc(db(B), 'pushTokens', A)));
    await assertFails(setDoc(doc(db(B), 'pushTokens', A), d(1)));
    await assertFails(setDoc(doc(db(A), 'pushTokens', A), { ...d(1), extra: 1 }));
  });
});

describe('bağlı girişler (links, huaweiLinks)', () => {
  it('links yalnız sahibince okunur, kimse yazamaz; huaweiLinks kapalı', async () => {
    await seed((s) => setDoc(doc(s, 'links', A), { huawei: true }));
    await assertSucceeds(getDoc(doc(db(A), 'links', A)));
    await assertFails(getDoc(doc(db(B), 'links', A)));
    await assertFails(setDoc(doc(db(A), 'links', A), { huawei: true }));
    await assertFails(getDoc(doc(db(A), 'huaweiLinks', 'x')));
    await assertFails(setDoc(doc(db(A), 'huaweiLinks', 'x'), { uid: A }));
  });
});
