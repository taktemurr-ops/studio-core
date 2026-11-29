// Günün Bulmacası kuralları (daily/{tablo}/results/{uid}) — Firestore emülatörü.
// Çalıştırma: cd firebase && npm ci && npm test
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc, updateDoc, deleteDoc, serverTimestamp, collection, getDocs, query, orderBy } from 'firebase/firestore';

const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080').split(':');
let env;
const utcDay = (d = new Date()) => d.toISOString().slice(0, 10);
const shiftDay = (n) => utcDay(new Date(Date.now() + n * 86400000));
const today = utcDay();
const board = (day = today, game = 'oyun-sudoku') => `${game}_${day}`;
const timeResult = (o = {}) => {
  const r = { ms: 83000, moves: 41, score: 0, m: 't', name: 'HizliTilki42', avatar: 3, at: serverTimestamp(), ...o };
  if (!('k' in o)) r.k = r.m === 't' ? r.ms * 1000 + Math.min(r.moves, 999) : 1000000000 - r.score;
  return r;
};

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-studio-core',
    firestore: { host, port: Number(port), rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(async () => env?.cleanup());
beforeEach(async () => env.clearFirestore());

const db = (uid) => (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).firestore();

const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));

// Sonucu yalnızca sunucu (dailySubmit işlevi) yazar; doğrulama ayrıntıları
// functions/test ve test/functions.test.mjs'de.
describe('Günün Bulmacası: daily/{board}/results/{uid}', () => {
  test('istemci sonuç yazamaz (bugün, dün, dile bağlı tablo)', async () => {
    await assertFails(setDoc(doc(db('ali'), `daily/${board()}/results/ali`), timeResult()));
    await assertFails(setDoc(doc(db('ali'), `daily/${board(shiftDay(-1))}/results/ali`), timeResult()));
    await assertFails(setDoc(doc(db('ali'), `daily/${board(today, 'oyun-kelime-avi-tr')}/results/ali`), timeResult({ m: 's', score: 1250, ms: 60000 })));
  });

  test('sunucunun yazdığı sonuç: girişli herkes okur ve sıralar; değiştirilemez, silinemez', async () => {
    await seed((s) => setDoc(doc(s, `daily/${board()}/results/ali`), { ...timeResult(), at: new Date() }));
    await assertSucceeds(getDoc(doc(db('ayse'), `daily/${board()}/results/ali`)));
    await assertSucceeds(getDocs(query(collection(db('ayse'), `daily/${board()}/results`), orderBy('k'))));
    await assertFails(getDoc(doc(db(null), `daily/${board()}/results/ali`)));
    await assertFails(updateDoc(doc(db('ali'), `daily/${board()}/results/ali`), { ms: 1000 }));
    await assertFails(deleteDoc(doc(db('ali'), `daily/${board()}/results/ali`)));
  });
});
