# AGENTS.md — Notice 101 (read this first, every session)

You are an AI coding agent building **Notice 101**: a single-screen Flutter notice board
(Android first, iOS buildable). This file is binding. If anything below conflicts with your habits, this file wins.

## 1. Mission
Build the app described in `docs/reference/Assessment_Brief.pdf`.
*Finishing the core well beats starting everything* (brief, p.1). The human owner must be able to explain **every file and
every design choice** you submit, so keep code small, boring, and commented where a choice is non-obvious.

## 2. Read order (do not skip)
1. `PROJECT_STATE.md` — current status, blockers, next task.
2. `docs/reference/Assessment_Brief.pdf` and `docs/reference/wireframes/*.png` — **the UI/UX authority.**
   Open the PNGs with your image-viewing ability. Do not work from prose descriptions alone.
3. `docs/design/screen_specifications.md`, then `docs/design/ui_ux_guidelines.md`
4. `docs/requirements/requirements.md`
5. `docs/architecture/system_architecture.md`, `docs/architecture/api_specification.md`
6. `docs/decisions/decision_register.md` (decisions, assumptions, risks, open questions)
7. `docs/planning/tasks.md` (pick the next task) and `docs/testing/testing_strategy.md`
8. `docs/agent/implementation_workflow.md`, `docs/agent/verification_checklist.md`

`docs/reference/MASTER_PROMPT.md` is the planning process that produced these docs. It is background, not a build instruction.

## 3. Authority and conflict rules
Precedence, highest first:
1. **Assessment Brief PDF** (text + wireframes). The owner's explicit instruction: *the UI must be exactly similar to the
   wireframes; follow the PDF strictly for UI/UX.*
2. Decisions marked **Confirmed** in `decision_register.md`.
3. Decisions marked **Proposed** (follow them unless the owner overrides; they exist to remove ambiguity).
4. Everything else in these docs.
5. Your own preferences (last).

If a doc contradicts the PDF, the PDF wins: fix the doc, log it in `decision_register.md` and `CHANGELOG.md`.
If the PDF itself is ambiguous and the register has a Proposed answer, follow it. Only stop and ask when an item is
**Unresolved and blocks the current task**. Never silently invent a requirement.

## 4. UI fidelity rules (non-negotiable)
- The six wireframe frames (`01`…`06` in `docs/reference/wireframes/`) define layout, hierarchy, copy, colours, radii,
  spacing and which elements appear in which state. `docs/design/screen_specifications.md` gives measured values.
- Add **no visible UI** that is not in the wireframes (no AppBar, FAB, bottom nav, dividers, extra buttons, extra icons).
  Debug tooling is reachable only through a hidden long-press on the “Notices” title (see register D-19).
- Where the brief requires something the wireframes do not show (unread count badge, caught-up view, body text of an opened
  notice) use the **Proposed** treatment in the screen spec and keep it visually quiet.
- Verify fidelity before closing any UI task: run the app on a ~360–393 dp wide phone, capture each state, and compare it
  side by side with the matching wireframe crop. Record the result in `PROJECT_STATE.md`.

## 5. Stack (all mandatory — brief p.3)
Latest **stable** Flutter + Dart 3; `flutter_riverpod` with `riverpod_annotation` codegen (`riverpod_generator`), `go_router`,
`dio`, `freezed` (+`json_serializable`), `easy_localization` (English + Bangla). Approved extras, each justified in the register:
`material_ui` (D-01), `shared_preferences` (D-18), `connectivity_plus` (D-17), `intl`, `flutter_lints`, `build_runner`.
**Adding any other dependency needs human approval.**

Version facts verified on 2026-12-14 (details and sources: `docs/decisions/decision_register.md` §Research):
- Flutter **3.50** (Dart 3.14) is the latest stable; **3.50.2+** is required for correct `gen-l10n` behaviour. In 3.50 the bundled
  Material/Cupertino libraries are **deprecated** → import UI from `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- Riverpod 3.x **retries failed providers automatically** (up to 10×, back-off). This would break the Error state. Disable it
  globally (`ProviderScope(retry: (c, e) => null)`) **and** on the controller.
- `go_router` ≥ 18 detects `MaterialApp` from `material_ui`; `go_router` 17 detects the legacy one. Use ≥ 18.
- `freezed` 3.x requires `abstract class` (or `sealed class`) for classes with factory constructors.
- Resolve versions with `flutter pub add <pkg>`; record the resolved versions in `PROJECT_STATE.md`. Do not hand-write
  version numbers from memory.

## 6. Architecture rules (details: `docs/architecture/system_architecture.md`)
- Folders per feature: `lib/features/<name>/{data,domain,presentation}`. App wiring in `lib/app`, shared code in `lib/core`.
- **Nothing under `presentation/` may import `data/`.** (Brief: “Screens never import the data layer.”) `domain/` imports no
  Flutter UI, no Dio, no storage. The repository implementation is injected from `lib/app` via a provider override.
  `test/architecture/layer_rules_test.dart` enforces this; keep it green.
- State: Riverpod codegen (`@riverpod`). Models: `freezed`. No `setState` for shared state. No global singletons.
- **No hard-coded user-facing text.** Every string goes through `easy_localization` keys in `assets/translations/{en,bn}.json`.
  Keys must exist in both files (a test checks parity). Debug-panel strings are localized too.
- **Colours, spacing, radii, sizes and text styles come from the theme tokens** (`lib/core/theme`). No literals like
  `Color(0xFF…)`, `EdgeInsets.all(16)`, `fontSize: 18` in widgets.
- Never show a raw exception to the user. Map errors to `NoticesFailure`, then to localized copy.
- No real API keys, no real network calls, no analytics. Mock data only.

## 7. Behaviour rules that are easy to get wrong
- Opening an unread notice: expand **and** mark read **instantly** (optimistic); badge counts down at once.
- A failed save reverts the flag, collapses the card, and shows the snackbar “Couldn't mark as read” + RETRY. No raw error.
- Protect against double taps: at most one in-flight save per notice, one for “Mark all read”.
- Read state persists across restarts (local storage), written **only after the mock API accepted the change**.
- GET latency is **5 s** (skeletons must be visible); POST latency ≈ 0.5 s. Both live in one config object.
- Turning the internet off must produce the Error state; Retry must work after reconnecting (D-17).
- Riverpod automatic retry must be off (see §5) or the Error state will appear 10+ failed attempts late.

## 8. Workflow (summary — full version in `docs/agent/implementation_workflow.md`)
1. Inspect the repo. 2. Pick the next unchecked task in `docs/planning/tasks.md` whose dependencies are done.
3. Implement **only** that task's scope. 4. Write/update tests. 5. Run `dart format .`, `flutter analyze`, `flutter test`.
6. Check acceptance criteria. 7. Tick the task, update `PROJECT_STATE.md`. 8. Update docs if behaviour or decisions changed.
9. Commit. 10. Next task. Never mark a task done without running the checks.

## 9. Git rules
- Local commits are **pre-authorised** by the brief (≥ 3 meaningful commits). Use Conventional Commits
  (`feat(data): …`, `test: …`, `docs: …`). One concern per commit; the tree must analyze and test clean at each commit.
- Do **not** push, create remotes, tag releases, or rewrite history without human approval.

## 10. Quality gates (definition of done for the whole project)
`dart format --set-exit-if-changed .` clean · `flutter analyze` reports **no issues** · `flutter test` all green ·
no `// ignore` except the one documented `deprecated_member_use` on the compatibility bridge if it is needed · all three states
(Loading, Empty, Error) and the rollback verified visually · README and AI log complete · screenshots + 30 s recording present
(or listed in `PROJECT_STATE.md` as a human action).

## 11. Documentation maintenance
| You changed… | Update… |
|---|---|
| a requirement or behaviour | `requirements.md`, `screen_specifications.md` if UI-visible, `testing_strategy.md` |
| architecture / folders / providers | `system_architecture.md` |
| mock API shape or latency | `api_specification.md` |
| a decision, dependency, or assumption | `decision_register.md` (+ `CHANGELOG.md`) |
| task status or blockers | `tasks.md`, `PROJECT_STATE.md` |
Prefer one authoritative place per fact and link to it.

## 12. Missing information and blockers
1. Search the docs and the PDF. 2. Use the Proposed decision if one exists. 3. Otherwise record an **Assumed** entry in the
register and continue with the least risky option. 4. If it is **Unresolved** and blocks the task, write it under *Blockers* in
`PROJECT_STATE.md`, stop that task, and ask the human a single focused question.

## 13. Actions that require human approval
Pushing/remote creation · adding dependencies beyond §5 · changing anything visible in a wireframe · changing the stack ·
installing SDKs or emulators on the human's machine · anything involving credentials, money, or real user data ·
deleting or rewriting these docs · publishing the app.

## 14. AI usage log (brief deliverable)
The brief requires “all prompts in a file, one by one”. Maintain `docs/AI_USAGE_LOG.md`: append every human prompt you receive
(verbatim), the tool/model used, what changed, and any human edit. The first two entries are pre-filled. Do not fabricate entries.
