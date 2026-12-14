# Notice 101

A calm, scannable notice board on a single screen (Flutter). _One-paragraph summary + 1–2 screenshots._

## How to run
```bash
flutter --version          # stable ≥ 3.50.2 (record the exact version used)
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run                # phone/emulator
flutter analyze && dart format --set-exit-if-changed . && flutter test
```
Debug tools: **long-press the “Notices” title** → fail next load / fail next save / empty list / language.
See the three states: Loading = cold start (5 s skeleton) · Empty = comment out the marked line in `mock_notices_store.dart` (or the debug switch) · Error = airplane mode, then **Retry**.

## Key decisions
_Summarise the 8–10 that matter (link `docs/decisions/decision_register.md`):_ material_ui on Flutter 3.50 (D-01) · Riverpod auto-retry disabled (D-03) · custom Dio adapter (D-06) · 5 s GET / 0.5 s POST (D-07) ·
ISO timestamps + server-time-relative labels (D-08/09) · optimistic update + guarded rollback · local overrides written only after the mock accepted the change (D-18) · wireframe-sampled colours (D-20) · unread badge in the Unread chip (D-11) · offline simulation (D-17).

## What I cut
_Bonus items not built, known deviations from the wireframes (with reasons), accessibility exceptions (R-05)._

## What I would do with more time
_E.g. real backend/pagination, unit-test coverage report, golden tests with bundled fonts, Bangla copy review, tablet layout, richer offline handling, analytics-free crash reporting._

## Project map (every file in one line)
_Table: path → purpose. The owner must be able to explain each._

## Testing
_What is covered (see `docs/testing/testing_strategy.md`), how to run, results._

## AI usage
All prompts, one by one: [`docs/AI_USAGE_LOG.md`](docs/AI_USAGE_LOG.md). Tools used: _list_. How I verified AI output: _tests, analyzer, wireframe comparison, manual script_.

## Screenshots and recording
`docs/screenshots/` (01–06) and `docs/screenshots/demo.mp4` (30 s).
