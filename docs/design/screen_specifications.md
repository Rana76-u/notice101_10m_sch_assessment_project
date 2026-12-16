# Screen specifications

**Authority:** `docs/reference/Assessment_Brief.pdf`. The crops in `docs/reference/wireframes/` are the visual truth; this file turns them into numbers.
Status tags: **[WF]** measured/visible in a wireframe · **[BRIEF]** stated in the brief text · **[PROPOSED]** needed but not drawn (kept visually quiet) — see register.

## 0. How the measurements were taken
The wireframes are embedded PNGs (1304×904, two images). Each phone's inner screen is ≈ **368×728 px**; the layout, text wrapping
(e.g. “Exam routine published” wraps onto two lines; the “Classes” chip wraps onto a second row) is reproduced at a **≈ 360–393 dp wide phone
when 1 px ≈ 1 dp**. Therefore: **treat measured px as dp/sp.** Tolerance ±1–2 dp. Colours were sampled from pixels. Status bar (“9:41”) and phone
bezel are not part of the app.

Frames: `WF-1` Notices · `WF-2` Notice opened (in place) · `WF-3` Save failed (rollback) · `WF-4` Loading · `WF-5` Empty · `WF-6` Error.

## 1. Global layout
- Page background = surface (white). Horizontal page padding **16**. Content sits inside `SafeArea`.
- **Header row** (all frames): height **48**, top = status-bar inset + **12**. Left: “Notices” (screenTitle 24/32 bold). Right (WF-1..3 only): “Mark all read”
  (headerAction 18 semibold, primary colour), right-aligned at the 16 padding, 48 dp tap target. In WF-4/5/6 **only the title** is shown.
- **Filter chips** (WF-1..3 only): start **12** below the header row; `Wrap`, spacing **8** (horizontal) / **8** (run).
- **List** starts **12** below the chips (or **12** below the header row in loading). Items are separated by **12**.
- The header and chips are **pinned**; only the list area scrolls and hosts pull-to-refresh. [PROPOSED — wireframes do not show scrolling]
- Chips use intrinsic widths within the `Wrap`; their ≥48 dp tap targets must not stretch them to the full row width.
- No AppBar, divider, FAB, bottom bar, or shadows anywhere.

### Visibility matrix
| Screen state | Title | “Mark all read” | Chips | Content |
|---|---|---|---|---|
| Initial loading (no data yet) | ✓ | – | – | 5 skeleton rows (WF-4) |
| Data, non-empty | ✓ | ✓ (disabled/45 % when 0 unread) | ✓ | list (WF-1) |
| Data, selected filter has no items | ✓ | ✓ | ✓ | Unread → “caught up” view; category → empty view |
| Data, API returned `[]` | ✓ | – | – | empty view (WF-5) |
| Error, no data | ✓ | – | – | error view (WF-6) |
| Refreshing with data | as “Data” | | | + pull-to-refresh spinner |
| Refresh failed with data | as “Data” | | | list stays + snackbar “Couldn't load notices” + RETRY [PROPOSED] |

## 2. Filter chip [WF-1]
Height **38**, stadium shape, horizontal padding **20**, label chipLabel 18/24 medium. Widths follow the label (≈ All 59, Unread 104, Exams 98, Classes 110).
- **Selected:** fill `primary` (#0891B2), label white, no border.
- **Unselected:** transparent fill, **2 px** border `muted` (#7D869A), label `muted`.
- Order: **All · Unread · Exams · Classes** (no “General” chip — [WF]). On a 360–393 dp phone “Classes” wraps to the second row exactly as drawn.
- Tap target: expand the hit area to ≥ 48 dp height without changing the 38 dp visual.
- **Unread count badge** [BRIEF requires it; WF shows none → PROPOSED D-11]: inside the Unread chip, after the label with **6** gap — a circle/pill
  min 22×22, label 14 bold; unselected chip: fill `primary` + white digits; selected chip: fill white + `primary` digits. Hidden when the count is 0.
  Count = all unread notices (ignores the category filter). Updates instantly (optimistic). Semantics: “Unread, 7”.

## 3. Notice item
An item = **header card** (+ **body block** when expanded).

### 3.1 Header card [WF-1]
- Size: width = screen − 32; height content-driven (WF: **108** with a 2-line title, **81** with a 1-line title; includes border).
- Shape: radius **20**, border **2 px** `border` (#DDE2EC), fill `surface`. No elevation.
- Padding: **16** horizontal, **12** vertical. Row, vertically centred: `[tile 48×48] 16 [text column, expands] 16 [“New” label]`.
- **Tile:** 48×48, radius **16**, fill `tile` (#DAEFF3), centred emoji **28**: Exams 📢 · Classes 🎥 · General 📄. (Decorative: excluded from semantics.)
- **Text column:** title cardTitle **20/27 bold** `ink` (wraps, no ellipsis; WF shows 2 lines) → gap **4** → meta **18/22 regular** `muted`:
  `"{relative time} · {category}"` with a middle dot ` · ` (e.g. “2 h ago · Exams”, “Yesterday · Classes”, “Mon · General”). The meta wraps like the title
  (WF-1 card 2 shows “Yesterday ·” / “Classes”).
- **“New” label:** only when unread. newLabel **19 bold** `primary`, right edge at the 16 inner padding, vertically centred in the card. It is **text**, so unread is
  distinguishable without colour [BRIEF].
- **Unread vs read (“read items fade back”):** unread = full opacity + bold title + “New”. **Read = the entire card at 45 % opacity** (sampled: title #979AA1, meta #C4C8D1,
  border #F0F2F6, tile #EEF7F9) and **no “New”**. Read cards stay tappable.
- Cards are separated by **12**. Press feedback: subtle ink splash using `tint` (#E6F6FA); no elevation change.

### 3.2 Expanded (opened in place) [WF-2]
- Tapping a card (unread or read) toggles expansion; **only one item is open at a time** (opening another collapses the first) [PROPOSED D-13].
- The **header card keeps its size and border**; it is shown at **full opacity** while open and without “New” once read (WF-2, first card).
- **Body block** (the grey bars in WF-2 stand for the full text): starts **12** below the header card, **left edge aligned with the card's outer left edge**,
  width = card width, text body **18/26 regular** `ink` in the active language (`body_en`/`body_bn`), then **12** before the next card. Not inside the border [PROPOSED D-12;
  alternative “text inside the card border” recorded as option B]. Optional bonus: attachment chip under the text when `link != null`.
- When opened, keep a quiet skeleton of three body-width bars visible for **350 ms** before showing the body text [PROPOSED D-34]. Reuse the list skeleton pulse and honor reduced-motion settings; this is a brief presentation delay, not another API request.
- Selecting a different filter collapses the expanded notice before showing results, so every displayed notice matches the newly selected filter [CONFIRMED D-14].
- Animation: height + fade **200 ms**, ease-in-out; instant when “reduce motion” is on.
- Collapsing a read card returns it to the 45 % faded look.

### 3.3 Optimistic read and rollback [WF-2 → WF-3]
1. Tap unread card → card expands, “New” disappears, count badge −1 **immediately**; the save starts (POST ≈ 0.5 s).
2. Save OK → nothing visible changes.
3. Save fails → flag reverts to unread (“New” returns, full opacity, badge +1), the card **collapses** to its WF-1 look [PROPOSED D-15 — WF-3 shows it collapsed],
   and the snackbar (§5) appears. No raw error text.
4. RETRY re-applies the optimistic read (badge −1, “New” gone) and repeats the save; it does **not** re-expand the card [PROPOSED D-16].

## 4. State views
### 4.1 Loading [WF-4]
Header shows only the title. **5 skeleton rows**, first row **12** below the header row. Row height **68**, row gap **12**:
tile placeholder **68×68** radius **20** fill `skeleton` (#DDE2EC) at the left padding; **16** gap; two bars (radius 8 / stadium, fill `skeleton`):
bar 1 height **16**, ≈ **93 %** of the available width, top offset 14; bar 2 height **16**, ≈ **56 %** of the available width, top offset 38.
No borders. Subtle opacity pulse (0.6↔1.0, 1.2 s) is allowed; disable with reduce-motion [PROPOSED]. Must stay visible for the full **5 s** GET delay.

### 4.2 Empty [WF-5]
Header = title only. Content block centred in the area under the header, horizontal padding **32**, centred text:
circle **116** fill `tile` with 📢 at **56** → **12** → “No notices yet” (stateTitle 20/27 bold `ink`) → **12** → “New notices from your school show up here”
(stateBody 18/26 `muted`, wraps after “school”).

### 4.3 Error [WF-6]
Header = title only. Same centred block: circle **116** fill `errorTint` (#FBE8E5) with an **outlined warning triangle** icon (stroke `muted`, ≈ 44 dp; Material
`warning_amber_rounded` or equivalent) → **12** → “Couldn't load notices” (stateTitle) → **12** → “Check your connection and try again.” (stateBody, wraps before “again.”)
→ **12** → **Retry** button: stadium, **40** high, ≈ 103 wide (padding 28 h), fill `primary`, label white 18 bold. Retry reloads (skeletons return).
While that retry is in progress, show only the loading skeletons; the error view returns only if the request fails [CONFIRMED D-35].

### 4.4 “You're all caught up” (Unread filter, 0 unread) [BRIEF text; layout PROPOSED]
Same block as §4.2 but under the still-visible header/chips: circle **116** fill `tile` with ✅ at **56**, title “You're all caught up”, body “There are no unread notices right now.”
If an opened notice is expanded while the Unread filter remains selected, it stays visible until collapsed. Changing filters collapses it first, then applies the new filter (D-14).

### 4.5 Category filter with no items
Reuse §4.2 (“No notices yet”). No new copy.

## 5. Snackbar [WF-3]
Floating, margin **16** left/right, **12** above the bottom safe area; height ≈ **53** (padding 16×15); radius **14**; fill `snackbarBg` (#222A3A);
message 18/22 regular white at **16** left padding; action “RETRY” 18 bold `snackbarAction` (#FFB86B), letter-spacing 0.5, **16–20** right padding.
Duration ≈ 6 s, dismissible, replaces any current snackbar. Texts: mark-read failure “Couldn't mark as read”; mark-all failure “Couldn't mark all as read”;
refresh failure “Couldn't load notices”. The action label is `snackbar.retry`.
After a swipe dismisses a notice, keep the updated notice visible with its new read state; temporarily replace its `Dismissible` wrapper until the undo snackbar closes so a refresh cannot rebuild a dismissed `Dismissible`.
Undo restores the prior read flag, after which the active filter determines whether the notice is visible.

## 6. Hidden debug tools [BRIEF: “a small debug switch”; placement PROPOSED D-19]
Long-press the “Notices” title → modal bottom sheet (localized): switches **Fail next load**, **Fail next save**, **Return an empty list**, and a **Language** EN | বাং
selector. Each failure switch fires once then resets. Not visible otherwise; must not alter any wireframe frame.

## 7. Wireframe fidelity checklist (use in T-060 and before submission)
| # | Compare | Pass when |
|---|---|---|
| F-01 | WF-1 header | “Notices” left bold; “Mark all read” teal, right; nothing else |
| F-02 | WF-1 chips | 4 chips in order; All filled teal; “Classes” on 2nd row; no General chip |
| F-03 | WF-1 card 1 | tile + 📢; 2-line bold title; “2 h ago · Exams”; teal “New” right, vertically centred |
| F-04 | WF-1 card 2 | tile + 🎥; “New live class added” wraps to 2 lines; meta wraps “Yesterday · / Classes” |
| F-05 | WF-1 cards 3–4 | whole cards ≈ 45 % opacity, no “New”, tile tinted lighter |
| F-06 | WF-2 | first card: no “New”, full opacity, text block below it, 12 gaps; 2nd card still “New” |
| F-07 | WF-3 | first card “New” again & collapsed; dark snackbar bottom, “RETRY” amber |
| F-08 | WF-4 | title only; 5 skeleton rows (68 tile + 2 bars); no chips |
| F-09 | WF-5 | centred 116 circle + 📢; title + 2-line body; no chips/action |
| F-10 | WF-6 | centred 116 pink circle + warning icon; title; body; teal Retry pill |
| F-11 | all | radii: card 20, tile 16, snackbar 14, chips/buttons stadium; border colour #DDE2EC |
| F-12 | all | no AppBar/shadows/dividers/extra elements |
