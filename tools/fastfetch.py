#!/usr/bin/env python3
"""Download the files a HEAD log found (status 200) over kept-alive connections (update 20).

Writes <out>/aoqi.100bt.com/play/<path> and <out>/index.jsonl with the same
records as `tools/live_archive.py fetch` (path, url, lm, etag, size, sha1,
swf, xmp, ok), one line per file as it finishes, so a run that is stopped
keeps what it got and the next run skips it.

  python3 fastfetch.py --log head.jsonl --out archive [--paths only.txt] [--workers 4] [--time-limit 150]
"""
import argparse
import hashlib
import http.client
import json
import os
import queue
import socket
import sys
import threading
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import swfinfo  # noqa: E402

HOST = "aoqi.100bt.com"
PREFIX = "/play/"
UA = "Mozilla/5.0 aoqi-revival archive"


def read_jsonl(p):
    out = []
    if os.path.exists(p):
        for l in open(p, encoding="utf-8"):
            try:
                out.append(json.loads(l))
            except ValueError:
                pass
    return out


def working_ips(host, port=80, extra=()):
    """The addresses of host that accept a connection now (a CDN's resolver can hand out
    nodes that stopped answering). Falls back to the host name."""
    ips = []
    for ip in list(extra) + sorted({ai[4][0] for ai in socket.getaddrinfo(host, port, socket.AF_INET, socket.SOCK_STREAM)}):
        if ip in ips:
            continue
        try:
            socket.create_connection((ip, port), timeout=5).close()
            ips.append(ip)
        except OSError:
            pass
    print(f"  {host}: answering {ips or ['(none, using the name)']}", flush=True)
    return ips or [host]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--log", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--paths")
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--time-limit", type=float, default=0)
    ap.add_argument("--ip", action="append", default=[], help="a CDN address to try first")
    a = ap.parse_args()
    ips = working_ips(HOST, 80, a.ip)
    latest = {}
    for r in read_jsonl(a.log):
        latest[r["path"]] = r
    only = set(open(a.paths, encoding="utf-8").read().split()) if a.paths else None
    want = [r for r in latest.values() if r.get("status") == 200 and (only is None or r["path"] in only)]
    index = os.path.join(a.out, "index.jsonl")
    have = {r["path"]: r for r in read_jsonl(index) if r.get("ok")}
    todo = [r for r in want if r["path"] not in have or have[r["path"]].get("etag") != r.get("etag")]
    print(f"[fetch] {len(want)} files ({sum(max(r.get('size', 0), 0) for r in want) / 1e6:.1f} MB); {len(todo)} to download", flush=True)
    os.makedirs(a.out, exist_ok=True)
    q = queue.Queue()
    for r in todo:
        q.put(r)
    lock = threading.Lock()
    fh = open(index, "a", encoding="utf-8")
    stats = {"ok": 0, "failed": 0}
    deadline = time.monotonic() + a.time_limit if a.time_limit else None

    def worker(ip):
        conn = None
        while True:
            if deadline and time.monotonic() > deadline:
                return
            try:
                r = q.get_nowait()
            except queue.Empty:
                return
            p = r["path"]
            rec = {"path": p, "url": "http://" + HOST + PREFIX + p, "lm": r.get("lm"), "etag": r.get("etag"), "size": r.get("size")}
            for attempt in range(4):
                try:
                    if conn is None:
                        conn = http.client.HTTPConnection(ip, 80, timeout=60)
                    conn.request("GET", PREFIX + p, headers={"Host": HOST, "User-Agent": UA, "Connection": "keep-alive"})
                    resp = conn.getresponse()
                    body = resp.read()
                    if (resp.headers.get("Connection") or "").lower() == "close":
                        conn.close()
                        conn = None
                    if resp.status != 200:
                        raise IOError(f"HTTP {resp.status}")
                    if rec["size"] is not None and rec["size"] >= 0 and len(body) != rec["size"]:
                        raise IOError(f"short read {len(body)} of {rec['size']}")
                    lm = resp.headers.get("Last-Modified")
                    dest = os.path.join(a.out, HOST, "play", p)
                    os.makedirs(os.path.dirname(dest), exist_ok=True)
                    with open(dest + ".part", "wb") as f:
                        f.write(body)
                    os.replace(dest + ".part", dest)
                    rec["sha1"] = hashlib.sha1(body).hexdigest()
                    if p.endswith(".swf"):
                        info = swfinfo.inspect(body)
                        rec["swf"] = f"{info.compression} v{info.swf_version}" if info.ok else None
                        rec["xmp"] = info.modify_yymmdd
                    rec["ok"] = True
                    rec.pop("error", None)
                    break
                except (OSError, http.client.HTTPException) as e:
                    rec.update(ok=False, error=repr(e)[:160])
                    try:
                        conn and conn.close()
                    except Exception:
                        pass
                    conn = None
                    time.sleep(1 + attempt)
            with lock:
                fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
                fh.flush()
                stats["ok" if rec.get("ok") else "failed"] += 1

    ts = [threading.Thread(target=worker, args=(ips[i % len(ips)],), daemon=True) for i in range(a.workers)]
    for t in ts:
        t.start()
    for t in ts:
        t.join()
    fh.close()
    print(f"[fetch] this run: {stats}; {q.qsize()} left", flush=True)


if __name__ == "__main__":
    main()
