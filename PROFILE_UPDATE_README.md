# Strikr profile update

This update replaces the Profile page and adds its Firebase repository, photo upload dependency, private account fields, profile logs, and privacy rules. It leaves other app page files out of the archive.

## Apply the files

Extract the archive into the root of your Strikr project and allow the included files to replace matching paths. Then run:

```powershell
flutter pub get
flutter analyze
flutter test
```

Flutter and Dart were not installed in the build environment, so those Flutter checks were not run here.

## Existing Firebase accounts

The rules block other members from reading legacy `users/{uid}` documents that still contain a public `createdAt` or `email` field. Run the profile migration once with Google Application Default Credentials before relying on member-directory reads. It moves legacy join dates to `users/{uid}/private/account` and removes public `createdAt` fields.

```powershell
npm --prefix functions install
gcloud auth application-default login
$env:GCLOUD_PROJECT = "strikr-350f5"
node functions/scripts/backfill-user-profiles.js
```

The script uses Firebase Admin access and does not deploy Cloud Functions. Review your selected Firebase project before running it because it updates profile documents for all Firebase Auth users in that project.

## Check and deploy the security rules

Run the included Firestore and Storage emulator suite:

```powershell
npm --prefix firebase-tests install
npx firebase-tools emulators:exec --config firebase.json --project demo-strikr-chat --only firestore,storage "npm --prefix firebase-tests test"
```

After reviewing the rules and confirming your Firebase CLI is pointed at the intended project, deploy only the rules:

```powershell
firebase deploy --only firestore:rules,storage
```

Cloud Functions deployment is not required for the profile feature. The profile writes workout and weight logs directly to Firestore, and photo uploads go to Firebase Storage.
