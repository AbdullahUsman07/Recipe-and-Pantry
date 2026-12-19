# recipe_pantry

## Audit and Event Map

| Screen | What the user does | What the app does | Done |
| :--- | :--- | :--- | :---: |
| 01 Welcome | Taps Continue as guest | Uses Firebase guest auth online or a persistent local pantry when offline; later sign-in/register merges local items | ☑ |
| 01 Welcome | Taps Sign in / Register | Pushes `/auth` | ☑ |
| 02 Auth | Taps Continue with invalid email/password | Shows inline validation errors under fields, stays on screen | ☑ |
| 02 Auth | Taps Continue with valid email & password | Navigates to `/home` | ☑ |
| 02 Auth | Toggles Sign in / Register or taps Skip for now | Switches form mode / navigates to `/home` | ☑ |
| 03 Home | Taps an Expiring Soon item card | Pushes `/item-detail/:id` for that specific pantry item | ☑ |
| 03 Home | Taps a Cook Now recipe card | Pushes `/recipe-detail/:id` for that specific recipe | ☑ |
| 03 Home | Taps Scan a barcode / Add an item / Settings | Pushes `/scan`, `/add-item`, or `/settings` | ☑ |
| 04 Pantry | Taps a storage zone chip (All, Fridge, Freezer, etc.) | Filters list by zone or displays empty-shelf state | ☑ |
| 04 Pantry | Taps an expiry notification | Opens Pantry filtered to Expiring Soon items | ☑ |
| 04 Pantry | Swipes a pantry row left (`Dismissible`) | Removes item from `pantryProvider` and shows `SnackBar` with Undo button | ☑ |
| 04 Pantry | Taps a pantry item or `+` FAB | Pushes `/item-detail/:id` or `/add-item` | ☑ |
| 05 Item Detail | Taps Star icon / Mark as Staple | Toggles `isFavorite` on that item in `pantryProvider` | ☑ |
| 05 Item Detail | Taps Edit icon / Edit Item | Pushes `/edit-item/:id` pre-filled with that item's data | ☑ |
| 05 Item Detail | Taps Delete icon | Opens `"Delete this item?"` dialog, removes item on confirm, pops back | ☑ |
| 06 Add / Edit | Taps Save with an empty item name | Shows `"Please enter an item name"`, stays on screen | ☑ |
| 06 Add / Edit | Taps Save with valid fields | Adds/updates item in `pantryProvider`, shows `"Saved"`, pops back | ☑ |
| 07 Scan Barcode | Scans a retail barcode with the rear camera | Checks the local barcode cache, then Open Food Facts; unknown/offline codes open manual entry | ☑ |
| 07 Scan Barcode | Taps Add to Pantry or Enter manually | Adds scanned item to `pantryProvider` or pushes `/add-item` | ☑ |
| 08 Recipes | Types in Search recipes... or taps category chip | Filters recipe list live by query and category | ☑ |
| 08 Recipes | Taps any recipe card | Pushes `/recipe-detail/:id` for that exact recipe | ☑ |
| 09 Recipe Detail | Taps Add X missing to shopping list | Appends missing ingredients to `shoppingListProvider` and goes to `/shopping-list` | ☑ |
| 10 Shopping List | Submits a new item in Add an item... | Adds item to `TO BUY` in `shoppingListProvider` | ☑ |
| 10 Shopping List | Taps a checkbox on a grocery item | Moves item between `TO BUY` and `IN THE TROLLEY` | ☑ |
| 10 Shopping List | Taps Move X checked items to pantry | Transfers checked items into `pantryProvider` and navigates to `/pantry` | ☑ |
| 11 Settings | Toggles Expiry Alerts or changes reminder time / days | Persists preferences locally and reconciles scheduled OS notifications | ☑ |
| 11 Settings | Taps Sync now or Sign out | Updates sync timestamp with `SnackBar` / navigates to `/welcome` | ☑ |

Expiry reminders are scheduled on-device (Android/iOS) using local time. Defaults are three and one day before expiry at 09:00. Reminder days, time, and the enabled state can be changed in Settings; tapping a reminder opens Pantry filtered to Expiring Soon items.

Guest mode can also start without connectivity. In that case, pantry items are stored locally on the device and are merged into the signed-in account after the user registers or signs in while online.

## Layout

### Layout Refinement Checklist

- [x] Consistent `AppBar` style, clear title, and back navigation across screens
- [x] Spacing standardized using `Gap` (`8`, `16`, `24`)
- [x] Typography uses `Theme.of(context).textTheme` instead of hard-coded font sizes
- [x] Tested with zero overflow stripes at `360 px`, `600 px`, and `1000 px` widths
- [x] Forms wrapped in scrollable containers (`ListView`) so the keyboard never hides fields
- [x] Minimum `48 px` tap targets on primary buttons and interactive tiles
- [x] Readable text contrast across both light and dark themes (`ThemeMode.system`)
- [x] Shared widgets (`AppCard`, `PrimaryButton`, `SectionTitle`, `ScreenBody`) reused consistently
- [x] Empty-list states and loading indicators present
- [x] Responsive multi-column grid via `LayoutBuilder` on wide screens (`> 600 px` and `> 900 px`)

## Data

### Architecture & Chosen Paths (Mixed)
This project uses a **Mixed** persistence architecture built on **Riverpod** and the **Repository Pattern**. UI screens communicate exclusively with abstract repository contracts (`AuthRepository`, `PantryRepository`, `FavoritesRepository`, `ShoppingRepository`, `RecipesRepository`) and never call Drift, Cloud Firestore, or `http` directly.

- **Path A — Drift (Local SQLite):** Offline persistence for the Shopping List (`ShoppingItemRows`) and starred pantry staples (`FavoriteRows`).
- **Path B — Firebase Auth & Cloud Firestore:** Email/Password authentication, Anonymous guest sessions with account linking, and cloud-synced pantry inventory (`users/{uid}/pantry`) with offline disk caching (`persistenceEnabled: true`).
- **Path C — REST API (TheMealDB):** Live recipe search, category filtering, and ingredient matching against non-expired Firestore pantry items (`https://www.themealdb.com/api/json/v1/1/`).

### Data Map

| Screen | Data it shows or changes | Source (Drift / Firestore / API / none) | Read, Add, Update, Delete |
| :--- | :--- | :--- | :--- |
| 01 Welcome | Initializes or resumes anonymous guest session | Firestore (Firebase Auth) | Create session |
| 02 Auth | Email/password sign-in, registration, and guest account linking | Firestore (Firebase Auth) | Read, Add, Update |
| 03 Home | Expiring pantry items, live sync status badge, and top matched recipes | Firestore + Drift + API (TheMealDB) | Read |
| 04 Pantry | Pantry inventory grouped/filtered by storage zone, swipe-to-delete with Undo | Firestore + Drift | Read, Add (Undo), Delete |
| 05 Item Detail | Single pantry item details, staple star toggle, and delete confirmation | Firestore + Drift | Read, Update, Delete |
| 06 Add / Edit Item | Create new pantry item or update existing item name, quantity, zone, and expiry | Firestore | Read, Add, Update |
| 07 Scan Barcode | Barcode lookup and product-name cache; scanned products continue to Add Item | Drift + Open Food Facts + Firestore | Read, Add |
| 08 Recipes | Live recipe search, category filter, and pantry ingredient match percentage | API (TheMealDB) + Firestore | Read |
| 09 Recipe Detail | Recipe ingredients/instructions matched to pantry, plus adding missing items to list | API (TheMealDB) + Firestore + Drift | Read, Add (to Drift list) |
| 10 Shopping List | Grocery checklist (`TO BUY` / `IN THE TROLLEY`) and batch move to pantry | Drift + Firestore | Read, Add, Update, Delete |
| 11 Settings & Credits | Account status, sign out, manual Firestore sync, alert preferences, and credits | Firestore (Firebase Auth) + SharedPreferences | Read, Update |

