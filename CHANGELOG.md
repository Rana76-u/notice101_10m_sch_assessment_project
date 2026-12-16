# CHANGELOG (documentation package)

## Unreleased — 2026-12-16
- Keep swiped notices visible with their updated read state; temporarily disable their `Dismissible` wrapper until the Undo snackbar closes to prevent refresh assertions.
- Implemented swipe-to-read and swipe-to-unread with a six-second UNDO Snackbar; added unread rollback feedback and localized EN/BN labels.
- Expanded mock linked notices so attachment chips can be tested across multiple categories and read states.
- Fixed filter chip tap targets so they retain intrinsic widths and wrap horizontally as shown in WF-1.
- Changing filters now closes the expanded notice so only matching items remain visible; opening a notice still shows a brief pulsing body skeleton before its text appears.
- Made retry loading skeletons exclusive from the load-error view until a retry fails.

## 1.0.0 — 2026-12-14
- Initial documentation set generated from `Assessment_Brief.pdf` using the `MASTER_PROMPT.md` process.
- Extracted the two wireframe images from the PDF at native resolution; produced per-frame crops (`docs/reference/wireframes/`).
- Measured geometry and sampled colours from the wireframes (see `docs/design/screen_specifications.md`).
- Authored the 12-notice EN/BN seed (`assets/mock/notices.json`) and EN/BN strings (`assets/translations/`) — the 5 starter notices are kept verbatim except `published_at`, which is expanded to ISO-8601 (D-08). **Bangla translations of the 7 new notices and all UI strings are drafts; have a Bangla speaker review them.**
- Researched current toolchain facts (Flutter 3.50 Material deprecation, Riverpod 3 auto-retry, go_router 18, freezed 3, easy_localization) — recorded in the decision register with sources and verification status.
