#!/usr/bin/env python3
"""Put the 2014 look back into scenes whose art was redrawn after 2014.

  python3 tools/restore_scene_art.py --game game [--only square,center] [--preview work/sceneart]

The live CDN only has scene files exported in 2024 or later; for a few scenes the backdrop was
redrawn after 2014 (the 2014 奥奇广场 was a round plaza in the clouds; the live one is a white
futuristic terrace). Where a 2012–2014 picture of the scene survives, this tool builds a 960×560
backdrop from it and puts it in place of the scene file's backdrop bitmap (FFDec -replace):

  1. the picture is taken from its source (an image inside an era SWF, exported with FFDec, or a
     picture file of the 2012–2014 official site from the Wayback Machine, wayback/…);
  2. it is moved/scaled onto the 960×560 stage ("to_stage": [dx, dy] or [dx, dy, scale]);
  3. what is not scene art is painted out (OpenCV inpainting): players standing in the picture,
     frames drawn on it, interface parts the 2014 interface of this revival does not draw at
     that place ("fill": stage rectangles; "fill_frames": rectangle outlines [x0, y0, x1, y1]
     whose lines only are painted out); "blank" lists shapes or bitmaps of the later copy drawn
     over the backdrop that the 2014 scene did not have (they become transparent). Under the rebuilt 2014 control bar nothing needs painting out: it is the
     same 2014 art at the same place.
  4. the scene file (play/scene/<name>.swf, a later copy) is written back with the new backdrop,
     and game/FILES.jsonl gets origin "restored" with the picture it came from.

The list is tools/data/scene-art-2014.json. Each entry says where its picture comes from and
when that picture was made; RECONSTRUCTED: the result is a picture of the 2014 scene, not the
2014 scene file (layers, hover pictures and hot spots stay those of the later copy).

Needs Java and FFDec (FFDEC=…/ffdec.jar, else .toolchain/ffdec/ffdec.jar) plus Python with OpenCV
(opencv-contrib-python-headless for the shift-map inpainting; plain OpenCV falls back to Telea).
A scene already restored (game/FILES.jsonl says so and the SHA-1 matches) is left as it is.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
HOST = "aoqi.100bt.com"
W, H = 960, 560


def ffdec() -> str:
    p = os.environ.get("FFDEC") or os.path.join(ROOT, ".toolchain", "ffdec", "ffdec.jar")
    if not os.path.exists(p):
        sys.exit("set FFDEC to the path of ffdec.jar (rebuild/build/setup-toolchain.sh installs it in .toolchain/)")
    return p


def source_image(src: dict, game: str, wayback: str, tmp: str) -> np.ndarray:
    if "swf" in src:
        swf = os.path.join(game, HOST, src["swf"])
        out = os.path.join(tmp, "img")
        shutil.rmtree(out, ignore_errors=True)
        subprocess.run(["java", "-jar", ffdec(), "-selectid", str(src["image"]), "-format",
                        "image:png", "-export", "image", out, swf],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
        files = [f for f in os.listdir(out) if f.split(".")[0] == str(src["image"])]
        if not files:
            raise SystemExit(f"image {src['image']} not found in {swf}")
        im = cv2.imread(os.path.join(out, files[0]), cv2.IMREAD_COLOR)
    else:
        im = cv2.imread(os.path.join(wayback, src["file"]), cv2.IMREAD_COLOR)
    if im is None:
        raise SystemExit(f"cannot read the picture of {src}")
    return im


def to_stage(im: np.ndarray, t: list) -> np.ndarray:
    dx, dy = t[0], t[1]
    s = t[2] if len(t) > 2 else 1.0
    m = np.float32([[s, 0, dx], [0, s, dy]])
    return cv2.warpAffine(im, m, (W, H), flags=cv2.INTER_CUBIC if s != 1.0 else cv2.INTER_NEAREST,
                          borderMode=cv2.BORDER_REPLICATE)


def inpaint(im: np.ndarray, mask: np.ndarray) -> np.ndarray:
    if not mask.any():
        return im
    if hasattr(cv2, "xphoto"):
        # shift-map inpainting copies whole pieces of the picture (floor, rims, clouds) into the
        # holes, which keeps lines going; a light blur inside the holes hides the seams
        lab = cv2.cvtColor(im, cv2.COLOR_BGR2Lab)
        out = lab.copy()
        cv2.xphoto.inpaint(lab, 255 - mask, out, cv2.xphoto.INPAINT_SHIFTMAP)
        out = cv2.cvtColor(out, cv2.COLOR_Lab2BGR)
        soft = cv2.GaussianBlur(out, (5, 5), 1.5)
        a = cv2.GaussianBlur(mask, (9, 9), 3).astype(np.float32)[..., None] / 255.0
        return (out * (1 - a * 0.8) + soft * (a * 0.8)).astype(np.uint8)
    return cv2.inpaint(im, mask, 5, cv2.INPAINT_TELEA)


def build(entry: dict, game: str, wayback: str, tmp: str) -> np.ndarray:
    im = to_stage(source_image(entry["source"], game, wayback, tmp), entry.get("to_stage", [0, 0]))
    mask = np.zeros((H, W), np.uint8)
    for r in entry.get("fill", []):
        x, y, w, h = r[:4]
        mask[max(0, y):y + h, max(0, x):x + w] = 255
    for r in entry.get("fill_frames", []):
        x0, y0, x1, y1 = r[:4]
        cv2.rectangle(mask, (x0, y0), (x1, y1), 255, 2)
    mask = cv2.dilate(mask, np.ones((3, 3), np.uint8))
    return inpaint(im, mask)


def replace(swf: str, pairs: list, out: str) -> None:
    args = []
    for cid, img in pairs:
        args += [str(cid), img]
    r = subprocess.run(["java", "-jar", ffdec(), "-replace", swf, out] + args, capture_output=True, text=True)
    cid = ",".join(str(c) for c, _ in pairs)
    if r.returncode != 0 or not os.path.exists(out):
        raise SystemExit(f"FFDec could not replace bitmap {cid} in {swf}: {r.stdout}{r.stderr}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--game", default=os.path.join(ROOT, "game"))
    ap.add_argument("--wayback", default=os.path.join(ROOT, "..", "wayback"))
    ap.add_argument("--data", default=os.path.join(HERE, "data", "scene-art-2014.json"))
    ap.add_argument("--only", default="")
    ap.add_argument("--preview", default="", help="also write the backdrops as JPEG here")
    a = ap.parse_args()
    entries = json.load(open(a.data, encoding="utf-8"))
    only = set(filter(None, a.only.split(",")))
    files_path = os.path.join(a.game, "FILES.jsonl")
    rows = [json.loads(l) for l in open(files_path, encoding="utf-8")] if os.path.exists(files_path) else []
    by_path = {r["path"]: r for r in rows}
    done = 0
    restored: dict[str, str] = {}
    with tempfile.TemporaryDirectory() as tmp:
        for e in entries:
            if only and e["scene"] not in only:
                continue
            swf = os.path.join(a.game, HOST, e["swf"])
            if not os.path.exists(swf):
                print(f"skip {e['scene']}: {e['swf']} not in game/")
                continue
            rel = f"{HOST}/{e['swf']}"
            cur = hashlib.sha1(open(swf, "rb").read()).hexdigest()
            if by_path.get(rel, {}).get("origin") == "restored" and by_path[rel].get("sha1") == cur:
                print(f"{e['scene']}: already restored")
                restored[rel] = cur
                continue
            keep = os.path.join(ROOT, "work", "scene-later", os.path.basename(swf))
            if not os.path.exists(keep):  # keep the later copy once, always restore from it
                os.makedirs(os.path.dirname(keep), exist_ok=True)
                shutil.copyfile(swf, keep)
            img = build(e, a.game, a.wayback, tmp)
            png = os.path.join(tmp, e["scene"] + ".jpg")  # the backdrops are JPEG pictures
            cv2.imwrite(png, img, [cv2.IMWRITE_JPEG_QUALITY, 88])
            if a.preview:
                os.makedirs(a.preview, exist_ok=True)
                cv2.imwrite(os.path.join(a.preview, e["scene"] + ".jpg"), img, [cv2.IMWRITE_JPEG_QUALITY, 90])
            out = os.path.join(tmp, "out.swf")
            # "blank": later shapes/bitmaps drawn over the backdrop that do not belong to the 2014
            # scene (a big light halo …): each becomes a 1×1 transparent picture
            clear = os.path.join(tmp, "clear.png")
            cv2.imwrite(clear, np.zeros((1, 1, 4), np.uint8))
            replace(keep, [(e["bitmap"], png)] + [(b[0] if isinstance(b, list) else b, clear) for b in e.get("blank", [])], out)
            os.remove(swf)  # game/ files can be hard links of the archive: never write through them
            shutil.copyfile(out, swf)
            data = open(swf, "rb").read()
            row = by_path.get(rel, {"path": rel})
            row.update({"size": len(data), "sha1": hashlib.sha1(data).hexdigest(), "origin": "restored",
                        "restored": "tools/restore_scene_art.py: backdrop from " + e["source"].get("what", "")})
            by_path[rel] = row
            restored[rel] = row["sha1"]
            done += 1
            print(f"restored {e['scene']}: backdrop {e['bitmap']} from {e['source'].get('what', '')}")
    if rows or done:
        with open(files_path, "w", encoding="utf-8") as f:
            for r in by_path.values():
                f.write(json.dumps(r, ensure_ascii=False) + "\n")
    # tools/data/game-sources.jsonl keeps the later copy's SHA-1 (what the CDN serves, what
    # tools/fetch_game.py checks a download against) and gets the restored one beside it.
    src_list = os.path.join(HERE, "data", "game-sources.jsonl")
    if restored and os.path.exists(src_list):
        out = []
        for l in open(src_list, encoding="utf-8"):
            if not l.strip():
                continue
            r = json.loads(l)
            if r["path"] in restored:
                r["restored_sha1"] = restored[r["path"]]
                r["restore"] = "tools/restore_scene_art.py puts the 2014 backdrop back into the later copy"
            out.append(json.dumps(r, ensure_ascii=False))
        with open(src_list, "w", encoding="utf-8") as f:
            f.write("\n".join(out) + "\n")
    print(done, "scenes restored")
    return 0


if __name__ == "__main__":
    sys.exit(main())
