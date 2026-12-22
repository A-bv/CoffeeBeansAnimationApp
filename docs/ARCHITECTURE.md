# Architecture

Coffee Animations is a SwiftUI app with one app target, no third-party
dependencies, no networking and no persistence. It is a gallery of
independent animation demos. This document explains how the pieces fit
together, the patterns each demo uses, and the trade-offs that were made.

- [Overview](#overview)
- [Source layout](#source-layout)
- [Navigation and the demo registry](#navigation-and-the-demo-registry)
- [Composition](#composition)
- [State and animation patterns](#state-and-animation-patterns)
- [Design decisions](#design-decisions)
- [Reduce Motion](#reduce-motion)
- [Known limitations](#known-limitations)
- [Testing](#testing)

## Overview

```mermaid
flowchart LR
    App["CoffeeApp<br/>@main"] --> Gallery["AnimationGalleryView<br/>NavigationStack + list"]
    Gallery -- "ForEach(allCases)" --> Registry["AnimationDemo<br/>enum registry"]
    Registry -- "destination" --> Demos["Demo views<br/>(one per case)"]
    Demos -- "3 of 6 demos" --> Shared["Shared components<br/>CoffeeArtBackgroundView"]
```

1. `CoffeeApp` opens one `WindowGroup` that shows `AnimationGalleryView`.
2. `AnimationGalleryView` lists every `AnimationDemo` case as a card inside a
   `NavigationStack`.
3. Tapping a card pushes the view that `AnimationDemo.destination` returns
   for that case.

State is a local `@State` inside the view that animates, including the
shared background. No data passes between demos.

## Source layout

```
CoffeeBeansAnimationApp/
├── CoffeeApp.swift                     # @main entry point → AnimationGalleryView
├── Gallery/
│   ├── AnimationDemo.swift             # Demo registry: title, subtitle, icon, destination
│   └── AnimationGalleryView.swift      # Gallery list + private GalleryCard row
├── Demos/
│   ├── CoffeeShop/
│   │   ├── CoffeeShopView.swift        # Demo root: background + CoffeeChoiceView
│   │   ├── CoffeeChoiceView.swift      # "Best choice" header + two product cards
│   │   ├── CoffeeBeanOption.swift      # One glass product card
│   │   └── LShape.swift                # Custom Shape behind each card
│   ├── FloatingBeans/
│   │   └── FloatingBeansView.swift     # 50 beans, tap to scatter and respawn
│   ├── RisingSteam/
│   │   └── RisingSteamView.swift       # Looping steam wisps above a cup
│   ├── RevealCup/
│   │   └── RevealCupView.swift         # Button + scale transition
│   └── DoughnutCard/
│       └── DoughnutView.swift          # DoughnutShape, AnimatedDoughnut, DoughnutView
├── Shared/
│   └── CoffeeArtBackgroundView.swift   # Animated backdrop, reused by 3 demos
├── Assets.xcassets                     # clearBean, beansGlassNoB, Chocolat color
└── Preview Content/
CoffeeBeansAnimationAppTests/           # Unit tests: AnimationDemo, bean batch
CoffeeBeansAnimationAppUITests/         # UI tests: gallery navigation, Reveal Cup
.github/workflows/ci.yml                # CI: build + unit tests
docs/
├── ARCHITECTURE.md                     # This file
└── previews/                           # README GIFs (simulator recordings) + recording scripts
```

The rule is one folder per demo under `Demos/`. A view used by more than one
demo goes in `Shared/`. The Xcode project uses file-system synchronized
folders (Xcode 16), so you can add, move or rename a file on disk without
editing `project.pbxproj`.

Each demo's root view is named after its gallery title, except Coffee Art
Background, whose root is the shared view:

| Demo (gallery title) | Root view | File |
|---|---|---|
| Coffee Shop | `CoffeeShopView` | `Demos/CoffeeShop/CoffeeShopView.swift` |
| Floating Beans | `CoffeeArtBackgroundView` + `FloatingBeansView` | `Demos/FloatingBeans/FloatingBeansView.swift` |
| Coffee Art Background | `CoffeeArtBackgroundView` | `Shared/CoffeeArtBackgroundView.swift` |
| Rising Steam | `RisingSteamView` | `Demos/RisingSteam/RisingSteamView.swift` |
| Reveal Cup | `RevealCupView` | `Demos/RevealCup/RevealCupView.swift` |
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
        CoffeeShopView --> BG1[CoffeeArtBackgroundView]
        CoffeeShopView --> CoffeeChoiceView
        CoffeeChoiceView -- "×2" --> CoffeeBeanOption
        CoffeeBeanOption --> LShape
    end
    subgraph FloatingBeans["Floating Beans"]
        ZS["ZStack (in AnimationDemo)"] --> BG2[CoffeeArtBackgroundView]
        ZS --> FloatingBeansView
    end
    subgraph DoughnutCard["Doughnut Card"]
        DoughnutView -- "180 pt + 50 pt" --> AnimatedDoughnut
        AnimatedDoughnut --> DoughnutShape
    end
    CoffeeArt["Coffee Art Background"] --> BG3[CoffeeArtBackgroundView]
    RisingSteam["Rising Steam"] --> RisingSteamView
    RevealCup["Reveal Cup"] --> RevealCupView
```

Three of the six demos use `CoffeeArtBackgroundView`. Each push creates a new
instance, which builds its own random circles.

## State and animation patterns

Five views hold `@State`, listed below; each property is `private`.
The app has no view model, no environment object and no `@Binding`.

| View | State | Animation technique |
|---|---|---|
| `CoffeeArtBackgroundView` | `circles` (30, built once), `animate`, gradient start/end points | `animate` and the gradient points are flipped in `onAppear`. Each circle has its own `.animation(.easeInOut(duration:).repeatForever(autoreverses: true).delay(_:), value: animate)`, so the circles pulse out of phase. `scaleEffect` comes after `position`, so the pulse also moves each circle towards or away from the screen center (see [Known limitations](#known-limitations)). The gradient drifts with `.linear(duration: 30).repeatForever(autoreverses: true)`. |
| `FloatingBeansView` | `beans` (50, rebuilt after each tap), `respawn` (the pending respawn `Task`) | The beans do not move until a tap. A tap changes every bean's position and opacity. Each bean's own `.animation(.easeInOut(duration: bean.speed), value:)` animates the change over 0.5 to 2.0 s. A `Task` sleeps for the slowest bean's duration, then replaces the array with a new batch. A tap while that task is pending is ignored, and `onDisappear` cancels it. |
| `RisingSteamView` | `wisps` (7, built once), `animate` | `animate` is set in `onAppear`. Each wisp uses `.easeOut(duration:).repeatForever(autoreverses: false)` with a delay of `index × 0.35 s`, so the wisps rise one after another and restart from the cup. |
| `RevealCupView` | `showCoffee` | `withAnimation { showCoffee.toggle() }` inserts or removes the cup, which uses `.transition(.scale)`, or `.opacity` with Reduce Motion. |
| `AnimatedDoughnut` | `sprinkles` (14, built once), `spin`, `bob` | Two `withAnimation` calls in `onAppear`: a 14 s linear spin and a 2.2 s ease-in-out bob that reverses. `DoughnutShape` adds two concentric ellipses, and `AnimatedDoughnut` fills it with `FillStyle(eoFill: true)` to cut the hole. |
| `CoffeeShopView`, `CoffeeChoiceView`, `CoffeeBeanOption`, `LShape`, `DoughnutView` | none | Static layout. In Coffee Shop the motion comes from the background behind the cards. Each card's backdrop is an `LShape` filled with `.ultraThinMaterial` at 30 % opacity. |

Two animation styles are used, each for a reason:

Every demo reads `accessibilityReduceMotion` (see
[Reduce Motion](#reduce-motion)).

- **Implicit animations** (`.animation(_:value:)` on each element) where every
  element needs its own duration or delay: background circles, beans, steam.
- **Explicit animations** (`withAnimation`) where one state change drives the
  whole view the same way: Reveal Cup, the doughnut.

## Design decisions

- **Enum registry instead of a hand-written list.** One file controls titles,
  icons and destinations, and the compiler catches a missing branch.
- **Positions as fractions (0...1) of the container.** The beans and the
  background circles store `x` and `y` as fractions and resolve them through
  `GeometryReader`, so their positions follow the container size and nothing
  reads `UIScreen.main`. This covers positions only: the bean size (60 pt),
  the steam offsets (-55 and -190 pt) and the doughnut sizes (180 and 50 pt)
  are fixed. Rotation and multi-window have not been tested.
- **Random values built outside `body`.** The four random layouts (circles,
  beans, wisps, sprinkles) are each built by a `private static func make…()`
  into a `@State` array. Calling `.random` inside `body` would re-roll the
  layout on every re-render and make the scene jump. The circles, wisps and
  sprinkles are built once per view instance; the beans are rebuilt after
  each tap.
- **Self-contained demos.** Each demo's root view has an Xcode preview
  (`#Preview`).
  `CoffeeArtBackgroundView` is the one view that two or more demos use.
- **No third-party package.** The code uses Apple frameworks only: SwiftUI,
  UIKit's system colors (`UIColor`) and Swift concurrency (one `Task`), so a
  clone builds as is.

## Reduce Motion

Each animated view reads `@Environment(\.accessibilityReduceMotion)`. When
the setting is on:

| View | Behavior |
|---|---|
| `CoffeeArtBackgroundView` | `onAppear` changes nothing, so the gradient and the circles stay still. This also covers Coffee Shop and the Floating Beans backdrop. |
| `FloatingBeansView` | A tap fades the beans out without moving them, then the new batch appears. |
| `RisingSteamView` | `animate` stays `false`, so the wisps stay still above the cup. |
| `RevealCupView` | The cup uses `.transition(.opacity)` instead of `.scale`. |
| `AnimatedDoughnut` | `onAppear` changes nothing, so the doughnut neither spins nor bobs. |

Checked on the simulator for Rising Steam only (two screenshots 2 s apart are
identical). The other four are read from the code.

## Known limitations

These are known behaviors of the current code, not changes planned in this
document:

- **Background circles: `scaleEffect` comes after `position`.** It scales
  each circle's full-screen frame around the screen center, so a pulsing circle also moves towards or away from the center.
  This is read from the code and has not been checked on a device.
- **Coffee Shop: the cards lead nowhere.** The arrow on each card is a
  decorative image, hidden from VoiceOver (`CoffeeBeanOption.swift`).
- **In the three looping demos, Reduce Motion is read once, when the demo
  appears.** Turning the setting on or off while the background, the steam
  or the doughnut is on screen has no effect until the demo is reopened.
  Reveal Cup and Floating Beans read it at each tap. This is read from the
  code and has not been observed.
- **The README GIFs are recorded by hand.** They are simulator recordings, so
  they must be recorded again when a demo changes. See
  [`previews/tools/README.md`](previews/tools/README.md).

## Testing

| Target | Test | Checks |
|---|---|---|
| Unit (Swift Testing) | `AnimationDemoTests` | The enum lists six demos with unique titles. Each case has a non-empty subtitle and a symbol that exists as an SF Symbol. |
| Unit (Swift Testing) | `FloatingBeansTests` | A batch has 50 beans with positions inside `0...1`, speeds inside `0.5...2.0` and full opacity. No bean sits in a corner, which is the regression test for the integer-position bug. |
| UI (XCTest) | `GalleryUITests` | Each gallery card opens a screen titled after its demo, and Back returns to the gallery. In Reveal Cup, the button shows the cup, then hides it. |

Not covered: the animations themselves, the scatter and respawn of the beans
(`scatter()`), Reduce Motion, and the three other `make…()` factories, which
are `private`.

CI (`.github/workflows/ci.yml`) builds the app and runs the unit tests. It
is set to run on each push to `main` and each pull request; only pushes have
triggered it so far. It does not run the UI tests.

Run all the tests with the command below. Replace `iPhone 17` with a
simulator that `xcrun simctl list devices available` lists on your Mac:

```sh
xcodebuild test \
  -project CoffeeBeansAnimationApp.xcodeproj \
  -scheme CoffeeBeansAnimationApp \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```
