# Coffee Animations

A SwiftUI portfolio of small, self-contained animation showcases built around a coffee theme. The app opens on a gallery; each entry pushes a full-screen demo.

![Swift 5](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![iOS 18.1+](https://img.shields.io/badge/iOS-18.1%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![CI](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml)
[![UI tests](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml)

## Previews

<table>
  <tr>
    <td align="center"><img src="docs/previews/coffee-shop.gif" width="220" alt="Coffee Shop demo: glass product cards over a pulsing coffee-toned background"><br><b>Coffee Shop</b></td>
    <td align="center"><img src="docs/previews/floating-beans.gif" width="220" alt="Floating Beans demo: a tap scatters 50 beans, then a new batch appears"><br><b>Floating Beans</b></td>
    <td align="center"><img src="docs/previews/coffee-art.gif" width="220" alt="Coffee Art Background demo: drifting gradient with blurred pulsing circles"><br><b>Coffee Art Background</b></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/previews/rising-steam.gif" width="220" alt="Rising Steam demo: steam wisps rising and fading above a cup"><br><b>Rising Steam</b></td>
    <td align="center"><img src="docs/previews/reveal-cup.gif" width="220" alt="Reveal Cup demo: a button reveals and hides a cup with a scale transition"><br><b>Reveal Cup</b></td>
    <td align="center"><img src="docs/previews/doughnut-card.gif" width="220" alt="Doughnut Card demo: a spinning, bobbing glazed doughnut above a product card"><br><b>Doughnut Card</b></td>
  </tr>
</table>

<sub>Previews are recordings of the iOS simulator (iPhone 17, iOS 26.5), cut to a few seconds and reduced to 12 frames per second and 128 colors. See <a href="docs/previews/tools/README.md"><code>docs/previews/tools</code></a> to record them again.</sub>

## Showcases

| Demo | What it shows |
|------|---------------|
| **Coffee Shop** | Animated storefront: pulsing gradient backdrop behind product cards, each drawn as a custom `LShape` filled with glass (`.ultraThinMaterial`). |
| **Floating Beans** | 50 beans at random positions, still until you tap. A tap scatters them with a fade, then a fresh batch spawns in. |
| **Coffee Art Background** | A looping linear-gradient drift with blurred, gently pulsing coffee-toned circles. |
| **Rising Steam** | Wisps of steam rise from a cup, swaying and fading out as they climb. |
| **Reveal Cup** | Button-triggered scale transition revealing a coffee cup. |
| **Doughnut Card** | A chocolate-glazed doughnut with sprinkles that slowly spins and bobs, above a product card that shows a smaller copy of it. |

## Requirements

- Xcode 16 or later
- iOS 18.1+ deployment target, iPhone and iPad (builds in the Swift 5 language mode)
- No third-party dependencies

## Build & run

```bash
git clone https://github.com/A-bv/CoffeeBeansAnimationApp.git
cd CoffeeBeansAnimationApp
open CoffeeBeansAnimationApp.xcodeproj
```

Pick any iOS simulator and press **⌘R** to run. From the command line:

```sh
xcodebuild \
  -project CoffeeBeansAnimationApp.xcodeproj \
  -scheme CoffeeBeansAnimationApp \
  -destination 'generic/platform=iOS Simulator' \
  build
```

## Architecture

```mermaid
flowchart LR
    App["CoffeeApp<br/>@main"] --> Gallery["AnimationGalleryView"]
    Gallery -- "ForEach(allCases)" --> Registry["AnimationDemo<br/>enum registry"]
    Registry -- "destination" --> Demos["Demo views"]
    Demos -- "3 of 6 demos" --> Shared["Shared/<br/>CoffeeArtBackgroundView"]
```

The app opens on `AnimationGalleryView`, which lists every case of the
`AnimationDemo` enum. Each case carries its title, subtitle, icon and
destination view, so the enum is the only place that lists the demos.

State is a local `@State` inside the view that animates. Three of the six
demos (Coffee Shop, Floating Beans, Coffee Art Background) show the shared
animated background, which holds its own state. The Coffee Shop cards hold
none. No data passes between demos.

Every demo reads the Reduce Motion accessibility setting and stays still, or
fades instead of moving, when it is on.

There is no networking, no persistence and no third-party package. Unit
tests cover the demo list and the bean batch, UI tests cover the gallery
navigation, and CI builds the app and runs the unit tests. The animations
themselves are not tested.

**[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** has the details: the
source layout, the composition of each demo, the state and animation
pattern each one uses, the design decisions, known limitations and the test
status.

## Adding a new animation

The gallery is driven by the `AnimationDemo` enum, so adding a demo takes
three steps:

1. Create `Demos/<DemoName>/<YourView>.swift`.
2. Add a `case` to `AnimationDemo`, with a `subtitle` and an SF Symbol `symbol`.
3. Return your view from the `destination` switch.

`AnimationGalleryView` shows every case through `CaseIterable`, so the list
needs no editing. The switches are exhaustive, so the compiler flags a new
case that is missing a subtitle, a symbol or a destination. The project uses
file-system synchronized folders, so new files need no `project.pbxproj`
edit.

## Conventions

- The positions of the beans and of the background circles are stored as
  **fractions (0...1)** of the container and resolved through
  `GeometryReader`, so they follow the container size (no `UIScreen.main`).
  Element sizes and the steam and doughnut offsets are fixed point values.
- Randomized layouts are built **outside `body`** into a `@State` array, so
  a re-render does not re-roll them.
- One folder per demo under `Demos/`. A view used by more than one demo goes
  in `Shared/`.
