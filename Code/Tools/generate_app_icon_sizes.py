"""Resize the master AppIcon.png down to every required iOS app icon size.

Generates a complete `AppIcon.appiconset` set so the icon looks crisp on
every device (iPhone, iPad, iPad Pro, Spotlight, Notification, Settings).
"""
from __future__ import annotations
from pathlib import Path
from PIL import Image

ICONSET = Path(
    "/Users/junne/Documents/AI/Programming/WeightFlow/Code/WeightFlow/"
    "Assets.xcassets/AppIcon.appiconset"
)
MASTER = ICONSET / "AppIcon.png"

# (filename, pixel size, idiom, size-string in Contents.json)
SIZES = [
    ("AppIcon-20@2x.png",   40,  "iphone",          "20x20"),
    ("AppIcon-20@3x.png",   60,  "iphone",          "20x20"),
    ("AppIcon-29@2x.png",   58,  "iphone",          "29x29"),
    ("AppIcon-29@3x.png",   87,  "iphone",          "29x29"),
    ("AppIcon-40@2x.png",   80,  "iphone",          "40x40"),
    ("AppIcon-40@3x.png",  120,  "iphone",          "40x40"),
    ("AppIcon-60@2x.png",  120,  "iphone",          "60x60"),
    ("AppIcon-60@3x.png",  180,  "iphone",          "60x60"),
    ("AppIcon-76.png",      76,  "ipad",            "76x76"),
    ("AppIcon-76@2x.png",  152,  "ipad",            "76x76"),
    ("AppIcon-83.5@2x.png",167,  "ipad",            "83.5x83.5"),
    ("AppIcon-1024.png",  1024,  "ios-marketing",   "1024x1024"),
]


def main() -> None:
    master = Image.open(MASTER)
    for filename, size, idiom, size_str in SIZES:
        out = ICONSET / filename
        # LANCZOS is the high-quality downscale filter
        resized = master.resize((size, size), Image.LANCZOS)
        resized.save(out, "PNG", optimize=True)
        print(f"  {filename:30s} {size} x {size}")
    print(f"Wrote {len(SIZES)} icons to {ICONSET}")


if __name__ == "__main__":
    main()