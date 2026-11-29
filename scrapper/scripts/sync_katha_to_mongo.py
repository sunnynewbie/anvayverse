# -*- coding: utf-8 -*-
"""
Synchronizes KATHA Panchatantra stories, segments, universes, and responsive image variants
directly into MongoDB Atlas (database: 'bhaktivani').
Supports direct SRV resolution with public DNS fallback.
"""

import os
import sys
import json
from pathlib import Path

# Configure public DNS resolver fallback for Windows local environments
try:
    import dns.resolver
    dns.resolver.default_resolver = dns.resolver.Resolver(configure=False)
    dns.resolver.default_resolver.nameservers = ['8.8.8.8', '1.1.1.1']
except Exception:
    pass

from pymongo import MongoClient, ReplaceOne, ASCENDING

ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = ROOT / "scrapper" / "data" / "katha" / "panchatantra"
MANIFEST_FILE = DATA_DIR / "manifest.json"
IMAGE_MANIFEST_FILE = DATA_DIR / "image_variants_manifest.json"
AUDIO_DIR = ROOT / "public" / "assets" / "audio" / "katha" / "panchatantra"


def _load_env_file(path: Path):
    """Load key-value pairs from .env into os.environ if file exists."""
    if path.exists():
        try:
            with open(path, "r", encoding="utf-8") as f:
                for line in f:
                    line = line.strip()
                    if line and not line.startswith("#") and "=" in line:
                        k, v = line.split("=", 1)
                        os.environ.setdefault(k.strip(), v.strip().strip("'\""))
        except Exception:
            pass


# Automatically load environment variables from project .env files
_load_env_file(ROOT / ".env")
_load_env_file(ROOT / "server" / ".env")

URI = os.getenv("MONGODB_URI")
DB_NAME = os.getenv("MONGODB_DB", "bhaktivani")

# Universe Definition: Ancient Wisdom & Folklore (Panchatantra, Hitopadesha, Jataka)
UNIVERSE_DOC = {
    "_id": "u-ancient-wisdom",
    "slug": "ancient-wisdom",
    "titleEn": "Ancient Wisdom & Folklore",
    "titleGu": "પંચતંત્ર અને લોકકથાઓ",
    "titleHi": "पंचतंत्र एवं लोककथाएं",
    "shortDescriptionEn": "Timeless moral lessons, Panchatantra allegories, and Indian cultural folklore.",
    "shortDescriptionGu": "પંચતંત્રની નીતિકથાઓ, વિદુર નીતિ અને પ્રાચીન ભારતીય સંસ્કાર કથાઓ.",
    "shortDescriptionHi": "पंचतंत्र की नीतिकथाएं, विदुर नीति और प्राचीन प्रेरक गाथाएं।",
    "longDescriptionEn": (
        "Rooted in Vishnu Sharma's classical Panchatantra (1199 CE recension), these allegorical tales "
        "teach the supreme art of practical conduct (Niti Shastra), astute discernment, and steadfast wisdom."
    ),
    "longDescriptionGu": (
        "વિષ્ણુ શર્મા રચિત પંચતંત્રની નીતિકથાઓ માનવ જીવનમાં વ્યવહારિક બુદ્ધિ, મિત્રતાની પરખ અને નીતિશાસ્ત્રના "
        "શાશ્વત નિયમોનું જીવંત માર્ગદર્શન પૂરું પાડે છે."
    ),
    "longDescriptionHi": (
        "विष्णु शर्मा द्वारा रचित पंचतंत्र की अमर नीतिकथाएं जीवन में सूझबूझ, मैत्री की परख और व्यवहार कुशलता "
        "का शाश्वत पाठ पढ़ाती हैं।"
    ),
    "coverAssetUrl": "/assets/images/katha/variants/monkey_anchor_sprite_full.webp",
    "displayOrder": 4,
    "status": "published",
    "storiesCount": 13,
}


def load_image_variants_map():
    """Load image variants manifest if generated; otherwise build canonical paths."""
    if IMAGE_MANIFEST_FILE.exists():
        try:
            with open(IMAGE_MANIFEST_FILE, "r", encoding="utf-8") as f:
                data = json.load(f)
                by_asset = data.get("by_asset_id", {})
                by_name = data.get("by_image_name", {})
                merged = {**by_name, **by_asset}
                print(f"[OK] Loaded image variants manifest with {len(by_asset)} asset mappings.")
                return merged
        except Exception as e:
            print(f"[WARN] Failed to read {IMAGE_MANIFEST_FILE}: {e}")
    return {}


def load_audio_manifest(slug):
    """Load generated narration manifest for a story if present."""
    manifest_p = AUDIO_DIR / slug / "manifest.json"
    if manifest_p.exists():
        try:
            with open(manifest_p, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception as e:
            print(f"[WARN] Failed to read audio manifest for {slug}: {e}")
    return None


def sync_katha():
    print("=" * 60)
    print("Starting KATHA MongoDB Atlas Synchronization Pipeline")
    print("=" * 60)

    # 1. Connect to MongoDB Atlas
    if not URI:
        print("[ERROR] MONGODB_URI is not set. Please set it in .env or environment variables.")
        return False

    print(f"Connecting to MongoDB Atlas (DB: {DB_NAME})...")
    client = MongoClient(URI, serverSelectionTimeoutMS=8000)
    client.admin.command("ping")
    db = client[DB_NAME]
    print("[OK] Connected to MongoDB Atlas successfully!")

    # 2. Ensure Collections & Indexes
    universes_col = db["katha_universes"]
    stories_col = db["katha_stories"]
    segments_col = db["katha_segments"]

    stories_col.create_index([("canonicalStoryKey", ASCENDING)], unique=True)
    stories_col.create_index([("slug", ASCENDING)], unique=True)
    stories_col.create_index([("universeId", ASCENDING)])
    stories_col.create_index([("displayOrder", ASCENDING)])

    segments_col.create_index([("canonicalSegmentKey", ASCENDING)], unique=True)
    segments_col.create_index([("storyId", ASCENDING)])
    segments_col.create_index([("displayOrder", ASCENDING)])

    print("[OK] Verified collection indexes.")

    # 3. Upsert Universe
    universes_col.replace_one({"_id": UNIVERSE_DOC["_id"]}, UNIVERSE_DOC, upsert=True)
    print(f"[OK] Upserted universe '{UNIVERSE_DOC['_id']}' ({UNIVERSE_DOC['titleEn']}).")

    # 4. Load Manifest and Stories
    if not MANIFEST_FILE.exists():
        print(f"[ERROR] Manifest file not found at {MANIFEST_FILE}")
        return False

    with open(MANIFEST_FILE, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    stories_meta = manifest.get("stories", [])
    print(f"Found {len(stories_meta)} stories in manifest.json")

    image_map = load_image_variants_map()

    story_ops = []
    segment_ops = []

    for idx, meta in enumerate(stories_meta, start=1):
        filename = meta["filename"]
        story_file = DATA_DIR / filename
        if not story_file.exists():
            print(f"[WARN] Story file {filename} does not exist, skipping.")
            continue

        with open(story_file, "r", encoding="utf-8") as sf:
            raw_segment = json.load(sf)

        slug = filename.replace(".json", "")
        story_id = f"story-panchatantra-{slug}"
        canonical_story_key = raw_segment["story"]["canonical_story_key"]
        canonical_seg_key = raw_segment["canonical_segment_key"]
        segment_id = f"segment-panchatantra-{canonical_seg_key.split('.')[-1]}"

        # Map story slug to verified anchor sprite variant
        SLUG_ANCHOR_MAP = {
            "the-monkey-and-the-wedge": "monkey_anchor_sprite",
            "the-jackal-and-the-war-drum": "jackal_anchor_sprite",
            "the-cunning-hare-and-the-lion": "hare_anchor_sprite",
            "the-blue-jackal": "blue_jackal_anchor_sprite",
            "the-loyal-mongoose": "mongoose_anchor_sprite",
            "the-lion-makers": "subuddhi_anchor_sprite",
            "the-monkey-and-the-crocodile": "monkey_anchor_sprite",
        }
        anchor_key = SLUG_ANCHOR_MAP.get(slug, "monkey_anchor_sprite")
        anchor_info = image_map.get(anchor_key) or image_map.get(f"ASSET_TODO:{anchor_key.replace('_', '-')}")
        if anchor_info:
            story_cover = anchor_info.get("full_webp")
            story_images = {
                "fullWebp": anchor_info.get("full_webp"),
                "thumbWebp": anchor_info.get("thumb_webp"),
                "fullJpg": anchor_info.get("full_jpg"),
                "lqip": anchor_info.get("lqip"),
            }
        else:
            story_cover = f"/assets/images/katha/variants/{anchor_key}_full.webp"
            story_images = {
                "fullWebp": story_cover,
                "thumbWebp": f"/assets/images/katha/variants/{anchor_key}_thumb.webp",
                "fullJpg": f"/assets/images/katha/variants/{anchor_key}_full.jpg",
                "lqip": None,
            }

        # Check for generated narration audio
        audio_manifest = load_audio_manifest(slug)
        audio_languages = list(audio_manifest.get("languages", {}).keys()) if audio_manifest else []
        has_audio = len(audio_languages) > 0

        # Build Story Document
        story_doc = {
            "_id": story_id,
            "universeId": "u-ancient-wisdom",
            "slug": slug,
            "canonicalStoryKey": canonical_story_key,
            "titleEn": meta.get("title_en", raw_segment["localizations"]["en"]["title"]),
            "titleHi": meta.get("title_hi", raw_segment["localizations"]["hi"]["title"]),
            "titleGu": meta.get("title_gu", raw_segment["localizations"]["gu"]["title"]),
            "introductionEn": raw_segment["localizations"]["en"]["content"]["blocks"][0]["text"],
            "introductionHi": raw_segment["localizations"]["hi"]["content"]["blocks"][0]["text"],
            "introductionGu": raw_segment["localizations"]["gu"]["content"]["blocks"][0]["text"],
            "retellingNoteEn": (
                "Faithfully retold from Arthur W. Ryder's 1925 translation of Purnabhadra's "
                "1199 CE Sanskrit recension, preserving all classical story beats and moral verses."
            ),
            "retellingNoteHi": "विष्णु शर्मा के मूल संस्कृत पंचतंत्र एवं आर्थर राइडर (1925) के प्रामाणिक अनुवाद पर आधारित।",
            "retellingNoteGu": "વિષ્ણુ શર્માના મૂળ સંસ્કૃત પંચતંત્ર અને આર્થર રાઇડરના 1925ના અધિકૃત અનુવાદ આધારિત કથાનક.",
            "coverAssetUrl": story_cover,
            "images": story_images,
            "displayOrder": idx,
            "totalSegments": 3,
            "status": "published",
            "contentVersion": 1,
            "hasAudioNarration": has_audio,
            "audioLanguages": audio_languages,
            "sources": raw_segment.get("sources", []),
            "fidelityNotes": raw_segment.get("fidelity_notes", {}),
        }
        story_ops.append(ReplaceOne({"_id": story_id}, story_doc, upsert=True))

        # Enhance Content Blocks with CDN images and Narration Audio URLs
        localized_blocks = {}
        for lang in ["en", "hi", "gu"]:
            lang_blocks = raw_segment["localizations"][lang]["content"]["blocks"]
            lang_audio_map = {}
            if audio_manifest and lang in audio_manifest.get("languages", {}):
                for ab in audio_manifest["languages"][lang].get("blocks", []):
                    lang_audio_map[ab.get("block_id")] = ab.get("file")

            enhanced_blocks = []
            for b in lang_blocks:
                b_copy = dict(b)
                # Link illustration responsive assets
                if b_copy.get("type") == "illustration":
                    asset_id = b_copy.get("assetId", "")
                    clean_key = asset_id.replace("ASSET_TODO:", "").replace("-", "_")

                    # Match against generated image variants map if present
                    variant_info = image_map.get(asset_id) or image_map.get(clean_key)
                    if variant_info:
                        b_copy["images"] = {
                            "fullWebp": variant_info.get("full_webp"),
                            "thumbWebp": variant_info.get("thumb_webp"),
                            "fullJpg": variant_info.get("full_jpg"),
                            "lqip": variant_info.get("lqip"),
                        }
                        b_copy["assetUrl"] = variant_info.get("full_webp")
                    else:
                        # Standard default responsive paths
                        b_copy["images"] = {
                            "fullWebp": f"/assets/images/katha/variants/{clean_key}_full.webp",
                            "thumbWebp": f"/assets/images/katha/variants/{clean_key}_thumb.webp",
                            "fullJpg": f"/assets/images/katha/variants/{clean_key}_full.jpg",
                            "lqip": None,
                        }
                        b_copy["assetUrl"] = f"/assets/images/katha/variants/{clean_key}_full.webp"

                # Link narration audio URL if generated
                if b_copy.get("id") in lang_audio_map:
                    b_copy["audioUrl"] = lang_audio_map[b_copy["id"]]

                enhanced_blocks.append(b_copy)
            localized_blocks[lang] = enhanced_blocks

        # Build Segment Narration metadata map
        segment_narration = {}
        if audio_manifest:
            for l_key, l_val in audio_manifest.get("languages", {}).items():
                segment_narration[l_key] = {
                    "fullAudioUrl": l_val.get("full_narration_file"),
                    "speaker": l_val.get("speaker"),
                    "totalBlocks": l_val.get("total_blocks"),
                }

        # Split into 3 discrete narrative scene segments for vertical Reels reader
        en_blocks = localized_blocks.get("en", [])
        illus_indices = [i for i, b in enumerate(en_blocks) if b.get("type") == "illustration"]

        if len(illus_indices) >= 3:
            splits = [
                (0, illus_indices[0] + 1),
                (illus_indices[0] + 1, illus_indices[1] + 1),
                (illus_indices[1] + 1, len(en_blocks)),
            ]
        else:
            chunk = max(1, len(en_blocks) // 3)
            splits = [(0, chunk), (chunk, chunk * 2), (chunk * 2, len(en_blocks))]

        base_title_en = raw_segment["localizations"]["en"]["title"]
        base_title_hi = raw_segment["localizations"]["hi"]["title"]
        base_title_gu = raw_segment["localizations"]["gu"]["title"]

        for s_num, (start_idx, end_idx) in enumerate(splits, start=1):
            scene_segment_id = f"segment-panchatantra-{slug}-{s_num}"
            scene_localized_blocks = {
                l: localized_blocks[l][start_idx:end_idx] for l in ["en", "hi", "gu"]
            }

            scene_doc = {
                "_id": scene_segment_id,
                "storyId": story_id,
                "canonicalSegmentKey": f"{canonical_seg_key}.scene_{s_num}",
                "displayOrder": s_num,
                "titleEn": f"{base_title_en} — Scene {s_num}",
                "titleHi": f"{base_title_hi} — प्रसंग {s_num}",
                "titleGu": f"{base_title_gu} — પ્રસંગ {s_num}",
                "localizedBlocks": scene_localized_blocks,
                "narration": segment_narration,
                "illustrationBriefs": raw_segment.get("illustration_briefs", []),
                "sources": raw_segment.get("sources", []),
                "status": "published",
            }
            segment_ops.append(ReplaceOne({"_id": scene_segment_id}, scene_doc, upsert=True))

        # Purge any legacy monolithic segment IDs
        segments_col.delete_many({
            "storyId": {"$regex": "^story-panchatantra-"},
            "_id": {"$not": {"$regex": r"-[1-3]$"}}
        })

    # 5. Execute Bulk Writes
    if story_ops:
        res_stories = stories_col.bulk_write(story_ops)
        print(f"[OK] Ingested {len(story_ops)} stories into 'katha_stories' (upserted: {res_stories.upserted_count}, modified: {res_stories.modified_count}).")

    if segment_ops:
        res_segments = segments_col.bulk_write(segment_ops)
        print(f"[OK] Ingested {len(segment_ops)} segments into 'katha_segments' (upserted: {res_segments.upserted_count}, modified: {res_segments.modified_count}).")

    # 5a. Ensure optimized compound indexes for Reels vertical reader
    try:
        segments_col.create_index([("storyId", 1), ("displayOrder", 1)])
        stories_col.create_index([("universeId", 1), ("displayOrder", 1)])
    except Exception as ie:
        print(f"[NOTE] Index creation note: {ie}")

    # 5b. Upsert into media_assets collection for global media asset catalog
    media_col = db["media_assets"]
    media_ops = []
    if IMAGE_MANIFEST_FILE.exists():
        with open(IMAGE_MANIFEST_FILE, "r", encoding="utf-8") as imf:
            manifest_data = json.load(imf)
            for name, entry in manifest_data.get("by_image_name", {}).items():
                media_doc = {
                    "_id": f"img_katha_{name}",
                    "title": {"en": name.replace("_", " ").title()},
                    "category": "katha",
                    "screenContext": "katha_reader",
                    "fileName": entry.get("original_filename"),
                    "assetPath": entry.get("full_webp"),
                    "dimensions": entry.get("dimensions", {}),
                    "aspectRatio": entry.get("aspect_ratio", "16:9"),
                    "format": "webp",
                    "images": {
                        "fullWebp": entry.get("full_webp"),
                        "thumbWebp": entry.get("thumb_webp"),
                        "fullJpg": entry.get("full_jpg"),
                        "lqip": entry.get("lqip"),
                    },
                    "tags": ["katha", "panchatantra", "pixel_art"]
                }
                media_ops.append(ReplaceOne({"_id": media_doc["_id"]}, media_doc, upsert=True))

    if media_ops:
        res_media = media_col.bulk_write(media_ops)
        print(f"[OK] Ingested {len(media_ops)} media assets into 'media_assets' (upserted: {res_media.upserted_count}, modified: {res_media.modified_count}).")

    # 6. Verify Totals
    total_universes = universes_col.count_documents({})
    total_stories = stories_col.count_documents({})
    total_segments = segments_col.count_documents({})
    total_media_katha = media_col.count_documents({"category": "katha"})

    print("\n" + "=" * 60)
    print("MONGODB ATLAS KATHA SYNCHRONIZATION COMPLETE")
    print(f"  katha_universes : {total_universes} document(s)")
    print(f"  katha_stories   : {total_stories} document(s)")
    print(f"  katha_segments  : {total_segments} document(s)")
    print(f"  media_assets (katha) : {total_media_katha} document(s)")
    print("=" * 60)

    client.close()
    return True


if __name__ == "__main__":
    success = sync_katha()
    sys.exit(0 if success else 1)
