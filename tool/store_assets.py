#!/usr/bin/env python3
"""Play store assets: generate and check (no Flutter needed, Pillow only).

Commands:
  generate            docs/store/icon_512.png (512x512, <=1024 KB) from
                      assets/branding/app_icon.png, and
                      docs/store/feature_graphic.png (1024x500, no alpha)
                      from the icon, the app name, the store short
                      description, and the current en home screenshot.
  install-screenshots copy build/store_screenshots/{en,ar}/*.png into
                      docs/store/screenshots/, converted to RGB (Play
                      rejects alpha in screenshots).
  check               verify every store asset against Play's limits:
                      icon 512x512 <=1024 KB, feature graphic 1024x500
                      without alpha, >=2 screenshots per locale at
                      1080x1920 without alpha. Exits non-zero on failure.

The feature graphic uses only existing material: the app icon, the app
name, the short description from docs/store/STORE_LISTING.md, and a real
screenshot. No people, no animals, light background only.
"""
import pathlib
import shutil
import sys
import textwrap

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
STORE = ROOT / "docs" / "store"
ICON_SRC = ROOT / "assets" / "branding" / "app_icon.png"
ICON_OUT = STORE / "icon_512.png"
FEATURE_OUT = STORE / "feature_graphic.png"
SHOTS = STORE / "screenshots"
MAX_ICON_BYTES = 1024 * 1024
SHORT_DESCRIPTION = ("Tasks, focus timer, calendar, notes and flashcards "
                     "in one private app.")


def font(size, weight=b"Bold"):
    f = ImageFont.truetype(str(ROOT / "assets" / "fonts" / "Manrope.ttf"), size)
    try:
        f.set_variation_by_name(weight)
    except Exception:
        pass
    return f


def rounded(img, radius):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, img.size[0] - 1, img.size[1] - 1], radius, fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def make_icon():
    icon = Image.open(ICON_SRC).convert("RGB").resize((512, 512), Image.LANCZOS)
    icon.save(ICON_OUT, optimize=True)
    size = ICON_OUT.stat().st_size
    print(f"icon {ICON_OUT.relative_to(ROOT)} 512x512 {size} bytes")
    if size > MAX_ICON_BYTES:
        raise SystemExit(f"icon exceeds {MAX_ICON_BYTES} bytes")


def make_feature():
    w, h = 1024, 500
    # Light Futuristic gradient: pale lavender to pale sky blue.
    top, bottom = (238, 240, 255), (214, 238, 255)
    bg = Image.new("RGB", (w, h))
    px = bg.load()
    for y in range(h):
        for x in range(0, w, 4):
            t = (x / w * 0.55 + y / h * 0.45)
            c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
            for dx in range(4):
                if x + dx < w:
                    px[x + dx, y] = c
    # Soft translucent rings, echoing the icon.
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for cx, cy, r, color in [(150, 470, 260, (90, 140, 255, 36)),
                             (150, 470, 190, (40, 200, 220, 30)),
                             (940, 30, 230, (60, 210, 160, 30)),
                             (560, 520, 200, (120, 110, 255, 26))]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=26)
    bg = Image.alpha_composite(bg.convert("RGBA"), overlay)

    # App icon on a white rounded card with a soft shadow.
    card = 264
    shadow = Image.new("RGBA", (card + 60, card + 60), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [30, 34, card + 30, card + 34], 56, fill=(70, 90, 180, 70))
    bg.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(16)), (26, 92))
    icon = Image.open(ICON_SRC).convert("RGB").resize((card, card), Image.LANCZOS)
    bg.alpha_composite(rounded(icon, 56), (56, 118))

    # Current en home screenshot in a phone-like rounded frame, bleeding
    # off the bottom edge.
    shot_path = SHOTS / "en" / "01-home.png"
    shot = Image.open(shot_path).convert("RGB")
    sw = 248
    shot = shot.resize((sw, int(shot.height * sw / shot.width)), Image.LANCZOS)
    frame = Image.new("RGBA", (sw + 16, shot.height + 16), (0, 0, 0, 0))
    ImageDraw.Draw(frame).rounded_rectangle(
        [0, 0, sw + 15, shot.height + 15], 36, fill=(255, 255, 255, 255))
    frame.alpha_composite(rounded(shot, 30), (8, 8))
    fshadow = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    ImageDraw.Draw(fshadow).rounded_rectangle(
        [0, 6, frame.width - 1, frame.height - 1], 36, fill=(70, 90, 180, 80))
    bg.alpha_composite(fshadow.filter(ImageFilter.GaussianBlur(14)), (726, 34))
    bg.alpha_composite(frame, (726, 28))

    # App name + the store short description (existing text, nothing new).
    d = ImageDraw.Draw(bg)
    d.text((356, 150), "Deep Focus", font=font(56, b"ExtraBold"),
           fill=(18, 24, 64, 255))
    y = 238
    for line in textwrap.wrap(SHORT_DESCRIPTION, width=24):
        d.text((358, y), line, font=font(25, b"SemiBold"),
               fill=(62, 72, 110, 255))
        y += 36

    bg.convert("RGB").save(FEATURE_OUT, optimize=True)
    print(f"feature {FEATURE_OUT.relative_to(ROOT)} 1024x500 "
          f"{FEATURE_OUT.stat().st_size} bytes")


def install_screenshots():
    src_root = ROOT / "build" / "store_screenshots"
    for locale in ("en", "ar"):
        src = src_root / locale
        files = sorted(src.glob("*.png"))
        if len(files) < 2:
            raise SystemExit(f"only {len(files)} screenshots rendered for {locale}")
        dst = SHOTS / locale
        dst.mkdir(parents=True, exist_ok=True)
        for f in files:
            img = Image.open(f).convert("RGB")
            if img.size != (1080, 1920):
                raise SystemExit(f"{f} is {img.size}, expected 1080x1920")
            img.save(dst / f.name, optimize=True)
            print(f"screenshot {locale}/{f.name} {(dst / f.name).stat().st_size} bytes")


def check():
    errors = []
    def expect(path, size, max_bytes=None):
        if not path.is_file():
            errors.append(f"missing {path.relative_to(ROOT)}")
            return
        img = Image.open(path)
        if img.size != size:
            errors.append(f"{path.relative_to(ROOT)} is {img.size}, expected {size}")
        if img.mode not in ("RGB", "L"):
            errors.append(f"{path.relative_to(ROOT)} mode {img.mode} has alpha")
        if max_bytes and path.stat().st_size > max_bytes:
            errors.append(f"{path.relative_to(ROOT)} {path.stat().st_size} > {max_bytes} bytes")
        print(f"ok {path.relative_to(ROOT)} {img.size} {img.mode} "
              f"{path.stat().st_size} bytes")
    expect(ICON_OUT, (512, 512), MAX_ICON_BYTES)
    expect(FEATURE_OUT, (1024, 500))
    for locale in ("en", "ar"):
        files = sorted((SHOTS / locale).glob("*.png"))
        if len(files) < 2:
            errors.append(f"{locale}: only {len(files)} screenshots")
        for f in files:
            expect(f, (1080, 1920))
    if errors:
        print("STORE ASSETS FAIL:")
        for e in errors:
            print(" -", e)
        return 1
    print("STORE ASSETS OK")
    return 0


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "check"
    if cmd == "generate":
        make_icon()
        make_feature()
    elif cmd == "install-screenshots":
        install_screenshots()
    elif cmd == "check":
        raise SystemExit(check())
    else:
        raise SystemExit(f"unknown command {cmd}")
