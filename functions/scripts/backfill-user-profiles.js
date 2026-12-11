const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { FieldValue, Timestamp, getFirestore } = require('firebase-admin/firestore');

async function main() {
  const app = initializeApp({
    credential: applicationDefault(),
    projectId: process.env.GCLOUD_PROJECT || 'strikr-350f5',
  });
  const auth = getAuth(app);
  const db = getFirestore(app);
  let pageToken;
  let count = 0;

  do {
    const page = await auth.listUsers(1000, pageToken);
    for (let i = 0; i < page.users.length; i += 200) {
      const users = page.users.slice(i, i + 200);
      const profiles = await Promise.all(users.map(async (user) => {
        const profileRef = db.collection('users').doc(user.uid);
        const accountRef = profileRef.collection('private').doc('account');
        const [profileSnapshot, accountSnapshot] = await Promise.all([
          profileRef.get(),
          accountRef.get(),
        ]);
        return { user, profileRef, accountRef, profileSnapshot, accountSnapshot };
      }));

      const batch = db.batch();
      for (const { user, profileRef, accountRef, profileSnapshot, accountSnapshot } of profiles) {
        const fallback = `Member ${user.uid.slice(0, 6)}`;
        const displayName = (user.displayName || fallback).trim().slice(0, 60) || fallback;
        const profileData = { displayName };
        const profile = profileSnapshot.data() || {};
        const hasLegacyJoinDate = Object.prototype.hasOwnProperty.call(profile, 'createdAt');

        if (hasLegacyJoinDate) profileData.createdAt = FieldValue.delete();
        batch.set(profileRef, profileData, { merge: true });

        const account = accountSnapshot.data() || {};
        if (!account.joinedAt) {
          let joinedAt = profile.createdAt;
          if (!(joinedAt instanceof Timestamp)) {
            const createdAt = user.metadata.creationTime;
            joinedAt = createdAt ? Timestamp.fromDate(new Date(createdAt)) : null;
          }
          if (joinedAt instanceof Timestamp) {
            batch.set(accountRef, { joinedAt }, { merge: true });
          }
        }
        count += 1;
      }
      await batch.commit();
    }
    pageToken = page.pageToken;
  } while (pageToken);

  console.log(`Backfilled ${count} Firebase user profiles and moved legacy join dates to private records.`);
}

main().catch((error) => {
  console.error(error.message || error);
  process.exitCode = 1;
});
