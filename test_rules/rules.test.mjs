// Firestore Security Rules testleri – docs/06-authentication-authorization.md §6 (AZ-01 … AZ-12)
// Çalıştırma (repo kökünde):
//   firebase emulators:exec --only firestore "npm --prefix test_rules test"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc, writeBatch, serverTimestamp, Timestamp,
} from 'firebase/firestore';

let env;

const user = (uid, role = 'player', status = 'active') => ({
  uid, email: `${uid}@test.com`, username: uid, displayName: uid, avatarId: 'avatar_1',
  role, status, settings: { theme: 'dark', sound: true, vibration: true },
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'vampizgin-test',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(async () => { await env.cleanup(); });

beforeEach(async () => {
  await env.clearFirestore();
  // Kuralları atlayarak başlangıç durumunu kur
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    for (const [uid, role, status] of [
      ['admin1', 'admin'], ['designer1', 'designer'], ['mod1', 'moderator'],
      ['narrator', 'player'], ['p1', 'player'], ['p2', 'player'], ['p3', 'player'],
      ['p4', 'player'], ['p5', 'player'], ['spec1', 'spectator'], ['banned', 'player', 'suspended'],
    ]) {
      await setDoc(doc(db, 'users', uid), user(uid, role, status));
    }
    await setDoc(doc(db, 'roles', 'player'), { permissions: ['room.create', 'room.join', 'card.read', 'report.create'] });
    await setDoc(doc(db, 'roles', 'designer'), { permissions: ['room.create', 'room.join', 'card.read', 'report.create', 'card.create', 'card.update', 'card.delete', 'card_set.manage', 'game_role.manage', 'achievement.manage'] });
    await setDoc(doc(db, 'roles', 'moderator'), { permissions: ['room.create', 'room.join', 'card.read', 'report.create', 'user.read_all', 'user.moderate', 'report.manage'] });
    await setDoc(doc(db, 'roles', 'spectator'), { permissions: ['card.read'] });
    // Not: 'admin' rol dokümanı bilerek YOK – admin istisnası test edilir.

    // Devam eden bir oyun: p1 vampir, p2 köylü, p3 ölü
    await setDoc(doc(db, 'rooms', 'room1'), { narratorId: 'narrator', status: 'in_game', memberCount: 5, settings: { maxPlayers: 12 } });
    await setDoc(doc(db, 'games', 'g1'), {
      roomId: 'room1', narratorId: 'narrator', status: 'active', phase: 'night', dayNumber: 1,
      playerIds: ['p1', 'p2', 'p3', 'p4', 'p5'], aliveIds: ['p1', 'p2', 'p4', 'p5'],
    });
    await setDoc(doc(db, 'games/g1/secrets', 'p1'), { uid: 'p1', gameRoleId: 'vampire', team: 'vampire' });
    await setDoc(doc(db, 'games/g1/secrets', 'p2'), { uid: 'p2', gameRoleId: 'villager', team: 'village' });
    await setDoc(doc(db, 'games/g1/messages', 'm1'), { channel: 'vampire', senderId: 'p1', text: 'Bu gece Ali' });
    await setDoc(doc(db, 'moderation_logs', 'log1'), { actorId: 'mod1', targetUserId: 'p5', action: 'warn' });
  });
});

const as = (uid) => env.authenticatedContext(uid).firestore();

describe('Yetkilendirme senaryoları (docs/06 §6)', () => {
  test('AZ-01 player kart oluşturamaz', async () => {
    await assertFails(setDoc(doc(as('p1'), 'cards', 'x'), { name: 'Hile' }));
  });

  test('AZ-02 kullanıcı kendi rolünü admin yapamaz', async () => {
    await assertFails(updateDoc(doc(as('p1'), 'users', 'p1'), { role: 'admin' }));
    await assertSucceeds(updateDoc(doc(as('p1'), 'users', 'p1'), { bio: 'Merhaba' }));
  });

  test('AZ-03 oyuncu başkasının gizli rolünü okuyamaz', async () => {
    await assertFails(getDoc(doc(as('p2'), 'games/g1/secrets', 'p1')));
    await assertSucceeds(getDoc(doc(as('p1'), 'games/g1/secrets', 'p1')));
    await assertSucceeds(getDoc(doc(as('narrator'), 'games/g1/secrets', 'p1')));
  });

  test('AZ-04 ölü oyuncu oy veremez', async () => {
    await env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'games', 'g1'), { phase: 'voting' }));
    await assertFails(setDoc(doc(as('p3'), 'games/g1/votes', '1_p3'), { dayNumber: 1, voterId: 'p3', targetId: 'p1' }));
    await assertSucceeds(setDoc(doc(as('p2'), 'games/g1/votes', '1_p2'), { dayNumber: 1, voterId: 'p2', targetId: 'p1' }));
  });

  test('AZ-05 oyuncu başkası adına gece aksiyonu yazamaz', async () => {
    await assertFails(setDoc(doc(as('p2'), 'games/g1/night_actions', '1_p1'),
      { dayNumber: 1, actorId: 'p1', actionType: 'bite', targetId: 'p2', text: null }));
    await assertSucceeds(setDoc(doc(as('p1'), 'games/g1/night_actions', '1_p1'),
      { dayNumber: 1, actorId: 'p1', actionType: 'bite', targetId: 'p2', text: null }));
  });

  test('AZ-05b Haberci notu 200 karakteri geçemez', async () => {
    await assertFails(setDoc(doc(as('p4'), 'games/g1/night_actions', '1_p4'),
      { dayNumber: 1, actorId: 'p4', actionType: 'herald_note', targetId: 'p1', text: 'x'.repeat(201) }));
    await assertSucceeds(setDoc(doc(as('p4'), 'games/g1/night_actions', '1_p4'),
      { dayNumber: 1, actorId: 'p4', actionType: 'herald_note', targetId: 'p1', text: 'Değirmende gördüm!' }));
  });

  test('AZ-04b oyuncu kendi (henüz olmayan) oyunu okuyabilir, başkasınınkini okuyamaz', async () => {
    await assertSucceeds(getDoc(doc(as('p2'), 'games/g1/votes', '1_p2')));
    await assertFails(getDoc(doc(as('p2'), 'games/g1/votes', '1_p1')));
    await assertSucceeds(getDoc(doc(as('p1'), 'games/g1/night_actions', '1_p1')));
    await assertFails(getDoc(doc(as('p1'), 'games/g1/night_actions', '1_p2')));
  });

  test('AZ-06 köylü vampir kanalını okuyamaz', async () => {
    await assertFails(getDoc(doc(as('p2'), 'games/g1/messages', 'm1')));
    await assertSucceeds(getDoc(doc(as('p1'), 'games/g1/messages', 'm1')));
  });

  test('AZ-07 designer kart oluşturabilir', async () => {
    await assertSucceeds(setDoc(doc(as('designer1'), 'cards', 'new_card'), { name: 'Yeni Kart', isActive: true }));
  });

  test('AZ-08 moderatör kullanıcıyı askıya alır ve log yazar', async () => {
    await assertSucceeds(updateDoc(doc(as('mod1'), 'users', 'p5'), { status: 'suspended' }));
    await assertSucceeds(setDoc(doc(as('mod1'), 'moderation_logs', 'log2'),
      { actorId: 'mod1', targetUserId: 'p5', action: 'suspend', reason: 'test' }));
    // Moderatör rol değiştiremez
    await assertFails(updateDoc(doc(as('mod1'), 'users', 'p5'), { role: 'admin' }));
  });

  test('AZ-09 askıdaki kullanıcı oda kuramaz', async () => {
    await assertFails(setDoc(doc(as('banned'), 'rooms', 'r2'), { narratorId: 'banned', status: 'open' }));
    await assertSucceeds(setDoc(doc(as('p1'), 'rooms', 'r3'), { narratorId: 'p1', status: 'open' }));
  });

  test('AZ-09b spectator oda kuramaz', async () => {
    await assertFails(setDoc(doc(as('spec1'), 'rooms', 'r4'), { narratorId: 'spec1', status: 'open' }));
  });

  test('AZ-11 anlatıcı olmayan oyuncu fazı değiştiremez', async () => {
    await assertFails(updateDoc(doc(as('p1'), 'games', 'g1'), { phase: 'day' }));
    await assertSucceeds(updateDoc(doc(as('narrator'), 'games', 'g1'), { phase: 'day' }));
  });

  test('AZ-12 moderasyon kaydı silinemez/değiştirilemez', async () => {
    await assertFails(deleteDoc(doc(as('mod1'), 'moderation_logs', 'log1')));
    await assertFails(updateDoc(doc(as('admin1'), 'moderation_logs', 'log1'), { reason: 'x' }));
  });
});

describe('Test botları (yalnızca admin anlatıcı)', () => {
  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'rooms', 'adminRoom'), { narratorId: 'admin1', status: 'open', memberCount: 0, settings: { maxPlayers: 12 } });
      await setDoc(doc(db, 'rooms', 'playerRoom'), { narratorId: 'p1', status: 'open', memberCount: 0, settings: { maxPlayers: 12 } });
      await setDoc(doc(db, 'games', 'gb'), { roomId: 'adminRoom', narratorId: 'admin1', status: 'active', phase: 'voting', dayNumber: 1,
        playerIds: ['bot_1', 'p2'], aliveIds: ['bot_1', 'p2'] });
    });
  });

  test('Admin anlatıcı bot ekler; oyuncu anlatıcı ekleyemez', async () => {
    await assertSucceeds(setDoc(doc(as('admin1'), 'rooms/adminRoom/members', 'bot_1'), { uid: 'bot_1', isReady: true }));
    await assertFails(setDoc(doc(as('p1'), 'rooms/playerRoom/members', 'bot_1'), { uid: 'bot_1', isReady: true }));
    await assertFails(setDoc(doc(as('admin1'), 'rooms/adminRoom/members', 'p5'), { uid: 'p5', isReady: true }));
  });

  test('Admin anlatıcı bot adına oy verir; gerçek oyuncu adına veremez', async () => {
    await assertSucceeds(setDoc(doc(as('admin1'), 'games/gb/votes', '1_bot_1'), { dayNumber: 1, voterId: 'bot_1', targetId: 'p2' }));
    await assertFails(setDoc(doc(as('admin1'), 'games/gb/votes', '1_p2'), { dayNumber: 1, voterId: 'p2', targetId: 'bot_1' }));
  });
});

describe('Ek senaryolar', () => {
  test('Admin, roles dokümanı yokken seed yazabilir', async () => {
    await assertSucceeds(setDoc(doc(as('admin1'), 'roles', 'admin'), { permissions: ['role.manage'] }));
    await assertSucceeds(setDoc(doc(as('admin1'), 'cards', 'blood_moon'), { name: 'Kanlı Ay' }));
    await assertSucceeds(setDoc(doc(as('admin1'), 'game_roles', 'vampire'), { name: 'Vampir' }));
  });

  test('Kayıt: yalnızca player/active ve kendi uid ile', async () => {
    const db = env.authenticatedContext('newbie').firestore();
    await assertFails(setDoc(doc(db, 'users', 'newbie'), user('newbie', 'admin')));
    await assertFails(setDoc(doc(db, 'users', 'someone_else'), user('someone_else')));
    await assertSucceeds(setDoc(doc(db, 'users', 'newbie'), user('newbie')));
  });

  test('Anlatıcı oyunu tek batch ile başlatabilir (getAfter)', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'rooms', 'room2'), { narratorId: 'narrator', status: 'open', memberCount: 5, settings: { maxPlayers: 12 } }));
    const db = as('narrator');
    const b = writeBatch(db);
    b.set(doc(db, 'games', 'g2'), { roomId: 'room2', narratorId: 'narrator', status: 'active', phase: 'role_reveal',
      playerIds: ['p1', 'p2', 'p3', 'p4', 'p5'], aliveIds: ['p1', 'p2', 'p3', 'p4', 'p5'], startedAt: serverTimestamp() });
    for (const p of ['p1', 'p2', 'p3', 'p4', 'p5']) {
      b.set(doc(db, 'games/g2/players', p), { uid: p, isAlive: true });
      b.set(doc(db, 'games/g2/secrets', p), { uid: p, gameRoleId: 'villager', team: 'village' });
    }
    b.set(doc(db, 'games/g2/events', 'e1'), { type: 'game_started', text: 'Gece düştü.' });
    b.update(doc(db, 'rooms', 'room2'), { status: 'in_game', currentGameId: 'g2' });
    await assertSucceeds(b.commit());
  });

  test('Oyuncu kendine kart veremez; anlatıcı bitmemiş oyunda veremez', async () => {
    await assertFails(setDoc(doc(as('p1'), 'users/p1/cards', 'blood_moon'), { cardId: 'blood_moon', count: 1, lastGameId: 'g1' }));
    await assertFails(setDoc(doc(as('narrator'), 'users/p1/cards', 'blood_moon'), { cardId: 'blood_moon', count: 1, lastGameId: 'g1' }));
    await env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'games', 'g1'), { status: 'finished' }));
    await assertSucceeds(setDoc(doc(as('narrator'), 'users/p1/cards', 'blood_moon'), { cardId: 'blood_moon', count: 1, lastGameId: 'g1' }));
  });

  test('Arkadaşlık: taraf, henüz olmayan dokümanı kontrol edebilir; üçüncü kişi okuyamaz', async () => {
    await assertSucceeds(getDoc(doc(as('p1'), 'friendships', 'p1_p2')));
    await assertSucceeds(setDoc(doc(as('p1'), 'friendships', 'p1_p2'), { userIds: ['p1', 'p2'], requesterId: 'p1', status: 'pending' }));
    await assertFails(getDoc(doc(as('p3'), 'friendships', 'p1_p2')));
    // İsteği gönderen kabul edemez, alan kabul eder
    await assertFails(updateDoc(doc(as('p1'), 'friendships', 'p1_p2'), { status: 'accepted' }));
    await assertSucceeds(updateDoc(doc(as('p2'), 'friendships', 'p1_p2'), { status: 'accepted' }));
  });

  test('Dolu odaya katılınamaz', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'rooms', 'full'), { narratorId: 'narrator', status: 'open', memberCount: 5, settings: { maxPlayers: 5 } }));
    await assertFails(setDoc(doc(as('p1'), 'rooms/full/members', 'p1'), { uid: 'p1', isReady: false }));
  });
});

describe('Yönetim (prompts/10)', () => {
  test('Moderatör şikâyeti tek batch ile sonuçlandırır; admini ve kendini askıya alamaz', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'reports', 'r1'), { reporterId: 'p1', reportedUserId: 'p5', status: 'open', reason: 'abuse' }));
    const db = as('mod1');
    const until = Timestamp.fromDate(new Date(Date.now() + 86400000));
    const b = writeBatch(db);
    b.update(doc(db, 'reports', 'r1'), { status: 'resolved', assignedTo: 'mod1', resolution: 'Hakaret' });
    b.update(doc(db, 'users', 'p5'), { status: 'suspended', suspendedUntil: until, updatedAt: serverTimestamp() });
    b.set(doc(db, 'moderation_logs', 'log2'), { actorId: 'mod1', targetUserId: 'p5', action: 'suspend', reason: 'Hakaret' });
    b.set(doc(db, 'users/p5/notifications', 'n1'), { type: 'moderation', title: 'Askı', body: '…', isRead: false });
    await assertSucceeds(b.commit());
    await assertFails(updateDoc(doc(db, 'users', 'admin1'), { status: 'suspended' }));
    await assertFails(updateDoc(doc(db, 'users', 'mod1'), { status: 'warned' }));
  });

  test('Süresi dolan askı kendiliğinden biter; kalıcı askı sürer', async () => {
    await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), 'users', 'expired'),
      { ...user('expired', 'player', 'suspended'), suspendedUntil: Timestamp.fromDate(new Date(Date.now() - 60000)) }));
    await assertSucceeds(setDoc(doc(as('expired'), 'rooms', 'r_exp'), { narratorId: 'expired', status: 'open' }));
    await assertFails(setDoc(doc(as('banned'), 'rooms', 'r_ban'), { narratorId: 'banned', status: 'open' }));
  });

  test('Rol değiştirme: admin yapar; moderatör yapamaz; kimse kendi rolünü değiştiremez', async () => {
    await assertSucceeds(updateDoc(doc(as('admin1'), 'users', 'p1'), { role: 'moderator', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(as('mod1'), 'users', 'p2'), { role: 'moderator' }));
    await assertFails(updateDoc(doc(as('admin1'), 'users', 'admin1'), { role: 'player' }));
  });

  test('Sezon bitişi: admin sezon puanını yalnızca sıfırlayabilir', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'user_stats', 'p1'), { uid: 'p1', xp: 500, seasonXp: 120, seasonWins: 3, seasonId: 'season_1' }));
    await assertFails(updateDoc(doc(as('admin1'), 'user_stats', 'p1'), { seasonXp: 999, seasonWins: 0 }));
    await assertFails(updateDoc(doc(as('p2'), 'user_stats', 'p1'), { seasonXp: 0, seasonWins: 0 }));
    await assertFails(updateDoc(doc(as('admin1'), 'user_stats', 'p1'), { xp: 0, seasonXp: 0, seasonWins: 0 }));
    await assertSucceeds(updateDoc(doc(as('admin1'), 'user_stats', 'p1'),
      { seasonXp: 0, seasonWins: 0, seasonId: 'season_2', updatedAt: serverTimestamp() }));
  });
});

describe('Oyun içi sohbet (prompts/12)', () => {
  test('Köy meydanı: canlı yazar, ölü yazamaz; tüm oyuncular okur', async () => {
    await assertSucceeds(setDoc(doc(as('p2'), 'games/g1/messages', 'pub1'), { channel: 'public', senderId: 'p2', text: 'Bence Ali' }));
    await assertFails(setDoc(doc(as('p3'), 'games/g1/messages', 'pub2'), { channel: 'public', senderId: 'p3', text: 'Ben öldüm' }));
    await assertSucceeds(getDoc(doc(as('p3'), 'games/g1/messages', 'pub1')));
  });

  test('Ölüler mezarlığı: yalnızca ölüler yazar ve okur', async () => {
    await assertSucceeds(setDoc(doc(as('p3'), 'games/g1/messages', 'dead1'), { channel: 'dead', senderId: 'p3', text: 'Vampir p1!' }));
    await assertFails(getDoc(doc(as('p2'), 'games/g1/messages', 'dead1')));
    await assertFails(setDoc(doc(as('p2'), 'games/g1/messages', 'dead2'), { channel: 'dead', senderId: 'p2', text: 'merhaba' }));
    await assertSucceeds(getDoc(doc(as('narrator'), 'games/g1/messages', 'dead1')));
  });
});
