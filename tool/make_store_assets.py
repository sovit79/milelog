"""Generates the Play Store feature graphic and a placeholder app icon.

    uv run --with pillow python tool/make_store_assets.py

Fonts come from the Flutter SDK cache so the lettering matches the app.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FONT_DIR = Path(r"C:\dev\flutter\bin\cache\artifacts\material_fonts")
OUT = Path("store")
INK = (7, 11, 15)
SURFACE = (17, 26, 33)
ACCENT = (25, 195, 125)
ACCENT_DIM = (14, 61, 44)
TEXT = (242, 246, 248)
MUTED = (155, 176, 191)
LINE = (36, 49, 59)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_DIR / name), size)


def feature_graphic() -> Path:
    w, h = 1024, 500
    img = Image.new("RGB", (w, h), INK)
    d = ImageDraw.Draw(img)

    # accent bar behind the text block
    d.rectangle((64, 96, 70, 404), fill=ACCENT)

    d.text((100, 100), "MileLog", font=font("roboto-black.ttf", 84), fill=TEXT)
    d.text(
        (104, 206),
        "Automatic mileage log for work drives",
        font=font("roboto-medium.ttf", 33),
        fill=MUTED,
    )
    d.text(
        (104, 262),
        "Records itself  ·  Swipe to classify  ·  IRS-ready PDF",
        font=font("roboto-regular.ttf", 26),
        fill=TEXT,
    )

    # No price on the banner: prices change, regions differ, and store policy is
    # unfriendly to hard-coded amounts.
    d.rounded_rectangle((104, 330, 452, 390), radius=30, fill=ACCENT_DIM, outline=ACCENT, width=2)
    d.text(
        (134, 345),
        "No ads  ·  No upsells",
        font=font("roboto-bold.ttf", 28),
        fill=ACCENT,
    )

    # Right side: the one number the product is about, set large and quiet.
    d.text((700, 118), "76", font=font("roboto-black.ttf", 168), fill=ACCENT)
    d.text(
        (700, 306),
        "cents a mile, 2026",
        font=font("roboto-medium.ttf", 30),
        fill=MUTED,
    )

    path = OUT / "feature-graphic-1024x500.png"
    img.save(path)
    return path


def app_icon() -> Path:
    """Placeholder. The brand mark is the owner's call; this is a clean road
    that still reads at 48 px, not a final identity."""
    size = 512
    img = Image.new("RGB", (size, size), INK)
    d = ImageDraw.Draw(img)

    d.rounded_rectangle((0, 0, size - 1, size - 1), radius=112, fill=SURFACE)
    d.rounded_rectangle((0, 0, size - 1, size - 1), radius=112, outline=LINE, width=4)

    top_y, bottom_y = 118, 412
    centre_x = size // 2
    d.polygon(
        [
            (centre_x - 34, top_y),
            (centre_x + 34, top_y),
            (centre_x + 128, bottom_y),
            (centre_x - 128, bottom_y),
        ],
        fill=ACCENT,
    )

    # Perspective dashes: shorter and tighter toward the horizon.
    for i in range(6):
        t0 = i / 6
        t1 = t0 + 0.09
        y0 = top_y + (bottom_y - top_y) * t0
        y1 = top_y + (bottom_y - top_y) * t1
        w0 = 6 + 14 * t0
        w1 = 6 + 14 * t1
        d.polygon(
            [
                (centre_x - w0 / 2, y0),
                (centre_x + w0 / 2, y0),
                (centre_x + w1 / 2, y1),
                (centre_x - w1 / 2, y1),
            ],
            fill=INK,
        )

    path = OUT / "app-icon-512.png"
    img.save(path)
    return path


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for p in (feature_graphic(), app_icon()):
        print("wrote", p, Image.open(p).size)
