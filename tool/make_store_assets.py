"""Store art + launcher icons drawn from the same geometry as the app's mark.

    uv run --with pillow python tool/make_store_assets.py

Outputs
  store/app-icon-512.png              512x512 Play icon
  store/feature-graphic-1024x500.png  Play feature graphic
  android/.../mipmap-*/ic_launcher.png launcher icons (48..192)
  android/.../drawable/ic_launcher_foreground.png  adaptive foreground
"""

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT_DIR = Path(r"C:\dev\flutter\bin\cache\artifacts\material_fonts")
ROOT = Path(__file__).resolve().parent.parent
STORE = ROOT / "store"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
SHOT = STORE / "video-frames" / "10_home.png"

INK = (7, 11, 15)
SURFACE_HIGH = (26, 36, 45)
ACCENT = (25, 195, 125)
ACCENT_DIM = (14, 61, 44)
TEXT = (242, 246, 248)
MUTED = (155, 176, 191)
LINE = (36, 49, 59)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_DIR / name), size)


def _bezier(p0, c1, c2, p3, steps=28):
    pts = []
    for i in range(steps + 1):
        t = i / steps
        mt = 1 - t
        pts.append(
            (
                mt**3 * p0[0] + 3 * mt * mt * t * c1[0] + 3 * mt * t * t * c2[0] + t**3 * p3[0],
                mt**3 * p0[1] + 3 * mt * mt * t * c1[1] + 3 * mt * t * t * c2[1] + t**3 * p3[1],
            )
        )
    return pts


def draw_mark(img, box, *, radius_ratio=0.29, border=True):
    """Route with a start dot and an arrowhead, matching lib/core/brand.dart.

    A perspective road read as the letter A at icon size; one bold stroke does
    not depend on thin lane dashes to survive a 48 px launcher.
    """
    x0, y0, x1, y1 = box
    w, h = int(x1 - x0), int(y1 - y0)
    tile = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    td = ImageDraw.Draw(tile)
    r = int(min(w, h) * radius_ratio)

    grad = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for i in range(h):
        t = i / max(h - 1, 1)
        gd.line(
            [(0, i), (w, i)],
            fill=(
                int(22 + (9 - 22) * t),
                int(48 + (18 - 48) * t),
                int(58 + (25 - 58) * t),
                255,
            ),
        )
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius=r, fill=255)
    tile.paste(grad, (0, 0), mask)

    p0 = (w * 0.26, h * 0.80)
    c1 = (w * 0.62, h * 0.74)
    c2 = (w * 0.34, h * 0.36)
    p3 = (w * 0.63, h * 0.33)
    pts = _bezier(p0, c1, c2, p3)
    width = max(2, int(w * 0.135))
    for a, b in zip(pts, pts[1:]):
        td.line([a, b], fill=(*ACCENT, 255), width=width)
    for pt in pts:
        rr = width / 2
        td.ellipse((pt[0] - rr, pt[1] - rr, pt[0] + rr, pt[1] + rr), fill=(*ACCENT, 255))

    # start dot
    sr = w * 0.085
    td.ellipse((p0[0] - sr, p0[1] - sr, p0[0] + sr, p0[1] + sr), fill=(*ACCENT, 255))

    # arrowhead along the end tangent, drawn at the true tip
    tx, ty = 0.86, -0.51
    norm = (tx * tx + ty * ty) ** 0.5
    dx, dy = tx / norm, ty / norm
    nx, ny = -dy, dx
    tip = (w * 0.72, h * 0.30)
    base = (tip[0] - dx * w * 0.26, tip[1] - dy * w * 0.26)
    td.polygon(
        [
            tip,
            (base[0] + nx * w * 0.155, base[1] + ny * w * 0.155),
            (base[0] - nx * w * 0.155, base[1] - ny * w * 0.155),
        ],
        fill=(*ACCENT, 255),
    )

    if border:
        td.rounded_rectangle(
            (1, 1, w - 2, h - 2),
            radius=r,
            outline=(*ACCENT, 120),
            width=max(2, int(w * 0.012)),
        )

    img.alpha_composite(tile, (int(x0), int(y0)))


def app_icon(size: int = 512) -> Path:
    img = Image.new("RGBA", (size, size), (*INK, 255))
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pad = int(size * 0.06)
    ImageDraw.Draw(glow).rounded_rectangle(
        (pad, pad, size - pad, size - pad), radius=int(size * 0.26), fill=(*ACCENT, 80)
    )
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(size * 0.055)))
    draw_mark(img, (pad, pad, size - pad, size - pad), radius_ratio=0.26)
    path = STORE / "app-icon-512.png"
    img.convert("RGB").save(path)
    return path


def launcher_icons():
    written = []
    for folder, px in (
        ("mipmap-mdpi", 48),
        ("mipmap-hdpi", 72),
        ("mipmap-xhdpi", 96),
        ("mipmap-xxhdpi", 144),
        ("mipmap-xxxhdpi", 192),
    ):
        img = Image.new("RGBA", (px, px), (*INK, 255))
        draw_mark(img, (0, 0, px, px), radius_ratio=0.0, border=False)
        out = RES / folder / "ic_launcher.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        img.save(out)
        written.append(out)

    fg_px = 432
    fg = Image.new("RGBA", (fg_px, fg_px), (0, 0, 0, 0))
    inner = int(fg_px * 0.58)
    off = (fg_px - inner) // 2
    draw_mark(fg, (off, off, off + inner, off + inner), radius_ratio=0.28, border=False)
    fg_dir = RES / "drawable"
    fg_dir.mkdir(parents=True, exist_ok=True)
    fg_path = fg_dir / "ic_launcher_foreground.png"
    fg.save(fg_path)
    written.append(fg_path)

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
"""
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (anydpi / name).write_text(xml, encoding="utf-8")
        written.append(anydpi / name)

    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    colors = values / "ic_launcher_background.xml"
    colors.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <color name="ic_launcher_background">#070B0F</color>\n</resources>\n',
        encoding="utf-8",
    )
    written.append(colors)
    return written


def _round_paste(base, card, xy, radius):
    mask = Image.new("L", card.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, card.size[0], card.size[1]), radius=radius, fill=255)
    base.paste(card, xy, mask)


def feature_graphic() -> Path:
    w, h = 1024, 500
    img = Image.new("RGBA", (w, h), (*INK, 255))

    # radial glow behind the phone
    glow = Image.new("RGBA", (w, h), (*INK, 255))
    gd = ImageDraw.Draw(glow)
    for i in range(30, 0, -1):
        a = i / 30
        gd.ellipse(
            (770 - 250 * a, 250 - 250 * a, 770 + 250 * a, 250 + 250 * a),
            fill=(
                int(7 + 20 * (1 - a)),
                int(11 + 48 * (1 - a)),
                int(15 + 34 * (1 - a)),
                255,
            ),
        )
    img = Image.blend(img, glow.filter(ImageFilter.GaussianBlur(24)), 0.92)
    d = ImageDraw.Draw(img)

    # dashed route behind the copy
    pts = []
    for i in range(140):
        t = i / 139
        pts.append((36 + 470 * t, 476 - 120 * math.sin(t * math.pi * 0.9) - 70 * t))
    for i in range(0, len(pts) - 1, 2):
        d.line([pts[i], pts[i + 1]], fill=(17, 62, 47), width=3)

    draw_mark(img, (48, 50, 102, 104), radius_ratio=0.28)
    d.text((116, 54), "MileLog", font=font("roboto-black.ttf", 40), fill=TEXT)
    d.text(
        (48, 132),
        "Automatic mileage log\nfor work drives",
        font=font("roboto-black.ttf", 50),
        fill=TEXT,
        spacing=10,
    )
    d.text(
        (50, 276),
        "Records itself  ·  Swipe to classify  ·  IRS-ready PDF",
        font=font("roboto-regular.ttf", 21),
        fill=MUTED,
    )
    d.rounded_rectangle((48, 330, 356, 386), radius=28, fill=ACCENT_DIM, outline=ACCENT, width=2)
    d.text((78, 346), "No ads  ·  No upsells", font=font("roboto-bold.ttf", 24), fill=ACCENT)

    if SHOT.exists():
        shot = Image.open(SHOT).convert("RGB")
        ph_h = 424
        ph_w = int(shot.width * ph_h / shot.height)
        shot = shot.resize((ph_w, ph_h), Image.Resampling.LANCZOS)
        bezel = Image.new("RGB", (ph_w + 18, ph_h + 18), (34, 47, 57))
        _round_paste(bezel, shot, (9, 9), 24)
        _round_paste(img, bezel, (712, 38), 32)
        d.rounded_rectangle(
            (711, 37, 711 + ph_w + 19, 37 + ph_h + 19), radius=32, outline=LINE, width=2
        )

    path = STORE / "feature-graphic-1024x500.png"
    img.convert("RGB").save(path)
    return path


if __name__ == "__main__":
    STORE.mkdir(parents=True, exist_ok=True)
    print("icon", app_icon(), Image.open(STORE / "app-icon-512.png").size)
    for p in launcher_icons():
        print("launcher", p.relative_to(ROOT))
    print("graphic", feature_graphic(), Image.open(STORE / "feature-graphic-1024x500.png").size)
