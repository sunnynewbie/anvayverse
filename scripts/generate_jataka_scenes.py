#!/usr/bin/env python3
"""
Single-file, zero-bloat 16:9 (1920x1080) flat-vector paper-cutout scene generator
for the Jataka Tales KATHA universe.

Generates 1920x1080 _full.webp, 480x270 _thumb.webp, 1920x1080 _full.jpg,
and 24x14 WebP base64 LQIP for any pending Jataka Tales segments, updates
jataka-tales.segments.json (across en, hi, gu), and writes both the standalone
Jataka manifest and the merged public variants manifest.
"""

from __future__ import annotations

import base64
import datetime
import io
import json
import math
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw, ImageFilter

REPO_ROOT = Path(__file__).resolve().parents[1]

SCENE_W, SCENE_H = 1920, 1080
THUMB_W, THUMB_H = 480, 270
LQIP_W, LQIP_H = 24, 14

# Panchatantra / Jataka paper-cutout palette
C = {
    "sky_day": (244, 234, 216),
    "sky_sunlit": (248, 240, 224),
    "sky_dawn": (232, 190, 152),
    "sky_night": (29, 36, 54),
    "sky_overcast": (222, 214, 200),
    "hill_far": (184, 196, 178),
    "hill_mid": (132, 158, 124),
    "hill_night_far": (42, 54, 72),
    "hill_night_mid": (34, 52, 46),
    "grass": (108, 138, 98),
    "earth": (158, 126, 94),
    "earth_dark": (124, 96, 70),
    "earth_night": (44, 40, 36),
    "sand_far": (226, 192, 138),
    "sand_mid": (212, 172, 114),
    "sand_near": (194, 150, 92),
    "water_deep": (46, 104, 138),
    "water_mid": (68, 132, 168),
    "water_ripple": (146, 196, 220),
    "mud": (134, 106, 78),
    "palace_wall": (234, 220, 196),
    "palace_arch": (198, 176, 144),
    "palace_floor": (188, 164, 132),
    "rim": (255, 253, 247),
    "outline": (42, 26, 18),
    "gold": (232, 180, 56),
    "gold_bright": (250, 212, 88),
    "saffron": (216, 102, 42),
    "crimson": (176, 48, 42),
    "teal": (48, 112, 104),
    "cream": (248, 242, 230),
    "white": (252, 250, 245),
    "bark": (102, 68, 44),
    "leaf_dark": (46, 96, 58),
    "leaf_mid": (72, 128, 78),
    "skin_warm": (196, 138, 92),
    "skin_deep": (164, 108, 68),
    "fur_tawny": (212, 152, 74),
    "fur_mane": (148, 84, 36),
    "fur_grey": (144, 140, 136),
    "fur_brown": (138, 94, 58),
    "fur_dark": (68, 64, 62),
    "crow_black": (42, 44, 52),
    "crab_red": (204, 78, 52),
    "moon": (255, 248, 220),
}

FIBER_DASHES = [
    (108, 96, 44), (296, 172, 60), (544, 84, 36), (770, 148, 52),
    (1024, 78, 68), (1296, 184, 40), (1548, 108, 56), (1732, 164, 44),
    (184, 288, 56), (436, 336, 48), (668, 264, 38), (924, 356, 64),
    (1184, 296, 48), (1436, 344, 60), (1684, 280, 36), (92, 464, 50),
    (352, 508, 40), (596, 436, 68), (856, 496, 44), (1112, 448, 56),
    (1372, 520, 48), (1624, 468, 60), (228, 628, 52), (488, 672, 64),
    (744, 604, 40), (992, 688, 52), (1248, 624, 44), (1504, 676, 60),
    (1744, 632, 48), (128, 796, 56), (388, 844, 44), (644, 776, 60),
    (904, 836, 48), (1156, 788, 52), (1416, 852, 36), (1668, 804, 56),
]

NIGHT_STARS = [
    (152, 96, 4), (284, 184, 3), (396, 84, 5), (528, 228, 3),
    (636, 112, 4), (764, 176, 3), (896, 88, 5), (1032, 204, 3),
    (1156, 116, 4), (1284, 72, 3), (1408, 156, 5), (1536, 88, 3),
    (1668, 192, 5), (1784, 108, 3), (216, 312, 3), (448, 348, 4),
    (696, 292, 3), (944, 332, 4), (1192, 284, 3), (1456, 324, 4),
]


def _curve_points(pts: list[tuple[int, int]]) -> list[tuple[int, int]]:
    return pts


def draw_backdrop(img: Image.Image, biome: str = "forest", time: str = "day") -> ImageDraw.ImageDraw:
    draw = ImageDraw.Draw(img)
    is_night = time == "night"
    is_dawn = time == "dawn"
    sky = C["sky_night"] if is_night else (C["sky_dawn"] if is_dawn else C["sky_day"])
    draw.rectangle([0, 0, SCENE_W, SCENE_H], fill=sky)

    if is_night:
        for sx, sy, r in NIGHT_STARS:
            draw.ellipse([sx - r, sy - r, sx + r, sy + r], fill=C["rim"])
        # Full moon
        mx, my, mr = 1580, 190, 78
        draw.ellipse([mx - mr - 22, my - mr - 22, mx + mr + 22, my + mr + 22], fill=(64, 74, 96))
        draw.ellipse([mx - mr, my - mr, mx + mr, my + mr], fill=C["moon"], outline=C["rim"], width=3)
    elif is_dawn:
        sx, sy, sr = 1560, 250, 82
        draw.ellipse([sx - sr - 24, sy - sr - 24, sx + sr + 24, sy + sr + 24], fill=(242, 204, 146))
        draw.ellipse([sx - sr, sy - sr, sx + sr, sy + sr], fill=C["gold_bright"])
    else:
        # Paper clouds
        for cx, cy, s in [(280, 145, 1.0), (880, 118, 1.15), (1480, 155, 0.95)]:
            w, h = int(170 * s), int(58 * s)
            draw.rounded_rectangle([cx - w // 2, cy - h // 2, cx + w // 2, cy + h // 2], radius=28, fill=C["white"], outline=C["rim"], width=3)
            draw.ellipse([cx - int(55 * s), cy - int(48 * s), cx + int(25 * s), cy + int(18 * s)], fill=C["white"])
            draw.ellipse([cx - int(10 * s), cy - int(40 * s), cx + int(60 * s), cy + int(20 * s)], fill=C["white"])

    if biome == "desert":
        d1 = [(0, 620), (360, 540), (760, 610), (1220, 520), (1620, 590), (1920, 550), (1920, 1080), (0, 1080)]
        d2 = [(0, 720), (460, 650), (940, 730), (1440, 660), (1920, 710), (1920, 1080), (0, 1080)]
        d3 = [(0, 810), (520, 770), (1120, 825), (1920, 785), (1920, 1080), (0, 1080)]
        draw.polygon(d1, fill=C["sand_far"] if not is_night else (72, 62, 48), outline=C["rim"], width=4)
        draw.polygon(d2, fill=C["sand_mid"] if not is_night else (58, 48, 38), outline=C["rim"], width=4)
        draw.polygon(d3, fill=C["sand_near"] if not is_night else (46, 38, 30), outline=C["rim"], width=4)
    elif biome == "palace":
        draw.rectangle([0, 0, SCENE_W, 740], fill=C["palace_wall"])
        # Cusped palace header arches
        draw.rectangle([0, 0, SCENE_W, 145], fill=C["palace_arch"], outline=C["rim"], width=4)
        for ax in range(160, SCENE_W, 320):
            draw.ellipse([ax - 110, 85, ax + 110, 205], fill=C["palace_wall"], outline=C["rim"], width=3)
        # Pillars left and right
        for px in (130, 1710):
            draw.rectangle([px, 40, px + 84, 740], fill=C["cream"], outline=C["outline"], width=4)
            draw.rectangle([px - 14, 32, px + 98, 72], fill=C["gold"], outline=C["outline"], width=3)
            draw.rectangle([px - 14, 704, px + 98, 744], fill=C["gold"], outline=C["outline"], width=3)
        draw.rectangle([0, 740, SCENE_W, SCENE_H], fill=C["palace_floor"], outline=C["rim"], width=4)
        for fy in (820, 910, 1000):
            draw.line([(0, fy), (SCENE_W, fy)], fill=C["outline"], width=2)
    elif biome in ("river", "pond", "ocean"):
        h1 = [(0, 520), (340, 420), (740, 500), (1240, 395), (1640, 470), (1920, 440), (1920, 760), (0, 760)]
        draw.polygon(h1, fill=C["hill_far"] if not is_night else C["hill_night_far"], outline=C["rim"], width=4)
        if biome == "ocean":
            draw.rectangle([0, 560, SCENE_W, SCENE_H], fill=C["water_deep"], outline=C["rim"], width=4)
            for wy in range(620, 1040, 85):
                draw.line([(120, wy), (1800, wy)], fill=C["water_ripple"], width=5)
            # Island beach on left/right
            island = [(0, 740), (540, 720), (760, 850), (820, 1080), (0, 1080)]
            draw.polygon(island, fill=C["sand_mid"], outline=C["rim"], width=4)
        elif biome == "pond":
            draw.polygon([(0, 620), (480, 560), (1080, 610), (1920, 570), (1920, 1080), (0, 1080)], fill=C["grass"], outline=C["rim"], width=4)
            draw.polygon([(0, 740), (1920, 740), (1920, 1080), (0, 1080)], fill=C["earth"], outline=C["rim"], width=4)
            # Pond basin in center-left
            draw.ellipse([180, 740, 1180, 1010], fill=C["mud"], outline=C["rim"], width=4)
            draw.ellipse([230, 770, 1120, 985], fill=C["water_mid"], outline=C["rim"], width=3)
            for rx in (420, 680, 890):
                draw.line([(rx - 70, 875), (rx + 70, 875)], fill=C["water_ripple"], width=4)
        else:
            draw.rectangle([0, 590, SCENE_W, 890], fill=C["water_deep"], outline=C["rim"], width=4)
            for wy in (650, 730, 810):
                draw.line([(100, wy), (1820, wy)], fill=C["water_ripple"], width=5)
            bank = [(0, 845), (520, 815), (1140, 850), (1920, 825), (1920, 1080), (0, 1080)]
            draw.polygon(bank, fill=C["earth"], outline=C["rim"], width=4)
    else:
        # Forest / Village
        h1 = [(0, 550), (280, 436), (580, 516), (900, 590), (1240, 456), (1580, 396), (1920, 528), (1920, 780), (0, 780)]
        h2 = [(0, 630), (320, 536), (700, 616), (1080, 676), (1440, 564), (1700, 512), (1920, 612), (1920, 810), (0, 810)]
        g1 = [(0, 748), (440, 712), (960, 744), (1460, 776), (1920, 736), (1920, 1080), (0, 1080)]
        g2 = [(0, 808), (500, 776), (1040, 804), (1540, 832), (1920, 796), (1920, 1080), (0, 1080)]
        draw.polygon(h1, fill=C["hill_far"] if not is_night else C["hill_night_far"], outline=C["rim"], width=4)
        draw.polygon(h2, fill=C["hill_mid"] if not is_night else C["hill_night_mid"], outline=C["rim"], width=4)
        draw.polygon(g1, fill=C["grass"] if not is_night else (46, 72, 54), outline=C["rim"], width=4)
        draw.polygon(g2, fill=C["earth_dark"] if not is_night else C["earth_night"], outline=C["rim"], width=3)

    # Subtle paper fiber dashes
    for fx, fy, flen in FIBER_DASHES:
        draw.line([(fx, fy), (fx + flen, fy)], fill=C["outline"], width=1)

    return draw


# ============================================================================
# REUSABLE PAPER-CUTOUT PROPS, TREES, ANIMALS & CHARACTERS
# ============================================================================

def draw_tree(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0, kind: str = "banyan", red_fruits: bool = False) -> None:
    tw = int(56 * scale)
    th = int(230 * scale)
    # Rim + Trunk
    draw.polygon([(x - tw, y), (x - int(tw * 0.65), y - th), (x + int(tw * 0.65), y - th), (x + tw, y)], fill=C["bark"], outline=C["outline"], width=4)
    if kind == "palm":
        for angle in (-145, -115, -85, -55, -25):
            rad = math.radians(angle)
            ex = x + int(math.cos(rad) * 185 * scale)
            ey = (y - th) + int(math.sin(rad) * 125 * scale)
            draw.polygon([(x, y - th), ( (x + ex) // 2, ey - int(35 * scale) ), (ex, ey), ( (x + ex) // 2, ey + int(15 * scale) )], fill=C["leaf_dark"], outline=C["outline"], width=3)
    else:
        # Aerial roots for banyan
        if kind == "banyan":
            for rx in (-int(120 * scale), -int(75 * scale), int(75 * scale), int(120 * scale)):
                draw.line([(x + rx, y - int(th * 0.72)), (x + rx, y)], fill=C["bark"], width=max(2, int(4 * scale)))
        cw, ch = int(235 * scale), int(135 * scale)
        cy = y - th - int(35 * scale)
        draw.ellipse([x - cw - 5, cy - ch - 5, x + cw + 5, cy + ch + 5], fill=C["rim"])
        draw.ellipse([x - cw, cy - ch, x + cw, cy + ch], fill=C["leaf_dark"], outline=C["outline"], width=4)
        draw.ellipse([x - int(cw * 0.72), cy - int(ch * 0.68), x + int(cw * 0.72), cy + int(ch * 0.55)], fill=C["leaf_mid"])
        if red_fruits:
            for fx, fy in [(-120, -25), (-55, -60), (20, -40), (95, -55), (140, -15), (-80, 25), (65, 30)]:
                px, py = x + int(fx * scale), cy + int(fy * scale)
                r = int(14 * scale)
                draw.ellipse([px - r, py - r, px + r, py + r], fill=C["crimson"], outline=C["outline"], width=3)


def draw_hut(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0) -> None:
    w, h = int(260 * scale), int(170 * scale)
    draw.rectangle([x - w // 2 - 4, y - h - 4, x + w // 2 + 4, y + 4], fill=C["rim"])
    draw.rectangle([x - w // 2, y - h, x + w // 2, y], fill=C["palace_wall"], outline=C["outline"], width=4)
    # Thatch roof
    rw = int(310 * scale)
    rh = int(115 * scale)
    draw.polygon([(x - rw // 2, y - h), (x, y - h - rh), (x + rw // 2, y - h)], fill=C["saffron"], outline=C["outline"], width=4)
    # Door
    dw, dh = int(68 * scale), int(105 * scale)
    draw.rounded_rectangle([x - dw // 2, y - dh, x + dw // 2, y], radius=14, fill=C["bark"], outline=C["outline"], width=3)


def draw_person(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    scale: float = 1.0,
    role: str = "merchant",
    flip: bool = False,
    arm_raise: bool = False,
    kneel: bool = False,
) -> None:
    d = -1 if flip else 1
    tunic = {
        "king": C["crimson"],
        "merchant": C["saffron"],
        "bodhisatta": C["gold"],
        "hawker": C["teal"],
        "grandmother": C["palace_arch"],
        "girl": C["crimson"],
        "villager": C["leaf_mid"],
        "hunter": C["bark"],
        "yakkha": C["crimson"],
        "sprite": C["gold_bright"],
    }.get(role, C["saffron"])

    s = scale * (0.72 if role == "girl" else 1.0)
    leg_h = int((65 if kneel else 115) * s)
    torso_h = int(125 * s)
    torso_w = int(66 * s)
    head_r = int(38 * s)

    # Dhoti / lower garment
    draw.rounded_rectangle([x - torso_w // 2, y - leg_h, x + torso_w // 2, y], radius=10, fill=C["white"], outline=C["outline"], width=4)
    # Feet
    draw.ellipse([x - int(34 * s), y - int(14 * s), x + int(34 * s), y + int(8 * s)], fill=C["skin_warm"], outline=C["outline"], width=3)
    # Torso
    ty_top = y - leg_h - torso_h
    draw.rounded_rectangle([x - torso_w // 2, ty_top, x + torso_w // 2, y - leg_h + 10], radius=16, fill=tunic, outline=C["outline"], width=4)
    # Gold sash for king / bodhisatta / sprite
    if role in ("king", "bodhisatta", "sprite"):
        draw.line([(x - torso_w // 3, ty_top + 8), (x + torso_w // 3, y - leg_h)], fill=C["gold_bright"], width=int(10 * s))

    # Arm
    ay = ty_top + int(32 * s)
    if arm_raise:
        draw.line([(x + d * int(18 * s), ay), (x + d * int(82 * s), ay - int(42 * s))], fill=C["skin_warm"], width=int(16 * s))
        draw.ellipse([x + d * int(82 * s) - int(11 * s), ay - int(53 * s), x + d * int(82 * s) + int(11 * s), ay - int(31 * s)], fill=C["skin_warm"], outline=C["outline"], width=3)
    else:
        draw.line([(x + d * int(15 * s), ay), (x + d * int(55 * s), ay + int(42 * s))], fill=C["skin_warm"], width=int(16 * s))

    # Head
    hy = ty_top - head_r + 4
    if role in ("bodhisatta", "sprite"):
        hr = int(head_r * 1.45)
        draw.ellipse([x - hr, hy - hr, x + hr, hy + hr], fill=C["gold_bright"], outline=C["rim"], width=2)
    draw.ellipse([x - head_r, hy - head_r, x + head_r, hy + head_r], fill=C["skin_warm"], outline=C["outline"], width=4)
    # Eye
    ex = x + d * int(16 * s)
    ey = hy - int(4 * s)
    draw.ellipse([ex - int(6 * s), ey - int(6 * s), ex + int(6 * s), ey + int(6 * s)], fill=C["white"], outline=C["outline"], width=2)
    draw.ellipse([ex - int(2 * s), ey - int(2 * s), ex + int(3 * s), ey + int(3 * s)], fill=C["outline"])

    # Crown / Hair / Turban
    if role in ("king", "sprite"):
        pts = [
            (x - head_r + 4, hy - head_r + 8),
            (x - int(22 * s), hy - head_r - int(34 * s)),
            (x - int(6 * s), hy - head_r - int(12 * s)),
            (x, hy - head_r - int(42 * s)),
            (x + int(8 * s), hy - head_r - int(12 * s)),
            (x + int(24 * s), hy - head_r - int(34 * s)),
            (x + head_r - 4, hy - head_r + 8),
        ]
        draw.polygon(pts, fill=C["gold_bright"], outline=C["outline"], width=3)
    elif role == "grandmother":
        draw.ellipse([x - head_r, hy - head_r - 6, x + head_r, hy - int(8 * s)], fill=(210, 210, 210), outline=C["outline"], width=3)
        draw.ellipse([x - d * head_r - int(14 * s), hy - int(24 * s), x - d * head_r + int(14 * s), hy + int(4 * s)], fill=(210, 210, 210), outline=C["outline"], width=3)
    else:
        draw.pieslice([x - head_r, hy - head_r - 6, x + head_r, hy + int(12 * s)], 180, 360, fill=C["white"] if role == "bodhisatta" else C["outline"], outline=C["outline"], width=3)


def draw_bowl(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0, golden: bool = True) -> None:
    w, h = int(78 * scale), int(44 * scale)
    fill = C["gold_bright"] if golden else C["fur_dark"]
    if golden:
        draw.ellipse([x - w, y - h - 18, x + w, y + h + 18], fill=(252, 234, 156))
    draw.pieslice([x - w // 2, y - h, x + w // 2, y + h], 0, 180, fill=fill, outline=C["outline"], width=4)
    draw.ellipse([x - w // 2, y - int(10 * scale), x + w // 2, y + int(10 * scale)], fill=C["gold"] if golden else (90, 84, 80), outline=C["outline"], width=3)


def draw_quadruped(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    scale: float = 1.0,
    kind: str = "lion",
    flip: bool = False,
    extra: str = "",
) -> None:
    d = -1 if flip else 1
    body_color = {
        "lion": C["fur_tawny"],
        "donkey": C["fur_grey"],
        "elephant": (132, 138, 146),
        "buffalo": C["fur_dark"],
        "antelope": C["fur_tawny"],
        "horse": C["white"],
        "jackal": C["fur_brown"],
        "dog": C["fur_tawny"],
        "hare": C["gold_bright"],
    }.get(kind, C["fur_tawny"])

    bw = int((175 if kind in ("elephant", "buffalo") else 135 if kind != "hare" else 76) * scale)
    bh = int((112 if kind in ("elephant", "buffalo") else 74 if kind != "hare" else 52) * scale)
    leg_h = int((85 if kind != "hare" else 34) * scale)
    by = y - leg_h - bh // 2

    # 4 legs
    leg_w = int((22 if kind in ("elephant", "buffalo") else 13) * scale)
    for lx in (-int(bw * 0.34), -int(bw * 0.16), int(bw * 0.16), int(bw * 0.34)):
        draw.rounded_rectangle([x + lx - leg_w // 2, by + bh // 3, x + lx + leg_w // 2, y], radius=6, fill=body_color, outline=C["outline"], width=3)

    # Body
    draw.rounded_rectangle([x - bw // 2, by - bh // 2, x + bw // 2, by + bh // 2], radius=int(bh * 0.42), fill=body_color, outline=C["outline"], width=4)

    # Lion pelt over donkey
    if extra == "lion-pelt":
        draw.rounded_rectangle([x - bw // 2 - 4, by - bh // 2 - 6, x + bw // 2 + 4, by + int(bh * 0.25)], radius=22, fill=C["fur_tawny"], outline=C["outline"], width=3)

    # Wing for Cloud Horse
    if extra == "wings":
        pts = [(x - int(20 * scale), by - int(15 * scale)), (x - d * int(95 * scale), by - int(135 * scale)), (x + d * int(25 * scale), by - int(95 * scale))]
        draw.polygon(pts, fill=C["white"], outline=C["outline"], width=4)

    # Head
    hx = x + d * int(bw * 0.48)
    hy = by - int(bh * 0.38)
    hr = int((46 if kind in ("elephant", "lion", "buffalo") else 32 if kind != "hare" else 24) * scale)

    if kind == "lion":
        mr = int(hr * 1.38)
        draw.ellipse([hx - mr, hy - mr, hx + mr, hy + mr], fill=C["fur_mane"], outline=C["outline"], width=4)

    draw.ellipse([hx - hr, hy - hr, hx + hr, hy + hr], fill=body_color, outline=C["outline"], width=4)

    # Ears / Horns / Trunk / Antlers
    if kind in ("donkey", "hare"):
        draw.ellipse([hx - int(12 * scale), hy - hr - int(48 * scale), hx + int(4 * scale), hy - hr + 6], fill=body_color, outline=C["outline"], width=3)
        draw.ellipse([hx + int(4 * scale), hy - hr - int(44 * scale), hx + int(20 * scale), hy - hr + 6], fill=body_color, outline=C["outline"], width=3)
    elif kind == "elephant":
        # Trunk
        draw.polygon([(hx + d * int(hr * 0.6), hy), (hx + d * int(hr * 1.45), hy + int(95 * scale)), (hx + d * int(hr * 0.95), hy + int(95 * scale)), (hx + d * int(hr * 0.3), hy + int(20 * scale))], fill=body_color, outline=C["outline"], width=4)
        # Tusk
        draw.polygon([(hx + d * int(hr * 0.5), hy + int(18 * scale)), (hx + d * int(hr * 1.15), hy + int(32 * scale)), (hx + d * int(hr * 0.5), hy + int(36 * scale))], fill=C["white"], outline=C["outline"], width=2)
    elif kind == "buffalo":
        # Curved horns
        draw.arc([hx - int(65 * scale), hy - int(68 * scale), hx + int(65 * scale), hy + int(15 * scale)], 180, 360, fill=C["outline"], width=int(10 * scale))
    elif kind == "antelope":
        draw.line([(hx, hy - hr), (hx - d * int(24 * scale), hy - hr - int(52 * scale))], fill=C["gold"], width=int(6 * scale))
        draw.line([(hx + d * int(10 * scale), hy - hr), (hx - d * int(8 * scale), hy - hr - int(48 * scale))], fill=C["gold"], width=int(6 * scale))

    # Open jaws with bone/stick for lion
    if extra in ("bone-in-throat", "stick-in-jaws"):
        jx1 = hx + d * int(10 * scale)
        jx2 = hx + d * int(62 * scale)
        left_x, right_x = min(jx1, jx2), max(jx1, jx2)
        draw.polygon([(left_x, hy - int(18 * scale)), (right_x, hy - int(28 * scale)), (right_x, hy + int(28 * scale)), (left_x, hy + int(18 * scale))], fill=C["crimson"], outline=C["outline"], width=3)
        stick_col = C["white"] if extra == "bone-in-throat" else C["bark"]
        sx = (left_x + right_x) // 2
        draw.line([(sx, hy - int(26 * scale)), (sx, hy + int(26 * scale))], fill=stick_col, width=int(8 * scale))

    # Eye
    ex = hx + d * int(hr * 0.35)
    ey = hy - int(hr * 0.15)
    draw.ellipse([ex - 5, ey - 5, ex + 5, ey + 5], fill=C["white"], outline=C["outline"], width=2)
    draw.ellipse([ex - 2, ey - 2, ex + 2, ey + 2], fill=C["outline"])


def draw_bird(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    scale: float = 1.0,
    kind: str = "crane",
    flip: bool = False,
    flying: bool = False,
) -> None:
    d = -1 if flip else 1
    col = {
        "crane": C["white"],
        "golden-mallard": C["gold_bright"],
        "white-mallard": C["white"],
        "woodpecker": C["teal"],
        "partridge": C["fur_brown"],
        "quail": C["fur_brown"],
        "crow": C["crow_black"],
    }.get(kind, C["white"])

    bw = int((92 if kind in ("crane", "golden-mallard", "white-mallard") else 54) * scale)
    bh = int((52 if kind in ("crane", "golden-mallard", "white-mallard") else 34) * scale)
    leg_h = 0 if flying else int((68 if kind == "crane" else 28) * scale)
    by = y - leg_h - bh // 2

    if not flying:
        for lx in (-int(12 * scale), int(12 * scale)):
            draw.line([(x + lx, by + bh // 2), (x + lx, y)], fill=C["saffron"], width=max(2, int(4 * scale)))

    draw.ellipse([x - bw // 2, by - bh // 2, x + bw // 2, by + bh // 2], fill=col, outline=C["outline"], width=4)
    if flying:
        draw.polygon([(x - int(15 * scale), by), (x - d * int(45 * scale), by - int(65 * scale)), (x + d * int(25 * scale), by - int(18 * scale))], fill=col, outline=C["outline"], width=3)

    # Neck & Head
    neck_h = int((65 if kind in ("crane", "golden-mallard", "white-mallard") else 18) * scale)
    hx = x + d * int(bw * 0.42)
    hy = by - neck_h
    if neck_h > 25:
        draw.line([(x + d * int(bw * 0.3), by - int(10 * scale)), (hx, hy)], fill=col, width=int(18 * scale))
    hr = int((22 if kind in ("crane", "golden-mallard", "white-mallard") else 16) * scale)
    draw.ellipse([hx - hr, hy - hr, hx + hr, hy + hr], fill=col, outline=C["outline"], width=3)
    if kind == "woodpecker":
        draw.polygon([(hx - hr, hy - hr), (hx - d * int(18 * scale), hy - hr - int(18 * scale)), (hx + int(6 * scale), hy - hr)], fill=C["crimson"], outline=C["outline"], width=2)
    # Beak
    beak_len = int((42 if kind == "crane" else 24) * scale)
    bx1, bx2 = hx + d * hr, hx + d * (hr + beak_len)
    draw.polygon([(bx1, hy - 6), (bx2, hy), (bx1, hy + 6)], fill=C["saffron"] if kind != "crow" else C["fur_grey"], outline=C["outline"], width=2)


def draw_crab(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0) -> None:
    r = int(28 * scale)
    draw.ellipse([x - int(r * 1.3), y - r, x + int(r * 1.3), y + r], fill=C["crab_red"], outline=C["outline"], width=3)
    # Pincers
    for dx in (-1, 1):
        draw.line([(x + dx * r, y - int(8 * scale)), (x + dx * int(r * 1.8), y - int(28 * scale))], fill=C["crab_red"], width=int(7 * scale))
        draw.ellipse([x + dx * int(r * 1.8) - 10, y - int(38 * scale), x + dx * int(r * 1.8) + 10, y - int(18 * scale)], fill=C["crab_red"], outline=C["outline"], width=2)


def draw_monkey_small(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0, flip: bool = False) -> None:
    d = -1 if flip else 1
    r = int(28 * scale)
    # Tail
    tx0, tx1 = min(x, x - d * int(70 * scale)), max(x, x - d * int(70 * scale))
    draw.arc([tx0, y - int(75 * scale), tx1, y], 0, 240, fill=C["fur_brown"], width=int(6 * scale))
    draw.ellipse([x - r, y - int(r * 1.6), x + r, y], fill=C["fur_brown"], outline=C["outline"], width=3)
    hy = y - int(r * 2.2)
    hr = int(22 * scale)
    draw.ellipse([x - hr, hy - hr, x + hr, hy + hr], fill=C["fur_brown"], outline=C["outline"], width=3)
    draw.ellipse([x - int(hr * 0.65), hy - int(hr * 0.55), x + int(hr * 0.65), hy + int(hr * 0.65)], fill=C["skin_warm"])


def render_story_scene(slug: str, scene_num: int) -> Image.Image:
    img = Image.new("RGB", (SCENE_W, SCENE_H), C["sky_day"])

    if slug == "the-golden-bowl":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 460, 820, 1.35)
            draw_person(draw, 880, 880, 1.05, role="grandmother")
            draw_person(draw, 1180, 895, 1.0, role="girl", flip=True)
            draw_bowl(draw, 1030, 855, 1.15, golden=False)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 360, 815, 1.2)
            draw_person(draw, 740, 885, 1.0, role="grandmother")
            draw_person(draw, 940, 900, 0.95, role="girl")
            draw_person(draw, 1340, 885, 1.1, role="hawker", flip=True, arm_raise=True)
            draw_bowl(draw, 1150, 875, 1.15, golden=True)
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 360, 815, 1.2)
            draw_person(draw, 760, 885, 1.05, role="grandmother")
            draw_person(draw, 960, 900, 0.95, role="girl")
            draw_person(draw, 1380, 885, 1.1, role="bodhisatta", flip=True, arm_raise=True)
            draw_bowl(draw, 1150, 780, 1.3, golden=True)
        else:
            draw = draw_backdrop(img, "river", "dawn")
            # Ferryboat on river
            draw.polygon([(1120, 720), (1560, 720), (1490, 785), (1190, 785)], fill=C["bark"], outline=C["outline"], width=4)
            draw_person(draw, 1340, 725, 0.88, role="bodhisatta", flip=True)
            draw_person(draw, 540, 920, 1.1, role="hawker", kneel=True, arm_raise=True)

    elif slug == "the-donkey-in-the-lions-skin":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "night")
            # Barley stalks
            for bx in range(320, 1520, 95):
                draw.line([(bx, 880), (bx, 765)], fill=C["gold"], width=5)
                draw.ellipse([bx - 8, 745, bx + 8, 775], fill=C["gold_bright"], outline=C["outline"], width=2)
            draw_quadruped(draw, 940, 885, 1.3, kind="donkey", extra="lion-pelt")
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "night")
            draw_quadruped(draw, 1320, 880, 1.25, kind="donkey", flip=True, extra="lion-pelt")
            for vx, role in [(420, "villager"), (640, "hunter"), (860, "merchant")]:
                draw_person(draw, vx, 895, 1.0, role=role, arm_raise=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 1180, 885, 1.3, kind="donkey", flip=True)
            # Fallen lion pelt on ground
            draw.rounded_rectangle([1360, 845, 1560, 900], radius=18, fill=C["fur_tawny"], outline=C["outline"], width=4)
            for vx, role in [(460, "villager"), (720, "merchant")]:
                draw_person(draw, vx, 890, 1.05, role=role, arm_raise=True)

    elif slug == "the-crane-and-the-crab-baka-jataka":
        if scene_num == 1:
            draw = draw_backdrop(img, "pond", "day")
            draw_bird(draw, 1160, 865, 1.35, kind="crane", flip=True)
            for fx, fy in [(460, 860), (640, 895), (820, 855)]:
                draw.ellipse([fx - 32, fy - 14, fx + 32, fy + 14], fill=C["saffron"], outline=C["outline"], width=3)
            draw_crab(draw, 960, 895, 1.1)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 960, 850, 1.3, kind="banyan")
            draw_bird(draw, 960, 620, 1.3, kind="crane")
            # Mound of fish bones under tree
            for bx in range(840, 1090, 42):
                draw.line([(bx - 18, 865), (bx + 18, 850)], fill=C["white"], width=5)
                draw.line([(bx - 15, 850), (bx + 15, 865)], fill=C["white"], width=5)
        elif scene_num == 3:
            draw = draw_backdrop(img, "pond", "day")
            draw_bird(draw, 960, 430, 1.4, kind="crane", flying=True)
            draw_crab(draw, 1030, 365, 1.15)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1340, 855, 1.25, kind="banyan")
            draw_bird(draw, 780, 460, 1.4, kind="crane", flying=True)
            draw_crab(draw, 855, 395, 1.25)

    elif slug == "the-lion-and-the-woodpecker":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 360, 845, 1.2)
            draw_quadruped(draw, 980, 885, 1.4, kind="lion", extra="bone-in-throat")
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 860, 885, 1.45, kind="lion", extra="stick-in-jaws")
            draw_bird(draw, 1145, 735, 1.25, kind="woodpecker", flip=True, flying=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1360, 845, 1.25)
            draw_quadruped(draw, 680, 885, 1.4, kind="lion")
            draw_bird(draw, 1280, 560, 1.25, kind="woodpecker", flip=True)

    elif slug == "the-golden-mallard":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 540, 825, 1.25)
            draw_person(draw, 920, 885, 1.0, role="grandmother")
            draw_person(draw, 1120, 900, 0.95, role="girl")
            draw_bird(draw, 1320, 330, 1.4, kind="golden-mallard", flip=True, flying=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 440, 825, 1.2)
            draw_bird(draw, 860, 875, 1.4, kind="golden-mallard")
            # Glowing golden feather
            draw.ellipse([980, 820, 1080, 855], fill=C["gold_bright"], outline=C["outline"], width=3)
            draw_person(draw, 1240, 885, 1.05, role="grandmother", flip=True, arm_raise=True)
            draw_person(draw, 1420, 900, 0.95, role="girl", flip=True)
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 480, 825, 1.25)
            draw_person(draw, 920, 885, 1.08, role="grandmother", arm_raise=True)
            draw_person(draw, 1180, 895, 0.95, role="girl", flip=True)
            draw_bird(draw, 1480, 350, 1.3, kind="golden-mallard", flip=True, flying=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 460, 825, 1.2)
            draw_person(draw, 860, 885, 1.05, role="grandmother", arm_raise=True)
            # Plucked white feathers on ground
            for fx in (980, 1060, 1140):
                draw.ellipse([fx, 870, fx + 55, 892], fill=C["white"], outline=C["outline"], width=2)
            draw_bird(draw, 1380, 320, 1.4, kind="white-mallard", flying=True)

    elif slug == "the-timid-hare-and-the-falling-sky":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 680, 845, 1.35, kind="palm")
            # Falling green Vilva fruit
            draw.ellipse([740, 650, 804, 714], fill=C["leaf_mid"], outline=C["outline"], width=4)
            draw_quadruped(draw, 940, 885, 1.2, kind="hare")
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 420, 845, 1.3, kind="palm")
            draw_quadruped(draw, 1180, 875, 1.28, kind="hare")
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 460, 875, 1.3, kind="elephant")
            draw_quadruped(draw, 860, 885, 1.15, kind="antelope")
            draw_quadruped(draw, 1220, 890, 1.15, kind="hare")
            draw_quadruped(draw, 1460, 890, 1.15, kind="hare")
        elif scene_num == 4:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 1340, 870, 1.45, kind="lion", flip=True)
            draw_quadruped(draw, 880, 890, 1.15, kind="hare")
            draw_quadruped(draw, 540, 880, 1.2, kind="antelope")
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 580, 845, 1.35, kind="palm")
            draw.ellipse([660, 845, 724, 905], fill=C["leaf_mid"], outline=C["outline"], width=4)
            draw_quadruped(draw, 940, 890, 1.2, kind="hare", flip=True)
            draw_quadruped(draw, 1280, 880, 1.4, kind="lion", flip=True)

    elif slug == "the-water-demons-of-the-desert":
        if scene_num == 1:
            draw = draw_backdrop(img, "desert", "day")
            draw_person(draw, 520, 885, 1.05, role="merchant", arm_raise=True)
            draw_person(draw, 880, 885, 1.05, role="bodhisatta", flip=True)
            # Cart wheel & cart
            draw.rectangle([1180, 760, 1460, 845], fill=C["bark"], outline=C["outline"], width=4)
            draw.pieslice([1200, 660, 1440, 840], 180, 360, fill=C["cream"], outline=C["outline"], width=4)
            draw.ellipse([1270, 805, 1370, 905], fill=C["bark"], outline=C["outline"], width=5)
        elif scene_num == 2:
            draw = draw_backdrop(img, "desert", "day")
            draw_person(draw, 620, 885, 1.05, role="merchant")
            draw_person(draw, 1180, 885, 1.08, role="yakkha", flip=True, arm_raise=True)
            draw_person(draw, 1380, 885, 1.05, role="yakkha", flip=True)
        elif scene_num == 3:
            draw = draw_backdrop(img, "desert", "dawn")
            # Overturned water jars spilling water
            for jx in (680, 860, 1040):
                draw.ellipse([jx, 845, jx + 95, 905], fill=C["saffron"], outline=C["outline"], width=4)
            draw_person(draw, 1320, 900, 1.05, role="merchant", kneel=True, flip=True)
        else:
            draw = draw_backdrop(img, "desert", "night")
            draw_person(draw, 640, 885, 1.1, role="bodhisatta", arm_raise=True)
            draw.rectangle([940, 760, 1240, 845], fill=C["bark"], outline=C["outline"], width=4)
            draw.pieslice([960, 660, 1220, 840], 180, 360, fill=C["cream"], outline=C["outline"], width=4)
            draw.ellipse([1040, 805, 1140, 905], fill=C["bark"], outline=C["outline"], width=5)
            # Upright intact water jars
            for jx in (1340, 1460):
                draw.ellipse([jx, 815, jx + 74, 905], fill=C["saffron"], outline=C["outline"], width=4)

    elif slug == "the-royal-elephant-and-the-stray-dog":
        if scene_num == 1:
            draw = draw_backdrop(img, "palace", "day")
            draw_quadruped(draw, 720, 880, 1.45, kind="elephant")
            draw_bowl(draw, 1020, 875, 1.1, golden=True)
            draw_quadruped(draw, 1220, 885, 0.85, kind="dog", flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "palace", "day")
            draw_quadruped(draw, 620, 880, 1.45, kind="elephant")
            draw_person(draw, 1280, 885, 1.05, role="villager", arm_raise=True)
            draw_quadruped(draw, 1460, 890, 0.85, kind="dog")
        elif scene_num == 3:
            draw = draw_backdrop(img, "palace", "day")
            draw_quadruped(draw, 640, 880, 1.45, kind="elephant")
            draw_person(draw, 1140, 885, 1.05, role="bodhisatta", flip=True, arm_raise=True)
            draw_person(draw, 1380, 885, 1.08, role="king", flip=True)
        else:
            draw = draw_backdrop(img, "palace", "day")
            draw_quadruped(draw, 740, 880, 1.45, kind="elephant")
            draw_quadruped(draw, 1040, 885, 0.9, kind="dog", flip=True)
            draw_person(draw, 1380, 885, 1.05, role="bodhisatta", flip=True)

    elif slug == "the-partridge-the-monkey-and-the-elephant":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1420, 845, 1.3, kind="banyan")
            draw_quadruped(draw, 540, 880, 1.4, kind="elephant")
            draw_monkey_small(draw, 920, 885, 1.25)
            draw_bird(draw, 1140, 885, 1.2, kind="partridge", flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 580, 880, 1.38, kind="elephant")
            draw_monkey_small(draw, 960, 885, 1.25, flip=True)
            draw_bird(draw, 1260, 885, 1.25, kind="partridge", flip=True)
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 960, 845, 1.38, kind="banyan")
            draw_quadruped(draw, 520, 880, 1.4, kind="elephant")
            draw_monkey_small(draw, 1320, 885, 1.25, flip=True)
            draw_bird(draw, 1480, 885, 1.2, kind="partridge", flip=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1360, 845, 1.35, kind="banyan")
            draw_quadruped(draw, 760, 880, 1.45, kind="elephant")
            draw_monkey_small(draw, 760, 640, 1.2)
            draw_bird(draw, 760, 485, 1.2, kind="partridge")

    elif slug == "the-patient-buffalo-and-the-mischievous-monkey":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 440, 845, 1.3, kind="banyan")
            draw_quadruped(draw, 980, 885, 1.42, kind="buffalo")
            draw_monkey_small(draw, 1110, 650, 1.2, flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 480, 845, 1.3, kind="banyan")
            draw_person(draw, 720, 760, 0.95, role="sprite", arm_raise=True)
            draw_quadruped(draw, 1180, 885, 1.42, kind="buffalo", flip=True)
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 500, 845, 1.3, kind="banyan")
            draw_person(draw, 740, 780, 0.95, role="sprite")
            draw_quadruped(draw, 1160, 885, 1.45, kind="buffalo", flip=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 460, 845, 1.25, kind="banyan")
            draw_quadruped(draw, 920, 885, 1.45, kind="buffalo")
            draw_monkey_small(draw, 1320, 560, 1.25, flip=True)

    elif slug == "the-quails-and-the-fowlers-net":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_bird(draw, 620, 875, 1.35, kind="quail")
            for qx in (860, 1020, 1180, 1340):
                draw_bird(draw, qx, 885, 1.05, kind="quail", flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            # Quails flying upward carrying woven net
            for qx in (680, 860, 1040, 1220):
                draw_bird(draw, qx, 380, 1.1, kind="quail", flying=True)
            draw.polygon([(620, 410), (1280, 410), (1340, 560), (560, 560)], outline=C["bark"], width=4)
            for nx in range(640, 1280, 80):
                draw.line([(nx, 410), (nx, 560)], fill=C["bark"], width=2)
            draw_person(draw, 380, 885, 1.05, role="hunter", arm_raise=True)
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_bird(draw, 780, 885, 1.2, kind="quail")
            draw_bird(draw, 980, 885, 1.2, kind="quail", flip=True)
            draw_bird(draw, 1180, 885, 1.1, kind="quail", flip=True)
            draw.polygon([(660, 620), (1280, 620), (1360, 820), (580, 820)], outline=C["bark"], width=4)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_person(draw, 640, 885, 1.1, role="hunter", arm_raise=True)
            draw.polygon([(820, 780), (1260, 780), (1320, 900), (760, 900)], outline=C["bark"], width=4)
            for qx in (920, 1040, 1160):
                draw_bird(draw, qx, 890, 1.0, kind="quail")
            draw_bird(draw, 1460, 320, 1.3, kind="quail", flying=True)

    elif slug == "the-woodpecker-the-tortoise-and-the-antelope":
        if scene_num == 1:
            draw = draw_backdrop(img, "pond", "day")
            draw_tree(draw, 1460, 840, 1.25)
            draw_quadruped(draw, 620, 875, 1.3, kind="antelope")
            draw.ellipse([960, 855, 1090, 905], fill=C["leaf_dark"], outline=C["outline"], width=4)
            draw_bird(draw, 1260, 580, 1.2, kind="woodpecker", flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "night")
            draw_quadruped(draw, 920, 880, 1.35, kind="antelope")
            # Hunter's snare stake & rope on leg
            draw.rectangle([1080, 825, 1104, 905], fill=C["bark"], outline=C["outline"], width=3)
            draw.line([(980, 865), (1092, 855)], fill=C["crimson"], width=6)
        elif scene_num == 3:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 760, 880, 1.35, kind="antelope")
            draw.line([(840, 865), (960, 865)], fill=C["crimson"], width=6)
            draw.ellipse([960, 845, 1095, 900], fill=C["leaf_dark"], outline=C["outline"], width=4)
            draw_bird(draw, 1140, 640, 1.25, kind="woodpecker", flip=True, flying=True)
        elif scene_num == 4:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 780, 880, 1.35, kind="antelope")
            draw.ellipse([920, 845, 1060, 900], fill=C["leaf_dark"], outline=C["outline"], width=4)
            draw.line([(850, 865), (940, 865)], fill=C["crimson"], width=5)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 380, 825, 1.15)
            draw_person(draw, 680, 885, 1.05, role="hunter", arm_raise=True)
            draw_bird(draw, 840, 660, 1.25, kind="woodpecker", flip=True, flying=True)
            draw_quadruped(draw, 1440, 855, 1.25, kind="antelope")

    elif slug == "the-flattered-crow-and-the-deceitful-jackal":
        if scene_num == 1:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 960, 850, 1.35, kind="banyan", red_fruits=True)
            draw_bird(draw, 920, 510, 1.3, kind="crow")
            draw_quadruped(draw, 1180, 885, 1.15, kind="jackal", flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 960, 850, 1.35, kind="banyan", red_fruits=True)
            draw_bird(draw, 940, 505, 1.38, kind="crow")
            draw_quadruped(draw, 740, 885, 1.2, kind="jackal")
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 960, 850, 1.35, kind="banyan", red_fruits=True)
            draw_bird(draw, 920, 505, 1.3, kind="crow")
            # Falling red Jambu fruits
            for fx, fy in [(880, 680), (960, 740), (910, 820)]:
                draw.ellipse([fx - 16, fy - 16, fx + 16, fy + 16], fill=C["crimson"], outline=C["outline"], width=3)
            draw_quadruped(draw, 820, 885, 1.2, kind="jackal")
            draw_person(draw, 1380, 790, 0.95, role="sprite", flip=True)

    elif slug == "the-kings-appraiser-and-the-measure-of-rice":
        if scene_num == 1:
            draw = draw_backdrop(img, "palace", "day")
            draw_person(draw, 540, 885, 1.1, role="king")
            draw_person(draw, 960, 885, 1.08, role="bodhisatta", arm_raise=True)
            draw_person(draw, 1360, 885, 1.05, role="merchant", flip=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "palace", "day")
            draw_person(draw, 540, 885, 1.1, role="king", arm_raise=True)
            draw_person(draw, 960, 885, 1.05, role="hawker")
            draw_person(draw, 1420, 885, 1.05, role="bodhisatta")
        elif scene_num == 3:
            draw = draw_backdrop(img, "palace", "day")
            draw_person(draw, 520, 885, 1.05, role="merchant", arm_raise=True)
            draw_quadruped(draw, 920, 880, 1.35, kind="horse")
            draw_quadruped(draw, 1320, 880, 1.35, kind="horse")
        else:
            draw = draw_backdrop(img, "palace", "day")
            draw_person(draw, 520, 885, 1.05, role="hawker", arm_raise=True)
            draw_bowl(draw, 740, 840, 1.15, golden=True)
            draw_quadruped(draw, 1080, 880, 1.35, kind="horse", flip=True)
            draw_person(draw, 1440, 885, 1.08, role="bodhisatta", flip=True)

    elif slug == "the-cloud-horse-and-the-demon-isle":
        if scene_num == 1:
            draw = draw_backdrop(img, "ocean", "day")
            draw_person(draw, 360, 885, 1.05, role="merchant")
            draw_person(draw, 560, 885, 1.05, role="bodhisatta")
            draw_person(draw, 1180, 885, 1.05, role="yakkha", flip=True, arm_raise=True)
        elif scene_num == 2:
            draw = draw_backdrop(img, "palace", "night")
            draw_person(draw, 580, 885, 1.1, role="bodhisatta", arm_raise=True)
            draw_person(draw, 860, 885, 1.05, role="merchant", flip=True)
            # Pile of white bones in palace corner
            for bx in range(1260, 1520, 48):
                draw.line([(bx - 22, 875), (bx + 22, 855)], fill=C["white"], width=6)
                draw.line([(bx - 18, 855), (bx + 18, 875)], fill=C["white"], width=6)
        elif scene_num == 3:
            draw = draw_backdrop(img, "ocean", "day")
            draw_quadruped(draw, 1080, 390, 1.4, kind="horse", flip=True, extra="wings")
            draw_person(draw, 380, 885, 1.08, role="bodhisatta", arm_raise=True)
            draw_person(draw, 580, 885, 1.0, role="merchant", arm_raise=True)
        else:
            draw = draw_backdrop(img, "ocean", "dawn")
            draw_quadruped(draw, 980, 420, 1.45, kind="horse", extra="wings")
            draw_person(draw, 960, 310, 0.85, role="bodhisatta")
            draw_person(draw, 830, 340, 0.8, role="merchant")

    else:
        draw = draw_backdrop(img, "forest", "day")
        draw_tree(draw, 960, 845, 1.3, kind="banyan")
        draw_person(draw, 640, 885, 1.05, role="bodhisatta", arm_raise=True)

    return img


def make_lqip_data_uri(img: Image.Image) -> str:
    small = img.convert("RGB").resize((LQIP_W, LQIP_H), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    small.save(buf, format="WEBP", quality=50, method=6)
    b64 = base64.b64encode(buf.getvalue()).decode("ascii")
    return f"data:image/webp;base64,{b64}"


def main() -> None:
    public_variants_dir = REPO_ROOT / "public" / "assets" / "images" / "katha" / "variants"
    public_variants_dir.mkdir(parents=True, exist_ok=True)

    segments_path = REPO_ROOT / "scripts" / "data" / "katha" / "out" / "jataka-tales" / "jataka-tales.segments.json"
    stories_path = REPO_ROOT / "scripts" / "data" / "katha" / "out" / "jataka-tales" / "jataka-tales.stories.json"
    segments = json.loads(segments_path.read_text(encoding="utf-8"))
    stories = json.loads(stories_path.read_text(encoding="utf-8"))
    story_by_id = {s["_id"]: s for s in stories}

    jataka_by_name: dict[str, Any] = {}
    jataka_by_asset: dict[str, Any] = {}
    jataka_images_list: list[dict[str, Any]] = []

    total_full_webp_bytes = 0
    total_thumb_webp_bytes = 0
    total_full_jpg_bytes = 0
    generated_now = 0
    reused_existing = 0

    for seg in sorted(segments, key=lambda x: (story_by_id[x["storyId"]].get("storySequence", 0), int(x.get("sceneNumber", 0)))):
        st = story_by_id[seg["storyId"]]
        slug = st["slug"]
        idx = int(seg["sceneNumber"])
        img_name = f"jataka_{slug}_scene_{idx}"
        asset_id = f"ASSET_TODO:jataka-{slug}-scene-{idx}"

        full_webp_path = public_variants_dir / f"{img_name}_full.webp"
        thumb_webp_path = public_variants_dir / f"{img_name}_thumb.webp"
        full_jpg_path = public_variants_dir / f"{img_name}_full.jpg"

        if full_webp_path.is_file() and thumb_webp_path.is_file() and full_jpg_path.is_file():
            with Image.open(full_webp_path) as im:
                lqip_uri = make_lqip_data_uri(im.convert("RGB"))
            reused_existing += 1
        else:
            scene_im = render_story_scene(slug, idx)
            scene_im.save(full_webp_path, format="WEBP", quality=86, method=6)
            scene_im.save(full_jpg_path, format="JPEG", quality=88, optimize=True)
            thumb = scene_im.resize((THUMB_W, THUMB_H), Image.Resampling.LANCZOS)
            thumb.save(thumb_webp_path, format="WEBP", quality=82, method=6)
            lqip_uri = make_lqip_data_uri(scene_im)
            generated_now += 1

        fwebp_b = full_webp_path.stat().st_size
        twebp_b = thumb_webp_path.stat().st_size
        fjpg_b = full_jpg_path.stat().st_size

        total_full_webp_bytes += fwebp_b
        total_thumb_webp_bytes += twebp_b
        total_full_jpg_bytes += fjpg_b

        web_full_webp = f"/assets/images/katha/variants/{img_name}_full.webp"
        web_thumb_webp = f"/assets/images/katha/variants/{img_name}_thumb.webp"
        web_full_jpg = f"/assets/images/katha/variants/{img_name}_full.jpg"

        entry_short = {
            "asset_id": asset_id,
            "original_filename": f"{img_name}.png",
            "full_webp": web_full_webp,
            "thumb_webp": web_thumb_webp,
            "full_jpg": web_full_jpg,
            "lqip": lqip_uri,
            "aspect_ratio": "16:9",
            "dimensions": {"width": SCENE_W, "height": SCENE_H},
        }
        jataka_by_name[img_name] = entry_short
        jataka_by_asset[asset_id] = entry_short

        briefs = seg.get("illustrationBriefs") or []
        moment_text = ""
        if briefs:
            briefs[0]["assetId"] = asset_id
            moment_text = briefs[0].get("altText") or briefs[0].get("prompt") or ""

        loc = seg.get("localizedBlocks") or {}
        for lang in ("en", "hi", "gu"):
            for blk in loc.get(lang) or []:
                if blk.get("type") == "illustration":
                    blk["assetId"] = asset_id
                    blk["assetUrl"] = web_full_webp
                    blk["images"] = {
                        "fullWebp": web_full_webp,
                        "thumbWebp": web_thumb_webp,
                        "fullJpg": web_full_jpg,
                        "lqip": lqip_uri,
                    }

        jataka_images_list.append(
            {
                "asset_id": asset_id,
                "image_name": img_name,
                "original_filename": f"{img_name}.png",
                "aspect_ratio": "16:9",
                "dimensions": {
                    "width": SCENE_W,
                    "height": SCENE_H,
                    "original": {"width": SCENE_W, "height": SCENE_H},
                    "full": {"width": SCENE_W, "height": SCENE_H},
                    "thumb": {"width": THUMB_W, "height": THUMB_H},
                    "lqip": {"width": LQIP_W, "height": LQIP_H},
                },
                "full_webp": web_full_webp,
                "thumb_webp": web_thumb_webp,
                "full_jpg": web_full_jpg,
                "lqip": lqip_uri,
                "file_sizes": {
                    "original_kb": round(fjpg_b / 1024, 2),
                    "full_webp_kb": round(fwebp_b / 1024, 2),
                    "thumb_webp_kb": round(twebp_b / 1024, 2),
                    "full_jpg_kb": round(fjpg_b / 1024, 2),
                },
                "story_title": st.get("titleEn", slug),
                "moment": moment_text,
            }
        )

    segments_path.write_text(json.dumps(segments, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    now_iso = datetime.datetime.now(datetime.timezone.utc).isoformat()
    jataka_root = REPO_ROOT / "scrapper" / "data" / "katha" / "jataka-tales"
    jataka_root.mkdir(parents=True, exist_ok=True)
    jataka_manifest = {
        "collection": "Jataka Tales Katha Story Illustrations",
        "total_images": len(jataka_images_list),
        "generated_at": now_iso,
        "target_directory": "/assets/images/katha/variants/",
        "stats": {
            "total_full_webp_mb": round(total_full_webp_bytes / (1024 * 1024), 2),
            "total_thumb_webp_mb": round(total_thumb_webp_bytes / (1024 * 1024), 2),
            "total_full_jpg_mb": round(total_full_jpg_bytes / (1024 * 1024), 2),
        },
        "by_image_name": jataka_by_name,
        "by_asset_id": jataka_by_asset,
        "images": jataka_images_list,
    }
    (jataka_root / "image_variants_manifest.json").write_text(
        json.dumps(jataka_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    panch_path = REPO_ROOT / "scrapper" / "data" / "katha" / "panchatantra" / "image_variants_manifest.json"
    panch = json.loads(panch_path.read_text(encoding="utf-8"))
    merged_by_name = dict(panch["by_image_name"])
    merged_by_name.update(jataka_by_name)
    merged_by_asset = dict(panch["by_asset_id"])
    merged_by_asset.update(jataka_by_asset)
    panch_images = list(panch.get("images") or [])
    panch_names = {x.get("image_name") for x in panch_images if isinstance(x, dict)}
    merged_images = panch_images + [x for x in jataka_images_list if x["image_name"] not in panch_names]

    merged_manifest = {
        "collection": "Katha Story Illustrations (Panchatantra + Jataka Tales)",
        "total_images": len(merged_by_name),
        "generated_at": now_iso,
        "target_directory": "/assets/images/katha/variants/",
        "stats": panch.get("stats", {}),
        "by_image_name": merged_by_name,
        "by_asset_id": merged_by_asset,
        "images": merged_images,
    }
    (public_variants_dir / "manifest.json").write_text(
        json.dumps(merged_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    print(
        f"[OK] Jataka Tales scenes ready: {len(jataka_images_list)}/82 "
        f"(generated_now={generated_now}, reused={reused_existing}, merged_manifest={len(merged_by_name)})"
    )


if __name__ == "__main__":
    main()
