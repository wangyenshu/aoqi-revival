#!/usr/bin/env python3
"""List the folders and files the 2014 client names that game/ lacks.

  python3 tools/audit_folders2014.py [--game game] [--before 2015-01-01] [--out work/live/audit2014.txt]

The names come from the 2014 manifest (versiondata.swf?20140930) and from the string tables of
every file of game/ uploaded before --before (and the Wayback captures): each SWF's ActionScript
constant pool (DoABC) and the text it embeds (DefineBinaryData: the configuration's XML), whole
strings and attribute values only, so that the bytes of compressed pictures make no names. A name
without an extension is a SWF (every file of game/ is). Names under a folder game/ has are
checked as they are; a folder game/ lacks is reported with the names that point into it.

Writes the missing names (path<TAB>where it was named) for tools/fasthead.py.
"""
import argparse
import collections
import json
import lzma
import os
import re
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
PLAY = "aoqi.100bt.com/play/"
NAME = re.compile(r"^[a-z][a-z0-9_]{1,40}(?:/[A-Za-z0-9_\-]{1,80}){1,6}(?:\.(swf|xml|mp3|png|jpg))?$")
ATTR = re.compile(r'="([a-z][a-z0-9_]{1,40}(?:/[A-Za-z0-9_\-]{1,80}){1,6}(?:\.(?:swf|xml|mp3|png|jpg))?)"')
NOT_FOLDERS = {"mmo", "flash", "fl", "mx", "com", "org", "net", "http", "https", "www", "adobe", "ns", "xmp",
               "rdf", "purl", "dc", "xap", "photoshop", "tiff", "exif", "iptc", "illustrator", "pdf", "application",
               "image", "text", "video", "audio", "e", "vstsworkspace", "dev", "source", "frameworks", "projects",
               "builtin", "as3", "ed", "file", "temp", "tmp", "users", "documents"}


def swf_body(data: bytes) -> bytes:
    if data[:3] == b"CWS":
        if data[4:8] == b"\0\0\0\0":  # three files of 2014 say CWS, give a size of 0 and are not compressed
            return data[8:]
        return zlib.decompressobj().decompress(data[8:])
    if data[:3] == b"ZWS":
        return lzma.LZMADecompressor(lzma.FORMAT_RAW, filters=[{"id": lzma.FILTER_LZMA1, "dict_size": 1 << 24,
                                                                  "lc": 3, "lp": 0, "pb": 2}]).decompress(data[17:])
    return data[8:]


def tags(body: bytes):
    nbits = body[0] >> 3
    i = (5 + 4 * nbits + 7) // 8 + 4
    while i + 2 <= len(body):
        h = struct.unpack_from("<H", body, i)[0]
        i += 2
        code, ln = h >> 6, h & 0x3F
        if ln == 0x3F:
            ln = struct.unpack_from("<I", body, i)[0]
            i += 4
        yield code, body[i:i + ln]
        i += ln


def u30(b: bytes, i: int):
    v = s = 0
    while True:
        c = b[i]
        i += 1
        v |= (c & 0x7F) << s
        s += 7
        if not c & 0x80 or s >= 35:
            return v, i


def abc_strings(abc: bytes):
    i = 4  # minor, major
    n, i = u30(abc, i)
    for _ in range(max(0, n - 1)):
        _, i = u30(abc, i)
    n, i = u30(abc, i)
    for _ in range(max(0, n - 1)):
        _, i = u30(abc, i)
    n, i = u30(abc, i)
    i += 8 * max(0, n - 1)
    n, i = u30(abc, i)
    for _ in range(max(0, n - 1)):
        ln, i = u30(abc, i)
        yield abc[i:i + ln].decode("utf-8", "replace")
        i += ln


def strings_of(data: bytes):
    body = swf_body(data)
    for code, t in tags(body):
        if code == 82:  # DoABC: flags, name, abc
            j = t.index(b"\0", 4) + 1
            try:
                yield from abc_strings(t[j:])
            except (IndexError, ValueError):
                pass
        elif code == 72:
            try:
                yield from abc_strings(t)
            except (IndexError, ValueError):
                pass
        elif code == 87:  # DefineBinaryData: id, reserved, data
            text = t[6:].decode("utf-8", "ignore")
            if "<" in text[:200]:
                yield from ATTR.findall(text)


def norm(name: str) -> str | None:
    name = name.strip().lstrip("/")
    if not NAME.match(name):
        return None
    top = name.split("/")[0]
    if top in NOT_FOLDERS:
        return None
    return name if "." in name.rsplit("/", 1)[-1] else name + ".swf"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--game", default=os.path.join(ROOT, "game"))
    ap.add_argument("--before", default="2015-01-01")
    ap.add_argument("--out")
    a = ap.parse_args()
    rows = [json.loads(l) for l in open(os.path.join(a.game, "FILES.jsonl"), encoding="utf-8")]
    have = {r["path"][len(PLAY):] for r in rows if r["path"].startswith(PLAY)}
    have_noq = {re.sub(r"%3F.*$", "", p) for p in have}
    dirs = {p.rsplit("/", 1)[0] for p in have_noq if "/" in p}
    dirs |= {d.rsplit("/", i)[0] for d in list(dirs) for i in range(1, d.count("/") + 1)}
    named: dict[str, set] = collections.defaultdict(set)

    sys.path.insert(0, HERE)
    import live_archive  # noqa: E402
    from pathlib import Path
    manifest = os.path.join(a.game, PLAY, "versiondata.swf%3F20140930")
    for n in live_archive.manifest_entries(Path(manifest)):
        p = norm(n)
        if p:
            named[p].add("versiondata.swf?20140930")

    srcs = [r for r in rows if r["path"].startswith(PLAY) and r["path"].endswith((".swf", ".swf%3F" + r["path"].rsplit("%3F", 1)[-1]))
            and (r.get("origin") == "capture" or (r.get("lm") or "9") < a.before)]
    for r in srcs:
        try:
            data = open(os.path.join(a.game, r["path"]), "rb").read()
            for s in strings_of(data):
                p = norm(s)
                if p:
                    named[p].add(r["path"][len(PLAY):])
        except Exception as e:  # noqa: BLE001
            print(f"  ! {r['path']}: {e}", file=sys.stderr)

    missing = {p: src for p, src in named.items() if p not in have_noq}
    in_dirs = {p: s for p, s in missing.items() if p.rsplit("/", 1)[0] in dirs}
    new_dirs = collections.defaultdict(list)
    for p in missing:
        d = p.rsplit("/", 1)[0]
        if d not in dirs:
            new_dirs[d].append(p)
    print(f"{len(srcs)} files of 2014 read; {len(named)} names; {len(missing)} not in game/: "
          f"{len(in_dirs)} under folders game/ has, {len(missing) - len(in_dirs)} under {len(new_dirs)} folders it lacks")
    for d, ps in sorted(new_dirs.items(), key=lambda kv: -len(kv[1]))[:60]:
        ex = sorted(missing[ps[0]])[0]
        print(f"  {d}/  {len(ps)}  e.g. {ps[0].rsplit('/', 1)[-1]} (named in {ex})")
    if a.out:
        os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
        with open(a.out, "w", encoding="utf-8") as f:
            for p in sorted(missing):
                f.write(f"{p}\t{sorted(missing[p])[0]}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
