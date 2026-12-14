# Implementation workflow

## Per-task loop
1. `git status` clean? Read `PROJECT_STATE.md`. 2. Open the next unchecked task in `docs/planning/tasks.md`; confirm dependencies are ticked.
3. Re-read the specs it cites (screen spec for UI tasks — **look at the wireframe PNG**). 4. Inspect existing code before writing anything.
5. Write the tests first or alongside. 6. Implement only the task's scope. 7. Generated code: `dart run build_runner build --delete-conflicting-outputs`.
8. Run `dart format .` → `flutter analyze` → `flutter test`. 9. Walk the task's acceptance criteria. 10. For UI tasks: run on the device and compare with the wireframe crop; note the result.
11. Tick the task, update `PROJECT_STATE.md` (done / next / blockers / decisions). 12. Update docs per `AGENTS.md` §11. 13. Commit. 14. Next task.

## Commit plan (≥ 3 required; target 7)
1. `chore: add documentation package and project scaffold` (T-001…T-003)
2. `feat(core): theme tokens, localization and app shell` (T-010…T-012)
3. `feat(data): mock API, local storage and notices repository` (T-020…T-025)
4. `feat(notices): state, optimistic read and mark-all with rollback` (T-030…T-032)
5. `feat(ui): notice list, filter chips and in-place expansion` (T-040…T-042)
6. `feat(ui): loading, empty, error, snackbar rollback and debug tools` (T-050…T-054)
7. `test/docs: quality pass, README, AI log, screenshots` (T-060…T-073)
Each commit must pass format/analyze/test. No force-push, no amending published history.

## Code conventions
Dart 3 features (records, patterns, sealed classes) where they simplify. `final` by default, `const` constructors, trailing commas, package imports, one public widget per file, file names `snake_case`.
Comments explain **why**, not what; reference the decision ID when a choice comes from the register (e.g. `// D-14`). Keep functions short; no TODOs left behind.
Never swallow exceptions silently: map to `NoticesFailure`, log in debug via `debugPrint`.

## Context recovery
If your context is lost: read `AGENTS.md` → `PROJECT_STATE.md` → `tasks.md`. Trust ticked tasks only if the tests for them pass (`flutter test`).
Before ending any session, update `PROJECT_STATE.md` (current task, what is half-done, exact next step).

## Reporting blockers
Write: what you tried, what the docs say, the options with consequences, your recommendation — under *Blockers* in `PROJECT_STATE.md`, then ask the human one focused question.
