# Home training cards and tutorial videos

The Home page now links to Boxing Classes, Nutrition Plan, and Strength Training. Weekly progress, Explore, and the five bottom-navigation tabs remain in place. The older Nutrition Plan link inside Food Log is intentionally left in place too.

## Boxing Classes videos

Upload MP4 tutorials in Firebase Storage using these paths:

- `tutorial_videos/boxing/attack/`
- `tutorial_videos/boxing/defense/`
- `tutorial_videos/boxing/footwork/`

## Strength Training videos

Upload one or more exercise clips under:

- `tutorial_videos/strength/push-ups/`
- `tutorial_videos/strength/squats/`
- `tutorial_videos/strength/sit-ups/`

Use `.mp4` filenames (H.264/AAC is recommended for mobile playback). The app lists and plays matching tutorial files when a signed-in user opens the page. Empty folders show the expected Firebase Storage path as a reminder.

The app's Storage rules allow signed-in users to list and read files under `tutorial_videos/`, but do not allow app clients to upload, edit, or delete those videos. Add files through Firebase Console, then deploy the updated rules with `firebase deploy --only storage`.

## Strength routine

The Strength Training page shows the entire routine in this order, with prescriptions that change when the user selects a difficulty:

| Exercise | Beginner | Intermediate | Advanced |
|---|---|---|---|
| Push-ups | 2 × 8 | 3 × 12 | 4 × 15 |
| Squats | 2 × 12 | 3 × 15 | 4 × 20 |
| Sit-ups | 2 × 10 | 3 × 15 | 4 × 20 |

The page also recommends resting 60–90 seconds between sets and stopping if exercise causes pain.
