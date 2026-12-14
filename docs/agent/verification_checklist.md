# Verification checklist (tick before declaring the project done)

## A. Brief “Must have” (B-p3)
- [ ] Notices fetched through a repository from the mock API; GET answered after 5 s
- [ ] All / Unread chips + unread count badge; pull to refresh
- [ ] Optimistic mark-as-read on open and Mark all read, both rolling back on failure; double taps protected
- [ ] Tapping expands in place; no detail screen
- [ ] Read state survives an app restart
- [ ] Bangla + English, no hard-coded user text · light + dark · colours/spacing from the theme
- [ ] Stack: Riverpod (codegen), go_router, dio, freezed, easy_localization · feature folders · screens never import data

## B. States (B-p2) — each visually verified (script in `testing_strategy.md` §5)
- [ ] Loading: skeleton visible for the full 5 s · [ ] Empty (mock response commented out) · [ ] Error shown offline and Retry works after reconnecting
- [ ] Rollback: item unread again + snackbar RETRY, no raw error · [ ] Unread filter “You're all caught up”

## C. Wireframe fidelity — F-01…F-12 (`screen_specifications.md` §7) all ✔; deviations listed with reasons

## D. Quality
- [ ] `dart format --set-exit-if-changed .` · [ ] `flutter analyze` zero issues · [ ] `flutter test` green · [ ] layer-rule test green
- [ ] No literal colours/sizes/strings in widgets · [ ] no `ignore` except the documented bridge one (if any) · [ ] no TODO/dead code
- [ ] Riverpod auto-retry disabled (global + controller) with a test · [ ] a11y pass (semantics, 1.3× text, targets) · [ ] dark + Bangla passes

## E. Deliverables (B-p3)
- [ ] ≥ 3 meaningful commits · [ ] README: how to run, key decisions, what was cut, what I'd do with more time · [ ] `docs/AI_USAGE_LOG.md` complete (all prompts, one by one)
- [ ] Screenshots of every screen on one phone · [ ] 30-second screen recording (or listed as a human action)
- [ ] The owner can explain every file and design choice (file map in README)

## F. Human-only items
Emulator/device setup · recording the video · Bangla copy review · confirming U-01…U-04 · pushing to any remote · submitting.
