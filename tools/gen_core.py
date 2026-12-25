#!/usr/bin/env python3
"""Generate the rebuilt 2014 libraries' classes from the decompiled live libraries.

The 2014 libraries (library/interfaces, common, util, socketclient, materialdata, play.swf …)
are lost. The live client (2026) still has most of their classes under the same names and
members: the live game still loads hundreds of 2014 modules that call them. This tool takes
the classes the surviving 2014 modules name (tools/api_surface.py, work/api-surface.json) and
every class those need in turn, from the decompiled live libraries, and writes them to
rebuild/gen/core/ (LATER code, adapted to the 2014 loader):

  - a class whose code needs nothing the 2014 client lacks (FairyGUI, Spine, Laya, Box2D, the
    2026 loader's own classes, the live message encryption) is copied as it is;
  - any other class is written as a stub: its declaration, fields and the signatures of its
    public and protected methods, the bodies replaced by a default return, so that the 2014
    modules that name it link and load;
  - a class the 2014 modules name that the live libraries no longer have is written empty;
  - the classes rebuild/src already defines (the service container, the login, the 2013 socket
    library) and those of the 2014 loader are left out.

Then, with --compile, it compiles the lot and turns every class the compiler rejects into a
stub, until it compiles (decompiled code does not always compile as it is).

  python3 tools/gen_core.py --api work/api-surface.json --src <decompiled lib>/scripts … \\
      --loader-src <decompiled 2014 loader>/scripts --out rebuild/gen/core [--compile]
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

FORBIDDEN = ("spine", "laya", "Box2D", "tiled", "web.", "com.greensock.plugins.Physics",
             "mmo.msgseq", "flash.display3D", "avm2.intrinsics", "com.adobe.flascc", "C_Run", "sample")
# Later engines whose classes are taken as empty shells (when a class only names them), not followed.
# (FairyGUI, com.fairygui, is taken whole from the live library/fairygui: the live panels are built on it.)
SHELL_PREFIXES = ("spine", "laya", "Box2D", "tiled", "mmo.msgseq")
# Packages this tool never takes from the live libraries: the 2014 loader has them, or rebuild/src does.
OWN_PACKAGES = ("mmo.loader", "mmo.config", "mmo.socketserver")
OWN_CLASSES = {"mmo.ServerClient", "mmo.ServerInfo", "mmo.SSLEvent"}
TAKE_PREFIXES = ("mmo.", "com.greensock", "com.adobe", "com.fairygui", "org.", "fl.")
HEADER = "// LATER: decompiled from the live {lib} (the 2014 copy is lost), taken by tools/gen_core.py{stub}.\n"
# Classes of the --era-src roots: Adobe's Flash components as a file of 2014 kept a copy of them.
HEADER_ERA = "// 2014: decompiled from {lib}, a file of 2014 that keeps a copy of Adobe's Flash components (the 2014 library/uiskin, which held them, is lost), taken by tools/gen_core.py{stub}.\n"


def scan(src_roots: list[str]) -> dict[str, tuple[str, str]]:
    """class name -> (file, library label), first root wins."""
    out: dict[str, tuple[str, str]] = {}
    for root in src_roots:
        lib = os.path.basename(os.path.dirname(os.path.normpath(root)))
        for r, _, fs in os.walk(root):
            for f in fs:
                if f.endswith(".as"):
                    p = os.path.join(r, f)
                    name = os.path.relpath(p, root)[:-3].replace(os.sep, ".")
                    out.setdefault(name, (p, lib))
    return out


def own_classes(src_dirs: list[str]) -> set[str]:
    names = set()
    for d in src_dirs:
        for r, _, fs in os.walk(d):
            for f in fs:
                if f.endswith(".as"):
                    names.add(os.path.relpath(os.path.join(r, f), d)[:-3].replace(os.sep, "."))
    return names


IMPORT_RE = re.compile(r"^\s*import\s+([\w.$]+)(\.\*)?\s*;", re.M)
WORD_RE = re.compile(r"\b[A-Z][A-Za-z0-9_$]*\b")


def refs_of(text: str, pkg: str, by_pkg: dict[str, set[str]]) -> set[str]:
    out = set()
    for m in IMPORT_RE.finditer(text):
        if m.group(2):
            out.update(f"{m.group(1)}.{c}" for c in by_pkg.get(m.group(1), ()))
        else:
            out.add(m.group(1))
    siblings = by_pkg.get(pkg, set())
    for w in set(WORD_RE.findall(text)):
        if w in siblings:
            out.add(f"{pkg}.{w}" if pkg else w)
    return out


def package_of(text: str) -> str:
    m = re.search(r"^\s*package\s*([\w.]*)", text, re.M)
    return m.group(1) if m else ""


def forbidden(name: str) -> bool:
    return name.startswith(FORBIDDEN)


# ───────────────────────── stubs ─────────────────────────

def match_brace(s: str, i: int) -> int:
    """Index after the brace block starting at s[i] == '{', skipping strings, regexes and comments."""
    depth = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c in "\"'":
            q = c
            i += 1
            while i < n and s[i] != q:
                i += 2 if s[i] == "\\" else 1
        elif s.startswith("//", i):
            i = s.find("\n", i)
            if i < 0:
                return n
        elif s.startswith("/*", i):
            i = s.find("*/", i) + 1
            if i <= 0:
                return n
        elif c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    return n


DEFAULTS = {"void": None, "int": "0", "uint": "0", "Number": "0", "Boolean": "false"}
MEMBER_RE = re.compile(
    r"^(?P<ind>[ \t]*)(?P<mods>(?:(?:public|protected|private|internal|static|override|final|native|[\w.]+_internal)\s+)*)"
    r"function\s+(?P<acc>(?:get|set)\s+)?(?P<name>[\w$]+)\s*\((?P<params>[^)]*)\)\s*(?::\s*(?P<ret>[\w.*<>$]+))?\s*\{",
    re.M)
FIELD_RE = re.compile(r"^(?P<ind>[ \t]*)(?P<mods>(?:(?:public|protected|private|internal|static)\s+)+)(?P<kind>var|const)\s+(?P<name>[\w$]+)\s*:\s*(?P<type>[\w.*<>$]+)(?P<init>\s*=[^;]*)?;", re.M)
CLASS_RE = re.compile(r"(?P<head>public\s+(?:final\s+|dynamic\s+)*(?:class|interface)\s+[\w$]+)(?P<ext>\s+extends\s+[\w.$,\s]+?)?(?P<impl>\s+implements\s+[\w.$,\s]+?)?\s*\{", re.M)


def simple_type(t: str, ok) -> str:
    base = t.split(".<")[0]
    if base in ("void", "*", "int", "uint", "Number", "Boolean", "String", "Object", "Array", "Function", "Class", "XML", "XMLList", "Date", "RegExp", "Error", "Vector"):
        return t if "<" not in t or ok(t[t.find("<") + 1:t.rfind(">")]) else "*"
    return t if ok(t) else "*"


def stub_source(text: str, ok0) -> str:
    """The class's declaration, fields and non-private method signatures, bodies emptied.
    ok(type name) says whether a type may stay (else it becomes *)."""
    pkg = package_of(text)
    imports = [m for m in IMPORT_RE.finditer(text)]
    bare: dict[str, list[str]] = {}
    for m in imports:
        if not m.group(2):
            bare.setdefault(m.group(1).rsplit(".", 1)[-1], []).append(m.group(1))

    def ok(t: str) -> bool:
        t = t.strip()
        if "." in t:
            return ok0(t)
        if t in bare:
            return len(bare[t]) == 1 and ok0(bare[t][0])
        if t in ("Object", "Array", "String", "Function", "Class", "Date", "Error", "XML", "XMLList", "RegExp", "Namespace", "QName", "Vector", "int", "uint", "Number", "Boolean", "void", "*"):
            return True
        return ok0(f"{pkg}.{t}" if pkg else t)
    kept_imports = []
    for m in imports:
        n = m.group(1) + (m.group(2) or "")
        if n.endswith(".*") or ok(m.group(1)):
            kept_imports.append(f"   import {n};")
    cm = CLASS_RE.search(text)
    if not cm:
        fm = re.search(r"public\s+function\s+([\w$]+)\s*\(([^)]*)\)\s*(?::\s*([\w.*<>$]+))?\s*\{", text)
        if not fm:
            raise ValueError("no class")
        # A package-level function: its signature, the body a default return.
        ret = simple_type(fm.group(3) or "*", ok)
        d = DEFAULTS.get(ret, "null") if ret != "void" else None
        return "\n".join([f"package {pkg}", "{"] + kept_imports + ["", f"   public function {fm.group(1)}({fix_params(fm.group(2), ok)}) : {ret}", "   {",
                                                                 f"      {'return ' + d + ';' if d is not None else ''}", "   }", "}", ""])
    body_start = cm.end() - 1
    body_end = match_brace(text, body_start)
    body = text[body_start + 1:body_end - 1]
    is_iface = " interface " in cm.group("head")
    ext = cm.group("ext") or ""
    impl = cm.group("impl") or ""
    if ext:
        parts = [x.strip() for x in ext.strip()[len("extends"):].split(",")]
        parts = [x for x in parts if ok(x)]
        ext = (" extends " + ", ".join(parts)) if parts else ""
    if impl:
        parts = [x.strip() for x in impl.strip()[len("implements"):].split(",")]
        parts = [x for x in parts if ok(x)]
        impl = (" implements " + ", ".join(parts)) if parts else ""
    out_members = []
    singleton: list[str] = []
    cls_name = cm.group("head").split()[-1]
    cm_ctor = re.search(r"function\s+" + re.escape(cls_name) + r"\s*\(([^)]*)\)", body)
    ctor_free = not cm_ctor or all("=" in x or x.strip().startswith("...") for x in cm_ctor.group(1).split(",") if x.strip())
    if is_iface:
        for line in body.splitlines():
            m = re.match(r"\s*function\s+(get\s+|set\s+)?([\w$]+)\s*\(([^)]*)\)\s*(?::\s*([\w.*<>$]+))?\s*;", line)
            if m:
                out_members.append(f"      function {m.group(1) or ''}{m.group(2)}({fix_params(m.group(3), ok)}) : {simple_type(m.group(4) or '*', ok)};")
    else:
        for m in FIELD_RE.finditer(body):
            if "private" in m.group("mods"):
                continue
            init = m.group("init") or ""
            if init and not re.fullmatch(r"\s*=\s*(-?[\d.]+|\"[^\"]*\"|'[^']*'|true|false|null)\s*", init):
                init = ""
            if m.group("kind") == "const" and not init:
                kind = "var"
            else:
                kind = m.group("kind")
            out_members.append(f"      {m.group('mods').strip()} {kind} {m.group('name')}:{simple_type(m.group('type'), ok)}{init};")
        i = 0
        while True:
            m = MEMBER_RE.search(body, i)
            if not m:
                break
            end = match_brace(body, m.end() - 1)
            i = end
            mods = m.group("mods").strip()
            name = m.group("name")
            if name in ("goto",):
                continue  # a name the 2014-era compiler takes as a keyword
            is_ctor = name == cm.group("head").split()[-1]
            if "private" in mods and not is_ctor:
                continue
            params = fix_params(m.group("params"), ok)
            if is_ctor:
                sup = re.search(r"\bsuper\s*\(([^;]*)\)\s*;", body[m.end():end])
                inner = f"super({sup.group(1)});" if sup and ext else ""
                out_members.append(f"      {mods} function {name}({params})\n      {{\n         {inner}\n      }}")
                continue
            ret = simple_type(m.group("ret") or "*", ok) if not m.group("acc") or m.group("acc").strip() == "get" else "void"
            d = DEFAULTS.get(ret, "null") if ret != "void" else None
            acc = (m.group("acc") or "").strip()
            body_s = f"return {d};" if d is not None else ""
            if "static" in mods and ret == cls_name and not params and ctor_free and acc in ("", "get"):
                # A singleton accessor (getInstance(), instance): a stub that does nothing, but
                # not null, so callers that only ask it to clear or close things go on.
                singleton.append(name)
                body_s = f"if(__revival_one == null)\n         {{\n            __revival_one = new {cls_name}();\n         }}\n         return __revival_one;"
            out_members.append(f"      {mods} function {acc + ' ' if acc else ''}{name}({params}) : {ret}\n      {{\n         {body_s}\n      }}")
    head = cm.group("head")
    if singleton:
        out_members.insert(0, f"      private static var __revival_one:{cls_name};")
    lines = [f"package {pkg}", "{"] + kept_imports + ["", f"   {head}{ext}{impl}", "   {"] + out_members + ["   }", "}", ""]
    return "\n".join(lines)


def fix_params(params: str, ok) -> str:
    out = []
    for p in [x.strip() for x in params.split(",") if x.strip()]:
        if p.startswith("..."):
            out.append(p)
            continue
        m = re.match(r"([\w$]+)\s*(?::\s*([\w.*<>$]+))?\s*(=.*)?$", p)
        if not m:
            out.append(p)
            continue
        t = simple_type(m.group(2) or "*", ok)
        default = m.group(3) or ""
        if default and not re.fullmatch(r"=\s*(-?[\d.]+|\"[^\"]*\"|'[^']*'|true|false|null|NaN)\s*", default):
            default = "= null" if t not in ("int", "uint", "Number", "Boolean") else ("= false" if t == "Boolean" else "= 0")
        out.append(f"{m.group(1)}:{t}{(' ' + default) if default else ''}")
    return ", ".join(out)


def shell_class(name: str, statics: dict[str, bool] | None = None) -> str:
    """A later engine's class that no decompiled library holds (FairyGUI …): an empty dynamic class,
    so that code naming it compiles and an `is` test of it is false. statics: the static members the
    taken code names (name -> called), as functions that return null or variables that hold null."""
    pkg, cls = name.rsplit(".", 1)
    head = f"// REVIVAL: an empty shell of a later engine's class (tools/gen_core.py); the 2014 client has no such engine.\npackage {pkg}\n{{\n"
    if re.match(r"I[A-Z]", cls):
        return head + f"   public interface {cls}\n   {{\n   }}\n}}\n"
    members = [f"      public function {cls}(... rest)\n      {{\n      }}"]
    for m, called in sorted((statics or {}).items()):
        if called:
            members.append(f"      public static function {m}(... rest) : *\n      {{\n         return null;\n      }}")
        else:
            members.append(f"      public static var {m}:* = null;")
    return head + f"   public dynamic class {cls}\n   {{\n" + "\n".join(members) + "\n   }\n}\n"


# The packages whose classes the 2014 modules name but the live libraries lost are written empty.
# With the dot: a module's own package that only begins the same way (mmo.playermovestate, a later
# module's) is not one of them; an empty class of its name in library/interfaces came first and
# stood in the module's place ("PlayerMoveStateService不是IService的实现类" when the 精灵副本 asked for
# it). mmo.commonhudv2 (the HUD's, rebuilt in rebuild/src/commonhud) stays as it was.
EMPTY_PREFIXES = ("mmo.interfaces.", "mmo.common.", "mmo.play.", "mmo.util.", "mmo.framework.", "mmo.commonhudv2.")


def empty_class(name: str) -> str:
    pkg, cls = name.rsplit(".", 1)
    kind = "interface" if re.match(r"I[A-Z]", cls) else "class"
    # A service's interface stays one: the container checks that a service is an IService.
    service = kind == "interface" and cls.endswith("Service")
    imp = "   import mmo.interfaces.IService;\n\n" if service and pkg != "mmo.interfaces" else ""
    ext = " extends IService" if service else ""
    return f"// REBUILT: named by the 2014 modules, gone from the live libraries; empty until rebuilt.\npackage {pkg}\n{{\n{imp}   public {kind} {cls}{ext}\n   {{\n   }}\n}}\n"


# ───────────────────────── main ─────────────────────────

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--api", required=True)
    ap.add_argument("--src", action="append", required=True, help="decompiled live library scripts/ dir (in order of preference)")
    ap.add_argument("--era-src", action="append", default=[], help="decompiled scripts/ dir of a 2014 file whose classes are taken too (before --src)")
    ap.add_argument("--loader-src", required=True, help="decompiled 2014 loader scripts/ dir")
    ap.add_argument("--later-loader-src", help="decompiled live loader scripts/ dir: its classes the 2014 loader lacks are written "
                    "as stubs (mmo.region.* whole), so the classes that name them need not be stubs")
    ap.add_argument("--own", action="append", default=[], help="rebuild/src module dirs whose classes are not taken")
    ap.add_argument("--extra", action="append", default=[], help="more class names to take")
    ap.add_argument("--out", default=os.path.join(ROOT, "rebuild", "gen", "core"))
    ap.add_argument("--compile", action="store_true")
    ap.add_argument("--max-rounds", type=int, default=25)
    a = ap.parse_args()

    avail = scan(a.era_src + a.src)
    era_roots = {os.path.basename(os.path.dirname(os.path.normpath(r))) for r in a.era_src}
    loader = set(scan([a.loader_src]))
    later_loader: set[str] = set()
    if a.later_loader_src:
        for n, v in scan([a.later_loader_src]).items():
            if n not in loader and n not in avail and n.startswith(("mmo.loader", "mmo.region")) and not forbidden(n):
                avail[n] = v
                later_loader.add(n)
    own = own_classes(a.own) | OWN_CLASSES
    by_pkg: dict[str, set[str]] = {}
    for n in avail:
        pkg, _, c = n.rpartition(".")
        by_pkg.setdefault(pkg, set()).add(c)
    api = json.load(open(a.api, encoding="utf-8"))
    wanted = set(api["classes"]) | set(a.extra)

    def takeable(n: str) -> bool:
        if n in later_loader:
            return True
        return n in avail and n not in own and n not in loader and not n.startswith(OWN_PACKAGES) and not forbidden(n)

    take: set[str] = set()
    empty: set[str] = set()
    stub: set[str] = set()
    shells: set[str] = set()
    bare_shells: set[str] = set()
    todo = []
    for n in wanted:
        if n in own or n in loader:
            continue
        if takeable(n):
            todo.append(n)
        elif n.startswith(EMPTY_PREFIXES) and n not in avail:
            empty.add(n)
    while todo:
        n = todo.pop()
        if n in take:
            continue
        take.add(n)
        text = open(avail[n][0], encoding="utf-8", errors="replace").read()
        for r in refs_of(text, package_of(text), by_pkg):
            if r in own or r in loader or r.startswith(("flash.", "__AS3__")):
                continue
            if takeable(r):
                todo.append(r)
            elif forbidden(r) and r not in avail and r.startswith(SHELL_PREFIXES) and r.rsplit(".", 1)[-1][:1].isupper():
                # Not among the decompiled libraries at all: an empty dynamic class of that name.
                bare_shells.add(r)
            elif forbidden(r) and r in avail and r.startswith(SHELL_PREFIXES):
                # A later engine's class (a FairyGUI panel …): taken as an empty shell, so that the
                # classes that only name it (the 2014 ways around it) stay real code.
                shells.add(r)
            elif forbidden(r) or (r.startswith(OWN_PACKAGES) and r not in loader):
                stub.add(n)
            elif r.startswith(TAKE_PREFIXES) and r not in avail:
                stub.add(n)
    for r in shells:
        take.add(r)
        stub.add(r)
    # The live loader's classes are stubs (their code is the 2026 loader's), but for mmo.region and
    # com.hurlant (the crypto library: the 2014 loader has none of it, so a stub was what ran, and
    # ConfuseInteger, which keeps the scene scripts' numbers, threw on its null key).
    stub |= {n for n in take if n in later_loader and not n.startswith(("mmo.region", "com.hurlant"))}
    known = take | empty | own | loader | bare_shells

    def ok(t: str) -> bool:
        t = t.strip()
        if t in ("*", "void") or "." not in t and t[:1].isupper() and t in ("Object", "Array", "String", "Function", "Class", "Date", "Error", "XML", "XMLList", "RegExp", "Sprite", "MovieClip", "DisplayObject", "Event"):
            return True
        if t.startswith("flash."):
            return True
        if "." not in t:
            return True  # a same-package or flash name the import list resolves
        return t in known

    if os.path.isdir(a.out):
        shutil.rmtree(a.out)
    patches = {}
    pp = os.path.join(HERE, "data", "core-patches.json")
    if os.path.exists(pp):
        for row in json.load(open(pp, encoding="utf-8")):
            patches[row["class"]] = row

    def write(n: str, as_stub: bool) -> None:
        p, lib = avail[n]
        text = open(p, encoding="utf-8", errors="replace").read()
        dest = os.path.join(a.out, *n.split(".")) + ".as"
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        if as_stub:
            try:
                body = stub_source(text, ok)
            except Exception:  # noqa: BLE001
                body = empty_class(n)
            # Imports of names that are gone become comments.
            body = re.sub(r"^(\s*)import\s+([\w.$]+)\s*;", lambda m: m.group(0) if ok(m.group(2)) else f"{m.group(1)}// import {m.group(2)}; (not in the 2014 client)", body, flags=re.M)
            pt = patches.get(n)
            if pt and pt.get("stub"):
                # a stub filled in where the 2014 client needs it to work (tools/data/core-patches.json)
                for old_t, new_t in pt["replace"]:
                    if old_t not in body:
                        print(f"patch of stub {n}: text not found: {old_t[:60]!r}", file=sys.stderr)
                    body = body.replace(old_t, new_t)
                body = f"// REVIVAL: patched (tools/data/core-patches.json): {pt['why']}.\n" + body
            text = (HEADER_ERA if lib in era_roots else HEADER).format(lib=lib, stub=", as a stub (its code needs what the 2014 client lacks)") + body
        else:
            pt = patches.get(n)
            if pt:
                for old, new in pt["replace"]:
                    if old not in text:
                        print(f"patch of {n}: text not found: {old[:60]!r}", file=sys.stderr)
                    text = text.replace(old, new)
                for imp in ([pt["import"]] if isinstance(pt.get("import"), str) else pt.get("import") or []):
                    text = re.sub(r"(\n\s*import [^;]+;)", lambda m, imp=imp: m.group(1) + f"\n   import {imp};", text, count=1)
                text = f"// REVIVAL: patched (tools/data/core-patches.json): {pt['why']}.\n" + text
            if n.startswith("fl."):
                # A component class is linked to its avatar symbol in the file that holds it (the
                # component's look in the Flash editor); the class needs none.
                text = re.sub(r'^\s*\[Embed\(source="/_assets/[^"]+", symbol="[^"]+"\)\]\s*\n', "", text, flags=re.M)
            text = unqualify_own_class_in_static_closures(text)
            text = (HEADER_ERA if lib in era_roots else HEADER).format(lib=lib, stub="") + text
        open(dest, "w", encoding="utf-8").write(text)

    for n in sorted(take):
        write(n, n in stub)
    # The static members of the shells the taken code names (GObject.cast(…), GRoot.inst …).
    shell_statics: dict[str, dict[str, bool]] = {n: {} for n in bare_shells}
    by_short: dict[str, list[str]] = {}
    for n in bare_shells:
        by_short.setdefault(n.rsplit(".", 1)[-1], []).append(n)
    for n in take - stub:
        text = open(avail[n][0], encoding="utf-8", errors="replace").read()
        for short, full in by_short.items():
            if short not in text:
                continue
            target = next((f for f in full if re.search(r"import\s+" + re.escape(f) + r"\s*;", text)), None)
            if target is None:
                continue
            for m in re.finditer(r"(?<![\w.])" + re.escape(short) + r"\.([A-Za-z_$][\w$]*)(\s*\()?", text):
                called = bool(m.group(2))
                shell_statics[target][m.group(1)] = shell_statics[target].get(m.group(1), False) or called
    for n in sorted(bare_shells):
        dest = os.path.join(a.out, *n.split(".")) + ".as"
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        open(dest, "w", encoding="utf-8").write(shell_class(n, shell_statics[n]))
    for n in sorted(empty):
        dest = os.path.join(a.out, *n.split(".")) + ".as"
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        open(dest, "w", encoding="utf-8").write(empty_class(n))
    # The class that names them all, so the compiler keeps them.
    write_core_list(a.out, take | empty)

    print(f"{len(take)} classes taken ({len(stub)} as stubs), {len(empty)} empty, into {a.out}")
    json.dump({"take": sorted(take), "stub": sorted(stub), "empty": sorted(empty)}, open(os.path.join(a.out, "..", "core.json"), "w"), indent=0)
    dropped: set[str] = set()
    log = os.path.join(a.out, "..", "core-stubbed.log")
    if a.compile and os.path.exists(log):
        os.remove(log)  # this run's reasons only
    return compile_loop(a, take, stub, empty, write, dropped) if a.compile else 0



def _match_brace(s: str, i: int) -> int:
    """The index of the brace closing the one at s[i] (strings and comments skipped)."""
    d, j, n, instr = 0, i, len(s), None
    while j < n:
        c = s[j]
        if instr:
            if c == "\\":
                j += 2
                continue
            if c == instr:
                instr = None
        elif c in "\"'":
            instr = c
        elif s.startswith("//", j):
            j = s.find("\n", j)
            j = n if j < 0 else j
            continue
        elif s.startswith("/*", j):
            j = s.find("*/", j) + 2
            continue
        elif c == "{":
            d += 1
        elif c == "}":
            d -= 1
            if d == 0:
                return j
        j += 1
    return n


def unqualify_own_class_in_static_closures(text: str) -> str:
    """The compiler of this project (Apache Royale's mxmlc) compiles a class's own name inside a
    static method to `this` (the class, in that method), also inside a function expression made
    there, where `this` is no longer the class: InteractUtil.regArrowBtns' click handler calling
    InteractUtil.addGuideArrowByKey called this.addGuideArrowByKey (Error #1006). The original
    compiler named the class. Inside such closures, `Class.member` becomes `member` (found on the
    class through the closure's scope), unless a local of the method or closure has that name."""
    m = re.search(r"\bclass\s+(\w+)", text)
    if not m:
        return text
    cls = m.group(1)
    pm = re.search(r"\bpackage\s+([\w.]+)", text)
    fq = (pm.group(1) + "." if pm else "") + cls
    need_gdn = False
    edits: list[tuple[int, int, str]] = []
    for fm in re.finditer(r"\bstatic\s+(?:override\s+)?(?:(?:public|private|protected|internal|final)\s+)*function\s+(?:get\s+|set\s+)?\w+\s*\(", text):
        b = text.find("{", fm.end())
        semi = text.find(";", fm.end())
        if b < 0 or 0 <= semi < b:
            continue
        e = _match_brace(text, b)
        body = text[b:e]
        method_locals = set(re.findall(r"\bvar\s+(\w+)", body)) | set(re.findall(r"(\w+)\s*:\s*[\w.*<>]+\s*(?:=[^,)]*)?[,)]", text[fm.end() - 1:b]))
        for cm in re.finditer(r"\bfunction\b\s*\w*\s*\(", body):
            cb = body.find("{", cm.end())
            if cb < 0:
                continue
            ce = _match_brace(body, cb)
            params = set(re.findall(r"(\w+)\s*:", body[cm.end():cb]))
            for r in re.finditer(r"(?<![\w.])" + re.escape(cls) + r"\.(\w+)", body[cb:ce]):
                start = b + cb + r.start()
                if r.group(1) in method_locals or r.group(1) in params:
                    # a local of that name: the class looked up by its name
                    edits.append((start, start + len(cls), f'getDefinitionByName("{fq}")'))
                    need_gdn = True
                    continue
                edits.append((start, start + len(cls) + 1, ""))
    for start, end, new in sorted(set(edits), reverse=True):
        text = text[:start] + new + text[end:]
    if need_gdn and not re.search(r"import\s+flash\.utils\.(?:getDefinitionByName|\*)\s*;", text):
        text = re.sub(r"(\n\s*import [^;]+;)", lambda m: m.group(1) + "\n   import flash.utils.getDefinitionByName;", text, count=1)
    return text


def write_core_list(out: str, classes: set[str], dropped: set[str] = frozenset()) -> None:
    names = []
    for n in sorted(classes):
        if n in dropped:
            continue
        p = os.path.join(out, *n.split(".")) + ".as"
        # Classes, interfaces and the global functions of the live play.swf (optValue …: a
        # function no kept class calls would be left out, and the live modules call it).
        if not os.path.exists(p):
            continue
        src = open(p, encoding="utf-8").read()
        short = n.rsplit(".", 1)[-1]
        if re.search(r"^\s*public\s+(?:final\s+|dynamic\s+)*(?:class|interface)\b", src, re.M) or (
                n.startswith("mmo.play.globalfunctions.") and re.search(r"^\s{0,3}public\s+function\s+" + re.escape(short) + r"\b", src, re.M)):
            names.append(n)
    os.makedirs(os.path.join(out, "mmo", "revival"), exist_ok=True)
    with open(os.path.join(out, "mmo", "revival", "CoreClasses.as"), "w", encoding="utf-8") as f:
        f.write("// REVIVAL: names every class tools/gen_core.py took, so the compiler keeps them.\npackage mmo.revival\n{\n")
        f.write("".join(f"   import {n};\n" for n in names))
        f.write("\n   public class CoreClasses\n   {\n      public static const ALL:Array = [\n")
        f.write(",\n".join(f"         {n}" for n in names))
        f.write("\n      ];\n   }\n}\n")


def compile_loop(a, take, stub, empty, write, dropped) -> int:
    # Compile, and stub what the compiler rejects, until it compiles.
    seen_rounds: list[frozenset] = []
    emptied: set[str] = set()
    deovered: set[str] = set()
    for rnd in range(a.max_rounds):
        res = subprocess.run(["sh", os.path.join(ROOT, "rebuild", "build", "build-core.sh")], capture_output=True, text=True)
        errs = [(m.group(1), f"line {m.group(2)}: {m.group(3)}") for m in re.finditer(r"^(/\S+?\.as)\((\d+)\): col: \d+ (?:Syntax error|Error): (.*)$", res.stdout + res.stderr, re.M)]
        if res.returncode == 0 and not errs:
            print(f"round {rnd}: compiled")
            return 0
        bad = {}
        for path, msg in errs:
            rel = os.path.relpath(path, a.out)
            if rel.startswith(".."):
                continue
            bad.setdefault(rel[:-3].replace(os.sep, "."), msg)
        if not bad:
            print((res.stdout + res.stderr)[-3000:])
            return 1
        newly = [n for n in bad if n in take and n not in stub]
        if not newly and all(n in emptied for n in bad):
            print(f"round {rnd}: no progress")
            for n, m in list(bad.items())[:20]:
                print("  ", n, m)
            return 1
        seen_rounds.append(frozenset(bad))
        print(f"round {rnd}: {len(errs)} errors in {len(bad)} files; {len(newly)} become stubs")
        if not newly:
            for n, m in list(bad.items())[:15]:
                print("  ", n, m)
            # Stubs that still fail: first without "override" (a stub whose parent is a later
            # engine's empty shell, a FairyGUI GComponent …, overrides nothing: its methods stay, so
            # that the live modules' classes that extend it and override them still load), then empty.
            for n in bad:
                dest = os.path.join(a.out, *n.split(".")) + ".as"
                if n in stub and n not in deovered and re.search(r"\boverride\s", open(dest, encoding="utf-8").read()):
                    deovered.add(n)
                    text = open(dest, encoding="utf-8").read()
                    open(dest, "w", encoding="utf-8").write(re.sub(r"\boverride\s+", "", text))
                    continue
                if n in take or n in empty:
                    emptied.add(n)
                    dest = os.path.join(a.out, *n.split(".")) + ".as"
                    open(dest, "w", encoding="utf-8").write(empty_class(n))
            continue
        with open(os.path.join(a.out, "..", "core-stubbed.log"), "a", encoding="utf-8") as lf:
            for n in newly:
                lf.write(f"round {rnd}: {n}: {bad[n]}\n")
        for n in newly:
            stub.add(n)
            write(n, True)
    print("did not compile within the rounds allowed")
    return 1


if __name__ == "__main__":
    sys.exit(main())
