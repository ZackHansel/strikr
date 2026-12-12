# Firestore meal library setup

The app reads the shared meal library from the top-level Firestore collection `meals`. It does not seed or write meal documents from the app; add and curate meals in Firebase Console.

## Meal document fields

Use one document per meal. These fields are expected:

| Field | Firestore type | Example | Notes |
|---|---|---|---|
| `name` | string | `Chicken rice bowl` | Required, non-empty |
| `calories` | number | `620` | kcal per serving |
| `protein` | number | `42` | grams |
| `carbs` | number | `68` | grams |
| `fats` | number | `18` | grams |
| `category` | string | `lunch` | Exactly `breakfast`, `lunch`, `dinner`, or `snack` (lowercase) |
| `imageUrl` | string | `https://...` | Image URL; use an empty string if no image is available |

Firestore does not persist empty collections. Create `meals` in Firebase Console when you add the first meal document; no placeholder meal is created by this feature.

## Goal-based plan filters

The selected goal is saved privately at `users/{uid}/private/settings.goal`. The daily plan snapshot is saved privately at `users/{uid}/private/nutritionPlans/days/{YYYY-MM-DD}` so it remains visible for that user on that day.

When the user generates a plan, the app chooses one random meal per category from the shared `meals` collection:

- `loss`: 300–500 kcal per meal
- `maintain`: 500–700 kcal per meal
- `gain`: 700–1,000 kcal per meal

A meal is eligible only when its `category` matches the breakfast, lunch, or dinner slot and its calories fall inside the selected range. `snack` documents are part of the library schema but are not assigned to these three daily slots.

## Access rules

Signed-in app users can read meal documents. App clients cannot create, update, or delete meals; manage the library in Firebase Console. The user’s goal and saved daily plan live in the existing owner-only `users/{uid}/private` subtree.
