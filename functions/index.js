const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { FieldValue, Timestamp, getFirestore } = require('firebase-admin/firestore');
const { getStorage } = require('firebase-admin/storage');
const { onUserCreated } = require('firebase-functions/v2/auth');
const { onCall, HttpsError } = require('firebase-functions/v2/https');

initializeApp();
const db = getFirestore();

function requireAdmin(request) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  if (request.auth.token.admin !== true) {
    throw new HttpsError('permission-denied', 'Admin access is required.');
  }
}

function requireString(value, label, maxLength = 128) {
  if (typeof value !== 'string' || value.length === 0 || value.length > maxLength) {
    throw new HttpsError('invalid-argument', `Invalid ${label}.`);
  }
  return value;
}

exports.createMemberProfile = onUserCreated(async (event) => {
  const user = event.data;
  const fallback = `Member ${user.uid.slice(0, 6)}`;
  const displayName = (user.displayName || fallback).trim().slice(0, 60) || `Member ${user.uid.slice(0, 6)}`;
  await db.collection('users').doc(user.uid).set({
    displayName,
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
});

exports.deleteChatMessage = onCall(async (request) => {
  requireAdmin(request);
  const { channel, messageId } = request.data || {};
  requireString(messageId, 'message ID');

  let messageRef;
  if (channel === 'global') {
    messageRef = db.collection('globalMessages').doc(messageId);
  } else if (channel === 'support') {
    const threadId = requireString(request.data.threadId, 'support thread ID');
    messageRef = db.collection('supportThreads').doc(threadId).collection('messages').doc(messageId);
  } else if (channel === 'direct') {
    const chatId = requireString(request.data.chatId, 'direct chat ID');
    messageRef = db.collection('directChats').doc(chatId).collection('messages').doc(messageId);
  } else {
    throw new HttpsError('invalid-argument', 'Unknown chat channel.');
  }

  const message = await messageRef.get();
  if (!message.exists) throw new HttpsError('not-found', 'Message no longer exists.');
  const storagePath = message.get('photoPath');
  await messageRef.delete();

  if (typeof storagePath === 'string' && storagePath.startsWith('chat_uploads/')) {
    try {
      await getStorage().bucket().file(storagePath).delete({ ignoreNotFound: true });
    } catch (error) {
      console.error('Could not remove photo after message deletion', error);
    }
  }
  return { deleted: true };
});

exports.setChatBan = onCall(async (request) => {
  requireAdmin(request);
  const uid = requireString(request.data?.uid, 'user ID');
  if (typeof request.data?.banned !== 'boolean') {
    throw new HttpsError('invalid-argument', 'Specify whether the member should be blocked.');
  }
  if (uid === request.auth.uid) throw new HttpsError('failed-precondition', 'You cannot block your own admin account.');

  let target;
  try {
    target = await getAuth().getUser(uid);
  } catch (_) {
    throw new HttpsError('not-found', 'Member account was not found.');
  }
  if (target.customClaims?.admin === true) {
    throw new HttpsError('failed-precondition', 'Another administrator cannot be blocked.');
  }

  const banRef = db.collection('chatBans').doc(uid);
  if (request.data?.banned === false) {
    await banRef.delete();
    return { banned: false };
  }

  const durationHours = request.data?.durationHours ?? null;
  let expiresAt = null;
  if (durationHours !== null) {
    if (typeof durationHours !== 'number' || !Number.isInteger(durationHours) || durationHours < 1 || durationHours > 87600) {
      throw new HttpsError('invalid-argument', 'Choose a whole number of hours from 1 to 87,600, or null for a permanent block.');
    }
    expiresAt = Timestamp.fromMillis(Date.now() + durationHours * 60 * 60 * 1000);
  }
  const reason = typeof request.data?.reason === 'string' ? request.data.reason.trim().slice(0, 240) : '';
  await banRef.set({
    uid,
    reason,
    bannedBy: request.auth.uid,
    bannedAt: FieldValue.serverTimestamp(),
    expiresAt,
  });
  return { banned: true, expiresAt: expiresAt?.toDate().toISOString() ?? null };
});

exports.listChatBans = onCall(async (request) => {
  requireAdmin(request);
  const snapshot = await db.collection('chatBans').orderBy('bannedAt', 'desc').limit(100).get();
  return {
    bans: snapshot.docs.filter((doc) => {
      const expiresAt = doc.get('expiresAt');
      return !expiresAt || expiresAt.toMillis() > Date.now();
    }).map((doc) => {
      const data = doc.data();
      return {
        uid: doc.id,
        reason: data.reason || '',
        expiresAt: data.expiresAt?.toDate().toISOString() ?? null,
      };
    }),
  };
});
