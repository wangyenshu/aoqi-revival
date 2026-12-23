#!/usr/bin/env python3
"""Which 2012–2014 pictures show which scene: is a scene's backdrop still the 2014 one?

  python3 tools/match_scene_art.py SCENES_DIR OUT.jsonl PICTURES_DIR [PICTURES_DIR ...]

SCENES_DIR: the backdrops of the scene files as JPEG, <scene>.jpg (the biggest bitmap of each
play/scene/*.swf, e.g. exported with FFDec). PICTURES_DIR: 2012–2014 pictures (bitmaps of the
2014-dated files of game/, screenshots of the official site from the Wayback Machine).

ORB features of every picture go into one faiss binary index; each backdrop's features search it
(k=2, ratio test), each picture gets votes, the best are checked with a RANSAC homography. Output
JSON lines: scene, picture, votes, inliers, H (backdrop → picture). Dozens of inliers: the picture
shows that backdrop, so the scene's art is the 2012–2014 one. Needs opencv-python, numpy, faiss-cpu.
"""
import os, sys, json
import cv2, numpy as np, faiss

scenes_dir, out = sys.argv[1], sys.argv[2]
era_dirs = sys.argv[3:]
orb = cv2.ORB_create(nfeatures=500, scaleFactor=1.2, nlevels=8, fastThreshold=10)
era_files, era_kp, descs, owner = [], [], [], []
for d in era_dirs:
    for f in sorted(os.listdir(d)):
        if not f.lower().endswith(('.jpg', '.png')):
            continue
        im = cv2.imread(os.path.join(d, f), cv2.IMREAD_GRAYSCALE)
        if im is None:
            continue
        s = min(1.0, 960.0 / im.shape[1])
        if s < 1:
            im = cv2.resize(im, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
        kp, de = orb.detectAndCompute(im, None)
        if de is None or len(kp) < 10:
            continue
        i = len(era_files)
        era_files.append(os.path.join(d, f))
        era_kp.append(np.float32([k.pt for k in kp]) / s)
        descs.append(de)
        owner.extend((i, j) for j in range(len(de)))
D = np.ascontiguousarray(np.vstack(descs))
owner = np.array(owner, dtype=np.int64)
print('era pictures', len(era_files), 'descriptors', D.shape, file=sys.stderr, flush=True)
index = faiss.IndexBinaryFlat(256)
index.add(D)

orb2 = cv2.ORB_create(nfeatures=900, scaleFactor=1.2, nlevels=8, fastThreshold=10)
res = open(out, 'w')
names = sorted(f for f in os.listdir(scenes_dir) if f.endswith('.jpg'))
for n, f in enumerate(names):
    sc = cv2.imread(os.path.join(scenes_dir, f), cv2.IMREAD_GRAYSCALE)
    if sc is None:
        continue
    kp, de = orb2.detectAndCompute(sc, None)
    if de is None or len(kp) < 20:
        continue
    dist, idx = index.search(np.ascontiguousarray(de), 2)
    ok = dist[:, 0] < 0.8 * dist[:, 1]
    votes = {}
    for q in np.nonzero(ok)[0]:
        img, j = owner[idx[q, 0]]
        votes.setdefault(int(img), []).append((int(q), int(j)))
    cands = sorted(votes.items(), key=lambda kv: -len(kv[1]))[:8]
    for img, pairs in cands:
        if len(pairs) < 10:
            continue
        src = np.float32([kp[q].pt for q, _ in pairs])
        dst = era_kp[img][[j for _, j in pairs]]
        H, inl = cv2.findHomography(src, dst, cv2.RANSAC, 5.0)
        if H is None:
            continue
        k = int(inl.sum())
        if k < 10:
            continue
        res.write(json.dumps({"scene": f[:-4], "picture": era_files[img], "votes": len(pairs),
                              "inliers": k, "H": H.tolist()}) + "\n")
    res.flush()
    if n % 25 == 0:
        print(n, len(names), file=sys.stderr, flush=True)
print('done', file=sys.stderr)
