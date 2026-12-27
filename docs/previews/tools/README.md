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
| `mov2gif.py` | Calls `frames.swift` for each segment, reduces every frame to one shared 128-color palette, so colors do not flicker, and writes a looping GIF at 280 px wide and 12 frames per second. The `FPS`, `WIDTH` and `COLORS` environment variables change these values. |

## The six GIFs

| GIF | Shows | Length |
|---|---|---|
| `coffee-shop.gif` | Coffee Shop | 3 s |
| `floating-beans.gif` | Floating Beans: still, tap, scatter, new batch | 4.6 s |
| `coffee-art.gif` | Coffee Art Background | 4 s |
| `rising-steam.gif` | Rising Steam | 6 s |
| `reveal-cup.gif` | Reveal Cup: show, then hide | 4.1 s |
| `doughnut-card.gif` | Doughnut Card, one full spin | 14 s |

## Limitations

- **Recorded by hand.** When a demo changes, its GIF must be recorded again.
- **No seamless loop.** Each GIF jumps back to its first frame.
- **Reduced quality.** 12 frames per second and 128 colors, so gradients show
  bands that the app does not have. The three GIFs with the animated
  background (`coffee-shop`, `floating-beans`, `coffee-art`) use 10 frames per
  second and 240 px (`FPS=10 WIDTH=240`) to stay under 1 MB each. The first two
  use 64 colors (`COLORS=64`). `coffee-art` and `doughnut-card` use 256, to keep
  the title white and the sprinkles colorful.
