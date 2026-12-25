#!/usr/bin/env python3
"""Write the 精灵副本 (pet dungeons) the server fights: server/src/game/sfs2014/data/petfb2014.json.

The dungeons are the client's table (FBPetConfig.config of petfb/petfbservice, a later copy: the
2014 module is lost; its dungeons are those of 2012–2014: 童年幻境, 蓝龙神庙, 草原迷宫, 闪电遗迹,
镜花水月, 炽焰熔洞, each of four levels, and their team versions). For each: its zone and number,
the battle power it recommends, whether its last level is a boss's, the 精灵 of each fight (the
numbers of the pet dictionary) and the reward string ("type:id:count#…").

  python3 tools/gen_petfb2014.py --src <decompiled petfb/petfbservice.swf>/scripts/mmo/petfb/FBPetConfig.as
"""
import argparse
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "server", "src", "game", "sfs2014", "data", "petfb2014.json")

INFO = re.compile(r'"(\w+)":new FBPetInfo\("(\w+)","([^"]*)",(\d+),(\d+),(\d+),(\d+),(\d+),(\d+),\[(.*?)\],"([^"]*)","([^"]*)"(?:,(\d+))?\)')
DEFINE = re.compile(r'new FBPetDefine\((\d+),(\d+),\[([\d,]*)\],\[')


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    ap.add_argument("--out", default=OUT)
    a = ap.parse_args()
    text = open(a.src, encoding="utf-8").read()
    table = text[text.index("public static const config:Object"):text.index("public static const TREASURE_CONFIG")]
    out = {}
    for m in INFO.finditer(table):
        key, name, nick, commend, zone, fb, boss, master, disp, defs, bonus, drop, players = m.groups()
        fights = [{"t": int(d[0]), "show": int(d[1]), "pets": [int(x) for x in d[2].split(",") if x]} for d in DEFINE.findall(defs)]
        out[key] = {
            "name": nick, "commend": int(commend), "zone": int(zone), "fb": int(fb), "boss": int(boss) == 1,
            "show": int(disp), "fights": fights, "bonus": bonus, "team": int(players or 0) > 1,
        }
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(f"{len(out)} dungeons into {os.path.relpath(a.out)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
