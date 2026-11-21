#!/usr/bin/env python3
"""
generate_panchatantra_scenes.py
---------------------------------------------------------------------------
Regenerates all 39 Panchatantra (World 1) story scene illustrations in the
unified 16:9 (1920x1080) flat-vector paper-cutout style matching Jataka Tales
(World 2) and Vikram & Betaal (World 3).

Outputs _full.webp (1920x1080), _thumb.webp (480x270), _full.jpg (1920x1080),
and 24x14 base64 WebP lqip into public/assets/images/katha/variants/ and
updates both Panchatantra and merged public manifests.
---------------------------------------------------------------------------
"""

from __future__ import annotations

import datetime
import json
import sys
from pathlib import Path
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "scripts"))

from generate_jataka_scenes import (  # noqa: E402
    C,
    LQIP_H,
    LQIP_W,
    SCENE_H,
    SCENE_W,
    THUMB_H,
    THUMB_W,
    draw_backdrop,
    draw_bird,
    draw_bowl,
    draw_crab,
    draw_hut,
    draw_monkey_small,
    draw_person,
    draw_quadruped,
    draw_tree,
    make_lqip_data_uri,
)

PANCH_MANIFEST = REPO_ROOT / "scrapper" / "data" / "katha" / "panchatantra" / "image_variants_manifest.json"
PUBLIC_VARIANTS = REPO_ROOT / "public" / "assets" / "images" / "katha" / "variants"


def render_panchatantra_scene(image_name: str) -> Image.Image:
    img = Image.new("RGB", (SCENE_W, SCENE_H), C["sky_day"])

    if image_name.startswith("blue_jackal_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "forest", "night")
            draw_hut(draw, 440, 820, 1.2)
            # Indigo dye vat
            draw.rounded_rectangle([880, 740, 1140, 900], radius=18, fill=(42, 68, 148), outline=C["outline"], width=5)
            draw_quadruped(draw, 1010, 780, 1.1, kind="jackal")
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 420, 845, 1.3)
            # Blue Jackal on rock throne
            draw.rounded_rectangle([840, 810, 1100, 905], radius=16, fill=C["palace_arch"], outline=C["outline"], width=4)
            draw_quadruped(draw, 970, 825, 1.25, kind="jackal")
            draw.ellipse([930, 680, 1010, 760], fill=(42, 86, 178), outline=C["outline"], width=3)
            draw_quadruped(draw, 560, 885, 1.25, kind="lion")
            draw_quadruped(draw, 1420, 885, 1.15, kind="antelope", flip=True)
        else:
            draw = draw_backdrop(img, "forest", "night")
            draw_quadruped(draw, 960, 880, 1.25, kind="jackal")
            draw_quadruped(draw, 540, 885, 1.3, kind="lion")
            draw_quadruped(draw, 1380, 885, 1.1, kind="jackal", flip=True)

    elif image_name.startswith("brahman_dream_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "palace", "day")
            draw.line([(960, 140), (960, 420)], fill=C["bark"], width=5)
            draw_bowl(draw, 960, 450, 1.4, golden=False)
            draw_person(draw, 960, 895, 1.05, role="bodhisatta", kneel=True)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "palace", "day")
            draw_person(draw, 560, 885, 1.05, role="bodhisatta", arm_raise=True)
            draw_quadruped(draw, 1060, 885, 1.25, kind="buffalo", flip=True)
            draw_quadruped(draw, 1420, 885, 1.2, kind="horse", flip=True)
        else:
            draw = draw_backdrop(img, "palace", "day")
            draw_person(draw, 760, 885, 1.08, role="bodhisatta", arm_raise=True)
            # Shattered pot shards on floor
            for sx in (1040, 1120, 1200):
                draw.polygon([(sx, 870), (sx + 48, 845), (sx + 65, 895)], fill=C["saffron"], outline=C["outline"], width=3)

    elif image_name.startswith("crane_crab_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "pond", "day")
            draw_bird(draw, 1160, 865, 1.35, kind="crane", flip=True)
            for fx, fy in [(480, 860), (660, 895), (840, 855)]:
                draw.ellipse([fx - 32, fy - 14, fx + 32, fy + 14], fill=C["saffron"], outline=C["outline"], width=3)
            draw_crab(draw, 980, 895, 1.1)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1340, 850, 1.25)
            draw_bird(draw, 760, 420, 1.4, kind="crane", flying=True)
            draw_crab(draw, 835, 355, 1.15)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1340, 855, 1.25)
            draw_bird(draw, 860, 470, 1.4, kind="crane", flying=True)
            draw_crab(draw, 935, 405, 1.25)

    elif image_name.startswith("crows_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 960, 850, 1.35)
            draw_bird(draw, 880, 495, 1.25, kind="crow")
            draw_bird(draw, 1040, 505, 1.25, kind="crow", flip=True)
            # Cobra coil at tree base
            draw.arc([890, 790, 1030, 895], 180, 360, fill=C["fur_dark"], width=16)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "river", "day")
            draw_bird(draw, 960, 360, 1.35, kind="crow", flying=True)
            # Golden necklace dangling from beak
            draw.ellipse([1015, 365, 1065, 435], outline=C["gold_bright"], width=8)
            draw_person(draw, 540, 885, 1.05, role="grandmother", arm_raise=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1180, 850, 1.3)
            draw_person(draw, 580, 885, 1.08, role="hunter", arm_raise=True)
            draw_person(draw, 780, 885, 1.05, role="villager", arm_raise=True)
            draw_bird(draw, 1120, 495, 1.25, kind="crow", flip=True)

    elif image_name.startswith("donkey_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "forest", "night")
            draw_quadruped(draw, 780, 885, 1.3, kind="donkey")
            draw_quadruped(draw, 1220, 885, 1.15, kind="jackal", flip=True)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "night")
            draw_quadruped(draw, 960, 880, 1.35, kind="donkey")
            draw_quadruped(draw, 1340, 885, 1.15, kind="jackal", flip=True)
        else:
            draw = draw_backdrop(img, "forest", "dawn")
            draw_quadruped(draw, 1160, 885, 1.3, kind="donkey", flip=True)
            draw_person(draw, 560, 885, 1.08, role="villager", arm_raise=True)
            draw_person(draw, 780, 885, 1.05, role="hunter", arm_raise=True)

    elif image_name.startswith("hare_lion_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_quadruped(draw, 560, 880, 1.4, kind="lion")
            draw_quadruped(draw, 1080, 885, 1.15, kind="antelope", flip=True)
            draw_quadruped(draw, 1380, 890, 1.15, kind="hare", flip=True)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "dawn")
            draw_quadruped(draw, 680, 880, 1.42, kind="lion")
            draw_quadruped(draw, 1220, 890, 1.2, kind="hare", flip=True)
        else:
            draw = draw_backdrop(img, "forest", "day")
            # Stone well
            draw.rounded_rectangle([840, 740, 1140, 905], radius=16, fill=C["palace_arch"], outline=C["outline"], width=4)
            draw.ellipse([860, 725, 1120, 785], fill=C["water_deep"], outline=C["outline"], width=4)
            draw_quadruped(draw, 680, 880, 1.35, kind="lion")
            draw_quadruped(draw, 1280, 890, 1.15, kind="hare", flip=True)

    elif image_name.startswith("jackal_drum_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "forest", "dawn")
            draw_tree(draw, 1320, 850, 1.3)
            # War drum
            draw.rounded_rectangle([1180, 760, 1360, 895], radius=24, fill=C["crimson"], outline=C["outline"], width=4)
            draw_quadruped(draw, 620, 885, 1.2, kind="jackal")
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1360, 850, 1.25)
            draw.rounded_rectangle([1120, 760, 1300, 895], radius=24, fill=C["crimson"], outline=C["outline"], width=4)
            draw_quadruped(draw, 840, 885, 1.22, kind="jackal")
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw.rounded_rectangle([880, 760, 1080, 895], radius=24, fill=C["crimson"], outline=C["outline"], width=4)
            draw.ellipse([930, 790, 1030, 870], fill=C["outline"])
            draw_quadruped(draw, 680, 885, 1.25, kind="jackal")

    elif image_name.startswith("lion_makers_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1460, 845, 1.25)
            for bx in (860, 940, 1020):
                draw.line([(bx - 24, 880), (bx + 24, 860)], fill=C["white"], width=8)
            draw_person(draw, 540, 885, 1.05, role="merchant", arm_raise=True)
            draw_person(draw, 720, 885, 1.05, role="bodhisatta")
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "dawn")
            draw_tree(draw, 1460, 845, 1.3)
            draw_person(draw, 1440, 560, 0.85, role="bodhisatta", flip=True)
            draw_person(draw, 580, 885, 1.05, role="merchant", arm_raise=True)
            draw_quadruped(draw, 980, 885, 1.38, kind="lion")
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw_tree(draw, 1480, 845, 1.3)
            draw_person(draw, 1460, 560, 0.85, role="bodhisatta", flip=True)
            draw_quadruped(draw, 840, 880, 1.45, kind="lion")
            draw_person(draw, 460, 885, 1.05, role="merchant", flip=True, arm_raise=True)

    elif image_name.startswith("mongoose_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "palace", "day")
            draw_quadruped(draw, 820, 885, 1.05, kind="jackal")
            draw.arc([1040, 775, 1210, 895], 180, 360, fill=C["fur_dark"], width=18)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw_hut(draw, 480, 825, 1.25)
            draw_person(draw, 1180, 885, 1.08, role="grandmother", flip=True, arm_raise=True)
            draw_quadruped(draw, 860, 890, 0.95, kind="jackal")
        else:
            draw = draw_backdrop(img, "forest", "dawn")
            draw_hut(draw, 480, 825, 1.25)
            draw_person(draw, 960, 895, 1.08, role="grandmother", kneel=True)
            draw_person(draw, 1240, 885, 1.05, role="bodhisatta", flip=True)

    elif image_name.startswith("monkey_croc_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "river", "day")
            draw_tree(draw, 540, 845, 1.3, red_fruits=True)
            draw_monkey_small(draw, 560, 530, 1.2)
            # Crocodile in water
            draw.rounded_rectangle([1040, 720, 1460, 785], radius=24, fill=C["leaf_dark"], outline=C["outline"], width=4)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "river", "day")
            draw.rounded_rectangle([760, 710, 1220, 780], radius=24, fill=C["leaf_dark"], outline=C["outline"], width=4)
            draw_monkey_small(draw, 960, 715, 1.25)
        else:
            draw = draw_backdrop(img, "river", "day")
            draw_tree(draw, 520, 845, 1.3, red_fruits=True)
            draw_monkey_small(draw, 540, 525, 1.25)
            draw.rounded_rectangle([1020, 730, 1440, 795], radius=24, fill=C["leaf_dark"], outline=C["outline"], width=4)

    elif image_name.startswith("monkey_wedge_") or image_name == "monkey_and_wedge_scene":
        draw = draw_backdrop(img, "forest", "day")
        draw_tree(draw, 1460, 845, 1.25)
        # Half-sawn timber log with wooden wedge
        draw.rounded_rectangle([640, 790, 1280, 895], radius=22, fill=C["bark"], outline=C["outline"], width=4)
        draw.polygon([(940, 735), (985, 735), (968, 825), (955, 825)], fill=C["gold"], outline=C["outline"], width=3)
        if "noon_break" in image_name:
            draw_person(draw, 440, 885, 1.05, role="villager")
        else:
            draw_monkey_small(draw, 960, 795, 1.35)

    elif image_name.startswith("three_fishes_"):
        draw = draw_backdrop(img, "pond", "night" if "scene_2" in image_name else "day")
        for fx, fy, col in [(460, 855, C["gold_bright"]), (720, 885, C["saffron"]), (980, 855, C["crimson"])]:
            draw.ellipse([fx - 42, fy - 18, fx + 42, fy + 18], fill=col, outline=C["outline"], width=3)
        if "scene_3" in image_name:
            draw_person(draw, 1340, 885, 1.08, role="hunter", flip=True, arm_raise=True)

    elif image_name.startswith("turtle_geese_"):
        if "scene_1" in image_name:
            draw = draw_backdrop(img, "pond", "day")
            draw_bird(draw, 680, 865, 1.25, kind="golden-mallard")
            draw_bird(draw, 1240, 865, 1.25, kind="golden-mallard", flip=True)
            draw.ellipse([890, 845, 1030, 900], fill=C["leaf_dark"], outline=C["outline"], width=4)
        elif "scene_2" in image_name:
            draw = draw_backdrop(img, "forest", "day")
            draw.line([(680, 415), (1240, 415)], fill=C["bark"], width=10)
            draw_bird(draw, 640, 405, 1.25, kind="golden-mallard", flying=True)
            draw_bird(draw, 1280, 405, 1.25, kind="golden-mallard", flip=True, flying=True)
            draw.ellipse([895, 420, 1025, 480], fill=C["leaf_dark"], outline=C["outline"], width=4)
        else:
            draw = draw_backdrop(img, "forest", "day")
            draw.line([(680, 355), (1240, 355)], fill=C["bark"], width=10)
            draw_bird(draw, 640, 345, 1.2, kind="golden-mallard", flying=True)
            draw_bird(draw, 1280, 345, 1.2, kind="golden-mallard", flip=True, flying=True)
            draw.ellipse([900, 620, 1020, 680], fill=C["leaf_dark"], outline=C["outline"], width=4)
            draw_person(draw, 760, 895, 0.95, role="villager", arm_raise=True)
            draw_person(draw, 1140, 895, 0.95, role="merchant", flip=True, arm_raise=True)
    else:
        draw = draw_backdrop(img, "forest", "day")
        draw_tree(draw, 960, 845, 1.3)

    return img


def main() -> None:
    panch = json.loads(PANCH_MANIFEST.read_text(encoding="utf-8"))
    pub_path = PUBLIC_VARIANTS / "manifest.json"
    pub = json.loads(pub_path.read_text(encoding="utf-8"))

    updated = 0
    for img_name, entry in sorted(panch["by_image_name"].items()):
        if "anchor_sprite" in img_name:
            continue

        im = render_panchatantra_scene(img_name)
        full_webp = PUBLIC_VARIANTS / f"{img_name}_full.webp"
        thumb_webp = PUBLIC_VARIANTS / f"{img_name}_thumb.webp"
        full_jpg = PUBLIC_VARIANTS / f"{img_name}_full.jpg"

        im.save(full_webp, format="WEBP", quality=86, method=6)
        im.save(full_jpg, format="JPEG", quality=88, optimize=True)
        im.resize((THUMB_W, THUMB_H), Image.Resampling.LANCZOS).save(thumb_webp, format="WEBP", quality=82, method=6)
        lqip_uri = make_lqip_data_uri(im)

        entry["lqip"] = lqip_uri
        entry["aspect_ratio"] = "16:9"
        entry["dimensions"] = {"width": SCENE_W, "height": SCENE_H}

        aid = entry.get("asset_id")
        if aid and aid in panch["by_asset_id"]:
            panch["by_asset_id"][aid]["lqip"] = lqip_uri
            panch["by_asset_id"][aid]["dimensions"] = {"width": SCENE_W, "height": SCENE_H}

        if img_name in pub.get("by_image_name", {}):
            pub["by_image_name"][img_name]["lqip"] = lqip_uri
            pub["by_image_name"][img_name]["dimensions"] = {"width": SCENE_W, "height": SCENE_H}
        if aid and aid in pub.get("by_asset_id", {}):
            pub["by_asset_id"][aid]["lqip"] = lqip_uri
            pub["by_asset_id"][aid]["dimensions"] = {"width": SCENE_W, "height": SCENE_H}

        for item in panch.get("images", []):
            if item.get("image_name") == img_name:
                item["lqip"] = lqip_uri
                item["dimensions"]["width"] = SCENE_W
                item["dimensions"]["height"] = SCENE_H
        for item in pub.get("images", []):
            if item.get("image_name") == img_name:
                item["lqip"] = lqip_uri
                item["dimensions"]["width"] = SCENE_W
                item["dimensions"]["height"] = SCENE_H

        updated += 1

    now_iso = datetime.datetime.now(datetime.timezone.utc).isoformat()
    panch["generated_at"] = now_iso
    pub["generated_at"] = now_iso
    PANCH_MANIFEST.write_text(json.dumps(panch, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    pub_path.write_text(json.dumps(pub, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[OK] Updated all {updated} Panchatantra (World 1) scenes to consistent 16:9 paper-cutout style.")


if __name__ == "__main__":
    main()
