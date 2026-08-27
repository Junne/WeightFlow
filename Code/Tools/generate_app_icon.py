"""Generate the WeightFlow app icon.

1024×1024 PNG. iOS 17+ auto-scales from a single 1024 universal source,
so one image is enough for the asset catalog's `AppIcon.appiconset`.

Design:
- Vertical green gradient (matches `Color.wfGreen` → `Color.wfGreenDeep`)
- White chart line trending down (represents weight-loss progress)
- Highlighted "current" dot at the line endpoint
- Subtle inner highlight for premium feel
- No rounded corners — iOS applies its own squircle mask
"""
from __future__ import annotations
import math
from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024

# Brand palette — mirrors Color+Theme.swift
GREEN_LIGHT = (52, 199, 89)       # #34C759
GREEN_DEEP = (40, 167, 69)         # #28A745
GREEN_BRIGHT_TOP = (120, 230, 140)  # subtle top highlight
WHITE = (255, 255, 255)


def lerp(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def fill_gradient(img: Image.Image, top: tuple[int, int, int], bottom: tuple[int, int, int]) -> None:
    """Vertical gradient by painting one row per pixel (fast for 1024×1024)."""
    px = img.load()
    w, h = img.size
    for y in range(h):
        t = y / max(1, h - 1)
        c = lerp(top, bottom, t)
        for x in range(w):
            px[x, y] = c + (255,)  # RGBA


def add_top_highlight(img: Image.Image) -> None:
    """Subtle radial bright spot near the top — gives the icon depth."""
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    cx, cy = SIZE * 0.30, SIZE * 0.15
    for r in range(int(SIZE * 0.55), 0, -8):
        alpha = max(0, int(70 * (1 - r / (SIZE * 0.55))))
        draw.ellipse(
            [cx - r, cy - r * 0.6, cx + r, cy + r * 0.6],
            fill=(255, 255, 255, alpha),
        )
    img.alpha_composite(overlay)


def draw_chart_line(img: Image.Image) -> None:
    """Smooth curve trending down — represents weight-loss progress."""
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    # 5 sample points, top-left → bottom-right (weight going down)
    # All coords in [0..SIZE]
    pts = [
        (180, 360),
        (320, 320),
        (480, 420),
        (640, 480),
        (820, 600),
    ]

    # Stroke shadow for depth
    for offset in range(8, 0, -2):
        alpha = int(30 * (1 - offset / 8))
        shadow_pts = [(x + offset, y + offset) for x, y in pts]
        draw.line(shadow_pts, fill=(0, 80, 30, alpha), width=44, joint="curve")

    # Main white line — use a series of thick cubic Beziers between points
    # for the smooth look. PIL's line with joint="curve" gives a decent
    # Catmull-Rom-like smoothing.
    draw.line(pts, fill=WHITE + (245,), width=44, joint="curve")

    # Data point dots (small) along the line
    for x, y in pts:
        draw.ellipse([x - 14, y - 14, x + 14, y + 14], fill=WHITE)
        draw.ellipse([x - 8, y - 8, x + 8, y + 8], fill=(40, 167, 69))

    # Highlight "current" dot at the last point — bigger, with green ring
    cx, cy = pts[-1]
    draw.ellipse([cx - 36, cy - 36, cx + 36, cy + 36],
                 fill=(255, 255, 255, 255))
    draw.ellipse([cx - 26, cy - 26, cx + 26, cy + 26],
                 fill=GREEN_LIGHT + (255,))
    draw.ellipse([cx - 12, cy - 12, cx + 12, cy + 12],
                 fill=(255, 255, 255, 255))

    img.alpha_composite(overlay)


def main() -> None:
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))

    # 1. Background gradient
    fill_gradient(img, GREEN_LIGHT, GREEN_DEEP)

    # 2. Top highlight (depth)
    add_top_highlight(img)

    # 3. Chart line
    draw_chart_line(img)

    # Save
    out = "/Users/junne/Documents/AI/Programming/WeightFlow/Code/WeightFlow/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
    img.save(out, "PNG", optimize=True)
    print(f"Saved {SIZE}x{SIZE} → {out}")


if __name__ == "__main__":
    main()