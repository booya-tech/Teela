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
- A single **1.5px `mint/300` rule** labelled `NOW` marks the present. It cuts
  *through* the Daily card, so that card is half-spent and half-open.

Every screen restates that one fact in its own register:

| Screen | How it says it |
|---|---|
| Today | header — `1h 25m ahead / 6h 20m left today` |
| Add task | readout under the chips — `45m / leaves 4h 10m today` |
| Edit task | same readout, under the attribute rows |
| Calendar | load bar per day cell; header — `27 tasks scheduled / 2 days full` |
| Sign in | the app mark **is** the mechanism — `bg/field` block, `mint/300` rule, open `bg/raised` |

### The day window

The day is finite because **the user says where it starts and ends** — not because the clock
does. Each weekday carries its own window. They default to `9:00 AM – 9:00 PM` and are
identical until edited.

Stored as two clock times, never as a start plus a duration. People think *"I work 9 to 6"*,
and the end time is what the readout counts toward — store what you display against.

```
left today = clamp(end − max(now, start), 0 … end − start)
```

The clamp is the whole design, and both ends of it matter:

- **Before the window opens** the number sits at the window's full length. At 7:00 AM against
  a 9–9 window it reads `12h` and stays there until 9:00. It never counts hours the user
  has declared off — and it never drops two hours on its own at 9:00, which is what an
  unclamped count would do.
- **After the window closes** it floors at zero, and the readout is *replaced* rather than
  recalculated (see [Content rules](#7-content-rules)) — because `1h 30m ahead / 0m left today` is a sentence arguing with
  itself.

`left today` is **pure clock. It never subtracts planned work.** The readout's two halves are
demand and supply; make one depend on the other and they collapse into restating each other.

There is no editor for the window yet — see [Not yet designed](#8-not-yet-designed).

### Prohibitions

These were tried and cut. Do not reintroduce them on Android.

- No progress bar, no percentage, no ring.
- No streak counter.
- No big-number hero.
- No numbered step markers.
- No full-width dashed "Add a task" row **inside a populated group** — three of them push a
  group off-screen. The dashed row survives **only as a group's empty state**.

**Numbers cut in the count audit.** The Today frame carried 14 numbers for 6 tasks. These
five went; the reasoning is here so they don't creep back in on either platform.

- **No group totals.** `DAILY · 2h 20m` contradicted the header — it summed every row, while
  the header summed only the rows below the now-rule, and nothing on screen said which was
  which. It also counted time already spent, which the user cannot act on. Anytime and Weekly
  were worse: they have no slots, so a sum of their durations has no referent at all.
- **No timestamp on the now-rule.** The OS draws a clock at the top of every screen. The
  rule's *position* carries the information and `NOW` labels it; `2:40 PM` only repeated the
  status bar, and made the app's one non-hairline line compete with system chrome.
- **No duration on a completed row.** A duration is an estimate you set beforehand. Once the
  row is struck through it is spent time — unactionable, and it kept the ledger column loud
  for rows that are finished.
- **No zero counts.** `WEEKLY · 0` sat directly above a card already reading *Add a weekly
  task*. A number rendering the absence of things says nothing twice.
- **No total counts.** `DAILY · 4` counted rows, one done and one missed. The count is
  **remaining** or it is decoration.

### Invariants

- **The now-rule is the only non-hairline line.** Everything else is `border/hairline` at 1px.
- **Dividers inset past the checkbox column** — 51px in task cards, 46px in subtasks,
  16px in attribute rows. They never run full-bleed.
- **Every group header carries a `+`.** No exceptions, including empty groups.
- **Mono numbers right-align into a ledger column** — durations, clock times, counts. They
  share a right edge down the screen. (Group totals were in this list and were cut; the
  invariant survives, its membership shrank.)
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
| Group pill (`DAILY · 3`) | Martian Mono Medium | 10 | — | +1.40 |
| Capacity readout | Martian Mono Regular | 10 | — | +0.10 |
| Now label (`NOW`) | Martian Mono Medium | 10 | — | +1.40 |

**The `/` in every readout is `text/faint`,** flanked by 7px gaps — the two halves are
`text/secondary` and `text/muted` respectively. It is a separator, not punctuation.

### Scaling

Type follows the OS text-size setting, **up to a ceiling of one accessibility step**
(iOS `AX1`). Tracking scales with it; the sizes above are the values at the system
default.

**Roles do not scale at the same rate.** Each is pinned to the platform text style
closest to its size, and small styles scale hardest:

| Role | Scale at the ceiling |
|---|---|
| Date | 1.26× |
| Headline | 1.36× |
| Task title, body | 1.55× |
| Task meta | 1.68× |
| Duration, eyebrow, capacity | **1.93×** |

That divergence is the constraint. Mono numbers grow faster than the titles beside
them, so the ledger column widens against a title column that is growing more slowly:

| | Task row | `1h 25m` | Share of the row's text region |
|---|---|---|---|
| Default | 57.3 | 42.0 | 15% |
| Ceiling | 76.9 | 81.1 | **29%** |
| Uncapped max | 125.8 | 130.9 | 46% |

At default the row measures 57.3 against the drawn 58 — the row height *is* the natural
height of this type stack, which is why it has no slack. At the ceiling the duration
column has nearly doubled its share. Past that the title is squeezed to unreadable.

Going past the ceiling needs a **reflow**, not a smaller font: duration below the title
rather than beside it, and calendar day cells restacked. No frame exists for either.
Per [Not yet designed](#8-not-yet-designed), do not invent them — ask for one, then raise the ceiling.

---

## 4. Sections

Three, fixed order: **Daily, Anytime, Weekly.**

They split by whether they are time-bound, and that split is what keeps the mechanism
coherent:

- **Daily** is the *only* group the NOW rule and the spent/ahead shading apply to.
- **Anytime** and **Weekly** have no slots, so nothing in them can be "spent" — and nothing
  in them can be **missed** either (see [Task row](#5-task-row)). They stay fully raised, always.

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
| `Done` | completed | check filled `mint/500` with a `mint/900` tick, title struck through and demoted, **duration hidden** |
| `Missed` | past its slot **or past the day window**, and still unchecked | the only state that reads as a problem — see Figma `94:10` before implementing |

**Only Daily rows can be missed.** The other two sections have no slots, so there is nothing
for a row to be late against. A `Missed` row in Anytime or Weekly is a bug.

The day window is the second trigger: once it closes, every unchecked Daily row is missed
regardless of its slot. A 4:00 PM task and a task with no slot at all both read as missed at
11:00 PM, because the day the user defined is over either way.

---

## 6. Screens

### 6.1 Today (`106:66` light / `106:67` dark)

> **The reference frames predate the count audit.** They still draw group totals, a
> timestamped now-rule, `WEEKLY · 0`, a duration on the done row, and `7h 20m left today`
> against an implied 10:00 PM end. Where this section and the frame disagree, **this section
> wins.** Geometry in the frame is still good; its numbers are not.

**Header** — gutter 20, width 350, height 102.

- Top row 36 tall: `MONDAY` eyebrow left; right cluster of two 36×36 pill buttons, gap 8 —
  **More** (`bg/raised` + hairline border, 15×3 dots) and **Add task** (filled `mint/500`,
  15×15 plus glyph).
- Gap 11.
- Date block, gap 7 between the two lines: `3 August` at 34/36, then the capacity readout
  `1h 25m ahead / 6h 20m left today`.

The readout is the screen's whole thesis in one line. Read it as a comparison, not two facts:

```
1h 25m ahead   /   6h 20m left today
    demand              supply
```

`1h 25m vs 6h 20m` is a comfortable day. `8h 30m vs 2h 15m` is an overcommitted one, visible
before it is felt. **Left is the sum of Daily rows below the now-rule; right is clock against
the day window** (see [The day window](#the-day-window)). They are deliberately measured differently — that is what makes the
pair worth printing.

The readout is **not a tap target** in M1. See [Not yet designed](#8-not-yet-designed).

**Groups** — each is a header row (22 tall) plus a card, gap 8 between them; 14 between groups.

Group header:
- Left: pill, `radius/pill`, `surface/tint` fill, label `DAILY · 3` — **name · remaining**.
  The count is what is still unchecked, not the row count, so it falls as the user works.
  It is **omitted at zero**: an empty group and a finished group both show the bare name.
- Right: a 22×22 `+` button, alone. **No group total.**

The group header's right side is now the `+` and nothing else, so the ledger column does not
run through it. Rows still ledger against the card's right edge as before.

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
│   ├── "NOW"          x=16, mono 10, +1.4 tracking, mint/300
│   └── rule           label's trailing edge + 10 → 350, 1.5px, mint/300, pill caps
├── row 58          ← ahead of now, on bg/raised
├── divider
└── row 58
```

The `Spent` block is a distinct sub-surface on `bg/field`. The rule's label sits left, the
line runs to the card's right edge.

**The rule now starts at roughly x=46, not x=98** — dropping the timestamp shortened the
label. Measure it rather than hardcoding: the gap is **10** from whatever `NOW` renders to
(the frame's original `NOW 2:40 PM` ran x=16→88 with the rule at 98), which keeps it correct
when type scales (see [Type](#3-type)) and when the label is localised.

**When the day window has closed** (see [The day window](#the-day-window)), the `Now` block is **not drawn at all.** Every Daily
row is behind now, so the rule would sit at the foot of the card with nothing beneath it —
and the `Spent` surface, having grown to cover the whole card, already says what the rule
would. The card renders as one continuous `bg/field` block.

**Empty group** (Weekly in the reference): card is 46 tall, one row — a dashed ring in the
checkbox column at x=16 (22×22) and `Add a weekly task` at x=51. Blank is task-shaped. The
pill above it reads `WEEKLY`, with no count.

**Day closed** — the whole screen at 11:00 PM against a 9–9 window:

- Readout becomes `Day's done`, or `Day's done · 3 left` if anything is unchecked (see [Content rules](#7-content-rules)).
- The now-rule is gone; the Daily card is entirely `bg/field`.
- Every unchecked Daily row reads `missed` (see [Task row](#5-task-row)), so the Daily pill's count is unchanged —
  it counts unchecked rows, and missed rows are still unchecked.
- Anytime and Weekly are untouched. They were never bound to the day.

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
- **Capacity readout** at y=131: `45m / leaves 4h 10m today`. Over capacity it becomes
  `45m / 40m over today`, second half `accent/coral` (see
  [Content rules](#7-content-rules)). Same slot, same mono, same size — colour and wording
  carry the state, nothing moves.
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
5. Capacity readout at y=376 — `45m / leaves 4h 10m today`, with the same over-capacity
   variant as the compose sheet.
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

> **⚠ This section asks for a number that does not exist yet.** A day's *load* — the summed
> duration of its tasks — is unambiguous and computable. **Capacity is not:**
> [Not yet designed](#8-not-yet-designed) defers it out of M1 and states the distinction
> plainly — the day window measures *availability*, not capacity.
>
> So of the four figures above, two cannot be built:
>
> | Figure | Needs | Buildable |
> |---|---|---|
> | `27 tasks scheduled` | a count | yes |
> | bar width scaling with load | a sum | yes — but its **maximum** is capacity, so the scale is only half-defined |
> | coral bar for "days at capacity" | capacity | **no** |
> | `{n} days full` | capacity | **no** |
>
> **Do not close the gap with `load >= window.length`.** It looks obvious and it is the exact
> mistake [Not yet designed](#8-not-yet-designed) warns about: nobody performs twelve hours of
> tasks inside a twelve-hour window, so that threshold would essentially never fire, and it
> would invent the capacity number by the back door — inside a screen that has not been
> designed. `TeelaCore` therefore models `load` and stops; `isFull` and the coral state wait
> for capacity to be designed properly.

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

- Durations: `45m`, `2h 20m`, `1h 25m`. No leading zeros, no `0h`, and **no `0m` tail** —
  exactly one hour is `1h`, never `1h 00m`. A full 12-hour window is `12h`.
- Group labels are uppercase with the **remaining** count appended: `DAILY · 3`. Middot,
  spaced. **Omit the count at zero** — `WEEKLY`, never `WEEKLY · 0`.
- Clock times are 12-hour with a space: `4:00 PM`. **That is the reference form, not the only
  form** — the app follows the OS 24-hour setting, so the same moment renders `16:00` for a
  user who has it switched on. This spec and the Figma frames show the 12-hour form
  throughout; a 24-hour build is **not** drift. Clock times appear in chips and attribute
  rows, never in the ledger column, so the narrower form costs no layout.
- Capacity phrasing is fixed: `{ahead} ahead / {remaining} left today` on Today, and
  `{duration} / leaves {remaining} today` on the sheets. Do not reword per platform.
- **The sheets' `leaves` subtracts everything already committed, not just the task in hand:**

  ```
  leaves = remaining − ahead − {this task}
  ```

  Subtracting only the current task leaves the number motionless as the day fills — add
  three tasks in a row and it reports the same figure all three times, which is how the
  readout ends up ignored.
- **When that goes negative the readout changes, and the minus is never drawn:**
  `{duration} / {n} over today`, second half in `accent/coral`. `leaves -40m today` reads as
  a rendering fault; `40m over today` reads as a fact. Today's header stays neutral — the
  signal belongs at the moment of commitment, not on the day at large.
- **Once the day window has closed, Today's readout is replaced, not recalculated:**
  `Day's done` when nothing is unchecked, `Day's done · {n} left` when something is. Never
  print `0m left today` — the two halves would argue with each other. The *sheets* need no
  special case: after close `remaining` is zero, so anything still outstanding puts `leaves`
  negative and the over-capacity form takes over on its own.

---

## 8. Not yet designed

Do not invent these — ask for a Figma frame.

- `Browse` tab. It exists in the tab bar and nowhere else.
- Task `Missed` state beyond the component swatch.
- Priority. `TeelaCore.Priority` has four cases; **no Meridian screen shows priority.**
  It is out of M1.
- **Day-window editor.** Seven per-weekday windows, user-editable (see
  [The day window](#the-day-window)). The model carries all seven from day one — they default
  to identical `9:00 AM – 9:00 PM`, so it costs nothing and nothing is thrown away later. But
  there is **no frame and no way to change the defaults in M1**, which is why the Today
  readout is not a tap target: it must not look like an affordance that opens nothing. When
  the frame lands, tap-to-edit on the readout is the intended entry point — a window a user
  set once and can no longer find is the invisible parameter this whole change was made to
  kill.
- **Capacity, as a number distinct from the window.** The window is *availability* — when the
  day opens and closes. Capacity would be *how much task-time actually fits inside it*, which
  is always less. Today's readout currently compares demand against availability, so a heavy
  day can still look roomy (`6h ahead / 12h left`). Making overcommitment bite needs a second
  number, a second setting and a second thing on screen. Out of M1, and worth the wait.

  **Do not solve this by shrinking the default window.** A work-hours default (9–17) was
  considered and rejected: four of the six reference tasks — prescription, Call Dad, water the
  plants — happen after 17:00, so the app would print `Day's done` and mark them `missed`
  every evening. The window is a **waking day, not a work day.** Too wide only weakens a
  signal; too narrow puts the app into states that are actively wrong.
- Tag management, section reordering, week/day calendar views, search, settings, onboarding
  beyond sign-in.
- Any empty state other than a group's.
- Error, loading and offline states.
