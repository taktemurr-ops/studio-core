// Saf mantık testleri (emülatör gerekmez): kural kopyaları ve yeniden oynatma,
// tarih anahtarları, Elo, izinli sonuçlar, mağaza yanıtlarının yorumu,
// geri bildirim e-postası.
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { describe, it } from 'node:test';

const require = createRequire(import.meta.url);
const R = require('../lib/replay/rules.js');
const C = require('../lib/common.js');
const M = require('../lib/match.js');
const S = require('../lib/purchases/stores.js');
const F = require('../lib/feedback.js');

const cell = (i) => String(R.mv(-1, i));
const log = (moves, firstSeat = 0) => {
  // Sıra oyunlarında koltuk sırayla değişir.
  return moves.map((m, n) => ({ n, seat: (firstSeat + n) % 2, move: String(m) }));
};

describe('yeniden oynatma: XOX', () => {
  const rules = R.rulesFor('oyun-xox');
  it('çapraz üçlü kazanır', () => {
    const r = R.replay(rules, log([0, 1, 4, 2, 8].map(cell)));
    assert.deepEqual(r, { ok: true, winner: 0, plies: 5, over: true });
  });
  it('berabere biter', () => {
    // X: 0 1 5 6 8 ; O: 2 3 4 7
    const r = R.replay(rules, log([0, 2, 1, 3, 5, 4, 6, 7, 8].map(cell)));
    assert.equal(r.ok, true);
    assert.equal(r.winner, -1);
  });
  it('dolu kareye hamle, sırası olmayan koltuk, bitmiş oyuna hamle reddedilir', () => {
    assert.equal(R.replay(rules, log([0, 0].map(cell))).reason, 'illegal');
    assert.equal(R.replay(rules, [{ n: 0, seat: 1, move: cell(0) }]).reason, 'turn');
    assert.equal(R.replay(rules, log([0, 1, 4, 2, 8, 3].map(cell))).reason, 'after-end');
    assert.equal(R.replay(rules, [{ n: 1, seat: 0, move: cell(0) }]).reason, 'gap');
    assert.equal(R.replay(rules, log(['x'])).reason, 'format');
  });
  it('bitmemiş oyun: kazanan yok (-2)', () => {
    const r = R.replay(rules, log([0, 1].map(cell)));
    assert.equal(r.over, false);
  });
});

describe('yeniden oynatma: Dörtle (yerçekimi)', () => {
  const rules = R.rulesFor('oyun-dortle');
  const col = (c, s) => {
    // c sütununun en alttaki boş hücresi
    for (let r = 5; r >= 0; r--) if (s[r * 7 + c] < 0) return r * 7 + c;
    return -1;
  };
  it('dikey dörtlü; havada taş reddedilir', () => {
    const cells = new Array(42).fill(-1);
    const seq = [];
    for (const c of [0, 1, 0, 1, 0, 1, 0]) {
      const i = col(c, cells);
      cells[i] = seq.length % 2;
      seq.push(cell(i));
    }
    const r = R.replay(rules, log(seq));
    assert.equal(r.winner, 0);
    assert.equal(R.replay(rules, log([cell(0)])).reason, 'illegal');
  });
});

describe('yeniden oynatma: Reversi, Noktalar, Hex', () => {
  it('Reversi: açılış hamlesi yasal, rastgele kare yasa dışı; pas yalnızca hamle yokken', () => {
    const rules = R.rulesFor('oyun-reversi');
    // 8×8: koltuk 0'ın yasal açılışlarından biri (2,3) = 19
    const legal = rules.moves(rules.initial()).map(R.mvTo);
    assert.deepEqual(legal.sort((a, b) => a - b), [19, 26, 37, 44]);
    assert.equal(R.replay(rules, log([cell(19)])).ok, true);
    assert.equal(R.replay(rules, log([cell(0)])).reason, 'illegal');
    assert.equal(R.replay(rules, log([String(R.kPass)])).reason, 'illegal');
  });
  it('Noktalar ve kutular: kutuyu kapatan bir daha oynar', () => {
    const rules = R.rulesFor('oyun-noktalar-ve-kutular');
    // 4×4: kutu 0'ın kenarları: h(0,0)=0, h(0,1)=4, v(0,0)=20, v(1,0)=21
    const seq = [
      { n: 0, seat: 0, move: cell(0) },
      { n: 1, seat: 1, move: cell(4) },
      { n: 2, seat: 0, move: cell(20) },
      { n: 3, seat: 1, move: cell(21) }, // kutuyu kapattı
      { n: 4, seat: 1, move: cell(1) }, // yeniden 1'de
    ];
    assert.equal(R.replay(rules, seq).ok, true);
    assert.equal(R.replay(rules, [...seq.slice(0, 4), { n: 4, seat: 0, move: cell(1) }]).reason, 'turn');
  });
  it('Hex 9×9: üstten alta bağlayan koltuk 0 kazanır', () => {
    const rules = R.rulesFor('oyun-hex');
    const seq = [];
    for (let r = 0; r < 9; r++) {
      seq.push(cell(r * 9));
      if (r < 8) seq.push(cell(r * 9 + 8));
    }
    const res = R.replay(rules, log(seq));
    assert.equal(res.ok, true);
    assert.equal(res.winner, 0);
  });
  it('kopyası olmayan oyun: null (değişmez denetimi)', () => {
    assert.equal(R.rulesFor('oyun-okey'), null);
  });
});

describe('tarih anahtarları (istemcideki DateKeys ile aynı)', () => {
  it('ISO hafta', () => {
    assert.equal(C.weekKey(new Date('2026-11-29T12:00:00Z')), '2026-W48');
    assert.equal(C.weekKey(new Date('2027-01-01T12:00:00Z')), '2026-W53');
    assert.equal(C.weekKey(new Date('2026-01-01T12:00:00Z')), '2026-W01');
    assert.equal(C.weekKey(new Date('2024-12-30T12:00:00Z')), '2025-W01');
  });
  it('yerel saat payı: dün, bugün, yarın', () => {
    const d = C.nearDays(new Date('2026-11-29T23:30:00Z'));
    assert.deepEqual([...d], ['2026-11-28', '2026-11-29', '2026-11-30']);
  });
});

describe('lig puanı', () => {
  it('Elo istemcidekiyle aynı', () => {
    assert.equal(M.eloUpdate(1000, 1000, 1), 1012);
    assert.equal(M.eloUpdate(1000, 1000, 0), 988);
    assert.equal(M.eloUpdate(1200, 1000, 0.5), 1194);
  });
  it('izinli sonuçlar: tek kişilik ve eşli', () => {
    assert.deepEqual([...M.allowedOutcomes(1, 1, 2)].sort(), [0, 1]);
    assert.deepEqual([...M.allowedOutcomes(0, 1, 2)], [0]);
    assert.deepEqual([...M.allowedOutcomes(-1, 0, 2)].sort(), [0, 0.5]);
    assert.ok(M.allowedOutcomes(0, 2, 4).has(1)); // ortak kazandı
    assert.ok(!M.allowedOutcomes(0, 1, 4).has(1));
  });
});

const fake = (status, body) => async () => ({ status, json: async () => body });
const rec = (o = {}) => ({ platform: 'google', pkg: 'com.ornek.kart', productId: 'remove_ads', token: 'tok', ...o });

describe('mağaza yanıtları', () => {
  const tok = async () => 'at';
  it('Google: purchaseState', async () => {
    assert.equal((await S.google(rec(), fake(200, { purchaseState: 0, orderId: 'GPA.1' }), tok)).state, 'valid');
    assert.equal((await S.google(rec(), fake(200, { purchaseState: 1 }), tok)).state, 'refunded');
    assert.equal((await S.google(rec(), fake(200, { purchaseState: 2 }), tok)).state, 'pending');
    assert.equal((await S.google(rec(), fake(404, {}), tok)).state, 'invalid');
    await assert.rejects(S.google(rec(), fake(503, {}), tok));
  });
  it('Apple: paket/ürün eşleşmesi ve iade tarihi', () => {
    const r = rec({ platform: 'apple', pkg: 'com.ornek.kart', token: '2000000123' });
    assert.equal(S.appleState({ bundleId: 'com.ornek.kart', productId: 'remove_ads', transactionId: '2000000123' }, r).state, 'valid');
    assert.equal(S.appleState({ bundleId: 'com.ornek.kart', productId: 'remove_ads', revocationDate: 1 }, r).state, 'refunded');
    assert.equal(S.appleState({ bundleId: 'com.baska', productId: 'remove_ads' }, r).state, 'invalid');
  });
  it('Huawei: purchaseTokenData içindeki durum', async () => {
    const env = { HUAWEI_CLIENT_ID: 'id', HUAWEI_CLIENT_SECRET: 's' };
    const http = async (url) => url.includes('oauth')
      ? { status: 200, json: async () => ({ access_token: 'x' }) }
      : { status: 200, json: async () => ({ responseCode: '0', purchaseTokenData: JSON.stringify({ purchaseState: http.ps, productId: 'remove_ads', packageName: 'com.ornek.kart' }) }) };
    http.ps = 0;
    assert.equal((await S.huawei(rec({ platform: 'huawei' }), env, http)).state, 'valid');
    http.ps = 2;
    assert.equal((await S.huawei(rec({ platform: 'huawei' }), env, http)).state, 'refunded');
    await assert.rejects(S.huawei(rec({ platform: 'huawei' }), { HUAWEI_CLIENT_ID: 'id', HUAWEI_CLIENT_SECRET: '-' }, http), S.ConfigMissing);
  });
  it('Samsung: status success/cancel, alan adı harf duyarsız', async () => {
    const ok = { Status: 'success', ItemId: 'remove_ads', PackageName: 'com.ornek.kart', OrderId: 'S1' };
    assert.equal((await S.samsung(rec({ platform: 'samsung' }), fake(200, ok))).state, 'valid');
    assert.equal((await S.samsung(rec({ platform: 'samsung' }), fake(200, { ...ok, Status: 'cancel', CancelDate: '2026' }))).state, 'refunded');
    assert.equal((await S.samsung(rec({ platform: 'samsung' }), fake(200, { ...ok, ItemId: 'coins_large' }))).state, 'invalid');
    assert.equal((await S.samsung(rec({ platform: 'samsung' }), fake(200, { status: 'fail' }))).state, 'invalid');
  });
  it('Amazon: RVS cancelDate ve kullanıcı kimliği', async () => {
    const env = { AMAZON_SHARED_SECRET: 'sec' };
    const r = rec({ platform: 'amazon', userId: 'amzn1.account.X' });
    assert.equal((await S.amazon(r, env, fake(200, { productId: 'remove_ads', cancelDate: null }))).state, 'valid');
    assert.equal((await S.amazon(r, env, fake(200, { productId: 'remove_ads', cancelDate: 1700000000000 }))).state, 'refunded');
    assert.equal((await S.amazon(r, env, fake(400, {}))).state, 'invalid');
    assert.equal((await S.amazon({ ...r, userId: undefined }, env, fake(200, {}))).state, 'invalid');
  });
});

describe('geri bildirim e-postası', () => {
  const d = { uid: 'u1', kind: 'bug', title: 'Kart\\ntakıldı', body: 'Üçüncü elde.', app: 'Kart Oyunları', appId: 'com.ornek.kart', lang: 'tr', device: { version: '1.2.0', os: 'android 15' } };
  it('konu "[Merkez] [Tür] Başlık"; Reply-To yalnızca geçerli e-posta varsa', () => {
    const m = F.buildMail({ ...d, title: 'Kart\ntakıldı' }, 'gelistirici@example.org');
    assert.equal(m.subject, '[Kart Oyunları] [Hata] Kart takıldı');
    assert.equal(m.replyTo, undefined);
    assert.match(m.text, /version: 1\.2\.0/);
    const m2 = F.buildMail({ ...d, kind: 'idea', email: 'oyuncu@example.com' }, 'gelistirici@example.org');
    assert.equal(m2.replyTo, 'oyuncu@example.com');
    assert.match(m2.subject, /\[Öneri\]/);
    assert.equal(F.buildMail({ ...d, email: 'a@b' }, 'x@y.org').replyTo, undefined);
  });
  it('çocuk merkezi: yanıt adresi kullanılmaz; ekran görüntüsü ek olur', () => {
    const m = F.buildMail({ ...d, kind: 'complaint', kids: true, email: 'e@example.com', shot: Buffer.from('jpg').toString('base64') }, 'x@y.org');
    assert.equal(m.replyTo, undefined);
    assert.equal(m.attachments.length, 1);
    assert.match(m.subject, /\[Şikâyet\]/);
  });
});

describe('sıra bekletmeli maç bildirimi', () => {
  const P = require('../lib/push.js');
  const seats = [{ uid: 'a', name: 'Ali' }, { uid: 'b', name: 'Bora' }, { uid: '', name: '' }];
  const m = (turn, extra = {}) => ({ async: true, status: 'playing', turn, seats, gameId: 'oyun-tavla', ...extra });
  it('sıra insana geçince o oyuncuya; bota, aynı sıraya, async olmayana gitmez', () => {
    assert.deepEqual(P.turnChange('m1', m(0), m(1)), { uid: 'b', matchId: 'm1', gameId: 'oyun-tavla', rival: 'Ali' });
    assert.equal(P.turnChange('m1', m(1), m(2)), null);
    assert.equal(P.turnChange('m1', m(1), m(1)), null);
    assert.equal(P.turnChange('m1', m(0), m(1, { async: false })), null);
    assert.equal(P.turnChange('m1', m(0), m(1, { status: 'done' })), null);
    assert.equal(P.turnChange('m1', m(0, { status: 'waiting' }), m(0)).uid, 'a');
  });
  it('metin: Türkçe ve diğer diller', () => {
    assert.equal(P.turnText('tr', 'Ali').title, 'Sıra sende');
    assert.equal(P.turnText('de', '').body, 'Your opponent has played.');
  });
});

describe('HUAWEI ID jetonu', () => {
  const H = require('../lib/huawei_auth.js');
  it('yalnız bu uygulamanın, süresi geçmemiş jetonu kabul edilir', () => {
    const now = 1_800_000_000;
    assert.equal(H.claimsOk({ sub: 'abc_1', aud: '111', exp: now + 60 }, ['111'], now), true);
    assert.equal(H.claimsOk({ sub: 'abc_1', aud: '222', exp: now + 60 }, ['111'], now), false);
    assert.equal(H.claimsOk({ sub: 'abc_1', aud: '111', exp: now - 1 }, ['111'], now), false);
    assert.equal(H.claimsOk({ sub: '../x', aud: '111', exp: now + 60 }, ['111'], now), false);
    assert.equal(H.claimsOk(null, ['111'], now), false);
  });
});

describe('Köylüler ve Gölgeler: sunucu dağıtım sırası', () => {
  const G = require('../lib/golge.js');
  it('her zaman 0..11 permütasyonu; kriptografik kaynak yerine sahte kaynakla belirlenimci', () => {
    for (let k = 0; k < 200; k++) {
      const o = G.shuffledOrder();
      assert.equal(o.length, 12);
      assert.deepEqual([...o].sort((a, b) => a - b), Array.from({ length: 12 }, (_, i) => i));
    }
    let x = 7;
    const fake = (m) => (x = (x * 1103515245 + 12345) % 2147483648) % m;
    const a = G.shuffledOrder(12, fake);
    x = 7;
    assert.deepEqual(G.shuffledOrder(12, fake), a);
  });
  it('dağılım düzgün: her koltuk her sıraya yaklaşık eşit düşer', () => {
    const N = 12000;
    const first = new Array(12).fill(0);
    for (let k = 0; k < N; k++) first[G.shuffledOrder()[0]]++;
    for (const c of first) assert.ok(Math.abs(c - N / 12) < N / 12 * 0.2, `sayım ${c}`);
  });
});

describe('Köylüler ve Gölgeler: sunucudaki oyun (gizli roller)', () => {
  const G = require('../lib/golge.js');
  const { R: RO } = G;
  // Basit belirlenimci kaynak (botların seçimi).
  const lcg = (seed) => {
    let x = seed;
    return (m) => (x = (x * 1103515245 + 12345) % 2147483648) % m;
  };

  it('dağıtım parti-motoru GolgeGame.deal ile aynı (ortak örnek)', () => {
    // parti-motoru test/golge_private_test.dart aynı örneği denetler.
    assert.deepEqual(G.dealRoles(6, [11, 3, 7, 0, 9, 1, 5, 10, 2, 8, 6, 4]), [RO.ebe, RO.falci, RO.koylu, RO.golge, RO.koylu, RO.koylu]);
    for (let n = 5; n <= 12; n++) {
      const r = G.dealRoles(n, G.shuffledOrder());
      assert.equal(r.length, n);
      assert.equal(r.filter((x) => x === RO.golge).length, n <= 6 ? 1 : n <= 9 ? 2 : 3);
      assert.equal(r.filter((x) => x === RO.ebe).length, 1);
    }
  });

  it('herkese açık özet canlıların rolünü içermez; ölenin ve bitişte herkesin rolü açılır', () => {
    const g = G.newState([RO.ebe, RO.falci, RO.koylu, RO.golge, RO.koylu, RO.koylu]);
    const pub = G.publicView(g);
    assert.deepEqual(pub.rv, {});
    assert.equal(JSON.stringify(pub).includes('roles'), false);
    assert.equal(G.nightAct(g, 3, 2), true); // gölge 2'yi seçer
    assert.equal(G.nightAct(g, 1, 3), true); // falcı 3'e bakar: gölge
    assert.equal(G.nightAct(g, 0, 4), true); // ebe 4'ü korur
    assert.equal(g.phase, 'day');
    const p2 = G.publicView(g);
    assert.deepEqual(p2.rv, { 2: RO.koylu });
    assert.deepEqual(p2.al, [1, 1, 0, 1, 1, 1]);
    assert.deepEqual(p2.ev, [['dawn', 2, 1]]);
    // Gündüz: 3 dışarı → köy kazanır, bütün roller açılır.
    for (const s of [0, 1, 4, 5]) G.vote(g, s, 3);
    G.vote(g, 3, 0);
    assert.equal(g.phase, 'over');
    assert.equal(g.winner, 0);
    assert.deepEqual(Object.keys(G.publicView(g).rv).length, 6);
  });

  it('özel bilgi: köylü yalnız rolünü, gölge ortaklarını ve seçimlerini, falcı yalnız kendi sorgusunu, ebe dün korduğunu görür', () => {
    const roles = [RO.golge, RO.golge, RO.falci, RO.ebe, RO.koylu, RO.koylu, RO.avci, RO.koylu];
    const g = G.newState(roles);
    G.nightAct(g, 0, 4);
    G.nightAct(g, 2, 1); // falcı 1'e baktı: gölge
    const kv = G.privateView(g, 5);
    assert.deepEqual(Object.keys(kv).sort(), ['acted', 'night', 'ph', 'role', 'seat']);
    assert.equal(kv.role, RO.koylu);
    const gv = G.privateView(g, 1);
    assert.deepEqual(gv.mates, [0]);
    assert.deepEqual(gv.picks, [[0, 4]]);
    assert.equal(gv.acted, false);
    const fv = G.privateView(g, 2);
    assert.deepEqual(fv.seen, [[1, true]]);
    assert.equal(fv.acted, true);
    assert.equal(fv.mates, undefined);
    assert.equal(G.privateView(g, 3).lastHealed, -1);
    // Gece biter: ebe 4'ü korudu, kimse ölmedi.
    G.nightAct(g, 1, 4);
    G.nightAct(g, 3, 4);
    assert.equal(g.phase, 'day');
    assert.deepEqual(g.log, [['saved', 4, 1], ['dawn', -1, 1]]);
    assert.equal(G.privateView(g, 3).lastHealed, 4);
    assert.deepEqual(G.privateView(g, 1).picks, [], 'gündüz gece seçimleri gösterilmez');
    // Ebe aynı kişiyi art arda koruyamaz.
    assert.equal(G.nightTargets(g, 3).includes(4), false);
  });

  it('avcı, deli ve muhtarın çift oyu', () => {
    // 10 kişi: 0,1,2 gölge; 3 ebe; 4 falcı; 5 avcı; 6 deli; 7 muhtar; 8,9 köylü
    const roles = [1, 1, 1, 2, 3, 4, 5, 6, 0, 0];
    const g = G.newState(roles);
    for (const s of [0, 1, 2]) G.nightAct(g, s, 5);
    G.nightAct(g, 3, 8);
    G.nightAct(g, 4, 0);
    assert.equal(g.phase, 'hunter');
    assert.equal(g.hunter, 5);
    assert.equal(G.publicView(g).rv[5], RO.avci);
    assert.equal(G.shoot(g, 4, 0), false, 'yalnız avcı atar');
    assert.equal(G.shoot(g, 5, 0), true);
    assert.equal(g.phase, 'day');
    // Muhtarın oyu iki sayılır: 7→9 (2) / 8→1 (1) / diğerleri çekimser değil
    G.vote(g, 7, 9);
    G.vote(g, 8, 1);
    assert.deepEqual([...G.tally(g).entries()].sort(), [[1, 1], [9, 2]]);
    assert.equal(G.voteLeader(g), 9);
    // Deli oylamayla çıkarsa tek başına kazanır.
    const d = G.newState([1, 2, 3, 0, 0, 0, 0, 5]);
    for (const [s, t] of [[0, 3], [1, 4], [2, 0]]) G.nightAct(d, s, t);
    for (const s of [0, 1, 2, 4, 5, 6]) G.vote(d, s, 7);
    G.vote(d, 7, 0);
    assert.equal(d.phase, 'over');
    assert.equal(d.winner, 2);
  });

  it('botlar gece hemen oynar; gündüz yalnız tick ile, bekleme sonrası ve istek başına bir oy', () => {
    const g = G.newState([RO.ebe, RO.falci, RO.koylu, RO.golge, RO.koylu, RO.koylu], 0);
    const bots = (s) => s >= 1; // 0 insan (ebe)
    assert.equal(G.playBots(g, bots, false, 0, lcg(1)), true);
    assert.equal(g.phase, 'night', 'ebe (insan) daha seçmedi');
    assert.deepEqual(G.needsNight(g, 0), true);
    G.nightAct(g, 0, 0, 100);
    G.playBots(g, bots, false, 100, lcg(1));
    assert.ok(g.phase === 'day' || g.phase === 'over');
    if (g.phase !== 'day') return;
    const before = g.votes.length;
    assert.equal(G.playBots(g, bots, false, 100_000, lcg(1)), false, 'tick olmadan gündüz oy yok');
    assert.equal(G.playBots(g, bots, true, 100 + G.DAY_WAIT_MS - 1, lcg(1)), false, 'bekleme bitmedi');
    assert.equal(G.playBots(g, bots, true, 100 + G.DAY_WAIT_MS, lcg(1)), true);
    assert.equal(g.votes.length, before + 1);
  });

  it('rastgele bot masaları her zaman biter; hiçbir evrede canlıların rolü özete sızmaz', () => {
    for (let k = 0; k < 300; k++) {
      const n = 5 + (k % 8);
      const rnd = lcg(k + 3);
      const g = G.newState(G.dealRoles(n, G.shuffledOrder(12, rnd)), 0);
      let t = 0;
      for (let step = 0; step < 2000 && g.phase !== 'over'; step++) {
        t += 5000;
        G.playBots(g, () => true, true, t, rnd);
        const pub = G.publicView(g);
        if (g.phase !== 'over') for (const s of Object.keys(pub.rv)) assert.equal(g.alive[Number(s)], false);
      }
      assert.equal(g.phase, 'over', `masa ${k} bitmedi`);
      assert.ok([0, 1, 2].includes(g.winner));
    }
  });

  it('kopmuş koltuk: kalp atışı yok, 0 ya da 40 sn\'den eski', () => {
    const now = 1_000_000;
    assert.equal(G.droppedSeat({ uid: '' }, {}, now), false, 'bot koltuğu kopmuş sayılmaz');
    assert.equal(G.droppedSeat({ uid: 'a' }, {}, now), true);
    assert.equal(G.droppedSeat({ uid: 'a' }, { a: 0 }, now), true);
    assert.equal(G.droppedSeat({ uid: 'a' }, { a: now - 41_000 }, now), true);
    assert.equal(G.droppedSeat({ uid: 'a' }, { a: now - 5_000 }, now), false);
  });
});
