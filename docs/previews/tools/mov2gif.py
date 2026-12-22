"""Turn a simulator recording into a README GIF.

usage: python3 mov2gif.py <name> <start:duration> [<start:duration> ...]

Reads <name>.mov from the current folder, extracts the given segments with
frames.swift (12 fps, 280 px wide), quantizes every frame to one shared
128-color palette and writes ../<name>.gif.
"""
import glob
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image

FPS = 12
WIDTH = 280
HERE = os.path.dirname(os.path.abspath(__file__))

name = sys.argv[1]
segments = [tuple(map(float, s.split(":"))) for s in sys.argv[2:]]

frames = []
for start, duration in segments:
    folder = tempfile.mkdtemp()
    subprocess.run(
        ["swift", os.path.join(HERE, "frames.swift"), f"{name}.mov", folder,
         str(FPS), str(start), str(duration), str(WIDTH)],
        check=True, capture_output=True,
    )
    frames += [Image.open(f).convert("RGB") for f in sorted(glob.glob(folder + "/*.png"))]
    shutil.rmtree(folder)

# One palette for the whole GIF, built from a sample of frames, so colors do
# not flicker from frame to frame.
sample = frames[:: max(1, len(frames) // 12)]
sheet = Image.new("RGB", (sample[0].width * len(sample), sample[0].height))
for i, frame in enumerate(sample):
    sheet.paste(frame, (i * frame.width, 0))
palette = sheet.quantize(colors=128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
quantized = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]

out = os.path.join(HERE, "..", f"{name}.gif")
quantized[0].save(
    out, save_all=True, append_images=quantized[1:],
    duration=round(1000 / FPS / 10) * 10, loop=0, disposal=1,
)
print(name, len(quantized), "frames", os.path.getsize(out) // 1024, "KB")
