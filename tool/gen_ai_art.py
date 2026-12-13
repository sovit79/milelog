"""Generate MileLog art via the Alibaba token-plan endpoint.

Key is read from the Hermes .env in-process; never printed.
Output: store/ai/*.png (2048x2048), then center-cropped derivatives.
"""

import base64
import io
import json
import os
import time
import pathlib
import re
import urllib.request

from PIL import Image

ENV = pathlib.Path(os.environ["LOCALAPPDATA"]) / "hermes" / ".env"
BASE = "https://token-plan.ap-southeast-1.maas.aliyuncs.com/compatible-mode/v1"
OUT = pathlib.Path("store/ai")
OUT.mkdir(parents=True, exist_ok=True)


def api_key() -> str:
    for line in ENV.read_text(encoding="utf-8", errors="ignore").splitlines():
        if line.startswith("ALIBABA_TOKEN_PLAN_API_KEY="):
            return line.split("=", 1)[1].strip().strip('"')
    raise SystemExit("no key")


def generate(slug: str, prompt: str, model: str = "wan2.7-image") -> pathlib.Path:
    body = json.dumps(
        {"model": model, "messages": [{"role": "user", "content": [{"type": "text", "text": prompt}]}]}
    ).encode()
    req = urllib.request.Request(
        f"{BASE}/chat/completions",
        data=body,
        headers={"Authorization": f"Bearer {api_key()}", "Content-Type": "application/json"},
    )
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=300) as r:
                data = json.loads(r.read())
            break
        except urllib.error.HTTPError as e:
            if e.code != 429 or attempt == 4:
                raise
            wait = 30 * (attempt + 1)
            print(f"{slug}: 429, waiting {wait}s")
            time.sleep(wait)

    content = data["output"]["choices"][0]["message"]["content"]
    part = content[0] if isinstance(content, list) else content
    url = part.get("image") if isinstance(part, dict) else None
    if not url:
        raise SystemExit(f"{slug}: no image in {str(data)[:400]}")

    with urllib.request.urlopen(url, timeout=300) as r:
        raw = r.read()
    path = OUT / f"{slug}.png"
    if "base64" in url[:30]:
        path.write_bytes(base64.b64decode(url.split(",", 1)[1]))
    else:
        path.write_bytes(raw)
    return path


PROMPTS = {
    "hero-road": (
        "Minimal flat illustration for a dark mobile app screen. A single road curving "
        "away from the viewer into the distance at night, drawn with one continuous "
        "mint-green glowing line, faint dashed centre line, deep navy-black background "
        "with a soft radial glow behind the horizon. No cars, no text, no watermark, "
        "no logos, no people. Lots of empty dark space at the top. Centered, "
        "symmetric, poster-like, very restrained."
    ),
    "dash-phone": (
        "Photograph, dusk. A smartphone mounted on a car dashboard, screen dark, city "
        "street and traffic lights bokeh through the windscreen, cool teal and mint "
        "colour grade, shallow depth of field, cinematic, no text on the screen, "
        "no logos, no visible brand names. Subject in the right third, dark empty "
        "space on the left."
    ),
    "map-lines": (
        "Abstract dark background made of thin topographic contour lines and a few "
        "straight street-grid lines, very dark navy base, a single mint-green accent "
        "line glowing softly, wide horizontal banner composition, no text, no "
        "watermark, no objects, minimal, subtle, high contrast dark."
    ),
}


if __name__ == "__main__":
    for slug, prompt in PROMPTS.items():
        p = generate(slug, prompt)
        im = Image.open(p)
        print(slug, im.size)


def crops() -> None:
    """16:9 banner and 9:16 story crops from the square renders."""
    for slug in PROMPTS:
        src = OUT / f"{slug}.png"
        if not src.exists():
            continue
        im = Image.open(src)
        w, h = im.size
        for name, ratio in (("169", 16 / 9), ("916", 9 / 16), ("11", 1.0)):
            if ratio >= 1:
                ch = int(w / ratio)
                box = (0, (h - ch) // 2, w, (h - ch) // 2 + ch)
            else:
                cw = int(h * ratio)
                box = ((w - cw) // 2, 0, (w - cw) // 2 + cw, h)
            im.resize((1600, int(1600 / ratio)) if ratio >= 1 else (int(1600 * ratio), 1600),
                      Image.Resampling.LANCZOS).save(OUT / f"{slug}-{name}.png")
    print("crops done")
