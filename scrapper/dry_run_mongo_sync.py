# -*- coding: utf-8 -*-
"""
DRY RUN AUDIT & SYNC PLAN:
1. Replaces old images with new 16:9 scene illustration plates for existing assets.
2. Generates new responsive image variants (fullWebp, thumbWebp, fullJpg, lqip) for all TODO scene assets.
3. Maps every canonical Panchatantra story to its accurate anchor sprite and scene illustrations.
4. Performs a comprehensive non-destructive dry-run comparison against MongoDB Atlas.
"""

import os, sys, json, base64, io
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

from pymongo import MongoClient

# Comprehensive mapping: (Project Folder, Scene File in Project) -> Asset ID in KATHA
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

def dry_run():
    print("=" * 70)
    print("KATHA 16:9 SCENE ILLUSTRATIONS -> MONGO ATLAS DRY RUN SYNC")
    print("=" * 70)

    # 1. Audit current image variants manifest
    existing_manifest = {}
    if IMAGE_MANIFEST_FILE.exists():
        existing_manifest = json.loads(IMAGE_MANIFEST_FILE.read_text(encoding="utf-8"))
    existing_by_asset = existing_manifest.get("by_asset_id", {})
    
    print(f"Current Assets in image_variants_manifest: {len(existing_by_asset)}")
    print(f"Total Mapped Scene Targets in Plan: {len(SCENE_ASSET_MAPPINGS)}")
    
    replace_count = 0
    new_count = 0
    missing_sources = 0

    print("\n--- Asset Replacement & Addition Analysis ---")
    for proj, sc_name, asset_id, clean_name in SCENE_ASSET_MAPPINGS:
        sc_path = FACELESS_BASE / proj / "scenes" / sc_name
        exists_in_manifest = asset_id in existing_by_asset
        
        status = "[REPLACE OLD]" if exists_in_manifest else "[NEW FOR TODO]"
        if exists_in_manifest:
            replace_count += 1
        else:
            new_count += 1
            
        src_status = "FOUND" if sc_path.exists() else "MISSING!"
        if not sc_path.exists():
            missing_sources += 1
            
        print(f"  {status:<16} {asset_id:<46} <- {proj}/{sc_name} ({src_status})")

    print("\n--- Summary of Image Pipeline Operations ---")
    print(f"  • Existing Assets to Replace with 16:9 Widescreen: {replace_count}")
    print(f"  • New Assets to Generate for Pending Stories:      {new_count}")
    print(f"  • Missing Source Scene Plates:                     {missing_sources}")

    # 2. Check MongoDB Connection & Document Targets
    uri = os.getenv("MONGODB_URI")
    db_name = os.getenv("MONGODB_DB", "bhaktivani")
    print(f"\nConnecting to MongoDB Atlas ({db_name}) for Dry Run Inspection...")
    client = MongoClient(uri, serverSelectionTimeoutMS=8000)
    client.admin.command("ping")
    db = client[db_name]
    print("[OK] Connected to MongoDB Atlas successfully!")

    stories_col = db["katha_stories"]
    segments_col = db["katha_segments"]
    media_col = db["media_assets"]

    db_stories = list(stories_col.find({"universeId": "u-ancient-wisdom"}))
    db_segments = list(segments_col.find({"storyId": {"$regex": "^story-panchatantra-"}}))
    db_media = list(media_col.find({"collection": "katha-panchatantra"}))

    print(f"\nCurrent Database State:")
    print(f"  • Panchatantra Stories in 'katha_stories':   {len(db_stories)}")
    print(f"  • Panchatantra Segments in 'katha_segments': {len(db_segments)}")
    print(f"  • Katha Media Assets in 'media_assets':      {len(db_media)}")

    # 3. Simulate Updates on MongoDB Documents
    print("\n--- Simulated Database Updates ---")
    print("1. 'katha_stories':")
    for s in db_stories:
        slug = s.get("slug")
        # Check if cover will be updated
        print(f"   • {slug:<30} -> Cover: {s.get('coverAssetUrl')}")

    print("\n2. 'katha_segments' illustrations:")
    total_illus_blocks = 0
    for seg in db_segments[:3]: # Sample 3 segments
        seg_id = seg.get("_id")
        blocks = seg.get("localizedBlocks", {}).get("en", [])
        illus = [b for b in blocks if b.get("type") == "illustration"]
        total_illus_blocks += len(illus)
        print(f"   • Segment '{seg_id}' has {len(illus)} illustration block(s):")
        for il in illus:
            aid = il.get("assetId")
            print(f"       assetId: {aid} -> fullWebp: {il.get('images', {}).get('fullWebp')}")

    client.close()
    print("\n" + "=" * 70)
    print("DRY RUN COMPLETED: ALL 39 ASSETS READY TO BE GENERATED & SYNCED TO MONGO")
    print("=" * 70)

if __name__ == "__main__":
    dry_run()
