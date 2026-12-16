# Testing strategy

Goal: prove every “Must have”, the three states and the rollback, cheaply and deterministically. No golden-image tests of text (test fonts differ from device fonts);
fidelity to the wireframes is verified by **screenshot comparison + layout-metric tests**.

## 1. Levels
| Level | Scope | Tools |
|---|---|---|
| Unit | relative time, DTO parsing, mock adapter, local store, repository, controller | `flutter_test`, hand-written fakes (no mocking library needed) |
| Widget | each widget + `NoticesScreen` against a fake repository / fake clock (`tester.pump(Duration)`) | `flutter_test`, `ProviderScope` overrides |
| Architecture | layer import rules, string/colour literals, l10n key parity | plain Dart tests scanning `lib/` |
| Manual / visual | WF-1…WF-6 fidelity, states on a device, offline, restart persistence | script in §5 |
Integration (`integration_test`) is optional; the restart check can be a widget test that builds two successive `ProviderScope`s over the same `SharedPreferences` mock store.

## 2. Test doubles
`FakeNoticesRepository` (programmable success/failure, call counters, completers to hold a save “in flight”), `FakeConnectivityProbe`, `InstantDelay`, in-memory `SharedPreferences` (`setMockInitialValues`),
fixed `server_time` constant. Never use real time; use `fakeAsync`/`tester.pump`.

## 3. Test cases (ID → requirement)
| ID | Case | Req |
|---|---|---|
| TC-01 | GET /notices returns 12 notices + `server_time`; unread=7 | FR-01/20 |
| TC-02 | GET ?filter=unread returns only unread | FR-20 |
| TC-03 | POST read → next GET shows read; unknown id → 404 | FR-20 |
| TC-04 | POST read-all returns `{updated: n}` and all later GETs read | FR-20 |
| TC-05 | `failNextLoad` fails exactly once, then succeeds; same for `failNextSave` on read and read-all | FR-16/17 |
| TC-06 | Offline probe → `connectionError` immediately for GET and POST | FR-13 |
| TC-07 | `returnEmpty`/seed seam → `notices: []` | FR-12 |
| TC-08 | GET waits 5 s, POST 0.5 s (fake async) | FR-11 |
| TC-09 | `published_at` ISO and `HH:mm:ss` both parse; malformed → `DataFailure` | D-08 |
| TC-10 | Relative-time table incl. server-offset cases; seed labels = 2 h ago / Yesterday / Mon / Sun / 2 Dec | D-09 |
| TC-11 | Repository merge `override ?? server`; newest-first; local not written on failed POST; written after success | FR-15 |
| TC-12 | Controller: failed load → `AsyncError` with **no automatic retry** | D-03 |
| TC-13 | markRead optimistic; success keeps; failure reverts + collapses + effect; RETRY re-applies | FR-06/07 |
| TC-14 | Double tap → exactly one repository call; mark-all single-flight | FR-09 |
| TC-15 | markAll failure restores only snapshot ids; rollback never clobbers a later change | FR-08 |
| TC-16 | Filters: All/Unread/Exams/Classes; changing filters closes the open item and shows matching results; badge counts all unread | FR-04/05/24 |
| TC-17 | Widget: unread card has bold title + “New”; read card opacity 0.45 and no “New” | FR-03 |
| TC-18 | Widget: tap expands in place (no navigation), body visible, previous item collapses | FR-06/23 |
| TC-19 | Widget: Loading shows 5 skeleton rows and no chips for the full 5 s | FR-11 |
| TC-20 | Widget: Empty view; Error view + Retry → skeleton → list; “You're all caught up” | FR-12/13/14 |
| TC-21 | Widget: snackbar text + RETRY on failure; no exception text on screen | FR-07 |
| TC-22 | Widget: pull-to-refresh triggers reload; failed refresh keeps list + snackbar | FR-10/25 |
| TC-23 | Persistence: mark read, rebuild app with the same prefs → still read | FR-15 |
| TC-24 | l10n: en/bn key parity; `bn` pumps `RefreshIndicator` + snackbar without error; digits Bangla | FR-18 |
| TC-25 | Layout metrics: chip 38 h, tile 48×48, header row 48, skeleton tile 68, state circle 116, snackbar margins 16 | NFR/WF |
| TC-26 | Text scale 1.3 and `bn`: no overflow exceptions | NFR-05 |
| TC-27 | Architecture: `presentation` never imports `data`; no `Color(0x…)`/`fontSize:` literals in widgets; no raw string literals passed to `Text` | NFR-03 |
| TC-28 | Debug flags toggled from the sheet reach the adapter and self-reset | FR-16 |
| TC-29 | At 360 dp, All / Unread / Exams share the first chip row and Classes wraps below without stretching full-width | WF-1 |
| TC-30 | Opening a notice shows pulsing body skeleton bars, then its localized body after 350 ms | FR-28 |
| TC-31 | Selecting a different filter collapses the expanded notice and shows only matching items | FR-24 |
| TC-32 | Retry from the initial error state shows skeletons without error copy until the retry fails | FR-29 |
| TC-33 | Swipe a read notice to unread; verify it remains visible as unread through refresh, with Undo restoring the original state and swipe handling | FR-27 |

## 4. Quality gates (every task, and at the end)
`dart format --set-exit-if-changed .` · `flutter analyze` (zero issues) · `flutter test` (all green). Code generation must be reproducible: `dart run build_runner build --delete-conflicting-outputs`.

## 5. Manual verification script (brief p.2 “States”) — record results in `PROJECT_STATE.md`
Device: one phone/emulator 360–393 dp wide (Google-APIs image so colour emoji render).
1. **Loading** — cold start. Skeleton (5 rows, title only) stays visible for the full ≈ 5 s, then the list appears. ✔ WF-4.
2. **Empty** — comment out the marked line in `MockNoticesStore.seedNotices()` (API spec §5), hot restart ⇒ “No notices yet” ✔ WF-5. Restore the line. (Or use the debug switch “Return an empty list”.)
3. **Error + Retry** — enable airplane mode, pull to refresh or relaunch ⇒ error view immediately ✔ WF-6. Disable airplane mode, tap **Retry** ⇒ skeletons only while loading, then list on success or error view on failure. Also try debug “Fail next load”.
4. **Rollback** — debug “Fail next save”, tap an unread notice ⇒ it expands, “New” vanishes, badge −1, body skeleton appears briefly before text, then (≈0.5 s) it collapses, “New” returns, badge +1, snackbar “Couldn't mark as read” + RETRY ✔ WF-3. Tap RETRY ⇒ read.
5. **Mark all read** — normal ⇒ all faded, badge gone, button disabled; with “Fail next save” ⇒ everything returns to unread + snackbar.
6. **Persistence** — mark two notices read, force-stop the app, relaunch ⇒ still read.
7. **Languages/themes** — switch to Bangla via the debug sheet; toggle device dark mode; re-check WF-1…WF-6.

## 6. 30-second recording script
0:00–0:05 launch, skeleton · 0:05–0:08 list (unread cues) · 0:08–0:11 open “Exam routine published” (expand, badge −1) · 0:11–0:14 long-press title → enable “Fail next save” → close ·
0:14–0:18 open “New live class added” ⇒ rollback + snackbar · 0:18–0:20 tap RETRY · 0:20–0:25 Unread chip → Mark all read ⇒ “You're all caught up” · 0:25–0:30 switch to Bangla, back to All.
Error and Empty are shown by screenshots (they need airplane mode / a code edit).

## 7. Screenshots (one phone)
01 Notices · 02 Notice opened · 03 Save failed (snackbar) · 04 Loading · 05 Empty · 06 Error · optional: Unread “caught up”, Bangla, dark. Name files like the wireframe crops (`01_notices.png` …) in `docs/screenshots/`.
