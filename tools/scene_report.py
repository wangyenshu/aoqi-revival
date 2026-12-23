#!/usr/bin/env python3
"""The table of the 2014 scenes for docs/FEATURES.md, from a visit of every scene.

  node server/test/e2e/scenes2014.mjs            (work/e2e-scenes/results.json)
  python3 tools/scene_report.py > work/features-scenes.md

Each scene of the 2014 configuration (dist/scenes.json, from config.swf?140929): whether its file
survives and whether it opened; for one that did not, the first error the page logged.
"""
import argparse, collections, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


def why(errors: list[str]) -> str:
    for e in errors:
        if re.search(r"loader_res|ioError|onlineLimitMinute|_res\.swf|HttpNotOk|NewActivityConfigReader", e):
            continue  # the lost loading pictures, the anti-addiction timer, the activity reader every scene hits: not the scene's
        m = re.search(r"(Error(?: #\d+)?: [^|]+?)(?: \(accessing|\s+at |\s*\||$)", e)
        if m:
            return m.group(1).replace("|", "/").strip()[:110]
    return ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--results", action="append", help="results.json of a visit; several: a later one overrides an earlier one (a visit again of some scenes)")
    ap.add_argument("--scenes", default=os.path.join(ROOT, "dist", "scenes.json"))
    a = ap.parse_args()
    scenes = json.load(open(a.scenes, encoding="utf-8"))
    results = {}
    for f in a.results or [os.path.join(ROOT, "work", "e2e-scenes", "results.json")]:
        results.update({r["nm"]: r for r in json.load(open(f, encoding="utf-8"))})
    cnt = collections.Counter()
    rows = []
    for sc in scenes:
        r = results.get(sc["nm"])
        if not sc["have"]:
            state = "lost (no file)"
        elif r is None:
            state = "not visited"
        elif r["result"].startswith("open"):
            state = r["result"].replace("open as", "opens as")
            state = "opens" if state == "open" else state
        else:
            state = ("does not open" if r["result"] == "fail" else "not open after its wait") + (f": {why(r['errors'])}" if why(r["errors"]) else "")
        cnt[state.split(":")[0].split(" as")[0]] += 1
        rows.append(f"| {sc['desc'] or '—'} | `{sc['nm']}` | {state} |")
    print("| Scene | Name | Now |\n| --- | --- | --- |")
    print("\n".join(rows))
    print(dict(cnt), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
