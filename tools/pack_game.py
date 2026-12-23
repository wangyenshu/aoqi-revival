#!/usr/bin/env python3
"""Pack game/ into tar files, for keeping the game files somewhere steadier than 百田's CDN
(a GitHub release of the repository: the workflow unpacks them before it downloads anything).

  python3 tools/pack_game.py --out work/game-tars [--part-mb 1900]
  python3 tools/pack_game.py --out work/game-tars --changed-only

Each part is a plain tar (the files are SWF/JPEG/MP3, compressing them again gains little) of paths
game/<host>/<path>, filled up to --part-mb; game/FILES.jsonl is in the first part. The parts are
named aoqi-game-01.tar, aoqi-game-02.tar … and listed with their SHA-256 in aoqi-game-parts.txt.

--changed-only packs only the files that cannot be had from 百田's CDN as they are in game/: the
2014 boot chain from the Wayback Machine (origin capture) and the scenes whose 2014 art was put
back (origin restored), into aoqi-game-changed.tar.

Unpack at the repository's root: for t in aoqi-game-*.tar; do tar -xf "$t"; done
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
import tarfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def sha256(p: str) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def add(tar: tarfile.TarFile, game: str, rel: str) -> None:
    # Regular files only (game/ and dist/ share files as hard links; a tar member that is a hard
    # link would need its target in the same part).
    p = os.path.join(game, rel)
    info = tar.gettarinfo(p, arcname="game/" + rel)
    info.type = tarfile.REGTYPE
    info.uid = info.gid = 0
    info.uname = info.gname = ""
    info.mtime = 1420070400  # 2015-01-01: the same tar for the same files
    with open(p, "rb") as f:
        tar.addfile(info, f)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--game", default=os.path.join(ROOT, "game"))
    ap.add_argument("--out", required=True)
    ap.add_argument("--part-mb", type=int, default=400, help="largest part (a GitHub release asset may be 2 GB; 400 keeps each part under 400 MiB)")
    ap.add_argument("--changed-only", action="store_true")
    a = ap.parse_args()
    rows = [json.loads(l) for l in open(os.path.join(a.game, "FILES.jsonl"), encoding="utf-8") if l.strip()]
    os.makedirs(a.out, exist_ok=True)
    if a.changed_only:
        pick = [r for r in rows if r.get("origin") in ("capture", "restored")]
        name = os.path.join(a.out, "aoqi-game-changed.tar")
        with tarfile.open(name, "w", format=tarfile.GNU_FORMAT) as tar:
            add(tar, a.game, "FILES.jsonl")
            for r in sorted(pick, key=lambda r: r["path"]):
                add(tar, a.game, r["path"])
        print(f"{name}: {len(pick)} files, {os.path.getsize(name) / 1e6:.1f} MB")
        return 0
    limit = a.part_mb * 1_000_000
    parts: list[list[str]] = [["FILES.jsonl"]]
    size = os.path.getsize(os.path.join(a.game, "FILES.jsonl"))
    for r in sorted(rows, key=lambda r: r["path"]):
        p = os.path.join(a.game, r["path"])
        if not os.path.exists(p):
            print("missing", r["path"], file=sys.stderr)
            continue
        s = os.path.getsize(p) + 1024
        if size + s > limit and parts[-1]:
            parts.append([])
            size = 0
        parts[-1].append(r["path"])
        size += s
    listing = []
    for i, files in enumerate(parts, 1):
        name = os.path.join(a.out, f"aoqi-game-{i:02d}.tar")
        with tarfile.open(name, "w", format=tarfile.GNU_FORMAT) as tar:
            for rel in files:
                add(tar, a.game, rel)
        listing.append(f"{sha256(name)}  {os.path.basename(name)}  {len(files)} files")
        print(f"{name}: {len(files)} files, {os.path.getsize(name) / 1e6:.1f} MB")
    with open(os.path.join(a.out, "aoqi-game-parts.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(listing) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
