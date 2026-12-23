#!/usr/bin/env python3
"""What the surviving 2014 modules need from the lost libraries.

Reads the ABC of every SWF given (no decompiling), and lists the classes of the
library packages each one names (multinames in packages mmo.interfaces*,
mmo.common*, mmo.framework*, mmo.socketserver*, mmo.materialdata*, mmo.ui*,
mmo.loader* …) and the property names used on them. The rebuilt libraries
must define those classes.

  python3 tools/api_surface.py --game game --out work/api-surface.json [--only fairy/,baseservice/]
"""
from __future__ import annotations

import argparse
import collections
import json
import os
import struct
import sys
import zlib

LIB_PREFIXES = ("mmo.interfaces", "mmo.common", "mmo.framework", "mmo.socketserver", "mmo.materialdata",
                "mmo.ui", "mmo.loader", "mmo.config", "mmo.util", "mmo.play", "mmo.avatar", "mmo.material", "fl.")


def u30(b: bytes, p: int) -> tuple[int, int]:
    r = 0
    for i in range(5):
        x = b[p]
        p += 1
        r |= (x & 0x7F) << (7 * i)
        if not x & 0x80:
            break
    return r, p


def abc_names(abc: bytes) -> tuple[set[tuple[str, str]], set[tuple[str, str]]]:
    """(namespace, name) of the QNames, and the candidates of the Multinames (one per namespace
    of the set: only one of them is the class meant), in one ABC block."""
    p = 4
    n, p = u30(abc, p)
    for _ in range(max(0, n - 1)):
        _, p = u30(abc, p)
    n, p = u30(abc, p)
    for _ in range(max(0, n - 1)):
        _, p = u30(abc, p)
    n, p = u30(abc, p)
    p += 8 * max(0, n - 1)
    n, p = u30(abc, p)
    strings = [""]
    for _ in range(max(0, n - 1)):
        l, p = u30(abc, p)
        strings.append(abc[p:p + l].decode("utf-8", "replace"))
        p += l
    n, p = u30(abc, p)
    nss = [""]
    for _ in range(max(0, n - 1)):
        p += 1
        s, p = u30(abc, p)
        nss.append(strings[s])
    n, p = u30(abc, p)
    nssets = [[]]
    for _ in range(max(0, n - 1)):
        c, p = u30(abc, p)
        st = []
        for _ in range(c):
            x, p = u30(abc, p)
            st.append(nss[x])
        nssets.append(st)
    n, p = u30(abc, p)
    out = set()
    multi = set()
    for _ in range(max(0, n - 1)):
        k = abc[p]
        p += 1
        if k in (0x07, 0x0D):
            ns, p = u30(abc, p)
            nm, p = u30(abc, p)
            out.add((nss[ns], strings[nm]))
        elif k in (0x0F, 0x10):
            nm, p = u30(abc, p)
            out.add(("*", strings[nm]))
        elif k in (0x11, 0x12):
            pass
        elif k in (0x09, 0x0E):
            nm, p = u30(abc, p)
            st, p = u30(abc, p)
            for ns in nssets[st]:
                multi.add((ns, strings[nm]))
        elif k in (0x1B, 0x1C):
            _, p = u30(abc, p)
        elif k == 0x1D:
            _, p = u30(abc, p)
            c, p = u30(abc, p)
            for _ in range(c):
                _, p = u30(abc, p)
        else:
            break
    return out, multi


def swf_abcs(data: bytes) -> list[bytes]:
    if data[:3] == b"CWS":
        body = zlib.decompress(data[8:])
    elif data[:3] == b"FWS":
        body = data[8:]
    else:
        return []
    nbits = body[0] >> 3
    p = (5 + 4 * nbits + 7) // 8 + 4
    out = []
    while p + 2 <= len(body):
        h = struct.unpack("<H", body[p:p + 2])[0]
        p += 2
        t, l = h >> 6, h & 63
        if l == 63:
            l = struct.unpack("<I", body[p:p + 4])[0]
            p += 4
        if t == 82:
            q = p + 4
            q = body.index(b"\0", q) + 1
            out.append(body[q:p + l])
        elif t == 72:
            out.append(body[p:p + l])
        p += l
    return out


def swf_class_names(data: bytes) -> set[str]:
    """Classes a SWF defines itself: the names of its DoABC2 blocks (Flash CS names each one after
    its class, "mmo/x/Y" or "mmo.x:Y") and its SymbolClass names."""
    if data[:3] == b"CWS":
        body = zlib.decompress(data[8:])
    elif data[:3] == b"FWS":
        body = data[8:]
    else:
        return set()
    nbits = body[0] >> 3
    p = (5 + 4 * nbits + 7) // 8 + 4
    out = set()
    while p + 2 <= len(body):
        h = struct.unpack("<H", body[p:p + 2])[0]
        p += 2
        t, l = h >> 6, h & 63
        if l == 63:
            l = struct.unpack("<I", body[p:p + 4])[0]
            p += 4
        if t == 82:
            e = body.index(b"\0", p + 4)
            out.add(body[p + 4:e].decode("utf-8", "replace").replace("/", ".").replace(":", "."))
        elif t == 76:
            q = p + 2
            for _ in range(struct.unpack("<H", body[p:p + 2])[0]):
                q += 2
                e = body.index(b"\0", q)
                out.add(body[q:e].decode("utf-8", "replace"))
                q = e + 1
        p += l
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--game", default="game")
    ap.add_argument("--out", default="work/api-surface.json")
    ap.add_argument("--only", default="", help="comma-separated path prefixes under aoqi.100bt.com/play/")
    ap.add_argument("--include-later", action="store_true", help="also the later copies game/ uses (origin later)")
    ap.add_argument("--known", help="file of class names that exist (one a line): a name of a Multiname counts only if it is one")
    a = ap.parse_args()
    rows = [json.loads(l) for l in open(os.path.join(a.game, "FILES.jsonl"), encoding="utf-8") if l.strip()]
    only = [x for x in a.only.split(",") if x]
    classes: dict[str, set[str]] = collections.defaultdict(set)
    users: dict[str, set[str]] = collections.defaultdict(set)
    known = set(open(a.known, encoding="utf-8").read().split()) if a.known else set()
    defined: set[str] = set()
    scanned = 0
    for r in rows:
        if (r["origin"] == "later" and not a.include_later) or not r["path"].endswith(".swf") or "%3F" in r["path"]:
            continue
        rel = r["path"].split("/play/", 1)[-1]
        if only and not rel.startswith(tuple(only)):
            continue
        try:
            abcs = swf_abcs(open(os.path.join(a.game, r["path"]), "rb").read())
        except Exception:  # noqa: BLE001
            continue
        if not abcs:
            continue
        scanned += 1
        for abc in abcs:
            try:
                names, multi = abc_names(abc)
            except Exception:  # noqa: BLE001
                continue
            # The module's own classes: the QNames of its DoABC's names ("a/b/C" -> a.b.C) count as its.
            for ns, nm in names | multi:
                if ns.startswith(LIB_PREFIXES) and ":" not in ns and nm and nm[0].isupper():
                    full = f"{ns}.{nm}"
                    if (ns, nm) in names or full in known:
                        users[full].add(rel)
        for abc_name in swf_class_names(open(os.path.join(a.game, r["path"]), "rb").read()):
            defined.add(abc_name)
    for k in list(users):
        if k in defined:
            del users[k]
    for k, v in users.items():
        classes[k.rsplit(".", 1)[0]].add(k.rsplit(".", 1)[1])
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    json.dump({"scanned": scanned, "classes": {k: len(v) for k, v in sorted(users.items(), key=lambda x: -len(x[1]))},
               "users": {k: sorted(v)[:20] for k, v in users.items()}}, open(a.out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"{scanned} modules with code; {len(users)} library classes named, in {len(classes)} packages -> {a.out}")
    for pkg, cs in sorted(classes.items(), key=lambda x: -len(x[1]))[:15]:
        print(f"  {pkg:40s} {len(cs)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
