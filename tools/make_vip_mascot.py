#!/usr/bin/env python3
"""The mascot that sits in the pot of the control bar's VIP badge (RECONSTRUCTED from pictures).

The 2012–2014 control bars are lost (controlbar/controlbar_res.swf of those years); the one 2014
picture of the game screen (Hud2014.as: image 98 of interactext/spshieldfrog/
frogcollectchipgame_res.swf, January 2014) shows the badge's pot empty, its blue opening without
the mascot. The official site's walkthroughs of 2012 show the same pot at the bar's left end with
the mascot in it (the white 精灵 with the golden V crest, the one of the game's message boxes),
standing in the same frame in every picture. Three of them, taken full size (960×560) over
different scenes, give the mascot: the pixels that stay the same over the three backgrounds are
the mascot (and the bar); the rest is the scene behind it.

  python3 tools/make_vip_mascot.py [--out rebuild/src/controlbar/art/vip-mascot-2012.png]

Writes an RGBA picture of the mascot from its crest down to the purple petals and the blue
opening of the pot, in the 2012 picture's coordinates; ControlBar2014.as places it on the 2014
pot (MASCOT_AT: the two pots' blue openings are the same size).
"""
from __future__ import annotations

import argparse
import os
import urllib.request

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

# Walkthroughs on aoqi.100bt.com (gonglue/24390 and gonglue/24697, May 2012): the game screen at
# full size with the bar's left end over three different scenes.
PICTURES = [
    "http://img3.a0bi.com/upload/old/web/1337851878682_.jpg",
    "http://img3.a0bi.com/upload/old/web/1338456283499_.jpg",
    "http://img3.a0bi.com/upload/old/web/1337851853460_.jpg",
]
# The part of the picture with the mascot (x0, y0, x1, y1), and the row of the pot's front rim:
# below it is the 2012 pot (its clock), which the 2014 badge replaces.
BOX = (0, 430, 100, 530)
# Where the pot begins (rows from POT_TOP down), and the pot's opening between POT_LEFT and
# POT_RIGHT: the mascot's petals and the blue opening are in it.
POT_TOP, POT_LEFT, POT_RIGHT = 512, 22, 80


def fetch(url: str) -> np.ndarray:
    with urllib.request.urlopen(url, timeout=60) as r:
        data = np.frombuffer(r.read(), np.uint8)
    im = cv2.imdecode(data, cv2.IMREAD_COLOR)
    if im is None or im.shape[:2] != (560, 960):
        raise SystemExit(f"{url}: not the 960×560 picture of the game screen")
    return im


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(ROOT, "rebuild", "src", "controlbar", "art", "vip-mascot-2012.png"))
    a = ap.parse_args()
    x0, y0, x1, y1 = BOX
    st = np.stack([fetch(u)[y0:y1, x0:x1].astype(np.int16) for u in PICTURES])
    dev = (st.max(0) - st.min(0)).sum(axis=2)
    colour = np.median(st, axis=0).astype(np.uint8)
    m = (dev < 60).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
    # holes inside the mascot (a highlight that happens to match a background) are the mascot
    inv = 255 - m
    cv2.floodFill(inv, None, (0, 0), 0)
    m = m | inv
    # below the mascot's arms the pot begins: there keep only the mascot's colours (its blue
    # outline, the purple petals, the blue opening), not the pot's gold rim and brown outline nor
    # the bar to its right
    hsv = cv2.cvtColor(colour, cv2.COLOR_BGR2HSV)
    hue, sat = hsv[:, :, 0].astype(int), hsv[:, :, 1].astype(int)
    pot = np.zeros_like(m, dtype=bool)
    rows = slice(POT_TOP - y0, None)
    pot[rows] = (hue[rows] < 85) | (hue[rows] > 165) | (sat[rows] < 40)
    pot[rows, POT_RIGHT - x0:] = True
    pot[rows, :POT_LEFT - x0] = True
    m[pot] = 0
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    # keep the one piece that holds the mascot's face (the bar to the right is another piece once
    # the rim row is cut off)
    n, lab, stats, _ = cv2.connectedComponentsWithStats(m)
    face = lab[45, 50]
    if face == 0:
        raise SystemExit("the mascot's face is not where it was")
    m = np.where(lab == face, 255, 0).astype(np.uint8)
    # a soft edge of one pixel (the pictures are JPEG: the outline's last pixel is mixed)
    alpha = cv2.GaussianBlur(cv2.erode(m, np.ones((2, 2), np.uint8)), (3, 3), 0)
    rgba = cv2.cvtColor(colour, cv2.COLOR_BGR2BGRA)
    rgba[:, :, 3] = alpha
    ys, xs = np.nonzero(alpha)
    rgba = rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    os.makedirs(os.path.dirname(a.out), exist_ok=True)
    cv2.imwrite(a.out, rgba)
    print(f"{a.out}: {rgba.shape[1]}×{rgba.shape[0]} at ({x0 + xs.min()}, {y0 + ys.min()}) of the 2012 picture")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
