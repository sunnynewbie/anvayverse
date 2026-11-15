# -*- coding: utf-8 -*-
"""
Full Live Sync Script:
1. Replaces old image plates and copies new 16:9 widescreen scene illustrations to scrapper/data/katha/panchatantra/images/.
2. Generates responsive variants (fullWebp, thumbWebp, fullJpg, and LQIP data strings) into public/assets/images/katha/variants/.
3. Updates scrapper/data/katha/panchatantra/image_variants_manifest.json.
4. Executes sync_katha_to_mongo.py to update MongoDB Atlas collections:
   - katha_stories
   - katha_segments
   - media_assets
"""

import os, sys, json, base64, io, shutil
from pathlib import Path
from PIL import Image

ROOT = Path(r"C:\Users\sunny\bhajan_scapper")
FACELESS_BASE = Path(r"C:\Users\sunny\faceless-videos")
DATA_DIR = ROOT / "scrapper" / "data" / "katha" / "panchatantra"
MANIFEST_FILE = DATA_DIR / "manifest.json"
IMAGE_MANIFEST_FILE = DATA_DIR / "image_variants_manifest.json"
VARIANTS_DIR = ROOT / "public" / "assets" / "images" / "katha" / "variants"
SOURCE_IMAGES_DIR = DATA_DIR / "images"

# Load environment
env_p = ROOT / ".env"
if env_p.exists():
    for line in env_p.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k, v = line.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip().strip("'\""))

try:
    import dns.resolver
    dns.resolver.default_resolver = dns.resolver.Resolver(configure=False)
    dns.resolver.default_resolver.nameservers = ['8.8.8.8', '1.1.1.1']
except Exception:
    pass

from pymongo import MongoClient, ReplaceOne, ASCENDING

SCENE_ASSET_MAPPINGS = [
    # 1. The Blue Jackal
    ('katha-blue-jackal', 'scene_02.jpg', 'ASSET_TODO:blue-jackal-scene-1-dyer-vat', 'blue_jackal_scene_1_dyer_vat'),
    ('katha-blue-jackal', 'scene_04.jpg', 'ASSET_TODO:blue-jackal-scene-2-forest-throne', 'blue_jackal_scene_2_forest_throne'),
    ('katha-blue-jackal', 'scene_05.jpg', 'ASSET_TODO:blue-jackal-scene-3-twilight-howl', 'blue_jackal_scene_3_twilight_howl'),
    
    # 2. The Lion Makers
    ('katha-lion-makers', 'scene_02.jpg', 'ASSET_TODO:lion-makers-scene-1-skeleton', 'lion_makers_scene_1_skeleton'),
    ('katha-lion-makers', 'scene_03.jpg', 'ASSET_TODO:lion-makers-scene-2-breath-of-life', 'lion_makers_scene_2_breath_of_life'),
    ('katha-lion-makers', 'scene_05.jpg', 'ASSET_TODO:lion-makers-scene-3-lion-awakens', 'lion_makers_scene_3_lion_awakens'),
    
    # 3. The Monkey and the Crocodile
    ('katha-monkey-crocodile', 'scene_01.jpg', 'ASSET_TODO:monkey-croc-scene-1-jamun-tree', 'monkey_croc_scene_1_jamun_tree'),
    ('katha-monkey-crocodile', 'scene_03.jpg', 'ASSET_TODO:monkey-croc-scene-2-river-confession', 'monkey_croc_scene_2_river_confession'),
    ('katha-monkey-crocodile', 'scene_04.jpg', 'ASSET_TODO:monkey-croc-scene-3-tree-escape', 'monkey_croc_scene_3_tree_escape'),
    
    # 4. The Talkative Turtle / Tortoise & Geese
    ('katha-tortoise-geese', 'scene_02.jpg', 'ASSET_TODO:turtle-geese-scene-1-parched-lake', 'turtle_geese_scene_1_parched_lake'),
    ('katha-tortoise-geese', 'scene_04.jpg', 'ASSET_TODO:turtle-geese-scene-2-airborne-flight', 'turtle_geese_scene_2_airborne_flight'),
    ('katha-tortoise-geese', 'scene_05.jpg', 'ASSET_TODO:turtle-geese-scene-3-fatal-fall', 'turtle_geese_scene_3_fatal_fall'),
    
    # 5. The Loyal Mongoose
    ('katha-loyal-mongoose', 'scene_04.jpg', 'ASSET_TODO:mongoose-scene-1-cobra-fight', 'mongoose_scene_1_cobra_fight'),
    ('katha-loyal-mongoose', 'scene_05.jpg', 'ASSET_TODO:mongoose-scene-2-bloody-threshold', 'mongoose_scene_2_bloody_threshold'),
    ('katha-loyal-mongoose', 'scene_03.jpg', 'ASSET_TODO:mongoose-scene-3-grief-and-truth', 'mongoose_scene_3_grief_and_truth'),
    
    # 6. The Monkey and the Wedge
    ('katha-monkey-wedge', 'scene_01.jpg', 'ASSET_TODO:monkey-wedge-scene-1-noon-break', 'monkey_wedge_scene_1_noon_break'),
    ('katha-monkey-wedge', 'scene_03.jpg', 'ASSET_TODO:monkey-and-wedge-scene', 'monkey_and_wedge_scene'),
    ('katha-monkey-wedge', 'scene_04.jpg', 'ASSET_TODO:monkey-wedge-scene-3-log-snaps', 'monkey_wedge_scene_3_log_snaps'),
    
    # 7. The Jackal and the War Drum
    ('katha-jackal-drum', 'scene_01.jpg', 'ASSET_TODO:jackal-drum-scene-1-fear-in-forest', 'jackal_drum_scene_1_fear_in_forest'),
    ('katha-jackal-drum', 'scene_02.jpg', 'ASSET_TODO:jackal-drum-scene-2-creeping-approach', 'jackal_drum_scene_2_creeping_approach'),
    ('katha-jackal-drum', 'scene_04.jpg', 'ASSET_TODO:jackal-drum-scene-3-hollow-truth', 'jackal_drum_scene_3_hollow_truth'),
    
    # 8. The Cunning Hare and the Witless Lion
    ('katha-hare-lion', 'scene_01.jpg', 'ASSET_TODO:hare-lion-scene-1-forest-assembly', 'hare_lion_scene_1_forest_assembly'),
    ('katha-hare-lion', 'scene_02.jpg', 'ASSET_TODO:hare-lion-scene-2-cave-sunset', 'hare_lion_scene_2_cave_sunset'),
    ('katha-hare-lion', 'scene_05.jpg', 'ASSET_TODO:hare-lion-scene-3-well-reflection', 'hare_lion_scene_3_well_reflection'),
    
    # 9. The Brahman's Dream
    ('katha-brahmans-dream', 'scene_01.jpg', 'ASSET_TODO:brahman-dream-scene-1-hanging-pot', 'brahman_dream_scene_1_hanging_pot'),
    ('katha-brahmans-dream', 'scene_02.jpg', 'ASSET_TODO:brahman-dream-scene-2-vision-of-wealth', 'brahman_dream_scene_2_vision_of_wealth'),
    ('katha-brahmans-dream', 'scene_04.jpg', 'ASSET_TODO:brahman-dream-scene-3-shattered-pot', 'brahman_dream_scene_3_shattered_pot'),
    
    # 10. The Tale of Three Fishes
    ('katha-three-fishes', 'scene_01.jpg', 'ASSET_TODO:three-fishes-scene-1-lotus-council', 'three_fishes_scene_1_lotus_council'),
    ('katha-three-fishes', 'scene_02.jpg', 'ASSET_TODO:three-fishes-scene-2-night-channel', 'three_fishes_scene_2_night_channel'),
    ('katha-three-fishes', 'scene_04.jpg', 'ASSET_TODO:three-fishes-scene-3-net-and-feigned-death', 'three_fishes_scene_3_net_and_feigned_death'),
    
    # 11. The Crafty Crane and the Crab
    ('katha-crane-crab', 'scene_01.jpg', 'ASSET_TODO:crane-crab-scene-1-lake-tears', 'crane_crab_scene_1_lake_tears'),
    ('katha-crane-crab', 'scene_02.jpg', 'ASSET_TODO:crane-crab-scene-2-bone-mountain-flight', 'crane_crab_scene_2_bone_mountain_flight'),
    ('katha-crane-crab', 'scene_04.jpg', 'ASSET_TODO:crane-crab-scene-3-pincer-retribution', 'crane_crab_scene_3_pincer_retribution'),
    
    # 12. The Musical Donkey
    ('katha-musical-donkey', 'scene_01.jpg', 'ASSET_TODO:donkey-scene-1-cucumber-feasting', 'donkey_scene_1_cucumber_feasting'),
    ('katha-musical-donkey', 'scene_02.jpg', 'ASSET_TODO:donkey-scene-2-moonlit-braying', 'donkey_scene_2_moonlit_braying'),
    ('katha-musical-donkey', 'scene_04.jpg', 'ASSET_TODO:donkey-scene-3-mortar-punishment', 'donkey_scene_3_mortar_punishment'),
    
    # 13. The Cobra and the Crows
    ('katha-cobra-crows', 'scene_01.jpg', 'ASSET_TODO:crows-scene-1-hollow-banyan', 'crows_scene_1_hollow_banyan'),
    ('katha-cobra-crows', 'scene_04.jpg', 'ASSET_TODO:crows-scene-2-royal-necklace-drop', 'crows_scene_2_royal_necklace_drop'),
    ('katha-cobra-crows', 'scene_05.jpg', 'ASSET_TODO:crows-scene-3-guards-slay-cobra', 'crows_scene_3_guards_slay_cobra'),
]

def make_lqip(img):
    thumb = img.copy()
    thumb.thumbnail((24, 14), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    thumb.save(buf, format="WEBP", quality=20)
    b64 = base64.b64encode(buf.getvalue()).decode("ascii")
    return f"data:image/webp;base64,{b64}"

def main():
    print("=" * 70)
    print("STEP 1: GENERATING RESPONSIVE IMAGE VARIANTS (16:9 WIDESCREEN)")
    print("=" * 70)

    VARIANTS_DIR.mkdir(parents=True, exist_ok=True)
    SOURCE_IMAGES_DIR.mkdir(parents=True, exist_ok=True)

    manifest_data = {}
    if IMAGE_MANIFEST_FILE.exists():
        manifest_data = json.loads(IMAGE_MANIFEST_FILE.read_text(encoding="utf-8"))
    
    by_asset = manifest_data.get("by_asset_id", {})
    by_name = manifest_data.get("by_image_name", {})

    for proj, sc_name, asset_id, clean_name in SCENE_ASSET_MAPPINGS:
        sc_path = FACELESS_BASE / proj / "scenes" / sc_name
        if not sc_path.exists():
            print(f"[ERR] Source image not found: {sc_path}")
            continue

        # 1. Copy to source images dir
        src_target = SOURCE_IMAGES_DIR / f"{clean_name}.jpg"
        shutil.copy2(sc_path, src_target)

        # 2. Open image with PIL
        with Image.open(sc_path) as im:
            w, h = im.size
            lqip = make_lqip(im)

            # Full JPG
            full_jpg = VARIANTS_DIR / f"{clean_name}_full.jpg"
            shutil.copy2(sc_path, full_jpg)

            # Full WebP
            full_webp = VARIANTS_DIR / f"{clean_name}_full.webp"
            im.save(full_webp, format="WEBP", quality=88)

            # Thumbnail WebP (e.g. 480x270 for 16:9)
            thumb_webp = VARIANTS_DIR / f"{clean_name}_thumb.webp"
            im_thumb = im.copy()
            im_thumb.thumbnail((480, 270), Image.Resampling.LANCZOS)
            im_thumb.save(thumb_webp, format="WEBP", quality=80)

        entry = {
            "asset_id": asset_id,
            "original_filename": f"{clean_name}.jpg",
            "full_webp": f"/assets/images/katha/variants/{clean_name}_full.webp",
            "thumb_webp": f"/assets/images/katha/variants/{clean_name}_thumb.webp",
            "full_jpg": f"/assets/images/katha/variants/{clean_name}_full.jpg",
            "lqip": lqip,
            "aspect_ratio": "16:9",
            "dimensions": {"width": w, "height": h}
        }
        by_asset[asset_id] = entry
        by_name[clean_name] = entry
        print(f"[OK] Generated variants for: {asset_id} ({clean_name})")

    manifest_data["by_asset_id"] = by_asset
    manifest_data["by_image_name"] = by_name
    manifest_data["total_images"] = len(by_asset)
    IMAGE_MANIFEST_FILE.write_text(json.dumps(manifest_data, indent=2), encoding="utf-8")
    
    # Also write to public variants manifest
    (VARIANTS_DIR / "manifest.json").write_text(json.dumps(manifest_data, indent=2), encoding="utf-8")
    print(f"\n[OK] Updated image variants manifest ({len(by_asset)} total assets).")

    print("\n" + "=" * 70)
    print("STEP 2: RUNNING MONGODB ATLAS SYNCHRONIZATION PIPELINE")
    print("=" * 70)

    import subprocess
    sync_py = ROOT / "scrapper" / "scripts" / "sync_katha_to_mongo.py"
    subprocess.run(["python", str(sync_py)], check=True)

if __name__ == "__main__":
    main()
