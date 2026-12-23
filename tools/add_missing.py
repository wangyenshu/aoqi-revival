#!/usr/bin/env python3
"""Add the files an automated boot asked for and did not find, as later copies.

The later service modules ask for companion files of theirs (…_res, …_ext) that the 2014
manifest does not name. This reads a boot's console (Ruffle's "Error during movie loading of
…"), asks the live CDN for each such file under aoqi.100bt.com/play/, and appends those it has to
tools/data/later.jsonl; then run tools/make_game_root.py.

  python3 tools/add_missing.py --console work/e2e/console.txt

With --services, the modules of the rebuilt service table (rebuild/src/interfaces/mmo/interfaces/
ServiceConfig.as) that game/ lacks are added the same way (but those rebuild/ makes): a 2014 module
the archive has no copy of is then there as its later copy, for when the game asks for it.
"""
import argparse, json, os, re, sys, time, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
CDN = "http://aoqi.100bt.com/play/"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--console", default=os.path.join(os.path.dirname(HERE), "work", "e2e", "console.txt"))
    ap.add_argument("--services", action="store_true")
    ap.add_argument("--requests", default=os.path.join(os.path.dirname(HERE), "work", "e2e", "requests.txt"),
                    help="the boot test's request log: its 404s under aoqi.100bt.com/play/ are tried too")
    ap.add_argument("--paths", help="a file of paths under play/ to try (one a line)")
    ap.add_argument("--why", help="the reason written for --paths")
    a = ap.parse_args()
    root = os.path.dirname(HERE)
    why = "asked for by a later service module (a companion file of it); no 2014 copy"
    if a.services:
        cfg = open(os.path.join(root, "rebuild", "src", "interfaces", "mmo", "interfaces", "ServiceConfig.as"), encoding="utf-8").read()
        built = set(re.findall(r"^build\s+\S+\s+\S+\s+(\S+)", open(os.path.join(root, "rebuild", "build", "build-swf.sh"), encoding="utf-8").read(), re.M))
        asked = sorted({m + ".swf" for m in re.findall(r'new ServiceInfo\("[^"]+",\s*[^,]+,\s*"[^"]*",\s*"([^"]+)"', cfg)
                        if m not in built and not os.path.exists(os.path.join(root, "game", "aoqi.100bt.com", "play", m + ".swf"))})
        why = "a module of the 2014 service table (the 2014 manifest names it, or the 2014 configuration starts it, or the live scene manager needs it); the 2014 copy is lost"
    elif a.paths:
        asked = sorted({l.strip() for l in open(a.paths, encoding="utf-8") if l.strip()})
        why = a.why or why
    else:
        text = open(a.console, encoding="utf-8").read()
        asked = {m.split("?")[0] for m in re.findall(r'Error during (?:movie|AVM2 sound) load(?:ing)? of "https?://aoqi\.100bt\.com/play/([^"]+)"', text)}
        if os.path.exists(a.requests):
            for line in open(a.requests, encoding="utf-8"):
                f = line.rstrip("\n").split("\t")
                if len(f) == 4 and f[2] == "404":
                    m = re.match(r"https?://aoqi\.100bt\.com/play/([^?]+\.swf)", f[3])
                    if m:
                        asked.add(m.group(1))
        asked = sorted(asked)
    later = os.path.join(HERE, "data", "later.jsonl")
    have = {json.loads(l)["path"] for l in open(later, encoding="utf-8") if l.strip()}
    todo = [p for p in asked if p and p not in have]

    def on_cdn(p: str) -> bool:
        # The CDN answers 503 (and drops connections) now and then: asked again before a file
        # counts as not there; only a 404 or 403 is believed at once.
        for attempt in range(5):
            try:
                req = urllib.request.Request(CDN + p, method="HEAD", headers={"User-Agent": "Mozilla/5.0 aoqi-revival archive"})
                with urllib.request.urlopen(req, timeout=20) as r:
                    return r.status == 200
            except urllib.error.HTTPError as e:
                if e.code in (403, 404):
                    return False
            except Exception:  # noqa: BLE001
                pass
            time.sleep(1 + 2 * attempt)
        return False

    with ThreadPoolExecutor(12) as ex:
        found = list(ex.map(on_cdn, todo))
    added = 0
    with open(later, "a", encoding="utf-8") as f:
        for p, ok in zip(todo, found):
            if ok:
                f.write(json.dumps({"path": p, "why": why}, ensure_ascii=False) + "\n")
                added += 1
            else:
                print("not on the CDN:", p)
    print(f"{len(asked)} files missing in the boot, {added} added as later copies")
    return 0


if __name__ == "__main__":
    sys.exit(main())
