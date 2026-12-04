# Infaq — Design spec (phone, as shipped on infaaq.ly)

Source of truth: the production bundle `index-C5maNNz6.js` / `index-BcIsqbhH.css` captured on 2026-12-04
(`tools/discovery/bundle/`, beautified as `app.js` / `app.css`). Values below are copied from the CSS, not
estimated from screenshots. Reference frame: iPhone 15 Pro, 393×852 pt, RTL, Arabic (`lang="ar" dir="rtl"`).

## 1. Colour tokens

The brief's token table (§3.1) matches the CSS exactly. Full set, including tokens the brief did not list:

| Token | Light | Dark | Use |
|---|---|---|---|
| `bg` | `#F6EFE3` | `#161715` | app background |
| `paper` | `#FFFFFF` | `#1F211E` | cards, tab bar, rows |
| `paper-2` | `#F8F3EA` | `#232622` | quiet boxes («قبل»), my-grain row, disabled method card |
| `raised` | `#FFFFFF` | `#282B27` | sheets / dialogs |
| `panel` | `#EAE3D4` | `#2E312C` | inline notices, segmented track, skeleton, due-pill |
| `field` | `#FFFFFF` | `#1A1C19` | text-field fill |
| `ink` | `#211D16` | `#EEE7DA` | primary text |
| `muted` | `#5A5346` | `#BDB8AB` | secondary text |
| `faint` | `#6B6354` | `#96927F` | captions, inactive tab |
| `rule` | `#E8DFCD` | `#363A35` | card borders, dividers |
| `edge` | `#958668` | `#7A7666` | field borders, outlines |
| `seal-ring` | `#D9CDB3` | `#3E423C` | ring inside the Seal |
| `emph` | `#22432F` | `#EEE7DA` | headings |
| `accent` | `#22432F` | `#8DB59B` | links, active tab, focus |
| `solid` | `#22432F` | `#8DB59B` | primary button, solid chip |
| `solid-press` | `#16281D` | `#8DB59B` | primary pressed |
| `on-solid` | `#F6EFE3` | `#161715` | text on solid |
| `chip` | `#E7EFE9` | `#2A2D29` | tint chip, icon tile, active-tab pill |
| `chip-ink` | `#3D5C4A` | `#BDB8AB` | text on chip |
| `mist` | `#9DB5A5` | `#96927F` | cycle bar (desktop) |
| `gold` | `#C08A2D` | `#C08A2D` | «give» button, filled grains, gold chip |
| `gold-press` | `#A87724` | `#A87724` | give pressed |
| `gold-text` | `#8A5F17` | `#D7A24A` | (legacy `text-accent` alias — not used by phone screens) |
| `on-gold` | `#211D16` | `#211D16` | text on gold |
| `clay` | `#B4543B` | `#E08467` | emergency borders, error border |
| `clay-ink` | `#A4472F` | `#E08467` | error text, «فكّ رقبة» |
| `clay-wash` | `#F8E9E2` | `#2B221E` | error notice fill |
| `grain-empty` | `#958668` | `#7A7666` | empty grain outline |
| `stem` | `#22432F` | `#8DB59B` | Sunbula stem |
| `seal` | `#F3ECDF` | `#262925` | Seal disc |
| `ayah-bg` | `#F1EADC` | `#262925` | Ayah frame |
| `spine` | `#22432F` | `#1C2A21` | ledger summary card (phone), desktop sidebar |
| `spine-ink` | `#F6EFE3` | `#EEE7DA` | text on spine |
| `spine-muted` | `#C9D6CB` | `#A9B8AD` | captions on spine |
| `spine-active` | `#F6EFE3` @12% | `#EEE7DA` @8% | — |
| `spine-rule` | `#F6EFE3` @16% | `#EEE7DA` @10% | — |
| `scrim` | `#211D16` @45% | `#0C0D0B` @62% | sheet/dialog scrim |
| `disabled-bg` | `#E0D2B8` | `#262925` | disabled button |
| `disabled-ink` | `#7A6E58` | `#8A8677` | — |
| `disabled-rule` | `#C9BDA3` | `#363A35` | — |
| `logo-body` | `#22432F` | `#F6EFE3` | logo grains/stem |
| `hold-fill` | `#22432F` @16% | `#8DB59B` @22% | hold-to-sign progress |

**Shadows:** `shadow` light `0 1px 2px #211D160F`; dark `0 1px 2px #08090873, inset 0 1px 0 #EEE7DA08`.
`lift-lg` light `0 30px 80px #211D1647`, dark `0 30px 80px #08090899` (dialogs).

**`.surface-green`** (splash, completion ceremony): background `#22432F` (completion `#1C2A21`), and overrides
ink `#F6EFE3`, muted `#D3DDD5`, faint `#B5C4B9`, emph/accent/solid/stem/logo-body `#F6EFE3`, on-solid `#1C2A21`,
grain-empty `#F6EFE3`@35%, seal @7%, seal-ring @18%, ayah-bg @6%, edge @50%, rule @14%. Same in both themes.

**High contrast** (`prefers-contrast: more` → iOS "Increase Contrast"): faint = muted, rule = edge, grain-empty = edge.

**Theme:** `localStorage["infaq:theme"]` = `light|dark`; absent = follow system. Status-bar / theme-color:
light `#F6EFE3`, dark `#161715`. The phone toggle lives in «دائرتي» (switch «المظهر الداكن»).

## 2. Radii, spacing, sizes

| Radius | pt | | Spacing | pt |
|---|---|---|---|---|
| chip | 999 (capsule) | | s-1…s-8 | 4 8 12 16 20 24 28 32 |
| field | 12 | | s-10/12/14/16 | 40 48 56 64 |
| button | 12 | | phone page padding | 20 |
| row | 14 | | tap minimum | 44 |
| card | 16 | | button height | 52 (md 48, xl/give 56) |
| hero | 20 | | field height | 52 |
| dialog | 22 | | tab bar item | min 56 tall |
| sheet (top corners) | 26 | | segmented control item | 44 |

## 3. Type

Families (CSS vars):
- `--fd` display — **Thmanyah Serif Display** (Medium file serves weights 300–650, Bold 651–900); fallback Markazi Text.
- `--fu` UI/body — **Thmanyah Sans** (Regular 300–450, Medium 451–650, Bold 651–900); fallback Noto Sans Arabic.
- `--fn` figures — **Noto Sans Arabic** (variable 400–600), always `tabular-nums`, Western digits.
- `--fq` Qur'an — **Amiri** 400/700, only inside the Ayah frame and «الميثاق» headings.
- `--fw` wordmark — **Alexandria**; only the 700 file ships (the «INFAQ» line asks for 500 and gets 700/synthesised).

Scale tokens (size / line-height): caption 13/1.7 · small 14/1.8 · label 15/1.6 · body 16/1.9 · figure 17/1.5 ·
section 17/1.5 · card-title 21/1.5 · figure-lg 26/1.3 · case-title 22/1.55 · h1 30/1.35 · ceremony 52/1.3 ·
amount-l 46/1.1 · amount-xl 64/1.1. Screens often use literal sizes (e.g. `text-[28px] leading-[1.45]`); the
exact per-element values are in `docs/SCREENS.md`.

Weights used: display `font-medium` (500) and `font-semibold` (600) → Thmanyah Serif Display Medium file;
`font-bold` (700) → Bold file. Body 400/500/600 → Regular / Medium / Medium; 700 → Bold.

## 4. Motion

| Name | Keyframes | Duration / curve |
|---|---|---|
| press | scale **0.97** (buttons); 0.98 hold button; 0.96 tab; 0.99 tappable cards | 120 ms |
| page-in | opacity 0, y +6 → none | 320 ms `cubic-bezier(.16,1,.3,1)` |
| page-next / prev (onboarding) | x −24 / +24, opacity 0 → none | 240 ms `cubic-bezier(.2,.8,.2,1)` |
| sheet-up | y 100% → 0 | 300 ms ease-out; dismiss 220 ms `cubic-bezier(.32,.72,0,1)` |
| modal-in | opacity 0, y +18, scale .985 → none | 280 ms ease-out |
| rise-in | opacity 0, y +16 → none | 400 ms `cubic-bezier(.2,.8,.2,1)` |
| fade-in | opacity 0 → 1 | 200 ms |
| grain-fill | opacity 0, scale .5 → none | 450 ms; stagger 150 + i·120 ms |
| ear-outline-out | outline opacity 1 → 0 | 200 ms |
| glow-pulse | scale .6 → 2.2, opacity 0 → .55 → 0 | (celebration) |
| count-tick | scale 1.08 → 1 | count-up 700 ms easeOutCubic |
| button-pulse (loading dots) | opacity .35 → 1 | 1.2 s infinite, delays 0/160/320 ms |
| splash-dot | opacity .25 → .9 | 1.2 s infinite, delays 1000/1180/1360 ms |
| hover / quick | — | 180 / 220 ms |

All of these are disabled under `prefers-reduced-motion: reduce` (→ iOS Reduce Motion). Haptic: the web calls
`navigator.vibrate(12)` when the charter is signed → iOS `UIImpactFeedbackGenerator(.light)`.

## 5. Brand marks (geometry in `tools/discovery/assets/svg/`)

- **Logo symbol** — viewBox `140 36 232 428`; stem rect x246 y140 w20 h316 rx10; grain path
  `M0 -58 C30 -38 30 38 0 58 C-30 38 -30 -38 0 -58 Z` at (198,200,−40°) (314,200,40°) (192,290,−40°) (320,290,40°)
  (192,380,−40°) (320,380,40°) in `logo-body`; tip grain at (256,102) in `gold`.
- **Wordmark** «إنفاق» Alexandria bold + «INFAQ» (LTR, tracking .35em, spine-muted) in the big lockup.
- **Sunbula** (progress ear) — viewBox `0 0 200 210`, NOT the logo geometry: stem x97 y45 w6 h142 rx3; grain
  `M0 -23 C12 -15 12 15 0 23 C-12 15 -12 -15 0 -23 Z` ×7 at (125,148,40)(75,148,−40)(125,113,40)(75,113,−40)
  (123,78,40)(77,78,−40)(100,40,0), filled bottom-right first. Fractional fill = gold clipped from the bottom.
- **Seal** — circle `seal`, inner ring inset 4.5% 1px `seal-ring`, Sunbula at 66% width.
- **Mini row** — 120×22, 7 ellipses rx5.5 ry9 at cx = 112 − 16i (first grain on the right).

## 6. Icons

All UI icons are inline 24-viewBox strokes (width 1.8, round caps/joins) — no icon font, no SF Symbols.
Exported to `tools/discovery/assets/svg/icons/`. Set: plus, close, check, lock, copy, phone, calendar, refresh,
chevron, bell, share/network, briefcase, stethoscope, eye, eye-off, wifi-off, clock, broken-link, key/pen,
house, cases, receipt (ledger), shield (committee), person (me), bookmark-check (guarantees), moon, sun,
user-plus, bank, banknote, box, report.

## 7. Fonts — licences

| Family | Files | Licence |
|---|---|---|
| Markazi Text, Noto Sans Arabic, Amiri, Alexandria | woff2 in `tools/discovery/assets/fonts/` | SIL OFL 1.1 — may be bundled in the iOS app |
| Thmanyah Sans, Thmanyah Serif Display | woff2 in `tools/discovery/assets/fonts/` | **Commercial / "licensed"** per the site's own `fonts.css` comment. Not OFL. See open question Q1. |

iOS note: woff2 is not loadable by `UIFont`; the app needs TTF/OTF of each family.
