# Mock API specification

The app talks to a fake server through a normal **Dio** client (`baseUrl: https://mock.notice101.local`, never resolved). A custom `HttpClientAdapter`
(`MockApiAdapter`) intercepts every request, so interceptors, error mapping and repository code behave as with a real API.

## 1. Endpoints (brief p.3)
| Call | Success | Notes |
|---|---|---|
| `GET /notices` | `200 {"server_time": ISO8601, "notices": [Notice…]}` | all notices |
| `GET /notices?filter=unread` | `200` same shape | only `is_read:false` (implemented + tested; the app filters client-side, D-10) |
| `POST /notices/{id}/read` | `200 {"id": "...", "is_read": true}` | `404 {"error":"not_found"}` for unknown id |
| `POST /notices/read-all` | `200 {"updated": <count>}` | count = notices that were unread |
| *(bonus extension)* `POST /notices/{id}/unread` | `200 {"id": "...", "is_read": false}` | only if swipe-to-unread (T-081) is built; not in the brief |

## 2. Notice JSON
```json
{ "id": "n_001", "category": "classes|exams|general", "title_en": "…", "title_bn": "…", "body_en": "…", "body_bn": "…",
  "published_at": "2026-12-05T09:45:00+06:00", "is_read": false, "link": "https://… (optional)" }
```
`published_at`: the starter data gave time-of-day only (`"09:45:00"`) — a relative label like “Yesterday”/“Mon” cannot be derived from that, so the seed uses full ISO-8601 with the same time-of-day (D-08).
The parser **also accepts** `HH:mm:ss`; it then takes the date from `server_time` (unit-tested). `link` is optional. Unknown fields ignored.
Seed file: `assets/mock/notices.json` = `{ "server_time": "2026-12-09T14:00:00+06:00", "notices": [12 items] }` (7 unread / 5 read). Its newest-first top four equal the four cards of WF-1.

## 3. Latency and failure injection (one config object)
```dart
const MockApiConfig({Duration getDelay = const Duration(seconds: 5), Duration postDelay = const Duration(milliseconds: 500)});
```
*Resolves a contradiction in the brief:* “5 s” (Must have, States) vs “about half a second” (Mock API section) → **GET = 5 s, POST ≈ 0.5 s** (D-07).
`DebugFlags` (in `core/debug`): `failNextLoad`, `failNextSave`, `returnEmpty` (booleans). When a request arrives and its flag is set, the adapter **fails once and clears the flag**:
GET → after the delay, `DioException(badResponse, 500, {"error":"mock_failure"})`; POST (`read`, `read-all`, `unread`) → same after `postDelay`. No random failures, ever.

## 4. Offline behaviour (brief: “turn off the internet to see the Error state”) — D-17
Because the fake never touches the network, the adapter asks an injected `ConnectivityProbe` first. If offline it throws `DioException(connectionError)` **immediately** (no 5 s wait) for GET and POST.
Default probe: `connectivity_plus` (`results.every((r) => r == ConnectivityResult.none)`). Tests inject a fake probe. After reconnecting, Retry succeeds (and shows the 5 s skeleton again).

## 5. Empty-state seam (brief: “comment out the Mock API response”)
`MockNoticesStore.seed()` has exactly one clearly marked line that loads the notices; with it commented out the response is `{"server_time": …, "notices": []}` and the app shows WF-5:
```dart
Future<List<Map<String, dynamic>>> seedNotices() async {
  var notices = const <Map<String, dynamic>>[];
  // ▼▼ MOCK API RESPONSE — comment out the next line to see the Empty state (brief → States → Empty) ▼▼
  notices = await _loadFromAsset();
  return notices;
}
```
`DebugFlags.returnEmpty` gives the same result without editing code (tests use it or an injected empty seed).

## 6. Relative-time rules (domain `RelativeTime`) — D-09
All calendar math uses the **UTC offset embedded in `server_time`**, not the device zone (deterministic screenshots/tests).
1. diff < 1 min → *Just now* · 2. diff < 60 min → *n min ago* · 3. same server calendar day → *n h ago* · 4. previous calendar day → *Yesterday* ·
5. 2–6 calendar days earlier → weekday short name (Mon…, Bangla via intl) · 6. otherwise `d MMM` (add the year if different).
Check against the seed (server_time Wed 9 Dec 14:00): 12:00 today → “2 h ago”; Tue → “Yesterday”; Mon 7 → “Mon”; Sun 6 → “Sun”; Wed 2 Dec → “2 Dec”.
Meta string = `"{time} · {category}"`. In `bn`, numbers go through `NumberFormat`/`DateFormat` with the `bn` locale.

## 7. State semantics inside the fake
In-memory map `id → isRead` seeded from the asset; mutated by POSTs; returned by later GETs. Restarting the app recreates it from the asset (the “server” restarts); the app's local overrides then re-apply.
`GET` response = notices from the in-memory map + `server_time` constant from the asset (fixed anchor ⇒ reproducible screenshots).

## 8. Adapter implementation hints
`class MockApiAdapter implements HttpClientAdapter { Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? cancel) }` →
route on `o.method` + `o.uri.path` (+ `queryParameters['filter']`); return `ResponseBody.fromString(jsonEncode(body), status, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]})`;
make Dio treat ≥ 400 as an exception (default `validateStatus`). Inject `AssetBundle`/loader, `Future.delayed`-based `Delay` function (tests pass `(_) async {}`), `DebugFlags`, `ConnectivityProbe`.
