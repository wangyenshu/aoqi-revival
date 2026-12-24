#!/usr/bin/env python3
"""The farm's seeds for the server (server/src/game/sfs2014/data/seeds.json), from the client's seed
table (mmo.materialdata.PlantSeedData of library/materialdata.swf, the live copy: the 2014 one is
lost).

  python3 tools/gen_seeds2014.py --src <decompiled library/materialdata.swf>/scripts/mmo/materialdata/PlantSeedData.as

A seed (PlantSeed(id, plant, name, farm level, seasons, minutes to grow, experience, harvest,
harvest item, price, description)) becomes {plant, name, level, seasons, minutes, exp, qty, out}.
"""
from __future__ import annotations

import argparse
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    ap.add_argument("--out", default=os.path.join(ROOT, "server", "src", "game", "sfs2014", "data", "seeds.json"))
    a = ap.parse_args()
    text = open(a.src, encoding="utf-8").read()
    seeds = {}
    for m in re.finditer(r'"(\d+)":new PlantSeed\((\d+),(\d+),"([^"]*)",(\d+),(\d+),(\d+),(\d+),(\d+),(\d+),(\d+),', text):
        i, _, plant, name, lvl, seasons, mins, exp, qty, out, _price = m.groups()
        seeds[i] = {"plant": int(plant), "name": name, "level": int(lvl), "seasons": int(seasons), "minutes": int(mins),
                    "exp": int(exp), "qty": int(qty), "out": int(out)}
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(seeds, f, ensure_ascii=False, indent=0)
    print(len(seeds), "seeds ->", os.path.relpath(a.out, ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
