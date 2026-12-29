# Architecture

The [README](../README.md#architecture) shows the diagram and explains the
technical choices. This document adds what is needed to change the code: where
each file goes, how to add a demo, how each animation works and what is not
covered.

- [Source layout](#source-layout)
- [Navigation and the demo registry](#navigation-and-the-demo-registry)
- [How each animation works](#how-each-animation-works)
- [Reduce Motion](#reduce-motion)
- [Known limitations](#known-limitations)
- [Testing](#testing)

## Source layout

```
CoffeeBeansAnimationApp/
├── CoffeeApp.swift                     # @main entry point
├── Gallery/
│   ├── AnimationDemo.swift             # Demo registry: title, subtitle, icon, destination
│   └── AnimationGalleryView.swift      # Gallery list and its cards
├── Demos/
│   ├── CoffeeShop/
│   │   ├── CoffeeShopView.swift        # Background + CoffeeChoiceView
│   │   ├── CoffeeChoiceView.swift      # "Best choice" title + two product cards
│   │   ├── CoffeeBeanOption.swift      # One glass product card
│   │   └── LShape.swift                # Custom Shape behind each card
│   ├── FloatingBeans/
│   │   ├── BeanBatch.swift             # The 50 beans, and what a tap does to them
│   │   └── FloatingBeansView.swift     # Draws the beans and waits for the next batch
│   ├── RisingSteam/
│   │   └── RisingSteamView.swift       # Looping steam wisps above a cup
│   ├── RevealCup/
│   │   └── RevealCupView.swift         # Button that shows and hides a cup
│   └── DoughnutCard/
│       └── DoughnutView.swift          # DoughnutShape, AnimatedDoughnut, DoughnutView
├── Shared/
│   ├── CoffeeArtBackgroundView.swift   # Animated background, used by 3 demos
│   ├── EnglishNavigationTitle.swift    # VoiceOver reads the gallery title in English
│   ├── LoopingAnimation.swift          # Starts, stops and resets the animations that loop
│   └── VoiceOver.swift                 # Announces a change to VoiceOver users
└── Assets.xcassets                     # Pictures and the Chocolat color
```

One folder per demo under `Demos/`. A view that several demos use goes in
`Shared/`. Coffee Art Background has no folder, because its screen is the
shared view itself.

The Xcode project uses synchronized folders, so a file added, moved or renamed
on disk needs no change to `project.pbxproj`.

## Navigation and the demo registry

`AnimationDemo` (`Gallery/AnimationDemo.swift`) decides what the gallery shows.
The gallery loops over its cases, so the list needs no editing. To add a demo:

1. Create `Demos/<DemoName>/<YourView>.swift`.
2. Add a `case` to `AnimationDemo`, with a `subtitle` and a `symbol` (the name
   of an SF Symbol). The case's text is the title.
3. Return your view from `destination`.
4. Update the count in `AnimationDemoTests` and the titles in `GalleryUITests`.

The compiler refuses a case with no subtitle, no symbol or no destination.

## How each animation works

| View | What moves | How |
|---|---|---|
| `CoffeeArtBackgroundView` | 30 blurred circles pulse and the gradient drifts | Each circle has its own `.animation(_:value:)` with a random duration and delay, so they pulse out of step. The gradient takes 30 s each way. |
| `FloatingBeansView` | A tap pushes 50 beans away and fades them out | Each bean takes 0.5 to 2 s. A `Task` waits for the slowest one, then shows a new `BeanBatch`. A tap during that wait is ignored, and leaving the demo cancels it. |
| `RisingSteamView` | 7 wisps rise and fade | Each wisp starts 0.35 s after the one before it, and restarts from the cup. |
| `RevealCupView` | The cup grows and shrinks | `withAnimation` and a `.scale` transition. The cup's place is always kept, so the button never moves. If it moved, the keyboard's focus frame would stay at the old place. |
| `AnimatedDoughnut` | The doughnut spins and bobs | Two animations, a 14 s spin and a 2.2 s bob, each with its own `.animation(_:value:)`. An even-odd fill cuts the hole. |

`.scaleEffect` and `.rotationEffect` come before `.position`. In the other
order, a circle or a bean would turn around the center of the screen instead of
its own.

## Reduce Motion

| View | With the setting on |
|---|---|
| `CoffeeArtBackgroundView`, `RisingSteamView`, `AnimatedDoughnut` | Stay still. |
| `FloatingBeansView` | The beans fade without moving. |
| `RevealCupView` | The cup fades without changing size. |

A repeating animation goes on even when its value is reset. The three looping
views therefore use `LoopingAnimation`, which also gives their content a new
identity, `.id(reduceMotion)`, so turning the setting on stops them at once.

## Known limitations

- **Coffee Shop: the cards lead nowhere.** Their arrow is a picture, hidden from
  VoiceOver.
- **Fixed sizes.** Positions follow the size of the screen, but the beans, the
  steam and the doughnut keep the same size on every screen.
- **iPad windows.** The app has not been tested with several windows side by
  side.
- **The README previews are recorded by hand.** Record them again when a demo
  changes: see [`previews/tools/README.md`](previews/tools/README.md).

## Testing

| Tests | What they check |
|---|---|
| `AnimationDemoTests` | The demos have unique titles, a subtitle and an icon that exists. |
| `FloatingBeansTests` | A batch is spread over the screen. A tap fades and moves every bean, or only fades them with Reduce Motion. A second tap is ignored. A new batch can be scattered again. |
| `GalleryUITests` | Each card opens its demo and Back returns. The button of Reveal Cup changes to "Hide Coffee", then back to "Show Coffee". VoiceOver finds one button in Floating Beans, and a tap on it brings new beans. It also finds one element per Coffee Shop card, and one description per looping animation. |

**Not covered:** the movement itself, checked on the simulator, and what
VoiceOver announces after a tap.
