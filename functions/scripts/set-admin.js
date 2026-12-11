#!/usr/bin/env node
const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

const [email, action = 'grant'] = process.argv.slice(2);
if (!email || !['grant', 'revoke'].includes(action)) {
  console.error('Usage: node scripts/set-admin.js <member-email> [grant|revoke]');
  process.exit(2);
}

async function main() {
  const app = initializeApp({
    credential: applicationDefault(),
    projectId: process.env.GCLOUD_PROJECT || 'strikr-350f5',
  });
  const auth = getAuth(app);
  const user = await auth.getUserByEmail(email);
  const claims = { ...(user.customClaims || {}) };
  if (action === 'grant') claims.admin = true;
  else delete claims.admin;
  await auth.setCustomUserClaims(user.uid, claims);
  console.log(`${action === 'grant' ? 'Granted' : 'Revoked'} admin claim for ${user.email} (${user.uid}).`);
  console.log('The user must sign out and back in, or refresh their ID token, before the change appears in the app.');
}

main().catch((error) => {
  console.error(error.message || error);
  process.exitCode = 1;
});
