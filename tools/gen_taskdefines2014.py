#!/usr/bin/env python3
"""The quest list of 2012–2014 (task/taskdefines.swf) and the server's table of the same quests.

The 2014 quest list is lost; the live one (task/taskdefines.swf, 2026) lists every quest since 2010,
numbered in the order they came out. The quests of 2012–2014 are those up to 599 (火火的英雄师父 and
危机！魔兽解封！ of December 2014; 600, 沉睡的伙伴辰辰, brought 辰辰, a 精灵 of January 2015), and
their 2014 files survive up to that number (taskpanelres/tp599, taskpanelbg/…599). This keeps those,
with the newbie quests 0 and 1 of 2012: the live list has their rewrites of 2016 (taskext/
task0ver20160527 …), and the scripts of 2012–2014 are lost (the CDN's taskext/task0.swf, task1.swf are
copies of 2016). This game's own scripts (REBUILT, rebuild/src/task0of2012, task1of2012) play the
quest of the 2012 walkthrough (aoqi.100bt.com/gonglue/22580.html): quest 0 (新手任务（前）) has steps
1–2 in petcentercopy (乐飞, the first 精灵), its end shows its tip of 2014 (tasktips/tasktips0:
林林奇, to itemshopcopy); quest 1 (新手任务) has steps 1–7: 1 itemshopcopy (林林奇's 精灵球), 2
petcentercopy (乐飞's catching lesson), 3–4 formationcentercopy (格兰特's 战术 and practice fight), 5–7
hospitalcopy (to the 精灵医院, the 魔术之泉, 小迈). The 2014 configuration places these NPCs in those
copies of the scenes (乐飞 4, 林林奇 2, 格兰特 5, 乐乐 3).

Writes rebuild/gen/taskdefines/ (the module's sources, built by build-swf.sh as task/taskdefines)
and server/src/game/sfs2014/data/tasks2014.json ({id: {name, auto, pre, steps, end, types}}).

  python3 tools/gen_taskdefines2014.py --src <decompiled live task/taskdefines.swf>
"""
from __future__ import annotations

import argparse
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
LAST_2014 = 599

# The newbie quests of 2012 (this game's taskext/task0.swf, task1.swf): their steps (all the client's,
# type 11) and the scenes their scripts run in.
OLD_NEWBIE_DEFINES = {
    0: [(1, 11, 0), (2, 11, 1)],
    1: [(1, 11, 0), (2, 11, 0), (3, 11, 0), (4, 11, 0), (5, 11, 0), (6, 11, 0), (7, 11, 1)],
}
# Their scene entries: (script id, quests it runs for, whether it also opens them).
OLD_NEWBIE_TE = {
    "petcentercopy": [(0, "0", True), (1, "1", False)],
    "itemshopcopy": [(1, "1", False)],
    "formationcentercopy": [(1, "1", False)],
    "hospitalcopy": [(1, "1", False)],
}
# The quest panel of before 2018 (taskpanel/taskpanel: 奥奇故事) lists under 传说之旅 the places of
# its config's <detailTasks> (<task desc> places, <title desc> quest series), each place's name
# drawn from its own picture of names in that order (mmo.taskpanel.ChooseFont, frames 1–19). The live
# list has no <detailTasks> any more (the later panel reads the chapters of pconfig); they are made
# again from pconfig's series of quests up to 599, each set to the panel's place (RECONSTRUCTED).
PANEL_PLACES = ["精灵乐园", "清涧森林", "宝石群岛", "雷霆大陆", "冰火之山", "无尽沙漠", "心之圣域", "奇迹之地", "召唤师大陆",
                "隐世灵界", "天际尽头", "万灵世界", "竞技空间", "奥奇城", "小诺的故事", "阿修的故事", "小天的故事", "阿瑞的故事", "小炎的故事"]
# pconfig's (area, scene or "*", series or "*") -> the panel's place; the first match wins.
PANEL_PLACE_OF = [
    ("*", "*", "第五个伙伴阿瑞", "阿瑞的故事"), ("*", "*", "初遇小诺阿修", "小诺的故事"), ("*", "*", "寻找蓝龙", "阿修的故事"),
    ("*", "*", "未来之王小天", "小天的故事"), ("*", "*", "神秘少年小炎", "小炎的故事"),
    ("青涧森林", "*", "*", "清涧森林"), ("宝石群岛", "*", "*", "宝石群岛"), ("雷霆大陆", "*", "*", "雷霆大陆"),
    ("冰火迷城", "失落之地", "*", "无尽沙漠"), ("冰火迷城", "*", "*", "冰火之山"), ("灵界圣域", "隐世界门", "*", "隐世灵界"),
    ("灵界圣域", "*", "*", "心之圣域"), ("奇迹之地", "*", "*", "奇迹之地"), ("召唤师大陆", "*", "*", "召唤师大陆"),
    ("天际尽头", "*", "*", "天际尽头"), ("万灵世界", "*", "*", "万灵世界"), ("竞技空间", "*", "*", "竞技空间"),
    ("精灵乐园", "*", "*", "精灵乐园"), ("*", "*", "*", "奥奇城"),
]
# 本周热点 (the panel's hot quests, <hotTask>): the newest series of late 2014; the panel offers the
# step of each that can be done (it goes back through a quest's earlier ones).
HOT_TASKS = [599, 589, 584, 580, 581]

# The tip the quest service shows when quest 0 ends (its key: the quest's number): its own of 2014.
NEWBIE_TIPS = {"0": ("tasktips/tasktips0", "mmo.task0.TaskTipsEnd")}


def task_of(key: str) -> int:
    return int(key.split("_")[0])


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True, help="the FFDec export of the live task/taskdefines.swf (scripts/, binaryData/)")
    ap.add_argument("--scenenames", nargs="*", default=[
        os.path.join(ROOT, "rebuild", "gen", "core", "mmo", "interfaces", "scene", "SceneNames.as"),
        os.path.join(ROOT, "..", "dec", "v26", "library_interfaces.swf", "scripts", "mmo", "interfaces", "scene", "SceneNames.as")],
        help="SceneNames.as files to resolve scene constants (the 2014 core's first)")
    ap.add_argument("--out", default=os.path.join(ROOT, "rebuild", "gen", "taskdefines"))
    ap.add_argument("--table", default=os.path.join(ROOT, "server", "src", "game", "sfs2014", "data", "tasks2014.json"))
    a = ap.parse_args()
    pkg = os.path.join(a.src, "scripts", "mmo", "taskdefines")
    text = open(os.path.join(pkg, "TaskDefines.as"), encoding="utf-8").read()

    defines = re.findall(r'^\s*"(\d+)_(\d+)":new TaskDefine\(([^)]*)\),?\s*$', text, re.M)
    starters = re.findall(r'^\s*"(\d+)":new TaskStarter\((.*)\),?\s*$', text, re.M)
    keep_def = [(int(t), int(s), args) for t, s, args in defines if int(t) <= LAST_2014 and int(t) not in OLD_NEWBIE_DEFINES]
    for t, steps in OLD_NEWBIE_DEFINES.items():
        keep_def.append((t, 0, f'{t},0,0,0,"{",".join(str(s) for s, _, _ in steps)}"'))
        for s, typ, end in steps:
            keep_def.append((t, s, f'{t},{s},{typ},{end},""'))
    keep_def.sort(key=lambda x: (x[0], x[1]))
    keep_start = [(int(t), args) for t, args in starters if int(t) <= LAST_2014]
    # The live list has switched most of these quests off since (TaskStarter.state 0, OFFLINE); in
    # 2014 they were being played, and every script they use is in the game files: all are on.
    on = re.compile(r'^(\d+,"[^"]*",\d+,\d+,)0,')
    keep_start = [(t, on.sub(r"\g<1>1,", args)) for t, args in keep_start]
    chapter0 = re.compile(r'^(\d+,"[^"]*",\d+,)0,')

    def xml_of(name: str) -> str:
        p = [f for f in os.listdir(os.path.join(a.src, "binaryData")) if f.endswith(name)][0]
        return open(os.path.join(a.src, "binaryData", p), encoding="utf-8-sig").read()

    config = xml_of("TaskDefines__xmlClass.bin")
    # Scene quest scripts: the <te> of quests up to 599, with the old newbie scripts for 0 and 1.
    def keep_te(m: re.Match) -> str:
        found = re.search(r'\bid="(\d+)"', m.group(0)) or re.search(r'taskId="(\d+)', m.group(0))
        tid = int(found.group(1)) if found else 0
        return m.group(0) if tid <= LAST_2014 and tid not in OLD_NEWBIE_DEFINES else ""
    config = re.sub(r'<te [^>]*>\s*</te>|<te [^>]*/>', keep_te, config)
    for sc, entries in OLD_NEWBIE_TE.items():
        tes = "".join(f'\n            <te id="{i}" file="taskext/task{i}" cls="mmo.task{i}.Task{i}Service" taskId="{ids}"'
                      + (f' starterId="{ids}"' if start else "") + "></te>" for i, ids, start in entries)
        if f'<s nm="{sc}">' in config:
            config = config.replace(f'<s nm="{sc}">', f'<s nm="{sc}">{tes}', 1)
        else:
            config = config.replace("<scene>", f'<scene>\n        <s nm="{sc}">{tes}\n        </s>', 1)
    config = re.sub(r'<s nm="[^"]*">\s*</s>\s*', "", config)
    # The quests the panel recommends: those of 2012–2014 only (the live one, 601, is of 2015).
    config = re.sub(r"<recommendedTask>([^<]*)</recommendedTask>", lambda m: "<recommendedTask>" + ",".join(
        x.strip() for x in m.group(1).split(",") if x.strip().isdigit() and int(x) <= LAST_2014) + "</recommendedTask>", config)
    # The task panel's chapters: groups of quests up to 599.
    pconfig = xml_of("TaskDefines__xmlClass1.bin")
    def keep_group(m: re.Match) -> str:
        ids = [i for i in m.group(2).split(",") if i.strip() and int(i) <= LAST_2014]
        return f'{m.group(1)}{",".join(ids)}{m.group(3)}' if ids else ""
    pconfig = re.sub(r'(<group [^>]*taskIds=")([^"]*)("[^>]*/>)', keep_group, pconfig)
    pconfig = re.sub(r'<scene name="[^"]*"\s*>\s*</scene>\s*', "", pconfig)
    pconfig = re.sub(r'<area [^>]*>\s*</area>\s*', "", pconfig)
    # 传说之旅: the panel's places, made from pconfig's series (above).
    places: dict[str, list[tuple[str, list[str]]]] = {n: [] for n in PANEL_PLACES}
    for am in re.finditer(r'<area name="([^"]*)"[^>]*>([\s\S]*?)</area>', pconfig):
        for sm in re.finditer(r'<scene name="([^"]*)"[^>]*>([\s\S]*?)</scene>', am.group(2)):
            for gm in re.finditer(r'<group name="([^"]*)"[^>]*taskIds="([^"]*)"', sm.group(2)):
                ids = [i.strip() for i in gm.group(2).split(",") if i.strip()]
                place = next(pl for ar, sc, gr, pl in PANEL_PLACE_OF if ar in ("*", am.group(1)) and sc in ("*", sm.group(1)) and gr in ("*", gm.group(1)))
                places[place].append((gm.group(1), ids))
    detail = "\n    <detailTasks>" + "".join(
        f'\n        <task desc="{n}">' + ("".join(f'\n            <title desc="{g}">{",".join(ids)}</title>' for g, ids in places[n])
                                          # a place with no series still needs a title: the panel reads its last one
                                          or '\n            <title desc=""></title>') + "\n        </task>"
        for n in PANEL_PLACES) + "\n    </detailTasks>\n    <hotTask>" + ",".join(str(t) for t in HOT_TASKS) + "</hotTask>\n"
    config = config.replace("</config>", detail + "</config>", 1)
    in_panel = {int(i) for v in places.values() for _, ids in v for i in ids} | set(HOT_TASKS)

    os.makedirs(os.path.join(a.out, "mmo", "taskdefines"), exist_ok=True)
    head = ("// REBUILT: the quest list of 2012–2014 (tools/gen_taskdefines2014.py): the live task/taskdefines.swf's\n"
            "// quests up to 599, with the newbie quests 0 and 1 of before 2016 (the 2014 list is lost).\n")
    def lit(s: str) -> str:
        return json.dumps(s, ensure_ascii=False)
    out = [head, "package mmo.taskdefines\n{\n   import mmo.interfaces.task.data.TaskDefine;\n   import mmo.interfaces.task.data.TaskStarter;\n   import mmo.region.RegionInfo;\n\n"
           "   public class TaskDefines\n   {\n",
           f"      public static var config:XML = XML({lit(config)});\n\n",
           f"      public static var pconfig:XML = XML({lit(pconfig)});\n\n",
           "      public static const defines:Object = {\n",
           ",\n".join(f'         "{t}_{s}":new TaskDefine({args})' for t, s, args in keep_def),
           "\n      };\n\n      public static const starters:Object = {\n",
           ",\n".join(f'         "{t}":new TaskStarter({chapter0.sub(r"\g<1>1,", args) if t in in_panel else args})' for t, args in keep_start),
           "\n      };\n\n      public function TaskDefines()\n      {\n         super();\n      }\n   }\n}\n"]
    open(os.path.join(a.out, "mmo", "taskdefines", "TaskDefines.as"), "w", encoding="utf-8").write("".join(out))
    # The quest panel's pictures (TaskPanelResDefine) and the quests' pointers (TaskTipsDefine), of
    # the quests up to 599; scene names of later years written out (the 2014 SceneNames lacks them).
    names: dict[str, str] = {}
    for sn in a.scenenames:
        for k, v in re.findall(r'const (\w+):String = "([^"]*)"', open(sn, encoding="utf-8").read()):
            names.setdefault(k, v)
    for name in ("TaskPanelResDefine.as", "TaskTipsDefine.as"):
        src = open(os.path.join(pkg, name), encoding="utf-8").read()
        if name == "TaskTipsDefine.as":
            add = "".join(f'\n         "{k}":{{\n            "f":"{f}",\n            "c":"{c}"\n         }},' for k, (f, c) in NEWBIE_TIPS.items())
            src = src.replace("public static const data:Object = {", "public static const data:Object = {" + add, 1)
        if name == "TaskPanelResDefine.as":
            src = re.sub(r'^\s*"(\d+)(?:_\d+)?":\{[^\n]*\},?\n', lambda m: m.group(0) if int(m.group(1)) <= LAST_2014 else "", src, flags=re.M)
            src = re.sub(r'(\{[^\n]*\})\n(\s*\};)', r"\1\n\2", src)
            src = re.sub(r'\},(\s*\n\s*\};)', r"}\1", src)
            src = re.sub(r"SceneNames\.(\w+)", lambda m: json.dumps(names[m.group(1)]), src)
            src = src.replace("   import mmo.interfaces.scene.SceneNames;\n", "")
        open(os.path.join(a.out, "mmo", "taskdefines", name), "w", encoding="utf-8").write(
            "// LATER: from the live task/taskdefines.swf (the 2014 copy is lost), cut to the quests of 2012–2014 by\n"
            "// tools/gen_taskdefines2014.py.\n" + src)
    open(os.path.join(a.out, "mmo", "taskdefines", "DocClass.as"), "w", encoding="utf-8").write(
        head + open(os.path.join(pkg, "DocClass.as"), encoding="utf-8").read())

    # The server's table.
    steps: dict[int, list[int]] = {}
    types: dict[int, dict[str, int]] = {}
    ends: dict[int, list[int]] = {}
    params: dict[int, dict[str, str]] = {}
    for t, s, args in keep_def:
        v = [x.strip() for x in args.split(",", 4)]
        if s == 0:
            steps[t] = [int(x) for x in v[4].strip('"').split(",") if x.strip().isdigit()]
        else:
            types.setdefault(t, {})[str(s)] = int(v[2])
            if int(v[2]) != 11 and v[4].strip('"'):
                params.setdefault(t, {})[str(s)] = v[4].strip().strip('"')
            if v[3] == "1":
                ends.setdefault(t, []).append(s)
    table = {}
    for t, args in keep_start:
        name = re.match(r'\d+,"([^"]*)"', args).group(1)
        v = re.sub(r'"[^"]*"', '""', args).split(",")
        pre = re.findall(r'"([^"]*)"', args)[1]
        table[str(t)] = {"name": name, "auto": v[6].strip() == "1", "on": v[4].strip() != "0", "pre": [int(x) for x in pre.split(",") if x.strip().isdigit()],
                         "steps": steps.get(t, []), "end": ends.get(t, []), "types": types.get(t, {})}
        if t in params:
            table[str(t)]["params"] = params[t]
    with open(a.table, "w", encoding="utf-8") as f:
        json.dump(table, f, ensure_ascii=False, indent=0)
    print(f"{len(keep_start)} quests, {len(keep_def)} steps -> {os.path.relpath(a.out, ROOT)}, {os.path.relpath(a.table, ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
