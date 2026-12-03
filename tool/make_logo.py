#!/usr/bin/env python3
"""Draws the Osound logo and writes every bitmap that needs it.

The logo is an accent-green ring (the "O") around three white equalizer
bars, on the app's near-black background. The same geometry is used in:

  - lib/ui/splash/osound_logo.dart        (Flutter, drawn in code)
  - android/app/src/main/res/drawable/ic_osound_mark.xml (Android vector)

This script writes the bitmaps (requires Pillow: pip install pillow):

  - android/app/src/main/res/mipmap-*/ic_launcher.png  (legacy launcher icon)
  - ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png (iOS app icon)
  - ios/Runner/Assets.xcassets/LaunchImage.imageset/*.png (iOS launch screen)

Run from the repository root: python3 tool/make_logo.py
"""

import json
import os

from PIL import Image, ImageDraw

ACCENT = (0x2B, 0xD9, 0xA0, 255)
BACKGROUND = (0x0B, 0x0B, 0x0D, 255)
WHITE = (255, 255, 255, 255)

# Geometry on a 100 x 100 canvas (keep in sync with the Dart and XML files).
RING_RADIUS = 34
RING_STROKE = 10
BARS = [(38, 18), (50, 30), (62, 22)]  # (center x, height), centered on y=50
BAR_WIDTH = 7

SUPERSAMPLE = 4


def draw_mark(size, background=None, mark_scale=1.0):
    """Returns a size x size image. mark_scale: share of the canvas the
    100-unit mark occupies (1.0 = whole canvas)."""
    big = size * SUPERSAMPLE
    img = Image.new("RGBA", (big, big), background or (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    unit = big * mark_scale / 100.0
    offset = (big - 100 * unit) / 2

    def p(v):
        return offset + v * unit

    r_out = RING_RADIUS + RING_STROKE / 2
    r_in = RING_RADIUS - RING_STROKE / 2
    d.ellipse([p(50 - r_out), p(50 - r_out), p(50 + r_out), p(50 + r_out)], fill=ACCENT)
    d.ellipse([p(50 - r_in), p(50 - r_in), p(50 + r_in), p(50 + r_in)],
              fill=background or (0, 0, 0, 0))
    for x, h in BARS:
        d.rounded_rectangle(
            [p(x - BAR_WIDTH / 2), p(50 - h / 2 - BAR_WIDTH / 2),
             p(x + BAR_WIDTH / 2), p(50 + h / 2 + BAR_WIDTH / 2)],
            radius=BAR_WIDTH / 2 * unit, fill=WHITE)
    return img.resize((size, size), Image.LANCZOS)


def rounded_square(img, radius_ratio=0.22):
    """Rounded-corner mask (Android legacy icon)."""
    size = img.size[0]
    big = size * SUPERSAMPLE
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1],
                                           radius=big * radius_ratio, fill=255)
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (0, 0), mask.resize(img.size, Image.LANCZOS))
    return out


def main():
    # Android legacy launcher icons (Android 7; 8+ uses the adaptive icon).
    res = "android/app/src/main/res"
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96,
                        "xxhdpi": 144, "xxxhdpi": 192}.items():
        icon = rounded_square(draw_mark(px, BACKGROUND, 0.78))
        icon.save(f"{res}/mipmap-{density}/ic_launcher.png", optimize=True)

    # iOS app icon: opaque square (iOS rounds the corners itself).
    appicon = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    with open(f"{appicon}/Contents.json") as f:
        images = json.load(f)["images"]
    done = set()
    for entry in images:
        name = entry.get("filename")
        if not name or name in done:
            continue
        done.add(name)
        points = float(entry["size"].split("x")[0])
        scale = int(entry["scale"].rstrip("x"))
        px = round(points * scale)
        draw_mark(px, BACKGROUND, 0.78).convert("RGB").save(
            f"{appicon}/{name}", optimize=True)

    # iOS launch screen: the mark alone, 96 pt, transparent.
    launch = "ios/Runner/Assets.xcassets/LaunchImage.imageset"
    for suffix, scale in (("", 1), ("@2x", 2), ("@3x", 3)):
        draw_mark(96 * scale).save(f"{launch}/LaunchImage{suffix}.png", optimize=True)

    print("Logo written:", os.getcwd())


if __name__ == "__main__":
    main()
