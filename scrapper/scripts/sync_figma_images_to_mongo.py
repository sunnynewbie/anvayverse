# -*- coding: utf-8 -*-
"""
Syncs extracted Figma images into MongoDB Atlas:
1. Populates the `media_assets` collection with comprehensive metadata & category links.
2. Updates `deities` collection with `imageUrl` and `avatarUrl`.
3. Updates `works` collection with `thumbnailUrl` and `coverImageUrl`.
4. Updates `occasions` collection with `heroImageUrl`.
5. Updates local CSV/JSON files in scrapper/data for complete offline pack alignment.
"""

from __future__ import annotations

import csv
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from dotenv import load_dotenv
load_dotenv(ROOT / ".env")
load_dotenv(ROOT.parent / ".env")

import certifi
from pymongo import MongoClient

MEDIA_ASSETS_DATA = [
    # --- Deities (Explorer & Grid) ---
    {
        "_id": "img_deity_d02_shiv_banner",
        "title": {"gu": "મહાદેવ શિવ (શૈવ કુલ દર્શન)", "gujlish": "Mahadev Shiv (Shaiva Kula Banner)"},
        "category": "deity",
        "categoryId": "D02",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:49",
        "imageRef": "7da9213e1f4ffede2a034b9167d5ac75bab0a0b4",
        "fileName": "d02_shiv_banner.png",
        "assetPath": "assets/images/deities/d02_shiv_banner.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["shiva", "somnath", "shaiva", "bholenath", "mahashivratri", "somvar"]
    },
    {
        "_id": "img_deity_d18_kalabhairav",
        "title": {"gu": "શ્રી કાલભૈરવ દર્શન", "gujlish": "Shri Kalabhairav Darshan"},
        "category": "deity",
        "categoryId": "D18",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:140",
        "imageRef": "7174574c48ff20edf71c5dc2257d1a3e2a0b9e0f",
        "fileName": "d18_kalabhairav.png",
        "assetPath": "assets/images/deities/d18_kalabhairav.png",
        "dimensions": {"width": 147, "height": 80},
        "format": "png",
        "tags": ["kalabhairav", "kashi", "bhairav", "shaiva"]
    },
    {
        "_id": "img_deity_d07_mataji_banner",
        "title": {"gu": "આદ્ય શક્તિ જગદંબા માતાજી (શાક્ત કુલ)", "gujlish": "Aadhya Shakti Jagdamba Mataji (Shakta Kula Banner)"},
        "category": "deity",
        "categoryId": "D07",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:171",
        "imageRef": "ced8c0dd3ea4d27e31557552f2501b4a8f7039d3",
        "fileName": "d07_mataji_banner.png",
        "assetPath": "assets/images/deities/d07_mataji_banner.png",
        "dimensions": {"width": 206, "height": 112},
        "format": "png",
        "tags": ["mataji", "durga", "ambaji", "shakta", "navratri"]
    },
    {
        "_id": "img_deity_d01_ganesh",
        "title": {"gu": "શ્રી ગણેશજી", "gujlish": "Shri Ganeshji"},
        "category": "deity",
        "categoryId": "D01",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:272",
        "imageRef": "0b814c8272eb0b2a04f1fe755348f911b93a7410",
        "fileName": "d01_ganesh.png",
        "assetPath": "assets/images/deities/d01_ganesh.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["ganesh", "pratham_pujya", "vighnaharta", "budhvar", "chaturthi"]
    },
    {
        "_id": "img_deity_d06_hanuman",
        "title": {"gu": "હનુમાનજી દાદા", "gujlish": "Hanumanji Dada"},
        "category": "deity",
        "categoryId": "D06",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:284",
        "imageRef": "c5a21fa524a046bb02a71522e8c8ce8768f77bf8",
        "fileName": "d06_hanuman.png",
        "assetPath": "assets/images/deities/d06_hanuman.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["hanuman", "kashtbhanjan", "sankatmochan", "mangalvar", "shanivar"]
    },
    {
        "_id": "img_deity_d05_krishna",
        "title": {"gu": "શ્રી કૃષ્ણ ભગવાન", "gujlish": "Shri Krishna Bhagwan"},
        "category": "deity",
        "categoryId": "D05",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:296",
        "imageRef": "4ac5e1370311f9488bfb1a9abd9a6e5d6bf8da18",
        "fileName": "d05_krishna.png",
        "assetPath": "assets/images/deities/d05_krishna.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["krishna", "dwarkadhish", "shyam", "vaishnav", "janmashtami"]
    },
    {
        "_id": "img_deity_d04_ram",
        "title": {"gu": "પ્રભુ શ્રી રામ", "gujlish": "Prabhu Shri Ram"},
        "category": "deity",
        "categoryId": "D04",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:308",
        "imageRef": "c96fbda303c6c912755d123a49fe3974c8a1db05",
        "fileName": "d04_ram.png",
        "assetPath": "assets/images/deities/d04_ram.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["ram", "maryada_purushottam", "ayodhya", "ramnavmi", "vaishnav"]
    },
    {
        "_id": "img_deity_d08_surya",
        "title": {"gu": "સૂર્ય નારાયણ", "gujlish": "Surya Narayan"},
        "category": "deity",
        "categoryId": "D08",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:320",
        "imageRef": "abd7546955ef566e1d608c7a4bebcb2891c7a7d0",
        "fileName": "d08_surya.png",
        "assetPath": "assets/images/deities/d08_surya.png",
        "dimensions": {"width": 344, "height": 192},
        "format": "png",
        "tags": ["surya", "aditya", "ravivar", "navagraha"]
    },
    {
        "_id": "img_deity_d14_shani",
        "title": {"gu": "શનિદેવ મહારાજ", "gujlish": "Shanidev Maharaj"},
        "category": "deity",
        "categoryId": "D14",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:332",
        "imageRef": "3c6539bc51cf1feca77c35c13ae6fd0731486e75",
        "fileName": "d14_shani.png",
        "assetPath": "assets/images/deities/d14_shani.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["shani", "karmaphal", "shanivar", "navagraha"]
    },
    {
        "_id": "img_deity_d11_gayatri",
        "title": {"gu": "ગાયત્રી વેદમાતા", "gujlish": "Gayatri Vedmata"},
        "category": "deity",
        "categoryId": "D11",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:344",
        "imageRef": "25911d761549f05496677de066ebfb299e12fa75",
        "fileName": "d11_gayatri.png",
        "assetPath": "assets/images/deities/d11_gayatri.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["gayatri", "vedmata", "guruvar", "mantra"]
    },
    {
        "_id": "img_deity_d12_saraswati",
        "title": {"gu": "મા સરસ્વતી", "gujlish": "Maa Saraswati"},
        "category": "deity",
        "categoryId": "D12",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:356",
        "imageRef": "3b6473c219bd6ca9f859ee6d3d8b6b1c0dcc27bc",
        "fileName": "d12_saraswati.png",
        "assetPath": "assets/images/deities/d12_saraswati.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["saraswati", "vidya", "vani", "guruvar", "vasant_panchami"]
    },
    {
        "_id": "img_deity_d10_lakshmi",
        "title": {"gu": "મહાલક્ષ્મી માતાજી", "gujlish": "Mahalakshmi Mataji"},
        "category": "deity",
        "categoryId": "D10",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:368",
        "imageRef": "8069ae96065ff63bf80fa82568afce0efab31af7",
        "fileName": "d10_lakshmi.png",
        "assetPath": "assets/images/deities/d10_lakshmi.png",
        "dimensions": {"width": 344, "height": 192},
        "format": "png",
        "tags": ["lakshmi", "shri_suktam", "kanakdhara", "shukravar", "diwali"]
    },
    {
        "_id": "img_deity_d16_dattatreya",
        "title": {"gu": "ગુરુ દત્તાત્રેય", "gujlish": "Guru Dattatreya"},
        "category": "deity",
        "categoryId": "D16",
        "screenContext": "deity_explorer",
        "figmaNodeId": "7:380",
        "imageRef": "61cc100d067268be04c9797c61d6f9e23bd7620d",
        "fileName": "d16_dattatreya.png",
        "assetPath": "assets/images/deities/d16_dattatreya.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["dattatreya", "girnar", "trimurti", "guruvar"]
    },

    # --- Home Screen Deity Quick Avatars ---
    {
        "_id": "img_deity_d01_ganesh_avatar",
        "title": {"gu": "શ્રી ગણેશ અવતાર", "gujlish": "Shri Ganesh Avatar"},
        "category": "deity_avatar",
        "categoryId": "D01",
        "screenContext": "home",
        "figmaNodeId": "7:516",
        "imageRef": "1370a31e7e23bd294ec31e32f65421d545997903",
        "fileName": "d01_ganesh_avatar.png",
        "assetPath": "assets/images/deities/d01_ganesh_avatar.png",
        "dimensions": {"width": 220, "height": 120},
        "format": "png",
        "tags": ["ganesh", "avatar", "home"]
    },
    {
        "_id": "img_deity_d02_shiv_avatar",
        "title": {"gu": "મહાદેવ શિવ અવતાર", "gujlish": "Mahadev Shiv Avatar"},
        "category": "deity_avatar",
        "categoryId": "D02",
        "screenContext": "home",
        "figmaNodeId": "7:525",
        "imageRef": "5dcfbc53fe8c6c01c4573ebd622301260b0e016b",
        "fileName": "d02_shiv_avatar.png",
        "assetPath": "assets/images/deities/d02_shiv_avatar.png",
        "dimensions": {"width": 215, "height": 120},
        "format": "png",
        "tags": ["shiva", "avatar", "home"]
    },
    {
        "_id": "img_deity_d05_krishna_avatar",
        "title": {"gu": "શ્રી કૃષ્ણ અવતાર", "gujlish": "Shri Krishna Avatar"},
        "category": "deity_avatar",
        "categoryId": "D05",
        "screenContext": "home",
        "figmaNodeId": "7:536",
        "imageRef": "50ac8e95563663394126eeaa5e963b73e781bb27",
        "fileName": "d05_krishna_avatar.png",
        "assetPath": "assets/images/deities/d05_krishna_avatar.png",
        "dimensions": {"width": 220, "height": 120},
        "format": "png",
        "tags": ["krishna", "avatar", "home"]
    },
    {
        "_id": "img_deity_d07_ambaji_avatar",
        "title": {"gu": "અંબા માતા અવતાર", "gujlish": "Amba Mata Avatar"},
        "category": "deity_avatar",
        "categoryId": "D07",
        "screenContext": "home",
        "figmaNodeId": "7:544",
        "imageRef": "035434be41d040dc1aedef82a9e91184b0ba0de2",
        "fileName": "d07_ambaji_avatar.png",
        "assetPath": "assets/images/deities/d07_ambaji_avatar.png",
        "dimensions": {"width": 220, "height": 120},
        "format": "png",
        "tags": ["mataji", "ambaji", "avatar", "home"]
    },
    {
        "_id": "img_deity_d06_hanuman_avatar",
        "title": {"gu": "શ્રી હનુમાન અવતાર", "gujlish": "Shri Hanuman Avatar"},
        "category": "deity_avatar",
        "categoryId": "D06",
        "screenContext": "home",
        "figmaNodeId": "7:552",
        "imageRef": "aa4e2ef1b386f7c9c19635e75fb1e8d24ced1f31",
        "fileName": "d06_hanuman_avatar.png",
        "assetPath": "assets/images/deities/d06_hanuman_avatar.png",
        "dimensions": {"width": 215, "height": 120},
        "format": "png",
        "tags": ["hanuman", "avatar", "home"]
    },
    {
        "_id": "img_deity_d18_kalabhairav_avatar",
        "title": {"gu": "કાલભૈરવ અવતાર", "gujlish": "Kalabhairav Avatar"},
        "category": "deity_avatar",
        "categoryId": "D18",
        "screenContext": "home",
        "figmaNodeId": "7:560",
        "imageRef": "52a974fb03e025e676ac371b7011fa0708c558de",
        "fileName": "d18_kalabhairav_avatar.png",
        "assetPath": "assets/images/deities/d18_kalabhairav_avatar.png",
        "dimensions": {"width": 220, "height": 120},
        "format": "png",
        "tags": ["kalabhairav", "avatar", "home"]
    },
    {
        "_id": "img_deity_d19_ganga_avatar",
        "title": {"gu": "ગંગા માતા અવતાર", "gujlish": "Ganga Mata Avatar"},
        "category": "deity_avatar",
        "categoryId": "D19",
        "screenContext": "home",
        "figmaNodeId": "7:568",
        "imageRef": "9db191c35eff20747b0ed8d51e71a1c4fe4bfa58",
        "fileName": "d19_ganga_avatar.png",
        "assetPath": "assets/images/deities/d19_ganga_avatar.png",
        "dimensions": {"width": 215, "height": 120},
        "format": "png",
        "tags": ["ganga", "avatar", "home"]
    },
    {
        "_id": "img_deity_d14_shani_avatar",
        "title": {"gu": "શનિદેવ અવતાર", "gujlish": "Shanidev Avatar"},
        "category": "deity_avatar",
        "categoryId": "D14",
        "screenContext": "home",
        "figmaNodeId": "7:576",
        "imageRef": "d9ba31fefd0a319aa908db8e26979d50f3e331ab",
        "fileName": "d14_shani_avatar.png",
        "assetPath": "assets/images/deities/d14_shani_avatar.png",
        "dimensions": {"width": 120, "height": 120},
        "format": "png",
        "tags": ["shani", "avatar", "home"]
    },

    # --- Home Hero Banner ---
    {
        "_id": "img_hero_somvar_sandhya_shiv_tandav",
        "title": {"gu": "સોમવાર સંધ્યા વિશેષ • શિવ તાંડવ સ્તોત્રમ્", "gujlish": "Somvar Sandhya Featured • Shiv Tandav Stotram"},
        "category": "hero",
        "categoryId": "var-som",
        "subCategory": "samay-sandhya",
        "screenContext": "home",
        "figmaNodeId": "7:476",
        "imageRef": "d70482f762fbe214bf6019dfbbb4423024213ca5",
        "fileName": "hero_somvar_sandhya_shiv_tandav.png",
        "assetPath": "assets/images/heroes/hero_somvar_sandhya_shiv_tandav.png",
        "dimensions": {"width": 229, "height": 128},
        "format": "png",
        "tags": ["hero", "somvar", "sandhya", "shiv-tandav-stotram", "D02"]
    },

    # --- Work Catalog Thumbnails ---
    {
        "_id": "img_work_shiv_tandav_thumb",
        "title": {"gu": "શિવ તાંડવ સ્તોત્રમ્ થંબનેલ", "gujlish": "Shiv Tandav Stotram Thumbnail"},
        "category": "work",
        "categoryId": "shiv-tandav-stotram",
        "screenContext": "library",
        "figmaNodeId": "7:869",
        "imageRef": "1b2e731dc7ebc06ca00a7fb60053687d5367b47b",
        "fileName": "shiv_tandav_stotram_thumb.png",
        "assetPath": "assets/images/works/shiv_tandav_stotram_thumb.png",
        "dimensions": {"width": 172, "height": 96},
        "format": "png",
        "tags": ["work", "stotra", "shiv-tandav-stotram", "D02"]
    },
    {
        "_id": "img_work_hanuman_chalisa_thumb",
        "title": {"gu": "શ્રી હનુમાન ચાલીસા થંબનેલ", "gujlish": "Shri Hanuman Chalisa Thumbnail"},
        "category": "work",
        "categoryId": "hanuman-chalisa",
        "screenContext": "library",
        "figmaNodeId": "7:914",
        "imageRef": "8c5bc8cab0d59b865cd3a93819b25a71c673ca0d",
        "fileName": "hanuman_chalisa_thumb.png",
        "assetPath": "assets/images/works/hanuman_chalisa_thumb.png",
        "dimensions": {"width": 96, "height": 172},
        "format": "png",
        "tags": ["work", "chalisa", "hanuman-chalisa", "D06"]
    },
    {
        "_id": "img_work_jai_adhya_shakti_thumb",
        "title": {"gu": "જય આદ્યા શક્તિ આરતી થંબનેલ", "gujlish": "Jay Adhya Shakti Aarti Thumbnail"},
        "category": "work",
        "categoryId": "jai-adhya-shakti",
        "screenContext": "library",
        "figmaNodeId": "7:959",
        "imageRef": "1ac6824d6896094b5d6e46dbd6f158e9ff3fd98f",
        "fileName": "jai_adhya_shakti_thumb.png",
        "assetPath": "assets/images/works/jai_adhya_shakti_thumb.png",
        "dimensions": {"width": 176, "height": 96},
        "format": "png",
        "tags": ["work", "aarti", "jai-adhya-shakti", "D07"]
    },
    {
        "_id": "img_work_mahishasura_mardini_thumb",
        "title": {"gu": "મહિષાસુર મર્દિની સ્તોત્રમ્ થંબનેલ", "gujlish": "Mahishasura Mardini Stotram Thumbnail"},
        "category": "work",
        "categoryId": "mahishasura-mardini-stotram",
        "screenContext": "library",
        "figmaNodeId": "7:1004",
        "imageRef": "0d44d1aaac2fb96d7ff3131e2e1a2b219d0f2881",
        "fileName": "mahishasura_mardini_thumb.png",
        "assetPath": "assets/images/works/mahishasura_mardini_thumb.png",
        "dimensions": {"width": 176, "height": 96},
        "format": "png",
        "tags": ["work", "stotra", "mahishasura-mardini-stotram", "D07"]
    },
    {
        "_id": "img_work_kalabhairav_ashtakam_thumb",
        "title": {"gu": "કાલભૈરવાષ્ટકમ્ થંબનેલ", "gujlish": "Kalabhairava Ashtakam Thumbnail"},
        "category": "work",
        "categoryId": "kalabhairav-ashtakam",
        "screenContext": "library",
        "figmaNodeId": "7:1049",
        "imageRef": "c17171215549a4c05783c8e7e6ee9dc7572d15c4",
        "fileName": "kalabhairav_ashtakam_thumb.png",
        "assetPath": "assets/images/works/kalabhairav_ashtakam_thumb.png",
        "dimensions": {"width": 176, "height": 96},
        "format": "png",
        "tags": ["work", "ashtak", "kalabhairav-ashtakam", "D18"]
    },
    {
        "_id": "img_work_madhurashtakam_thumb",
        "title": {"gu": "મધુરાષ્ટકમ્ થંબનેલ", "gujlish": "Madhurashtakam Thumbnail"},
        "category": "work",
        "categoryId": "madhurashtakam",
        "screenContext": "library",
        "figmaNodeId": "7:1094",
        "imageRef": "48543dad898b42512f5f58479a3b7ebaf52feb4d",
        "fileName": "madhurashtakam_thumb.png",
        "assetPath": "assets/images/works/madhurashtakam_thumb.png",
        "dimensions": {"width": 172, "height": 96},
        "format": "png",
        "tags": ["work", "ashtak", "madhurashtakam", "D05"]
    },

    # --- Sacred Pooja Reader Artworks ---
    {
        "_id": "img_reader_canvas_shiv_tandav",
        "title": {"gu": "શિવ તાંડવ ચિંતન કેનવાસ", "gujlish": "Shiv Tandav Chanting Sanctuary Canvas"},
        "category": "reader",
        "categoryId": "shiv-tandav-stotram",
        "screenContext": "reader",
        "figmaNodeId": "7:1264",
        "imageRef": "ef843bbf7931aace29a2417878f6993c111e1472",
        "fileName": "reader_canvas_shiv_tandav.png",
        "assetPath": "assets/images/reader/reader_canvas_shiv_tandav.png",
        "dimensions": {"width": 294, "height": 160},
        "format": "png",
        "tags": ["reader", "canvas", "shiv-tandav-stotram", "D02"]
    },
    {
        "_id": "img_reader_offering_shiva",
        "title": {"gu": "શિવ પૂજા બિલ્વપત્ર અર્પણ ચિત્ર", "gujlish": "Sacred Shiva Bilva Offering Artwork"},
        "category": "reader",
        "categoryId": "shiv-tandav-stotram",
        "screenContext": "reader",
        "figmaNodeId": "7:1355",
        "imageRef": "fdbcca41bfe0dcddbf33a5158cac2b4c470f0f1a",
        "fileName": "reader_offering_shiva.png",
        "assetPath": "assets/images/reader/reader_offering_shiva.png",
        "dimensions": {"width": 352, "height": 192},
        "format": "png",
        "tags": ["reader", "offering", "shiva", "D02"]
    },

    # --- App Branding Assets ---
    {
        "_id": "img_brand_sacred_diya_logo",
        "title": {"gu": "ભક્તિ વાણી પવિત્ર દિવ્ય દીપક લોગો", "gujlish": "Bhakti Vani Sacred Diya Logo"},
        "category": "branding",
        "categoryId": "app_logo",
        "screenContext": "header",
        "figmaNodeId": "7:392",
        "imageRef": "9debc7df12bd5f8b448239701ea67ca4f7da4285",
        "fileName": "sacred_diya_logo.png",
        "assetPath": "assets/images/branding/sacred_diya_logo.png",
        "dimensions": {"width": 64, "height": 64},
        "format": "png",
        "tags": ["branding", "logo", "diya"]
    },
    {
        "_id": "img_brand_profile_avatar",
        "title": {"gu": "પવિત્ર ભક્ત પ્રોફાઇલ વિગ્નેટ", "gujlish": "Sacred Devotee Profile Vignette"},
        "category": "branding",
        "categoryId": "profile",
        "screenContext": "header",
        "figmaNodeId": "7:407",
        "imageRef": "17d21af6426d274e44350c208319bf33b18c514a",
        "fileName": "profile_avatar.png",
        "assetPath": "assets/images/branding/profile_avatar.png",
        "dimensions": {"width": 64, "height": 64},
        "format": "png",
        "tags": ["branding", "profile", "avatar"]
    }
]

DEITY_IMAGE_MAPPINGS = {
    "D01": {
        "imageUrl": "assets/images/deities/d01_ganesh.png",
        "avatarUrl": "assets/images/deities/d01_ganesh_avatar.png",
        "mediaAssetId": "img_deity_d01_ganesh"
    },
    "D02": {
        "imageUrl": "assets/images/deities/d02_shiv_banner.png",
        "avatarUrl": "assets/images/deities/d02_shiv_avatar.png",
        "mediaAssetId": "img_deity_d02_shiv_banner"
    },
    "D04": {
        "imageUrl": "assets/images/deities/d04_ram.png",
        "avatarUrl": "assets/images/deities/d04_ram.png",
        "mediaAssetId": "img_deity_d04_ram"
    },
    "D05": {
        "imageUrl": "assets/images/deities/d05_krishna.png",
        "avatarUrl": "assets/images/deities/d05_krishna_avatar.png",
        "mediaAssetId": "img_deity_d05_krishna"
    },
    "D06": {
        "imageUrl": "assets/images/deities/d06_hanuman.png",
        "avatarUrl": "assets/images/deities/d06_hanuman_avatar.png",
        "mediaAssetId": "img_deity_d06_hanuman"
    },
    "D07": {
        "imageUrl": "assets/images/deities/d07_mataji_banner.png",
        "avatarUrl": "assets/images/deities/d07_ambaji_avatar.png",
        "mediaAssetId": "img_deity_d07_mataji_banner"
    },
    "D08": {
        "imageUrl": "assets/images/deities/d08_surya.png",
        "avatarUrl": "assets/images/deities/d08_surya.png",
        "mediaAssetId": "img_deity_d08_surya"
    },
    "D10": {
        "imageUrl": "assets/images/deities/d10_lakshmi.png",
        "avatarUrl": "assets/images/deities/d10_lakshmi.png",
        "mediaAssetId": "img_deity_d10_lakshmi"
    },
    "D11": {
        "imageUrl": "assets/images/deities/d11_gayatri.png",
        "avatarUrl": "assets/images/deities/d11_gayatri.png",
        "mediaAssetId": "img_deity_d11_gayatri"
    },
    "D12": {
        "imageUrl": "assets/images/deities/d12_saraswati.png",
        "avatarUrl": "assets/images/deities/d12_saraswati.png",
        "mediaAssetId": "img_deity_d12_saraswati"
    },
    "D14": {
        "imageUrl": "assets/images/deities/d14_shani.png",
        "avatarUrl": "assets/images/deities/d14_shani_avatar.png",
        "mediaAssetId": "img_deity_d14_shani"
    },
    "D16": {
        "imageUrl": "assets/images/deities/d16_dattatreya.png",
        "avatarUrl": "assets/images/deities/d16_dattatreya.png",
        "mediaAssetId": "img_deity_d16_dattatreya"
    },
    "D18": {
        "imageUrl": "assets/images/deities/d18_kalabhairav.png",
        "avatarUrl": "assets/images/deities/d18_kalabhairav_avatar.png",
        "mediaAssetId": "img_deity_d18_kalabhairav"
    },
    "D19": {
        "imageUrl": "assets/images/deities/d19_ganga_avatar.png",
        "avatarUrl": "assets/images/deities/d19_ganga_avatar.png",
        "mediaAssetId": "img_deity_d19_ganga_avatar"
    }
}

WORK_IMAGE_MAPPINGS = {
    "shiv-tandav-stotram": {
        "thumbnailUrl": "assets/images/works/shiv_tandav_stotram_thumb.png",
        "coverImageUrl": "assets/images/reader/reader_canvas_shiv_tandav.png",
        "offeringImageUrl": "assets/images/reader/reader_offering_shiva.png"
    },
    "hanuman-chalisa": {
        "thumbnailUrl": "assets/images/works/hanuman_chalisa_thumb.png",
        "coverImageUrl": "assets/images/deities/d06_hanuman.png"
    },
    "jai-adhya-shakti": {
        "thumbnailUrl": "assets/images/works/jai_adhya_shakti_thumb.png",
        "coverImageUrl": "assets/images/deities/d07_mataji_banner.png"
    },
    "mahishasura-mardini-stotram": {
        "thumbnailUrl": "assets/images/works/mahishasura_mardini_thumb.png",
        "coverImageUrl": "assets/images/deities/d07_mataji_banner.png"
    },
    "kalabhairav-ashtakam": {
        "thumbnailUrl": "assets/images/works/kalabhairav_ashtakam_thumb.png",
        "coverImageUrl": "assets/images/deities/d18_kalabhairav.png"
    },
    "madhurashtakam": {
        "thumbnailUrl": "assets/images/works/madhurashtakam_thumb.png",
        "coverImageUrl": "assets/images/deities/d05_krishna.png"
    }
}

OCCASION_IMAGE_MAPPINGS = {
    "var-som": {
        "heroImageUrl": "assets/images/heroes/hero_somvar_sandhya_shiv_tandav.png"
    },
    "samay-sandhya": {
        "heroImageUrl": "assets/images/heroes/hero_somvar_sandhya_shiv_tandav.png"
    }
}


def sync_local_taxonomy():
    """Update local taxonomy JSON and CSV files."""
    deities_json_path = ROOT / "data" / "taxonomy" / "deities.json"
    if deities_json_path.exists():
        with open(deities_json_path, "r", encoding="utf-8") as f:
            deities = json.load(f)
        for d in deities:
            d_id = d.get("id")
            if d_id in DEITY_IMAGE_MAPPINGS:
                d.update(DEITY_IMAGE_MAPPINGS[d_id])
        with open(deities_json_path, "w", encoding="utf-8") as f:
            json.dump(deities, f, ensure_ascii=False, indent=2)
        print("Updated scrapper/data/taxonomy/deities.json with image mappings.")

    # Save media_assets.json
    media_json_path = ROOT / "data" / "exports" / "media_assets.json"
    media_json_path.parent.mkdir(parents=True, exist_ok=True)
    with open(media_json_path, "w", encoding="utf-8") as f:
        json.dump(MEDIA_ASSETS_DATA, f, ensure_ascii=False, indent=2)
    print("Saved scrapper/data/exports/media_assets.json with 32 records.")


def sync_mongo():
    uri = os.environ.get("MONGODB_URI", "")
    db_name = os.environ.get("MONGODB_DB", "bhaktivani")
    
    if not uri:
        print("MONGODB_URI not found. Skipping live Mongo sync.")
        return

    print(f"\nConnecting to MongoDB Atlas ({db_name})...")
    client = MongoClient(uri, tlsCAFile=certifi.where(), serverSelectionTimeoutMS=10000)
    db = client[db_name]

    # 1. Sync media_assets collection
    db.media_assets.drop()
    db.media_assets.insert_many(MEDIA_ASSETS_DATA)
    print(f"Synced {len(MEDIA_ASSETS_DATA)} records into MongoDB Atlas 'media_assets' collection.")

    # 2. Update deities in MongoDB
    deity_updated_count = 0
    for d_id, img_data in DEITY_IMAGE_MAPPINGS.items():
        res = db.deities.update_one({"id": d_id}, {"$set": img_data})
        if res.matched_count:
            deity_updated_count += 1
    print(f"Updated {deity_updated_count} deities in MongoDB Atlas with image mappings.")

    # 3. Update works in MongoDB
    works_updated_count = 0
    for slug, img_data in WORK_IMAGE_MAPPINGS.items():
        res = db.works.update_one({"slug": slug}, {"$set": img_data})
        if res.matched_count:
            works_updated_count += 1
    print(f"Updated {works_updated_count} works in MongoDB Atlas with thumbnail and cover images.")

    # 4. Update occasions in MongoDB
    occasions_updated_count = 0
    for occ_id, img_data in OCCASION_IMAGE_MAPPINGS.items():
        res = db.occasions.update_one({"id": occ_id}, {"$set": img_data})
        if res.matched_count:
            occasions_updated_count += 1
    print(f"Updated {occasions_updated_count} occasions in MongoDB Atlas with hero images.")

    print("\n================ MongoDB Atlas Status ================")
    for c in sorted(db.list_collection_names()):
        print(f"  • {c:20s}: {db[c].count_documents({})} documents")
    print("======================================================\n")
    client.close()


if __name__ == "__main__":
    sync_local_taxonomy()
    try:
        sync_mongo()
    except Exception as e:
        print("MongoDB Atlas sync note:", e)

