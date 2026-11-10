#!/usr/bin/env python3
"""
KATHA narration generator (Sarvam Bulbul TTS).

Reads KATHA segment JSON files, converts story paragraphs & titles to speech using Sarvam AI,
and writes audio files with a manifest and smart caching.

Setup:
    Option A (Zero-dependency): Uses standard Python urllib REST requests.
    Option B (SDK): pip install sarvamai

Usage:
    # Dry run
    python katha_narrate.py the-lion-makers.json --dry-run
    python katha_narrate.py the-lion-makers --dry-run

    # Generate Gujarati & Hindi narration using API key
    python katha_narrate.py the-lion-makers.json --api-key sk_ji0oz9b9_Tr6Zj7MkWaSCJJhLZPpKC2hY --langs gu,hi

    # Generate all Panchatantra stories
    python katha_narrate.py --all --api-key sk_ji0oz9b9_Tr6Zj7MkWaSCJJhLZPpKC2hY --langs gu
"""
import argparse, base64, glob, hashlib, json, os, sys, time, urllib.error, urllib.request
from datetime import datetime, timezone
from pathlib import Path

SARVAM_TTS_URL = "https://api.sarvam.ai/text-to-speech"
LANG_CODE = {"en": "en-IN", "hi": "hi-IN", "gu": "gu-IN"}

# Starting-point speakers verified with Bulbul models
PRESETS = {
    "v4": {
        "model": "bulbul:v4-flash",
        "speakers": {
            "hi": "roopa_hi_narration",
            "en": "shubh_en_narration_gentle",
            "gu": "pooja_gu_conversational"
        }
    },
    "v3": {
        "model": "bulbul:v3",
        "speakers": {
            "hi": "roopa",
            "en": "shubh",
            "gu": "pooja"
        }
    },
}

MAX_CHARS = 2500  # Per-request limit stated in Sarvam's guide


def units_for_block(block, lang):
    """Return a list of (suffix, text, language_code_key) to speak for a block. Illustrations are skipped."""
    t = block.get("type")
    if t in ("paragraph", "heading"):
        return [("", block.get("text", "").strip(), lang)]
    if t == "quote":
        text = block.get("text", "").strip()
        # If quote holds Sanskrit verse — gloss in local language
        if " — " in text:
            verse, gloss = text.split(" — ", 1)
            return [("_verse", verse.strip(), "hi"), ("_moral", gloss.strip(), lang)]
        return [("", text, lang)]
    return []


def synth_rest(api_key, text, lang_key, model, speaker, pace, rate, codec, retries=4):
    """Synthesize speech using Sarvam AI REST endpoint directly with automatic retry & rate-limit backoff."""
    payload = {
        "text": text,
        "language_code": LANG_CODE[lang_key],
        "model": model,
        "speaker": speaker,
        "pace": pace,
        "speech_sample_rate": rate,
        "output_audio_codec": codec,
        "enable_preprocessing": True,
    }
    headers = {
        "api-subscription-key": api_key,
        "Content-Type": "application/json",
    }
    body = json.dumps(payload).encode("utf-8")

    for attempt in range(retries):
        try:
            req = urllib.request.Request(SARVAM_TTS_URL, data=body, headers=headers)
            with urllib.request.urlopen(req, timeout=45) as resp:
                data = json.loads(resp.read().decode("utf-8"))
                audios = data.get("audios", [])
                if not audios:
                    raise RuntimeError("Sarvam AI returned empty audio array.")
                return base64.b64decode("".join(audios))
        except urllib.error.HTTPError as e:
            err_msg = ""
            try:
                err_msg = e.read().decode("utf-8")
            except Exception:
                pass
            if e.code == 429 and attempt < retries - 1:
                wait_sec = 2 ** (attempt + 1)
                print(f"  [429 rate limit] Backing off {wait_sec}s (attempt {attempt+1}/{retries})...")
                time.sleep(wait_sec)
                continue
            raise RuntimeError(f"Sarvam AI HTTP {e.code} Error: {err_msg or e.reason}") from e
        except Exception as e:
            if attempt < retries - 1:
                time.sleep(2)
                continue
            raise


def resolve_story_file(input_path):
    """Find the story file whether given a slug, filename, or direct path."""
    p = Path(input_path)
    if p.exists() and p.is_file():
        return p

    # Check under scrapper/data/katha/panchatantra
    candidate_dirs = [
        Path("scrapper/data/katha/panchatantra"),
        Path("../data/katha/panchatantra"),
        Path.cwd() / "scrapper" / "data" / "katha" / "panchatantra",
    ]
    for cdir in candidate_dirs:
        for suffix in ("", ".json"):
            candidate = cdir / f"{input_path}{suffix}"
            if candidate.exists() and candidate.is_file():
                return candidate
            if not input_path.startswith("the-"):
                candidate_the = cdir / f"the-{input_path}{suffix}"
                if candidate_the.exists() and candidate_the.is_file():
                    return candidate_the
    return None


def concatenate_mp3_files(audio_files, output_file):
    """Concatenate MP3 binary frames directly (valid for constant bit-rate/stream MP3)."""
    try:
        with open(output_file, "wb") as out_f:
            for af in audio_files:
                if Path(af).exists():
                    out_f.write(Path(af).read_bytes())
        return True
    except Exception as e:
        print(f"  [warn] Could not stitch full MP3: {e}")
        return False


def process_story(story_file, args, preset, speakers, api_key):
    print("\n" + "=" * 65)
    print(f"Processing Story: {story_file.name}")
    print("=" * 65)

    with open(story_file, "r", encoding="utf-8") as f:
        seg = json.load(f)

    slug = story_file.stem
    story_canonical = seg.get("story", {}).get("canonical_story_key", slug)
    seg_canonical = seg.get("canonical_segment_key", slug)

    # Clean story folder name: e.g. public/assets/audio/katha/panchatantra/the-lion-makers/
    out_root = Path(args.out) / slug
    total_chars = 0
    story_manifest = {
        "slug": slug,
        "canonical_story_key": story_canonical,
        "canonical_segment_key": seg_canonical,
        "preset": args.preset,
        "model": preset["model"],
        "pace": args.pace,
        "sample_rate": args.rate,
        "codec": args.codec,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "languages": {},
    }

    # Load existing manifest for cache validation if available
    manifest_path = out_root / "manifest.json"
    existing_cache = {}
    if manifest_path.exists() and not args.force:
        try:
            with open(manifest_path, "r", encoding="utf-8") as mf:
                old_m = json.load(mf)
                for lang_k, l_data in old_m.get("languages", {}).items():
                    for rec in l_data.get("blocks", []):
                        existing_cache[(lang_k, rec.get("unit_id"))] = rec.get("text_sha1")
        except Exception:
            pass

    for lang in [x.strip() for x in args.langs.split(",") if x.strip()]:
        loc = seg.get("localizations", {}).get(lang)
        if not loc:
            print(f"[{lang}] skip: no '{lang}' version in file")
            continue

        lang_dir = out_root / lang
        if not args.dry_run:
            lang_dir.mkdir(parents=True, exist_ok=True)

        lang_blocks_meta = []
        audio_files_for_stitching = []
        n = 0

        # 1. Narrate Title if enabled
        if args.include_title and loc.get("title"):
            title_text = loc["title"].strip()
            title_sha1 = hashlib.sha1(title_text.encode("utf-8")).hexdigest()
            fname = f"00_title.{args.codec}"
            fpath = lang_dir / fname
            spk = speakers[lang]
            total_chars += len(title_text)

            cached = (not args.force and (lang, "title") in existing_cache and
                      existing_cache[(lang, "title")] == title_sha1 and fpath.exists())

            status_tag = "[cached]" if cached else "[generate]"
            print(f"  {lang} title {spk:26s} {len(title_text):3d} chars {status_tag} {title_text[:40]}...")

            if not args.dry_run and not cached:
                audio = synth_rest(api_key, title_text, lang, preset["model"], spk, args.pace, args.rate, args.codec)
                fpath.write_bytes(audio)

            if not args.dry_run:
                audio_files_for_stitching.append(fpath)

            lang_blocks_meta.append({
                "unit_id": "title",
                "block_id": "title",
                "file": f"/assets/audio/katha/panchatantra/{slug}/{lang}/{fname}",
                "local_file": str(fpath),
                "speaker": spk,
                "chars": len(title_text),
                "text_sha1": title_sha1,
            })

        # 2. Narrate Content Blocks
        for block in loc.get("content", {}).get("blocks", []):
            for suffix, text, speak_lang in units_for_block(block, lang):
                if not text:
                    continue
                if len(text) > MAX_CHARS:
                    sys.exit(f"Block {block.get('id')} is {len(text)} chars (exceeds {MAX_CHARS}).")

                n += 1
                total_chars += len(text)
                text_sha1 = hashlib.sha1(text.encode("utf-8")).hexdigest()
                block_id = block.get("id", f"b{n:02d}")
                unit_id = f"{block_id[:8]}{suffix}"
                fname = f"{n:02d}_{unit_id}.{args.codec}"
                fpath = lang_dir / fname
                spk = speakers[speak_lang]

                cached = (not args.force and (lang, unit_id) in existing_cache and
                          existing_cache[(lang, unit_id)] == text_sha1 and fpath.exists())

                status_tag = "[cached]" if cached else "[generate]"
                print(f"  {lang} {n:02d}    {spk:26s} {len(text):3d} chars {status_tag} {text[:40]}...")

                if not args.dry_run and not cached:
                    audio = synth_rest(api_key, text, speak_lang, preset["model"], spk, args.pace, args.rate, args.codec)
                    fpath.write_bytes(audio)

                if not args.dry_run:
                    audio_files_for_stitching.append(fpath)

                lang_blocks_meta.append({
                    "unit_id": unit_id,
                    "block_id": block_id,
                    "type": block.get("type"),
                    "file": f"/assets/audio/katha/panchatantra/{slug}/{lang}/{fname}",
                    "local_file": str(fpath),
                    "speaker": spk,
                    "chars": len(text),
                    "text_sha1": text_sha1,
                })

        # 3. Stitch Full Story Narration
        full_audio_url = None
        if not args.dry_run and audio_files_for_stitching and args.codec == "mp3":
            full_fname = f"full_narration.{args.codec}"
            full_fpath = lang_dir / full_fname
            if concatenate_mp3_files(audio_files_for_stitching, full_fpath):
                full_audio_url = f"/assets/audio/katha/panchatantra/{slug}/{lang}/{full_fname}"
                print(f"  [OK] Created stitched full narration -> {full_fname}")

        story_manifest["languages"][lang] = {
            "speaker": speakers[lang],
            "total_blocks": len(lang_blocks_meta),
            "full_narration_file": full_audio_url,
            "blocks": lang_blocks_meta,
        }

    # Summary
    print(f"\nStory Characters: {total_chars}")
    for name, rate in (("Standard V4 Flash (Rs 2/1000)", 2.0), ("V3 (Rs 3/1000)", 3.0)):
        print(f"  approx cost at {name}: Rs {total_chars / 1000 * rate:.2f}")

    if not args.dry_run:
        out_root.mkdir(parents=True, exist_ok=True)
        manifest_path.write_text(json.dumps(story_manifest, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"[OK] Audio and manifest written to: {out_root}")

    return total_chars


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("story", nargs="?", default=None,
                    help="Story JSON file, filename, or slug (e.g. the-lion-makers.json). Omit if using --all.")
    ap.add_argument("--all", action="store_true", help="Process all Panchatantra story files in batch.")
    ap.add_argument("--api-key", "-k", default=os.environ.get("SARVAM_API_KEY"),
                    help="Sarvam API subscription key. Defaults to SARVAM_API_KEY environment variable.")
    ap.add_argument("--preset", choices=PRESETS, default="v4", help="Bulbul version preset (v4 Flash or v3).")
    ap.add_argument("--langs", default="gu,hi,en", help="Comma-separated language list: gu,hi,en")
    ap.add_argument("--pace", type=float, default=0.9, help="Pace 0.5 to 2.0 (0.85-0.95 suits narration).")
    ap.add_argument("--rate", type=int, default=24000, help="Audio sample rate (22050 or 24000).")
    ap.add_argument("--codec", default="mp3", choices=["mp3", "wav", "aac", "flac"])
    ap.add_argument("--out", default="public/assets/audio/katha/panchatantra",
                    help="Root output directory for generated audio.")
    ap.add_argument("--speaker", action="append", default=[],
                    help="Override speaker for a language, e.g. --speaker gu=pooja_gu_conversational (repeatable)")
    ap.add_argument("--include-title", action="store_true", default=True, help="Include narration for story title.")
    ap.add_argument("--force", action="store_true", help="Force regeneration even if cached audio exists.")
    ap.add_argument("--dry-run", action="store_true", help="Show narration plan and character counts without API calls.")
    a = ap.parse_args()

    preset = PRESETS[a.preset]
    speakers = dict(preset["speakers"])
    for s in a.speaker:
        if "=" in s:
            k, v = s.split("=", 1)
            speakers[k.strip()] = v.strip()

    if not a.dry_run and not a.api_key:
        sys.exit("Error: Sarvam API key required. Pass --api-key <key> or set SARVAM_API_KEY environment variable.")

    # Determine files to process
    story_files = []
    if a.all:
        pattern = "scrapper/data/katha/panchatantra/*.json"
        found = [Path(p) for p in glob.glob(pattern) if "manifest" not in p]
        if not found:
            sys.exit(f"No story files found matching {pattern}")
        story_files = sorted(found)
        print(f"Found {len(story_files)} stories for batch processing.")
    elif a.story:
        resolved = resolve_story_file(a.story)
        if not resolved:
            sys.exit(f"Error: Could not resolve story file '{a.story}'. Check filename or path.")
        story_files = [resolved]
    else:
        sys.exit("Error: Please provide a story file or slug, or pass --all.")

    overall_chars = 0
    for sf in story_files:
        overall_chars += process_story(sf, a, preset, speakers, a.api_key)

    if len(story_files) > 1:
        print("\n" + "=" * 65)
        print(f"ALL STORIES PROCESSED: {len(story_files)} stories, {overall_chars} total characters.")
        print("=" * 65)


if __name__ == "__main__":
    main()
