"""CLI entry. Every command is idempotent and supports --dry-run."""

from __future__ import annotations

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from dotenv import load_dotenv

load_dotenv()

from src.common.logging import get_logger
from src.common.storage import backend_name, get_store

log = get_logger("cli")


def cmd_health(dry_run: bool = False) -> int:
    """Report active backend without requiring a DB connection."""
    backend = backend_name()
    if dry_run:
        print(f"[dry-run] would ping backend={backend}")
        return 0
    try:
        ok = get_store().ping()
        print(f"backend={backend} ok={ok}")
        return 0 if ok else 1
    except Exception as e:  # fail loudly, never silently skip
        print(f"backend={backend} ok=False error={e}")
        return 1


def cmd_ensure_validators(dry_run: bool = False) -> int:
    """Apply Mongo validators only in mongo mode; no-op in csv mode."""
    if backend_name() != "mongo":
        print(f"[csv mode] validators live in schemas/*.json (mongo unwired, nothing to apply)")
        return 0
    from src.common.db import ensure_validators, get_mongo_client

    if dry_run:
        print("[dry-run] would apply validators: works")
        return 0
    db_name = os.environ.get("MONGODB_DB", "bhaktivani")
    db = get_mongo_client()[db_name]
    applied = ensure_validators(db)
    print(f"applied={applied}")
    return 0


def cmd_seed_taxonomy(dry_run: bool = False) -> int:
    """Load data/taxonomy/*.json into active store (idempotent)."""
    from src.pipeline.seed_taxonomy import seed_taxonomy

    counts = seed_taxonomy(get_store(), dry_run=dry_run)
    prefix = "[dry-run] would seed" if dry_run else "seeded"
    print(f"{prefix} backend={backend_name()} counts={counts}")
    return 0


def cmd_check_sources(dry_run: bool = False) -> int:
    """Fetch robots.txt per tier-1 source; record robotsChecked (flag, don't bypass)."""
    from src.sources.registry import check_sources

    try:
        records = check_sources(get_store(), dry_run=dry_run)
    except (PermissionError, RuntimeError, ValueError) as e:
        print(f"STOP: {e}")
        return 1
    prefix = "[dry-run] would check" if dry_run else "checked"
    print(f"{prefix} backend={backend_name()} n={len(records)}")
    flagged = [r for r in records if r.get("needsHumanReview")]
    for r in records[:3]:
        print(f"  {r['name']} tier={r['tier']} licence={r['licence']} robotsChecked={r['robotsChecked']} robotsAllowed={r.get('robotsAllowed')}")
    if flagged and not dry_run:
        print(f"STOP-FLAG for human: {[r['name'] for r in flagged]} robots Disallow /w/api.php; human sign-off required before Step 5 fetch (prefer dumps, UA+maxlag+1req/s)")
    return 0


def cmd_fetch_authors(dry_run: bool = False) -> int:
    """Search Wikidata for seed authors, store deathYear/P570 (ambiguous->needsReview)."""
    from src.pipeline.fetch_authors import fetch_authors

    try:
        records = fetch_authors(get_store(), dry_run=dry_run)
    except (RuntimeError, ValueError) as e:
        print(f"STOP: {e}")
        return 1
    prefix = "[dry-run] would fetch" if dry_run else "fetched"
    print(f"{prefix} backend={backend_name()} n={len(records)}")
    for r in records[:3]:
        print(f"  {r['name']} qid={r.get('wikidataId')} death={r.get('deathYear')} needsReview={r.get('needsReview')}")
    flagged = [r for r in records if r.get("needsReview") and not dry_run]
    if flagged:
        print(f"FLAG for human: {[r['name'] for r in flagged]} need review (ambiguous or missing P570); works stay pending")
    return 0


def cmd_parse(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Normalize + strip + split raw_sources into candidate_works (meaning=null)."""
    import argparse as _ap

    from src.pipeline.parse_works import parse_all, parse_titles

    p = _ap.ArgumentParser(prog="parse")
    p.add_argument("--title", action="append", default=None,
                   help="parse only this raw title (repeatable); default parses all")
    ns = p.parse_args(args or [])
    if ns.title:
        records = parse_titles(get_store(), ns.title, dry_run=dry_run)
    else:
        records = parse_all(get_store(), dry_run=dry_run)
    prefix = "[dry-run] would parse" if dry_run else "parsed"
    ok = sum(1 for r in records if r.get("status") == "parsed")
    rej = len(records) - ok
    print(f"{prefix} backend={backend_name()} n={len(records)} ok={ok} rejected={rej}")
    for r in records[:5]:
        st = len(r.get("stanzas", []))
        print(f"  {r.get('title_gu')} status={r.get('status')} stanzas={st}")
    return 0


def cmd_classify(dry_run: bool = False) -> int:
    """Keyword-tag parsed candidates (deity/form/occasion + confidence)."""
    from src.pipeline.classify_works import classify_all

    records = classify_all(get_store(), dry_run=dry_run)
    tagged = [r for r in records if r.get("reviewState") == "tagged"]
    prefix = "[dry-run] would tag" if dry_run else "tagged"
    print(f"{prefix} backend={backend_name()} n={len(tagged)}")
    for r in tagged:
        title = r.get("title_gu", "")
        print(f"  {title} deity={r.get('deityId')} form={r.get('formId')} conf={r.get('confidence')}")
    flagged = [r for r in tagged if r.get("needsReview") and not dry_run]
    if flagged:
        print(f"FLAG for human: {[r.get('title_gu','') for r in flagged]} low-confidence/ambiguous")
    return 0


def cmd_gate(dry_run: bool = False) -> int:
    """Compute §2 five checks on tagged candidates (never sets humanApproved)."""
    from src.pipeline.gate import gate_all

    records = gate_all(get_store(), dry_run=dry_run)
    gated = [r for r in records if r.get("reviewState") in ("tagged", "gate_passed")]
    prefix = "[dry-run] would gate" if dry_run else "gated"
    passed = sum(1 for r in gated if r.get("gatePassed"))
    print(f"{prefix} backend={backend_name()} n={len(gated)} passed={passed}")
    for r in gated[:5]:
        print(f"  {r.get('title_gu')} gatePassed={r.get('gatePassed')} reasons={r.get('gateReasons')}")
    return 0


def cmd_approve(dry_run: bool = False, args: list[str] | None = None) -> int:
    """HUMAN-ONLY: approve a gate-passed slug. The agent must never run this itself."""
    import argparse as _ap

    from src.pipeline.gate import approve_slug

    p = _ap.ArgumentParser(prog="approve")
    p.add_argument("slug")
    p.add_argument("--by", default="human")
    ns = p.parse_args(args or [])
    if dry_run:
        print(f"[dry-run] would approve slug={ns.slug}")
        return 0
    try:
        rec = approve_slug(get_store(), ns.slug, by=ns.by)
    except ValueError as e:
        print(f"STOP: {e}")
        return 1
    print(f"approved slug={rec.get('slug')} by={rec.get('approvedBy')}")
    return 0


def cmd_publish(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Copy approved + fully-gated candidates to works (refuses the rest)."""
    import argparse as _ap

    from src.pipeline.publish import publish_all

    p = _ap.ArgumentParser(prog="publish")
    p.add_argument("--form", action="append", default=None,
                   help="only publish this formId (repeatable)")
    p.add_argument("--require-deity", action="store_true",
                   help="skip rows with unknown deityId")
    ns = p.parse_args(args or [])
    try:
        result = publish_all(get_store(), dry_run=dry_run, forms=ns.form,
                             require_deity=ns.require_deity)
    except ValueError as e:
        print(f"STOP: {e}")
        return 1
    prefix = "[dry-run] would publish" if dry_run else "published"
    print(f"{prefix} backend={backend_name()} n={len(result['published'])} version={result['version']}")
    for s in result["published"][:5]:
        print(f"  {s}")
    for r in result["refused"][:5]:
        print(f"  REFUSED {r['slug']}: {r['reason']}")
    for s in result.get("skipped", [])[:5]:
        print(f"  SKIPPED {s['slug']}: {s['reason']}")
    return 0


def cmd_build_packs(dry_run: bool = False) -> int:
    """Generate per-deity offline packs (publishable works only)."""
    from src.pipeline.packs import build_packs

    result = build_packs(get_store(), dry_run=dry_run)
    prefix = "[dry-run] would build" if dry_run else "built"
    print(f"{prefix} backend={backend_name()} packs={result['packs']} works={result['works']}")
    for s in result["skipped"][:5]:
        print(f"  SKIPPED {s['slug']}: {s['reason']}")
    return 0


def cmd_block(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Takedown: block a slug, bump version, rebuild packs."""
    import argparse as _ap

    from src.pipeline.packs import block_slug

    p = _ap.ArgumentParser(prog="block")
    p.add_argument("slug", nargs="?", default=None)
    p.add_argument("--reason", default="")
    ns = p.parse_args(args or [])
    if not ns.slug:
        print("STOP: provide a slug")
        return 2
    try:
        result = block_slug(get_store(), ns.slug, ns.reason, dry_run=dry_run)
    except ValueError as e:
        print(f"STOP: {e}")
        return 1
    if dry_run:
        print(f"[dry-run] would block slug={ns.slug} reason={ns.reason}")
    else:
        print(f"blocked slug={result['slug']} packs={result['packs']}")
    return 0


def cmd_review_export(dry_run: bool = False) -> int:
    """Write pending candidates to data/review CSV+Markdown for humans."""
    from src.pipeline.review import review_export

    rows = review_export(get_store(), dry_run=dry_run)
    prefix = "[dry-run] would export" if dry_run else "exported"
    print(f"{prefix} backend={backend_name()} n={len(rows)}")
    for r in rows[:5]:
        print(f"  {r['slug']} state={r['reviewState']}")
    return 0


def cmd_reprocess_csv(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Reprocess an exported CSV into raw_sources with deity/form cross-connections."""
    import argparse as _ap

    from src.pipeline.reprocess_csv import reprocess_csv

    p = _ap.ArgumentParser(prog="reprocess-csv")
    p.add_argument("file", help="path to exported CSV")
    ns = p.parse_args(args or [])
    try:
        result = reprocess_csv(get_store(), ns.file, dry_run=dry_run)
    except (FileNotFoundError, ValueError) as e:
        print(f"STOP: {e}")
        return 1
    prefix = "[dry-run] would append" if dry_run else "appended"
    print(f"{prefix} batch={result['sourceBatch']} "
          f"appended={result['appended']} dup={result['skipped_duplicate']} "
          f"no_match={result['skipped_no_match']} errors={len(result['errors'])}")
    for err in result["errors"][:5]:
        print(f"  ERROR {err}")
    return 0


def cmd_export_to_mongo(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Export CSV files in data/csv/ to MongoDB collections (upsert by key)."""
    import argparse as _ap

    from src.pipeline.export_to_mongo import export_all, export_collection, UPSERT_KEYS

    p = _ap.ArgumentParser(prog="export-to-mongo")
    p.add_argument("collection", nargs="?", default=None,
                   help="export only this collection (default: all)")
    ns = p.parse_args(args or [])

    try:
        if ns.collection:
            from src.common.db import get_mongo_client
            client = get_mongo_client()
            db_name = os.environ.get("MONGODB_DB", "bhaktivani")
            db = client[db_name]
            r = export_collection(None, db, ns.collection, dry_run=dry_run)
            client.close()
            prefix = "[dry-run] would upsert" if dry_run else "upserted"
            print(f"{ns.collection}: read={r['read']} {prefix}={r['upserted']} skipped={r['skipped']}")
            return 0
        results = export_all(dry_run=dry_run)
    except (RuntimeError, ValueError, FileNotFoundError) as e:
        print(f"STOP: {e}")
        return 1
    prefix = "[dry-run] would upsert" if dry_run else "upserted"
    total_read = total_up = total_skip = 0
    for coll, r in results.items():
        total_read += r["read"]
        total_up += r["upserted"]
        total_skip += r["skipped"]
        if r["read"] > 0:
            print(f"  {coll}: read={r['read']} {prefix}={r['upserted']} skipped={r['skipped']}")
    print(f"{prefix} backend=mongo collections={len([r for r in results.values() if r['read'] > 0])} "
          f"read={total_read} upserted={total_up} skipped={total_skip}")
    return 0


def cmd_review_import(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Apply human decisions from a reviewed CSV (agent records only)."""
    import argparse as _ap

    from src.pipeline.review import review_import

    p = _ap.ArgumentParser(prog="review-import")
    p.add_argument("file", nargs="?", default="data/review/review_queue.csv")
    ns = p.parse_args(args or [])
    try:
        result = review_import(get_store(), ns.file, dry_run=dry_run)
    except (ValueError, FileNotFoundError) as e:
        print(f"STOP: {e}")
        return 1
    prefix = "[dry-run] would apply" if dry_run else "applied"
    print(f"{prefix} {len(result['applied'])} refused={len(result['refused'])}")
    for a in result["applied"][:5]:
        print(f"  {a}")
    for r in result["refused"][:5]:
        print(f"  REFUSED {r}")
    return 0


def cmd_fetch(dry_run: bool = False, args: list[str] | None = None) -> int:
    """Fetch raw Wikisource pages: fetch wikisource --title T [--lang hi] or --category C."""
    import argparse as _ap

    from src.pipeline.fetch_raw import fetch_titles, load_catalog
    from src.sources import wikisource as _ws

    p = _ap.ArgumentParser(prog="fetch")
    p.add_argument("source", choices=["wikisource", "ebook"])
    p.add_argument("--title", default=None)
    p.add_argument("--category", default=None)
    p.add_argument("--lang", default="hi", choices=["gu", "sa", "hi"])
    p.add_argument("--limit", type=int, default=3)
    p.add_argument("--item", default=None, help="ebook item name from sources.yaml")
    p.add_argument("--catalog", action="store_true", help="fetch seed catalog rows")
    ns = p.parse_args(args or [])
    if ns.source == "ebook":
        from src.pipeline.fetch_ebook import fetch_ebook

        if not ns.item:
            print("STOP: provide --item <name from sources.yaml>")
            return 2
        if dry_run:
            print(f"[dry-run] would fetch ebook item={ns.item} limit={ns.limit}")
            return 0
        try:
            res = fetch_ebook(get_store(), ns.item, limit=ns.limit)
        except (PermissionError, ValueError, RuntimeError) as e:
            print(f"STOP: {e}")
            return 1
        print(f"fetched ebook item={res['item']} year={res.get('year') or 'unknown'} "
              f"fetched={res['fetched']} skipped={res['skipped']}")
        for t in res["songs"][:5]:
            print(f"  {t}")
        if not res.get("year"):
            print("FLAG for human: no print year found — songs stay pending until year is known")
        return 0
    wiki = f"{ns.lang}-wikisource"
    pairs: list[tuple[str, str]] = []
    if ns.catalog:
        for row in load_catalog():
            pairs.append((row["wiki"], row["title"]))
    elif ns.title:
        pairs = [(wiki, ns.title)]
    elif ns.category:
        if dry_run:
            print(f"[dry-run] would list category={ns.category} lang={ns.lang} limit={ns.limit}")
            return 0
        from src.common.http import get_session

        members = _ws.category_members(get_session(), _ws.WIKIS[wiki], ns.category, limit=ns.limit)
        pairs = [(wiki, t) for t in members]
    else:
        print("STOP: provide --title, --category, or --catalog")
        return 2
    if dry_run:
        keys = [w for w, _ in pairs]
        print(f"[dry-run] would fetch n={len(pairs)} wikis={keys}")
        return 0
    records = fetch_titles(get_store(), pairs)
    for r in records[:5]:
        print(f"  {r.get('title')} status={r.get('status')}")
    return 0


def main(argv: list[str] | None = None) -> int:
    """Parse args and dispatch."""
    if argv is None:
        import sys as _sys

        argv = _sys.argv[1:]
    # `fetch` takes its own sub-args; parse manually to keep --dry-run global.
    dry = "--dry-run" in argv
    rest = [a for a in argv if a != "--dry-run"]
    if rest[:1] == ["fetch"]:
        return cmd_fetch(dry_run=dry, args=rest[1:])
    if rest[:1] == ["parse"]:
        return cmd_parse(dry_run=dry, args=rest[1:])
    if rest[:1] == ["publish"]:
        return cmd_publish(dry_run=dry, args=rest[1:])
    if rest[:1] == ["reprocess-csv"]:
        return cmd_reprocess_csv(dry_run=dry, args=rest[1:])
    if rest[:1] == ["export-to-mongo"]:
        return cmd_export_to_mongo(dry_run=dry, args=rest[1:])
    parser = argparse.ArgumentParser(prog="bhaktivani")
    parser.add_argument("--dry-run", action="store_true", help="print actions without writing")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("health", help="ping active storage backend")
    sub.add_parser("ensure-validators", help="apply Mongo $jsonSchema (mongo mode only)")
    sub.add_parser("seed-taxonomy", help="load taxonomy JSONs idempotently")
    sub.add_parser("check-sources", help="robots check tier-1 sources (STOP if disallowed)")
    sub.add_parser("fetch-authors", help="wikidata author search + P570 (mockable)")
    sub.add_parser("parse", help="raw_sources -> candidate_works (meaning=null)")
    sub.add_parser("classify", help="keyword-tag candidates + confidence")
    sub.add_parser("gate", help="five copyright checks (never approves)")
    ap =     sub.add_parser("approve", help="HUMAN-ONLY: approve gate-passed slug")
    sub.add_parser("publish", help="approved-only publish + rightsRegister (refuses rest)")
    sub.add_parser("build-packs", help="per-deity offline packs (publishable only)")
    blk = sub.add_parser("block", help="takedown: block slug + rebuild packs")
    blk.add_argument("slug", nargs="?", default=None)
    blk.add_argument("--reason", default="")
    sub.add_parser("review-export", help="pending candidates to CSV+Markdown")
    ri = sub.add_parser("review-import", help="apply human-reviewed CSV")
    ri.add_argument("file", nargs="?", default="data/review/review_queue.csv")
    rc = sub.add_parser("reprocess-csv", help="reprocess exported CSV into raw_sources with deity/form cross-connections")
    rc.add_argument("file", help="path to exported CSV")
    sub.add_parser("export-to-mongo", help="export all data/csv/*.csv into MongoDB (upsert)")
    ap.add_argument("slug", nargs="?", default=None)
    args = parser.parse_args(argv)
    if args.cmd == "health":
        return cmd_health(dry_run=args.dry_run)
    if args.cmd == "ensure-validators":
        return cmd_ensure_validators(dry_run=args.dry_run)
    if args.cmd == "seed-taxonomy":
        return cmd_seed_taxonomy(dry_run=args.dry_run)
    if args.cmd == "check-sources":
        return cmd_check_sources(dry_run=args.dry_run)
    if args.cmd == "fetch-authors":
        return cmd_fetch_authors(dry_run=args.dry_run)
    if args.cmd == "parse":
        return cmd_parse(dry_run=args.dry_run, args=[])
    if args.cmd == "classify":
        return cmd_classify(dry_run=args.dry_run)
    if args.cmd == "gate":
        return cmd_gate(dry_run=args.dry_run)
    if args.cmd == "approve":
        rest2 = [a for a in (argv or []) if a not in ("approve", "--dry-run")]
        return cmd_approve(dry_run=args.dry_run, args=rest2)
    if args.cmd == "publish":
        return cmd_publish(dry_run=args.dry_run, args=[])
    if args.cmd == "build-packs":
        return cmd_build_packs(dry_run=args.dry_run)
    if args.cmd == "block":
        rest3 = [a for a in (argv or []) if a != "--dry-run"][1:]
        return cmd_block(dry_run=args.dry_run, args=rest3)
    if args.cmd == "review-export":
        return cmd_review_export(dry_run=args.dry_run)
    if args.cmd == "review-import":
        rest4 = [a for a in (argv or []) if a != "--dry-run"][1:]
        return cmd_review_import(dry_run=args.dry_run, args=rest4)
    if args.cmd == "reprocess-csv":
        rest5 = [a for a in (argv or []) if a != "--dry-run"][1:]
        return cmd_reprocess_csv(dry_run=args.dry_run, args=rest5)
    if args.cmd == "export-to-mongo":
        rest6 = [a for a in (argv or []) if a != "--dry-run"][1:]
        return cmd_export_to_mongo(dry_run=args.dry_run, args=rest6)
    parser.print_help()
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
