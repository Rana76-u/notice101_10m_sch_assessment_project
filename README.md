# Notice 101 — agent documentation package

Drop the **contents of this folder into the root of an empty git repository**, then give an AI coding agent this instruction:

> Read `AGENTS.md` and follow it. Start with `PROJECT_STATE.md`, then do the next task in `docs/planning/tasks.md`.

## What is here
| Path | Purpose |
|---|---|
| `AGENTS.md` | Binding instructions for the coding agent (read first) |
| `PROJECT_BRIEF.md` / `PROJECT_STATE.md` / `CHANGELOG.md` | Summary, live status/handoff, doc history |
| `docs/reference/` | The original **Assessment_Brief.pdf**, per-frame wireframe crops, a copy of `MASTER_PROMPT.md` |
| `docs/design/` | Screen specifications (measured from the wireframes) and UI/UX guidelines (tokens, a11y) |
| `docs/requirements/` | Requirements with IDs and status (Confirmed / Proposed / Assumed / Unresolved) |
| `docs/architecture/` | System architecture, mock API specification |
| `docs/decisions/` | Decision, assumption, risk and open-question register (incl. research log) |
| `docs/planning/` | Milestones and executable tasks |
| `docs/testing/` | Test strategy, cases, manual verification script |
| `docs/agent/` | Workflow, verification checklist |
| `docs/templates/` | README template for the finished app; `docs/AI_USAGE_LOG.md` is the prompt log the brief asks for |
| `docs/audit/` | Documentation completeness audit |
| `assets/mock/notices.json` | 12 EN/BN seed notices (copy to the app as-is) |
| `assets/translations/{en,bn}.json` | UI strings for `easy_localization` (Bangla = draft) |

## Notes for the owner
- The agent builds **code**; this package contains **no Flutter code**. Nothing here has been compiled or run.
- Five defaults need your confirmation (listed in `PROJECT_STATE.md`). They are already followed so work is never blocked.
- Run `flutter create --org com.example --project-name notice_101 --platforms android,ios .` in the repo root (task T-001);
  it must not overwrite these docs — check `git diff` afterwards.
