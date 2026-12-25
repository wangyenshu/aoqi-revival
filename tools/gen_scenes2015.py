#!/usr/bin/env python3
"""The scenes the game opened from October 2014 to the end of 2015, from the live configuration.

  python3 tools/gen_scenes2015.py --live <binaryData of the live config/config.swf>/…__configXmlClass.bin \\
      [--cfg14 <binaryData of the 2014 config/config.swf>/…__configXmlClass.bin]

The 2014 configuration (config/config.swf?140929) lists the scenes up to September 2014 (the
highest number, id, 383: 角逐之殿 of National Day 2014). The live configuration's <roomMap> (2026) numbers its scenes in the order
they were made: the rows after the 2014 ones are those of the autumn of 2014 (万圣乐园, 冰雪乐园 of
Christmas 2014, 元旦市集 …) and of 2015 (五王新春园, 中秋乐园 2015, 梵天空间 …), up to 圣诞乐园 of
2015 (christmaspark2015, id 473: its NPC's picture, npcview/npc636, is of 24 December 2015). The
next ones are of 2016: 魂之秘境 (474, its NPC's picture of 7 January 2016), 元旦乐园 2016 and 超神龙域
(yeardragon2016, the scene of 2016's 年费 精灵). Rows the live game has since switched off
(offline="true") were open then and are kept; the rows without a number are left out.

Writes rebuild/src/shared/mmo/revival/Scenes2015.as (the rows, which the boot adds to the
configuration: mmo.revival.ConfigCompat.addScenes2015) and tools/data/scenes2015.json (the page's
scene list, scripts/build-static.mjs). Their scene files are later copies (tools/data/later.jsonl).
"""
from __future__ import annotations

import argparse
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
LAST_ID = 473


def rows_of(text: str) -> list[tuple[dict, str]]:
    section = text[text.index("<roomMap"):text.index("</roomMap>")]
    section = re.sub(r"<!--[\s\S]*?-->", "", section)
    out = []
    for m in re.finditer(r"<r\s[^>]*>", section):
        at = dict(re.findall(r'(\w+)\s*=\s*"([^"]*)"', m.group(0)))
        out.append((at, re.sub(r"\s+", " ", m.group(0)).replace(" />", "/>").replace("/>", " />")))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--live", required=True)
    ap.add_argument("--cfg14", default=os.path.join(ROOT, "..", "dec14", "cfg", "binaryData", "6_mmo.config.DocClass__configXmlClass.bin"))
    a = ap.parse_args()
    live = open(a.live, encoding="utf-8-sig").read()
    old = open(a.cfg14, encoding="utf-8-sig").read()
    known = set(re.findall(r'<r\s[^>]*?nm="([^"]*)"', old))
    top14 = max(int(x) for x in re.findall(r'<r\s[^>]*?\bid="(\d+)"', old))
    rows = [(at, raw) for at, raw in rows_of(live)
            if at.get("nm") and at["nm"] not in known and at.get("id", "").isdigit() and top14 < int(at["id"]) <= LAST_ID]
    rows.sort(key=lambda r: int(r[0]["id"]))
    xml = "".join(raw for _, raw in rows)
    lit = json.dumps(xml, ensure_ascii=False)
    out = os.path.join(ROOT, "rebuild", "src", "shared", "mmo", "revival", "Scenes2015.as")
    with open(out, "w", encoding="utf-8") as f:
        f.write("// REBUILT (tools/gen_scenes2015.py): the scenes of October 2014 to December 2015, the rows of the live\n"
                "// configuration's <roomMap> numbered after the 2014 configuration's, up to 圣诞乐园 2015 (id 473).\n"
                "package mmo.revival\n{\n   public class Scenes2015\n   {\n"
                f"      public static const ROWS:String = {lit};\n\n"
                "      public function Scenes2015()\n      {\n         super();\n      }\n   }\n}\n")
    table = [{"nm": at["nm"], "id": int(at["id"]), "desc": at.get("desc", ""), "swf": at.get("swf", "")} for at, _ in rows]
    with open(os.path.join(HERE, "data", "scenes2015.json"), "w", encoding="utf-8") as f:
        json.dump(table, f, ensure_ascii=False, indent=0)
        f.write("\n")
    print(len(rows), "scenes after id", top14, "up to", LAST_ID, "->", os.path.relpath(out, ROOT), "and tools/data/scenes2015.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
