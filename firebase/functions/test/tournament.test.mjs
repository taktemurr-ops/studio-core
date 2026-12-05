// Ödüllü turnuva: saf mantık (emülatör gerekmez). Dönem sınırları, havuz
// etiketi, maç denetimi, puan, sıralama (Buchholz), ödül bantları.
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { describe, it } from 'node:test';

const require = createRequire(import.meta.url);
const T = require('../lib/tournament.js');

const H = 3600_000;
const D = 24 * H;

describe('turnuva dönemleri', () => {
  it('günlük: Türkiye saatiyle gece yarısından gece yarısına', () => {
    // 2026-12-05 00:30 TR = 2026-12-04 21:30 UTC
    const now = Date.UTC(2026, 11, 4, 21, 30);
    const p = T.periodOf('d', now, 180);
    assert.equal(p.key, '2026-12-05');
    assert.equal(p.start, Date.UTC(2026, 11, 4, 21, 0));
    assert.equal(p.end - p.start, D);
    // Bir önceki an önceki günde.
    assert.equal(T.periodOf('d', p.start - 1, 180).key, '2026-12-04');
  });
  it('haftalık: pazartesi başlar, ISO hafta anahtarı', () => {
    // 2026-12-05 Cumartesi; hafta 2026-11-30 Pazartesi başlar (W49).
    const now = Date.UTC(2026, 11, 5, 12);
    const p = T.periodOf('w', now, 180);
    assert.equal(p.key, '2026-W49');
    assert.equal(p.start, Date.UTC(2026, 10, 29, 21, 0));
    assert.equal(p.end - p.start, 7 * D);
    assert.equal(T.periodOf('w', p.end + 1, 180).key, '2026-W50');
  });
  it('turnuva kimliği biçimi ve sezon', () => {
    const id = T.tournamentId('d', '2026-12-05', 'oyun-101-okey');
    assert.equal(id, 'd_2026-12-05_oyun-101-okey');
    assert.ok(T.TID.test(id));
    assert.ok(T.TID.test('w_2026-W49_oyun-batak'));
    assert.ok(!T.TID.test('x_2026-12-05_oyun-batak'));
    assert.ok(!T.TID.test('d_2026-12-05_../users'));
    assert.equal(T.seasonKey(Date.UTC(2026, 11, 31, 21, 0), 180), '2026-12');
  });
});

describe('havuz etiketi', () => {
  it('kararlı, kısa, sürüm alanına sığar', () => {
    const tag = T.poolTag('w_2026-W49_oyun-101-okey');
    assert.equal(tag, T.poolTag('w_2026-W49_oyun-101-okey'));
    assert.notEqual(tag, T.poolTag('w_2026-W50_oyun-101-okey'));
    assert.ok(tag.length <= 7 && /^[0-9a-z]+$/.test(tag));
    const v = `12.345~t${tag}`;
    assert.ok(v.length <= 32);
    assert.equal(T.poolOf(v), tag);
    assert.equal(T.poolOf('12.3'), null);
    assert.equal(T.poolOf('12.3~t'), null);
  });
});

describe('turnuva maçı denetimi', () => {
  const tid = 'd_2026-12-05_oyun-pisti';
  const t = { gameId: 'oyun-pisti', seats: 2, start: 1000 * H, end: 1024 * H, tag: T.poolTag(tid), status: 'open' };
  const m = {
    gameId: 'oyun-pisti', size: 2, private: false, v: `3.1~t${T.poolTag(tid)}`, created: 1001 * H,
    uids: ['a', 'b'], seats: [{ uid: 'a' }, { uid: 'b' }],
  };
  it('uygun maç geçer', () => assert.equal(T.checkMatch(t, m, 'a'), null));
  it('havuz dışı, özel, başka oyun, süre dışı, botlu tek kişi reddedilir', () => {
    assert.equal(T.checkMatch(t, { ...m, v: '3.1' }, 'a'), 'pool');
    assert.equal(T.checkMatch(t, { ...m, private: true }, 'a'), 'private');
    assert.equal(T.checkMatch(t, { ...m, gameId: 'oyun-batak' }, 'a'), 'game');
    assert.equal(T.checkMatch(t, { ...m, size: 4 }, 'a'), 'size');
    assert.equal(T.checkMatch(t, { ...m, created: 1025 * H }, 'a'), 'time');
    assert.equal(T.checkMatch(t, { ...m, created: 990 * H }, 'a'), 'time');
    assert.equal(T.checkMatch(t, { ...m, seats: [{ uid: 'a' }, { uid: '' }] }, 'a'), 'humans');
    assert.equal(T.checkMatch(t, m, 'c'), 'member');
    assert.equal(T.checkMatch({ ...t, status: 'done' }, m, 'a'), 'closed');
  });
});

describe('puan ve sıralama', () => {
  const r = T.DEFAULT_RULES.d;
  it('galibiyet 3+1, beraberlik 1+1, yenilgi 0+1; masadan kaçan katılım puanı alamaz', () => {
    assert.equal(T.matchPoints(r, 1, false), 4);
    assert.equal(T.matchPoints(r, 0.5, false), 2);
    assert.equal(T.matchPoints(r, 0, false), 1);
    assert.equal(T.matchPoints(r, 0, true), 0);
  });
  const row = (uid, pts, w, n, at = 0, bh = 0) => ({ uid, name: uid, avatar: 0, pts, w, d: 0, l: n - w, n, at, bh });
  it('eşit puanda galibiyet, sonra Buchholz, sonra az maç, sonra erken kayıt', () => {
    const s = T.standings([row('a', 10, 2, 5), row('b', 10, 3, 5), row('c', 12, 3, 6), row('d', 10, 2, 5, 0, 9), row('e', 10, 2, 4, 5), row('f', 10, 2, 4, 1)]);
    assert.deepEqual(s.map((x) => x.uid), ['c', 'b', 'd', 'f', 'e', 'a']);
  });
  it('Buchholz rakip puanlarını karşılaşma sayısıyla toplar', () => {
    const pts = { x: 5, y: 2 };
    assert.equal(T.buchholz({ x: 2, y: 1, z: 1 }, (u) => pts[u] ?? 0), 12);
  });
});

describe('ödül bantları (yalnız oyun içi, parasal değeri yok)', () => {
  const r = T.DEFAULT_RULES.d;
  const rows = [];
  for (let i = 0; i < 40; i++) rows.push({ uid: `u${i}`, name: '', avatar: 0, pts: 100 - i, w: 1, d: 0, l: 0, n: 5, at: i, bh: 0 });
  rows.push({ uid: 'few', name: '', avatar: 0, pts: 500, w: 2, d: 0, l: 0, n: 2, at: 0, bh: 0 }); // en az maç şartı yok
  rows.push({ uid: 'zero', name: '', avatar: 0, pts: 0, w: 0, d: 0, l: 3, n: 3, at: 0, bh: 0 });
  const list = T.awards(T.standings(rows), T.prizesFor('d'), r);
  const by = Object.fromEntries(list.map((a) => [a.uid, a]));
  it('ilk üç: altın/gümüş/bronz; unvan ve kozmetik yalnız birinciye/ilk üçe', () => {
    assert.equal(by.u0.rank, 1);
    assert.equal(by.u0.prize.badge, 'gold');
    assert.equal(by.u0.prize.title, 'title_daily_champion');
    assert.equal(by.u1.prize.badge, 'silver');
    assert.equal(by.u2.prize.badge, 'bronze');
  });
  it('ilk %10 (40 uygun oyuncu → ilk 4) sonra katılım rozeti', () => {
    assert.equal(by.u3.prize.badge, 'top10');
    assert.equal(by.u4.prize.badge, 'finisher');
    assert.equal(by.u39.prize.badge, 'finisher');
  });
  it('en az maç ve pozitif puan şartı', () => {
    assert.equal(by.few, undefined);
    assert.equal(by.zero, undefined);
    assert.equal(list.length, 40);
  });
  it('hiçbir ödül jeton/para/şans içermez', () => {
    for (const k of ['d', 'w']) {
      for (const p of T.prizesFor(k)) {
        const keys = Object.keys(p).sort();
        for (const key of keys) assert.ok(['badge', 'cosmetic', 'from', 'pct', 'season', 'title', 'to'].includes(key), key);
        assert.ok(!/coin|gem|cash|money|jeton|lottery|random/i.test(JSON.stringify(p)));
      }
    }
  });
  it('varsayılan oyunlar: 101 Okey, Batak, Pişti', () => {
    assert.deepEqual(T.DEFAULT_GAMES.map((g) => g.gameId), ['oyun-101-okey', 'oyun-batak', 'oyun-pisti']);
  });
});
