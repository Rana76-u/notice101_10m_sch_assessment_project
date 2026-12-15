# AI usage log

The brief asks for **all prompts, one by one**. Append every prompt (verbatim) in order; do not edit past entries. Format per entry: prompt · tool/model · what it produced · files touched · human edits/rejections.

## Entry 1 — 2026-12-14 — planning prompt (attached file)
- **Prompt:** the owner's `MASTER_PROMPT.md` (a planning workflow for producing agent-ready documentation). Verbatim copy: `docs/reference/MASTER_PROMPT.md`.
- **Tool/model:** Claude (Anthropic), claude.ai chat.
- **Produced:** the documentation package in this repository (with Entry 2).
- **Human edits:** none recorded yet.

## Entry 2 — 2026-12-14 — instruction message (sent together with Entry 1 and `Assessment_Brief.pdf`)
- **Prompt (verbatim):** “Read the MASTER_PROMPT.md file and prepare the files according to my ideas described in Assessment Brief.pdf. UI should be exactly similar to the wireframe images mentioned in the PDF file. So, for UI/UX design reference, the AI agent should strictly follow the Assessment Brief.pdf”
- **Tool/model:** Claude (Anthropic), claude.ai chat — used web search/fetch for current toolchain facts (register §5).
- **Produced:** `AGENTS.md`, `PROJECT_*.md`, `docs/**`, `assets/mock/notices.json`, `assets/translations/*.json`, wireframe crops. Nothing was compiled or run.
- **Human edits:** none recorded yet.

## Entry 3 — 2026-12-14 — workspace instruction prompt
- **Prompt (verbatim):** “Read the [AGENTS.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/AGENTS.md) file and follow the instructions.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** confirmed `AGENTS.md` was read and appended this usage-log entry.
- **Files touched:** `docs/AI_USAGE_LOG.md`
- **Human edits/rejections:** none recorded.

## Entry 4 — 2026-12-14 — T-001 implementation prompt
- **Prompt (verbatim):** “Read the [tasks.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/docs/planning/tasks.md) file and start implementing M0 — Toolchain; T-001 Toolchain and project creation.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** began T-001 setup and recorded the toolchain version blocker after repository baseline verification.
- **Files touched:** `PROJECT_STATE.md`, `docs/AI_USAGE_LOG.md`
- **Human edits/rejections:** none recorded.

## Entry 5 — 2026-12-14 — retry instruction
- **Prompt (verbatim):** “Try again”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** retried T-001 after the SDK reached 3.50.3/Dart 3.14.3, scaffolded the project, repaired the template test/imports, and completed analyze/test acceptance.
- **Files touched:** `PROJECT_STATE.md`, `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `test/widget_test.dart`, `analysis_options.yaml`, `.metadata`, Android scaffold files
- **Human edits/rejections:** none recorded.

## Entry 6 — 2026-12-14 — T-002 implementation prompt
- **Prompt (verbatim):** “Proceed with T-002 Dependency + compatibility spike.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** resolved the approved dependencies, passed the Bangla/go_router/RefreshIndicator/SnackBar compatibility test, completed freezed+Riverpod code generation, and recorded resolved versions.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `docs/decisions/decision_register.md`, `pubspec.yaml`, `pubspec.lock`, `test/core/l10n_delegates_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 7 — 2026-12-15 — T-003 implementation prompt
- **Prompt (verbatim):** “Proceed with T-003 Skeleton, lints, layer rules.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** created the architecture folder skeleton, configured lint rules/generated-file exclusions, registered assets, added the layer-rule test, proved it fails on a temporary violation, and removed the violation.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `analysis_options.yaml`, `pubspec.yaml`, `test/architecture/layer_rules_test.dart`, `lib/app/.gitkeep`, `lib/core/.gitkeep`, `lib/features/notices/{domain,data,presentation}/.gitkeep`
- **Human edits/rejections:** none recorded.

## Entry 8 — 2026-12-15 — T-010 implementation prompt
- **Prompt (verbatim):** “Read the [AGENTS.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/AGENTS.md) Proceed with M1 — Foundations; T-010 Theme tokens.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** added `NoticeTokens` for light/dark, theme builders, the `context.tokens` accessor, a WCAG contrast helper, and snapshot/contrast tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/core/theme/notice_tokens.dart`, `lib/core/theme/theme_data.dart`, `lib/core/theme/contrast.dart`, `test/core/theme_tokens_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 9 — 2026-12-15 — T-011 implementation prompt
- **Prompt (verbatim):** “Proceed with T-011 Localization. [tasks.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/docs/planning/tasks.md#L26)”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** wired English/Bangla localization, `l10n_keys.dart`, date-format initialization, key-parity coverage, presentation string-literal checks, and a localized Bangla pump check.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/core/l10n/l10n_keys.dart`, `lib/core/l10n/localization.dart`, `lib/main.dart`, `test/core/l10n_delegates_test.dart`, `test/core/l10n_keys_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 10 — 2026-12-15 — T-012 implementation prompt
- **Prompt (verbatim):** “Proceed with T-012 App shell.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** added the provider scope with retries disabled, localization bootstrap, single-route GoRouter shell, light/dark/system `MaterialApp.router`, app config, Riverpod debug flags, and localized placeholder screen.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/main.dart`, `lib/app/bootstrap.dart`, `lib/app/app.dart`, `lib/app/router.dart`, `lib/core/config/app_config.dart`, `lib/core/debug/debug_flags.dart`, `lib/features/notices/presentation/screens/notices_screen.dart`, `test/app/app_shell_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 11 — 2026-12-15 — T-020 implementation prompt
- **Prompt (verbatim):** “[AGENTS.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/AGENTS.md) [tasks.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/docs/planning/tasks.md#L30) Proceed to implement M2 — Domain and data; T-020 Domain.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** T-020 domain entities, category parsing, snapshot contract, repository interface, and mapped failure types.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/core/error/failure.dart`, `lib/features/notices/domain/entities/notice_category.dart`, `lib/features/notices/domain/entities/notice.dart`, `lib/features/notices/domain/entities/notices_snapshot.dart`, `lib/features/notices/domain/repositories/notices_repository.dart`, `test/features/notices/domain/notice_category_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 12 — 2026-12-15 — T-021 implementation prompt
- **Prompt (verbatim):** “Implement T-021 Relative time.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** T-021 pure relative-time buckets and table-driven domain tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/domain/relative_time.dart`, `test/features/notices/domain/relative_time_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 13 — 2026-12-15 — T-022 implementation prompt
- **Prompt (verbatim):** “T-022 DTO and parsing.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** T-022 freezed notice and snapshot DTO parsing with ISO/time-only timestamps, server-offset extraction, domain conversion, and DataFailure mapping.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/data/models/notice_dto.dart`, `test/features/notices/data/notice_dto_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 14 — 2026-12-15 — T-023 implementation prompt
- **Prompt (verbatim):** “T-023 Mock API.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** T-023 mock Dio adapter, stateful notices store, connectivity probe, mock latency config, fail-once seams, unread filtering, read-all, and empty response support.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/data/mock/mock_api_config.dart`, `lib/features/notices/data/mock/connectivity_probe.dart`, `lib/features/notices/data/mock/mock_notices_store.dart`, `lib/features/notices/data/mock/mock_api_adapter.dart`
- **Human edits/rejections:** none recorded.

## Entry 15 — 2026-12-15 — T-024 implementation prompt
- **Prompt (verbatim):** “T-024 Local data source.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** T-024 SharedPreferences read-overrides data source with set/get/setAll, re-instantiation persistence, explicit maps, and corrupt-JSON fallback.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/data/datasources/notices_local_data_source.dart`, `test/features/notices/data/notices_local_data_source_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 16 — 2026-12-15 — T-025 implementation prompt
- **Prompt (verbatim):** “T-025 Repository.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** T-025 repository implementation, mock Dio factory, local override merge, newest-first sorting, post-success persistence, and Dio/DataFailure mapping.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/data/repositories/notices_repository_impl.dart`, `test/features/notices/data/notices_repository_impl_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 17 — 2026-12-15 — T-030 implementation prompt
- **Prompt (verbatim):** “Implement M3 — State; T-030 Providers and loading.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** added repository DI, generated Riverpod providers and a no-retry notices controller with loading/reload/refresh, filters, expanded-notice visibility, unread count and UI effects; covered loading, no-retry, refresh, reload and selectors with tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `docs/architecture/system_architecture.md`, `lib/app/bootstrap.dart`, `lib/app/di.dart`, `lib/core/config/provider_retry.dart`, `lib/features/notices/presentation/providers/notices_providers.dart`, generated provider/model files, `test/features/notices/presentation/notices_providers_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 18 — 2026-12-15 — T-031 implementation prompt
- **Prompt (verbatim):** “T-031 markRead.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented optimistic mark-as-read with per-notice single-flight, guarded rollback, collapse-on-failure, effects and a retryable action; added success, duplicate-call, rollback, concurrent-refresh and retry tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/providers/notices_providers.dart`, `test/features/notices/presentation/notices_providers_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 19 — 2026-12-15 — T-032 implementation prompt
- **Prompt (verbatim):** “T-032 markAllRead.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented optimistic mark-all with a single-flight guard, snapshot-scoped guarded rollback, pending-state preservation across refresh, and `SaveFailed(all)` effects; tested success, failure, no-op, duplicate calls, and overlap with a pending single save.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/providers/notices_providers.dart`, `test/features/notices/presentation/notices_providers_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 20 — 2026-12-15 — T-040 implementation prompt
- **Prompt (verbatim):** “Proceed to implement M4 — UI (WF-1, WF-2); T-040 Header and chips.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented the localized `NoticesHeader` and 4-chip `FilterChips` widgets, unread badge and zero-count behavior, 48 dp tap targets, 38 dp chip visuals, 48 dp header metrics, screen-level visibility controls, and focused widget/token tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/core/theme/notice_tokens.dart`, `lib/features/notices/presentation/screens/notices_screen.dart`, `lib/features/notices/presentation/widgets/notices_header.dart`, `lib/features/notices/presentation/widgets/filter_chips.dart`, `test/core/theme_tokens_test.dart`, `test/features/notices/presentation/notices_header_filter_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 21 — 2026-12-15 — T-041 implementation prompt
- **Prompt (verbatim):** “T-041 NoticeCard + body.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented the T-041 notice card and expanded body widgets with relative-time metadata, category/emoji presentation, read fade, localized Bangla content, expansion semantics and focused widget tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/widgets/notice_card.dart`, `lib/features/notices/presentation/widgets/notice_body.dart`, `test/features/notices/presentation/notice_card_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 22 — 2026-12-15 — T-042 implementation prompt
- **Prompt (verbatim):** “T-042 List screen.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented the pinned-header notice list with filter chips, tappable accordion expansion, optimistic mark-as-read integration, 200 ms body animation, pull-to-refresh and focused widget tests.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/screens/notices_screen.dart`, `test/features/notices/presentation/notices_screen_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 23 — 2026-12-15 — T-050 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 47)
```
M5 — States and feedback (WF-3…WF-6)
```
</ide_selection>

<current_datetime>2026-12-15T14:50:54.764+06:00</current_datetime>

[AGENTS.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/AGENTS.md) [tasks.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/docs/planning/tasks.md#L47) Implement M5 — States and feedback (WF-3…WF-6); T-050 Skeleton.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented the T-050 header-only loading state with five 68 dp skeleton rows, 68 dp tile and two-width bars, a 1.2 s reverse pulse that stops for reduce-motion, and a 5 s fake-async widget test proving the skeleton remains visible before data arrives.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/screens/notices_screen.dart`, `lib/features/notices/presentation/widgets/skeleton_list.dart`, `test/features/notices/presentation/skeleton_list_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 24 — 2026-12-15 — T-051 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 49)
```
T-051 Empty, caught-up, error views.
```
</ide_selection>

<current_datetime>2026-12-15T14:57:25.491+06:00</current_datetime>

T-051 Empty, caught-up, error views.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** implemented the shared localized `StateView` for empty, caught-up, and error variants; wired initial error, API empty, unread caught-up, and category-empty routing into `NoticesScreen`; and added focused widget coverage for the 116 dp circle, localized copy, and Retry callback.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/screens/notices_screen.dart`, `lib/features/notices/presentation/widgets/state_view.dart`, `test/features/notices/presentation/state_view_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 25 — 2026-12-15 — T-052 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 50)
```
T-052 Snackbar feedback.
```
</ide_selection>

<current_datetime>2026-12-15T15:02:12.269+06:00</current_datetime>

T-052 Snackbar feedback.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** added a floating localized snackbar listener for single-save, mark-all, and refresh failures; RETRY dispatches the matching controller action and replaces the previous snackbar.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/screens/notices_screen.dart`, `lib/features/notices/presentation/widgets/notices_feedback_listener.dart`, `test/features/notices/presentation/notices_feedback_listener_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 26 — 2026-12-15 — T-053 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 51)
```
T-053 Debug sheet.
```
</ide_selection>

<current_datetime>2026-12-15T15:07:31.408+06:00</current_datetime>

T-053 Debug sheet.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** added a localized hidden debug bottom sheet behind a long-press on the Notices title, wired flag switches to Riverpod, rebuilt the app mock repository from those flags, and added fail-once consumed callbacks for load/save self-reset.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/app/di.dart`, `lib/features/notices/data/mock/mock_api_adapter.dart`, `lib/features/notices/data/repositories/notices_repository_impl.dart`, `lib/features/notices/presentation/screens/notices_screen.dart`, `lib/features/notices/presentation/widgets/debug_sheet.dart`, `test/features/notices/presentation/debug_sheet_test.dart`, `test/features/notices/data/mock_api_adapter_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 27 — 2026-12-15 — T-054 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 52)
```
T-054 Offline path.
```
</ide_selection>

<current_datetime>2026-12-15T15:10:48.156+06:00</current_datetime>

T-054 Offline path.”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** added fake-probe reconnect coverage at repository and controller levels proving offline fetch becomes `NetworkFailure`, Retry reload enters Loading, and successful reconnect restores data; recorded the manual airplane-mode verification as a human action.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `test/features/notices/data/notices_repository_impl_test.dart`, `test/features/notices/presentation/notices_providers_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 28 — 2026-12-16 — T-060 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 55)
```
T-060 Wireframe fidelity pass.
```
</ide_selection>

<current_datetime>2026-12-16T00:13:11.698+06:00</current_datetime>

Implement M6 — Quality; T-060 Wireframe fidelity pass. [tasks.md](file:///e%3A/02_Development/Projects/10M%20School%20Assessment%20Project/notice101_10m_sch_assessment_project/docs/planning/tasks.md#L55)”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** completed the T-060 source and widget-fidelity pass, added a 360 dp fixed-layout metrics test for header, chip, skeleton, and state-circle measurements, recorded F-01…F-12 results and intentional proposed deviations in project state, and marked T-060 complete.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `test/features/notices/presentation/wireframe_layout_metrics_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 29 — 2026-12-16 — T-061 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 56)
```
T-061 Dark mode.
```
</ide_selection>

<current_datetime>2026-12-16T00:21:15.912+06:00</current_datetime>

T-061 Dark mode. #attachment:tasks.md”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** completed T-061 by retaining the D-21 dark token set, adding dark text/state contrast assertions, and adding a 360×800 dp frame-by-frame dark widget test covering list, opened, rollback, loading, empty, and error layouts; recorded verification in project state and marked the task complete.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `test/core/theme_tokens_test.dart`, `test/features/notices/presentation/dark_mode_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 30 — 2026-12-16 — T-062 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 57)
```
T-062 Bangla pass.
```
</ide_selection>

<current_datetime>2026-12-16T00:24:57.251+06:00</current_datetime>

T-062 Bangla pass. #attachment:tasks.md”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** completed T-062 with 360×800 dp Bangla frame coverage, numeral and weekday formatting assertions, overflow-exception checks, and project/task/AI log updates; no font fallback was added because no missing-glyph device/emulator was available.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `test/features/notices/presentation/bangla_pass_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 31 — 2026-12-16 — T-063 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 58)
```
T-063 Accessibility pass.
```
</ide_selection>

<current_datetime>2026-12-16T00:26:35.930+06:00</current_datetime>

T-063 Accessibility pass. #attachment:tasks.md”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** completed T-063 by excluding decorative emoji from semantics, adding explicit Retry button semantics, and adding 360 dp 1.3× text, semantic-label, tap-target, and reduce-motion widget tests; updated task and project state.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `lib/features/notices/presentation/widgets/notice_card.dart`, `lib/features/notices/presentation/widgets/state_view.dart`, `test/features/notices/presentation/accessibility_pass_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 32 — 2026-12-16 — T-064 implementation prompt
- **Prompt (verbatim):** “<ide_selection>
The user has the following text selected in their IDE. This may or may not be related to their request.
File: docs/planning/tasks.md (line 59)
```
T-064 Quality gate.
```
</ide_selection>

<current_datetime>2026-12-16T00:31:50.268+06:00</current_datetime>

T-064 Quality gate. #attachment:tasks.md”
- **Tool/model:** Copilot SDK in VS Code.
- **Produced:** completed T-064 with restored package resolution, exact workspace formatting, clean Flutter analysis, 72 passing tests, source cleanup checks, and an explicit repository re-instantiation persistence test; recorded the physical force-stop/relaunch step as a human action.
- **Files touched:** `docs/AI_USAGE_LOG.md`, `docs/planning/tasks.md`, `PROJECT_STATE.md`, `test/features/notices/data/notices_repository_impl_test.dart`
- **Human edits/rejections:** none recorded.

## Entry 33 — 2026-12-16 — force-stop/relaunch persistence check
- **Prompt (verbatim):** “So, can you do this task: force-stop/relaunch device check.”
- **Tool/model:** Copilot SDK in VS Code with Android device automation tools.
- **Produced:** on the Android 16 `medium_phone` emulator, marked “Exam routine published” read, terminated and relaunched the Flutter app, and verified the same notice remained read with the unread count still at 6.
- **Files touched:** `PROJECT_STATE.md`, `docs/AI_USAGE_LOG.md`
- **Human edits/rejections:** none recorded.
