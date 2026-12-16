# System architecture

## 1. Context
Client-only Flutter app. The “server” is an in-process fake: a Dio `HttpClientAdapter` that answers from a local JSON asset (D-06).
No backend, no accounts, no real network. Status of version claims: see register §Research (V = verified, U = unverified).

## 2. Stack
| Concern | Choice | Notes |
|---|---|---|
| SDK | Flutter 3.50.2+ / Dart 3.14 (V) | resolve with `flutter --version` at T-001 |
| UI library | `material_ui` (V) | in-framework Material deprecated in 3.50 (D-01) |
| State | `flutter_riverpod` 3.x + `riverpod_annotation`/`riverpod_generator` | auto-retry OFF (V) |
| Routing | `go_router` ≥ 18 (V, secondary source) | one route `/` |
| HTTP | `dio` 5.x | custom `HttpClientAdapter` |
| Models | `freezed` 3.x (+`json_serializable`) (V) | `abstract class` syntax |
| i18n | `easy_localization` 3.0.x (V stable) | `flutter_localizations`-based delegates (R-01) |
| Local storage | `shared_preferences` | D-18 |
| Connectivity | `connectivity_plus` | D-17 |
| Dates/numbers | `intl` | Bangla digits, weekday names |
Avoid `custom_lint`/`riverpod_lint` unless the resolver accepts them cleanly (analyzer-version conflicts are common).

## 3. Layers and import rules
```
lib/
  main.dart                      # bootstrap only
  app/                           # composition root (may import everything)
    app.dart  router.dart  bootstrap.dart  di.dart
  core/                          # shared, feature-agnostic (imports no feature)
    config/app_config.dart       # kEnableDebugTools, MockApiConfig defaults
    config/provider_retry.dart   # shared Riverpod no-retry policy
    debug/debug_flags.dart       # failNextLoad / failNextSave / returnEmpty (+ provider)
    error/failure.dart           # sealed NoticesFailure
    l10n/l10n_keys.dart          # string constants for tr()
    theme/                       # tokens, ThemeData light/dark
  features/notices/
    domain/
      entities/notice.dart  notice_category.dart  notices_snapshot.dart
      repositories/notices_repository.dart       # abstract interface
      relative_time.dart                          # pure bucket calculation
    data/
      models/notice_dto.dart                      # freezed + fromJson (tolerant published_at)
      datasources/notices_remote_data_source.dart # Dio calls
      datasources/notices_local_data_source.dart  # shared_preferences overrides
      mock/mock_api_adapter.dart  mock_notices_store.dart  connectivity_probe.dart
      repositories/notices_repository_impl.dart
    presentation/
      providers/                  # codegen providers (see §5)
      screens/notices_screen.dart
      widgets/                    # header, filter_chips, notice_card, notice_body, skeleton_list, state_view, debug_sheet
test/  (mirrors lib/) + test/architecture/layer_rules_test.dart
assets/mock/notices.json   assets/translations/{en,bn}.json
```
| Layer | May import | Must NOT import |
|---|---|---|
| `domain` | dart core, `freezed_annotation` | Flutter UI, dio, storage, `data`, `presentation` |
| `data` | `domain`, `core`, dio, shared_preferences, connectivity_plus, `flutter/services` | `presentation`, `material_ui` |
| `presentation` | `domain`, `core`, riverpod, `material_ui`, easy_localization, go_router | **`data` (hard rule)** |
| `app` | all | — |
`test/architecture/layer_rules_test.dart` scans imports and fails on violations.

## 4. Key contracts (signatures are the contract; bodies are yours)
```dart
enum NoticeCategory { exams, classes, general }      // unknown → general

@freezed abstract class Notice with _$Notice {
  const factory Notice({required String id, required NoticeCategory category,
    required String titleEn, required String titleBn, required String bodyEn, required String bodyBn,
    required DateTime publishedAt, required bool isRead, String? link}) = _Notice;
}
@freezed abstract class NoticesSnapshot with _$NoticesSnapshot {
  const factory NoticesSnapshot({required List<Notice> notices, required DateTime serverTime,
    required Duration serverUtcOffset}) = _NoticesSnapshot;   // notices sorted newest-first
}
sealed class NoticesFailure implements Exception { const NoticesFailure(); }
final class NetworkFailure extends NoticesFailure {}   // offline / connection error
final class ServerFailure extends NoticesFailure {}    // 5xx / injected failure
final class DataFailure extends NoticesFailure {}      // parsing

abstract interface class NoticesRepository {
  Future<NoticesSnapshot> fetchNotices();                 // GET /notices  (+ local overrides merged)
  Future<void> markRead(String id);                       // POST /notices/{id}/read, then persist locally
  Future<void> markAllRead(Iterable<String> ids);         // POST /notices/read-all, then persist locally
  Future<void> markUnread(String id);                     // bonus extension only
}
```
Pure time bucketing (domain, no strings): `RelativeTime bucket(DateTime published, DateTime serverNow, Duration serverOffset)` →
`JustNow | MinutesAgo(n) | HoursAgo(n) | Yesterday | Weekday(date) | Date(date)` using the rules in `api_specification.md` §6. Presentation maps buckets to localized strings.

## 5. Presentation state (Riverpod, codegen)
| Provider | Type | Responsibility |
|---|---|---|
| `noticesRepositoryProvider` | `NoticesRepository` | declared in `presentation/providers`, **overridden in `app/di.dart`** with the data implementation |
| `noticesControllerProvider` | `AsyncNotifier<NoticesData>` (`keepAlive`, `retry: noRetry`) | load, refresh, retry, `markRead`, `markAllRead`, optimistic updates, rollbacks |
| `noticeFilterProvider` | `Notifier<NoticeFilter>` (`all/unread/exams/classes`) | selected chip |
| `expandedNoticeIdProvider` | `Notifier<String?>` | accordion state |
| `unreadCountProvider` | derived `int` | badge, “Mark all read” enabled |
| `visibleNoticesProvider` | derived list | active filter + expanded-item visibility until a different filter is selected (D-14) |
| `noticesEffectsProvider` | `Notifier<NoticesEffect?>` (monotonic id) | one-shot UI events: `SaveFailed(kind, ids)`, `RefreshFailed` → screen shows snackbar |
| `debugFlagsProvider` | in `core/debug` | toggled by the debug sheet, consumed by the mock adapter |
```dart
@freezed abstract class NoticesData with _$NoticesData {
  const factory NoticesData({required List<Notice> notices, required DateTime serverTime,
    required Duration serverUtcOffset, @Default(<String>{}) Set<String> pendingIds,
    @Default(false) bool markAllPending}) = _NoticesData;
}
Duration? noRetry(int retryCount, Object error) => null;
```
Riverpod 3 facts to respect (V): failed providers auto-retry unless disabled; out-of-view providers are paused; using a `Ref` after disposal throws `UnmountedRefException`
(so do not touch `ref` after an `await` without checking `ref.mounted`); provider failures surface as `ProviderException` — **catch `NoticesFailure` inside the repository/controller, not in widgets.**

## 6. Algorithms
**Load / refresh.** `build()` → `repo.fetchNotices()`. Initial load shows `AsyncLoading` (skeleton). `refresh()` keeps the previous data
(`AsyncLoading().copyWithPrevious`), re-applies optimistic values for ids still in `pendingIds`, and on failure restores the previous data and emits `RefreshFailed`.
Error screen only when there is **no** data. Retry = `ref.invalidate`/`reload` (skeleton returns).

**markRead(id)** — optimistic, single-flight:
1. return if `id ∈ pendingIds` or the notice is already read. 2. add to `pendingIds`; set `isRead=true`; set `expandedNoticeId=id` (done by the widget before calling).
3. `await repo.markRead(id)`. 4. success → remove from `pendingIds`. 5. failure (`NoticesFailure`) → remove from `pendingIds`; **if the notice is still read because of this op**, set `isRead=false`;
collapse it if expanded; emit `SaveFailed(single,[id])`. 6. RETRY effect → call `markRead(id)` again (no expansion change).

**markAllRead()**: return if `markAllPending` or `unreadCount==0`. Snapshot `ids = unread ids`. Set all to read, `markAllPending=true`. `await repo.markAllRead(ids)`. Success → clear flag.
Failure → restore only those `ids` that are still read **and** not in `pendingIds`; clear flag; emit `SaveFailed(all, ids)`.

**Races.** Rollback is per id and guarded (“still the value this op set”) so a later successful change is never clobbered. A refresh result is merged with `pendingIds` overlays.

**Repository.** `fetchNotices`: GET → DTOs → domain → apply `local.overrides` (`override ?? server`) → sort newest-first. `markRead`: POST then `local.set(id,true)`; any Dio error → `NoticesFailure`.
`markAllRead`: POST then `local.setAll(ids,true)`. Local storage is never written before the POST succeeds.

## 7. Error model
Dio `connectionError`/`connectionTimeout` → `NetworkFailure`; `badResponse` ≥ 500 / injected → `ServerFailure`; JSON problems → `DataFailure`. Presentation only sees `NoticesFailure`
(Error view copy is identical for all three; a distinct `NetworkFailure` message is a possible improvement). Raw `toString()` never reaches the UI; log in debug with `debugPrint`.

## 8. Persistence
`SharedPreferences` key `notice101.read_overrides.v1` → JSON map `{ "<id>": true|false }`. Initialised in `bootstrap` (`await SharedPreferences.getInstance()`) and injected via provider override → synchronous reads, easy fakes (`SharedPreferences.setMockInitialValues`).
The mock server's in-memory read flags reset on app restart by design; local overrides re-apply on the next fetch.

## 9. Localization
`EasyLocalization(supportedLocales: [en, bn], fallbackLocale: en, path: 'assets/translations', child: ProviderScope(...))`. Resolve the device locale; the debug sheet can switch language.
Call `initializeDateFormatting()` (intl) in bootstrap before `runApp` (cheap and avoids `LocaleDataException`). **Delegates:** `MaterialApp.router` is from `material_ui`, which needs *its* localization delegates; easy_localization's
`context.localizationDelegates` contains the deprecated `flutter_localizations` ones. Compose explicitly: easy_localization's own delegate + `GlobalMaterialLocalizations.delegates` from `material_ui`
(the file that references them must not import `flutter_localizations` unqualified — use `show GlobalWidgetsLocalizations` if needed). **Spike T-002 verifies** that, under `bn`, `RefreshIndicator`/snackbar do not throw and use Bangla/English semantics labels. If the spike fails, record the workaround in the register (D-04).

## 10. Theming
`NoticeTokens extends ThemeExtension<NoticeTokens>` (colours, sizes, radii, text styles) with `light`/`dark` instances; `ThemeData` builders in `core/theme`. Widgets read `context.tokens`. `themeMode: ThemeMode.system`.

## 11. Routing and bootstrap
`GoRouter(routes: [GoRoute(path: '/', builder: (_, __) => const NoticesScreen())])` exposed through a provider. `main()`:
`WidgetsFlutterBinding.ensureInitialized()` → `EasyLocalization.ensureInitialized()` → `initializeDateFormatting()` → `SharedPreferences.getInstance()` →
`runApp(EasyLocalization(… ProviderScope(retry: (c, e) => null, overrides: di(prefs), child: App())))`.

## 12. Security and privacy
Mock data only; no secrets; no `INTERNET`-dependent calls; local storage = ids+flags (no PII). `connectivity_plus` adds `ACCESS_NETWORK_STATE` (Android) — expected. Debug tools are gated by `kEnableDebugTools` (default `true` so reviewers can demonstrate failures; set `false` for a “production” build).

## 13. Performance and quality
`ListView.builder` with stable `ValueKey(notice.id)`; widgets `const` where possible; `select` to limit rebuilds (e.g. per-item providers or `select` on `isRead`/expanded); no work in `build`. Animations ≤ 200 ms.

## 14. Verification spikes (do early)
T-001 toolchain+analyze on the fresh template (does the template already use `material_ui`?). T-002: resolve deps; migrate imports (`dart fix --apply --code=migrate_design_widgets`); verify easy_localization↔material_ui delegates; verify go_router ≥ 18 builds with `material_ui` `MaterialApp.router`.
Record every outcome in the register.
