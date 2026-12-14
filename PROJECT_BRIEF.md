# PROJECT_BRIEF — Notice 101

**What:** A small notice board on a single screen. Students see notices, unread ones stand out, and tapping a notice opens it
**in place** (the card expands) and marks it read straight away. A failed save must roll back kindly.
**Source of truth:** `docs/reference/Assessment_Brief.pdf` (UI/UX authority) — the owner wants the UI *exactly similar* to its wireframes.
**Mood:** calm, clear, scannable; unread items obvious at a glance, read items fade back.
**Palette (suggested by the brief):** `#0891B2` `#E6F6FA` `#0F2530` `#E5484D` — wireframe-sampled colours take precedence where they differ (register D-20).

## Scope
In: notice list (All / Unread / Exams / Classes), unread count badge, optimistic mark-as-read on open with rollback, Mark all read
with rollback, double-tap protection, pull-to-refresh, skeleton/empty/error states, “You're all caught up”, local persistence of
read state, mock API (Dio adapter), EN + BN, light + dark, debug switch to force one failure.
Out: separate detail screen, real backend, auth, push notifications, analytics, real API keys, random errors.
Bonus (only after the core is perfect): attachment chip for notices with a link; swipe to mark read/unread with undo.

## Users
Students reading school notices on a phone, often one-handed, sometimes in Bangla, sometimes with poor connectivity.

## Deliverables (brief p.3)
1. Git repo, ≥ 3 meaningful commits. 2. `flutter analyze` clean, code formatted. 3. README: how to run, key decisions, what was cut,
what you would do with more time, AI usage log (all prompts in a file, one by one). 4. Screenshots of every screen on one phone +
a 30-second screen recording.

## Success criteria
The six wireframe frames are reproduced; every “Must have” in the brief works; Loading (5 s skeleton), Empty, Error (+Retry after
reconnect) are visually verified; rollback works via the debug switch; read state survives a restart; the owner can explain every file.
