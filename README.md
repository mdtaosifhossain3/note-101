# Notice 101

A small, calm notice board for students, built with Flutter. Unread notices stand
out at a glance, tapping one opens it **in place** and marks it read straight away,
and a failed save rolls back kindly with a **Retry** snackbar.

Everything runs offline against a mock REST API. English and Bangla, light and dark.

**Download the APK: [`release/notice_101-v1.0.0.apk`](release/notice_101-v1.0.0.apk)**
(Android 7.0+, about 55 MB, installs about 18 MB.) Details in
[Install the APK](#install-the-apk).

| Notices | Opened in place | Save failed (rollback) |
|:---:|:---:|:---:|
| ![Notices](docs/screenshots/02_notices.png) | ![Opened](docs/screenshots/03_notice_opened.png) | ![Rollback](docs/screenshots/04_save_failed_rollback.png) |

| Loading (5 s skeleton) | Empty | Error (airplane mode) |
|:---:|:---:|:---:|
| ![Loading](docs/screenshots/12_retry_loading.png) | ![Empty](docs/screenshots/10_empty.png) | ![Error](docs/screenshots/11_error_offline.png) |

| Unread: all caught up | Swipe + Undo | Mark all read |
|:---:|:---:|:---:|
| ![Caught up](docs/screenshots/08_unread_caught_up.png) | ![Swipe](docs/screenshots/06_swipe_undo.png) | ![Mark all](docs/screenshots/07_all_marked_read.png) |

| Bangla + dark mode | Settings (language / theme) | Debug switches |
|:---:|:---:|:---:|
| ![Bangla dark](docs/screenshots/15_bangla_dark.png) | ![Settings](docs/screenshots/14_settings_menu_bn.png) | ![Debug](docs/screenshots/09_debug_switches.png) |

More: [read state kept after restart](docs/screenshots/13_after_restart_read_state_kept.png),
[settings menu in English](docs/screenshots/14_settings_menu.png).
30-second screen recording: [`docs/screen_recording.mp4`](docs/screen_recording.mp4).

All screenshots were taken on one phone (Pixel 9 emulator, Android, 1080×2424).

---

## Contents

1. [How to run](#how-to-run) · [Install the APK](#install-the-apk)
2. [Feature checklist](#feature-checklist)
3. [How to see every state](#how-to-see-every-state)
4. [Architecture](#architecture)
5. [Mock REST API](#mock-rest-api)
6. [Key decisions](#key-decisions)
7. [Design](#design)
8. [Testing](#testing)
9. [What I cut](#what-i-cut)
10. [With more time](#with-more-time)
11. [AI usage log](#ai-usage-log)

---

## How to run

Requirements: Flutter **3.47.x stable** (Dart 3.13) and an Android device or emulator.

```bash
flutter pub get
dart run build_runner build          # freezed / json / riverpod codegen
flutter run                          # debug build (shows the debug switches)
```

Generated files (`*.g.dart`, `*.freezed.dart`, `locale_keys.g.dart`) are committed,
so `flutter run` also works straight after `pub get`.

Quality gates:

```bash
flutter analyze                      # No issues found
dart format --set-exit-if-changed lib test
flutter test                         # 85 tests
```

After editing a translation file, regenerate the type-safe keys:

```bash
dart run easy_localization:generate -S assets/translations -s en.json \
  -f keys -O lib/core/l10n -o locale_keys.g.dart
```

No API keys, accounts or network are needed. All data is fictional.

### Install the APK

A ready-made release build is in the repo:
[`release/notice_101-v1.0.0.apk`](release/notice_101-v1.0.0.apk).

* **Phone:** copy the file over, open it, and allow *Install unknown apps* for
  your file manager when Android asks.
* **Emulator or USB device:** `adb install release/notice_101-v1.0.0.apk`

| | |
|---|---|
| Version | 1.0.0 (build 1) |
| Package | `com.notice_board.app` |
| Min Android | 7.0 (API 24) |
| ABIs | arm64-v8a, armeabi-v7a, x86_64 (one universal APK) |
| SHA-256 | `f97d021ac606cc4566a678b6cc33fdc23d546ce02d6d8655c0ee75242a14cec3` |

It is a **release** build with the **debug switches turned on**, so every state in
the brief can be checked on a phone without a debugger (bug icon in the header).
Normal release builds hide them; the flag is `showDebugTools` in
`lib/core/debug/debug_tools.dart`. It is signed with the Flutter debug key, which is
fine for sideloading but not for the Play Store.

To build it yourself:

```bash
flutter build apk --release --dart-define=DEBUG_TOOLS=true
# → build/app/outputs/flutter-apk/app-release.apk
```

---

## Feature checklist

### Must have

| Requirement | Where |
|---|---|
| Fetch through a repository from a mock API (local JSON, 5 s delay), via a **Dio mock adapter** | `features/notices/data/mock/mock_notice_api_adapter.dart`, `notice_repository_impl.dart` |
| All / Unread chips + unread count badge | `widgets/notice_filter_bar.dart`, `widgets/unread_badge.dart` |
| Pull to refresh | `widgets/notice_list_body.dart` (`RefreshIndicator`, also on empty/error views) |
| Optimistic mark-as-read on open, with rollback | `controllers/notices_controller.dart` → `setReadState` |
| Optimistic **Mark all read**, with rollback | `NoticesController.markAllAsRead` |
| Double-tap protection | `_pending` map in `NoticesController`; Mark all read is disabled at 0 unread |
| Tap expands in place, no detail screen | `widgets/notice_card.dart` (`AnimatedSize`) |
| Read state survives restart | `data/datasources/notice_read_state_store.dart` (SharedPreferences) |
| Loading (skeleton), Empty, Error + Retry | `notice_skeleton_list.dart`, `notice_list_body.dart` |
| Unread obvious without colour alone | ribbon + **bold** title + "New" label (dot + word) + full opacity |
| Failed save: unread again + snackbar with Retry, no raw error | `actions/notice_actions.dart`, `core/ui/app_toast.dart` |
| "You're all caught up" on the Unread filter | `models/notice_list_view_data.dart` → `NoticeEmptyReason.caughtUp` |
| 12 notices in English and Bangla | `assets/mock/notices.json` |
| Debug switch: next load or save fails **once** (no random errors) | `core/debug/debug_switches_controller.dart` + bug icon in the header |

### Bonus (all done)

| Bonus | Where |
|---|---|
| Category filter chips (Exams / Classes / General) | `notice_filter_bar.dart`, combine with All/Unread |
| Swipe to mark read **or** unread, with **Undo** | `widgets/swipeable_notice_item.dart`, `NoticeActions.toggleReadBySwipe` |
| Attachment chip when a notice has a link | `widgets/attachment_chip.dart` (opens with `url_launcher`) |

### Stack and rules

| Rule | Status |
|---|---|
| Latest stable Flutter, Dart 3 | Flutter 3.47.7, Dart 3.13.5 |
| flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed | ✔ (Riverpod 3 / generator 4, freezed 4) |
| `features/<name>/{data,domain,presentation}`; screens never import data | ✔ `notices` and `settings` features; see [Dependency rule](#dependency-rule) |
| Bangla + English with easy_localization, no hard-coded user text | ✔ all copy in `assets/translations/{en,bn}.json`, accessed through generated `LocaleKeys` |
| Colours and spacing from the theme, light + dark | ✔ `core/theme/` (`AppSpacing`, `NoticeColors` theme extensions) |
| Mock data only, no real API keys | ✔ |
| ≥ 3 meaningful commits, analyze clean, formatted | ✔ |

---

## How to see every state

The brief asks for each state to be visually verifiable. In a **debug build**, and in
the [provided APK](#install-the-apk), a bug icon in the header opens the
**Debug switches** sheet.

| State | How |
|---|---|
| **Loading** | Launch the app, or tap Retry. The mock API answers after **5 s**, and skeletons stay up the whole time. |
| **Empty** | Debug switches → *Serve an empty list* → *Reload now*. Or, as the brief says, *comment out the mock response*: in `mock_notice_api_adapter.dart`, `_listNotices`, comment out the marked statement and uncomment `const notices = <Map<String, dynamic>>[];`. |
| **Error** | Turn on **airplane mode** and launch, refresh or tap Retry. The adapter checks real connectivity (`connectivity_plus`), so this is a genuine offline error. Turn the network back on and **Retry** recovers. Or: Debug switches → *Fail the next load*. |
| **Rollback** | Debug switches → *Fail the next save* → tap an unread notice. It opens, the badge counts down, then the save fails: the notice becomes unread again and a snackbar offers **RETRY**. |
| **All caught up** | Mark all read, then select the *Unread* chip. |
| **Restart persistence** | Read a few notices, kill the app, launch again. The in-memory mock server starts fresh from the seed, but the read flags come back from local storage. |

---

## Architecture

Clean Architecture with Domain-Driven layering, feature-first folders, and
Riverpod as the dependency-injection container.

```
lib/
├── main.dart                     → bootstrap()
├── app/
│   ├── bootstrap.dart            Composition root: loads prefs/translations, binds abstractions → implementations
│   ├── app.dart                  MaterialApp.router (theme, dark theme, locale, scaffold messenger)
│   └── app_router.dart           go_router (one route; unknown links redirect to "/")
├── core/                         Shared, feature-agnostic building blocks
│   ├── error/app_failure.dart    sealed AppFailure: Network / Server / Unexpected
│   ├── result/result.dart        sealed Result<T>: Ok / Err
│   ├── network/                  Dio error → AppFailure mapper, ConnectivityChecker
│   ├── debug/                    MockFailurePlan interface + debug switches controller
│   ├── l10n/                     generated LocaleKeys, Bangla digit localizer
│   ├── theme/                    palette, AppSpacing + NoticeColors extensions, ThemeData
│   ├── ui/                       Toaster (snackbars), LinkOpener (url_launcher)
│   ├── storage/ time/ riverpod/  SharedPreferences provider, Clock, retry policy
└── features/
    ├── notices/
    │   ├── domain/               Pure Dart: entities, repository contract, use cases
    │   │   ├── entities/         Notice, LocalizedText, NoticeCategory, NoticeReadFilter
    │   │   ├── repositories/     NoticeRepository (abstract interface)
    │   │   └── usecases/         GetNotices, SetNoticeReadState, MarkAllNoticesRead
    │   ├── data/                 Implements the domain contract
    │   │   ├── api/              REST paths
    │   │   ├── dto/              freezed + json_serializable wire models (snake_case)
    │   │   ├── mappers/          DTO → entity
    │   │   ├── datasources/      Dio remote data source, SharedPreferences read-state store
    │   │   ├── mock/             Dio HttpClientAdapter "server" + in-memory database
    │   │   ├── repositories/     NoticeRepositoryImpl
    │   │   └── notice_data_providers.dart
    │   └── presentation/
    │       ├── providers/        abstract NoticeRepository provider, use-case providers, derived state
    │       ├── controllers/      NoticesController (optimistic updates), filter, expanded notice
    │       ├── actions/          NoticeActions: gesture → controller → toast
    │       ├── models/           NoticeFilter, NoticeListViewData, NoticeActionOutcome
    │       ├── formatters/       RelativeTimeFormatter ("2 h ago", "Yesterday", "Mon")
    │       ├── screens/          NoticesScreen
    │       └── widgets/          card, badge, chips, skeleton, state views, swipe, debug sheet
    └── settings/                 Theme preference (domain / data / presentation) + language menu
```

### Dependency rule

```
presentation ──► domain ◄── data
        ▲                    ▲
        └──── app/bootstrap ─┘   (the only file that sees both)
```

* **Domain** is plain Dart. `NoticeRepository` is an `abstract interface class` that the domain owns.
* **Data** implements it (`NoticeRepositoryImpl`) and is the only layer that knows Dio, DTOs and SharedPreferences.
* **Presentation** depends on `noticeRepositoryProvider`, which deliberately throws `UnimplementedError`.
  `bootstrap()` overrides it with the data implementation, and tests override it with a fake.
  So no screen or widget ever imports `data/` (you can check: `grep -r "/data/" lib/features/*/presentation` finds nothing).

### Flow of a tap

```
NoticeCard.onTap
  → NoticeActions.toggleOpen          expand in place (ExpandedNoticeController)
  → NoticesController.setReadState    1. ignore if already read / save in flight (double tap)
                                      2. optimistic: state = notice read → badge counts down now
                                      3. await SetNoticeReadState use case → repository → Dio → mock adapter
                                      4. Err → roll back exactly that notice → NoticeActionOutcome.failed
  → NoticeActions                     failed → Toaster: "Couldn't mark as read"  [RETRY]
```

### SOLID, briefly

* **S**: each class does one job. The controller owns state transitions, `NoticeActions` owns user feedback, the mapper owns shape conversion, the adapter owns HTTP simulation.
* **O**: new failure kinds, categories or toasts extend sealed types and enums. The exhaustive `switch` makes the compiler point at every place to update.
* **L**: any `NoticeRepository`, `Toaster`, `LinkOpener` or `ConnectivityChecker` can replace another. Tests rely on this.
* **I**: small interfaces (`MockFailurePlan` has 3 members, `NoticeReadStateStore` has 2).
* **D**: high-level code depends on abstractions. Concrete classes are chosen only in `bootstrap()` and the data providers.

---

## Mock REST API

A Dio **`HttpClientAdapter`** (`MockNoticeApiAdapter`) answers requests at the very
bottom of Dio. Everything above it (data source, JSON decoding, status-code
handling, error mapping) runs exactly as it would against a real server.
Swapping the adapter is all it takes to go live.

Base URL (fictional, never contacted): `https://api.notice101.mock/v1`

| Call | Response | Notes |
|---|---|---|
| `GET /notices` | `200 { server_time, notices: [...] }` | All notices, newest first |
| `GET /notices?filter=unread` | `200` same shape | Only `is_read: false` |
| `GET /notices?filter=<other>` | `400 { error: { code, message } }` | Validation |
| `POST /notices/{id}/read` | `200 { id, is_read: true }` | `404` for an unknown id |
| `POST /notices/{id}/unread` | `200 { id, is_read: false }` | **Extension** for swipe-to-unread |
| `POST /notices/read-all` | `200 { updated: <count> }` | Count of notices that changed |
| Debug "fail next" | `503 { error: { code: "service_unavailable" } }` | Once, then normal again |
| Device offline | `DioExceptionType.connectionError` | Real connectivity check |

* **Latency:** loads answer after **5 s** (brief: "Keep the Mock API call enabled with a 5-second delay"). Saves answer after 0.6 s; they're optimistic, so only a failure is visible. Both are in `MockApiConfig`.
* **Read state** is kept in memory in `MockNoticeDatabase`, so after a successful save the next `GET` returns the new state.
* **Timestamps are rebased:** the seed file is written relative to its `server_time` anchor and shifted so that anchor equals "now", so the board always shows "25 min ago" and "Yesterday" whenever you run it.

---

## Key decisions

1. **Dio mock adapter instead of a fake repository.** The brief allows either. The adapter exercises the real network stack (status codes, JSON, `DioException` mapping), so the repository and data source are production code, not test doubles.
2. **`Result<T>` + sealed `AppFailure` instead of throwing.** Repositories never throw, and every call site must handle `Err`. The UI maps failures to friendly copy ("Check your connection…" vs "Something went wrong on our side…"), so no raw error can reach the screen.
3. **Optimistic updates with precise rollback.** Changes apply to the *current* state, never a stale snapshot. Rollback reverts only the ids that action changed, so concurrent actions can't overwrite each other. A refresh that lands while a save is in flight re-applies the pending change instead of flickering back.
4. **Double-tap protection in the controller, not the widget.** A `_pending` map of `noticeId → target state` ignores repeat actions on a notice until its save settles. It also covers swipe, Retry, Undo and Mark all read.
5. **Local read flags win over the server's.** They record what the user did on this device. The mock server forgets everything on restart, and that's exactly when local storage matters. Flags are written only **after** the server accepts a change, so a failed save never leaves a stale "read" flag behind.
6. **Filtering is client-side for the UI.** All/Unread/category chips switch instantly, and the badge always counts the whole board. The `?filter=unread` endpoint is still implemented, used by the repository, and tested.
7. **The open notice stays visible under the Unread filter.** Otherwise it would vanish the instant it's marked read, mid-sentence. It leaves the list when you close it.
8. **Riverpod 3's automatic retry is disabled** (`noAutomaticRetry`). The brief wants a visible error state and an explicit Retry, not silent background retries.
9. **User feedback lives in `NoticeActions`.** Controllers return a `NoticeActionOutcome`, and `NoticeActions` picks the toast. Toasts go through a `Toaster` interface bound to a root `ScaffoldMessenger` key, so no business code needs a `BuildContext` and everything is unit-testable.
10. **Type-safe translations.** `LocaleKeys` is generated from `en.json`, and widgets use `context.tr(...)`, which rebuilds when the language changes (`'key'.tr()` without a context does not). Digits are localized too (২ ঘণ্টা আগে).
11. **Data model note.** The brief's sample uses time-only `published_at` values ("09:45:00"), which can't express "Yesterday" or "Mon". The seed uses full ISO-8601 timestamps instead, plus an optional `attachment_url` for the bonus chip. Field names otherwise follow the brief exactly.

---

## Design

Built from the brief's mood: **calm, clear and scannable**. Unread is obvious at a
glance, and read items fade back.

**Palette** (from the brief, plus one accessible step):

| Token | Light | Dark | Use |
|---|---|---|---|
| Brand cyan | `#0891B2` | `#38C6E3` | unread ribbon, "New" dot |
| Deep cyan | `#0E7490` | `#38C6E3` | text and filled controls. #0891B2 on white is ~3.7:1, below WCAG AA for small text, so a deeper step of the same hue is used |
| Mist | `#E6F6FA` | `#0F3A47` | icon tiles, "New" pill, empty-state circle |
| Ink | `#0F2530` | `#E4F0F4` | text; snackbar background in light mode |
| Alert | `#E5484D` | `#F2777A` | error state icon |
| Amber | `#F5B83D` | `#F5B83D` | snackbar action (RETRY / UNDO), as in the wireframe |

**Typography:** *Hind Siliguri* (bundled, SIL OFL). It's designed for Bangla and also covers Latin, so English and Bangla notices share one rhythm instead of mixing two system fonts.

**One bold element:** the unread treatment. Unread cards get a cyan edge **ribbon**, a **bold** title, a **"New" pill (dot + word)** and full opacity. Read cards drop all four and fade to ~60%. That's four cues, so colour is never the only signal. Everything else stays quiet: one card style, one spacing scale (`AppSpacing`, 4 pt grid), and one radius per hierarchy level.

**Motion** only responds to what the user does: the card expands (`AnimatedSize`), the badge count scales, the read fade. The skeleton pulses softly. All of it turns off when the system asks for reduced motion (`MediaQuery.disableAnimations`).

**Accessibility:** 48 dp touch targets; cards expose `button`, `expanded`, read/unread state and an open/close hint to screen readers; the badge is a live region; decorative icons are excluded from semantics.

UI guidance came from the installed *ui-ux-pro-max* and *frontend-design* skills.
Their generic recommendations (purple palette, neumorphism) didn't fit, so the
brief's palette and wireframes won. Their rule lists (no emoji icons, contrast,
touch targets, reduced motion, keyed list items, dark-mode contrast) were applied.

---

## Testing

Written test-first, layer by layer (domain → data → presentation). **85 tests**, all green.

| Suite | What it proves |
|---|---|
| `domain/notice_test.dart` | LocalizedText fallback, category parsing, immutable read-state copies |
| `data/mock/mock_notice_database_test.dart` | ordering, timestamp rebasing, unread filter, in-memory read flags, read-all count |
| `data/mock/mock_notice_api_adapter_test.dart` | the whole REST contract through real Dio: 200/400/404/503, offline, one-shot debug failures, next GET sees the save |
| `data/shared_prefs_read_state_store_test.dart` | merge, survives a "restart", ignores corrupted storage |
| `data/notice_repository_impl_test.dart` | DTO mapping, local flags win, unread filtering, failures typed, flags saved only after success |
| `presentation/notices_controller_test.dart` | optimistic update, rollback, double tap, mark-all rollback of only changed items, refresh during a save, retry |
| `presentation/notice_list_view_data_test.dart` | filters, open notice kept visible, the three empty reasons |
| `presentation/notice_actions_test.dart` | which toast, Retry re-runs the save, Undo reverses a swipe |
| `presentation/relative_time_formatter_test.dart` | just now / min / h / yesterday / weekday / date, Bangla digits |
| `presentation/notices_screen_test.dart` | widget tests: skeleton for the full 5 s, empty, error + Retry, tap expands and the badge counts down, rollback snackbar + RETRY, mark all read, caught up, attachment chip, Bangla rendering |

---

## What I cut

* **iOS, web and desktop folders.** The scaffold came Android-only, and the brief asks for one phone. Nothing in the code is Android-specific apart from the manifest's `<queries>` entry for links.
* **Live "time ago" ticking.** Labels update on every rebuild and refresh, not on a timer.
* **Pagination.** Twelve notices don't need it.
* **Undo for "Mark all read".** Single notices get Undo through swipe; for mark-all, the success toast confirms instead.
* **Golden (screenshot) tests.** Real emulator screenshots were used instead.

## With more time

* Sync local read flags *to* the server on startup (an outbox of pending changes), so the server and device converge after offline use.
* Golden tests for every state in both themes and both languages, plus an integration test running on the emulator in CI.
* Real-time updates (a push or a poll) with a "New notices" pill instead of a full refresh.
* Search, and grouping by day ("Today", "Earlier this week").
* A release flavour that removes the mock adapter and debug sheet at compile time, plus a real `ApiClient` with auth interceptors.
* Animated insertion and removal when filters change (`SliverAnimatedList`).


