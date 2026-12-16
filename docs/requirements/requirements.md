# Requirements

Status: **Confirmed** (explicit in the brief) · **Proposed** (my recommendation; followed unless overridden) · **Assumed** · **Unresolved** · **Rejected**.
Source refs: `B-p#` = brief page; `WF-#` = wireframe frame; `D-##` = decision register.

## 1. Product
Vision: a calm, scannable notice board where students instantly see what is new, read a notice without leaving the list, and trust that “read” is saved or kindly reverted.
Users: students (EN or BN), phone, possibly offline. MVP = every “Must have” in B-p3; bonus items only after the core is perfect.

## 2. Functional requirements
| ID | Requirement | Status | Source |
|---|---|---|---|
| FR-01 | Fetch notices through a repository from a mock API (local JSON, answered after a 5 s delay) | Confirmed | B-p3 |
| FR-02 | Row anatomy: category tile (emoji), title, “time · category”, “New” label when unread; newest first | Confirmed | WF-1 |
| FR-03 | Unread is obvious without colour alone: bold title + “New” text + full opacity; read cards faded to 45 % | Confirmed | B-p2, WF-1 |
| FR-04 | Filter chips All / Unread / Exams / Classes | Confirmed (chips drawn in WF; brief lists category chips as bonus → included, D-22) | WF-1, B-p3 |
| FR-05 | Unread count badge that counts down instantly | Confirmed; placement **Proposed** (inside the Unread chip, D-11) | B-p2/3 |
| FR-06 | Tapping a notice expands it in place (no detail screen) and marks it read instantly | Confirmed | B-p2/3, WF-2 |
| FR-07 | Optimistic mark-as-read with rollback: item becomes unread again, snackbar with Retry, no raw error | Confirmed | B-p2, WF-3 |
| FR-08 | “Mark all read” is optimistic with rollback if the save fails | Confirmed | B-p3 |
| FR-09 | Protect against double taps (single-flight per notice and for mark-all) | Confirmed | B-p3 |
| FR-10 | Pull to refresh | Confirmed | B-p2/3 |
| FR-11 | Loading state: skeleton placeholders, visible for the full 5 s mock delay | Confirmed | B-p2, WF-4 |
| FR-12 | Empty state “No notices yet” (triggered by commenting out the mock response) | Confirmed | B-p2, WF-5 |
| FR-13 | Error state “Couldn't load notices” with Retry; shown when offline; Retry works after reconnecting | Confirmed (offline mechanism **Proposed**, D-17) | B-p2, WF-6 |
| FR-14 | Unread filter with 0 unread shows “You're all caught up” | Confirmed (layout Proposed) | B-p2 |
| FR-15 | Read state survives an app restart (local storage) | Confirmed | B-p3/4 |
| FR-16 | Debug switch makes the **next** load or save fail **once** | Confirmed (placement Proposed, D-19) | B-p3 |
| FR-17 | No random errors | Confirmed | B-p3 |
| FR-18 | English + Bangla via easy_localization; no hard-coded user text | Confirmed | B-p3 |
| FR-19 | Light and dark mode; colours/spacing from the theme | Confirmed | B-p3 |
| FR-20 | Mock API implements the 4 calls of B-p3 (incl. `?filter=unread`); read flags kept in memory in the mock and mirrored to local storage | Confirmed | B-p3/4 |
| FR-21 | One screen only; `go_router` with a single route | Confirmed | B-p3 |
| FR-22 | Mark all read applies to all unread notices regardless of the active filter | Proposed | D-29 |
| FR-23 | Opening one notice collapses the previously open one | Proposed | D-13 |
| FR-24 | Selecting a different filter collapses the expanded notice and shows only notices matching the selected filter | Confirmed | Owner clarification 2026-12-16; D-14 |
| FR-25 | Failed refresh with data present → keep list, show snackbar + RETRY | Proposed | D-25 |
| FR-26 | Bonus: attachment chip when a notice has `link` | Implemented | B-p3 |
| FR-27 | Bonus: swipe to mark read/unread with undo (needs `POST /notices/{id}/unread` extension) | Implemented | B-p3 |
| FR-28 | Opening a notice shows a subtle skeleton placeholder before its body text appears | Confirmed | Owner instruction 2026-12-16 |
| FR-29 | During a retry, show loading skeletons alone; show the load-error view only after the request fails | Confirmed | Owner instruction 2026-12-16 |

## 3. Non-functional requirements
| ID | Requirement | Status |
|---|---|---|
| NFR-01 | `flutter analyze` clean; `dart format` clean | Confirmed (B-p3) |
| NFR-02 | Latest stable Flutter, Dart 3 | Confirmed; = Flutter 3.50.2+ (verified 2026-12-14) |
| NFR-03 | Layering per feature; screens never import data | Confirmed |
| NFR-04 | Performance: lazy list (`ListView.builder`), no jank on expand; first frame shows skeleton immediately | Proposed |
| NFR-05 | Accessibility: semantics, ≥48 dp targets, 1.3× text scale, reduce motion (see UI guidelines) | Proposed |
| NFR-06 | Privacy/security: mock data only, no keys, no network, local storage holds only ids + flags | Confirmed |
| NFR-07 | Reliability: failed saves never corrupt local state; local written only after API success | Proposed |
| NFR-08 | Testability: fakes for repository/clock/connectivity; deterministic relative time via `server_time` | Proposed |
| NFR-09 | Compatibility: Android (primary), iOS buildable; phones 360–412 dp wide | Assumed |
| NFR-10 | Maintainability: small files, no dead code, every non-obvious choice commented or in README | Proposed |

## 4. Business rules
1. `isRead = localOverride[id] ?? server.is_read` (the mock server forgets on restart; local storage is the durable source).
2. Local storage is written only after the (mock) server accepted the change.
3. Notices are shown newest-first by `published_at`; ties keep file order.
4. Relative time is computed against `server_time` in the server's UTC offset (D-09).
5. A notice's title/body use the active language; if the translation is empty fall back to English.
6. Unknown `category` values are treated as `general`.

## 5. Out of scope / Rejected
Separate detail screen or route (Rejected, B-p3) · random failures (Rejected) · real API/keys (Rejected) · server-side push · auth · analytics · deployment pipeline.

## 6. Open questions
See `docs/decisions/decision_register.md` §Unresolved (U-01…U-04). None is a critical blocker.
