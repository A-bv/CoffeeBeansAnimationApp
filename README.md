# Coffee Animations

**Six small SwiftUI animation demos on a coffee theme, in one gallery app.**

![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 18.1+](https://img.shields.io/badge/iOS-18.1%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![CI](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml)
[![UI tests](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey.svg)](LICENSE)

The app opens on a gallery. Each entry opens a full-screen demo.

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

<sub>Previews are recordings of the iOS simulator. See <a href="docs/previews/tools/README.md"><code>docs/previews/tools</code></a> to record them again.</sub>

## Features

| Demo | What it shows |
|------|---------------|
| **Coffee Shop** | Animated storefront: pulsing gradient backdrop behind product cards, each drawn as a custom L-shaped card filled with a glass material. |
| **Floating Beans** | 50 beans at random positions, still until you tap. A tap scatters them with a fade, then a fresh batch spawns in. |
| **Coffee Art Background** | A looping linear-gradient drift with blurred, gently pulsing coffee-toned circles. |
| **Rising Steam** | Wisps of steam rise from a cup, swaying and fading out as they climb. |
| **Reveal Cup** | Button-triggered scale transition revealing a coffee cup. |
| **Doughnut Card** | A chocolate-glazed doughnut with sprinkles that slowly spins and bobs, above a product card that shows a smaller copy of it. |

Floating Beans and the Coffee Shop cards are labeled for VoiceOver.

## Architecture

The app is built from SwiftUI views: it has no ViewModel, no storage, no networking and no third-party library. The code has three parts:

- **Gallery** lists the demos and opens the one the user taps.
  - e.g. `AnimationGalleryView`, which `CoffeeApp` shows at launch.
- **Demos** hold each demo's own views, in a folder named after the demo.
  - e.g. `Demos/RisingSteam/RisingSteamView.swift`. Coffee Art Background has no folder: it shows the Shared view.
- **Shared** holds a view that several demos use.
  - e.g. `CoffeeArtBackgroundView`, the animated background of Coffee Shop, Floating Beans and Coffee Art Background.

Design choices:

- **One list of demos:** one list gives each demo its title, subtitle, icon and view, so a new entry adds the demo to the Gallery. The compiler refuses an entry with no subtitle, no icon or no view.
  - e.g. a `case` of `AnimationDemo`, with a branch in `subtitle`, `symbol` and `destination`.
- **Navigation:** a `NavigationLink` opens each demo, inside a `NavigationStack`.
- **Local state:** each animated view keeps its state in `@State`, and no data passes between demos.
  - e.g. `showCoffee` in `RevealCupView`.
- **Random layouts:** a scene's random values are kept in the view's state, so a redraw does not move its elements.
  - e.g. `wisps` in `RisingSteamView`, `sprinkles` in `AnimatedDoughnut`.
- **Positions as fractions:** scattered elements store their position as a fraction of the available width and height, so they spread over any screen size.
  - e.g. the beans and the background circles, whose sizes do not depend on the screen.
- **`.animation(_:value:)`:** animates each element that needs its own duration or delay.
  - e.g. the background circles, the beans and the steam wisps.
- **`withAnimation`:** wraps a state change that animates the whole view at once.
  - e.g. Reveal Cup and the doughnut.
- **Concurrency (Swift 6):** the code passes Swift 6's strict concurrency checks. Its one delay runs in a `Task` that is canceled when the user leaves the demo.
  - e.g. the pause between the scatter and the next batch in `FloatingBeansView`.
- **Reduce Motion:** each animated view reads this iOS accessibility setting. When it is on, a looping animation does not start, and a tapped one fades with no movement.

[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) has the details, [how to add a demo](docs/ARCHITECTURE.md#navigation-and-the-demo-registry) and the known limitations.

## Build & run

The app runs on iPhone and iPad with iOS 18.1 or later, and was built with Xcode 26.5.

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

## Tests

- **Unit tests:** the list of demos and a batch of beans.
- **UI tests:** the gallery navigation, the Reveal Cup button and the VoiceOver elements of Floating Beans and Coffee Shop.
- **Not tested:** the animations themselves.
- **CI:** one workflow runs the unit tests and another runs the UI tests, on each push to `main` and each pull request that changes more than the docs.

Run both suites with the command below. Replace `iPhone 17` with a simulator
that `xcrun simctl list devices available` lists on your Mac:

```sh
xcodebuild test \
  -project CoffeeBeansAnimationApp.xcodeproj \
  -scheme CoffeeBeansAnimationApp \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

MIT. See [LICENSE](LICENSE).
