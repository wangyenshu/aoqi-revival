#!/usr/bin/env python3
"""HEAD many paths on aoqi.100bt.com/play/ over kept-alive connections (update 20).

The CDN answers one HEAD in 0.6–1.6 s on a new connection and drops some of many at once;
over kept-alive connections it answers about 20 a second. Its resolver can also hand out
nodes that no longer answer, so the addresses are tried first (--ip adds one).

Writes the same log lines as `tools/live_archive.py head` (path, status, lm,
size, etag, type), resumably, so `live_archive.py fetch --log` reads it.

  python3 fasthead.py --candidates c.txt --log head.jsonl [--workers 8] [--time-limit 150]
"""
import argparse
import email.utils
import datetime as dt
import http.client
import json
import os
import queue
import socket
import threading
import time

HOST = "aoqi.100bt.com"
PREFIX = "/play/"
UA = "Mozilla/5.0 aoqi-revival archive"


def http_date(s):
    if not s:
        return None
    try:
        return email.utils.parsedate_to_datetime(s).astimezone(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    except Exception:
        return None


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
    ap.add_argument("--candidates", required=True)
    ap.add_argument("--log", required=True)
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--time-limit", type=float, default=0)
    ap.add_argument("--ip", action="append", default=[], help="a CDN address to try first")
    a = ap.parse_args()
    ips = working_ips(HOST, 80, a.ip)
    paths = [l.split("\t", 1)[0].strip() for l in open(a.candidates, encoding="utf-8") if l.strip()]
    done = set()
    if os.path.exists(a.log):
        for l in open(a.log, encoding="utf-8"):
            try:
                r = json.loads(l)
            except ValueError:
                continue
            if r.get("status") in (200, 404, 403, 410):
                done.add(r["path"])
    todo = [p for p in paths if p not in done]
    print(f"[head] {len(paths)} candidates, {len(todo)} to ask, {a.workers} workers", flush=True)
    q = queue.Queue()
    for p in todo:
        q.put(p)
    lock = threading.Lock()
    fh = open(a.log, "a", encoding="utf-8")
    stats = {"n": 0, 200: 0, 404: 0, "err": 0}
    deadline = time.monotonic() + a.time_limit if a.time_limit else None
    t0 = time.monotonic()

    def worker(ip):
        conn = None
        while True:
            if deadline and time.monotonic() > deadline:
                return
            try:
                p = q.get_nowait()
            except queue.Empty:
                return
            rec = {"path": p}
            for attempt in range(4):
                try:
                    if conn is None:
                        conn = http.client.HTTPConnection(ip, 80, timeout=15)
                    conn.request("HEAD", PREFIX + p, headers={"Host": HOST, "User-Agent": UA, "Connection": "keep-alive"})
                    r = conn.getresponse()
                    r.read()
                    h = r.headers
                    rec.update(status=r.status)
                    if r.status == 200:
                        rec.update(lm=http_date(h.get("Last-Modified")), size=int(h.get("Content-Length") or -1),
                                   etag=(h.get("ETag") or "").strip('"'), type=h.get("Content-Type"))
                    if (h.get("Connection") or "").lower() == "close":
                        conn.close()
                        conn = None
                    if r.status < 500:
                        break
                except (OSError, http.client.HTTPException) as e:
                    rec.update(status="error", error=repr(e)[:120])
                    try:
                        conn and conn.close()
                    except Exception:
                        pass
                    conn = None
                time.sleep(0.5 + attempt)
            with lock:
                fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
                stats["n"] += 1
                k = rec["status"] if rec["status"] in (200, 404) else "err"
                stats[k] += 1
                if stats["n"] % 500 == 0:
                    fh.flush()
                    print(f"  {stats['n']}/{len(todo)} found {stats[200]} missing {stats[404]} errors {stats['err']} "
                          f"{stats['n'] / (time.monotonic() - t0):.0f}/s", flush=True)

    ts = [threading.Thread(target=worker, args=(ips[i % len(ips)],), daemon=True) for i in range(a.workers)]
    for t in ts:
        t.start()
    for t in ts:
        t.join()
    fh.close()
    print(f"[head] this run: {stats['n']} asked, found {stats[200]}, missing {stats[404]}, errors {stats['err']}; "
          f"{q.qsize()} left", flush=True)


if __name__ == "__main__":
    main()
