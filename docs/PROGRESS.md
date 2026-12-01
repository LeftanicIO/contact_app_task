# Contact App — Progress Notes

> This file tracks the project's current state, design references, decisions and
> change log. Update it after every meaningful change (append to the Change Log,
> keep the "Current state" section accurate). It is separate from `README.md`.

Last updated: 2026-12-01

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
| Image picking (camera / gallery → app documents folder) | ✅ |
| Feedback: snackbars, fade transitions, Lottie fallbacks | ✅ |
| Splash logo fade-in + card enter/exit animation | ✅ |
| Avatar source chooser (camera **and** gallery) | ✅ |
| Layout QA (360 × 640 screen, 1.3× font scale) | ✅ no overflow |
| Edit contact (tap a card → pre-filled sheet) | ✅ |
| Undo after delete + delete-all confirmation | ✅ |
| Red delete-all button in the full list (as in the mockup) | ✅ |
| Tests | ✅ **16 passing** (2 model, 6 validators, 8 widget) |
| On-device integration test (`integration_test/`) | ✅ runs on the emulator |
| `flutter analyze` | ✅ No issues found |
| `flutter build apk --debug` | ✅ builds |
| Run on emulator (Pixel_9, 1080 × 2424) | ✅ exercised end to end |

The app is **functional end to end**: splash → empty home with the Lottie →
add a contact (with or without a photo) → card appears in the grid → tap a card to
edit it → delete (with Undo) → all contacts survive an app restart.
See §6 for screenshots.

Optional polish ideas remain in §12. Nothing is broken or half-finished.

### Repository

- Git repo, commits:
  - `063b6b7 "First Stage DONE"` (2026-11-26) — scaffold, assets, first UI build.
  - `5297401 "Second Stage DONE"` (2026-11-28) — snackbars, transitions,
    widget tests, docs + first 10 screenshots.
  - `c3b49b7 "Third Stage DONE"` (2026-12-01) — splash/card animations, camera
    chooser, `useSafeArea`, edit flow, Undo, red delete-all FAB, integration test,
    docs, screenshots 11–22.
  - Later commits only update this document and strip source comments.
- The working tree was **clean** after that commit. Check `git status` before
  starting new work.

### Docs layout

- **Source of truth:** `contact_app_task\docs\PROGRESS.md` (this file).
- `D:\flutter_code\flutter_tasks\contact_app\PROGRESS.md` (one level above the
  project) is a **mirror** kept for convenience. It was a stale 2026-11-26 snapshot
  until 2026-11-28; it is now synced from this file. Always edit this one first and
  re-copy it over the mirror.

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
- **Access:** the Figma file is view-only public; the in-app browser was signed in as
  the user.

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
- **Splash** → logo fades in, then Home after 2 s.
- **Home (empty)**: `empty_list.json` Lottie + "There is No Contacts Added Here"
  + gold FAB. (Fallback: `empty_state.png` if the animation fails to load.)
- **FAB** opens the add-contact bottom sheet (rounded top corners, dark blue,
  stays below the status bar even when the keyboard is open).
- **Add contact sheet**: tapping the avatar opens a small chooser —
  **Take a photo** (camera) or **Choose from gallery** — while empty it shows the
  `image_picker.json` Lottie; fields User Name / User Email / User Phone; gold
  "Enter user" button. A live preview card shows the entered data.
- **Save** validates, adds the contact, closes the sheet, shows a gold
  "Contact added" snackbar.
- **FAB swaps when full**: the gold "+" becomes a **red trash button** once there are
  6 contacts (`contacts.length >= 6`), exactly as in the full-list mockup. It asks
  "Delete all contacts?" before wiping the list.
- **Contact card**: photo (or a person icon when there is none), name pill, email,
  phone, red Delete button.
- **Edit** — tapping a card (anywhere except Delete) reopens the same sheet with the
  contact's data pre-filled; the button reads **"Save changes"**, and saving replaces
  the card in place (same id) and shows a gold "Contact updated" snackbar.
- **Delete** fades the card out (~200 ms, slight shrink) and then removes it,
  showing a "Contact deleted" snackbar with an **Undo** action (4 s). Undo puts the
  contact back in the same position and shows "Contact restored".
- Keyboard-open state stays usable: `isScrollControlled` + `viewInsets.bottom` padding
  and `useSafeArea: true` (the sheet top never goes under the status bar).
- Empty ↔ grid changes fade with a 250 ms `AnimatedSwitcher`; each new card fades and
  scales in (250 ms, keyed by contact id so it does not replay on rebuilds).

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
| `05_home_six_cards.png` | Full list (FAB hidden — captured before the red full-list FAB was added; see `19_…`) |
| `06_card_with_photo.png` | Card with a photo picked from the gallery |
| `07_after_restart.png` | Same list after a full app restart (persistence) |
| `08_delete_snackbar.png` | "Contact deleted" snackbar + FAB back after 5 contacts |
| `09_sheet_filled.png` | Live preview + 3 filled fields + gold "Enter user" |
| `10_added_snackbar.png` | "Contact added" snackbar + the new card |
| `11_image_source_chooser.png` | "Take a photo" / "Choose from gallery" chooser |
| `12_camera_photo.png` | Photo taken with the camera shown in the live preview |
| `13_small_screen_360x640.png` | Layout QA — 360 × 640 logical screen |
| `14_small_screen_keyboard.png` | Layout QA — keyboard open, sheet below the status bar |
| `15_font_scale_130.png` | Layout QA — 1.3× system font scale, no overflow |
| `16_delete_fade.png` | Card mid-fade after tapping Delete (before removal) |
| `17_edit_sheet_prefilled.png` | Edit mode — sheet opened from a card, fields pre-filled |
| `18_contact_updated.png` | "Contact updated" snackbar + renamed card |
| `19_full_list_red_fab.png` | Full list (6) — red trash FAB, as in the mockup |
| `20_undo_snackbar.png` | "Contact deleted" snackbar with the Undo action |
| `21_contact_restored.png` | "Contact restored" after tapping Undo |
| `22_delete_all_dialog.png` | "Delete all contacts?" confirmation dialog |

---

## 7. Assets inventory

All registered in `pubspec.yaml` under `flutter: assets:`.

| Path | Size | Source / notes |
|---|---|---|
| `assets/images/contacts/messi_trophy.jpg` | 471 × 471 | Cropped from `Bottom Nav bar Data Entered` avatar (clean, no overlay) |
| `assets/images/contacts/el_balf.jpg` | 520 × 520 | Cropped from `Home Screen Counf Full` card 2, above the name pill |
| `assets/images/contacts/goat.jpg` | 460 × 460 | Cropped from the full-list card 3 (skips a stray blue arc + name pill) |
| `assets/images/contacts/messi_portrait.jpg` | 520 × 520 | Cropped from the full-list card 4, above the name pill |
| `assets/images/empty_state.png` | 698 × 452 | "No contacts" illustration on `#29384D` (Lottie fallback) |
| `assets/images/image_placeholder.png` | 551 × 551 | Gold-outlined avatar placeholder, border included. Tried on the cards, but its baked-in `#29384D` background + thin border clash with the card's photo area, so the person icon is kept (see §11) |
| `assets/logo/route_logo.png` | 786 × 288 | Wordmark, opaque `#29384D` background |
| `assets/logo/route_logo.svg` | 256 × 88 | Vector wordmark (needs `flutter_svg`; not used) |
| `assets/animations/empty_list.json` | 7.3 KB | Lottie, 500×500, 30 fps, 3 s — empty state |
| `assets/animations/image_picker.json` | 23.5 KB | Lottie, 400×400, 30 fps, 3 s — avatar picker |

The animations were provided by the user from
`D:\flutter_code\contact app materials\Animations\`.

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
│   │   └── add_contact_screen.dart  ← AddContactSheet (add **and** edit modes)
│   └── widgets/
│       ├── contact_card.dart        ← photo, name pill, email/phone, Delete, onTap
│       └── app_text_field.dart      ← shared TextFormField wrapper
├── test/
│   ├── contact_test.dart            ← JSON round-trip
│   ├── validators_test.dart         ← name/email/phone rules
│   └── home_screen_test.dart        ← empty state, add, edit, delete+undo, delete all, FAB
├── integration_test/
│   └── app_test.dart                ← runs the real app on a device: add → edit → delete → undo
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
- **iOS:** `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` added to
  `ios/Runner/Info.plist` (gallery + camera).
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
  - `_openContactSheet({Contact? contact})` is used by both the FAB (no contact =
    add) and by tapping a card (a contact = edit); `_addContact` / `_updateContact`
    are passed as `onSave`;
  - `_updateContact` finds the contact by id and replaces it, so the card keeps its
    position and its entrance animation does not replay;
  - `_contacts.isEmpty` → Lottie empty state, otherwise a 2-column `GridView`
    (`childAspectRatio: 0.60`, 16 px gaps); each card is wrapped in a
    `TweenAnimationBuilder` keyed by `contact.id` for the entrance animation, and in
    `AnimatedOpacity` + `AnimatedScale` for the fade-out;
  - deleting sets `_removingId` (the card animates out), then after 220 ms the
    contact is removed from the list and saved; the snackbar carries an **Undo**
    action that calls `_undoDelete(contact, index)` and puts it back in place
    (a `_undoRequested` flag stops the pending removal if Undo is tapped quickly);
  - `_buildFab()` returns the gold "+" while there is room, and a **red trash**
    button at 6 contacts; that button calls `_confirmDeleteAll()`, which shows an
    `AlertDialog` and only clears the list when the user confirms;
  - `_showMessage` displays the gold snackbars (2 s, or 4 s when it has an action).
- `AddContactSheet` (opened with `showModalBottomSheet`, `isScrollControlled: true`):
  - has two modes: `contact == null` → add (button "Enter user"), otherwise edit
    (fields pre-filled in `initState`, button "Save changes");
  - `Form` + `GlobalKey<FormState>`; each field uses `Validators.*`;
  - `onChanged: (_) => setState(() {})` refreshes the live preview while typing;
  - tapping the avatar box opens a small chooser (camera / gallery), then runs
    `ImagePicker().pickImage(source: ...)`, copies the file into
    `getApplicationDocumentsDirectory()` and stores that path;
  - saving validates, builds the `Contact` (keeping `widget.contact?.id` when
    editing), calls `onSave`, pops the sheet.
- `ContactStorage` stores the whole list as one JSON string under the `contacts` key;
  broken JSON falls back to an empty list instead of crashing.
- `ContactCard` shows the photo (`Image.file` if it still exists), otherwise a
  person icon placeholder; the name sits in a gold pill over the photo. The whole
  card is wrapped in a `GestureDetector(onTap: onTap)`; the Delete button is a child
  so it wins the tap and does not open the edit sheet.

---

## 10. Tests

`flutter test` → 16 passing.

| File | Covers |
|---|---|
| `test/contact_test.dart` | `toJson`/`fromJson` round-trip; `imagePath` optional |
| `test/validators_test.dart` | valid/invalid name, email, phone |
| `test/home_screen_test.dart` | empty state + FAB; add via sheet then delete; validation errors block saving; card fades out before removal; tapping a card opens the pre-filled edit sheet and saving renames it; Undo restores a deleted contact; the red full-list button asks before deleting all; the "+" is swapped for the red button at 6 contacts |

The widget tests seed `SharedPreferences.setMockInitialValues(...)` and pump fixed
durations instead of `pumpAndSettle` (the Lottie animations repeat forever).

### On-device integration test

`integration_test/app_test.dart` launches the **real app** (splash included) on a
connected device and drives: add → edit → delete → Undo → delete, then checks that
`shared_preferences` ends up with `[]`. Run it with the emulator/phone connected:

```powershell
flutter test integration_test/app_test.dart -d emulator-5554
```

It waits for widgets with a `pumpUntil` helper instead of fixed sleeps, and clears
the saved contacts at the start so it always begins from the empty state.

---

## 11. Change log

### 2026-12-01 — Source cleanup
- Removed every comment from `lib/`, `test/` and `integration_test/`, plus the
  extra note in `android/gradle.properties`. No behaviour changed:
  `flutter analyze` is clean and all 16 tests pass.
- Reworded the project notes so they read as plain project documentation.

### 2026-12-01 — Undo, delete-all FAB, on-device test
- `lib/screens/home_screen.dart`
  - **Undo**: `_deleteContact` remembers the contact's index and shows "Contact
    deleted" with a `SnackBarAction('Undo')`. `_undoDelete(contact, index)` puts the
    contact back in the same position (also when the 220 ms fade already finished);
    `_undoRequested` tells the pending removal to stand down. Shows "Contact
    restored".
  - `_showMessage` takes an optional `SnackBarAction` and stays 4 s when it has one.
  - **Full-list FAB**: `_buildFab()` shows the gold "+" while there is room, and a red
    trash `FloatingActionButton` at 6 contacts — matching the full-list mockup.
  - `_confirmDeleteAll()` shows a themed `AlertDialog` ("Delete all contacts?") and
    clears the list only after "Delete all", then shows "All contacts deleted".
  - `_openContactSheet` ignores taps while a card is fading out.
- `lib/widgets/contact_card.dart` — tried `image_placeholder.png` for photo-less
  cards. At `cover` its gold border was cropped, at `contain` its baked-in `#29384D`
  background made the card blend into the page, and the thin border disappeared at
  small sizes. Reverted to the crisp gold person icon and documented why.
- `test/home_screen_test.dart`
  - new "undo brings a deleted contact back in the same place" (2 contacts; delete
    the first, Undo, both back in order);
  - new "the red button in the full list asks before deleting all" (Cancel keeps the
    list, Delete all empties it);
  - replaced "hides the + button at 6" with "swaps the + button for a red delete
    button when the list is full".
- `pubspec.yaml` — added the `integration_test` dev dependency (SDK).
- `integration_test/app_test.dart` (new) — real-app test on a device: waits for the
  splash/empty state, adds "Device Test" through the sheet, edits it to "Device Test
  2", deletes + Undo, deletes again, and asserts the saved JSON is `[]`. Uses a
  `pumpUntil` helper (no `pumpAndSettle`); it needs a small extra pump before tapping
  Undo (the snackbar slides in) and waits for "Contact restored" because the new
  snackbar is queued behind the dismissed one.
- Verified: the integration test passes on `emulator-5554` (19 s); on the device the
  full list shows the red FAB, the dialog opens, Undo restores the first card.
- `flutter analyze` → No issues found; `flutter test` → 16 passing;
  `flutter build apk --debug` → OK.
- New screenshots: `19_full_list_red_fab.png`, `20_undo_snackbar.png`,
  `21_contact_restored.png`, `22_delete_all_dialog.png`.

### 2026-11-28 — Edit-contact flow + test
- `lib/screens/add_contact_screen.dart`
  - `AddContactSheet` gained an optional `contact` parameter: `null` = add (as
    before), a `Contact` = edit. In edit mode `initState` pre-fills the three
    controllers and the image path, and the button reads **"Save changes"**.
  - The saved `Contact` reuses `widget.contact?.id` so the card is replaced instead
    of duplicated.
- `lib/screens/home_screen.dart`
  - `_openAddSheet` became `_openContactSheet({Contact? contact})`; it passes the
    contact through and picks `_addContact` or `_updateContact` as `onSave`.
  - new `_updateContact` replaces the matching item in `_contacts` (by id), saves,
    and shows "Contact updated".
  - taps are ignored while a card is fading out after a delete.
- `lib/widgets/contact_card.dart` — the card is wrapped in a `GestureDetector`
  (`onTap` opens the sheet); the Delete button sits inside, so it still wins the tap.
- `test/home_screen_test.dart` — new test "tapping a card opens the sheet pre-filled
  and saves changes": checks "Save changes" replaces "Enter user", the fields hold
  the old values, and after editing the new name is shown with a "Contact updated"
  snackbar.
- Verified on the emulator: card → pre-filled sheet (photo, name, email, phone) →
  edit name → live preview updates → save → card renamed, snackbar shown, and the
  change survives an app restart. Delete still works and does not open the sheet.
- QA at 1.3× font scale: no overflow; long names ellipsize in the name pill.
- New screenshots: `docs/screenshots/17_edit_sheet_prefilled.png`,
  `18_contact_updated.png`.
- `flutter analyze` → No issues found; `flutter test` → 14 passing;
  `flutter build apk --debug` → OK.

### 2026-11-28 — Card removal animation + test
- `lib/screens/home_screen.dart`
  - `_deleteContact` now fades the card out first: it stores `_removingId`, shows the
    snackbar immediately, and after 220 ms removes the contact and saves the list.
    Extra taps are ignored while a card is fading (`if (_removingId != null) return;`).
  - `itemBuilder` wraps each card in `AnimatedOpacity` (200 ms) + `AnimatedScale`
    (1.0 → 0.9) driven by `_removingId`, inside the existing entrance
    `TweenAnimationBuilder`.
- `test/home_screen_test.dart` — new test "card fades out before it is removed":
  the card is still in the tree 100 ms after the Delete tap and gone after 600 ms.
- Verified on the emulator: a mid-fade screenshot shows the card semi-transparent
  and shrunk, then the grid reflows and the FAB returns.
- New screenshot: `docs/screenshots/16_delete_fade.png`.
- `flutter analyze` → No issues found; `flutter test` → 13 passing;
  `flutter build apk --debug` → OK.

### 2026-11-28 — Docs reconciled (stale mirror found)
- Found a second copy of this document at
  `D:\flutter_code\flutter_tasks\contact_app\PROGRESS.md`, dated 2026-11-26
  (8 tests, no polish pass, Phase 4 marked partial, no screenshots) — it was
  **behind** this file by two passes.
- Merged the details only the old copy had into this file: the Figma access note,
  the animations source path, and the asset crop notes (clean crop, stray-arc note,
  placeholder includes its border).
- Overwrote the outside copy with a synced mirror that carries a header note
  pointing here as the source of truth.

### 2026-11-28 — Micro-interactions, camera chooser, layout QA
- `lib/screens/splash_screen.dart` — the logo now fades in (600 ms
  `TweenAnimationBuilder`), no extra controller to dispose.
- `lib/screens/home_screen.dart`
  - each contact card fades + scales in when added (250 ms `TweenAnimationBuilder`
    keyed by `contact.id`; it does not replay on rebuilds);
  - `showModalBottomSheet(..., useSafeArea: true)` so a tall (keyboard open) sheet
    stops below the status bar instead of drawing under the clock.
- `lib/screens/add_contact_screen.dart` — tapping the avatar now opens a chooser
  ("Take a photo" / "Choose from gallery"), then `_pickImage(source)` copies the
  result into the app documents folder. Same code path for both sources.
- `ios/Runner/Info.plist` — added `NSCameraUsageDescription`.
- Layout QA on the emulator, resized to **720 × 1280 @ 320 dpi** (360 × 640 logical)
  and later with **font_scale 1.3**:
  - home grid, add sheet, keyboard-open sheet and cards all render without overflow
    (long emails/names ellipsize);
  - verified the sheet scrolls while the keyboard is open and the camera round trip
    (camera → confirm → photo in the live preview);
  - device restored with `wm size reset`, `wm density reset`,
    `settings put system font_scale 1.0`.
- New screenshots: `docs/screenshots/11…15`.
- `flutter analyze` → No issues found; `flutter test` → 12 passing;
  `flutter build apk --debug` → OK.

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
- Added `lib/core/theme/app_colors.dart` and this document.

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
| FAB at 6 contacts | turns into a **red trash button** that asks before deleting all | matches the mockup's full-list screen |
| Edit contact | tap a card → same sheet, pre-filled, "Save changes" | cheapest way to reuse the form |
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
| 4 — Polish + tests | snackbars, transitions, splash/card enter + exit animations, camera chooser, layout QA, edit flow, Undo, delete-all FAB, tests | ✅ (16 tests + on-device test) |
| 5 — Docs | this file + emulator screenshots | ✅ |

### Optional next steps (not required by the task)

1. Export the exact Figma icon glyphs as SVG if pixel-perfect icons are required.
2. A "remove all" Undo (the delete-all dialog is currently final).
3. Show the delete-all FAB only after a long-press / selection mode, if "delete all"
   ever feels too strong.
4. Run the integration test in CI (`flutter test integration_test -d <device>`).

---

## 13. Continuing the project

Quick summary of where things stand:

> The app is complete: UI + CRUD + edit + Undo + delete-all + shared_preferences +
> image picking + 16 widget tests + an on-device integration test. §12 lists the
> optional polish items. Keep the Change Log updated and run `flutter analyze` /
> `flutter test` after changes.
> Design reference: `docs/design/screens/`, screenshots: `docs/screenshots/`,
> Figma file `AJKUAZ1gmwTWd72MHI7L9y`.

Useful commands:

```powershell
cd D:\flutter_code\flutter_tasks\contact_app\contact_app_task
flutter pub get
flutter analyze
flutter test
flutter run

# on-device test (emulator/phone must be connected)
flutter test integration_test/app_test.dart -d emulator-5554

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
- Tapping a card opens the edit sheet, so a test that wants Delete must tap
  `find.text('Delete')`, not the card.
- `dart format lib test integration_test` after editing — a hand-edited
  `GestureDetector` wrapper in `contact_card.dart` is easy to mis-indent.
- The integration test needs the emulator **running and booted**; if it is not,
  `flutter test` fails with "No supported devices found". Relaunch `Pixel_9`, wait
  for `getprop sys.boot_completed` = 1, then re-run.
- In the integration test, wait for widgets (`pumpUntil`) instead of fixed sleeps,
  and pump ~700 ms before tapping a snackbar action (it slides in). "Contact
  restored" appears only after the dismissed snackbar has animated out.
- Seeding demo data on the device without the UI:
  `adb shell run-as com.example.contact_app_task cat shared_prefs/FlutterSharedPreferences.xml`
  shows the saved JSON (key `flutter.contacts`, quotes as `&quot;`); push an edited
  XML and `run-as ... cp` it back (force-stop the app first). Demo photos can be
  pushed to `/data/local/tmp` and copied into `app_flutter/`, then referenced as
  `/data/user/0/com.example.contact_app_task/app_flutter/<name>.jpg`.
- Layout QA on a smaller screen:
  `adb shell wm size 720x1280`, `adb shell wm density 320`,
  `adb shell settings put system font_scale 1.3`; always restore afterwards with
  `wm size reset`, `wm density reset`, `settings put system font_scale 1.0`.
- The Figma tab was closed mid-session; reopen the URL above to export anything else.
- Two copies of this document exist: the source of truth here and a mirror at
  `D:\flutter_code\flutter_tasks\contact_app\PROGRESS.md`. After editing this file,
  re-copy it to the mirror (keep the mirror header note).
