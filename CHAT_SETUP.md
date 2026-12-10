# Strikr chat setup

The initial messenger release uses Firebase Authentication, Cloud Firestore, Firebase Storage, and Security Rules. Firestore snapshot listeners provide live chat updates directly; the app does not need Cloud Functions for live messages, text, or photo uploads. Admin inbox access uses a server-issued Firebase Auth `admin` custom claim. This Spark release has no message deletion or user-block controls. The prepared Cloud Functions moderation backend is reserved for a later Blaze upgrade.

## Set up Firebase on Spark

1. In Firebase Console for project `strikr-350f5`, enable Email/Password Authentication, create the Firestore database, and enable Cloud Storage with the project's default bucket.
2. From the Strikr repository root, install Flutter dependencies:

   ```sh
   flutter pub get
   ```

3. Deploy only Firestore rules, Firestore indexes, and Storage rules. Sign in to Firebase CLI with an account that can deploy to the project:

   ```sh
   npx --yes firebase-tools@13.35.1 login
   npx --yes firebase-tools@13.35.1 deploy --project strikr-350f5 --only firestore:rules,firestore:indexes,storage
   ```

   If Firebase asks to grant its Storage service account permission to read Firestore for conversation-membership checks in Storage rules, grant that permission. Keep the rules deployed before testing chat; do not use permissive test rules in production.

## Chat access and security

Signed-in users can read and post to global chat. They can read and post in their own member-to-admin support thread and in direct chats where they are a participant. Admins with the server-issued `admin` claim can read support and direct conversation lists to provide inbox/reply access. Message documents cannot be updated or deleted by clients, and `chatBans` documents deny all client reads and writes. Image uploads are limited to authenticated chat paths, image content types, and 5 MB; private images are restricted to the matching conversation participants or admins.

The hidden three-second app-bar hold remains an admin entry point. It reauthenticates the signed-in account and checks its server-issued claim; typing a password cannot grant admin status. The Spark version removes message-delete and member-block controls. Users can continue to exchange real-time messages and photos without Functions.

## Defer moderation until Blaze

The `functions/` directory and its scripts remain in the repository for the later server-side moderation release. Do not install or deploy those Functions for the Spark version. Server-authorized message deletion and temporary/permanent user blocking will be enabled only after upgrading to Blaze and deploying the reviewed backend. Until then, clients are deliberately unable to delete messages or create/change ban records.

## Run Firebase Emulator security tests

Install the emulator test dependencies and run the Firestore and Storage Emulator tests from the repository root:

```sh
npm --prefix firebase-tests install
npx --yes firebase-tools@13.35.1 emulators:exec --config firebase.json --project demo-strikr-chat --only firestore,storage "npm --prefix firebase-tests test"
```

The tests use a disposable emulator project ID. They do not deploy to `strikr-350f5`.

## Set up admin access when Blaze is available

Admin custom claims must be assigned by a trusted server or privileged script; never assign them from the client app. The prepared `functions/scripts/set-admin.js` can grant or revoke the claim. When ready to activate moderation, first upgrade the Firebase project to Blaze, review the backend, then deploy Functions separately with the Firestore and Storage rules. The profile backfill script is also retained for accounts created before profile initialization is configured.

## Run app checks

From the repository root, run:

```sh
flutter analyze
flutter test
```

The Android app is configured for Firebase project `strikr-350f5` through `android/app/google-services.json`.
