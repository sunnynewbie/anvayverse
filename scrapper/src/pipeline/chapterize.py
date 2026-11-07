"""Cut ebook OCR text into single songs (chapterize). Keeps raw verbatim + ocr flag."""

from __future__ import annotations

import re
import unicodedata


_GUJ_DIGITS = str.maketrans("૦૧૨૩૪૫૬૭૮૯", "0123456789")
_DEV_DIGITS = str.maketrans("०१२३४५६७८९", "0123456789")


def find_year(text: str) -> str:
    """Find a 4-digit print year (1800-1965) in header/footer pages. '' if none."""
    ascii_head = text[:6000].translate(_GUJ_DIGITS).translate(_DEV_DIGITS)
    for m in re.finditer(r"\b(18\d{2}|19[0-5]\d|196[0-5])\b", ascii_head):
        return m.group(1)
    return ""


def split_songs(text: str, limit: int = 0) -> list[dict[str, str]]:
    """Split book text into songs by numbered/short-title headings.

    A heading = short line (<60 chars) that is numbered (1., ૧., (1))
    or fully in Indic script with no danda (likely a song title).
    Returns [{title, text}]. Front matter (first chunk before any heading) skipped.
    """
    text = unicodedata.normalize("NFC", text)
    lines = text.splitlines()
    songs: list[dict[str, str]] = []
    cur_title = ""
    cur_buf: list[str] = []
    started = False

    def flush() -> None:
        if started and cur_title and any(ln.strip() for ln in cur_buf):
            songs.append({"title": cur_title, "text": "\n".join(cur_buf).strip()})

    for raw in lines:
        ln = re.sub(r"[ \t]+", " ", raw).strip()
        # skip OCR page headers/footers and empty noise
        if not ln or re.fullmatch(r"[\d\s\-–—|/\\_.·•*+×xX]+", ln):
            if started and cur_buf and cur_buf[-1].strip():
                cur_buf.append("")
            continue
        if _is_heading(ln):
            flush()
            cur_title = _clean_title(ln)
            cur_buf = []
            started = True
            continue
        if started:
            cur_buf.append(ln)
    flush()
    if limit:
        songs = songs[:limit]
    return songs


def _is_heading(ln: str) -> bool:
    """Short numbered line or short Indic-only title line."""
    if len(ln) > 60:
        return False
    if re.match(r"^[\(\[]?[\d૦-૯]+\s*[\.\)\]:\-–—]\s*\S", ln):
        return True
    if re.fullmatch(r"[\u0A80-\u0AFF\u0900-\u097F\s।॥,;!?:'\"\-–—()]+", ln):
        words = ln.split()
        if 1 <= len(words) <= 8 and not re.search(r"[।॥]", ln):
            return True
    return False


def _clean_title(ln: str) -> str:
    """Strip numbering/punctuation to a bare title."""
    t = re.sub(r"^[\(\[]?[\d૦-૯]+\s*[\.\)\]:\-–—]\s*", "", ln)
    return t.strip(" .:;|—–-()[]\"'").strip()
