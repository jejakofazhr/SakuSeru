# SakuSeru Mobile Dashboard (FigCraft) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Draw the "Dashboard Utama" screen from DESIGN.md §7 live in FigCraft, on page `Mobile Design`, using only the Finance Edition tokens.

**Architecture:** Finance tokens go in as a new variable collection plus four currency text styles (Task 1). A small kit of icon and icon-badge components sits on the page (Task 2). The screen is a 390 px vertical auto-layout frame assembled top to bottom (Tasks 3–5), then duplicated for the after-transaction toast state (Task 6). Every surface follows the `NeoSurface` contract: solid `#121212` border, hard shadow with 0 blur, offset from `NeoElevation`.

**Tech Stack:** FigCraft MCP (`batch`, `create_node`, `set_properties`, `screenshot`, `get_node`), font Poppins (bundled faces: Regular, Italic, Bold).

**Spec:** `DESIGN.md` (tokens, typography, components, §7 wireframe). The health and safe-to-spend rules come from `ARCHITECTURE.md` (`BudgetCalculator`).

## Global Constraints

- Canvas `#FAF7F0`, card `#FFFFFF`, muted `#F1EDE4`, ink `#121212`, secondary ink `#4A4A4A`.
- Brand `#FFD426`. Safe `#22C55E`, warning `#FDE047`, overbudget `#FF4D6D`, reward `#FF6B9D`, savings `#8B5CF6`, transport `#38BDF8`, food `#A3E635`, snack `#FF922B`, AI glow `#E9D5FF`.
- Borders: thin `1.5` (badge/chip), standard `2.0` (card/button/input), heavy `2.5` (FAB, hero card).
- Radius `8 / 12 / 16 / 999`. Elevation offsets: sm `(2,2)`, md `(4,4)`, lg `(6,6)`. Shadow colour `#121212`, blur `0`.
- Currency type: hero `32 Bold, -0.5`; card `20 Bold`; row `15 / 600`; prefix `12 / 600`.
- Every pressable target is at least 48×48 (NeoPressable rule).
- Icons: 24×24, 2 px stroke, round caps, placed inside a NeoIconBadge.
- **Deviation (font):** FigCraft ships Poppins without SemiBold, so the 600 tokens render as Bold. Poppins here has no `tnum` feature. Set `features: {"tnum": true}` on currency text anyway so the intent carries into the Flutter build.
- No git repo here. The checkpoint at the end of the plan is `file.save` to `c:\1CodePerimental\NeoBut\NeoBut.figcraft`.

## Screen Data (consistent with BudgetCalculator)

Health rule: remaining ≤ 0 → overbudget. Otherwise remaining/limit ≤ 0.25 → warning. Otherwise safe. The tab percentage and the bar fill both show the remaining ratio. Bar colour follows health, tab colour follows the pos (envelope).

Card geometry: card width (390 − 2×20 − 12) ÷ 2 = 169. Content width 169 − 2×2 border − 2×14 padding = **137**. Track inner width 137 − 2×2 = **133**.

| Pos | Tab/Badge colour | Icon | Limit | Remaining | Tab | Health | Bar fill (of 133 px) | In safe-to-spend |
|---|---|---|---|---|---|---|---|---|
| Makan | `#A3E635` | makan | 1.260.000 | 820.000 | 65% | safe | 86 | yes |
| Jajan | `#FF922B` | jajan | 400.000 | 80.000 | 20% | warning | 27 | yes |
| Bensin | `#38BDF8` | bensin | 500.000 | 300.000 | 60% | safe | 80 | no |
| Self-Reward | `#FF6B9D` | reward | 150.000 | −30.000 | JEBOL | overbudget | 133 (full crimson) | yes |
| Tabungan | `#8B5CF6` | tabungan | 1.500.000 | 1.500.000 | 100% | safe | 133 | no |
| Tagihan | `#FFD426` | tagihan | 1.000.000 | 250.000 | 25% | warning | 33 | no |

Safe-to-spend = (820.000 + 80.000 − 30.000) ÷ 12 days = **Rp 72.500**. The hero copy is "12 hari menuju gajian" and "dari Rp 870.000 sisa pos fleksibel".

Decision: an overbudget bar shows full crimson, not the calculator's clamped 0, because an empty bar reads the same as an untouched pos.

## Review Focus

1. A 9-digit amount (`Rp 1.500.000`) in a half-width card must fit on one line inside the 137 px content width. Task 4 verifies the Tabungan amount row width.
2. Overbudget must read as negative without colour (colour is not the only cue). Task 4 asserts the "−" sign and the `JEBOL` tab label.
3. The longest pos name, "Self-Reward", must not wrap the badge row. Task 4 checks that the name text height is a single line (≤ 22 px).
4. Touch targets. Task 3 asserts the bell button is 48×48, and Task 5 asserts nav slots and the FAB are at least 48 px high.
5. The toast must not cover the FAB. Task 6 asserts the toast's bottom edge is above the nav bar's top edge.

---

### Task 1: Finance tokens and currency text styles

**Interfaces:**
- Produces: variable collection `03. Finance Tokens` (15 colour variables, names `fin/<token>` using the DESIGN.md token names, e.g. `fin/brandPrimary`). Text styles `Finance/Currency Hero`, `Finance/Currency Card`, `Finance/Currency Row`, `Finance/Currency Prefix`.

- [x] **Step 1:** In one `batch`, run `variable.createCollection {name:"03. Finance Tokens", modes:["Light"]}` and 15 `variable.create` calls with the hex values from Global Constraints. Create four sample texts with the currency specs, run `style.create type:text` from each, then delete the samples.
- [x] **Step 2: Verify.** `style.list {type:"text"}` contains all four `Finance/*` names. `variable.list` shows the collection with 15 variables.

### Task 2: Finance icon kit and NeoIconBadge components

**Interfaces:**
- Produces: frame `Finance Kit — Dashboard` at page `(0, 0)`. Components `FinIcon/{makan,jajan,bensin,reward,tabungan,tagihan,scan,sparkle,flame,bell,home,rekap,bolt,plus}` (24×24, stroke `#121212` 2 px, round). Components `NeoIconBadge/{Makan,Jajan,Bensin,Reward,Tabungan,Tagihan}`: 36×36, radius 8, border 1.5, shadow sm, fill = pos colour, holding its FinIcon instance.

- [x] **Step 1:** Build all icons as vector components in one `batch`. Glyphs: makan = bowl + chopsticks, jajan = cup with handle, bensin = fuel pump with hose, reward = gift box with bow, tabungan = 3-coin stack, tagihan = zig-zag receipt with 3 lines, scan = 4 corner brackets + centre line, sparkle = 4-point star + mini plus, flame = teardrop flame, bell / bolt / plus = the DS paths from page 1.
- [x] **Step 2:** Build the six badge components with icon instances centred by auto layout.
- [x] **Step 3: Verify.** `component.list` returns 14 `FinIcon/*` and 6 `NeoIconBadge/*`. The kit screenshot shows no clipped strokes.

### Task 3: Screen shell, header, hero card, quick entry

**Interfaces:**
- Consumes: `FinIcon/flame`, `FinIcon/bell`, `FinIcon/bolt`.
- Produces: frame `Dashboard — Home` (390 wide, vertical, hug height, fill `#FAF7F0`, radius 32, border 2.5, shadow lg) at `(560, 0)`. It holds child `Content` (padding `[12,20,24,20]`, gap 20), where Tasks 4–5 append.

- [x] **Step 1:** Add the status bar row ("09:41", battery) and the header: "Halo, Budi!" 22 Bold, "Kamis, 26 Nov" 12 Regular `#4A4A4A`. On the right: a streak chip (fill `#FF922B`, border 1.5, shadow sm, flame + "7") and a bell button (48×48, white, radius 12, border 2, shadow md).
- [x] **Step 2:** Add the hero `NeoSafeToSpendCard`: fill `#FFD426`, border 2.5, radius 16, shadow lg, padding 20. Contents: an "AMAN HARI INI" pill (white, border 1.5, shadow sm, 11 Bold), the amount as `Rp` prefix style plus `72.500` hero style, "12 hari menuju gajian" 13 Bold, a 2 px divider, and "dari Rp 870.000 sisa pos fleksibel" 12 Regular.
- [x] **Step 3:** Add the quick-entry `NeoInputShell`: height 52, white, border 2, radius 12, shadow md, bolt badge, placeholder `Ketik cepat: "bensin 30k"` 14 Regular `#4A4A4A`.
- [x] **Step 4: Verify.** Screenshot the frame. `get_node` on the bell button shows `width == 48 && height == 48`. The hero `strokeWeight == 2.5` and its effect offset is `[6,6]`.

### Task 4: "Pos Bulan Ini" section with six folder cards

**Interfaces:**
- Consumes: `NeoIconBadge/*`, `Content` from Task 3.

- [x] **Step 1:** Add the section header: "Pos Bulan Ini" 18 Bold, plus a `+ Pos` secondary button (height 40, white, border 2, shadow sm).
- [x] **Step 2:** Add three rows, each a horizontal stack with gap 12 holding two cards. Each card is a vertical stack: a tab (radius `[8,8,0,0]`, pos colour, border 2 without bottom, label 11 Bold) on top of a body (white, radius 12, border 2, shadow md, padding 14, gap 10). Body order: badge + name (14 Bold), amount (prefix + card style, crimson `#FF4D6D` and "−" when overbudget), a 10 px progress track (`#F1EDE4`, border 2, pill, clip) with the fill rectangle at the width from Screen Data, then "dari Rp <limit>" 11 Regular `#4A4A4A`. Use the values in Screen Data verbatim.
- [x] **Step 3: Verify.** In the screenshot, all six cards line up with no overflow. `get_node` checks: the Tabungan amount row width is ≤ 137; the Self-Reward name text height is ≤ 22; the Self-Reward amount starts with "−" and its tab text is `JEBOL`.

### Task 5: Recent transactions, bottom nav, Scan FAB

**Interfaces:**
- Consumes: `NeoIconBadge/Jajan|Bensin|Makan`, `FinIcon/sparkle|home|rekap|scan|reward`.

- [x] **Step 1:** Add the "Transaksi Terakhir" card (white, border 2, radius 12, shadow md) with three rows split by 1.5 px dividers. Kopi Kenangan · Jajan · 14:20, `−Rp 28.000`, with a "Tebakan AI" pill (fill `#E9D5FF`, border 1.5, sparkle). Pertamina · Bensin · 08:05, `−Rp 30.000`. Warteg Bahari · Makan · kemarin, `−Rp 22.000`. Amounts use the row style.
- [x] **Step 2:** Add the nav bar as the last child of the screen, outside `Content`: white, top border 2, padding `[10,20,22,20]`, four slots Home (active yellow pill), Rekap, Scan FAB, Reward. The FAB is 56×56, `#FFD426`, border 2.5, radius 16, shadow lg, with the scan icon. Each slot is at least 48 high.
- [x] **Step 3: Verify.** Screenshot the full screen. The FAB is `56×56`, and every nav slot `height >= 48`.

### Task 6: After-transaction state (NeoToast) and save

- [x] **Step 1:** Run `edit.duplicate` on `Dashboard — Home` and rename the copy `Dashboard — Toast Undo`. Inside the copy, add an absolute toast: fill `#121212`, radius 12, border 2, shadow md, text "Rp 28.000 dipotong dari Jajan" 13 Bold white, and an `UNDO` button (`#FFD426`, 11 Bold). Place it 12 px above the nav bar.
- [x] **Step 2: Verify.** The toast's `absoluteBounds.y + height` is less than the nav bar's `absoluteBounds.y`. Screenshot both frames together.
- [x] **Step 3:** Run `file.save {path:"c:\\1CodePerimental\\NeoBut\\NeoBut.figcraft"}`. The next `inspect_document` should report `dirty: false` and that path.
