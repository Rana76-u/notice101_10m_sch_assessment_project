# Decision, assumption, risk and open-question register

Status legend: **Confirmed** (brief) · **Proposed** (followed by default; owner may override) · **Assumed** · **Unresolved** · **Rejected**.
“Owner check” = I would like the owner to confirm; work is **not** blocked.

## 1. Decisions
| ID | Decision | Status | Why / trade-off |
|---|---|---|---|
| D-01 | Target Flutter **3.50.2+**; build UI with `package:material_ui` (not `flutter/material.dart`) | Confirmed (T-002 verified) | Resolved `material_ui` 1.13.0 and Flutter 3.50.3/Dart 3.14.3. The template migrated cleanly; no legacy UI import remains in `lib/`. |
| D-02 | `go_router` ≥ 18 | Confirmed (T-002 verified) | Resolved `go_router` 18.2.0; a `MaterialApp.router` from `material_ui` builds in the focused widget test. |
| D-03 | Disable Riverpod 3 auto-retry globally and on the controller | Proposed (verified) | Otherwise the Error state appears only after up to 10 retries (each with a 5 s mock delay) |
| D-04 | Compose localization delegates manually (easy_localization delegate + `material_ui` `GlobalMaterialLocalizations.delegates`); verify in spike T-002 | Confirmed (T-002 verified) | Resolved `easy_localization` 3.0.8. The Bangla widget test pumps `RefreshIndicator`, `SnackBar`, and `MaterialApp.router` without exceptions using the delegated composition. |
| D-05 | `freezed` 4.x with `abstract class`; no `custom_lint`/`riverpod_lint` unless the resolver is clean | Confirmed (T-002 verified) | Resolved `freezed` 4.0.3, `freezed_annotation` 3.1.0, `json_serializable` 6.15.2, `riverpod_generator` 4.0.10, and `build_runner` 2.17.1. A scratch freezed + riverpod annotation build completed successfully. |
| D-06 | Mock = custom Dio `HttpClientAdapter` (not `http_mock_adapter`, not a plain fake) | Proposed | Real Dio pipeline + stateful logic (reads mutate later GETs) is simpler in a hand-written adapter; zero extra dependency. Brief allows either |
| D-07 | GET latency **5 s**, POST **≈ 0.5 s**, in one config object | Proposed | Brief contradicts itself (5 s in Must-have/States vs “about half a second” in Mock API). 5 s is the explicit verification step; saves stay snappy so rollback is observable |
| D-08 | Seed = **12** notices; starter 5 kept verbatim except `published_at` → ISO-8601 with same time-of-day; 7 added; anchor `server_time = 2026-12-09T14:00:00+06:00`; parser also accepts `HH:mm:ss` | Proposed — **owner check** | Brief says 12 notices but supplies 5, and time-of-day alone cannot yield “Yesterday/Mon/Sun” (WF-1). The anchor makes the top 4 equal WF-1 and screenshots reproducible |
| D-09 | Relative time computed from `server_time` using its UTC offset (rules in API spec §6) | Proposed | Deterministic across device zones and test runs |
| D-10 | Filtering is client-side over the single fetched list; the `?filter=unread` endpoint exists in the mock (tested) but the app does not call it | Proposed | Instant chip switching, consistent with optimistic state; avoids stale server filters |
| D-11 | Unread count badge lives **inside the “Unread” chip** | Proposed — **owner check (U-01)** | Brief requires a badge, wireframes draw none. Alternative: badge beside the “Notices” title. Chip placement keeps the header exactly as drawn and still wraps “Classes” as in WF |
| D-12 | Opened notice's body renders **under the header card, outside its border** | Proposed — **owner check (U-02)** | Literal reading of WF-2 (card keeps size/border; text block between cards). Option B: text inside the bordered card (“the card expands”, B-p2). Switching later is a small change in `NoticeCard` |
| D-13 | Only one notice open at a time | Proposed | Matches WF-2, keeps list calm |
| D-14 | Selecting a different filter collapses the expanded notice and shows only matching notices | **Confirmed (owner clarification 2026-12-16; supersedes prior direction)** | Prevents an open notice outside the selected filter from appearing in the filtered results |
| D-15 | A failed save reverts the flag **and collapses** the card | Proposed — **owner check (U-03)** | WF-3 shows the card collapsed. Option B: keep it open so the text stays readable |
| D-16 | Snackbar RETRY re-applies the optimistic read without re-expanding | Proposed | Least surprising |
| D-17 | Offline simulation via `connectivity_plus` inside the mock adapter | Proposed | A mock API never touches the network, yet the brief asks to “turn off the internet” to see Error. `connectivity_plus` reports network interfaces, not true reachability (R-12) — fine for airplane mode/Wi-Fi off |
| D-18 | Local storage = `shared_preferences`, map of overrides `{id: bool}`, written only after the mock accepted the change | Proposed | Simplest durable store; `local ?? server` merge |
| D-19 | Debug tools reachable by long-pressing the “Notices” title: fail-next-load, fail-next-save, return-empty, language switch; enabled in all builds via `kEnableDebugTools` | Proposed | Keeps wireframes exact yet lets a reviewer reproduce failures; language switch is the only way to see Bangla without changing device settings |
| D-20 | Colour precedence: wireframe-sampled > brief palette > derived | Proposed | Owner: “exactly similar to the wireframes”. `#0891B2` matches exactly; ink/tile/border differ slightly from the palette suggestion |
| D-21 | Dark-mode tokens derived (`#0F2530` background etc.) | Proposed | Wireframes are light only |
| D-22 | Include **Exams** and **Classes** chips although the brief lists category chips as bonus | Confirmed by wireframe | They are drawn in WF-1..3 |
| D-23 | No “General” chip; “Mark all read” and chips hidden in Loading/Empty/Error | Confirmed by wireframe | WF-4/5/6 show the title only |
| D-24 | Header + chips pinned; only the list scrolls/refreshes | Proposed | Wireframes show no scrolling; pull-to-refresh needs a scrollable list |
| D-25 | Refresh failure with data on screen → keep list + snackbar “Couldn't load notices” + RETRY | Proposed | Don't throw away good data for a transient failure |
| D-26 | No bundled fonts (platform default); add Noto Sans Bengali only if glyphs are missing | Proposed | Smaller repo, fewer licence notes |
| D-27 | Emoji for category tiles/state art (📢 🎥 📄, ✅ for caught-up) | Proposed | Wireframes use emoji; platform look differs (R-03) |
| D-28 | Bangla digits/weekday names through `intl` in `bn` | Proposed | Starter bodies already use Bangla digits |
| D-29 | “Mark all read” affects all unread notices regardless of the active filter; badge ignores category filter | Proposed | Consistent with the badge |
| D-30 | No deployment/operations docs; README documents `flutter run` and an APK build | Proposed | Not a deployable product; avoids empty documents (MASTER_PROMPT §8) |
| D-31 | Local git commits are authorised; pushing/remotes are not | Proposed | Brief requires ≥ 3 commits |
| D-32 | Separate detail screen / detail route | **Rejected** | Brief: “There is no separate detail screen” |
| D-33 | Random errors, real API keys | **Rejected** | Brief |
| D-34 | Delay opened-body text by 350 ms and show the existing pulsing skeleton bars during that interval | Proposed | Adds the requested subtle loading feedback without another dependency or network request; pulse already respects reduced motion |
| D-35 | Keep retry loading and the load-error view mutually exclusive; render the error only after the retry fails | Confirmed (owner instruction 2026-12-16) | Prevents stale error content from appearing alongside loading placeholders |

## 2. Assumptions
A-01 The owner demonstrates on an Android emulator/phone 360–412 dp wide. A-02 Reviewers may run a **release APK**, so the debug tools stay available (D-19). A-03 Portrait only; no tablet layout.
A-04 Platform emoji rendering is acceptable. A-05 The wireframe's metrics ≈ dp (R-04). A-06 The 7 added notices and all Bangla copy are placeholders until reviewed by a Bangla speaker. A-07 Hours are shown as `n h ago` (not `n hr`) exactly like WF-1.

## 3. Risks
| ID | Risk | Likelihood / impact | Mitigation |
|---|---|---|---|
| R-01 | easy_localization 3.0.x delegates ≠ `material_ui` delegates ⇒ English-only or runtime errors under `bn` | M / M | Spike T-002, explicit delegate composition, test with `bn` |
| R-02 | Riverpod auto-retry hides/delays Error state | H if forgotten / H | D-03 + a test that a failing load reaches `AsyncError` without retries |
| R-03 | Emoji glyphs differ from the Apple-style wireframe | H / L | Accepted; note in README |
| R-04 | px→dp scale of the wireframe is inferred | M / L | Verify wrapping behaviour (F-02, F-04) on a 360–393 dp phone; ±2 dp tolerance |
| R-05 | Wireframe colours fail WCAG AA for small text (muted 3.65:1, primary 3.68:1) | H / M | Keep exact (owner priority); document; offer `#667085` for muted |
| R-06 | Bangla translations inaccurate | M / M | Mark as draft; native review |
| R-07 | go_router/material_ui integration surprises | L–M / M | Spike T-002; pin versions in `pubspec.lock` |
| R-08 | build_runner/analyzer conflicts between freezed, riverpod_generator, json_serializable | M / M | Resolve with `flutter pub add`; avoid custom_lint; record versions |
| R-09 | 5 s GET also applies to pull-to-refresh (feels slow) | H / L | Documented; `MockApiConfig` constant to change; README “what I'd change” |
| R-10 | Scope creep before the core is perfect | M / H | Bonus tasks gated behind M7 |
| R-11 | Flutter 3.50 template/tooling differs from expectations | M / L | T-001 records facts; fix docs if needed |
| R-12 | `connectivity_plus` can't detect “Wi-Fi without internet” | M / L | Acceptable for the brief's “turn off the internet”; debug switch covers other cases |

## 4. Unresolved / owner-check questions (none blocks work)
| ID | Question | Default being followed |
|---|---|---|
| U-01 | Where should the unread count badge appear? | Inside the Unread chip (D-11) |
| U-02 | Opened text outside the card border (WF-literal) or inside the card? | Outside (D-12) |
| U-03 | After a failed save, collapse the card (WF-3) or keep it open? | Collapse (D-15) |
| U-04 | OK to author 7 extra notices and expand `published_at` to ISO timestamps? | Yes (D-08) |

## 5. Research log (performed 2026-12-14; nothing below is from memory)
| # | Finding | Source | Verification |
|---|---|---|---|
| V1 | Flutter **3.50** released 2026-11-11 with Dart **3.14**; docs reflect 3.50 | docs.flutter.dev/release/whats-new (fetched) | Verified, primary |
| V2 | Bundled Material/Cupertino **formally deprecated in 3.50**; standalone `material_ui`/`cupertino_ui` 1.0 since 3.47; migrate with `dart fix --apply --code=migrate_design_widgets`; localization via `GlobalMaterialLocalizations.delegates` from `material_ui`; importing `flutter_localizations` alongside causes `ambiguous_import`; `gen-l10n` fixed in **3.50.2** | docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui (fetched; page updated 2026-12-10) | Verified, primary |
| V3 | Riverpod 3.0 **auto-retries failing providers by default**; disable via `ProviderScope(retry: (c, e) => null)`, `ProviderContainer(retry: …)`, or `@Riverpod(retry: …)`; out-of-view providers paused; `Ref` after dispose throws `UnmountedRefException`; failures rethrown as `ProviderException` | riverpod.dev docs (`/docs/concepts2/retry`, `/docs/3.0_migration`) via search excerpts | Verified, primary (excerpts) |
| V3b | “up to 10 retries, 200 ms → 6.4 s back-off”; `flutter_riverpod` 3.3.2 as of June 2026 | startdebugging.net (Jul 2026) | Secondary |
| V4 | go_router **18.x** detects `material_ui`'s `MaterialApp`; 17.5.0 detects the legacy one; 18.1.4 current in Nov 2026; `material_ui` 1.2.0, `cupertino_ui` 1.0.2 then | startdebugging.net (Nov 2026) | Secondary — confirm with `flutter pub add` |
| V5 | easy_localization latest **stable 3.0.8** (2025-07-24); depends on `flutter_localizations`, `intl`, `shared_preferences`; `4.0.0-dev` pre-release has breaking API | pub.dev changelog, ecosyste.ms (synced 2026-04-20) | Verified version; **material_ui compatibility UNVERIFIED** |
| V6 | `freezed` **3.2.5** (2026-02-03) supports analyzer 10; 3.x needs `abstract class` on Dart 3.10+ | pub.dev changelog; third-party changelog note | Secondary — may be newer now |
| — | **Not researched:** dio, shared_preferences, connectivity_plus, intl, riverpod_generator exact versions; what `flutter create` generates in 3.50; whether easy_localization works with `material_ui`; emulator emoji fonts | — | Resolve in T-001/T-002 |
