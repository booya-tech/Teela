# Android idiom

Running list of places where Teela on Android **deliberately differs** from Teela on iOS.

The rule is **translate, don't port.** Both apps say the same thing; they are allowed to
say it in their own accent. A divergence is only legitimate if it is written down here
with a reason — otherwise it is drift, and drift gets fixed.

Read [`meridian-spec.md`](./meridian-spec.md) first. It is platform-neutral. This file is
the diff.

## How to use this

- Before writing a screen, scan this file for entries touching it.
- When you hit something that feels wrong in Compose, **add a row before changing it.**
  The row is the artefact; the code is downstream.
- If a row's reason is only "SwiftUI does it that way", it is not a reason. Delete the row
  and match the spec.

---

## Locked divergences

### Metrics

| Thing | iOS | Android | Why |
|---|---|---|---|
| Minimum tap target | 44 pt | **48 dp** | HIG vs. Material accessibility floor. This is why `layout.minTapTarget` is declared per-platform in `tokens.json` rather than as one number. |
| Spec's 36×36 header buttons | 36 pt as drawn | 36 dp visual, **48 dp touch** | Keep the drawn size; expand the hit rect. Do not scale the glyph up to fill 48. |
| Spec's 22×22 group `+` | 22 pt as drawn | 22 dp visual, **48 dp touch** | Same. This one is the smallest target in the app — do not skip it. |
| Task-row checkbox | 22 pt, row is 58 tall | 22 dp visual; the **whole 58 dp row** is not the toggle — only the checkbox column is | Tapping a row opens it. Tapping the check completes it. Two targets, one row. |
| Unit | pt | dp | 1:1 numerically. Never write `sp` for a dimension or `dp` for type. |
| Type sizes | pt | **sp** | Android users scale text and expect it to work. Every size in the spec's type table is `sp`. |
| Scaling ceiling | `.dynamicTypeSize(...accessibility1)` at the root | clamp `fontScale` to **1.65** in the theme's `Density` | Same ceiling, different lever — see **Type › Scaling** in [`meridian-spec.md`](./meridian-spec.md). The limit is the task row's geometry, which both platforms share, so this is *not* a divergence in behaviour. Only the mechanism differs. Do not let Android scale past it "because Material allows it" — the ledger breaks identically. |

### Motion and feedback

| Thing | iOS | Android | Why |
|---|---|---|---|
| Touch feedback | opacity / scale press states | **ripple**, bounded to the shape | The single loudest "this is a port" tell. Every tappable gets `indication`; pills and chips clip the ripple to `radius/pill`. |
| Destructive confirm | confirmation dialog before delete | **delete immediately + snackbar with UNDO** | Material's undo model. It is also faster, and the data layer already supports it — soft delete via `deletedAt` means undo is a field flip, not a resurrection. |
| Haptics | rich, used liberally | sparing — completion only | Android haptic hardware varies enormously. One good buzz on task-complete; nothing on scroll, selection, or navigation. |
| Back | edge swipe pops the stack | **predictive back**, with the seek animation wired | Non-negotiable on 14+. Sheets must animate their dismissal under the user's finger. |

### Structure

| Thing | iOS | Android | Why |
|---|---|---|---|
| Tab bar | `TabView`, 3 items, 88 tall | **`NavigationBar`**, 3 items, 80 dp | Material's own metrics. Label always visible — do not adopt the label-on-selection-only variant. |
| Add task | bottom-docked compose sheet over the keyboard | same shape, as a **`ModalBottomSheet`** with `skipPartiallyExpanded` | The compose sheet is a fixed 225-tall dock, not a draggable sheet. Match the behaviour, use the platform component. |
| Edit task | full sheet at y=150 | **`ModalBottomSheet`**, partially expanded initially | It is 694 tall and scrolls. Let it behave like a real sheet. |
| Scrim | `mint/900` at 45% | same token, same alpha | `mint/900` is mode-invariant. Do **not** substitute Material's default scrim. |
| Insets | safe area | **edge-to-edge + `WindowInsets`** | Draw under the status and nav bars; pad content. The header's 54-tall status region in the spec is the inset, not a fixed number. |
| Status bar / home indicator in the spec | drawn in Figma | **ignore both** | They are Figma chrome. The system draws them. |

### Colour and theming

| Thing | iOS | Android | Why |
|---|---|---|---|
| Dynamic colour | n/a | **off** | Material You would repaint the accent from the wallpaper. Meridian's entire mechanism is one mint rule against two greys. Wallpaper-derived colour destroys it. |
| Colour source | `Colors.xcassets` | generated `Tokens.kt` from `tokens.json` | Same source, two outputs. Never hand-write a hex in Compose. |
| Material 3 roles | n/a | map tokens into a **custom `ColorScheme`**, then use M3 components normally | `primary` ← `mint/500`, `onPrimary` ← `mint/900`, `surface` ← `bg/raised`, `background` ← `bg/base`, `surfaceVariant` ← `bg/field`, `outline` ← `border/hairline`, `error` ← `accent/coral`. Components get themed for free; nothing bypasses the token layer. |
| Elevation | flat surfaces, `bg/raised` carries the lift | **flat — `tonalElevation = 0.dp`, `shadowElevation = 0.dp`** | M3 tints elevated surfaces with `primary`. That would put mint into every card. The lift is a token, not a shadow. |

### Typography

| Thing | iOS | Android | Why |
|---|---|---|---|
| Fonts | bundled from Google Fonts | **bundled**, not `downloadable-fonts` | Three families with specific weights and variable axes. Downloadable fonts fail offline and fall back silently — a silent fallback on Bricolage ExtraBold is very visible. |
| Bricolage `opsz 14` | variation setting | `FontVariation.Settings` | Compose supports variable axes on API 26+. If it proves unreliable, ship the static ExtraBold cut and note it here. |

---

## Open — decide when you get there

- **Swipe actions on task rows.** iOS will have them. Material's pattern is different and
  arguably worse for a 58 dp row with two targets already. Undecided; do not implement on
  either platform until decided for both.
- **Widgets.** Glance vs. WidgetKit. Nothing designed yet.
- **Notifications.** Android channels have no iOS equivalent. Needs its own section once
  reminders exist.
- **Large screens.** Foldables and tablets. iPad is a high priority; the Android answer is
  not automatically the same layout.
- **Now-rule animation.** The rule moves as time passes. Whether it animates or jumps is
  undecided, and it should be the same answer on both platforms.
- **Day-window editor.** Seven per-weekday time windows — see **The day window** and **Not
  yet designed** in [`meridian-spec.md`](./meridian-spec.md). Unspecced on both platforms; no
  frame exists. When it lands, the *picker* is where a real divergence is likely — iOS wants
  a wheel, Material wants its time-picker dialog —
  but the **window model, the clamp and the closed-day strings are shared behaviour and must
  not diverge.** Note it here before changing either.
- **Now-rule at day close.** The spec drops the rule entirely once the window closes. That is
  shared behaviour, not an iOS detail — but Android's version has to survive a configuration
  change mid-transition, which iOS does not. If that forces a difference, record it.

---

## Rejected

Kept so they don't get re-proposed.

| Idea | Why not |
|---|---|
| Material You dynamic colour | See above. Breaks the mechanism. |
| FAB for Add task | The `+` lives in the header and in every group header. A FAB would be a fourth, floating, unlabelled way to do the same thing — and it would cover the last task row. |
| Pull-to-refresh | There is nothing to refresh. The data is local. |
| Navigation drawer | Three destinations. A drawer for three items is a Material cliché, not a pattern. |
