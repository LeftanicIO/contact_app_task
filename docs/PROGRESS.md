# Contact App — Progress & Handoff Document

> This file is the **single source of truth** for continuing this project in a new chat.
> Update it after every meaningful change (append to the Change Log, keep the
> "Current state" section accurate). It is intentionally separate from `README.md`.

Last updated: 2026-11-28

---

## 1. Current state (read this first)

| Item | Status |
|---|---|
| Flutter project scaffold | ✅ |
| Figma design reviewed | ✅ all 7 screens + spec board |
| Design tokens (colors) | ✅ `lib/core/theme/app_colors.dart` |
| Theme (text / input / button / FAB) | ✅ `lib/core/theme/app_theme.dart` |
| Image / logo assets | ✅ `assets/` (see §7) |
| Lottie animations | ✅ `assets/animations/` + `lottie` package |
| UI: splash, home (empty + grid), add sheet, contact card | ✅ |
| Model + persistence (`shared_preferences`, JSON) | ✅ |
| Image picking (gallery → app documents folder) | ✅ |
| Feedback: snackbars, fade transitions, Lottie fallbacks | ✅ |
| Tests | ✅ **12 passing** (2 model, 6 validators, 4 widget) |
| `flutter analyze` | ✅ No issues found |
| `flutter build apk --debug` | ✅ builds |
| Run on emulator (Pixel_9, 1080 × 2424) | ✅ exercised end to end |

The app is **functional end to end**: splash → empty home with the Lottie →
add a contact (with or without a photo) → card appears in the grid → delete →
contacts survive an app restart. See §6 for screenshots.

Optional polish ideas remain in §12. Nothing is broken or half-finished.

### Repository

- Git repo, single commit `063b6b7 "First Stage DONE"` (2026-11-26) containing the
  complete first stage.
- The **polish pass** (snackbars, `AnimatedSwitcher`, Lottie `errorBuilder`,
  `test/home_screen_test.dart`, `docs/screenshots/`) is **uncommitted** at the time
  of writing — see `git status`.

---

## 2. Source design (Figma)

- **URL:** https://www.figma.com/design/AJKUAZ1gmwTWd72MHI7L9y/Contact-App--Copy-?node-id=54-1540
- **File key:** `AJKUAZ1gmwTWd72MHI7L9y`
- **File name:** `Contact App (Copy)` — "Route Mobile Diploma" task
- **Pages:**
  - `Documentation` — spec board (goal, colors, typography, buttons, fields, annotations).
  - `UI` — 7 phone frames, each **402 × 874** (exported at 4× = 1608 × 3496):
    1. `Splash Screen`
    2. `Home Screen` (empty state)
    3. `Bottom Nav Bar Screen` (add-contact bottom sheet, empty)
    4. `Bottom Nav bar Keybord Open` (keyboard open)
    5. `Bottom Nav bar Data Entered` (form filled + avatar preview)
    6. `Home Screen` (populated, 4 cards)
    7. `Home Screen Counf Full` (full list, 6 cards)
  - `Assets` — logo vector group (`Group 6`) + background rect (`Group 1`).

### How assets were obtained (repeatable recipe)

1. Open the file in the in-app browser (`browser.tabs.open`).
2. Select a frame in the Layers panel → right sidebar → **Export** →
   add export settings → scale `4x`, format `PNG` → **Export**.
   (Figma zips the result when a layer has 2+ export rows — keep exactly one row.)
3. `browser.files.get` copies the download to a server path, then crop with
   `System.Drawing` (`DrawImage` with a source `Rectangle`).
4. The logo was also exported as **SVG** (`Group 6`, 256 × 88, gold `#FFF1D4`
   strokes, transparent background) → `assets/logo/route_logo.svg`.

---

## 3. Design tokens

### Colors (exact values from the Figma "Colors" section)

| Token | Hex | Usage |
|---|---|---|
| Dark Blue | `#29384D` | App background, input fill, text on gold |
| White | `#FFFFFF` | Card highlight text, delete icon |
| Light Blue | `#E2F4F6` | Hints, secondary/body text on dark blue |
| Gold | `#FFF1D4` | Primary buttons, titles, borders, logo, cards |
| Red | `#EE403D` | Delete button, input error border |

Derived (used in code, not in the spec sheet):
`goldPressed = #E9D9B8` (pressed overlay), `overlay = transparent`.

Code: `lib/core/theme/app_colors.dart`.

### Typography (from the spec board)

| Style | Size | Weight | Color |
|---|---|---|---|
| Title Large | ≥ 20 | Bold | Gold |
| Title Medium | ≥ 16 | Bold | Gold |
| Body Small | ≥ 10 | Regular | Gold |

### Buttons ("Elevated Button")

- Background `#FFF1D4`, foreground `#29384D`, font 16 regular, centered
- Border radius 10, padding 16, overlay transparent

### Text fields

- Fill `#29384D`, hint `#E2F4F6` @16 regular
- Radius 16, border width 2, border `#FFF1D4`
- Padding 16, error border width 2, error `#EE403D`, cursor `#FFF1D4`

### Other measurements observed in the mockups

- Phone frame 402 × 874 (outer radius ≈ 40 is the device mockup only — ignored)
- Cards / buttons / avatars: radius ≈ 16
- FAB: 56 × 56, gold, radius 16, plus icon dark blue
- Contact card: photo on top (top corners rounded), gold body with email + phone
  rows, full-width red **Delete** button
- Header: gold outline "Route" wordmark, top-left, ~36 px tall in the app

---

## 4. Product behaviour (from the spec board annotations)

- Goal: smooth, user-friendly mobile app to manage contacts with clean, modern UI.
- **Splash** → logo on dark blue, then Home after 2 s.
- **Home (empty)**: `empty_list.json` Lottie + "There is No Contacts Added Here"
  + gold FAB. (Fallback: `empty_state.png` if the animation fails to load.)
- **FAB** opens the add-contact bottom sheet (rounded top corners, dark blue).
- **Add contact sheet**: avatar/image picker (gallery; shows `image_picker.json`
  Lottie while empty), fields User Name / User Email / User Phone, gold
  "Enter user" button. A live preview card shows the entered data.
- **Save** validates, adds the contact, closes the sheet, shows a gold
  "Contact added" snackbar.
- **FAB hides** once there are 6 contacts (`contacts.length >= 6`), as in the mockups.
- **Contact card**: photo, name pill, email, phone, red Delete button.
- **Delete** removes the contact immediately and shows "Contact deleted".
  (The mockup also has a floating delete FAB in the full-list state — not implemented;
  the per-card buttons are used instead.)
- Keyboard-open state stays usable: `isScrollControlled` + `viewInsets.bottom` padding.
- Empty ↔ grid changes fade with a 250 ms `AnimatedSwitcher`.

---

## 5. Screens (design reference images)

Exported reference renders live in `docs/design/screens/` (1× PNG, 402 × 874):

| File | Screen |
|---|---|
| `01_splash.png` | Splash |
| `02_home_empty.png` | Home — empty state |
| `03_add_contact_empty.png` | Add contact sheet (empty) |
| `04_add_contact_keyboard.png` | Add contact + keyboard |
| `05_add_contact_filled.png` | Add contact — filled with avatar preview |
| `06_home_full_list.png` | Home — populated full list |

> Missing: the 4-card "Home Screen (populated)" render. `06_home_full_list.png`
> covers the same layout; re-export from Figma if a 4-card reference is needed.

---

## 6. Emulator screenshots (the built app)

Captured on the `Pixel_9` emulator (1080 × 2424) with
`adb exec-out screencap -p > file.png`, saved in `docs/screenshots/`:

| File | What it shows |
|---|---|
| `01_splash.png` | Splash with the Route logo |
| `02_add_sheet.png` | Bottom sheet right after opening the FAB |
| `03_form_filled.png` | Sheet with the keyboard open and data typed |
| `04_home_one_card.png` | Home with one contact card |
| `05_home_six_cards.png` | Full list — FAB hidden |
| `06_card_with_photo.png` | Card with a photo picked from the gallery |
| `07_after_restart.png` | Same list after a full app restart (persistence) |
| `08_delete_snackbar.png` | "Contact deleted" snackbar + FAB back after 5 contacts |
| `09_sheet_filled.png` | Live preview + 3 filled fields + gold "Enter user" |
| `10_added_snackbar.png` | "Contact added" snackbar + the new card |

---

## 7. Assets inventory

All registered in `pubspec.yaml` under `flutter: assets:`.

| Path | Size | Source / notes |
|---|---|---|
| `assets/images/contacts/messi_trophy.jpg` | 471 × 471 | Cropped from `Bottom Nav bar Data Entered` avatar |
| `assets/images/contacts/el_balf.jpg` | 520 × 520 | Cropped from `Home Screen Counf Full` card 2, above the name pill |
| `assets/images/contacts/goat.jpg` | 460 × 460 | Cropped from the full-list card 3 |
| `assets/images/contacts/messi_portrait.jpg` | 520 × 520 | Cropped from the full-list card 4 |
| `assets/images/empty_state.png` | 698 × 452 | "No contacts" illustration on `#29384D` (Lottie fallback) |
| `assets/images/image_placeholder.png` | 551 × 551 | Gold-outlined avatar placeholder (not used yet) |
| `assets/logo/route_logo.png` | 786 × 288 | Wordmark, opaque `#29384D` background |
| `assets/logo/route_logo.svg` | 256 × 88 | Vector wordmark (needs `flutter_svg`; not used) |
| `assets/animations/empty_list.json` | 7.3 KB | Lottie, 500×500, 30 fps, 3 s — empty state |
| `assets/animations/image_picker.json` | 23.5 KB | Lottie, 400×400, 30 fps, 3 s — avatar picker |

Notes / limitations:

- The four contact photos are **demo data** cropped from the mockup.
- `empty_state.png`, `image_placeholder.png`, `route_logo.png` have `#29384D`
  baked in — only use them on the dark-blue background.
- **Icons are Material Icons** (`Icons.add`, `Icons.delete`, `Icons.email_outlined`,
  `Icons.phone`, `Icons.person_outline`, `Icons.add_a_photo_outlined`) to stay crisp
  and avoid an SVG dependency.
- The Lottie palettes were checked: `empty_list` = gold `#FFF1D4` + `#404040`,
  `image_picker` = gold/cream/white — no recoloring needed.

---

## 8. Project structure (current)

```
contact_app_task/
├── assets/
│   ├── images/
│   │   ├── contacts/ (4 demo photos)
│   │   ├── empty_state.png
│   │   └── image_placeholder.png
│   ├── logo/
│   │   ├── route_logo.png
│   │   └── route_logo.svg
│   └── animations/
│       ├── empty_list.json
│       └── image_picker.json
├── docs/
│   ├── PROGRESS.md              ← this file
│   ├── design/screens/          ← Figma 1× reference renders
│   └── screenshots/             ← emulator screenshots of the built app
├── lib/
│   ├── main.dart                ← runApp + MaterialApp + theme
│   ├── core/theme/
│   │   ├── app_colors.dart      ← palette + semantic aliases
│   │   └── app_theme.dart       ← ThemeData (text, input, button, FAB, cursor)
│   ├── models/contact.dart      ← id/name/email/phone/imagePath + toJson/fromJson
│   ├── services/contact_storage.dart ← load/save the list via shared_preferences
│   ├── utils/validators.dart    ← name / email / phone validation
│   ├── screens/
│   │   ├── splash_screen.dart       ← logo, 2 s, pushReplacement → Home
│   │   ├── home_screen.dart         ← state, empty Lottie, grid, FAB, snackbars
│   │   └── add_contact_screen.dart  ← AddContactSheet (bottom-sheet content)
│   └── widgets/
│       ├── contact_card.dart        ← photo, name pill, email/phone, Delete
│       └── app_text_field.dart      ← shared TextFormField wrapper
├── test/
│   ├── contact_test.dart            ← JSON round-trip
│   ├── validators_test.dart         ← name/email/phone rules
│   └── home_screen_test.dart        ← empty state, add+delete, validation, FAB
└── pubspec.yaml
```

Dependencies: `flutter`, `lottie: ^3.3.1` (resolved 3.8.2), `image_picker: ^1.1.2`,
`path_provider: ^2.1.4`, `shared_preferences: ^2.3.2`; dev: `flutter_test`,
`flutter_lints: ^6.0.0`. SDK constraint `^3.13.4`, Flutter 3.47.5.

### Platform notes

- **Android:** `android/gradle.properties` has `kotlin.incremental=false` because the
  Kotlin incremental cache failed to close on this Windows machine
  ("Could not close incremental caches in …shared_preferences_android").
  Builds are slower but reliable; `flutter clean` alone did **not** fix it.
- **iOS:** `NSPhotoLibraryUsageDescription` added to `ios/Runner/Info.plist`.
- Android gallery picking uses the Photo Picker — no storage permission needed.

---

## 9. How the code works (beginner tour)

- `main.dart` → `RouteApp` → `MaterialApp(theme: AppTheme.dark, home: SplashScreen())`.
- `SplashScreen` waits 2 s (`Future.delayed`) then `pushReplacement` → `HomeScreen`.
- `HomeScreen` is the only stateful screen:
  - `_contacts` (List<Contact>) is the whole app state;
  - `initState` → `ContactStorage.loadContacts()`;
  - every add/delete does `setState(...)` and `ContactStorage.saveContacts(...)`;
  - `_isLoading` shows a gold spinner while storage is read;
  - `_contacts.isEmpty` → Lottie empty state, otherwise a 2-column `GridView`
    (`childAspectRatio: 0.60`, 16 px gaps);
  - the FAB is `null` when `_contacts.length >= 6`;
  - `_showMessage` displays the gold snackbars.
- `AddContactSheet` (opened with `showModalBottomSheet`, `isScrollControlled: true`):
  - `Form` + `GlobalKey<FormState>`; each field uses `Validators.*`;
  - `onChanged: (_) => setState(() {})` refreshes the live preview while typing;
  - tapping the avatar box runs `ImagePicker().pickImage(source: gallery)`, copies the
    file into `getApplicationDocumentsDirectory()` and stores that path;
  - "Enter user" validates, builds the `Contact`, calls `onSave`, pops the sheet.
- `ContactStorage` stores the whole list as one JSON string under the `contacts` key;
  broken JSON falls back to an empty list instead of crashing.
- `ContactCard` shows the photo (`Image.file` if it still exists), otherwise a
  person icon placeholder; the name sits in a gold pill over the photo.

---

## 10. Tests

`flutter test` → 12 passing.

| File | Covers |
|---|---|
| `test/contact_test.dart` | `toJson`/`fromJson` round-trip; `imagePath` optional |
| `test/validators_test.dart` | valid/invalid name, email, phone |
| `test/home_screen_test.dart` | empty state + FAB; add via sheet then delete; validation errors block saving; FAB hidden at 6 contacts |

The widget tests seed `SharedPreferences.setMockInitialValues(...)` and pump fixed
durations instead of `pumpAndSettle` (the Lottie animations repeat forever).

---

## 11. Change log

### 2026-11-28 — Polish pass (Phase 4)
- `lib/screens/home_screen.dart`
  - Gold floating `SnackBar` feedback: "Contact added" / "Contact deleted"
    (`_showMessage`, hides the previous snackbar first).
  - `AnimatedSwitcher` (250 ms) fades between the empty state and the grid.
  - `Lottie.asset(..., errorBuilder: ...)` falls back to `empty_state.png` if the
    animation cannot be decoded.
- `lib/screens/add_contact_screen.dart`
  - `Lottie.asset(..., errorBuilder: ...)` falls back to an
    `Icons.add_a_photo_outlined` icon.
- `test/home_screen_test.dart` (new) — 4 widget tests: empty state, add + delete
  flow, validation errors, FAB hidden with 6 contacts.
- `docs/screenshots/` (new) — 10 emulator screenshots of the built app.
- Verified again on the `Pixel_9` emulator: delete → "Contact deleted" snackbar and
  the FAB returns at 5 contacts; add → "Contact added" snackbar and the new card.
- `flutter analyze` → No issues found; `flutter test` → 12 passing;
  `flutter build apk --debug` → OK.

### 2026-11-26 — Full build: UI + CRUD + persistence + tests
- Added dependencies `image_picker: ^1.1.2`, `path_provider: ^2.1.4`,
  `shared_preferences: ^2.3.2` (kept `lottie: ^3.3.1`).
- `lib/core/theme/app_theme.dart` — dark ThemeData: gold text styles, input theme
  (dark blue fill, light blue hint 16, radius 16, 2 px gold border, red error,
  gold cursor), elevated-button theme (gold, radius 16, 56 px min height), gold FAB.
- `lib/models/contact.dart` — `id`, `name`, `email`, `phone`, `imagePath?`,
  `toJson` / `fromJson`.
- `lib/services/contact_storage.dart` — JSON list under the `contacts` key.
- `lib/utils/validators.dart` — name / email / phone validators.
- `lib/screens/splash_screen.dart` — logo, 2 s, `pushReplacement` → Home.
- `lib/screens/home_screen.dart` — state, loading spinner, empty Lottie, grid,
  FAB hidden at 6, add/delete + save.
- `lib/screens/add_contact_screen.dart` — `AddContactSheet` with live preview,
  avatar picker, 3 fields, keyboard-safe layout.
- `lib/widgets/contact_card.dart`, `lib/widgets/app_text_field.dart`.
- `lib/main.dart` — `RouteApp`.
- `android/gradle.properties` — `kotlin.incremental=false` (Gradle cache workaround).
- `ios/Runner/Info.plist` — `NSPhotoLibraryUsageDescription`.
- Tests: `test/contact_test.dart`, `test/validators_test.dart` (8 tests).
- Verified on the emulator: splash → empty → sheet → keyboard → filled → save →
  6 cards (FAB hidden) → delete → restart (data persisted) → photo from gallery.
- Committed by the project owner as `063b6b7 "First Stage DONE"`.

### 2026-11-26 — Lottie animations added
- Copied user-provided files to `assets/animations/`:
  `empty_list.json` (500×500, 3 s) and `image_picker.json` (400×400, 3 s).
- Added `lottie: ^3.3.1` (resolved **3.8.2**), `flutter pub get` OK.
- Registered `assets/animations/` in `pubspec.yaml`.

### 2026-11-26 — Assets, colors, docs
- Inspected the Figma file end-to-end (documentation board + 7 UI screens + assets page).
- Exported all 7 UI frames at 4×; saved 1× reference renders to `docs/design/screens/`.
- Extracted and cropped: 4 contact photos, empty-state illustration, avatar
  placeholder, logo PNG; exported the logo as SVG.
- Created `assets/images/`, `assets/images/contacts/`, `assets/logo/`; registered them.
- Added `lib/core/theme/app_colors.dart` and this handoff document.

### 2026-11-26 — (earlier) Discovery
- Confirmed project scaffold (`pubspec.yaml`, `lib/main.dart`, android/ios folders).
- Read the Figma task spec: colors, typography, buttons, fields, screens, behaviour.

---

## 12. Build plan & decisions (executed)

Guiding rule used: every phase ends with `flutter analyze` clean and a runnable app;
the UI is matched against `docs/design/screens/` before data logic is added.
Audience: **beginner level** — plain `StatefulWidget` + `setState`, no provider /
riverpod / bloc / code generation.

### Locked decisions

| Question | Decision | Why |
|---|---|---|
| Persistence | `shared_preferences`, contacts as one JSON string | one dependency, no SQL |
| State | `setState` in `HomeScreen` | no extra packages |
| FAB at 6 contacts | hidden when `contacts.length >= 6` | matches the mockup |
| Edit contact | not included (delete only) | mockups only show delete |
| Splash | auto-navigate after 2 s | one `Future.delayed` |
| Icons | built-in `Icons.*` | no SVG package |
| Animations | `Lottie.asset(...)` | files already provided |

### Phase status

| Phase | Content | Status |
|---|---|---|
| 0 — Foundation | theme, shared widgets, `main.dart` | ✅ (asset paths kept inline; no `app_assets.dart`) |
| 1 — Static UI | splash, home empty, card, add sheet, grid + full list | ✅ |
| 2 — Model + CRUD | `Contact`, `setState` CRUD, live preview, validation | ✅ |
| 3 — Image + storage | `image_picker`, `path_provider`, `shared_preferences` | ✅ |
| 4 — Polish + tests | snackbars, fade transitions, Lottie fallbacks, tests | ✅ (12 tests) |
| 5 — Docs | this file + emulator screenshots | ✅ |

### Optional next steps (not required by the task)

1. Card insert/remove animation (`AnimatedList`) instead of only the body fade.
2. Camera option in addition to gallery (`ImageSource.camera`).
3. Edit-contact flow (tap a card → pre-filled sheet).
4. Delete confirmation dialog.
5. Use `image_placeholder.png` instead of the person icon for contacts without photos.
6. Export the exact Figma icon glyphs as SVG if pixel-perfect icons are required.
7. Commit the polish pass (`git add -A && git commit -m "Polish pass"`).

---

## 13. How to resume in a new chat

Paste this to the next assistant:

> Read `docs/PROGRESS.md` in `D:\flutter_code\flutter_tasks\contact_app\contact_app_task`.
> The app is built and working (UI + CRUD + shared_preferences + image picking +
> 12 passing tests). §12 lists the optional polish items. Keep the Change Log
> updated and run `flutter analyze` / `flutter test` after changes.
> Design reference: `docs/design/screens/`, screenshots: `docs/screenshots/`,
> Figma file `AJKUAZ1gmwTWd72MHI7L9y`.

Useful commands:

```powershell
cd D:\flutter_code\flutter_tasks\contact_app\contact_app_task
flutter pub get
flutter analyze
flutter test
flutter run

# emulator used during development
flutter emulators --launch Pixel_9
# adb is not on PATH on this machine:
C:\dev\tools\Android\Sdk\platform-tools\adb.exe devices
```

### Gotchas

- Windows: Gradle Kotlin incremental caches fail to close → keep
  `kotlin.incremental=false` in `android/gradle.properties`.
- `flutter emulators --launch` prints nothing; wait ~30–60 s, then check
  `adb devices` for `emulator-5554` and `getprop sys.boot_completed` = 1.
- Screenshots: `adb exec-out screencap -p > file.png`; coordinates are in device
  pixels (1080 × 2424 on Pixel_9), so scale any 824-wide preview by ~1.31.
- After installing a new APK, `am force-stop` + `am start` to be sure the new code
  runs; the first launch right after boot can take several seconds.
- Widget tests must not use `pumpAndSettle` (repeating Lottie animations).
- The Figma tab was closed mid-session; reopen the URL above to export anything else.
