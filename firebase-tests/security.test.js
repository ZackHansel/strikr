import fs from 'node:fs';
import path from 'node:path';
import test, { after, before, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { fileURLToPath } from 'node:url';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { Timestamp, deleteDoc, doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const projectId = 'demo-strikr-chat';
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId,
    firestore: { rules: fs.readFileSync(path.join(root, 'firestore.rules'), 'utf8') },
    storage: {
      rules: fs.readFileSync(path.join(root, 'storage.rules'), 'utf8'),
      bucket: `${projectId}.appspot.com`,
    },
  });
});

after(async () => { await env.cleanup(); });
beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
});

const member = (uid) => env.authenticatedContext(uid).firestore();
const admin = () => env.authenticatedContext('admin-user', { admin: true }).firestore();
const storageFor = (uid, claims = {}) => env.authenticatedContext(uid, claims).storage(`gs://${projectId}.appspot.com`);
const chatMessage = (uid, extra = {}) => ({
  senderId: uid,
  senderName: 'Test member',
  senderRole: 'member',
  type: 'text',
  text: 'Hello',
  createdAt: serverTimestamp(),
  ...extra,
});

async function seed(pathName, data) {
  await env.withSecurityRulesDisabled(async (context) => setDoc(doc(context.firestore(), pathName), data));
}

test('authenticated members can post text to the public chat; anonymous visitors cannot read it', async () => {
  await assertSucceeds(setDoc(doc(member('member-a'), 'globalMessages', 'public-1'), chatMessage('member-a')));
  await assertSucceeds(getDoc(doc(member('member-b'), 'globalMessages', 'public-1')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'globalMessages', 'public-1')));
  await assertFails(setDoc(doc(member('member-a'), 'globalMessages', 'forged-role'), chatMessage('member-a', {
    senderRole: 'admin',
  })));
});

test('direct chat messages are limited to the two participants', async () => {
  const room = doc(member('member-a'), 'directChats', 'room-1');
  await assertSucceeds(setDoc(room, {
    type: 'direct', participants: ['member-a', 'member-b'],
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(), lastMessage: '', lastSenderId: '',
  }));
  await assertSucceeds(setDoc(doc(member('member-b'), 'directChats', 'room-1', 'messages', 'm1'), chatMessage('member-b')));
  await assertFails(getDoc(doc(member('member-c'), 'directChats', 'room-1')));
  await assertFails(getDoc(doc(member('member-c'), 'directChats', 'room-1', 'messages', 'm1')));
});

test('support messages are private to their owner and trusted admins', async () => {
  await seed('supportThreads/member-a', { ownerUid: 'member-a', type: 'support' });
  await assertSucceeds(setDoc(doc(member('member-a'), 'supportThreads', 'member-a', 'messages', 's1'), chatMessage('member-a')));
  await assertFails(getDoc(doc(member('member-b'), 'supportThreads', 'member-a', 'messages', 's1')));
  await assertSucceeds(getDoc(doc(admin(), 'supportThreads', 'member-a', 'messages', 's1')));
});

test('members and admins can read but cannot mutate messages or write bans', async () => {
  await seed('globalMessages/g1', {
    senderId: 'member-a', senderName: 'Test member', senderRole: 'member',
    type: 'text', text: 'Hello', createdAt: Timestamp.now(),
  });
  await assertSucceeds(getDoc(doc(admin(), 'globalMessages', 'g1')));
  await assertFails(deleteDoc(doc(member('member-b'), 'globalMessages', 'g1')));
  await assertFails(deleteDoc(doc(member('member-a'), 'globalMessages', 'g1')));
  await assertFails(setDoc(doc(member('member-a'), 'globalMessages', 'g1'), chatMessage('member-a')));
  await assertFails(deleteDoc(doc(admin(), 'globalMessages', 'g1')));
  await assertFails(setDoc(doc(member('member-a'), 'chatBans', 'member-b'), { expiresAt: null }));
  await assertFails(setDoc(doc(admin(), 'chatBans', 'member-a'), { expiresAt: null }));
});

test('public profiles exclude email and join dates; private account data is owner-only', async () => {
  await assertSucceeds(setDoc(doc(member('member-a'), 'users', 'member-a'), {
    displayName: 'Member A', age: 28, gender: 'Prefer not to say', heightCm: 170,
    currentWeightKg: 70, badgeTitle: 'Beginner', updatedAt: serverTimestamp(),
  }));
  await assertSucceeds(getDoc(doc(member('member-b'), 'users', 'member-a')));
  await assertFails(setDoc(doc(member('member-a'), 'users', 'member-a'), {
    displayName: 'Member A', email: 'private@example.com', joinedAt: Timestamp.now(),
    updatedAt: serverTimestamp(),
  }));
  await assertSucceeds(setDoc(doc(member('member-a'), 'users', 'member-a', 'private', 'account'), {
    joinedAt: Timestamp.now(),
  }));
  await assertSucceeds(getDoc(doc(member('member-a'), 'users', 'member-a', 'private', 'account')));
  await assertFails(getDoc(doc(member('member-b'), 'users', 'member-a', 'private', 'account')));
  await assertFails(setDoc(doc(member('member-b'), 'users', 'member-a', 'private', 'settings'), {
    notificationsEnabled: false,
  }));
  await seed('users/legacy-user', {
    displayName: 'Legacy member', createdAt: Timestamp.now(),
  });
  await assertFails(getDoc(doc(member('member-b'), 'users', 'legacy-user')));
  await assertSucceeds(getDoc(doc(member('legacy-user'), 'users', 'legacy-user')));
});

test('meal library is readable only by signed-in users and cannot be changed by app clients', async () => {
  await seed('meals/meal-1', {
    name: 'Balanced bowl', calories: 620, protein: 35, carbs: 70, fats: 18,
    category: 'lunch', imageUrl: '',
  });
  await assertSucceeds(getDoc(doc(member('member-a'), 'meals', 'meal-1')));
  await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'meals', 'meal-1')));
  await assertFails(setDoc(doc(member('member-a'), 'meals', 'meal-2'), {
    name: 'Client write', calories: 600, protein: 30, carbs: 60, fats: 20,
    category: 'dinner', imageUrl: '',
  }));
});

test('nutrition goal and daily meal plans are private to their owner', async () => {
  await assertSucceeds(setDoc(doc(member('member-a'), 'users', 'member-a', 'private', 'settings'), {
    goal: 'loss',
  }));
  await assertSucceeds(getDoc(doc(member('member-a'), 'users', 'member-a', 'private', 'settings')));
  await assertFails(getDoc(doc(member('member-b'), 'users', 'member-a', 'private', 'settings')));
  await assertSucceeds(setDoc(doc(member('member-a'), 'users', 'member-a', 'private', 'nutritionPlans', 'days', '2026-12-12'), {
    dayKey: '2026-12-12', goal: 'loss', meals: [],
  }));
  await assertFails(getDoc(doc(member('member-b'), 'users', 'member-a', 'private', 'nutritionPlans', 'days', '2026-12-12')));
});

test('weight and workout logs are readable by members and writable only by their owner', async () => {
  await assertSucceeds(setDoc(doc(member('member-a'), 'users', 'member-a', 'weightLogs', 'w1'), {
    weightKg: 70.5, loggedAt: serverTimestamp(),
  }));
  await assertSucceeds(getDoc(doc(member('member-b'), 'users', 'member-a', 'weightLogs', 'w1')));
  await assertFails(setDoc(doc(member('member-b'), 'users', 'member-a', 'weightLogs', 'w2'), {
    weightKg: 65, loggedAt: serverTimestamp(),
  }));
  await assertSucceeds(setDoc(doc(member('member-a'), 'users', 'member-a', 'workoutLogs', 'training1'), {
    workoutName: 'Bag work', durationMinutes: 45, caloriesBurned: 320,
    loggedAt: serverTimestamp(),
  }));
  await assertSucceeds(getDoc(doc(member('member-b'), 'users', 'member-a', 'workoutLogs', 'training1')));
  await assertFails(setDoc(doc(member('member-a'), 'users', 'member-a', 'workoutLogs', 'bad'), {
    workoutName: 'Bag work', durationMinutes: 45, caloriesBurned: 99999,
    loggedAt: serverTimestamp(),
  }));
});

test('profile photos are readable to signed-in users and writable only by the owner', async () => {
  const owner = storageFor('member-a');
  await assertSucceeds(owner.ref('profile_photos/member-a/avatar.jpg').put(new Uint8Array([1, 2, 3]), {
    contentType: 'image/jpeg',
  }));
  await assertFails(storageFor('member-b').ref('profile_photos/member-a/other.jpg').put(new Uint8Array([1, 2, 3]), {
    contentType: 'image/jpeg',
  }));
  await assertFails(owner.ref('profile_photos/member-a/clip.mp4').put(new Uint8Array([1, 2, 3]), {
    contentType: 'video/mp4',
  }));
});

test('tutorial videos are readable by signed-in users and cannot be uploaded by app clients', async () => {
  await env.withSecurityRulesDisabled(async (context) => {
    await context.storage(`gs://${projectId}.appspot.com`)
      .ref('tutorial_videos/boxing/attack/demo.mp4')
      .put(new Uint8Array([1, 2, 3]), { contentType: 'video/mp4' });
  });
  await assertSucceeds(storageFor('member-a')
    .ref('tutorial_videos/boxing/attack').listAll());
  await assertFails(env.unauthenticatedContext()
    .storage(`gs://${projectId}.appspot.com`)
    .ref('tutorial_videos/boxing/attack').listAll());
  await assertFails(storageFor('member-a')
    .ref('tutorial_videos/strength/push-ups/new.mp4')
    .put(new Uint8Array([1, 2, 3]), { contentType: 'video/mp4' }));
});

test('an active block prevents Firestore messages and Storage image uploads', async () => {
  await seed('chatBans/member-a', {
    uid: 'member-a', bannedBy: 'admin-user', bannedAt: Timestamp.now(),
    expiresAt: Timestamp.fromMillis(Date.now() + 60 * 60 * 1000),
  });
  await assertFails(setDoc(doc(member('member-a'), 'globalMessages', 'blocked'), chatMessage('member-a')));
  const storage = storageFor('member-a');
  await assertFails(storage.ref('chat_uploads/global/member-a/photo.jpg').put(new Uint8Array([1, 2, 3]), {
    contentType: 'image/jpeg',
  }));
});

test('unblocked members can upload image content but cannot upload non-image content', async () => {
  const storage = storageFor('member-a');
  await assertSucceeds(storage.ref('chat_uploads/global/member-a/photo.jpg').put(new Uint8Array([1, 2, 3]), {
    contentType: 'image/jpeg',
  }));
  await assertFails(storage.ref('chat_uploads/global/member-a/clip.mp4').put(new Uint8Array([1, 2, 3]), {
    contentType: 'video/mp4',
  }));
});

test('members cannot attach another member\'s stored photo path to a message', async () => {
  await assertFails(setDoc(doc(member('member-a'), 'globalMessages', 'spoofed-photo'), chatMessage('member-a', {
    type: 'photo',
    text: '',
    photoPath: 'chat_uploads/global/member-b/private.jpg',
  })));
});
