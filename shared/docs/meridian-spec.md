# Meridian — screen spec

The platform-neutral description of Teela's UI. **Write Kotlin from this, not from the
Swift.** Porting Swift produces a SwiftUI app wearing a Compose costume; the divergences
you are expected to make are listed in [`android-idiom.md`](./android-idiom.md).

Source of truth: Figma file `bs8VDheZYq4h59bbp9QlRz`, page `90:2` — "Teela · v3 — Meridian".
Colours and radii bind to the Figma collection **`Todo App · Tokens`**
(modes `Light Mint` = `51:0`, `Dark Mint` = `6:0`), mirrored in
[`../tokens.json`](../tokens.json).

Numbers below are Figma px on a 390×844 frame. On iOS read them as pt. On Android read
them as dp, then apply the idiom doc's overrides — the two are not the same number
everywhere, and that is deliberate.

---

## 1. The idea

**A day is a finite thing you spend, and the screen shows it filling from the top.**

- Time already spent **recedes** onto `bg/field`.
- Time still ahead sits **raised** on `bg/raised`.
- A single **1.5px `mint/300` rule** labelled `NOW 2:40 PM` marks the present. It cuts
  *through* the Daily card, so that card is half-spent and half-open.

Every screen restates that one fact in its own register:

| Screen | How it says it |
|---|---|
| Today | header — `1h 25m planned / 7h 20m left today` |
| Add task | readout under the chips — `45m / leaves 6h 35m today` |
| Edit task | same readout, under the attribute rows |
| Calendar | load bar per day cell; header — `27 tasks scheduled / 2 days full` |
| Sign in | the app mark **is** the mechanism — `bg/field` block, `mint/300` rule, open `bg/raised` |

### Prohibitions

These were tried and cut. Do not reintroduce them on Android.

- No progress bar, no percentage, no ring.
- No streak counter.
- No big-number hero.
- No numbered step markers.
- No full-width dashed "Add a task" row **inside a populated group** — three of them push a
  group off-screen. The dashed row survives **only as a group's empty state**.

### Invariants

- **The now-rule is the only non-hairline line.** Everything else is `border/hairline` at 1px.
- **Dividers inset past the checkbox column** — 51px in task cards, 46px in subtasks,
  16px in attribute rows. They never run full-bleed.
- **Every group header carries a `+`.** No exceptions, including empty groups.
- **Mono numbers right-align into a ledger column** — durations, group totals, clock
  times, counts. They share a right edge down the screen.
- Sheets sit over a scrim of **`mint/900` at 45%**. `mint/900` is the only mode-invariant
  token (near-black in both modes), which is why it is the only thing that can scrim.

---

## 2. Canon geometry

| | |
|---|---|
| Frame | 390 × 844 |
| Side gutter | 20 |
| Content width | 350 |
| Status bar | 54 tall |
| Tab bar | 88 tall, sits at y=756 |
| Home indicator | 134 × 5, centred, y=831 |
| Scroll content | y=54, height 702 |

**Checkbox column.** Checkbox is 22×22 at x=16 inside a 350-wide row. Text starts at
x=51. That 51 is the divider inset and the empty-state inset. It is load-bearing —
change it and the ledger stops lining up.

### Radius

Figma exposes only two radius variables. Note the **name collision** with the Swift side:

| Figma | value | Swift `Radius` | used for |
|---|---|---|---|
| `radius/md` | 16 | `Radius.lg` (16) — **not** `Radius.md` (12) | cards, fields, buttons |
| `radius/pill` | 999 | `.capsule` / `RoundedCornerShape(50)` | pills, chips, circular buttons, checkboxes |

`Radius.sm` (8), `Radius.md` (12) and `Radius.xl` (22) exist in Swift but are **not used by
any Meridian screen**. Do not port them to Android until a screen needs one.

---

## 3. Type

Three families, three jobs. All Google Fonts, so they bundle on both platforms.

| Family | Job |
|---|---|
| **Bricolage Grotesque** ExtraBold | dates and headlines **only** |
| **Instrument Sans** | task titles, body, labels, buttons |
| **Martian Mono** | every number, plus uppercase eyebrows and group labels |

Measured styles:

| Role | Family / weight | Size | Line | Tracking |
|---|---|---|---|---|
| Date (`3 August`, `August`) | Bricolage Grotesque ExtraBold, `opsz 14` | 34 | 36 | −0.85 |
| Sign-in headline | Bricolage Grotesque ExtraBold | ~28 | 33 | — |
| Task title | Instrument Sans Medium | 15 | 19 | −0.15 |
| Task meta | Instrument Sans Regular | 11.5 | 14 | — |
| Body / attribute label | Instrument Sans Regular | ~15 | 17 | — |
| Duration (row, right) | Martian Mono Medium | 10 | — | −0.20 |
| Eyebrow (`MONDAY`, `EMAIL`, `SUBTASKS · 1/3`) | Martian Mono Medium | 10 | — | **+1.40** |
| Group pill (`DAILY · 4`) | Martian Mono Medium | 10 | — | +1.40 |
| Capacity readout | Martian Mono Regular | 10 | — | +0.10 |
| Now label (`NOW 2:40 PM`) | Martian Mono Medium | 10 | — | +1.40 |

**The `/` in every readout is `text/faint`,** flanked by 7px gaps — the two halves are
`text/secondary` and `text/muted` respectively. It is a separator, not punctuation.

---

## 4. Sections

Three, fixed order: **Daily, Anytime, Weekly.**

They split by whether they are time-bound, and that split is what keeps the mechanism
coherent:

- **Daily** is the *only* group the NOW rule and the spent/ahead shading apply to.
- **Anytime** and **Weekly** have no slots, so nothing in them can be "spent". They stay
  fully raised, always.

Do not generalise this into "sections have an optional now-rule". Two of the three can
never have one.

---

## 5. Task row

Component set `Task row` (`94:16`), three states.

```
┌─ 350 ──────────────────────────────────────────────┐
│ 16   22        13   Title (15/19)          Duration │  py 11
│    ( )              Meta  (11.5/14)          (10)   │  → 58 tall
└─────────────────────────────────────────────────────┘
   x=16          x=51                        right-aligned
```

- Padding `16` horizontal, `11` vertical. Gap `13` between checkbox and copy. Copy column
  is a 2-line stack with `3` gap. Height **58**.
- Checkbox 22×22, pill radius, **1.5px** `border/hairline` stroke.
- Duration is `text/muted`, Martian Mono Medium 10, hugging the right edge.

| State | Meaning | Treatment |
|---|---|---|
| `Open` | ahead of now | title `text/primary`, empty check |
| `Done` | completed | check filled `mint/500` with a `mint/900` tick, title struck through and demoted |
| `Missed` | past its slot and still unchecked | the only state that reads as a problem — see Figma `94:10` before implementing |

---

## 6. Screens

### 6.1 Today (`106:66` light / `106:67` dark)

**Header** — gutter 20, width 350, height 102.

- Top row 36 tall: `MONDAY` eyebrow left; right cluster of two 36×36 pill buttons, gap 8 —
  **More** (`bg/raised` + hairline border, 15×3 dots) and **Add task** (filled `mint/500`,
  15×15 plus glyph).
- Gap 11.
- Date block, gap 7 between the two lines: `3 August` at 34/36, then the capacity readout
  `1h 25m planned / 7h 20m left today`.

**Groups** — each is a header row (22 tall) plus a card, gap 8 between them; 14 between groups.

Group header:
- Left: pill, `radius/pill`, `surface/tint` fill, label `DAILY · 4` — **name · count**.
- Right: group total in mono (`2h 20m`), then a 22×22 `+` button. The total is omitted
  when the group is empty; the `+` never is.

Group card: `bg/raised`, `radius/md` (16), rows of 58 separated by 1px dividers inset to
x=51.

**The DAILY card is the only one that splits.** Its internal structure:

```
Card
├── Spent          ← bg/field, contains rows whose slot is behind now
│   ├── row 58
│   ├── divider
│   └── row 58
├── Now            ← 28 tall
│   ├── "NOW 2:40 PM"   x=16, mono 10, +1.4 tracking, mint/300
│   └── rule           x=98 → 350, 1.5px, mint/300, pill caps
├── row 58          ← ahead of now, on bg/raised
├── divider
└── row 58
```

The `Spent` block is a distinct sub-surface on `bg/field`. The rule's label sits left, the
line runs from x=98 to the card's right edge.

**Empty group** (Weekly in the reference): card is 46 tall, one row — a dashed ring in the
checkbox column at x=16 (22×22) and `Add a weekly task` at x=51. Blank is task-shaped.

**Tab bar** — 3 items, 114 wide each, starting x=24: Today, Calendar, Browse. Icon 22×22,
label 12 tall, 5 gap.

### 6.2 Add task (`110:83` / `115:202`)

A **compose sheet** — 225 tall, docked at y=328, directly above the keyboard. Not a full
sheet. It exists to capture one line of text fast.

- Scrim `mint/900` 45% over the full frame.
- Grabber 36×4, centred, y=10.
- Title field at y=30 — Instrument Sans, live caret. Placeholder line `Add a note` below.
- **Chip row** at y=92, 26 tall: `DAILY ▾` · `4:00 PM` · `45m` · `Deep work`. Mono 10 for
  the first three, Instrument Sans for the tag. Pill radius, `surface/tint`.
- **Capacity readout** at y=131: `45m / leaves 6h 35m today`.
- Action row at y=158: three 19×19 option glyphs left; a 38×38 filled `mint/500` submit
  button right.

### 6.3 Edit task (`112:115` / `115:429`)

A **full task sheet** — 694 tall, docked at y=150. Everything about one task.

Order, top to bottom:

1. Grabber, then a 34-tall header row: close (34×34) left, more (34×34) right.
2. Title row at y=80 — 26×26 checkbox, then the title at 15/27.
3. Note paragraph, 40 tall, `text/secondary`.
4. **Attributes** block at y=179, `bg/raised`, `radius/md`, 185 tall — four 45–47px rows
   separated by dividers inset to **x=16** (not 51; there is no checkbox column here):
   | Row | Value shown as |
   |---|---|
   | Section | a `DAILY` pill + chevron |
   | When | `Today, 4:00 PM`, mono, + chevron |
   | Duration | `45m`, mono, + chevron |
   | Tag | `Deep work`, Instrument Sans, + chevron |
5. Capacity readout at y=376 — `45m / leaves 6h 35m today`.
6. **Subtasks** — eyebrow `SUBTASKS · 1/3` left, `ADD` right. Rows 40 tall, 18×18 checks
   at x=16, text at x=46, dividers inset to 46.
7. **Delete task** — its own 47-tall row, `destructive`, icon + label at x=16/x=44.
8. **Comment** — a separate 48-tall field below the body, `Add a comment` + send glyph.

### 6.4 Calendar (`108:66` / `115:619`)

- Header mirrors Today's: `AUGUST` eyebrow, then a `TODAY` pill button (62×29) and More
  (36×36) on the right.
- `August` at 34/36.
- Load readout: `27 tasks scheduled / 2 days full`.
- **Weekday strip** at y=126, 11 tall — M T W T F S S, seven 50-wide cells, centred.
  Week starts **Monday**.
- **Grid** at y=151 — six week rows of 41.5, gap 4. Each day cell is 50 × 41.5:
  - a 26×26 number container at x=12, y=4 (pill; today's date is filled),
  - a **load bar** beneath at y=35, 2.5 tall, centred on x=25, width scaling with the day's
    load — 4 for near-empty, 10 for a busy day, up to the full cell width.
  - Days at capacity render the bar in `accent/coral`.
- Leading and trailing days from adjacent months are shown, demoted.

### 6.5 Sign in (`107:66` / `115:147`)

Single column, gutter 24, content width 342.

1. **Mark** 52×52 at the top — a rounded square: `bg/field` top block, a `mint/300` rule,
   open `bg/raised` below. The logo is the mechanism.
2. Headline `See what's left of your day.` — Bricolage ExtraBold, 2 lines, 66 tall.
3. Sub `Sign in to keep every day in sync across your devices.`
4. **EMAIL** field — mono eyebrow 11 tall, then a 48-tall input, text inset 15.
5. **PASSWORD** field — same, plus a caret and an 18×18 reveal glyph at x=309.
6. `Forgot password?` right-aligned.
7. **Sign in** button — 342 × 52, filled `mint/500`, label + 14×14 arrow.

---

## 7. Content rules

- Durations: `45m`, `2h 20m`, `1h 25m`. No leading zeros, no `0h`.
- Group labels are uppercase with the count appended: `DAILY · 4`. Middot, spaced.
- Clock times are 12-hour with a space: `4:00 PM`.
- Capacity phrasing is fixed: `{planned} planned / {remaining} left today` on Today, and
  `{duration} / leaves {remaining} today` on the sheets. Do not reword per platform.

---

## 8. Not yet designed

Do not invent these — ask for a Figma frame.

- `Browse` tab. It exists in the tab bar and nowhere else.
- Task `Missed` state beyond the component swatch.
- Priority. `TeelaCore.Priority` has four cases; **no Meridian screen shows priority.**
  It is out of M1.
- Tag management, section reordering, week/day calendar views, search, settings, onboarding
  beyond sign-in.
- Any empty state other than a group's.
- Error, loading and offline states.
