# README previews

The GIFs in `docs/previews/` are **recordings of the iOS simulator**
(iPhone 17, iOS 26.5, light appearance). `frames.swift` and `mov2gif.py` turn
a recording into a GIF.

## Record a demo again

Requirements: a Mac with Xcode, and Python 3 with Pillow (`pip install pillow`).

1. Run the app in a simulator and open the demo.
2. Record it. Stop with Ctrl-C:

   ```sh
   xcrun simctl io booted recordVideo --codec h264 coffee-shop.mov
   ```

3. Turn the part you want into a GIF, as `start:duration` in seconds. Several
   segments are joined:

   ```sh
   python3 docs/previews/tools/mov2gif.py coffee-shop 2:6
   python3 docs/previews/tools/mov2gif.py reveal-cup 5:2.6 12.2:1.8
   ```

`mov2gif.py` reads `<name>.mov` from the current folder and writes
`docs/previews/<name>.gif`. The recordings are not committed.

## Files

| File | Role |
|---|---|
| `frames.swift` | Extracts frames from a `.mov` as PNGs with AVFoundation, at a given rate, start, duration and width. |
| `mov2gif.py` | Calls `frames.swift` for each segment, reduces every frame to one shared 128-color palette, so colors do not flicker, and writes a looping GIF at 280 px wide and 12 frames per second. |

## The six GIFs

| GIF | Shows | Length |
|---|---|---|
| `coffee-shop.gif` | Coffee Shop | 6 s |
| `floating-beans.gif` | Floating Beans: still, tap, scatter, new batch | 5.6 s |
| `coffee-art.gif` | Coffee Art Background | 6 s |
| `rising-steam.gif` | Rising Steam | 6 s |
| `reveal-cup.gif` | Reveal Cup: show, then hide (the pause between the two is cut) | 4.4 s |
| `doughnut-card.gif` | Doughnut Card, one full spin | 14 s |

## Limitations

- **Recorded by hand.** When a demo changes, its GIF must be recorded again.
- **No seamless loop.** Each GIF jumps back to its first frame.
- **Reduced quality.** 12 frames per second and 128 colors, so gradients show
  bands that the app does not have.
- **History.** Until commit `b545e31` the GIFs were canvas re-creations drawn
  by a JavaScript copy of the demos. That generator was removed: it had
  drifted from the app and showed 50 beans spread over the screen while the
  app put them all in the four corners.
