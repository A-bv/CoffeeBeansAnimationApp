# Coffee Animations

**An iOS app to explore small SwiftUI animations on a coffee theme.**

[![CI](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml)
[![UI tests](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 18.1+](https://img.shields.io/badge/iOS-18.1%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

The app opens on a gallery, and each animation plays full screen on iPhone and iPad.

## Features

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/previews/coffee-shop.gif" width="220" alt="Coffee Shop demo: glass product cards over a pulsing coffee-toned background"><br><b>Coffee Shop</b><br>glass cards over a pulsing background</td>
    <td align="center" valign="top" width="33%"><img src="docs/previews/floating-beans.gif" width="220" alt="Floating Beans demo: a tap scatters 50 beans, then a new batch appears"><br><b>Floating Beans</b><br>a tap scatters the beans</td>
    <td align="center" valign="top" width="33%"><img src="docs/previews/coffee-art.gif" width="220" alt="Coffee Art Background demo: drifting gradient with blurred pulsing circles"><br><b>Coffee Art Background</b><br>blurred circles pulse as the colors drift</td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/previews/rising-steam.gif" width="220" alt="Rising Steam demo: steam wisps rising and fading above a cup"><br><b>Rising Steam</b><br>steam rises from a cup and fades</td>
    <td align="center" valign="top" width="33%"><img src="docs/previews/reveal-cup.gif" width="220" alt="Reveal Cup demo: a button reveals and hides a cup with a scale transition"><br><b>Reveal Cup</b><br>a button shows and hides a cup</td>
    <td align="center" valign="top" width="33%"><img src="docs/previews/doughnut-card.gif" width="220" alt="Doughnut Card demo: a spinning, bobbing glazed doughnut above a product card"><br><b>Doughnut Card</b><br>a glazed doughnut spins and bobs</td>
  </tr>
</table>

<sub>Previews are recordings of the iOS simulator. See <a href="docs/previews/tools/README.md"><code>docs/previews/tools</code></a> to record them again.</sub>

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
- **Concurrency (Swift 6):** the code passes Swift 6's strict concurrency checks. Its one timed wait runs in a `Task` that is canceled when the user leaves the demo.
  - e.g. the pause between the scatter and the next batch in `FloatingBeansView`.
- **Reduce Motion:** each animated view reads this iOS accessibility setting. When it is on, a looping animation does not start, and a tapped one fades.

[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) has the details, [how to add a demo](docs/ARCHITECTURE.md#navigation-and-the-demo-registry) and the known limitations.

## Tests

- **Unit tests (Swift Testing):** the list of animations and the beans.
- **UI tests (XCTest):** opening each animation, the Reveal Cup button and what VoiceOver reads.
- **Not tested:** the movement itself.
- **CI:** GitHub Actions runs the tests when the code changes.

## Accessibility

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 27, 2026, with no known problem left.

**To reach 3/3:** listen to the app with VoiceOver.

## Build & run

Built with Xcode 26.5.

```sh
git clone https://github.com/A-bv/CoffeeBeansAnimationApp.git
cd CoffeeBeansAnimationApp
open CoffeeBeansAnimationApp.xcodeproj
```

Press **⌘R** to run the app and **⌘U** to run the tests, or from the terminal:

```sh
xcodebuild test -project CoffeeBeansAnimationApp.xcodeproj -scheme CoffeeBeansAnimationApp \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

Replace `iPhone 17` with any iPhone simulator listed by `xcrun simctl list devices available`.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

MIT. See [LICENSE](LICENSE).
