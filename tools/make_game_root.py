#!/usr/bin/env python3
"""Assemble game/ from the archive of the live CDN and the Wayback captures.

  python3 tools/make_game_root.py --archive <archive dir> --wayback <wayback dir> [--game game]

Sources, in this order of preference for one path:

  capture  the 2014 boot chain from the Wayback Machine (tools/data/wayback-2014.jsonl:
           play page scripts, start.swf?140324, loader.swf?20140930, versiondata.swf?20140930,
           config.xml?20140930, config/config.swf?140929), at the URL the 2014 client asks for
  era      a file of the live CDN (http://aoqi.100bt.com/play/…) whose upload date
           (Last-Modified) is before 2016: 2012–2014, and since update 15 the content of 2015
           (tools/live_archive.py fetch writes <archive>/index.jsonl)
  later    a later copy used where no 2012–2014 one survives (tools/data/later.jsonl: the
           path, why it is needed); fetched here from the live CDN

Writes game/<host>/<path> (a version query in the name as "%3F<version>"), game/FILES.jsonl
(path, size, SHA-1, origin, upload date, source) and tools/data/game-sources.jsonl (the same
with the URLs tools/fetch_game.py downloads from).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
CDN = "http://aoqi.100bt.com/play/"
UA = {"User-Agent": "Mozilla/5.0 aoqi-revival archive"}


def read_jsonl(p: str) -> list[dict]:
    if not os.path.exists(p):
        return []
    with open(p, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def sha1(b: bytes) -> str:
    return hashlib.sha1(b).hexdigest()


def get(url: str, tries: int = 6) -> tuple[bytes, str | None]:
    for i in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r:
                return r.read(), r.headers.get("Last-Modified")
        except Exception as e:  # noqa: BLE001
            if i == tries - 1:
                raise
            time.sleep(1 + i)
    raise RuntimeError(url)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--archive", required=True)
    ap.add_argument("--wayback", required=True, help="folder of captures: <ts>/<host>/<path>")
    ap.add_argument("--game", default=os.path.join(ROOT, "game"))
    a = ap.parse_args()
    game = os.path.abspath(a.game)
    rows: dict[str, dict] = {}

    for c in read_jsonl(os.path.join(HERE, "data", "wayback-2014.jsonl")):
        src = os.path.join(a.wayback, c["ts"], c["file"])
        data = open(src, "rb").read()
        rows[c["path"]] = {"path": c["path"], "size": len(data), "sha1": sha1(data), "origin": "capture",
                           "src": c["url"], "ts": c["ts"], "urls": [f"https://web.archive.org/web/{c['ts']}id_/{c['url']}"], "_data": src}

    for r in read_jsonl(os.path.join(a.archive, "index.jsonl")):
        if not r.get("ok"):
            continue
        path = "aoqi.100bt.com/play/" + r["path"]
        if path in rows:
            continue
        rows[path] = {"path": path, "size": r["size"], "sha1": r["sha1"], "origin": "era", "lm": r["lm"], "src": r["url"],
                      "urls": [r["url"]], "_data": os.path.join(a.archive, "aoqi.100bt.com", "play", r["path"])}

    import concurrent.futures
    import email.utils
    later = [l for l in read_jsonl(os.path.join(HERE, "data", "later.jsonl"))
             if not ("aoqi.100bt.com/play/" + l["path"] in rows and rows["aoqi.100bt.com/play/" + l["path"]]["origin"] != "later")]
    old = {r["path"]: r for r in read_jsonl(os.path.join(game, "FILES.jsonl")) if r.get("origin") == "later"}

    def fetch(l: dict):
        path = "aoqi.100bt.com/play/" + l["path"]
        dest = os.path.join(game, path)
        o = old.get(path)
        # Already in game/ as listed (a run before): kept.
        if o and os.path.exists(dest) and os.path.getsize(dest) == o["size"]:
            return l, open(dest, "rb").read(), o.get("lm")
        data, lmh = get(CDN + l["path"])
        return l, data, (email.utils.parsedate_to_datetime(lmh).strftime("%Y-%m-%dT%H:%M:%SZ") if lmh else None)

    with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
        fetched = list(pool.map(fetch, later))
    for l, data, lm in fetched:
        path = "aoqi.100bt.com/play/" + l["path"]
        dest = os.path.join(game, path)
        tmp = dest + ".part"
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        open(tmp, "wb").write(data)
        rows[path] = {"path": path, "size": len(data), "sha1": sha1(data), "origin": "later", "lm": lm, "src": CDN + l["path"],
                      "added": l["why"], "urls": [CDN + l["path"]], "_data": tmp}

    n = 0
    for path, r in sorted(rows.items()):
        dest = os.path.join(game, path)
        src = r.pop("_data")
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        if os.path.abspath(src) != os.path.abspath(dest):
            if src.endswith(".part"):
                os.replace(src, dest)
            elif not (os.path.exists(dest) and os.path.getsize(dest) == r["size"]):
                shutil.copyfile(src, dest)
        n += 1
    keys = ("path", "size", "sha1", "origin", "lm", "ts", "src", "added")
    with open(os.path.join(game, "FILES.jsonl"), "w", encoding="utf-8") as f:
        for _, r in sorted(rows.items()):
            f.write(json.dumps({k: r[k] for k in keys if k in r}, ensure_ascii=False) + "\n")
    with open(os.path.join(HERE, "data", "game-sources.jsonl"), "w", encoding="utf-8") as f:
        for _, r in sorted(rows.items()):
            f.write(json.dumps({k: r[k] for k in keys + ("urls",) if k in r}, ensure_ascii=False) + "\n")
    # Files of an earlier run that no list names any more (a later copy taken out of
    # tools/data/later.jsonl): removed, so that game/ holds what FILES.jsonl says.
    gone = 0
    for d, _, fs in os.walk(game):
        for f in fs:
            rel = os.path.relpath(os.path.join(d, f), game).replace(os.sep, "/")
            if rel != "FILES.jsonl" and "/" in rel and rel not in rows:
                os.remove(os.path.join(d, f))
                gone += 1
    if gone:
        print(f"{gone} files no list names any more, removed")
    by = {}
    for r in rows.values():
        by.setdefault(r["origin"], [0, 0])
        by[r["origin"]][0] += 1
        by[r["origin"]][1] += r["size"]
    for o, (c, s) in sorted(by.items()):
        print(f"{o:8s} {c:6d} files {s / 1e6:8.1f} MB")
    print(f"{n} files in {game}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
