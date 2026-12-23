#!/usr/bin/env python3
"""Cut the 2014 interface out of the one 2014 picture of it that survives.

The 2014 control bar, the place plate and the HUD icons are lost with play.swf and
controlbar/controlbar.swf of 2014. One picture of the game screen of that time survives:
image 98 of interactext/spshieldfrog/frogcollectchipgame_res.swf (uploaded 2014-01-09), a
958×569 screenshot of a scene with the bar at the bottom, the place plate at the top, a book at
the top right and a star at the right. This writes the mask that keeps those parts and drops the
scene behind them (rebuild/src/controlbar/art/hud2014-mask.png, the size of the picture); the
rebuilt control bar (rebuild/src/controlbar) puts the picture and the mask together when it
starts. The picture itself is not in the repository: build-swf.sh exports it from game/.

How: in each part's rectangle, the scene is flood-filled from the rectangle's edge through
pixels that are not the dark brown outline every part is drawn with (the outline thickened by a
pixel, so that the fill does not leak through the JPEG's gaps); what is left and joins the part
is kept, within the part's shape where scene things touch it (the boat over the bar). The book
and the star, whose colours are the sky's, are cut with OpenCV's GrabCut.

Needs OpenCV and NumPy (kept: the mask is in the repository).

  python3 tools/gen_hud_mask.py --image <image 98 as PNG or JPEG> [--preview work/hud-preview.png]
"""
import argparse
import os
import sys

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "rebuild", "src", "controlbar", "art", "hud2014-mask.png")

# Each part: its rectangle in the picture (x0, y0, x1, y1), a point inside it, and the shapes
# it may take (rectangles, rounded rectangles (…, r), ellipses ("e", cx, cy, rx, ry)); a pixel
# outside every shape is scene. Picture coordinates: the stage is at x + 1, y − 6.
PARTS = {
    # The bar: the strip from the 动作 … 商城 buttons down, the VIP badge, the chat tab, the map
    # scroll and the 行动力 capsule standing above it.
    "bar": {"rect": (0, 425, 958, 566), "inside": (480, 545), "shapes": [
        (0, 517, 954, 566),
        ("e", 41, 540, 42, 26),
        (192, 501, 251, 521, 6),
        (412, 507, 488, 521, 6),
        (899, 433, 954, 566, 26),
    ]},
    # The place plate at the top. Its top row is hidden in the picture under a white box: the
    # fill does not start there (a line stands in for the outline), and the control bar draws
    # the outline back.
    "plate": {"rect": (384, 8, 564, 42), "inside": (470, 24), "seed": "lrb",
              "barrier": [(391, 9, 559, 11)],
              "shapes": [(391, 10, 536, 38, 7), ("e", 542, 24, 16, 15)]},
    # The book at the top right, in the picture inside one of the red boxes that mark the HUD's
    # icon places (GrabCut: its blue is the sky's); the corner of sky left of the box's corner
    # is marked as background.
    "book": {"grabcut": (893, 16, 56, 52), "bg": [[(950, 40), (950, 70), (925, 70)]]},
    # The star hanging at the right, without the ring it hangs from.
    "star": {"grabcut": (905, 324, 53, 52), "bg": []},
}


def grabcut(img, rect, bgpolys):
    H, W = img.shape[:2]
    x, y, w, h = rect
    m = np.zeros((H, W), np.uint8)
    m[y:y + h, x:x + w] = cv2.GC_PR_FGD
    for p in bgpolys:
        cv2.fillPoly(m, [np.array(p, np.int32)], cv2.GC_BGD)
    bg = np.zeros((1, 65), np.float64)
    fg = np.zeros((1, 65), np.float64)
    cv2.setRNGSeed(1)
    cv2.grabCut(img, m, None, bg, fg, 8, cv2.GC_INIT_WITH_MASK)
    keep = (m == cv2.GC_FGD) | (m == cv2.GC_PR_FGD)
    n, lab, stats, _ = cv2.connectedComponentsWithStats(keep.astype(np.uint8), connectivity=4)
    if n > 1:
        big = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))
        keep = lab == big
    return keep


def shape_mask(shape, size):
    w, h = size
    m = np.zeros((h, w), np.uint8)
    if shape[0] == "e":
        _, cx, cy, rx, ry = shape
        cv2.ellipse(m, (cx, cy), (rx, ry), 0, 0, 360, 255, -1)
        return m
    x0, y0, x1, y1 = shape[:4]
    r = shape[4] if len(shape) > 4 else 0
    if r == 0:
        m[y0:y1, x0:x1] = 255
        return m
    cv2.rectangle(m, (x0 + r, y0), (x1 - 1 - r, y1 - 1), 255, -1)
    cv2.rectangle(m, (x0, y0 + r), (x1 - 1, y1 - 1 - r), 255, -1)
    for cx, cy in ((x0 + r, y0 + r), (x1 - 1 - r, y0 + r), (x0 + r, y1 - 1 - r), (x1 - 1 - r, y1 - 1 - r)):
        cv2.circle(m, (cx, cy), r, 255, -1)
    return m


def part_mask(img, rect, inside, shapes, seed="lrtb", barrier=()):
    H, W = img.shape[:2]
    x0, y0, x1, y1 = rect
    reg = img[y0:y1, x0:x1].astype(np.int32)
    b, g, r = reg[..., 0], reg[..., 1], reg[..., 2]
    lum = (r * 299 + g * 587 + b * 114) // 1000
    dark = ((lum < 110) & ((r - b) > 20)) | (lum < 70)
    dark = cv2.dilate(dark.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    for (bx0, by0, bx1, by1) in barrier:
        dark[by0 - y0:by1 - y0, bx0 - x0:bx1 - x0] = True
    passable = (~dark).astype(np.uint8) * 255
    h, w = passable.shape
    fill = np.zeros((h + 2, w + 2), np.uint8)
    edge = (([(x, 0) for x in range(w)] if "t" in seed else []) + ([(x, h - 1) for x in range(w)] if "b" in seed else [])
            + ([(0, y) for y in range(h)] if "l" in seed else []) + ([(w - 1, y) for y in range(h)] if "r" in seed else []))
    allow = np.zeros((H, W), np.uint8)
    for s in shapes:
        allow |= shape_mask(s, (W, H))
    allow = allow[y0:y1, x0:x1] > 0
    for (x, y) in edge:
        # Seeds on the rectangle's edge that are outside the part's shapes: the scene.
        if passable[y, x] and not allow[y, x] and fill[y + 1, x + 1] == 0:
            cv2.floodFill(passable, fill, (x, y), 128, flags=4 | (1 << 8) | cv2.FLOODFILL_MASK_ONLY)
    scene = fill[1:-1, 1:-1] > 0
    keep = (~scene) & allow
    n, lab = cv2.connectedComponents(keep.astype(np.uint8), connectivity=4)
    keep = lab == lab[inside[1] - y0, inside[0] - x0]
    # Holes the fill could not reach (the scene seen through a part, if any) stay kept: the
    # parts are drawn solid.
    full = np.zeros((H, W), bool)
    full[y0:y1, x0:x1] = keep
    return full


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--image", required=True)
    ap.add_argument("--preview")
    a = ap.parse_args()
    img = cv2.imread(a.image, cv2.IMREAD_COLOR)
    if img is None or img.shape[:2] != (569, 958):
        print("expected image 98 of frogcollectchipgame_res.swf (958×569)", file=sys.stderr)
        return 1
    mask = np.zeros(img.shape[:2], bool)
    for name, p in PARTS.items():
        if "grabcut" in p:
            m = grabcut(img, p["grabcut"], p["bg"])
        else:
            m = part_mask(img, p["rect"], p["inside"], p["shapes"], p.get("seed", "lrtb"), p.get("barrier", ()))
        mask |= m
        print(f"{name}: {int(m.sum())} pixels")
    # Soft edges: the outline's outer half-pixel.
    soft = cv2.GaussianBlur(mask.astype(np.uint8) * 255, (3, 3), 0)
    soft = np.where(mask, 255, soft // 2).astype(np.uint8)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    cv2.imwrite(OUT, soft)
    print(f"wrote {os.path.relpath(OUT)}")
    if a.preview:
        bg = np.full_like(img, (255, 0, 255))
        al = soft[..., None].astype(np.float32) / 255
        prev = (img * al + bg * (1 - al)).astype(np.uint8)
        cv2.imwrite(a.preview, prev)
    return 0


if __name__ == "__main__":
    sys.exit(main())
