# Vibes — "Pick Your Vibe" Widget

A tiny SwiftUI app + WidgetKit widget: pick your daily vibe in the app, see it
on your Home Screen, and celebrate every 7th pick with an interactive party.

<img src="demo.gif" width="280" alt="Demo: picking vibes, the hero morph, and the widget-arrival animation" />

*(Picks via the app and deep links, the hero-card morph, and the
widget-arrival flood + emoji burst.)*

## Requirements coverage

| Requirement | Status |
|---|---|
| App: one screen, 3–5 vibe options | ✅ 5 vibes (Focus, Chill, Joy, Angry, Confused) in a grid |
| Tap to pick → "Your vibe today: X!" | ✅ Hero card morphs out of the grid (`matchedGeometryEffect`) |
| Widget shows the last selected vibe | ✅ Updates within seconds of a pick |
| Default: "No vibe yet - pick one!" | ✅ |
| Progression: count of picks | ✅ "You've picked N vibes." + a 7-star streak meter (app & widget) |
| Every 7th pick: fun visual animation | ✅ One-hour party: counter-rotating layered spin (color disc ⟲, five-color ring ⟳, vibe emoji ⟳) with a live countdown and an **interactive "Animate!" button that runs inside the widget** |
| App Groups data sync | ✅ Shared `UserDefaults` suite, single store for both targets |
| **Bonus:** widget tap deep-links into the app, shows the selected vibe | ✅ Plus a full arrival animation: the vibe's color floods out of the hero card, drains back, and the card bursts 50 physics-driven emoji particles |
| **Bonus:** interesting animations | ✅ Throughout — details below |

*Note on "this week": the counter is a running total with a 7-pick streak
cycle, which is what drives the celebration. A calendar-week reset would be
the natural next step with more time.*

## Run it

1. Open `Vibes.xcodeproj` in Xcode, select the **Vibes** scheme, run on an
   iPhone simulator (iOS 17+ APIs; built against the current SDK).
2. Long-press the Home Screen → **+** → search "Vibes" → add the widget.
3. Pick vibes in the app and watch the widget follow. The 7th pick starts the
   party — tap **Animate!** on the widget itself for the spin.
4. Tap the widget (outside the button) to deep-link back into the app and see
   the arrival animation.

Deep links from the command line:

```bash
xcrun simctl openurl booted "vibes://vibe/joy"                # external link
xcrun simctl openurl booted "vibes://vibe/joy?source=widget"  # what a widget tap sends
```

Tests (Swift Testing — `DeepLink` parsing, the streak math, and the stateful
store lifecycle, run against injected seams: a scratch `UserDefaults` suite,
a frozen clock, and a reload-counting spy):

```bash
xcodebuild test -scheme Vibes -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## How it works

```
App pick ──▶ VibeStore (App Group UserDefaults) ──▶ WidgetCenter.reloadAllTimelines()
                                                          │
Widget tap ◀── vibes://vibe/x?source=widget ◀── widget ◀──┘ provider renders store state
```

- **`VibeStore`** (Shared) is the single source of truth — the only file that
  knows the storage keys, owns the streak math and the whole party lifecycle
  (start, duration, early end). App and widget can't disagree because neither
  computes anything the other doesn't get from the same store.
- **Timeline policy is `.never`**: the widget never polls. The app explicitly
  reloads it on every pick, and the celebration is a two-frame timeline
  (party now, normal frame at expiry) that ends itself with zero scheduled
  refreshes. The countdown ticks via system-rendered timer text — the one
  thing WidgetKit animates for free.
- **The celebration is interactive**: `Button(intent: AnimateVibeIntent())`
  runs *in the widget's process* (the app never launches), bumps a cumulative
  counter, and WidgetKit's automatic post-intent reload animates the diff —
  three layers counter-rotating one full turn per tap. Cumulative angles mean
  the spin always travels forward instead of unwinding.
- **Deep links carry their source.** The widget signs its URLs
  (`?source=widget`); builder and parser live in one shared type
  (`DeepLink`), so they can't drift. Policy: a widget tap is *navigation* —
  it shows the vibe, animates the arrival, and never inflates the pick count;
  an external URL performs a real pick, but only when it actually changes the
  vibe (idempotent — third-party apps can't pump the streak by firing URLs).
- **Determinism where WidgetKit demands it**: widget views render from entry
  values only; the burst particles in the app use seeded pseudo-randomness so
  re-renders are stable — same principle, both sides of the process boundary.

## Animations (the "be creative" part)

| Where | What | Mechanism |
|---|---|---|
| App | Grid card ⇄ hero card morph on every pick | `matchedGeometryEffect` + filtered grid (one live view per vibe) |
| App | Hero border draws itself | `trim(from:to:)` + `AngularGradient` |
| Widget | 7th-pick party: 3-layer counter-rotation on demand | `Button(intent:)` → auto reload → animated diff; `AngularGradient` disc (a flat circle would rotate invisibly) |
| Widget | Live countdown, zero reloads | `Text(_, style: .timer)` |
| App | Arrival from widget: color flood → drain into the hero → 50-particle emoji burst with gravity | self-contained `WidgetArrivalEffect` ViewModifier; `TimelineView(.animation)` + `Canvas`, launch point measured from the hero card via `onGeometryChange` |


