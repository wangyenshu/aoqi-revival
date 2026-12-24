#!/usr/bin/env python3
"""Guess the shape of the answers the scenes' and activities' scripts read, from their decompiled
code, so that the server can answer the requests it has no rules for with an empty but well-formed
answer (the script then shows its panel in its first state, instead of throwing on a missing field).

For each command constant of a module (static const …:String = "90_65_1"), the handlers registered
for it (addEventListener / addEventListenerOnce on the socket client, or a callback passed with the
request) are found; the accesses to the answer's params in them, and one call deep into the
functions the params are handed to, give the paths (info.c, rl[] …). Each path becomes a field: an
Array where the code loops over it or reads its length, a String where it splits or compares it as
text, else 0; objects for the steps between. r is 1.

    infer_answers.py --dec <dir of decompiled modules (each <name>/scripts/…)> --out answers.json
                     [--only 90_65_1,37_316_1]
RECONSTRUCTED: a shape guessed from the code, not the 2014 server's answer.
"""
import argparse
import json
import os
import re

CONST = re.compile(r'(?:public|private|protected|internal)?\s*static const (\w+):String\s*=\s*"(\d+_[0-9A-Za-z_]+)"')
FUNC = re.compile(r'(?:private|public|protected|internal)?\s*(?:override\s+)?function\s+(\w+)\s*\(([^)]*)\)')


def read_all(root):
    files = {}
    for d, _, fs in os.walk(root):
        for f in fs:
            if f.endswith(".as"):
                p = os.path.join(d, f)
                try:
                    files[p] = open(p, encoding="utf-8", errors="replace").read()
                except OSError:
                    pass
    return files


def body_at(src, start):
    """The text of the braces block that starts at or after start."""
    i = src.find("{", start)
    if i < 0:
        return ""
    depth = 0
    for j in range(i, len(src)):
        c = src[j]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return src[i:j + 1]
    return src[i:]


def functions(files):
    out = {}
    for p, src in files.items():
        for m in FUNC.finditer(src):
            out.setdefault(m.group(1), []).append((p, m.group(2), body_at(src, m.end())))
    return out


ACCESS = r'(?:\.(\w+)|\[\s*"(\w+)"\s*\])'

# The declared types of the fields of the module being read (private var _list:Array …): a path
# stored in an Array field is a list.
FIELD_TYPES = {}


def paths_of(body, var):
    """Access paths rooted at var (var.a.b, var["a"]["b"]) with how the last step is used."""
    found = []
    for m in re.finditer(r'\b' + re.escape(var) + r'((?:' + ACCESS + r')+)', body):
        steps = [a or b for a, b in re.findall(ACCESS, m.group(1))]
        rest = body[m.end():m.end() + 40]
        before = body[max(0, m.start() - 30):m.start()]
        kind = "num"
        if re.match(r'\s*\.(length|forEach|map|filter|indexOf|concat|slice|sort|push)\b', rest) or re.search(r'for each\s*\(\s*[\w:\s]*\s+in\s*$', before) or re.search(r'for\s*\(\s*\w+\s+in\s*$', before):
            kind = "arr"
        elif re.match(r'\s*\.(split|charAt|substr|substring|toLowerCase)\b', rest) or re.match(r'\s*[=!]==?\s*"', rest):
            kind = "str"
        # a method of a value is not a field of it
        while steps and steps[-1] in ("length", "split", "indexOf", "forEach", "map", "filter", "hasOwnProperty", "toString", "concat", "slice", "push", "charAt", "substr", "substring"):
            steps.pop()
        if steps:
            found.append((steps, kind))
    return found


def add(shape, steps, kind):
    """Puts the path into the shape; an int step is an element of a list (x[0] read as an object)."""
    node = shape
    for i, s in enumerate(steps):
        last = i == len(steps) - 1
        if s in ("r", "callback", "hasOwnProperty", "changedVars", "user"):
            return
        if isinstance(s, int):
            if not isinstance(node, list):
                return
            while len(node) <= s:
                node.append({})
            if last:
                return
            if not isinstance(node[s], dict):
                return
            node = node[s]
            continue
        if not isinstance(node, dict):
            return
        nxt = steps[i + 1] if not last else None
        if last:
            if s not in node or not isinstance(node[s], (dict, list)):
                node[s] = [] if kind == "arr" else ("" if kind == "str" else 0)
        else:
            if isinstance(nxt, int):
                if not isinstance(node.get(s), list):
                    node[s] = []
            elif not isinstance(node.get(s), dict):
                if isinstance(node.get(s), list):
                    return
                node[s] = {}
            node = node[s]


def split_args(src, i):
    """The arguments of a call whose ( is just before i."""
    args, depth, cur = [], 0, []
    for j in range(i, min(len(src), i + 4000)):
        c = src[j]
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                args.append("".join(cur))
                return args
            depth -= 1
        if c == "," and depth == 0:
            args.append("".join(cur))
            cur = []
            continue
        cur.append(c)
    return args


def handler_bodies(cname, src, funcs, all_srcs):
    """Bodies that handle the command named cname in src (by listener name or an inline function)."""
    out = []
    for m in re.finditer(r'addEventListener(?:Once)?\s*\(\s*(?:[\w.]+\s*,\s*)?[\w.]*\b' + cname + r'\s*,\s*(?:this\.)?(\w+|function\s*\(([^)]*)\))', src):
        if m.group(1).startswith("function"):
            par = (m.group(2) or "param1").split(":")[0].strip()
            out.append((par, body_at(src, m.end() - 1)))
        else:
            for _, params, body in funcs.get(m.group(1), []):
                par = params.split(":")[0].strip() if params else "param1"
                out.append((par, body))
    # the command and its callback given together: onServiceRspn(Client.cmdX, function(param1:Object) …)
    # or (Client.cmdX, this.onX) — the callback gets the params
    for m in re.finditer(r'\b' + cname + r'\s*,\s*function\s*\(([^)]*)\)', src):
        hpar = (m.group(1) or "param1").split(",")[0].split(":")[0].strip()
        out.append((hpar + "#direct", body_at(src, m.end())))
    for m in re.finditer(r'\b' + cname + r'\s*,\s*(?:this\.)?([a-z]\w*)\s*[,)]', src):
        for _, hp, hbody in funcs.get(m.group(1), []):
            hpar = hp.split(",")[0].split(":")[0].strip() if hp else "param1"
            out.append((hpar + "#direct", hbody))
    # a client method that sends the command and takes a callback: client.getInfo(this.onInfo)
    for f, fl in funcs.items():
        for _, params, body in fl:
            if not re.search(r'\b' + cname + r'\b', body):
                continue
            plist = [x.strip() for x in params.split(",")] if params.strip() else []
            idx = [i for i, x in enumerate(plist) if ":Function" in x]
            if not idx:
                continue
            for other in all_srcs:
                for cm in re.finditer(r'\.' + f + r'\s*\(', other):
                    args = split_args(other, cm.end())
                    for i in idx:
                        if i >= len(args):
                            continue
                        arg = args[i].strip()
                        im = re.match(r'(?:this\.)?(\w+)$', arg)
                        if im:
                            for _, hp, hbody in funcs.get(im.group(1), []):
                                hpar = hp.split(":")[0].strip() if hp else "param1"
                                out.append((hpar + "#direct", hbody))
                        fm = re.match(r'function\s*\(([^)]*)\)', arg)
                        if fm:
                            hpar = (fm.group(1) or "param1").split(":")[0].strip()
                            out.append((hpar + "#direct", body_at(arg, 0)))
    return out


def collect(shape, funcs, body, var, prefix, depth, seen):
    """The paths read from var in body (with prefix), through local aliases and calls (depth deep)."""
    key = (id(body), var, tuple(prefix))
    if key in seen:
        return
    seen.add(key)
    for steps, kind in paths_of(body, var):
        add(shape, prefix + steps, kind)
    # var x:Object = var.a.b;  /  x = var["a"];  (var x:Array = …, … as Array: a list; x[0] read
    # or handed on: its first elements, objects)
    for m in re.finditer(r'\b(\w+)\s*(?::(\w+))?\s*=\s*' + re.escape(var) + r'(?P<path>(?:' + ACCESS + r')+)\s*(?:as\s+(?P<cast>\w+)\s*)?;', body):
        sub = [a or b for a, b in re.findall(ACCESS, m.group("path"))]
        if m.group(1) == var:
            continue
        typ = m.group("cast") or m.group(2) or FIELD_TYPES.get(m.group(1), "")
        if typ == "Array":
            add(shape, prefix + sub, "arr")
            for im in sorted(set(int(x) for x in re.findall(r'\b' + re.escape(m.group(1)) + r'\[\s*(\d+)\s*\]', body)))[:8]:
                add(shape, prefix + sub + [im], "num")
                collect(shape, funcs, body, f"{m.group(1)}[{im}]", prefix + sub + [im], depth, seen)
        elif typ == "String":
            add(shape, prefix + sub, "str")
        collect(shape, funcs, body, m.group(1), prefix + sub, depth, seen)
    # var x:Object = var;
    for m in re.finditer(r'\b(\w+)\s*(?::\w+)?\s*=\s*' + re.escape(var) + r'\s*;', body):
        if m.group(1) != var:
            collect(shape, funcs, body, m.group(1), prefix, depth, seen)
    if depth <= 0:
        return
    # f(var), f(var.a), this.x.f(var["a"], …): the first argument
    for m in re.finditer(r'\.?(\w+)\s*\(\s*' + re.escape(var) + r'((?:' + ACCESS + r')*)\s*[,)]', body):
        sub = [a or b for a, b in re.findall(ACCESS, m.group(2))]
        for _, params, fbody in funcs.get(m.group(1), [])[:3]:
            fpar = params.split(",")[0].split(":")[0].strip() if params else ""
            if fpar:
                collect(shape, funcs, fbody, fpar, prefix + sub, depth - 1, seen)


def infer(files, funcs, cname, cmd):
    shape = {}
    seen = set()
    srcs = list(files.values())
    for p, src in files.items():
        if cname not in src:
            continue
        for par, body in handler_bodies(cname, src, funcs, srcs):
            if par.endswith("#direct"):
                collect(shape, funcs, body, par[:-7], [], 2, seen)
            else:
                collect(shape, funcs, body, par + ".params", [], 2, seen)
                for m in re.finditer(r'\b(\w+)\s*(?::\w+)?\s*=\s*' + re.escape(par) + r'\.params\s*;', body):
                    collect(shape, funcs, body, m.group(1), [], 2, seen)
                for m in re.finditer(r'\.?(\w+)\s*\(\s*' + re.escape(par) + r'\.params((?:' + ACCESS + r')*)\s*[,)]', body):
                    sub = [a or b for a, b in re.findall(ACCESS, m.group(2))]
                    for _, params, fbody in funcs.get(m.group(1), [])[:3]:
                        fpar = params.split(",")[0].split(":")[0].strip() if params else ""
                        if fpar:
                            collect(shape, funcs, fbody, fpar, sub, 1, seen)
    return shape


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dec", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", default="")
    a = ap.parse_args()
    only = set(x for x in a.only.split(",") if x)
    out = {}
    for mod in sorted(os.listdir(a.dec)):
        files = read_all(os.path.join(a.dec, mod))
        if not files:
            continue
        funcs = functions(files)
        FIELD_TYPES.clear()
        for src in files.values():
            for fm in re.finditer(r'\b(?:private|public|protected|internal)\s+var\s+(\w+)\s*:\s*(\w+)', src):
                FIELD_TYPES[fm.group(1)] = fm.group(2)
        consts = {}
        for src in files.values():
            for m in CONST.finditer(src):
                consts[m.group(1)] = m.group(2)
        for cname, cmd in consts.items():
            if only and cmd not in only:
                continue
            shape = infer(files, funcs, cname, cmd)
            if cmd in out:
                for k, v in shape.items():
                    out[cmd]["shape"].setdefault(k, v)
            else:
                out[cmd] = {"module": mod, "shape": shape}
    json.dump(out, open(a.out, "w", encoding="utf-8"), ensure_ascii=False, indent=1, sort_keys=True)
    print(f"{len(out)} commands, {sum(1 for v in out.values() if v['shape'])} with fields")


if __name__ == "__main__":
    main()
