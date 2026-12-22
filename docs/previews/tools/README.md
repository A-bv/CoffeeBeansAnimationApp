# README previews

The GIFs in `docs/previews/` are **recordings of the iOS simulator**
(iPhone 17, iOS 26.5, light appearance). This folder holds two tool sets:

- `frames.swift` and `mov2gif.py` turn a simulator recording into a GIF.
  They made the GIFs that are committed.
- `render.html`, `capture.js` and `togif.py` draw **canvas re-creations** of
  the demos without a Mac. They made the earlier GIFs. Running them replaces
  the recordings with re-creations, under the same file names.

## Record a demo again

Requirements: a Mac with Xcode, and Python 3 with Pillow.

1. Run the app in a simulator and open the demo.
2. Record it. Stop with Ctrl-C:

   ```sh
   xcrun simctl io booted recordVideo --codec h264 coffee-shop.mov
   ```

3. Turn the part you want into a GIF, as `start:duration` in seconds. Several
   segments are joined:

   ```sh
   python3 mov2gif.py coffee-shop 2:6
   python3 mov2gif.py reveal-cup 5:2.6 12.2:1.8
   ```

`mov2gif.py` reads `<name>.mov` from the current folder and writes
`docs/previews/<name>.gif` at 280 px wide, 12 frames per second and 128
colors. The recordings are not committed.

| GIF | Shows | Length |
|---|---|---|
| `coffee-shop.gif` | Coffee Shop | 6 s |
| `floating-beans.gif` | Floating Beans: still, tap, scatter, new batch | 5.6 s |
| `coffee-art.gif` | Coffee Art Background | 6 s |
| `rising-steam.gif` | Rising Steam | 6 s |
| `reveal-cup.gif` | Reveal Cup: show, then hide (the pause between the two is cut) | 4.4 s |
| `doughnut-card.gif` | Doughnut Card, one full spin | 14 s |

The GIFs do not loop seamlessly: each one jumps back to its first frame.

# Canvas re-creations

`render.html` re-implements each demo in JavaScript from its Swift source,
with the same sizes, colors, durations, easing curves and image assets. It
has not been updated for the Floating Beans fixes (it still turns the beans
around the center of the view and respawns them 1.5 s after the tap) or for
Reduce Motion.

## Files

| File | Role |
|---|---|
| `render.html` | Draws one frame of a demo at a given time on a `<canvas>`. Loads the real PNGs from `CoffeeBeansAnimationApp/Assets.xcassets`. |
| `capture.js` | Serves the repository root over local HTTP, opens `render.html` in headless Chromium (Playwright) and saves every frame as a PNG in a temporary folder. |
| `togif.py` | Builds one shared palette per demo (to avoid flicker) and assembles the frames into a looping GIF in `docs/previews/`. |

## Demo → Swift source

| GIF | Re-implements | Loop of the re-creation |
|---|---|---|
| `coffee-shop.gif` | `Demos/CoffeeShop/*` over `Shared/CoffeeArtBackgroundView.swift` | 6 s |
| `floating-beans.gif` | `Demos/FloatingBeans/FloatingBeansView.swift` over the background | 5 s (idle → tap → scatter → respawn) |
| `coffee-art.gif` | `Shared/CoffeeArtBackgroundView.swift` | 6 s |
| `rising-steam.gif` | `Demos/RisingSteam/RisingSteamView.swift` | 4 s |
| `reveal-cup.gif` | `Demos/RevealCup/RevealCupView.swift` | 4.4 s (show → hide) |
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
- **Not proof that the app builds or runs.** The re-creations showed 50 beans
  spread over the screen while the app put them all in the four corners, a
  bug that only the simulator recording revealed.
