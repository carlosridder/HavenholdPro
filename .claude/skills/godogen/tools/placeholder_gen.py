#!/usr/bin/env python3
"""Generate placeholder PNGs with colored blocks and text labels.

Pure standard library fallback for environments without Pillow.
With Pillow: renders smooth text. Without Pillow: renders a 5x7 pixel font.

Usage:
    python placeholder_gen.py --size 128x128 --bg "#ff6b6b" --label "PLAYER" -o assets/img/player.png
    python placeholder_gen.py --size 1920x1080 --bg "#4ecdc4" --label "BG_FOREST" -o assets/img/forest_bg.png
"""

import argparse
import struct
import sys
import zlib
from pathlib import Path

# 5x7 pixel font (uppercase letters, digits, and a few symbols)
# Each string is 7 rows of 5 bits ('#' = pixel, '.' = empty)
_FONT = {
    "A": [".##..", "#..#.", "#..#.", "####.", "#..#.", "#..#.", "#..#."],
    "B": ["###..", "#..#.", "###..", "#..#.", "#..#.", "#..#.", "###.."],
    "C": [".##..", "#..#.", "#....", "#....", "#....", "#..#.", ".##.."],
    "D": ["###..", "#..#.", "#..#.", "#..#.", "#..#.", "#..#.", "###.."],
    "E": ["####.", "#....", "###..", "#....", "#....", "#....", "####."],
    "F": ["####.", "#....", "###..", "#....", "#....", "#....", "#...."],
    "G": [".##..", "#..#.", "#....", "#.##.", "#..#.", "#..#.", ".##.."],
    "H": ["#..#.", "#..#.", "#..#.", "####.", "#..#.", "#..#.", "#..#."],
    "I": ["###..", ".#...", ".#...", ".#...", ".#...", ".#...", "###.."],
    "J": ["..##.", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
    "K": ["#..#.", "#.#..", "##...", "##...", "#.#..", "#.#..", "#..#."],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "####."],
    "M": ["#...#", "##.##", "#.#.#", "#...#", "#...#", "#...#", "#...#"],
    "N": ["#..#.", "##.#.", "##.#.", "#.##.", "#.##.", "#..#.", "#..#."],
    "O": [".##..", "#..#.", "#..#.", "#..#.", "#..#.", "#..#.", ".##.."],
    "P": ["###..", "#..#.", "#..#.", "###..", "#....", "#....", "#...."],
    "Q": [".##..", "#..#.", "#..#.", "#..#.", "#.##.", "#.#..", ".###."],
    "R": ["###..", "#..#.", "#..#.", "###..", "#.#..", "#..#.", "#..#."],
    "S": [".###.", "#....", "#....", ".##..", "...#.", "...#.", "###.."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#..#.", "#..#.", "#..#.", "#..#.", "#..#.", "#..#.", ".##.."],
    "V": ["#..#.", "#..#.", "#..#.", "#..#.", "#..#.", ".##..", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
    "X": ["#..#.", "#..#.", ".##..", ".##..", "#..#.", "#..#.", "#..#."],
    "Y": ["#..#.", "#..#.", "#..#.", ".##..", ".#...", ".#...", ".#..."],
    "Z": ["####.", "...#.", "..#..", ".#...", "#....", "#....", "####."],
    "0": [".##..", "#..#.", "#..#.", "#..#.", "#..#.", "#..#.", ".##.."],
    "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", "###.."],
    "2": [".##..", "#..#.", "...#.", "..#..", ".#...", "#....", "####."],
    "3": [".##..", "#..#.", "...#.", ".##..", "...#.", "#..#.", ".##.."],
    "4": ["#..#.", "#..#.", "#..#.", "####.", "...#.", "...#.", "...#."],
    "5": ["####.", "#....", "###..", "...#.", "...#.", "#..#.", ".##.."],
    "6": [".##..", "#..#.", "#....", "###..", "#..#.", "#..#.", ".##.."],
    "7": ["####.", "...#.", "..#..", ".#...", ".#...", ".#...", ".#..."],
    "8": [".##..", "#..#.", "#..#.", ".##..", "#..#.", "#..#.", ".##.."],
    "9": [".##..", "#..#.", "#..#.", ".###.", "...#.", "#..#.", ".##.."],
    "_": [".....", ".....", ".....", ".....", ".....", ".....", "#####"],
    "-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
    " ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
}


def _hex_to_rgb(hex_str: str) -> tuple[int, int, int]:
    h = hex_str.lstrip("#")
    if len(h) == 3:
        h = "".join([c * 2 for c in h])
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def _write_png(path: Path, width: int, height: int, pixels: list[tuple[int, int, int]]) -> None:
    """Raw RGB -> PNG using zlib/struct only."""
    row_size = (width * 3 + 3) & ~3
    raw = bytearray()
    for y in range(height):
        row = bytearray([0])  # filter byte
        for x in range(width):
            idx = y * width + x
            row += bytes(pixels[idx])
        padding = row_size - len(row)
        if padding > 0:
            row += b"\x00" * padding
        raw += row

    compressed = zlib.compress(bytes(raw))

    def chunk(ctype: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + ctype + data + struct.pack(">I", zlib.crc32(ctype + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    header = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    path.write_bytes(header)


def _draw_text_on_pixels(
    pixels: list[tuple[int, int, int]],
    width: int,
    text: str,
    fg: tuple[int, int, int],
    bg: tuple[int, int, int] | None = None,
    y_offset: int = 0,
    x_offset: int | None = None,
) -> None:
    text = text.upper()
    glyph_w = 5
    glyph_h = 7
    spacing = 1
    total_w = len(text) * glyph_w + max(0, len(text) - 1) * spacing
    if x_offset is None:
        x_offset = (width - total_w) // 2
    for i, ch in enumerate(text):
        glyph = _FONT.get(ch, _FONT.get(" ", _FONT["?"] if "?" in _FONT else ["....."] * 7))
        gx = x_offset + i * (glyph_w + spacing)
        for row_idx, row in enumerate(glyph):
            gy = y_offset + row_idx
            if gy < 0:
                continue
            for col_idx, pixel in enumerate(row):
                if pixel == "#":
                    px = gx + col_idx
                    if 0 <= px < width and 0 <= gy < len(pixels) // width:
                        pixels[gy * width + px] = fg


def _generate_fallback(path: Path, width: int, height: int, bg_hex: str, label: str) -> None:
    bg = _hex_to_rgb(bg_hex)
    # Make text color high-contrast: use slightly darker shade or black/white
    luminance = 0.299 * bg[0] + 0.587 * bg[1] + 0.114 * bg[2]
    fg = (255, 255, 255) if luminance < 128 else (0, 0, 0)
    pixels = [bg] * (width * height)
    # Draw a border
    for x in range(width):
        pixels[x] = fg
        pixels[(height - 1) * width + x] = fg
    for y in range(height):
        pixels[y * width] = fg
        pixels[y * width + (width - 1)] = fg

    # Draw label (pixel font), center vertically around mid-height
    glyph_h = 7
    if label:
        y_start = max(2, (height - glyph_h) // 2)
        _draw_text_on_pixels(pixels, width, label, fg, y_offset=y_start)

    _write_png(path, width, height, pixels)


def _generate_with_pil(path: Path, width: int, height: int, bg_hex: str, label: str) -> None:
    from PIL import Image, ImageDraw, ImageFont

    img = Image.new("RGB", (width, height), color=bg_hex)
    draw = ImageDraw.Draw(img)
    # Border
    draw.rectangle([0, 0, width - 1, height - 1], outline=("white" if ImageDraw.Draw.getrgb(bg_hex) < (128, 128, 128) else "black"))
    if label:
        # Try to find a usable font; fall back to default if none available
        font = None
        for font_path in [
            "C:/Windows/Fonts/arial.ttf",
            "C:/Windows/Fonts/segoeui.ttf",
            "C:/Windows/Fonts/calibri.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
            "/System/Library/Fonts/Helvetica.ttc",
        ]:
            try:
                font = ImageFont.truetype(font_path, max(12, min(height // 4, width // len(label))))
                break
            except Exception:
                pass
        if font is None:
            font = ImageFont.load_default()
        bbox = draw.textbbox((0, 0), label, font=font)
        text_w = bbox[2] - bbox[0]
        text_h = bbox[3] - bbox[1]
        x = (width - text_w) // 2
        y = (height - text_h) // 2
        # Contrast color
        rgb = ImageDraw.Draw.getrgb(bg_hex)
        luminance = 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2]
        text_color = "white" if luminance < 128 else "black"
        draw.text((x, y), label, fill=text_color, font=font)
    img.save(path, "PNG")


def generate_placeholder(path: Path, width: int, height: int, bg_hex: str, label: str) -> None:
    try:
        _generate_with_pil(path, width, height, bg_hex, label)
    except Exception:
        _generate_fallback(path, width, height, bg_hex, label)


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate placeholder PNGs with colored blocks and text labels.")
    parser.add_argument("--size", required=True, help="Size in WIDTHxHEIGHT (e.g., 128x128)")
    parser.add_argument("--bg", required=True, help="Background color in hex (e.g., #ff6b6b)")
    parser.add_argument("--label", default="", help="Text label to draw in the center")
    parser.add_argument("-o", "--output", dest="output", required=True, help="Output PNG path")
    args = parser.parse_args()

    try:
        w_str, h_str = args.size.lower().split("x")
        width, height = int(w_str), int(h_str)
    except ValueError:
        print("Error: --size must be in WIDTHxHEIGHT format (e.g., 128x128)", file=sys.stderr)
        sys.exit(1)

    if width <= 0 or height <= 0:
        print("Error: width and height must be positive", file=sys.stderr)
        sys.exit(1)

    out_path = Path(args.output)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    generate_placeholder(out_path, width, height, args.bg, args.label)
    print(f"Generated: {out_path} ({width}x{height}, bg={args.bg}, label={args.label!r})")


if __name__ == "__main__":
    main()
