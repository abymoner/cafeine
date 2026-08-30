#!/usr/bin/env python3
"""Generate a coffee-cup app icon (black cup + saucer on white) as PNGs for an .icns."""
import os
from PIL import Image, ImageDraw

SIZES = [16, 32, 64, 128, 256, 512, 1024]
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", ".build", "icon-assets")
BLACK = (0, 0, 0)
WHITE = (255, 255, 255)


def draw(size):
    t = size / 1024.0

    img = Image.new("RGBA", (size, size), WHITE)
    d = ImageDraw.Draw(img)

    # Saucer: wide flat ellipse under the cup.
    saucer = (round(236 * t), round(700 * t), round(788 * t), round(764 * t))
    d.ellipse(saucer, fill=BLACK)

    # Cup body: rounded rectangle.
    cup = (round(316 * t), round(352 * t), round(712 * t), round(660 * t))
    d.rounded_rectangle(cup, radius=round(46 * t), fill=BLACK)

    # Handle: ring on the right side. Outer black ellipse ...
    handle_outer = (round(724 * t), round(452 * t), round(832 * t), round(614 * t))
    d.ellipse(handle_outer, fill=BLACK)
    # ... hollowed out with the background color to form a loop.
    handle_inner = (round(748 * t), round(482 * t), round(808 * t), round(584 * t))
    d.ellipse(handle_inner, fill=WHITE)

    return img


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    for s in SIZES:
        draw(s).save(os.path.join(OUT_DIR, f"icon{s}.png"))
    print("wrote", ", ".join(f"icon{SIZES[i]}.png" for i in range(len(SIZES))))


if __name__ == "__main__":
    main()
