# Notice 101

Notice 101 is a calm, single-screen Flutter notice board for Android and iOS. It fetches 12 mock notices, shows unread state, expands notices in place, marks reads optimistically, rolls back failed saves, and persists read overrides locally.

## See the app

<p align="center">
  <img src="docs/screenshots/01_notices.png" width="300" alt="Notice 101 notice list">
</p>

<p align="center">
  <a href="docs/screenshots/30s_Screen_Recording.webm">Watch or download the 30-second app demo (WebM)</a>
</p>

<details>
<summary>View all six app states</summary>

| Notice opened | Save rollback |
|---|---|
| <img src="docs/screenshots/02_notice_opened_in_place.png" width="260" alt="Notice expanded in place"> | <img src="docs/screenshots/03_save_failed_rollback.png" width="260" alt="Failed save rolled back with retry snackbar"> |

| Loading | Empty |
|---|---|
| <img src="docs/screenshots/04_loading.png" width="260" alt="Loading skeletons"> | <img src="docs/screenshots/05_empty.png" width="260" alt="Empty notices state"> |

| Error | |
|---|---|
| <img src="docs/screenshots/06_error.png" width="260" alt="Load error with retry"> | |

</details>

## Try it on Android

There is no public APK release yet. Check [GitHub Releases](https://github.com/Rana76-u/notice101_10m_sch_assessment_project/releases) for a downloadable build when one is published.

To build locally, run `flutter build apk --release`; the output is `build/app/outputs/flutter-apk/app-release.apk`. The current Android configuration signs release builds with the debug key and uses a sample application ID, so this output is for evaluation only. Before publishing an APK, set a unique application ID and configure a private release-signing key; never commit the signing key or its passwords. Upload the signed APK to a GitHub Release instead of committing it to the source repository.

## How to run

Requires the verified toolchain: Flutter 3.50.3 and Dart 3.14.3.

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

For an Android build:

```powershell
flutter build apk --debug
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

Run the quality gates:

```powershell
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

## Debug tools

Long-press the **“Notices”** title to open the hidden debug sheet. It can fail the next load once, fail the next save once, return an empty mock list once, and switch between English and Bangla. The sheet is intentionally hidden so the wireframe frames remain free of extra controls.

## Three-state verification

- **Loading:** cold start shows five skeleton rows for the full 5-second mock GET delay.
- **Empty:** choose **Return an empty list** in the debug sheet, or follow the marked mock-store seam in `MockNoticesStore.seedNotices`.
- **Error:** enable airplane mode or use **Fail next load**, then tap **Retry** after reconnecting. Retry shows skeleton-only loading before success or a restored error view.

For save rollback, enable **Fail next save**, open an unread notice, and observe the optimistic read, rollback, and **RETRY** snackbar.

## Key decisions

The implementation follows the [decision register](docs/decisions/decision_register.md):

- `material_ui` is used on Flutter 3.50 (D-01); `go_router` 18 is the routing package (D-02).
- Riverpod auto-retry is disabled globally and on the notices controller so failures reach the Error state immediately (D-03).
- Dio uses a stateful custom mock adapter with a 5-second GET and approximately 0.5-second POST (D-06/D-07).
- The seed uses a fixed server time and ISO timestamps (D-08/D-09).
- Read state is optimistic and local persistence writes only after the mock POST succeeds (D-18).
- The unread badge is inside the Unread chip (D-11); opened body text is outside the header border (D-12).
- Filter changes collapse the opened notice and show only matching data (D-14).
- Wireframe-sampled colours are theme tokens, with a derived dark palette (D-20/D-21).
- Swipe read/unread and attachment chips are stretch features (T-080/T-081).

## What is not cut

The core and approved stretch features are implemented. Remaining wireframe deviations are the Proposed treatments already recorded in the [screen specifications](docs/design/screen_specifications.md): badge placement, outside-border body text, collapse on failed save, and the quiet caught-up layout.

No real backend, keys, analytics, authentication, random failures, or separate detail route is included.

## What I would do with more time

- 1. I'll improve the connectivity checks.
- 2. Add a real backend .
- 3. Paginations while fetching the data from API & in the UI.
- 4. Add pinned Bangla font toggling options.
- 5. Add tablet and other possible layouts and improved responsiveness .
- 6. Improve offline reachability detection.
- 7. Add/Improve offline/online real-time data sync.
- 8. Add analytical reporting.

## Project map

| Path | Purpose |
|---|---|
| `AGENTS.md` | Binding project and workflow instructions. |
| `PROJECT_BRIEF.md` | Product scope and success criteria. |
| `PROJECT_STATE.md` | Live handoff, verification evidence, blockers, and next work. |
| `CHANGELOG.md` | Change history. |
| `README.md` | Setup, decisions, deliverables, verification, and project explanation. |
| `MASTER_PROMPT.md` | Planning process copy. |
| `Assessment Brief.pdf` | Original assessment PDF authority. |
| `pubspec.yaml` | Approved dependencies and package configuration. |
| `pubspec.lock` | Resolved package versions. |
| `analysis_options.yaml` | Flutter lint configuration. |
| `assets/mock/notices.json` | 12 seed notices and fixed server time. |
| `assets/translations/en.json` | English user-facing copy. |
| `assets/translations/bn.json` | Bangla user-facing copy. |
| `lib/main.dart` | Flutter bootstrap entry point. |
| `lib/app/app.dart` | Root localized `MaterialApp.router`. |
| `lib/app/bootstrap.dart` | Localization, preferences, and dependency initialization. |
| `lib/app/router.dart` | Single `/` route. |
| `lib/app/di.dart` | Repository composition overrides. |
| `lib/core/config/app_config.dart` | Mock and debug application configuration. |
| `lib/core/config/provider_retry.dart` | Shared Riverpod no-retry policy. |
| `lib/core/debug/debug_flags.dart` | One-shot debug failure flags. |
| `lib/core/error/failure.dart` | App-level failure types. |
| `lib/core/l10n/l10n_keys.dart` | Centralized localization keys. |
| `lib/core/l10n/localization.dart` | Easy Localization and delegates. |
| `lib/core/theme/notice_tokens.dart` | Light/dark theme tokens. |
| `lib/core/theme/theme_data.dart` | Material UI theme construction. |
| `lib/core/theme/contrast.dart` | Contrast calculation helpers. |
| `lib/features/notices/domain/entities/notice_category.dart` | Category enum and tolerant parsing. |
| `lib/features/notices/domain/entities/notice.dart` | Pure notice entity. |
| `lib/features/notices/domain/entities/notices_snapshot.dart` | Notice list and server metadata. |
| `lib/features/notices/domain/entities/notice.freezed.dart` | Generated immutable notice entity. |
| `lib/features/notices/domain/entities/notices_snapshot.freezed.dart` | Generated immutable snapshot entity. |
| `lib/features/notices/domain/repositories/notices_repository.dart` | Repository contract. |
| `lib/features/notices/domain/relative_time.dart` | Server-time-relative time buckets. |
| `lib/features/notices/data/datasources/notices_local_data_source.dart` | SharedPreferences read overrides. |
| `lib/features/notices/data/mock/mock_api_config.dart` | Mock GET/POST timing. |
| `lib/features/notices/data/mock/connectivity_probe.dart` | Injectable connectivity abstraction. |
| `lib/features/notices/data/mock/mock_notices_store.dart` | JSON seed and in-memory read state. |
| `lib/features/notices/data/mock/mock_api_adapter.dart` | Dio mock endpoints and failure injection. |
| `lib/features/notices/data/models/notice_dto.dart` | Tolerant notice DTO parsing. |
| `lib/features/notices/data/models/notice_dto.freezed.dart` | Generated DTO model. |
| `lib/features/notices/data/repositories/notices_repository_impl.dart` | API/local repository implementation. |
| `lib/features/notices/presentation/providers/notices_providers.dart` | Code-generated Riverpod app state. |
| `lib/features/notices/presentation/providers/notices_providers.freezed.dart` | Generated provider data/effect models. |
| `lib/features/notices/presentation/providers/notices_providers.g.dart` | Generated Riverpod provider implementations. |
| `lib/features/notices/presentation/screens/notices_screen.dart` | Single-screen composition and interactions. |
| `lib/features/notices/presentation/widgets/notices_header.dart` | Title and Mark all read action. |
| `lib/features/notices/presentation/widgets/filter_chips.dart` | Filter chips and unread badge. |
| `lib/features/notices/presentation/widgets/notice_card.dart` | Card, read fade, expansion, and swipe behavior. |
| `lib/features/notices/presentation/widgets/notice_body.dart` | Body, skeleton, and attachment chip. |
| `lib/features/notices/presentation/widgets/skeleton_list.dart` | Loading placeholders. |
| `lib/features/notices/presentation/widgets/state_view.dart` | Empty, caught-up, and error views. |
| `lib/features/notices/presentation/widgets/debug_sheet.dart` | Hidden debug controls. |
| `lib/features/notices/presentation/widgets/notices_feedback_listener.dart` | Failure snackbar and RETRY actions. |
| `docs/reference/Assessment_Brief.pdf` | PDF source of truth. |
| `docs/reference/wireframes/*.png` | Six wireframe authorities and full composites. |
| `docs/design/screen_specifications.md` | Measured wireframe layout and behavior. |
| `docs/design/ui_ux_guidelines.md` | Theme, typography, motion, and accessibility rules. |
| `docs/requirements/requirements.md` | Confirmed and Proposed requirements. |
| `docs/architecture/system_architecture.md` | Layers and provider contracts. |
| `docs/architecture/api_specification.md` | Mock API shape and latency. |
| `docs/decisions/decision_register.md` | Decisions, assumptions, risks, and unresolved questions. |
| `docs/planning/tasks.md` | M0–M8 task checklist. |
| `docs/testing/testing_strategy.md` | Test levels and manual/recording script. |
| `docs/agent/implementation_workflow.md` | Per-task implementation workflow. |
| `docs/agent/verification_checklist.md` | Final acceptance checklist. |
| `docs/audit/documentation_audit.md` | Documentation completeness audit. |
| `docs/templates/README.template.md` | README source template. |
| `docs/AI_USAGE_LOG.md` | Verbatim AI prompt and output history. |
| `test/app/app_shell_test.dart` | App shell and routing. |
| `test/architecture/layer_rules_test.dart` | Layer boundaries and presentation source rules. |
| `test/core/*_test.dart` | Theme, localization, and delegate behavior. |
| `test/features/notices/domain/*_test.dart` | Domain categories and relative time. |
| `test/features/notices/data/*_test.dart` | DTO, mock API, local storage, repository, and persistence. |
| `test/features/notices/presentation/*_test.dart` | Provider, widgets, accessibility, dark/Bangla, swipe, and fidelity. |
| `android/` | Android Gradle, manifest, resources, and launcher configuration. |
| `ios/` | iOS Flutter, Runner, storyboard, assets, and tests. |

## Testing

The suite covers domain parsing, mock API calls, persistence, controller rollbacks, filters, expansion, loading/empty/error states, accessibility, dark mode, Bangla, swipe undo, architecture boundaries, and wireframe layout metrics. Follow [the testing strategy](docs/testing/testing_strategy.md) for the manual script.

Last recorded quality gate: formatting, analysis, and all 72 tests were green.

## AI usage

All prompts are recorded in [docs/AI_USAGE_LOG.md](docs/AI_USAGE_LOG.md). AI output is checked by formatting, analysis, tests, source/layer scans, wireframe comparison, and emulator checks.

The [30-second recording script](docs/testing/testing_strategy.md) is the capture guide for the linked demo video.
