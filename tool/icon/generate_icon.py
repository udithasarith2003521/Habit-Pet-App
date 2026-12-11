"""Generates the Habit Pet launcher icons (legacy, round, adaptive, themed).

Run:  python tool/icon/generate_icon.py
Writes PNGs into android/app/src/main/res/mipmap-* and a 512px Play Store
icon + preview into tool/icon/.
"""
from __future__ import annotations

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
OUT = Path(__file__).resolve().parent

SS = 4  # supersampling factor
BASE = 1024  # design canvas

# Palette (matches lib/ui/theme.dart)
BG_TOP = (157, 143, 255)
BG_BOTTOM = (76, 52, 224)
BODY_TOP = (255, 255, 255)
BODY_BOTTOM = (226, 219, 255)
EAR = (240, 236, 255)
EAR_INNER = (255, 170, 196)
INK = (31, 27, 46)
BLUSH = (255, 140, 170)
TONGUE = (255, 107, 129)
GOLD = (255, 205, 92)
SHADOW = (40, 24, 140)


# ----------------------------------------------------------------- helpers

def vertical_gradient(size: tuple[int, int], top, bottom) -> Image.Image:
    w, h = size
    t = np.linspace(0, 1, h, dtype=np.float32)[:, None]
    top = np.array(top, np.float32)
    bottom = np.array(bottom, np.float32)
    rgb = top + (bottom - top) * t[..., None]
    rgb = np.broadcast_to(rgb, (h, w, 3))
    alpha = np.full((h, w, 1), 255, np.float32)
    return Image.fromarray(np.concatenate([rgb, alpha], axis=2).astype(np.uint8), "RGBA")


def background(size: int) -> Image.Image:
    """Diagonal violet gradient with a soft top-left glow."""
    y, x = np.mgrid[0:size, 0:size].astype(np.float32) / size
    t = np.clip((x * 0.35 + y * 0.65), 0, 1)[..., None]
    top = np.array(BG_TOP, np.float32)
    bottom = np.array(BG_BOTTOM, np.float32)
    rgb = top + (bottom - top) * t
    # Radial highlight.
    d = np.sqrt((x - 0.28) ** 2 + (y - 0.18) ** 2)
    glow = np.clip(1 - d / 0.75, 0, 1)[..., None] ** 2
    rgb = rgb + (255 - rgb) * glow * 0.22
    # Gentle vignette at the bottom.
    vig = np.clip((y - 0.55) / 0.45, 0, 1)[..., None] ** 2
    rgb = rgb * (1 - vig * 0.18)
    alpha = np.full((size, size, 1), 255, np.float32)
    return Image.fromarray(np.concatenate([rgb, alpha], 2).clip(0, 255).astype(np.uint8), "RGBA")


def paste_color(dst: Image.Image, mask: Image.Image, color, opacity: float = 1.0):
    layer = Image.new("RGBA", dst.size, color + (0,))
    a = mask.point(lambda v: int(v * opacity))
    layer.putalpha(a)
    dst.alpha_composite(layer)


def blank(size: int) -> Image.Image:
    return Image.new("L", (size, size), 0)


def star_points(cx, cy, r, inner=0.28):
    pts = []
    for i in range(8):
        ang = -math.pi / 2 + i * math.pi / 4
        rr = r if i % 2 == 0 else r * inner
        pts.append((cx + rr * math.cos(ang), cy + rr * math.sin(ang)))
    return pts


# --------------------------------------------------------------------- pet

def draw_pet(size: int, cx: float, cy: float, w: float, *, mono: bool = False,
             sparkles: bool = True, shadow: bool = True) -> Image.Image:
    """Returns an RGBA layer with the pet. (cx, cy) = body centre, w = body width."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    h = w * 0.86
    body_box = (cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2)
    radius = w * 0.44

    # --- silhouette masks
    body_mask = blank(size)
    ImageDraw.Draw(body_mask).rounded_rectangle(body_box, radius=radius, fill=255)

    ears_mask = blank(size)
    inner_mask = blank(size)
    for d in (-1, 1):
        ew, eh = w * 0.25, h * 0.52
        ear = blank(size)
        inner = blank(size)
        ex, ey = cx + d * w * 0.27, cy - h * 0.47
        ImageDraw.Draw(ear).rounded_rectangle(
            (ex - ew / 2, ey - eh / 2, ex + ew / 2, ey + eh / 2), radius=ew / 2, fill=255)
        ImageDraw.Draw(inner).rounded_rectangle(
            (ex - ew * 0.24, ey - eh * 0.3, ex + ew * 0.24, ey + eh * 0.22), radius=ew * 0.24, fill=255)
        rot = -d * 20
        ears_mask = ImageChops.lighter(ears_mask, ear.rotate(rot, center=(ex, ey + eh * 0.35), resample=Image.BICUBIC))
        inner_mask = ImageChops.lighter(inner_mask, inner.rotate(rot, center=(ex, ey + eh * 0.35), resample=Image.BICUBIC))

    feet_mask = blank(size)
    fd = ImageDraw.Draw(feet_mask)
    for d in (-1, 1):
        fx, fy = cx + d * w * 0.22, cy + h * 0.47
        fd.ellipse((fx - w * 0.14, fy - h * 0.08, fx + w * 0.14, fy + h * 0.08), fill=255)

    silhouette = ImageChops.lighter(ImageChops.lighter(body_mask, ears_mask), feet_mask)

    # Face geometry.
    eye_y = cy - h * 0.02
    eye_dx = w * 0.19
    eye_rx, eye_ry = w * 0.072, w * 0.085
    mouth_y = eye_y + h * 0.17
    mw = w * 0.13

    if mono:
        # Themed (monochrome) icon: white silhouette with the face cut out.
        face = blank(size)
        dr = ImageDraw.Draw(face)
        for d in (-1, 1):
            ex = cx + d * eye_dx
            dr.ellipse((ex - eye_rx, eye_y - eye_ry, ex + eye_rx, eye_y + eye_ry), fill=255)
        dr.chord((cx - mw, mouth_y - mw * 0.9, cx + mw, mouth_y + mw * 0.9), 0, 180, fill=255)
        mask = ImageChops.subtract(silhouette, face)
        paste_color(img, mask, (255, 255, 255))
        return img

    # --- shadows
    if shadow:
        ground = blank(size)
        ImageDraw.Draw(ground).ellipse(
            (cx - w * 0.42, cy + h * 0.5, cx + w * 0.42, cy + h * 0.62), fill=255)
        paste_color(img, ground.filter(ImageFilter.GaussianBlur(w * 0.05)), SHADOW, 0.45)
        drop = silhouette.filter(ImageFilter.GaussianBlur(w * 0.06))
        drop = ImageChops.offset(drop, 0, int(w * 0.04))
        paste_color(img, drop, SHADOW, 0.35)

    # --- ears + feet + body
    paste_color(img, ears_mask, EAR)
    paste_color(img, inner_mask, EAR_INNER, 0.75)
    paste_color(img, feet_mask, BODY_BOTTOM)
    grad = vertical_gradient((size, size), BODY_TOP, BODY_BOTTOM)
    # Gradient spans only the body box.
    top, bottom = int(body_box[1]), int(body_box[3])
    grad_body = Image.new("RGBA", (size, size), BODY_BOTTOM + (255,))
    grad_body.paste(vertical_gradient((size, bottom - top), BODY_TOP, BODY_BOTTOM), (0, top))
    grad_body.putalpha(body_mask)
    img.alpha_composite(grad_body)

    # Subtle rim shading at the bottom of the body.
    rim = ImageChops.subtract(body_mask, ImageChops.offset(body_mask, 0, -int(h * 0.06)))
    paste_color(img, rim.filter(ImageFilter.GaussianBlur(w * 0.03)), (180, 165, 255), 0.35)
    # Gloss.
    gloss = blank(size)
    ImageDraw.Draw(gloss).ellipse(
        (cx - w * 0.36, cy - h * 0.38, cx - w * 0.12, cy - h * 0.26), fill=255)
    paste_color(img, gloss.filter(ImageFilter.GaussianBlur(w * 0.02)), (255, 255, 255), 0.9)

    # --- face
    blush = blank(size)
    bd = ImageDraw.Draw(blush)
    for d in (-1, 1):
        bx, by = cx + d * w * 0.31, eye_y + h * 0.12
        bd.ellipse((bx - w * 0.075, by - h * 0.04, bx + w * 0.075, by + h * 0.04), fill=255)
    paste_color(img, blush.filter(ImageFilter.GaussianBlur(w * 0.018)), BLUSH, 0.55)

    face = ImageDraw.Draw(img)
    for d in (-1, 1):
        ex = cx + d * eye_dx
        face.ellipse((ex - eye_rx, eye_y - eye_ry, ex + eye_rx, eye_y + eye_ry), fill=INK)
        hr = eye_rx * 0.38
        hx, hy = ex + eye_rx * 0.3, eye_y - eye_ry * 0.38
        face.ellipse((hx - hr, hy - hr, hx + hr, hy + hr), fill=(255, 255, 255))
        sr = eye_rx * 0.16
        sx, sy = ex - eye_rx * 0.35, eye_y + eye_ry * 0.4
        face.ellipse((sx - sr, sy - sr, sx + sr, sy + sr), fill=(255, 255, 255, 200))

    # Open smile with tongue.
    mouth_box = (cx - mw, mouth_y - mw * 0.9, cx + mw, mouth_y + mw * 0.9)
    mouth = blank(size)
    ImageDraw.Draw(mouth).chord(mouth_box, 0, 180, fill=255)
    paste_color(img, mouth, INK)
    tongue = blank(size)
    ImageDraw.Draw(tongue).ellipse(
        (cx - mw * 0.55, mouth_y + mw * 0.35, cx + mw * 0.55, mouth_y + mw * 1.05), fill=255)
    paste_color(img, ImageChops.multiply(tongue, mouth), TONGUE)

    # --- sparkles
    if sparkles:
        for (sx, sy, r) in ((cx + w * 0.62, cy - h * 0.62, w * 0.13), (cx - w * 0.66, cy - h * 0.18, w * 0.07)):
            s = blank(size)
            ImageDraw.Draw(s).polygon(star_points(sx, sy, r), fill=255)
            paste_color(img, s.filter(ImageFilter.GaussianBlur(r * 0.35)), GOLD, 0.6)
            paste_color(img, s, GOLD)
    return img


# ------------------------------------------------------------------ icons

def legacy_icon(size: int, round_: bool = False) -> Image.Image:
    S = size * SS
    icon = background(S)
    icon.alpha_composite(draw_pet(S, S * 0.5, S * 0.56, S * 0.5))
    mask = blank(S)
    d = ImageDraw.Draw(mask)
    pad = S * 0.04
    if round_:
        d.ellipse((pad, pad, S - pad, S - pad), fill=255)
    else:
        d.rounded_rectangle((pad, pad, S - pad, S - pad), radius=S * 0.23, fill=255)
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.paste(icon, (0, 0), mask)
    return out.resize((size, size), Image.LANCZOS)


def adaptive_layers(size: int) -> tuple[Image.Image, Image.Image, Image.Image]:
    S = size * SS
    fg = draw_pet(S, S * 0.5, S * 0.54, S * 0.40)
    bg = background(S)
    mono = draw_pet(S, S * 0.5, S * 0.54, S * 0.40, mono=True)
    return tuple(i.resize((size, size), Image.LANCZOS) for i in (fg, bg, mono))  # type: ignore[return-value]


DENSITIES = {"mdpi": 1.0, "hdpi": 1.5, "xhdpi": 2.0, "xxhdpi": 3.0, "xxxhdpi": 4.0}


def main() -> None:
    for name, f in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)
        legacy_icon(round(48 * f)).save(folder / "ic_launcher.png", optimize=True)
        legacy_icon(round(48 * f), round_=True).save(folder / "ic_launcher_round.png", optimize=True)
        fg, bg, mono = adaptive_layers(round(108 * f))
        fg.save(folder / "ic_launcher_foreground.png", optimize=True)
        bg.convert("RGB").save(folder / "ic_launcher_background.png", optimize=True)
        mono.save(folder / "ic_launcher_monochrome.png", optimize=True)
        print("wrote", folder.relative_to(ROOT))

    store = legacy_icon(512)
    store.save(OUT / "play_store_512.png", optimize=True)

    # Preview: legacy, round, adaptive (circle + squircle masks) and themed.
    fg, bg, mono = adaptive_layers(432)
    adaptive = bg.copy()
    adaptive.alpha_composite(fg)
    cell, gap = 300, 40
    preview = Image.new("RGBA", (cell * 4 + gap * 5, cell + gap * 2), (245, 245, 250, 255))
    tiles = [legacy_icon(cell), legacy_icon(cell, round_=True)]
    crop = adaptive.resize((cell, cell), Image.LANCZOS)
    m = Image.new("L", (cell, cell), 0)
    ImageDraw.Draw(m).ellipse((0, 0, cell, cell), fill=255)
    circ = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
    circ.paste(crop, (0, 0), m)
    tiles.append(circ)
    themed = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
    tb = Image.new("RGBA", (cell, cell), (46, 42, 74, 255))
    themed.paste(tb, (0, 0), m)
    mono_s = mono.resize((cell, cell), Image.LANCZOS)
    tint = Image.new("RGBA", (cell, cell), (200, 190, 255, 255))
    tint.putalpha(mono_s.getchannel("A"))
    themed.alpha_composite(tint)
    tiles.append(themed)
    for i, t in enumerate(tiles):
        preview.alpha_composite(t, (gap + i * (cell + gap), gap))
    preview.save(OUT / "preview.png")
    print("wrote tool/icon/play_store_512.png and tool/icon/preview.png")


if __name__ == "__main__":
    main()
