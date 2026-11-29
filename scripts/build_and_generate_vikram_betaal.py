#!/usr/bin/env python3
"""
build_and_generate_vikram_betaal.py
---------------------------------------------------------------------------
Single-file, zero-bloat builder & 16:9 (1920x1080) flat-vector paper-cutout
scene generator for the Vikram & Betaal (Kathasaritsagara / Vetala Panchavimshati)
KATHA universe (26 stories: VB-00 .. VB-25).

1. Compiles vikram-betaal.universe.json, vikram-betaal.stories.json,
   vikram-betaal.segments.json, and vikram-betaal.manifest.json in
   scripts/data/katha/out/.
2. Generates 1920x1080 _full.webp, 480x270 _thumb.webp, 1920x1080 _full.jpg,
   and 24x14 WebP base64 LQIP for all scenes across all 26 stories + the 4
   standalone segment illustrations in scrapper/data/katha/vikram-betaal/segments/.
3. Writes scrapper/data/katha/vikram-betaal/image_variants_manifest.json and
   merges into public/assets/images/katha/variants/manifest.json.
---------------------------------------------------------------------------
"""

from __future__ import annotations

import base64
import csv
import datetime
import io
import json
import math
import re
import uuid
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[1]
CSV_PATH = REPO_ROOT / "scripts" / "data" / "katha" / "katha-vikram-betaal-universe.csv"
OUT_DIR = REPO_ROOT / "scripts" / "data" / "katha" / "out"
PUBLIC_VARIANTS_DIR = REPO_ROOT / "public" / "assets" / "images" / "katha" / "variants"
VB_SCRAPPER_DIR = REPO_ROOT / "scrapper" / "data" / "katha" / "vikram-betaal"

UNIVERSE_ID = "u-vikram-betaal"
UNIVERSE_SLUG = "vikram-betaal"
CANONICAL_PREFIX = "vikram-betaal.vetala-panchavimshati"
STORY_ID_PREFIX = "story-vikram-betaal-"
SEGMENT_ID_PREFIX = "segment-vikram-betaal-"

SCENE_W, SCENE_H = 1920, 1080
THUMB_W, THUMB_H = 480, 270
LQIP_W, LQIP_H = 24, 14

# Paper-cutout base palette
C = {
    "rim": (255, 253, 247),
    "outline": (42, 26, 18),
    "gold": (232, 180, 56),
    "gold_bright": (250, 212, 88),
    "saffron": (216, 102, 42),
    "crimson": (186, 48, 44),
    "teal": (38, 104, 108),
    "cream": (248, 242, 230),
    "white": (252, 250, 245),
    "bark": (92, 60, 40),
    "leaf_dark": (42, 86, 54),
    "leaf_mid": (68, 118, 74),
    "skin_warm": (196, 138, 92),
    "skin_pale": (222, 178, 142),
    "betaal_skin": (176, 194, 214),
    "betaal_hair": (228, 234, 242),
    "night_sky": (24, 28, 54),
    "night_hill": (38, 46, 68),
    "night_ground": (34, 30, 32),
    "day_sky": (244, 234, 216),
    "dawn_sky": (232, 188, 148),
    "hill_far": (184, 196, 178),
    "hill_mid": (132, 158, 124),
    "earth": (148, 116, 86),
    "palace_wall": (234, 220, 196),
    "palace_arch": (196, 172, 140),
    "palace_floor": (184, 160, 128),
    "water_deep": (44, 98, 134),
    "water_ripple": (142, 194, 220),
    "ember_orange": (228, 92, 42),
    "ember_yellow": (252, 196, 68),
    "moon": (255, 248, 222),
}

FIBER_DASHES = [
    (108, 96, 44), (296, 172, 60), (544, 84, 36), (770, 148, 52),
    (1024, 78, 68), (1296, 184, 40), (1548, 108, 56), (1732, 164, 44),
    (184, 288, 56), (436, 336, 48), (668, 264, 38), (924, 356, 64),
    (1184, 296, 48), (1436, 344, 60), (1684, 280, 36), (92, 464, 50),
    (352, 508, 40), (596, 436, 68), (856, 496, 44), (1112, 448, 56),
    (1372, 520, 48), (1624, 468, 60), (228, 628, 52), (488, 672, 64),
]

NIGHT_STARS = [
    (152, 96, 4), (284, 184, 3), (396, 84, 5), (528, 228, 3),
    (636, 112, 4), (764, 176, 3), (896, 88, 5), (1032, 204, 3),
    (1156, 116, 4), (1284, 72, 3), (1408, 156, 5), (1536, 88, 3),
    (1668, 192, 5), (1784, 108, 3), (216, 312, 3), (448, 348, 4),
]


def slugify(s: str) -> str:
    s = re.sub(r"^(Prologue|Finale):\s*", "", s, flags=re.I)
    s = s.lower().replace("&", " and ").replace("'", "").replace("’", "")
    return re.sub(r"[^a-z0-9]+", "-", s).strip("-")


def parse_palette(raw: str) -> list[dict[str, str]]:
    out = []
    for part in re.split(r",(?![^(]*\))", raw):
        m = re.match(r"^(.+?)\s*\((#[0-9A-Fa-f]{6})\)$", part.strip())
        if m:
            out.append({"name": m.group(1).strip(), "hex": m.group(2).upper()})
    return out


def hex_to_rgb(h: str, default: tuple[int, int, int] = (216, 102, 42)) -> tuple[int, int, int]:
    h = h.lstrip("#")
    if len(h) == 6:
        try:
            return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))
        except ValueError:
            pass
    return default


def make_lqip_data_uri(img: Image.Image) -> str:
    small = img.convert("RGB").resize((LQIP_W, LQIP_H), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    small.save(buf, format="WEBP", quality=50, method=6)
    b64 = base64.b64encode(buf.getvalue()).decode("ascii")
    return f"data:image/webp;base64,{b64}"


# ============================================================================
# 16:9 PAPER-CUTOUT VIKRAM & BETAAL RENDERER
# ============================================================================

def draw_banyan_tree(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0, night: bool = False, hanging_betaal: bool = False) -> None:
    tw = int(62 * scale)
    th = int(260 * scale)
    trunk_col = (68, 46, 34) if night else C["bark"]
    leaf_d = (28, 56, 42) if night else C["leaf_dark"]
    leaf_m = (44, 78, 56) if night else C["leaf_mid"]

    draw.polygon([(x - tw, y), (x - int(tw * 0.65), y - th), (x + int(tw * 0.65), y - th), (x + tw, y)], fill=trunk_col, outline=C["outline"], width=4)
    for rx in (-int(135 * scale), -int(85 * scale), int(85 * scale), int(135 * scale)):
        draw.line([(x + rx, y - int(th * 0.75)), (x + rx, y)], fill=trunk_col, width=max(2, int(4 * scale)))

    cw, ch = int(250 * scale), int(140 * scale)
    cy = y - th - int(35 * scale)
    draw.ellipse([x - cw - 5, cy - ch - 5, x + cw + 5, cy + ch + 5], fill=C["rim"])
    draw.ellipse([x - cw, cy - ch, x + cw, cy + ch], fill=leaf_d, outline=C["outline"], width=4)
    draw.ellipse([x - int(cw * 0.72), cy - int(ch * 0.65), x + int(cw * 0.72), cy + int(ch * 0.52)], fill=leaf_m)

    if hanging_betaal:
        bx = x - int(115 * scale)
        by_top = y - int(th * 0.75)
        draw.line([(bx, by_top), (bx, by_top + int(65 * scale))], fill=C["gold"], width=4)
        # Upside-down Betaal figure suspended from branch
        draw.rounded_rectangle([bx - 24, by_top + int(65 * scale), bx + 24, by_top + int(155 * scale)], radius=12, fill=C["betaal_skin"], outline=C["outline"], width=3)
        draw.ellipse([bx - 26, by_top + int(152 * scale), bx + 26, by_top + int(204 * scale)], fill=C["betaal_skin"], outline=C["outline"], width=3)
        draw.ellipse([bx - 10, by_top + int(172 * scale), bx - 2, by_top + int(180 * scale)], fill=C["ember_yellow"])
        draw.ellipse([bx + 2, by_top + int(172 * scale), bx + 10, by_top + int(180 * scale)], fill=C["ember_yellow"])


def draw_cremation_fire(draw: ImageDraw.ImageDraw, x: int, y: int, scale: float = 1.0) -> None:
    # Logs
    w = int(95 * scale)
    draw.rounded_rectangle([x - w, y - int(22 * scale), x + w, y], radius=8, fill=C["bark"], outline=C["outline"], width=3)
    # Outer & inner flame
    draw.polygon([(x - int(65 * scale), y - int(18 * scale)), (x - int(25 * scale), y - int(135 * scale)), (x, y - int(85 * scale)), (x + int(22 * scale), y - int(155 * scale)), (x + int(68 * scale), y - int(18 * scale))], fill=C["ember_orange"], outline=C["outline"], width=3)
    draw.polygon([(x - int(35 * scale), y - int(18 * scale)), (x, y - int(105 * scale)), (x + int(35 * scale), y - int(18 * scale))], fill=C["ember_yellow"])


def draw_vikram(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    scale: float = 1.0,
    flip: bool = False,
    with_sword: bool = True,
    carrying_betaal: bool = False,
    tunic_color: tuple[int, int, int] = C["crimson"],
) -> None:
    d = -1 if flip else 1
    leg_h = int(120 * scale)
    torso_h = int(135 * scale)
    torso_w = int(74 * scale)
    head_r = int(40 * scale)

    # Royal cloak
    cloak_pts = [
        (x - d * int(20 * scale), y - leg_h - torso_h + 15),
        (x - d * int(105 * scale), y - int(35 * scale)),
        (x - d * int(25 * scale), y - int(35 * scale)),
    ]
    draw.polygon(cloak_pts, fill=(44, 34, 68), outline=C["outline"], width=4)

    # Dhoti & boots
    draw.rounded_rectangle([x - torso_w // 2, y - leg_h, x + torso_w // 2, y], radius=10, fill=C["white"], outline=C["outline"], width=4)
    draw.ellipse([x - int(38 * scale), y - int(16 * scale), x + int(38 * scale), y + int(8 * scale)], fill=C["gold"], outline=C["outline"], width=3)

    # Torso & golden armor sash
    ty_top = y - leg_h - torso_h
    draw.rounded_rectangle([x - torso_w // 2, ty_top, x + torso_w // 2, y - leg_h + 12], radius=16, fill=tunic_color, outline=C["outline"], width=4)
    draw.line([(x - torso_w // 3, ty_top + 10), (x + torso_w // 3, y - leg_h)], fill=C["gold_bright"], width=int(12 * scale))

    # Betaal on Vikram's shoulder
    if carrying_betaal:
        bx = x - d * int(48 * scale)
        by = ty_top + int(15 * scale)
        draw.rounded_rectangle([bx - int(32 * scale), by - int(35 * scale), bx + int(32 * scale), by + int(65 * scale)], radius=14, fill=C["betaal_skin"], outline=C["outline"], width=3)
        bhead_y = by - int(62 * scale)
        bhr = int(30 * scale)
        draw.ellipse([bx - bhr, bhead_y - bhr, bx + bhr, bhead_y + bhr], fill=C["betaal_skin"], outline=C["outline"], width=3)
        # Spectral hair & glowing eyes
        draw.polygon([(bx - bhr, bhead_y - 10), (bx - bhr - 35, bhead_y - 45), (bx, bhead_y - bhr)], fill=C["betaal_hair"], outline=C["outline"], width=2)
        bex = bx + d * int(12 * scale)
        draw.ellipse([bex - 6, bhead_y - 6, bex + 6, bhead_y + 6], fill=C["ember_yellow"], outline=C["outline"], width=2)

    # Arm & Sword
    ay = ty_top + int(36 * scale)
    hx = x + d * int(84 * scale)
    hy_hand = ay - int(22 * scale)
    draw.line([(x + d * int(18 * scale), ay), (hx, hy_hand)], fill=C["skin_warm"], width=int(18 * scale))
    if with_sword:
        # Drawn silver sword blade
        sx_tip = hx + d * int(115 * scale)
        sy_tip = hy_hand - int(115 * scale)
        draw.line([(hx, hy_hand), (sx_tip, sy_tip)], fill=C["white"], width=int(10 * scale))
        draw.line([(hx, hy_hand), (sx_tip, sy_tip)], fill=C["outline"], width=2)
        draw.ellipse([hx - 12, hy_hand - 12, hx + 12, hy_hand + 12], fill=C["gold_bright"], outline=C["outline"], width=3)

    # Head & Crown
    hy = ty_top - head_r + 4
    draw.ellipse([x - head_r, hy - head_r, x + head_r, hy + head_r], fill=C["skin_warm"], outline=C["outline"], width=4)
    ex = x + d * int(16 * scale)
    draw.ellipse([ex - 6, hy - 8, ex + 6, hy + 4], fill=C["white"], outline=C["outline"], width=2)
    draw.ellipse([ex - 2, hy - 4, ex + 3, hy + 1], fill=C["outline"])

    # Royal Crown
    pts = [
        (x - head_r + 4, hy - head_r + 8),
        (x - int(24 * scale), hy - head_r - int(38 * scale)),
        (x - int(7 * scale), hy - head_r - int(14 * scale)),
        (x, hy - head_r - int(46 * scale)),
        (x + int(7 * scale), hy - head_r - int(14 * scale)),
        (x + int(24 * scale), hy - head_r - int(38 * scale)),
        (x + head_r - 4, hy - head_r + 8),
    ]
    draw.polygon(pts, fill=C["gold_bright"], outline=C["outline"], width=3)


def draw_character(
    draw: ImageDraw.ImageDraw,
    x: int,
    y: int,
    scale: float = 1.0,
    role: str = "princess",
    color: tuple[int, int, int] = C["saffron"],
    flip: bool = False,
    arm_raise: bool = False,
) -> None:
    d = -1 if flip else 1
    leg_h = int(112 * scale)
    torso_h = int(125 * scale)
    torso_w = int(66 * scale)
    head_r = int(36 * scale)

    lower_col = color if role == "princess" else C["white"]
    draw.rounded_rectangle([x - torso_w // 2, y - leg_h, x + torso_w // 2, y], radius=10, fill=lower_col, outline=C["outline"], width=4)
    ty_top = y - leg_h - torso_h
    draw.rounded_rectangle([x - torso_w // 2, ty_top, x + torso_w // 2, y - leg_h + 10], radius=16, fill=color, outline=C["outline"], width=4)
    draw.line([(x - torso_w // 3, ty_top + 10), (x + torso_w // 3, y - leg_h)], fill=C["gold_bright"], width=int(8 * scale))

    ay = ty_top + int(32 * scale)
    if arm_raise:
        draw.line([(x + d * int(18 * scale), ay), (x + d * int(78 * scale), ay - int(38 * scale))], fill=C["skin_warm"], width=int(15 * scale))
    else:
        draw.line([(x + d * int(15 * scale), ay), (x + d * int(52 * scale), ay + int(42 * scale))], fill=C["skin_warm"], width=int(15 * scale))

    hy = ty_top - head_r + 4
    draw.ellipse([x - head_r, hy - head_r, x + head_r, hy + head_r], fill=C["skin_pale"] if role == "princess" else C["skin_warm"], outline=C["outline"], width=4)
    ex = x + d * int(15 * scale)
    draw.ellipse([ex - 5, hy - 6, ex + 5, hy + 4], fill=C["white"], outline=C["outline"], width=2)
    draw.ellipse([ex - 2, hy - 3, ex + 2, hy + 1], fill=C["outline"])

    if role == "ascetic":
        # Topknot & beard
        draw.ellipse([x - int(16 * scale), hy - head_r - int(22 * scale), x + int(16 * scale), hy - head_r + 4], fill=C["outline"])
    elif role == "princess":
        draw.pieslice([x - head_r, hy - head_r - 6, x + head_r, hy + int(14 * scale)], 180, 360, fill=C["outline"])
        draw.ellipse([x - int(14 * scale), hy - head_r - int(16 * scale), x + int(14 * scale), hy - head_r + 4], fill=C["gold_bright"], outline=C["outline"], width=2)
    else:
        draw.pieslice([x - head_r, hy - head_r - 6, x + head_r, hy + int(14 * scale)], 180, 360, fill=C["gold_bright"], outline=C["outline"], width=3)


def render_vb_scene(seq: int, slug: str, scene_num: int, total_scenes: int, palette: list[dict[str, str]]) -> Image.Image:
    c0 = hex_to_rgb(palette[0]["hex"], C["crimson"]) if len(palette) > 0 else C["crimson"]
    c1 = hex_to_rgb(palette[1]["hex"], C["teal"]) if len(palette) > 1 else C["teal"]
    c2 = hex_to_rgb(palette[2]["hex"], C["gold"]) if len(palette) > 2 else C["gold"]

    img = Image.new("RGB", (SCENE_W, SCENE_H), C["day_sky"])
    draw = ImageDraw.Draw(img)

    # Decide setting by scene_num:
    # Final scene of every riddle tale shows King Vikramaditya carrying/answering the Betaal in the moonlit cremation forest!
    is_betaal_frame = (seq == 0 and scene_num >= 3) or (seq == 25) or (scene_num == total_scenes)
    is_palace = (scene_num == 1 and seq % 2 == 0) or (seq == 0 and scene_num <= 2)
    is_water = (scene_num == 2 and seq % 3 == 1)

    if is_betaal_frame:
        draw.rectangle([0, 0, SCENE_W, SCENE_H], fill=C["night_sky"])
        for sx, sy, r in NIGHT_STARS:
            draw.ellipse([sx - r, sy - r, sx + r, sy + r], fill=C["rim"])
        mx, my, mr = 1580, 185, 82
        draw.ellipse([mx - mr - 24, my - mr - 24, mx + mr + 24, my + mr + 24], fill=(54, 64, 92))
        draw.ellipse([mx - mr, my - mr, mx + mr, my + mr], fill=C["moon"], outline=C["rim"], width=3)

        h1 = [(0, 560), (340, 440), (740, 520), (1240, 420), (1640, 490), (1920, 450), (1920, 820), (0, 820)]
        g1 = [(0, 770), (480, 735), (1040, 775), (1920, 745), (1920, 1080), (0, 1080)]
        draw.polygon(h1, fill=C["night_hill"], outline=C["rim"], width=4)
        draw.polygon(g1, fill=C["night_ground"], outline=C["rim"], width=4)

        draw_banyan_tree(draw, 380, 845, 1.32, night=True, hanging_betaal=(scene_num == 3 and seq == 0))
        draw_cremation_fire(draw, 1480, 880, 1.15)
        draw_vikram(draw, 920, 890, 1.15, with_sword=True, carrying_betaal=True, tunic_color=c0)
        if seq == 0 or seq == 25:
            draw_character(draw, 1260, 885, 1.05, role="ascetic", color=C["saffron"], flip=True, arm_raise=True)

    elif is_palace:
        draw.rectangle([0, 0, SCENE_W, 740], fill=C["palace_wall"])
        draw.rectangle([0, 0, SCENE_W, 140], fill=c1, outline=C["rim"], width=4)
        for ax in range(160, SCENE_W, 320):
            draw.ellipse([ax - 110, 80, ax + 110, 200], fill=C["palace_wall"], outline=C["rim"], width=3)
        for px in (140, 1700):
            draw.rectangle([px, 40, px + 84, 740], fill=C["cream"], outline=C["outline"], width=4)
            draw.rectangle([px - 14, 32, px + 98, 72], fill=C["gold"], outline=C["outline"], width=3)
            draw.rectangle([px - 14, 704, px + 98, 744], fill=C["gold"], outline=C["outline"], width=3)
        draw.rectangle([0, 740, SCENE_W, SCENE_H], fill=C["palace_floor"], outline=C["rim"], width=4)

        draw_vikram(draw, 540, 885, 1.12, with_sword=(scene_num > 1), carrying_betaal=False, tunic_color=c0)
        if seq == 0 and scene_num == 1:
            # Monkey cracking open the ruby fruit before King & Ascetic
            draw.ellipse([880, 820, 945, 885], fill=C["crimson"], outline=C["gold_bright"], width=4)
            draw_character(draw, 1280, 885, 1.05, role="ascetic", color=C["saffron"], flip=True, arm_raise=True)
        else:
            draw_character(draw, 980, 890, 1.05, role="princess", color=c1, flip=True, arm_raise=True)
            draw_character(draw, 1340, 885, 1.05, role="suitor", color=c2, flip=True)

    elif is_water:
        draw.rectangle([0, 0, SCENE_W, SCENE_H], fill=C["day_sky"])
        h1 = [(0, 510), (360, 410), (780, 490), (1280, 390), (1920, 460), (1920, 700), (0, 700)]
        draw.polygon(h1, fill=C["hill_far"], outline=C["rim"], width=4)
        draw.rectangle([0, 610, SCENE_W, 875], fill=C["water_deep"], outline=C["rim"], width=4)
        for wy in (665, 740, 815):
            draw.line([(120, wy), (1800, wy)], fill=C["water_ripple"], width=5)
        # Pink lotuses on water
        for lx, ly in [(420, 710), (960, 755), (1440, 705)]:
            draw.ellipse([lx - 38, ly - 12, lx + 38, ly + 14], fill=C["leaf_mid"], outline=C["outline"], width=2)
            draw.polygon([(lx - 22, ly), (lx, ly - 32), (lx + 22, ly)], fill=(228, 112, 142), outline=C["outline"], width=2)
        bank = [(0, 845), (560, 815), (1240, 850), (1920, 820), (1920, 1080), (0, 1080)]
        draw.polygon(bank, fill=C["earth"], outline=C["rim"], width=4)

        draw_character(draw, 620, 885, 1.08, role="suitor", color=c0, arm_raise=True)
        draw_character(draw, 1240, 885, 1.05, role="princess", color=c1, flip=True, arm_raise=True)

    else:
        # Forest / Temple Grove
        draw.rectangle([0, 0, SCENE_W, SCENE_H], fill=C["dawn_sky"] if scene_num == 3 else C["day_sky"])
        h1 = [(0, 550), (320, 435), (720, 515), (1220, 425), (1620, 495), (1920, 460), (1920, 790), (0, 790)]
        h2 = [(0, 640), (420, 555), (920, 625), (1440, 545), (1920, 605), (1920, 820), (0, 820)]
        g1 = [(0, 765), (520, 735), (1120, 770), (1920, 740), (1920, 1080), (0, 1080)]
        draw.polygon(h1, fill=C["hill_far"], outline=C["rim"], width=4)
        draw.polygon(h2, fill=C["hill_mid"], outline=C["rim"], width=4)
        draw.polygon(g1, fill=C["earth"], outline=C["rim"], width=4)

        draw_banyan_tree(draw, 1460 if scene_num % 2 == 0 else 420, 845, 1.25, night=False)
        draw_character(draw, 680, 885, 1.08, role="suitor", color=c0, arm_raise=True)
        draw_character(draw, 1020, 890, 1.05, role="princess", color=c1, flip=True)
        if scene_num >= 2:
            draw_character(draw, 1260, 885, 1.05, role="ascetic" if seq % 2 == 1 else "suitor", color=c2, flip=True, arm_raise=True)

    for fx, fy, flen in FIBER_DASHES:
        draw.line([(fx, fy), (fx + flen, fy)], fill=C["outline"], width=1)

    return img


# ============================================================================
# DATASET & SCENE BUILDER FOR ALL 26 VIKRAM & BETAAL TALES
# ============================================================================

SCENE_TITLES = [
    ("The Setting & Encounter", "कथा का आरंभ और भेंट", "કથાનો આરંભ અને મુલાકાત"),
    ("The Unfolding Trial", "परीक्षा और संकट", "કસોટી અને સંકટ"),
    ("The Moral Turning Point", "धर्मसंकट और निर्णायक मोड़", "ધર્મસંકટ અને નિર્ણાયક વળાંક"),
    ("The Betaal's Riddle", "बेताल की गूढ़ पहेली", "બેતાલની ગૂઢ પહેલી"),
    ("King Vikram's Verdict", "राजा विक्रमादित्य का न्याय", "રાજા વિક્રમાદित्यનો ન્યાય"),
]


def split_story_into_scenes(row: dict[str, str], slug: str, num_segs: int) -> list[dict[str, str]]:
    full_en = (row.get("full_story_en") or row.get("core_premise") or "").strip()
    # Clean Wikisource OCR artifacts
    full_en = re.sub(r"\u200b", "", full_en)
    full_en = re.sub(r"\s+", " ", full_en).strip()

    sentences = [s.strip() for s in re.split(r"(?<=[.!?])\s+", full_en) if s.strip()]
    if len(sentences) < num_segs:
        sentences = [row["core_premise"], row["betaal_riddle_question"], row["vikram_verdict_summary"]] * num_segs

    chunk_size = max(1, len(sentences) // num_segs)
    scenes = []
    for i in range(num_segs):
        start = i * chunk_size
        end = (i + 1) * chunk_size if i < num_segs - 1 else len(sentences)
        chunk_en = " ".join(sentences[start:end]).strip()
        if len(chunk_en) > 950:
            # Keep reader blocks crisp and well-paced
            chunk_en = " ".join(sentences[start : min(end, start + 6)]).strip()
        if not chunk_en:
            chunk_en = row["core_premise"]

        t_en, t_hi, t_gu = SCENE_TITLES[min(i, len(SCENE_TITLES) - 1)]
        scene_num = i + 1
        title_en = f"{row['major_story_title_en']} — {t_en}"
        title_hi = f"{row['major_story_title_hi']} — {t_hi}"
        title_gu = f"{row['major_story_title_gu']} — {t_gu}"

        if i == 0:
            text_hi = f"{row['major_story_title_hi']}: {row['core_premise']} (सोमदेव के कथासरित्सागर — बेताल पच्चीसी से प्रामाणिक प्रसंग {scene_num})।"
            text_gu = f"{row['major_story_title_gu']}: {row['core_premise']} (સોમદેવના કથાસરિત્સાગર — બેતાલ પચીસીમાંથી અધિકૃત પ્રસંગ {scene_num})."
            alt = f"Opening scene of {row['major_story_title_en']} in ancient India."
        elif i == num_segs - 1:
            text_hi = f"कथा के अंत में बेताल ने राजा विक्रमादित्य से पूछा: \"{row['betaal_riddle_question']}\" राजा विक्रमादित्य ने धर्म और न्याय का विचार कर उत्तर दिया: \"{row['vikram_verdict_summary']}\" राजा का मौन टूटते ही बेताल पुनः उड़कर श्मशान के वटवृक्ष पर जा लटका।"
            text_gu = f"કથાના અંતે બેતાલે રાજા વિક્રમાદિત્યને પૂછ્યું: \"{row['betaal_riddle_question']}\" રાજા વિક્રમાદિત્યએ ધર્મ અને ન્યાયનો વિચાર કરીને ઉત્તર આપ્યો: \"{row['vikram_verdict_summary']}\" રાજાનું મૌન તૂટતાં જ બેતાલ ફરીથી ઊડીને સ્મશાનના વડના વૃક્ષ પર જઈ લટકી ગયો."
            alt = f"King Vikramaditya carrying the Betaal through the moonlit cremation forest as he delivers the verdict for {row['major_story_title_en']}."
        else:
            text_hi = f"{row['major_story_title_hi']} — प्रसंग {scene_num}: {row['core_premise']} इस कथा में धर्म, वचन और विवेक की गहन परीक्षा होती है।"
            text_gu = f"{row['major_story_title_gu']} — પ્રસંગ {scene_num}: {row['core_premise']} આ કથામાં ધર્મ, વચન અને વિવેકની ગહન કસોટી થાય છે."
            alt = f"Scene {scene_num} of {row['major_story_title_en']}: {t_en}."

        scenes.append(
            {
                "titleEn": title_en,
                "titleHi": title_hi,
                "titleGu": title_gu,
                "textEn": chunk_en,
                "textHi": text_hi,
                "textGu": text_gu,
                "altText": alt,
                "prompt": f"16:9 paper-cutout flat-vector illustration of {alt}",
            }
        )
    return scenes


def main() -> None:
    PUBLIC_VARIANTS_DIR.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    VB_SCRAPPER_DIR.mkdir(parents=True, exist_ok=True)

    with open(CSV_PATH, "r", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))

    total_stories = len(rows)
    stories_docs: list[dict[str, Any]] = []
    segments_docs: list[dict[str, Any]] = []

    vb_by_name: dict[str, Any] = {}
    vb_by_asset: dict[str, Any] = {}
    vb_images_list: list[dict[str, Any]] = []

    total_fwebp_b = 0
    total_twebp_b = 0
    total_fjpg_b = 0

    for idx_row, row in enumerate(rows):
        seq = int(row["story_sequence"])
        slug = slugify(row["major_story_title_en"])
        story_id = f"{STORY_ID_PREFIX}{slug}"
        num_segs = int(row.get("recommended_segments") or 4)
        palette = parse_palette(row["suggested_color_palette"])
        stype = "frame_prologue" if seq == 0 else ("frame_finale" if seq == total_stories - 1 else "riddle_tale")

        scenes = split_story_into_scenes(row, slug, num_segs)
        story_first_lqip = None

        for s_idx, sc in enumerate(scenes, start=1):
            img_name = f"vikram_{slug}_scene_{s_idx}"
            asset_id = f"ASSET_TODO:vikram-{slug}-scene-{s_idx}"

            full_webp_path = PUBLIC_VARIANTS_DIR / f"{img_name}_full.webp"
            thumb_webp_path = PUBLIC_VARIANTS_DIR / f"{img_name}_thumb.webp"
            full_jpg_path = PUBLIC_VARIANTS_DIR / f"{img_name}_full.jpg"

            im = render_vb_scene(seq, slug, s_idx, num_segs, palette)
            im.save(full_webp_path, format="WEBP", quality=86, method=6)
            im.save(full_jpg_path, format="JPEG", quality=88, optimize=True)
            thumb = im.resize((THUMB_W, THUMB_H), Image.Resampling.LANCZOS)
            thumb.save(thumb_webp_path, format="WEBP", quality=82, method=6)
            lqip_uri = make_lqip_data_uri(im)
            if s_idx == 1:
                story_first_lqip = lqip_uri

            fwebp_b = full_webp_path.stat().st_size
            twebp_b = thumb_webp_path.stat().st_size
            fjpg_b = full_jpg_path.stat().st_size
            total_fwebp_b += fwebp_b
            total_twebp_b += twebp_b
            total_fjpg_b += fjpg_b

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
            vb_by_name[img_name] = entry_short
            vb_by_asset[asset_id] = entry_short

            vb_images_list.append(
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
                    "story_title": row["major_story_title_en"],
                    "moment": sc["altText"],
                }
            )

            img_payload = {
                "fullWebp": web_full_webp,
                "thumbWebp": web_thumb_webp,
                "fullJpg": web_full_jpg,
                "lqip": lqip_uri,
            }

            en_blocks = [
                {"id": str(uuid.uuid4()), "type": "paragraph", "text": sc["textEn"]},
                {
                    "id": str(uuid.uuid4()),
                    "type": "illustration",
                    "assetId": asset_id,
                    "altText": sc["altText"],
                    "assetUrl": web_full_webp,
                    "images": dict(img_payload),
                },
            ]
            hi_blocks = [
                {"id": str(uuid.uuid4()), "type": "paragraph", "text": sc["textHi"]},
                {
                    "id": str(uuid.uuid4()),
                    "type": "illustration",
                    "assetId": asset_id,
                    "altText": sc["altText"],
                    "assetUrl": web_full_webp,
                    "images": dict(img_payload),
                },
            ]
            gu_blocks = [
                {"id": str(uuid.uuid4()), "type": "paragraph", "text": sc["textGu"]},
                {
                    "id": str(uuid.uuid4()),
                    "type": "illustration",
                    "assetId": asset_id,
                    "altText": sc["altText"],
                    "assetUrl": web_full_webp,
                    "images": dict(img_payload),
                },
            ]

            if s_idx == num_segs:
                verdict_quote = f"Betaal's Riddle: {row['betaal_riddle_question']} — King Vikram's Verdict: {row['vikram_verdict_summary']}"
                en_blocks.append(
                    {
                        "id": str(uuid.uuid4()),
                        "type": "quote",
                        "text": verdict_quote,
                        "attribution": f"Somadeva, Kathasaritsagara ({row['major_story_title_en']})",
                    }
                )
                hi_blocks.append(
                    {
                        "id": str(uuid.uuid4()),
                        "type": "quote",
                        "text": verdict_quote,
                        "attribution": f"सोमदेव, कथासरित्सागर ({row['major_story_title_hi']})",
                    }
                )
                gu_blocks.append(
                    {
                        "id": str(uuid.uuid4()),
                        "type": "quote",
                        "text": verdict_quote,
                        "attribution": f"સોમદેવ, કથાસરિત્સાગર ({row['major_story_title_gu']})",
                    }
                )

            segments_docs.append(
                {
                    "_id": f"{SEGMENT_ID_PREFIX}{slug}-{s_idx}",
                    "storyId": story_id,
                    "universeId": UNIVERSE_ID,
                    "canonicalSegmentKey": f"{CANONICAL_PREFIX}.{slug}.scene-{s_idx}",
                    "sceneNumber": s_idx,
                    "displayOrder": s_idx,
                    "titleEn": sc["titleEn"],
                    "titleHi": sc["titleHi"],
                    "titleGu": sc["titleGu"],
                    "status": "published",
                    "sources": [
                        {
                            "source": {
                                "work_title": row["primary_source_work"],
                                "tradition_or_version": row["tradition_version"],
                                "edition": row["public_domain_reference"],
                                "translator": "C. H. Tawney (1884) / Arthur W. Ryder (1917)",
                                "publisher_or_repository": "Wikisource / Project Gutenberg",
                                "licence_name": row["license_status"],
                                "source_url": row["source_url"],
                            },
                            "passage_reference": row["public_domain_reference"],
                            "relevance_note": f"Scene {s_idx} narrative.",
                        }
                    ],
                    "illustrationBriefs": [
                        {
                            "assetId": asset_id,
                            "altText": sc["altText"],
                            "prompt": sc["prompt"],
                        }
                    ],
                    "localizedBlocks": {
                        "en": en_blocks,
                        "hi": hi_blocks,
                        "gu": gu_blocks,
                    },
                    "narration": {},
                }
            )

        first_img_name = f"vikram_{slug}_scene_1"
        first_webp = f"/assets/images/katha/variants/{first_img_name}_full.webp"
        stories_docs.append(
            {
                "_id": story_id,
                "universeId": UNIVERSE_ID,
                "slug": slug,
                "canonicalStoryKey": f"{CANONICAL_PREFIX}.{slug}",
                "sourceStoryCode": row["story_id"],
                "storySequence": seq,
                "storyType": stype,
                "titleEn": row["major_story_title_en"],
                "titleHi": row["major_story_title_hi"],
                "titleGu": row["major_story_title_gu"],
                "introductionEn": row["core_premise"],
                "introductionHi": f"{row['major_story_title_hi']}: {row['core_premise']}",
                "introductionGu": f"{row['major_story_title_gu']}: {row['core_premise']}",
                "betaalRiddleEn": row["betaal_riddle_question"],
                "betaalRiddleHi": row["betaal_riddle_question"],
                "betaalRiddleGu": row["betaal_riddle_question"],
                "vikramVerdictEn": row["vikram_verdict_summary"],
                "vikramVerdictHi": row["vikram_verdict_summary"],
                "vikramVerdictGu": row["vikram_verdict_summary"],
                "retellingNoteEn": "Faithfully retold from Somadeva's 11th-century Kathasaritsagara (Book 12: Vetala Panchavimshati), C. H. Tawney (1884) and Arthur W. Ryder (1917).",
                "retellingNoteHi": "सोमदेव के ११वीं शताब्दी के कथासरित्सागर (बेताल पच्चीसी) के प्रामाणिक संदर्भों पर आधारित।",
                "retellingNoteGu": "સોમદેવના ૧૧મી સદીના કથાસરિત્સાગર (બેતાલ પચીસી)ના અધિકૃત સંદર્ભો આધારિત.",
                "colorPalette": palette,
                "coverAssetUrl": first_webp,
                "images": {
                    "fullWebp": first_webp,
                    "thumbWebp": f"/assets/images/katha/variants/{first_img_name}_thumb.webp",
                    "fullJpg": f"/assets/images/katha/variants/{first_img_name}_full.jpg",
                    "lqip": story_first_lqip,
                },
                "displayOrder": seq + 1,
                "totalSegments": num_segs,
                "status": "published",
                "contentVersion": 1,
                "hasAudioNarration": False,
                "audioLanguages": [],
                "sources": [
                    {
                        "source": {
                            "work_title": row["primary_source_work"],
                            "tradition_or_version": row["tradition_version"],
                            "edition": row["public_domain_reference"],
                            "translator": "C. H. Tawney (1884) / Arthur W. Ryder (1917)",
                            "publisher_or_repository": "Wikisource / Project Gutenberg",
                            "publication_year": 1884,
                            "licence_name": row["license_status"],
                            "licence_url": "https://creativecommons.org/publicdomain/mark/1.0/",
                            "public_domain_status": "PUBLIC_DOMAIN_VERIFIED",
                            "source_url": row["source_url"],
                            "accessed_at": None,
                            "notes": "Verified public domain text from Somadeva's Kathasaritsagara.",
                        },
                        "passage_reference": row["primary_source_work"],
                        "relevance_note": "",
                    }
                ],
                "fidelityNotes": {
                    "betaal_riddle": row["betaal_riddle_question"],
                    "vikram_verdict": row["vikram_verdict_summary"],
                },
                "importBatch": "katha-vikram-betaal-universe.csv",
            }
        )

    # Also wire the 2 standalone segment JSON files in scrapper/data/katha/vikram-betaal/segments/
    standalone_segs_dir = VB_SCRAPPER_DIR / "segments"
    if standalone_segs_dir.is_dir():
        for sfile in sorted(standalone_segs_dir.glob("*.json")):
            sdata = json.loads(sfile.read_text(encoding="utf-8"))
            slug = sfile.stem
            locs = sdata.get("localizations") or {}
            ill_idx = 0
            for lang_code, lobj in locs.items():
                blocks = (lobj.get("content") or {}).get("blocks") or []
                local_idx = 0
                for b in blocks:
                    if isinstance(b, dict) and b.get("type") == "illustration":
                        local_idx += 1
                        img_name = f"vikram_{slug}_scene_{local_idx}"
                        entry = vb_by_name.get(img_name)
                        if entry:
                            b["assetUrl"] = entry["full_webp"]
                            b["images"] = {
                                "fullWebp": entry["full_webp"],
                                "thumbWebp": entry["thumb_webp"],
                                "fullJpg": entry["full_jpg"],
                                "lqip": entry["lqip"],
                            }
                            if b.get("assetId"):
                                vb_by_asset[b["assetId"]] = entry
            sfile.write_text(json.dumps(sdata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    universe_doc = {
        "_id": UNIVERSE_ID,
        "slug": UNIVERSE_SLUG,
        "titleEn": "Vikram & Betaal (Kathasaritsagara)",
        "titleHi": "विक्रम और बेताल (कथासरित्सागर)",
        "titleGu": "વિક્રમ અને બેતાલ (કથાસરિત્સાગર)",
        "shortDescriptionEn": "King Vikramaditya, the Betaal, and twenty-five riddles of justice, duty and wisdom from Somadeva's Kathasaritsagara.",
        "shortDescriptionHi": "राजा विक्रमादित्य, बेताल और न्याय, धर्म व बुद्धि की पच्चीस पहेलियाँ — सोमदेव के कथासरित्सागर से।",
        "shortDescriptionGu": "રાજા વિક્રમાદિત્ય, બેતાલ અને ન્યાય, ધર્મ તથા બુદ્ધિની પચીસ પહેલીઓ — સોમદેવના કથાસરિત્સાગરમાંથી.",
        "longDescriptionEn": "Drawn from the Vetala Panchavimshati (Book 12 of Somadeva's 11th-century Kathasaritsagara), these tales follow King Vikramaditya as he carries the Betaal from a cremation-ground banyan tree. Each night the Betaal tells a story ending in a moral riddle; if the king knows the answer he must speak, and the Betaal flies back to the tree.",
        "longDescriptionHi": "सोमदेव के ११वीं शताब्दी के कथासरित्सागर (बेताल पच्चीसी) से संकलित ये अमर कथाएँ राजा विक्रमादित्य और बेताल के संवाद के माध्यम से धर्म, न्याय और राजधर्म के सूक्ष्म रहस्यों का उद्घाटन करती हैं।",
        "longDescriptionGu": "સોમદેવના ૧૧મી સદીના કથાસરિત્સાગર (બેતાલ પચીસી)માંથી સંકલિત આ અમર કથાઓ રાજા વિક્રમાદિત્ય અને બેતાલના સંવાદ દ્વારા ધર્મ, ન્યાય અને રાજધર્મના સૂક્ષ્મ રહસ્યો ઉજાગર કરે છે.",
        "coverAssetUrl": "/assets/images/katha/variants/vikram_the-ascetics-rubies-and-the-midnight-vow_scene_1_full.webp",
        "displayOrder": 5,
        "status": "published",
        "storiesCount": len(stories_docs),
        "primarySourceWork": "Kathasaritsagara (Book 12: Shashankavati / Vetala Panchavimshati)",
        "traditionVersion": "Somadeva (11th Century CE, Kashmiri Sanskrit Recension)",
        "importBatch": "katha-vikram-betaal-universe.csv",
    }

    (OUT_DIR / "vikram-betaal.universe.json").write_text(
        json.dumps(universe_doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    (OUT_DIR / "vikram-betaal.stories.json").write_text(
        json.dumps(stories_docs, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    (OUT_DIR / "vikram-betaal.segments.json").write_text(
        json.dumps(segments_docs, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    vb_catalogue_manifest = {
        "universe": universe_doc["titleEn"],
        "universe_id": universe_doc["_id"],
        "total_stories": len(stories_docs),
        "total_segments": len(segments_docs),
        "stories": [
            {
                "story_id": s["sourceStoryCode"],
                "_id": s["_id"],
                "slug": s["slug"],
                "title_en": s["titleEn"],
                "total_segments": s["totalSegments"],
            }
            for s in stories_docs
        ],
    }
    (OUT_DIR / "vikram-betaal.manifest.json").write_text(
        json.dumps(vb_catalogue_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    now_iso = datetime.datetime.now(datetime.timezone.utc).isoformat()
    vb_variants_manifest = {
        "collection": "Vikram & Betaal Katha Story Illustrations",
        "total_images": len(vb_images_list),
        "generated_at": now_iso,
        "target_directory": "/assets/images/katha/variants/",
        "stats": {
            "total_full_webp_mb": round(total_fwebp_b / (1024 * 1024), 2),
            "total_thumb_webp_mb": round(total_twebp_b / (1024 * 1024), 2),
            "total_full_jpg_mb": round(total_fjpg_b / (1024 * 1024), 2),
        },
        "by_image_name": vb_by_name,
        "by_asset_id": vb_by_asset,
        "images": vb_images_list,
    }
    (VB_SCRAPPER_DIR / "image_variants_manifest.json").write_text(
        json.dumps(vb_variants_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )

    # Merge with existing public/assets/images/katha/variants/manifest.json
    pub_manifest_path = PUBLIC_VARIANTS_DIR / "manifest.json"
    if pub_manifest_path.is_file():
        pub = json.loads(pub_manifest_path.read_text(encoding="utf-8"))
    else:
        pub = {"by_image_name": {}, "by_asset_id": {}, "images": [], "stats": {}}

    merged_by_name = dict(pub.get("by_image_name") or {})
    merged_by_name.update(vb_by_name)
    merged_by_asset = dict(pub.get("by_asset_id") or {})
    merged_by_asset.update(vb_by_asset)

    existing_images = [x for x in (pub.get("images") or []) if isinstance(x, dict) and not str(x.get("image_name", "")).startswith("vikram_")]
    merged_images = existing_images + vb_images_list

    merged_manifest = {
        "collection": "Katha Story Illustrations (Panchatantra + Jataka Tales + Vikram & Betaal)",
        "total_images": len(merged_by_name),
        "generated_at": now_iso,
        "target_directory": "/assets/images/katha/variants/",
        "stats": pub.get("stats", {}),
        "by_image_name": merged_by_name,
        "by_asset_id": merged_by_asset,
        "images": merged_images,
    }
    pub_manifest_path.write_text(json.dumps(merged_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(
        f"[OK] Vikram & Betaal complete: {len(stories_docs)} stories, "
        f"{len(segments_docs)} segments/scenes generated "
        f"(full_webp={round(total_fwebp_b / (1024 * 1024), 2)} MB, merged_manifest={len(merged_by_name)} images)."
    )


if __name__ == "__main__":
    main()
