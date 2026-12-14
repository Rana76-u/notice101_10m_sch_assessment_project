# UI/UX guidelines and design tokens

Mood: **calm, clear, scannable** [BRIEF]. Unread = obvious at a glance; read = fades back. Precedence for visual values:
**wireframe-sampled > brief's suggested palette > derived** (register D-20). Implement every value below as a theme token (`lib/core/theme`), never inline.

## 1. Colour tokens
| Token | Light | Dark (derived, PROPOSED D-21) | Source |
|---|---|---|---|
| `primary` | `#0891B2` | `#22B8D8` | palette = WF (exact match) |
| `onPrimary` | `#FFFFFF` | `#0F2530` | WF / derived |
| `background` / `surface` | `#FFFFFF` | bg `#0F2530` · card surface `#14303D` | WF / palette (`#0F2530` = dark ink) |
| `ink` (text) | `#1B2230` | `#E7F0F3` | WF sampled (palette suggested `#0F2530`) |
| `muted` (meta, unselected chip) | `#7D869A` | `#9FB0BC` | WF sampled |
| `border` | `#DDE2EC` | `#2A4756` | WF sampled |
| `skeleton` | `#DDE2EC` | `#234556` | WF sampled |
| `tile` (icon tile, empty circle) | `#DAEFF3` | `#1D4252` | WF sampled |
| `tint` (ripple / pressed) | `#E6F6FA` | `#14303D` | palette |
| `errorTint` (error circle) | `#FBE8E5` | `#3A2A2D` | WF sampled |
| `error` (semantic) | `#E5484D` | `#FF6B70` | palette (not visible in WF; used for `ColorScheme.error` only) |
| `snackbarBg` | `#222A3A` | `#2E4452` | WF sampled / derived (must separate from bg) |
| `snackbarText` | `#FFFFFF` | `#E7F0F3` | WF |
| `snackbarAction` | `#FFB86B` | `#FFB86B` | WF sampled |
| `readOpacity` | `0.45` | `0.45` | WF derived (all read-card colours ≈ 45 % alpha) |

Expose as a `ThemeExtension<NoticeTokens>` plus a `ColorScheme` (primary, onPrimary, surface, onSurface, error). Dark = `Brightness.dark` driven by the system setting.

## 2. Typography (platform default font; sizes in sp)
| Role | Size/line | Weight | Colour |
|---|---|---|---|
| screenTitle | 24/32 | 700 | ink |
| headerAction | 18/24 | 600 | primary |
| chipLabel | 18/24 | 500 | muted / onPrimary |
| cardTitle | 20/27 | 700 | ink |
| cardMeta | 18/22 | 400 | muted |
| newLabel | 19/24 | 700 | primary |
| body (opened notice) | 18/26 | 400 | ink |
| stateTitle | 20/27 | 700 | ink |
| stateBody | 18/26 | 400 | muted |
| button | 18/24 | 700 | onPrimary |
| snackbar message / action | 18/22 | 400 / 700 (+0.5 spacing) | snackbarText / snackbarAction |
| badge | 14/16 | 700 | see §2 of screen spec |

Fonts: no bundled font by default (D-26). Bangla relies on the platform's Bangla font; if glyphs are missing on the test device, bundle **Noto Sans Bengali** (OFL) as a `fontFamilyFallback`.
Digits: in `bn` locale format numbers/dates through `intl` so digits render as ০–৯.

## 3. Spacing, size, radius tokens
`space.xs=4 · sm=8 · md=12 · lg=16 · xl=32`. Sizes: `tile=48`, `skeletonTile=68`, `chipHeight=38`, `stateCircle=116`, `buttonHeight=40`, `headerRowHeight=48`, `emojiTile=28`, `emojiState=56`, `borderWidth=2`.
Radii: `card=20`, `tile=16`, `skeletonTile=20`, `snackbar=14`, `chip/button=stadium`, `bar=8`.
Elevation: none anywhere. Border/tonal difference is the only separation.

## 4. Motion
Expand/collapse 200 ms ease-in-out (height + fade). Skeleton opacity pulse 1.2 s. Everything respects `MediaQuery.disableAnimations` (no motion). No page transitions (single screen).

## 5. Iconography
Category tiles use **emoji**, as the wireframes do: Exams 📢 (U+1F4E2), Classes 🎥 (U+1F3A5), General 📄 (U+1F4C4); empty state 📢; caught-up ✅ (D-27). Error state uses the Material outlined warning triangle.
Emoji look different per platform (wireframe = Apple style); this is accepted (R-03). If an emulator lacks colour emoji, use a Google-APIs system image.

## 6. Accessibility
- **Unread without colour alone** [BRIEF]: bold title + the word “New” + full opacity vs faded. Never rely on teal only.
- **Semantics:** each card = one node: “Unread|Read, {title}, {time}, {category}”, hint “Double tap to open/close”, `expanded` state, `button`. Header action = button (disabled when none unread). Chips = `selected` + label; Unread chip announces count. Emoji tile excluded. Snackbar action is focusable.
- **Tap targets ≥ 48 dp** (chips, “Mark all read”, Retry) while keeping the drawn size.
- **Text scale:** layout must survive 1.3× without clipping/overflow (cards grow; chips wrap).
- **Reduce motion** honoured. Screen-reader announcement when the badge changes is optional.
- **Contrast (computed WCAG ratios):**

| Pair | Ratio | Note |
|---|---|---|
| ink #1B2230 on white | 15.9 : 1 | AAA |
| muted #7D869A on white | **3.65 : 1** | below 4.5 : 1 for normal text — **wireframe-exact; accepted exception (R-05)**; candidate fix `#667085` (≈ 5 : 1, unverified) if the owner prefers AA |
| primary #0891B2 on white / white on primary | **3.68 : 1** | passes only as “large/bold” text (“New” 19 bold OK; “Mark all read” 18 semibold borderline) — exception R-05 |
| snackbar text white on #222A3A | 14.4 : 1 | ok |
| RETRY #FFB86B on #222A3A | 8.4 : 1 | ok |
| dark: ink / muted on #0F2530 | 13.7 / 7.1 : 1 | ok |
| dark: muted on card #14303D | 6.2 : 1 | ok |
| dark: primary on #0F2530 / on card | 6.7 / 5.9 : 1 | ok |
| dark: snackbar #2E4452 vs bg #0F2530 | ≈ 1.6 : 1 | separation only; text inside is high contrast |
Read items are intentionally faded to 45 % (a design requirement); they remain readable but low-contrast by design.

## 7. Content and tone
Short, kind, no jargon, no blame (“Couldn't mark as read”, not “Error 500”). Copy for every state is fixed by the wireframes/brief and lives in `assets/translations/{en,bn}.json`. Bangla strings are drafts needing native review.

## 8. Implementation notes
- Import UI from `package:material_ui/material_ui.dart` (Flutter 3.50 deprecates the bundled library — D-01). Do not mix both libraries in one file.
- Use `Opacity`/`AnimatedOpacity` for the read fade on the whole card; avoid per-colour alpha hacks.
- Chips: build with `Material` + `InkWell` (custom stadium) rather than fighting `FilterChip` defaults, so size/border match exactly.
- Keep widgets small: `NoticesHeader`, `FilterChips`, `NoticeCard`, `NoticeBody`, `SkeletonList`, `StateView` (empty / caught-up / error variants), `DebugSheet`.
