#!/usr/bin/env python3
"""The 精灵 the rebuilt 精灵图鉴 lists: those of 2012–2015 (the server's table).

  python3 tools/gen_petbook2015.py

Reads server/src/game/sfs2014/data/pets2014.json (tools/gen_pets2014.py) and writes
rebuild/src/petcollection2014/mmo/petcollection2014/Races.as: their race ids, and those of 2015
apart (the 图鉴 can show the year). The client's pet dictionary (a later copy) has the 精灵 of
every later year too; the panel shows only these.
"""
from __future__ import annotations

import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def main() -> int:
    pets = json.load(open(os.path.join(ROOT, "server", "src", "game", "sfs2014", "data", "pets2014.json"), encoding="utf-8"))
    ids = sorted({int(p["id"]) for p in pets})
    of2015 = sorted({int(p["id"]) for p in pets if int(p.get("year", 0) or 0) == 2015})

    def rows(xs: list[int]) -> str:
        out = []
        for i in range(0, len(xs), 20):
            out.append("         " + ",".join(str(x) for x in xs[i:i + 20]))
        return ",\n".join(out)

    out = os.path.join(ROOT, "rebuild", "src", "petcollection2014", "mmo", "petcollection2014", "Races.as")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as f:
        f.write("// REBUILT (tools/gen_petbook2015.py): the 精灵 of 2012–2015 the 精灵图鉴 lists (the server's table,\n"
                "// server/src/game/sfs2014/data/pets2014.json).\n"
                "package mmo.petcollection2014\n{\n   public class Races\n   {\n")
        f.write(f"      /** The {len(ids)} race ids. */\n      public static const ALL:Array = [\n{rows(ids)}];\n\n")
        f.write(f"      /** The {len(of2015)} of them of 2015. */\n      public static const OF_2015:Array = [\n{rows(of2015)}];\n\n")
        f.write("      public function Races()\n      {\n         super();\n      }\n   }\n}\n")
    print(len(ids), "races,", len(of2015), "of 2015 ->", os.path.relpath(out, ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
