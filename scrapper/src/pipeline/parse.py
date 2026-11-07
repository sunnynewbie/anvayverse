"""Parse raw Wikisource pages into candidate works (Step 6). No invention."""

from __future__ import annotations

import re
import unicodedata

_TEMPLATE_RE = re.compile(r"\{\{.*?\}\}", re.DOTALL)
_REF_RE = re.compile(r"<ref.*?</ref>|<ref.*?/>", re.DOTALL | re.IGNORECASE)
_TAG_RE = re.compile(r"<[^>]+>")
_WIKILINK_RE = re.compile(r"\[\[(?:[^|\]]*\|)?([^\]]+)\]\]")
_NAV_CHARS = ("←", "→")
_SPAM_RE = re.compile(r"https?://|click below|download free|print it", re.IGNORECASE)
_STRAY_BRACE_RE = re.compile(r"[{}]+")


def _is_verse_line(s: str) -> bool:
    """Keep lines with real content: Indic script or alphanumeric words."""
    if _SPAM_RE.search(s):
        return False
    naked = _STRAY_BRACE_RE.sub("", s).strip(" .:;|—–-")
    if not naked:
        return False
    if re.search(r"[\u0A80-\u0AFF\u0900-\u097F]", s):
        return True
    words = re.findall(r"[A-Za-z]{2,}", s)
    return len(words) >= 2


def normalize_text(text: str) -> str:
    """Unicode NFC + consistent danda + whitespace collapse per line."""
    text = unicodedata.normalize("NFC", text)
    text = text.replace("||", "॥").replace("|", "।")
    lines = [re.sub(r"[ \t]+", " ", ln).strip() for ln in text.splitlines()]
    # collapse 3+ blank lines to max 1 blank (keep stanza breaks)
    out: list[str] = []
    blanks = 0
    for ln in lines:
        if not ln:
            blanks += 1
            if blanks <= 1:
                out.append("")
        else:
            blanks = 0
            out.append(ln)
    return "\n".join(out).strip()


def strip_markup(text: str) -> str:
    """Remove templates, refs, tags, files, categories, nav lines."""
    prev = None
    while prev != text:  # nested {{...}}
        prev = text
        text = _TEMPLATE_RE.sub("", text)
    text = _REF_RE.sub("", text)
    text = _TAG_RE.sub("", text)
    kept: list[str] = []
    for ln in text.splitlines():
        s = ln.strip()
        if not s:
            kept.append("")  # stanza separator
            continue
        # stray template braces left by nested {{...}} (e.g. lone "}}")
        s = _STRAY_BRACE_RE.sub("", s).strip()
        if not s:
            kept.append("")  # separator, collapsed later
            continue
        if s.startswith(_NAV_CHARS) or s.endswith(_NAV_CHARS):
            continue
        if re.match(r"\[\[(File|Image|Category|શ્રેણી|श्रेणी):", s):
            continue
        if re.match(r"^={2,}.*={2,}$", s) and len(s) < 60:
            # keep section headers only if verse-like? drop short headers
            continue
        s = _WIKILINK_RE.sub(r"\1", s)
        if not _is_verse_line(s):
            continue
        kept.append(s)
    # collapse 3+ blank lines to one (keep stanza breaks, drop noise gaps)
    out: list[str] = []
    blanks = 0
    for ln in kept:
        if not ln:
            blanks += 1
            if blanks <= 1:
                out.append("")
        else:
            blanks = 0
            out.append(ln)
    return "\n".join(out).strip()


def looks_mixed_content(clean: str) -> bool:
    """True if verse cannot be cleanly separated (translation/commentary present)."""
    low = clean.lower()
    markers = ["translation:", "commentary:", "meaning in english", "टिप्पणी", "ભાષાંતર", "अनुवाद"]
    if any(m in low for m in markers):
        return True
    latin_lines = sum(1 for ln in clean.splitlines() if ln.strip() and re.fullmatch(r"[A-Za-z0-9\s\.,;:'\"!?()\-]+", ln.strip()))
    total = sum(1 for ln in clean.splitlines() if ln.strip())
    if total and latin_lines / total > 0.5:
        return True
    return False


def split_stanzas(clean: str) -> list[str]:
    """Split on blank lines; else on danda-numbered markers (॥n॥)."""
    blocks = [b.strip() for b in re.split(r"\n\s*\n", clean) if b.strip()]
    if len(blocks) > 1:
        return blocks
    parts = re.split(r"(॥\s*\d+\s*॥|॥)", blocks[0] if blocks else "")
    stanzas = []
    buf = ""
    for p in parts:
        if re.fullmatch(r"॥\s*\d*\s*॥?", (p or "").strip()):
            buf += p
            stanzas.append(buf.strip())
            buf = ""
        else:
            buf += p
    if buf.strip():
        stanzas.append(buf.strip())
    return [s for s in stanzas if s]


def detect_scheme(text: str) -> str:
    """Return 'gu' if Gujarati script dominates, 'deva' if Devanagari dominates, else ''."""
    gu = len(re.findall(r"[\u0A80-\u0AFF]", text))
    deva = len(re.findall(r"[\u0900-\u097F]", text))
    if gu == 0 and deva == 0:
        return ""
    return "gu" if gu >= deva else "deva"


def to_gujarati(text: str) -> str:
    """Devanagari -> Gujarati script (mechanical transliteration). Gujarati input unchanged."""
    try:
        from indic_transliteration import sanscript
        from indic_transliteration.sanscript import transliterate

        if detect_scheme(text) != "deva":
            return text
        return transliterate(text, sanscript.DEVANAGARI, sanscript.GUJARATI)
    except Exception:
        return text


def to_iast(text: str) -> str:
    """Gujarati/Devanagari -> IAST first guess (empty on failure)."""
    try:
        from indic_transliteration import sanscript
        from indic_transliteration.sanscript import transliterate

        scheme = sanscript.GUJARATI if re.search(r"[\u0A80-\u0AFF]", text) else sanscript.DEVANAGARI
        return transliterate(text, scheme, sanscript.IAST)
    except Exception:
        return ""


def gujlish_guess(title_gu: str) -> str:
    """First-guess Gujlish title (ITRANS approx). Hand dictionary wins later."""
    try:
        from indic_transliteration import sanscript
        from indic_transliteration.sanscript import transliterate

        scheme = sanscript.GUJARATI if re.search(r"[\u0A80-\u0AFF]", title_gu) else sanscript.DEVANAGARI
        return transliterate(title_gu, scheme, sanscript.ITRANS)
    except Exception:
        return title_gu


def slugify(text: str) -> str:
    """ASCII slug from Gujlish guess."""
    s = text.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s).strip("-")
    return s or "untitled"
