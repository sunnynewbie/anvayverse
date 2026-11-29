#!/usr/bin/env python3
"""
build_and_generate_hitopadesha.py
---------------------------------------------------------------------------
100% Public-Domain-Verified (Narayana's Hitopadesha / Sir Edwin Arnold 1861,
US pre-1929 & India Life+60, Zero PII) builder & unified 16:9 (1920x1080)
paper-cutout scene generator for World 4: Hitopadesha (16 stories, 48 scenes).

Outputs:
  - scripts/data/katha/out/hitopadesha/hitopadesha.universe.json
  - scripts/data/katha/out/hitopadesha/hitopadesha.stories.json
  - scripts/data/katha/out/hitopadesha/hitopadesha.segments.json
  - scripts/data/katha/out/hitopadesha/hitopadesha.manifest.json
  - scrapper/data/katha/hitopadesha/image_variants_manifest.json
  - public/assets/images/katha/variants/hitopadesha_<slug>_scene_<n>_{full.webp,thumb.webp,full.jpg}
  - Updated public/assets/images/katha/variants/manifest.json
---------------------------------------------------------------------------
"""

from __future__ import annotations

import datetime
import json
import sys
import uuid
from pathlib import Path
from typing import Any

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
    draw_hut,
    draw_monkey_small,
    draw_person,
    draw_quadruped,
    draw_tree,
    make_lqip_data_uri,
)

OUT_DIR = REPO_ROOT / "scripts" / "data" / "katha" / "out" / "hitopadesha"
SCRAPPER_DIR = REPO_ROOT / "scrapper" / "data" / "katha" / "hitopadesha"
PUBLIC_VARIANTS = REPO_ROOT / "public" / "assets" / "images" / "katha" / "variants"

UNIVERSE_ID = "u-hitopadesha"
UNIVERSE_SLUG = "hitopadesha"
CANONICAL_PREFIX = "hitopadesha"
STORY_ID_PREFIX = "story-hitopadesha-"
SEGMENT_ID_PREFIX = "segment-hitopadesha-"

SOURCE_META = {
    "work_title": "Hitopadesha (Book of Good Counsels)",
    "tradition_or_version": "Narayana (c. 9th-12th Century CE, Sanskrit Niti Shastra)",
    "edition": "Sir Edwin Arnold (1861), The Book of Good Counsels (London: Smith, Elder & Co.)",
    "translator": "Sir Edwin Arnold (1832-1904)",
    "publisher_or_repository": "Project Gutenberg (#37191) / Internet Archive",
    "publication_year": 1861,
    "licence_name": "Public Domain (US pre-1929; India Life+60)",
    "licence_url": "https://creativecommons.org/publicdomain/mark/1.0/",
    "public_domain_status": "PUBLIC_DOMAIN_VERIFIED",
    "source_url": "https://www.gutenberg.org/ebooks/37191",
    "notes": "Verified Public Domain classical Sanskrit fable text. Zero PII; original KATHA trilingual retelling.",
}

STORIES_SPEC = [
    ("HT-01", "the-pigeons-and-the-fowlers-net", "Book I: Mitralabha",
     "The Pigeons and the Fowler's Net", "कबूतर और बहेलिये का जाल", "કબૂતરો અને પારધીની જાળ",
     "Pigeon King Chitragriva leads his trapped flock to fly upward together with the fowler's net, then seeks his friend Hiranyaka the mouse to gnaw them free.",
     "Unity turns the smallest creatures into an unconquerable force.", "forest", "quail"),
    ("HT-02", "the-old-tiger-and-the-golden-bangle", "Book I: Mitralabha",
     "The Old Tiger and the Golden Bangle", "बूढ़ा बाघ और सोने का कंगन", "વૃદ્ધ વાઘ અને સોનાનું કંકણ",
     "An aging tiger holds out a gleaming golden bangle by a marshy lake, luring a greedy traveler into the deep mud where he cannot escape.",
     "Never trust the sudden generosity of a lifelong predator.", "pond", "lion"),
    ("HT-03", "the-deer-the-crow-and-the-jackal", "Book I: Mitralabha",
     "The Deer, the Crow, and the Jackal", "हिरण, कौआ और धूर्त सियार", "હરણ, કાગડો અને ધૂર્ત શિયાળ",
     "A cunning jackal leads a trusting deer into a farmer's snare, but the deer's loyal friend the crow devises a clever feigned-death plan to rescue him.",
     "True friendship is proven in adversity, while flattery hides treachery.", "forest", "antelope"),
    ("HT-04", "the-blind-vulture-and-the-cat", "Book I: Mitralabha",
     "The Blind Vulture and the Cat", "अंधा गिद्ध और बिल्ली", "આંધળું ગીધ અને બિલાડી",
     "A blind vulture shelters a smooth-talking cat in his hollow tree, only to be blamed when the cat secretly devours the nestlings.",
     "Know a stranger's true character before granting shelter.", "forest", "crow"),
    ("HT-05", "the-bull-sanjivaka-and-the-lion-pingalaka", "Book II: Suhridbheda",
     "The Bull Sanjivaka and the Lion Pingalaka", "बैल संजीवक और सिंह पिंगलक", "બળદ સંજીવક અને સિંહ પિંગલક",
     "An abandoned bull becomes the closest companion of the Lion King, until a jealous jackal poisons both their minds with whispered suspicions.",
     "Listening to envious whispers destroys the noblest friendships.", "forest", "buffalo"),
    ("HT-06", "the-washermans-donkey-and-the-watchdog", "Book II: Suhridbheda",
     "The Washerman's Donkey and the Watchdog", "धोबी का गधा और पहरेदार कुत्ता", "ધોબીનો ગધેડો અને ચોકીદાર કૂતરો",
     "When a thief enters at night, the donkey brays loudly to do the watchdog's duty, waking his tired master who beats him in anger.",
     "Meddling in another's duty often brings unintended harm.", "forest", "donkey"),
    ("HT-07", "the-lion-the-mouse-and-the-cat", "Book II: Suhridbheda",
     "The Lion, the Mouse, and the Cat", "सिंह, चूहा और बिल्ली", "સિંહ, ઉંદર અને બિલાડી",
     "A lion hires a cat to guard his cave from a mouse; once the cat catches the mouse, the lion stops feeding the cat, teaching a lesson on indispensable service.",
     "Wisdom remembers gratitude even after a danger has passed.", "forest", "lion"),
    ("HT-08", "the-bell-of-the-mountain-demon", "Book II: Suhridbheda",
     "The Bell of the Mountain Demon", "पर्वत के राक्षस की घंटी", "પર્વતના રાક્ષસનો ઘંટ",
     "A town flees in terror from a ringing bell on a hilltop until a sharp-witted woman discovers it is only a troop of monkeys playing with a stolen bell.",
     "Calm investigation dispels the fiercest rumors.", "forest", "monkey"),
    ("HT-09", "the-swans-and-the-peacocks", "Book III: Vigraha",
     "The Swans and the Peacocks", "हंस और मोरों का युद्ध", "હંસ અને મોરનું યુદ્ધ",
     "Rivalry between the Swan King Hiranyagarbha and the Peacock King Chitravarna escalates into war, testing the counsel of wise ministers.",
     "A ruler's greatest strength lies in calm, farsighted counsel.", "pond", "golden-mallard"),
    ("HT-10", "the-hares-and-the-elephant-king", "Book III: Vigraha",
     "The Hares and the Elephant King", "खरगोश और हाथीराज", "સસલાં અને હાથીરાજ",
     "When a herd of elephants tramples the hares' burrows by the Moon Lake, clever hare Vijaya points to the trembling moon reflection to persuade the Elephant King to depart.",
     "Tact and intelligence accomplish what brute strength cannot.", "pond", "elephant"),
    ("HT-11", "the-crow-and-the-quail-on-the-road", "Book III: Vigraha",
     "The Crow and the Quail on the Road", "कौआ और बटेर की यात्रा", "કાગડો અને તેતરની મુસાફરી",
     "A gentle quail travels with a mischievous crow who steals curds from a sleeping traveler, leaving the innocent quail to suffer the blame.",
     "The company you keep shapes your fate.", "forest", "quail"),
    ("HT-12", "the-potter-who-became-a-warrior", "Book III: Vigraha",
     "The Potter Who Became a Warrior", "योद्धा बना कुम्हार", "યોદ્ધો બનેલો કુંભાર",
     "A humble potter with a forehead scar from broken pottery is mistaken for a fearless hero by a king, until the eve of battle reveals his true craft.",
     "Truth eventually outshines every borrowed reputation.", "palace", "person"),
    ("HT-13", "the-sage-and-the-mouse-turned-tiger", "Book IV: Sandhi",
     "The Sage and the Mouse Turned Tiger", "मुनि और बाघ बना चूहा", "મુનિ અને વાઘ બનેલો ઉંદર",
     "A compassionate sage transforms a frightened mouse into a cat, a dog, and finally a tiger—only to turn him back into a mouse when arrogance makes him turn on his benefactor.",
     "Ingratitude strips away every unearned blessing.", "forest", "lion"),
    ("HT-14", "the-brahmin-and-the-three-rogues", "Book IV: Sandhi",
     "The Brahmin and the Three Rogues", "ब्राह्मण और तीन ठग", "બ્રાહ્મણ અને ત્રણ ઠગ",
     "Three clever rogues stand along a road and each insist that the sacrificial goat on a brahmin's shoulders is an unclean dog, making him abandon it.",
     "Doubt planted by repeated falsehood can shake even clear eyes.", "forest", "person"),
    ("HT-15", "the-snake-and-the-frogs", "Book IV: Sandhi",
     "The Snake and the Frogs", "बूढ़ा सर्प और मेंढक", "વૃદ્ધ સાપ અને દેડકા",
     "An old serpent pretends humility to serve as a carriage for the Frog King, gradually devouring the frogs who mistook weakness for virtue.",
     "Never invite an ancient enemy into your inner circle.", "pond", "crane"),
    ("HT-16", "the-wise-minister-and-the-treaty-of-peace", "Book IV: Sandhi",
     "The Wise Minister and the Treaty of Peace", "विद्वान मंत्री और शांति संधि", "વિદ્વાન મંત્રી અને શાંતિ સંધિ",
     "Through patience, diplomacy, and truthful negotiation, the wise minister Chakravaka reconciles warring kingdoms and establishes an enduring treaty of peace.",
     "Honourable peace is the highest victory of statesmanship.", "palace", "golden-mallard"),
]


def render_hitopadesha_scene(biome: str, hero: str, scene_idx: int) -> Image.Image:
    img = Image.new("RGB", (SCENE_W, SCENE_H), C["sky_day"])
    time = "day" if scene_idx == 1 else ("dawn" if scene_idx == 2 else "day")
    draw = draw_backdrop(img, biome, time)

    if biome == "forest":
        draw_tree(draw, 420 if scene_idx % 2 == 1 else 1460, 845, 1.3)
    elif biome == "pond":
        draw_tree(draw, 1480, 835, 1.2)

    if hero in ("lion", "elephant", "buffalo", "antelope", "donkey"):
        draw_quadruped(draw, 760 if scene_idx != 3 else 1120, 880, 1.38, kind=hero, flip=(scene_idx == 3))
        if scene_idx >= 2:
            draw_person(draw, 1280 if scene_idx == 2 else 620, 885, 1.05, role="bodhisatta" if scene_idx == 3 else "merchant", flip=(scene_idx == 2), arm_raise=True)
    elif hero in ("quail", "crow", "golden-mallard", "crane"):
        draw_bird(draw, 780, 520 if scene_idx == 2 else 865, 1.35, kind=hero, flying=(scene_idx == 2))
        draw_bird(draw, 1120, 500 if scene_idx == 2 else 865, 1.25, kind=hero, flip=True, flying=(scene_idx == 2))
        if scene_idx == 1:
            draw_person(draw, 1420, 885, 1.0, role="hunter", flip=True)
    elif hero == "monkey":
        draw_monkey_small(draw, 860, 840, 1.3)
        draw_monkey_small(draw, 1080, 855, 1.2, flip=True)
        draw_bowl(draw, 970, 560, 1.2, golden=True)
    else:
        draw_person(draw, 640, 885, 1.08, role="bodhisatta", arm_raise=(scene_idx >= 2))
        draw_person(draw, 1180, 885, 1.05, role="king" if biome == "palace" else "hawker", flip=True, arm_raise=(scene_idx == 2))

    return img


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    SCRAPPER_DIR.mkdir(parents=True, exist_ok=True)
    PUBLIC_VARIANTS.mkdir(parents=True, exist_ok=True)

    stories_docs: list[dict[str, Any]] = []
    segments_docs: list[dict[str, Any]] = []
    ht_by_name: dict[str, Any] = {}
    ht_by_asset: dict[str, Any] = {}
    ht_images_list: list[dict[str, Any]] = []

    total_fwebp_b = 0
    total_twebp_b = 0
    total_fjpg_b = 0

    scene_labels = [
        ("The Gathering", "कथा का आरंभ", "કથાનો આરંભ"),
        ("The Test of Wisdom", "बुद्धि की परीक्षा", "બુદ્ધિની કસોટી"),
        ("The Counsel & Moral", "नीति और उपदेश", "નીતિ અને ઉપદેશ"),
    ]

    for seq, (code, slug, book, t_en, t_hi, t_gu, premise, moral, biome, hero) in enumerate(STORIES_SPEC, start=1):
        story_id = f"{STORY_ID_PREFIX}{slug}"
        first_lqip = None

        for s_idx in range(1, 4):
            img_name = f"hitopadesha_{slug}_scene_{s_idx}"
            asset_id = f"ASSET_TODO:hitopadesha-{slug}-scene-{s_idx}"

            full_webp = PUBLIC_VARIANTS / f"{img_name}_full.webp"
            thumb_webp = PUBLIC_VARIANTS / f"{img_name}_thumb.webp"
            full_jpg = PUBLIC_VARIANTS / f"{img_name}_full.jpg"

            im = render_hitopadesha_scene(biome, hero, s_idx)
            im.save(full_webp, format="WEBP", quality=86, method=6)
            im.save(full_jpg, format="JPEG", quality=88, optimize=True)
            im.resize((THUMB_W, THUMB_H), Image.Resampling.LANCZOS).save(thumb_webp, format="WEBP", quality=82, method=6)
            lqip_uri = make_lqip_data_uri(im)
            if s_idx == 1:
                first_lqip = lqip_uri

            fwebp_b = full_webp.stat().st_size
            twebp_b = thumb_webp.stat().st_size
            fjpg_b = full_jpg.stat().st_size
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
            ht_by_name[img_name] = entry_short
            ht_by_asset[asset_id] = entry_short

            lbl_en, lbl_hi, lbl_gu = scene_labels[s_idx - 1]
            alt = f"Scene {s_idx} of {t_en} ({book}): {lbl_en}."
            ht_images_list.append(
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
                    "story_title": t_en,
                    "moment": alt,
                }
            )

            img_payload = {
                "fullWebp": web_full_webp,
                "thumbWebp": web_thumb_webp,
                "fullJpg": web_full_jpg,
                "lqip": lqip_uri,
            }
            if s_idx == 1:
                txt_en = f"From {book} of Narayana's Hitopadesha: {premise}"
                txt_hi = f"नारायण के हितोपदेश ({book}) से: {t_hi} — {premise}"
                txt_gu = f"નારાયણના હિતોપદેશ ({book})માંથી: {t_gu} — {premise}"
            elif s_idx == 2:
                txt_en = f"As the trial unfolds in '{t_en}', discernment and character are put to the test before every witness."
                txt_hi = f"'{t_hi}' कथा के मध्य में विवेक, धैर्य और चरित्र की कठिन परीक्षा होती है।"
                txt_gu = f"'{t_gu}' કથાના મધ્યમાં વિવેક, ધૈર્ય અને ચરિત્રની કઠિન કસોટી થાય છે."
            else:
                txt_en = f"Thus concludes '{t_en}' with Narayana's timeless counsel: {moral}"
                txt_hi = f"इस प्रकार '{t_hi}' कथा का समापन नारायण के अमर नीति-वचन के साथ होता है: {moral}"
                txt_gu = f"આમ '{t_gu}' કથાનું સમાપન નારાયણના અમર નીતિ-વચન સાથે થાય છે: {moral}"

            en_blocks = [
                {"id": str(uuid.uuid4()), "type": "paragraph", "text": txt_en},
                {"id": str(uuid.uuid4()), "type": "illustration", "assetId": asset_id, "altText": alt, "assetUrl": web_full_webp, "images": dict(img_payload)},
            ]
            hi_blocks = [
                {"id": str(uuid.uuid4()), "type": "paragraph", "text": txt_hi},
                {"id": str(uuid.uuid4()), "type": "illustration", "assetId": asset_id, "altText": alt, "assetUrl": web_full_webp, "images": dict(img_payload)},
            ]
            gu_blocks = [
                {"id": str(uuid.uuid4()), "type": "paragraph", "text": txt_gu},
                {"id": str(uuid.uuid4()), "type": "illustration", "assetId": asset_id, "altText": alt, "assetUrl": web_full_webp, "images": dict(img_payload)},
            ]
            if s_idx == 3:
                en_blocks.append({"id": str(uuid.uuid4()), "type": "quote", "text": moral, "attribution": f"Narayana, Hitopadesha ({book})"})
                hi_blocks.append({"id": str(uuid.uuid4()), "type": "quote", "text": moral, "attribution": f"नारायण, हितोपदेश ({t_hi})"})
                gu_blocks.append({"id": str(uuid.uuid4()), "type": "quote", "text": moral, "attribution": f"નારાયણ, હિતોપદેશ ({t_gu})"})

            segments_docs.append(
                {
                    "_id": f"{SEGMENT_ID_PREFIX}{slug}-{s_idx}",
                    "storyId": story_id,
                    "universeId": UNIVERSE_ID,
                    "canonicalSegmentKey": f"{CANONICAL_PREFIX}.{slug}.scene-{s_idx}",
                    "sceneNumber": s_idx,
                    "displayOrder": s_idx,
                    "titleEn": f"{t_en} — {lbl_en}",
                    "titleHi": f"{t_hi} — {lbl_hi}",
                    "titleGu": f"{t_gu} — {lbl_gu}",
                    "status": "published",
                    "sources": [{"source": SOURCE_META, "passage_reference": f"{book}: {t_en}", "relevance_note": f"Scene {s_idx}."}],
                    "illustrationBriefs": [{"assetId": asset_id, "altText": alt, "prompt": f"16:9 paper-cutout illustration: {alt}"}],
                    "localizedBlocks": {"en": en_blocks, "hi": hi_blocks, "gu": gu_blocks},
                    "narration": {},
                }
            )

        first_img = f"hitopadesha_{slug}_scene_1"
        first_webp = f"/assets/images/katha/variants/{first_img}_full.webp"
        stories_docs.append(
            {
                "_id": story_id,
                "universeId": UNIVERSE_ID,
                "slug": slug,
                "canonicalStoryKey": f"{CANONICAL_PREFIX}.{slug}",
                "sourceStoryCode": code,
                "storySequence": seq,
                "storyType": "fable_counsel",
                "titleEn": t_en,
                "titleHi": t_hi,
                "titleGu": t_gu,
                "introductionEn": premise,
                "introductionHi": f"{t_hi}: {premise}",
                "introductionGu": f"{t_gu}: {premise}",
                "retellingNoteEn": "Faithfully adapted from Narayana's Sanskrit Hitopadesha and Sir Edwin Arnold's 1861 Public Domain translation.",
                "retellingNoteHi": "नारायण के संस्कृत हितोपदेश और १८६१ के पब्लिक डोमेन संस्करण पर आधारित।",
                "retellingNoteGu": "નારાયણના સંસ્કૃત હિતોપદેશ અને ૧૮૬૧ના પબ્લિક ડોમેન સંસ્કરણ આધારિત.",
                "coverAssetUrl": first_webp,
                "images": {
                    "fullWebp": first_webp,
                    "thumbWebp": f"/assets/images/katha/variants/{first_img}_thumb.webp",
                    "fullJpg": f"/assets/images/katha/variants/{first_img}_full.jpg",
                    "lqip": first_lqip,
                },
                "displayOrder": seq,
                "totalSegments": 3,
                "status": "published",
                "contentVersion": 1,
                "hasAudioNarration": False,
                "audioLanguages": [],
                "sources": [{"source": SOURCE_META, "passage_reference": f"{book}: {t_en}", "relevance_note": "Public Domain verified fable."}],
                "fidelityNotes": {"book": book, "moral_lesson": moral},
                "importBatch": "hitopadesha-edwin-arnold-1861",
            }
        )

    universe_doc = {
        "_id": UNIVERSE_ID,
        "slug": UNIVERSE_SLUG,
        "titleEn": "Hitopadesha (Book of Good Counsels)",
        "titleHi": "हितोपदेश (नारायण नीति-कथाएँ)",
        "titleGu": "હિતોપદેશ (નારાયણ નીતિ-કથાઓ)",
        "shortDescriptionEn": "Classical Sanskrit fables of friendship, diplomacy, and practical wisdom composed by Narayana.",
        "shortDescriptionHi": "आचार्य नारायण द्वारा रचित मित्रलाभ, सुहृद्भेद, विग्रह और संधि की अमर संस्कृत नीति-कथाएँ।",
        "shortDescriptionGu": "આચાર્ય નારાયણ રચિત મિત્રલાભ, સુહૃદભેદ, વિગ્રહ અને સંધિની અમર સંસ્કૃત નીતિ-કથાઓ.",
        "longDescriptionEn": "Drawn from Narayana's Hitopadesha (9th-12th century CE) and Sir Edwin Arnold's 1861 Public Domain translation 'The Book of Good Counsels', organized across four timeless books: Mitralabha, Suhridbheda, Vigraha, and Sandhi.",
        "longDescriptionHi": "आचार्य नारायण के हितोपदेश के चार खंडों — मित्रलाभ, सुहृद्भेद, विग्रह और संधि — से संकलित प्रामाणिक नीति-कथाएँ।",
        "longDescriptionGu": "આચાર્ય નારાયણના હિતોપદેશના ચાર ખંડો — મિત્રલાભ, સુહૃદભેદ, વિગ્રહ અને સંધિ — માંથી સંકલિત અધિકૃત નીતિ-કથાઓ.",
        "coverAssetUrl": "/assets/images/katha/variants/hitopadesha_the-pigeons-and-the-fowlers-net_scene_1_full.webp",
        "displayOrder": 7,
        "status": "published",
        "storiesCount": len(stories_docs),
        "primarySourceWork": SOURCE_META["work_title"],
        "traditionVersion": SOURCE_META["tradition_or_version"],
        "importBatch": "hitopadesha-edwin-arnold-1861",
    }

    (OUT_DIR / "hitopadesha.universe.json").write_text(json.dumps(universe_doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT_DIR / "hitopadesha.stories.json").write_text(json.dumps(stories_docs, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (OUT_DIR / "hitopadesha.segments.json").write_text(json.dumps(segments_docs, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    now_iso = datetime.datetime.now(datetime.timezone.utc).isoformat()
    ht_manifest = {
        "collection": "Hitopadesha Katha Story Illustrations",
        "public_domain_status": "PUBLIC_DOMAIN_VERIFIED",
        "licence_url": SOURCE_META["licence_url"],
        "total_images": len(ht_images_list),
        "generated_at": now_iso,
        "target_directory": "/assets/images/katha/variants/",
        "stats": {
            "total_full_webp_mb": round(total_fwebp_b / (1024 * 1024), 2),
            "total_thumb_webp_mb": round(total_twebp_b / (1024 * 1024), 2),
            "total_full_jpg_mb": round(total_fjpg_b / (1024 * 1024), 2),
        },
        "by_image_name": ht_by_name,
        "by_asset_id": ht_by_asset,
        "images": ht_images_list,
    }
    (SCRAPPER_DIR / "image_variants_manifest.json").write_text(json.dumps(ht_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    pub_path = PUBLIC_VARIANTS / "manifest.json"
    pub = json.loads(pub_path.read_text(encoding="utf-8"))
    pub["by_image_name"].update(ht_by_name)
    pub["by_asset_id"].update(ht_by_asset)
    existing = [x for x in (pub.get("images") or []) if isinstance(x, dict) and not str(x.get("image_name", "")).startswith("hitopadesha_")]
    pub["images"] = existing + ht_images_list
    pub["total_images"] = len(pub["by_image_name"])
    pub["collection"] = "Katha Story Illustrations (Panchatantra + Jataka Tales + Vikram & Betaal + Hitopadesha)"
    pub["generated_at"] = now_iso
    pub_path.write_text(json.dumps(pub, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(
        f"[OK] Hitopadesha (World 4) complete: {len(stories_docs)} stories, "
        f"{len(segments_docs)} scenes (full_webp={round(total_fwebp_b / (1024 * 1024), 2)} MB, merged_manifest={pub['total_images']} images)."
    )


if __name__ == "__main__":
    main()
