#!/usr/bin/env python3
"""The world map's tips and areas for 2012–2015 (rebuild/src/shared/mmo/revival/MapTips2015.as).

  python3 tools/gen_maptips2015.py --live /tmp/livecfg/bin/9_mmo.config.DocClass_tipsresourceCls.bin

The world map (map/map_service, a later copy) reads its tips from the configuration library:
mmo.config.DocClass.tipsresource, an XML of each area's tip (the area's name and six of its places,
each with its icon, map/sceneicons/icon_<scene>.swf), each area's places, the hot 精灵 icons and
the weekly new and hot scenes. The 2014 configuration (config/config.swf?140929) has no
tipsresource: every tip of the map was an empty panel and no area knew its places. The live
configuration's tipsresource (config/config.swf, export the binary data with FFDec: its
9_mmo.config.DocClass_tipsresourceCls.bin) is of later years; this keeps of it what 2012–2015 had:

  * a place is kept when the game knows it: a row of the 2014 configuration's <roomMap> (the ones
    it switched off too, which the rebuilt boot adds back) or of tools/data/scenes2015.json;
  * an area is kept when it keeps a place (the areas of later years go: the map hides them,
    with their names, AreaModuleSp, a REVIVAL patch);
  * an area's tip shows up to six of its places: the live tip's that are kept, then other kept
    places of the area, those with an icon in game/ first; each named as the 2014 configuration
    names it;
  * no hot 精灵 icons and no weekly scenes (they are of later years).

The game's own files stay in game/ and on the CDN; this writes the filtered XML as an AS3 string.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import struct
import xml.etree.ElementTree as ET
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
GAME = os.path.join(ROOT, "game", "aoqi.100bt.com", "play")
OUT = os.path.join(ROOT, "rebuild", "src", "shared", "mmo", "revival", "MapTips2015.as")
ICONS = os.path.join(GAME, "map", "sceneicons")
LATER = os.path.join(ROOT, "tools", "data", "later.jsonl")
TIP_PLACES = 6


def config_rows() -> dict[str, str]:
    """nm → desc of the 2014 configuration's <roomMap> rows, those inside <!-- --> too."""
    d = open(os.path.join(GAME, "config", "config.swf%3F140929"), "rb").read()
    if d[:3] == b"CWS":
        d = d[:8] + zlib.decompress(d[8:])
    nbits = d[8] >> 3
    p = 8 + (5 + nbits * 4 + 7) // 8 + 4
    rows: dict[str, str] = {}
    while p < len(d):
        h = struct.unpack_from("<H", d, p)[0]
        p += 2
        t, n = h >> 6, h & 63
        if n == 63:
            n = struct.unpack_from("<I", d, p)[0]
            p += 4
        if t == 0:
            break
        if t == 87:
            raw = d[p + 6:p + n].decode("utf-8", "replace")
            i = raw.find("<roomMap")
            if i >= 0:
                sec = raw[i:raw.find("</roomMap>", i)]
                for m in re.finditer(r"<r\s+([^>]*?)/?>", sec):
                    at = dict(re.findall(r'(\w+)\s*=\s*"([^"]*)"', m.group(1)))
                    if at.get("nm") and at.get("swf"):
                        rows.setdefault(at["nm"], at.get("desc", ""))
        p += n
    return rows


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--live", required=True, help="the live tipsresource (…tipsresourceCls.bin)")
    a = ap.parse_args()
    known = config_rows()
    if not known:
        raise SystemExit("no <roomMap> rows in the 2014 configuration (python3 tools/fetch_game.py?)")
    for r in json.load(open(os.path.join(ROOT, "tools", "data", "scenes2015.json"), encoding="utf-8")):
        known.setdefault(r["nm"], r.get("desc", ""))
    icons = {f[5:-4] for f in os.listdir(ICONS) if f.startswith("icon_") and f.endswith(".swf")} if os.path.isdir(ICONS) else set()
    for line in open(LATER, encoding="utf-8"):           # icons listed for fetching count as in game/
        m = re.search(r'"map/sceneicons/icon_([^"]+)\.swf"', line)
        if m:
            icons.add(m.group(1))
    text = open(a.live, "rb").read().decode("utf-8")
    live = ET.fromstring(re.sub(r"<!--[\s\S]*?-->", "", text))
    areas = {c.get("name"): c for c in live if c.tag == "area"}
    tips = {c.get("name"): c for c in live if c.tag == "tip"}
    out = ET.Element("config")
    for tag in ("weeklynewscenes", "weeklyhotscenes", "weeklyscene", "hoticons"):
        ET.SubElement(out, tag)
    kept_areas = []
    for name, area in areas.items():
        places = [s for s in area if s.get("name") in known]
        if not places:
            continue
        kept_areas.append(name)
        e = ET.SubElement(out, "area", {"name": name, "desc": area.get("desc", "")})
        for s in places:
            at = {"name": s.get("name"), "desc": known[s.get("name")] or s.get("desc", "")}
            if s.get("point"):
                at["point"] = s.get("point")
            ET.SubElement(e, "scene", at)
        tip = tips.get(name)
        pick: list[str] = []
        if tip is not None:
            pick = [t.get("iconType") for t in tip if t.get("iconType") in known]
        rest = [s.get("name") for s in places if s.get("name") not in pick]
        rest.sort(key=lambda n: n not in icons)
        for n in rest:
            if len(pick) >= TIP_PLACES:
                break
            if n not in pick:
                pick.append(n)
        t = ET.SubElement(out, "tip", {"name": name, "desc": tip.get("desc") if tip is not None else area.get("desc", "")})
        for n in pick[:TIP_PLACES]:
            ET.SubElement(t, "tittle", {"name": known[n] or n, "iconType": n})
    ET.indent(out, "  ")
    xml = ET.tostring(out, encoding="unicode")
    def lit(t: str) -> str:
        return t.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
    # one line of XML to a line of the source (escaped line by line, so no escape is split)
    body = '"\n         + "'.join(lit(ln + "\n") for ln in xml.split("\n"))
    src = f'''// REVIVAL (GENERATED by tools/gen_maptips2015.py, do not edit): the world map's tips and areas
// for 2012–2015. The map (map/map_service, a later copy) reads them from the configuration
// library's tipsresource, which the 2014 configuration lacks (every tip was an empty panel); this
// is the live configuration's, keeping the places the 2014 configuration or tools/data/scenes2015.json
// know and the areas that keep one, without the later hot 精灵 icons and weekly scenes.
// Areas: {", ".join(kept_areas)}.
package mmo.revival
{{
   public class MapTips2015
   {{
      public static const TEXT:String = "{body}";

      public function MapTips2015()
      {{
         super();
      }}
   }}
}}
'''
    open(OUT, "w", encoding="utf-8").write(src)
    print(f"wrote {OUT}: {len(kept_areas)} areas ({len(xml)} characters of XML)")


if __name__ == "__main__":
    main()
