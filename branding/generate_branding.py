#!/usr/bin/env python3
"""Genera la identidad visual 'Aurora' de AarónOS (fondo, logo, GRUB, bienvenida).
Solo necesita Pillow (python3-pil). Uso: generate_branding.py <directorio_salida>
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
OUT.mkdir(parents=True, exist_ok=True)

# Paleta Aurora
NIGHT = (8, 12, 28)
GREEN = (64, 224, 160)
CYAN = (60, 190, 255)
VIOLET = (150, 90, 255)
PINK = (255, 110, 200)


def font(size, bold=True):
    for p in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def aurora(w, h, seed=7):
    """Cielo nocturno con cortinas de aurora y estrellas."""
    rnd = random.Random(seed)
    base = Image.new("RGB", (w, h), NIGHT)
    px = base.load()
    for y in range(h):  # degradado vertical
        t = y / h
        for x in range(w):
            px[x, y] = (int(NIGHT[0] + 14 * t), int(NIGHT[1] + 18 * t), int(NIGHT[2] + 36 * t))

    layer = Image.new("RGB", (w, h), (0, 0, 0))
    d = ImageDraw.Draw(layer)
    bands = [(GREEN, 0.38, 0.0), (CYAN, 0.46, 1.7), (VIOLET, 0.55, 3.1), (PINK, 0.62, 4.4)]
    for col, ybase, phase in bands:
        for x in range(0, w, 3):
            u = x / w
            wave = math.sin(u * 5 + phase) * 0.06 + math.sin(u * 11 + phase * 2) * 0.025
            top = int((ybase + wave) * h)
            height = int(h * (0.22 + 0.08 * math.sin(u * 3 + phase)))
            for k in range(0, height, 4):
                a = (1 - k / height) ** 2.2
                c = tuple(int(v * a * 0.75) for v in col)
                d.rectangle([x, top - k // 2, x + 3, top - k // 2 + 4], fill=c)
    layer = layer.filter(ImageFilter.GaussianBlur(max(6, w // 120)))

    # mezcla "screen"
    out = Image.new("RGB", (w, h))
    bp, lp, op = base.load(), layer.load(), out.load()
    for y in range(h):
        for x in range(w):
            b, l = bp[x, y], lp[x, y]
            op[x, y] = tuple(255 - ((255 - b[i]) * (255 - l[i])) // 255 for i in range(3))

    d = ImageDraw.Draw(out)
    for _ in range(int(w * h / 9000)):  # estrellas
        x, y = rnd.randrange(w), rnd.randrange(int(h * 0.6))
        v = rnd.randint(140, 255)
        d.point((x, y), fill=(v, v, v))
    return out


def logo(size=512):
    """Logo: círculo aurora con una 'A' estilizada."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i in range(size // 2, 0, -1):  # disco con degradado radial
        t = i / (size / 2)
        c = (
            int(GREEN[0] * (1 - t) + VIOLET[0] * t),
            int(GREEN[1] * (1 - t) + VIOLET[1] * t),
            int(GREEN[2] * (1 - t) + VIOLET[2] * t),
            255,
        )
        d.ellipse([size / 2 - i, size / 2 - i, size / 2 + i, size / 2 + i], fill=c)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse([4, 4, size - 4, size - 4], fill=255)
    img.putalpha(mask)
    d = ImageDraw.Draw(img)
    f = font(int(size * 0.62))
    bb = d.textbbox((0, 0), "A", font=f)
    d.text(((size - (bb[2] - bb[0])) / 2 - bb[0], (size - (bb[3] - bb[1])) / 2 - bb[1]), "A", font=f, fill=(255, 255, 255, 245))
    return img


def centered(img, text, y, size, fill, bold=True):
    d = ImageDraw.Draw(img)
    f = font(size, bold)
    bb = d.textbbox((0, 0), text, font=f)
    d.text(((img.width - (bb[2] - bb[0])) / 2 - bb[0], y), text, font=f, fill=fill)


# 1) Fondo de escritorio
wall = aurora(1920, 1080)
wall.save(OUT / "wallpaper.png")

# 2) Logo
lg = logo(512)
lg.save(OUT / "logo.png")

# 3) Fondo de GRUB (el menú se dibuja encima)
g = aurora(1024, 768, seed=11)
g.paste(lg.resize((120, 120)), (452, 40), lg.resize((120, 120)))
centered(g, "AarónOS 1.0 Aurora", 175, 34, (255, 255, 255))
g.save(OUT / "grub-background.png")

# 4) Imagen de bienvenida del instalador
w = aurora(800, 300, seed=3)
w.paste(lg.resize((110, 110)), (345, 30), lg.resize((110, 110)))
centered(w, "Bienvenido a AarónOS", 160, 34, (255, 255, 255))
centered(w, "1.0 · Aurora", 210, 22, (200, 230, 255), bold=False)
w.save(OUT / "welcome.png")

print("Identidad Aurora generada en", OUT)
