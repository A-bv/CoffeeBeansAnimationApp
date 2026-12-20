# Architecture

Coffee Animations is a single-target SwiftUI app with no third-party
dependencies, no networking and no persistence. It is a gallery of
independent animation demos. This document explains how the pieces fit
together, the patterns each demo uses, and the trade-offs that were made.

- [Overview](#overview)
- [Source layout](#source-layout)
- [Navigation and the demo registry](#navigation-and-the-demo-registry)
- [Composition](#composition)
- [State and animation patterns](#state-and-animation-patterns)
- [Design decisions](#design-decisions)
- [Known limitations](#known-limitations)
- [Testing](#testing)

## Overview

```mermaid
flowchart LR
    App["CoffeeApp<br/>@main"] --> Gallery["AnimationGalleryView<br/>NavigationStack + list"]
    Gallery -- "ForEach(allCases)" --> Registry["AnimationDemo<br/>enum registry"]
    Registry -- "destination" --> Demos["Demo views<br/>(one per case)"]
    Demos --> Shared["Shared components<br/>CoffeeArtBackgroundView"]
```

1. `CoffeeApp` opens one `WindowGroup` that shows `AnimationGalleryView`.
2. `AnimationGalleryView` lists every `AnimationDemo` case as a card inside a
   `NavigationStack`.
3. Tapping a card pushes the view that `AnimationDemo.destination` returns
   for that case.

Each demo owns its state. Demos do not share or exchange data.

## Source layout

```
CoffeeBeansAnimationApp/
├── CoffeeApp.swift                     # @main entry point → AnimationGalleryView
├── Gallery/
│   ├── AnimationDemo.swift             # Demo registry: title, subtitle, icon, destination
│   └── AnimationGalleryView.swift      # Gallery list + private GalleryCard row
├── Demos/
│   ├── CoffeeShop/
│   │   ├── MainView.swift              # Demo root: background + CoffeeChoiceView
│   │   ├── CoffeeChoiceView.swift      # "Best choice" header + two product cards
│   │   ├── CoffeeBeanOption.swift      # One glass product card
│   │   └── LShape.swift                # Custom Shape behind each card
│   ├── FloatingBeans/
│   │   └── CoffeeBeansAnimationView.swift  # 50 beans, tap to scatter and respawn
│   ├── RisingSteam/
│   │   └── CoffeeSteamView.swift       # Looping steam wisps above a cup
│   ├── RevealCup/
│   │   └── CoffeeHomeView.swift        # Button + scale transition
│   └── DoughnutCard/
│       └── DoughnutView.swift          # DoughnutShape, AnimatedDoughnut, DoughnutView
├── Shared/
│   └── CoffeeArtBackgroundView.swift   # Animated backdrop, reused by 3 demos
├── Assets.xcassets                     # clearBean, beansGlassNoB, Chocolat color
└── Preview Content/
CoffeeBeansAnimationAppTests/           # Unit test target (template only)
CoffeeBeansAnimationAppUITests/         # UI test target (template only)
docs/
├── ARCHITECTURE.md                     # This file
└── previews/                           # README GIFs + the tool that generates them
```

The rule is one folder per demo under `Demos/`. A view used by more than one
demo goes in `Shared/`. The Xcode project uses file-system synchronized
folders (Xcode 16), so you can add, move or rename a file on disk without
editing `project.pbxproj`.

Some type names predate the gallery and do not match the demo titles:

| Demo (gallery title) | Root view | File |
|---|---|---|
| Coffee Shop | `MainView` | `Demos/CoffeeShop/MainView.swift` |
| Floating Beans | `CoffeeArtBackgroundView` + `CoffeeBeansAnimationView` | `Demos/FloatingBeans/CoffeeBeansAnimationView.swift` |
| Coffee Art Background | `CoffeeArtBackgroundView` | `Shared/CoffeeArtBackgroundView.swift` |
| Rising Steam | `CoffeeSteamView` | `Demos/RisingSteam/CoffeeSteamView.swift` |
| Reveal Cup | `CoffeeHomeView` | `Demos/RevealCup/CoffeeHomeView.swift` |
| Doughnut Card | `DoughnutView` | `Demos/DoughnutCard/DoughnutView.swift` |

## Navigation and the demo registry

`AnimationDemo` (`Gallery/AnimationDemo.swift`) is the single source of truth
for what the gallery shows:

| Member | Role |
|---|---|
| `rawValue` | Title, used on the card and as the pushed screen's navigation title |
| `id` | `Identifiable` conformance, equal to `rawValue` |
| `subtitle` | One-line description on the card |
| `symbol` | SF Symbol name for the card icon |
| `destination` | `@ViewBuilder` that builds the demo view |

`AnimationGalleryView` loops over `AnimationDemo.allCases`, so the list needs
no editing. Adding a demo takes three steps:

1. Create `Demos/<DemoName>/<YourView>.swift`.
2. Add a `case` to `AnimationDemo`, with a `subtitle` and a `symbol`.
3. Return your view from `destination`.

The compiler enforces steps 2 and 3: every `switch` in the enum is
exhaustive, so a new case does not build until it has a subtitle, a symbol
and a destination.

## Composition

```mermaid
flowchart LR
    subgraph CoffeeShop["Coffee Shop"]
        MainView --> BG1[CoffeeArtBackgroundView]
        MainView --> CoffeeChoiceView
        CoffeeChoiceView -- "×2" --> CoffeeBeanOption
        CoffeeBeanOption --> LShape
    end
    subgraph FloatingBeans["Floating Beans"]
        ZS["ZStack (in AnimationDemo)"] --> BG2[CoffeeArtBackgroundView]
        ZS --> CoffeeBeansAnimationView
    end
    subgraph DoughnutCard["Doughnut Card"]
        DoughnutView -- "180 pt + 50 pt" --> AnimatedDoughnut
        AnimatedDoughnut --> DoughnutShape
    end
    CoffeeArt["Coffee Art Background"] --> BG3[CoffeeArtBackgroundView]
    RisingSteam["Rising Steam"] --> CoffeeSteamView
    RevealCup["Reveal Cup"] --> CoffeeHomeView
```

Three of the six demos use `CoffeeArtBackgroundView`. Each push creates a new
instance with its own random circles, so two demos never share a layout.

## State and animation patterns

All state is local `@State`. The app has no view models, environment
objects or bindings between views.

| View | State | Animation technique |
|---|---|---|
| `CoffeeArtBackgroundView` | `circles` (30, built once), `animate`, gradient start/end points | `animate` and the gradient points are flipped in `onAppear`. Each circle has its own `.animation(.easeInOut(duration:).repeatForever(autoreverses: true).delay(_:), value: animate)`, so the circles pulse out of phase. The gradient drifts with `.linear(duration: 30).repeatForever(autoreverses: true)`. |
| `CoffeeBeansAnimationView` | `beans` (50, built once) | A tap changes every bean's position and opacity. Each bean's own `.animation(.easeInOut(duration: bean.speed), value:)` animates the change, so the beans finish at different times. `DispatchQueue.main.asyncAfter(1.5 s)` then replaces the array with a new batch. |
| `CoffeeSteamView` | `wisps` (7, built once), `animate` | `animate` is set in `onAppear`. Each wisp uses `.easeOut(duration:).repeatForever(autoreverses: false)` with a delay of `index × 0.35 s`, so the wisps rise one after another and restart from the cup. |
| `CoffeeHomeView` | `showCoffee` | `withAnimation { showCoffee.toggle() }` inserts or removes the cup, which uses `.transition(.scale)`. |
| `AnimatedDoughnut` | `sprinkles` (14, built once), `spin`, `bob` | Two `withAnimation` calls in `onAppear`: a 14 s linear spin and a 2.2 s ease-in-out bob that reverses. `DoughnutShape` draws the ring with an even-odd fill. |
| `CoffeeBeanOption` / `LShape` | none | Static layout. The motion comes from the background behind it. Cards use `.ultraThinMaterial` at 30 % opacity over a custom `Shape`. |

Two animation styles are used, each for a reason:

- **Implicit animations** (`.animation(_:value:)` on each element) where every
  element needs its own duration or delay: background circles, beans, steam.
- **Explicit animations** (`withAnimation`) where one state change drives the
  whole view the same way: Reveal Cup, the doughnut.

## Design decisions

- **Enum registry instead of a hand-written list.** One file controls titles,
  icons and destinations, and the compiler catches a missing branch.
- **Positions as fractions (0...1) of the container.** The beans and the
  background circles store `x` and `y` as fractions and resolve them through
  `GeometryReader`. Layouts adapt to any screen size, to iPad, to rotation and
  to multi-window, and nothing reads `UIScreen.main`.
- **Random values generated once.** Every random layout is built by a
  `static func make…()` into a `@State` array. Calling `.random` inside `body`
  would re-roll the layout on every re-render and make the scene jump.
- **Self-contained demos.** Each demo can be read, previewed (`#Preview`) and
  removed on its own. The only shared view is the background.
- **No dependencies.** SwiftUI and Foundation only, so a clone builds as is.

## Known limitations

These are known behaviors of the current code, not changes planned in this
document:

- **Floating Beans: `rotationEffect` comes after `position`.** It rotates each
  bean's whole full-screen frame around the screen center. The random angle
  therefore also moves the bean's position, and some beans start partly off
  screen.
- **Floating Beans: repeated taps.** A tap during a scatter starts another
  scatter and schedules another respawn. The `asyncAfter` respawn is not
  cancelled when the view goes away.
- **Reduce Motion is not respected.** No demo reads
  `accessibilityReduceMotion`. Several demos loop forever, so this matters for
  users who are sensitive to motion.
- **Type names differ from demo titles** (see the table under
  [Source layout](#source-layout)). Renaming them is a small refactor that was
  kept out of the documentation work.
- **The README GIFs are not recordings.** They are hand-written canvas
  re-creations, so they must be updated by hand when a demo changes. See
  [`previews/tools/README.md`](previews/tools/README.md).

## Testing

Both test targets contain only the Xcode template: an empty Swift Testing
case, and a UI test that launches the app and measures launch time. No demo
logic is covered yet. Good first candidates:

- `AnimationDemo`: every case has a non-empty `subtitle` and a valid `symbol`.
- The `make…()` factories: they return the expected counts, with fractions
  inside `0...1`. They are `private static` today, so they would need to
  become `internal` before `@testable import` can reach them.
- A UI test that opens each gallery entry and checks that its navigation
  title appears.

Run the tests with:

```sh
xcodebuild test \
  -project CoffeeBeansAnimationApp.xcodeproj \
  -scheme CoffeeBeansAnimationApp \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
