# The shared design layer

Four files carry Teela's design across both platforms. This is the map of what each one
owns, and — more importantly — what it is not allowed to own.

| File | Owns |
| --- | --- |
| [`../tokens.json`](../tokens.json) | Every hex value and every number. The single source. |
| [`../../tools/gen-tokens.swift`](../../tools/gen-tokens.swift) | The transform from that source into per-platform files. |
| [`meridian-spec.md`](./meridian-spec.md) | What the UI *is*, described without reference to any platform. |
| [`android-idiom.md`](./android-idiom.md) | Every place Android deliberately departs from the spec, and why. |

## The two pipelines

They are separate on purpose. One carries values, the other carries layout.

### Values

```
Figma  ·  Todo App · Tokens                bs8VDheZYq4h59bbp9QlRz
         Light Mint 51:0 / Dark Mint 6:0
                     │
                     │   transcribed by hand; disagreements adjudicated
                     │   and recorded as a `conflict` block
                     ▼
          shared/tokens.json               ← hex and numbers live here, and nowhere else
                     │
                     │   swift tools/gen-tokens.swift --write
                     ▼
        ┌────────────┴────────────┐
        ▼                         ▼
  Colors.xcassets            Tokens.kt
  15 × .colorset             (not built yet — TODO at the foot of the generator)
        │                         │
        ▼                         ▼
  Color+System.swift         custom M3 ColorScheme
  hand-written               hand-written
```

### Layout

```
Figma  ·  page 90:2  "Teela · v3 — Meridian"
                     │
                     ▼
            meridian-spec.md               ← platform-neutral. what to build.
                     │
        ┌────────────┴──────────────┐
        ▼                           ▼
     SwiftUI                 android-idiom.md
   reads the spec              the diff, then Compose
     directly
```

`android-idiom.md` is a **diff layered on the spec**, not a parallel document. Reading it
alone tells you nothing; reading the spec alone gives you an iOS-flavoured Android app.

## The governing rule

From `tokens.json`'s own `meta` block:

> **Generated values, hand-written accessors.**

The generator owns hex and numbers. It does not own names, grouping, or reasoning — the
contrast notes in `Color+System.swift`, the explanation of why `pill` is a shape rather
than a number, the record of which token can scrim. Those are the parts worth having, and
a generator would delete them on its next run. The generator's own header says so.

The parallel rule for the docs, from `android-idiom.md`:

> **Translate, don't port.** A divergence is only legitimate if it is written down here
> with a reason — otherwise it is drift, and drift gets fixed.

With the corollary that keeps it honest: *"if a row's reason is only 'SwiftUI does it that
way', it is not a reason."*

## Where does my change go?

| I want to | Edit | Then |
| --- | --- | --- |
| Change a colour value | `tokens.json` | run the generator with `--write`, commit source and output together |
| Add a colour | `tokens.json` → generator → `Color+System.swift` accessor | three edits, in that order |
| Rename a token, add a contrast note | `Color+System.swift` by hand | nothing regenerates |
| Change a screen's layout | Figma first, then `meridian-spec.md` | the spec follows the file, never leads it |
| Make Android differ | `android-idiom.md` — add the row **before** the code | the row is the artefact; the code is downstream |
| Change the shape of a generated file | `tools/gen-tokens.swift` | |
| Record a Figma-vs-code disagreement | a `conflict` block in `tokens.json` | naming a winner and why |

## The files in detail

### `tokens.json`

Values plus the metadata needed to place them. Each colour carries its Figma path, its
iOS `.colorset` name, its Android `val` name, and both mode values — so one entry maps a
token across three systems and nothing has to be inferred from a naming convention.

Three kinds of annotation earn their place:

- **`contrast`** — measured ratios where a token fails WCAG. `textMuted` is ~3.8:1 light
  and `textFaint` ~2.1:1; both are below the 4.5:1 AA floor and are restricted to icons,
  large text, and decoration. The number is recorded so nobody re-derives it.
- **`conflict`** — Figma and shipped code disagreed; this records which won and why. A
  conflict block is a **decision record, not necessarily an outstanding diff** — see
  Current state below.
- **`note`** — ownership oddities. `mint900` is mode-invariant on purpose (the only token
  that can scrim). `mintTint` exists only in code and is flagged as half-owned.

`radius` records a genuine name collision: Figma's `radius/md` is 16, which Swift calls
`Radius.lg`. Swift's `Radius.md` is 12 and no Meridian screen uses it. `pill` carries
`"Do not emit as a number"` — 999 is a lie that works until a view is short, so both
platforms use a shape (`.capsule`, `RoundedCornerShape(50)`).

`layout.minTapTarget` is the only token declared per-platform — 44 iOS, 48 Android. It is
the token that justifies the generator having a platform-override mechanism at all.

### `gen-tokens.swift`

A standalone script, no build phase, no CI step:

```sh
swift tools/gen-tokens.swift            # report only, writes nothing
swift tools/gen-tokens.swift --write    # apply
```

Run from the repo root; it resolves paths relative to the working directory and exits with
a clear error if it can't find `shared/tokens.json` or the asset catalog.

Deliberate choices worth knowing:

- **Manual by design.** Regenerating is a decision, not a side effect, and the output stays
  reviewable in a diff.
- **Byte-matches Xcode's formatting.** Regenerating an unchanged token produces an empty
  diff rather than a whitespace one — which is what makes reviewing the output viable.
- **Reports orphans.** Colorsets present in the catalog but absent from `tokens.json` are
  flagged, not deleted. An orphan is how the two sides drifted apart last time.
- **Dry-run first.** The default run tells you exactly what would change.

It does not touch `Color+System.swift`. Adding a colour therefore takes a hand-written
accessor as a third step — that friction is intentional.

### `meridian-spec.md`

The screen spec, in Figma px on a 390×844 frame: read as pt on iOS, dp on Android.

It leads with the idea — *a day is a finite thing you spend, and the screen shows it
filling from the top* — and then holds everything to it. Time spent recedes onto
`bg/field`; time ahead sits raised on `bg/raised`; one 1.5px `mint/300` rule marks now and
cuts through the Daily card so that card is half-spent and half-open.

Three sections of it are load-bearing beyond the measurements:

- **Prohibitions** — things tried and cut (progress rings, streak counters, big-number
  heroes). Listed so they don't come back as "obvious" additions.
- **Invariants** — the now-rule is the only non-hairline line; dividers always inset past
  the checkbox column; every group header carries a `+`; mono numbers right-align into one
  ledger column. Breaking one of these is what makes a screen stop looking like Teela.
- **§8 Not yet designed** — Browse, the Missed state, priority, error and loading states.
  *Do not invent these — ask for a Figma frame.*

The 51px checkbox column is called out as load-bearing: it is the divider inset, the text
origin, and the empty-state inset simultaneously. Move it and the ledger stops lining up.

### `android-idiom.md`

The running list of legitimate divergences, in three parts: **Locked**, **Open**, and
**Rejected**.

Locked entries cluster around four things — Material's 48dp tap floor against the HIG's
44pt, ripple instead of opacity press states, undo-snackbar instead of a destructive
confirm dialog, and edge-to-edge insets instead of safe areas. Plus the one that protects
the design: **dynamic colour off**. Material You would repaint the accent from the
wallpaper, and Meridian is one mint rule against two greys.

`Rejected` is kept so ideas don't get re-proposed — a FAB for Add task, pull-to-refresh, a
navigation drawer for three destinations.

## Current state

A dry run today reports 15 colours and two pending writes:

```
mint300.colorset  → #428475 / #c4f2ec
mint500.colorset  → #89d7b7 / #98e8de
```

The shipped catalog still holds the pre-fix values (`#0d7a6e`, `#0a6157`) — dark teals
that make `onAccent` fail AA at 3.2:1. `tokens.json` has adjudicated this in Figma's
favour; the generator has simply never been run with `--write`.

Three conflicts are recorded, and they are not all in the same state:

- **`mint500`, `mint300`** — decided, *not yet applied.* The two writes above.
- **`accentCoral`** — decided in favour of the shipped `#b83227` and already applied; the
  values match. The outstanding action is on the Figma side, pushing `#b83227` back into
  the collection to replace a `#ff8080` that fails at 2.2:1.

Also open:

- **`Tokens.kt` does not exist.** The Compose output is a TODO at the foot of the
  generator, deferred until `android/` has a module to write into. `android/` is currently
  one `.gitkeep`.
- **`mintTint` is half-owned** — code-only, absent from the Figma collection. Its own note
  says to either add it to Figma or fold it into `surfaceTint`, but not to leave it as is.
