#!/usr/bin/env python3
"""Write the names update 20 asked the CDN for (one "path<TAB>why" per line).

  python3 tools/gen_update20_candidates.py --out work/live/update20.txt

Three lists, each without the names game/FILES.jsonl already has:

  weekly  every numbered 周刊 issue 1–1500 (pages 1–3 and aoqiweeklyexchange), the ex issues
          1–300 (pages 1–2), pages 4–15 of issues 128–139, and the rolling 奥奇周刊 of the
          later configuration (weekly/weeklyres/aoqiweekly_container, aoqiweekly_res0–6) with the
          weekly module's companion files;
  hero    英雄岛 (the fairy system): fairyfb/fairyfb0–120 (the 副本's battle backgrounds,
          fightBgId), fairyicon/fairyicon0–2500 (the heroes), fairy/petexchange/
          petexchange_res0–60 and petexchangeinfo0–120, and the modules fairy/fairyservice
          names that game/ lacks;
  gaps    every numbered series of game/ with three files or more: the numbers missing inside
          it when it is at least a fifth full, and a few after its last (5 to 50).

Ask with tools/fasthead.py and download with tools/fastfetch.py (docs/ARCHIVE.md, update 20).
"""
import argparse
import collections
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SERIES = re.compile(r"^(.*?)(\d+)([^/\d]*\.\w+)$")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--game", default=os.path.join(ROOT, "game"))
    a = ap.parse_args()
    paths = [json.loads(l)["path"] for l in open(os.path.join(a.game, "FILES.jsonl"), encoding="utf-8")]
    have = {p.replace("aoqi.100bt.com/play/", "") for p in paths}
    out: dict[str, str] = {}

    def add(p: str, why: str) -> None:
        if p not in have and p not in out:
            out[p] = why

    for n in range(1, 1501):
        for pg in (1, 2, 3):
            add(f"weekly/weekly{n}/aoqiweekly{n}_{pg}.swf", "weekly")
        add(f"weekly/weekly{n}/aoqiweeklyexchange.swf", "weekly")
    for n in range(1, 301):
        for pg in (1, 2):
            add(f"weekly/weekly{n}ex/aoqiweekly{n}ex_{pg}.swf", "weekly")
    for n in range(128, 140):
        for pg in range(4, 16):
            add(f"weekly/weekly{n}/aoqiweekly{n}_{pg}.swf", "weekly")
    for p in ["aoqiweekly_container", "aoqiweekly_res"] + [f"aoqiweekly_res{i}" for i in range(7)]:
        add(f"weekly/weeklyres/{p}.swf", "weekly")
    for p in ["weekly_hud", "weekly_hud_res", "weekly_res", "weekly_res2", "weeklyres", "weeklyservice", "weeklypanel", "weekly_container"]:
        add(f"weekly/{p}.swf", "weekly")

    for n in range(121):
        add(f"fairyfb/fairyfb{n}.swf", "hero")
    for n in range(2501):
        add(f"fairyicon/fairyicon{n}.swf", "hero")
    for n in range(61):
        add(f"fairy/petexchange/petexchange_res{n}.swf", "hero")
    for n in range(121):
        add(f"fairy/petexchange/petexchangeinfo{n}.swf", "hero")
    for p in ["fairyfb/fairyfb", "fairyicon/fairyicon", "fairy/petexchange/petexchange_res", "fairy/petexchange/petexchangeinfo",
              "fairy/teach/fairyteach", "fairy/teach/fairyteach_res", "fairy/fbentrance/entrancebg2", "fairybattle/fairybattleffect2",
              "fairy/main/fairymainpanel_res", "fairy/egg/getegg_res", "fairyconfig/fairyconfig2", "fairy/helpbook/helpbook",
              "fairy/dailyprize/dailyprize", "fairy/shop/fairyshop_res"]:
        add(p + ".swf", "hero")

    series = collections.defaultdict(set)
    for p in have:
        if "%3F" in p:
            continue
        m = SERIES.match(p)
        if m:
            series[(m.group(1), m.group(3))].add(int(m.group(2)))
    for (pre, suf), nums in sorted(series.items()):
        if len(nums) < 3:
            continue
        lo, hi = min(nums), max(nums)
        if hi - lo + 1 > 20000:
            continue
        inside = [n for n in range(lo, hi + 1) if n not in nums] if len(nums) / (hi - lo + 1) >= 0.2 else []
        for n in inside + list(range(hi + 1, hi + 1 + max(5, min(50, len(nums) // 4)))):
            add(f"{pre}{n}{suf}", "gap")

    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    with open(a.out, "w", encoding="utf-8") as f:
        for p, why in out.items():
            f.write(f"{p}\t{why}\n")
    print(f"{len(out)} names into {a.out}: {dict(collections.Counter(out.values()))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
