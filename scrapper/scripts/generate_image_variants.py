import os
import glob
import json
import base64
import subprocess
import time
from datetime import datetime, timezone

FFMPEG_BIN = r"C:\ffmpeg\bin\ffmpeg.exe"
FFPROBE_BIN = r"C:\ffmpeg\bin\ffprobe.exe"

SOURCE_DIR = r"scrapper\data\katha\panchatantra\images"
TARGET_DIR = r"public\assets\images\katha\variants"
MANIFEST_PATH = r"scrapper\data\katha\panchatantra\image_variants_manifest.json"
PUBLIC_MANIFEST_PATH = r"public\assets\images\katha\variants\manifest.json"

os.makedirs(TARGET_DIR, exist_ok=True)

# 1. Collect story briefs to map assetIds accurately
story_files = glob.glob(r"scrapper\data\katha\panchatantra\*.json")
brief_map = {}
for sf in story_files:
    if "manifest" in sf:
        continue
    try:
        with open(sf, "r", encoding="utf-8") as f:
            d = json.load(f)
            story_title = d.get("story", {}).get("title_en", "")
            for b in d.get("illustration_briefs", []):
                ref = b.get("asset_ref", "")
                clean = ref.replace("ASSET_TODO:", "")
                brief_map[clean] = {
                    "asset_id": ref,
                    "story_file": os.path.basename(sf),
                    "story_title": story_title,
                    "moment": b.get("moment", "")
                }
    except Exception as e:
        print(f"Error reading {sf}: {e}")

# 2. Get list of source images
images = sorted(os.listdir(SOURCE_DIR))
print(f"Found {len(images)} images in {SOURCE_DIR}")

results = []
by_image_name = {}
by_asset_id = {}

total_original_bytes = 0
total_full_webp_bytes = 0
total_thumb_webp_bytes = 0
total_full_jpg_bytes = 0

for img_file in images:
    if not img_file.lower().endswith((".jpg", ".jpeg", ".png", ".webp")):
        continue

    src_path = os.path.join(SOURCE_DIR, img_file)
    basename, _ = os.path.splitext(img_file)
    clean_name = basename.replace("_", "-")

    # Determine asset_id
    if clean_name in brief_map:
        asset_id = brief_map[clean_name]["asset_id"]
        story_title = brief_map[clean_name]["story_title"]
        moment = brief_map[clean_name]["moment"]
    else:
        # Fallback for anchor sprites or other images
        asset_id = f"ASSET_TODO:{clean_name}"
        story_title = "Character Anchor Sprite" if "anchor" in clean_name else "Story Illustration"
        moment = f"Anchor character sprite for {clean_name}"

    orig_size = os.path.getsize(src_path)
    total_original_bytes += orig_size

    # Probe image dimensions
    probe_cmd = [
        FFPROBE_BIN, "-v", "error",
        "-select_streams", "v:0",
        "-show_entries", "stream=width,height",
        "-of", "csv=s=x:p=0",
        src_path
    ]
    probe_res = subprocess.run(probe_cmd, capture_output=True, text=True, check=True)
    w_str, h_str = probe_res.stdout.strip().split("x")
    orig_w, orig_h = int(w_str), int(h_str)

    # Determine aspect ratio and target resolutions
    # 1024x1024 is 1:1, 1376x768 is ~16:9
    if abs(orig_w - orig_h) < 10:
        aspect_ratio = "1:1"
        full_w, full_h = 1024, 1024
        thumb_w, thumb_h = 200, 200
        lqip_w, lqip_h = 24, 24
    else:
        aspect_ratio = "16:9"
        full_w, full_h = 1280, 720
        thumb_w, thumb_h = 480, 270
        lqip_w, lqip_h = 24, 14

    full_webp_name = f"{basename}_full.webp"
    thumb_webp_name = f"{basename}_thumb.webp"
    full_jpg_name = f"{basename}_full.jpg"

    full_webp_path = os.path.join(TARGET_DIR, full_webp_name)
    thumb_webp_path = os.path.join(TARGET_DIR, thumb_webp_name)
    full_jpg_path = os.path.join(TARGET_DIR, full_jpg_name)
    temp_lqip_path = os.path.join(TARGET_DIR, f"{basename}_temp_lqip.webp")

    # Generate Full WebP
    # 16:9 scaled to 1280x720 or 1:1 at 1024x1024, libwebp q:v 85
    cmd_full_webp = [
        FFMPEG_BIN, "-y", "-i", src_path,
        "-vf", f"scale={full_w}:{full_h}",
        "-c:v", "libwebp", "-q:v", "85",
        full_webp_path
    ]
    subprocess.run(cmd_full_webp, check=True, capture_output=True)

    # Generate Thumb WebP
    # 16:9 scaled to 480x270 or 1:1 scaled to 200x200, libwebp q:v 80
    cmd_thumb_webp = [
        FFMPEG_BIN, "-y", "-i", src_path,
        "-vf", f"scale={thumb_w}:{thumb_h}",
        "-c:v", "libwebp", "-q:v", "80",
        thumb_webp_path
    ]
    subprocess.run(cmd_thumb_webp, check=True, capture_output=True)

    # Generate Full JPG
    # High quality JPG scaled/copied
    cmd_full_jpg = [
        FFMPEG_BIN, "-y", "-i", src_path,
        "-vf", f"scale={full_w}:{full_h}",
        "-q:v", "2",
        full_jpg_path
    ]
    subprocess.run(cmd_full_jpg, check=True, capture_output=True)

    # Generate LQIP 24px preview
    cmd_lqip = [
        FFMPEG_BIN, "-y", "-i", src_path,
        "-vf", f"scale={lqip_w}:{lqip_h}",
        "-c:v", "libwebp", "-q:v", "30",
        temp_lqip_path
    ]
    subprocess.run(cmd_lqip, check=True, capture_output=True)

    with open(temp_lqip_path, "rb") as f:
        lqip_b64 = base64.b64encode(f.read()).decode("utf-8")
        lqip_uri = f"data:image/webp;base64,{lqip_b64}"
    if os.path.exists(temp_lqip_path):
        os.remove(temp_lqip_path)

    full_webp_size = os.path.getsize(full_webp_path)
    thumb_webp_size = os.path.getsize(thumb_webp_path)
    full_jpg_size = os.path.getsize(full_jpg_path)

    total_full_webp_bytes += full_webp_size
    total_thumb_webp_bytes += thumb_webp_size
    total_full_jpg_bytes += full_jpg_size

    # Web-accessible paths
    rel_full_webp = f"/assets/images/katha/variants/{full_webp_name}"
    rel_thumb_webp = f"/assets/images/katha/variants/{thumb_webp_name}"
    rel_full_jpg = f"/assets/images/katha/variants/{full_jpg_name}"

    entry = {
        "asset_id": asset_id,
        "image_name": basename,
        "original_filename": img_file,
        "aspect_ratio": aspect_ratio,
        "dimensions": {
            "width": full_w,
            "height": full_h,
            "original": {"width": orig_w, "height": orig_h},
            "full": {"width": full_w, "height": full_h},
            "thumb": {"width": thumb_w, "height": thumb_h},
            "lqip": {"width": lqip_w, "height": lqip_h}
        },
        "full_webp": rel_full_webp,
        "thumb_webp": rel_thumb_webp,
        "full_jpg": rel_full_jpg,
        "lqip": lqip_uri,
        "file_sizes": {
            "original_kb": round(orig_size / 1024, 2),
            "full_webp_kb": round(full_webp_size / 1024, 2),
            "thumb_webp_kb": round(thumb_webp_size / 1024, 2),
            "full_jpg_kb": round(full_jpg_size / 1024, 2)
        },
        "story_title": story_title,
        "moment": moment
    }

    results.append(entry)

    # Simplified standard entry mapping
    std_mapping = {
        "asset_id": asset_id,
        "original_filename": img_file,
        "full_webp": rel_full_webp,
        "thumb_webp": rel_thumb_webp,
        "full_jpg": rel_full_jpg,
        "lqip": lqip_uri,
        "aspect_ratio": aspect_ratio,
        "dimensions": {
            "width": full_w,
            "height": full_h
        }
    }

    by_image_name[basename] = std_mapping
    by_asset_id[asset_id] = std_mapping

    print(f"Processed {img_file}: {aspect_ratio} {full_w}x{full_h} | Orig: {orig_size/1024:.1f}KB -> WebP: {full_webp_size/1024:.1f}KB, Thumb: {thumb_webp_size/1024:.1f}KB")

manifest_data = {
    "collection": "Panchatantra Katha Story Illustrations",
    "total_images": len(results),
    "generated_at": datetime.now(timezone.utc).isoformat(),
    "target_directory": "/assets/images/katha/variants/",
    "stats": {
        "total_original_mb": round(total_original_bytes / (1024 * 1024), 2),
        "total_full_webp_mb": round(total_full_webp_bytes / (1024 * 1024), 2),
        "total_thumb_webp_mb": round(total_thumb_webp_bytes / (1024 * 1024), 2),
        "total_full_jpg_mb": round(total_full_jpg_bytes / (1024 * 1024), 2),
        "webp_savings_percentage": round((1.0 - (total_full_webp_bytes / total_original_bytes)) * 100, 1),
        "thumb_savings_percentage": round((1.0 - (total_thumb_webp_bytes / total_original_bytes)) * 100, 1)
    },
    "by_image_name": by_image_name,
    "by_asset_id": by_asset_id,
    "images": results
}

# Write manifest files
os.makedirs(os.path.dirname(MANIFEST_PATH), exist_ok=True)
with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
    json.dump(manifest_data, f, indent=2, ensure_ascii=False)
print(f"Saved manifest to {MANIFEST_PATH}")

with open(PUBLIC_MANIFEST_PATH, "w", encoding="utf-8") as f:
    json.dump(manifest_data, f, indent=2, ensure_ascii=False)
print(f"Saved public copy to {PUBLIC_MANIFEST_PATH}")

print("\n--- Summary ---")
print(f"Total source images processed: {len(results)}")
print(f"Total variant files generated: {len(results) * 3} files (23 full_webp + 23 thumb_webp + 23 full_jpg)")
print(f"Total original size: {total_original_bytes / (1024*1024):.2f} MB")
print(f"Total full WebP size: {total_full_webp_bytes / (1024*1024):.2f} MB ({manifest_data['stats']['webp_savings_percentage']}% savings)")
print(f"Total thumb WebP size: {total_thumb_webp_bytes / (1024*1024):.2f} MB ({manifest_data['stats']['thumb_savings_percentage']}% savings)")
print(f"Total full JPG size: {total_full_jpg_bytes / (1024*1024):.2f} MB")
