# Tasks

Order = implementation order. `Deps` must be done first. Tick `[ ]` → `[x]` only after the checks in `AGENTS.md` §8. Requirement refs → `requirements.md`; decisions → register.
Independent tasks (can run in parallel): T-010 ∥ T-011; T-021 ∥ T-022; T-050 ∥ T-051. Everything else is sequential. **Do not start M8 before M7 is done.**

## Roadmap
| Milestone | Outcome | Tasks |
|---|---|---|
| M0 Toolchain | project builds, deps resolved, spikes recorded | T-001…T-003 |
| M1 Foundations | theme, l10n, app shell | T-010…T-012 |
| M2 Domain & data | mock API, repository, storage | T-020…T-025 |
| M3 State | controller with optimistic updates | T-030…T-032 |
| M4 UI | WF-1 and WF-2 reproduced | T-040…T-042 |
| M5 States & feedback | WF-3…WF-6, debug tools | T-050…T-054 |
| M6 Quality | fidelity, dark, Bangla, a11y, gates | T-060…T-065 |
| M7 Deliverables | README, AI log, screenshots, recording, git | T-070…T-073 |
| M8 Stretch | attachment chip, swipe | T-080, T-081 |

## M0 — Toolchain
- [x] **T-001 Toolchain and project creation.** *Do:* `flutter --version` (need stable ≥ 3.50.2; if older, ask the human to upgrade); `git init` if needed; `flutter create --org com.example --project-name notice_101 --platforms android,ios .` in the repo root (keep existing docs/assets — check `git diff`); run `flutter analyze` on the fresh template; note whether the template imports `material_ui`. Make the first commit (`chore: add documentation package`, then `chore: scaffold flutter project`). *Refs:* NFR-01/02. *Accept:* app runs; analyze clean; versions written to `PROJECT_STATE.md`. *Tests:* default widget test passes or is replaced.
- [x] **T-002 Dependency + compatibility spike.** *Deps:* T-001. *Do:* `flutter pub add` the §5 runtime packages and dev packages (`build_runner`, `freezed`, `json_serializable`, `riverpod_generator`, `flutter_lints`); migrate imports with `dart fix --apply --code=migrate_design_widgets`; verify in a scratch test/app: (a) `MaterialApp.router` from `material_ui` + go_router builds; (b) easy_localization under `en`/`bn` with the delegate composition of architecture §9 — pump a `RefreshIndicator` + `SnackBar` under `bn` and assert no exception; (c) `build_runner build` works with freezed + riverpod_generator. Record outcomes in register D-01/D-02/D-04/D-05 and resolved versions in `PROJECT_STATE.md`. *Accept:* all three checks pass or a documented workaround exists. *Tests:* keep the delegate check as a real widget test (`test/core/l10n_delegates_test.dart`).
- [x] **T-003 Skeleton, lints, layer rules.** *Deps:* T-002. *Do:* folder tree of architecture §3; `analysis_options.yaml` (flutter_lints + `always_use_package_imports`, `prefer_const_constructors`, `avoid_print`, exclude `*.g.dart`/`*.freezed.dart`); register assets in `pubspec.yaml` (`assets/mock/`, `assets/translations/`); write `test/architecture/layer_rules_test.dart`. *Accept:* test fails if a file in `presentation/` imports `data/` (prove with a temporary violation, then remove it).

## M1 — Foundations
- [x] **T-010 Theme tokens.** *Deps:* T-003. *Do:* `NoticeTokens` ThemeExtension (light/dark), sizes/radii/spacing/text styles from `ui_ux_guidelines.md`; `ThemeData` builders; `context.tokens`. *Accept:* values equal the doc; no literals elsewhere. *Tests:* token snapshot test; contrast helper test (muted-on-white documented exception).
- [x] **T-011 Localization.** *Deps:* T-003. *Do:* wire easy_localization (en, bn), `l10n_keys.dart`, `initializeDateFormatting()`; use the provided JSON as-is (extend only if a key is missing — add to **both**). *Accept:* app shows “Notices”/“বিজ্ঞপ্তি”. *Tests:* key-parity test (en vs bn); no string literal in presentation (grep test or lint).
- [x] **T-012 App shell.** *Deps:* T-010, T-011. *Do:* `main.dart`, `app/bootstrap.dart`, `app/app.dart` (`MaterialApp.router`, light/dark/system), `router.dart` (single route), `ProviderScope(retry: (c,e)=>null, overrides)`, `core/config/app_config.dart`, `core/debug/debug_flags.dart`. *Accept:* blank `NoticesScreen` placeholder renders in light and dark.

## M2 — Domain and data
- [x] **T-020 Domain.** *Deps:* T-003. Entities, `NoticeCategory`, `NoticesSnapshot`, `NoticesFailure`, `NoticesRepository` per architecture §4. *Accept:* codegen builds; no Flutter UI imports. *Tests:* category parsing (unknown→general).
- [x] **T-021 Relative time.** *Deps:* T-020. Pure `RelativeTime` bucket function (API spec §6). *Tests:* table-driven incl. just-now, 59 min, 60 min, same day, midnight boundary, yesterday, Mon…, 7 days → date, other year, **different device zone vs server offset**, the seed's expected labels.
- [x] **T-022 DTO and parsing.** *Deps:* T-020. `NoticeDto` (freezed + json), tolerant `published_at` (ISO or `HH:mm:ss` + `server_time` date), `toDomain()`, snapshot parsing incl. server offset extraction. *Tests:* both timestamp forms, missing `link`, unknown category, malformed JSON → `DataFailure`.
- [x] **T-023 Mock API.** *Deps:* T-022, T-012 (debug flags). `MockApiAdapter`, `MockNoticesStore`, `ConnectivityProbe` (+ `connectivity_plus` impl), `MockApiConfig` (5 s/0.5 s), empty-state seam exactly as API spec §5. *Tests (zero delay, fake probe):* all four endpoints + 404; `?filter=unread`; read persists to the next GET; read-all count; fail-once for GET and POST then recovers; `returnEmpty`; offline → connectionError immediately; delay config honoured (fake async).
- [x] **T-024 Local data source.** *Deps:* T-020. `NoticesLocalDataSource` over `SharedPreferences` (`notice101.read_overrides.v1`). *Tests:* set/get, setAll, survives re-instantiation (`setMockInitialValues`), corrupt JSON → empty.
- [x] **T-025 Repository.** *Deps:* T-021…T-024. `NoticesRepositoryImpl` per architecture §6; Dio client factory with the mock adapter; error mapping. *Tests:* merge rule (`override ?? server`), sort order, local not written on failed POST, local written after success, mapping of Dio errors.

## M3 — State
- [x] **T-030 Providers and loading.** *Deps:* T-025. Repository provider (override in `app/di.dart`), controller `build/refresh/reload`, filter, expanded id, unread count, visible list (D-14), effects. *Tests:* load success/error (**error appears with no retries**), refresh keeps data, filter selectors, changing filters collapses the open item.
- [x] **T-031 markRead.** *Deps:* T-030. Optimistic + single-flight + guarded rollback + effects + RETRY (architecture §6). *Tests:* optimistic flag immediately; success keeps; failure reverts + collapses + emits effect; **double tap → one repository call**; rollback does not clobber a later change; retry path; badge count at each step.
- [x] **T-032 markAllRead.** *Deps:* T-031. *Tests:* optimistic all, success, failure restores only snapshot ids, single-flight, no-op at 0 unread, interplay with an in-flight single save.

## M4 — UI (WF-1, WF-2)
- [x] **T-040 Header and chips.** *Deps:* T-010, T-030. `NoticesHeader` (title, “Mark all read” disabled at 0 unread, long-press hook), `FilterChips` (4 chips, wrap, sizes per spec, Unread badge D-11). *Tests:* selection changes filter; badge count/hidden at 0; tap-target ≥48; layout metrics (chip height 38, header row 48).
- [x] **T-041 NoticeCard + body.** *Deps:* T-010, T-021. `NoticeCard` (tile+emoji, title, meta via relative time, “New”, 45 % read fade), `NoticeBody` below the card (D-12), expand animation, semantics. *Tests:* unread shows bold title + “New”; read has no “New” and opacity 0.45; expanded full opacity; tile 48×48, radius values; meta format “2 h ago · Exams” with seed data; Bangla digits in `bn`.
- [x] **T-042 List screen.** *Deps:* T-040, T-041. `NoticesScreen`: list (`ListView.builder`, keys), tap = expand + `markRead` (accordion D-13), `RefreshIndicator`, header/chips pinned (D-24). *Tests:* tap unread → expands, “New” gone, badge −1; tap again collapses; opening another collapses the first; pull-to-refresh calls reload.

## M5 — States and feedback (WF-3…WF-6)
- [x] **T-050 Skeleton.** *Deps:* T-042. `SkeletonList` + header-only variant (WF-4); pulse animation honouring reduce-motion. *Tests:* 5 rows; no chips; visible for the whole 5 s of fake async.
- [x] **T-051 Empty, caught-up, error views.** *Deps:* T-042. One `StateView` widget with three variants (WF-5, §4.4, WF-6); Retry button. *Tests:* empty when `[]`; error with Retry reloads; Unread filter at 0 shows “You're all caught up”; category-empty reuses empty copy.
- [x] **T-052 Snackbar feedback.** *Deps:* T-031, T-032, T-042. Listen to `noticesEffectsProvider`; floating snackbar per spec §5; RETRY calls the right action; refresh-failure variant (D-25). *Tests:* failure shows “Couldn't mark as read” + RETRY; RETRY succeeds; mark-all variant; no raw error text anywhere.
- [x] **T-053 Debug sheet.** *Deps:* T-023, T-042. Long-press title → sheet (localized): fail-next-load, fail-next-save, return-empty, language EN|বাং. *Accept:* switches fire once and self-reset; invisible otherwise. *Tests:* flag toggles reach the adapter; language switch changes strings.
- [x] **T-054 Offline path.** *Deps:* T-023, T-051. Verify offline → Error immediately; Retry after reconnect → skeleton → list. *Accept:* manual run on a device/emulator with airplane mode (record in `PROJECT_STATE.md`); automated test with a fake probe.

## M6 — Quality
- [x] **T-060 Wireframe fidelity pass.** *Deps:* M5. Capture all six frames on one 360–393 dp phone; compare with `docs/reference/wireframes/*` using the F-01…F-12 checklist; fix differences; add layout-metrics tests for fixed-size elements. *Accept:* checklist all ✔ recorded in `PROJECT_STATE.md` (list any intentional deviations and why).
- [x] **T-061 Dark mode.** Verify every frame in dark (contrast table); fix tokens if needed.
- [x] **T-062 Bangla pass.** All frames in `bn`: no overflow/clipping, digits, weekday names, wrapping; add the Bangla font fallback only if glyphs are missing.
- [x] **T-063 Accessibility pass.** Semantics tree check, 1.3× text scale, tap targets, reduce motion. Fix or document exceptions (R-05).
- [x] **T-064 Quality gate.** `dart format --set-exit-if-changed .`, `flutter analyze` (zero issues), `flutter test`, remove dead code/TODOs, check `ignore` comments, verify no hard-coded strings/colours. Run the persistence check: mark read → fully stop the app → relaunch → state preserved.
- [x] **T-065 UI behavior corrections.** *Deps:* T-042, T-050, T-051. Keep filter chips in horizontal Wrap rows, collapse the expanded notice when filters change so only matching notices remain visible, show a short pulsing body skeleton before notice text, and keep retry loading skeletons exclusive from the error view. *Tests:* TC-29…TC-32. *Accept:* targeted tests and all quality gates pass.

## M7 — Deliverables
- [ ] **T-070 README.** From `docs/templates/README.template.md`: how to run, key decisions (link the register), what was cut, what I'd do with more time, file map (every file in one line — the owner must be able to explain each), debug tools how-to, verification of the three states.
- [ ] **T-071 AI usage log.** Complete `docs/AI_USAGE_LOG.md` (all prompts, one by one, verbatim). Link from README.
- [ ] **T-072 Screenshots + 30 s recording.** All six frames (+ optional bn/dark) on **one phone**; recording script in `testing_strategy.md` §6. If the agent cannot run an emulator, list this as a human action in `PROJECT_STATE.md`.
- [ ] **T-073 Git history.** ≥ 3 meaningful commits (target 6–8, Conventional Commits), each building clean. Do not push.

## M8 — Stretch (only after M7)
- [x] **T-080 Attachment chip** for notices with `link` (inside the body block; display-only unless `url_launcher` is approved). *Refs:* FR-26.
- [x] **T-081 Swipe to mark read/unread with undo.** Adds `POST /notices/{id}/unread` to the mock (API spec §1) and `markUnread`. Must not change the default look. *Refs:* FR-27.
