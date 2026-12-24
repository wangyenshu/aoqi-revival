#!/usr/bin/env python3
"""Cut the buttons of the 2014 精灵背包 out of the 2014 奥奇指引 book (catalog/aoqiguide/aoqiguide2.swf,
uploaded 2014-01-09), for the rebuilt bag (rebuild/src/petpackage2014).

The book's page "如何使用经验果" shows the bag of then in four pictures: the 精灵 button, the row of the
bag's 精灵 (image 320), the card of one 精灵 with its buttons 锻炼 入库 跟随 坐骑 道具 (image 309), and
its item grid (image 316); another page shows the 全体恢复 button beside a 精灵 of the row (image 93).
The buttons are taken from those pictures as they are (they are 1:1, at the size the game showed
them); the rest of the bag is drawn after them.

    cut_bag2014.py --img DIR (FFDec's export of images 309 and 93) --out DIR
"""
import argparse
import os

from PIL import Image, ImageDraw

# (picture, box) of each piece, in the picture's pixels
PIECES = {
    "bag2014_duanlian.png": ("309", (23, 111, 50, 138)),
    "bag2014_ruku.png": ("309", (23, 140, 50, 167)),
    "bag2014_gensui.png": ("309", (54, 140, 84, 167)),
    "bag2014_zuoqi.png": ("309", (88, 140, 120, 167)),
    "bag2014_daoju.png": ("309", (121, 140, 153, 167)),
}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--img", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    pics = {n: Image.open(os.path.join(a.img, n + ".png")).convert("RGBA") for n in ("309", "93")}
    for name, (pic, box) in PIECES.items():
        pics[pic].crop(box).save(os.path.join(a.out, name))
    # 全体恢复: the round button (its ring and heart) without the scene around it; its words are
    # written by the bag over it
    heal = pics["93"].crop((20, 46, 80, 87))
    mask = Image.new("L", heal.size, 0)
    ImageDraw.Draw(mask).ellipse((2, 3, 58, 56), fill=255)
    heal.putalpha(mask)
    heal.save(os.path.join(a.out, "bag2014_heal.png"))
    print(f"cut {len(PIECES) + 1} pieces of the 2014 bag into {a.out}")


if __name__ == "__main__":
    main()
