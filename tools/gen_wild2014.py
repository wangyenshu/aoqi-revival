#!/usr/bin/env python3
"""The wild 精灵 of 2014's scenes for the server, from the 2014 configuration (config/config.swf).

  python3 tools/gen_wild2014.py --cfg <decompiled 2014 config.swf>/binaryData \
      [--out server/src/game/sfs2014/data/wild2014.json]

The wild 精灵 of a scene (mmo.config.DocClass wpconfig, the live wildpetservice's WPConfigReader
reads it) each have a fight number (f), shown 精灵 (d, its number in the pet dictionary), level
(lv) and chance (p); the rare ones a time too. When the player meets one, the client asks the server
for the fight by the scene's number (sid, the configuration's id of the scene) and the fight number
(cmid). Writes {"<scene id>": {"scene": name, "fights": {"<f>": [d, lv]}}}.
"""
from __future__ import annotations

import argparse
import glob
import json
import os
import re
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def load(path: str) -> ET.Element:
    text = open(path, encoding="utf-8-sig").read()
    return ET.fromstring(text)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--cfg", required=True, help="binaryData of the decompiled 2014 config/config.swf")
    ap.add_argument("--out", default=os.path.join(ROOT, "server", "src", "game", "sfs2014", "data", "wild2014.json"))
    a = ap.parse_args()
    wp = load(glob.glob(os.path.join(a.cfg, "*DocClass__wpconfigXmlClass.bin"))[0])
    cfg_text = open(glob.glob(os.path.join(a.cfg, "*DocClass__configXmlClass.bin"))[0], encoding="utf-8-sig").read()
    ids: dict[str, int] = {}
    for m in re.finditer(r'<r\s[^>]*?\bnm="([^"]+)"[^>]*?\bid="(\d+)"', cfg_text):
        ids.setdefault(m.group(1), int(m.group(2)))
    out: dict[str, dict] = {}
    missing = []
    for group in ("wildinfos", "rareinfos"):
        for info in wp.iter(group):
            for sc in info.iter("info"):
                name = sc.get("scene", "")
                if name not in ids:
                    missing.append(name)
                    continue
                row = out.setdefault(str(ids[name]), {"scene": name, "fights": {}})
                for pet in sc.iter("pet"):
                    f, d = pet.get("f"), pet.get("d")
                    if f and d and f not in row["fights"]:
                        row["fights"][f] = [int(d), int(pet.get("lv") or 1)]
    os.makedirs(os.path.dirname(a.out), exist_ok=True)
    rows = sorted(out.items(), key=lambda kv: int(kv[0]))
    with open(a.out, "w", encoding="utf-8") as f:
        f.write("{\n" + ",\n".join(f"{json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}" for k, v in rows) + "\n}\n")
    print(f"{len(out)} scenes with wild 精灵, {sum(len(r['fights']) for r in out.values())} fights -> {a.out}"
          + (f"; scenes not in the configuration: {sorted(set(missing))}" if missing else ""))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
