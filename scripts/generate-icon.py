#!/usr/bin/env python3
import sys, os

def main():
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} <input_logo> <output_png>")
        sys.exit(1)
    src, dst = sys.argv[1], sys.argv[2]
    try:
        from PyQt6.QtGui import QImage
        img = QImage(src).convertToFormat(QImage.Format.Format_RGBA8888)
        img.invertPixels(QImage.InvertMode.InvertRgb)
        for y in range(img.height()):
            for x in range(img.width()):
                c = img.pixelColor(x, y)
                if c.red() < 40 and c.green() < 40 and c.blue() < 40:
                    c.setAlpha(0)
                    img.setPixelColor(x, y, c)
        img.save(dst)
        print(f"[OK] Saved {dst} using PyQt6")
        return
    except ImportError:
        pass
    from PIL import Image
    im = Image.open(src).convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            r, g, b = 255 - r, 255 - g, 255 - b
            if r < 40 and g < 40 and b < 40:
                a = 0
            px[x, y] = (r, g, b, a)
    im.save(dst)
    print(f"[OK] Saved {dst} using Pillow")

if __name__ == "__main__":
    main()