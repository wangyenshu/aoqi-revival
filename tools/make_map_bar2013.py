#!/usr/bin/env python3
"""The world map's bar of common places as it was in 2013, cut from a screenshot of that map.

  python3 tools/make_map_bar2013.py --shot game/aoqi.100bt.com/xinde/1358233228967_.jpg --out <dir>
  python3 tools/make_map_bar2013.py --shot … --make-mask      (once: rebuild/src/shared/art/map2013-bar-mask.png)

The live world map (map/common_icon.swf, a later copy) has a bar of seven common places of later
years (召唤圣地, 精灵医院, 商业街, 奥奇广场, 战神圣殿, 星光大道, 星神馆). The 2014 map is lost; the nearest
surviving picture of its bar is a screenshot of the world map of January 2013 on the official
site (aoqi.100bt.com/xinde/1358233228967_.jpg, Wayback Machine 2013-03-07; a capture in game/):
two rows of bubbles on the platform: 星辉圣殿, VIP殿堂, 奥奇广场, 商业街, 奥奇学院, 妙妙集市, 星神馆,
中心大道, 家族大联盟. mmo.revival.MapPlaces2014 shows that bar instead of the live one.

This writes <dir>/map2013-bar.png (RGBA): the bar cut with the shape of
rebuild/src/shared/art/map2013-bar-mask.png (made with --make-mask by GrabCut: this project's
work, 百田's pixels stay in game/). In the picture the player stood in VIP殿堂, so the game's
"you are here" head covers that bubble: it is painted out (OpenCV inpainting), the hall under it is
drawn again (draw_vip_hall: the crystal spire whose top shows above the head, carried down to a
white hall with a gold rim and a door; the inpainting alone left a pale blot that looked broken) and
the name plate under it is cleared to its gold, for MapPlaces2014 to write VIP殿堂 on it
(RECONSTRUCTED). With a player's screenshot of the world map of 2015 (rebuild/src/shared/art/
worldmap-2015-shot.png, from the project's owner), whose bar has the same VIP殿堂 bubble uncovered: the crystal spire on its
gold base between two winged statues), the bubble is taken from it instead, scaled to the 2013
picture (by the spire's tip and the two statues) and blended into the glass dome.
Needs opencv-python (opencv-contrib-python-headless for the shift-map inpainting).
"""
from __future__ import annotations

import argparse
import os

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
MASK = os.path.join(os.path.dirname(HERE), "rebuild", "src", "shared", "art", "map2013-bar-mask.png")
VIP_SHOT = os.path.join(os.path.dirname(MASK), "worldmap-2015-shot.png")
BOX = (150, 418, 800, 558)                     # the bar in the 964×558 picture (x0, y0, x1, y1)
BUBBLES = [(302, 462), (417, 453), (530, 453), (642, 457), (240, 497), (355, 497), (470, 503), (584, 505), (697, 500)]
HEAD = ((319, 458), (19, 20))                  # the "you are here" head over VIP殿堂 (centre, radii)
VIP_PLATE = (285, 467, 343, 484)               # VIP殿堂's gold name plate (x0, y0, x1, y1)


def make_mask(shot: np.ndarray) -> np.ndarray:
    x0, y0, x1, y1 = BOX
    roi = shot[y0:y1, x0:x1].copy()
    m = np.full(roi.shape[:2], cv2.GC_PR_BGD, np.uint8)
    cv2.ellipse(m, (475 - x0, 560 - y0), (300, 95), 0, 180, 360, cv2.GC_PR_FGD, -1)
    for cx, cy in BUBBLES:
        cv2.circle(m, (cx - x0, cy - y0), 22, cv2.GC_FGD, -1)
    m[:, :12] = cv2.GC_BGD
    m[:6, :] = cv2.GC_BGD
    bgd, fgd = np.zeros((1, 65), np.float64), np.zeros((1, 65), np.float64)
    cv2.grabCut(roi, m, None, bgd, fgd, 6, cv2.GC_INIT_WITH_MASK)
    fg = np.where((m == 1) | (m == 3), 255, 0).astype(np.uint8)
    fg = cv2.morphologyEx(fg, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(fg)
    fg = np.where(lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]), 255, 0).astype(np.uint8)
    fg = cv2.morphologyEx(fg, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
    for cx, cy in BUBBLES:          # the glass domes whole (the head over VIP殿堂 fooled GrabCut)
        cv2.circle(fg, (cx - x0, cy - y0), 34, 255, -1, cv2.LINE_AA)
    fg[548 - y0 + 1:, :] = 0        # below the platform: the game's bar behind the map
    fg[:, 782 - x0 + 1:] = 0        # right of the platform: the map's frame
    return cv2.GaussianBlur(fg, (3, 3), 0.8)


def inpaint(img: np.ndarray, hole: np.ndarray) -> np.ndarray:
    if hasattr(cv2, "xphoto"):
        lab = cv2.cvtColor(img, cv2.COLOR_BGR2Lab)
        out = lab.copy()
        cv2.xphoto.inpaint(lab, 255 - hole, out, cv2.xphoto.INPAINT_SHIFTMAP)
        return cv2.cvtColor(out, cv2.COLOR_Lab2BGR)
    return cv2.inpaint(img, hole, 5, cv2.INPAINT_TELEA)


def draw_vip_hall(img: np.ndarray, hole: np.ndarray) -> np.ndarray:
    """VIP殿堂's hall where the head was (RECONSTRUCTED), drawn 8× and scaled down (antialiased).
    The picture keeps the top of a pale crystal spire (apex at 316,426) between two teal wings."""
    x0, y0 = BOX[0], BOX[1]
    s = 8
    h, w = img.shape[:2]

    def pt(x: float, y: float) -> tuple[int, int]:
        return int(round((x - x0) * s)), int(round((y - y0) * s))

    art = np.zeros((h * s, w * s, 3), np.uint8)
    cover = np.zeros((h * s, w * s), np.uint8)

    def poly(pts: list, col: tuple) -> None:
        q = [np.array([pt(*p) for p in pts], np.int32)]
        cv2.fillPoly(art, q, col, cv2.LINE_AA)
        cv2.fillPoly(cover, q, 255, cv2.LINE_AA)

    def line(a: tuple, b: tuple, col: tuple, width: float) -> None:
        cv2.line(art, pt(*a), pt(*b), col, max(1, int(width * s)), cv2.LINE_AA)

    white, shade, gold = (244, 250, 250), (214, 226, 232), (40, 180, 236)      # BGR
    teal, teal_light, teal_dark, blue = (197, 217, 152), (226, 240, 205), (150, 170, 90), (205, 140, 60)
    wing = (240, 222, 181)
    poly([(295, 447), (305, 441), (307, 450), (297, 453)], wing)               # the two wings
    poly([(327, 441), (339, 444), (337, 451), (327, 450)], wing)
    poly([(298, 449), (336, 449), (337, 468), (297, 468)], white)             # the hall
    for x in (301.5, 306.5, 326.5, 331.5):                                    # its columns
        line((x, 452), (x, 467), shade, 1.1)
    line((297.5, 449.5), (336.5, 449.5), gold, 1.6)
    cv2.ellipse(art, pt(317, 459), (int(3.2 * s), 4 * s), 0, 180, 360, blue, -1, cv2.LINE_AA)
    poly([(313.8, 459), (320.2, 459), (320.2, 468), (313.8, 468)], blue)      # the door
    poly([(316, 426), (304, 450), (316, 450)], teal_light)                    # the spire, two faces
    poly([(316, 426), (329, 450), (316, 450)], teal)
    line((316, 426), (304, 450), teal_dark, 0.8)
    line((316, 426), (329, 450), teal_dark, 0.8)
    line((316, 427), (316, 450), (250, 252, 245), 0.7)
    line((303, 450), (330, 450), gold, 1.4)
    small = cv2.resize(art, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32)
    a = cv2.resize(cover, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
    a *= (cv2.dilate(hole, np.ones((9, 9), np.uint8)) > 0)                      # only about the head
    a = a[..., None]
    return (img.astype(np.float32) * (1 - a) + small * a).astype(np.uint8)


# VIP殿堂's bubble in the 2015 screenshot (640×374): the spire's tip, and the part above the plate
VIP15_TIP = (384.0, 287.8)
VIP15_BOX = (360, 282, 408, 311)
VIP13_TIP = (317.5, 426.7)        # the spire's tip in the 2013 picture
VIP15_SCALE = 1.63                # from the statues' distance and the tip's height above them
VIP13_DOME = ((318, 446), 27)     # inside the glass dome's rim (centre, radius)
PLATE_TOP = 461                   # the brown outline on top of VIP殿堂's plate


def paste_vip_bubble(img: np.ndarray, pic: np.ndarray) -> np.ndarray:
    """The 2015 screenshot's VIP殿堂 bubble, scaled and blended over the 2013 one (under the head)."""
    x0, y0, _, _ = BOX
    bx0, by0, bx1, by1 = VIP15_BOX
    part = pic[by0:by1, bx0:bx1]
    k = VIP15_SCALE
    big = cv2.resize(part, (round((bx1 - bx0) * k), round((by1 - by0) * k)), interpolation=cv2.INTER_CUBIC)
    # where the part's corner lands in the bar picture
    ox = VIP13_TIP[0] + (bx0 - VIP15_TIP[0]) * k - x0
    oy = VIP13_TIP[1] + (by0 - VIP15_TIP[1]) * k - y0
    m = np.float32([[1, 0, ox], [0, 1, oy]])
    h, w = img.shape[:2]
    moved = cv2.warpAffine(big, m, (w, h), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    inside = np.zeros((h, w), np.uint8)
    cv2.warpAffine(np.full(big.shape[:2], 255, np.uint8), m, (w, h), dst=inside)
    mask = np.zeros((h, w), np.float32)
    (cx, cy), r = VIP13_DOME
    cv2.circle(mask, (cx - x0, cy - y0), r, 1.0, -1, cv2.LINE_AA)
    mask[PLATE_TOP - y0:, :] = 0                        # the plate stays the 2013 one
    mask = cv2.GaussianBlur(mask, (0, 0), 2.0) * (inside.astype(np.float32) / 255)
    out = img.astype(np.float32) * (1 - mask[..., None]) + moved.astype(np.float32) * mask[..., None]
    return np.clip(out, 0, 255).astype(np.uint8)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--shot", required=True)
    ap.add_argument("--out", help="folder for map2013-bar.png")
    ap.add_argument("--make-mask", action="store_true")
    ap.add_argument("--vip", default=VIP_SHOT, help="the 2015 screenshot of the world map, for VIP殿堂's bubble")
    a = ap.parse_args()
    shot = cv2.imread(a.shot, cv2.IMREAD_COLOR)
    if shot is None or shot.shape[:2] != (558, 964):
        raise SystemExit(f"{a.shot}: not the 964×558 screenshot of the world map of January 2013")
    if a.make_mask:
        cv2.imwrite(MASK, make_mask(shot))
        print("wrote", MASK)
        return
    x0, y0, x1, y1 = BOX
    img = shot[y0:y1, x0:x1].copy()
    # the head over VIP殿堂 (and its white rim)
    hole = np.zeros(img.shape[:2], np.uint8)
    (cx, cy), (rx, ry) = HEAD
    cv2.ellipse(hole, (cx - x0, cy - y0), (rx, ry), 0, 0, 360, 255, -1)
    px0, py0, px1, py1 = VIP_PLATE
    hole[py0 - y0:py1 - y0, px0 - x0:px1 - x0] = 0     # the plate is done below
    img = inpaint(img, hole)
    pic = cv2.imread(a.vip, cv2.IMREAD_COLOR) if a.vip else None
    if pic is not None and pic.shape[:2] == (374, 640):
        img = paste_vip_bubble(img, pic)
        # the plate's top edge under the head: its outline and gold, column by column from the plate's
        # left part (straight there)
        for y in range(PLATE_TOP - 1, py0 + 2):
            img[y - y0, px0 + 8 - x0:px1 - 2 - x0] = shot[y, px0 + 10]
    else:
        img = draw_vip_hall(img, hole)
    # VIP殿堂's plate: its gold, row by row, from the end of the plate before the text
    for y in range(py0 + 2, py1 - 2):
        row = shot[y, px0 + 2:px0 + 6].astype(np.float32).mean(axis=0)
        img[y - y0, px0 + 4 - x0:px1 - 2 - x0] = row.astype(np.uint8)
    mask = cv2.imread(MASK, cv2.IMREAD_GRAYSCALE)
    if mask is None or mask.shape != img.shape[:2]:
        raise SystemExit(f"{MASK} missing or of another size")
    rgba = np.dstack([img, mask])
    os.makedirs(a.out, exist_ok=True)
    cv2.imwrite(os.path.join(a.out, "map2013-bar.png"), rgba)
    print("wrote", os.path.join(a.out, "map2013-bar.png"), rgba.shape)


if __name__ == "__main__":
    main()
