// Sosyal katmanın mantığı: davet bağlantısı, bulut çakışma kararı, KVKK
// dışa aktarma, hesap bağlama (bellek arka ucu), sıra bekletmeli maç,
// izleyici, güvenli iletişim süzgeci ve 33 dil metinleri.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/core/strings.dart';
import 'package:studio_core/online/online.dart';
import 'package:studio_core/online/online_service.dart';
import 'package:studio_core/online/social.dart';
import 'package:studio_core/online/push.dart';
import 'package:studio_core/online/server_api.dart';
import 'package:studio_core/online/social_texts.dart';

String save({int levels = 0, int xp = 0, int coins = 0}) => jsonEncode({'completedLevels': levels, 'totalXp': xp, 'coins': coins});

void main() {
  group('davet bağlantısı', () {
    test('kur ve çöz: masa, sıra bekletmeli, arkadaş', () {
      const t = InviteLink(LinkTarget.table, 'oyun-tavla', 'ABC234');
      expect(t.url('https://ornek.web.app/', pkg: '', ios: ''), 'https://ornek.web.app/m/oyun-tavla/ABC234');
      expect(t.url('https://o.web.app', pkg: 'com.gamestudio100.merkez_masa', ios: '123456789'),
          'https://o.web.app/m/oyun-tavla/ABC234?p=com.gamestudio100.merkez_masa&i=123456789');
      expect(t.url('https://o.web.app', pkg: 'kötü paket', ios: 'x'), 'https://o.web.app/m/oyun-tavla/ABC234');
      expect(InviteLink.parse('https://o.web.app/m/oyun-tavla/ABC234?p=com.a.b'), t);
      StoreIds.androidPackage = '';
      StoreIds.deriveFrom('merkez-kart-oyunlari');
      expect(StoreIds.androidPackage, 'com.gamestudio100.merkez_kart_oyunlari');
      StoreIds.androidPackage = '';
      expect(InviteLink.parse(t.url('https://ornek.web.app', pkg: '', ios: '')), t);
      expect(InviteLink.parse('/a/oyun-satranc/xyz789')!.target, LinkTarget.async);
      expect(InviteLink.parse('/a/oyun-satranc/xyz789')!.code, 'XYZ789');
      expect(InviteLink.parse('Gel oyna: https://x.web.app/f/kod234 !')!, const InviteLink(LinkTarget.friend, '', 'KOD234'));
      expect(InviteLink.parse('https://x.web.app/m/Oyun/AB'), isNull);
      expect(InviteLink.parse('merhaba'), isNull);
      expect(InviteLink.parse(null), isNull);
      expect(t.url('', pkg: '', ios: ''), '');
    });
    test('alan adı: tanım yoksa kapalı', () {
      expect(linkBase(override: '', projectId: ''), '');
      expect(linkBase(override: '', projectId: 'demo'), 'https://demo.web.app');
      expect(linkBase(override: 'https://a.b', projectId: 'demo'), 'https://a.b');
    });
    test('WhatsApp adresi metni kodlar', () {
      expect(whatsAppUri('a b&c').toString(), 'https://wa.me/?text=a+b%26c');
    });
  });

  group('bulut çakışma kararı', () {
    final a = {'oyun-a': save(levels: 3, xp: 40)};
    final b = {'oyun-a': save(levels: 9, xp: 400)};
    test('özet ve parmak izi', () {
      final m = summarize({...a, 'oyun-b': save(levels: 2, coins: 5)}, device: 'X');
      expect((m.games, m.levels, m.xp, m.coins), (2, 5, 40, 5));
      expect(blobHash(a), blobHash(Map.of(a)));
      expect(blobHash(a), isNot(blobHash(b)));
      // FNV-1a 64 bilinen değerleri (web'de de aynı olmalı).
      expect(blobHash(const {}), 'cbf29ce484222325');
      expect(blobHash(const {'a': 'b'}), 'ab40d8820d408229');
      expect(summarize({'bozuk': '{'}, device: 'X').games, 1);
    });
    test('kararlar', () {
      final la = summarize(a, device: 'tel');
      final cb = summarize(b, device: 'tablet', rev: 4);
      expect(decideCloud(local: la, cloud: null, lastRev: 0, lastHash: ''), CloudDecision.upload);
      expect(decideCloud(local: summarize({}, device: 'x'), cloud: null, lastRev: 0, lastHash: ''), CloudDecision.upToDate);
      // Yalnız bulut değişti (tablette oynandı): indir.
      expect(decideCloud(local: la, cloud: cb, lastRev: 3, lastHash: la.hash), CloudDecision.download);
      // Yalnız bu cihaz değişti: yükle.
      expect(decideCloud(local: la, cloud: cb, lastRev: 4, lastHash: 'eski'), CloudDecision.upload);
      // İkisi de değişti: sor.
      expect(decideCloud(local: la, cloud: cb, lastRev: 3, lastHash: 'eski'), CloudDecision.conflict);
      // Yeni cihaz, ilerleme yok: buluttan al.
      expect(decideCloud(local: summarize({'oyun-a': save()}, device: 'y'), cloud: cb, lastRev: 0, lastHash: ''), CloudDecision.download);
      // Aynı içerik: bir şey yapma.
      expect(decideCloud(local: summarize(b, device: 'y'), cloud: cb, lastRev: 0, lastHash: 'x'), CloudDecision.upToDate);
      expect(suggestCloud(la, cb), isTrue);
      expect(suggestCloud(cb, la), isFalse);
    });
  });

  test('KVKK dışa aktarma: okunur JSON, kayıtlar çözülmüş', () {
    final j = jsonDecode(buildDataExport(
      profile: {'name': 'Ali'},
      friends: [
        {'uid': 'b', 'name': 'Bob'}
      ],
      cloudSaves: {'oyun-a': save(levels: 2)},
      deviceSaves: {'oyun-a': 'ham'},
      linked: ['email'],
      atMs: 0,
    )) as Map<String, dynamic>;
    expect(j['format'], 'studio-data-export/1');
    expect(j['exportedAt'], '1970-01-01T00:00:00.000Z');
    expect(j['cloudSaves']['oyun-a']['completedLevels'], 2);
    expect(j['deviceSaves']['oyun-a'], 'ham');
    expect(j['linkedSignIns'], ['email']);
  });

  group('hesap bağlama ve bulut (bellek arka ucu)', () {
    test('anonim hesap e-postaya bağlanır; yeni cihaz aynı hesaba girer, bulut kaydını alır', () async {
      final server = MemoryServer();
      final phone = MemoryBackend(server, 'tel');
      await phone.signIn();
      expect(await phone.link(LinkKind.email, email: 'a@b.c', password: '123'), LinkResult.badCredentials);
      expect(await phone.link(LinkKind.email, email: 'A@b.c', password: '123456'), LinkResult.linked);
      expect(phone.linked, {LinkKind.email});
      final meta = summarize({'oyun-a': save(levels: 5)}, device: 'tel', at: 1);
      expect(await phone.saveCloud(meta, {'oyun-a': save(levels: 5)}, expectRev: 0), isTrue);
      // Arada başka cihaz yazdıysa (sürüm farklı) yazmaz.
      expect(await phone.saveCloud(meta, {}, expectRev: 0), isFalse);

      final tablet = MemoryBackend(server, 'tablet');
      await tablet.signIn();
      expect(await tablet.link(LinkKind.email, email: 'a@b.c', password: '123456'), LinkResult.inUse);
      expect(await tablet.signInWith(LinkKind.email, email: 'a@b.c', password: 'yanlis1'), LinkResult.badCredentials);
      expect(await tablet.signInWith(LinkKind.email, email: 'a@b.c', password: '123456'), LinkResult.switched);
      expect(tablet.uid, 'tel');
      expect((await tablet.cloudMeta())!.rev, 1);
      expect(jsonDecode((await tablet.loadCloud())['oyun-a']!)['completedLevels'], 5);
      await tablet.deleteCloud();
      expect(await phone.cloudMeta(), isNull);
    });

    test('verimi indir: profil, arkadaş, bulut, bağlı giriş', () async {
      final server = MemoryServer();
      final a = MemoryBackend(server, 'a'), b = MemoryBackend(server, 'b');
      await a.signIn();
      final pb = await b.signIn();
      await a.addFriend(pb.code);
      await a.link(LinkKind.google);
      final d = await a.exportMyData();
      expect((d['friends'] as List).single['uid'], 'b');
      expect(d['linked'], ['google']);
      await a.removeFriend('b');
      expect(await a.friends(), isEmpty);
      expect(await b.friends(), isEmpty);
      await a.block('b');
      await a.unblock('b');
      expect(a.me!.blocked, isEmpty);
    });
  });

  group('sıra bekletmeli maç', () {
    test('davet 7 gün geçerli, katılınca başlar; kimse rakibin yerine oynamaz; sıra bildirilir', () async {
      final server = MemoryServer();
      final a = MemoryBackend(server, 'a'), b = MemoryBackend(server, 'b');
      await a.signIn();
      final pb = await b.signIn();
      await a.addFriend(pb.code);
      final m = await a.createAsync('oyun-tavla', 2, 2, version: onlineKey(1));
      expect(m.isAsync, isTrue);
      expect(m.status, MatchStatus.waiting);
      await a.sendInvite('b', Invite('', 'a', 'Ali', 0, 'oyun-tavla', m.code, DateTime.now().millisecondsSinceEpoch, 'a'));
      final inv = await b.invites().first;
      expect(inv.isAsync, isTrue);
      expect(Invite('', '', '', 0, '', '', DateTime.now().millisecondsSinceEpoch - 3 * 86400000, 'a').fresh(DateTime.now()), isTrue);
      expect(Invite('', '', '', 0, '', '', DateTime.now().millisecondsSinceEpoch - 3 * 86400000).fresh(DateTime.now()), isFalse);
      // A masadan kalkar (maç bitmez), B katılır.
      await m.leave();
      final mb = (await b.joinByCode(inv.code, version: onlineKey(1)))!;
      expect(mb.status, MatchStatus.playing);
      expect(mb.dropped, isEmpty);
      // İkisi de açıkken botları ev sahibi oynatır.
      expect(mb.isHost, isFalse);
      // B, uzun süredir yok olan A'nın yerine hamle yazamaz (yalnız botları o oynatır).
      server.goOffline('a');
      server.clock = () => DateTime.now().millisecondsSinceEpoch + 3600 * 1000;
      expect(mb.isHost, isTrue);
      expect(mb.dropped, isEmpty);
      await mb.send('x', asSeat: 0);
      expect(server.rejected.any((r) => r.contains(':seat')), isTrue);
      await mb.send('y');
      await b.setTurn(mb.id, 0);
      final mine = await a.myAsyncGames();
      expect(mine.single.myTurn, isTrue);
      expect(mine.single.rivals, pb.name);
      expect((await b.myAsyncGames()).single.myTurn, isFalse);
    });

    test('dört kişilik masa: davetli insanlar oturunca kalanı bot', () async {
      final server = MemoryServer();
      final a = MemoryBackend(server, 'a'), b = MemoryBackend(server, 'b');
      await a.signIn();
      await b.signIn();
      final m = await a.createAsync('oyun-okey', 4, 2);
      final mb = (await b.joinByCode(m.code))!;
      expect(mb.status, MatchStatus.playing);
      expect(mb.seats.where((s) => s.bot).length, 2);
      expect(nextHumanSeat(mb.seats, 1), 0);
      expect(nextHumanSeat(mb.seats, 0), 1);
    });

    test('bağlantı: bildirilmeyen sıra sonraki insan koltuğu sayılır; masadan kalkmak yenilgi değil', () async {
      final server = MemoryServer();
      final a = MemoryBackend(server, 'a'), b = MemoryBackend(server, 'b');
      await a.signIn();
      await b.signIn();
      Online.instance.useBackend(a);
      Online.instance.profile = a.me;
      final m = await a.createAsync('oyun-satranc', 2, 2);
      await b.joinByCode(m.code);
      final link = OnlineMatchLink(m);
      await link.send('e4');
      await Future<void>.delayed(Duration.zero);
      expect((await b.myAsyncGames()).single.myTurn, isTrue);
      link.reportTurn(0);
      await Future<void>.delayed(Duration.zero);
      expect((await a.myAsyncGames()).single.myTurn, isTrue);
      await link.forfeit();
      expect(server.matches[m.id]!.left, isEmpty);
    });
  });

  test('izleyici: koltuksuz, hamle yazamaz, geçmişi görür', () async {
    final server = MemoryServer();
    final a = MemoryBackend(server, 'a'), b = MemoryBackend(server, 'b'), c = MemoryBackend(server, 'c');
    await a.signIn();
    await b.signIn();
    await c.signIn();
    final m = await a.createMatch('oyun-tavla', 2);
    await b.joinByCode(m.code);
    await m.send('1');
    final w = (await c.watch(m.id))!;
    expect(w.spectating, isTrue);
    expect(w.mySeat, -1);
    expect(w.isHost, isFalse);
    expect(w.history, [(0, '1')]);
    final link = OnlineMatchLink(w);
    expect(link.spectating, isTrue);
    await link.send('2');
    expect(server.matches[m.id]!.moves.length, 1);
    final got = <(int, String)>[];
    final sub = w.moves.listen(got.add);
    await m.send('3');
    await Future<void>.delayed(Duration.zero);
    expect(got, [(0, '3')]);
    await sub.cancel();
  });

  test('güvenli iletişim süzgeci', () {
    const t = TableEvent(0, 't', 'merhaba');
    expect(showEvent(t, age16: true, kids: false, blocked: false, muted: false), isTrue);
    expect(showEvent(t, age16: false, kids: false, blocked: false, muted: false), isFalse);
    expect(showEvent(t, age16: true, kids: true, blocked: false, muted: false), isFalse);
    expect(showEvent(const TableEvent(0, 'e', '👍'), age16: false, kids: false, blocked: false, muted: false), isTrue);
    expect(showEvent(const TableEvent(0, 'e', 'zz'), age16: false, kids: false, blocked: false, muted: false), isFalse);
    expect(showEvent(const TableEvent(0, 'p', 'chat_lucky'), age16: false, kids: false, blocked: false, muted: false), isTrue);
    expect(showEvent(const TableEvent(0, 'p', 'uydurma'), age16: false, kids: false, blocked: false, muted: false), isFalse);
    expect(showEvent(const TableEvent(0, 'g', 'tea'), age16: false, kids: false, blocked: false, muted: true), isTrue);
    expect(showEvent(const TableEvent(0, 'p', 'chat_hi'), age16: false, kids: false, blocked: true, muted: false), isFalse);
  });

  test('sosyal metinler: 33 dilin hepsinde, yer tutucular korunmuş', () {
    expect(kSocialLangs.length + 1, Strings.languages.length);
    for (final l in Strings.languages) {
      if (l == 'en') continue;
      expect(kSocialLangs, contains(l), reason: l);
    }
    for (final e in kSocialTx.entries) {
      expect(e.value.length, kSocialLangs.length, reason: e.key);
      for (final v in e.value) {
        expect(v.trim(), isNotEmpty, reason: e.key);
        for (final ph in ['{0}', '{1}', '{2}']) {
          expect(v.contains(ph), e.key.contains(ph), reason: '${e.key} → $v');
        }
      }
    }
    expect(sx('tr', 'Friends'), 'Arkadaşlar');
    expect(sx('iw', 'Friends'), 'חברים');
    expect(sx('en', 'Your turn: {0} against {1}', ['Tavla', 'Ali']), 'Your turn: Tavla against Ali');
    expect(sx('xx', 'Friends'), 'Friends');
  });

  test('hediye: bellek arka ucunda doğrudan, Firebase\'de yalnız sunucu işleviyle', () async {
    final server = MemoryServer();
    final a = MemoryBackend(server, 'a');
    await a.signIn();
    Online.instance.useBackend(a);
    expect(Online.instance.giftsEnabled, isTrue);
    ServerApi.debugUse((name, data) async => {'ok': true});
    expect(await Online.instance.sendGift('m1', 1, 'tea'), isTrue);
    ServerApi.debugUse((name, data) async => throw const ServerRejected('not-found'));
    expect(await Online.instance.sendGift('m1', 1, 'tea'), isFalse, reason: 'işlev yok: eski yol');
    ServerApi.debugUse(null);
  });

  test('uygulama kapalıyken bildirim: sunucu işlevleri yoksa kapalı, eski yol', () async {
    expect(PushTurns.supported, isFalse);
    expect(await PushTurns.register('tr'), isFalse);
    expect(await PushTurns.openedFrom(), isNull);
    PushTurns.debugEnabled = true;
    expect(await PushTurns.register('tr', kids: true), isFalse, reason: 'çocuk modunda yok');
    PushTurns.debugEnabled = null;
  });
}
