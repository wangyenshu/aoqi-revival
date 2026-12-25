#!/usr/bin/env python3
"""Write the default skins of the Flash components (rebuild/src/uiskin/<skin>.as).

  python3 tools/gen_fl_skins.py

The 2014 game kept Adobe's Flash components (fl.controls.*, fl.containers.*) and their skins in its
library/uiskin, which is lost; the 2014 files that kept a copy of some components (taken by
tools/gen_core.py) keep few skins. A component asks for its skin by class name
(getDefinitionByName("ScrollTrack_skin") …) and fails when it is missing. These are drawn: plain
shapes in the colours of the 2014 interface (cream panels, orange edges), scalable (scale9Grid).
Also writes mmo/revival/UiSkin2014.as, which names every class of rebuild/src/uiskin so that
library/interfaces keeps them.
"""
from __future__ import annotations

import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "rebuild", "src", "uiskin")

# Colours: (fill top, fill bottom, line)
UP = (0xFFF6D5, 0xFCE3A0, 0xE59A2F)
OVER = (0xFFFBE6, 0xFFE9A8, 0xF2A93B)
DOWN = (0xF8D88A, 0xF1C25E, 0xC97A18)
DIS = (0xEEEEEE, 0xDDDDDD, 0xAAAAAA)
SEL = (0xFFE08A, 0xFFC94D, 0xD98618)
PANEL = (0xFFFDF2, 0xFFF6DA, 0xE5A33C)
TRACK = (0xF7E9C4, 0xF7E9C4, 0xE3B56A)
THUMB_UP = (0xFFC85A, 0xF29A1E, 0xC66F0E)
THUMB_OVER = (0xFFD780, 0xF6AA35, 0xC66F0E)
THUMB_DOWN = (0xF0A930, 0xD9800F, 0xA85A06)

# name: (kind, colours) — kind: box (rounded rect), panel, track, thumb, arrowUp, arrowDown,
# grip (the thumb's icon), focus (an outline), cell (a flat row)
SKINS: dict[str, tuple[str, tuple[int, int, int]]] = {}
for state, col in (("up", UP), ("over", OVER), ("down", DOWN), ("disabled", DIS)):
    SKINS[f"ScrollArrowUp_{state}Skin"] = ("arrowUp", col)
    SKINS[f"ScrollArrowDown_{state}Skin"] = ("arrowDown", col)
for state, col in (("up", THUMB_UP), ("over", THUMB_OVER), ("down", THUMB_DOWN)):
    SKINS[f"ScrollThumb_{state}Skin"] = ("thumb", col)
SKINS["ScrollTrack_skin"] = ("track", TRACK)
SKINS["ScrollBar_thumbIcon"] = ("grip", THUMB_DOWN)
# A scroll pane's own background is empty: the game's scroll panes lie on the art of their panels
# (the talk box's choices on its parchment; the later 奥奇指引 drop lists, the NPC buddy list and the
# common tab frames set every part of their scroll bars but never the pane's "skin"), so the
# library's ScrollPane_upSkin drew nothing; a box there covers the panel under it.
SKINS["ScrollPane_upSkin"] = ("none", PANEL)
SKINS["ScrollPane_disabledSkin"] = ("none", DIS)
SKINS["TextArea_upSkin"] = ("panel", PANEL)
SKINS["TextArea_disabledSkin"] = ("panel", DIS)
SKINS["TextInput_upSkin"] = ("panel", PANEL)
SKINS["TextInput_disabledSkin"] = ("panel", DIS)
SKINS["List_skin"] = ("panel", PANEL)
SKINS["focusRectSkin"] = ("focus", (0, 0, 0xF29A1E))
# The scroll bar skins the later 好友 list sets on its own (BuddyListComponent): one skin for every
# state of the track, the thumb and both arrows.
SKINS["ScrollTrack_skin_f"] = ("track", TRACK)
SKINS["ScrollThumb_skin_f"] = ("thumb", THUMB_UP)
SKINS["Arrow_skin_f"] = ("box", UP)
# The scroll bar skins of 奥奇指引's drop lists (the later aoqiguide module's DropBar, "Tp_…"; its
# own resource file of 2013 does not hold them).
for state, col in (("up", UP), ("over", OVER), ("down", DOWN)):
    SKINS[f"Tp_ScrollArrowUp_{state}Skin"] = ("arrowUp", col)
    SKINS[f"Tp_ScrollArrowDown_{state}Skin"] = ("arrowDown", col)
for state, col in (("up", THUMB_UP), ("over", THUMB_OVER), ("down", THUMB_DOWN)):
    SKINS[f"Tp_ScrollThumb_{state}Skin"] = ("thumb", col)
SKINS["Tp_ScrollTrack_skin"] = ("track", TRACK)
SKINS["Tp_ScrollBar_thumbIcon"] = ("grip", THUMB_DOWN)
for state, col in (("up", UP), ("over", OVER), ("down", DOWN), ("disabled", DIS), ("emphasized", SEL),
                   ("selectedUp", SEL), ("selectedOver", OVER), ("selectedDown", DOWN), ("selectedDisabled", DIS)):
    SKINS[f"Button_{state}Skin"] = ("box", col)
for state, col in (("up", (0xFFFDF2, 0xFFFDF2, 0xFFFDF2)), ("over", OVER), ("down", DOWN), ("disabled", DIS),
                   ("selectedUp", SEL), ("selectedOver", SEL), ("selectedDown", DOWN), ("selectedDisabled", DIS)):
    SKINS[f"CellRenderer_{state}Skin"] = ("cell", col)
for state, col in (("up", UP), ("over", OVER), ("down", DOWN), ("disabled", DIS)):
    SKINS[f"ComboBox_{state}Skin"] = ("combo", col)

DRAW = {
    "none": """         // nothing: an empty background""",
    "box": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 40, 22, 6);""",
    "panel": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 40, 40, 4);""",
    "cell": """         g.beginFill(TOP);
         g.drawRect(0, 0, 40, 20);
         g.endFill();""",
    "track": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 15, 40, 6);""",
    "thumb": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 15, 30, 6);""",
    "grip": """         g.lineStyle(1, LINE);
         g.moveTo(4, 0); g.lineTo(11, 0);
         g.moveTo(4, 3); g.lineTo(11, 3);
         g.moveTo(4, 6); g.lineTo(11, 6);""",
    "arrowUp": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 15, 15, 5);
         g.lineStyle();
         g.beginFill(LINE);
         g.moveTo(7.5, 4); g.lineTo(11.5, 10); g.lineTo(3.5, 10); g.lineTo(7.5, 4);
         g.endFill();""",
    "arrowDown": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 15, 15, 5);
         g.lineStyle();
         g.beginFill(LINE);
         g.moveTo(3.5, 5); g.lineTo(11.5, 5); g.lineTo(7.5, 11); g.lineTo(3.5, 5);
         g.endFill();""",
    "focus": """         g.lineStyle(2, LINE, 0.8);
         g.drawRoundRect(0, 0, 40, 22, 8, 8);""",
    "combo": """         g.lineStyle(1, LINE);
         gradient(g, 0, 0, 60, 22, 6);
         g.lineStyle();
         g.beginFill(LINE);
         g.moveTo(44, 9); g.lineTo(54, 9); g.lineTo(49, 15); g.lineTo(44, 9);
         g.endFill();""",
}
GRID = {"none": None, "box": "4, 4, 32, 14", "panel": "4, 4, 32, 32", "cell": "2, 2, 36, 16", "track": "3, 6, 9, 28",
        "thumb": "3, 6, 9, 18", "grip": None, "arrowUp": None, "arrowDown": None, "focus": "5, 5, 30, 12",
        "combo": "6, 5, 30, 12"}


def skin_class(name: str, kind: str, col: tuple[int, int, int]) -> str:
    grid = GRID[kind]
    grid_line = f"\n         this.scale9Grid = new Rectangle({grid});" if grid else ""
    return f"""// REVIVAL: a default skin of the Flash components, drawn by tools/gen_fl_skins.py (the 2014 library/uiskin is lost).
package
{{
   import flash.display.Graphics;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;

   public class {name} extends MovieClip
   {{
      private static const TOP:uint = 0x{col[0]:06X};
      private static const BOTTOM:uint = 0x{col[1]:06X};
      private static const LINE:uint = 0x{col[2]:06X};

      public function {name}()
      {{
         super();
         var g:Graphics = this.graphics;
{DRAW[kind]}{grid_line}
      }}

      private static function gradient(g:Graphics, x:Number, y:Number, w:Number, h:Number, r:Number) : void
      {{
         var m:Matrix = new Matrix();
         m.createGradientBox(w, h, Math.PI / 2, x, y);
         g.beginGradientFill(GradientType.LINEAR, [TOP, BOTTOM], [1, 1], [0, 255], m);
         g.drawRoundRect(x, y, w, h, r, r);
         g.endFill();
      }}
   }}
}}
"""


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith(".as"):
            os.remove(os.path.join(OUT, f))
    for name, (kind, col) in sorted(SKINS.items()):
        open(os.path.join(OUT, name + ".as"), "w", encoding="utf-8").write(skin_class(name, kind, col))
    classes = sorted(SKINS) + ["fl.containers.ScrollPane", "fl.controls.TextArea"]
    os.makedirs(os.path.join(OUT, "mmo", "revival"), exist_ok=True)
    with open(os.path.join(OUT, "mmo", "revival", "UiSkin2014.as"), "w", encoding="utf-8") as f:
        f.write("// REVIVAL: names the classes of rebuild/src/uiskin (the Flash components and skins the lost 2014\n"
                "// library/uiskin held, tools/gen_fl_skins.py), so that library/interfaces keeps them.\n"
                "package mmo.revival\n{\n" + "".join(f"   import {c};\n" for c in classes if "." in c)
                + "\n   public class UiSkin2014\n   {\n      public static const ALL:Array = [\n"
                + ",\n".join(f"         {c}" for c in classes) + "\n      ];\n   }\n}\n")
    print(f"{len(SKINS)} skins into {os.path.relpath(OUT, ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
