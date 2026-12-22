# README preview generator

The GIFs in `docs/previews/` are **canvas re-creations** of the SwiftUI
demos, not simulator recordings. `render.html` re-implements each demo in
JavaScript from its Swift source, with the same sizes, colors, durations,
easing curves and image assets. This lets the previews be generated on any
machine, without a Mac or a simulator.

## Files

| File | Role |
|---|---|
| `render.html` | Draws one frame of a demo at a given time on a `<canvas>`. Loads the real PNGs from `CoffeeBeansAnimationApp/Assets.xcassets`. |
| `capture.js` | Serves the repository root over local HTTP, opens `render.html` in headless Chromium (Playwright) and saves every frame as a PNG in a temporary folder. |
| `togif.py` | Builds one shared palette per demo (to avoid flicker) and assembles the frames into a looping GIF in `docs/previews/`. |

## Demo → Swift source

| GIF | Re-implements | Loop |
|---|---|---|
| `coffee-shop.gif` | `Demos/CoffeeShop/*` over `Shared/CoffeeArtBackgroundView.swift` | 6 s |
| `floating-beans.gif` | `Demos/FloatingBeans/CoffeeBeansAnimationView.swift` over the background | 5 s (idle → tap → scatter → respawn) |
| `coffee-art.gif` | `Shared/CoffeeArtBackgroundView.swift` | 6 s |
| `rising-steam.gif` | `Demos/RisingSteam/CoffeeSteamView.swift` | 4 s |
| `reveal-cup.gif` | `Demos/RevealCup/CoffeeHomeView.swift` | 4.4 s (show → hide) |
| `doughnut-card.gif` | `Demos/DoughnutCard/DoughnutView.swift` | 14 s (one full spin) |

Paths are relative to `CoffeeBeansAnimationApp/`.

## Regenerate

Requirements: Node 18+ with `playwright` and its Chromium, and Python 3
with Pillow.

```sh
cd docs/previews/tools
npm install --no-save playwright && npx playwright install chromium
pip install pillow

node capture.js coffee-shop floating-beans coffee-art rising-steam doughnut-card
FPS=20 node capture.js reveal-cup
python3 togif.py coffee-shop floating-beans coffee-art rising-steam doughnut-card
FPS=20 python3 togif.py reveal-cup
```

Options (environment variables):

- `FPS`: frames per second (15 by default). Reveal Cup uses 20 so the button
  press reads clearly. Use the same value for `capture.js` and `togif.py`.
- `CHROMIUM`: path to a specific Chrome or Chromium binary.
- `FRAMES_DIR`: where frames are stored between the two steps (a temporary
  folder by default).
- `COLORS` (`togif.py` only): palette size, 128 by default.
- `DITHER` (`togif.py` only): `NONE` by default. `FLOYDSTEINBERG` gives
  smoother gradients but much larger GIFs.

## How it works

- **Deterministic.** The app re-rolls a demo's random layout each time the
  demo is opened. `render.html` uses a seeded random generator instead, so
  the same command produces the same layout.
- **Seamless loops.** Each demo starts mid-animation (offset `T0`), and the
  last `C` seconds of the loop are cross-faded into its first frames, so
  the GIF has no visible jump when it restarts. Reveal Cup needs no
  cross-fade because it starts and ends in the same state.
- **Time-based.** Each frame is drawn as a pure function of time, using the
  same curves as SwiftUI: `easeInOut`/`easeOut` as cubic Béziers,
  `repeatForever` with and without autoreverse, and a critically damped
  spring for `withAnimation`'s default.

## Limitations

- **Updated by hand.** `render.html` does not read Swift. When a demo's code
  changes, update the matching `draw…` function in `render.html`, then
  regenerate.
- **Approximations.** Fonts are Liberation Sans or DejaVu Sans rather than
  SF Pro. SF Symbols (`cup.and.saucer.fill`, `arrow.right.circle.fill`) are
  hand-drawn look-alikes. `.ultraThinMaterial` is a translucent white fill.
- **Recording aid.** The white dot in Floating Beans shows where the tap
  happens. It is not part of the app.
- **Not proof that the app builds or runs.** For true-to-device previews,
  record the simulator on a Mac (`xcrun simctl io booted recordVideo`) and
  replace the GIFs, keeping the same file names.
