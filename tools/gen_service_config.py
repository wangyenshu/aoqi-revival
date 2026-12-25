#!/usr/bin/env python3
"""Write the 2014 service table (rebuild/src/interfaces/mmo/interfaces/ServiceConfig.as).

The table of 2014 (in library/interfaces.swf?140929) is lost. The live table has the same
rows for the services that were there in 2014 (same id, interface, class and module). This keeps
the live rows whose module is in the 2014 manifest (versiondata.swf?20140930) or whose id the
2014 configuration starts (config.swf?140929: <service>, <concurrentservice>, <sceneInitService>),
and lists the interfaces they name (for tools/gen_core.py --extra).

  python3 tools/gen_service_config.py --live <decompiled live interfaces>/scripts/mmo/interfaces/ServiceConfig.as \\
      --manifest <versiondata XML> --config <config XML> --out rebuild/src/interfaces/mmo/interfaces/ServiceConfig.as \\
      --interfaces work/service-interfaces.txt
"""
from __future__ import annotations

import argparse
import os
import re
import sys

LOGIN = '         new ServiceInfo("LoginService", ILoginService, "mmo.login.LoginService", "login/loginservice", "mmo.interfaces.SingleLocator")'


CALL_RE = re.compile(r"(?<![\w.])(new ServiceInfo|SL|NL|____[A-Z][A-Z_]*)\(")

# Services of later years the live code standing in for lost 2014 code asks for (their modules are
# later copies, tools/data/later.jsonl): tools/data/later-services.txt says which and why.
LATER_NEEDED = {l.strip() for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "data", "later-services.txt"), encoding="utf-8")
                if l.strip() and not l.startswith("#")}


# Services whose module the live table names is not the 2014 one: the 2014 module (in the 2014
# manifest; a later copy when its 2014 file is lost) and its class. The quest panel moved to
# taskpanelv2/taskpanel in 2018; taskpanel/taskpanel still shows the panel of before 2018 then.
# Services the later copies of their modules expect to be single (the live table gives them no
# locator, and the 2014 service container makes a new one each time it is asked): the farm's
# FarmService keeps its parts (interacts) in the instance, and the steps of entering the farm ask
# for it one after the other, so the parts given their data were not the parts shown (the fields of
# the 农场 were never drawn).
SINGLE_2014 = {"FarmService", "FarmInterfaceService", "FarmPlantService"}


MODULE_2014 = {
    # the 2014 quest panel (奥奇任务: 本周热点 and 冒险推荐) on its surviving 2014 art
    # (rebuild/src/taskpanel2014); the CDN's taskpanel/taskpanel is the later 奥奇故事 panel, whose
    # model and page setter it uses
    "TaskPanelService": ("mmo.taskpanel2014.TaskPanelService2014", "taskpanel/taskpanel2014"),
    # the 2014 奇奇 of the control bar on its surviving 2014 pictures (rebuild/src/roboticon2014):
    # the CDN's service asks for later pictures that are gone and shows nothing
    "RobotIconService": ("mmo.roboticon2014.RobotIconService2014", "robot/roboticonservice2014"),
    # 宝石探险 of December 2014 through the live module's controller (rebuild/src/jewel2014): the
    # CDN's service only says the game was taken down
    "JewelService": ("mmo.jewel2014.JewelService2014", "jewel/service/jewelservice2014"),
    # the 2014 精灵背包, rebuilt (rebuild/src/petpackage2014): the CDN's petpackage/petpackage is of 2026
    "PetPackage": ("mmo.petpackage2014.PetPackageService", "petpackage/petpackage2014"),
    # the 2014 奥奇商城 and 个人信息, rebuilt (rebuild/src/mall2014, usercard2014): the CDN's are of 2025–2026
    "RmbShoppingMallService": ("mmo.mall2014.RmbShoppingMallService", "rmbshoppingmall/rmbshoppingmall2014"),
    "UserCardService": ("mmo.usercard2014.UserCardService", "usercard/usercard2014"),
    # the 2014 configuration starts arena/arenaservice (<i f="arena/arenaservice"/>); the live table
    # names arenav3 of the 2020s. The CDN's arena/arenaservice still holds the arena of before 21 June
    # 2019 (mmo.arena.ArenaService picks it by the server's date: in 2014, the 16_1_* arena), and does
    # not ask for the later HUD icon "arenaicon" (gone from the CDN) as arenav3 does
    "ArenaService": ("mmo.arena.ArenaService", "arena/arenaservice"),
    # the 2014 王者之路 on its surviving 2014 pictures (rebuild/src/kingroad2014): the CDN's kingroadnew
    # module says the feature is closed
    "KingRoadService": ("mmo.kingroad2014.KingRoadService", "kingroad/kingroadservice2014"),
    # the HUD icon places of 2014 (rebuild/src/iconservice2014): the CDN's baseservice/iconservice of
    # 2023 puts the top-right icons where the 2014 周刊 book is
    "IconServiceRightTop": ("mmo.iconservice2014.IconServiceRightTop", "baseservice/iconservice"),
    "IconServiceLeftTop": ("mmo.iconservice2014.IconServiceLeftTop", "baseservice/iconservice"),
    "IconServiceRightSide": ("mmo.iconservice2014.IconServiceRightSide", "baseservice/iconservice"),
    "IconServicePetType": ("mmo.iconservice2014.IconServicePetType", "baseservice/iconservice"),
    "IconServiceActivityType": ("mmo.iconservice2014.IconServiceActivityType", "baseservice/iconservice"),
}


# Services of later years the live modules ask for that 2014 did not have, stood in for by
# classes of library/interfaces that answer "none" (tools/gen_standins.py; no module: "").
STANDINS = []
for _l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "data", "standin-services.txt"), encoding="utf-8"):
    _l = _l.split("|")[0].strip()
    if _l and not _l.startswith("#"):
        STANDINS.append(tuple(_l.split()[:2]))


def entries(text: str) -> list[tuple[str, str]]:
    """(helper, the call's text) of every row: new ServiceInfo(…), and the live table's helpers
    SL(id, desc, iface, class, swf, …) (single locator), NL(…) (default locator) and the
    ____STATE____(id, iface, class, swf, locator, …) rows (disabled ones included: they ran in 2014)."""
    out = []
    for m in CALL_RE.finditer(text):
        i = m.start()
        depth = 0
        j = i
        while j < len(text):
            c = text[j]
            if c == '"':
                j = text.index('"', j + 1)
            elif c == "(" or c == "[":
                depth += 1
            elif c == ")" or c == "]":
                depth -= 1
                if depth == 0:
                    break
            j += 1
        out.append((m.group(1), text[i:j + 1]))
    return out


def args_of(entry: str) -> list[str]:
    inner = entry[entry.index("(") + 1:-1]
    parts, depth, cur, q = [], 0, "", False
    for c in inner:
        if c == '"':
            q = not q
        if not q and c in "([":
            depth += 1
        if not q and c in ")]":
            depth -= 1
        if c == "," and depth == 0 and not q:
            parts.append(cur.strip())
            cur = ""
        else:
            cur += c
    parts.append(cur.strip())
    return parts


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--live", required=True)
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--config", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--interfaces", required=True)
    ap.add_argument("--game", help="game/: rows whose module is neither there nor made by rebuild/ are left out "
                    "(a module that cannot be downloaded stops the loader's queue)")
    a = ap.parse_args()
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    built = set(re.findall(r"^build\s+\S+\s+\S+\s+(\S+)", open(os.path.join(root, "rebuild", "build", "build-swf.sh"), encoding="utf-8").read(), re.M))
    absent: list[str] = []
    live = open(a.live, encoding="utf-8").read()
    imports = {m.group(1).rsplit(".", 1)[1]: m.group(1) for m in re.finditer(r"import\s+([\w.]+)\s*;", live)}
    manifest = set(re.findall(r'<f n="([^"]+)"', open(a.manifest, encoding="utf-8").read()))
    cfg = open(a.config, encoding="utf-8-sig").read()
    manifest |= set(re.findall(r'<i f="([^"]+)"', cfg))
    init = re.search(r"<init>(.*?)</init>", cfg, re.S).group(1)
    started = set(re.findall(r'<i s="([^"]+)"', init))
    kept, ifaces, seen = [], set(), set()
    for helper, e in entries(live):
        p = args_of(e)
        if helper in ("SL", "NL"):
            if len(p) < 5:
                continue
            p = [p[0], p[2], p[3], p[4], "SINGLE_LOCATOR" if helper == "SL" else "null"] + p[5:]
        elif len(p) >= 5 and p[1].startswith('"') and not p[2].startswith('"'):
            # A ____STATE____ row written as SL/NL are (it names its service in words too): no locator.
            rest = p[5:]
            loc = "null"
            if rest and not rest[0].startswith("["):
                loc, rest = rest[0], rest[1:]
            p = [p[0], p[2], p[3], p[4], loc] + rest
        if len(p) < 4:
            continue
        sid, itype, swf = p[0].strip('"'), p[1], p[3].strip('"')
        if sid in MODULE_2014:
            cls, swf = MODULE_2014[sid]
            p[2], p[3] = f'"{cls}"', f'"{swf}"'
        if sid in SINGLE_2014 and len(p) >= 5:
            p[4] = "SINGLE_LOCATOR"
        if sid == "LoginService" or sid in seen or sid in {s for s, _ in STANDINS}:
            continue
        if swf not in manifest and sid not in started and sid not in LATER_NEEDED:
            continue
        seen.add(sid)
        if a.game and swf not in built and not os.path.exists(os.path.join(a.game, "aoqi.100bt.com", "play", swf + ".swf")):
            absent.append(sid)
            continue
        if not itype.startswith('"'):
            ifaces.add(imports.get(itype, itype))
        kept.append("         new ServiceInfo(" + ",".join(p) + ")")
    for sid, iface in STANDINS:
        if sid in seen:
            continue
        seen.add(sid)
        ifaces.add(iface)
        kept.append(f'         new ServiceInfo("{sid}",{iface.rsplit(".", 1)[1]},"mmo.revival.standin.{sid}2014","",SINGLE_LOCATOR)')
    missing = sorted(started - seen)
    with open(a.out, "w", encoding="utf-8") as f:
        f.write("// REBUILT: the 2014 service table (lost with library/interfaces.swf?140929), written by\n"
                "// tools/gen_service_config.py: the rows of the live table whose module is in the 2014 manifest or\n"
                "// whose service the 2014 configuration starts, the later services of tools/data/later-services.txt,\n"
                "// the stand-ins of tools/data/standin-services.txt (no module) and the rebuilt login.\n"
                + ("// Left out, their modules lost (no 2014 copy, none on the CDN): " + ", ".join(absent) + ".\n" if absent else "")
                + "package mmo.interfaces\n{\n   import flash.events.EventDispatcher;\n   import mmo.interfaces.login.ILoginService;\n")
        for n in sorted(ifaces):
            if "." in n and n != "mmo.interfaces.login.ILoginService":
                f.write(f"   import {n};\n")
        f.write("\n   public class ServiceConfig extends EventDispatcher\n   {\n      public static const SINGLE_LOCATOR:String = \"mmo.interfaces.SingleLocator\";\n      public static const DEFAULT_LOCATOR:String = \"mmo.interfaces.DefaultLocator\";\n\n"
                "      public static var services:Array = [\n" + LOGIN + ",\n" + ",\n".join(kept) + "\n      ];\n\n"
                "      public function ServiceConfig()\n      {\n         super();\n      }\n   }\n}\n")
    open(a.interfaces, "w", encoding="utf-8").write("\n".join(sorted(n for n in ifaces if "." in n)) + "\n")
    print(f"left out, their modules lost: {absent}")
    print(f"{len(kept)} services kept, {len(ifaces)} interfaces; started by the 2014 configuration but not in the live table: {missing}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
