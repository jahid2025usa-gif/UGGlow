#!/usr/bin/env python3
"""Regenerate the UG Glow app icon PNGs.

The icon is an original black background with a red (#ff2d55) radial glow.
The PNGs are NOT committed to the repo (the GitHub connector can only push
UTF-8 text files), so CI generates them before the Xcode build, and anyone
cloning the repo can run this script locally:

    python3 Tools/generate-icons.py

Requires Pillow (pip install pillow). The glow profile below was sampled
from the original icon as (fraction of half-width, RGB) pairs and is
interpolated, so every size keeps the same look.
"""

import os
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:
    print("Pillow is required: python3 -m pip install pillow", file=sys.stderr)
    sys.exit(1)

# (fraction of half-width, (R, G, B)) — sampled from the original icon.
PROFILE = [
    (0.00000, (255, 45, 85)),
    (0.03125, (255, 45, 85)),
    (0.06250, (255, 45, 85)),
    (0.09375, (255, 45, 85)),
    (0.12500, (255, 45, 85)),
    (0.15625, (255, 45, 85)),
    (0.18750, (236, 41, 78)),
    (0.21875, (208, 36, 69)),
    (0.25000, (184, 32, 61)),
    (0.28125, (166, 29, 55)),
    (0.31250, (156, 27, 52)),
    (0.34375, (146, 25, 48)),
    (0.37500, (136, 24, 45)),
    (0.40625, (125, 22, 41)),
    (0.43750, (115, 20, 38)),
    (0.46875, (104, 18, 34)),
    (0.50000, (94, 16, 31)),
    (0.53125, (85, 15, 28)),
    (0.56250, (76, 13, 25)),
    (0.59375, (67, 11, 22)),
    (0.62500, (59, 10, 19)),
    (0.65625, (52, 9, 17)),
    (0.68750, (45, 8, 15)),
    (0.71875, (39, 6, 13)),
    (0.75000, (33, 5, 11)),
    (0.78125, (28, 5, 9)),
    (0.81250, (24, 4, 8)),
    (0.84375, (20, 3, 6)),
    (0.87500, (17, 3, 5)),
    (0.90625, (14, 2, 4)),
    (0.93750, (11, 2, 3)),
    (0.96875, (9, 1, 3)),
    (1.00000, (0, 0, 0)),
]

# (filename, pixel size)
ICONS = [
    ("icon-40.png", 40),
    ("icon-58.png", 58),
    ("icon-60.png", 60),
    ("icon-80.png", 80),
    ("icon-87.png", 87),
    ("icon-120-2x.png", 120),
    ("icon-120-3x.png", 120),
    ("icon-180.png", 180),
    ("icon-1024.png", 1024),
]

STEPS = 160  # interpolated rings, outermost first


def color_at(frac):
    """Linear interpolation of the glow profile at a fractional radius."""
    if frac <= PROFILE[0][0]:
        return PROFILE[0][1]
    for (f0, c0), (f1, c1) in zip(PROFILE, PROFILE[1:]):
        if f0 <= frac <= f1:
            t = 0.0 if f1 == f0 else (frac - f0) / (f1 - f0)
            return tuple(round(c0[i] + (c1[i] - c0[i]) * t) for i in range(3))
    return PROFILE[-1][1]


def make_icon(size):
    img = Image.new("RGB", (size, size), (0, 0, 0))
    draw = ImageDraw.Draw(img)
    half = size / 2.0
    for i in range(STEPS, -1, -1):
        frac = i / STEPS
        r = frac * half
        color = color_at(frac)
        draw.ellipse(
            [half - r, half - r, half + r, half + r],
            fill=color,
        )
    return img


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out_dir = os.path.join(
        root, "UGGlow", "Assets.xcassets", "AppIcon.appiconset"
    )
    os.makedirs(out_dir, exist_ok=True)
    for filename, size in ICONS:
        path = os.path.join(out_dir, filename)
        make_icon(size).save(path, "PNG")
        print(f"wrote {path} ({size}x{size})")


if __name__ == "__main__":
    main()
