#!/usr/bin/env python3
"""Write stand-ins of later services the live modules ask for and 2014 did not have (tools/data/standin-services.txt).

  python3 tools/gen_standins.py   (then tools/gen_service_config.py lists them, build-core.sh compiles them)

The live battle module asks services of later years (双形态 精灵, skins, titles, 精灵 dragons, the
league) about every fighter: ServiceContainer.getService, which finds no row in the 2014 table and
throws, stopping the battle. 2014 had none of these. Each stand-in implements the live interface
(rebuild/gen/core) and answers as a service with nothing would: no forms, no skins (empty Arrays),
0, false, "" or null, and does nothing but call at once a callback it is given; it is in library/interfaces (no module to download: its
row's module is ""). A row may name what some methods answer instead (name=value,…). Writes
rebuild/src/interfaces/mmo/revival/standin/<id>2014.as and StandIns.as, which names them so that
the compiler keeps them.
"""
from __future__ import annotations

import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRCS = [os.path.join(ROOT, "rebuild", "src", "interfaces"), os.path.join(ROOT, "rebuild", "gen", "core")]
OUT = os.path.join(ROOT, "rebuild", "src", "interfaces", "mmo", "revival", "standin")
BASE = {"mmo.interfaces.IInitService", "mmo.interfaces.IService", "mmo.interfaces.IDownloadInitService", "flash.events.IEventDispatcher"}


def rows() -> list[tuple[str, str, str, dict[str, str]]]:
    out = []
    for l in open(os.path.join(HERE, "data", "standin-services.txt"), encoding="utf-8"):
        l = l.strip()
        if not l or l.startswith("#"):
            continue
        head, _, why = l.partition("|")
        parts = head.split()
        sid, iface = parts[0], parts[1]
        # Optional: name=value,… the values some methods answer instead of the empty ones.
        answers = dict(kv.split("=", 1) for kv in parts[2].split(",")) if len(parts) > 2 else {}
        out.append((sid, iface, why.strip(), answers))
    return out


def source_of(name: str) -> str:
    for s in SRCS:
        p = os.path.join(s, *name.split(".")) + ".as"
        if os.path.exists(p):
            return open(p, encoding="utf-8").read()
    raise SystemExit(f"gen_standins: no source of {name}")


def methods(name: str, imports: dict[str, str], seen: set[str]) -> list[str]:
    if name in BASE or name in seen:
        return []
    seen.add(name)
    text = source_of(name)
    pkg = re.search(r"package\s+([\w.]*)", text).group(1)
    local = {m.group(1).rsplit(".", 1)[1]: m.group(1) for m in re.finditer(r"import\s+([\w.]+)\s*;", text)}
    # Types of the interface's own package, named without an import.
    for s in SRCS:
        d = os.path.join(s, *pkg.split("."))
        if os.path.isdir(d):
            for f in os.listdir(d):
                if f.endswith(".as") and f[:-3] not in local:
                    local[f[:-3]] = f"{pkg}.{f[:-3]}"
    imports.update(local)
    out = re.findall(r"^\s*function\s+[^;]+;", text, re.M)
    m = re.search(r"interface\s+\w+\s+extends\s+([\w.,\s]+?)\s*\{", text)
    for parent in (m.group(1).split(",") if m else []):
        parent = parent.strip()
        full = local.get(parent, parent if "." in parent else f"{pkg}.{parent}")
        out += methods(full, imports, seen)
    return out


def default(t: str) -> str | None:
    t = t.strip()
    if t == "void":
        return None
    if t.startswith("Vector.<"):
        return f"new {t}()"
    return {"Boolean": "false", "int": "0", "uint": "0", "Number": "0", "String": '""', "Array": "[]"}.get(t, "null")


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith(".as"):
            os.remove(os.path.join(OUT, f))
    names = []
    for sid, iface, why, answers in rows():
        imports: dict[str, str] = {}
        ms = methods(iface, imports, set())
        cls = f"{sid}2014"
        body = []
        seen_m = set()
        for sig in ms:
            m = re.match(r"\s*function\s+(get\s+|set\s+)?(\w+)\s*\((.*)\)\s*:\s*([\w.*<>]+)\s*;", sig, re.S)
            if not m:
                raise SystemExit(f"gen_standins: cannot read {sig!r} of {iface}")
            acc, mname, params, ret = m.groups()
            key = (acc or "") + mname
            if key in seen_m or mname == "init":
                continue
            seen_m.add(key)
            d = answers.get(mname, default(ret))
            ret_line = f"\n         return {d};" if d is not None else ""
            # A callback it is given is called at once (a service with nothing to show is done at
            # once: the reward panel waits for the show-off service's onClose, for one).
            calls = "".join(f"\n         if({n} != null)\n         {{\n            try\n            {{\n               {n}();\n            }}\n            catch(e:Error)\n            {{\n            }}\n         }}"
                            for n in re.findall(r"(\w+)\s*:\s*Function", params)) if not acc else ""
            body.append(f"      public function {acc or ''}{mname}({params}) : {ret}\n      {{{calls}{ret_line}\n      }}")
        used = {n for n in imports.values() if re.search(r"\b" + re.escape(n.rsplit(".", 1)[1]) + r"\b", "\n".join(body))}
        imp = "".join(f"   import {n};\n" for n in sorted(used | {iface, "flash.events.EventDispatcher", "mmo.interfaces.InitServiceEvent"}))
        text = (f"// REVIVAL: a stand-in written by tools/gen_standins.py: {why}\n"
                f"package mmo.revival.standin\n{{\n{imp}\n"
                f"   public class {cls} extends EventDispatcher implements {iface.rsplit('.', 1)[1]}\n   {{\n"
                f"      public function {cls}()\n      {{\n         super();\n      }}\n\n"
                f"      public function init() : void\n      {{\n         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {{}}));\n      }}\n\n"
                + "\n\n".join(body) + "\n   }\n}\n")
        open(os.path.join(OUT, cls + ".as"), "w", encoding="utf-8").write(text)
        names.append(cls)
    with open(os.path.join(OUT, "StandIns.as"), "w", encoding="utf-8") as f:
        f.write("// REVIVAL: names the stand-ins of later services (tools/gen_standins.py), so that the compiler keeps them.\n"
                "package mmo.revival.standin\n{\n   public class StandIns\n   {\n      public static const ALL:Array = [\n"
                + ",\n".join(f"         {n}" for n in names) + "\n      ];\n   }\n}\n")
    print(f"{len(names)} stand-ins: {', '.join(names)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
