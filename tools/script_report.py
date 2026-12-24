#!/usr/bin/env python3
"""What the scenes' scripts asked the server and where they failed, from a scene visit's console
(server/test/e2e/scenes2014.mjs → console.txt): per request (extension.command) the scenes that
sent it, whether the server answered it with more than its default, and the events whose handler
threw (often an answer without the fields the script reads); per scene script, its errors.

    script_report.py <console.txt> [--json out.json]
"""
import argparse
import collections
import json
import re


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("console")
    ap.add_argument("--json")
    a = ap.parse_args()
    scene = "(boot)"
    unhandled = collections.defaultdict(set)
    threw = collections.defaultdict(lambda: collections.Counter())
    scripts = collections.defaultdict(set)
    for line in open(a.console, encoding="utf-8", errors="replace"):
        m = re.search(r"scene open: (\S+)", line)
        if m:
            scene = m.group(1)
            continue
        m = re.search(r"sfs2014: unhandled (\S+?)\.(\S+)", line)
        if m:
            unhandled[f"{m.group(1)}.{m.group(2)}"].add(scene)
            continue
        m = re.search(r'Error dispatching event "([0-9_A-Za-z]+)": (\w+Error): (.*?)(?: \(accessing field: (\w+)\))?$', line.strip())
        if m and re.match(r"\d+_", m.group(1)):
            threw[m.group(1)][(m.group(4) or m.group(3))[:60]] += 1
            continue
        m = re.search(r"scene script (\S+): (.*)$", line)
        if m:
            scripts[m.group(1)].add(m.group(2)[:100])
    out = {
        "unhandled": {k: sorted(v) for k, v in sorted(unhandled.items())},
        "threw": {k: dict(v) for k, v in sorted(threw.items())},
        "scripts": {k: sorted(v) for k, v in sorted(scripts.items())},
    }
    print(f"{len(unhandled)} requests not answered, {len(threw)} answers a script could not read, {len(scripts)} scripts with errors")
    for k, v in out["unhandled"].items():
        cmd = k.split(".")[-1]
        print(f"  {k:55} {len(v):3} scenes  {'THREW ' + ','.join(out['threw'].get(cmd, {})) if cmd in out['threw'] else ''}")
    if a.json:
        json.dump(out, open(a.json, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
