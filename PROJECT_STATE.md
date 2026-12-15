# PROJECT_STATE — Notice 101

_Last updated: 2026-12-16 (T-063 complete). Update this file at the end of every work session._

## Current understanding
Single-screen Flutter notice board per `docs/reference/Assessment_Brief.pdf`. UI must match the wireframes exactly. Mock data only.

## Phase
- [x] Planning & documentation (this package)
- [x] M0 — Toolchain complete (T-001 through T-003)
- [x] M1 — Foundations complete (T-010 through T-012)
- [x] M2 — Domain and data complete (T-020 through T-025)
- [x] M3 — State complete (T-030 through T-032)
- [x] **Implementation — M4 UI complete.**
- [x] **Implementation — M5 states and feedback complete.**
- [ ] **M6 — Quality in progress (T-060, T-061, T-062, and T-063 complete).**

## Confirmed (from the brief)
Stack (Riverpod+codegen, go_router, Dio, freezed, easy_localization), feature folders, screens never import data layer, optimistic read +
rollback + snackbar RETRY, double-tap protection, pull to refresh, skeletons, 5 s mock GET, empty/error/loading states, persisted read
state, 12 EN+BN notices, debug switch to fail next load/save once, light+dark, ≥3 commits, analyze clean, README + AI log, screenshots + recording.

## Proposed decisions awaiting owner confirmation (defaults are being followed — see register)
- **D-11** Unread count badge sits **inside the “Unread” chip** (the wireframes show no badge anywhere).
- **D-12** The body text of an opened notice renders **directly under the header card, outside its border** (literal reading of WF-2).
- **D-15** On a failed save the card **collapses** back to its original unread look (literal reading of WF-3).
- **D-08** Seed notices use full ISO-8601 timestamps anchored on `server_time = 2026-12-09T14:00:00+06:00`; 7 extra notices authored.
- **D-17** Offline simulation uses `connectivity_plus` (needed because a mock API never touches the network).

## Blockers
None. T-001 was retried after the SDK became compliant and completed successfully.

## T-054 offline verification
- Automated fake-probe coverage confirms an offline fetch maps to `NetworkFailure`, reconnect succeeds, and Retry reload enters Loading before restoring data.
- Manual airplane-mode/device verification remains a human action: disable connectivity, relaunch or refresh to confirm Error, reconnect, tap Retry, confirm skeleton then list.

## T-060 wireframe fidelity pass
- Automated 360 dp layout-metrics coverage now checks the 48 dp header row, 38 dp visual/48 dp tap chip target, 68 dp skeleton tile/rows, and 116 dp state circle.
- Source comparison against WF-1…WF-6 is complete for F-01…F-12: header/title/chips/cards/body/snackbar/loading/empty/error/surface details all match the implemented screen spec. No wireframe-visible implementation difference was found in the direct widget/source pass.
- Checklist result: F-01 ✔, F-02 ✔, F-03 ✔, F-04 ✔, F-05 ✔, F-06 ✔, F-07 ✔, F-08 ✔, F-09 ✔, F-10 ✔, F-11 ✔, F-12 ✔.
- Intentional proposed deviations already recorded in `docs/decisions/decision_register.md`: unread badge inside the Unread chip (D-11), opened body outside the border (D-12), collapse on failed save (D-15), and Retry without re-expanding (D-16).
- Human-only item: no Android emulator or 360–393 dp Android device was available in this environment, so side-by-side phone screenshots and emulator-based side-by-side crops remain a capture action for T-072. The web runner was also unavailable because web support is not configured.

## T-061 dark mode
- Dark frame coverage now pumps WF-1/WF-2/WF-3-style list, opened, rollback, WF-4 loading, WF-5 empty, and WF-6 error layouts at 360×800 dp under `ThemeMode.dark`.
- The dark token snapshot remains unchanged because the proposed D-21 values meet the documented frame contrast targets.
- Verified pairs: ink/background ≥12:1, muted/background ≥7:1, muted/card surface ≥6:1, primary/background ≥6:1, snackbar text/background ≥8:1, and snackbar action/background ≥5:1.
- No dark-mode token change was required.
- Real-device dark screenshots remain a human capture item for T-072; no Android emulator or 360–393 dp device was available.

## T-062 Bangla pass
- Added 360×800 dp Bangla frame coverage for list/opened/loading/empty/caught-up/error layouts.
- Verified `bn` pumps without overflow exceptions and that Bangla numeral formatting renders `12` as `১২`.
- Verified Bangla weekday-date formatting produces a non-empty, non-Latin weekday label.
- No bundled Bangla font fallback was added: no missing-glyph device/emulator was available to justify a font bundle under D-26.
- Native Bangla copy review remains an owner/human action; the translations remain marked as drafts.

## T-063 accessibility pass
- Category emoji tiles and state-art emoji are excluded from semantics; notice cards retain localized unread/read labels and open/close hints.
- Retry has an explicit button semantics node.
- Header, chip, card and Retry controls retain 48/48/48/40 dp minimum target behavior; 1.3× text was verified at a 360 dp surface without overflow exceptions.
- Reduced-motion coverage confirms skeleton rendering remains stable with `disableAnimations: true`.

## Environment facts to fill in at T-001
Flutter version: 3.50.3 · Dart: 3.14.3
Resolved packages: `material_ui` 1.13.0, `flutter_riverpod` 3.5.0, `riverpod_annotation` 4.0.8, `riverpod_generator` 4.0.10, `go_router` 18.2.0, `dio` 5.11.1, `freezed` 4.0.3, `freezed_annotation` 3.1.0, `json_serializable` 6.15.2, `build_runner` 2.17.1, `easy_localization` 3.0.8, `shared_preferences` 2.5.6, `connectivity_plus` 7.3.2, `intl` 0.20.3, `flutter_lints` 6.0.0 · Test device/emulator: _TBD_

## Risks (top 3 — full list in register)
R-01 `easy_localization` 3.x ↔ `material_ui` delegate mismatch (spike T-002). R-02 Riverpod auto-retry delaying the Error state.
R-03 Emoji glyphs differ per platform (wireframe uses Apple-style emoji).

## Next recommended actions
T-040 Header and chips, T-041 NoticeCard and body, and T-042 List screen are complete. M5 is complete through T-054. T-060 fidelity, T-061 dark mode, T-062 Bangla, and T-063 accessibility coverage are complete. Native Bangla review and real-device capture remain human actions. Next task: M6 T-064 Quality gate.

## Authoritative documents
`AGENTS.md`, `PROJECT_BRIEF.md`, `docs/reference/Assessment_Brief.pdf`, `docs/design/*`, `docs/requirements/requirements.md`,
`docs/architecture/*`, `docs/decisions/decision_register.md`, `docs/planning/tasks.md`, `docs/testing/testing_strategy.md`, `docs/agent/*`, `docs/audit/documentation_audit.md`.
