#!/usr/bin/env python3
"""The table of the 2014 boot services for docs/FEATURES.md, from an automated boot's console.

  npm run e2e -- --login --seconds 120 --query "verbose=1&bootwait=400"
  python3 tools/boot_report.py --console work/e2e/console.txt > work/features-services.md

Each service the 2014 configuration starts (config.swf?140929 <service>, <concurrentservice>,
<sceneInitService>), its module (the rebuilt service table), where its file comes from
(game/FILES.jsonl) and what the boot logged for it (play/BootLoader.as).
"""
import argparse, collections, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
REBUILT = ("material/materialservice", "material/avatarservice")
NAMES = {"service": "`<service>` (one after another)", "concurrentservice": "`<concurrentservice>` (together)",
         "sceneInitService": "`<sceneInitService>` (before the first room)"}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--console", default=os.path.join(ROOT, "work", "e2e", "console.txt"))
    ap.add_argument("--config", default=os.path.join(ROOT, "game", "aoqi.100bt.com", "play", "config", "config.swf%3F140929"))
    ap.add_argument("--config-xml", help="the configuration's XML, if already extracted")
    a = ap.parse_args()
    if a.config_xml:
        cfg = open(a.config_xml, encoding="utf-8-sig").read()
    else:
        import zlib, struct
        d = open(a.config, "rb").read()
        b = zlib.decompress(d[8:]) if d[:3] == b"CWS" else d[8:]
        cfg = next(x for x in (m.decode("utf-8", "replace") for m in re.findall(rb"<config>.*?</config>", b, re.S)) if "<init>" in x)
    init = re.search(r"<init>(.*?)</init>", cfg, re.S).group(1)
    sc = open(os.path.join(ROOT, "rebuild", "src", "interfaces", "mmo", "interfaces", "ServiceConfig.as"), encoding="utf-8").read()
    rows = {m.group(1): m.group(2) for m in re.finditer(r'new ServiceInfo\("([^"]+)",[^,]+,"[^"]+","([^"]*)"', sc)}
    files = {}
    for l in open(os.path.join(ROOT, "game", "FILES.jsonl"), encoding="utf-8"):
        r = json.loads(l)
        files[r["path"].split("/play/", 1)[-1]] = r
    con = open(a.console, encoding="utf-8").read()
    reason = {}
    for m in re.finditer(r"\[aoqi boot\] \w+ (\w+) passed over: ([^\n]+)", con):
        reason[m.group(1)] = m.group(2).strip()
    for m in re.finditer(r"\[aoqi boot\] (\w+)\.init threw: ([^\n]+)", con):
        reason[m.group(1)] = "init threw: " + m.group(2)[:90]
    # Passed over at first (its module was still downloading), started when it came.
    late = set(re.findall(r"\[aoqi boot\] (\w+) came late; started", con))
    cnt = collections.Counter()
    out = []
    for tag in ("service", "concurrentservice", "sceneInitService"):
        ids = re.findall(r'<i s="([^"]+)"', re.search(rf"<{tag}>(.*?)</{tag}>", init, re.S).group(1))
        out.append(f"\n### {NAMES[tag]}\n\n| Service | Module | Its file | Boot now |\n| --- | --- | --- | --- |")
        for sid in ids:
            swf = rows.get(sid)
            if swf == "":
                src = "stand-in (no module, `tools/data/standin-services.txt`)"
            elif not swf:
                src = "not in the live table"
            elif swf.startswith(REBUILT):
                src = "rebuilt (live classes)"
            else:
                r = files.get(swf + ".swf")
                src = "missing" if not r else ("2014" if r["origin"] == "era" else "later") + (f" {(r.get('lm') or '')[:7]}" if r.get("lm") else "")
            why = reason.get(sid)
            if why is not None and "not ready" in why and sid in late:
                state, kind = "started late (its module came after the boot went on)", "late"
            elif why is None:
                state, kind = "ready", "ready"
            elif "not ready" in why:
                state, kind = "waits (no answer it reads yet)", "waits"
            else:
                state, kind = why.replace("|", "/"), "error"
            cnt[kind] += 1
            out.append(f"| {sid} | `{swf or '—'}` | {src} | {state} |")
    print("\n".join(out))
    print(dict(cnt), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
