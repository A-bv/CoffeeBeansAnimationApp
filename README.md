# Coffee Animations

**An iOS app to explore small SwiftUI animations on a coffee theme.**

[![CI](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ci.yml)
[![UI tests](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml/badge.svg)](https://github.com/A-bv/CoffeeBeansAnimationApp/actions/workflows/ui-tests.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 18.1+](https://img.shields.io/badge/iOS-18.1%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

The app opens on a gallery, and each animation plays full screen on iPhone and iPad. Each one is a small piece of code that you can read and reuse.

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

Each screen is made only of **views** (what the user sees), which keep their own values, e.g. whether the cup is shown.

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="View-based architecture diagram: when the app starts, the App starts the Gallery. The Gallery reads the Demo list, which creates the Demos. Demos reuse the Shared views and show the Assets.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

<details>
<summary><b>Built with</b></summary>

**Library:** ready-made code or pictures the app uses. **Framework:** imported code that calls the app.

<table>
  <tr><th>From</th><th>Kind</th><th>Part</th><th>Name</th><th>Used for</th></tr>
  <tr>
    <th rowspan="2">Apple</th>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/tags/library-dark.svg"><img src="docs/tags/library-light.svg" alt="Library"></picture></td>
    <td>Gallery, Demos</td>
    <td><a href="https://developer.apple.com/sf-symbols/">SF Symbols</a></td>
    <td>Provides the icons and the cup of coffee.</td>
  </tr>
  <tr>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/tags/framework-dark.svg"><img src="docs/tags/framework-light.svg" alt="Framework"></picture></td>
    <td>Gallery, Demos</td>
    <td><a href="https://developer.apple.com/documentation/uikit">UIKit</a></td>
    <td>Provides the system's background colors.</td>
  </tr>
</table>

</details>

<details>
<summary><b>Architecture alternatives</b></summary>

- **MVVM:** moves the logic behind each screen into a ViewModel, but these screens have almost none.
- **MVC:** made for view controllers, which SwiftUI doesn't have.
- **TCA** (The Composable Architecture): one store for the whole app, but the demos share no data.
- **One package per demo:** each demo could go into another app, but most are a single file, too small for a package.

</details>

<details>
<summary><b>Example workflow: scattering the beans</b></summary>

1. The **App** opens the **Gallery**, which shows every demo of the **Demo list**.
2. The user taps "Floating Beans". The **Gallery** opens the screen that the **Demo list** creates.
3. The **Demo** shows 50 beans, over the moving background of the **Shared views**.
4. The user taps the screen. The **Demo** gives each bean a new place.
5. SwiftUI moves the beans there while they fade out.
6. The **Demo** shows a new batch of beans.

</details>

See [how to add a demo](docs/ARCHITECTURE.md#navigation-and-the-demo-registry) and the [known limitations](docs/ARCHITECTURE.md#known-limitations).

## Technical choices

### Animations

SwiftUI animates a change only when the code asks for it, in one of two ways:

- **`.animation(_:value:)`:** gives each element its own speed or delay, e.g. every bean.
- **`withAnimation`:** animates everything that one change touches, e.g. showing the cup.

### Random layouts

Most demos place their elements at random, e.g. the beans.

- **How:** the random values are kept in `@State`, not picked again at each redraw. A place can be a share of the screen, e.g. a bean halfway across.
- **Why:** nothing jumps when SwiftUI redraws the screen, and the beans spread over any screen size.

### Reduce Motion

An iPhone setting for people whom moving screens make unwell.

- **How:** each animation reads the setting. The looping ones stay still, and the others only fade.
- **Why:** everyone can open every demo.

### Concurrency

- **`Task`:** waits without freezing the screen, e.g. until the beans have faded. It stops when the user leaves the demo.
- **Swift 6:** the compiler rejects code where two threads could change the same data at once.

## Tests

- **Unit tests (Swift Testing):** the list of animations and the beans.
- **UI tests (XCTest):** opening each animation, tapping the beans and the Reveal Cup button, and what VoiceOver reads.
- **Not tested:** the movement itself.
- **CI:** GitHub Actions runs the tests when the code changes.

## Accessibility

Meets every [WCAG 2.1 AA](https://www.w3.org/WAI/WCAG21/quickref/) criterion, self-assessed on December 28, 2026.

## Build & run

Requires Xcode 26 or later.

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
