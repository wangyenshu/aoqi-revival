#!/usr/bin/env python3
"""Write the sources of a later module, decompiled, as a module to rebuild (rebuild/gen/<name>).

Some modules of the 2014 manifest are lost and only their live copies are left; when the live copy
breaks on what the 2014 client gives it (a scene the 2014 configuration does not have …), it is
rebuilt from its decompiled sources with small patches (tools/data/module-patches.json), each
marked in the file it changes; a patch with "drop": true leaves a class out (one of the module's
libraries that its own code does not use and that does not decompile to valid code). rebuild/build/build-swf.sh compiles rebuild/gen/<name>.

  python3 tools/gen_module.py --name map --src <decompiled map/map_service.swf>/scripts --lib map/map_service.swf
"""
import argparse, json, os, re, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--name", required=True, help="the module's folder under rebuild/gen")
    ap.add_argument("--src", required=True, help="the decompiled module's scripts/")
    ap.add_argument("--lib", required=True, help="the module's path under play/ (for the file headers)")
    a = ap.parse_args()
    out = os.path.join(ROOT, "rebuild", "gen", a.name)
    patches = {p["class"]: p for p in json.load(open(os.path.join(HERE, "data", "module-patches.json"), encoding="utf-8")) if p.get("module") == a.name}
    if os.path.isdir(out):
        shutil.rmtree(out)
    n = 0
    for d, _, files in os.walk(a.src):
        for f in files:
            if not f.endswith(".as"):
                continue
            rel = os.path.relpath(os.path.join(d, f), a.src)
            cls = rel[:-3].replace(os.sep, ".")
            text = open(os.path.join(d, f), encoding="utf-8", errors="replace").read()
            head = f"// LATER: decompiled from the live {a.lib} (the 2014 copy is lost), written by tools/gen_module.py.\n"
            pt = patches.pop(cls, None)
            if pt is None:
                pt = next((q for k, q in patches.items() if k.endswith(".*") and cls.startswith(k[:-1]) and q.get("drop")), None)
            if pt and pt.get("drop"):
                # A class the module's own code never uses that does not compile (decompiled jumps).
                continue
            if pt:
                for old, new in pt["replace"]:
                    if old not in text:
                        print(f"patch of {cls}: text not found: {old[:70]!r}", file=sys.stderr)
                        return 1
                    text = text.replace(old, new)
                for imp in pt.get("import", []):
                    text = re.sub(r"(\n\s*import [^;]+;)", lambda m, imp=imp: m.group(1) + f"\n   import {imp};", text, count=1)
                head += f"// REVIVAL: patched (tools/data/module-patches.json): {pt['why']}.\n"
            dest = os.path.join(out, rel)
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            open(dest, "w", encoding="utf-8").write(head + text)
            n += 1
    patches = {k: v for k, v in patches.items() if not k.endswith(".*")}
    if patches:
        print(f"patches for classes not found: {sorted(patches)}", file=sys.stderr)
        return 1
    print(f"{n} classes into {os.path.relpath(out, ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
