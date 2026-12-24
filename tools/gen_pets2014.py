#!/usr/bin/env python3
"""The 精灵 of 2014 for the server's battles, from the pet dictionary's data.

  python3 tools/gen_pets2014.py --contents <decompiled pet/petdictionarydata.swf>/scripts/mmo/pet/petdictionarydata/PetDictionaryDataContents.as \
      [--game game] [--out server/src/game/sfs2014/data/pets2014.json]

pet/petdictionarydata.swf (a <play> file of the 2014 configuration, its 2014 copy lost; the live
copy lists every 精灵 up to 2026) holds one PetDictionaryDataItem.create(…) a 精灵: its number
(raceId, which also names its battle figure battleaction/action<raceId>.swf: the client's
FighterInfo.faceId is the race's own, ActUtil.playPetAction), name, place in the 图鉴
(dictionaryId), attributes, job, normal and unique skills. A 精灵 counts as one of 2012–2014 when its
battle figure is a file uploaded before 2015 (origin "era" in game/FILES.jsonl): the 2014 game
could show it in battle; or when its figure is in game/ as a later copy (its 2014 one is lost, or
was uploaded again later) and either its 精灵 icon (peticon/peticon<id>.swf) is a file of before
2015 or the 2014 configuration has it as a wild 精灵 (server/.../wild2014.json,
tools/gen_wild2014.py). Every 精灵 of the dictionary had its figure's date asked of the CDN
(tools/live_archive.py head). Writes [{id, name, face, attr, job, rare, nskill, uskill, maxLvl, evo}] sorted by number (face: the
battle figure's number, the race's).
"""
from __future__ import annotations

import argparse
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def args_of(call: str) -> list:
    out, cur, q, esc = [], "", False, False
    for ch in call:
        if q:
            cur += ch
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                q = False
            continue
        if ch == '"':
            q = True
            cur += ch
        elif ch == ",":
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    out.append(cur.strip())
    vals = []
    for a in out:
        if a.startswith('"') and a.endswith('"'):
            vals.append(json.loads(a))
        else:
            try:
                vals.append(int(a))
            except ValueError:
                try:
                    vals.append(float(a))
                except ValueError:
                    vals.append(a)  # a constant (NO_SEND_PLACE …)
    return vals


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--contents", required=True)
    ap.add_argument("--game", default=os.path.join(ROOT, "game"))
    ap.add_argument("--out", default=os.path.join(ROOT, "server", "src", "game", "sfs2014", "data", "pets2014.json"))
    a = ap.parse_args()
    era, later, icon = set(), set(), set()
    for l in open(os.path.join(a.game, "FILES.jsonl"), encoding="utf-8"):
        r = json.loads(l)
        m = re.match(r"aoqi\.100bt\.com/play/battleaction/action(\d+)\.swf$", r["path"])
        if m:
            (era if r.get("origin") == "era" else later).add(int(m.group(1)))
        m = re.match(r"aoqi\.100bt\.com/play/peticon/peticon(\d+)\.swf$", r["path"])
        if m and r.get("origin") == "era":
            icon.add(int(m.group(1)))
    wild = set()
    wp = os.path.join(os.path.dirname(a.out), "wild2014.json")
    if os.path.exists(wp):
        wild = {d for row in json.load(open(wp, encoding="utf-8")).values() for d, _ in row["fights"].values()}
    text = open(a.contents, encoding="utf-8").read()
    pets = []
    for m in re.finditer(r'PetDictionaryDataItem\.create\((.*?)\),?\s*$', text, re.M):
        v = args_of(m.group(1))
        if len(v) < 31 or not isinstance(v[0], int):
            continue
        face = v[0]
        if face not in era and not ((v[0] in wild or v[0] in icon) and face in later):
            continue
        pets.append({"id": v[0], "name": v[1], "face": face, "attr": str(v[8]), "job": str(v[9]),
                     "rare": v[10] if isinstance(v[10], int) else 1, "nskill": v[14], "uskill": v[15],
                     "maxLvl": v[30] if isinstance(v[30], int) else 100})
        # The evolution line ("level-精灵#level-精灵…", 小爆's "0-1#20-2#50-3").
        if isinstance(v[13], str) and "#" in v[13]:
            pets[-1]["evo"] = v[13]
    pets.sort(key=lambda p: p["id"])
    os.makedirs(os.path.dirname(a.out), exist_ok=True)
    with open(a.out, "w", encoding="utf-8") as f:
        f.write("[\n" + ",\n".join(json.dumps(p, ensure_ascii=False) for p in pets) + "\n]\n")
    print(len(pets), "精灵 of 2012–2014 of", text.count("PetDictionaryDataItem.create("), "->", a.out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
