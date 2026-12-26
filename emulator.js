"use strict";
(() => {
  // server/src/core/clock.ts
  var CHINA_MS = 8 * 36e5;
  var chinaDay = (ms) => new Date(ms + CHINA_MS).toISOString().slice(0, 10);
  var GameClock = class {
    /** The anchor day, or null for the real time. */
    anchor;
    startedAt;
    realNow;
    constructor(anchor, realNow = Date.now) {
      this.anchor = !anchor ? null : typeof anchor === "string" ? parseAnchor(anchor) : anchor;
      this.realNow = realNow;
      this.startedAt = realNow();
    }
    /** The real time (no anchor). */
    get real() {
      return this.anchor === null;
    }
    now() {
      if (!this.anchor) return new Date(this.realNow());
      return new Date(this.anchor.getTime() + (this.realNow() - this.startedAt));
    }
    /** Seconds since 1970, the usual on-the-wire form. */
    unix() {
      return Math.floor(this.now().getTime() / 1e3);
    }
    /** Offset to add to the real clock, for clients that read local time. */
    offsetMs() {
      return this.now().getTime() - this.realNow();
    }
    /** Today, a China day. */
    today() {
      return chinaDay(this.now().getTime());
    }
  };
  function parseAnchor(s) {
    const m = /^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2}))?)?$/.exec(s.trim());
    if (!m) throw new Error(`anchor date must look like 2012-08-15 or 2012-08-15T10:00, got ${s}`);
    const [, y, mo, d, h = "10", mi = "00", se = "00"] = m;
    return new Date(Date.UTC(+y, +mo - 1, +d, +h - 8, +mi, +se));
  }
  var ANCHORED_BEFORE = Date.UTC(2015, 0, 1);

  // server/src/core/codec.ts
  var rawCodec = {
    name: "raw",
    decode: (frame) => ({ cmd: "raw", raw: frame }),
    encode: (msg) => {
      if (!msg.raw) throw new Error(`raw codec cannot encode cmd ${String(msg.cmd)} without raw bytes`);
      return msg.raw;
    }
  };

  // server/src/core/framing.ts
  var FramingError = class extends Error {
  };
  var FrameSplitter = class {
    // What has come and is not yet a whole frame, in the pieces it came in: joined only once a
    // frame is whole (piece by piece joining copies the whole pending frame for every piece).
    parts = [];
    size = 0;
    /** The length of the frame at the front, once its header has come. */
    want = 0;
    spec;
    constructor(spec) {
      this.spec = spec;
    }
    get pending() {
      return this.size;
    }
    /** Feed received bytes; returns every complete frame (header included). */
    push(chunk) {
      if (!this.spec) return chunk.length ? [chunk.slice()] : [];
      if (chunk.length) {
        this.parts.push(chunk.slice());
        this.size += chunk.length;
      }
      const need = Math.max(this.spec.lengthOffset + this.spec.lengthBytes, this.spec.headerBytes);
      if (this.size < need) return [];
      if (!this.want) this.want = this.frameLength(this.head(need), 0);
      if (this.size < this.want) return [];
      const buf = this.parts.length === 1 ? this.parts[0] : concatParts(this.parts, this.size);
      const frames = [];
      let off = 0;
      while (buf.length - off >= need) {
        const total2 = this.frameLength(buf.subarray(off, off + need), off);
        if (buf.length - off < total2) break;
        frames.push(buf.slice(off, off + total2));
        off += total2;
      }
      const rest = buf.subarray(off);
      this.parts = rest.length ? [rest.slice()] : [];
      this.size = rest.length;
      this.want = rest.length >= need ? this.frameLength(rest.subarray(0, need), off) : 0;
      return frames;
    }
    /** The first n pending bytes (n is a header's few bytes). */
    head(n) {
      if (this.parts[0].length >= n) return this.parts[0];
      const out = new Uint8Array(n);
      let at = 0;
      for (const p of this.parts) {
        const take2 = Math.min(p.length, n - at);
        out.set(p.subarray(0, take2), at);
        at += take2;
        if (at === n) break;
      }
      return out;
    }
    /** A frame's whole length from its header. */
    frameLength(head, off) {
      const { lengthOffset, lengthBytes, littleEndian, lengthIncludesHeader, headerBytes } = this.spec;
      const need = Math.max(lengthOffset + lengthBytes, headerBytes);
      const view = new DataView(head.buffer, head.byteOffset, need);
      let len = lengthBytes === 1 ? view.getUint8(lengthOffset) : lengthBytes === 2 ? view.getUint16(lengthOffset, littleEndian) : view.getUint32(lengthOffset, littleEndian);
      len += this.spec.adjust ?? 0;
      const total2 = lengthIncludesHeader ? len : headerBytes + len;
      if (total2 < need || total2 > (this.spec.maxFrame ?? 4 * 1024 * 1024)) {
        throw new FramingError(`implausible frame length ${total2} at stream offset ${off}`);
      }
      return total2;
    }
  };
  function concatParts(parts, size) {
    const out = new Uint8Array(size);
    let at = 0;
    for (const p of parts) {
      out.set(p, at);
      at += p.length;
    }
    return out;
  }

  // server/src/core/bytes.ts
  var enc = new TextEncoder();
  var dec = new TextDecoder("utf-8", { fatal: false });
  function utf8(s) {
    return enc.encode(s);
  }
  function fromUtf8(b) {
    return dec.decode(b);
  }
  function concat(...parts) {
    const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
    let o = 0;
    for (const p of parts) {
      out.set(p, o);
      o += p.length;
    }
    return out;
  }
  var HEX = Array.from({ length: 256 }, (_, i) => i.toString(16).padStart(2, "0"));
  function toHex(b, max = Infinity) {
    const n = Math.min(b.length, max);
    const parts = new Array(n);
    for (let i = 0; i < n; i++) parts[i] = HEX[b[i]];
    const s = parts.join("");
    return n < b.length ? s + "\u2026" : s;
  }
  function asciiPreview(b, max = 256) {
    let s = "";
    for (let i = 0; i < Math.min(b.length, max); i++) {
      const c = b[i];
      s += c >= 32 && c < 127 ? String.fromCharCode(c) : ".";
    }
    return s;
  }
  function looksLikeText(b) {
    if (b.length === 0) return false;
    const s = fromUtf8(b);
    let bad = 0;
    for (const ch of s) {
      const c = ch.codePointAt(0);
      if (c === 65533 || c < 32 && c !== 9 && c !== 10 && c !== 13 && c !== 0) bad++;
    }
    return bad / s.length < 0.05;
  }

  // server/src/core/policy.ts
  var POLICY_REQUEST = "<policy-file-request/>";
  function isPolicyRequest(chunk) {
    return chunk.length >= POLICY_REQUEST.length && fromUtf8(chunk.subarray(0, POLICY_REQUEST.length)) === POLICY_REQUEST;
  }
  function policyResponse(ports = "*") {
    const xml = `<?xml version="1.0"?><!DOCTYPE cross-domain-policy SYSTEM "/xml/dtds/cross-domain-policy.dtd"><cross-domain-policy><site-control permitted-cross-domain-policies="master-only"/><allow-access-from domain="*" to-ports="${ports}"/></cross-domain-policy>`;
    return utf8(xml + "\0");
  }

  // server/src/core/recorder.ts
  function frameRecord(session, port, dir, bytes, note, maxHex = 4096) {
    const r = { t: (/* @__PURE__ */ new Date()).toISOString(), session, port, dir, len: bytes?.length ?? 0 };
    if (bytes) {
      r.hex = toHex(bytes, maxHex);
      r.text = looksLikeText(bytes) ? fromUtf8(bytes.subarray(0, maxHex)) : asciiPreview(bytes, 128);
    }
    if (note) r.note = note;
    return r;
  }
  var NullRecorder = class {
    keeps = false;
    record() {
    }
  };
  var MemoryRecorder = class {
    records = [];
    max;
    constructor(max = 0) {
      this.max = max;
    }
    record(r) {
      this.records.push(r);
      if (this.max && this.records.length > this.max + (this.max >> 2)) this.records.splice(0, this.records.length - this.max);
    }
  };
  var ConsoleRecorder = class {
    record(r) {
      const head = `[${r.port}#${r.session}] ${r.dir.padEnd(5)} ${String(r.len).padStart(6)}B`;
      console.log(r.note ? `${head} ${r.note}` : `${head} ${r.text ?? ""}`.slice(0, 220));
    }
  };
  var TeeRecorder = class {
    sinks;
    constructor(...sinks) {
      this.sinks = sinks;
    }
    record(r) {
      for (const s of this.sinks) s.record(r);
    }
  };

  // server/src/core/store.ts
  var MemoryStore = class {
    map = /* @__PURE__ */ new Map();
    async get(key2) {
      const v = this.map.get(key2);
      return v === void 0 ? void 0 : JSON.parse(v);
    }
    async set(key2, value) {
      this.map.set(key2, JSON.stringify(value));
    }
    async setText(key2, json) {
      this.map.set(key2, json);
    }
    async delete(key2) {
      this.map.delete(key2);
    }
    async keys(prefix = "") {
      return [...this.map.keys()].filter((k) => k.startsWith(prefix)).sort();
    }
  };

  // server/src/core/emulator.ts
  var Session = class {
    id;
    port;
    link;
    emu;
    /** Per-connection game state (user id, current map, …). */
    data = {};
    closed = false;
    splitter;
    first = true;
    constructor(id, port, link, emu) {
      this.id = id;
      this.port = port;
      this.link = link;
      this.emu = emu;
      this.splitter = new FrameSplitter(emu.framing);
    }
    /** Bytes arrived from the client. */
    receive(chunk) {
      if (this.closed || chunk.length === 0) return;
      if (this.first) {
        this.first = false;
        if (this.emu.answerPolicy && isPolicyRequest(chunk)) {
          this.note("policy request answered");
          this.link.send(policyResponse());
          this.close();
          return;
        }
      }
      let frames;
      try {
        frames = this.splitter.push(chunk);
      } catch (e) {
        if (!(e instanceof FramingError)) throw e;
        this.note(`framing error: ${e.message}; switch --framing or fix the spec`);
        if (this.emu.recorder.keeps !== false) this.emu.recorder.record(frameRecord(this.id, this.port, "in", chunk, "unframed bytes"));
        this.close();
        return;
      }
      for (const frame of frames) {
        if (this.emu.recorder.keeps !== false) this.emu.recorder.record(frameRecord(this.id, this.port, "in", frame));
        let msg;
        try {
          msg = this.emu.codec.decode(frame);
        } catch (e) {
          this.note(`decode failed: ${e.message}`);
          continue;
        }
        this.emu.dispatch(this, msg);
      }
    }
    send(msg) {
      this.sendBytes(this.emu.codec.encode(msg), msg.raw ? void 0 : `cmd ${String(msg.cmd)}`);
    }
    sendBytes(bytes, note) {
      if (this.closed) return;
      if (this.emu.recorder.keeps !== false) this.emu.recorder.record(frameRecord(this.id, this.port, "out", bytes, note));
      this.link.send(bytes);
    }
    note(text) {
      if (this.emu.recorder.keeps !== false) this.emu.recorder.record(frameRecord(this.id, this.port, "event", null, text));
    }
    close() {
      if (this.closed) return;
      this.closed = true;
      this.link.close();
      this.emu.detach(this);
    }
  };
  var Emulator = class {
    framing;
    codec;
    clock;
    store;
    recorder;
    answerPolicy;
    sessions = /* @__PURE__ */ new Set();
    handlers = /* @__PURE__ */ new Map();
    connectHooks = [];
    closeHooks = [];
    fallback = (s, m) => s.note(`unhandled cmd ${String(m.cmd)}`);
    nextId = 1;
    constructor(opts = {}) {
      this.framing = opts.framing ?? null;
      this.codec = opts.codec ?? rawCodec;
      this.clock = opts.clock ?? new GameClock();
      this.store = opts.store ?? new MemoryStore();
      this.recorder = opts.recorder ?? new MemoryRecorder();
      this.answerPolicy = opts.answerPolicy ?? true;
    }
    /** Register a handler for a command, optionally only on one port. */
    on(cmd, handler, port) {
      this.handlers.set(`${port ?? "*"}:${String(cmd)}`, handler);
      return this;
    }
    /** Handler for every command nobody registered (default: log it). */
    onUnhandled(handler) {
      this.fallback = handler;
      return this;
    }
    onConnect(hook) {
      this.connectHooks.push(hook);
      return this;
    }
    onClose(hook) {
      this.closeHooks.push(hook);
      return this;
    }
    /** A transport accepted a connection. */
    attach(link, port) {
      const s = new Session(this.nextId++, port, link, this);
      this.sessions.add(s);
      s.note(`connected from ${link.remote}`);
      for (const h of this.connectHooks) h(s);
      return s;
    }
    detach(s) {
      if (!this.sessions.delete(s)) return;
      s.closed = true;
      s.note("closed");
      for (const h of this.closeHooks) h(s);
    }
    dispatch(s, msg) {
      const key2 = String(msg.cmd);
      const h = this.handlers.get(`${s.port}:${key2}`) ?? this.handlers.get(`*:${key2}`) ?? this.fallback;
      Promise.resolve().then(() => h(s, msg, this)).catch((e) => s.note(`handler for ${key2} threw: ${e.stack ?? String(e)}`));
    }
    /** Send to every session matching the filter (e.g. everyone on the same map). */
    broadcast(msg, filter = () => true) {
      for (const s of this.sessions) if (filter(s)) s.send(msg);
    }
  };

  // server/src/core/amf3.ts
  var Amf3TypedObject = class {
    className;
    values;
    constructor(className, values) {
      this.className = className;
      this.values = values;
    }
  };
  var INT_MIN = -(1 << 28);
  var INT_MAX = (1 << 28) - 1;
  var AMF3_MAX_COST = 2e6;
  var AMF3_MAX_DEPTH = 32;
  var Amf3Reader = class _Amf3Reader {
    view;
    bytes;
    pos;
    strings = [];
    objects = [];
    traits = [];
    static dec = new TextDecoder("utf-8");
    /** The cost so far, each finished array/object's own, those being read, and the depth. */
    cost = 0;
    costs = /* @__PURE__ */ new WeakMap();
    reading = /* @__PURE__ */ new WeakSet();
    depth = 0;
    spend(n) {
      this.cost += n;
      if (this.cost > AMF3_MAX_COST) throw new RangeError("AMF3: value too large");
    }
    /** A reference to a value read before: what it cost, again; not one still being read. */
    ref(v) {
      if (v !== null && typeof v === "object") {
        if (this.reading.has(v)) throw new RangeError("AMF3: cyclic reference");
        this.spend(this.costs.get(v) ?? 1);
      } else if (typeof v === "string") this.spend(v.length + 1);
      else this.spend(1);
      return v;
    }
    /** An array or object: read as one more level, its cost kept for references to it. */
    composite(v, fill) {
      if (++this.depth > AMF3_MAX_DEPTH) throw new RangeError("AMF3: nested too deep");
      const start = this.cost;
      this.reading.add(v);
      try {
        fill();
      } finally {
        this.reading.delete(v);
        this.depth--;
      }
      this.costs.set(v, this.cost - start + 1);
      return v;
    }
    constructor(bytes, pos = 0) {
      this.bytes = bytes;
      this.view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
      this.pos = pos;
    }
    u8() {
      if (this.pos >= this.bytes.length) throw new RangeError("AMF3: unexpected end of data");
      return this.bytes[this.pos++];
    }
    u29() {
      let n = 0;
      for (let i = 0; i < 3; i++) {
        const b = this.u8();
        if (b < 128) return n << 7 | b;
        n = n << 7 | b & 127;
      }
      return n << 8 | this.u8();
    }
    str() {
      const h = this.u29();
      if ((h & 1) === 0) {
        const r = this.strings[h >> 1];
        this.spend((r?.length ?? 0) + 1);
        return r;
      }
      const len = h >> 1;
      if (len === 0) return "";
      const s = _Amf3Reader.dec.decode(this.bytes.subarray(this.pos, this.pos + len));
      this.pos += len;
      this.spend(s.length + 1);
      this.strings.push(s);
      return s;
    }
    read() {
      const marker = this.u8();
      this.spend(1);
      switch (marker) {
        case 0:
          return void 0;
        case 1:
          return null;
        case 2:
          return false;
        case 3:
          return true;
        case 4: {
          const n = this.u29();
          return n & 268435456 ? n - 536870912 : n;
        }
        case 5: {
          const d = this.view.getFloat64(this.pos);
          this.pos += 8;
          return d;
        }
        case 6:
          return this.str();
        case 7:
        case 11: {
          const h = this.u29();
          if ((h & 1) === 0) return this.ref(this.objects[h >> 1]);
          const s = _Amf3Reader.dec.decode(this.bytes.subarray(this.pos, this.pos + (h >> 1)));
          this.pos += h >> 1;
          this.spend(s.length);
          this.objects.push(s);
          return s;
        }
        case 8: {
          const h = this.u29();
          if ((h & 1) === 0) return this.ref(this.objects[h >> 1]);
          const d = new Date(this.view.getFloat64(this.pos));
          this.pos += 8;
          this.objects.push(d);
          return d;
        }
        case 9:
          return this.array();
        case 10:
          return this.object();
        case 12: {
          const h = this.u29();
          if ((h & 1) === 0) return this.ref(this.objects[h >> 1]);
          const b = this.bytes.slice(this.pos, this.pos + (h >> 1));
          this.pos += h >> 1;
          this.spend(b.length);
          this.costs.set(b, b.length + 1);
          this.objects.push(b);
          return b;
        }
        default:
          throw new Error(`AMF3: unsupported marker 0x${marker.toString(16)} at ${this.pos - 1}`);
      }
    }
    array() {
      const h = this.u29();
      if ((h & 1) === 0) return this.ref(this.objects[h >> 1]);
      const dense = h >> 1;
      const assoc = {};
      let hasAssoc = false;
      const out = [];
      this.objects.push(out);
      return this.composite(out, () => {
        for (; ; ) {
          const key2 = this.str();
          if (key2 === "") break;
          assoc[key2] = this.read();
          hasAssoc = true;
        }
        for (let i = 0; i < dense; i++) out.push(this.read());
        if (hasAssoc) Object.assign(out, assoc);
      });
    }
    object() {
      const h = this.u29();
      if ((h & 1) === 0) return this.ref(this.objects[h >> 1]);
      let t;
      if ((h & 2) === 0) {
        t = this.traits[h >> 2];
      } else {
        t = {
          externalizable: (h & 4) !== 0,
          dynamic: (h & 8) !== 0,
          className: this.str(),
          members: []
        };
        const count = h >> 4;
        for (let i = 0; i < count; i++) t.members.push(this.str());
        this.traits.push(t);
      }
      if (t.externalizable) throw new Error(`AMF3: externalizable class ${t.className} not supported`);
      const values = {};
      const result = t.className ? new Amf3TypedObject(t.className, values) : values;
      this.objects.push(result);
      if (result !== values) this.reading.add(values);
      try {
        return this.composite(result, () => {
          for (const m of t.members) values[m] = this.read();
          if (t.dynamic) {
            for (; ; ) {
              const key2 = this.str();
              if (key2 === "") break;
              values[key2] = this.read();
            }
          }
        });
      } finally {
        if (result !== values) this.reading.delete(values);
      }
    }
  };
  var Amf3Writer = class _Amf3Writer {
    buf = new Uint8Array(256);
    len = 0;
    strings = /* @__PURE__ */ new Map();
    objects = /* @__PURE__ */ new Map();
    static enc = new TextEncoder();
    ensure(n) {
      if (this.len + n <= this.buf.length) return;
      let size = this.buf.length * 2;
      while (size < this.len + n) size *= 2;
      const next = new Uint8Array(size);
      next.set(this.buf.subarray(0, this.len));
      this.buf = next;
    }
    u8(b) {
      this.ensure(1);
      this.buf[this.len++] = b & 255;
    }
    u29(n) {
      n &= 536870911;
      if (n < 128) this.u8(n);
      else if (n < 16384) {
        this.u8(n >> 7 | 128);
        this.u8(n & 127);
      } else if (n < 2097152) {
        this.u8(n >> 14 | 128);
        this.u8(n >> 7 & 127 | 128);
        this.u8(n & 127);
      } else {
        this.u8(n >> 22 | 128);
        this.u8(n >> 15 & 127 | 128);
        this.u8(n >> 8 & 127 | 128);
        this.u8(n & 255);
      }
    }
    f64(d) {
      this.ensure(8);
      new DataView(this.buf.buffer).setFloat64(this.len, d);
      this.len += 8;
    }
    str(s) {
      if (s === "") {
        this.u29(1);
        return;
      }
      const ref = this.strings.get(s);
      if (ref !== void 0) {
        this.u29(ref << 1);
        return;
      }
      this.strings.set(s, this.strings.size);
      const b = _Amf3Writer.enc.encode(s);
      this.u29(b.length << 1 | 1);
      this.ensure(b.length);
      this.buf.set(b, this.len);
      this.len += b.length;
    }
    ref(o) {
      const r = this.objects.get(o);
      if (r !== void 0) {
        this.u29(r << 1);
        return true;
      }
      this.objects.set(o, this.objects.size);
      return false;
    }
    write(v) {
      if (v === void 0) this.u8(0);
      else if (v === null) this.u8(1);
      else if (v === false) this.u8(2);
      else if (v === true) this.u8(3);
      else if (typeof v === "number") {
        if (Number.isInteger(v) && v >= INT_MIN && v <= INT_MAX && !Object.is(v, -0)) {
          this.u8(4);
          this.u29(v);
        } else {
          this.u8(5);
          this.f64(v);
        }
      } else if (typeof v === "bigint") {
        this.u8(5);
        this.f64(Number(v));
      } else if (typeof v === "string") {
        this.u8(6);
        this.str(v);
      } else if (v instanceof Date) {
        this.u8(8);
        if (!this.ref(v)) {
          this.u29(1);
          this.f64(v.getTime());
        }
      } else if (v instanceof Uint8Array) {
        this.u8(12);
        if (!this.ref(v)) {
          this.u29(v.length << 1 | 1);
          this.ensure(v.length);
          this.buf.set(v, this.len);
          this.len += v.length;
        }
      } else if (Array.isArray(v)) {
        this.u8(9);
        if (!this.ref(v)) {
          this.u29(v.length << 1 | 1);
          for (const k of Object.keys(v)) if (!/^\d+$/.test(k)) {
            this.str(k);
            this.write(v[k]);
          }
          this.str("");
          for (const item of v) this.write(item);
        }
      } else if (v instanceof Amf3TypedObject) {
        this.u8(10);
        if (!this.ref(v)) {
          const keys = Object.keys(v.values);
          this.u29(keys.length << 4 | 3);
          this.str(v.className);
          for (const k of keys) this.str(k);
          for (const k of keys) this.write(v.values[k]);
        }
      } else if (typeof v === "object") {
        this.u8(10);
        if (!this.ref(v)) {
          this.u29(11);
          this.str("");
          for (const [k, val] of Object.entries(v)) {
            if (val === void 0 || typeof val === "function") continue;
            this.str(k);
            this.write(val);
          }
          this.str("");
        }
      } else {
        this.u8(0);
      }
      return this;
    }
    bytes() {
      return this.buf.slice(0, this.len);
    }
  };
  function amf3Encode(v) {
    return new Amf3Writer().write(v).bytes();
  }
  function amf3Decode(bytes, pos = 0) {
    const r = new Amf3Reader(bytes, pos);
    const value = r.read();
    return { value, end: r.pos };
  }

  // server/src/game/sfs2014/protocol.ts
  var SALT = [88];
  var Up = {
    AsObj: 10002,
    Hit: 10011,
    JoinRoom: 10012,
    LeaveRoom: 10013,
    Login: 10016,
    Logout: 10017,
    PubMsg: 10020,
    SetRvars: 10027,
    SetUvars: 10028,
    XtReq: 10033,
    XtReqB: 10034
  };
  var Down = {
    createRmKO: 20015,
    dataObj: 20016,
    dmnMsg: 20017,
    joinKO: 20018,
    joinOK: 20019,
    leaveRoom: 20020,
    logKO: 20021,
    logout: 20023,
    pubMsg: 20026,
    rVarsUpdate: 20034,
    uER: 20036,
    userGone: 20037,
    uVarsUpdate: 20039,
    xtRes: 20041,
    crossDomain: 20042,
    xtResB: 20043
  };
  var EXT_NAMES = {
    0: "StartupExtension",
    1: "UserExtension",
    2: "PJXExtension",
    3: "MaterialExtension",
    4: "BuddyManagerExtension",
    5: "HolidayExtension",
    6: "TaskExtension",
    11: "TitleExtension",
    12: "SurveyExtension",
    13: "OneOffExtension",
    14: "ConnectTestExtension",
    15: "FbExtension",
    16: "ArenaExtension",
    17: "UserDisplayExtension",
    18: "SmallGameExtension",
    19: "WarriorTowerExtension",
    20: "EnergyExtension",
    21: "VipExtension",
    23: "PetCollectionExtension",
    24: "ShootExtension",
    25: "BuddyExtension",
    26: "HouseExtension",
    27: "QiQiExtension",
    28: "MoneyCatExtension",
    29: "BossExtension",
    30: "NpcBuddyExtension",
    31: "SwimmingExtension",
    32: "StoneExtension",
    33: "GiftBagExtension",
    34: "RealNameExtension",
    35: "CardExtension",
    36: "VotingExtension",
    37: "ActivityExtension",
    38: "BuddyInviteExtension",
    39: "SignInExtension",
    40: "DreamMonsterExtension",
    41: "DreamTeamExtension",
    42: "FarmExtension",
    43: "RollFightExtension",
    44: "MultiPetMeleeExtension",
    45: "LuanDouPetExtension",
    46: "HuaHuaExtension",
    47: "SpecialTrainExtension",
    48: "FreshManExtension",
    49: "MichelinExtension",
    50: "FanFanExtension",
    51: "TingTingExtension",
    52: "TempExtension",
    53: "DaXunYouExtension",
    54: "QuizeExtension",
    55: "AntiAddictionExtension",
    56: "MoneyExtension",
    57: "GreatSeaRouteExtension",
    58: "FisheryExtension",
    59: "TTExtension",
    60: "TransfigurationExtension",
    61: "TSExtension",
    62: "MailBoxExtension",
    63: "RidePetExtension",
    64: "BaTianExtension",
    65: "PetTowerExtension",
    66: "ExtremeTrainExtention",
    67: "TowerExtention",
    68: "SecretStoreExtension",
    69: "LuckGodExtension",
    70: "StarlitPalaceExtension",
    71: "FlyExtension",
    72: "KPExtension",
    73: "StockExtension",
    74: "MasterApprenticeExtension",
    75: "AllStarExtension",
    76: "UserBuffExtension",
    77: "SingleBossExtension",
    78: "DragonTownExtension",
    79: "DragonTownFightExtension",
    80: "BreachFormationExtension",
    81: "CampFightExtension",
    82: "SuperStarExtension",
    83: "BudDomainExtension",
    84: "LotteryExtension",
    85: "SuperTeamExtension",
    86: "FarmActivityExtension",
    87: "MainPetUltraEvolveExtension",
    88: "VipActivityExtension",
    89: "PayActivityExtension",
    90: "NewTempActivityExtension",
    91: "LoginActivityExtension",
    92: "DailyRankExtension",
    93: "AoQiZhanJiExtension",
    94: "FairyPkExtension",
    95: "TeamExtension",
    96: "ChatExtension",
    97: "CampFightV2Extension",
    98: "GiftBoxExtension",
    99: "RecommendExtension",
    100: "PetParkExtension",
    101: "DuelGroupExtension",
    102: "HeroIslandExtension",
    103: "CommentExtension",
    104: "GymExtension",
    105: "UnderCityExtension",
    106: "AuctionCenterExtension",
    107: "SendPetGiftExtension",
    108: "AoqiSafeExtension",
    109: "NobleClubExtension",
    110: "XiaoMoEvolveExtension",
    111: "AoQiLabelExtension",
    112: "TreasureExtension",
    113: "PokerExtension",
    114: "JewelExtension",
    115: "TimelinessExtension",
    116: "StallExtension",
    117: "AchievementExtension",
    118: "RenameExtension",
    119: "AllRoundPKExtension",
    120: "LiveCommentingExtension",
    121: "MasterExtension",
    122: "HunTianTrainingExtension",
    123: "QuestionNaireExtension",
    124: "SetGainExtension",
    125: "HomeLandExtension",
    126: "PetTryUseExtension",
    127: "FightDrillFieldExtension",
    128: "WeeklyStarExtension",
    129: "RideExtension",
    1e3: "AytxExtension",
    1001: "ZhanHunExtension",
    1002: "SeaKingExtension",
    1003: "GetPetExtension",
    1004: "TeamFightExtension",
    1005: "TempActivityExtension",
    1006: "RoutineExtension",
    1007: "ConfigurableActivityExtension",
    1008: "TimelinessActExtension",
    1009: "ChallengeExtension",
    1010: "RichManExtension",
    1011: "MatchExtension",
    1012: "RankV2Extension",
    1013: "GameCenterExtendtion",
    1014: "PetBarExtension",
    1015: "LeagueExtension",
    1016: "LeagueTaskExtension",
    1018: "RacingGameExtension",
    1019: "SimpleActExtension",
    1020: "PetSkinExtension",
    1024: "ChallengeExtensionV2",
    1031: "TTV2Extension"
  };
  function encodeVar(name, v) {
    if (typeof v === "boolean") return { name, type: "b", value: v ? "1" : "0" };
    if (typeof v === "number") return { name, type: "n", value: String(v) };
    if (v === null || v === void 0) return { name, type: "x", value: "" };
    return { name, type: "s", value: String(v) };
  }
  var dec2 = new TextDecoder("utf-8");
  var enc2 = new TextEncoder();
  var Reader = class {
    view;
    bytes;
    pos = 0;
    constructor(bytes) {
      this.bytes = bytes;
      this.view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
    }
    get left() {
      return this.bytes.length - this.pos;
    }
    u8() {
      return this.view.getUint8(this.pos++);
    }
    i16() {
      const v = this.view.getInt16(this.pos);
      this.pos += 2;
      return v;
    }
    i32() {
      const v = this.view.getInt32(this.pos);
      this.pos += 4;
      return v;
    }
    bool() {
      return this.u8() === 49;
    }
    char() {
      return String.fromCharCode(this.u8());
    }
    utf() {
      const n = this.view.getUint16(this.pos);
      this.pos += 2;
      const s = dec2.decode(this.bytes.subarray(this.pos, this.pos + n));
      this.pos += n;
      return s;
    }
    amf3() {
      const { value, end } = amf3Decode(this.bytes, this.pos);
      this.pos = end;
      return value;
    }
    rest() {
      const b = this.bytes.slice(this.pos);
      this.pos = this.bytes.length;
      return b;
    }
  };
  function decodeClientFrame(frame, saltLen = SALT.length) {
    const r = new Reader(frame);
    r.i32();
    const packetNum = r.u8();
    r.pos += saltLen;
    const type = r.u8();
    const action = r.i16();
    const roomId = r.i32();
    let msg;
    switch (action) {
      case Up.Login:
        msg = { kind: "login", roomId, zone: r.utf(), user: r.utf(), pass: r.utf() };
        break;
      case Up.JoinRoom:
        msg = { kind: "joinRoom", roomId, room: r.utf(), notSpectator: r.bool(), leaveId: r.i32(), isTemp: r.bool(), pass: r.utf() };
        break;
      case Up.LeaveRoom:
        msg = { kind: "leaveRoom", roomId, leave: r.i32() };
        break;
      case Up.Logout:
        msg = { kind: "logout", roomId };
        break;
      case Up.Hit:
        msg = { kind: "hit", roomId };
        break;
      case Up.PubMsg:
        msg = { kind: "pubMsg", roomId, message: r.utf() };
        break;
      case Up.SetUvars: {
        const n = r.i16();
        const vars = [];
        for (let i = 0; i < n; i++) vars.push({ name: r.utf(), type: r.char(), value: r.utf() });
        msg = { kind: "setUvars", roomId, vars };
        break;
      }
      case Up.SetRvars: {
        const setOwnership = r.bool();
        const n = r.i16();
        const vars = [];
        for (let i = 0; i < n; i++) {
          vars.push({ name: r.utf(), type: r.char(), value: r.utf(), persistent: r.bool(), priv: r.bool() });
        }
        msg = { kind: "setRvars", roomId, setOwnership, vars };
        break;
      }
      case Up.AsObj:
        msg = { kind: "asObj", roomId, xml: r.utf() };
        break;
      case Up.XtReq: {
        const extId = r.i16();
        msg = { kind: "xt", roomId, extId, ext: EXT_NAMES[extId] ?? `ext${extId}`, cmd: r.utf(), params: r.left ? r.amf3() : null };
        break;
      }
      case Up.XtReqB: {
        const data = r.rest();
        const extId = data[0];
        msg = { kind: "xtB", roomId, extId, ext: EXT_NAMES[extId] ?? `ext${extId}`, data: data.slice(1) };
        break;
      }
      default:
        msg = { kind: "unknown", type, action, roomId, data: r.rest() };
    }
    return { packetNum, msg };
  }
  var Writer = class {
    parts = [];
    scratch = new DataView(new ArrayBuffer(8));
    u8(v) {
      this.parts.push(new Uint8Array([v & 255]));
      return this;
    }
    i16(v) {
      this.scratch.setInt16(0, v);
      this.parts.push(new Uint8Array(this.scratch.buffer.slice(0, 2)));
      return this;
    }
    i32(v) {
      this.scratch.setInt32(0, v);
      this.parts.push(new Uint8Array(this.scratch.buffer.slice(0, 4)));
      return this;
    }
    bool(v) {
      return this.u8(v ? 49 : 48);
    }
    char(c) {
      return this.u8(c.charCodeAt(0));
    }
    utf(s) {
      const b = enc2.encode(s);
      if (b.length > 65535) throw new Error("utf string too long");
      this.parts.push(new Uint8Array([b.length >> 8, b.length & 255]), b);
      return this;
    }
    raw(b) {
      this.parts.push(b);
      return this;
    }
    vars(vars) {
      this.i16(vars.length);
      for (const v of vars) this.utf(v.name).char(v.type).utf(v.value);
      return this;
    }
    /** The payload alone. */
    body() {
      return concat(...this.parts);
    }
    /** The payload wrapped in its int32 length. */
    frame() {
      const body = concat(...this.parts);
      const head = new Uint8Array(4);
      new DataView(head.buffer).setInt32(0, body.length);
      return concat(head, body);
    }
  };
  function sys(action, roomId) {
    return new Writer().u8(0).i16(action).i32(roomId);
  }
  var S = {
    policy() {
      const xml = '<cross-domain-policy><allow-access-from domain="*" to-ports="*" /></cross-domain-policy>';
      return concat(enc2.encode(xml), new Uint8Array([0]));
    },
    /** Extension response: an AMF3 object whose "_cmd" names it. */
    ext(obj) {
      return new Writer().u8(1).raw(amf3Encode(obj)).frame();
    },
    extB(data) {
      return new Writer().u8(2).raw(data).frame();
    },
    logKO(error) {
      return sys(Down.logKO, -1).utf(error).frame();
    },
    logout() {
      return sys(Down.logout, -1).frame();
    },
    joinOK(room, users, joinData = "") {
      const w = sys(Down.joinOK, room.id).i32(room.id).utf(room.name).i32(room.maxUsers).utf(joinData).vars(room.vars);
      w.i16(users.length);
      for (const u of users) w.i32(u.id).utf(u.name).vars(u.vars);
      return w.frame();
    },
    joinKO(error) {
      return sys(Down.joinKO, -1).utf(error).frame();
    },
    userEnterRoom(roomId, u, isInit = false, joinData = "") {
      return sys(Down.uER, roomId).i32(u.id).utf(u.name).bool(isInit).utf(joinData).vars(u.vars).frame();
    },
    userGone(roomId, userId) {
      return sys(Down.userGone, roomId).i32(userId).frame();
    },
    leaveRoom(roomId) {
      return sys(Down.leaveRoom, roomId).i32(roomId).frame();
    },
    userVarsUpdate(roomId, userId, vars) {
      return sys(Down.uVarsUpdate, roomId).i32(userId).vars(vars).frame();
    },
    roomVarsUpdate(roomId, vars) {
      return sys(Down.rVarsUpdate, roomId).vars(vars).frame();
    },
    pubMsg(roomId, userId, message) {
      return sys(Down.pubMsg, roomId).i32(userId).utf(message).frame();
    },
    /** An object a member of the room sent it (SocketServerClient.sendObject: the era's sendCustomCommand). */
    dataObj(roomId, userId, xml) {
      return sys(Down.dataObj, roomId).i32(userId).utf(xml).frame();
    },
    adminMsg(roomId, userId, message) {
      return sys(Down.dmnMsg, roomId).i32(userId).utf(message).frame();
    }
  };

  // server/src/game/sfs2014/materials.ts
  var MATERIAL_TYPES = [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
    33,
    34,
    35,
    36,
    37,
    100,
    104,
    106,
    109,
    113,
    114,
    120,
    121,
    124,
    127,
    128,
    129,
    130,
    132,
    133,
    134,
    138,
    139,
    140,
    200
  ];
  var MONEY = 8;
  var ITEM = 4;
  var FURNITURE = 2;
  var CLOTHES = 1;
  var TYPE_PET = 100;
  var JIN_BI = 1;
  var STARTING = [[MONEY, JIN_BI, 2e3]];
  function ownedOf(p) {
    let m = p.record.materials;
    if (!m) {
      m = {};
      for (const [t, i, n] of STARTING) (m[t] ??= {})[i] = n;
      p.record.materials = m;
    }
    if (typeof p.record.avatar === "string") {
      const clothes = m[CLOTHES] ??= {};
      for (const id of p.record.avatar.split(/[;,]/)) if (/^\d+$/.test(id) && !clothes[id]) clothes[id] = 1;
    }
    return m;
  }
  function amountOf(p, type, id) {
    return ownedOf(p)[type]?.[id] ?? 0;
  }
  function furniturePlaced(p) {
    const out = /* @__PURE__ */ new Map();
    const rooms = p.record.house?.rooms ?? {};
    for (const room of Object.values(rooms)) for (const x of Object.values(room ?? {})) out.set(Number(x.f), (out.get(Number(x.f)) ?? 0) + 1);
    return out;
  }
  function allOf(p) {
    const m = ownedOf(p);
    const placed = furniturePlaced(p);
    return Object.fromEntries(
      MATERIAL_TYPES.map((t) => [
        String(t),
        Object.entries(m[t] ?? {}).filter(([i, n]) => n > 0 && Number(i) > 0).map(([i, n]) => t === FURNITURE ? { id: Number(i), tn: n, un: Math.min(n, placed.get(Number(i)) ?? 0) } : { i: Number(i), n })
      ])
    );
  }
  function change(s, p, list, set = 0) {
    const m = ownedOf(p);
    const byType = /* @__PURE__ */ new Map();
    for (const [t, i, n] of list) {
      if (!n) continue;
      const kind = m[t] ??= {};
      const now = Math.max(0, (kind[i] ?? 0) + n);
      const d = now - (kind[i] ?? 0);
      if (now) kind[i] = now;
      else delete kind[i];
      if (!d) continue;
      if (!byType.has(t)) byType.set(t, []);
      byType.get(t).push({ i, n: d });
    }
    for (const [t, l] of byType) s.sendBytes(S.ext({ _cmd: "3_0", t, c: set, l }), `3_0 type ${t}`);
  }
  function announce(s, list, set) {
    for (const [t, i, n] of list) s.sendBytes(S.ext({ _cmd: "3_0", t, c: set, l: [{ i, n }] }), `3_0 type ${t}`);
  }
  var FORMULAS = {
    // 宝石探险's exchange (JewelServiceConfig.ExchangeConfig): 宝石积分 (item 1083) for its clothes
    958: { take: [[ITEM, 1083, 150]], give: [[CLOTHES, 1056, 1]], max: 1 },
    959: { take: [[ITEM, 1083, 100]], give: [[CLOTHES, 1058, 1]], max: 1 },
    960: { take: [[ITEM, 1083, 200]], give: [[CLOTHES, 1057, 1]], max: 1 },
    961: { take: [[ITEM, 1083, 150]], give: [[CLOTHES, 1059, 1]], max: 1 },
    962: { take: [[ITEM, 1083, 100]], give: [[CLOTHES, 1061, 1]], max: 1 },
    963: { take: [[ITEM, 1083, 200]], give: [[CLOTHES, 1060, 1]], max: 1 },
    // the 空间 activities (spaces.ts): 圣光羽's three items, 3 for 1 钻石 (ShengGuangYuConfig.FORMULA_ID,
    // BuySGYItemPanel), and 空间之石 for the 空间创造者 challenge, 1 for 1 钻石 ("1钻石=1空间之石")
    234: { take: [[MONEY, 2, 1]], give: [[ITEM, 389, 3]], max: Infinity },
    235: { take: [[MONEY, 2, 1]], give: [[ITEM, 390, 3]], max: Infinity },
    236: { take: [[MONEY, 2, 1]], give: [[ITEM, 388, 3]], max: Infinity },
    239: { take: [[MONEY, 2, 1]], give: [[ITEM, 400, 1]], max: Infinity }
  };
  function installMaterials(w) {
    w.on("MaterialExtension.3_11", (s, p) => {
      s.sendBytes(S.ext({ _cmd: "3_11", ...allOf(p) }), "3_11");
    });
    const done = (p) => p.record.formulas ??= {};
    w.on("MaterialExtension.3_3_6", (s, p, params) => {
      const ids = params?.fi ?? [];
      const d = done(p);
      s.sendBytes(S.ext({ _cmd: "3_3_6", c: (Array.isArray(ids) ? ids : []).map((i) => d[String(i)] ?? 0) }), "3_3_6");
    });
    w.on("MaterialExtension.3_3_5", async (s, p, params) => {
      const q = params ?? {};
      const fi = Number(q.fi) || 0;
      const n = Math.max(1, Math.floor(Number(q.n) || 1));
      const f = FORMULAS[fi];
      const reply = (r) => s.sendBytes(S.ext({ _cmd: "3_3_5", r, fi }), "3_3_5");
      if (!f) return reply(0);
      const d = done(p);
      if ((d[String(fi)] ?? 0) + n > f.max) return reply(14);
      const short = f.take.find(([t, i, k]) => amountOf(p, t, i) < k * n);
      if (short) return reply(short[0] === MONEY && short[1] === 2 ? 32 : 23);
      change(s, p, [...f.take.map(([t, i, k]) => [t, i, -k * n]), ...f.give.map(([t, i, k]) => [t, i, k * n])], Number(q.ci) || 0);
      d[String(fi)] = (d[String(fi)] ?? 0) + n;
      await w.save(p);
      reply(1);
    });
  }

  // server/src/game/sfs2014/npcbuddy.ts
  var PET_EGG = 9;
  var DIAMOND = 2;
  var SMALL_EXP_FRUIT = 5;
  var BIG_EXP_FRUIT = 6;
  var SUPER_EXP_FRUIT = 7;
  var HUOXING_FRUIT = 8;
  var TIANXING_FRUIT = 9;
  var BALL = 1;
  var FRIENDS = {
    2: { likes: [1, 5, 13, 14], pet: [190, 40], blessThings: true, exchange: [[2, [ITEM, BALL, 5]], [4, [MONEY, JIN_BI, 200]], [50, [PET_EGG, 17, 1]]] },
    3: { likes: [2, 11, 13, 14], pet: [201, 40], blessThings: false, exchange: [[2, [ITEM, BIG_EXP_FRUIT, 1]], [4, [MONEY, JIN_BI, 200]], [50, [PET_EGG, 15, 1]]] },
    52: { likes: [8, 10, 13, 14], pet: [201, 45], blessThings: false, exchange: [[2, [ITEM, BIG_EXP_FRUIT, 1]], [4, [MONEY, JIN_BI, 200]], [50, [CLOTHES, 77, 1]]] },
    174: { likes: [16, 17, 13, 14], pet: [190, 45], blessThings: false, exchange: [[2, [ITEM, BIG_EXP_FRUIT, 1]], [4, [MONEY, JIN_BI, 200]], [50, [FURNITURE, 45, 1]]] }
  };
  var GIFTS = {
    1: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
    2: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
    5: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
    8: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
    10: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
    11: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
    13: { price: [DIAMOND, 5], stock: 9, liked: 12, normal: 12 },
    14: { price: [DIAMOND, 25], stock: 3, liked: 50, normal: 50 },
    16: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
    17: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 }
  };
  var PRIZE_LEVELS = [1, 5, 10, 15, 20, 25, 50];
  var PRIZES = [
    [[MONEY, JIN_BI, 500]],
    [[ITEM, BIG_EXP_FRUIT, 3]],
    [[MONEY, JIN_BI, 2e3], [ITEM, BIG_EXP_FRUIT, 5]],
    [[ITEM, SUPER_EXP_FRUIT, 3]],
    [[MONEY, JIN_BI, 5e3], [ITEM, SUPER_EXP_FRUIT, 5]],
    [[ITEM, SUPER_EXP_FRUIT, 10]],
    [[MONEY, JIN_BI, 2e4], [ITEM, SUPER_EXP_FRUIT, 20]]
  ];
  function blessingOf(lvl) {
    if (lvl >= 50) return [ITEM, TIANXING_FRUIT, 2];
    if (lvl >= 40) return [ITEM, HUOXING_FRUIT, 2];
    if (lvl >= 30) return [ITEM, SUPER_EXP_FRUIT, 3];
    if (lvl >= 20) return [ITEM, BIG_EXP_FRUIT, 3];
    return [ITEM, SMALL_EXP_FRUIT, 3];
  }
  var GAME_FLAG = { 2: "llq", 3: "ll", 52: "ss" };
  function chinaDate(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function challenges(now) {
    const day = new Date(now.getTime() + 8 * 36e5).getUTCDay();
    return day === 0 || day > 4 ? 2 : 1;
  }
  function stateOf(p, now) {
    const r = p.record.npcbuddy ??= { day: "", bless: 0, friends: {}, gifts: {} };
    for (const id of Object.keys(FRIENDS)) {
      r.friends[id] ??= { f: 0, fs: 0, got: [], bt: 1, dt: 1, lt: 1, ht: 1, exc: [5, 5, 1], game: false };
    }
    const today = chinaDate(now);
    if (r.day !== today) {
      r.day = today;
      const c = challenges(now);
      for (const x of Object.values(r.friends)) Object.assign(x, { bt: 1, dt: 1, lt: c, ht: c, exc: [5, 5, 1], game: false });
      r.gifts = Object.fromEntries(Object.entries(GIFTS).map(([id, g]) => [id, g.stock]));
    }
    return r;
  }
  function friendWire(id, x) {
    return { i: Number(id), f: x.f, bt: x.bt, dt: x.dt, lt: x.lt, ht: x.ht, fs: x.fs, exc: x.exc.map((n, i) => `${i + 1}:${n}`).join(",") };
  }
  function setFriendFavour(p, now, id, favour) {
    const x = stateOf(p, now).friends[String(id)];
    if (!x) throw new Error("\u6CA1\u6709\u8FD9\u4E2A\u660E\u661F\u597D\u53CB\uFF1A" + id + "\uFF082 \u6797\u6797\u5947\u30013 \u4E50\u4E50\u300152 \u8BD7\u8BD7\u3001174 \u549A\u549A\uFF09");
    x.f = Math.max(0, Math.floor(Number(favour) || 0));
    return x.f;
  }
  function installNpcBuddy(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u660E\u661F\u597D\u53CB`);
    const num = (v) => Number(v) || 0;
    const friendOf = (p, n) => {
      const r = stateOf(p, w.now());
      const x = r.friends[String(num(n))];
      return { r, x, cfg: FRIENDS[num(n)] };
    };
    const addFavour = (s, n, x, by) => {
      x.f += by;
      send(s, "30_A", { n, f: by });
    };
    w.on("NpcBuddyExtension.30_1", (s, p) => {
      const r = stateOf(p, w.now());
      const nbg = Object.entries(r.friends).filter(([, x]) => x.got.length).map(([id, x]) => `${id}:${x.got.join(",")}`).join("#");
      send(s, "30_1", {
        i: {
          n: Object.entries(r.friends).map(([id, x]) => friendWire(id, x)),
          g: { d: Object.entries(r.gifts).map(([id, n]) => `${id}:${n}`).join(";") }
        },
        nbg
      });
    });
    w.on("NpcBuddyExtension.30_1_1", (s, p) => {
      const r = stateOf(p, w.now());
      send(s, "30_1_1", Object.fromEntries(Object.entries(GAME_FLAG).map(([id, k]) => [k, r.friends[id]?.game ?? false])));
    });
    w.on("NpcBuddyExtension.30_1_2", (s, p, params) => {
      send(s, "30_1_2", { id: num(params?.id) });
    });
    w.on("NpcBuddyExtension.30_1_32", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.id);
      const { x } = friendOf(p, n);
      if (!x || x.game) return send(s, "30_1_32", { r: 0, id: n });
      x.game = true;
      const score = num(q.n);
      const good = n === 2 ? score > 0 && score < 9999 ? Math.max(0, Math.min(3, Math.ceil((90 - score) / 20))) : 0 : Math.min(3, Math.floor(score / 5));
      const things = [[MONEY, JIN_BI, 200 + 100 * good]];
      things.push(good >= 2 ? [ITEM, n === 3 && good === 3 ? SUPER_EXP_FRUIT : BIG_EXP_FRUIT, 1] : [ITEM, SMALL_EXP_FRUIT, 1 + good]);
      change(s, p, things, num(q.ci));
      addFavour(s, n, x, 1 + (good >= 2 ? 1 : 0));
      await w.save(p);
      send(s, "30_1_32", { r: 1, id: n });
    });
    w.on("NpcBuddyExtension.30_2", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.n);
      const gid = num(q.i);
      const { r, x, cfg } = friendOf(p, n);
      const g = GIFTS[gid];
      if (!x || !g) return send(s, "30_2", { res: 0, r: 0, n });
      if ((r.gifts[gid] ?? 0) <= 0) return send(s, "30_2", { res: -3, r: -3, n });
      const [money, price] = g.price;
      if (amountOf(p, MONEY, money) < price) return send(s, "30_2", { res: -2, r: money === DIAMOND ? 32 : 31, n });
      change(s, p, [[MONEY, money, -price]], 0);
      r.gifts[gid] -= 1;
      x.f += cfg.likes.includes(gid) ? g.liked : g.normal;
      await w.save(p);
      send(s, "30_2", { res: 1, n, f: x.f });
    });
    w.on("NpcBuddyExtension.30_3", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.n);
      const { x } = friendOf(p, n);
      if (!x) return send(s, "30_3", { res: 0 });
      if (x.dt <= 0) return send(s, "30_3", { res: -1 });
      x.dt -= 1;
      x.f += 1;
      const roll = Math.random();
      const eid = roll < 0.1 ? 2 : roll < 0.35 ? 1 : 0;
      change(s, p, [[MONEY, JIN_BI, 200 + [0, 200, 500][eid]], [ITEM, BIG_EXP_FRUIT, 1]], num(q.c));
      await w.save(p);
      send(s, "30_3", { res: 1, eid });
    });
    w.on("NpcBuddyExtension.30_4", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.n);
      const high = num(q.l) === 2;
      const { x, cfg } = friendOf(p, n);
      if (!x) return send(s, "30_4", { res: 0 });
      if ((high ? x.ht : x.lt) <= 0) return send(s, "30_4", { res: -1 });
      if (high) x.ht -= 1;
      else x.lt -= 1;
      const { bag } = bagAndWarehouse(p);
      const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((b) => ({ id: b.id, lvl: b.lvl, uid: b.uid })) };
      const [pid, lvl] = cfg.pet;
      const foePets = high ? [{ id: pid, lvl: lvl + 20 }, { id: pid, lvl: lvl + 15 }] : [{ id: pid, lvl }];
      const { br, win } = fight(me, { name: `npc${n}`, nick: `npc${n}`, npc: true, pets: foePets }, 1, p.room?.name ?? "npchouse2");
      if (win === 0) x.fs += high ? 3 : 1;
      await w.save(p);
      send(s, "30_4", { res: 1, br });
    });
    w.on("NpcBuddyExtension.30_5", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.n);
      const { r, x, cfg } = friendOf(p, n);
      if (!x) return send(s, "30_5", { res: 0 });
      if (x.bt <= 0 || cfg.blessThings && Math.floor(x.f / 10) < 10) return send(s, "30_5", { res: -1 });
      x.bt -= 1;
      if (cfg.blessThings) change(s, p, [blessingOf(Math.floor(x.f / 10))], num(q.c));
      else r.bless = n;
      await w.save(p);
      send(s, "30_5", { res: 1 });
    });
    w.on("NpcBuddyExtension.30_7", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.n);
      const idx = num(q.f);
      const { x, cfg } = friendOf(p, n);
      const ex = cfg?.exchange[idx];
      if (!x || !ex) return send(s, "30_7", { res: 0 });
      const [cost, thing] = ex;
      if (x.fs < cost || (x.exc[idx] ?? 0) <= 0) return send(s, "30_7", { res: -1 });
      x.fs -= cost;
      x.exc[idx] -= 1;
      change(s, p, [thing], num(q.c));
      await w.save(p);
      send(s, "30_7", { res: 1 });
    });
    w.on("NpcBuddyExtension.30_8", async (s, p, params) => {
      const r = stateOf(p, w.now());
      r.bless = num(params?.n);
      await w.save(p);
      send(s, "30_8", { res: 1 });
    });
    w.on("NpcBuddyExtension.30_9", (s) => send(s, "30_9", { res: 1 }));
    w.on("NpcBuddyExtension.30_10", async (s, p, params) => {
      const q = params ?? {};
      const n = num(q.n);
      const b = num(q.b);
      const { x } = friendOf(p, n);
      if (!x || !(b >= 1 && b <= PRIZE_LEVELS.length)) return send(s, "30_10", { res: 0 });
      if (Math.floor(x.f / 10) < PRIZE_LEVELS[b - 1]) return send(s, "30_10", { res: -1 });
      if (x.got.includes(b)) return send(s, "30_10", { res: -2 });
      x.got.push(b);
      change(s, p, PRIZES[b - 1], num(q.ci));
      await w.save(p);
      send(s, "30_10", { res: 1 });
    });
  }

  // server/src/game/sfs2014/answers.ts
  var ok = (cmd, body = {}) => S.ext({ _cmd: cmd, ...body });
  function installAnswers(w) {
    const now = () => w.now().getTime();
    const reply = (cmd, make) => (s) => {
      s.sendBytes(ok(cmd, make()), cmd);
    };
    w.on("UserExtension.getCurrentTime", reply("getCurrentTime", () => ({ t: now() })));
    w.on("UserExtension.getStartInfo", reply("getStartInfo", () => ({ inrn: false, ssi: 0, otsi: false, olt: 0, olm: 0, irn: 1, nppas: 0 })));
    w.on("UserExtension.getOfflineMsg", reply("getOfflineMsg", () => ({ msgs: [] })));
    w.on("MaterialExtension.3_0_1", (s) => {
      const p = w.player(s);
      const c = p && typeof p.record.avatar === "string" ? p.record.avatar : "";
      const suits = Array.isArray(p?.record.suits) ? p.record.suits : ["", "", ""];
      s.sendBytes(ok("3_0_1", { c, csi: 1, s: suits }), "3_0_1");
    });
    w.on("MaterialExtension.3_0_8", async (s, p, params) => {
      const q = params ?? {};
      const suits = Array.isArray(p.record.suits) ? p.record.suits : ["", "", ""];
      const i = Math.max(0, Math.min(suits.length - 1, Number(q.si) || 0));
      const name = (suits[i] || "").split("@")[2] || `\u6211\u7684\u5957\u88C5${i + 1}`;
      suits[i] = `${Number(q.st) || 0}@${String(q.cis ?? "").replace(/,/g, ";")}@${name}`;
      p.record.suits = suits;
      await w.save(p);
      s.sendBytes(ok("3_0_8", { r: 1, c: false }), "3_0_8");
    });
    w.on("MaterialExtension.3_0_9", async (s, p, params) => {
      const q = params ?? {};
      const suits = Array.isArray(p.record.suits) ? p.record.suits : ["", "", ""];
      const i = Math.max(0, Math.min(suits.length - 1, Number(q.si) || 0));
      const parts = (suits[i] || "5@@").split("@");
      suits[i] = `${parts[0] || 5}@${parts[1] || ""}@${String(q.n ?? "").slice(0, 12)}`;
      p.record.suits = suits;
      await w.save(p);
      s.sendBytes(ok("3_0_9", { r: 1 }), "3_0_9");
    });
    w.on("MaterialExtension.3_0_10", (s) => s.sendBytes(ok("3_0_10", { r: 1 }), "3_0_10"));
    w.on("MaterialExtension.3_0_3", async (s, p, params) => {
      const q = params ?? {};
      const ids = (x) => String(x ?? "").split(/[,;]/).map((v) => v.trim()).filter((v) => /^\d+$/.test(v));
      const off = new Set(ids(q.cidt));
      const on = ids(Array.isArray(q.cidw) ? q.cidw[Number(q.st) || 0] : "");
      const worn = ids(p.record.avatar ?? STARTER_AVATAR).filter((v) => !off.has(v));
      for (const v of on) if (!worn.includes(v)) worn.push(v);
      p.record.avatar = worn.join(";");
      await w.save(p);
      s.sendBytes(ok("3_0_3", { r: 1 }), "3_0_3");
      setVar(s, p, "avatar", p.record.avatar);
    });
    w.on("UserDisplayExtension.17_14", (s, _p, params) => {
      const uns = params?.uns;
      s.sendBytes(ok("17_14", { as: (Array.isArray(uns) ? uns : []).map(() => "") }), "17_14");
    });
    w.on("UserExtension.creatJoinRoom", (s, _p, params) => {
      const r = String(params?.r ?? "");
      if (!r) return void s.sendBytes(ok("creatJoinRoom", { res: false }), "creatJoinRoom");
      w.join(s, r);
      s.sendBytes(ok("creatJoinRoom", { res: true, r }), "creatJoinRoom");
    });
    w.on("UserExtension.getNicknameByName", (s, p, params) => {
      const n = String(params?.n ?? "");
      s.sendBytes(ok("getNicknameByName", { n, nn: n === p.name ? p.name : n }), "getNicknameByName");
    });
    w.on("BuddyExtension.25_3", (s) => s.sendBytes(ok("25_3", { iop: false, igl: true, bl: [], bb: [], ad: 1, sign: "", lcl: [] }), "25_3"));
    w.on("ext1035.1035_0", (s) => s.sendBytes(ok("1035_0", { ids: [] }), "1035_0"));
    w.on("PJXExtension.2_41_0", (s) => s.sendBytes(ok("2_41_0", { afs: 0 }), "2_41_0"));
    w.on("UserDisplayExtension.17_9", (s, p) => {
      const pets = Array.isArray(p.record.pets) ? p.record.pets : [];
      const maxLvl = pets.reduce((m, x) => Math.max(m, x.lvl), 5);
      s.sendBytes(ok("17_9", { mx: maxLvl * 30 }), "17_9");
    });
    w.on("SurveyExtension.12_0", (s) => s.sendBytes(ok("12_0", {}), "12_0"));
    w.on("UserDisplayExtension.17_0", (s, p) => {
      const pets = Array.isArray(p.record.pets) ? p.record.pets : [];
      const maxLvl = pets.reduce((m, x) => Math.max(m, x.lvl), pets.length ? 0 : 5);
      const days = Math.max(1, Math.ceil((now() - Number(p.record.created || now())) / 864e5));
      s.sendBytes(ok("17_0", {
        uid: p.id,
        n: p.name,
        nnc: 0,
        did: 0,
        rt: days,
        pc: Math.max(1, pets.length),
        mpl: maxLvl,
        zdl: maxLvl * 30,
        b: "",
        gt: 0,
        ti: 0,
        mwtf: 0,
        mstf: 0,
        vipt: vipOf(p, now()) ? 1 : 0,
        vipl: vipOf(p, now())?.l ?? 0,
        bxl: 0,
        fsf: 0,
        s: 0,
        ol: true,
        isd: true,
        usi: 1,
        pwsst: 0,
        ab: 0,
        uis: "",
        mzdl: maxLvl * 30,
        cv: 0,
        sv: 0,
        hi: p.id,
        zn: "\u5355\u673A",
        isz: false,
        isf: true,
        hkp: false,
        hkc: false,
        gi: 0,
        gh: false,
        miu: 0,
        ad: 1,
        krg: 0,
        hld: "",
        pwss: 0,
        pwisk: false,
        fpi: null,
        ip: { code: 0, country: "\u4E2D\u56FD", province: "", city: "", ext: "" },
        shl: 0,
        cbl: 0,
        lczdl: 0,
        islczdl: false
      }), "17_0");
    });
    w.on("UserDisplayExtension.17_13", (s, p) => {
      s.sendBytes(ok("17_13", { dtec: 0, rd: Number(p.record.created) || now() }), "17_13");
    });
    w.on("UserBuffExtension.76_A", (s) => s.sendBytes(ok("76_A", { bl: [] }), "76_A"));
    w.on("PJXExtension.2_1_K", (s) => s.sendBytes(ok("2_1_K", { hl: [] }), "2_1_K"));
    w.on("TitleExtension.11_1", (s) => s.sendBytes(ok("11_1", { n: [], l: [], d: [] }), "11_1"));
    w.on("PJXExtension.2_0_1", (s) => s.sendBytes(ok("2_0_1", { fi: 0, fpid: 0, rpid: 0 }), "2_0_1"));
    w.on("QiQiExtension.27_1", (s) => s.sendBytes(ok("27_1", { l: [], if: false, qqid: -1, lgst: 0, hgs: 0 }), "27_1"));
    w.on("TransfigurationExtension.60_A", (s) => s.sendBytes(ok("60_A", {}), "60_A"));
    w.on("AoQiLabelExtension.111_2", (s) => s.sendBytes(ok("111_2", { rln: 0, sln: 0, l: [] }), "111_2"));
    w.on("GiftBagExtension.33_3", (s, _p, params) => {
      const ids = Array.isArray(params?.ids) ? params.ids : [];
      s.sendBytes(ok("33_3", { ids, r: ids.map(() => -1) }), "33_3");
    });
    w.on("PJXExtension.2_35_0", (s, p) => {
      const ids = new Set(bookOf(p));
      for (const x of bagOf(p)) ids.add(x.id);
      s.sendBytes(ok("2_35_0", { rids: [...ids].sort((a, b) => a - b), hrids: [] }), "2_35_0");
    });
  }

  // server/src/game/sfs2014/activities.ts
  var ACTIVITIES = /* @__PURE__ */ new Map();
  function onActivity(cai, h) {
    ACTIVITIES.set(cai, h);
  }
  onActivity(51, (_s, p, ai) => {
    if (ai !== 1) return { r: 1 };
    const hero = { name: "\u5C0F\u8BFA", nick: "\u5C0F\u8BFA", npc: true, pets: [{ id: 496, lvl: 100 }, { id: 512, lvl: 100 }] };
    const shadow = { name: "\u6697\u5F71\u5927\u5E1D", nick: "\u6697\u5F71\u5927\u5E1D", npc: true, pets: [{ id: 384, lvl: 60 }] };
    const { br } = fight(hero, shadow, 1, p.room?.name ?? "petcentercopy", 51);
    return { r: 1, br };
  });
  function installActivities(w) {
    w.on("ConfigurableActivityExtension.1007_1", async (s, p, params) => {
      const q = params ?? {};
      const cai = Number(q.cai) || 0;
      const ai = Number(q.ai) || 0;
      const h = ACTIVITIES.get(cai);
      const out = h ? await h(s, p, ai, q.ip, Number(q.ci) || 0) : { r: 1 };
      if (!h) s.note(`activity ${cai} action ${ai}: not known`);
      s.sendBytes(S.ext({ _cmd: "1007_1", cai, ai, ...out }), `1007_1 ${cai}/${ai}`);
      await w.save(p);
    });
  }

  // server/src/game/sfs2014/data/seeds.json
  var seeds_default = {
    "1": {
      plant: 1,
      name: "\u8349\u8393\u79CD\u5B50",
      level: 7,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 43,
      out: 63
    },
    "2": {
      plant: 2,
      name: "\u6A58\u5B50\u79CD\u5B50",
      level: 8,
      seasons: 1,
      minutes: 45,
      exp: 1,
      qty: 50,
      out: 64
    },
    "3": {
      plant: 3,
      name: "\u5C0F\u9EA6\u79CD\u5B50",
      level: 9,
      seasons: 1,
      minutes: 1440,
      exp: 2,
      qty: 40,
      out: 65
    },
    "4": {
      plant: 4,
      name: "\u7389\u7C73\u79CD\u5B50",
      level: 10,
      seasons: 1,
      minutes: 72,
      exp: 1,
      qty: 30,
      out: 66
    },
    "5": {
      plant: 5,
      name: "\u897F\u74DC\u79CD\u5B50",
      level: 12,
      seasons: 1,
      minutes: 2880,
      exp: 3,
      qty: 63,
      out: 60
    },
    "6": {
      plant: 6,
      name: "\u8C4C\u8C46\u79CD\u5B50",
      level: 13,
      seasons: 1,
      minutes: 4320,
      exp: 4,
      qty: 60,
      out: 67
    },
    "7": {
      plant: 7,
      name: "\u68A8\u79CD\u5B50",
      level: 14,
      seasons: 2,
      minutes: 5760,
      exp: 9,
      qty: 110,
      out: 68
    },
    "8": {
      plant: 8,
      name: "\u897F\u7EA2\u67FF\u79CD\u5B50",
      level: 15,
      seasons: 2,
      minutes: 7200,
      exp: 11,
      qty: 103,
      out: 69
    },
    "9": {
      plant: 9,
      name: "\u82F9\u679C\u79CD\u5B50",
      level: 16,
      seasons: 3,
      minutes: 8640,
      exp: 15,
      qty: 175,
      out: 70
    },
    "10": {
      plant: 10,
      name: "\u5927\u767D\u83DC\u79CD\u5B50",
      level: 17,
      seasons: 3,
      minutes: 10080,
      exp: 13,
      qty: 183,
      out: 71
    },
    "11": {
      plant: 11,
      name: "\u6C34\u7A3B\u79CD\u5B50",
      level: 18,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 65,
      out: 72
    },
    "12": {
      plant: 12,
      name: "\u6768\u6843\u79CD\u5B50",
      level: 19,
      seasons: 1,
      minutes: 45,
      exp: 1,
      qty: 68,
      out: 73
    },
    "13": {
      plant: 13,
      name: "\u80E1\u841D\u535C\u79CD\u5B50",
      level: 20,
      seasons: 1,
      minutes: 72,
      exp: 1,
      qty: 75,
      out: 74
    },
    "14": {
      plant: 14,
      name: "\u6843\u79CD\u5B50",
      level: 22,
      seasons: 1,
      minutes: 1440,
      exp: 3,
      qty: 60,
      out: 75
    },
    "15": {
      plant: 15,
      name: "\u54C8\u5BC6\u74DC\u79CD\u5B50",
      level: 23,
      seasons: 1,
      minutes: 2880,
      exp: 4,
      qty: 40,
      out: 76
    },
    "16": {
      plant: 16,
      name: "\u9999\u8549\u79CD\u5B50",
      level: 24,
      seasons: 1,
      minutes: 4320,
      exp: 5,
      qty: 43,
      out: 77
    },
    "17": {
      plant: 17,
      name: "\u82A6\u835F\u79CD\u5B50",
      level: 25,
      seasons: 2,
      minutes: 5760,
      exp: 11,
      qty: 108,
      out: 78
    },
    "18": {
      plant: 18,
      name: "\u897F\u5170\u82B1\u79CD\u5B50",
      level: 26,
      seasons: 2,
      minutes: 7200,
      exp: 12,
      qty: 100,
      out: 79
    },
    "19": {
      plant: 19,
      name: "\u706B\u9F99\u679C\u79CD\u5B50",
      level: 27,
      seasons: 3,
      minutes: 8640,
      exp: 17,
      qty: 175,
      out: 80
    },
    "20": {
      plant: 20,
      name: "\u67E0\u6AAC\u79CD\u5B50",
      level: 28,
      seasons: 3,
      minutes: 10080,
      exp: 15,
      qty: 188,
      out: 81
    },
    "21": {
      plant: 21,
      name: "\u6930\u5B50\u79CD\u5B50",
      level: 29,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 85,
      out: 82
    },
    "22": {
      plant: 22,
      name: "\u5357\u74DC\u79CD\u5B50",
      level: 32,
      seasons: 1,
      minutes: 45,
      exp: 1,
      qty: 50,
      out: 83
    },
    "23": {
      plant: 23,
      name: "\u7EA2\u67A3\u79CD\u5B50",
      level: 31,
      seasons: 1,
      minutes: 72,
      exp: 1,
      qty: 75,
      out: 84
    },
    "24": {
      plant: 24,
      name: "\u67DA\u5B50\u6811\u79CD\u5B50",
      level: 33,
      seasons: 1,
      minutes: 1440,
      exp: 4,
      qty: 55,
      out: 85
    },
    "25": {
      plant: 25,
      name: "\u8461\u8404\u79CD\u5B50",
      level: 34,
      seasons: 1,
      minutes: 2880,
      exp: 5,
      qty: 55,
      out: 86
    },
    "26": {
      plant: 26,
      name: "\u706F\u7B3C\u679C\u79CD\u5B50",
      level: 35,
      seasons: 1,
      minutes: 4320,
      exp: 6,
      qty: 55,
      out: 87
    },
    "27": {
      plant: 27,
      name: "\u77F3\u69B4\u79CD\u5B50",
      level: 36,
      seasons: 2,
      minutes: 5760,
      exp: 12,
      qty: 100,
      out: 88
    },
    "28": {
      plant: 28,
      name: "\u6A44\u6984\u6811\u79CD\u5B50",
      level: 37,
      seasons: 2,
      minutes: 7200,
      exp: 14,
      qty: 100,
      out: 89
    },
    "29": {
      plant: 29,
      name: "\u6768\u6885\u79CD\u5B50",
      level: 38,
      seasons: 3,
      minutes: 8640,
      exp: 16,
      qty: 150,
      out: 90
    },
    "30": {
      plant: 30,
      name: "\u65E0\u82B1\u679C\u79CD\u5B50",
      level: 39,
      seasons: 3,
      minutes: 10080,
      exp: 17,
      qty: 183,
      out: 91
    },
    "31": {
      plant: 31,
      name: "\u8292\u679C\u79CD\u5B50",
      level: 40,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 100,
      out: 92
    },
    "32": {
      plant: 32,
      name: "\u5947\u5F02\u679C\u79CD\u5B50",
      level: 41,
      seasons: 1,
      minutes: 45,
      exp: 1,
      qty: 60,
      out: 93
    },
    "33": {
      plant: 33,
      name: "\u8354\u679D\u79CD\u5B50",
      level: 42,
      seasons: 1,
      minutes: 72,
      exp: 1,
      qty: 93,
      out: 94
    },
    "34": {
      plant: 34,
      name: "\u756A\u85AF\u79CD\u5B50",
      level: 44,
      seasons: 1,
      minutes: 1440,
      exp: 5,
      qty: 40,
      out: 95
    },
    "35": {
      plant: 35,
      name: "\u5C71\u7AF9\u79CD\u5B50",
      level: 45,
      seasons: 1,
      minutes: 2880,
      exp: 6,
      qty: 70,
      out: 96
    },
    "36": {
      plant: 36,
      name: "\u9F99\u773C\u79CD\u5B50",
      level: 46,
      seasons: 1,
      minutes: 4320,
      exp: 7,
      qty: 53,
      out: 97
    },
    "37": {
      plant: 37,
      name: "\u756A\u77F3\u69B4\u79CD\u5B50",
      level: 47,
      seasons: 2,
      minutes: 5760,
      exp: 14,
      qty: 103,
      out: 98
    },
    "38": {
      plant: 38,
      name: "\u83B2\u96FE\u79CD\u5B50",
      level: 48,
      seasons: 2,
      minutes: 7200,
      exp: 16,
      qty: 103,
      out: 99
    },
    "39": {
      plant: 39,
      name: "\u83E0\u841D\u79CD\u5B50",
      level: 49,
      seasons: 3,
      minutes: 8640,
      exp: 21,
      qty: 178,
      out: 100
    },
    "40": {
      plant: 40,
      name: "\u6A31\u6843\u79CD\u5B50",
      level: 50,
      seasons: 3,
      minutes: 10080,
      exp: 20,
      qty: 178,
      out: 101
    },
    "41": {
      plant: 41,
      name: "\u96EA\u7CD5\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 12,
      exp: 2,
      qty: 25,
      out: 102
    },
    "42": {
      plant: 42,
      name: "\u7FBD\u6BDB\u79CD\u5B50 ",
      level: 0,
      seasons: 1,
      minutes: 3,
      exp: 3,
      qty: 25,
      out: 103
    },
    "43": {
      plant: 43,
      name: "\u6EE1\u5929\u661F\u5149\u6811\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 2880,
      exp: 5,
      qty: 50,
      out: 104
    },
    "44": {
      plant: 44,
      name: "\u6D4B\u8BD5\u8C46\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 1,
      exp: 0,
      qty: 10,
      out: 105
    },
    "45": {
      plant: 45,
      name: "\u4E24\u5B63\u6D4B\u8BD5\u8C46\u79CD\u5B50",
      level: 0,
      seasons: 2,
      minutes: 2,
      exp: 0,
      qty: 30,
      out: 106
    },
    "46": {
      plant: 46,
      name: "\u4E32\u4E32\u70E7\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 2,
      qty: 20,
      out: 114
    },
    "47": {
      plant: 47,
      name: "\u5C0F\u9633\u5149\u679C\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 2,
      qty: 15,
      out: 115
    },
    "48": {
      plant: 48,
      name: "\u6EE1\u5929\u97F3\u7B26\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 2,
      qty: 20,
      out: 118
    },
    "49": {
      plant: 49,
      name: "\u7EA2\u73AF\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 20,
      out: 122
    },
    "50": {
      plant: 50,
      name: "\u9EC4\u73AF\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 20,
      out: 123
    },
    "51": {
      plant: 51,
      name: "\u7EFF\u73AF\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 20,
      out: 124
    },
    "52": {
      plant: 52,
      name: "\u9ED1\u73AF\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 20,
      out: 125
    },
    "53": {
      plant: 53,
      name: "\u84DD\u73AF\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 20,
      out: 126
    },
    "54": {
      plant: 54,
      name: "\u767E\u5929\u7EAA\u5FF5\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 10,
      exp: 2,
      qty: 10,
      out: 131
    },
    "55": {
      plant: 55,
      name: "\u5927\u9633\u5149\u679C\u79CD\u5B50",
      level: 0,
      seasons: 2,
      minutes: 25,
      exp: 1,
      qty: 10,
      out: 151
    },
    "56": {
      plant: 56,
      name: "\u6708\u4EAE\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 40,
      out: 161
    },
    "57": {
      plant: 57,
      name: "\u592A\u9633\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 45,
      exp: 1,
      qty: 24,
      out: 162
    },
    "58": {
      plant: 58,
      name: "\u69B4\u83B2\u79CD\u5B50",
      level: 11,
      seasons: 1,
      minutes: 240,
      exp: 1,
      qty: 48,
      out: 173
    },
    "59": {
      plant: 59,
      name: "\u571F\u8C46\u79CD\u5B50",
      level: 21,
      seasons: 1,
      minutes: 240,
      exp: 1,
      qty: 60,
      out: 174
    },
    "60": {
      plant: 60,
      name: "\u8FA3\u6912\u79CD\u5B50",
      level: 32,
      seasons: 1,
      minutes: 240,
      exp: 1,
      qty: 98,
      out: 175
    },
    "61": {
      plant: 61,
      name: "\u674E\u5B50\u79CD\u5B50",
      level: 43,
      seasons: 1,
      minutes: 240,
      exp: 1,
      qty: 73,
      out: 176
    },
    "62": {
      plant: 62,
      name: "\u5E7B\u5149\u9633\u5149\u679C\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 15,
      out: 225
    },
    "63": {
      plant: 63,
      name: "\u5E7B\u5149\u6930\u5B50\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 34,
      out: 226
    },
    "64": {
      plant: 64,
      name: "\u5723\u8BDE\u94C3\u94DB\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 15,
      out: 238
    },
    "65": {
      plant: 65,
      name: "\u5723\u8BDE\u5F69\u7403\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 15,
      out: 239
    },
    "66": {
      plant: 66,
      name: "\u5723\u8BDE\u5F69\u5E26\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 15,
      out: 240
    },
    "67": {
      plant: 67,
      name: "\u5723\u8BDE\u661F\u661F\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 15,
      out: 241
    },
    "68": {
      plant: 68,
      name: "\u5723\u8BDE\u76D2\u5B50\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 15,
      out: 242
    },
    "69": {
      plant: 69,
      name: "\u661F\u5149\u8349\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 24,
      out: 300
    },
    "70": {
      plant: 70,
      name: "\u661F\u5149\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 16,
      out: 301
    },
    "71": {
      plant: 71,
      name: "\u4E2D\u56FD\u7ED3\u79CD\u5B50",
      level: 1,
      seasons: 1,
      minutes: 30,
      exp: 2,
      qty: 20,
      out: 314
    },
    "72": {
      plant: 72,
      name: "\u7206\u7AF9\u79CD\u5B50",
      level: 1,
      seasons: 1,
      minutes: 45,
      exp: 3,
      qty: 20,
      out: 315
    },
    "73": {
      plant: 73,
      name: "\u55B7\u55B7\u8C4C\u8C46\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 12,
      out: 332
    },
    "74": {
      plant: 74,
      name: "\u5251\u9B42\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 45,
      exp: 1,
      qty: 4,
      out: 363
    },
    "75": {
      plant: 75,
      name: "\u91D1\u5E01\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 10,
      out: 381
    },
    "76": {
      plant: 76,
      name: "\u661F\u5143\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 10,
      out: 382
    },
    "77": {
      plant: 77,
      name: "\u7EA2\u8272\u84B2\u516C\u82F1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 10,
      exp: 1,
      qty: 25,
      out: 391
    },
    "78": {
      plant: 78,
      name: "\u7EAF\u767D\u94C3\u5170\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 20,
      exp: 1,
      qty: 30,
      out: 392
    },
    "79": {
      plant: 79,
      name: "\u5BFF\u53F8\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 10,
      exp: 1,
      qty: 15,
      out: 435
    },
    "80": {
      plant: 80,
      name: "\u7CEF\u7C73\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 26,
      out: 444
    },
    "81": {
      plant: 81,
      name: "\u53CB\u7231\u5723\u5FC3\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 25,
      exp: 1,
      qty: 10,
      out: 623
    },
    "82": {
      plant: 82,
      name: "\u70ED\u60C5\u5723\u5FC3\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 55,
      exp: 1,
      qty: 10,
      out: 624
    },
    "83": {
      plant: 83,
      name: "\u5723\u8BDE\u6811\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 30,
      out: 643
    },
    "84": {
      plant: 84,
      name: "\u7F24\u7EB7\u679C\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 30,
      out: 727
    },
    "85": {
      plant: 85,
      name: "\u597D\u4E8B\u6210\u53CC\u79CD\u5B50",
      level: 0,
      seasons: 2,
      minutes: 30,
      exp: 1,
      qty: 10,
      out: 741
    },
    "86": {
      plant: 86,
      name: "\u7CBD\u53F6\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 15,
      exp: 1,
      qty: 25,
      out: 801
    },
    "87": {
      plant: 87,
      name: "\u5C0F\u5C0F\u7684\u68A6\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 15,
      exp: 1,
      qty: 10,
      out: 815
    },
    "88": {
      plant: 88,
      name: "\u5468\u5E74\u8377\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 20,
      out: 1015
    },
    "89": {
      plant: 89,
      name: "\u5F69\u8679\u82B1\u79CD\u5B50",
      level: 0,
      seasons: 1,
      minutes: 30,
      exp: 1,
      qty: 1,
      out: 1149
    },
    "90": {
      plant: 90,
      name: "\u4E3A\u4E86\u6D4B\u8BD5",
      level: 43,
      seasons: 1,
      minutes: 480,
      exp: 1,
      qty: 35,
      out: 1204
    }
  };

  // server/src/game/sfs2014/farm.ts
  var SEEDS = seeds_default;
  var PLANT_SEED = 10;
  var TOTAL_LANDS = 16;
  var START_LANDS = 6;
  var STARTING_SEEDS = [[1, 5], [2, 5], [4, 5]];
  var LEVEL_1_EXP = 5;
  function farmOf(w, p) {
    let f = p.record.farm;
    if (!f) {
      f = { exp: LEVEL_1_EXP, lands: Array.from({ length: START_LANDS }, (_, i) => i), next: 1, crops: [], planted: Array(TOTAL_LANDS).fill(0) };
      const owned = ownedOf(p);
      owned[PLANT_SEED] ??= {};
      for (const [id, n] of STARTING_SEEDS) owned[PLANT_SEED][id] = (owned[PLANT_SEED][id] ?? 0) + n;
      p.record.farm = f;
    }
    if (!(f.exp >= LEVEL_1_EXP)) f.exp = LEVEL_1_EXP;
    void w;
    return f;
  }
  function cropWire(w, c) {
    const seed = SEEDS[String(c.seed)];
    const need = (seed?.minutes ?? 30) * 6e4;
    const grown = Math.max(0, w.now().getTime() - c.since);
    const fruit = grown >= need;
    return {
      ci: c.ci,
      r: seed?.plant ?? c.seed,
      hi: c.land,
      s: c.season,
      fc: fruit ? seed?.qty ?? 1 : 0,
      rm: fruit ? 2 : 1,
      gt: Math.min(grown, need),
      p: 0,
      gp: fruit ? 4 : Math.min(3, Math.floor(grown / need * 4)),
      pest: c.pest,
      weed: c.weed,
      me: 0,
      mo: 0,
      mmo: 0
    };
  }
  function globalInfo(f) {
    return { exp: f.exp, lc: f.lands.length, me: 0, music: false, wt: false, w: 0, wc: 0, l: f.lands.join(",") };
  }
  function installFarm(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
    const whole = (s, p, cmd) => {
      const f = farmOf(w, p);
      send(s, cmd, { g: globalInfo(f), li: f.planted, cs: f.crops.map((c) => cropWire(w, c)) });
    };
    w.on("FarmExtension.42_1", async (s, p) => {
      const fresh = !p.record.farm;
      whole(s, p, "42_1");
      if (fresh) await w.save(p);
    });
    w.on("FarmExtension.42_2", (s, p) => whole(s, p, "42_2"));
    w.on("FarmExtension.42_3", (s, p, params) => {
      const c = farmOf(w, p).crops.find((x) => x.ci === Number(params.ci));
      send(s, "42_3", c ? { res: 1, c: cropWire(w, c) } : { res: -15 });
    });
    w.on("FarmExtension.42_4", async (s, p, params) => {
      const q = params ?? {};
      const f = farmOf(w, p);
      const seedId = Number(q.r);
      const land = Number(q.h);
      const seed = SEEDS[String(seedId)];
      let res = 1;
      if (!seed) res = -14;
      else if (!f.lands.includes(land)) res = -8;
      else if (f.crops.some((c) => c.land === land)) res = -7;
      else if (amountOf(p, PLANT_SEED, seedId) <= 0) res = -13;
      if (res !== 1) {
        send(s, "42_4", { res });
        return;
      }
      change(s, p, [[PLANT_SEED, seedId, -1]]);
      const crop = { ci: f.next++, seed: seedId, land, season: 1, since: w.now().getTime(), pest: false, weed: false };
      f.crops.push(crop);
      f.planted[land] = (f.planted[land] ?? 0) + 1;
      f.exp += 1;
      send(s, "42_4", { res: 1, exp: 1, c: cropWire(w, crop) });
      await w.save(p);
    });
    w.on("FarmExtension.42_5", async (s, p, params) => {
      const f = farmOf(w, p);
      const i = f.crops.findIndex((x) => x.ci === Number(params.c));
      if (i < 0) {
        send(s, "42_5", { res: -15 });
        return;
      }
      const [c] = f.crops.splice(i, 1);
      send(s, "42_5", { res: 1, c: { ...cropWire(w, c), rm: 3 } });
      await w.save(p);
    });
    const pick2 = (s, p, c, set) => {
      const f = farmOf(w, p);
      const seed = SEEDS[String(c.seed)];
      const wire2 = cropWire(w, c);
      if (!seed || wire2.rm !== 2) return { res: -9, exp: 0, num: 0 };
      change(s, p, [[ITEM, seed.out, seed.qty]], set);
      f.exp += seed.exp;
      if (c.season < seed.seasons) {
        c.season += 1;
        c.since = w.now().getTime();
      } else f.crops.splice(f.crops.indexOf(c), 1);
      return { res: 1, exp: seed.exp, num: seed.qty };
    };
    w.on("FarmExtension.42_6", async (s, p, params) => {
      const q = params ?? {};
      const f = farmOf(w, p);
      const c = f.crops.find((x) => x.ci === Number(q.ci));
      if (!c) {
        send(s, "42_6", { res: -15 });
        return;
      }
      const r = pick2(s, p, c, Number(q.c) || 0);
      const after = f.crops.includes(c) ? cropWire(w, c) : { ...cropWire(w, c), rm: 3 };
      send(s, "42_6", { ...r, c: after, bs: 0 });
      if (r.res === 1) await w.save(p);
    });
    const tend = (cmd, field) => w.on(`FarmExtension.${cmd}`, async (s, p, params) => {
      const c = farmOf(w, p).crops.find((x) => x.ci === Number(params.ci));
      if (!c) {
        send(s, cmd, { res: -15 });
        return;
      }
      if (!c[field]) {
        send(s, cmd, { res: field === "pest" ? -2 : -3, exp: 0, c: cropWire(w, c) });
        return;
      }
      c[field] = false;
      farmOf(w, p).exp += 2;
      send(s, cmd, { res: 1, exp: 2, c: cropWire(w, c) });
      await w.save(p);
    });
    tend("42_7", "weed");
    tend("42_8", "pest");
    w.on("FarmExtension.42_9", (s, p, params) => {
      const c = farmOf(w, p).crops.find((x) => x.ci === Number(params.ci));
      send(s, "42_9", c ? { res: 1, c: cropWire(w, c) } : { res: -15 });
    });
    w.on("FarmExtension.42_10", async (s, p, params) => {
      const q = params ?? {};
      const f = farmOf(w, p);
      const land = Number(q.l);
      const cost = 1e3 * Math.max(1, f.lands.length - START_LANDS + 1);
      if (f.lands.length >= TOTAL_LANDS) return send(s, "42_10", { res: -18 });
      if (f.lands.includes(land) || land < 0 || land >= TOTAL_LANDS) return send(s, "42_10", { res: -8 });
      if (amountOf(p, MONEY, JIN_BI) < cost) return send(s, "42_10", { res: -19 });
      change(s, p, [[MONEY, JIN_BI, -cost]]);
      f.lands.push(land);
      f.lands.sort((a, b) => a - b);
      send(s, "42_10", { res: 1, exp: 0 });
      await w.save(p);
    });
    w.on("FarmExtension.42_15", async (s, p, params) => {
      const set = Number(params.c) || 0;
      const f = farmOf(w, p);
      const haos = [];
      for (const c of [...f.crops]) {
        const land = c.land;
        const r = pick2(s, p, c, set);
        if (r.res === 1) haos.push({ landId: land, c: f.crops.includes(c) ? cropWire(w, c) : { ...cropWire(w, c), rm: 3 }, exp: r.exp, num: r.num });
      }
      send(s, "42_15", { res: haos.length ? 1 : -16, bsc: 0, haos });
      if (haos.length) await w.save(p);
    });
    w.on("FarmExtension.42_20", (s) => send(s, "42_20", { gl: [] }));
    w.on("FarmExtension.42_11", (s, p) => {
      const f = farmOf(w, p);
      const ripe = f.crops.some((c) => cropWire(w, c).rm === 2);
      const me = {
        n: p.name,
        nn: p.name,
        exp: f.exp,
        cp: ripe,
        w: f.crops.some((c) => c.weed),
        p: f.crops.some((c) => c.pest),
        wi: false,
        cl: String(p.record.avatar ?? ""),
        v: 0,
        nnc: ""
      };
      send(s, "42_11", { num: 1, info: [me] });
    });
    w.on("FarmExtension.42_12", (s) => send(s, "42_12", { r: [] }));
    w.on("FarmExtension.42_13", async (s, p, params) => {
      const f = farmOf(w, p);
      if (f.bonus) return send(s, "42_13", { res: -1 });
      f.bonus = true;
      change(s, p, [[PLANT_SEED, 41, 3], [PLANT_SEED, 42, 3]], Number(params.c) || 0);
      send(s, "42_13", { res: 1 });
      await w.save(p);
    });
    w.on("FarmExtension.42_14", (s) => send(s, "42_14", { res: -19 }));
  }

  // server/src/game/sfs2014/pets.ts
  var EXP_ITEMS = {
    5: 1e3,
    6: 3e3,
    7: 5e3,
    8: 24152,
    9: 48305,
    159: 241527,
    177: 2e5,
    198: 241527,
    223: 241527,
    228: 500,
    271: 600,
    272: 1500,
    273: 4e3,
    274: 7e3,
    275: 120763,
    276: 481852,
    320: 1e4,
    327: 1e4,
    344: 6e3,
    349: 1e4,
    378: 1e4,
    403: 1e4,
    452: 1e4,
    453: 476962,
    476: 5991680,
    510: 5991680,
    511: 476962,
    556: 241527,
    586: 1e4,
    593: 1e6,
    731: 1e6,
    739: 2e4,
    974: 1e5,
    975: 2361903
  };
  var LEVEL_ITEMS = { 453: 50, 511: 50 };
  function expOfItem(id) {
    return EXP_ITEMS[id] ?? 0;
  }
  function expToLevel(lvl, exp, to) {
    let need = -exp;
    for (let l = lvl; l < to; l++) need += expToNext(l);
    return Math.max(0, need);
  }
  function installPets(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
    w.on("PJXExtension.2_1_11", async (s, p, params) => {
      const q = params ?? {};
      const ids = String(q.pps ?? "").split("#").filter(Boolean).map(Number);
      const all = bagOf(p);
      const byId = new Map(all.map((x) => [x.uid, x]));
      const listed = ids.map((i) => byId.get(i)).filter((x) => !!x);
      const { bag, rest } = bagAndWarehouse(p);
      let order;
      if (Number(q.ppt) === 1) {
        for (const x of listed) x.wh = true;
        order = [...bag.filter((x) => !listed.includes(x)), ...listed, ...rest.filter((x) => !listed.includes(x))];
      } else {
        const nb = listed.slice(0, 6);
        if (!nb.length) return send(s, "2_1_11", { r: 0 });
        for (const x of bag) if (!nb.includes(x)) x.wh = true;
        for (const x of nb) x.wh = false;
        order = [...nb, ...all.filter((x) => !nb.includes(x))];
      }
      all.splice(0, all.length, ...order);
      if (p.record.followPet && !bagAndWarehouse(p).bag.some((x) => x.uid === p.record.followPet)) p.record.followPet = 0;
      send(s, "2_1_11", { r: 1, ...bagMessage(p) });
      await w.save(p);
    });
    w.on("PJXExtension.2_1_12", async (s, p, params) => {
      const id = Number(params.id) || 0;
      p.record.followPet = bagAndWarehouse(p).bag.some((x) => x.uid === id) ? id : 0;
      send(s, "2_1_12", { r: 1, id: p.record.followPet });
      await w.save(p);
    });
    const brief = (x) => {
      const wire2 = petWire(x);
      return { id: wire2.id, ri: wire2.r, n: wire2.n, fr: wire2.fr, lv: wire2.lv, gd: Number(x.got ?? w.now().getTime()), pr: wire2.pr };
    };
    w.on("PJXExtension.2_1_S", (s, p) => {
      const { rest } = bagAndWarehouse(p);
      const flag = (x, k) => x[k] === true;
      send(s, "2_1_S", {
        ns: rest.filter((x) => !flag(x, "elite") && !flag(x, "bye")).map(brief),
        rb: rest.filter((x) => flag(x, "bye")).map(brief),
        es: rest.filter((x) => flag(x, "elite") && !flag(x, "bye")).map(brief)
      });
    });
    w.on("PJXExtension.2_1_R", (s, p, params) => {
      const id = Number(params.pi) || 0;
      const x = bagOf(p).find((y) => y.uid === id);
      send(s, "2_1_R", x ? { r: 1, p: petWire(x) } : { r: 0 });
    });
    for (const [cmd, key2, arg] of [["2_1_O", "elite", "e"], ["2_1_P", "bye", "f"]]) {
      w.on(`PJXExtension.${cmd}`, async (s, p, params) => {
        const q = params ?? {};
        const x = bagOf(p).find((y) => y.uid === (Number(q.pi) || 0));
        if (x) x[key2] = q[arg] === true || q[arg] === "true" || q[arg] === 1;
        send(s, cmd, { r: x ? 1 : 0 });
        await w.save(p);
      });
    }
    const healed = (s, p, uids) => {
      const pl = bagAndWarehouse(p).bag.filter((x) => !uids || uids.includes(x.uid)).map(petWire);
      if (pl.length) s.sendBytes(S.ext({ _cmd: "2_1_0", pl }), "2_1_0 healed");
    };
    w.on("PJXExtension.2_1_16", (s, p, params) => {
      const id = Number(params?.id) || 0;
      healed(s, p, [id]);
      send(s, "2_1_16", { r: 1, id, c: 0 });
    });
    w.on("PJXExtension.2_1_17", (s, p) => {
      healed(s, p);
      send(s, "2_1_17", { r: 1, c: 0 });
    });
    w.on("PJXExtension.2_1_18", (s, p) => {
      healed(s, p);
      send(s, "2_1_18", { r: 1 });
    });
    w.on("MaterialExtension.3_1_0", async (s, p, params) => {
      const q = params ?? {};
      const type = Number(q.t);
      const id = Number(q.id);
      const n = Math.max(1, Number(q.n) || 1);
      const pet = Number(Array.isArray(q.ext) ? q.ext[0] : 0);
      const x = bagOf(p).find((y) => y.uid === pet);
      const to = LEVEL_ITEMS[id];
      const gain = to ? x && x.lvl < to ? expToLevel(x.lvl, x.exp ?? 0, to) : 0 : expOfItem(id) * n;
      if (type !== ITEM || !gain || !x || amountOf(p, ITEM, id) < n) {
        return send(s, "3_1_0", { r: 0, t: type, id, n: 0 });
      }
      const report = useExpItem(s, p, id, to ? 1 : n, pet, gain);
      send(s, "3_1_0", { r: 1, t: type, id, n: to ? 1 : n, p: report });
      await w.save(p);
    });
  }
  function useExpItem(s, p, id, n, pet, gain) {
    change(s, p, [[ITEM, id, -n]]);
    const [report] = gainExp(p, [pet], gain);
    const x = bagOf(p).find((y) => y.uid === pet);
    if (x) s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(x)] }), "2_1_0 experience");
    return report;
  }

  // server/src/game/sfs2014/data/mall2014.json
  var mall2014_default = { goods: { "1_32": [1800, 0, 1440, 0], "1_33": [4200, 0, 3360, 0], "1_34": [600, 0, 480, 0], "1_42": [2200, 0, 1760, 0], "1_44": [800, 0, 640, 0], "1_46": [1e3, 0, 800, 0], "1_47": [1e3, 0, 800, 0], "1_48": [1, 0, 1, 0], "1_50": [1e3, 0, 800, 0], "1_51": [2200, 0, 1760, 0], "1_52": [2e3, 0, 1600, 0], "1_53": [4800, 0, 3840, 0], "1_54": [1e3, 0, 800, 0], "1_55": [2200, 0, 1760, 0], "1_56": [1600, 0, 1280, 0], "1_57": [4300, 0, 3440, 0], "1_58": [600, 0, 480, 0], "1_59": [1e3, 0, 800, 0], "1_60": [2e3, 0, 1600, 0], "1_62": [800, 0, 640, 0], "1_63": [1100, 0, 880, 0], "1_65": [0, 20, 0, 20], "1_66": [0, 30, 0, 30], "1_67": [0, 20, 0, 20], "1_68": [0, 20, 0, 20], "1_69": [0, 30, 0, 30], "1_70": [0, 20, 0, 20], "1_71": [2e3, 0, 1600, 0], "1_72": [4200, 0, 3360, 0], "1_73": [800, 0, 640, 0], "1_74": [2300, 0, 1840, 0], "1_76": [800, 0, 640, 0], "1_78": [2200, 0, 1760, 0], "1_79": [4700, 0, 3760, 0], "1_80": [1e3, 0, 800, 0], "1_81": [2e3, 0, 1600, 0], "1_82": [2e3, 0, 1600, 0], "1_83": [4800, 0, 3840, 0], "1_84": [1e3, 0, 800, 0], "1_85": [2e3, 0, 1600, 0], "1_86": [2500, 0, 2e3, 0], "1_87": [4500, 0, 3600, 0], "1_88": [900, 0, 720, 0], "1_89": [2500, 0, 2e3, 0], "1_90": [4500, 0, 3600, 0], "1_91": [900, 0, 720, 0], "1_92": [0, 20, 0, 20], "1_93": [0, 30, 0, 30], "1_94": [0, 20, 0, 20], "1_95": [0, 15, 0, 15], "1_96": [0, 20, 0, 20], "1_97": [0, 20, 0, 20], "1_98": [0, 20, 0, 20], "1_111": [5e3, 0, 5e3, 0], "1_112": [8e3, 0, 8e3, 0], "1_113": [12e3, 0, 12e3, 0], "1_114": [5e3, 0, 5e3, 0], "1_115": [8e3, 0, 8e3, 0], "1_116": [8e3, 0, 8e3, 0], "1_117": [0, 25, 0, 20], "1_118": [0, 40, 0, 32], "1_119": [0, 30, 0, 24], "1_120": [0, 20, 0, 16], "1_121": [0, 15, 0, 12], "1_123": [0, 30, 0, 24], "1_125": [0, 15, 0, 12], "1_126": [0, 25, 0, 20], "1_127": [0, 20, 0, 16], "1_129": [2e3, 0, 1600, 0], "1_130": [4e3, 0, 3200, 0], "1_131": [1e3, 0, 800, 0], "1_132": [2e3, 0, 1600, 0], "1_133": [4e3, 0, 3200, 0], "1_134": [1e3, 0, 800, 0], "1_135": [1500, 0, 1200, 0], "1_137": [3e3, 0, 2400, 0], "1_138": [3500, 0, 2800, 0], "1_139": [0, 35, 0, 28], "1_140": [0, 70, 0, 56], "1_141": [0, 20, 0, 16], "1_142": [0, 40, 0, 32], "1_143": [0, 65, 0, 52], "1_144": [0, 20, 0, 16], "1_145": [0, 30, 0, 30], "1_146": [0, 50, 0, 50], "1_149": [0, 30, 0, 30], "1_154": [0, 35, 0, 28], "1_155": [0, 55, 0, 44], "1_156": [0, 35, 0, 28], "1_157": [0, 20, 0, 16], "1_158": [0, 40, 0, 32], "1_159": [0, 50, 0, 40], "1_160": [0, 35, 0, 28], "1_161": [0, 20, 0, 16], "1_172": [0, 45, 0, 45], "1_173": [0, 75, 0, 75], "1_174": [0, 30, 0, 24], "1_175": [0, 30, 0, 24], "1_176": [0, 55, 0, 55], "1_177": [0, 20, 0, 16], "1_178": [0, 30, 0, 30], "1_179": [0, 25, 0, 25], "1_180": [3e3, 0, 3e3, 0], "1_181": [5e3, 0, 5e3, 0], "1_182": [2e3, 0, 2e3, 0], "1_183": [3e3, 0, 3e3, 0], "1_184": [5e3, 0, 5e3, 0], "1_185": [2e3, 0, 2e3, 0], "1_186": [3e3, 0, 3e3, 0], "1_187": [6e3, 0, 6e3, 0], "1_188": [2e3, 0, 2e3, 0], "1_189": [3e3, 0, 3e3, 0], "1_190": [6e3, 0, 6e3, 0], "1_191": [2e3, 0, 2e3, 0], "1_200": [0, 30, 0, 24], "1_201": [0, 40, 0, 32], "1_202": [0, 20, 0, 16], "1_203": [0, 35, 0, 28], "1_204": [0, 25, 0, 20], "1_205": [0, 30, 0, 24], "1_207": [0, 20, 0, 16], "1_208": [0, 20, 0, 16], "1_209": [0, 25, 0, 20], "1_210": [3e3, 0, 2400, 0], "1_211": [5e3, 0, 4e3, 0], "1_212": [2e3, 0, 1600, 0], "1_213": [3e3, 0, 2400, 0], "1_214": [5e3, 0, 4e3, 0], "1_215": [2e3, 0, 1600, 0], "1_216": [3e3, 0, 2400, 0], "1_217": [0, 30, 0, 24], "1_218": [0, 50, 0, 40], "1_219": [0, 20, 0, 16], "1_220": [0, 30, 0, 24], "1_221": [0, 25, 0, 20], "1_222": [0, 25, 0, 20], "1_223": [0, 30, 0, 24], "1_224": [0, 30, 0, 24], "1_225": [0, 50, 0, 40], "1_226": [0, 25, 0, 20], "1_227": [0, 30, 0, 24], "1_228": [0, 30, 0, 24], "1_229": [0, 25, 0, 20], "1_231": [0, 25, 0, 20], "1_232": [0, 25, 0, 20], "1_233": [0, 25, 0, 20], "1_234": [0, 25, 0, 20], "1_235": [0, 30, 0, 24], "1_236": [0, 55, 0, 44], "1_237": [0, 30, 0, 24], "1_238": [0, 35, 0, 28], "1_239": [0, 35, 0, 28], "1_240": [0, 35, 0, 28], "1_242": [0, 25, 0, 20], "1_243": [0, 20, 0, 16], "1_248": [0, 30, 0, 24], "1_249": [0, 40, 0, 32], "1_250": [0, 20, 0, 16], "1_251": [0, 30, 0, 24], "1_252": [0, 30, 0, 24], "1_253": [0, 35, 0, 28], "1_255": [0, 25, 0, 20], "1_256": [0, 25, 0, 20], "1_257": [0, 30, 0, 24], "1_261": [0, 150, 0, 150], "1_262": [0, 100, 0, 100], "1_263": [0, 80, 0, 80], "1_264": [0, 24, 0, 24], "1_265": [0, 40, 0, 40], "1_266": [0, 32, 0, 32], "1_267": [0, 16, 0, 16], "1_268": [0, 28, 0, 28], "1_269": [0, 28, 0, 28], "1_271": [0, 20, 0, 20], "1_272": [0, 20, 0, 20], "1_276": [0, 24, 0, 24], "1_277": [0, 40, 0, 40], "1_278": [0, 16, 0, 16], "1_279": [0, 28, 0, 28], "1_280": [0, 24, 0, 24], "1_282": [0, 20, 0, 20], "1_283": [0, 24, 0, 24], "1_284": [1500, 0, 1200, 0], "1_286": [1500, 0, 1200, 0], "1_287": [1e3, 0, 800, 0], "1_288": [1500, 0, 1200, 0], "1_289": [3500, 0, 2800, 0], "1_290": [1500, 0, 1200, 0], "1_291": [1e3, 0, 800, 0], "1_292": [0, 30, 0, 24], "1_293": [0, 40, 0, 32], "1_294": [0, 20, 0, 16], "1_295": [0, 35, 0, 28], "1_296": [0, 90, 0, 72], "1_297": [0, 30, 0, 24], "1_298": [0, 30, 0, 24], "1_299": [0, 40, 0, 32], "1_300": [0, 20, 0, 16], "1_301": [0, 20, 0, 16], "1_302": [0, 90, 0, 72], "1_303": [0, 30, 0, 24], "1_304": [0, 40, 0, 32], "1_305": [0, 20, 0, 16], "1_306": [0, 35, 0, 28], "1_307": [0, 30, 0, 24], "1_308": [0, 35, 0, 28], "1_309": [0, 45, 0, 36], "1_310": [0, 25, 0, 20], "1_314": [0, 30, 0, 24], "1_315": [0, 40, 0, 32], "1_316": [0, 20, 0, 16], "1_317": [0, 80, 0, 64], "1_318": [0, 30, 0, 24], "1_319": [0, 30, 0, 24], "1_320": [0, 40, 0, 32], "1_321": [0, 20, 0, 16], "1_322": [0, 20, 0, 16], "1_323": [0, 24, 0, 24], "1_324": [0, 32, 0, 32], "1_325": [0, 16, 0, 16], "1_326": [0, 28, 0, 28], "1_327": [0, 24, 0, 24], "1_328": [0, 24, 0, 24], "1_329": [0, 36, 0, 36], "1_330": [0, 24, 0, 24], "1_331": [0, 16, 0, 16], "1_333": [0, 45, 0, 36], "1_334": [0, 25, 0, 20], "1_335": [0, 20, 0, 16], "1_336": [0, 35, 0, 28], "1_337": [0, 30, 0, 24], "1_338": [0, 30, 0, 24], "1_339": [0, 45, 0, 36], "1_340": [0, 25, 0, 20], "1_341": [0, 30, 0, 24], "1_342": [0, 35, 0, 28], "1_343": [0, 30, 0, 24], "1_345": [0, 20, 0, 16], "1_346": [0, 25, 0, 20], "1_347": [0, 30, 0, 24], "1_348": [0, 50, 0, 40], "1_349": [0, 30, 0, 24], "1_350": [0, 40, 0, 32], "1_351": [0, 40, 0, 32], "1_352": [0, 45, 0, 36], "1_353": [0, 24, 0, 24], "1_354": [0, 32, 0, 32], "1_355": [0, 16, 0, 16], "1_356": [0, 24, 0, 24], "1_357": [0, 28, 0, 28], "1_358": [0, 24, 0, 24], "1_360": [0, 16, 0, 16], "1_361": [0, 24, 0, 24], "1_362": [0, 24, 0, 24], "1_365": [0, 30, 0, 24], "1_366": [0, 40, 0, 32], "1_367": [0, 20, 0, 16], "1_368": [0, 30, 0, 24], "1_369": [0, 20, 0, 16], "1_370": [0, 30, 0, 24], "1_371": [0, 40, 0, 32], "1_372": [0, 25, 0, 20], "1_373": [0, 30, 0, 24], "1_374": [0, 30, 0, 24], "1_376": [0, 300, 0, 200], "1_377": [0, 160, 0, 160], "1_378": [0, 160, 0, 160], "1_379": [0, 144, 0, 115], "1_380": [0, 24, 0, 24], "1_381": [0, 32, 0, 32], "1_382": [0, 40, 0, 40], "1_383": [0, 24, 0, 24], "1_384": [0, 32, 0, 32], "1_385": [0, 8, 0, 8], "1_386": [0, 10, 0, 10], "1_387": [0, 6, 0, 6], "1_388": [0, 6, 0, 6], "1_389": [0, 8, 0, 8], "1_390": [0, 24, 0, 24], "1_391": [0, 32, 0, 32], "1_392": [0, 24, 0, 24], "1_393": [0, 16, 0, 16], "1_394": [0, 24, 0, 24], "1_395": [0, 28, 0, 28], "1_396": [0, 40, 0, 40], "1_397": [0, 16, 0, 16], "1_398": [0, 16, 0, 16], "1_404": [0, 30, 0, 24], "1_405": [0, 55, 0, 44], "1_406": [0, 30, 0, 24], "1_407": [0, 100, 0, 80], "1_408": [0, 35, 0, 28], "1_409": [0, 24, 0, 24], "1_410": [0, 32, 0, 32], "1_411": [0, 24, 0, 24], "1_412": [0, 20, 0, 20], "1_413": [0, 28, 0, 28], "1_414": [0, 40, 0, 40], "1_415": [0, 24, 0, 24], "1_421": [0, 30, 0, 24], "1_422": [0, 40, 0, 32], "1_423": [0, 25, 0, 20], "1_424": [0, 20, 0, 16], "1_425": [0, 20, 0, 16], "1_426": [3e3, 0, 2400, 0], "1_427": [5e3, 0, 4e3, 0], "1_428": [2e3, 0, 1600, 0], "1_429": [3e3, 0, 2400, 0], "1_430": [3e3, 0, 2400, 0], "1_431": [5e3, 0, 4e3, 0], "1_432": [2e3, 0, 1600, 0], "1_433": [3e3, 0, 2400, 0], "1_434": [0, 30, 0, 24], "1_435": [0, 35, 0, 28], "1_436": [0, 35, 0, 28], "1_437": [0, 30, 0, 24], "1_438": [0, 35, 0, 28], "1_439": [0, 44, 0, 44], "1_440": [0, 45, 0, 45], "1_441": [0, 44, 0, 44], "1_442": [0, 45, 0, 45], "1_443": [0, 24, 0, 24], "1_444": [0, 32, 0, 32], "1_445": [0, 20, 0, 20], "1_446": [0, 24, 0, 24], "1_447": [0, 24, 0, 24], "1_448": [0, 28, 0, 28], "1_449": [0, 16, 0, 16], "1_450": [0, 24, 0, 24], "1_451": [0, 32, 0, 32], "1_452": [0, 128, 0, 88], "1_454": [0, 35, 0, 28], "1_455": [0, 45, 0, 36], "1_456": [0, 25, 0, 20], "1_457": [0, 25, 0, 20], "1_458": [0, 40, 0, 32], "1_459": [0, 40, 0, 32], "1_460": [0, 35, 0, 28], "1_461": [0, 25, 0, 20], "1_465": [0, 30, 0, 24], "1_466": [0, 25, 0, 20], "1_467": [0, 35, 0, 28], "1_469": [0, 30, 0, 24], "1_471": [0, 45, 0, 45], "1_472": [0, 30, 0, 24], "1_473": [0, 45, 0, 36], "1_474": [0, 20, 0, 16], "1_475": [0, 35, 0, 28], "1_476": [0, 100, 0, 80], "1_477": [0, 35, 0, 28], "1_479": [0, 25, 0, 20], "1_480": [0, 90, 0, 72], "1_481": [0, 30, 0, 24], "1_482": [0, 45, 0, 36], "1_483": [0, 20, 0, 16], "1_484": [0, 35, 0, 28], "1_485": [0, 35, 0, 28], "1_486": [0, 100, 0, 80], "1_487": [0, 35, 0, 28], "1_488": [0, 40, 0, 32], "1_489": [0, 25, 0, 20], "1_490": [0, 30, 0, 24], "1_491": [0, 90, 0, 72], "1_492": [0, 24, 0, 24], "1_493": [0, 32, 0, 32], "1_494": [0, 20, 0, 20], "1_495": [0, 28, 0, 28], "1_496": [0, 28, 0, 28], "1_497": [0, 40, 0, 40], "1_498": [0, 16, 0, 16], "1_499": [0, 30, 0, 24], "1_500": [0, 45, 0, 36], "1_501": [0, 20, 0, 16], "1_502": [0, 40, 0, 32], "1_503": [0, 30, 0, 24], "1_504": [0, 45, 0, 36], "1_505": [0, 20, 0, 16], "1_506": [0, 100, 0, 80], "1_507": [0, 35, 0, 28], "1_511": [3e3, 0, 2400, 0], "1_512": [6e3, 0, 4800, 0], "1_513": [2500, 0, 2e3, 0], "1_514": [3e3, 0, 2400, 0], "1_515": [3500, 0, 2800, 0], "1_516": [6e3, 0, 4800, 0], "1_517": [3e3, 0, 2400, 0], "1_518": [0, 24, 0, 24], "1_519": [0, 32, 0, 32], "1_520": [0, 28, 0, 28], "1_521": [0, 20, 0, 20], "1_522": [0, 72, 0, 72], "1_523": [0, 28, 0, 28], "1_524": [0, 40, 0, 40], "1_525": [0, 28, 0, 28], "1_530": [0, 24, 0, 15], "1_544": [0, 30, 0, 24], "1_545": [0, 25, 0, 20], "1_546": [0, 35, 0, 28], "1_547": [0, 100, 0, 80], "1_548": [0, 45, 0, 36], "1_549": [0, 35, 0, 28], "1_550": [0, 45, 0, 36], "1_551": [0, 30, 0, 24], "1_553": [0, 188, 0, 188], "1_554": [0, 288, 0, 288], "1_555": [0, 288, 0, 288], "1_556": [0, 148, 0, 148], "1_557": [0, 488, 0, 488], "1_558": [0, 288, 0, 288], "1_559": [0, 388, 0, 388], "1_560": [0, 8, 0, 8], "1_561": [0, 10, 0, 10], "1_562": [0, 12, 0, 12], "1_563": [0, 8, 0, 8], "1_564": [0, 24, 0, 24], "1_565": [0, 32, 0, 32], "1_566": [0, 20, 0, 20], "1_567": [0, 28, 0, 28], "1_568": [0, 24, 0, 24], "1_573": [0, 80, 0, 64], "1_583": [0, 88, 0, 88], "1_585": [0, 80, 0, 64], "1_587": [2e3, 0, 2e3, 0], "1_588": [2e3, 0, 2e3, 0], "1_589": [0, 24, 0, 24], "1_590": [0, 32, 0, 32], "1_591": [0, 20, 0, 20], "1_592": [0, 24, 0, 24], "1_593": [0, 28, 0, 28], "1_594": [0, 36, 0, 36], "1_595": [0, 20, 0, 20], "1_596": [0, 24, 0, 24], "1_597": [0, 30, 0, 24], "1_598": [0, 40, 0, 32], "1_599": [0, 20, 0, 16], "1_600": [0, 90, 0, 72], "1_601": [0, 35, 0, 28], "1_603": [0, 25, 0, 20], "1_604": [0, 35, 0, 28], "1_605": [0, 35, 0, 28], "1_607": [0, 24, 0, 24], "1_608": [0, 32, 0, 32], "1_609": [0, 20, 0, 20], "1_610": [0, 24, 0, 24], "1_611": [0, 28, 0, 28], "1_612": [0, 36, 0, 36], "1_613": [0, 24, 0, 24], "1_614": [0, 24, 0, 24], "1_615": [0, 24, 0, 24], "1_618": [0, 88, 0, 88], "1_622": [2500, 0, 2e3, 0], "1_623": [5e3, 0, 4e3, 0], "1_624": [2e3, 0, 1600, 0], "1_625": [3e3, 0, 2400, 0], "1_627": [2e3, 0, 1600, 0], "1_628": [0, 40, 0, 32], "1_629": [0, 30, 0, 24], "1_630": [0, 40, 0, 32], "1_631": [0, 25, 0, 20], "1_632": [0, 35, 0, 28], "1_633": [0, 35, 0, 28], "1_634": [0, 45, 0, 36], "1_635": [0, 90, 0, 72], "1_636": [0, 50, 0, 50], "1_637": [0, 80, 0, 80], "1_638": [0, 100, 0, 100], "1_639": [0, 98, 0, 98], "1_640": [0, 98, 0, 98], "1_641": [0, 50, 0, 50], "1_642": [0, 50, 0, 50], "1_643": [0, 18, 0, 15], "1_644": [0, 18, 0, 15], "1_645": [0, 18, 0, 15], "1_646": [0, 100, 0, 80], "1_647": [0, 35, 0, 28], "1_648": [0, 123, 0, 99], "1_649": [0, 55, 0, 44], "1_650": [0, 30, 0, 24], "1_651": [0, 40, 0, 32], "1_652": [0, 123, 0, 99], "1_653": [0, 60, 0, 48], "1_654": [0, 35, 0, 28], "1_655": [0, 40, 0, 32], "1_656": [0, 180, 0, 120], "1_657": [0, 180, 0, 120], "1_658": [0, 45, 0, 36], "1_659": [0, 25, 0, 20], "1_660": [0, 30, 0, 24], "1_661": [0, 35, 0, 28], "1_662": [0, 35, 0, 28], "1_664": [0, 25, 0, 20], "1_668": [0, 100, 0, 80], "1_670": [0, 18, 0, 15], "1_671": [0, 18, 0, 15], "1_672": [0, 18, 0, 15], "1_681": [0, 40, 0, 32], "1_682": [0, 60, 0, 48], "1_683": [0, 40, 0, 32], "1_684": [0, 55, 0, 44], "1_685": [0, 35, 0, 28], "1_686": [0, 45, 0, 36], "1_687": [2500, 0, 2e3, 0], "1_688": [5e3, 0, 4e3, 0], "1_689": [2e3, 0, 1600, 0], "1_690": [3e3, 0, 2400, 0], "1_691": [5e3, 0, 4e3, 0], "1_692": [2e3, 0, 1600, 0], "1_693": [3e3, 0, 2400, 0], "1_697": [0, 88, 0, 88], "1_699": [0, 125, 0, 100], "1_700": [0, 125, 0, 100], "1_703": [0, 30, 0, 24], "1_704": [0, 40, 0, 32], "1_705": [0, 20, 0, 16], "1_706": [0, 30, 0, 24], "1_707": [0, 68, 0, 68], "1_708": [0, 68, 0, 68], "1_709": [0, 56, 0, 56], "1_710": [0, 56, 0, 56], "1_711": [0, 88, 0, 88], "1_712": [0, 88, 0, 88], "1_713": [0, 88, 0, 88], "1_714": [0, 88, 0, 88], "1_723": [0, 208, 0, 166], "1_725": [0, 30, 0, 24], "1_726": [0, 45, 0, 36], "1_727": [0, 25, 0, 20], "1_729": [0, 40, 0, 32], "1_730": [0, 35, 0, 28], "1_731": [0, 30, 0, 24], "1_732": [0, 25, 0, 20], "1_733": [0, 45, 0, 36], "1_741": [0, 180, 0, 120], "1_742": [0, 90, 0, 90], "1_745": [0, 30, 0, 30], "1_746": [0, 30, 0, 30], "1_756": [0, 30, 0, 24], "1_757": [0, 45, 0, 36], "1_758": [0, 35, 0, 28], "1_759": [0, 25, 0, 20], "1_760": [0, 35, 0, 28], "1_761": [0, 45, 0, 36], "1_762": [0, 125, 0, 100], "1_763": [0, 30, 0, 24], "1_765": [0, 50, 0, 50], "1_766": [0, 88, 0, 62], "1_770": [0, 30, 0, 24], "1_771": [0, 50, 0, 40], "1_772": [0, 35, 0, 28], "1_773": [0, 35, 0, 28], "1_774": [0, 30, 0, 24], "1_775": [0, 60, 0, 48], "1_776": [0, 30, 0, 24], "1_777": [0, 40, 0, 32], "1_779": [0, 88, 0, 88], "1_780": [0, 50, 0, 50], "1_781": [0, 120, 0, 96], "1_782": [0, 120, 0, 96], "1_791": [0, 65, 0, 52], "1_792": [0, 65, 0, 52], "1_793": [0, 65, 0, 52], "1_794": [0, 65, 0, 52], "1_797": [0, 50, 0, 40], "1_798": [0, 50, 0, 40], "1_799": [0, 50, 0, 40], "1_800": [0, 70, 0, 56], "1_801": [0, 70, 0, 56], "1_803": [0, 40, 0, 32], "1_804": [0, 30, 0, 24], "1_805": [0, 50, 0, 40], "1_806": [0, 25, 0, 20], "1_807": [0, 45, 0, 36], "1_808": [0, 50, 0, 40], "1_817": [0, 30, 0, 24], "1_818": [0, 45, 0, 36], "1_819": [0, 40, 0, 32], "1_820": [0, 30, 0, 24], "1_821": [0, 25, 0, 20], "1_822": [0, 50, 0, 40], "1_823": [0, 110, 0, 88], "1_824": [0, 35, 0, 28], "1_825": [0, 35, 0, 28], "1_826": [0, 25, 0, 20], "1_828": [0, 110, 0, 88], "1_832": [0, 50, 0, 40], "1_833": [0, 50, 0, 40], "1_834": [0, 50, 0, 40], "1_845": [0, 30, 0, 24], "1_846": [0, 25, 0, 20], "1_847": [0, 50, 0, 40], "1_848": [0, 40, 0, 32], "1_849": [0, 140, 0, 112], "1_850": [0, 35, 0, 28], "1_856": [0, 188, 0, 100], "1_860": [0, 10, 0, 10], "1_861": [0, 10, 0, 10], "1_864": [0, 44, 0, 35], "1_865": [0, 188, 0, 150], "1_866": [0, 63, 0, 50], "1_867": [0, 44, 0, 35], "1_868": [0, 107, 0, 85], "1_870": [0, 57, 0, 45], "1_875": [0, 38, 0, 38], "1_876": [0, 38, 0, 38], "1_877": [0, 38, 0, 38], "1_896": [0, 100, 0, 80], "1_897": [0, 100, 0, 80], "1_911": [0, 94, 0, 94], "1_912": [0, 188, 0, 120], "1_913": [0, 120, 0, 96], "1_914": [0, 59, 0, 59], "1_915": [0, 59, 0, 59], "1_916": [0, 59, 0, 59], "1_918": [0, 120, 0, 120], "1_919": [0, 120, 0, 120], "1_923": [0, 12, 0, 12], "1_924": [0, 18, 0, 18], "1_925": [0, 10, 0, 10], "1_926": [0, 8, 0, 8], "1_929": [0, 80, 0, 80], "1_930": [0, 33, 0, 33], "1_931": [0, 35, 0, 35], "1_932": [0, 40, 0, 40], "1_933": [0, 50, 0, 40], "1_934": [0, 99, 0, 99], "1_935": [0, 99, 0, 79], "1_936": [0, 40, 0, 32], "1_937": [0, 40, 0, 32], "1_952": [0, 100, 0, 80], "1_953": [0, 35, 0, 28], "1_954": [0, 35, 0, 28], "1_955": [0, 50, 0, 40], "1_956": [0, 188, 0, 120], "1_957": [0, 188, 0, 120], "1_962": [0, 100, 0, 80], "1_963": [0, 100, 0, 80], "1_965": [0, 88, 0, 88], "1_966": [0, 88, 0, 88], "1_967": [0, 88, 0, 88], "1_968": [0, 88, 0, 88], "1_970": [0, 35, 0, 28], "1_971": [0, 45, 0, 36], "1_972": [0, 25, 0, 20], "1_973": [0, 50, 0, 40], "1_974": [0, 35, 0, 28], "1_975": [0, 50, 0, 40], "1_976": [0, 25, 0, 20], "1_977": [0, 40, 0, 32], "1_978": [0, 40, 0, 32], "1_979": [0, 188, 0, 120], "1_986": [0, 188, 0, 188], "1_987": [0, 188, 0, 188], "1_988": [0, 300, 0, 200], "1_992": [0, 108, 0, 86], "1_993": [0, 38, 0, 30], "1_994": [0, 30, 0, 24], "1_995": [0, 55, 0, 44], "1_996": [0, 120, 0, 99], "1_997": [0, 289, 0, 289], "1_998": [0, 329, 0, 329], "1_999": [0, 195, 0, 195], "1_1000": [0, 499, 0, 499], "1_1001": [0, 289, 0, 289], "1_1002": [0, 389, 0, 389], "1_1003": [0, 188, 0, 120], "1_1004": [0, 45, 0, 36], "1_1005": [0, 120, 0, 96], "1_1006": [0, 55, 0, 44], "1_1009": [0, 35, 0, 28], "1_1010": [0, 45, 0, 36], "1_1011": [0, 25, 0, 20], "1_1012": [0, 35, 0, 28], "1_1013": [0, 50, 0, 40], "1_1015": [0, 180, 0, 120], "1_1016": [0, 248, 0, 198], "1_1017": [0, 60, 0, 48], "1_1018": [0, 35, 0, 28], "1_1019": [0, 35, 0, 28], "1_1020": [0, 42, 0, 34], "1_1021": [0, 30, 0, 24], "1_1022": [0, 35, 0, 28], "1_1023": [0, 110, 0, 88], "1_1024": [0, 40, 0, 32], "1_1025": [0, 80, 0, 64], "1_1026": [0, 150, 0, 120], "1_1027": [0, 150, 0, 120], "1_1037": [0, 100, 0, 80], "1_1038": [0, 100, 0, 80], "1_1039": [0, 100, 0, 80], "1_1046": [0, 30, 0, 24], "1_1047": [0, 20, 0, 16], "1_1048": [0, 30, 0, 24], "1_1049": [0, 40, 0, 32], "1_1050": [0, 30, 0, 24], "1_1052": [0, 90, 0, 90], "1_1053": [0, 98, 0, 98], "1_1054": [0, 98, 0, 98], "1_1062": [0, 50, 0, 40], "1_1063": [0, 50, 0, 40], "1_1064": [0, 38, 0, 30], "1_1065": [0, 38, 0, 30], "1_1066": [0, 44, 0, 35], "1_1067": [0, 44, 0, 35], "1_1068": [0, 30, 0, 24], "1_1069": [0, 40, 0, 32], "1_1070": [0, 20, 0, 16], "1_1071": [0, 30, 0, 24], "1_1072": [0, 88, 0, 88], "1_1073": [0, 30, 0, 24], "1_1074": [0, 40, 0, 32], "1_1075": [0, 20, 0, 16], "1_1076": [0, 30, 0, 24], "1_1077": [0, 30, 0, 24], "1_1090": [0, 150, 0, 120], "1_1091": [0, 150, 0, 120], "1_1092": [0, 150, 0, 120], "1_1093": [0, 150, 0, 120], "1_1094": [0, 35, 0, 28], "1_1095": [0, 50, 0, 40], "1_1096": [0, 30, 0, 24], "1_1097": [0, 40, 0, 32], "1_1099": [0, 35, 0, 28], "1_1100": [0, 30, 0, 24], "1_1101": [0, 80, 0, 80], "1_1102": [0, 80, 0, 80], "1_1103": [0, 50, 0, 50], "1_1104": [0, 50, 0, 50], "1_1105": [0, 50, 0, 50], "1_1106": [0, 50, 0, 50], "1_1107": [0, 50, 0, 50], "1_1108": [0, 50, 0, 50], "1_1109": [0, 50, 0, 50], "1_1110": [0, 50, 0, 50], "1_1111": [0, 50, 0, 50], "1_1112": [0, 50, 0, 50], "1_1113": [0, 50, 0, 50], "1_1114": [0, 50, 0, 50], "1_1115": [0, 50, 0, 50], "1_1116": [0, 50, 0, 50], "1_1117": [0, 50, 0, 50], "1_1118": [0, 50, 0, 50], "1_1119": [0, 50, 0, 50], "1_1120": [0, 50, 0, 50], "1_1121": [0, 50, 0, 50], "1_1122": [0, 50, 0, 50], "1_1123": [0, 50, 0, 50], "1_1124": [0, 50, 0, 50], "1_1125": [0, 50, 0, 50], "1_1126": [0, 50, 0, 50], "1_1127": [0, 50, 0, 50], "1_1128": [0, 50, 0, 50], "1_1129": [0, 50, 0, 50], "1_1130": [0, 50, 0, 50], "1_1131": [0, 50, 0, 50], "1_1132": [0, 50, 0, 50], "1_1133": [0, 50, 0, 50], "1_1134": [0, 50, 0, 50], "1_1135": [0, 50, 0, 50], "1_1136": [0, 50, 0, 50], "1_1137": [0, 50, 0, 50], "1_1138": [0, 50, 0, 50], "1_1139": [0, 50, 0, 50], "1_1140": [0, 50, 0, 50], "1_1141": [0, 50, 0, 50], "1_1142": [0, 50, 0, 50], "1_110001": [0, 80, 0, 64], "1_110002": [0, 80, 0, 64], "4_1": [200, 0, 160, 0], "4_2": [500, 0, 400, 0], "4_3": [0, 50, 0, 50], "4_10": [0, 5, 0, 5], "4_13": [0, 5, 0, 5], "4_16": [0, 5, 0, 5], "4_19": [0, 5, 0, 5], "4_22": [0, 5, 0, 5], "4_25": [0, 5, 0, 5], "4_28": [0, 5, 0, 5], "4_38": [6, 0, 6, 0], "4_39": [10, 0, 10, 0], "4_40": [16, 0, 16, 0], "4_41": [27, 0, 27, 0], "4_42": [45, 0, 45, 0], "4_43": [72, 0, 72, 0], "4_44": [170, 0, 170, 0], "4_45": [0, 5, 0, 5], "4_46": [0, 15, 0, 15], "4_62": [0, 20, 0, 20], "4_63": [0, 1, 0, 1], "4_64": [0, 1, 0, 1], "4_108": [0, 1, 0, 1], "4_109": [0, 1, 0, 1], "4_116": [0, 1, 0, 1], "4_119": [0, 1, 0, 1], "4_127": [0, 1, 0, 1], "4_128": [0, 1, 0, 1], "4_129": [0, 1, 0, 1], "4_130": [0, 1, 0, 1], "4_132": [0, 15, 0, 15], "4_133": [0, 15, 0, 15], "4_134": [0, 15, 0, 15], "4_135": [0, 15, 0, 15], "4_136": [0, 15, 0, 15], "4_137": [0, 15, 0, 15], "4_138": [0, 15, 0, 15], "4_139": [0, 3, 0, 3], "4_141": [0, 1, 0, 1], "4_144": [0, 5, 0, 5], "4_147": [0, 1, 0, 1], "4_148": [0, 90, 0, 72], "4_149": [0, 90, 0, 72], "4_152": [0, 5, 0, 5], "4_153": [0, 90, 0, 72], "4_154": [0, 90, 0, 72], "4_156": [0, 90, 0, 72], "4_157": [0, 1, 0, 1], "4_177": [0, 40, 0, 40], "4_178": [0, 90, 0, 72], "4_179": [0, 200, 0, 160], "4_180": [0, 100, 0, 80], "4_181": [0, 100, 0, 80], "4_182": [0, 90, 0, 72], "4_183": [0, 90, 0, 72], "4_193": [0, 1, 0, 1], "4_199": [0, 180, 0, 90], "4_200": [0, 180, 0, 90], "4_205": [0, 1, 0, 1], "4_206": [0, 1, 0, 1], "4_207": [0, 1, 0, 1], "4_208": [0, 50, 0, 50], "4_209": [0, 3, 0, 3], "4_210": [0, 2, 0, 2], "4_211": [0, 4, 0, 4], "4_212": [0, 1, 0, 1], "4_220": [0, 2, 0, 2], "4_221": [100, 0, 100, 0], "4_222": [0, 1, 0, 1], "4_224": [0, 1, 0, 1], "4_230": [0, 250, 0, 125], "4_231": [0, 250, 0, 125], "4_232": [0, 250, 0, 125], "4_233": [0, 250, 0, 125], "4_237": [0, 50, 0, 50], "4_243": [0, 5, 0, 5], "4_244": [0, 5, 0, 5], "4_245": [0, 5, 0, 5], "4_246": [0, 5, 0, 5], "4_247": [0, 5, 0, 5], "4_248": [0, 10, 0, 10], "4_249": [0, 5, 0, 5], "4_250": [0, 5, 0, 5], "4_251": [0, 5, 0, 5], "4_252": [0, 5, 0, 5], "4_253": [0, 80, 0, 80], "4_254": [0, 80, 0, 80], "4_255": [0, 80, 0, 80], "4_256": [0, 80, 0, 80], "4_257": [0, 80, 0, 80], "4_258": [0, 80, 0, 80], "4_259": [0, 80, 0, 80], "4_260": [0, 5, 0, 5], "4_261": [0, 15, 0, 15], "4_262": [0, 10, 0, 10], "4_263": [0, 40, 0, 40], "4_264": [0, 7, 0, 7], "4_265": [0, 7, 0, 7], "4_266": [0, 7, 0, 7], "4_267": [0, 7, 0, 7], "4_268": [0, 7, 0, 7], "4_269": [0, 7, 0, 7], "4_270": [0, 7, 0, 7], "4_271": [60, 0, 60, 0], "4_272": [150, 0, 150, 0], "4_273": [400, 0, 400, 0], "4_274": [700, 0, 700, 0], "4_275": [0, 5, 0, 5], "4_276": [0, 20, 0, 20], "4_278": [0, 150, 0, 150], "4_280": [0, 1, 0, 1], "4_281": [0, 50, 0, 50], "4_290": [0, 10, 0, 10], "4_293": [0, 2, 0, 2], "4_299": [0, 1, 0, 1], "4_304": [0, 25, 0, 25], "4_305": [0, 1, 0, 1], "4_307": [0, 1, 0, 1], "4_309": [0, 1, 0, 1], "4_311": [0, 90, 0, 72], "4_312": [0, 90, 0, 72], "4_322": [0, 1, 0, 1], "4_323": [0, 8, 0, 8], "4_324": [100, 0, 100, 0], "4_326": [0, 1, 0, 1], "4_328": [100, 0, 100, 0], "4_329": [0, 20, 0, 20], "4_342": [0, 5, 0, 5], "4_354": [0, 1, 0, 1], "4_355": [0, 1, 0, 1], "4_356": [0, 1, 0, 1], "4_357": [0, 1, 0, 1], "4_358": [0, 1, 0, 1], "4_359": [0, 1, 0, 1], "4_361": [320, 0, 320, 0], "4_377": [0, 1, 0, 1], "4_394": [0, 1, 0, 1], "4_395": [0, 1, 0, 1], "4_396": [0, 10, 0, 10], "4_397": [0, 1, 0, 1], "4_398": [0, 2, 0, 2], "4_412": [0, 1, 0, 1], "4_414": [0, 1, 0, 1], "4_415": [0, 1, 0, 1], "4_416": [0, 1, 0, 1], "4_417": [0, 1, 0, 1], "4_419": [0, 1, 0, 1], "4_420": [0, 1, 0, 1], "4_426": [0, 1, 0, 1], "4_427": [0, 1, 0, 1], "4_431": [0, 1, 0, 1], "4_433": [0, 10, 0, 10], "4_438": [0, 3, 0, 3], "4_440": [0, 1, 0, 1], "4_441": [0, 1, 0, 1], "4_442": [0, 1, 0, 1], "4_443": [0, 10, 0, 10], "4_446": [0, 1, 0, 1], "4_448": [0, 35, 0, 35], "4_450": [0, 35, 0, 35], "4_455": [0, 10, 0, 10], "4_460": [0, 5, 0, 5], "4_461": [0, 5, 0, 5], "4_462": [0, 5, 0, 5], "4_463": [0, 5, 0, 5], "4_464": [0, 1, 0, 1], "4_467": [0, 1, 0, 1], "4_471": [0, 1, 0, 1], "4_480": [0, 15, 0, 15], "4_481": [0, 15, 0, 15], "4_482": [0, 15, 0, 15], "4_483": [0, 15, 0, 15], "4_484": [0, 15, 0, 15], "4_485": [0, 15, 0, 15], "4_486": [0, 15, 0, 15], "4_487": [0, 15, 0, 15], "4_488": [0, 15, 0, 15], "4_489": [0, 1, 0, 1], "4_493": [0, 3, 0, 3], "4_494": [0, 1, 0, 1], "4_498": [0, 1, 0, 1], "4_499": [0, 1, 0, 1], "4_500": [0, 2, 0, 2], "4_501": [0, 6, 0, 6], "4_502": [0, 4, 0, 4], "4_510": [0, 24, 0, 199], "4_511": [0, 50, 0, 50], "4_512": [0, 35, 0, 35], "4_513": [0, 8, 0, 8], "4_517": [0, 15, 0, 15], "4_518": [0, 15, 0, 15], "4_519": [0, 15, 0, 15], "4_520": [0, 1, 0, 1], "4_521": [0, 1, 0, 1], "4_522": [0, 1, 0, 1], "4_532": [0, 1, 0, 1], "4_535": [0, 1, 0, 1], "4_536": [0, 1, 0, 1], "4_537": [0, 1, 0, 1], "4_538": [0, 1, 0, 1], "4_539": [0, 1, 0, 1], "4_555": [0, 35, 0, 35], "4_557": [0, 2, 0, 2], "4_558": [0, 2, 0, 2], "4_559": [0, 2, 0, 2], "4_560": [0, 2, 0, 2], "4_573": [0, 1, 0, 1], "4_607": [2e3, 0, 2e3, 0], "4_608": [0, 15, 0, 15], "4_610": [0, 1, 0, 1], "4_611": [0, 2, 0, 2], "4_612": [0, 5, 0, 5], "4_613": [0, 18, 0, 18], "4_614": [0, 70, 0, 70], "4_617": [0, 1, 0, 1], "4_618": [0, 1, 0, 1], "4_636": [0, 28, 0, 28], "4_637": [0, 2, 0, 2], "4_638": [0, 1, 0, 1], "4_640": [0, 13, 0, 13], "4_641": [0, 168, 0, 168], "4_645": [0, 20, 0, 20], "4_646": [0, 20, 0, 20], "4_647": [0, 20, 0, 20], "4_648": [0, 20, 0, 20], "4_651": [0, 2, 0, 2], "4_652": [0, 2, 0, 2], "4_653": [0, 2, 0, 2], "4_654": [0, 6, 0, 6], "4_655": [0, 1, 0, 1], "4_656": [0, 1, 0, 1], "4_657": [0, 25, 0, 25], "4_658": [0, 60, 0, 60], "4_670": [0, 50, 0, 50], "4_671": [0, 1, 0, 1], "4_672": [0, 1, 0, 1], "4_673": [0, 1, 0, 1], "4_674": [0, 1, 0, 1], "4_675": [0, 1, 0, 1], "4_685": [0, 1, 0, 1], "4_686": [0, 3, 0, 3], "4_687": [0, 6, 0, 6], "4_689": [0, 1e3, 0, 1e3], "4_699": [0, 1, 0, 1], "4_700": [0, 2, 0, 2], "4_703": [0, 1, 0, 1], "4_704": [0, 1, 0, 1], "4_705": [0, 1, 0, 1], "4_706": [0, 1, 0, 1], "4_707": [0, 1, 0, 1], "4_708": [0, 1, 0, 1], "4_709": [0, 1, 0, 1], "4_715": [0, 35, 0, 35], "4_718": [0, 45, 0, 45], "4_723": [0, 15, 0, 15], "4_724": [0, 1, 0, 1], "4_725": [0, 30, 0, 30], "4_738": [0, 2, 0, 2], "4_743": [0, 2, 0, 2], "4_744": [0, 2, 0, 2], "4_745": [0, 2, 0, 2], "4_746": [0, 2, 0, 2], "4_747": [0, 2, 0, 2], "4_758": [0, 30, 0, 30], "4_778": [0, 1, 0, 1], "4_780": [0, 108, 0, 108], "4_781": [0, 88, 0, 88], "4_782": [0, 88, 0, 88], "4_789": [0, 88, 0, 88], "4_804": [0, 1, 0, 1], "4_806": [0, 30, 0, 30], "4_814": [0, 88, 0, 88], "4_818": [0, 1, 0, 1], "4_882": [200, 0, 200, 0], "4_883": [200, 0, 200, 0], "4_884": [200, 0, 200, 0], "4_885": [200, 0, 200, 0], "4_886": [250, 0, 250, 0], "4_887": [250, 0, 250, 0], "4_888": [250, 0, 250, 0], "4_889": [250, 0, 250, 0], "4_890": [300, 0, 300, 0], "4_891": [300, 0, 300, 0], "4_892": [300, 0, 300, 0], "4_893": [300, 0, 300, 0], "4_901": [0, 88, 0, 88], "4_957": [200, 0, 200, 0], "4_958": [250, 0, 250, 0], "4_959": [0, 2, 0, 2], "4_960": [300, 0, 300, 0], "4_961": [350, 0, 350, 0], "4_962": [350, 0, 350, 0], "4_963": [350, 0, 350, 0], "4_964": [350, 0, 350, 0], "4_973": [0, 2, 0, 2], "4_977": [0, 30, 0, 30], "4_1000": [400, 0, 400, 0], "4_1001": [400, 0, 400, 0], "4_1002": [400, 0, 400, 0], "4_1003": [400, 0, 400, 0], "4_1014": [0, 200, 0, 200], "4_1016": [0, 1, 0, 1], "4_1022": [250, 0, 250, 0], "4_1024": [0, 1, 0, 1], "4_1025": [0, 1, 0, 1], "4_1026": [0, 1, 0, 1], "4_1027": [0, 1, 0, 1], "4_1028": [0, 10, 0, 10], "4_1029": [0, 10, 0, 10], "4_1030": [0, 10, 0, 10], "4_1031": [0, 10, 0, 10], "4_1032": [0, 10, 0, 10], "4_1033": [0, 1, 0, 1], "4_1052": [0, 1, 0, 1], "4_1054": [0, 25, 0, 25], "4_1062": [0, 30, 0, 30], "4_1065": [0, 25, 0, 25], "4_1068": [0, 1, 0, 1], "4_1069": [0, 1, 0, 1], "4_1077": [100, 0, 100, 0], "4_1078": [0, 2, 0, 2], "4_1079": [0, 2, 0, 2], "4_1080": [0, 2, 0, 2], "4_1081": [0, 3, 0, 3], "4_1082": [0, 3, 0, 3], "9_54": [0, 80, 0, 64], "9_65": [0, 99, 0, 80], "9_66": [0, 88, 0, 70], "9_67": [0, 80, 0, 64], "9_68": [0, 300, 0, 180], "9_69": [0, 150, 0, 150], "9_70": [0, 150, 0, 90], "9_71": [0, 200, 0, 120], "9_74": [0, 150, 0, 75], "9_75": [0, 500, 0, 250], "9_76": [0, 220, 0, 110], "9_77": [0, 60, 0, 30], "9_78": [0, 60, 0, 30], "9_80": [0, 300, 0, 150], "9_81": [0, 300, 0, 150], "9_83": [0, 300, 0, 150], "9_84": [0, 300, 0, 150], "9_85": [0, 300, 0, 150], "9_87": [0, 80, 0, 40], "9_88": [0, 200, 0, 150], "9_90": [0, 600, 0, 600], "9_91": [0, 200, 0, 150], "9_97": [0, 200, 0, 100], "9_99": [0, 200, 0, 100], "9_103": [0, 200, 0, 150], "9_104": [0, 200, 0, 150], "9_115": [0, 500, 0, 250], "9_116": [0, 400, 0, 200], "9_118": [0, 200, 0, 150], "9_122": [0, 150, 0, 150], "9_124": [0, 180, 0, 180], "9_129": [0, 180, 0, 180], "9_132": [0, 180, 0, 180], "9_133": [0, 200, 0, 150], "9_135": [0, 180, 0, 180], "9_141": [0, 200, 0, 150], "9_148": [0, 200, 0, 150], "9_167": [0, 200, 0, 150], "9_172": [0, 400, 0, 200], "9_183": [0, 200, 0, 150], "9_196": [0, 200, 0, 150], "9_199": [0, 200, 0, 150], "9_201": [0, 400, 0, 299], "9_207": [0, 200, 0, 180], "9_214": [0, 59, 0, 59], "9_220": [0, 200, 0, 150], "9_222": [0, 59, 0, 59], "9_223": [0, 250, 0, 250], "9_225": [0, 59, 0, 59], "9_230": [0, 288, 0, 288], "9_235": [0, 200, 0, 150], "9_239": [0, 59, 0, 59], "9_240": [0, 59, 0, 59], "9_245": [0, 59, 0, 59], "9_250": [0, 200, 0, 150], "9_274": [0, 328, 0, 328], "9_276": [0, 188, 0, 188], "9_278": [0, 188, 0, 188], "9_279": [0, 188, 0, 188], "9_287": [0, 328, 0, 328], "9_288": [0, 328, 0, 328], "9_289": [0, 328, 0, 328], "9_290": [0, 328, 0, 328], "9_291": [0, 328, 0, 328], "9_292": [0, 188, 0, 188], "9_294": [0, 188, 0, 188], "9_297": [0, 328, 0, 328], "9_298": [0, 188, 0, 188], "9_299": [0, 188, 0, 188], "9_300": [0, 188, 0, 188], "9_302": [0, 328, 0, 328], "9_303": [0, 328, 0, 328], "9_310": [0, 389, 0, 389], "9_312": [0, 59, 0, 59], "9_316": [0, 328, 0, 328], "9_317": [0, 328, 0, 328], "9_318": [0, 328, 0, 328], "9_319": [0, 288, 0, 288], "9_320": [0, 288, 0, 288], "9_321": [0, 288, 0, 288], "9_322": [0, 288, 0, 288], "9_323": [0, 288, 0, 288], "9_324": [0, 288, 0, 288], "9_325": [0, 288, 0, 288], "109_1": [0, 50, 0, 45], "109_2": [0, 110, 0, 99], "109_3": [0, 20, 0, 20], "109_4": [0, 60, 0, 60], "109_5": [0, 99, 0, 99], "109_7": [0, 190, 0, 150], "109_9": [0, 110, 0, 90], "109_10": [0, 100, 0, 88], "109_11": [0, 99, 0, 99], "109_12": [0, 1500, 0, 600], "109_13": [0, 100, 0, 80], "109_14": [0, 1e3, 0, 400], "109_15": [0, 95, 0, 75], "109_16": [0, 150, 0, 120], "109_17": [0, 25, 0, 25], "109_18": [0, 50, 0, 50], "109_19": [0, 99, 0, 99], "109_20": [0, 99, 0, 99], "109_21": [0, 45, 0, 45], "109_22": [0, 99, 0, 99], "109_23": [0, 147, 0, 105], "109_24": [0, 100, 0, 75], "109_25": [0, 115, 0, 80], "109_26": [0, 138, 0, 99], "109_27": [0, 200, 0, 160], "109_28": [0, 99, 0, 99], "109_29": [0, 99, 0, 99], "109_30": [0, 49, 0, 49], "109_31": [0, 180, 0, 119], "109_32": [0, 95, 0, 75], "109_33": [0, 80, 0, 56], "109_34": [0, 252, 0, 165], "109_35": [0, 252, 0, 165], "109_36": [0, 127, 0, 99], "109_37": [0, 200, 0, 129], "109_38": [0, 284, 0, 150], "109_39": [0, 284, 0, 150], "109_40": [0, 1e3, 0, 550], "109_41": [0, 243, 0, 189], "109_42": [14e3, 0, 11e3, 0], "109_43": [0, 90, 0, 75], "109_44": [0, 25, 0, 25], "109_45": [0, 15, 0, 15], "109_46": [0, 15, 0, 15], "109_47": [0, 25, 0, 25], "109_48": [0, 23, 0, 23], "109_49": [0, 28, 0, 28], "109_50": [0, 38, 0, 38], "109_51": [0, 15, 0, 15], "109_52": [0, 15, 0, 15], "109_53": [0, 13, 0, 13], "109_54": [0, 25, 0, 25], "109_55": [0, 25, 0, 25], "109_56": [0, 13, 0, 13], "109_57": [0, 15, 0, 15], "109_59": [0, 160, 0, 119], "109_60": [0, 3, 0, 3], "109_61": [0, 10, 0, 10], "109_62": [0, 75, 0, 65], "109_63": [0, 80, 0, 72], "109_64": [0, 63, 0, 49], "109_66": [0, 10, 0, 10], "109_68": [0, 180, 0, 119], "109_69": [0, 180, 0, 80], "109_71": [0, 125, 0, 100], "109_72": [0, 120, 0, 99], "109_73": [0, 66, 0, 49], "109_74": [0, 130, 0, 99], "109_75": [0, 210, 0, 149], "109_76": [0, 180, 0, 80], "109_78": [0, 95, 0, 75], "109_79": [0, 140, 0, 99], "109_80": [0, 260, 0, 199], "109_81": [0, 180, 0, 80], "109_82": [0, 299, 0, 199], "109_83": [0, 130, 0, 99], "109_84": [0, 299, 0, 199], "109_85": [0, 130, 0, 99], "109_86": [0, 299, 0, 199], "109_87": [0, 130, 0, 99], "109_88": [0, 299, 0, 199], "109_89": [0, 130, 0, 99], "109_90": [0, 120, 0, 99], "109_91": [0, 270, 0, 199], "109_92": [0, 210, 0, 149], "109_93": [0, 140, 0, 99], "109_94": [0, 120, 0, 99], "109_95": [0, 400, 0, 299], "109_96": [0, 210, 0, 149], "109_97": [0, 140, 0, 99], "109_98": [0, 260, 0, 199], "109_99": [0, 210, 0, 149], "109_100": [0, 140, 0, 99], "109_101": [0, 70, 0, 49], "109_103": [0, 140, 0, 99], "109_104": [0, 150, 0, 88], "109_105": [0, 100, 0, 68], "109_106": [0, 260, 0, 199], "109_107": [0, 210, 0, 149], "109_108": [0, 140, 0, 99], "109_116": [0, 10, 0, 10], "109_117": [0, 19, 0, 19], "109_118": [0, 10, 0, 10], "109_119": [0, 49, 0, 49], "109_120": [0, 15, 0, 15], "109_121": [0, 260, 0, 199], "109_122": [0, 260, 0, 199], "109_123": [0, 260, 0, 199], "109_124": [0, 260, 0, 199], "109_125": [0, 260, 0, 199], "109_126": [0, 260, 0, 199], "109_127": [0, 120, 0, 80], "109_128": [0, 139, 0, 139], "109_129": [0, 139, 0, 139], "109_130": [0, 139, 0, 139], "109_145": [0, 260, 0, 199], "109_146": [0, 120, 0, 80], "109_147": [0, 150, 0, 99], "109_149": [0, 260, 0, 199], "109_150": [0, 120, 0, 80], "109_151": [0, 260, 0, 199], "109_152": [0, 210, 0, 149], "109_153": [0, 210, 0, 149], "109_154": [0, 140, 0, 99], "109_159": [0, 119, 0, 119], "109_160": [0, 119, 0, 119], "109_161": [0, 199, 0, 199], "109_162": [0, 199, 0, 199], "109_163": [0, 199, 0, 199], "109_164": [0, 199, 0, 199], "109_165": [0, 119, 0, 119], "109_166": [0, 119, 0, 119], "109_167": [0, 119, 0, 119], "109_168": [0, 119, 0, 119], "109_169": [0, 119, 0, 119], "109_179": [0, 49, 0, 49], "109_180": [0, 69, 0, 69], "109_181": [0, 99, 0, 99], "109_182": [0, 149, 0, 149], "109_183": [0, 199, 0, 199], "109_184": [0, 199, 0, 199], "109_185": [0, 119, 0, 119], "109_194": [0, 1, 0, 1], "109_195": [0, 260, 0, 199], "109_196": [0, 210, 0, 149], "109_197": [0, 140, 0, 99], "109_198": [0, 150, 0, 88], "109_214": [0, 60, 0, 60], "109_215": [0, 30, 0, 30], "109_216": [0, 30, 0, 30], "109_217": [0, 380, 0, 266], "109_218": [0, 200, 0, 149], "109_219": [0, 130, 0, 99], "109_220": [0, 60, 0, 49], "109_221": [0, 150, 0, 99], "109_222": [0, 100, 0, 49], "109_223": [0, 220, 0, 149], "109_224": [0, 150, 0, 88], "109_225": [0, 320, 0, 199], "109_226": [0, 175, 0, 119], "109_227": [0, 119, 0, 119], "109_228": [0, 119, 0, 119], "109_229": [0, 119, 0, 119], "109_230": [0, 119, 0, 119], "109_231": [0, 119, 0, 119], "109_232": [0, 119, 0, 119], "109_233": [0, 119, 0, 119], "109_234": [0, 119, 0, 119], "109_235": [0, 119, 0, 119], "109_236": [0, 119, 0, 119], "109_237": [0, 119, 0, 119], "109_238": [0, 119, 0, 119], "109_239": [0, 119, 0, 119], "109_240": [0, 119, 0, 119], "109_252": [0, 120, 0, 120], "109_253": [0, 120, 0, 120], "109_254": [0, 90, 0, 90], "109_255": [0, 90, 0, 90], "109_256": [0, 90, 0, 90], "109_257": [0, 90, 0, 90], "109_258": [0, 90, 0, 90], "109_259": [0, 90, 0, 90], "109_260": [0, 90, 0, 90], "109_261": [0, 90, 0, 90], "109_262": [0, 90, 0, 90], "109_263": [0, 90, 0, 90], "109_264": [0, 90, 0, 90], "109_265": [0, 90, 0, 90], "109_271": [0, 188, 0, 88], "109_272": [0, 48, 0, 48], "109_273": [0, 48, 0, 48], "109_274": [0, 148, 0, 148], "109_280": [0, 210, 0, 148], "109_281": [0, 150, 0, 88], "109_282": [0, 296, 0, 198], "109_283": [0, 176, 0, 118], "109_284": [0, 139, 0, 99], "109_285": [0, 10, 0, 10], "109_286": [0, 10, 0, 10], "109_287": [0, 10, 0, 10], "109_288": [0, 59, 0, 59], "109_297": [0, 160, 0, 88], "109_298": [0, 210, 0, 149], "109_299": [0, 310, 0, 199], "109_300": [0, 156, 0, 118], "109_308": [0, 688, 0, 688], "109_311": [0, 688, 0, 688], "109_312": [0, 688, 0, 688], "109_315": [0, 128, 0, 128], "109_316": [0, 128, 0, 128], "109_324": [0, 148, 0, 148], "109_325": [0, 148, 0, 148], "109_326": [0, 148, 0, 148], "109_327": [0, 148, 0, 148], "109_328": [0, 148, 0, 148], "109_336": [0, 108, 0, 108], "109_345": [0, 89, 0, 89], "109_346": [0, 160, 0, 88], "109_347": [0, 298, 0, 198], "109_348": [0, 168, 0, 118], "109_349": [0, 188, 0, 148], "109_366": [0, 288, 0, 288], "109_367": [0, 188, 0, 188], "109_368": [0, 188, 0, 188], "109_374": [0, 128, 0, 128], "109_375": [0, 188, 0, 188], "109_376": [0, 88, 0, 88], "109_377": [0, 160, 0, 88], "109_378": [0, 173, 0, 128], "109_379": [0, 188, 0, 148], "109_380": [0, 266, 0, 198], "109_382": [0, 10, 0, 10], "109_383": [0, 188, 0, 188], "109_384": [0, 288, 0, 288], "109_396": [0, 174, 0, 128], "109_397": [0, 150, 0, 88], "109_398": [0, 270, 0, 198], "109_401": [0, 188, 0, 188], "109_402": [0, 48, 0, 48], "109_403": [0, 288, 0, 288], "109_404": [0, 10, 0, 10], "109_405": [0, 6, 0, 6], "109_406": [0, 10, 0, 10], "109_407": [0, 10, 0, 10], "109_412": [0, 88, 0, 88], "109_413": [0, 188, 0, 188], "109_426": [0, 198, 0, 198], "109_427": [0, 70, 0, 50], "109_428": [0, 140, 0, 78], "109_429": [0, 280, 0, 138], "109_430": [0, 50, 0, 45], "109_431": [0, 188, 0, 188], "109_432": [0, 88, 0, 88], "109_433": [0, 188, 0, 188], "109_434": [0, 188, 0, 188], "109_435": [0, 50, 0, 50], "109_436": [0, 50, 0, 50], "109_437": [0, 50, 0, 50], "109_438": [0, 50, 0, 50], "109_439": [0, 50, 0, 50], "109_440": [0, 50, 0, 50], "109_442": [0, 66, 0, 66], "109_443": [0, 120, 0, 120], "109_447": [0, 88, 0, 88] }, packs: { "1": "4:45:6#4:61:2#4:7:20", "2": "4:45:6#4:46:2#4:61:5#4:8:10#4:9:10", "3": "11:3:6", "4": "11:4:6", "5": "4:45:3#4:46:3#4:61:4#4:159:5", "7": "2:33:1#2:36:2#2:37:1#2:38:3#2:39:1#2:41:1", "9": "1:240:1#1:241:1#1:242:1#1:243:1", "10": "8:1:10000#4:62:2", "11": "4:177:2#4:7:60#4:6:100#4:9:10", "12": "9:80:1#9:81:1#9:83:1#9:84:1#9:85:1", "13": "2:53:1#2:54:1#2:55:1#2:56:1", "14": "4:230:1#4:231:1#4:232:1#4:233:1#9:87:4", "15": "4:3:1#4:139:15", "16": "2:61:1#2:62:2#2:63:1#2:64:1#2:65:1#2:66:1#2:67:1#2:68:1#2:69:1#2:70:1", "17": "8:1:5000", "18": "8:1:10000", "19": "8:1:11000#4:62:2", "20": "4:177:2#4:7:60#4:6:100#4:9:20", "21": "4:45:7#4:61:2#4:7:20", "22": "4:45:6#4:46:2#4:61:6#4:8:10#4:9:10", "23": "4:10:5#4:13:5#4:16:5#4:19:5#4:22:5#4:25:5", "24": "4:227:100#4:237:1", "25": "4:3:2#4:7:10#8:1:2000", "26": "4:280:88#4:281:1", "27": "4:177:5#4:7:50#4:223:3", "28": "11:5:8#11:8:8", "29": "11:6:8#11:8:8", "30": "11:3:5#11:4:8#11:2:10", "31": "4:177:3#4:7:40#4:6:100#4:9:12", "32": "4:139:30#4:6:10", "33": "4:177:1#4:6:20#4:7:48#4:8:1", "34": "4:10:10#4:16:10#4:22:16", "35": "4:13:10#4:19:10#4:25:10#4:28:6", "36": "4:3:2#4:2:10#4:6:10", "37": "8:1:25000", "38": "9:88:1#4:16:5#4:22:5#4:7:16", "39": "9:104:1#4:10:5#4:22:5#4:7:16", "40": "9:106:1#9:107:1#9:108:1#9:109:1#9:110:1", "41": "2:71:1#2:72:1#2:73:2#2:74:1#2:75:1#2:76:1#2:77:1#2:78:1#2:79:2#2:80:1#2:81:1#2:82:2#2:83:1", "42": "2:84:1#2:85:1#2:86:2#2:87:1#2:88:1#2:89:2#2:90:1#2:91:1#2:92:1", "43": "4:46:2#4:61:2#4:62:1#4:7:10", "44": "1:150:1", "45": "1:145:1", "46": "1:149:1", "47": "1:146:1", "48": "1:172:1", "49": "1:176:1", "50": "1:173:1", "51": "1:178:1", "52": "1:224:1", "53": "1:179:1", "54": "1:225:1", "55": "1:218:1", "56": "1:222:1", "57": "1:220:1", "59": "8:1:20000", "60": "113:42:1", "61": "4:177:1#4:7:20", "62": "4:61:3#4:45:6#4:46:1#4:8:10", "63": "4:323:10", "64": "4:10:2#4:16:2#4:13:2#4:19:2#4:28:1", "66": "4:177:1#4:6:20#8:1:5000", "68": "4:329:1#4:7:30", "69": "4:329:1#8:1:2000#4:6:20", "71": "2:95:1#2:96:1#2:97:2#2:98:1#2:99:1#2:100:1", "72": "4:323:10#4:139:10#4:6:10", "73": "4:61:3#4:45:2#4:46:2", "74": "4:7:40#4:6:50#4:46:2#4:61:2#4:8:10", "75": "4:177:2#4:7:60#4:6:70#4:9:15", "76": "4:329:1#8:1:2000#4:6:20", "78": "4:139:30#4:6:10", "79": "4:13:3#4:19:3#4:25:3#4:28:3#4:10:2#4:16:2#4:22:2", "80": "4:177:4#4:7:60#4:378:40#4:9:10#4:223:3", "81": "8:1:25000#4:7:20", "82": "9:151:1#4:10:3#4:7:10", "83": "4:7:50#4:5:50#4:10:10#4:22:3", "84": "9:155:1#4:16:3#4:7:10", "85": "4:7:50#4:5:50#4:16:10#4:22:3", "86": "9:160:1#4:10:3#4:7:10", "87": "4:7:50#4:5:50#4:10:10#4:22:3", "88": "9:163:1#4:28:3#4:7:10", "89": "4:7:50#4:5:50#4:13:5#4:19:5#4:28:3", "90": "4:3:2#4:7:30", "91": "4:177:5#4:7:62#4:403:30#4:9:5#4:223:3", "92": "8:1:35000", "93": "113:43:1#113:43:1#113:43:1#113:43:1#113:43:1#113:43:1#8:1:4000#4:6:20", "94": "4:323:10#4:139:12#4:5:50", "95": "4:177:3#4:7:50#4:6:50#8:1:20000#4:28:10#4:10:5#4:22:5", "96": "4:5:100#4:6:50#4:7:10#4:16:5#4:22:5#4:329:1", "97": "4:28:6#4:13:2#4:19:2#4:25:2#4:10:2#4:16:2#4:22:2", "98": "4:177:4#4:7:80#4:6:100#4:9:10#4:223:3", "99": "8:1:30000#4:7:30", "100": "113:43:1#113:43:1#113:43:1#113:43:1#113:43:1#113:43:1#8:1:5000#4:5:20", "101": "4:2:10#4:1:30#4:5:40", "103": "4:7:50#4:5:100#4:28:8#4:13:3#4:19:3", "104": "8:1:10000#4:7:30#4:6:50#4:61:2#4:46:2", "106": "4:177:2#4:452:40#4:453:1#4:61:4#4:46:4", "107": "8:1:30000#4:62:2", "108": "113:44:1#113:43:1#113:43:1#113:43:1", "116": "10:42:3#10:43:1#10:47:3#10:55:3", "117": "11:8:2#11:2:3", "118": "13:1:4#13:2:3#13:3:3", "119": "13:58:2#13:57:2#13:23:2#13:22:2", "120": "16:1:3#16:2:2#16:3:1", "121": "113:21:1#113:40:1#4:329:1#4:6:30#4:28:3#4:25:3", "122": "113:22:1#113:23:1#4:329:1#4:6:30#4:10:3#4:22:3", "123": "113:25:1#113:24:1#4:329:1#4:6:30#4:16:3#4:22:3", "124": "113:25:1#113:23:1#4:329:1#4:6:30#4:10:3#4:22:3", "125": "113:37:1#113:39:1#4:329:1#4:6:30#4:13:3#4:19:3", "126": "113:23:1#113:21:1#113:44:1#4:13:4#4:19:4", "127": "4:478:300#4:479:60", "128": "4:177:3#4:7:50#4:6:50#4:139:3#4:61:1", "129": "4:29:2#4:17:2#4:11:1#4:451:1#4:137:1#4:136:1", "130": "113:44:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1#113:42:1#113:42:1#8:1:2000", "145": "113:23:1#113:22:1#113:44:1#4:10:4#4:22:4", "146": "4:491:300#4:492:60", "147": "4:323:15#4:139:15#4:5:30", "149": "113:23:1#113:20:1#113:44:1#4:10:4#4:22:4", "150": "4:505:300#4:506:60", "151": "4:177:4#4:7:80#4:9:50#4:61:2#4:46:2", "152": "8:1:25000#4:62:3", "153": "4:28:10#4:10:4#4:16:4#4:22:4#4:13:3#4:19:3#4:25:3", "154": "113:44:1#113:43:1#113:43:1#4:6:10", "159": "4:7:160#4:223:1", "160": "4:329:1#4:7:20", "161": "113:23:1#113:44:1#113:43:1#113:43:1", "162": "113:18:1#113:44:1#113:43:1#113:43:1", "163": "113:24:1#113:44:1#113:43:1#113:43:1", "164": "113:26:1#113:44:1#113:43:1#113:43:1", "165": "4:11:3#4:23:3#4:10:2#4:22:2", "166": "4:29:3#4:26:3#4:28:2#4:25:2", "167": "4:11:3#4:23:3#4:10:2#4:22:2", "168": "4:17:3#4:23:3#4:16:2#4:22:2", "169": "8:1:20000#4:62:1", "179": "4:7:40#4:6:50#4:5:50", "180": "4:7:50#4:6:80#4:5:120#4:46:2#4:61:1", "181": "4:7:100#4:6:100#4:5:150#4:46:2#4:61:2", "182": "4:7:120#4:6:180#4:5:200#4:46:2#4:61:3#4:8:20#4:9:10", "183": "4:177:5#4:223:20", "184": "113:25:1#113:44:1#113:43:1#113:43:1", "185": "4:11:3#4:23:3#4:10:2#4:22:2", "194": "4:561:3", "195": "4:177:5#4:7:80#4:6:50#4:5:50#4:556:3", "196": "8:1:28000#4:62:2", "197": "113:44:1#113:43:1#113:43:1#4:6:10", "198": "8:1:10000#4:6:50#4:5:50#4:61:2#4:46:1", "214": "8:1:10000", "215": "4:6:50", "216": "113:43:1#113:43:1", "217": "4:177:6#4:7:82#4:6:90#4:223:2", "218": "4:177:2#4:7:60#4:6:100#4:223:1", "219": "4:177:2#4:6:60#4:5:70", "220": "4:6:80#4:5:60", "221": "4:139:18#4:323:12", "222": "4:10:4#4:16:4#4:22:8#4:28:4", "223": "8:1:28000#4:62:2#4:61:1", "224": "8:1:12000#4:6:60#4:5:70#4:61:1#4:46:1", "225": "4:177:5#4:7:60#4:6:60#4:223:2", "226": "113:44:1#113:43:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1#113:42:1", "227": "113:26:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "228": "113:18:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "229": "113:24:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "230": "113:23:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "231": "113:25:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "232": "113:22:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "233": "113:37:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "234": "113:19:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "235": "113:20:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "236": "113:21:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "237": "113:38:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "238": "113:39:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "239": "113:40:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "240": "113:27:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "252": "113:26:1", "253": "113:18:1", "254": "113:24:1", "255": "113:23:1", "256": "113:25:1", "257": "113:22:1", "258": "113:37:1", "259": "113:19:1", "260": "113:20:1", "261": "113:21:1", "262": "113:38:1", "263": "113:39:1", "264": "113:40:1", "265": "113:27:1", "271": "4:7:30#4:6:50#4:61:1#4:46:1#8:1:10000", "272": "4:228:300#4:5:200#4:6:50", "273": "4:45:3#4:46:1#4:61:2#4:223:3", "274": "4:6:200#4:7:80#4:177:1", "280": "8:1:26666#4:62:2#4:61:1", "281": "8:1:10000#4:7:50#4:6:50#4:61:1", "282": "4:177:4#4:7:80#4:6:60#4:223:2", "283": "113:44:1#113:43:1#113:43:1#113:43:1#113:43:1", "284": "4:280:99#4:281:1", "285": "4:6:50#4:5:100#4:7:50", "286": "113:43:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1#113:42:1#113:42:1", "287": "8:1:5000#10:42:2#10:47:2", "288": "4:223:5#4:7:100#4:586:50#4:9:10", "297": "8:1:6800#4:7:68#4:6:68#4:61:1", "298": "8:1:30000#4:62:1#4:61:1", "299": "4:177:4#4:7:88#4:6:88#4:223:1", "300": "113:44:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1", "308": "113:30:1#113:32:1#113:34:1#21:86:1#4:608:3#19:4:1", "311": "113:30:1#113:32:1#113:46:1#21:86:1#4:608:3#19:4:1", "312": "113:31:1#113:32:1#113:47:1#21:97:1#4:608:3#19:4:1", "315": "8:1:28888", "316": "4:280:288", "324": "100:954:1#4:541:1#4:7:100", "325": "100:954:1#4:515:1#4:7:100", "326": "100:954:1#4:534:1#4:7:100", "327": "100:954:1#4:533:1#4:7:100", "328": "100:954:1#4:516:1#4:7:100", "336": "19:4:1#4:718:1#19:5:2", "345": "4:699:100", "346": "100:1220:1#4:177:1#4:7:10#4:6:30#8:1:3888", "347": "4:177:4#4:7:60#4:6:60#4:5:90#4:8:20", "348": "8:1:22888#4:62:1#4:61:1", "349": "113:44:1#113:43:1#113:43:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1#113:42:1", "366": "128:1:1", "367": "128:2:1", "368": "128:3:1", "374": "128:9:1", "375": "128:10:1", "376": "128:11:1", "377": "8:1:3888#4:177:1#4:7:10#4:6:30#100:1187:1", "378": "8:1:28888", "379": "113:44:1#113:43:1#113:43:1#113:43:1#113:43:1#113:42:1#113:42:1#113:42:1#113:42:1", "380": "4:177:3#4:7:60#4:6:60#4:9:20#4:8:10", "382": "10:78:2#10:77:2#10:82:3#10:85:2", "383": "128:13:1", "384": "128:14:1", "396": "8:1:18888#4:62:4", "398": "4:974:4#4:975:2#4:46:2#4:61:2", "401": "128:19:1", "402": "128:20:1", "403": "128:21:1", "404": "10:5:2#10:15:2#10:25:2#10:35:2", "405": "10:3:2#10:14:2#10:24:2", "406": "10:7:1#10:9:1#10:25:1#10:29:1#10:37:1", "407": "10:17:1#10:19:1#10:27:1#10:35:1#10:39:1", "412": "128:24:1", "413": "128:25:1", "426": "113:50:1", "427": "4:7:50#4:6:50#4:5:100", "428": "4:974:5#4:7:50#4:6:50#4:5:100#4:223:1", "429": "4:177:3#4:974:9#4:7:50#4:6:50#4:5:100#4:223:3", "430": "4:61:2#4:46:2", "431": "128:26:1", "432": "128:27:1", "433": "128:28:1", "434": "128:29:1", "435": "100:956:1", "436": "100:955:1", "437": "100:964:1", "438": "100:965:1", "439": "100:957:1", "440": "100:978:1", "442": "128:30:1", "443": "128:31:1", "447": "128:34:1" }, eggs: { "1": 43, "2": 49, "3": 37, "4": 34, "5": 53, "6": 56, "7": 46, "8": 31, "9": 40, "10": 59, "11": 62, "12": 65, "13": 68, "14": 164, "15": 173, "16": 71, "17": 188, "18": 237, "19": 249, "20": 261, "21": 240, "22": 252, "23": 77, "24": 104, "25": 258, "26": 267, "27": 275, "28": 273, "29": 281, "30": 301, "31": 304, "32": 290, "33": 284, "34": 287, "35": 307, "36": 310, "37": 314, "38": 326, "39": 334, "40": 343, "41": 320, "42": 202, "43": 176, "44": 216, "45": 255, "46": 243, "47": 270, "48": 146, "49": 346, "50": 348, "51": 74, "52": 356, "53": 365, "54": 340, "55": 373, "56": 375, "57": 371, "58": 377, "59": 394, "60": 388, "61": 382, "62": 402, "63": 408, "64": 417, "65": 420, "66": 421, "67": 422, "68": 429, "69": 432, "70": 435, "71": 439, "72": 199, "73": 331, "74": 446, "75": 469, "76": 448, "77": 442, "78": 444, "79": 453, "80": 481, "81": 489, "82": 264, "83": 486, "84": 472, "85": 492, "86": 195, "87": 498, "88": 495, "89": 513, "90": 549, "91": 552, "92": 80, "93": 587, "94": 590, "95": 134, "96": 593, "97": 608, "98": 612, "99": 610, "100": 604, "101": 623, "102": 360, "103": 554, "104": 511, "105": 625, "106": 600, "107": 620, "108": 597, "109": 639, "110": 617, "111": 634, "112": 646, "113": 648, "114": 651, "115": 658, "116": 661, "117": 656, "118": 556, "119": 400, "120": 673, "121": 669, "122": 666, "123": 676, "124": 671, "125": 678, "126": 683, "127": 700, "128": 692, "129": 690, "130": 698, "131": 696, "132": 702, "133": 558, "134": 705, "135": 703, "136": 708, "137": 721, "138": 723, "139": 715, "140": 717, "141": 713, "142": 734, "143": 426, "144": 751, "145": 746, "146": 742, "147": 740, "148": 560, "149": 606, "150": 313, "151": 762, "152": 768, "153": 764, "154": 779, "155": 770, "156": 772, "157": 777, "158": 750, "159": 783, "160": 781, "161": 785, "162": 796, "163": 793, "164": 798, "165": 800, "166": 478, "167": 802, "168": 810, "169": 170, "170": 578, "171": 653, "172": 813, "173": 815, "174": 821, "175": 817, "176": 642, "177": 508, "178": 826, "179": 830, "180": 828, "181": 837, "182": 167, "183": 562, "184": 845, "185": 852, "186": 850, "187": 861, "188": 859, "189": 873, "190": 884, "191": 882, "192": 892, "193": 890, "194": 879, "195": 888, "196": 564, "197": 385, "198": 682, "199": 856, "200": 907, "201": 903, "202": 905, "203": 901, "204": 894, "205": 923, "206": 4, "207": 935, "208": 917, "209": 405, "210": 707, "211": 854, "212": 437, "213": 937, "214": 1, "215": 537, "216": 644, "217": 808, "218": 944, "219": 946, "220": 566, "221": 738, "222": 954, "223": 960, "224": 958, "225": 7, "226": 962, "227": 968, "228": 966, "229": 972, "230": 921, "231": 976, "232": 974, "233": 351, "234": 978, "235": 568, "236": 982, "237": 621, "238": 529, "239": 988, "240": 1e3, "241": 993, "242": 843, "243": 995, "244": 1009, "245": 1017, "246": 1004, "247": 1020, "248": 1024, "249": 1022, "250": 570, "251": 1038, "252": 1044, "253": 1034, "254": 1054, "255": 1058, "256": 572, "257": 1060, "258": 1061, "259": 1063, "260": 1071, "261": 1073, "262": 1036, "263": 1079, "264": 1081, "265": 928, "266": 1092, "267": 675, "268": 1124, "269": 1148, "270": 875, "271": 1176, "272": 1174, "273": 1181, "274": 1149, "275": 1201, "276": 1183, "278": 1160, "279": 1159, "280": 1227, "281": 1236, "282": 1238, "283": 1248, "284": 1259, "285": 1284, "287": 867, "288": 872, "289": 898, "290": 911, "291": 920, "292": 1281, "293": 1288, "294": 1291, "295": 1297, "296": 1315, "297": 1272, "298": 1311, "299": 1321, "300": 1330, "301": 1228, "302": 1313, "303": 1203, "304": 964, "305": 965, "306": 957, "307": 956, "308": 955, "309": 119, "310": 1019, "311": 1367, "312": 1379, "313": 1184, "314": 1436, "315": 131, "316": 1350, "317": 1389, "318": 1444, "319": 1207, "320": 1352, "321": 1240, "322": 1396, "323": 1398, "324": 1421, "325": 1457, "326": 391, "327": 379, "328": 545, "329": 450, "330": 710, "331": 627, "332": 942, "333": 1044, "334": 1356, "335": 1406, "336": 1442, "337": 1424, "338": 1102, "339": 1180, "340": 1340, "341": 1372, "342": 1433, "343": 939 } };

  // server/src/game/sfs2014/mall.ts
  var DIAMOND2 = 2;
  var JIN_BI2 = 1;
  var PACK = 109;
  var EGG = 9;
  var GOODS = mall2014_default.goods;
  var PACKS = mall2014_default.packs;
  var EGGS = mall2014_default.eggs;
  function parse(s) {
    return String(s ?? "").split("#").map((x) => x.split(":").map(Number)).filter((x) => x.length >= 3 && x.every((n) => Number.isFinite(n)) && x[2] > 0).map((x) => [x[0], x[1], x[2]]);
  }
  function priceOf(type, id, n, vip = false) {
    const g = GOODS[`${type}_${id}`];
    if (!g) return void 0;
    const gold = vip && g[2] ? g[2] : g[0];
    const rmb = vip && g[3] ? g[3] : g[1];
    return g[1] > 0 ? [0, rmb * n] : [gold * n, 0];
  }
  function installMall(w) {
    w.on("MaterialExtension.3_3_1", (s, p, params) => buy(w, s, p, params));
  }
  async function buy(w, s, p, params) {
    const q = params ?? {};
    const lines = parse(String(q.bg ?? ""));
    const ci = Number(q.ci) || 0;
    const reply = (r, res = "") => s.sendBytes(S.ext({ _cmd: "3_3_1", r, res }), `3_3_1 r=${r}`);
    let gold = 0;
    let diamonds = 0;
    const vip = !!vipOf(p, w.now().getTime());
    for (const [t, i, n] of lines) {
      const pr = priceOf(t, i, n, vip);
      if (!pr) return reply(31);
      gold += pr[0];
      diamonds += pr[1];
    }
    if (!lines.length) return reply(31);
    if (amountOf(p, MONEY, DIAMOND2) < diamonds) return reply(32);
    if (amountOf(p, MONEY, JIN_BI2) < gold) return reply(33);
    const gets = [];
    const pets = [];
    for (const [t, i, n] of lines) {
      if (t === PACK) {
        for (const [ct, cid, cn] of parse(PACKS[String(i)] ?? "")) {
          if (ct === TYPE_PET) pets.push([cid, cn]);
          else if (ct === EGG && EGGS[String(cid)]) for (let k = 0; k < cn * n; k++) pets.push([EGGS[String(cid)], 1]);
          else gets.push([ct, cid, cn * n]);
        }
      } else if (t === EGG && EGGS[String(i)]) {
        for (let k = 0; k < n; k++) pets.push([EGGS[String(i)], 1]);
      } else gets.push([t, i, n]);
    }
    const pay2 = [];
    if (gold) pay2.push([MONEY, JIN_BI2, -gold]);
    if (diamonds) pay2.push([MONEY, DIAMOND2, -diamonds]);
    change(s, p, [...pay2, ...gets], ci);
    for (const [race, lvl] of pets) {
      if (givePet(s, p, race, lvl)) announce(s, [[TYPE_PET, race, 1]], ci);
    }
    s.note(`buy: ${p.name} bought ${lines.map((l) => l.join(":")).join("#")} for ${gold} \u91D1\u5E01 ${diamonds} \u94BB\u77F3`);
    reply(1, lines.map((l) => l.join(":")).join("#"));
    await w.save(p);
  }
  function eggPet(egg) {
    return EGGS[String(egg)];
  }

  // server/src/game/sfs2014/games.ts
  var JIN_BI3 = 1;
  function gamesOf(p) {
    return p.record.games ??= {};
  }
  var OWN_RULE = { "1": (score) => Math.floor(score / 9) };
  function coinsFor(score, gid = "") {
    if (OWN_RULE[gid]) return OWN_RULE[gid](Math.max(0, score));
    if (score <= 0) return 0;
    let k = Math.floor(score / 1e3);
    if (k <= 100) k *= 3;
    else if (k <= 500) k = 300 + (k - 100);
    else k = 700 + Math.floor((k - 500) / 8);
    return Math.max(10, k * 2);
  }
  function installGames(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
    w.on("SmallGameExtension.18_0", (s, p, params) => {
      const gid = String(params.gid ?? "0");
      p.record.playingGame = gid;
      send(s, "18_0", { r: 1, gid: Number(gid) });
    });
    w.on("SmallGameExtension.18_1", (s) => send(s, "18_1", { r: 1 }));
    w.on("SmallGameExtension.18_2", (s) => send(s, "18_2", { r: 1 }));
    w.on("SmallGameExtension.18_3", async (s, p, params) => {
      const q = params ?? {};
      const score = Math.max(0, Math.floor(Number(q.s) || 0));
      const level = Math.max(0, Math.floor(Number(q.g) || 0));
      const gid = String(p.record.playingGame ?? "0");
      const rec = gamesOf(p)[gid] ??= { best: 0, level: 0, plays: 0 };
      rec.best = Math.max(rec.best, score);
      rec.level = Math.max(rec.level, level);
      rec.plays += 1;
      const gold = coinsFor(score, gid);
      if (gold) change(s, p, [[MONEY, JIN_BI3, gold]], Number(q.c) || 0);
      s.note(`game ${gid}: ${p.name} scored ${score} (level ${level}), ${gold} \u91D1\u5E01`);
      send(s, "18_3", { r: 1, g: gold, pc: -1, s: score });
      await w.save(p);
    });
    w.on("SmallGameExtension.18_4", (s, p, params) => {
      const gid = String(params.gi ?? "0");
      send(s, "18_4", { r: 1, gi: Number(gid), g: gamesOf(p)[gid]?.level ?? 0 });
    });
    w.on("SmallGameExtension.18_5", (s, p) => {
      const gl = Object.entries(gamesOf(p)).map(([id, r]) => ({ gi: Number(id), s: r.best, g: r.level, c: r.plays }));
      send(s, "18_5", { r: 1, gl });
    });
    w.on("SmallGameExtension.18_10", (s, p, params) => {
      const gid = String(params.gi ?? "0");
      const r = gamesOf(p)[gid];
      send(s, "18_10", { r: 1, gi: Number(gid), rl: r ? [{ n: p.name, s: r.best, rk: 1 }] : [], mr: r ? 1 : 0 });
    });
  }

  // server/src/game/sfs2014/kingroad.ts
  var GUARDS = [
    [1, 1, "forest", 61, "\u6492\u53E4\u7279", 2500, 6e3, "\u4E54\u4E54\u68EE\u6797"],
    [1, 2, "doomsdaymountain", 64, "\u7206\u7532\u5409\u65AF", 3e3, 8e3, "\u672B\u65E5\u5C71"],
    [1, 3, "bluedragonbay", 67, "\u84DD\u6CE2\u8482", 3500, 1e4, "\u84DD\u9F99\u6E7E"],
    [1, 4, "sandcity", 70, "\u6028\u6BD2\u7075\u5B9D", 4e3, 12e3, "\u6C99\u4E4B\u8FF7\u57CE"],
    [1, 5, "kaya", 73, "\u5361\u96C5\u516C\u4E3B", 4500, 14e3, "\u5361\u96C5\u5C0F\u7B51"],
    [1, 6, "iceark", 106, "\u5BD2\u51B0\u9A91\u58EB", 5e3, 16e3, "\u51B0\u96EA\u65B9\u821F"],
    [1, 7, "fallingstargrass", 322, "\u6697\u5F71\u6240\u7F57", 5500, 18e3, "\u6D41\u661F\u8349\u539F"],
    [2, 8, "seventemple", 381, "\u5343\u9E1F\u4E38", 11e3, 16e3, "\u5FCD\u8005\u9053"],
    [2, 9, "seventemple", 393, "\u529F\u592B\u718A\u732B", 11e3, 18e3, "\u529F\u592B\u9053"],
    [2, 10, "seventemple", 452, "\u8299\u62C9\u6D1B", 12e3, 2e4, "\u7CBE\u7075\u9053"],
    [2, 11, "seventemple", 547, "\u96F7\u514B\u8428", 12e3, 22e3, "\u8D85\u7EA7\u9053"],
    [2, 12, "seventemple", 629, "\u5149\u660E\u72EE\u738B", 12e3, 24e3, "\u5929\u7A7A\u9053"],
    [2, 13, "seventemple", 712, "\u5E7D\u51A5\u7075\u4E3B", 12e3, 26e3, "\u5E7D\u51A5\u9053"],
    [3, 14, "dragonsquare", 943, "\u5DF4\u6C99\u514B", 12e3, 56e3, "\u67A2\u4E4B\u7075"],
    [3, 15, "dragonsquare", 1045, "\u7FBD\u683C\u65AF\u7279", 12e3, 58e3, "\u6167\u4E4B\u5370"],
    [3, 16, "dragonsquare", 1356, "\u6D77\u8D5B\u65AF", 12e3, 58e3, "\u7CBE\u4E4B\u5370"],
    [3, 17, "dragonsquare", 1406, "\u514B\u91CC\u65AF", 12e3, 58e3, "\u5929\u4E4B\u5370"],
    [3, 18, "dragonsquare", 1424, "\u5DF4\u7279\u96F7", 12e3, 58e3, "\u6C14\u4E4B\u5370"],
    [3, 19, "dragonsquare", 1442, "\u827E\u65AF\u514B", 12e3, 58e3, "\u529B\u4E4B\u5370"]
  ];
  var BOSS_FORMS = {
    1: [60061, 90061],
    2: [60064, 90064],
    3: [60067, 90067],
    4: [60070, 90070],
    5: [73, 90073],
    6: [60106, 90106],
    7: [60322, 90322]
  };
  var JIN_BI4 = 1;
  function recOf(p) {
    const r = p.record.kingroad ??= { n: 0, e: [], day: "" };
    r.b ??= [];
    return r;
  }
  function kingRoadStep(p) {
    return recOf(p).n;
  }
  function isGuardBeaten(p, id) {
    const r = recOf(p);
    return id <= 7 ? r.n >= id : r.b.includes(id);
  }
  function markGuardBeaten(p, id) {
    const r = recOf(p);
    if (id > 7 && !r.b.includes(id)) r.b.push(id);
  }
  function guardLevel(id, elite) {
    return Math.min(100, 20 + 4 * id + (elite ? 15 : 0));
  }
  function guardTeam(id, elite) {
    const g = GUARDS.find((x) => x[1] === id);
    const lvl = guardLevel(id, elite);
    const form = BOSS_FORMS[id]?.[elite ? 1 : 0];
    const boss = form && petDef(form) ? form : g[3];
    const helpers = wildRacesOf(g[2]).filter((r) => r !== g[3]).slice(0, 4);
    const cells = [0, 2, 6, 8];
    return [{ id: boss, lvl, cell: 4 }, ...helpers.map((r, k) => ({ id: r, lvl: Math.max(1, lvl - 6), cell: cells[k] }))];
  }
  function installKingRoad(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
    const today = () => w.now().toISOString().slice(0, 10);
    const info2 = (p) => {
      const r = recOf(p);
      return {
        r: 1,
        n: r.n,
        b: r.b,
        e: r.e,
        d: r.day === today() ? 1 : 0,
        g: GUARDS.map(([page, id, scene, race, name, pn, pe, place]) => ({ pg: page, id, sn: scene, ri: race, nm: name, pn, pe, pl: place }))
      };
    };
    w.on("PJXExtension.2_29_0", (s, p) => send(s, "2_29_0", info2(p)));
    w.on("PJXExtension.2_29_7", (s, p) => send(s, "2_29_7", info2(p)));
    const fightGuard = (s, p, gi, elite, set) => {
      const g = GUARDS.find((x) => x[1] === gi);
      const r = recOf(p);
      if (!g || g[0] !== 1) return { r: 2 };
      if (!elite && gi > r.n + 1) return { r: 3 };
      if (elite && r.n < 7) return { r: 4 };
      const me = sideOfPlayer(p);
      const foes = guardTeam(gi, elite);
      const foe = { name: (elite ? "\u7CBE\u82F1" : "") + g[4], nick: g[4], npc: true, pets: foes };
      const { br, win } = fight(me, foe, 1, g[2]);
      let first = false;
      if (win === 0) {
        const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
        br["1er"] = gainExp(p, fought, expFor(foes));
        s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
        if (!elite && gi === r.n + 1) {
          r.n = gi;
          first = true;
          change(s, p, [[MONEY, JIN_BI4, 500]], set);
          if (givePet(s, p, g[3], 1)) announce(s, [[TYPE_PET, g[3], 1]], set);
        } else if (elite && !r.e.includes(gi)) {
          r.e.push(gi);
          change(s, p, [[MONEY, JIN_BI4, 1e3]], set);
        } else change(s, p, [[MONEY, JIN_BI4, 100]], set);
      }
      s.note(`\u738B\u8005\u4E4B\u8DEF: ${p.name} against ${foe.name} (lv ${foes[0].lvl}, ${foes.length} \u7CBE\u7075): ${win === 0 ? "won" : "lost"}`);
      return { r: 1, br, win, first };
    };
    w.on("PJXExtension.2_29_1", async (s, p, params) => {
      const q = params ?? {};
      const gi = Number(q.gi) || 0;
      const elite = Number(q.ci) === 2;
      const out = fightGuard(s, p, gi, elite, Number(q.c) || 0);
      if (out.r !== 1) return send(s, "2_29_1", out);
      send(s, "2_29_1", { ...info2(p), br: out.br, win: out.win, gi, ci: elite ? 2 : 1, first: out.first });
      await w.save(p);
    });
    w.on("PJXExtension.2_29_5", async (s, p, params) => {
      const pi = Number(params.pi) || 0;
      const r = recOf(p);
      const pet = bagOf(p).find((x) => x.uid === pi);
      if (r.day === today()) return send(s, "2_29_5", { r: 5 });
      if (!r.e.length) return send(s, "2_29_5", { r: 6 });
      if (!pet) return send(s, "2_29_5", { r: 2 });
      const up = Math.min(7, r.e.length);
      pet.lvl = Math.min(100, pet.lvl + up);
      r.day = today();
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 level");
      send(s, "2_29_5", { r: 1, pi, lv: pet.lvl, up });
      await w.save(p);
    });
  }

  // server/src/game/sfs2014/daos.ts
  var DIAMOND3 = 2;
  var JIN_BI5 = 1;
  var SOULS_A_DAY = 5;
  var CALLED_LEVEL = 20;
  var DAOS = {
    rz: { guard: 8, soul: 158, called: 379, scene: "renzhedao2", level: 50 },
    kf: { guard: 9, soul: 171, called: 391, scene: "kungfudao", level: 52 },
    fy: { guard: 10, soul: 203, called: 450, scene: "fairydao", level: 55 },
    sp: { guard: 11, soul: 285, called: 545, scene: "superdao", level: 55 },
    sk: { guard: 12, soul: 319, called: 627, scene: "skydao", level: 60 },
    gh: { guard: 13, soul: 346, called: 710, scene: "ghostdao", level: 60 }
  };
  var NINJA = 60381;
  var NINJA_SHADOW = 60380;
  var NINJA_STUMP = 60379;
  var PLUM = 60392;
  var PANDA = 60393;
  var FAIRY = 60452;
  var SPIRIT_BASE = 455;
  var SPIRIT_FRAME = 186;
  var REXXAR = 60547;
  var THUNDER_BEAST = 548;
  var LION = 60629;
  var SKY_BEAST = 627;
  var GHOST_LORD = 60712;
  var GHOST_BEAST_BASE = 724;
  var SPIRIT_BUFF = [
    [1.15, 1, 1],
    [1, 1.15, 1],
    [1, 1, 1.5],
    [1, 1.3, 1],
    [1, 1.2, 1],
    [1.25, 1, 1],
    [1.2, 1, 1],
    [1.1, 1, 1],
    [1.1, 1, 1],
    [1.1, 1, 1]
  ];
  var GHOST_BUFF = [
    [0.08, 0],
    [0.08, 0],
    [0.08, 0],
    [0.08, 0],
    [0.06, 0],
    [0, 0.1],
    [0.06, 0],
    [0, 0.1],
    [0.08, 0]
  ];
  var CELLS = [4, 0, 2, 6, 8, 1, 3, 5, 7];
  function chinaDate2(ms) {
    return new Date(ms + 8 * 36e5).toISOString().slice(0, 10);
  }
  function pick(list, n, rnd) {
    const a = [...list];
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(rnd() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a.slice(0, n);
  }
  var range = (a, b) => Array.from({ length: b - a + 1 }, (_, k) => a + k);
  var newFairy = (rnd) => ({ fc: 0, wi: [], ri: pick(range(1, 10), 5, rnd), called: false });
  var newSuper = () => ({ wc: 0, fc: 0, fi: 3 });
  var newSky = () => ({ fc: 0, wi: [], ht: false, hs: false });
  var newGhost = (rnd) => ({ fc: 0, wi: [], ri: pick(range(1, 9), 4, rnd), sc: -1, hs: false });
  function daosOf(p, now, rnd) {
    const acts = p.record.acts ??= {};
    const r = acts.daos ??= {
      day: "",
      souls: {},
      rz: { hb: false, shown: false },
      kf: { hb: false, step: 0, states: [] },
      fy: { hb: false, ...newFairy(rnd) },
      sp: { hb: false, ...newSuper() },
      sk: { hb: false, ...newSky() },
      gh: { hb: false, ...newGhost(rnd) }
    };
    const day = chinaDate2(now);
    if (r.day !== day) {
      r.day = day;
      r.souls = {};
      r.rz.shown = false;
      Object.assign(r.kf, { step: 0, states: [] });
      Object.assign(r.fy, newFairy(rnd));
      Object.assign(r.sp, newSuper());
      Object.assign(r.sk, newSky());
      Object.assign(r.gh, newGhost(rnd));
    }
    return r;
  }
  function strengthened(p, a, d) {
    const me = sideOfPlayer(p);
    if (a || d) me.pets = me.pets.map((x) => ({ ...x, atkPct: Math.max(0.1, 1 + a), dfnPct: Math.max(0.1, 1 + d) }));
    return me;
  }
  function daoFight(s, p, me, foes, name, scene, rules = {}) {
    const pets = foes.slice(0, 9).map((f, k) => ({ ...f, cell: f.cell ?? CELLS[k] }));
    const { br, win } = fight(me, { name, nick: name, npc: true, pets }, 1, scene, Date.now(), rules);
    if (win === 0) {
      const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
      br["1er"] = gainExp(p, fought, expFor(pets));
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
    }
    s.note(`\u4E03\u5B9D\u795E\u6BBF ${scene}: ${p.name} against ${name} (${pets.length} \u7CBE\u7075, lv ${pets[0].lvl}): ${win === 0 ? "won" : "lost"}`);
    return { br, won: win === 0 };
  }
  var copies = (id, lvl, n) => Array.from({ length: n }, () => ({ id, lvl }));
  function installDaos(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u4E03\u5B9D\u795E\u6BBF`);
    const on = (cmd, h) => w.on(`PJXExtension.${cmd}`, h);
    const recs = (p) => daosOf(p, w.now().getTime(), Math.random);
    const pay2 = (s, p, n) => {
      if (amountOf(p, MONEY, DIAMOND3) < n) return false;
      change(s, p, [[MONEY, DIAMOND3, -n]]);
      return true;
    };
    const open2 = (p) => kingRoadStep(p) >= 7;
    const soul = (s, p, key2, set) => {
      const r = recs(p);
      if ((r.souls[key2] ?? 0) >= SOULS_A_DAY) return 12;
      r.souls[key2] = (r.souls[key2] ?? 0) + 1;
      change(s, p, [[ITEM, DAOS[key2].soul, 1]], set);
      return 1;
    };
    const callPet = (cmd, key2) => on(cmd, async (s, p) => {
      const d = DAOS[key2];
      const r = recs(p)[key2];
      if (r.hb) return send(s, cmd, { r: 1 });
      if (isGuardBeaten(p, d.guard)) return send(s, cmd, { r: 10 });
      if (amountOf(p, ITEM, d.soul) < 1) return send(s, cmd, { r: 23 });
      change(s, p, [[ITEM, d.soul, -1]]);
      r.hb = true;
      send(s, cmd, { r: 1 });
      await w.save(p);
    });
    const fightPet = (cmd, key2) => on(cmd, async (s, p) => {
      const d = DAOS[key2];
      const r = recs(p)[key2];
      if (!r.hb) return send(s, cmd, { r: 2 });
      r.hb = false;
      const wild = { id: d.called, lvl: CALLED_LEVEL };
      const me = sideOfPlayer(p);
      const { br, win } = fight(me, { name: "\u53EC\u5524\u7CBE\u7075", nick: "\u53EC\u5524\u7CBE\u7075", npc: true, pets: [wild] }, 100, d.scene);
      if (win === 0) {
        const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
        br["1er"] = gainExp(p, fought, expFor([wild]));
        const ball = battleItemsOf(p)[0];
        if (ball && useBall(s, p)) {
          const caught = tryCatch(p, String(br.bi), wild, Math.random, BALL_POWER[ball.id] ?? 1);
          if (caught) {
            br["1cr"] = caught;
            markGuardBeaten(p, d.guard);
          }
        }
      }
      send(s, cmd, { r: 1, br });
      await w.save(p);
    });
    on("2_8_0", (s, p) => {
      const r = recs(p).rz;
      send(s, "2_8_0", { r: 1, hb: r.hb, brn: r.shown ? 1 : 0 });
    });
    on("2_8_1", async (s, p, params) => {
      if (!open2(p)) return send(s, "2_8_1", { r: 7 });
      const set = Number(params?.ci) || 0;
      const r = recs(p).rz;
      const L = DAOS.rz.level;
      const real = r.shown || Math.random() < 0.2;
      const foes = real ? [{ id: NINJA, lvl: L }, ...copies(NINJA_SHADOW, L - 5, 4)] : copies(NINJA_STUMP, L - 15, 5);
      const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, real ? "\u5343\u9E1F\u4E38" : "\u5F71\u5206\u8EAB", DAOS.rz.scene);
      let rc = 1;
      if (won && real) {
        rc = soul(s, p, "rz", set);
        r.shown = false;
      }
      send(s, "2_8_1", { r: 1, br, ninja: real, rc });
      await w.save(p);
    });
    on("2_8_3", async (s, p) => {
      const r = recs(p).rz;
      if (!open2(p)) return send(s, "2_8_3", { r: 7 });
      if (r.shown) return send(s, "2_8_3", { r: 10 });
      if (!pay2(s, p, 10)) return send(s, "2_8_3", { r: 32 });
      r.shown = true;
      send(s, "2_8_3", { r: 1 });
      await w.save(p);
    });
    callPet("2_8_A", "rz");
    fightPet("2_8_2", "rz");
    on("2_9_0", async (s, p) => {
      const r = recs(p).kf;
      Object.assign(r, { step: 0, states: [] });
      send(s, "2_9_0", { r: 1, hb: r.hb });
      await w.save(p);
    });
    on("2_9_1", async (s, p, params) => {
      if (!open2(p)) return send(s, "2_9_1", { r: 7 });
      const set = Number(params?.ci) || 0;
      const r = recs(p).kf;
      const L = DAOS.kf.level;
      if (r.step < 6) {
        const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(PLUM, L - 8, 5), "\u6885\u82B1\u602A", DAOS.kf.scene);
        let si = 0;
        if (won) {
          r.step++;
          if (r.states.length < 3 && Math.random() < 0.35) {
            si = 1 + Math.floor(Math.random() * 3);
            r.states.push(si);
          }
        } else Object.assign(r, { step: 0, states: [] });
        send(s, "2_9_1", { r: 1, br, kungfu: false, ...si ? { si } : {} });
      } else {
        const me = strengthened(p, -0.12 * r.states.length, 0);
        const { br, won } = daoFight(s, p, me, [{ id: PANDA, lvl: L }, ...copies(PLUM, L - 8, 2)], "\u529F\u592B\u718A\u732B", DAOS.kf.scene);
        const rc = won ? soul(s, p, "kf", set) : 1;
        Object.assign(r, { step: 0, states: [] });
        send(s, "2_9_1", { r: 1, br, kungfu: true, rc });
      }
      await w.save(p);
    });
    on("2_9_3", async (s, p, params) => {
      const si = Number(params?.si) || 0;
      const r = recs(p).kf;
      const k = r.states.indexOf(si);
      if (k < 0) return send(s, "2_9_3", { r: 2 });
      if (!pay2(s, p, 10)) return send(s, "2_9_3", { r: 32 });
      r.states.splice(k, 1);
      send(s, "2_9_3", { r: 1 });
      await w.save(p);
    });
    callPet("2_9_A", "kf");
    fightPet("2_9_2", "kf");
    const fairyTo = (r) => ({
      fc: r.fc,
      wi: r.wi.map((x) => x + SPIRIT_FRAME).join(","),
      ri: r.ri.map((x) => x + SPIRIT_FRAME).join(","),
      in: !r.called
    });
    on("2_10_1", (s, p) => {
      const r = recs(p).fy;
      send(s, "2_10_1", { r: 1, hb: r.hb, to: fairyTo(r) });
    });
    on("2_10_0", async (s, p) => {
      if (!open2(p)) return send(s, "2_10_0", { r: 7 });
      recs(p).fy.called = true;
      send(s, "2_10_0", { r: 1 });
      await w.save(p);
    });
    on("2_10_2", async (s, p, params) => {
      if (!open2(p)) return send(s, "2_10_2", { r: 7 });
      const q = params ?? {};
      const set = Number(q.ci) || 0;
      const pi = Number(q.pi) || 0;
      const r = recs(p).fy;
      const L = DAOS.fy.level;
      if (pi >= 1 && pi <= 10) {
        if (!r.called || !r.ri.includes(pi) || r.wi.includes(pi)) return send(s, "2_10_2", { r: 2 });
        if (r.fc >= 3) return send(s, "2_10_2", { r: 3 });
        r.fc++;
        const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(SPIRIT_BASE + pi, L - 10, 5), "\u53EC\u5524\u7CBE\u7075", DAOS.fy.scene);
        if (won) r.wi.push(pi);
        send(s, "2_10_2", { r: 1, br, to: fairyTo(r) });
      } else {
        const left3 = r.called ? r.ri.filter((x) => !r.wi.includes(x)) : [];
        const boss = { id: FAIRY, lvl: L, atkPct: 1, dfnPct: 1, hpPct: 1 };
        for (const x of left3) {
          const [a, d, h] = SPIRIT_BUFF[x - 1];
          boss.atkPct *= a;
          boss.dfnPct *= d;
          boss.hpPct *= h;
        }
        const foes = [boss, ...left3.map((x) => ({ id: SPIRIT_BASE + x, lvl: L - 10 }))];
        const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, "\u8299\u62C9\u6D1B", DAOS.fy.scene);
        const rc = won ? soul(s, p, "fy", set) : 1;
        Object.assign(r, newFairy(Math.random));
        send(s, "2_10_2", { r: 1, br, to: fairyTo(r), rc });
      }
      await w.save(p);
    });
    on("2_10_4", async (s, p, params) => {
      const pi = (Number(params?.pi) || 0) - SPIRIT_FRAME;
      const r = recs(p).fy;
      if (!r.ri.includes(pi) || r.wi.includes(pi)) return send(s, "2_10_4", { r: 2 });
      if (!pay2(s, p, 10)) return send(s, "2_10_4", { r: 32 });
      r.wi.push(pi);
      send(s, "2_10_4", { r: 1, to: fairyTo(r) });
      await w.save(p);
    });
    on("2_10_5", async (s, p) => {
      const r = recs(p).fy;
      if (!pay2(s, p, 3)) return send(s, "2_10_5", { r: 32 });
      Object.assign(r, newFairy(Math.random));
      send(s, "2_10_5", { r: 1, to: fairyTo(r) });
      await w.save(p);
    });
    callPet("2_10_6", "fy");
    fightPet("2_10_3", "fy");
    const superTo = (r) => ({ wc: r.wc, fc: r.fc, fi: r.fi, hb: r.hb });
    on("2_11_1", (s, p) => send(s, "2_11_1", { r: 1, to: superTo(recs(p).sp) }));
    on("2_11_2", async (s, p, params) => {
      if (!open2(p)) return send(s, "2_11_2", { r: 7 });
      const set = Number(params?.ci) || 0;
      const r = recs(p).sp;
      const L = DAOS.sp.level;
      const foes = [{ id: REXXAR, lvl: L }, ...copies(THUNDER_BEAST, L - 10, r.fi + 1)];
      const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, "\u96F7\u514B\u8428", DAOS.sp.scene);
      let rc = 1;
      if (won) {
        r.wc++;
        r.fi = Math.min(7, r.fi + 1);
      } else {
        r.fc++;
        r.fi = Math.max(1, r.fi - 1);
      }
      if (r.wc >= 5) {
        rc = soul(s, p, "sp", set);
        Object.assign(r, newSuper());
      } else if (r.fc >= 3) Object.assign(r, newSuper());
      send(s, "2_11_2", { r: 1, br, to: superTo(r), rc });
      await w.save(p);
    });
    on("2_11_5", async (s, p) => {
      const r = recs(p).sp;
      if (r.fi <= 1) return send(s, "2_11_5", { r: 2 });
      if (!pay2(s, p, 10)) return send(s, "2_11_5", { r: 32 });
      r.fi--;
      send(s, "2_11_5", { r: 1, to: superTo(r) });
      await w.save(p);
    });
    callPet("2_11_4", "sp");
    fightPet("2_11_3", "sp");
    const skyTo = (r) => ({ hb: r.hb, ht: r.ht, hs: r.hs, fc: r.fc, wi: r.wi.join(",") });
    on("2_15_1", (s, p) => send(s, "2_15_1", { r: 1, to: skyTo(recs(p).sk) }));
    on("2_15_A", async (s, p) => {
      if (!open2(p)) return send(s, "2_15_A", { r: 7 });
      recs(p).sk.hs = true;
      send(s, "2_15_A", { r: 1 });
      await w.save(p);
    });
    on("2_15_2", async (s, p, params) => {
      if (!open2(p)) return send(s, "2_15_2", { r: 7 });
      const q = params ?? {};
      const set = Number(q.ci) || 0;
      const fi = Number(q.fi) || 0;
      const r = recs(p).sk;
      const L = DAOS.sk.level;
      if (r.fc >= 5) return send(s, "2_15_2", { r: 3 });
      if (fi && (fi < 6 || fi > 9 || r.wi.includes(fi))) return send(s, "2_15_2", { r: 2 });
      r.fc++;
      const fly = r.ht ? 1 : 3;
      const beastsLeft = [6, 7, 8, 9].filter((x) => !r.wi.includes(x));
      let rc = 1;
      if (fi === 0) {
        const lvl = Math.max(10, L - 10 * r.wi.length);
        const foes = [{ id: LION, lvl, dfnPct: fly }, ...beastsLeft.map(() => ({ id: SKY_BEAST, lvl: L - 15, dfnPct: fly }))];
        const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, "\u5149\u660E\u72EE\u738B", DAOS.sk.scene, { maxRounds: 5, timeoutWinner: 1 });
        if (won) {
          rc = soul(s, p, "sk", set);
          Object.assign(r, newSky());
        } else if (r.fc >= 5) Object.assign(r, newSky());
        send(s, "2_15_2", { r: 1, br, to: skyTo(r), rc });
      } else {
        const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(SKY_BEAST, L - 15, 3).map((x) => ({ ...x, dfnPct: fly })), "\u5C0F\u98DE\u517D", DAOS.sk.scene);
        if (won) {
          r.wi.push(fi);
          change(s, p, [[MONEY, JIN_BI5, 100]], set);
        }
        if (!won && r.fc >= 5) Object.assign(r, newSky());
        send(s, "2_15_2", { r: 1, br, to: skyTo(r), rc });
      }
      await w.save(p);
    });
    on("2_15_5", async (s, p) => {
      const r = recs(p).sk;
      if (r.ht) return send(s, "2_15_5", { r: 1 });
      if (!pay2(s, p, 10)) return send(s, "2_15_5", { r: 32 });
      r.ht = true;
      send(s, "2_15_5", { r: 1 });
      await w.save(p);
    });
    callPet("2_15_4", "sk");
    fightPet("2_15_3", "sk");
    const ghostTo = (r) => ({ fc: r.fc, wi: r.wi.join(","), hb: r.hb, ri: r.ri.join(","), sc: r.sc, hs: r.hs });
    on("2_16_1", (s, p) => send(s, "2_16_1", { r: 1, to: ghostTo(recs(p).gh) }));
    on("2_16_A", async (s, p) => {
      if (!open2(p)) return send(s, "2_16_A", { r: 7 });
      recs(p).gh.hs = true;
      send(s, "2_16_A", { r: 1 });
      await w.save(p);
    });
    on("2_16_2", async (s, p, params) => {
      if (!open2(p)) return send(s, "2_16_2", { r: 7 });
      const q = params ?? {};
      const set = Number(q.ci) || 0;
      const fi = Number(q.fi) || 0;
      const r = recs(p).gh;
      const L = DAOS.gh.level;
      if (!r.hs) return send(s, "2_16_2", { r: 2 });
      if (r.fc >= 10) return send(s, "2_16_2", { r: 3 });
      if (fi && !r.ri.includes(fi)) return send(s, "2_16_2", { r: 2 });
      r.fc++;
      let rc = 1;
      if (fi === 0) {
        let a = 0;
        let d = 0;
        for (const x of r.wi) {
          a += GHOST_BUFF[x - 1][0];
          d += GHOST_BUFF[x - 1][1];
        }
        const dark = r.sc >= 0 ? r.sc : r.fc;
        const foes = [{ id: GHOST_LORD, lvl: L, hpPct: 1 + 0.3 * dark }, ...r.ri.slice(0, 2).map((x) => ({ id: GHOST_BEAST_BASE + x, lvl: L - 8 }))];
        const { br, won } = daoFight(s, p, strengthened(p, a, d), foes, "\u5E7D\u51A5\u7075\u4E3B", DAOS.gh.scene);
        if (won) {
          rc = soul(s, p, "gh", set);
          Object.assign(r, newGhost(Math.random));
        } else if (r.fc >= 10) Object.assign(r, newGhost(Math.random));
        send(s, "2_16_2", { r: 1, br, to: ghostTo(r), rc });
      } else {
        const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(GHOST_BEAST_BASE + fi, L - 8, 3), "\u5E7D\u51A5\u517D", DAOS.gh.scene);
        if (won) {
          r.wi.push(fi);
          change(s, p, [[MONEY, JIN_BI5, 100]], set);
          const others = range(1, 9).filter((x) => !r.ri.includes(x));
          r.ri[r.ri.indexOf(fi)] = others[Math.floor(Math.random() * others.length)];
        }
        if (r.fc >= 10) Object.assign(r, newGhost(Math.random));
        send(s, "2_16_2", { r: 1, br, to: ghostTo(r), rc });
      }
      await w.save(p);
    });
    on("2_16_5", async (s, p) => {
      const r = recs(p).gh;
      if (r.sc >= 0) return send(s, "2_16_5", { r: 1, to: ghostTo(r) });
      if (!pay2(s, p, 10)) return send(s, "2_16_5", { r: 32 });
      r.sc = r.fc;
      send(s, "2_16_5", { r: 1, to: ghostTo(r) });
      await w.save(p);
    });
    callPet("2_16_4", "gh");
    fightPet("2_16_3", "gh");
  }

  // server/src/game/sfs2014/acts2014.ts
  var JIN_BI6 = 1;
  var DIAMOND4 = 2;
  var LONGFENG_START = Date.UTC(2014, 8, 29, 16);
  var LONGFENG_DAYS = 7;
  var LONGFENG_SPECIAL = [2, 6];
  var LONGFENG_PETS = [1178, 1184];
  var AFTER_SIGN_COST = 30;
  function longfengOf(p) {
    const acts = p.record.acts ??= {};
    return acts.longfenglottery ??= { days: [], pets: [] };
  }
  function longfengDay(now) {
    const d = Math.floor((now.getTime() - LONGFENG_START) / 864e5);
    return d >= 0 && d < LONGFENG_DAYS ? d : -1;
  }
  function chinaDate3(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function longfengInfo(p, now) {
    const r = longfengOf(p);
    return {
      is: r.today === chinaDate3(now) ? 1 : 0,
      sc: r.days.length,
      hd: r.pets.includes(0) ? 1 : 0,
      hp: r.pets.includes(1) ? 1 : 0,
      id: 0,
      ip: 0
    };
  }
  function longfengSign(s, p, now, q, paid) {
    const r = longfengOf(p);
    const day = longfengDay(now);
    if (day < 0) return { r: 0 };
    const ci = Number(q.ci) || 0;
    if (!paid) {
      if (r.today === chinaDate3(now)) return { r: 0 };
      r.today = chinaDate3(now);
    } else if (amountOf(p, MONEY, DIAMOND4) < AFTER_SIGN_COST) {
      return { r: 32 };
    }
    const index = r.days.length;
    if (index >= LONGFENG_DAYS) return { r: 0 };
    r.days.push(index);
    const list = [];
    if (paid) list.push([MONEY, DIAMOND4, -AFTER_SIGN_COST]);
    let result = { index };
    const pick2 = Number(q.pi) === 1 ? 1 : 0;
    if (LONGFENG_SPECIAL.includes(index) && !r.pets.includes(pick2)) {
      r.pets.push(pick2);
      const pet = givePet(s, p, LONGFENG_PETS[pick2], 1);
      result = { index, pet: pet ? { id: pet.uid, r: pet.id } : null };
      if (list.length) change(s, p, list, ci);
    } else {
      list.push([MONEY, JIN_BI6, 1e3]);
      change(s, p, list, ci);
    }
    return { r: 1, result };
  }
  var DOUBLE_PRICE = [1, 3, 8, 29, 49];
  var DAILY_CHANCES = 3;
  function diamondExpOf(p, now) {
    const acts = p.record.acts ??= {};
    const r = acts.onediamondexp ??= { exp: 0, rc: DAILY_CHANCES, times: [0, 0, 0, 0, 0], day: chinaDate3(now) };
    if (r.day !== chinaDate3(now)) {
      r.day = chinaDate3(now);
      r.rc = Math.max(r.rc, DAILY_CHANCES);
    }
    return r;
  }
  function pay(s, p, diamonds) {
    if (amountOf(p, MONEY, DIAMOND4) < diamonds) return false;
    change(s, p, [[MONEY, DIAMOND4, -diamonds]], 0);
    return true;
  }
  function installDiamondExp(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 1\u94BB\u7ECF\u9A8C`);
    w.on("NewTempActivityExtension.90_158_1", (s, p) => {
      const r = diamondExpOf(p, w.now());
      send(s, "90_158_1", { r: 1, ao: { exp: r.exp, rc: r.rc, times: r.times } });
    });
    w.on("NewTempActivityExtension.90_158_2", async (s, p) => {
      const r = diamondExpOf(p, w.now());
      if (r.rc <= 0) return send(s, "90_158_2", { r: 0 });
      if (!pay(s, p, 1)) return send(s, "90_158_2", { r: 32 });
      r.rc -= 1;
      r.exp = 1e4;
      r.times = [0, 0, 0, 0, 0];
      await w.save(p);
      send(s, "90_158_2", { r: 1 });
    });
    w.on("NewTempActivityExtension.90_158_3", async (s, p) => {
      const r = diamondExpOf(p, w.now());
      const round = r.times.findIndex((x) => x <= 0);
      if (!r.exp || round < 0) return send(s, "90_158_3", { r: 0 });
      if (!pay(s, p, DOUBLE_PRICE[round])) return send(s, "90_158_3", { r: 32 });
      const times = 1 + Math.floor(Math.random() * 3);
      r.times[round] = times;
      r.exp *= times;
      await w.save(p);
      send(s, "90_158_3", { r: 1, times });
    });
    w.on("NewTempActivityExtension.90_158_4", async (s, p, params) => {
      const r = diamondExpOf(p, w.now());
      const pi = Number(params?.pi) || 0;
      if (!r.exp) return send(s, "90_158_4", { r: 0 });
      const result = gainExp(p, [pi], r.exp)[0];
      if (!result) return send(s, "90_158_4", { r: 2 });
      r.exp = 0;
      r.times = [0, 0, 0, 0, 0];
      const pet = bagOf(p).find((x) => x.uid === pi);
      if (pet) s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 level");
      await w.save(p);
      send(s, "90_158_4", { r: 1, result });
    });
    w.on("NewTempActivityExtension.90_158_5", async (s, p) => {
      const r = diamondExpOf(p, w.now());
      if (!pay(s, p, 8)) return send(s, "90_158_5", { r: 32 });
      r.rc += 1;
      await w.save(p);
      send(s, "90_158_5", { r: 1 });
    });
  }
  var CARD_SPIRIT_PET = 1520;
  var CARD_BOSS_LEVEL = [40, 60, 80];
  var SMALL_POTIONS = [10, 13, 16, 19, 22, 25, 28, 48];
  var SUPER_EXP_FRUIT2 = 7;
  function cardOf(p) {
    const acts = p.record.acts ??= {};
    return acts.holyspiritcard ??= { sm: 0, bs: 0, bsi: 0 };
  }
  function installCardSpirit(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u5361\u4E4B\u7075`);
    const gotPet = (s, p, set) => {
      const r = cardOf(p);
      r.sm = 1;
      if (givePet(s, p, CARD_SPIRIT_PET, 1)) announce(s, [[TYPE_PET, CARD_SPIRIT_PET, 1]], set);
    };
    w.on("NewTempActivityExtension.90_159_0", (s, p) => {
      const r = cardOf(p);
      send(s, "90_159_0", { r: 1, ao: { sm: r.sm, bs: r.bs, bsi: r.bsi, gf: 0, sd: 0 } });
    });
    w.on("NewTempActivityExtension.90_159_3", async (s, p) => {
      const r = cardOf(p);
      if (r.sm) return send(s, "90_159_3", { r: 1, bsi: r.bsi || 1 });
      r.bsi = 1 + Math.floor(Math.random() * 3);
      await w.save(p);
      send(s, "90_159_3", { r: 1, bsi: r.bsi });
    });
    w.on("NewTempActivityExtension.90_159_4", async (s, p, params) => {
      const r = cardOf(p);
      const set = Number(params?.ci) || 0;
      const boss = Math.min(3, Math.max(1, r.bsi || 1));
      const { bag } = bagAndWarehouse(p);
      const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) };
      const foe = { name: "\u5361\u4E4B\u7075", nick: "\u5361\u4E4B\u7075", npc: true, pets: [{ id: CARD_SPIRIT_PET, lvl: CARD_BOSS_LEVEL[boss - 1] }] };
      const { br, win } = fight(me, foe, 1, "holyheaven");
      if (win === 0 && !r.sm) gotPet(s, p, set);
      await w.save(p);
      send(s, "90_159_4", { r: 1, br, win });
    });
    w.on("NewTempActivityExtension.90_159_5", async (s, p, params) => {
      const r = cardOf(p);
      if (r.sm) return send(s, "90_159_5", { r: 1 });
      if (!pay(s, p, 28)) return send(s, "90_159_5", { r: 32 });
      gotPet(s, p, Number(params?.ci) || 0);
      await w.save(p);
      send(s, "90_159_5", { r: 1 });
    });
    w.on("NewTempActivityExtension.90_159_6", async (s, p, params) => {
      const r = cardOf(p);
      const q = params ?? {};
      if (!r.sm || r.bs) return send(s, "90_159_6", { r: 0 });
      const set = Number(q.ci) || 0;
      const pick2 = Math.min(2, Math.max(0, Number(q.bsi) || 0));
      if (pick2 === 0) change(s, p, [[MONEY, JIN_BI6, 2e3]], set);
      else if (pick2 === 1) change(s, p, [[ITEM, SUPER_EXP_FRUIT2, 16]], set);
      else {
        const got = {};
        for (let i = 0; i < 3; i++) {
          const id = SMALL_POTIONS[Math.floor(Math.random() * SMALL_POTIONS.length)];
          got[id] = (got[id] ?? 0) + 1;
        }
        change(s, p, Object.entries(got).map(([id, n]) => [ITEM, Number(id), n]), set);
      }
      r.bs = 1;
      await w.save(p);
      send(s, "90_159_6", { r: 1 });
    });
  }
  function installActs2014(w) {
    installDiamondExp(w);
    installCardSpirit(w);
    w.on("NewTempActivityExtension.90_157_1", (s, p) => {
      s.sendBytes(S.ext({ _cmd: "90_157_1", r: 1, ao: longfengInfo(p, w.now()) }), "90_157_1 \u9F99\u51E4\u7B7E\u5230");
    });
    for (const [cmd, paid] of [["90_157_2", false], ["90_157_3", true]]) {
      w.on(`NewTempActivityExtension.${cmd}`, async (s, p, params) => {
        const out = longfengSign(s, p, w.now(), params ?? {}, paid);
        await w.save(p);
        s.sendBytes(S.ext({ _cmd: cmd, ...out }), `${cmd} \u9F99\u51E4\u7B7E\u5230`);
      });
    }
  }

  // server/src/game/sfs2014/tempacts.ts
  function chinaDay2(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function chinaMonday(now) {
    const t = new Date(now.getTime() + 8 * 36e5);
    const back = (t.getUTCDay() + 6) % 7;
    return new Date(t.getTime() - back * 864e5).toISOString().slice(0, 10);
  }
  function tempActsOf(p, now) {
    const r = p.record.tempActs ??= { day: "", today: {}, week: "", weekly: {}, ever: {}, once: {}, vars: {} };
    const day = chinaDay2(now);
    if (r.day !== day) Object.assign(r, { day, today: {} });
    const week = chinaMonday(now);
    if (r.week !== week) Object.assign(r, { week, weekly: {} });
    return r;
  }
  var keysOf = (v) => v == null || v === "" ? [] : String(v).split(",").map((k) => k.trim());
  function read(counts, ai, key2) {
    return counts[key2] ?? counts[`${ai}:${key2}`] ?? 0;
  }
  function tempActInfo(r, q) {
    const ai = Number(q.ai) || 0;
    const ook = q.ook ?? q.key;
    const out = { ai };
    if (ook != null && ook !== "") {
      const ks = keysOf(ook);
      out.oov = ks.length > 1 ? ks.map((k) => read(r.once, ai, k)).join(",") : read(r.once, ai, ks[0]);
    }
    if (q.nook != null) out.noov = keysOf(q.nook).map((k) => read(r.once, ai, k));
    if (q.tck != null) out.tcv = keysOf(q.tck).map((k) => read(r.today, ai, k)).join(",");
    if (q.wck != null) out.wcv = keysOf(q.wck).map((k) => read(r.weekly, ai, k)).join(",");
    if (q.ltk != null) out.ltv = keysOf(q.ltk).map((k) => read(r.ever, ai, k)).join(",");
    return out;
  }
  function tempActDo(r, ai, id) {
    for (const k of [String(id), `${ai}:${id}`]) {
      r.today[k] = (r.today[k] ?? 0) + 1;
      r.weekly[k] = (r.weekly[k] ?? 0) + 1;
      r.ever[k] = (r.ever[k] ?? 0) + 1;
      r.once[k] = 1;
    }
  }
  function installTempActs(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
    const q = (params) => params ?? {};
    w.on("TempActivityExtension.1005_1", (s, p, params) => {
      send(s, "1005_1", tempActInfo(tempActsOf(p, w.now()), q(params)));
    });
    w.on("TempActivityExtension.1005_2", async (s, p, params) => {
      const { ai, id, ci } = q(params);
      tempActDo(tempActsOf(p, w.now()), Number(ai) || 0, Number(id) || 0);
      await w.save(p);
      send(s, "1005_2", { r: 1, ai: Number(ai) || 0, id: Number(id) || 0, ci: Number(ci) || 0 });
    });
    w.on("TempActivityExtension.1005_3", async (s, p, params) => {
      const { uvk, uvv } = q(params);
      if (uvk == null) return send(s, "1005_3", {});
      tempActsOf(p, w.now()).vars[String(uvk)] = uvv;
      await w.save(p);
      send(s, "1005_3", { [String(uvk)]: uvv });
    });
    for (const cmd of ["1005_A", "1005_B"]) {
      w.on(`TempActivityExtension.${cmd}`, (s, p, params) => {
        const { ai, id } = q(params);
        send(s, cmd, { r: 1, ai: Number(ai) || 0, id: Number(id) || 0 });
      });
    }
  }

  // server/src/game/sfs2014/data/petfb2014.json
  var petfb2014_default = {
    fbbluedragonbay_01: {
      name: "\u84DD\u9F99\u795E\u5E991",
      commend: 800,
      zone: 1,
      fb: 1,
      boss: false,
      show: 34,
      fights: [
        {
          t: 1,
          show: 34,
          pets: [
            34,
            34,
            34
          ]
        },
        {
          t: 2,
          show: 34,
          pets: [
            13,
            34,
            34
          ]
        },
        {
          t: 3,
          show: 34,
          pets: [
            13,
            13,
            34
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbbluedragonbay_02: {
      name: "\u84DD\u9F99\u795E\u5E992",
      commend: 1e3,
      zone: 1,
      fb: 2,
      boss: false,
      show: 37,
      fights: [
        {
          t: 1,
          show: 37,
          pets: [
            37,
            37,
            37
          ]
        },
        {
          t: 2,
          show: 37,
          pets: [
            37,
            13,
            37
          ]
        },
        {
          t: 3,
          show: 37,
          pets: [
            13,
            37,
            13
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbbluedragonbay_03: {
      name: "\u84DD\u9F99\u795E\u5E993",
      commend: 1200,
      zone: 1,
      fb: 3,
      boss: false,
      show: 34,
      fights: [
        {
          t: 1,
          show: 34,
          pets: [
            13,
            34,
            13,
            34
          ]
        },
        {
          t: 2,
          show: 34,
          pets: [
            13,
            34,
            37,
            34
          ]
        },
        {
          t: 3,
          show: 34,
          pets: [
            37,
            37,
            34,
            34,
            13
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbbluedragonbay_04: {
      name: "\u84DD\u9F99\u795E\u5E994",
      commend: 1500,
      zone: 1,
      fb: 4,
      boss: true,
      show: 50,
      fights: [
        {
          t: 1,
          show: 50,
          pets: [
            13,
            37,
            34,
            50,
            13
          ]
        }
      ],
      bonus: "4:1093:1",
      team: false
    },
    fbchildhood_01: {
      name: "\u7AE5\u5E74\u5E7B\u58831",
      commend: 500,
      zone: 2,
      fb: 1,
      boss: false,
      show: 10,
      fights: [
        {
          t: 1,
          show: 10,
          pets: [
            10,
            10
          ]
        },
        {
          t: 2,
          show: 10,
          pets: [
            10,
            25
          ]
        },
        {
          t: 3,
          show: 25,
          pets: [
            25,
            25,
            10
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbchildhood_02: {
      name: "\u7AE5\u5E74\u5E7B\u58832",
      commend: 600,
      zone: 2,
      fb: 2,
      boss: false,
      show: 40,
      fights: [
        {
          t: 1,
          show: 40,
          pets: [
            40,
            40,
            40
          ]
        },
        {
          t: 2,
          show: 40,
          pets: [
            40,
            10,
            40
          ]
        },
        {
          t: 3,
          show: 40,
          pets: [
            40,
            40,
            10
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbchildhood_03: {
      name: "\u7AE5\u5E74\u5E7B\u58833",
      commend: 800,
      zone: 2,
      fb: 3,
      boss: false,
      show: 31,
      fights: [
        {
          t: 1,
          show: 31,
          pets: [
            25,
            31,
            25
          ]
        },
        {
          t: 2,
          show: 31,
          pets: [
            25,
            31,
            31
          ]
        },
        {
          t: 3,
          show: 31,
          pets: [
            40,
            31,
            40
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbchildhood_04: {
      name: "\u7AE5\u5E74\u5E7B\u58834",
      commend: 1e3,
      zone: 2,
      fb: 4,
      boss: true,
      show: 43,
      fights: [
        {
          t: 1,
          show: 43,
          pets: [
            25,
            31,
            25,
            43
          ]
        }
      ],
      bonus: "4:1095:1",
      team: false
    },
    fbgrassmaze_01: {
      name: "\u8349\u539F\u8FF7\u5BAB1",
      commend: 1e3,
      zone: 3,
      fb: 1,
      boss: false,
      show: 140,
      fights: [
        {
          t: 1,
          show: 140,
          pets: [
            140,
            140,
            140
          ]
        },
        {
          t: 2,
          show: 140,
          pets: [
            140,
            140,
            140
          ]
        },
        {
          t: 3,
          show: 140,
          pets: [
            155,
            140,
            140
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbgrassmaze_02: {
      name: "\u8349\u539F\u8FF7\u5BAB2",
      commend: 1500,
      zone: 3,
      fb: 2,
      boss: false,
      show: 156,
      fights: [
        {
          t: 1,
          show: 155,
          pets: [
            155,
            140,
            155,
            155
          ]
        },
        {
          t: 2,
          show: 155,
          pets: [
            155,
            155,
            140,
            155
          ]
        },
        {
          t: 3,
          show: 156,
          pets: [
            156,
            156,
            116,
            140
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbgrassmaze_03: {
      name: "\u8349\u539F\u8FF7\u5BAB3",
      commend: 1800,
      zone: 3,
      fb: 3,
      boss: false,
      show: 153,
      fights: [
        {
          t: 1,
          show: 153,
          pets: [
            153,
            153,
            153,
            153,
            156
          ]
        },
        {
          t: 2,
          show: 153,
          pets: [
            153,
            153,
            156,
            153,
            153
          ]
        },
        {
          t: 3,
          show: 153,
          pets: [
            153,
            153,
            156,
            153,
            153
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    fbgrassmaze_04: {
      name: "\u8349\u539F\u8FF7\u5BAB4",
      commend: 2200,
      zone: 3,
      fb: 4,
      boss: true,
      show: 162,
      fights: [
        {
          t: 1,
          show: 162,
          pets: [
            156,
            153,
            156,
            153,
            162
          ]
        }
      ],
      bonus: "4:1091:1",
      team: false
    },
    shandianyiji_01: {
      name: "\u95EA\u7535\u9057\u8FF91",
      commend: 1500,
      zone: 4,
      fb: 1,
      boss: false,
      show: 122,
      fights: [
        {
          t: 1,
          show: 122,
          pets: [
            122,
            122,
            122
          ]
        },
        {
          t: 2,
          show: 122,
          pets: [
            122,
            122,
            122
          ]
        },
        {
          t: 3,
          show: 122,
          pets: [
            122,
            122,
            122
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    shandianyiji_02: {
      name: "\u95EA\u7535\u9057\u8FF92",
      commend: 1800,
      zone: 4,
      fb: 2,
      boss: false,
      show: 318,
      fights: [
        {
          t: 1,
          show: 317,
          pets: [
            317,
            317,
            122,
            317
          ]
        },
        {
          t: 2,
          show: 317,
          pets: [
            122,
            317,
            122,
            317
          ]
        },
        {
          t: 3,
          show: 318,
          pets: [
            318,
            318,
            317,
            318
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    shandianyiji_03: {
      name: "\u95EA\u7535\u9057\u8FF93",
      commend: 2500,
      zone: 4,
      fb: 3,
      boss: false,
      show: 126,
      fights: [
        {
          t: 1,
          show: 126,
          pets: [
            318,
            125,
            126,
            318,
            126
          ]
        },
        {
          t: 2,
          show: 126,
          pets: [
            123,
            126,
            318,
            126,
            126
          ]
        },
        {
          t: 3,
          show: 126,
          pets: [
            126,
            126,
            123,
            126,
            318
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    shandianyiji_04: {
      name: "\u95EA\u7535\u9057\u8FF94",
      commend: 3e3,
      zone: 4,
      fb: 4,
      boss: true,
      show: 333,
      fights: [
        {
          t: 1,
          show: 333,
          pets: [
            126,
            318,
            123,
            126,
            333
          ]
        }
      ],
      bonus: "4:1094:1",
      team: false
    },
    jinghuashuiyue_01: {
      name: "\u955C\u82B1\u6C34\u67081",
      commend: 2e3,
      zone: 5,
      fb: 1,
      boss: false,
      show: 361,
      fights: [
        {
          t: 1,
          show: 361,
          pets: [
            361,
            361,
            361,
            361
          ]
        },
        {
          t: 2,
          show: 361,
          pets: [
            361,
            361,
            361,
            361
          ]
        },
        {
          t: 3,
          show: 361,
          pets: [
            361,
            361,
            362,
            362
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    jinghuashuiyue_02: {
      name: "\u955C\u82B1\u6C34\u67082",
      commend: 2500,
      zone: 5,
      fb: 2,
      boss: false,
      show: 363,
      fights: [
        {
          t: 1,
          show: 363,
          pets: [
            363,
            363,
            363,
            363,
            363
          ]
        },
        {
          t: 2,
          show: 363,
          pets: [
            363,
            363,
            363,
            363,
            363
          ]
        },
        {
          t: 3,
          show: 364,
          pets: [
            364,
            364,
            364,
            364,
            364
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    jinghuashuiyue_03: {
      name: "\u955C\u82B1\u6C34\u67083",
      commend: 3500,
      zone: 5,
      fb: 3,
      boss: false,
      show: 362,
      fights: [
        {
          t: 1,
          show: 362,
          pets: [
            362,
            362,
            362,
            362,
            362
          ]
        },
        {
          t: 2,
          show: 362,
          pets: [
            362,
            362,
            362,
            362,
            362
          ]
        },
        {
          t: 3,
          show: 362,
          pets: [
            362,
            362,
            362,
            362,
            362
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    jinghuashuiyue_04: {
      name: "\u955C\u82B1\u6C34\u67084",
      commend: 4e3,
      zone: 5,
      fb: 4,
      boss: true,
      show: 425,
      fights: [
        {
          t: 1,
          show: 425,
          pets: [
            362,
            362,
            364,
            364,
            425
          ]
        }
      ],
      bonus: "4:1092:1",
      team: false
    },
    chiyanrongdong_01: {
      name: "\u70BD\u7130\u7194\u6D1E1",
      commend: 2500,
      zone: 6,
      fb: 1,
      boss: false,
      show: 101,
      fights: [
        {
          t: 1,
          show: 101,
          pets: [
            101,
            101,
            101,
            101,
            101
          ]
        },
        {
          t: 2,
          show: 101,
          pets: [
            101,
            113,
            101,
            101,
            101
          ]
        },
        {
          t: 3,
          show: 101,
          pets: [
            101,
            101,
            102,
            102,
            102
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    chiyanrongdong_02: {
      name: "\u70BD\u7130\u7194\u6D1E2",
      commend: 3500,
      zone: 6,
      fb: 2,
      boss: false,
      show: 114,
      fights: [
        {
          t: 1,
          show: 114,
          pets: [
            113,
            113,
            113,
            113,
            113
          ]
        },
        {
          t: 2,
          show: 114,
          pets: [
            113,
            113,
            114,
            114,
            114
          ]
        },
        {
          t: 3,
          show: 114,
          pets: [
            113,
            114,
            114,
            114,
            114
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    chiyanrongdong_03: {
      name: "\u70BD\u7130\u7194\u6D1E3",
      commend: 4500,
      zone: 6,
      fb: 3,
      boss: false,
      show: 102,
      fights: [
        {
          t: 1,
          show: 102,
          pets: [
            101,
            101,
            101,
            102,
            102
          ]
        },
        {
          t: 2,
          show: 102,
          pets: [
            101,
            101,
            101,
            102,
            102
          ]
        },
        {
          t: 3,
          show: 102,
          pets: [
            102,
            102,
            102,
            102,
            102
          ]
        }
      ],
      bonus: "4:5:1",
      team: false
    },
    chiyanrongdong_04: {
      name: "\u70BD\u7130\u7194\u6D1E4",
      commend: 5e3,
      zone: 6,
      fb: 4,
      boss: true,
      show: 428,
      fights: [
        {
          t: 1,
          show: 428,
          pets: [
            114,
            114,
            102,
            102,
            428
          ]
        }
      ],
      bonus: "4:1090:1",
      team: false
    },
    fbaoyuntraing: {
      name: "\u5965\u8FD0\u7279\u8BAD\u8425",
      commend: 0,
      zone: 4,
      fb: 1,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 266,
          pets: []
        },
        {
          t: 2,
          show: 254,
          pets: []
        },
        {
          t: 3,
          show: 121,
          pets: []
        }
      ],
      bonus: "",
      team: false
    },
    fbchildhood_team: {
      name: "\u7AE5\u5E74\u5E7B\u5883",
      commend: 8e3,
      zone: 2,
      fb: 0,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 11,
          pets: [
            11,
            11,
            11,
            11,
            11,
            11
          ]
        },
        {
          t: 2,
          show: 26,
          pets: [
            26,
            26,
            26,
            11,
            11,
            11
          ]
        },
        {
          t: 3,
          show: 41,
          pets: [
            41,
            41,
            41,
            26,
            26,
            26
          ]
        },
        {
          t: 4,
          show: 44,
          pets: [
            11,
            11,
            44,
            44,
            41,
            41
          ]
        }
      ],
      bonus: "",
      team: true
    },
    fbbluedragonbay_team: {
      name: "\u84DD\u9F99\u795E\u5E99",
      commend: 12e3,
      zone: 1,
      fb: 0,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 15,
          pets: [
            15,
            15,
            15,
            39,
            39,
            39
          ]
        },
        {
          t: 2,
          show: 39,
          pets: [
            39,
            39,
            39,
            36,
            36,
            36
          ]
        },
        {
          t: 3,
          show: 36,
          pets: [
            15,
            15,
            15,
            36,
            36,
            36
          ]
        },
        {
          t: 4,
          show: 51,
          pets: [
            15,
            15,
            36,
            51,
            39,
            39
          ]
        }
      ],
      bonus: "",
      team: true
    },
    fbgrassmaze_team: {
      name: "\u8349\u539F\u8FF7\u5BAB",
      commend: 15e3,
      zone: 3,
      fb: 0,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 142,
          pets: [
            142,
            142,
            142,
            142,
            142,
            142
          ]
        },
        {
          t: 2,
          show: 157,
          pets: [
            157,
            157,
            157,
            142,
            142,
            142
          ]
        },
        {
          t: 3,
          show: 154,
          pets: [
            154,
            154,
            154,
            154,
            154,
            154
          ]
        },
        {
          t: 4,
          show: 163,
          pets: [
            157,
            157,
            157,
            163,
            163,
            163
          ]
        }
      ],
      bonus: "",
      team: true
    },
    shandianyiji_team: {
      name: "\u95EA\u7535\u9057\u8FF9",
      commend: 18e3,
      zone: 4,
      fb: 0,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 124,
          pets: [
            124,
            124,
            124,
            124,
            124,
            124
          ]
        },
        {
          t: 2,
          show: 319,
          pets: [
            319,
            319,
            319,
            124,
            124,
            124
          ]
        },
        {
          t: 3,
          show: 127,
          pets: [
            127,
            127,
            127,
            127,
            127,
            127
          ]
        },
        {
          t: 4,
          show: 333,
          pets: [
            127,
            127,
            333,
            333,
            124,
            124
          ]
        }
      ],
      bonus: "",
      team: true
    },
    jinghuashuiyue_team: {
      name: "\u955C\u82B1\u6C34\u6708",
      commend: 21e3,
      zone: 5,
      fb: 0,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 364,
          pets: [
            364,
            364,
            364,
            364,
            364,
            364
          ]
        },
        {
          t: 2,
          show: 362,
          pets: [
            362,
            362,
            362,
            362,
            362,
            362
          ]
        },
        {
          t: 3,
          show: 364,
          pets: [
            364,
            364,
            364,
            362,
            362,
            362
          ]
        },
        {
          t: 4,
          show: 425,
          pets: [
            364,
            364,
            425,
            425,
            362,
            362
          ]
        }
      ],
      bonus: "",
      team: true
    },
    chiyanrongdong_team: {
      name: "\u70BD\u7130\u7194\u6D1E",
      commend: 24e3,
      zone: 6,
      fb: 0,
      boss: false,
      show: 0,
      fights: [
        {
          t: 1,
          show: 103,
          pets: [
            103,
            103,
            103,
            103,
            103,
            103
          ]
        },
        {
          t: 2,
          show: 115,
          pets: [
            115,
            115,
            115,
            115,
            115,
            115
          ]
        },
        {
          t: 3,
          show: 115,
          pets: [
            115,
            115,
            115,
            103,
            103,
            103
          ]
        },
        {
          t: 4,
          show: 428,
          pets: [
            115,
            428,
            115,
            428,
            103,
            103
          ]
        }
      ],
      bonus: "",
      team: true
    }
  };

  // server/src/game/sfs2014/petfb.ts
  var DUNGEONS = new Map(
    Object.values(petfb2014_default).filter((d) => !d.team && d.commend > 0 && d.fights.every((f) => f.pets.length)).map((d) => [`${d.zone}:${d.fb}`, d])
  );
  var ZONES = 6;
  var FIGHTS_A_DAY = 3;
  var SWEEPS_A_DAY = 9;
  var DIAMOND5 = 2;
  var FIGHT_PRICE = 5;
  function fbOf(p, now) {
    const r = p.record.petfb ??= { passed: {}, day: "", fights: {}, sweeps: 0, bought: 0 };
    const day = chinaDay2(now);
    if (r.day !== day) Object.assign(r, { day, fights: {}, sweeps: 0, bought: 0 });
    return r;
  }
  function dungeonLevel(d, boss = false) {
    return Math.max(5, Math.min(100, Math.round(d.commend / 40))) + (boss ? 3 : 0);
  }
  function isOpen(r, zone, fb) {
    return fb === 1 || `${zone}:${fb - 1}` in r.passed;
  }
  function fbInfo(r) {
    const ft = [];
    for (let z = 1; z <= ZONES; z++) for (let f = 1; f <= 4; f++) ft.push(r.fights[`${z}:${f}`] ?? 0);
    return {
      i: Object.entries(r.passed).map(([k, s]) => `${k}:${s}`).join(","),
      aft: r.sweeps,
      iaft: 0,
      ift: r.bought,
      ft
    };
  }
  function prizeList(bonus) {
    return bonus.split("#").filter(Boolean).map((x) => x.split(":").map(Number)).filter((x) => x.length === 3 && x.every(Number.isFinite));
  }
  function installPetFb(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u526F\u672C`);
    const keyOf = (q) => `${Number(q.zi) || 0}:${Number(q.fi) || 0}`;
    w.on("FbExtension.15_1", (s, p) => send(s, "15_1", { i: fbInfo(fbOf(p, w.now())) }));
    w.on("TeamExtension.95_1_1", (s) => send(s, "95_1_1", { info: [] }));
    w.on("FbExtension.15_2", async (s, p, params) => {
      const q = params ?? {};
      const r = fbOf(p, w.now());
      const key2 = keyOf(q);
      const d = DUNGEONS.get(key2);
      if (!d) return send(s, "15_2", { res: -2 });
      if (!isOpen(r, d.zone, d.fb)) return send(s, "15_2", { res: -3 });
      if ((r.fights[key2] ?? 0) >= FIGHTS_A_DAY) return send(s, "15_2", { res: -5 });
      r.fights[key2] = (r.fights[key2] ?? 0) + 1;
      r.at = { key: key2, lost: 0, beaten: [] };
      await w.save(p);
      send(s, "15_2", { res: 1 });
    });
    w.on("FbExtension.15_3", async (s, p, params) => {
      const q = params ?? {};
      const r = fbOf(p, w.now());
      const at = r.at;
      const d = at && DUNGEONS.get(at.key);
      const team = d?.fights.find((f) => f.t === (Number(q.t) || 0));
      if (!at || !d || !team) return send(s, "15_3", { res: -2 });
      const lvl = dungeonLevel(d);
      const foe = team.pets.map((id) => ({ id, lvl: d.boss && id === d.show ? dungeonLevel(d, true) : lvl }));
      const me = sideOfPlayer(p);
      const { br, win } = fight(me, { name: d.name, nick: d.name, npc: true, pets: foe }, 1, sceneOf(p));
      const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
      const out = { res: 1, br };
      if (win === 0) {
        br["1er"] = gainExp(p, fought, expFor(foe));
        if (!at.beaten.includes(team.t)) at.beaten.push(team.t);
        if (d.fights.every((f) => at.beaten.includes(f.t))) {
          const score = at.lost === 0 ? 3 : at.lost === 1 ? 2 : 1;
          r.passed[at.key] = Math.max(r.passed[at.key] ?? 0, score);
          const prize = prizeList(d.bonus);
          if (prize.length) change(s, p, prize, Number(q.c) || 0);
          const gain = d.fights.reduce((n, f) => n + expFor(f.pets.map((id) => ({ id, lvl }))), 0);
          Object.assign(out, {
            p: 1,
            prize: d.bonus,
            s: [Math.max(10, 50 - at.lost * 15), Math.max(10, 45 - at.lost * 15), score],
            passExp: fought.map((id) => ({ id, ge: gain }))
          });
          r.at = void 0;
        }
      } else at.lost += 1;
      s.note(`\u526F\u672C: ${p.name} in ${d.name}, team ${team.t} (lv ${lvl}): ${win === 0 ? "won" : "lost"}`);
      send(s, "15_3", out);
      if (win === 0) s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
      await w.save(p);
    });
    w.on("FbExtension.15_4", async (s, p) => {
      fbOf(p, w.now()).at = void 0;
      await w.save(p);
      send(s, "15_4", { res: 1 });
    });
    w.on("FbExtension.15_7", async (s, p, params) => {
      const q = params ?? {};
      const r = fbOf(p, w.now());
      const key2 = keyOf(q);
      const d = DUNGEONS.get(key2);
      if (!d || !(key2 in r.passed)) return send(s, "15_7", { res: -3 });
      const times = Math.max(1, Math.min(Number(q.fr) || 1, SWEEPS_A_DAY - r.sweeps, FIGHTS_A_DAY - (r.fights[key2] ?? 0)));
      if (times <= 0 || r.sweeps >= SWEEPS_A_DAY || (r.fights[key2] ?? 0) >= FIGHTS_A_DAY) return send(s, "15_7", { res: -5 });
      r.sweeps += times;
      r.fights[key2] = (r.fights[key2] ?? 0) + times;
      const lvl = dungeonLevel(d);
      const gain = times * d.fights.reduce((n, f) => n + expFor(f.pets.map((id) => ({ id, lvl }))), 0);
      const fought = sideOfPlayer(p).pets.map((x) => x.uid ?? 0).filter(Boolean);
      gainExp(p, fought, gain);
      const prize = prizeList(d.bonus).map(([t, id, n]) => [t, id, n * times]);
      if (prize.length) change(s, p, prize, Number(q.c) || 0);
      send(s, "15_7", { res: 1, passExp: fought.map((id) => ({ id, ge: gain })), g: prize.map((x) => x.join(":")).join("#") });
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
      await w.save(p);
    });
    w.on("FbExtension.15_8", (s) => send(s, "15_8", { res: 1 }));
    w.on("FbExtension.15_9", async (s, p, params) => {
      const q = params ?? {};
      const r = fbOf(p, w.now());
      const key2 = keyOf(q);
      if (!DUNGEONS.has(key2)) return send(s, "15_9", { res: -2 });
      if (amountOf(p, MONEY, DIAMOND5) < FIGHT_PRICE) return send(s, "15_9", { res: 32 });
      change(s, p, [[MONEY, DIAMOND5, -FIGHT_PRICE]], 0);
      r.fights[key2] = Math.max(0, (r.fights[key2] ?? 0) - 1);
      r.bought += 1;
      await w.save(p);
      send(s, "15_9", { res: 1 });
    });
  }

  // server/src/game/sfs2014/house.ts
  var STARTING_FURNITURE = [1, 4, 5, 6, 7, 8, 9];
  var STARTING_PLACED = [
    { f: 8, fi: 1, x: 0, y: 0, a: 0, ed: "" },
    { f: 9, fi: 1, x: 0, y: 0, a: 0, ed: "" }
  ];
  var STARTING_STANDING = [
    { f: 5, fi: 1, x: 600, y: 262, a: 0, ed: "" },
    { f: 6, fi: 1, x: 790, y: 262, a: 0, ed: "" }
  ];
  function houseOf(p) {
    let h = p.record.house;
    if (!h || !h.rooms) {
      h = { h: Number(h?.h) || 1, rooms: { "1": {} } };
      for (const x of STARTING_PLACED) h.rooms["1"][`${x.f}_${x.fi}`] = { ...x };
      const owned = ownedOf(p);
      owned[FURNITURE] ??= {};
      for (const f of STARTING_FURNITURE) owned[FURNITURE][f] = Math.max(owned[FURNITURE][f] ?? 0, 1);
      p.record.house = h;
    }
    if (!h.placed2014) {
      h.placed2014 = true;
      const room = h.rooms["1"] ??= {};
      const placedAnywhere = (f) => Object.values(h.rooms).some((r) => Object.values(r).some((x) => x.f === f));
      for (const x of STARTING_STANDING) if (!placedAnywhere(x.f)) room[`${x.f}_${x.fi}`] = { ...x };
    }
    return h;
  }
  function installHouse(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
    w.on("HouseExtension.26_1_1", async (s, p, params) => {
      const owner = String(params?.un ?? p.name);
      const fresh = !p.record.house || !p.record.house.rooms;
      const h = houseOf(p);
      send(s, "26_1_1", { r: 1, uh: { h: h.h, mi: 0, un: owner }, nnc: "" });
      if (fresh) await w.save(p);
    });
    w.on("HouseExtension.26_4", (s) => send(s, "26_4", { rb: 0 }));
    w.on("HouseExtension.26_1_2", (s, p, params) => {
      const room = String(params.r ?? 1);
      const placed = Object.values(houseOf(p).rooms[room] ?? {});
      send(s, "26_1_2", { r: 1, hf: placed });
    });
    w.on("HouseExtension.26_1_3", async (s, p, params) => {
      const q = params ?? {};
      const room = String(q.r ?? 1);
      const h = houseOf(p);
      const placed = h.rooms[room] ??= {};
      for (const c of Array.isArray(q.c) ? q.c : []) {
        const k = `${Number(c.f)}_${Number(c.fi)}`;
        const o = Number(c.o);
        if (o === 3 || o === 4) delete placed[k];
        else if (o === 1 || o === 2) placed[k] = { f: Number(c.f), fi: Number(c.fi), x: Number(c.x) || 0, y: Number(c.y) || 0, a: Number(c.a) || 0, ed: c.ed ?? "" };
      }
      send(s, "26_1_3", { r: 1 });
      await w.save(p);
    });
    w.on("HouseExtension.26_1_4", async (s, p, params) => {
      const id = Number(params.h) || 1;
      const h = houseOf(p);
      if ((ownedOf(p)[FURNITURE]?.[id] ?? 0) <= 0) {
        send(s, "26_1_4", { r: 0 });
        return;
      }
      h.h = id;
      send(s, "26_1_4", { r: 1, newHouseId: id });
      await w.save(p);
    });
    w.on("HouseExtension.26_1_5", (s) => send(s, "26_1_5", { r: 1 }));
    w.on("HouseExtension.26_1", (s) => send(s, "26_1", { c: 0, tc: 3, cc: 0, info: [] }));
    w.on("HouseExtension.26_2", (s) => send(s, "26_2", { r: 1 }));
    w.on("HouseExtension.26_3", (s) => send(s, "26_3", { r: [] }));
  }

  // server/src/game/sfs2014/gather.ts
  var GATHER_POINTS = {
    1: 109,
    2: 109,
    3: 109,
    4: 108,
    5: 108,
    6: 108,
    7: 110,
    8: 110,
    9: 110,
    13: 184,
    14: 184,
    15: 185,
    16: 185,
    17: 186,
    18: 186,
    24: 352,
    25: 352,
    26: 298,
    30: 681
  };
  var GATHERS_A_DAY = 5;
  function chinaDate4(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function gatheredOf(p, now) {
    const acts = p.record.acts ??= {};
    let g = acts.gather;
    const day = chinaDate4(now);
    if (!g || g.day !== day) {
      g = { day, used: {} };
      acts.gather = g;
    }
    return g;
  }
  function left(g) {
    return Object.keys(GATHER_POINTS).map((id) => ({ i: Number(id), n: Math.max(0, GATHERS_A_DAY - (g.used[id] ?? 0)) }));
  }
  function installGather(w) {
    w.on("MaterialExtension.3_4_0", (s, p) => {
      s.sendBytes(S.ext({ _cmd: "3_4_0", l: left(gatheredOf(p, w.now())) }), "3_4_0");
    });
    w.on("MaterialExtension.3_4_2", async (s, p, params) => {
      const q = params ?? {};
      const id = Number(q.id) || 0;
      const item = GATHER_POINTS[id];
      const reply = (r) => s.sendBytes(S.ext({ _cmd: "3_4_2", r, id }), "3_4_2");
      if (!item) return reply(16);
      const g = gatheredOf(p, w.now());
      if ((g.used[String(id)] ?? 0) >= GATHERS_A_DAY) return reply(14);
      g.used[String(id)] = (g.used[String(id)] ?? 0) + 1;
      change(s, p, [[ITEM, item, 1]], Number(q.c) || 0);
      await w.save(p);
      reply(1);
    });
  }

  // server/src/game/sfs2014/legenddragon.ts
  var DIAMOND6 = 2;
  var PET_ID = 1178;
  var COST = [88, 148, 108, 108, 108];
  var BUY_PET_COST = 328;
  var RELOTTERY_COST = 12;
  var BUY_TIMES_COST = 10;
  var MAX_TIMES = 12;
  var SHUI = 2;
  var TU = 4;
  var RANGES = [[2, 8], [8, 20], [10, 30], [20, 55], [55, 60]];
  var LEVEL = [60, 60, 65, 65, 70];
  function chinaDate5(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function dragonOf(p, now) {
    const acts = p.record.acts ??= {};
    const r = acts.legenddragon ??= { gp: false, st: [false, false, false, false, false], bt: 0, ft: 0, day: "", range: 0 };
    if (r.day !== chinaDate5(now)) {
      r.day = chinaDate5(now);
      r.ft = 0;
    }
    return r;
  }
  function info(r) {
    const [hpMin, hpMax] = RANGES[r.range] ?? RANGES[0];
    return { gp: r.gp, st: r.st, bt: r.bt, ft: r.ft, hpMin, hpMax };
  }
  function installLegendDragon(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u4F20\u5947\u771F\u9F99`);
    const pay2 = (s, p, n) => {
      if (amountOf(p, MONEY, DIAMOND6) < n) return false;
      change(s, p, [[MONEY, DIAMOND6, -n]], 0);
      return true;
    };
    const getPet = (s, p, r, set) => {
      if (r.gp) return;
      r.gp = true;
      if (givePet(s, p, PET_ID, 1)) announce(s, [[TYPE_PET, PET_ID, 1]], set);
    };
    const allPassed = (r) => r.st.every(Boolean);
    w.on("ActivityExtension.37_229_0", (s, p) => {
      send(s, "37_229_0", { ao: info(dragonOf(p, w.now())) });
    });
    w.on("ActivityExtension.37_229_1", async (s, p, params) => {
      const q = params ?? {};
      const bi = Math.max(0, Math.min(4, Number(q.bi) || 0));
      const set = Number(q.ci) || 0;
      const r = dragonOf(p, w.now());
      if (r.ft >= MAX_TIMES) return send(s, "37_229_1", { r: 0 });
      r.ft += 1;
      const { bag } = bagAndWarehouse(p);
      const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) };
      const foe = { name: "\u4F20\u5947\u771F\u9F99", nick: "\u4F20\u5947\u771F\u9F99", npc: true, pets: [{ id: PET_ID, lvl: LEVEL[bi] }] };
      const { br, win } = fight(me, foe, 1, p.room?.name ?? "business");
      const rl = br.fr[0]?.rl ?? [];
      const rounds = rl.length ? rl[rl.length - 1].pr : 0;
      const body = { br };
      let iw = win === 0;
      if (bi === SHUI) {
        const [lo, hi] = RANGES[r.range] ?? RANGES[0];
        const dhp = iw ? (lo + Math.random() * (hi - lo)) * 1e4 : hi * 1e4 + 1 + Math.random() * 5e4;
        body.dhp = Math.round(dhp);
        if (iw) r.bt += 1;
        r.range = Math.floor(Math.random() * RANGES.length);
        const [hpMin, hpMax] = RANGES[r.range];
        Object.assign(body, { hpMin, hpMax });
        if (r.bt >= 3) r.st[SHUI] = true;
      } else {
        if (bi === TU) {
          iw = iw || rounds >= 6;
          body.rd = Math.max(rounds, iw ? 7 : 1);
        }
        if (iw) r.st[bi] = true;
      }
      body.iw = iw;
      if (allPassed(r)) getPet(s, p, r, set);
      await w.save(p);
      send(s, "37_229_1", body);
    });
    w.on("ActivityExtension.37_229_2", async (s, p, params) => {
      const r = dragonOf(p, w.now());
      if (r.gp) return send(s, "37_229_2", { r: 0 });
      if (!pay2(s, p, BUY_PET_COST)) return send(s, "37_229_2", { r: 32 });
      r.st = [true, true, true, true, true];
      getPet(s, p, r, Number(params?.ci) || 0);
      await w.save(p);
      send(s, "37_229_2", {});
    });
    w.on("ActivityExtension.37_229_3", async (s, p, params) => {
      const q = params ?? {};
      const bi = Math.max(0, Math.min(4, Number(q.bi) || 0));
      const r = dragonOf(p, w.now());
      if (r.st[bi]) return send(s, "37_229_3", {});
      if (!pay2(s, p, COST[bi])) return send(s, "37_229_3", { r: 32 });
      r.st[bi] = true;
      if (bi === SHUI) r.bt = Math.max(r.bt, 3);
      if (allPassed(r)) getPet(s, p, r, Number(q.ci) || 0);
      await w.save(p);
      send(s, "37_229_3", {});
    });
    w.on("ActivityExtension.37_229_4", async (s, p) => {
      const r = dragonOf(p, w.now());
      if (!pay2(s, p, RELOTTERY_COST)) return send(s, "37_229_4", { r: 32 });
      r.range = Math.floor(Math.random() * RANGES.length);
      await w.save(p);
      const [hpMin, hpMax] = RANGES[r.range];
      send(s, "37_229_4", { hpMin, hpMax });
    });
    w.on("ActivityExtension.37_229_5", async (s, p) => {
      const r = dragonOf(p, w.now());
      if (!pay2(s, p, BUY_TIMES_COST)) return send(s, "37_229_5", { r: 32 });
      r.ft = Math.max(0, r.ft - 1);
      await w.save(p);
      send(s, "37_229_5", {});
    });
  }

  // server/src/game/sfs2014/spaces.ts
  var DIAMOND7 = 2;
  var BIG_EXP_FRUIT2 = 6;
  var SUPER_EXP_FRUIT3 = 7;
  var MINUTE = 6e4;
  var CD = 10 * MINUTE;
  var LEVEL_CAP = 80;
  function chinaDate6(ms) {
    return new Date(ms + 8 * 36e5).toISOString().slice(0, 10);
  }
  function spacesOf(p, now) {
    const acts = p.record.acts ??= {};
    const r = acts.spaces ??= {
      day: "",
      sgy: { cp: false, pc: 0, lc: 0, lcd: 0, gcd: 0 },
      sw: { uc: 0, sc: 0, cd: 0, hs: false, hd: false, on: false },
      jlr: { uc: 0, il: 0, ip: false, on: false },
      ice: { gc: 0, cd: 0, luc: 0, cp: 0, cpLv: 0, out: false, on: false },
      sc: { slots: [0, 0, 0, 0], p: 0, vbf: false, ssf: false, swf: false, da: 0, dd: 0, hd: false, hg: false }
    };
    const day = chinaDate6(now);
    if (r.day !== day) {
      r.day = day;
      Object.assign(r.sgy, { pc: 0, lc: 0 });
      Object.assign(r.sw, { uc: 0, hs: false, hd: false, on: false });
      Object.assign(r.jlr, { uc: 0, il: 0, on: false });
      Object.assign(r.ice, { gc: 0, luc: 0, on: false });
      r.sc.hd = false;
    }
    return r;
  }
  function cdPrice(until, now) {
    const left3 = Math.max(0, until - now);
    return Math.ceil(left3 / 1e3 / 60 / 3) * 2;
  }
  function has(p, list) {
    return list.every(([t, i, n]) => amountOf(p, t, i) >= n);
  }
  function take(list) {
    return list.map(([t, i, n]) => [t, i, -n]);
  }
  function petOf(p, uid, races) {
    return bagOf(p).find((x) => x.uid === uid && races.includes(x.id));
  }
  function followOf(p, races) {
    return petOf(p, Number(p.record.followPet ?? 0), races);
  }
  function giveEgg(s, p, egg, set) {
    const race = eggPet(egg);
    if (race && givePet(s, p, race, 1)) announce(s, [[TYPE_PET, race, 1]], set);
  }
  function catchFight(s, p, race, name) {
    const me = sideOfPlayer(p);
    const wild = { id: race, lvl: 1 };
    const { br, win } = fight(me, { name, nick: name, npc: true, pets: [wild] }, 100, p.room?.name ?? "lostland");
    const won = win === 0;
    if (won) {
      const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
      br["1er"] = gainExp(p, fought, expFor([wild]));
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
      if (useBall(s, p)) sureCatch(p, br, wild);
    }
    return { br, won };
  }
  var SGY_ITEMS = [389, 390, 388];
  var SGY_RACES = [762, 763];
  var SGY_GOT = [50, 40, 40];
  var SGY_LEVEL = [100, 80, 80];
  var SGY_GIFT = [[20, 20, 15], [60, 50, 50], [110, 90, 90], [160, 150, 150]];
  var SGY_GAMES = 5;
  var SGY_LEVEL_UPS = 2;
  var SGY_LEVEL_STEP = 5;
  var MAX_GIFT = 4;
  var GAME_MOST = 30;
  var items = (ids, ns) => ids.map((id, k) => [ITEM, id, ns[k]]);
  function installShengGuangYu(w, send, pay2) {
    const ext = (cmd, h) => w.on(`ActivityExtension.37_75_${cmd}`, h);
    const info2 = (r) => ({ cp: r.cp, pc: r.pc, lc: r.lc, lcd: r.lcd, gcd: r.gcd });
    ext("1", (s, p) => send(s, "37_75_1", { info: info2(spacesOf(p, w.now().getTime()).sgy) }));
    ext("2", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sgy;
      if (!r.cp) {
        const need = items(SGY_ITEMS, SGY_GOT);
        if (!has(p, need)) return send(s, "37_75_2", { r: 23 });
        change(s, p, take(need));
        r.cp = true;
        await w.save(p);
      }
      send(s, "37_75_2", { r: 1 });
    });
    ext("3", async (s, p, params) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).sgy;
      const pet = petOf(p, Number(params?.pi) || 0, SGY_RACES);
      const need = items(SGY_ITEMS, SGY_LEVEL);
      if (!pet) return send(s, "37_75_3", { r: 35 });
      if (pet.lvl >= LEVEL_CAP) return send(s, "37_75_3", { r: 36 });
      if (r.lc >= SGY_LEVEL_UPS) return send(s, "37_75_3", { r: 14 });
      if (now < r.lcd) return send(s, "37_75_3", { r: 24 });
      if (!has(p, need)) return send(s, "37_75_3", { r: 23 });
      change(s, p, take(need));
      raiseLevels(s, p, pet.uid, SGY_LEVEL_STEP, LEVEL_CAP);
      r.lc += 1;
      if (r.lc < SGY_LEVEL_UPS) r.lcd = now + CD;
      await w.save(p);
      send(s, "37_75_3", { r: 1 });
    });
    ext("4", async (s, p, params) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).sgy;
      const pet = petOf(p, Number(params?.pi) || 0, SGY_RACES);
      if (!pet) return send(s, "37_75_4", { r: 35 });
      const gift = pet.gt ?? 0;
      if (gift >= MAX_GIFT) return send(s, "37_75_4", { r: 37 });
      if (now < r.gcd) return send(s, "37_75_4", { r: 24 });
      const need = items(SGY_ITEMS, SGY_GIFT[gift]);
      if (!has(p, need)) return send(s, "37_75_4", { r: 23 });
      change(s, p, take(need));
      pet.gt = gift + 1;
      if (pet.gt < MAX_GIFT) r.gcd = now + CD;
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 \u5929\u8D4B");
      await w.save(p);
      send(s, "37_75_4", { r: 1 });
    });
    ext("5", async (s, p, params) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).sgy;
      const level = Boolean(params?.lcd);
      const until = level ? r.lcd : r.gcd;
      if (now < until && !pay2(s, p, cdPrice(until, now))) return send(s, "37_75_5", { r: 32 });
      if (level) r.lcd = 0;
      else r.gcd = 0;
      await w.save(p);
      send(s, "37_75_5", { r: 1 });
    });
    ext("6", async (s, p, params) => {
      const q = params ?? {};
      const r = spacesOf(p, w.now().getTime()).sgy;
      if (r.pc >= SGY_GAMES) return send(s, "37_75_6", { r: 14 });
      const got = [q.m1, q.m2, q.m3].map((x) => Math.max(0, Math.min(GAME_MOST, Math.floor(Number(x) || 0))));
      r.pc += 1;
      const gives = items(SGY_ITEMS, got).filter(([, , n]) => n > 0);
      if (gives.length) change(s, p, gives, Number(q.ci) || 0);
      await w.save(p);
      send(s, "37_75_6", { r: 1 });
    });
    ext("7", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sgy;
      if (!pay2(s, p, 8)) return send(s, "37_75_7", { r: 32 });
      r.pc = Math.max(0, r.pc - 1);
      await w.save(p);
      send(s, "37_75_7", { r: 1 });
    });
    ext("8", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sgy;
      if (!r.cp) return send(s, "37_75_8", { r: 35 });
      r.cp = false;
      const { br } = catchFight(s, p, 762, "\u5149\u7FBD");
      await w.save(p);
      send(s, "37_75_8", { r: 1, br });
    });
  }
  var SW_RACES = [770, 771];
  var SW_TRIALS = 5;
  var SW_STEPS = 5;
  var SW_EGG = 155;
  var SW_STEP_REWARDS = [[MONEY, JIN_BI, 300], [ITEM, SUPER_EXP_FRUIT3, 2], [ITEM, BIG_EXP_FRUIT2, 4], [MONEY, JIN_BI, 500]];
  var SW_TRAINING = [{ score: 30, level: 3, cost: 1 }, { score: 50, level: 5, cost: 2 }, { score: 80, level: 8, cost: 3 }, { score: 100, level: 10, cost: 3 }];
  function swLevels(score) {
    for (let k = SW_TRAINING.length - 1; k >= 0; k--) if (score >= SW_TRAINING[k].score) return SW_TRAINING[k].level;
    return 0;
  }
  function installShadowWing(w, send, pay2) {
    const ext = (cmd, h) => w.on(`ActivityExtension.37_76_${cmd}`, h);
    ext("1", (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sw;
      send(s, "37_76_1", { i: { gi: { uc: r.uc, sc: r.sc, cd: r.cd }, lui: { hs: r.hs, hd: r.hd } } });
    });
    ext("2", async (s, p) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).sw;
      if (r.uc >= SW_TRIALS) return send(s, "37_76_2", { r: -1 });
      if (now < r.cd) return send(s, "37_76_2", { r: -2 });
      r.uc += 1;
      r.on = true;
      await w.save(p);
      send(s, "37_76_2", { r: 1 });
    });
    ext("3", async (s, p, params) => {
      const q = params ?? {};
      const now = w.now().getTime();
      const r = spacesOf(p, now).sw;
      if (!r.on) return send(s, "37_76_3", { r: -3 });
      r.on = false;
      const set = Number(q.ci) || 0;
      if (q.is === true || q.is === "true" || q.is === 1) {
        r.sc = r.sc <= 0 ? 1 : r.sc + 1;
        if (r.sc >= SW_STEPS) {
          r.sc = -1;
          giveEgg(s, p, SW_EGG, set);
        } else change(s, p, [SW_STEP_REWARDS[r.sc - 1]], set);
      }
      if (r.uc < SW_TRIALS) r.cd = now + CD;
      await w.save(p);
      send(s, "37_76_3", { r: 1 });
    });
    ext("4", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sw;
      if (!pay2(s, p, 10)) return send(s, "37_76_4", { r: 32 });
      r.uc = Math.max(0, r.uc - 1);
      r.cd = 0;
      await w.save(p);
      send(s, "37_76_4", { r: 1 });
    });
    ext("5", async (s, p) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).sw;
      if (now < r.cd && !pay2(s, p, cdPrice(r.cd, now))) return send(s, "37_76_5", { r: 32 });
      r.cd = 0;
      await w.save(p);
      send(s, "37_76_5", { r: 1 });
    });
    ext("6", async (s, p, params) => {
      const n = Math.max(0, Math.floor(Number(params?.n) || 0));
      if (!n || !pay2(s, p, n)) return send(s, "37_76_6", { r: 32 });
      await w.save(p);
      send(s, "37_76_6", { r: 1 });
    });
    ext("7", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sw;
      if (r.hs || r.hd) return send(s, "37_76_7", { r: -1 });
      if (!Number(p.record.followPet ?? 0)) return send(s, "37_76_7", { r: -9 });
      const pet = followOf(p, SW_RACES);
      if (!pet) return send(s, "37_76_7", { r: -10 });
      if (pet.lvl >= LEVEL_CAP) return send(s, "37_76_7", { r: -11 });
      r.hs = true;
      await w.save(p);
      send(s, "37_76_7", { r: 1 });
    });
    ext("8", async (s, p, params) => {
      const r = spacesOf(p, w.now().getTime()).sw;
      if (!r.hs) return send(s, "37_76_8", { r: -3 });
      r.hs = false;
      r.hd = true;
      const pet = followOf(p, SW_RACES);
      const result = pet ? raiseLevels(s, p, pet.uid, swLevels(Number(params?.c) || 0), LEVEL_CAP) : void 0;
      await w.save(p);
      send(s, "37_76_8", { r: 1, rge: Boolean(result), pi: result ? [result] : [] });
    });
    ext("9", async (s, p, params) => {
      const id = Math.floor(Number(params?.id) || 0);
      const cost = SW_TRAINING[Math.max(0, Math.min(SW_TRAINING.length - 1, id - 1))].cost;
      if (!pay2(s, p, cost)) return send(s, "37_76_9", { r: 32 });
      await w.save(p);
      send(s, "37_76_9", { r: 1 });
    });
  }
  var JLR_ITEM = 398;
  var JLR_RACES = [781, 782];
  var JLR_GAMES = 5;
  var JLR_OPEN = 4;
  var JLR_DAILY_LEVELS = 10;
  function installJiLeiRen(w, send, pay2) {
    const ext = (cmd, h) => w.on(`ActivityExtension.37_80_${cmd}`, h);
    ext("1", (s, p) => {
      const r = spacesOf(p, w.now().getTime()).jlr;
      send(s, "37_80_1", { uc: r.uc, il: r.il, ip: r.ip });
    });
    ext("2", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).jlr;
      if (r.uc >= JLR_GAMES) return send(s, "37_80_2", { r: -1 });
      r.uc += 1;
      r.on = true;
      await w.save(p);
      send(s, "37_80_2", { r: 1 });
    });
    ext("3", async (s, p, params) => {
      const q = params ?? {};
      const r = spacesOf(p, w.now().getTime()).jlr;
      if (!r.on) return send(s, "37_80_3", { r: -2 });
      r.on = false;
      const n = Math.max(0, Math.min(GAME_MOST, Math.floor(Number(q.n) || 0)));
      if (n) change(s, p, [[ITEM, JLR_ITEM, n]], Number(q.ci) || 0);
      await w.save(p);
      send(s, "37_80_3", { r: 1 });
    });
    ext("4", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).jlr;
      if (!pay2(s, p, 4)) return send(s, "37_80_4", { r: 32 });
      r.uc = Math.max(0, r.uc - 1);
      await w.save(p);
      send(s, "37_80_4", { r: 1 });
    });
    ext("5", (s) => send(s, "37_80_5", { r: 1 }));
    ext("6", async (s, p, params) => {
      const r = spacesOf(p, w.now().getTime()).jlr;
      const set = Number(params?.ci) || 0;
      if (amountOf(p, ITEM, JLR_ITEM) < JLR_OPEN) return send(s, "37_80_6", { r: -10 });
      change(s, p, [[ITEM, JLR_ITEM, -JLR_OPEN]]);
      const i = r.ip ? 1 + Math.floor(Math.random() * 2) : 1 + Math.floor(Math.random() * 3);
      if (i === 1) change(s, p, [[ITEM, BIG_EXP_FRUIT2, 2]], set);
      else if (i === 2) change(s, p, [[MONEY, JIN_BI, 200]], set);
      else r.ip = true;
      await w.save(p);
      send(s, "37_80_6", { r: 1, i, ip: r.ip });
    });
    ext("7", async (s, p, params) => {
      const q = params ?? {};
      const r = spacesOf(p, w.now().getTime()).jlr;
      const pet = petOf(p, Number(q.pi) || 0, JLR_RACES);
      if (!pet) return send(s, "37_80_7", { r: -6 });
      const n = Math.min(Math.floor(Number(q.n) || 0), amountOf(p, ITEM, JLR_ITEM), JLR_DAILY_LEVELS - r.il, LEVEL_CAP - pet.lvl);
      if (pet.lvl >= LEVEL_CAP || r.il >= JLR_DAILY_LEVELS) return send(s, "37_80_7", { r: -7 });
      if (n <= 0) return send(s, "37_80_7", { r: -10 });
      change(s, p, [[ITEM, JLR_ITEM, -n]], Number(q.ci) || 0);
      r.il += n;
      const result = raiseLevels(s, p, pet.uid, n, LEVEL_CAP);
      await w.save(p);
      send(s, "37_80_7", { r: 1, i: result ? [result] : [] });
    });
    ext("8", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).jlr;
      if (!r.ip) return send(s, "37_80_8", { r: -2 });
      const { br, won } = catchFight(s, p, 781, "\u96F7\u5203");
      if (won) r.ip = false;
      await w.save(p);
      send(s, "37_80_8", { r: 1, br });
    });
  }
  var ICE_ITEM = 399;
  var ICE_RACES = [793, 794];
  var ICE_GAMES = 7;
  var ICE_TURN = 10;
  var ICE_FULL = 12;
  var ICE_LEVEL_TURN = 35;
  var ICE_LEVEL_MOST = 10;
  var ICE_GIFT = [10, 30, 50, 80];
  var FURTURESPACE = 183;
  function installIceShield(w, send, pay2) {
    const ext = (cmd, h) => w.on(`ActivityExtension.37_81_${cmd}`, h);
    ext("1", (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      send(s, "37_81_1", { inf: { hdgc: r.gc, cd: r.cd, hluc: r.luc, cp: r.cp, cp_lv: r.cpLv } });
    });
    ext("2", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (r.gc >= ICE_GAMES) return send(s, "37_81_2", { r: -1 });
      r.gc += 1;
      r.on = true;
      await w.save(p);
      send(s, "37_81_2", { r: 1 });
    });
    ext("3", async (s, p, params) => {
      const q = params ?? {};
      const r = spacesOf(p, w.now().getTime()).ice;
      if (!r.on) return send(s, "37_81_3", { r: -2 });
      r.on = false;
      const n = Math.max(0, Math.min(GAME_MOST, Math.floor(Number(q.gc) || 0)));
      if (n) change(s, p, [[ITEM, ICE_ITEM, n]], Number(q.ci) || 0);
      await w.save(p);
      send(s, "37_81_3", { r: 1 });
    });
    ext("4", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (!pay2(s, p, 5)) return send(s, "37_81_4", { r: -6 });
      r.gc = Math.max(0, r.gc - 1);
      await w.save(p);
      send(s, "37_81_4", { r: 1 });
    });
    ext("5", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (r.cp >= ICE_FULL) return send(s, "37_81_5", { r: -7 });
      if (amountOf(p, ITEM, ICE_ITEM) < ICE_TURN) return send(s, "37_81_5", { r: -8 });
      change(s, p, [[ITEM, ICE_ITEM, -ICE_TURN]]);
      const incP = Math.min(ICE_FULL - r.cp, 1 + Math.floor(Math.random() * 3));
      r.cp += incP;
      await w.save(p);
      send(s, "37_81_5", { r: 1, incP });
    });
    ext("6", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (r.cp < ICE_FULL) return send(s, "37_81_6", { r: -18 });
      r.cp = 0;
      r.out = true;
      await w.save(p);
      send(s, "37_81_6", { r: 1 });
    });
    onWildFight(FURTURESPACE, 3, async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (!r.out) return void s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br: { "2r": "\u51B0\u7532\u8FD8\u6CA1\u6709\u51FA\u73B0" } }), "2_3_0 none");
      const { br, won } = catchFight(s, p, 793, "\u51B0\u7532");
      if (won) r.out = false;
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br }), "2_3_0 \u51B0\u7532");
    });
    ext("7", async (s, p, params) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      const pet = petOf(p, Number(params?.pi) || 0, ICE_RACES);
      if (r.cpLv <= 0) return send(s, "37_81_7", { r: -20 });
      if (!pet) return send(s, "37_81_7", { r: -12 });
      if (pet.lvl >= LEVEL_CAP) return send(s, "37_81_7", { r: -13 });
      const inl = Math.min(r.cpLv, LEVEL_CAP - pet.lvl);
      r.cpLv = 0;
      const result = raiseLevels(s, p, pet.uid, inl, LEVEL_CAP);
      await w.save(p);
      send(s, "37_81_7", { r: 1, lu: result ? [result] : [], inl });
    });
    ext("8", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (!pay2(s, p, 6)) return send(s, "37_81_8", { r: -6 });
      r.luc = Math.max(0, r.luc - 1);
      await w.save(p);
      send(s, "37_81_8", { r: 1 });
    });
    ext("9", async (s, p, params) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).ice;
      const pet = petOf(p, Number(params?.pi) || 0, ICE_RACES);
      if (!pet) return send(s, "37_81_9", { r: -12 });
      const gift = pet.gt ?? 0;
      if (gift >= MAX_GIFT) return send(s, "37_81_9", { r: -15 });
      if (now < r.cd) return send(s, "37_81_9", { r: -14 });
      if (amountOf(p, ITEM, ICE_ITEM) < ICE_GIFT[gift]) return send(s, "37_81_9", { r: -8 });
      change(s, p, [[ITEM, ICE_ITEM, -ICE_GIFT[gift]]]);
      pet.gt = gift + 1;
      r.cd = now + CD;
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 \u5929\u8D4B");
      await w.save(p);
      send(s, "37_81_9", { r: 1 });
    });
    ext("10", async (s, p) => {
      const now = w.now().getTime();
      const r = spacesOf(p, now).ice;
      if (now >= r.cd) return send(s, "37_81_10", { r: -17 });
      if (!pay2(s, p, cdPrice(r.cd, now))) return send(s, "37_81_10", { r: -6 });
      r.cd = 0;
      await w.save(p);
      send(s, "37_81_10", { r: 1 });
    });
    ext("11", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).ice;
      if (r.luc > 0) return send(s, "37_81_11", { r: -9 });
      if (r.cpLv > 0) return send(s, "37_81_11", { r: -19 });
      if (amountOf(p, ITEM, ICE_ITEM) < ICE_LEVEL_TURN) return send(s, "37_81_11", { r: -8 });
      change(s, p, [[ITEM, ICE_ITEM, -ICE_LEVEL_TURN]]);
      const incp = 1 + Math.floor(Math.random() * ICE_LEVEL_MOST);
      r.cpLv += incp;
      r.luc += 1;
      await w.save(p);
      send(s, "37_81_11", { r: 1, incp });
    });
  }
  var SC_SLOTS = [SGY_RACES, SW_RACES, JLR_RACES, ICE_RACES];
  var SC_LEVEL = 50;
  var SC_POWER = 12e3;
  var SC_STONE = 400;
  var SC_POINTS = 100;
  var SC_BUFF_PRICE = 30;
  var SC_PET = 795;
  var PHASE_ATTACK = 2;
  var PHASE_DEFEND = 3;
  var PHASE_ALL = 4;
  var SC_BOSS = {
    [PHASE_ATTACK]: { lvl: 70, atk: 1.6, dfn: 1, hp: 1.2 },
    [PHASE_DEFEND]: { lvl: 70, atk: 0.8, dfn: 2, hp: 1.6 },
    [PHASE_ALL]: { lvl: 75, atk: 1.4, dfn: 1.5, hp: 1.6 }
  };
  var SC_ROUNDS = 5;
  function installSpaceCreater(w, send, pay2) {
    const ext = (cmd, h) => w.on(`ActivityExtension.37_82_${cmd}`, h);
    const info2 = (r) => ({
      ui: { sifs: r.slots.map((pi) => ({ pi })), p: r.p, vbf: r.vbf, ssf: r.ssf, swf: r.swf, da: r.da, dd: r.dd, hd: r.hd },
      hg: r.hg
    });
    const slotted = (p, r) => r.slots.map((uid, k) => uid ? petOf(p, uid, SC_SLOTS[k]) : void 0).filter((x) => !!x && x.lvl >= SC_LEVEL);
    ext("1", (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      r.slots = r.slots.map((uid, k) => uid && petOf(p, uid, SC_SLOTS[k]) ? uid : 0);
      if (!r.hg && r.p === 0 && battlePowerOf(p) < SC_POWER) return send(s, "37_82_1", { r: -26 });
      send(s, "37_82_1", { r: 1, ...info2(r) });
    });
    ext("2", async (s, p, params) => {
      const q = params ?? {};
      const r = spacesOf(p, w.now().getTime()).sc;
      const k = Math.floor(Number(q.sid) || 0) - 1;
      const pet = k >= 0 && k < 4 ? petOf(p, Number(q.pi) || 0, SC_SLOTS[k]) : void 0;
      if (!pet || pet.lvl < SC_LEVEL || r.slots.includes(pet.uid)) return send(s, "37_82_2", { r: 35 });
      r.slots[k] = pet.uid;
      await w.save(p);
      send(s, "37_82_2", { r: 1 });
    });
    ext("3", async (s, p, params) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      const k = Math.floor(Number(params?.sid) || 0) - 1;
      if (k >= 0 && k < 4) r.slots[k] = 0;
      await w.save(p);
      send(s, "37_82_3", { r: 1 });
    });
    ext("4", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      if (r.p >= 1) return send(s, "37_82_4", { r: 1 });
      const four = slotted(p, r);
      if (four.length < 4) return send(s, "37_82_4", { r: 35 });
      const gone = new Set(four.map((x) => x.uid));
      const bag = bagOf(p);
      for (let k = bag.length - 1; k >= 0; k--) if (gone.has(bag[k].uid)) bag.splice(k, 1);
      if (gone.has(Number(p.record.followPet ?? 0))) p.record.followPet = 0;
      r.slots = [0, 0, 0, 0];
      r.p = 1;
      s.sendBytes(S.ext({ _cmd: "2_1_2", ...bagMessageOf(p) }), "2_1_2 bag");
      await w.save(p);
      send(s, "37_82_4", { r: 1 });
    });
    ext("5", async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      if (!vipOf(p, w.now().getTime())) return send(s, "37_82_5", { r: 30 });
      r.vbf = true;
      await w.save(p);
      send(s, "37_82_5", { r: 1 });
    });
    const buff = (cmd, key2) => ext(cmd, async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      if (!r[key2]) {
        if (!pay2(s, p, SC_BUFF_PRICE)) return send(s, `37_82_${cmd}`, { r: 32 });
        r[key2] = true;
        await w.save(p);
      }
      send(s, `37_82_${cmd}`, { r: 1 });
    });
    buff("6", "ssf");
    buff("7", "swf");
    const inject = (cmd, key2) => ext(cmd, async (s, p, params) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      const dc = Math.min(Math.floor(Number(params?.dc) || 0), SC_POINTS - r[key2]);
      if (dc <= 0) return send(s, `37_82_${cmd}`, { r: 37 });
      if (amountOf(p, ITEM, SC_STONE) < dc) return send(s, `37_82_${cmd}`, { r: 23 });
      change(s, p, [[ITEM, SC_STONE, -dc]]);
      r[key2] += dc;
      await w.save(p);
      send(s, `37_82_${cmd}`, { r: 1 });
    });
    inject("8", "da");
    inject("9", "dd");
    ext("10", async (s, p, params) => {
      const q = params ?? {};
      const r = spacesOf(p, w.now().getTime()).sc;
      const tp = Math.floor(Number(q.tp) || r.p + 1);
      if (r.hg || r.p < 1 || tp !== r.p + 1 || !SC_BOSS[tp]) return send(s, "37_82_10", { r: 35 });
      if (r.hd) return send(s, "37_82_10", { r: 14 });
      const b = SC_BOSS[tp];
      const me = sideOfPlayer(p);
      me.pets = me.pets.map((x) => ({ ...x, hpPct: r.vbf ? 1.2 : 1, atkPct: r.swf ? 1.2 : 1, dfnPct: r.ssf ? 1.2 : 1 }));
      const boss = {
        id: SC_PET,
        lvl: b.lvl,
        cell: 4,
        atkPct: b.atk * (1 - r.da / (2 * SC_POINTS)),
        dfnPct: b.dfn * (1 - r.dd / (2 * SC_POINTS)),
        hpPct: b.hp
      };
      const rules = tp === PHASE_ATTACK ? { maxRounds: SC_ROUNDS, timeoutWinner: 0 } : tp === PHASE_DEFEND ? { maxRounds: SC_ROUNDS, timeoutWinner: 1 } : {};
      const { br, win } = fight(me, { name: "\u7A7A\u95F4\u521B\u9020\u8005", nick: "\u7A7A\u95F4\u521B\u9020\u8005", npc: true, pets: [boss] }, 100, p.room?.name ?? "hetispacefb", Date.now(), rules);
      if (win === 0) {
        r.p = tp;
        r.hd = true;
        if (tp >= PHASE_ALL) {
          r.hg = true;
          if (givePet(s, p, SC_PET, 1)) announce(s, [[TYPE_PET, SC_PET, 1]], Number(q.ci) || 0);
        }
      }
      await w.save(p);
      send(s, "37_82_10", { r: 1, br });
    });
  }
  function bagMessageOf(p) {
    const { bag, rest } = bagAndWarehouse(p);
    const all = [...bag, ...rest];
    return { ppc: 6, pps: [bag.map((x) => x.uid).join("#"), rest.map((x) => x.uid).join("#"), ""], pl: all.map(petWire), plo: [], fpid: Number(p.record.followPet ?? 0) };
  }
  function installSpaces(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u7A7A\u95F4`);
    const pay2 = (s, p, n) => {
      if (n <= 0) return true;
      if (amountOf(p, MONEY, DIAMOND7) < n) return false;
      change(s, p, [[MONEY, DIAMOND7, -n]]);
      return true;
    };
    installShengGuangYu(w, send, pay2);
    installShadowWing(w, send, pay2);
    installJiLeiRen(w, send, pay2);
    installIceShield(w, send, pay2);
    installSpaceCreater(w, send, pay2);
  }

  // server/src/game/sfs2014/swimming.ts
  var DIAMOND8 = 2;
  var DAY_TIME = 30 * 60;
  var VIP_TIME = 20 * 60;
  var SUIT_PRICE = { 1: [JIN_BI, 100], 2: [JIN_BI, 100], 3: [DIAMOND8, 5], 4: [DIAMOND8, 5] };
  var DRINK_PRICE = 5;
  var TICK_S = 6;
  var PUSH_MS = 3e4;
  var SWIM_VAR = "6";
  var R = { OK: 1, NO_TIME: 16, HAS_DRINK: 11, HAS_SUIT: 12, NO_JINBI: 13, NO_DIAMOND: 14, NO_SUIT: 15, SWIMMING: 17, NO_PET: 18, NOT_SWIMMING: 20, MAX_BUY: 10 };
  function chinaDate7(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function swimOf(p, now) {
    const acts = p.record.acts ??= {};
    const r = acts.swimming ??= { day: "", used: 0, bought: 0, suits: 0, drink: false, wear: 1 };
    if (r.day !== chinaDate7(now)) Object.assign(r, { day: chinaDate7(now), used: 0, bought: 0, drink: false });
    return r;
  }
  var total = (r) => DAY_TIME + r.bought;
  var left2 = (r) => Math.max(0, total(r) - r.used);
  var swimming = /* @__PURE__ */ new Map();
  function installSwimming(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u6E38\u6CF3`);
    const nowMs = () => w.now().getTime();
    const info2 = (p, r) => ({
      at: left2(r),
      asc: r.suits,
      de: r.drink,
      cbt: !!vipOf(p, nowMs()) && r.bought === 0,
      dtcst: total(r)
    });
    const tick = async (p, final = false) => {
      const sw = swimming.get(p);
      if (!sw) return;
      const r = swimOf(p, w.now());
      const secs = Math.max(0, Math.floor((nowMs() - sw.counted) / 1e3));
      const take2 = Math.min(secs, left2(r));
      const ticks = Math.floor(take2 / TICK_S);
      if (ticks > 0 || final) {
        sw.counted += ticks * TICK_S * 1e3;
        r.used += ticks * TICK_S;
        const pet = bagOf(p).find((x) => x.uid === p.record.followPet);
        if (pet && ticks > 0) {
          const per = (Math.floor(Math.sqrt(pet.lvl) * 10) * 10 + 900) * 2 * (r.drink ? 2 : 1);
          const ge = per * ticks;
          gainExp(p, [pet.uid], ge);
          if (petDef(pet.id)) sw.s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 experience");
          send(sw.s, "31_9", { ge, at: left2(r) });
        }
        await w.save(p);
      }
      if (left2(r) <= 0 && !final) {
        stop(p);
        setVar(sw.s, p, SWIM_VAR, 0);
        send(sw.s, "31_8", { r: R.NO_TIME });
      }
    };
    const stop = (p) => {
      const sw = swimming.get(p);
      if (!sw) return;
      clearInterval(sw.timer);
      swimming.delete(p);
    };
    const leaveWater = async (p, s) => {
      await tick(p, true);
      stop(p);
      setVar(s, p, SWIM_VAR, 0);
    };
    w.on("SwimmingExtension.31_1", (s, p) => {
      send(s, "31_1", info2(p, swimOf(p, w.now())));
    });
    w.on("SwimmingExtension.31_2", async (s, p, params) => {
      const sc = Number(params?.sc) || 0;
      const r = swimOf(p, w.now());
      const price = SUIT_PRICE[sc];
      if (!price) return send(s, "31_2", { r: R.NO_SUIT, sc });
      if (r.suits & 1 << sc - 1) return send(s, "31_2", { r: R.HAS_SUIT, sc });
      const [money, n] = price;
      if (amountOf(p, MONEY, money) < n) return send(s, "31_2", { r: money === DIAMOND8 ? R.NO_DIAMOND : R.NO_JINBI, sc });
      change(s, p, [[MONEY, money, -n]], 0);
      r.suits |= 1 << sc - 1;
      await w.save(p);
      send(s, "31_2", { r: R.OK, sc });
    });
    w.on("SwimmingExtension.31_3", async (s, p) => {
      const r = swimOf(p, w.now());
      if (r.drink) return send(s, "31_3", { r: R.HAS_DRINK });
      if (amountOf(p, MONEY, DIAMOND8) < DRINK_PRICE) return send(s, "31_3", { r: R.NO_DIAMOND });
      change(s, p, [[MONEY, DIAMOND8, -DRINK_PRICE]], 0);
      r.drink = true;
      await w.save(p);
      send(s, "31_3", { r: R.OK });
    });
    w.on("SwimmingExtension.31_4", async (s, p) => {
      const r = swimOf(p, w.now());
      if (!vipOf(p, nowMs()) || r.bought > 0) return send(s, "31_4", { r: R.MAX_BUY });
      r.bought += VIP_TIME;
      await w.save(p);
      send(s, "31_4", { r: R.OK, at: left2(r), dtcst: total(r) });
    });
    w.on("SwimmingExtension.31_5", async (s, p, params) => {
      const sc = Number(params?.sc) || 0;
      const r = swimOf(p, w.now());
      if (swimming.has(p)) return send(s, "31_5", { r: R.SWIMMING });
      if (!p.record.followPet || !bagOf(p).some((x) => x.uid === p.record.followPet)) return send(s, "31_5", { r: R.NO_PET });
      if (!SUIT_PRICE[sc]) return send(s, "31_5", { r: R.NO_SUIT });
      if (left2(r) <= 0) return send(s, "31_5", { r: R.NO_TIME });
      r.wear = sc;
      const since = nowMs();
      const timer = setInterval(() => {
        if (w.sessionOf(p) !== s || p.room?.name !== "goldenbeach") {
          void tick(p, true).then(() => stop(p));
          return;
        }
        void tick(p);
      }, PUSH_MS);
      swimming.set(p, { s, since, counted: since, timer });
      setVar(s, p, SWIM_VAR, sc);
      await w.save(p);
      send(s, "31_5", { r: R.OK });
    });
    w.on("SwimmingExtension.31_6", async (s, p) => {
      if (!swimming.has(p)) return send(s, "31_6", { r: R.NOT_SWIMMING, at: left2(swimOf(p, w.now())) });
      await leaveWater(p, s);
      send(s, "31_6", { r: R.OK, at: left2(swimOf(p, w.now())) });
    });
    w.on("SwimmingExtension.31_7", async (s, p, params) => {
      const sc = Number(params?.sc) || 0;
      const r = swimOf(p, w.now());
      if (!SUIT_PRICE[sc]) return send(s, "31_7", { r: R.NO_SUIT, sc });
      r.wear = sc;
      if (swimming.has(p)) setVar(s, p, SWIM_VAR, sc);
      await w.save(p);
      send(s, "31_7", { r: R.OK, sc });
    });
  }

  // server/src/game/sfs2014/jewel.ts
  var DIAMOND9 = 2;
  var SCORE_ITEM = 1083;
  var KINDS = 10;
  var TOOLS = 6;
  var DAILY_ROUNDS = 5;
  var GOLD_PER_LAYER = 20;
  var LEVEL_MIN = [0, 2, 5, 10, 20, 30, 45, 60, 75, 90, 110, 130];
  var ACHIEVEMENTS = [
    [0, 50, 20],
    [0, 200, 30],
    [0, 500, 50],
    [1, 50, 20],
    [1, 200, 30],
    [1, 500, 50],
    [2, 50, 30],
    [2, 200, 40],
    [2, 500, 60],
    [3, 30, 40],
    [3, 150, 50],
    [3, 400, 70],
    [4, 30, 40],
    [4, 150, 50],
    [4, 400, 70],
    [5, 20, 40],
    [5, 80, 50],
    [5, 200, 70],
    [6, 20, 50],
    [6, 80, 60],
    [6, 200, 80],
    [7, 20, 50],
    [7, 80, 60],
    [7, 200, 80],
    [8, 50, 50],
    [8, 200, 60],
    [8, 500, 80],
    [9, 20, 50],
    [9, 50, 60],
    [9, 200, 80]
  ];
  var GEM_ITEMS = [38, 40, 39, 41, 42, 43, 44, 361];
  function chinaDate8(now) {
    return new Date(now.getTime() + 8 * 36e5).toISOString().slice(0, 10);
  }
  function jewelOf(p, now) {
    const acts = p.record.acts ??= {};
    const r = acts.jewel ??= { day: "", rounds: 0, bought: 0, played: 0, maxLayer: 0, stats: new Array(KINDS).fill(0), taken: new Array(ACHIEVEMENTS.length).fill(false), total: 0, game: 0 };
    if (r.day !== chinaDate8(now)) Object.assign(r, { day: chinaDate8(now), rounds: DAILY_ROUNDS, bought: 0 });
    return r;
  }
  function levelOf(r) {
    let lvl = 1;
    for (let i = 1; i < LEVEL_MIN.length; i++) if (r.played >= LEVEL_MIN[i]) lvl = i + 1;
    return lvl;
  }
  function installJewel(w) {
    const send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} \u5B9D\u77F3\u63A2\u9669`);
    const info2 = (p, r) => ({
      dti: { userId: p.name, name: p.name, level: levelOf(r), maxLayer: r.maxLayer, curCount: r.played, totalScore: r.total, remainScore: amountOf(p, ITEM, SCORE_ITEM) },
      c2n: r.stats,
      hcas: r.taken,
      cd: 0,
      ccn: 0,
      fc: r.rounds,
      afc: r.bought
    });
    w.on("JewelExtension.114_1_0", (s, p) => send(s, "114_1_0", { ao: info2(p, jewelOf(p, w.now())) }));
    w.on("JewelExtension.114_1_1", async (s, p) => {
      const r = jewelOf(p, w.now());
      if (r.rounds <= 0) return send(s, "114_1_1", { r: 0 });
      r.rounds -= 1;
      r.game = 1 + Math.floor(Math.random() * 1e8);
      const m2n = new Array(TOOLS).fill(0);
      if (levelOf(r) >= 2) m2n[0] = 1;
      await w.save(p);
      send(s, "114_1_1", { gc: r.game, m2n });
    });
    w.on("JewelExtension.114_1_2", async (s, p, params) => {
      const q = params ?? {};
      const r = jewelOf(p, w.now());
      const layer = Math.max(0, Math.floor(Number(q.ml) || 0));
      const dug = Array.isArray(q.c2n) ? q.c2n.map((n) => Math.max(0, Math.floor(Number(n) || 0))) : [];
      for (let k = 0; k < KINDS; k++) r.stats[k] = (r.stats[k] ?? 0) + (dug[k] ?? 0);
      r.played += 1;
      r.maxLayer = Math.max(r.maxLayer, layer);
      r.game = 0;
      const got = GEM_ITEMS.map((id, k) => [ITEM, id, Math.min(999, dug[k] ?? 0)]).filter((x) => x[2] > 0);
      if (layer > 0) got.push([MONEY, JIN_BI, GOLD_PER_LAYER * layer]);
      if (got.length) change(s, p, got, Number(q.ci) || 0);
      await w.save(p);
      send(s, "114_1_2", { cd: 0 });
    });
    w.on("JewelExtension.114_1_3", (s, p) => {
      const r = jewelOf(p, w.now());
      send(s, "114_1_3", { mr: 1, br: [{ userId: p.name, name: p.name, level: levelOf(r), maxLayer: r.maxLayer, curCount: r.played, totalScore: r.total, remainScore: 0 }] });
    });
    w.on("JewelExtension.114_1_5", async (s, p, params) => {
      const q = params ?? {};
      const ai = Math.floor(Number(q.ai));
      const r = jewelOf(p, w.now());
      const a = ACHIEVEMENTS[ai];
      if (!a || r.taken[ai]) return send(s, "114_1_5", { r: 0 });
      const [kind, count, score] = a;
      if ((r.stats[kind] ?? 0) < count) return send(s, "114_1_5", { r: 0 });
      r.taken[ai] = true;
      r.total += score;
      change(s, p, [[ITEM, SCORE_ITEM, score]], Number(q.ci) || 0);
      await w.save(p);
      send(s, "114_1_5", {});
    });
    w.on("JewelExtension.114_1_6", (s) => send(s, "114_1_6", {}));
    w.on("JewelExtension.114_1_7", async (s, p) => {
      const r = jewelOf(p, w.now());
      const [money, price] = r.bought < 2 ? [JIN_BI, 500] : [DIAMOND9, 3];
      if (amountOf(p, MONEY, money) < price) return send(s, "114_1_7", { r: money === DIAMOND9 ? 32 : 31 });
      change(s, p, [[MONEY, money, -price]], 0);
      r.bought += 1;
      r.rounds += 1;
      await w.save(p);
      send(s, "114_1_7", {});
    });
    w.on("JewelExtension.114_1_8", (s) => send(s, "114_1_8", {}));
    w.on("JewelExtension.114_1_9", (s) => send(s, "114_1_9", {}));
  }

  // server/src/game/sfs2014/data/tasks2014.json
  var tasks2014_default = {
    "0": {
      name: "\u65B0\u624B\u4EFB\u52A1\uFF08\u524D\uFF09",
      auto: true,
      on: true,
      pre: [],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "1": {
      name: "\u65B0\u624B\u4EFB\u52A1",
      auto: true,
      on: true,
      pre: [
        0
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "2": {
      name: "\u6D4B\u8BD5\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "3": {
      name: "\u6D4B\u8BD5\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "4": {
      name: "\u4E54\u4E54\u6751\u7684\u5B9D\u85CF\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "5": {
      name: "\u4E54\u4E54\u6751\u7684\u5B9D\u85CF\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        4
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12
      ],
      end: [
        12
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11,
        "11": 11,
        "12": 11
      }
    },
    "6": {
      name: "\u4E0D\u8D25\u4F20\u8BF4\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "7": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u683C\u6321\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "8": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u7269\u9632\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "9": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u7269\u653B\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "10": {
      name: "\u53D8\u5F3A\u5427\uFF0C\u5C0F\u5965\u5947\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [],
      end: [],
      types: {}
    },
    "11": {
      name: "\u6311\u6218\u87F9\u5C0F\u661F",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "13": {
      name: "\u7CBE\u7075\u7684\u5C5E\u6027\u548C\u7279\u957F",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "14": {
      name: "\u6C14\u52BF\u4E0E\u8D85\u6740\u6280",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "15": {
      name: "\u6311\u6218\u52C7\u8005\u4E4B\u5854",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "16": {
      name: "\u4E0D\u8D25\u4F20\u8BF4\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        6
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
      ],
      end: [
        10
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11
      }
    },
    "17": {
      name: "\u5965\u5947\u660E\u661F\u8FCE\u76DB\u5178",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "18": {
      name: "\u6CE2\u7279\u7684\u602A\u75C5",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "19": {
      name: "\u9047\u5230\u7A00\u6709\u602A",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "20": {
      name: "\u6253\u626B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 17
      },
      params: {
        "1": "3#true"
      }
    },
    "21": {
      name: "\u7480\u74A8\u5B9D\u77F3\u8FCE\u76DB\u5178",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 23
      },
      params: {
        "1": "4:40:5"
      }
    },
    "22": {
      name: "\u52C7\u8005\u4E4B\u5854\u8FCE\u76DB\u5178",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 20
      },
      params: {
        "1": "10"
      }
    },
    "23": {
      name: "\u7130\u706B\u95EA\u8000\u5E86\u76DB\u5178",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "24": {
      name: "\u8FCE\u6218\u8D64\u7130\u9F99\u7687",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "25": {
      name: "\u6C34\u6676\u76DB\u5178\u83B7\u53D6\u5956\u52B1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 22,
        "2": 11,
        "3": 22,
        "4": 12,
        "5": 11
      },
      params: {
        "1": "17,19,20,21,22,23:3",
        "3": "17,19,20,21,22,23:5",
        "4": "2"
      }
    },
    "26": {
      name: "\u6253\u9F99\u7687\u8BA1\u6570",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [],
      types: {
        "1": 18
      }
    },
    "27": {
      name: "\u6267\u7740\u7684\u5EFA\u7B51\u5E08",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "28": {
      name: "\u7A00\u6709\u7CBE\u7075\u5B9D\u77F3\u9E1F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "29": {
      name: "\u51B0\u96EA\u65B9\u821F\u7684\u5495\u5495\u725B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 15
      },
      params: {
        "1": "95:5"
      }
    },
    "30": {
      name: "\u7CBE\u7075\u8FDE\u8FDE\u770B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "31": {
      name: "\u7B2C\u4E00\u53EA\u6CBB\u7597\u7CBE\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 14
      },
      params: {
        "1": "140:1"
      }
    },
    "32": {
      name: "\u5EFA\u8BBE\u7ADE\u6280\u573A",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "33": {
      name: "0511\u6BCF\u65E5\u4EFB\u52A1\u5956\u52B1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 22,
        "2": 11,
        "3": 22,
        "4": 11,
        "5": 11
      },
      params: {
        "1": "365,366,368,369,367:3",
        "3": "365,366,368,369,367:5"
      }
    },
    "34": {
      name: "\u94BB\u77F3\u4EFB\u52A1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [],
      types: {
        "1": 21,
        "2": 21,
        "3": 21,
        "4": 21,
        "5": 21
      },
      params: {
        "1": "365,366,368,369,367:1",
        "2": "365,366,368,369,367:1",
        "3": "365,366,368,369,367:1",
        "4": "365,366,368,369,367:1",
        "5": "365,366,368,369,367:1"
      }
    },
    "35": {
      name: "\u5931\u7A83\u7684\u7130\u4E4B\u706B\u70AC",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "36": {
      name: "\u4F20\u9012\u7ADE\u6280\u7CBE\u795E",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "37": {
      name: "\u8C03\u76AE\u5C0F\u7CBE\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "38": {
      name: "\u7ADE\u6280\u573A\u6311\u6218",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "39": {
      name: "\u679C\u5B9D\u7231\u5403\u8C46",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "40": {
      name: "\u5B66\u4F1A\u505A\u5BB6\u52A1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 17
      },
      params: {
        "1": "3#true"
      }
    },
    "41": {
      name: "\u60F3\u5BF9\u5988\u5988\u8BF4",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "44": {
      name: "\u5BFB\u627E\u5E55\u540E\u9ED1\u624B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
      ],
      end: [
        10
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11
      }
    },
    "45": {
      name: "\u70B9\u4EAE\u70BC\u91D1\u9B54\u65B9",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "46": {
      name: "\u6539\u9020\u7CBE\u7075\u5929\u8D4B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "47": {
      name: "\u6536\u96C6\u70BC\u91D1\u6750\u6599",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "48": {
      name: "\u5C0F\u5C4B\u6311\u6218\u9AD8\u624B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 24
      },
      params: {
        "1": "2"
      }
    },
    "50": {
      name: "\u661F\u8BED\u8BB8\u613F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 25,
        "2": 12,
        "3": 25,
        "4": 11,
        "5": 14
      },
      params: {
        "1": "true|46:1,2,3,4:10",
        "2": "2",
        "3": "true|46:1,2,3,4:10",
        "5": "146:1"
      }
    },
    "49": {
      name: "\u4EF0\u671B\u661F\u7A7A\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "51": {
      name: "\u4EF0\u671B\u661F\u7A7A\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        49
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "52": {
      name: "\u661F\u8FB0\u7684\u547C\u5524",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "53": {
      name: "\u4FDD\u62A4\u8D26\u53F7",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "54": {
      name: "\u65B0\u751F\u7F57\u6069",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "55": {
      name: "\u6797\u6797\u5947\u7684\u671F\u5F85",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [],
      types: {
        "1": 11
      }
    },
    "56": {
      name: "\u8BD7\u8BD7\u7684\u7279\u8BAD",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [],
      types: {
        "1": 11
      }
    },
    "57": {
      name: "\u9A71\u868A\u5927\u4F5C\u6218",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [],
      types: {
        "1": 11,
        "2": 19,
        "3": 11
      },
      params: {
        "2": "false|4:53:5"
      }
    },
    "58": {
      name: "\u84DD\u9F99\u795E\u5E99\u4E9A\u7279",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [],
      types: {
        "1": 11
      }
    },
    "59": {
      name: "\u68A6\u4E4B\u7CBE\u7075\u4F20\u8BF4\uFF08\u4E00\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "60": {
      name: "\u68A6\u4E4B\u7CBE\u7075\u4F20\u8BF4\uFF08\u4E8C\uFF09",
      auto: false,
      on: true,
      pre: [
        59
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "61": {
      name: "\u519C\u573A\u7684\u671F\u76FC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "62": {
      name: "\u897F\u74DC\u7684\u8BF1\u60D1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [],
      types: {
        "1": 11,
        "2": 19,
        "3": 11
      },
      params: {
        "2": "false|4:60:5"
      }
    },
    "63": {
      name: "\u5EFA\u8BBE\u519C\u573A",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "64": {
      name: "\u51B0\u51C9\u4E00\u590F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "65": {
      name: "\u4E50\u4E50\u7684\u57F9\u8BAD",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "66": {
      name: "\u68A6\u4E4B\u7CBE\u7075\u4F20\u8BF4\uFF08\u4E09\uFF09",
      auto: false,
      on: true,
      pre: [
        60
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
      ],
      end: [
        10
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11
      }
    },
    "67": {
      name: "\u519C\u573A\u4EFB\u52A1\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "68": {
      name: "\u519C\u573A\u4EFB\u52A1\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        67
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "69": {
      name: "\u8015\u8018\u7684\u5FEB\u4E50",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "70": {
      name: "\u602A\u602A\u7684\u6311\u8845",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 15
      },
      params: {
        "1": "211:5"
      }
    },
    "71": {
      name: "\u6536\u83B7\u7684\u559C\u60A6",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "72": {
      name: "\u52C7\u8005\u7684\u8BD5\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "73": {
      name: "\u68A6\u4E4B\u7CBE\u7075\u4F20\u8BF4\uFF08\u56DB\uFF09",
      auto: false,
      on: true,
      pre: [
        66
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "74": {
      name: "\u5347\u7EA7\u79D8\u8BC0",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "75": {
      name: "\u9886\u517B\u5C0F\u68A6",
      auto: true,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "76": {
      name: "\u4E50\u4E50\u7684\u671F\u76FC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "77": {
      name: "\u7AEF\u5348\u77E5\u591A\u5C11",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 12,
        "2": 12,
        "3": 12,
        "4": 12,
        "5": 12
      },
      params: {
        "1": "2",
        "2": "2",
        "3": "2",
        "4": "2",
        "5": "2"
      }
    },
    "78": {
      name: "\u6253\u8C46\u8C46",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 15
      },
      params: {
        "1": "225,226,227:5"
      }
    },
    "79": {
      name: "\u4E56\u4E56\u4E0E\u574F\u574F\u7684\u6545\u4E8B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11
      ],
      end: [
        11
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11,
        "11": 11
      }
    },
    "80": {
      name: "\u5BFB\u5B9D\u5929\u5929\u4E50",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "81": {
      name: "\u5341\u516D\u7684\u6311\u6218",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 15
      },
      params: {
        "1": "221:5"
      }
    },
    "82": {
      name: "\u82B1\u8774\u8776\u7684\u9080\u8BF7",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 14
      },
      params: {
        "1": "224:1"
      }
    },
    "83": {
      name: "\u7834\u8BD1\u7CBE\u7075\u5BC6\u7801",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "84": {
      name: "\u4E56\u4E56\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 26,
        "3": 11
      },
      params: {
        "2": "50$104:1:1:1"
      }
    },
    "85": {
      name: "\u574F\u574F\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 26,
        "3": 11
      },
      params: {
        "2": "7$104:1:2:1"
      }
    },
    "86": {
      name: "\u70BC\u91D1\u5927\u4FEE\u70BC",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "87": {
      name: "\u65B0\u624B\u793C\u5305",
      auto: true,
      on: true,
      pre: [
        0
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 0
      }
    },
    "88": {
      name: "\u7231\u4E71\u6597\u7684\u574F\u574F",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "89": {
      name: "\u7CBE\u7075\u5927\u4E71\u6597",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "90": {
      name: "\u70BC\u91D1\u7684\u51C6\u5907",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "91": {
      name: "\u9884\u77E5\u672A\u6765\u7684\u8BDD\u8BDD",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "93": {
      name: "\u7C73\u6DC7\u6DCB\u5149\u4E34\u519C\u573A\u5566",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "95": {
      name: "\u996D\u996D\u662F\u5403\u8D27",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "96": {
      name: "\u7EDD\u7EDD\u95EF\u5929\u5173",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "97": {
      name: "\u7ADE\u6280\u573A\u7684\u89C1\u8BC1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "98": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u8D85\u653B\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "99": {
      name: "\u996D\u996D\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 18,
        "3": 11
      }
    },
    "100": {
      name: "\u7231\u5531\u6B4C\u7684\u542C\u542C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "101": {
      name: "\u8D1D\u5C0F\u82AC\u7684\u97F3\u4E50\u7075\u611F",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [],
      end: [],
      types: {}
    },
    "102": {
      name: "\u97F3\u4E50\u4E4B\u58F0",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "103": {
      name: "\u5929\u6C14\u5A03\u5A03\u8BB8\u613F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "104": {
      name: "\u542C\u5929\u6C14\u5A03\u5A03\u5531\u6B4C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "105": {
      name: "\u5965\u8FD0\u95EE\u7B54\u73AF\u73AF\u8DD1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 12,
        "2": 12,
        "3": 12,
        "4": 12,
        "5": 12,
        "6": 12
      },
      params: {
        "1": "2",
        "2": "2",
        "3": "2",
        "4": "2",
        "5": "2",
        "6": "2"
      }
    },
    "106": {
      name: "\u5965\u8FD0\u5C0F\u6E38\u620F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "107": {
      name: "\u5965\u8FD0\u7ADE\u731C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "108": {
      name: "\u64AD\u79CD\u4E94\u73AF\u4E4B\u82B1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "109": {
      name: "\u6700\u7ED9\u529B\u7684\u5965\u8FD0\u4F1A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "110": {
      name: "\u5965\u8FD0\u5B9D\u8D1D\u95EF\u5965\u8FD0",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "111": {
      name: "\u8BDD\u8BDD\u4FEE\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 28,
        "3": 29
      },
      params: {
        "2": "8:800:huahua",
        "3": "236:120236"
      }
    },
    "112": {
      name: "\u996D\u996D\u4FEE\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 28,
        "3": 29
      },
      params: {
        "2": "8:800:fanfan",
        "3": "248:120248"
      }
    },
    "113": {
      name: "\u542C\u542C\u4FEE\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 28,
        "3": 29
      },
      params: {
        "2": "6:10000:tingting",
        "3": "233:120233"
      }
    },
    "114": {
      name: "\u4E56\u4E56\u4FEE\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 28,
        "3": 29
      },
      params: {
        "2": "7:450:guaiguai",
        "3": "214:120214"
      }
    },
    "115": {
      name: "\u574F\u574F\u4FEE\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 28,
        "3": 29
      },
      params: {
        "2": "7:450:huaihuai",
        "3": "230:120230"
      }
    },
    "116": {
      name: "\u626C\u5E06\u542F\u822A",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "117": {
      name: "\u767E\u5929\u9881\u5956\u793C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "118": {
      name: "\u6797\u6797\u5947\u7684\u57F9\u8BAD",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "119": {
      name: "\u91D1\u724C\u5931\u7A83\u6848\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "120": {
      name: "\u5927\u822A\u6D77\u65F6\u4EE3",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "121": {
      name: "\u5C0F\u7EA2\u5E3D\u7684\u795E\u79D8\u4E3B\u4EBA",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "122": {
      name: "\u91D1\u724C\u5931\u7A83\u6848\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        119
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "123": {
      name: "\u4F20\u8BF4\u4E2D\u7684\u7CBE\u7075(\u4E00)",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "124": {
      name: "AOQI\u73AF\u73AF\u8DD1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "125": {
      name: "\u901B\u5546\u57CE",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "126": {
      name: "\u7CBE\u7075\u9009\u62E9\u6218",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "127": {
      name: "AOQI\u73AF\u73AF\u8DD1\u5B8C\u6210\u7B2C\u4E00\u6B65",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "128": {
      name: "\u9493\u9C7C\u8FBE\u4EBA",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "129": {
      name: "\u5927\u4E0D\u5217\u98A0\u4E4B\u65C5",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "130": {
      name: "\u4F20\u8BF4\u4E2D\u7684\u7CBE\u7075(\u4E8C)",
      auto: false,
      on: true,
      pre: [
        123
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
      ],
      end: [
        10
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11
      }
    },
    "131": {
      name: "\u5C0F\u654F\u7684\u80C6\u91CF\u8BAD\u7EC3\u8BA1\u5212",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "132": {
      name: "\u9B3C\u6545\u4E8B\u7279\u8BAD",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "133": {
      name: "\u626E\u9B3C\u5413\u5C0F\u654F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "134": {
      name: "\u627E\u51FA\u5C0F\u5E7D\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "135": {
      name: "\u5C0F\u654F\u7684\u80C6\u91CF\u8BAD\u7EC3\u8BA1\u5212\u8BB0\u5F55\u4EFB\u52A1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "136": {
      name: "\u4E3A\u9635\u8425\u52A0\u6CB9",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "137": {
      name: "\u68A6\u5E7B\u6C34\u65CF\u9986",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "138": {
      name: "\u805A\u80FD\u5B9D\u76D2",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "139": {
      name: "\u6253\u602A\u5C9B\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|54:30"
      }
    },
    "140": {
      name: "\u4E54\u4E54\u6751\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|20:30"
      }
    },
    "141": {
      name: "\u84DD\u9F99\u6E7E\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|12:30"
      }
    },
    "142": {
      name: "\u6D41\u661F\u8349\u539F\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|30:30"
      }
    },
    "143": {
      name: "\u843D\u6CEA\u5D16\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|29:30"
      }
    },
    "144": {
      name: "\u6C99\u4E4B\u8FF7\u57CE\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|37:30"
      }
    },
    "145": {
      name: "\u672B\u65E5\u5C71\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|38:30"
      }
    },
    "146": {
      name: "\u51B0\u96EA\u65B9\u821F\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 30,
        "2": 11
      },
      params: {
        "1": "true|36:30"
      }
    },
    "147": {
      name: "\u805A\u80FD\u5B9D\u76D2\u5B8C\u6210\u5EA6",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 21,
        "2": 11
      },
      params: {
        "1": "139,140,141,142,143,144,145,146:3"
      }
    },
    "149": {
      name: "\u4F20\u8BF4\u4E2D\u7684\u7CBE\u7075(\u4E09)",
      auto: false,
      on: true,
      pre: [
        130
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "150": {
      name: "\u547D\u4E2D\u6CE8\u5B9A\u7684\u4E3B\u4EBA",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "151": {
      name: "\u5C0F\u654F\u7684\u793C\u7269",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "152": {
      name: "\u661F\u5149\u6D3E\u5BF9",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "153": {
      name: "\u96F7\u795E\u4E4B\u5323\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "154": {
      name: "\u6559\u5E08\u8282\u793C\u7269",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "155": {
      name: "\u96F7\u795E\u4E4B\u5323\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        153
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9
      ],
      end: [
        9
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11
      }
    },
    "156": {
      name: "\u6218\u6597\u529B\u5347\u7EA7\u7ADE\u8D5B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "157": {
      name: "\u6218\u6597\u529B\u8FBE2500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 16,
        "2": 11
      },
      params: {
        "1": "10:1"
      }
    },
    "158": {
      name: "\u6218\u6597\u529B\u8FBE3500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 31,
        "2": 11
      },
      params: {
        "1": "1"
      }
    },
    "159": {
      name: "\u6218\u6597\u529B\u8FBE4500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 31,
        "2": 11
      },
      params: {
        "1": "3"
      }
    },
    "160": {
      name: "\u6218\u6597\u529B\u8FBE5500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 31,
        "2": 11
      },
      params: {
        "1": "4"
      }
    },
    "161": {
      name: "\u5E08\u5F92\u603B\u52A8\u5458",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "162": {
      name: "\u5F00\u5B66\u7684\u70E6\u607C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "163": {
      name: "\u5EFA\u8BBE\u5BB6\u65CF",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 18,
        "3": 18,
        "4": 11
      }
    },
    "164": {
      name: "\u5BB6\u65CF\u77E5\u8BC6",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "165": {
      name: "\u5929\u5730\u65E0\u53CC\uFF08\u4E00\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11
      ],
      end: [
        11
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11,
        "11": 11
      }
    },
    "166": {
      name: "\u4E3A\u5BB6\u65CF\u7948\u798F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "167": {
      name: "\u6218\u6597\u529B\u8FBE6500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 31,
        "2": 11
      },
      params: {
        "1": "5"
      }
    },
    "168": {
      name: "\u6218\u6597\u529B\u8FBE7500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 31,
        "2": 11
      },
      params: {
        "1": "6"
      }
    },
    "169": {
      name: "\u6218\u6597\u529B\u8FBE8500",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 31,
        "2": 11
      },
      params: {
        "1": "7"
      }
    },
    "170": {
      name: "\u6218\u6597\u529B\u8FBE10000",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "171": {
      name: "\u6218\u6597\u529B\u7EC8\u6781\u5927\u5956",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "172": {
      name: "\u5929\u5730\u65E0\u53CC(\u4E8C)",
      auto: false,
      on: true,
      pre: [
        165
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11
      ],
      end: [
        11
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11,
        "11": 11
      }
    },
    "174": {
      name: "\u5BB6\u65CF\u7B54\u9898\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 32
      }
    },
    "175": {
      name: "\u5BB6\u65CF\u9001\u4FE1\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "176": {
      name: "\u5BB6\u65CF\u6253\u602A\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "177": {
      name: "\u5BB6\u65CF\u60C5\u62A5\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "178": {
      name: "\u5BB6\u65CF\u73AF\u4FDD\u4EFB\u52A1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "179": {
      name: "\u6EE1\u7EA7\u76DB\u5BB4",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "180": {
      name: "\u6EE1\u7EA7\u5927\u62BD\u5956",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "181": {
      name: "\u5929\u5730\u65E0\u53CC\uFF08\u4E09\uFF09",
      auto: false,
      on: true,
      pre: [
        172
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "182": {
      name: "\u5929\u5730\u65E0\u53CC\uFF08\u56DB\uFF09",
      auto: false,
      on: true,
      pre: [
        181
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "183": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:63:10|105:74:1",
        "2": "200:1:3|105:74:1",
        "3": "4:31:5|105:74:1",
        "4": "4:108:5|105:74:1",
        "5": "4:165:5|105:74:1"
      }
    },
    "184": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:64:10|105:74:1",
        "2": "200:1:5|105:74:1",
        "3": "4:51:5|105:74:1",
        "4": "4:108:10|105:74:1",
        "5": "4:168:5|105:74:1"
      }
    },
    "185": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:72:10|105:74:1",
        "2": "200:2:7|105:74:1",
        "3": "4:51:10|105:74:1",
        "4": "4:110:10|105:74:1",
        "5": "4:172:5|105:74:1"
      }
    },
    "186": {
      name: "\u5BB6\u65CF\u5546\u4EBA\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 18,
        "2": 18,
        "3": 18
      }
    },
    "187": {
      name: "\u4E2D\u79CB\u5927\u72C2\u6B22",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "188": {
      name: "V1\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "5$105:52:1:1",
        "2": "5$105:53:1:1",
        "3": "5$105:54:1:1"
      }
    },
    "189": {
      name: "\u5BC6\u7801\u4FDD\u62A4\u5927\u884C\u52A8",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "190": {
      name: "\u7A7A\u964D\u519C\u573A\u7684\u63A2\u9669\u5BB6",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "191": {
      name: "\u51A0\u519B\u64C2\u53F0\u5927\u8D5B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "192": {
      name: "\u79CB\u65E5\u5360\u535C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12,
        13,
        14
      ],
      end: [
        14
      ],
      types: {
        "1": 32,
        "2": 32,
        "3": 32,
        "4": 32,
        "5": 32,
        "6": 32,
        "7": 32,
        "8": 32,
        "9": 32,
        "10": 32,
        "11": 32,
        "12": 32,
        "13": 32,
        "14": 32
      }
    },
    "193": {
      name: "\u98DE\u5929\u6770\u4F26",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "194": {
      name: "\u519C\u573A\u7684\u8BB8\u613F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "195": {
      name: "\u6D77\u4E0A\u593A\u5B9D\u6218",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "196": {
      name: "\u9493\u9C7C\u5927\u8D5B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "197": {
      name: "\u54C8\u6BD4\u8FDB\u53161-2",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 34,
        "2": 34
      },
      params: {
        "1": "null|105:55:1",
        "2": "null|105:55:1"
      }
    },
    "198": {
      name: "\u54C8\u6BD4\u8FDB\u53163-4",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 34,
        "2": 34
      },
      params: {
        "1": "13:6:5|105:55:1",
        "2": "null|105:56:1"
      }
    },
    "199": {
      name: "\u4F0A\u83AB\u5BB6\u65CF\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "200": {
      name: "\u5DE8\u718A\u5B9D\u6BBF\u7684\u5B9D\u85CF",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "201": {
      name: "\u4F0A\u83AB\u571F\u5143\u7684\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [],
      types: {
        "1": 34,
        "2": 34
      },
      params: {
        "1": "4:38:8|105:1:5",
        "2": "4:39:8|105:1:5"
      }
    },
    "202": {
      name: "\u4F0A\u83AB\u6B66\u5143\u7684\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 18,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "203": {
      name: "\u706B\u4F0A\u83AB",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 18,
        "2": 18
      }
    },
    "204": {
      name: "\u94A2\u4F0A\u83AB",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 18,
        "3": 11
      }
    },
    "205": {
      name: "\u98CE\u4F0A\u83AB\u53EC\u56DE",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "4:110:2|105:66:1"
      }
    },
    "206": {
      name: "\u4F0A\u83AB\u98CE\u5143\u7684\u83B7\u5F97",
      auto: false,
      on: true,
      pre: [
        205
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:67:1"
      }
    },
    "207": {
      name: "\u7535\u4F0A\u83AB",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 26,
        "2": 26
      },
      params: {
        "1": "10$105:64:1:10",
        "2": "10$105:65:1:10"
      }
    },
    "208": {
      name: "\u6697\u4F0A\u83AB\u7684\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 34,
        "5": 11,
        "6": 34,
        "7": 11
      },
      params: {
        "4": "null|105:57:1|105:57:2|105:57:3|105:57:4",
        "6": "null|105:57:1|105:57:2|105:57:3|105:57:4"
      }
    },
    "209": {
      name: "\u51B0\u4F0A\u83AB\u53EC\u56DE",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "null|105:68:1"
      }
    },
    "210": {
      name: "\u4F0A\u83AB\u51B0\u5143\u7684\u83B7\u5F97",
      auto: false,
      on: true,
      pre: [
        209
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "211": {
      name: "\u4F0A\u83AB\u5BB6\u65CF\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        199
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "212": {
      name: "\u5149\u4F0A\u83AB",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "213": {
      name: "\u4F0A\u83AB\u5149\u5143\u7684\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "214": {
      name: "\u6C34\u4F0A\u83AB\u53EC\u56DE",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "200:1:5#200:2:5|105:60:1"
      }
    },
    "215": {
      name: "\u4F0A\u83AB\u6C34\u5143\u7684\u83B7\u5F97",
      auto: false,
      on: true,
      pre: [
        214
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "200:2:8#200:3:8|105:61:1"
      }
    },
    "216": {
      name: "\u7545\u73A9\u6E38\u620F\u738B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "217": {
      name: "\u4F0A\u83AB\u7684\u53EC\u5524",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "218": {
      name: "\u795E\u79D8\u85CF\u5B9D\u56FE",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "219": {
      name: "\u4E07\u5723\u9B3C\u738B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "220": {
      name: "\u5316\u5986\u821E\u4F1A",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "221": {
      name: "\u6293\u9B3C\u5927\u5E08",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "222": {
      name: "\u4E07\u5723\u5B9D\u85CF",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "223": {
      name: "\u6293\u9B3C\u5927\u884C\u52A8",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 101,
        "2": 102
      },
      params: {
        "1": "437,439|8:1:500|105:69:1",
        "2": "4:193:15|8:1:800#4:5:3#4:6:2#4:7:1#5:5:2|8:1:800#4:5:3#4:6:2#4:7:1#5:5:2|8:1:800#4:5:3#4:6:2#4:7:1#5:5:2|4:5:5#5:5:1"
      }
    },
    "224": {
      name: "\u73CD\u59AE\u7684\u5FC3\u613F",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "225": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:63:10|105:74:1",
        "2": "200:1:3|105:74:1",
        "3": "4:188:5|105:74:1",
        "4": "4:184:5|105:74:1",
        "5": "4:194:5|105:74:1"
      }
    },
    "226": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A14",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:65:10|105:74:1",
        "2": "200:1:5|105:74:1",
        "3": "4:190:5|105:74:1",
        "4": "4:185:10|105:74:1",
        "5": "4:195:5|105:74:1"
      }
    },
    "227": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A15",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:66:10|105:74:1",
        "2": "200:2:7|105:74:1",
        "3": "4:187:10|105:74:1",
        "4": "4:186:10|105:74:1",
        "5": "4:196:5|105:74:1"
      }
    },
    "228": {
      name: "\u53E4\u602A\u7684\u75C5\u4EBA",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "229": {
      name: "\u5E2E\u73CD\u59AE\u627E\u670B\u53CB",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 35,
        "2": 35,
        "3": 35
      },
      params: {
        "1": "363:1#368:1#361:1$105:75:1:3",
        "2": "293:1#297:1#295:1$105:75:1:3",
        "3": "363:1#25:1#205:1$105:75:1:3"
      }
    },
    "230": {
      name: "\u7231\u5FC3\u5949\u732E",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "231": {
      name: "\u519C\u573A\u5B88\u536B\u7684\u671F\u76FC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "232": {
      name: "\u5BB6\u65CF\u5546\u4EBA\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 18,
        "2": 18,
        "3": 18
      }
    },
    "233": {
      name: "\u5BB6\u65CF\u5546\u4EBA\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 18,
        "2": 18,
        "3": 18
      }
    },
    "234": {
      name: "V1\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "5$105:76:1:5",
        "2": "5$105:77:1:5",
        "3": "5$105:78:1:5"
      }
    },
    "235": {
      name: "\u65F6\u5149\u7A7F\u68AD\u673A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "236": {
      name: "\u795E\u79D8\u7684\u5929\u5916\u6765\u5BA2",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "237": {
      name: "\u660E\u661F\u7684\u7279\u8BAD",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "238": {
      name: "\u795E\u5947\u7684\u5B9D\u5C71",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "239": {
      name: "\u64CE\u5929\uFF08\u6536\u96C6\u82AF\u7247\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "240": {
      name: "\u64CE\u5929\uFF08\u6536\u96C6\u87BA\u6BCD\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "241": {
      name: "\u64CE\u5929\uFF08\u6536\u96C6\u9F7F\u8F6E\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "242": {
      name: "\u64CE\u5929\uFF08\u6536\u96C6\u6DA1\u8F6E\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "243": {
      name: "\u4FEE\u590D\u64CE\u5929",
      auto: true,
      on: true,
      pre: [
        239,
        240,
        241,
        242
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "244": {
      name: "\u5931\u7A83\u7684\u56FE\u7EB8",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "245": {
      name: "\u5B88\u62A4\u5A01\u9707\u53F7",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "246": {
      name: "\u549A\u549A\u7684\u9080\u8BF7",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "247": {
      name: "\u51B0\u5C01\u7684\u9738\u5929",
      auto: false,
      on: true,
      pre: [
        236
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        5,
        6,
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "248": {
      name: "\u9707\u5929\u7684\u80CC\u53DB",
      auto: false,
      on: true,
      pre: [
        247
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "249": {
      name: "\u795E\u5947\u7684\u5E7B\u5149\u7CBE\u7075",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "250": {
      name: "\u8C1C\u4E4B\u7CBE\u7075",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "251": {
      name: "\u652F\u6301\u9707\u5929",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "252": {
      name: "\u6700\u540E\u7684\u961F\u53CB",
      auto: false,
      on: true,
      pre: [
        236,
        247,
        248
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "253": {
      name: "\u4F19\u4F34\u4E0E\u8FC7\u53BB",
      auto: false,
      on: true,
      pre: [
        250
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "254": {
      name: "\u953B\u70BC\u4E4B\u5854",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "255": {
      name: "\u5E7B\u5149\u7CBE\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "256": {
      name: "900\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "257": {
      name: "900\u6218\u6597\u529B\u6307\u5F15",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "258": {
      name: "2400\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "259": {
      name: "2800\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "260": {
      name: "3000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "261": {
      name: "3200\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "262": {
      name: "3400\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "263": {
      name: "3600\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "264": {
      name: "3800\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "265": {
      name: "4000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "266": {
      name: "4000\u6218\u6597\u529B\u6307\u5F15",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "268": {
      name: "4200\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "269": {
      name: "4400\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "270": {
      name: "4600\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "271": {
      name: "4800\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "272": {
      name: "5000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "273": {
      name: "\u5BFB\u627E\u5149\u7CBE\u7075",
      auto: false,
      on: true,
      pre: [
        236,
        247,
        248,
        252
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "274": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A17",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:64:10|105:74:1",
        "2": "200:2:3|105:74:1",
        "3": "4:192:5|105:74:1",
        "4": "4:184:5|105:74:1",
        "5": "4:194:5|105:74:1"
      }
    },
    "275": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A18",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:64:10|105:74:1",
        "2": "200:4:5|105:74:1",
        "3": "4:189:5|105:74:1",
        "4": "4:185:10|105:74:1",
        "5": "4:195:5|105:74:1"
      }
    },
    "276": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A19",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:73:10|105:74:1",
        "2": "200:3:7|105:74:1",
        "3": "4:191:10|105:74:1",
        "4": "4:186:10|105:74:1",
        "5": "4:196:5|105:74:1"
      }
    },
    "277": {
      name: "V1\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "5$105:54:1:5",
        "2": "5$105:78:1:5",
        "3": "5$105:53:1:5"
      }
    },
    "278": {
      name: "\u5C0F\u5C4B\u953B\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "279": {
      name: "\u5C0F\u8BFA\u4E0E\u963F\u4FEE\u4E4B\u6218",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "280": {
      name: "\u661F\u5149\u7279\u4F7F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "281": {
      name: "\u7EC8\u6781\u4E4B\u6218",
      auto: false,
      on: true,
      pre: [
        279
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "282": {
      name: "\u9F99\u9B42\u7ADE\u6280",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "283": {
      name: "\u793C\u7269\u603B\u52A8\u54581",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "284": {
      name: "\u793C\u7269\u603B\u52A8\u54582",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "285": {
      name: "\u5F3A\u5316\u4E4B\u5854",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "286": {
      name: "\u7EDD\u7248\u5927\u62BD\u5956",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "287": {
      name: "\u632F\u4F5C\u5427\uFF01\u5C0F\u8BFA\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "288": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u66B4\u51FB\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [],
      types: {
        "1": 16,
        "2": 16,
        "3": 11
      },
      params: {
        "1": "70:1",
        "2": "71:1"
      }
    },
    "289": {
      name: "\u5BFB\u627E\u84DD\u9F99",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "290": {
      name: "\u79D8\u5B9D\u5546\u4EBA",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "291": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u9B54\u653B\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [],
      types: {
        "1": 16,
        "2": 16,
        "3": 11
      },
      params: {
        "1": "72:1",
        "2": "73:1"
      }
    },
    "292": {
      name: "\u51B2\u5411\u661F\u795E\u754C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "293": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A110",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:64:10|105:74:1",
        "2": "200:2:3|105:74:1",
        "3": "4:33:5|105:74:1",
        "4": "4:109:5|105:74:1",
        "5": "4:166:5|105:74:1"
      }
    },
    "294": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A111",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:65:10|105:74:1",
        "2": "200:4:5|105:74:1",
        "3": "4:32:5|105:74:1",
        "4": "4:185:10|105:74:1",
        "5": "4:164:5|105:74:1"
      }
    },
    "295": {
      name: "V1\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A112",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 34,
        "2": 34,
        "3": 34,
        "4": 34,
        "5": 34
      },
      params: {
        "1": "4:72:10|105:74:1",
        "2": "200:3:7|105:74:1",
        "3": "4:51:10|105:74:1",
        "4": "4:110:10|105:74:1",
        "5": "4:167:5|105:74:1"
      }
    },
    "296": {
      name: "V1\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A14",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "5$105:76:1:5",
        "2": "5$105:77:1:5",
        "3": "5$105:78:1:5"
      }
    },
    "297": {
      name: "\u8D22\u6E90\u6EDA\u6EDA",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "298": {
      name: "\u661F\u795E\u4F20\u8BF4",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "299": {
      name: "\u62DB\u8D22\u8FDB\u5B9D",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "300": {
      name: "5300\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "301": {
      name: "5600\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "302": {
      name: "6000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "303": {
      name: "6400\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "304": {
      name: "6400\u6218\u6597\u529B\u6307\u5F15",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "305": {
      name: "6800\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "306": {
      name: "7200\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "307": {
      name: "7600\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "308": {
      name: "8000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "309": {
      name: "\u5361\u666E\u53D1\u5A01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "310": {
      name: "\u65B0\u4F19\u4F34\u5C0F\u4E0D",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "311": {
      name: "\u672A\u6765\u4E4B\u4E66",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "312": {
      name: "\u5B88\u62A4\u7CBE\u7075",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "313": {
      name: "\u963F\u5361\u5229\u65AF\u7684\u56DE\u5F52",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "314": {
      name: "\u94F6\u884C\u5EFA\u8BBE",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "315": {
      name: "\u94F6\u884C\u5EFA\u8BBE\uFF08\u94BB\u77F3\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "316": {
      name: "\u6458\u661F\u9AD8\u624B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "317": {
      name: "\u52C7\u62A2\u5305\u5C71(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "318": {
      name: "\u798F\u661F\u9AD8\u7167(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "319": {
      name: "\u8282\u8282\u9AD8\u5347(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "320": {
      name: "\u4E00\u8DEF\u98D8\u7EA2(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "321": {
      name: "\u7EA2\u5305\u62FF\u6765(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "322": {
      name: "\u706D\u4E16\u4E0E\u6551\u4E16",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8
      ],
      end: [
        8
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11
      }
    },
    "323": {
      name: "\u7EA2\u5305\u6D3B\u52A8\u6BCF\u65E5\u5956\u52B1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 19,
        "2": 19,
        "3": 19,
        "4": 19,
        "5": 19
      },
      params: {
        "1": "false|8:4:200000",
        "2": "false|8:4:400000",
        "3": "false|8:4:600000",
        "4": "false|8:4:800000",
        "5": "false|8:4:1000000"
      }
    },
    "324": {
      name: "\u6708\u5706\u4E4B\u591C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "325": {
      name: "\u7CBE\u7075\u56DE\u5F52(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "326": {
      name: "\u52A0\u6CB9\u597D\u5E08\u5F92(\u94BB\u77F3\u4EFB\u52A1)",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "328": {
      name: "\u5BFB\u627E\u672A\u6765\u4E4B\u738B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "329": {
      name: "\u795E\u79D8\u7684\u5E08\u7236",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "330": {
      name: "\u5965\u5947\u597D\u5E08\u5F92",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "331": {
      name: "\u5927\u6218\u706B\u4E91\u5927\u738B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "332": {
      name: "\u5168\u660E\u661F\u6218\u573A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "333": {
      name: "\u5C0F\u5929\u7684\u8EAB\u4E16\u4E4B\u8C1C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "334": {
      name: "\u6700\u5F3A\u5BB6\u65CF",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        1,
        2,
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "335": {
      name: "\u5BFB\u627E\u672A\u6765\u4E4B\u738B(\u9886\u9F99\u73E0)",
      auto: true,
      on: true,
      pre: [
        328
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "336": {
      name: "\u5927\u6218\u706B\u4E91\u5927\u738B(\u9886\u9F99\u73E0)",
      auto: true,
      on: true,
      pre: [
        331
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "337": {
      name: "\u5C0F\u5929\u7684\u8EAB\u4E16\u4E4B\u8C1C(\u9886\u9F99\u73E0)",
      auto: true,
      on: true,
      pre: [
        333
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "338": {
      name: "\u771F\u5047\u9F99\u57CE\u5C3D\u5934",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "339": {
      name: "\u9F99\u57CE\u5B9D\u85CF\u73B0\uFF08\u94BB\u77F3\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "340": {
      name: "\u771F\u5047\u9F99\u57CE\u5C3D\u5934(\u9886\u9F99\u73E0)",
      auto: true,
      on: true,
      pre: [
        338
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "341": {
      name: "\u5C0F\u5929\u7684\u6289\u62E9",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "342": {
      name: "\u9F99\u57CE\u76DB\u5178\u4E4B\u4F20\u8BF4",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "343": {
      name: "\u9F99\u57CE\u5DC5\u5CF0\u4E4B\u6218",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "344": {
      name: "\u5C0F\u5929=\u672A\u6765\u4E4B\u738B\u7684N\u4E2A\u8BC1\u636E\uFF08\u6D3B\u52A8\uFF09",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "345": {
      name: "\u5C0F\u5929\u7684\u6289\u62E9(\u9886\u9F99\u73E0)",
      auto: true,
      on: true,
      pre: [
        341
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "346": {
      name: "\u9F99\u57CE\u4E89\u9738\uFF08\u94BB\u77F3\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "347": {
      name: "\u9886\u53D6\u5C0F\u5929\u8EAB\u4E16\u7684\u793C\u5305\uFF09",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "348": {
      name: "\u76DB\u5178\u4F7F\u8005",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "349": {
      name: "\u9F99\u57CE\u76DB\u5178\u4E4B\u65C5",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "350": {
      name: "\u7EDD\u5883\uFF01\u795E\u79D8\u5C11\u5E74\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "351": {
      name: "\u6211\u662F\u6700\u5F3A\u7CBE\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "352": {
      name: "\u840C\u50F5\u5C38",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "353": {
      name: "\u5468\u5E74\u68A6\u60F3\u6811\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "354": {
      name: "\u51DD\u805A\u516D\u7075\u4E4B\u529B",
      auto: false,
      on: true,
      pre: [
        350
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "356": {
      name: "\u5F3A\u5316\u7CBE\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "357": {
      name: "\u840C\u529B\u8F6C\u5316",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "358": {
      name: "\u953B\u70BC\u7CBE\u7075",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "359": {
      name: "\u822A\u6D77\u8FD0\u5B9D",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "360": {
      name: "\u661F\u795E\u9986\u730E\u661F\u4E00\u6B21",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "361": {
      name: "\u70BC\u91D1\u5DE5\u574A\u70B9\u51FB\u9B54\u65B9",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "370": {
      name: "\u6218\u6597\u5427\uFF0C\u5E1D\u91CA\u5929",
      auto: false,
      on: true,
      pre: [
        354
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "371": {
      name: "\u5C0F\u8BFAVS\u5723\u5149\u7FBD",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 12,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "372": {
      name: "\u5C0F\u708EVS\u6697\u5F71\u7FFC",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "373": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "4:63:10#4:64:10|105:74:3"
      }
    },
    "374": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "4:74:10#4:66:10|105:74:3"
      }
    },
    "375": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "200:1:3#200:2:2|105:74:3"
      }
    },
    "376": {
      name: "V2\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "3$105:355:1:3",
        "2": "3$105:356:1:3",
        "3": "3$105:357:1:3"
      }
    },
    "377": {
      name: "\u963F\u4FEEVS\u75BE\u96F7\u5203",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "378": {
      name: "\u5C0F\u5929VS\u51B0\u5C01\u76FE",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "379": {
      name: "\u68A6\u4E4B\u94A2\u94C1\u610F\u5FD7",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10
      ],
      end: [
        10
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11,
        "8": 11,
        "9": 11,
        "10": 11
      }
    },
    "380": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A14",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "4:173:10#4:66:10|105:74:3"
      }
    },
    "381": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A15",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "200:1:3#200:3:2|105:74:3"
      }
    },
    "382": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A16",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "4:65:10#4:72:10|105:74:3"
      }
    },
    "383": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A17",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "4:174:10#4:74:10|105:74:3"
      }
    },
    "384": {
      name: "V2\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A18",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "200:4:3#200:3:2|105:74:3"
      }
    },
    "385": {
      name: "V2\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "3$105:380:1:3",
        "2": "3$105:381:1:3",
        "3": "3$105:382:1:3"
      }
    },
    "386": {
      name: "\u68A6\u4E4B\u4E0D\u8D25\u6218\u795E",
      auto: false,
      on: true,
      pre: [
        379
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "387": {
      name: "\u5E26\u5468\u7329\u7329\u6253\u602A-\u6253\u602A\u5C9B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 25
      },
      params: {
        "1": "true|54:1:3"
      }
    },
    "388": {
      name: "\u5E26\u5468\u7329\u7329\u6253\u602A-\u6843\u56ED\u5D16\u58C1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 25
      },
      params: {
        "1": "true|168:2,4:3"
      }
    },
    "389": {
      name: "\u5E26\u5468\u7329\u7329\u6253\u602A-\u661F\u7A7A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 25
      },
      params: {
        "1": "true|46:1,2:3"
      }
    },
    "390": {
      name: "\u5E26\u5468\u7329\u7329\u6253\u602A-\u661F\u754C\u4E4B\u95E8",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 25
      },
      params: {
        "1": "true|140:1,3:3"
      }
    },
    "391": {
      name: "\u840C\u5730\u76D8\u5F00\u5EFA\u6D3B\u52A8",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 18
      }
    },
    "392": {
      name: "\u5965\u4E49\u2022\u767E\u70BC\u91D1\u521A",
      auto: false,
      on: true,
      pre: [
        386
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "393": {
      name: "\u5965\u4E49\u2022\u5B88\u62A4\u5929\u4F7F",
      auto: false,
      on: true,
      pre: [
        392
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "394": {
      name: "\u5965\u4E49\u2022\u6B7B\u795E\u7FF1\u7FD4",
      auto: false,
      on: true,
      pre: [
        393
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "395": {
      name: "\u5723\u517D\u8FF7\u8E2A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "396": {
      name: "\u964D\u670D\u5723\u517D\u7684\u5C11\u5E74",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "397": {
      name: "\u6700\u5F3A\u7684\u7EC4\u5408",
      auto: false,
      on: true,
      pre: [
        396
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "398": {
      name: "V2\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 26,
        "2": 26,
        "3": 26
      },
      params: {
        "1": "3$105:380:1:3",
        "2": "3$105:381:1:3",
        "3": "3$105:382:1:3"
      }
    },
    "399": {
      name: "\u6FC0\u6218\u960E\u7F57\u4E4B\u68EE\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        400
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "400": {
      name: "\u738B\u724C\u6218\u961F\u7684\u961F\u53CB",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "401": {
      name: "\u6FC0\u6218\u960E\u7F57\u4E4B\u68EE\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        399
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "402": {
      name: "\u4E94\u738B\u540E\u63F4\u90E8\u961F1",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "403": {
      name: "\u4E94\u738B\u540E\u63F4\u90E8\u961F2",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 18
      }
    },
    "404": {
      name: "\u5C0F\u9A97\u5B50\uFF1F\u5C0F\u5149\u8F6E",
      auto: false,
      on: true,
      pre: [
        1,
        400
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "405": {
      name: "\u5B88\u62A4\u5149\u8F6E\u79D8\u5883",
      auto: false,
      on: true,
      pre: [
        1,
        404
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "406": {
      name: "\u795E\u901F\u7ADE\u8D5B\uFF08\u4E0A\uFF09",
      auto: false,
      on: true,
      pre: [
        400
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "407": {
      name: "\u795E\u901F\u7ADE\u8D5B\uFF08\u4E0B\uFF09",
      auto: false,
      on: true,
      pre: [
        406
      ],
      steps: [
        1
      ],
      end: [],
      types: {
        "1": 11
      }
    },
    "408": {
      name: "\u708E\u795E\u5730\u57DF\u7684\u5C0F\u9B54\u9B3C",
      auto: false,
      on: true,
      pre: [
        1,
        400
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "409": {
      name: "\u51B3\u6218\u5F71\u4E4B\u738B\u8005",
      auto: false,
      on: true,
      pre: [
        1,
        400,
        408
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "410": {
      name: "\u8FDB\u51FB\uFF01\u4E94\u4E3B\u5BA0",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "411": {
      name: "\u62D2\u7EDD\u5916\u6302",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "412": {
      name: "\u9177\u62C9\u517D\u8D85\u8FDB\u5316",
      auto: false,
      on: true,
      pre: [
        410
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "413": {
      name: "\u7206\u7206\u9F99\u8D85\u8FDB\u5316",
      auto: false,
      on: true,
      pre: [
        412
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "414": {
      name: "\u84DD\u84DD\u9732\u8D85\u8FDB\u5316",
      auto: false,
      on: true,
      pre: [
        413
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "416": {
      name: "\u67E5\u770B\u5546\u57CE",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "417": {
      name: "\u6355\u4E00\u6761\u9C7C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "418": {
      name: "\u6539\u9020\u7CBE\u7075\u5929\u8D4B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "419": {
      name: "\u9886\u53D6\u5728\u7EBF60\u5206\u5956\u52B1",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "420": {
      name: "\u7A7A\u4E2D\u8C6A\u793C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "421": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u95EA\u907F\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 16,
        "2": 16,
        "3": 11
      },
      params: {
        "1": "91:1",
        "2": "92:1"
      }
    },
    "422": {
      name: "\u98DE\u7FFC\u732B\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "423": {
      name: "\u53D8\u6545\uFF01\u9F99\u708E\u79BB\u5F00\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "424": {
      name: "\u5F00\u542F\uFF01\u521B\u754C\u5C71\u4E4B\u8DEF\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "425": {
      name: "\u9AD8\u7EA7\u6253\u602A\u5C9B\u6253\u602A",
      auto: true,
      on: true,
      pre: [],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 25
      },
      params: {
        "1": "false|94:1,2,3,4,5,6,7:1"
      }
    },
    "426": {
      name: "\u5929\u96F7\u8003\u9A8C\u4E0E\u5371\u673A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "427": {
      name: "\u7A81\u7834\uFF01\u51B0\u5C01\u4E4B\u9053\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "428": {
      name: "\u6781\u5149\u4E4B\u738B\u7684\u79D8\u5BC6",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "429": {
      name: "\u66B4\u6012\u7684\u9B3C\u96C4\u4E4B\u738B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "430": {
      name: "\u4E0E\u9171\u6CB9\u6218\u6597",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 25
      },
      params: {
        "1": "false|94:2:5"
      }
    },
    "431": {
      name: "\u4E0E\u5176\u4ED6\u5C0F\u5965\u5947\u7EC4\u961F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "432": {
      name: "\u5F3A\u5203\uFF0C\u5251\u4E4B\u950B\u8292\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "433": {
      name: "\u53CB\u8C0A\u7684\u529B\u91CF",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "434": {
      name: "\u81EA\u6211\u7684\u7A81\u7834",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "435": {
      name: "\u5B9E\u529B\u7684\u8003\u9A8C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "436": {
      name: "\u6838\u5FC3\u8BD5\u70BC",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 19
      },
      params: {
        "1": "true|4:618:100"
      }
    },
    "437": {
      name: "\u83B7\u5F97\u5C0F\u51A5",
      auto: true,
      on: true,
      pre: [
        432,
        433,
        434,
        435,
        436
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "438": {
      name: "\u521B\u754C\u5DC5\u5CF0\u5BF9\u51B3",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6,
        7
      ],
      end: [
        7
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11,
        "7": 11
      }
    },
    "441": {
      name: "\u5B66\u4E60\u95EF\u5854",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "442": {
      name: "\u5B66\u4E60\u6253\u602A",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "443": {
      name: "\u5B66\u4E60\u8D2D\u4E70\u5546\u57CE\u670D\u88C5",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "444": {
      name: "\u5B66\u4E60\u98DE\u884C",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "445": {
      name: "\u5B66\u4E60\u519C\u573A\u79CD\u690D",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "446": {
      name: "\u5B66\u4E60\u822A\u6D77",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "447": {
      name: "\u5B66\u4E60\u5F3A\u5316\u5929\u8D4B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "448": {
      name: "\u5B66\u4E60\u730E\u53D6\u661F\u795E",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "449": {
      name: "\u5B66\u4E60\u4F7F\u7528\u5E08\u5F92\u7CFB\u7EDF",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "450": {
      name: "\u5B66\u4E60\u5BB6\u65CF\u529F\u80FD",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "451": {
      name: "\u5947\u9047\uFF01\u5FC3\u4E4B\u5723\u57DF\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "452": {
      name: "\u5C0F\u5FC3\u5F00\u5FC3\u503C\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "453": {
      name: "\u8FDB\u5316\u5427\uFF01\u53CB\u60C5\u6218\u5FC3\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "454": {
      name: "\u5347\u7EA7\u5854\u95EF\u5173\u4E00\u6B21",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "455": {
      name: "\u6311\u6218\u4E00\u6B21\u5965\u5947\u6218\u9635",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "456": {
      name: "\u53D8\u8EAB\u96EA\u7403\u4E00\u6B21",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "457": {
      name: "\u738B\u8005\u4E4B\u5149\uFF01\u754C\u7687\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "458": {
      name: "\u5171\u9E23\uFF01\u7EAF\u771F\u6218\u5FC3\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "459": {
      name: "\u5C0F\u7A7A\uFF01\u6218\u6C14\u521D\u663E\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "460": {
      name: "\u5C0F\u7A7A\u83B7\u5F97-\u80D6\u565C\u565C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "461": {
      name: "\u5C0F\u7A7A\u83B7\u5F97-\u725B\u5C0FT",
      auto: true,
      on: true,
      pre: [
        460
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "462": {
      name: "\u5C0F\u7A7A\u83B7\u5F97-\u5934\u6761\u65FA",
      auto: true,
      on: true,
      pre: [
        461
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "463": {
      name: "\u5C0F\u7A7A\u83B7\u5F97-\u9ED1\u7C73",
      auto: true,
      on: true,
      pre: [
        462
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "464": {
      name: "\u5C0F\u7A7A\u83B7\u5F97-\u94BB\u5708\u5708",
      auto: true,
      on: true,
      pre: [
        463
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "465": {
      name: "\u7A7A\u7687\u4E4B\u82F1\u96C4\u6218\u6C14",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "466": {
      name: "\u82F1\u96C4\u5C9B\u521D\u9047\u5C0F\u5E7B",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "467": {
      name: "\u840C\u5BA0\u5854",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "468": {
      name: "\u5BF9\u6218\u591C\u6708\u9F99\u738B",
      auto: false,
      on: true,
      pre: [
        466
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "469": {
      name: "\u6C34\u9F99\u4E4B\u5883\u7684\u9738\u738B",
      auto: false,
      on: true,
      pre: [
        468
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "470": {
      name: "\u51B3\u6218\u5149\u7FFC\u5927\u5929\u4F7F",
      auto: false,
      on: true,
      pre: [
        466,
        468,
        469
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "471": {
      name: "V3\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        1
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "4:63:10|105:74:3"
      }
    },
    "472": {
      name: "V3\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        1
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "4:66:10|105:74:3"
      }
    },
    "473": {
      name: "V3\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        1
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "4:173:10|105:74:3"
      }
    },
    "474": {
      name: "V3\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A14",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        1
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "4:82:10|105:74:3"
      }
    },
    "475": {
      name: "V3\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A15",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        1
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "4:174:10|105:74:3"
      }
    },
    "476": {
      name: "V3\u5BB6\u65CF\u6599\u7406\u5E08\u4EFB\u52A16",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        1
      ],
      types: {
        "1": 34,
        "2": 11
      },
      params: {
        "1": "23:0:2|105:74:3"
      }
    },
    "477": {
      name: "\u8FDB\u5165\u7ECF\u9A8C\u901A\u5929\u5854",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "478": {
      name: "\u8FDB\u5165\u82F1\u96C4\u5C9B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "479": {
      name: "\u89C9\u9192\uFF01\u5E7B\u7687\u795E\u5C5E\u6027\uFF01",
      auto: false,
      on: true,
      pre: [
        470
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "480": {
      name: "\u627E\u56DE\u5BC6\u7801",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2
      ],
      end: [
        2
      ],
      types: {
        "1": 11,
        "2": 11
      }
    },
    "481": {
      name: "\u795E\u79D8\u52B2\u654C\u2014\u5C0F\u5143",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "482": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A11",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "483": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A12",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "484": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A13",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "485": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A14",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "486": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A15",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "487": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A16",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "488": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A17",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "489": {
      name: "V3\u5BB6\u65CF\u6218\u58EB\u4EFB\u52A18",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 34
      },
      params: {
        "1": "null|105:1301:1"
      }
    },
    "490": {
      name: "\u8FDB\u5165\u5965\u5947\u9053\u9986",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "491": {
      name: "\u5965\u5947\u9053\u9986\u65B0\u624B\u6307\u5F15",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "492": {
      name: "\u70BD\u5149\u4E4B\u67F1\u7684\u795E\u4F7F",
      auto: false,
      on: true,
      pre: [
        481
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "493": {
      name: "\u5BA0\u7269\u56ED",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "494": {
      name: "\u5C0F\u5143\u7684\u6289\u62E9",
      auto: false,
      on: true,
      pre: [
        492
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "495": {
      name: "\u5C0F\u8BFA\u83B7\u5F97-\u54C6\u54C6\u5494",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "496": {
      name: "\u5C0F\u8BFA\u83B7\u5F97-\u4E94\u6708\u5929",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "497": {
      name: "\u5C0F\u8BFA\u83B7\u5F97-\u7C73\u6DC7\u6DCB",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "498": {
      name: "\u5C0F\u8BFA\u83B7\u5F97-\u6CF0\u683C",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "499": {
      name: "\u963F\u4FEE\u83B7\u5F97-\u5E7B\u5149\u5723\u4E9A\u7279",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "500": {
      name: "\u963F\u4FEE\u83B7\u5F97-\u58D5",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "501": {
      name: "\u963F\u4FEE\u83B7\u5F97-\u661F\xB7\u4E0D\u6B7B\u661F",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "502": {
      name: "\u5C0F\u8BFA\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        495,
        496,
        497,
        498
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "503": {
      name: "\u963F\u4FEE\u83B7\u5F97",
      auto: true,
      on: true,
      pre: [
        499,
        500,
        501
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "504": {
      name: "\u5965\u5947\u653B\u7565-\u5C0F\u8BFA",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "505": {
      name: "\u8FDB\u5165\u9177\u70AB\u79EF\u5206\u6FC0\u6597\u573A",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "506": {
      name: "8500\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "507": {
      name: "9000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "508": {
      name: "9500\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "509": {
      name: "10000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "510": {
      name: "10500\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "511": {
      name: "11000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "512": {
      name: "11500\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "513": {
      name: "12000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "514": {
      name: "13000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "515": {
      name: "14000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "516": {
      name: "15000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "517": {
      name: "16000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "518": {
      name: "17000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "519": {
      name: "18000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "520": {
      name: "19000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "521": {
      name: "20000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "522": {
      name: "20300\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "523": {
      name: "20600\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "524": {
      name: "20900\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "525": {
      name: "21200\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "526": {
      name: "21500\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "527": {
      name: "21800\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "528": {
      name: "22100\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "529": {
      name: "22400\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "530": {
      name: "22700\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "531": {
      name: "23000\u6218\u6597\u529B",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "532": {
      name: "\u661F\u795E\u754C\u7684\u65B0\u738B\u8005",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "533": {
      name: "\u8FDB\u5165\u5C01\u795E\u5854\u5175\u4E4B\u6BBF\u4E00\u6B21",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "534": {
      name: "\u5BF9\u51B3\u661F\u4E4B\u961F",
      auto: false,
      on: true,
      pre: [
        532
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "535": {
      name: "\u53BB\u6218\u6597\u529B\u6D6E\u7A7A\u5C9B\uFF0C\u8FDB\u5165\u661F\u5143\u8FF7\u5BAB",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "536": {
      name: "\u738B\u4F4D\u4E4B\u4E89",
      auto: false,
      on: true,
      pre: [
        534
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "538": {
      name: "\u661F\u795E\u738B\u7684\u8003\u9A8C",
      auto: false,
      on: true,
      pre: [
        536
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "541": {
      name: "\u65B0\u65C5\u7A0B\uFF01\u5E7D\u7A7A\u4E4B\u57CE\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "542": {
      name: "\u5C0F\u4E94\u738B\u662F\u654C\u4EBA\uFF1F\uFF01",
      auto: false,
      on: true,
      pre: [
        541
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "543": {
      name: "\u53C2\u52A0\u8FDC\u5F81\u4E09\u56FD",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "544": {
      name: "\u53BB\u62CD\u5356\u4E2D\u5FC3",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "545": {
      name: "\u6E05\u6CC9\u5ECA\u6865\u7684\u5371\u673A",
      auto: false,
      on: true,
      pre: [
        542
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "546": {
      name: "\u5965\u5947\u653B\u7565-\u963F\u4FEE",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "547": {
      name: "\u5206\u88C2\u7684\u5F00\u59CB",
      auto: false,
      on: true,
      pre: [
        545
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "548": {
      name: "\u5C0F\u672B\u7684\u771F\u9762\u76EE",
      auto: false,
      on: true,
      pre: [
        547
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "549": {
      name: "\u5C0F\u672B\u7684\u795E\u5947\u529B\u91CF",
      auto: false,
      on: true,
      pre: [
        548
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "550": {
      name: "\u7ADE\u6280\u573A\u6218\u6597",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "551": {
      name: "\u795E\u517D\u4E4B\u8C37\u7684\u5C11\u5E74",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "552": {
      name: "\u505A\u51FA\u4E00\u9053\u9753\u6C64",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "553": {
      name: "\u505A\u51FA\u4E00\u9053\u6C99\u62C9",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "554": {
      name: "\u505A\u51FA\u4E00\u9053\u4E3B\u98DF",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "555": {
      name: "\u505A\u51FA\u4E00\u9053\u5C0F\u7092",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "556": {
      name: "\u5BF9\u6218\u795E\u517D\u6218\u8292",
      auto: false,
      on: true,
      pre: [
        551
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "557": {
      name: "\u8FDB\u5165\u5965\u5947\u5C0F\u53A8",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "558": {
      name: "\u8FCE\u6218\u6697\u5F71\u4E4B\u5B50",
      auto: false,
      on: true,
      pre: [
        551,
        556
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "559": {
      name: "\u65B0\u624B\u6218\u8230-\u6210\u4E3AVIP",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [],
      end: [],
      types: {
        "1": 11
      }
    },
    "560": {
      name: "\u65B0\u624B\u6218\u8230-\u5B8C\u6210",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [],
      end: [],
      types: {
        "1": 11
      }
    },
    "561": {
      name: "\u7EA6\u5B9A\u4E4B\u6218\uFF01",
      auto: false,
      on: true,
      pre: [
        558
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "562": {
      name: "\u6765\u81EA\u5F02\u661F\u7403\u7684\u8D85\u4EBA",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "563": {
      name: "\u53C2\u52A0\u8FDC\u5F81\u5927\u9646",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "564": {
      name: "\u82CF\u9192\u5427\uFF01\u5C0F\u672B\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "565": {
      name: "\u76EE\u6807\uFF01\u542F\u6E90\u661F\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "566": {
      name: "\u6218\u6597\u5427\uFF01\u672B\u708E\uFF01",
      auto: false,
      on: true,
      pre: [
        564
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        3,
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "567": {
      name: "\u6708\u5F71\u4E0B\u7684\u5947\u9047\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "568": {
      name: "\u89C9\u9192\uFF01\u5C0F\u6708\u738B\uFF01",
      auto: false,
      on: true,
      pre: [
        567
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "569": {
      name: "\u82CF\u9192\u7684\u90AA\u6076\uFF01",
      auto: false,
      on: true,
      pre: [
        568
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "570": {
      name: "\u6708\u5F71\u7EC8\u7ED3\u6218\uFF01",
      auto: false,
      on: true,
      pre: [
        569
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "571": {
      name: "\u5965\u5947\u57CE\u7684\u602A\u7269\u811A\u5370",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "572": {
      name: "\u5BBF\u654C\uFF01\u5927\u5730\u4E3B\u5BB0\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "573": {
      name: "\u5B9D\u85CF\u4E4B\u65C5",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "574": {
      name: "\u5B66\u4E60\u529B\u5B9E\u9A8C\u5BA4",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "575": {
      name: "\u89C9\u9192\uFF01\u5723\u5149\u98DE\u9F99\uFF01",
      auto: false,
      on: true,
      pre: [
        572
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "576": {
      name: "\u590D\u6D3B\u7684\u6697\u5F71\u5927\u5E1D\uFF1F",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "577": {
      name: "\u5BBF\u547D\u4E4B\u6218",
      auto: false,
      on: true,
      pre: [
        572,
        575
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "578": {
      name: "\u5B66\u4E60\u9635\u578B\u3010\u547D\u4E2D\u9635\u3011",
      auto: false,
      on: true,
      pre: [],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 16,
        "2": 16,
        "3": 11
      },
      params: {
        "1": "95:1",
        "2": "96:1"
      }
    },
    "579": {
      name: "\u9677\u9631\u4E0E\u7EDD\u5883",
      auto: false,
      on: true,
      pre: [
        576
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "580": {
      name: "\u7EC8\u7AE0\uFF01\u6700\u5F3A\u7684\u7B2C\u4E00\uFF01",
      auto: false,
      on: true,
      pre: [
        572,
        575,
        577
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "581": {
      name: "\u4FEE\u8BFA\u5408\u4F53\uFF01",
      auto: false,
      on: true,
      pre: [
        579
      ],
      steps: [
        1,
        2,
        3
      ],
      end: [
        3
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11
      }
    },
    "582": {
      name: "\u521D\u9047\u51B0\u57CE\u5C0F\u574F\u86CB",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "583": {
      name: "\u673A\u667A\u5BF9\u6218\u51A5\u9B44",
      auto: false,
      on: true,
      pre: [
        582
      ],
      steps: [
        1,
        2,
        3,
        4,
        5,
        6
      ],
      end: [
        6
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11,
        "6": 11
      }
    },
    "584": {
      name: "\u53D8\u5F3A\u5427\uFF01\u51B0\u7075\u738B\uFF01",
      auto: false,
      on: true,
      pre: [
        582,
        583
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "585": {
      name: "\u5929\u964D\u7CBE\u7075",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "586": {
      name: "\u9B3C\u738B\u7684\u5B9D\u7269",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "587": {
      name: "\u7A7A\u4E2D\u6FC0\u6218",
      auto: false,
      on: true,
      pre: [
        585
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "588": {
      name: "\u9ED1\u6697\u590D\u82CF",
      auto: false,
      on: true,
      pre: [
        587
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "589": {
      name: "\u5DC5\u5CF0\u5BF9\u51B3",
      auto: false,
      on: true,
      pre: [
        588
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "590": {
      name: "\u5973\u738B\u6D3E\u5BF9",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "591": {
      name: "\u5165\u754C\uFF01\u80C6\u5C0F\u9B3C\u4F19\u4F34\uFF01",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "592": {
      name: "\u5BFB\u627E\u9635\u672F\u5E08\u767D\u661F",
      auto: false,
      on: true,
      pre: [
        591
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "593": {
      name: "\u5B9D\u77F3\u63A2\u9669",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "594": {
      name: "\u706B\u4E4B\u542F\u8499\u5E08",
      auto: false,
      on: true,
      pre: [
        592
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "595": {
      name: "\u67E5\u770B\u4E00\u6B21\u8D4F\u91D1PK\u5927\u8D5B\u6D3B\u52A8",
      auto: true,
      on: true,
      pre: [
        1
      ],
      steps: [
        1
      ],
      end: [
        1
      ],
      types: {
        "1": 11
      }
    },
    "596": {
      name: "\u6B63\u9762\u4EA4\u950B",
      auto: false,
      on: true,
      pre: [
        594
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "597": {
      name: "\u5723\u8BDE\u613F\u671B\u4E4B\u5FC3",
      auto: false,
      on: true,
      pre: [
        1
      ],
      steps: [
        1,
        2,
        3,
        4,
        5
      ],
      end: [
        5
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11,
        "5": 11
      }
    },
    "598": {
      name: "\u706B\u706B\u7684\u82F1\u96C4\u5E08\u7236",
      auto: false,
      on: true,
      pre: [
        596
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    },
    "599": {
      name: "\u5371\u673A\uFF01\u9B54\u517D\u89E3\u5C01\uFF01",
      auto: false,
      on: true,
      pre: [
        598
      ],
      steps: [
        1,
        2,
        3,
        4
      ],
      end: [
        4
      ],
      types: {
        "1": 11,
        "2": 11,
        "3": 11,
        "4": 11
      }
    }
  };

  // server/src/game/sfs2014/tasks.ts
  var QUESTS = tasks2014_default;
  var DOING = 2;
  var FINISH = 3;
  function questsOf(p) {
    return p.record.tasks ??= {};
  }
  function wire(id, q) {
    return { tsk: `${id}_${q.step}`, s: q.s, ed: q.ed, t: q.t, at: q.at, ft: q.ft };
  }
  function push(s, id, q, ct, x = null) {
    s.sendBytes(S.ext({ _cmd: "6_4", ut: wire(id, q), ct, x }), `6_4 ${id}_${q.step} ct ${ct}`);
  }
  function canStart(p, id) {
    const def = QUESTS[id];
    if (!def || !def.on || !def.steps.length) return false;
    const all = questsOf(p);
    if (all[id]) return false;
    return def.pre.every((pre) => all[pre]?.s === FINISH);
  }
  function open(w, s, p, id) {
    if (!canStart(p, id)) return false;
    const q = { step: QUESTS[id].steps[0], s: DOING, ed: "", t: 0, at: Math.floor(w.now().getTime() / 1e3), ft: 0 };
    questsOf(p)[id] = q;
    push(s, id, q, 1);
    return true;
  }
  function openAuto(w, s, p) {
    for (const id of Object.keys(QUESTS)) if (QUESTS[id].auto) open(w, s, p, id);
  }
  function reward(id) {
    const n = QUESTS[id].steps.length;
    return [[MONEY, JIN_BI, Math.min(1e3, 100 + 50 * n)]];
  }
  var PET_REWARDS = { "1": [22, 5] };
  var ITEM_REWARDS = {};
  var STARTERS = [4, 1, 7];
  var NEWBIE_VERSION = 2012;
  function giveStarter(s, p, data) {
    if (bagOf(p).some((x) => STARTERS.includes(x.id))) return;
    const race = STARTERS.includes(Number(data)) ? Number(data) : 1;
    if (givePet(s, p, race, 5)) announce(s, [[TYPE_PET, race, 1]], -1);
  }
  function advance(w, s, p, id, step, data) {
    const q = questsOf(p)[id];
    const def = QUESTS[id];
    if (!q || !def || q.s !== DOING || q.step !== step) return false;
    if (id === "0" && step === 1) giveStarter(s, p, data);
    const at = def.steps.indexOf(step);
    if (def.end.includes(step) || at < 0 || at === def.steps.length - 1) {
      q.s = FINISH;
      q.t += 1;
      q.ft = Math.floor(w.now().getTime() / 1e3);
      q.ed = data ?? q.ed;
      const set = -(Number(id) * 100 + step);
      const pet = PET_REWARDS[id];
      if (pet && givePet(s, p, pet[0], pet[1])) announce(s, [[TYPE_PET, pet[0], 1]], set);
      change(s, p, [...reward(id), ...ITEM_REWARDS[id] ?? []], set);
      if (FORMATION_QUESTS[id]) learnFormation(s, p, FORMATION_QUESTS[id]);
      push(s, id, q, 3);
      openAuto(w, s, p);
    } else {
      q.step = def.steps[at + 1];
      q.ed = "";
      push(s, id, q, 2, data ?? null);
    }
    return true;
  }
  function key(tsk) {
    const m = /^(\d+)_(\d+)$/.exec(String(tsk ?? ""));
    return m ? [m[1], Number(m[2])] : null;
  }
  function questEvent(w, s, p, kind, petId) {
    let changed = false;
    for (const [id, q] of Object.entries(questsOf(p))) {
      if (q.s !== DOING) continue;
      const def = QUESTS[id];
      const type = def?.types[String(q.step)];
      const want = kind === "catch" ? [14] : kind === "task" ? [16] : [15, 30];
      if (!type || !want.includes(type)) continue;
      const param = (def.params?.[String(q.step)] ?? "").split("|").pop() ?? "";
      const [ids, count] = param.split(":");
      const list = (ids ?? "").split(",").map(Number).filter(Boolean);
      if (list.length && !list.includes(petId)) continue;
      const need = Math.max(1, Number(count) || 1);
      const done = (Number(q.ed) || 0) + 1;
      if (done >= need) advance(w, s, p, id, q.step, String(done));
      else {
        q.ed = String(done);
        push(s, id, q, 2);
      }
      changed = true;
    }
    return changed;
  }
  function installTasks(w) {
    w.on("TaskExtension.6_0", async (s, p) => {
      if (p.record.newbie !== NEWBIE_VERSION) {
        let ended = false;
        for (const id of ["0", "1"]) {
          const q = questsOf(p)[id];
          if (q && q.s === DOING) {
            q.s = FINISH;
            q.t += 1;
            q.ft = Math.floor(w.now().getTime() / 1e3);
            ended = true;
          }
        }
        if (questsOf(p)["0"] || questsOf(p)["1"] || bagOf(p).length) p.record.newbie = NEWBIE_VERSION;
        if (ended) await w.save(p);
      }
      s.sendBytes(S.ext({ _cmd: "6_0", tl: Object.entries(questsOf(p)).map(([id, q]) => wire(id, q)) }), "6_0");
    });
    w.on("TaskExtension.6_1", async (s, p, params) => {
      const id = String(params.tid ?? "");
      const ok3 = open(w, s, p, id);
      s.sendBytes(S.ext({ _cmd: "6_1", tid: Number(id), r: ok3 ? 0 : 1 }), "6_1");
      if (ok3) await w.save(p);
    });
    w.on("TaskExtension.6_6", async (s, p, params) => {
      const ids = String(params.tids ?? "").split(",").filter(Boolean);
      let any = false;
      for (const id of ids) any = open(w, s, p, id) || any;
      s.sendBytes(S.ext({ _cmd: "6_6" }), "6_6");
      if (any) await w.save(p);
    });
    const step = async (s, p, params) => {
      const k = key(params.tsk);
      if (!k) return;
      const xt = params.xt;
      if (advance(w, s, p, k[0], k[1], Array.isArray(xt) ? xt.join(",") : void 0)) await w.save(p);
    };
    w.on("TaskExtension.6_2", step);
    w.on("TaskExtension.6_8", step);
    w.on("TaskExtension.6_3", async (s, p, params) => {
      const id = String(params.tid ?? "");
      const q = questsOf(p)[id];
      if (!q || q.s !== DOING) return;
      delete questsOf(p)[id];
      push(s, id, { ...q, s: 4 }, 4);
      await w.save(p);
    });
    w.on("TaskExtension.6_7", async (s, p, params) => {
      const k = key(params.tsk);
      const q = k && questsOf(p)[k[0]];
      if (!q || !k || q.step !== k[1]) return;
      q.ed = String(params.xt ?? "");
      push(s, k[0], q, 2);
      await w.save(p);
    });
  }

  // server/src/game/sfs2014/data/answers2014.json
  var answers2014_default = {
    "1008_20200717_vtq_0": {
      module: "m_vip_vipservice",
      shape: {
        ti: []
      }
    },
    "1008_20200717_vtq_A": {
      module: "m_vip_vipservice",
      shape: {
        ti: []
      }
    },
    "100_0_0": {
      module: "m_petpark_petparkservice",
      shape: {
        aoList: [],
        gi: {
          kc: 0,
          land: "",
          pmr: 0,
          pv: 0,
          tc: 0
        },
        info: [],
        myRank: 0,
        pv: 0,
        rank: []
      }
    },
    "100_0_2": {
      module: "m_petpark_petparkservice",
      shape: {
        aoList: [],
        info: [],
        myRank: 0,
        pv: 0,
        rank: []
      }
    },
    "100_0_3": {
      module: "m_petpark_petparkservice",
      shape: {
        aoList: [],
        info: [],
        myRank: 0,
        pv: 0,
        rank: []
      }
    },
    "100_0_4": {
      module: "m_petpark_petparkservice",
      shape: {
        aoList: [],
        info: [],
        myRank: 0,
        pv: 0,
        rank: []
      }
    },
    "100_0_5": {
      module: "m_petpark_petparkservice",
      shape: {
        s: ""
      }
    },
    "100_11_0": {
      module: "m_petpark_petparkservice",
      shape: {
        fi: [],
        gp: []
      }
    },
    "100_13_0": {
      module: "m_petpark_petparkservice",
      shape: {
        pt: 0,
        rfc: 0
      }
    },
    "100_1_0": {
      module: "m_petpark_petparkservice",
      shape: {
        info: []
      }
    },
    "100_1_1": {
      module: "m_petpark_petparkservice",
      shape: {
        dft: 0,
        info: [],
        nru: 0
      }
    },
    "100_1_13": {
      module: "m_petpark_petparkservice",
      shape: {
        ao: {
          fi: 0,
          ie: 0,
          ieg: 0,
          rci: 0,
          sll: 0
        }
      }
    },
    "100_1_2": {
      module: "m_petpark_petparkservice",
      shape: {
        ao: {
          fi: {
            fi: 0,
            hi: 0,
            rci: 0,
            se: 0,
            sl: 0
          },
          ie: 0
        }
      }
    },
    "100_1_3": {
      module: "m_petpark_petparkservice",
      shape: {
        ao: {
          ie: 0,
          rci: 0,
          sll: 0
        }
      }
    },
    "100_1_6": {
      module: "m_petpark_petparkservice",
      shape: {
        exInfo: {
          rci: 0
        }
      }
    },
    "100_2_0": {
      module: "m_petpark_petparkservice",
      shape: {
        gp: 0,
        info: [],
        rfc: 0
      }
    },
    "100_2_3": {
      module: "m_petpark_petparkservice",
      shape: {
        raceId: 0,
        sbPetId: 0
      }
    },
    "100_2_8": {
      module: "m_petpark_petparkservice",
      shape: {
        info: []
      }
    },
    "100_6_0": {
      module: "m_petpark_petparkservice",
      shape: {
        aoList: [],
        info: [],
        myRank: 0,
        pv: 0,
        rank: []
      }
    },
    "100_6_1": {
      module: "m_petpark_petparkservice",
      shape: {
        bs: 0,
        ky: 0
      }
    },
    "100_6_A": {
      module: "m_petpark_petparkservice",
      shape: {
        ao: {
          sc: 0
        }
      }
    },
    "1042_2": {
      module: "m_chatv2_chatservicev2",
      shape: {
        data: {
          id: 0
        }
      }
    },
    "1044_6": {
      module: "m_chatv2_chatservicev2",
      shape: {
        data: {
          channel: 0,
          messages: 0,
          window: {
            nickname: 0,
            peerDuoDuoId: 0,
            unreadTotal: 0
          }
        }
      }
    },
    "107_00": {
      module: "m_interactext_activity20140523_sendpetpresent_sendpetpresent",
      shape: {
        hpr: 0,
        info: {
          dsc: 0,
          gmp: 0,
          hfs: 0,
          lwr: 0,
          lzdl: 0,
          rcw: 0,
          twr: 0,
          tzdl: 0,
          yvsc: 0
        },
        yvrm: 0
      }
    },
    "107_4": {
      module: "m_interactext_activity20140523_sendpetpresent_sendpetpresent",
      shape: {
        l: 0
      }
    },
    "107_5": {
      module: "m_interactext_activity20140523_sendpetpresent_sendpetpresent",
      shape: {
        l: 0
      }
    },
    "107_7": {
      module: "m_interactext_activity20140523_sendpetpresent_sendpetpresent",
      shape: {
        battlePower: 0,
        faceId: 0,
        gender: 0,
        gift: 0,
        giftDesc: 0,
        guardStoneId: 0,
        level: 0,
        name: 0,
        raceId: 0,
        starGodPower: 0,
        starGodSlotSequence: 0,
        v: 0
      }
    },
    "108_1": {
      module: "h_aoqisafe",
      shape: {
        addHudIcon: 0,
        deleteHudIcon: 0,
        getChildByName: 0,
        getHudIcon: 0,
        getRedirectUrl: 0,
        gotoAndStop: 0,
        hgpa: 0,
        icgddcb: 0,
        icgvp: 0,
        ihbddc: 0,
        ihbmb: 0,
        ihbmp: 0,
        ihbrn: 0,
        ihbwx: 0,
        ipwda: 0,
        k: 0,
        mark: 0,
        mobileNo: 0,
        parent: {
          removeChild: 0
        },
        qis: 0,
        qs: 0,
        sid: 0,
        ssi: {
          lc: 0,
          ngt: 0
        },
        ssqi: 0,
        x: 0,
        y: 0
      }
    },
    "108_9": {
      module: "h_aoqisafe",
      shape: {
        ql: 0
      }
    },
    "109_107_1": {
      module: "act_goldclubpointparty",
      shape: {
        rc: 0
      }
    },
    "110_4_0": {
      module: "act_togetherfight",
      shape: {
        ao: {
          hr: 0,
          ht: 0
        },
        bsc: 0,
        mhp: 0,
        zn: {
          dhp: 0,
          dn: 0,
          lst: 0
        }
      }
    },
    "110_4_1": {
      module: "act_togetherfight",
      shape: {
        ao: {
          rk: []
        }
      }
    },
    "110_4_5": {
      module: "act_togetherfight",
      shape: {
        ao: {
          rk: [],
          sz: 0
        },
        rl: [],
        s: 0,
        tmr: 0
      }
    },
    "110_4_A": {
      module: "act_togetherfight",
      shape: {
        ao: {
          dn: 0,
          hi: 0,
          m: 0
        }
      }
    },
    "110_4_C": {
      module: "act_togetherfight",
      shape: {
        ao: {
          nn: ""
        }
      }
    },
    "110_4_E": {
      module: "act_togetherfight",
      shape: {
        ao: {
          dhp: 0
        }
      }
    },
    "115_178_0": {
      module: "m_arenav3_arenav3service",
      shape: {
        ac: 0,
        lac: 0,
        lwc: 0,
        ra: [],
        ri: 0,
        si: 0,
        wc: 0
      }
    },
    "129_0": {
      module: "m_ridev2_ridev2",
      shape: {
        ic: 0,
        rc: 0,
        uc: 0
      }
    },
    "129_0_0": {
      module: "m_ridev2_ridev2",
      shape: {
        dt: 0,
        lst: 0,
        sbt: 0,
        st: 0,
        tt: 0
      }
    },
    "129_1_0": {
      module: "m_ridev2_ridev2",
      shape: {
        rr: {
          e: 0,
          i: 0,
          l: 0
        }
      }
    },
    "129_1_1": {
      module: "m_ridev2_ridev2",
      shape: {
        rr: {
          e: 0,
          i: 0,
          l: 0
        }
      }
    },
    "129_1_2": {
      module: "m_ridev2_ridev2",
      shape: {
        close: 0
      }
    },
    "129_2": {
      module: "m_ridev2_ridev2",
      shape: {
        my: 0,
        rl: 0,
        rs: 0
      }
    },
    "129_3_0": {
      module: "m_ridev2_ridev2",
      shape: {
        b: []
      }
    },
    "129_A": {
      module: "m_ridev2_ridev2",
      shape: {
        i: 0
      }
    },
    "129_B": {
      module: "m_ridev2_ridev2",
      shape: {
        ic: 0
      }
    },
    "129_C": {
      module: "m_ridev2_ridev2",
      shape: {
        i: 0
      }
    },
    "129_D": {
      module: "m_ridev2_ridev2",
      shape: {
        rc: []
      }
    },
    "129_E": {
      module: "m_ridev2_ridev2",
      shape: {
        i: 0
      }
    },
    "12_1": {
      module: "m_questionbank_questionbank",
      shape: {
        q: []
      }
    },
    "16_15": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_17": {
      module: "m_arena_arenaservice",
      shape: {
        res: 0
      }
    },
    "16_18": {
      module: "m_arena_arenaservice",
      shape: {
        e: 0
      }
    },
    "16_1_0": {
      module: "m_arenav3_arenav3service",
      shape: {
        n: 0,
        nn: 0,
        t: 0
      }
    },
    "16_1_1": {
      module: "m_arena_arenaservice",
      shape: {
        ln: 0,
        lnn: 0,
        wn: 0,
        wnn: 0
      }
    },
    "16_1_10": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_11": {
      module: "m_arena_arenaservice",
      shape: {
        addJzNum: 0,
        addSgNum: 0,
        ci: 0
      }
    },
    "16_1_12": {
      module: "m_arena_arenaservice",
      shape: {
        cf: {
          hs: 0,
          id: 0,
          lv: 0,
          ps: 0,
          zdl: 0
        },
        cl: 0,
        isd: 0,
        si: 0,
        sp: 0
      }
    },
    "16_1_13": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_16": {
      module: "m_arena_arenaservice",
      shape: {
        tlsb: 0
      }
    },
    "16_1_17": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_18": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_19": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_2": {
      module: "m_arena_arenaservice",
      shape: {
        cl: {
          b: 0,
          c: 0,
          l: 0,
          lfa: 0
        },
        cr: "",
        dp: "",
        fao: {
          cl: {
            b: 0,
            c: 0,
            czt: 0,
            l: 0
          },
          fi: 0,
          fmi: {
            b: 0,
            hgb: 0,
            p: 0,
            z: 0
          },
          ps: {
            pps: [],
            tp: 0
          },
          si: 0,
          ss: 0,
          t: 0,
          tps: 0,
          trg: 0,
          z: 0,
          zao: 0,
          zi: 0
        },
        fi: {
          g: 0,
          h: [],
          p: 0,
          w: 0
        },
        gpc: 0,
        li: {
          b: 0,
          g: 0,
          h: 0,
          p: 0,
          z: 0
        },
        lsif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        p: 0,
        season: 0,
        sif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        w: 0,
        z: 0,
        zl: [],
        zs: [],
        zt: 0
      }
    },
    "16_1_20": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_3": {
      module: "m_arena_arenaservice",
      shape: {
        ao: {
          cl: {
            b: 0,
            c: 0,
            l: 0,
            lfa: 0
          },
          cr: "",
          dp: "",
          fi: {
            g: 0,
            h: [],
            p: 0,
            w: 0
          },
          gpc: 0,
          li: {
            b: 0,
            g: 0,
            h: 0,
            p: 0,
            z: 0
          },
          lsif: {
            wtp: 0,
            wtr: 0,
            wtz: 0
          },
          p: 0,
          season: 0,
          sif: {
            wtp: 0,
            wtr: 0,
            wtz: 0
          },
          w: 0,
          z: 0,
          zl: [],
          zs: [],
          zt: 0
        },
        mzdl: 0
      }
    },
    "16_1_A": {
      module: "m_arena_arenaservice",
      shape: {
        tlsb: 0
      }
    },
    "16_1_B": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_C": {
      module: "m_arena_arenaservice",
      shape: {
        cl: {
          b: 0,
          c: 0,
          l: 0,
          lfa: 0
        },
        cr: "",
        dp: "",
        fi: {
          g: 0,
          h: [],
          p: 0,
          w: 0
        },
        gpc: 0,
        li: {
          b: 0,
          g: 0,
          h: 0,
          p: 0,
          z: 0
        },
        lsif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        p: 0,
        season: 0,
        sif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        w: 0,
        z: 0,
        zl: [],
        zs: [],
        zt: 0
      }
    },
    "16_1_D": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_E": {
      module: "m_arena_arenaservice",
      shape: {
        cl: {
          b: 0,
          c: 0,
          l: 0,
          lfa: 0
        },
        cr: "",
        dp: "",
        fi: {
          g: 0,
          h: [],
          p: 0,
          w: 0
        },
        gpc: 0,
        li: {
          b: 0,
          g: 0,
          h: 0,
          p: 0,
          z: 0
        },
        lsif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        p: 0,
        season: 0,
        sif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        w: 0,
        z: 0,
        zl: [],
        zs: [],
        zt: 0
      }
    },
    "16_1_F": {
      module: "m_arena_arenaservice",
      shape: {
        a: 0,
        bt: {
          bi: 0
        },
        cl: {
          b: 0,
          c: 0,
          l: 0,
          lfa: 0
        },
        cr: "",
        dp: "",
        fao: {
          z: 0
        },
        fi: {
          g: 0,
          h: [],
          p: 0,
          w: 0
        },
        gpc: 0,
        li: {
          b: 0,
          g: 0,
          h: 0,
          p: 0,
          z: 0
        },
        lsif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        p: 0,
        season: 0,
        sif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        w: 0,
        z: 0,
        zl: [],
        zs: [],
        zt: 0
      }
    },
    "16_1_G": {
      module: "m_arena_arenaservice",
      shape: {
        br: 0
      }
    },
    "16_1_H": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_I": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_K": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_1_L": {
      module: "m_arena_arenaservice",
      shape: {
        cl: {
          c: 0,
          l: 0
        }
      }
    },
    "16_1_M": {
      module: "m_arena_arenaservice",
      shape: {
        zl: []
      }
    },
    "16_24_1": {
      module: "m_arenav3_arenav3service",
      shape: {
        ln: 0,
        lnn: 0,
        wn: 0,
        wnn: 0
      }
    },
    "16_24_2": {
      module: "m_arenav3_arenav3service",
      shape: {
        pcoa1: 0,
        pcoa2: 0,
        pcod1: 0,
        pcod2: 0,
        sweep: 0
      }
    },
    "16_24_E": {
      module: "m_arenav3_arenav3service",
      shape: {
        a: 0,
        br: {
          bi: 0,
          wft: 0
        },
        z: 0
      }
    },
    "16_24_M": {
      module: "m_arenav3_arenav3service",
      shape: {
        jd: 0,
        ld: 0
      }
    },
    "16_24_P": {
      module: "m_arenav3_arenav3service",
      shape: {
        basicDescription: "",
        limit: 0,
        originPrice: 0,
        raceIds: [],
        rewardParams: "",
        rewardType: "",
        serverIndex: 0,
        sortIndex: 0
      }
    },
    "16_3_0": {
      module: "m_arena_arenaservice",
      shape: {
        dgs: 0
      }
    },
    "16_3_1": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_3_2": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_3_3": {
      module: "m_arena_arenaservice",
      shape: {
        af: {
          cfi: 0,
          fms: []
        },
        agf: 0
      }
    },
    "16_3_4": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_3_5": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_3_6": {
      module: "m_arena_arenaservice",
      shape: {
        a: 0,
        bt: {
          bi: 0
        },
        cl: {
          b: 0,
          c: 0,
          l: 0,
          lfa: 0
        },
        cr: "",
        dp: "",
        fao: {
          cl: {
            b: 0,
            c: 0,
            czt: 0,
            l: 0
          },
          fi: 0,
          fmi: {
            b: 0,
            hgb: 0,
            p: 0,
            z: 0
          },
          ps: {
            pps: [],
            tp: 0
          },
          si: 0,
          ss: 0,
          t: 0,
          tps: 0,
          trg: 0,
          z: 0,
          zao: 0,
          zi: 0
        },
        fi: {
          g: 0,
          h: [],
          p: 0,
          w: 0
        },
        gpc: 0,
        li: {
          b: 0,
          g: 0,
          h: 0,
          p: 0,
          z: 0
        },
        lsif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        p: 0,
        season: 0,
        sif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        w: 0,
        z: 0,
        zl: [],
        zs: [],
        zt: 0
      }
    },
    "16_4_2": {
      module: "m_arena_arenaservice",
      shape: {
        pl: []
      }
    },
    "16_5_0": {
      module: "m_arena_arenaservice",
      shape: {}
    },
    "16_5_2": {
      module: "m_arena_arenaservice",
      shape: {
        a: 0,
        bt: {
          bi: 0
        },
        cl: {
          b: 0,
          c: 0,
          l: 0,
          lfa: 0
        },
        cr: "",
        dp: "",
        fao: {
          cl: {
            b: 0,
            c: 0,
            czt: 0,
            l: 0
          },
          fi: 0,
          fmi: {
            b: 0,
            hgb: 0,
            p: 0,
            z: 0
          },
          ps: {
            pps: [],
            tp: 0
          },
          si: 0,
          ss: 0,
          t: 0,
          tps: 0,
          trg: 0,
          z: 0,
          zao: 0,
          zi: 0
        },
        fi: {
          g: 0,
          h: [],
          p: 0,
          w: 0
        },
        gpc: 0,
        li: {
          b: 0,
          g: 0,
          h: 0,
          p: 0,
          z: 0
        },
        lsif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        p: 0,
        season: 0,
        sif: {
          wtp: 0,
          wtr: 0,
          wtz: 0
        },
        w: 0,
        z: 0,
        zl: [],
        zs: [],
        zt: 0
      }
    },
    "16_9": {
      module: "m_arena_arenaservice",
      shape: {
        res: 0
      }
    },
    "17_10": {
      module: "m_userdata_userdataservice",
      shape: {
        um: 0
      }
    },
    "17_9": {
      module: "m_userdata_userdataservice",
      shape: {
        mx: 0
      }
    },
    "18_3": {
      module: "gameservice",
      shape: {
        g: 0,
        pc: 0
      }
    },
    "21_0_A": {
      module: "m_vipgift_vipgift",
      shape: {
        l: []
      }
    },
    "21_0_C": {
      module: "m_vipgift_vipgift",
      shape: {
        apply: 0,
        m: 0
      }
    },
    "21_1": {
      module: "m_vip_vipservice",
      shape: {
        eblv: 0,
        info: 0,
        lv: 0,
        s: 0
      }
    },
    "21_1_1": {
      module: "m_interactext_restoration_restoration",
      shape: {
        cv: 0,
        ifs: []
      }
    },
    "21_2": {
      module: "m_vip_vipservice",
      shape: {
        infos: []
      }
    },
    "27_100_10": {
      module: "m_shoppingpoint_shoppingpointservice",
      shape: {
        a: []
      }
    },
    "27_100_2": {
      module: "m_shoppingpoint_shoppingpointservice",
      shape: {
        li: 0
      }
    },
    "27_100_3": {
      module: "m_shoppingpoint_shoppingpointservice",
      shape: {
        id: 0,
        li: 0
      }
    },
    "27_100_8": {
      module: "m_shoppingpoint_shoppingpointservice",
      shape: {
        lc: 0,
        rs: []
      }
    },
    "2_26_1": {
      module: "m_interactext_activity20140718_sigilofsky_sigilofsky",
      shape: {
        info: {
          dif: 0,
          hc: 0,
          wbc: 0
        },
        isChallenge: 0
      }
    },
    "2_26_2": {
      module: "m_interactext_activity20140718_sigilofsky_sigilofsky",
      shape: {
        d: 0
      }
    },
    "2_26_3": {
      module: "m_interactext_activity20140718_sigilofsky_sigilofsky",
      shape: {
        d: 0
      }
    },
    "2_26_5": {
      module: "m_interactext_activity20140718_sigilofsky_sigilofsky",
      shape: {
        br: {
          currentTarget: 0
        },
        d: 0
      }
    },
    "2_26_7": {
      module: "m_interactext_activity20140718_sigilofsky_sigilofsky",
      shape: {
        br: {
          currentTarget: 0
        }
      }
    },
    "2_29_1": {
      module: "kingroadnew",
      shape: {
        br: {
          win: 0
        }
      }
    },
    "2_29_12": {
      module: "kingroadnew",
      shape: {
        br: 0,
        cf: 0,
        currentTarget: 0,
        isWin: 0
      }
    },
    "2_29_5": {
      module: "kingroadnew",
      shape: {
        ge: 0
      }
    },
    "2_29_7": {
      module: "kingroadnew",
      shape: {
        pes: []
      }
    },
    "2_4_0": {
      module: "m_stargodv3_stargodservice",
      shape: {
        getParam: 0,
        sgl: []
      }
    },
    "2_4_A": {
      module: "m_stargodv3_stargodservice",
      shape: {
        iac: 0,
        sgcs: 0,
        sgl: [],
        sgls: 0,
        sgms: 0
      }
    },
    "2_4_B": {
      module: "m_stargodv3_stargodservice",
      shape: {
        m: 0,
        mi: 0,
        pi: 0,
        sgms: 0
      }
    },
    "2_4_C": {
      module: "m_stargodv3_stargodservice",
      shape: {
        ids_f: 0,
        ids_p: 0,
        msg: {
          id: 0
        }
      }
    },
    "2_4_D": {
      module: "m_stargodv3_stargodservice",
      shape: {
        ids: 0
      }
    },
    "2_4_E": {
      module: "m_stargodv3_stargodservice",
      shape: {
        si: 0
      }
    },
    "2_4_F": {
      module: "m_stargodv3_stargodservice",
      shape: {
        sg: {
          ce: 0,
          di: 0,
          id: 0,
          lv: 0,
          p: 0,
          sg: {
            id: 0,
            sg: 0
          }
        }
      }
    },
    "2_4_G": {
      module: "m_stargodv3_stargodservice",
      shape: {
        id: 0,
        msg: {
          ce: 0,
          id: 0,
          lv: 0
        },
        si: 0,
        starGodUniquePack: 0,
        stopImmediatePropagation: 0
      }
    },
    "2_4_H": {
      module: "m_stargodv3_stargodservice",
      shape: {
        si: 0
      }
    },
    "2_4_I": {
      module: "m_stargodv3_stargodservice",
      shape: {
        si: 0
      }
    },
    "2_4_J": {
      module: "m_stargodv3_stargodservice",
      shape: {
        id: 0,
        msg: {
          ce: 0,
          id: 0,
          lv: 0
        },
        si: 0,
        starGodUniquePack: 0
      }
    },
    "2_4_K": {
      module: "m_stargodv3_stargodservice",
      shape: {
        sgcs: 0
      }
    },
    "2_4_L": {
      module: "m_stargodv3_stargodservice",
      shape: {
        si: 0
      }
    },
    "2_4_M": {
      module: "m_stargodv3_stargodservice",
      shape: {
        si: 0
      }
    },
    "2_4_N": {
      module: "m_stargodv3_stargodservice",
      shape: {
        m: 0,
        sgms: 0
      }
    },
    "2_4_Q": {
      module: "m_stargodv3_stargodservice",
      shape: {
        ids: 0
      }
    },
    "2_4_T": {
      module: "m_stargodv3_stargodservice",
      shape: {
        m: 0,
        pis: 0
      }
    },
    "2_9_0": {
      module: "h_kungfudao",
      shape: {
        hb: 0
      }
    },
    "2_9_1": {
      module: "h_kungfudao",
      shape: {
        br: 0,
        kungfu: 0,
        rc: 0,
        si: 0
      }
    },
    "2_9_2": {
      module: "h_kungfudao",
      shape: {
        br: 0,
        kungfu: 0,
        rc: 0,
        si: 0
      }
    },
    "33_2": {
      module: "m_interactext_sailcompetition_sailcompetition",
      shape: {
        id: 0,
        res: 0
      }
    },
    "33_3": {
      module: "m_interactext_sailcompetition_sailcompetition",
      shape: {
        ids: []
      }
    },
    "35_1": {
      module: "sceneservice",
      shape: {
        res: 0
      }
    },
    "37_139_1": {
      module: "m_interactext_getxiaolan_getxiaolan",
      shape: {
        cd: 0,
        in: 0,
        su: 0,
        tt: 0
      }
    },
    "37_143_2": {
      module: "xiaoyanevolve",
      shape: {
        dr: 0,
        rr: 0
      }
    },
    "37_143_3": {
      module: "xiaoyanevolve",
      shape: {
        dr: 0,
        rr: 0
      }
    },
    "37_149_1": {
      module: "xiaoyanevolve",
      shape: {
        fc: 0,
        nd: 0,
        rc: 0,
        sc: 0,
        tc: 0,
        tst: 0,
        v: 0
      }
    },
    "37_149_3": {
      module: "xiaoyanevolve",
      shape: {
        br: {
          win: 0
        },
        d: 0
      }
    },
    "37_149_4": {
      module: "xiaoyanevolve",
      shape: {
        br: {
          win: 0
        },
        d: 0
      }
    },
    "37_149_5": {
      module: "xiaoyanevolve",
      shape: {
        br: 0
      }
    },
    "37_155_1": {
      module: "xiaoyanevolve",
      shape: {
        ae: 0,
        dbt: 0,
        tt: 0
      }
    },
    "37_155_3": {
      module: "xiaoyanevolve",
      shape: {
        br: {
          win: 0
        },
        currentTarget: {
          removeEventListener: 0
        },
        win: 0
      }
    },
    "37_155_5": {
      module: "xiaoyanevolve",
      shape: {
        br: 0
      }
    },
    "37_155_6": {
      module: "xiaoyanevolve",
      shape: {
        br: 0
      }
    },
    "37_157_1": {
      module: "xiaoyanevolve",
      shape: {
        ae: 0,
        ff: 0
      }
    },
    "37_157_4": {
      module: "xiaoyanevolve",
      shape: {
        br: {
          win: 0
        },
        win: 0
      }
    },
    "37_162_1": {
      module: "act_athleticsstar",
      shape: {
        af: {
          ts: 0
        },
        cf: {
          mr: 0,
          ri: 0
        },
        gb: [],
        tv: 0
      }
    },
    "37_164_1": {
      module: "m_interactext_flywingcat_flywingcat",
      shape: {
        ae: 0,
        fg: 0,
        fx: 0,
        jy: 0,
        zx: 0
      }
    },
    "37_165_7": {
      module: "superdreammonster",
      shape: {
        bloodDigit: {
          gotoAndStop: 0
        },
        lifeDigit: {
          gotoAndStop: 0
        }
      }
    },
    "37_165_8": {
      module: "superdreammonster",
      shape: {
        bloodDigit: {
          gotoAndStop: 0
        },
        lifeDigit: {
          gotoAndStop: 0
        }
      }
    },
    "37_193_1": {
      module: "friendshippower",
      shape: {
        cd: 0,
        it: 0
      }
    },
    "37_210_1": {
      module: "m_interactext_loyalheart_loyalheart",
      shape: {
        cd: 0,
        dt: 0,
        etfh: 0,
        etzh: 0,
        fc: 0,
        fh: 0,
        ft: 0,
        fzdl: 0,
        gocd: 0,
        gog: 0,
        gtcd: 0,
        igo: 0,
        wt: 0,
        xx: 0
      }
    },
    "37_210_3": {
      module: "m_interactext_loyalheart_loyalheart",
      shape: {
        fc: 0,
        gocd: 0,
        gtcd: 0
      }
    },
    "37_210_4": {
      module: "m_interactext_loyalheart_loyalheart",
      shape: {
        fc: 0,
        gocd: 0,
        gtcd: 0
      }
    },
    "37_233_1": {
      module: "m_interactext_holydragon_holydragon",
      shape: {
        br: 0,
        td: 0
      }
    },
    "37_274_8": {
      module: "fightonebosscommon",
      shape: {
        gotoAndStop: 0
      }
    },
    "37_316_1": {
      module: "m_interactext_activity20140711_xiaomingfriend_xiaomingfriend",
      shape: {
        info: {
          exp: 0,
          isGet: 0,
          moqieCount: 0,
          shouhu: 0,
          transferCount: 0,
          yongqi: 0,
          zhizuo: 0
        }
      }
    },
    "37_316_4": {
      module: "m_interactext_activity20140711_xiaomingfriend_xiaomingfriend",
      shape: {
        result: 0
      }
    },
    "37_316_7": {
      module: "m_interactext_activity20140711_xiaomingfriend_xiaomingfriend",
      shape: {
        hasExp: 0
      }
    },
    "37_336_0": {
      module: "act_ancientpetexp",
      shape: {
        ao: {
          exp: 0,
          ls: [],
          ptm: 0,
          sp: 0
        }
      }
    },
    "37_336_1": {
      module: "act_ancientpetexp",
      shape: {
        ao: {
          sp: 0
        }
      }
    },
    "37_336_2": {
      module: "act_ancientpetexp",
      shape: {
        lu: 0
      }
    },
    "37_336_3": {
      module: "act_ancientpetexp",
      shape: {
        ge: 0
      }
    },
    "37_338_0": {
      module: "act_petturnback",
      shape: {
        an: 0,
        dg: 0,
        ft: 0,
        se: 0
      }
    },
    "37_338_1": {
      module: "act_petturnback",
      shape: {
        se: 0
      }
    },
    "37_338_4": {
      module: "act_petturnback",
      shape: {
        se: 0
      }
    },
    "37_338_5": {
      module: "act_petturnback",
      shape: {
        dg: 0
      }
    },
    "37_338_6": {
      module: "act_petturnback",
      shape: {
        lv: 0
      }
    },
    "37_338_8": {
      module: "act_petturnback",
      shape: {
        dg: 0
      }
    },
    "37_344_0": {
      module: "act_flytomoon",
      shape: {
        cd: 0,
        gp: 0,
        hg: 0,
        mcn: 0,
        ti: 0
      }
    },
    "37_344_1": {
      module: "act_flytomoon",
      shape: {
        apply: 0
      }
    },
    "37_346_1": {
      module: "act_investmentplan",
      shape: {
        info: {
          fd: 0,
          fzdl: 0,
          hgg: 0,
          mzdl: 0,
          sd: 0,
          si: 0,
          szdl: 0
        }
      }
    },
    "37_346_2": {
      module: "act_investmentplan",
      shape: {
        fd: 0
      }
    },
    "37_348_0": {
      module: "act_healthysoup",
      shape: {
        cd: 0,
        gp: 0,
        he: 0,
        mst: 0,
        st: 0,
        ti: 0
      }
    },
    "37_348_9": {
      module: "act_healthysoup",
      shape: {
        eao: [
          {}
        ]
      }
    },
    "37_351_0": {
      module: "act_lightenholypower",
      shape: {
        ao: {
          bs: [],
          cd: 0,
          ps: 0,
          tm: 0
        }
      }
    },
    "37_353_0": {
      module: "act_expppp",
      shape: {
        ao: {
          oal: [],
          tg: 0
        }
      }
    },
    "37_353_A": {
      module: "act_expppp",
      shape: {
        nn: 0,
        t: 0,
        un: 0
      }
    },
    "37_354_0": {
      module: "act_activestar",
      shape: {
        ao: {
          bs: [],
          sc: 0,
          tis: "",
          tm: []
        },
        cv: 0,
        gi: 0,
        v: 0
      }
    },
    "37_354_3": {
      module: "act_activestar",
      shape: {
        ge: 0
      }
    },
    "37_355_0": {
      module: "act_vip2thyearsfiveking",
      shape: {
        scs: 0
      }
    },
    "37_361_1": {
      module: "act_holyspiritpet",
      shape: {
        addFrameScript: 0,
        al: 0,
        gotoAndPlay: 0,
        rn: 0,
        stop: 0
      }
    },
    "37_361_2": {
      module: "act_holyspiritpet",
      shape: {
        bh: 0,
        br: 0,
        id: 0
      }
    },
    "37_384_1": {
      module: "gameking",
      shape: {
        er: {
          ds: 0
        }
      }
    },
    "37_92_2": {
      module: "act_activestar",
      shape: {
        ao: {
          bs: [],
          sc: 0,
          tis: "",
          tm: []
        },
        cv: 0,
        gi: 0,
        mr: 0,
        mv: 0,
        ri: 0,
        ts: 0,
        v: 0
      }
    },
    "439_1": {
      module: "m_interactext_xinshengadmit_xinshengadmit",
      shape: {
        extr: 0
      }
    },
    "439_2": {
      module: "m_interactext_xinshengadmit_xinshengadmit",
      shape: {
        extr: 0
      }
    },
    "62_2": {
      module: "m_questionbank_questionbank",
      shape: {
        al: 0,
        q: 0
      }
    },
    "62_5": {
      module: "m_questionbank_questionbank",
      shape: {
        showDeleteCardPanel: 0
      }
    },
    "62_A": {
      module: "m_questionbank_questionbank",
      shape: {
        l: {
          ct: 0,
          di: 0,
          dt: 0,
          gf: 0,
          gt: 0,
          lc: "",
          li: 0,
          rd: 0,
          sn: 0,
          st: 0,
          tt: 0
        }
      }
    },
    "7_1G": {
      module: "m_familytalk_familytalk",
      shape: {
        a: {
          c: ""
        },
        d: ""
      }
    },
    "7_2_0": {
      module: "m_familytalk_familytalk",
      shape: {
        c: 0,
        ecis: 0,
        m: [],
        nnc: 0,
        s: 0,
        t: 0
      }
    },
    "7_2_A": {
      module: "m_familytalk_familytalk",
      shape: {
        ml: []
      }
    },
    "7_2_C": {
      module: "m_familytalk_familytalk",
      shape: {
        ml: []
      }
    },
    "7_2_D": {
      module: "m_familytalk_familytalk",
      shape: {
        ns: []
      }
    },
    "7_9_11": {
      module: "sceneservice",
      shape: {
        rl: 0
      }
    },
    "87_5_5": {
      module: "act_signforsuperlingfeng",
      shape: {
        showPerfectMainPanelByConfig: 0
      }
    },
    "88_10_1": {
      module: "act_givegodattriride",
      shape: {
        ifs: 0
      }
    },
    "88_10_2": {
      module: "act_givegodattriride",
      shape: {
        showWakenSucPanel: 0
      }
    },
    "88_19_1": {
      module: "act_vip2thyearsfiveking",
      shape: {
        ifs: []
      }
    },
    "88_66_0": {
      module: "m_robot_robotassistservice",
      shape: {
        coin: 0,
        days: 0,
        dc: 0,
        gvag: 0,
        hb: [],
        is: 0,
        itemNum: 0,
        rd: {
          ebi: 0,
          ebos: [],
          ebs: [],
          ebt: [],
          ed: 0,
          hb: [],
          hglp: [],
          hgrp: [
            {},
            {},
            {}
          ],
          il: [],
          ld: 0,
          lv: 0,
          ps: [],
          t: 0
        },
        rtp: 0,
        rtpa: 0,
        uri: {
          bgrn: 0,
          cvn: 0,
          cvpgn: 0,
          cvrgn: 0,
          dcn: 0,
          dcrg: 0,
          dcrgn: 0,
          sgrn: 0
        },
        vb: {
          coin: 0,
          days: 0,
          dc: 0,
          gvag: 0,
          hb: [],
          is: 0,
          itemNum: 0,
          rtp: 0,
          rtpa: 0,
          uri: {
            bgrn: 0,
            cvn: 0,
            cvpgn: 0,
            cvrgn: 0,
            dcn: 0,
            dcrg: 0,
            dcrgn: 0,
            sgrn: 0
          },
          wc: 0
        },
        vc: {
          coin: 0,
          days: 0,
          dc: 0,
          gvag: 0,
          hb: [],
          is: 0,
          itemNum: 0,
          rtp: 0,
          rtpa: 0,
          uri: {
            bgrn: 0,
            cvn: 0,
            cvpgn: 0,
            cvrgn: 0,
            dcn: 0,
            dcrg: 0,
            dcrgn: 0,
            sgrn: 0
          },
          wc: 0
        },
        vm: {
          ebi: 0,
          ebos: [],
          ebs: [],
          ebt: [],
          ed: 0,
          hb: [],
          hglp: [],
          hgrp: [
            {},
            {},
            {}
          ],
          il: [],
          ld: 0,
          lv: 0,
          ps: [],
          t: 0
        },
        vp: {
          ebi: 0,
          ebos: [],
          ebs: [],
          ebt: [],
          ed: 0,
          hb: [],
          hglp: [],
          hgrp: [
            {},
            {},
            {}
          ],
          il: [],
          ld: 0,
          lv: 0,
          ps: [],
          t: 0
        },
        wc: 0
      }
    },
    "88_66_0_1": {
      module: "m_robot_robotassistservice",
      shape: {
        lv: 0
      }
    },
    "88_66_0_2": {
      module: "m_robot_robotassistservice",
      shape: {
        lv: 0
      }
    },
    "88_66_2_a": {
      module: "m_robot_robotassistservice",
      shape: {
        "47": 0,
        "48": 0
      }
    },
    "88_66_6_0": {
      module: "m_robot_robotassistservice",
      shape: {
        coin: 0,
        days: 0,
        dc: 0,
        gvag: 0,
        hb: [],
        is: 0,
        itemNum: 0,
        rtp: 0,
        rtpa: 0,
        uri: {
          bgrn: 0,
          cvn: 0,
          cvpgn: 0,
          cvrgn: 0,
          dcn: 0,
          dcrg: 0,
          dcrgn: 0,
          sgrn: 0
        },
        wc: 0
      }
    },
    "88_66_6_1": {
      module: "m_robot_robotassistservice",
      shape: {
        items: 0,
        spec5: 0
      }
    },
    "90_114_1": {
      module: "m_stargodv3_stargodservice",
      shape: {
        ge: 0,
        hfc: 0,
        pe: 0
      }
    },
    "90_114_2": {
      module: "m_stargodv3_stargodservice",
      shape: {
        i: {
          ge: 0,
          pe: 0
        }
      }
    },
    "90_117_1": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        cif: {
          e: 0,
          ga: 0,
          gb: 0
        },
        fif: {
          cd: 0,
          fc: 0
        },
        sifs: 0
      }
    },
    "90_117_11": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        cif: {
          e: 0,
          ga: 0,
          gb: 0
        },
        fif: {
          cd: 0,
          fc: 0
        },
        sifs: 0
      }
    },
    "90_117_12": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        cif: {
          e: 0,
          ga: 0,
          gb: 0
        },
        fif: {
          cd: 0,
          fc: 0
        },
        sifs: 0
      }
    },
    "90_117_2": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        e: 0
      }
    },
    "90_117_4": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        br: 0
      }
    },
    "90_117_7": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        cif: {
          e: 0,
          ga: 0,
          gb: 0
        },
        fif: {
          cd: 0,
          fc: 0
        },
        sifs: 0
      }
    },
    "90_117_8": {
      module: "m_interactext_activity20140711_twoholypets_twoholypets_ext",
      shape: {
        br: 0
      }
    },
    "90_121_0": {
      module: "act_getxinhuang",
      shape: {
        al: 0,
        info: {
          bc: 0,
          d: 0,
          fc1: 0,
          fc2: 0,
          hfl: 0,
          ls: [],
          ns: 0,
          ps: [],
          wc: 0
        }
      }
    },
    "90_121_1": {
      module: "act_getxinhuang",
      shape: {
        br: 0
      }
    },
    "90_121_2": {
      module: "act_getxinhuang",
      shape: {
        al: 0
      }
    },
    "90_121_4": {
      module: "act_getxinhuang",
      shape: {
        br: 0
      }
    },
    "90_121_7": {
      module: "act_getxinhuang",
      shape: {
        al: 0
      }
    },
    "90_121_8": {
      module: "act_getxinhuang",
      shape: {
        spi: 0
      }
    },
    "90_121_9": {
      module: "act_getxinhuang",
      shape: {
        exo: 0
      }
    },
    "90_134_0": {
      module: "act_onediamondexpsurprize",
      shape: {
        rl: []
      }
    },
    "90_134_1": {
      module: "act_onediamondexpsurprize",
      shape: {
        gi: 0
      }
    },
    "90_136_1": {
      module: "act_bramblechallenge",
      shape: {
        ao: {
          dc: 0,
          fc: 0,
          ic: 0,
          ig: []
        }
      }
    },
    "90_136_2": {
      module: "act_bramblechallenge",
      shape: {
        dc: 0,
        ic: 0,
        result: 0
      }
    },
    "90_136_3": {
      module: "act_bramblechallenge",
      shape: {
        prize: 0
      }
    },
    "90_136_7": {
      module: "act_bramblechallenge",
      shape: {
        gc: 0
      }
    },
    "90_140_1": {
      module: "act_delivertag",
      shape: {
        ao: {
          ao: {
            ao: 0,
            cn: 0,
            ig: []
          },
          cn: 0,
          ig: []
        },
        cn: 0,
        ig: []
      }
    },
    "90_140_3": {
      module: "act_delivertag",
      shape: {
        id: 0
      }
    },
    "90_142_1": {
      module: "act_holyspiritpet",
      shape: {
        al: 0,
        ao: {
          sm: 0
        },
        as: [
          {},
          {}
        ],
        bf: [],
        gi: {
          rc: 0
        },
        gl: 0,
        gt: 0,
        ha: 0,
        hgp: 0,
        hp: 0,
        info: {
          al: 0,
          as: [
            {},
            {}
          ],
          bf: [],
          gi: {
            rc: 0
          },
          gl: 0,
          gt: 0,
          ha: 0,
          hgp: 0,
          hp: 0,
          pgi: {
            bs: 0,
            bsi: 0,
            cd: 0,
            cf: 0,
            d: 0,
            gps: [],
            sm: 0
          },
          pui: {
            rgc: 0,
            rlc: 0
          }
        },
        pgi: {
          bs: 0,
          bsi: 0,
          cd: 0,
          cf: 0,
          d: 0,
          gps: [],
          sm: 0
        },
        pui: {
          rgc: 0,
          rlc: 0
        }
      }
    },
    "90_142_15": {
      module: "act_holyspiritpet",
      shape: {
        team: 0
      }
    },
    "90_142_5": {
      module: "act_holyspiritpet",
      shape: {
        index: 0
      }
    },
    "90_142_7": {
      module: "act_holyspiritpet",
      shape: {
        or: 0
      }
    },
    "90_142_A": {
      module: "act_holyspiritpet",
      shape: {
        cf: 0
      }
    },
    "90_143_2": {
      module: "act_mooncase",
      shape: {
        pi: 0
      }
    },
    "90_146_1": {
      module: "act_holyspiritpet",
      shape: {
        info: {
          d: 0,
          gp: 0,
          s: 0,
          w: 0
        }
      }
    },
    "90_149_0": {
      module: "act_mingyechallenge",
      shape: {
        ao: {
          bc: 0,
          cd: 0,
          cs: 0,
          cub: 0,
          igp: 0
        }
      }
    },
    "90_149_1": {
      module: "act_mingyechallenge",
      shape: {
        bc: 0,
        br: {
          win: 0
        },
        cd: 0,
        cs: 0,
        cub: 0,
        igp: 0
      }
    },
    "90_150_1": {
      module: "act_xuandouzhiwang",
      shape: {
        info: {
          c: "",
          cd: 0,
          e: 0,
          n: "",
          nn: "",
          nnc: "",
          p: 0,
          w: 0
        }
      }
    },
    "90_150_2": {
      module: "act_xuandouzhiwang",
      shape: {
        battleResult: {
          winerTeamId: 0
        },
        br: {
          target: 0
        },
        info: {
          c: "",
          cd: 0,
          e: 0,
          n: "",
          nn: "",
          nnc: "",
          p: 0,
          w: 0
        }
      }
    },
    "90_150_3": {
      module: "act_xuandouzhiwang",
      shape: {
        info: {
          c: "",
          cd: 0,
          e: 0,
          n: "",
          nn: "",
          nnc: "",
          p: 0,
          w: 0
        }
      }
    },
    "90_150_4": {
      module: "act_xuandouzhiwang",
      shape: {
        info: {
          c: "",
          cd: 0,
          e: 0,
          n: "",
          nn: "",
          nnc: "",
          p: 0,
          w: 0
        }
      }
    },
    "90_153_1": {
      module: "act_strengthenstar",
      shape: {
        info: {
          drlc: 0,
          gps: [],
          laiv: 0,
          lapi: 0,
          nti: 0,
          rs: 0,
          s: 0,
          zdl: 0
        }
      }
    },
    "90_153_2": {
      module: "act_strengthenstar",
      shape: {
        nti: 0
      }
    },
    "90_153_A": {
      module: "act_strengthenstar",
      shape: {
        info: {
          gs: 0,
          ns: 0,
          ti: 0
        }
      }
    },
    "90_156_1": {
      module: "act_nationdaycloth",
      shape: {
        ao: {
          ibc: 0
        }
      }
    },
    "90_157_1": {
      module: "act_longfenglottery",
      shape: {
        ao: {
          hd: 0,
          hp: 0,
          id: 0,
          ip: 0,
          is: 0,
          sc: 0
        }
      }
    },
    "90_157_2": {
      module: "act_longfenglottery",
      shape: {
        result: 0
      }
    },
    "90_157_3": {
      module: "act_longfenglottery",
      shape: {
        result: 0
      }
    },
    "90_158_1": {
      module: "act_onediamondexp",
      shape: {
        ao: {
          exp: 0,
          rc: 0,
          times: []
        }
      }
    },
    "90_158_3": {
      module: "act_onediamondexp",
      shape: {
        times: 0
      }
    },
    "90_158_4": {
      module: "act_onediamondexp",
      shape: {
        result: 0
      }
    },
    "90_159_0": {
      module: "act_holyspiritpet",
      shape: {
        al: 0,
        ao: {
          gf: 0,
          sd: 0,
          sm: 0
        },
        as: [
          {},
          {}
        ],
        bf: [],
        gi: {
          rc: 0
        },
        gl: 0,
        gt: 0,
        ha: 0,
        hgp: 0,
        hp: 0,
        info: {
          al: 0,
          as: [
            {},
            {}
          ],
          bf: [],
          gi: {
            rc: 0
          },
          gl: 0,
          gt: 0,
          ha: 0,
          hgp: 0,
          hp: 0,
          pgi: {
            bs: 0,
            bsi: 0,
            cd: 0,
            cf: 0,
            d: 0,
            gps: [],
            sm: 0
          },
          pui: {
            rgc: 0,
            rlc: 0
          }
        },
        pgi: {
          bs: 0,
          bsi: 0,
          cd: 0,
          cf: 0,
          d: 0,
          gps: [],
          sm: 0
        },
        pui: {
          rgc: 0,
          rlc: 0
        }
      }
    },
    "90_159_3": {
      module: "act_holyspiritpet",
      shape: {
        bsi: 0
      }
    },
    "90_193_1": {
      module: "m_interactext_xinshengadmit_xinshengadmit",
      shape: {
        cc: 0,
        cp: 0,
        itd: 0
      }
    },
    "90_193_2": {
      module: "m_interactext_xinshengadmit_xinshengadmit",
      shape: {
        extr: 0
      }
    },
    "90_33_1": {
      module: "act_exchange4angel",
      shape: {
        ifl: [],
        n: 0
      }
    },
    "90_44_1": {
      module: "m_interactext_lvcapcapsule_lvcapcapsule",
      shape: {
        tc: 0
      }
    },
    "90_44_2": {
      module: "m_interactext_lvcapcapsule_lvcapcapsule",
      shape: {
        lvao: 0
      }
    },
    "90_65_1": {
      module: "m_interactext_activity20140410_millionexpcrystal_millionexpcrystal",
      shape: {
        info: {
          c: 0,
          p: 0
        },
        rl: []
      }
    },
    "90_65_2": {
      module: "m_interactext_activity20140410_millionexpcrystal_millionexpcrystal",
      shape: {
        ip: 0
      }
    },
    "90_65_3": {
      module: "m_interactext_activity20140410_millionexpcrystal_millionexpcrystal",
      shape: {
        lu: 0
      }
    },
    "90_97_3": {
      module: "act_chaojinhuavote2",
      shape: {
        al: 0,
        hv: 0
      }
    },
    "92_1": {
      module: "act_expppp",
      shape: {
        ao: {
          rk: [],
          sz: 0
        },
        rl: 0,
        s: 0,
        tmr: 0
      }
    }
  };

  // server/src/game/sfs2014/data/answers2014-manual.json
  var answers2014_manual_default = {
    _about: "Answers of the shape their code reads, worked out by hand where tools/infer_answers.py found none or a wrong one (the code that read them threw on the empty answer). They take the place of the inferred shapes of data/answers2014.json; the server sends them with r = 1. RECONSTRUCTED: the 2014 server is lost; the values are a new player's.",
    "90_142_1": {
      module: "newactivityext/newact20140829/holyspiritpet (\u5723\u7075\u7CFB\u5217\u7CBE\u7075): HolySpiritPetManager \u2192 HolySpiritPetData.parseInfo(params.info)",
      shape: {
        info: {
          pui: {
            rlc: 0,
            rgc: 0
          },
          gi: {
            rc: 0
          },
          as: [
            {
              hgp: 0,
              pgi: {
                d: 0,
                gps: [
                  0,
                  0,
                  0
                ],
                cd: 0,
                cf: 0
              }
            },
            {
              hgp: 0,
              pgi: {
                gps: [
                  0,
                  0,
                  0
                ],
                fcd: 0,
                spfs: []
              }
            }
          ]
        }
      }
    },
    "90_146_1": {
      module: "newactivityext/newact20140829/holyspiritpet (\u5723\u7075\u7CFB\u5217\u7CBE\u7075, \u5929\u715E): SpiritOfMirrorData.parseTianShaInfo",
      shape: {
        info: {
          gp: 0,
          s: 0,
          d: 0,
          w: 0
        }
      }
    },
    "37_361_0": {
      module: "newactivityext/newact20140829/holyspiritpet (\u5723\u7075\u7CFB\u5217\u7CBE\u7075, \u5251\u4E4B\u7075): SpiritOfSwordData.parseInfo",
      shape: {
        gl: 0,
        gt: 0,
        hp: 0,
        bf: [
          0,
          0,
          0,
          0
        ],
        ha: 2e6
      }
    },
    "90_68_1": {
      module: "interactext/activity20140417/buyfulllevelfiveking (\u6EE1\u7EA7\u4E94\u738B): BuyFullLevelFiveKingData.parseInfo(params.info)",
      shape: {
        info: {
          rg: "2014-09-30",
          sd: 0,
          si: 0,
          lu: 0,
          dc: 0,
          rd: 0,
          lt: [
            0,
            0,
            0
          ],
          p1: 0,
          p2: 0,
          p3: 0
        }
      }
    },
    "37_417_0": {
      module: "interactext/zaixianshouhu (\u5728\u7EBF\u5B88\u62A4, a later copy): ZaiXianShouHuData.parseData",
      shape: {
        scd: 0,
        ao: {
          tl: 0,
          ss: [
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0
          ]
        },
        "170224hd": 0,
        "170421igt": 0
      }
    },
    "37_269_1": {
      module: "interactext/fivegift (\u4E94\u5929\u793C\u5305, a later copy of the newbie gift: its states are of later years): FiveGiftHelper.sendGetInfoToServer",
      shape: {
        hg: 0,
        cgg: 0,
        pi: 0,
        eInfo: {
          is: 0
        },
        vip: 0
      }
    },
    "129_0": {
      module: "ridev2/ridev2 (a later service the boot starts): RideV2Model, its cards (uc, ic, rc) are arrays",
      shape: {
        uc: [],
        ic: [],
        rc: []
      }
    },
    "90_23_1": {
      module: "interactext/littlesky (\u5C0F\u7A7A\u7684\u82F1\u96C4\u6218\u6C14): LittleSkyModel.setInfo(params): i.hg got, i.cp phase, i.ce energy",
      shape: {
        i: {
          hg: 0,
          cp: 0,
          ce: 0
        }
      }
    },
    "88_66_0": {
      module: "robot/robotassistservice (\u673A\u5668\u4EBA\u52A9\u624B, a later service the boot starts): RA25Page2Model.parseData(rd): its ebi is a list",
      shape: {
        coin: 0,
        days: 0,
        dc: 0,
        gvag: 0,
        hb: [],
        is: 0,
        itemNum: 0,
        rd: {
          ebi: [],
          ebos: [],
          ebs: [],
          ebt: [],
          ed: 0,
          hb: [],
          hglp: [],
          hgrp: [
            {},
            {},
            {}
          ],
          il: [],
          ld: 0,
          lv: 0,
          ps: [],
          t: 0
        },
        rtp: 0,
        rtpa: 0,
        uri: {
          bgrn: 0,
          cvn: 0,
          cvpgn: 0,
          cvrgn: 0,
          dcn: 0,
          dcrg: 0,
          dcrgn: 0,
          sgrn: 0
        },
        vb: {
          coin: 0,
          days: 0,
          dc: 0,
          gvag: 0,
          hb: [],
          is: 0,
          itemNum: 0,
          rtp: 0,
          rtpa: 0,
          uri: {
            bgrn: 0,
            cvn: 0,
            cvpgn: 0,
            cvrgn: 0,
            dcn: 0,
            dcrg: 0,
            dcrgn: 0,
            sgrn: 0
          },
          wc: 0
        },
        vc: {
          coin: 0,
          days: 0,
          dc: 0,
          gvag: 0,
          hb: [],
          is: 0,
          itemNum: 0,
          rtp: 0,
          rtpa: 0,
          uri: {
            bgrn: 0,
            cvn: 0,
            cvpgn: 0,
            cvrgn: 0,
            dcn: 0,
            dcrg: 0,
            dcrgn: 0,
            sgrn: 0
          },
          wc: 0
        },
        vm: {
          ebi: 0,
          ebos: [],
          ebs: [],
          ebt: [],
          ed: 0,
          hb: [],
          hglp: [],
          hgrp: [
            {},
            {},
            {}
          ],
          il: [],
          ld: 0,
          lv: 0,
          ps: [],
          t: 0
        },
        vp: {
          ebi: 0,
          ebos: [],
          ebs: [],
          ebt: [],
          ed: 0,
          hb: [],
          hglp: [],
          hgrp: [
            {},
            {},
            {}
          ],
          il: [],
          ld: 0,
          lv: 0,
          ps: [],
          t: 0
        },
        wc: 0
      }
    },
    "7_10_9": {
      module: "familymonster (\u5BB6\u65CF\u602A\u517D): FamilyMonster reads bd, a list of the bosses beaten (\u5355\u673A\u6A21\u5F0F: no family)",
      shape: {
        bd: []
      }
    },
    "109_1": {
      module: "golddiamondclub (\u91D1\u94BB\u4FF1\u4E50\u90E8): GoldDiamondClubModel reads cif (gd, wd: the days left of each kind)",
      shape: {
        cif: {
          gd: 0,
          wd: 0
        }
      }
    },
    "1008_20170623_dt_0": {
      module: "dailytask/dailytaskservice (a later copy: the \u94BB\u77F3\u4EFB\u52A1 of 2017 on): NewDiamondTask.getServerRspn \u2192 DiamondTaskModel.parseInfo, whose red-dot check reads the prize states bi[i] and wbi[i] at once (the day's 5 prizes, the week's 5) and the tasks' values ti/wti/wdti by the index of each of its 14 tasks; a new player has none",
      shape: {
        av: 0,
        wav: 0,
        bi: [
          false,
          false,
          false,
          false,
          false
        ],
        wbi: [
          false,
          false,
          false,
          false,
          false
        ],
        ti: [
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0
        ],
        wti: [
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0
        ],
        wdti: [
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
          0
        ]
      }
    },
    "30_1": {
      module: `npcbuddy/npcbuddy (NPC friends, one of the 2014 <service>; a later copy): NpcBuddy.onGetInfo \u2192 new Model(params): i.n the player's NPC friends (none yet: the model adds every NPC of its configuration), i.g.d the gifts given ("npc:count;\u2026"), nbg the bonuses taken`,
      shape: {
        i: {
          n: [],
          g: {
            d: ""
          }
        },
        nbg: ""
      }
    },
    "30_1_1": {
      module: "npcbuddy/npcbuddy: Model.setNpcGameData(params): llq whether the NPC game was played today, ll and ss its counts",
      shape: {
        ll: 0,
        llq: 0,
        ss: 0
      }
    },
    "77_1_1": {
      module: "interactext/enterjulingshen (\u5DE8\u7075\u795E\u6BBF, the door to \u5DE8\u7075\u795E\u8BD5\u70BC): EnterJuLingShen.onGetInfo reads params.info.p (3: \u5DE8\u7075\u795E already won)",
      shape: {
        info: {
          p: 0
        }
      }
    }
  };

  // server/src/game/sfs2014/server.ts
  var INFERRED = {
    ...answers2014_default,
    ...Object.fromEntries(Object.entries(answers2014_manual_default).filter(([k]) => !k.startsWith("_")))
  };
  var SFS2014_FRAMING = {
    lengthOffset: 0,
    lengthBytes: 4,
    littleEndian: false,
    lengthIncludesHeader: false,
    headerBytes: 4,
    maxFrame: 1 << 20
  };
  var sfs2014Codec = {
    name: "sfs2014",
    decode(frame) {
      const f = decodeClientFrame(frame);
      const cmd = f.msg.kind === "xt" || f.msg.kind === "xtB" ? `${f.msg.ext}.${f.msg.kind === "xt" ? f.msg.cmd : "bytes"}` : f.msg.kind;
      return { cmd, seq: f.packetNum, body: f.msg, raw: frame };
    },
    encode() {
      throw new Error("sfs2014: send with Session.sendBytes(S.*)");
    }
  };
  var ZONE = "aoqi";
  var ERA_START = Date.UTC(2014, 9, 1, 2, 0, 0);
  var STARTER_AVATAR = "2;5;6;7;8;10;11";
  var STARTER_AVATAR_GIRL = "2;5;6;7;14;12;13";
  var MAX_PROFILES = 3;
  function starterAvatar(gender) {
    return gender === 1 ? STARTER_AVATAR_GIRL : STARTER_AVATAR;
  }
  function setVar(s, p, name, value) {
    const v = encodeVar(name, value);
    p.vars.set(name, v);
    if (p.room) for (const m of p.room.members) m.sendBytes(S.userVarsUpdate(p.room.id, p.id, [v]), "uVarsUpdate");
    else s.sendBytes(S.userVarsUpdate(-1, p.id, [v]), "uVarsUpdate");
  }
  var PLAYER = "sfs2014.player";
  var NAME_MAX = 16;
  var World = class {
    handlers = /* @__PURE__ */ new Map();
    rooms = /* @__PURE__ */ new Map();
    nextRoomId = 1;
    online = /* @__PURE__ */ new Set();
    emu;
    /** The game's calendar, as milliseconds to add to the real clock (see now()). */
    eraOffset = 0;
    eraReady;
    constructor(emu) {
      this.emu = emu;
      this.eraReady = this.loadEra();
      emu.onConnect((s) => {
        s.sendBytes(S.policy(), "sfs2014: policy (client discards it)");
      });
      emu.onUnhandled((s, m) => this.handle(s, m.body));
      emu.onClose((s) => {
        this.leave(s);
        const p = this.player(s);
        if (p) this.online.delete(p);
      });
    }
    /**
     * The game's time. The 2014 game and its later modules read the server's date (activities by
     * their dates, the newbie quest's version, the rare wild 精灵's hours), so the game keeps the
     * calendar of the 2014 configuration: a new world starts on 1 October 2014 (10:00, China time,
     * the configuration being that of 30 September) and runs on with the real clock from then on
     * (meta/eraOffset in the store). A clock given an anchor (the page's ?date=, the tests) is used
     * as it is.
     */
    now() {
      if (!this.emu.clock.real) return this.emu.clock.now();
      return new Date(Date.now() + this.eraOffset);
    }
    async loadEra() {
      const kept = await this.emu.store.get("meta/eraOffset");
      if (typeof kept === "number") this.eraOffset = kept;
      else {
        this.eraOffset = ERA_START - Date.now();
        await this.emu.store.set("meta/eraOffset", this.eraOffset);
      }
    }
    wire(s) {
      const p = this.player(s);
      return p ? { id: p.id, name: p.name, vars: [...p.vars.values()] } : null;
    }
    /** Into a room (SmartFoxServer joinRoom): joinOK with who is there, the others told. */
    join(s, name) {
      const p = this.player(s);
      if (!p) return void s.sendBytes(S.joinKO("not logged in"), "joinKO");
      this.leave(s);
      let room = this.rooms.get(name);
      if (!room) {
        room = { id: this.nextRoomId++, name, maxUsers: 100, vars: [], members: /* @__PURE__ */ new Set() };
        this.rooms.set(name, room);
      }
      room.members.add(s);
      p.room = room;
      const users = [...room.members].map((m) => this.wire(m)).filter((u) => !!u);
      s.sendBytes(S.joinOK(room, users), `joinOK ${name}`);
      const me = this.wire(s);
      for (const m of room.members) if (m !== s) m.sendBytes(S.userEnterRoom(room.id, me), "uER");
    }
    leave(s) {
      const p = this.player(s);
      const room = p?.room;
      if (!p || !room) return;
      room.members.delete(s);
      p.room = void 0;
      for (const m of room.members) m.sendBytes(S.userGone(room.id, p.id), "userGone");
      if (room.members.size === 0) this.rooms.delete(room.name);
    }
    player(s) {
      return s.data[PLAYER];
    }
    /** The session of a player in a room (the 工具箱 tells the client of what it gives through it). */
    sessionOf(p) {
      for (const m of p.room?.members ?? []) if (this.player(m) === p) return m;
      return void 0;
    }
    /** The players logged in (单机模式: one). */
    onlinePlayers() {
      return [...this.online];
    }
    /** Writes the player's record (the store: IndexedDB in the page). */
    async save(p) {
      await this.emu.store.set(`player/${encodeURIComponent(p.name)}`, p.record);
    }
    /** An extension command: "<ExtensionName>.<cmd>". */
    on(cmd, h) {
      this.handlers.set(cmd, h);
      return this;
    }
    async handle(s, msg) {
      switch (msg.kind) {
        case "login":
          return this.login(s, msg.zone, msg.user, msg.pass);
        case "hit":
          return;
        case "logout": {
          const p = this.player(s);
          if (p) this.online.delete(p);
          s.data[PLAYER] = void 0;
          s.sendBytes(S.logout(), "logout");
          return;
        }
        case "setUvars": {
          const p = this.player(s);
          if (!p) return;
          for (const v of msg.vars) p.vars.set(v.name, v);
          if (p.room) {
            const own = msg.vars.filter((v) => v.name !== "pt");
            for (const m of p.room.members) {
              if (m === s) {
                if (own.length) m.sendBytes(S.userVarsUpdate(p.room.id, p.id, own), "uVarsUpdate");
              } else m.sendBytes(S.userVarsUpdate(p.room.id, p.id, msg.vars), "uVarsUpdate");
            }
          }
          return;
        }
        case "joinRoom":
          return this.join(s, msg.room);
        case "leaveRoom":
          return this.leave(s);
        case "pubMsg": {
          const p = this.player(s);
          if (p?.room) for (const m of p.room.members) m.sendBytes(S.pubMsg(p.room.id, p.id, msg.message), "pubMsg");
          return;
        }
        case "xt":
        case "xtB": {
          const p = this.player(s);
          const key2 = `${msg.ext}.${msg.kind === "xt" ? msg.cmd : "bytes"}`;
          const h = this.handlers.get(key2);
          if (!p) return void s.note(`sfs2014: ${key2} before login`);
          if (!h) {
            s.note(`sfs2014: unhandled ${key2} ${JSON.stringify(msg.kind === "xt" ? msg.params : msg.data.length)}`);
            if (msg.kind === "xt") {
              const shape = INFERRED[msg.cmd]?.shape;
              const body = shape ? { ...structuredClone(shape), r: 1 } : {};
              s.sendBytes(S.ext({ _cmd: msg.cmd, ...body }), `default answer ${msg.cmd}${shape ? " (inferred)" : ""}`);
            }
            return;
          }
          await h(s, p, msg.kind === "xt" ? msg.params : msg.data, this);
          return;
        }
        default:
          s.note(`sfs2014: unhandled ${msg.kind}`);
      }
    }
    /**
     * The players kept in this browser (the login screen's three 角色), the last to play first:
     * name, number, gender (0 boy, 1 girl), clothes worn, when made and last played.
     */
    async profiles() {
      const out = [];
      for (const k of await this.emu.store.keys("player/")) {
        const r = await this.emu.store.get(k);
        if (!r) continue;
        out.push({
          name: r.name,
          id: r.id,
          gender: Number(r.gender) || 0,
          avatar: typeof r.avatar === "string" && r.avatar ? r.avatar : starterAvatar(Number(r.gender) || 0),
          created: r.created,
          last: Number(r.lastLogin) || r.created
        });
      }
      return out.sort((a, b) => b.last - a.last);
    }
    /** The clothes a new boy (0) and girl (1) wears (the login screen's 创建角色 shows them). */
    starterAvatars() {
      return [starterAvatar(0), starterAvatar(1)];
    }
    /** Deletes a kept player (the login screen's 删除). */
    async deleteProfile(name) {
      const key2 = `player/${encodeURIComponent(name)}`;
      if (!await this.emu.store.get(key2)) return false;
      await this.emu.store.delete(key2);
      return true;
    }
    async login(s, zone, user, pass = "") {
      await this.eraReady;
      const name = user.trim();
      if (zone !== ZONE) return void s.sendBytes(S.logKO(`\u6CA1\u6709\u8FD9\u4E2A\u533A\uFF1A${zone}`), "logKO");
      if (!name || [...name].length > NAME_MAX) return void s.sendBytes(S.logKO("\u5965\u5947\u540D\u5B57\u8981\u67091\u523016\u4E2A\u5B57\u3002"), "logKO");
      const key2 = `player/${encodeURIComponent(name)}`;
      let record = await this.emu.store.get(key2);
      if (!record) {
        if ((await this.emu.store.keys("player/")).length >= MAX_PROFILES) {
          return void s.sendBytes(S.logKO(`\u6700\u591A\u53EA\u80FD\u6709${MAX_PROFILES}\u4E2A\u89D2\u8272\uFF0C\u8BF7\u5148\u5220\u9664\u4E00\u4E2A\u3002`), "logKO");
        }
        const gender = /(^|&)g=1(&|$)/.test(pass) ? 1 : 0;
        const next = await this.emu.store.get("meta/nextId") ?? 10001;
        record = { id: next, name, created: this.now().getTime(), gender, avatar: starterAvatar(gender), pets: [], starterGiven: true, newbie: NEWBIE_VERSION };
        await this.emu.store.set("meta/nextId", next + 1);
        await this.emu.store.set(key2, record);
        s.note(`sfs2014: new player ${name} (#${record.id}, ${gender ? "girl" : "boy"})`);
      }
      record.lastLogin = this.now().getTime();
      await this.emu.store.set(key2, record);
      const p = { id: record.id, name, vars: /* @__PURE__ */ new Map(), record };
      p.vars.set("n", encodeVar("n", name));
      if (typeof record.avatar !== "string" || record.avatar === "") record.avatar = starterAvatar(Number(record.gender) || 0);
      p.vars.set("nn", encodeVar("nn", name));
      p.vars.set("avatar", encodeVar("avatar", record.avatar));
      p.vars.set("fp", encodeVar("fp", typeof record.follow === "string" ? record.follow : ""));
      vipVar(p, this.now().getTime());
      const old = this.player(s);
      if (old) this.online.delete(old);
      s.data[PLAYER] = p;
      this.online.add(p);
      s.note(`sfs2014: ${name} (#${record.id}) logged in`);
      s.sendBytes(S.ext({ _cmd: "logOK", id: record.id, n: name, lastLoginTime: this.now().getTime() }), "logOK");
    }
  };
  function installSfs2014(emu) {
    const w = new World(emu);
    installAnswers(w);
    installMaterials(w);
    installGather(w);
    installVip(w);
    installBattles(w);
    installTasks(w);
    installHouse(w);
    installNpcBuddy(w);
    installLegendDragon(w);
    installSpaces(w);
    installSwimming(w);
    installJewel(w);
    installFarm(w);
    installPets(w);
    installMall(w);
    installGames(w);
    installKingRoad(w);
    installDaos(w);
    installActs2014(w);
    installTempActs(w);
    installPetFb(w);
    installActivities(w);
    return w;
  }

  // server/src/game/sfs2014/vip.ts
  var ok2 = (cmd, body = {}) => S.ext({ _cmd: cmd, ...body });
  var VIP_MAX_LEVEL = 9;
  var DAY = 864e5;
  function vipOf(p, now) {
    const v = p.record.vip;
    if (!v || typeof v !== "object" || !(Number(v.l) > 0)) return null;
    if (Number(v.end) && Number(v.end) < now) return null;
    return v;
  }
  function ymd(ms) {
    const d = new Date(ms);
    return `${d.getFullYear()}-${d.getMonth() + 1}-${d.getDate()}`;
  }
  function vipInfo(name, v) {
    return v ? { l: v.l, s: v.s, t: 1, n: name, d: 0, e: ymd(v.end) } : { l: 0, s: 0, t: 0, n: name, d: 0, e: "" };
  }
  function vipVar(p, now) {
    p.vars.set("mtype", encodeVar("mtype", vipOf(p, now) ? 1 : 0));
  }
  function installVip(w) {
    const now = () => w.now().getTime();
    w.on("VipExtension.21_1", (s, p) => {
      s.sendBytes(ok2("21_1", { info: vipInfo(p.name, vipOf(p, now())) }), "21_1");
    });
    w.on("VipExtension.21_2", (s, p, params) => {
      const n = String(params?.n ?? "");
      const other = w.onlinePlayers().find((x) => x.name === n);
      s.sendBytes(ok2("21_2", { info: vipInfo(n, other ? vipOf(other, now()) : n === p.name ? vipOf(p, now()) : null) }), "21_2");
    });
  }
  async function setVip(w, p, level) {
    const t = w.now().getTime();
    const l = Math.max(0, Math.min(VIP_MAX_LEVEL, Math.floor(Number(level) || 0)));
    if (l === 0) delete p.record.vip;
    else p.record.vip = { l, s: l * 1e3, end: t + 365 * DAY };
    await w.save(p);
    const v = vipOf(p, t);
    const s = w.sessionOf(p);
    if (s) {
      setVar(s, p, "mtype", v ? 1 : 0);
    }
    return v;
  }

  // server/src/game/sfs2014/data/pets2014.json
  var pets2014_default = [
    { id: 1, name: "\u5C0F\u7206", face: 1, attr: "4", job: "1", rare: 1, nskill: 100001, uskill: 200001, maxLvl: 100, evo: "0-1#20-2#50-3" },
    { id: 2, name: "\u7206\u7206", face: 2, attr: "4", job: "1", rare: 1, nskill: 100002, uskill: 200002, maxLvl: 100, evo: "0-1#20-2#50-3" },
    { id: 3, name: "\u7206\u7206\u9F99", face: 3, attr: "4", job: "1", rare: 1, nskill: 100003, uskill: 200003, maxLvl: 100, evo: "0-1#20-2#50-3" },
    { id: 4, name: "\u5C0F\u9177", face: 4, attr: "2", job: "5", rare: 1, nskill: 100004, uskill: 200004, maxLvl: 100, evo: "0-4#20-5#50-6" },
    { id: 5, name: "\u9177\u62C9", face: 5, attr: "2", job: "5", rare: 1, nskill: 100005, uskill: 200005, maxLvl: 100, evo: "0-4#20-5#50-6" },
    { id: 6, name: "\u9177\u62C9\u517D", face: 6, attr: "2", job: "5", rare: 1, nskill: 100006, uskill: 200006, maxLvl: 100, evo: "0-4#20-5#50-6" },
    { id: 7, name: "\u5C0F\u84DD", face: 7, attr: "3", job: "3", rare: 1, nskill: 100007, uskill: 200007, maxLvl: 100, evo: "0-7#20-8#50-9" },
    { id: 8, name: "\u84DD\u84DD", face: 8, attr: "3", job: "3", rare: 1, nskill: 100008, uskill: 200008, maxLvl: 100, evo: "0-7#20-8#50-9" },
    { id: 9, name: "\u84DD\u84DD\u9732", face: 9, attr: "3", job: "3", rare: 1, nskill: 100009, uskill: 200009, maxLvl: 100, evo: "0-7#20-8#50-9" },
    { id: 10, name: "\u4E00\u53F6\u517D", face: 10, attr: "2", job: "3", rare: 1, nskill: 100010, uskill: 200010, maxLvl: 100, evo: "0-10#20-11#50-12" },
    { id: 11, name: "\u4E8C\u53F6\u517D", face: 11, attr: "2", job: "3", rare: 1, nskill: 100011, uskill: 200011, maxLvl: 100, evo: "0-10#20-11#50-12" },
    { id: 12, name: "\u4E09\u53F6\u517D", face: 12, attr: "2", job: "3", rare: 1, nskill: 100012, uskill: 200012, maxLvl: 100, evo: "0-10#20-11#50-12" },
    { id: 13, name: "\u87F9\u5C0F\u661F", face: 13, attr: "3", job: "6", rare: 1, nskill: 100013, uskill: 200013, maxLvl: 100, evo: "0-13#20-14#50-15" },
    { id: 14, name: "\u87F9\u661F\u661F", face: 14, attr: "3", job: "6", rare: 1, nskill: 100014, uskill: 200014, maxLvl: 100, evo: "0-13#20-14#50-15" },
    { id: 15, name: "\u5DE8\u661F\u87F9", face: 15, attr: "3", job: "6", rare: 1, nskill: 100015, uskill: 200015, maxLvl: 100, evo: "0-13#20-14#50-15" },
    { id: 16, name: "\u5C0F\u8C4C\u8C46", face: 16, attr: "2", job: "5", rare: 1, nskill: 100016, uskill: 200016, maxLvl: 100, evo: "0-16#20-17#50-18" },
    { id: 17, name: "\u8C4C\u8C46\u5B9D\u5B9D", face: 17, attr: "2", job: "5", rare: 1, nskill: 100017, uskill: 200017, maxLvl: 100, evo: "0-16#20-17#50-18" },
    { id: 18, name: "\u8C4C\u8C46\u5C0F\u59B9", face: 18, attr: "2", job: "5", rare: 1, nskill: 100018, uskill: 200018, maxLvl: 100, evo: "0-16#20-17#50-18" },
    { id: 19, name: "\u6D77\u5E03\u4E01", face: 19, attr: "3", job: "5", rare: 1, nskill: 100019, uskill: 200019, maxLvl: 100, evo: "0-19#20-20#50-21" },
    { id: 20, name: "\u6D77\u5E03\u5E03", face: 20, attr: "3", job: "5", rare: 1, nskill: 100020, uskill: 200020, maxLvl: 100, evo: "0-19#20-20#50-21" },
    { id: 21, name: "\u6D77\u5E03\u84DD", face: 21, attr: "3", job: "5", rare: 1, nskill: 100021, uskill: 200021, maxLvl: 100, evo: "0-19#20-20#50-21" },
    { id: 22, name: "\u5C0F\u8FC8", face: 22, attr: "5", job: "2", rare: 1, nskill: 100022, uskill: 200022, maxLvl: 100, evo: "0-22#20-23#50-24" },
    { id: 23, name: "\u8FC8\u514B", face: 23, attr: "5", job: "2", rare: 1, nskill: 100023, uskill: 200023, maxLvl: 100, evo: "0-22#20-23#50-24" },
    { id: 24, name: "\u8FC8\u514B\u98CE", face: 24, attr: "5", job: "2", rare: 1, nskill: 100024, uskill: 200024, maxLvl: 100, evo: "0-22#20-23#50-24" },
    { id: 25, name: "\u7C89\u561F\u561F", face: 25, attr: "2", job: "5", rare: 1, nskill: 100025, uskill: 200025, maxLvl: 100, evo: "0-25#20-26#50-27" },
    { id: 26, name: "\u7C89\u7EF5\u7EF5", face: 26, attr: "2", job: "5", rare: 1, nskill: 100026, uskill: 200026, maxLvl: 100, evo: "0-25#20-26#50-27" },
    { id: 27, name: "\u7C89\u6D0B\u6D0B", face: 27, attr: "2", job: "5", rare: 1, nskill: 100027, uskill: 200027, maxLvl: 100, evo: "0-25#20-26#50-27" },
    { id: 28, name: "\u5C0F\u571F\u732A", face: 28, attr: "7", job: "6", rare: 1, nskill: 100028, uskill: 200028, maxLvl: 100, evo: "0-28#20-29#50-30" },
    { id: 29, name: "\u571F\u732A\u6B21\u90CE", face: 29, attr: "7", job: "6", rare: 1, nskill: 100029, uskill: 200029, maxLvl: 100, evo: "0-28#20-29#50-30" },
    { id: 30, name: "\u571F\u732A\u592A\u90CE", face: 30, attr: "7", job: "6", rare: 1, nskill: 100030, uskill: 200030, maxLvl: 100, evo: "0-28#20-29#50-30" },
    { id: 31, name: "\u5446\u5446\u9E2D", face: 31, attr: "2", job: "3", rare: 1, nskill: 100031, uskill: 200031, maxLvl: 100, evo: "0-31#20-32#50-33" },
    { id: 32, name: "\u5446\u6BDB\u9E2D", face: 32, attr: "2", job: "3", rare: 1, nskill: 100032, uskill: 200032, maxLvl: 100, evo: "0-31#20-32#50-33" },
    { id: 33, name: "\u5446\u5934\u9E2D", face: 33, attr: "2", job: "3", rare: 1, nskill: 100033, uskill: 200033, maxLvl: 100, evo: "0-31#20-32#50-33" },
    { id: 34, name: "\u4F0A\u96F7", face: 34, attr: "6", job: "1", rare: 1, nskill: 100034, uskill: 200034, maxLvl: 100, evo: "0-34#20-35#50-36" },
    { id: 35, name: "\u4F0A\u96F7\u514B", face: 35, attr: "6", job: "1", rare: 1, nskill: 100035, uskill: 200035, maxLvl: 100, evo: "0-34#20-35#50-36" },
    { id: 36, name: "\u4F0A\u96F7\u514B\u65AF", face: 36, attr: "6", job: "1", rare: 1, nskill: 100036, uskill: 200036, maxLvl: 100, evo: "0-34#20-35#50-36" },
    { id: 37, name: "\u5C0F\u58A8", face: 37, attr: "3", job: "2", rare: 1, nskill: 100037, uskill: 200037, maxLvl: 100, evo: "0-37#20-38#50-39" },
    { id: 38, name: "\u58A8\u58A8", face: 38, attr: "3", job: "2", rare: 1, nskill: 100038, uskill: 200038, maxLvl: 100, evo: "0-37#20-38#50-39" },
    { id: 39, name: "\u58A8\u672F\u5E08", face: 39, attr: "3", job: "2", rare: 1, nskill: 100039, uskill: 200039, maxLvl: 100, evo: "0-37#20-38#50-39" },
    { id: 40, name: "\u53EF\u7231\u55B5", face: 40, attr: "5", job: "5", rare: 1, nskill: 100040, uskill: 200040, maxLvl: 100, evo: "0-40#20-41#50-42" },
    { id: 41, name: "\u6363\u86CB\u55B5", face: 41, attr: "5", job: "5", rare: 1, nskill: 100041, uskill: 200041, maxLvl: 100, evo: "0-40#20-41#50-42" },
    { id: 42, name: "\u641E\u9B3C\u55B5", face: 42, attr: "5", job: "5", rare: 1, nskill: 100042, uskill: 200042, maxLvl: 100, evo: "0-40#20-41#50-42" },
    { id: 43, name: "\u5C0F\u5409\u7C73", face: 43, attr: "5", job: "1", rare: 1, nskill: 100043, uskill: 200043, maxLvl: 100, evo: "0-43#20-44#50-45" },
    { id: 44, name: "\u5409\u7C73", face: 44, attr: "5", job: "1", rare: 1, nskill: 100044, uskill: 200044, maxLvl: 100, evo: "0-43#20-44#50-45" },
    { id: 45, name: "\u98DE\u98DE\u5409\u7C73", face: 45, attr: "5", job: "1", rare: 1, nskill: 100045, uskill: 200045, maxLvl: 100, evo: "0-43#20-44#50-45" },
    { id: 46, name: "\u5F53\u5B9D", face: 46, attr: "3", job: "6", rare: 1, nskill: 100046, uskill: 200046, maxLvl: 100, evo: "0-46#20-47#50-48" },
    { id: 47, name: "\u5C0F\u5F53", face: 47, attr: "3", job: "6", rare: 1, nskill: 100047, uskill: 200047, maxLvl: 100, evo: "0-46#20-47#50-48" },
    { id: 48, name: "\u5F53\u5F53", face: 48, attr: "3", job: "6", rare: 1, nskill: 100048, uskill: 200048, maxLvl: 100, evo: "0-46#20-47#50-48" },
    { id: 49, name: "\u5C0F\u4E9A\u7279", face: 49, attr: "3", job: "1", rare: 1, nskill: 100049, uskill: 200049, maxLvl: 100, evo: "0-49#20-50#50-51" },
    { id: 50, name: "\u523A\u5BA2\u4E9A\u7279", face: 50, attr: "3", job: "1", rare: 1, nskill: 100050, uskill: 200050, maxLvl: 100, evo: "0-49#20-50#50-51" },
    { id: 51, name: "\u6DF1\u6E0A\u4E9A\u7279", face: 51, attr: "3", job: "1", rare: 1, nskill: 100051, uskill: 200051, maxLvl: 100, evo: "0-49#20-50#50-51" },
    { id: 52, name: "\u8D64\u7130\u9F99\u7687", face: 52, attr: "9", job: "2", rare: 3, nskill: 100052, uskill: 200052, maxLvl: 100, evo: "0-52#20-52#50-52" },
    { id: 53, name: "\u5F39\u4ED4", face: 53, attr: "7", job: "5", rare: 1, nskill: 100053, uskill: 200053, maxLvl: 100, evo: "0-53#20-54#50-55" },
    { id: 54, name: "\u5C0F\u5F39", face: 54, attr: "7", job: "5", rare: 1, nskill: 100054, uskill: 200054, maxLvl: 100, evo: "0-53#20-54#50-55" },
    { id: 55, name: "\u5F39\u5F39", face: 55, attr: "7", job: "5", rare: 1, nskill: 100055, uskill: 200055, maxLvl: 100, evo: "0-53#20-54#50-55" },
    { id: 56, name: "\u963F\u95EE", face: 56, attr: "4", job: "1", rare: 1, nskill: 100056, uskill: 200056, maxLvl: 100, evo: "0-56#20-57#50-58" },
    { id: 57, name: "\u5C0F\u95EE", face: 57, attr: "4", job: "1", rare: 1, nskill: 100057, uskill: 200057, maxLvl: 100, evo: "0-56#20-57#50-58" },
    { id: 58, name: "\u95EE\u95EE", face: 58, attr: "4", job: "1", rare: 1, nskill: 100058, uskill: 200058, maxLvl: 100, evo: "0-56#20-57#50-58" },
    { id: 59, name: "\u6492\u53E4", face: 59, attr: "2", job: "6", rare: 3, nskill: 100059, uskill: 200059, maxLvl: 100, evo: "0-59#20-60#50-61" },
    { id: 60, name: "\u6492\u53E4\u65AF", face: 60, attr: "2", job: "6", rare: 3, nskill: 100060, uskill: 200060, maxLvl: 100, evo: "0-59#20-60#50-61" },
    { id: 61, name: "\u6492\u53E4\u7279", face: 61, attr: "2", job: "6", rare: 3, nskill: 100061, uskill: 200061, maxLvl: 100, evo: "0-59#20-60#50-61" },
    { id: 62, name: "\u5409\u65AF", face: 62, attr: "4", job: "5", rare: 3, nskill: 100062, uskill: 200062, maxLvl: 100, evo: "0-62#20-63#50-64" },
    { id: 63, name: "\u5409\u52AA\u65AF", face: 63, attr: "4", job: "5", rare: 3, nskill: 100063, uskill: 200063, maxLvl: 100, evo: "0-62#20-63#50-64" },
    { id: 64, name: "\u7206\u7532\u5409\u65AF", face: 64, attr: "4", job: "5", rare: 3, nskill: 100064, uskill: 200064, maxLvl: 100, evo: "0-62#20-63#50-64" },
    { id: 65, name: "\u6D77\u8482", face: 65, attr: "3", job: "3", rare: 3, nskill: 100065, uskill: 200065, maxLvl: 100, evo: "0-65#20-66#50-67" },
    { id: 66, name: "\u6D77\u8482\u5A1C", face: 66, attr: "3", job: "3", rare: 3, nskill: 100066, uskill: 200066, maxLvl: 100, evo: "0-65#20-66#50-67" },
    { id: 67, name: "\u84DD\u6CE2\u8482", face: 67, attr: "3", job: "3", rare: 3, nskill: 100067, uskill: 200067, maxLvl: 100, evo: "0-65#20-66#50-67" },
    { id: 68, name: "\u5C0F\u5947\u5B9D", face: 68, attr: "7", job: "2", rare: 3, nskill: 100068, uskill: 200068, maxLvl: 100, evo: "0-68#20-69#50-70" },
    { id: 69, name: "\u66B4\u8E81\u5947\u5B9D", face: 69, attr: "7", job: "2", rare: 3, nskill: 100069, uskill: 200069, maxLvl: 100, evo: "0-68#20-69#50-70" },
    { id: 70, name: "\u6028\u6BD2\u7075\u5B9D", face: 70, attr: "7", job: "2", rare: 3, nskill: 100070, uskill: 200070, maxLvl: 100, evo: "0-68#20-69#50-70" },
    { id: 71, name: "\u4E3D\u96C5", face: 71, attr: "5", job: "4", rare: 3, nskill: 100071, uskill: 200071, maxLvl: 100, evo: "0-71#20-72#50-73" },
    { id: 72, name: "\u5361\u4E3D\u96C5", face: 72, attr: "5", job: "4", rare: 3, nskill: 100072, uskill: 200072, maxLvl: 100, evo: "0-71#20-72#50-73" },
    { id: 73, name: "\u5361\u96C5\u516C\u4E3B", face: 73, attr: "5", job: "4", rare: 3, nskill: 100073, uskill: 200073, maxLvl: 100, evo: "0-71#20-72#50-73" },
    { id: 74, name: "\u661F\u95EA", face: 74, attr: "6", job: "1", rare: 3, nskill: 100074, uskill: 210074, maxLvl: 100, evo: "0-74#20-75#50-76" },
    { id: 75, name: "\u661F\u8000", face: 75, attr: "6", job: "1", rare: 3, nskill: 100075, uskill: 210075, maxLvl: 100, evo: "0-74#20-75#50-76" },
    { id: 76, name: "\u661F\u683C", face: 76, attr: "6", job: "1", rare: 3, nskill: 110076, uskill: 210076, maxLvl: 100, evo: "0-74#20-75#50-76" },
    { id: 77, name: "\u963F\u7EDD", face: 77, attr: "10", job: "5", rare: 1, nskill: 100077, uskill: 200077, maxLvl: 100, evo: "0-77#20-78#50-79" },
    { id: 78, name: "\u5C0F\u7EDD", face: 78, attr: "10", job: "5", rare: 1, nskill: 100078, uskill: 200078, maxLvl: 100, evo: "0-77#20-78#50-79" },
    { id: 79, name: "\u7EDD\u7EDD", face: 79, attr: "10", job: "5", rare: 1, nskill: 100079, uskill: 200079, maxLvl: 100, evo: "0-77#20-78#50-79" },
    { id: 80, name: "\u53CC\u513F", face: 80, attr: "2", job: "1", rare: 1, nskill: 100080, uskill: 200080, maxLvl: 100, evo: "0-80#20-81#50-82" },
    { id: 81, name: "\u5C0F\u53CC", face: 81, attr: "2", job: "1", rare: 1, nskill: 100081, uskill: 200081, maxLvl: 100, evo: "0-80#20-81#50-82" },
    { id: 82, name: "\u53CC\u53CC", face: 82, attr: "2", job: "1", rare: 1, nskill: 100082, uskill: 200082, maxLvl: 100, evo: "0-80#20-81#50-82" },
    { id: 86, name: "\u516B\u535F", face: 86, attr: "7", job: "5", rare: 1, nskill: 100086, uskill: 200086, maxLvl: 100, evo: "0-86#20-87#50-88" },
    { id: 87, name: "\u516B\u513F", face: 87, attr: "7", job: "5", rare: 1, nskill: 100087, uskill: 200087, maxLvl: 100, evo: "0-86#20-87#50-88" },
    { id: 88, name: "\u5C0F\u516B", face: 88, attr: "7", job: "5", rare: 1, nskill: 100088, uskill: 200088, maxLvl: 100, evo: "0-86#20-87#50-88" },
    { id: 89, name: "\u72FC\u738B\u8428\u5C14\u65AF", face: 89, attr: "1", job: "1", rare: 1, nskill: 100089, uskill: 200089, maxLvl: 100, evo: "0-89#20-89#50-89" },
    { id: 90, name: "\u5E7D\u51A5\u72FC", face: 90, attr: "1", job: "1", rare: 1, nskill: 100090, uskill: 200090, maxLvl: 100, evo: "0-90#20-90#50-90" },
    { id: 91, name: "\u53F2\u745E\u514B", face: 91, attr: "1", job: "1", rare: 1, nskill: 100091, uskill: 200091, maxLvl: 100, evo: "0-91#20-91#50-91" },
    { id: 92, name: "\u5C0F\u6C99\u874E", face: 92, attr: "7", job: "1", rare: 1, nskill: 100092, uskill: 200092, maxLvl: 100, evo: "0-92#20-93#50-94" },
    { id: 93, name: "\u5C16\u5C3E\u874E", face: 93, attr: "7", job: "1", rare: 1, nskill: 100093, uskill: 200093, maxLvl: 100, evo: "0-92#20-93#50-94" },
    { id: 94, name: "\u523A\u9525\u874E", face: 94, attr: "7", job: "1", rare: 1, nskill: 100094, uskill: 200094, maxLvl: 100, evo: "0-92#20-93#50-94" },
    { id: 95, name: "\u5495\u5495\u725B", face: 95, attr: "10", job: "1", rare: 1, nskill: 100095, uskill: 200095, maxLvl: 100, evo: "0-95#20-96#50-97" },
    { id: 96, name: "\u5495\u565C\u725B", face: 96, attr: "10", job: "1", rare: 1, nskill: 100096, uskill: 200096, maxLvl: 100, evo: "0-95#20-96#50-97" },
    { id: 97, name: "\u5495\u565C\u7266\u725B", face: 97, attr: "10", job: "1", rare: 1, nskill: 100097, uskill: 200097, maxLvl: 100, evo: "0-95#20-96#50-97" },
    { id: 98, name: "\u5C0F\u51B0\u9E1F", face: 98, attr: "10", job: "5", rare: 1, nskill: 100098, uskill: 200098, maxLvl: 100, evo: "0-98#20-99#50-100" },
    { id: 99, name: "\u5BD2\u51B0\u9E1F", face: 99, attr: "10", job: "5", rare: 1, nskill: 100099, uskill: 200099, maxLvl: 100, evo: "0-98#20-99#50-100" },
    { id: 100, name: "\u6781\u51B0\u9E1F", face: 100, attr: "10", job: "5", rare: 1, nskill: 100100, uskill: 200100, maxLvl: 100, evo: "0-98#20-99#50-100" },
    { id: 101, name: "\u706B\u6BDB\u9E21", face: 101, attr: "4", job: "3", rare: 1, nskill: 100101, uskill: 200101, maxLvl: 100, evo: "0-101#20-102#50-103" },
    { id: 102, name: "\u6124\u6012\u9E21", face: 102, attr: "4", job: "3", rare: 1, nskill: 100102, uskill: 200102, maxLvl: 100, evo: "0-101#20-102#50-103" },
    { id: 103, name: "\u706B\u7BAD\u9E21", face: 103, attr: "4", job: "3", rare: 1, nskill: 100103, uskill: 200103, maxLvl: 100, evo: "0-101#20-102#50-103" },
    { id: 104, name: "\u971C\u51B0", face: 104, attr: "10", job: "5", rare: 3, nskill: 100104, uskill: 200104, maxLvl: 100, evo: "0-104#20-105#50-106" },
    { id: 105, name: "\u5BD2\u51B0", face: 105, attr: "10", job: "5", rare: 3, nskill: 100105, uskill: 200105, maxLvl: 100, evo: "0-104#20-105#50-106" },
    { id: 106, name: "\u5BD2\u51B0\u9A91\u58EB", face: 106, attr: "10", job: "5", rare: 3, nskill: 100106, uskill: 200106, maxLvl: 100, evo: "0-104#20-105#50-106" },
    { id: 107, name: "\u5C0F\u7280\u5229", face: 107, attr: "7", job: "6", rare: 1, nskill: 100107, uskill: 200107, maxLvl: 100, evo: "0-107#20-108#50-109" },
    { id: 108, name: "\u7280\u5229\u4ED4", face: 108, attr: "7", job: "6", rare: 1, nskill: 100108, uskill: 200108, maxLvl: 100, evo: "0-107#20-108#50-109" },
    { id: 109, name: "\u7280\u5229\u54E5", face: 109, attr: "7", job: "6", rare: 1, nskill: 100109, uskill: 200109, maxLvl: 100, evo: "0-107#20-108#50-109" },
    { id: 110, name: "\u5C0F\u7ED5\u86C7", face: 110, attr: "5", job: "5", rare: 1, nskill: 100110, uskill: 200110, maxLvl: 100, evo: "0-110#20-111#50-112" },
    { id: 111, name: "\u7ED5\u86C7", face: 111, attr: "5", job: "5", rare: 1, nskill: 100111, uskill: 200111, maxLvl: 100, evo: "0-110#20-111#50-112" },
    { id: 112, name: "\u7ED5\u7ED5\u86C7", face: 112, attr: "5", job: "5", rare: 1, nskill: 100112, uskill: 200112, maxLvl: 100, evo: "0-110#20-111#50-112" },
    { id: 113, name: "\u706B\u5A03\u86DB", face: 113, attr: "4", job: "5", rare: 1, nskill: 100113, uskill: 200113, maxLvl: 100, evo: "0-113#20-114#50-115" },
    { id: 114, name: "\u5C0F\u706B\u86DB", face: 114, attr: "4", job: "5", rare: 1, nskill: 100114, uskill: 200114, maxLvl: 100, evo: "0-113#20-114#50-115" },
    { id: 115, name: "\u6012\u706B\u8718\u86DB", face: 115, attr: "4", job: "5", rare: 1, nskill: 100115, uskill: 200115, maxLvl: 100, evo: "0-113#20-114#50-115" },
    { id: 116, name: "\u94C3\u513F", face: 116, attr: "5", job: "3", rare: 1, nskill: 100116, uskill: 200116, maxLvl: 100, evo: "0-116#20-117#50-118" },
    { id: 117, name: "\u767D\u94C3", face: 117, attr: "5", job: "3", rare: 1, nskill: 100117, uskill: 200117, maxLvl: 100, evo: "0-116#20-117#50-118" },
    { id: 118, name: "\u94F6\u94C3", face: 118, attr: "5", job: "3", rare: 1, nskill: 100118, uskill: 200118, maxLvl: 100, evo: "0-116#20-117#50-118" },
    { id: 119, name: "\u5C0F\u679C\u5B9D", face: 119, attr: "2", job: "2", rare: 1, nskill: 100119, uskill: 200119, maxLvl: 100, evo: "0-119#20-120#50-121" },
    { id: 120, name: "\u679C\u5B9D", face: 120, attr: "2", job: "2", rare: 1, nskill: 100120, uskill: 200120, maxLvl: 100, evo: "0-119#20-120#50-121" },
    { id: 121, name: "\u91D1\u679C\u5B9D", face: 121, attr: "2", job: "2", rare: 1, nskill: 100121, uskill: 200121, maxLvl: 100, evo: "0-119#20-120#50-121" },
    { id: 122, name: "\u599E\u599E\u5DEB", face: 122, attr: "6", job: "2", rare: 1, nskill: 100122, uskill: 200122, maxLvl: 100, evo: "0-122#20-123#50-124" },
    { id: 123, name: "\u599E\u4ED4\u5DEB", face: 123, attr: "6", job: "2", rare: 1, nskill: 100123, uskill: 200123, maxLvl: 100, evo: "0-122#20-123#50-124" },
    { id: 124, name: "\u9B54\u4ED4\u5DEB", face: 124, attr: "6", job: "2", rare: 1, nskill: 100124, uskill: 200124, maxLvl: 100, evo: "0-122#20-123#50-124" },
    { id: 125, name: "\u7535\u52A8\u523A\u732C", face: 125, attr: "6", job: "1", rare: 1, nskill: 100125, uskill: 200125, maxLvl: 100, evo: "0-125#20-126#50-127" },
    { id: 126, name: "\u7535\u51FB\u523A\u732C", face: 126, attr: "6", job: "1", rare: 1, nskill: 100126, uskill: 200126, maxLvl: 100, evo: "0-125#20-126#50-127" },
    { id: 127, name: "\u7535\u523A\u5C0F\u5B50", face: 127, attr: "6", job: "1", rare: 1, nskill: 100127, uskill: 200127, maxLvl: 100, evo: "0-125#20-126#50-127" },
    { id: 128, name: "\u4ED4\u4ED4\u9E1F", face: 128, attr: "1", job: "5", rare: 1, nskill: 100128, uskill: 200128, maxLvl: 100, evo: "0-128#20-129#50-130" },
    { id: 129, name: "\u5B9D\u5B9D\u9E1F", face: 129, attr: "1", job: "5", rare: 1, nskill: 100129, uskill: 200129, maxLvl: 100, evo: "0-128#20-129#50-130" },
    { id: 130, name: "\u5B9D\u77F3\u9E1F", face: 130, attr: "1", job: "5", rare: 1, nskill: 100130, uskill: 200130, maxLvl: 100, evo: "0-128#20-129#50-130" },
    { id: 131, name: "\u51C6\u513F", face: 131, attr: "1", job: "3", rare: 1, nskill: 100131, uskill: 200131, maxLvl: 100, evo: "0-131#20-132#50-133" },
    { id: 132, name: "\u5C0F\u51C6", face: 132, attr: "1", job: "3", rare: 1, nskill: 100132, uskill: 200132, maxLvl: 100, evo: "0-131#20-132#50-133" },
    { id: 133, name: "\u51C6\u51C6", face: 133, attr: "1", job: "3", rare: 1, nskill: 100133, uskill: 200133, maxLvl: 100, evo: "0-131#20-132#50-133" },
    { id: 134, name: "\u9B54\u513F", face: 134, attr: "6", job: "2", rare: 1, nskill: 100134, uskill: 200134, maxLvl: 100, evo: "0-134#20-135#50-136" },
    { id: 135, name: "\u5C0F\u9B54", face: 135, attr: "6", job: "2", rare: 1, nskill: 100135, uskill: 200135, maxLvl: 100, evo: "0-134#20-135#50-136" },
    { id: 136, name: "\u9B54\u9B54", face: 136, attr: "6", job: "2", rare: 1, nskill: 100136, uskill: 200136, maxLvl: 100, evo: "0-134#20-135#50-136" },
    { id: 137, name: "\u7259\u7259\u7F50", face: 137, attr: "7", job: "1", rare: 1, nskill: 100137, uskill: 200137, maxLvl: 100, evo: "0-137#20-138#50-139" },
    { id: 138, name: "\u90AA\u6076\u7F50", face: 138, attr: "7", job: "1", rare: 1, nskill: 100138, uskill: 200138, maxLvl: 100, evo: "0-137#20-138#50-139" },
    { id: 139, name: "\u6076\u9B54\u7F50", face: 139, attr: "7", job: "1", rare: 1, nskill: 100139, uskill: 200139, maxLvl: 100, evo: "0-137#20-138#50-139" },
    { id: 140, name: "\u8389\u8389", face: 140, attr: "7", job: "4", rare: 1, nskill: 100140, uskill: 200140, maxLvl: 100, evo: "0-140#20-141#50-142" },
    { id: 141, name: "\u591A\u8389", face: 141, attr: "7", job: "4", rare: 1, nskill: 100141, uskill: 200141, maxLvl: 100, evo: "0-140#20-141#50-142" },
    { id: 142, name: "\u7EF5\u591A\u8389", face: 142, attr: "7", job: "4", rare: 1, nskill: 100142, uskill: 200142, maxLvl: 100, evo: "0-140#20-141#50-142" },
    { id: 143, name: "\u6D77\u8C5A\u53EF\u53EF", face: 143, attr: "3", job: "3", rare: 1, nskill: 100143, uskill: 200143, maxLvl: 100, evo: "0-143#20-144#50-145" },
    { id: 144, name: "\u6D77\u8C5A\u8DF3\u8DF3", face: 144, attr: "3", job: "3", rare: 1, nskill: 100144, uskill: 200144, maxLvl: 100, evo: "0-143#20-144#50-145" },
    { id: 145, name: "\u6D77\u8C5A\u5E05\u5E05", face: 145, attr: "3", job: "3", rare: 1, nskill: 100145, uskill: 200145, maxLvl: 100, evo: "0-143#20-144#50-145" },
    { id: 146, name: "\u661F\u7075", face: 146, attr: "12", job: "5", rare: 1, nskill: 100146, uskill: 200146, maxLvl: 100, evo: "0-146#20-147#50-148" },
    { id: 147, name: "\u661F\u7FBD", face: 147, attr: "12", job: "5", rare: 1, nskill: 100147, uskill: 200147, maxLvl: 100, evo: "0-146#20-147#50-148" },
    { id: 148, name: "\u661F\u8FB0", face: 148, attr: "12", job: "5", rare: 1, nskill: 100148, uskill: 200148, maxLvl: 100, evo: "0-146#20-147#50-148" },
    { id: 152, name: "\u98DF\u8681\u5E7C\u517D", face: 152, attr: "7", job: "1", rare: 1, nskill: 100152, uskill: 200152, maxLvl: 100, evo: "0-152#20-153#50-154" },
    { id: 153, name: "\u98DF\u8681\u517D", face: 153, attr: "7", job: "1", rare: 1, nskill: 100153, uskill: 200153, maxLvl: 100, evo: "0-152#20-153#50-154" },
    { id: 154, name: "\u98DF\u8681\u5DE8\u517D", face: 154, attr: "7", job: "1", rare: 1, nskill: 100154, uskill: 200154, maxLvl: 100, evo: "0-152#20-153#50-154" },
    { id: 155, name: "\u866B\u8DF3\u8DF3", face: 155, attr: "2", job: "6", rare: 1, nskill: 100155, uskill: 200155, maxLvl: 100, evo: "0-155#20-156#50-157" },
    { id: 156, name: "\u575A\u7532\u866B", face: 156, attr: "2", job: "6", rare: 1, nskill: 100156, uskill: 200156, maxLvl: 100, evo: "0-155#20-156#50-157" },
    { id: 157, name: "\u7532\u866B\u529B\u58EB", face: 157, attr: "2", job: "6", rare: 1, nskill: 100157, uskill: 200157, maxLvl: 100, evo: "0-155#20-156#50-157" },
    { id: 158, name: "\u5B9E\u5B9D\u5B9D", face: 158, attr: "1", job: "3", rare: 1, nskill: 100158, uskill: 200158, maxLvl: 100, evo: "0-158#20-159#50-160" },
    { id: 159, name: "\u5C0F\u5B9E", face: 159, attr: "1", job: "3", rare: 1, nskill: 100159, uskill: 200159, maxLvl: 100, evo: "0-158#20-159#50-160" },
    { id: 160, name: "\u98DE\u5929\u5C0F\u5B9E", face: 160, attr: "1", job: "3", rare: 1, nskill: 100160, uskill: 200160, maxLvl: 100, evo: "0-158#20-159#50-160" },
    { id: 161, name: "\u5E7C\u9F7F\u87B3\u8782", face: 161, attr: "2", job: "1", rare: 1, nskill: 100161, uskill: 200161, maxLvl: 100, evo: "0-161#20-162#50-163" },
    { id: 162, name: "\u66B4\u70C8\u87B3\u8782", face: 162, attr: "2", job: "1", rare: 1, nskill: 100162, uskill: 200162, maxLvl: 100, evo: "0-161#20-162#50-163" },
    { id: 163, name: "\u5229\u5203\u87B3\u8782", face: 163, attr: "2", job: "1", rare: 1, nskill: 100163, uskill: 200163, maxLvl: 100, evo: "0-161#20-162#50-163" },
    { id: 164, name: "\u5C0F\u9A6C\u9A79", face: 164, attr: "4", job: "2", rare: 1, nskill: 100164, uskill: 200164, maxLvl: 100, evo: "0-164#20-165#50-166" },
    { id: 165, name: "\u706B\u529B\u5C0F\u9A6C", face: 165, attr: "4", job: "2", rare: 1, nskill: 100165, uskill: 200165, maxLvl: 100, evo: "0-164#20-165#50-166" },
    { id: 166, name: "\u706B\u529B\u9A6C", face: 166, attr: "4", job: "2", rare: 1, nskill: 100166, uskill: 200166, maxLvl: 100, evo: "0-164#20-165#50-166" },
    { id: 167, name: "\u8C46\u53EE\u8702", face: 167, attr: "1", job: "3", rare: 1, nskill: 100167, uskill: 200167, maxLvl: 100, evo: "0-167#20-168#50-169" },
    { id: 168, name: "\u5C16\u5C3E\u8702", face: 168, attr: "1", job: "3", rare: 1, nskill: 100168, uskill: 200168, maxLvl: 100, evo: "0-167#20-168#50-169" },
    { id: 169, name: "\u5927\u9EC4\u8702", face: 169, attr: "1", job: "3", rare: 1, nskill: 100169, uskill: 200169, maxLvl: 100, evo: "0-167#20-168#50-169" },
    { id: 170, name: "\u5C0F\u65AF\u5DF4\u514B", face: 170, attr: "5", job: "6", rare: 1, nskill: 100170, uskill: 200170, maxLvl: 100, evo: "0-170#20-171#50-172" },
    { id: 171, name: "\u65AF\u5DF4\u514B", face: 171, attr: "5", job: "6", rare: 1, nskill: 100171, uskill: 200171, maxLvl: 100, evo: "0-170#20-171#50-172" },
    { id: 172, name: "\u65AF\u5DF4\u514B\u65AF", face: 172, attr: "5", job: "6", rare: 1, nskill: 100172, uskill: 200172, maxLvl: 100, evo: "0-170#20-171#50-172" },
    { id: 173, name: "\u54AA\u5440", face: 173, attr: "3", job: "2", rare: 1, nskill: 100173, uskill: 200173, maxLvl: 100, evo: "0-173#20-174#50-175" },
    { id: 174, name: "\u54AA\u742A", face: 174, attr: "3", job: "2", rare: 1, nskill: 100174, uskill: 200174, maxLvl: 100, evo: "0-173#20-174#50-175" },
    { id: 175, name: "\u54AA\u9732", face: 175, attr: "3", job: "2", rare: 1, nskill: 100175, uskill: 200175, maxLvl: 100, evo: "0-173#20-174#50-175" },
    { id: 176, name: "\u5494\u4E18", face: 176, attr: "6", job: "3", rare: 1, nskill: 100176, uskill: 200176, maxLvl: 100, evo: "0-176#20-177#50-178" },
    { id: 177, name: "\u5494\u5494", face: 177, attr: "6", job: "3", rare: 1, nskill: 100177, uskill: 200177, maxLvl: 100, evo: "0-176#20-177#50-178" },
    { id: 178, name: "\u7535\u5494\u5494", face: 178, attr: "6", job: "3", rare: 1, nskill: 100178, uskill: 200178, maxLvl: 100, evo: "0-176#20-177#50-178" },
    { id: 179, name: "\u9B54\u679C\u51BB", face: 179, attr: "3", job: "2", rare: 1, nskill: 100179, uskill: 200179, maxLvl: 100, evo: "0-179#20-180#50-181" },
    { id: 180, name: "\u597D\u5947\u679C\u51BB", face: 180, attr: "3", job: "2", rare: 1, nskill: 100180, uskill: 200180, maxLvl: 100, evo: "0-179#20-180#50-181" },
    { id: 181, name: "\u5148\u77E5\u679C\u51BB", face: 181, attr: "3", job: "2", rare: 1, nskill: 100181, uskill: 200181, maxLvl: 100, evo: "0-179#20-180#50-181" },
    { id: 182, name: "\u868A\u9999\u517D", face: 182, attr: "5", job: "5", rare: 1, nskill: 100182, uskill: 200182, maxLvl: 100, evo: "0-182#20-183#50-184" },
    { id: 183, name: "\u868A\u9999\u5377\u5377", face: 183, attr: "5", job: "5", rare: 1, nskill: 100183, uskill: 200183, maxLvl: 100, evo: "0-182#20-183#50-184" },
    { id: 184, name: "\u868A\u9999\u58EE\u58EE", face: 184, attr: "5", job: "5", rare: 1, nskill: 100184, uskill: 200184, maxLvl: 100, evo: "0-182#20-183#50-184" },
    { id: 185, name: "\u5C0F\u9668\u77F3", face: 185, attr: "7", job: "3", rare: 1, nskill: 100185, uskill: 200185, maxLvl: 100, evo: "0-185#20-186#50-187" },
    { id: 186, name: "\u84DD\u5C0F\u661F", face: 186, attr: "7", job: "3", rare: 1, nskill: 100186, uskill: 200186, maxLvl: 100, evo: "0-185#20-186#50-187" },
    { id: 187, name: "\u661F\u84DD\u84DD", face: 187, attr: "7", job: "3", rare: 1, nskill: 100187, uskill: 200187, maxLvl: 100, evo: "0-185#20-186#50-187" },
    { id: 188, name: "\u5361\u5947", face: 188, attr: "13", job: "1", rare: 1, nskill: 100188, uskill: 200188, maxLvl: 100, evo: "0-188#20-189#50-190" },
    { id: 189, name: "\u5361\u5E03\u5947", face: 189, attr: "13", job: "1", rare: 1, nskill: 100189, uskill: 200189, maxLvl: 100, evo: "0-188#20-189#50-190" },
    { id: 190, name: "\u5361\u5E03\u5947\u8BFA", face: 190, attr: "13", job: "1", rare: 1, nskill: 100190, uskill: 200190, maxLvl: 100, evo: "0-188#20-189#50-190" },
    { id: 191, name: "\u5C0F\u68A6", face: 191, attr: "1", job: "5", rare: 1, nskill: 100191, uskill: 200191, maxLvl: 100, evo: "0-191#20-191#50-191" },
    { id: 192, name: "\u54C6\u5566\u68A6\u68A6", face: 192, attr: "13", job: "6", rare: 1, nskill: 100192, uskill: 200192, maxLvl: 100, evo: "0-192#20-192#50-192" },
    { id: 193, name: "\u70ED\u8840\u68A6\u68A6", face: 193, attr: "4", job: "1", rare: 1, nskill: 100193, uskill: 200193, maxLvl: 100, evo: "0-193#20-193#50-193" },
    { id: 194, name: "\u68A6\u9B54", face: 194, attr: "8", job: "2", rare: 1, nskill: 100194, uskill: 200194, maxLvl: 100, evo: "0-194#20-194#50-194" },
    { id: 195, name: "\u5C0F\u8FF7\u7CCA", face: 195, attr: "12", job: "2", rare: 1, nskill: 100195, uskill: 200195, maxLvl: 100, evo: "0-195#20-196#50-197" },
    { id: 196, name: "\u8FF7\u8FF7", face: 196, attr: "12", job: "2", rare: 1, nskill: 100196, uskill: 200196, maxLvl: 100, evo: "0-195#20-196#50-197" },
    { id: 197, name: "\u8FF7\u7CCA\u7CCA", face: 197, attr: "12", job: "2", rare: 1, nskill: 100197, uskill: 200197, maxLvl: 100, evo: "0-195#20-196#50-197" },
    { id: 198, name: "\u7231\u5FC3\u68A6\u68A6", face: 198, attr: "3", job: "4", rare: 1, nskill: 100198, uskill: 200198, maxLvl: 100, evo: "0-198#20-198#50-198" },
    { id: 199, name: "\u6C90\u513F", face: 199, attr: "3", job: "4", rare: 1, nskill: 100199, uskill: 200199, maxLvl: 100, evo: "0-199#20-200#50-201" },
    { id: 200, name: "\u5C0F\u6C90", face: 200, attr: "3", job: "4", rare: 1, nskill: 100200, uskill: 200200, maxLvl: 100, evo: "0-199#20-200#50-201" },
    { id: 201, name: "\u6C90\u6C90", face: 201, attr: "3", job: "4", rare: 1, nskill: 100201, uskill: 200201, maxLvl: 100, evo: "0-199#20-200#50-201" },
    { id: 202, name: "\u82F9\u513F", face: 202, attr: "15", job: "5", rare: 1, nskill: 100202, uskill: 200202, maxLvl: 100, evo: "0-202#20-203#50-204" },
    { id: 203, name: "\u5C0F\u82F9", face: 203, attr: "15", job: "5", rare: 1, nskill: 100203, uskill: 200203, maxLvl: 100, evo: "0-202#20-203#50-204" },
    { id: 204, name: "\u5C0F\u82F9\u679C", face: 204, attr: "15", job: "5", rare: 1, nskill: 100204, uskill: 200204, maxLvl: 100, evo: "0-202#20-203#50-204" },
    { id: 205, name: "\u74DC\u74DC", face: 205, attr: "15", job: "3", rare: 1, nskill: 100205, uskill: 200205, maxLvl: 100, evo: "0-205#20-206#50-207" },
    { id: 206, name: "\u5C0F\u74DC", face: 206, attr: "15", job: "3", rare: 1, nskill: 100206, uskill: 200206, maxLvl: 100, evo: "0-205#20-206#50-207" },
    { id: 207, name: "\u5C0F\u897F\u74DC", face: 207, attr: "15", job: "3", rare: 1, nskill: 100207, uskill: 200207, maxLvl: 100, evo: "0-205#20-206#50-207" },
    { id: 208, name: "\u70BC\u91D1\u68A6\u68A6", face: 208, attr: "7", job: "5", rare: 1, nskill: 100208, uskill: 200208, maxLvl: 100, evo: "0-208#20-208#50-208" },
    { id: 209, name: "\u84DD\u602A\u602A", face: 209, attr: "8", job: "1", rare: 1, nskill: 100209, uskill: 200209, maxLvl: 100, evo: "0-209#20-210#50-211" },
    { id: 210, name: "\u7D2B\u602A\u602A", face: 210, attr: "8", job: "1", rare: 1, nskill: 100210, uskill: 200210, maxLvl: 100, evo: "0-209#20-210#50-211" },
    { id: 211, name: "\u602A\u602A", face: 211, attr: "8", job: "1", rare: 1, nskill: 100211, uskill: 200211, maxLvl: 100, evo: "0-209#20-210#50-211" },
    { id: 212, name: "\u4E56\u5B9D\u5B9D", face: 212, attr: "12", job: "2", rare: 1, nskill: 100212, uskill: 200212, maxLvl: 100, evo: "0-212#20-213#50-214" },
    { id: 213, name: "\u4E56\u5929\u4F7F", face: 213, attr: "12", job: "2", rare: 1, nskill: 100213, uskill: 200213, maxLvl: 100, evo: "0-212#20-213#50-214" },
    { id: 214, name: "\u4E56\u4E56", face: 214, attr: "12", job: "2", rare: 1, nskill: 100214, uskill: 200214, maxLvl: 100, evo: "0-212#20-213#50-214" },
    { id: 215, name: "\u6697\u9ED1\u68A6\u68A6", face: 215, attr: "8", job: "2", rare: 1, nskill: 100215, uskill: 200215, maxLvl: 100, evo: "0-215#20-215#50-215" },
    { id: 216, name: "\u5C0F\u7CBD\u5B50", face: 216, attr: "15", job: "6", rare: 1, nskill: 100216, uskill: 200216, maxLvl: 100, evo: "0-216#20-217#50-218" },
    { id: 217, name: "\u5C0F\u7CBD", face: 217, attr: "15", job: "6", rare: 1, nskill: 100217, uskill: 200217, maxLvl: 100, evo: "0-216#20-217#50-218" },
    { id: 218, name: "\u5927\u7CBD", face: 218, attr: "15", job: "6", rare: 1, nskill: 100218, uskill: 200218, maxLvl: 100, evo: "0-216#20-217#50-218" },
    { id: 219, name: "\u5C0F\u5341\u516D", face: 219, attr: "10", job: "5", rare: 1, nskill: 100219, uskill: 200219, maxLvl: 100, evo: "0-219#20-220#50-221" },
    { id: 220, name: "\u5341\u516D\u4ED4", face: 220, attr: "10", job: "5", rare: 1, nskill: 100220, uskill: 200220, maxLvl: 100, evo: "0-219#20-220#50-221" },
    { id: 221, name: "\u5341\u516D", face: 221, attr: "10", job: "5", rare: 1, nskill: 100221, uskill: 200221, maxLvl: 100, evo: "0-219#20-220#50-221" },
    { id: 222, name: "\u9752\u9752\u866B", face: 222, attr: "5", job: "2", rare: 1, nskill: 100222, uskill: 200222, maxLvl: 100, evo: "0-222#20-223#50-224" },
    { id: 223, name: "\u5C0F\u8774\u8776", face: 223, attr: "5", job: "2", rare: 1, nskill: 100223, uskill: 200223, maxLvl: 100, evo: "0-222#20-223#50-224" },
    { id: 224, name: "\u82B1\u8774\u8776", face: 224, attr: "5", job: "2", rare: 1, nskill: 100224, uskill: 200224, maxLvl: 100, evo: "0-222#20-223#50-224" },
    { id: 225, name: "\u5C0F\u8C46", face: 225, attr: "1", job: "1", rare: 1, nskill: 100225, uskill: 200225, maxLvl: 100, evo: "0-225#20-226#50-227" },
    { id: 226, name: "\u8C46\u8C46", face: 226, attr: "1", job: "1", rare: 1, nskill: 100226, uskill: 200226, maxLvl: 100, evo: "0-225#20-226#50-227" },
    { id: 227, name: "\u81EA\u7206\u8C46", face: 227, attr: "1", job: "1", rare: 1, nskill: 100227, uskill: 200227, maxLvl: 100, evo: "0-225#20-226#50-227" },
    { id: 228, name: "\u574F\u4ED4\u4ED4", face: 228, attr: "8", job: "1", rare: 1, nskill: 100228, uskill: 200228, maxLvl: 100, evo: "0-228#20-229#50-230" },
    { id: 229, name: "\u574F\u5C0F\u5B50", face: 229, attr: "8", job: "1", rare: 1, nskill: 100229, uskill: 200229, maxLvl: 100, evo: "0-228#20-229#50-230" },
    { id: 230, name: "\u574F\u574F", face: 230, attr: "8", job: "1", rare: 1, nskill: 100230, uskill: 200230, maxLvl: 100, evo: "0-228#20-229#50-230" },
    { id: 231, name: "\u542C\u97F3", face: 231, attr: "3", job: "4", rare: 1, nskill: 100231, uskill: 200231, maxLvl: 100, evo: "0-231#20-232#50-233" },
    { id: 232, name: "\u542C\u4E50", face: 232, attr: "3", job: "4", rare: 1, nskill: 100232, uskill: 200232, maxLvl: 100, evo: "0-231#20-232#50-233" },
    { id: 233, name: "\u542C\u542C", face: 233, attr: "3", job: "4", rare: 1, nskill: 100233, uskill: 200233, maxLvl: 100, evo: "0-231#20-232#50-233" },
    { id: 234, name: "\u8BDD\u8A00", face: 234, attr: "4", job: "5", rare: 1, nskill: 100234, uskill: 200234, maxLvl: 100, evo: "0-234#20-235#50-236" },
    { id: 235, name: "\u8BDD\u8BED", face: 235, attr: "4", job: "5", rare: 1, nskill: 100235, uskill: 200235, maxLvl: 100, evo: "0-234#20-235#50-236" },
    { id: 236, name: "\u8BDD\u8BDD", face: 236, attr: "4", job: "5", rare: 1, nskill: 100236, uskill: 200236, maxLvl: 100, evo: "0-234#20-235#50-236" },
    { id: 237, name: "\u5C0F\u864E\u738B", face: 237, attr: "14", job: "5", rare: 1, nskill: 100237, uskill: 200237, maxLvl: 100, evo: "0-237#20-238#50-239" },
    { id: 238, name: "\u731B\u864E\u738B", face: 238, attr: "14", job: "5", rare: 1, nskill: 100238, uskill: 200238, maxLvl: 100, evo: "0-237#20-238#50-239" },
    { id: 239, name: "\u4E71\u6597\u738B", face: 239, attr: "14", job: "5", rare: 1, nskill: 100239, uskill: 200239, maxLvl: 100, evo: "0-237#20-238#50-239" },
    { id: 240, name: "\u963F\u91CC", face: 240, attr: "14", job: "1", rare: 1, nskill: 100240, uskill: 200240, maxLvl: 100, evo: "0-240#20-241#50-242" },
    { id: 241, name: "\u62F3\u624B\u963F\u91CC", face: 241, attr: "14", job: "1", rare: 1, nskill: 100241, uskill: 200241, maxLvl: 100, evo: "0-240#20-241#50-242" },
    { id: 242, name: "\u62F3\u738B\u963F\u91CC", face: 242, attr: "14", job: "1", rare: 1, nskill: 100242, uskill: 200242, maxLvl: 100, evo: "0-240#20-241#50-242" },
    { id: 243, name: "\u5C0F\u9F99\u4ED4", face: 243, attr: "14", job: "3", rare: 1, nskill: 100243, uskill: 200243, maxLvl: 100, evo: "0-243#20-244#50-245" },
    { id: 244, name: "\u98DE\u9556\u5C0F\u9F99", face: 244, attr: "14", job: "3", rare: 1, nskill: 100244, uskill: 200244, maxLvl: 100, evo: "0-243#20-244#50-245" },
    { id: 245, name: "\u5FCD\u8005\u5C0F\u9F99", face: 245, attr: "14", job: "3", rare: 1, nskill: 100245, uskill: 200245, maxLvl: 100, evo: "0-243#20-244#50-245" },
    { id: 246, name: "\u996D\u5B9D", face: 246, attr: "15", job: "6", rare: 1, nskill: 100246, uskill: 200246, maxLvl: 100, evo: "0-246#20-247#50-248" },
    { id: 247, name: "\u996D\u4ED4", face: 247, attr: "15", job: "6", rare: 1, nskill: 100247, uskill: 200247, maxLvl: 100, evo: "0-246#20-247#50-248" },
    { id: 248, name: "\u996D\u996D", face: 248, attr: "15", job: "6", rare: 1, nskill: 100248, uskill: 200248, maxLvl: 100, evo: "0-246#20-247#50-248" },
    { id: 249, name: "\u5927\u80C3\u561F\u561F", face: 249, attr: "15", job: "1", rare: 1, nskill: 100249, uskill: 200249, maxLvl: 100, evo: "0-249#20-250#50-251" },
    { id: 250, name: "\u5927\u80C3\u80A5\u80A5", face: 250, attr: "15", job: "1", rare: 1, nskill: 100250, uskill: 200250, maxLvl: 100, evo: "0-249#20-250#50-251" },
    { id: 251, name: "\u5927\u80C3\u738B", face: 251, attr: "15", job: "1", rare: 1, nskill: 100251, uskill: 200251, maxLvl: 100, evo: "0-249#20-250#50-251" },
    { id: 252, name: "\u5C0F\u7C73\u6DC7", face: 252, attr: "15", job: "2", rare: 1, nskill: 100252, uskill: 200252, maxLvl: 100, evo: "0-252#20-253#50-254" },
    { id: 253, name: "\u7C73\u6DC7", face: 253, attr: "15", job: "2", rare: 1, nskill: 100253, uskill: 200253, maxLvl: 100, evo: "0-252#20-253#50-254" },
    { id: 254, name: "\u7C73\u6DC7\u6DCB", face: 254, attr: "15", job: "2", rare: 1, nskill: 100254, uskill: 200254, maxLvl: 100, evo: "0-252#20-253#50-254" },
    { id: 255, name: "\u5C0F\u9762\u5305", face: 255, attr: "15", job: "4", rare: 1, nskill: 100255, uskill: 200255, maxLvl: 100, evo: "0-255#20-256#50-257" },
    { id: 256, name: "\u9762\u5305\u4ED4", face: 256, attr: "15", job: "4", rare: 1, nskill: 100256, uskill: 200256, maxLvl: 100, evo: "0-255#20-256#50-257" },
    { id: 257, name: "\u9762\u5305\u4FA0", face: 257, attr: "15", job: "4", rare: 1, nskill: 100257, uskill: 200257, maxLvl: 100, evo: "0-255#20-256#50-257" },
    { id: 258, name: "\u9EA6\u514B", face: 258, attr: "6", job: "3", rare: 1, nskill: 100258, uskill: 200258, maxLvl: 100, evo: "0-258#20-259#50-260" },
    { id: 259, name: "\u9EA6\u514B\u900A", face: 259, attr: "6", job: "3", rare: 1, nskill: 100259, uskill: 200259, maxLvl: 100, evo: "0-258#20-259#50-260" },
    { id: 260, name: "\u9EA6\u9738", face: 260, attr: "6", job: "3", rare: 1, nskill: 100260, uskill: 200260, maxLvl: 100, evo: "0-258#20-259#50-260" },
    { id: 261, name: "\u96EA\u718A\u5B9D\u5B9D", face: 261, attr: "10", job: "2", rare: 1, nskill: 100261, uskill: 200261, maxLvl: 100, evo: "0-261#20-262#50-263" },
    { id: 262, name: "\u96EA\u4EBA\u5C0F\u718A", face: 262, attr: "10", job: "2", rare: 1, nskill: 100262, uskill: 200262, maxLvl: 100, evo: "0-261#20-262#50-263" },
    { id: 263, name: "\u96EA\u4EBA\u718A", face: 263, attr: "10", job: "2", rare: 1, nskill: 100263, uskill: 200263, maxLvl: 100, evo: "0-261#20-262#50-263" },
    { id: 264, name: "\u9B54\u514B", face: 264, attr: "7", job: "5", rare: 1, nskill: 100264, uskill: 200264, maxLvl: 100, evo: "0-264#20-265#50-266" },
    { id: 265, name: "\u9B54\u514B\u65AF", face: 265, attr: "7", job: "5", rare: 1, nskill: 100265, uskill: 200265, maxLvl: 100, evo: "0-264#20-265#50-266" },
    { id: 266, name: "\u9B54\u5251\u514B\u65AF", face: 266, attr: "7", job: "5", rare: 1, nskill: 100266, uskill: 200266, maxLvl: 100, evo: "0-264#20-265#50-266" },
    { id: 267, name: "\u8D1D\u8D1D", face: 267, attr: "6", job: "1", rare: 1, nskill: 100267, uskill: 200267, maxLvl: 100, evo: "0-267#20-268#50-269" },
    { id: 268, name: "\u5C0F\u8D1D", face: 268, attr: "6", job: "1", rare: 1, nskill: 100268, uskill: 200268, maxLvl: 100, evo: "0-267#20-268#50-269" },
    { id: 269, name: "\u8D1D\u5C0F\u82AC", face: 269, attr: "6", job: "1", rare: 1, nskill: 100269, uskill: 200269, maxLvl: 100, evo: "0-267#20-268#50-269" },
    { id: 270, name: "\u5C0F\u54AA", face: 270, attr: "3", job: "5", rare: 1, nskill: 100270, uskill: 200270, maxLvl: 100, evo: "0-270#20-271#50-272" },
    { id: 271, name: "\u5C0F\u54C6", face: 271, attr: "3", job: "5", rare: 1, nskill: 100271, uskill: 200271, maxLvl: 100, evo: "0-270#20-271#50-272" },
    { id: 272, name: "\u54C6\u6765\u54AA", face: 272, attr: "3", job: "5", rare: 1, nskill: 100272, uskill: 200272, maxLvl: 100, evo: "0-270#20-271#50-272" },
    { id: 273, name: "\u6587\u6D1B\u6D1B", face: 273, attr: "1", job: "4", rare: 1, nskill: 100273, uskill: 200273, maxLvl: 100, evo: "0-273#30-274#50-274" },
    { id: 274, name: "\u6587\u6D1B\u514B", face: 274, attr: "1", job: "4", rare: 1, nskill: 100274, uskill: 200274, maxLvl: 100, evo: "0-273#30-274#50-274" },
    { id: 275, name: "\u7FD4\u5B9D", face: 275, attr: "4", job: "1", rare: 1, nskill: 100275, uskill: 200275, maxLvl: 100, evo: "0-275#20-276#50-277" },
    { id: 276, name: "\u7FD4\u7FD4", face: 276, attr: "4", job: "1", rare: 1, nskill: 100276, uskill: 210276, maxLvl: 100, evo: "0-275#20-276#50-277" },
    { id: 277, name: "\u6218\u795E\u7FD4\u7FD4", face: 277, attr: "4", job: "1", rare: 1, nskill: 100277, uskill: 210277, maxLvl: 100, evo: "0-275#20-276#50-277" },
    { id: 278, name: "\u5C0F\u98DE\u54E5", face: 278, attr: "12", job: "3", rare: 1, nskill: 100278, uskill: 210278, maxLvl: 100, evo: "0-278#20-279#50-280" },
    { id: 279, name: "\u98DE\u98DE\u54E5", face: 279, attr: "12", job: "3", rare: 1, nskill: 100279, uskill: 210279, maxLvl: 100, evo: "0-278#20-279#50-280" },
    { id: 280, name: "\u548C\u5E73\u54E5", face: 280, attr: "12", job: "3", rare: 1, nskill: 100280, uskill: 210280, maxLvl: 100, evo: "0-278#20-279#50-280" },
    { id: 281, name: "\u5F69\u8C46\u8C46", face: 281, attr: "1", job: "5", rare: 1, nskill: 100281, uskill: 210281, maxLvl: 100, evo: "0-281#20-282#50-283" },
    { id: 282, name: "\u5F69\u5A03\u5A03", face: 282, attr: "1", job: "5", rare: 1, nskill: 100282, uskill: 210282, maxLvl: 100, evo: "0-281#20-282#50-283" },
    { id: 283, name: "\u4E94\u5F69\u798F\u5A03", face: 283, attr: "1", job: "5", rare: 1, nskill: 100283, uskill: 210283, maxLvl: 100, evo: "0-281#20-282#50-283" },
    { id: 284, name: "\u6469\u65AF", face: 284, attr: "10", job: "2", rare: 1, nskill: 100284, uskill: 210284, maxLvl: 100, evo: "0-284#20-285#50-286" },
    { id: 285, name: "\u6469\u5C14\u65AF", face: 285, attr: "10", job: "2", rare: 1, nskill: 100285, uskill: 200285, maxLvl: 100, evo: "0-284#20-285#50-286" },
    { id: 286, name: "\u798F\u5C14\u6469\u65AF", face: 286, attr: "10", job: "2", rare: 1, nskill: 100286, uskill: 200286, maxLvl: 100, evo: "0-284#20-285#50-286" },
    { id: 287, name: "\u534E\u5C14", face: 287, attr: "2", job: "4", rare: 1, nskill: 100287, uskill: 200287, maxLvl: 100, evo: "0-287#20-288#50-289" },
    { id: 288, name: "\u534E\u5A01", face: 288, attr: "2", job: "4", rare: 1, nskill: 100288, uskill: 200288, maxLvl: 100, evo: "0-287#20-288#50-289" },
    { id: 289, name: "\u534E\u751F", face: 289, attr: "2", job: "4", rare: 1, nskill: 100289, uskill: 200289, maxLvl: 100, evo: "0-287#20-288#50-289" },
    { id: 290, name: "\u867E\u7C73\u738B", face: 290, attr: "3", job: "6", rare: 1, nskill: 100290, uskill: 200290, maxLvl: 100, evo: "0-290#20-291#50-292" },
    { id: 291, name: "\u9F99\u867E\u738B", face: 291, attr: "3", job: "6", rare: 1, nskill: 100291, uskill: 200291, maxLvl: 100, evo: "0-290#20-291#50-292" },
    { id: 292, name: "\u6D77\u8D3C\u738B", face: 292, attr: "3", job: "6", rare: 1, nskill: 100292, uskill: 200292, maxLvl: 100, evo: "0-290#20-291#50-292" },
    { id: 293, name: "a", face: 293, attr: "1", job: "5", rare: 1, nskill: 100293, uskill: 200293, maxLvl: 100, evo: "0-293#30-294#50-294" },
    { id: 294, name: "A", face: 294, attr: "1", job: "5", rare: 1, nskill: 100294, uskill: 200294, maxLvl: 100, evo: "0-293#30-294#50-294" },
    { id: 295, name: "q", face: 295, attr: "1", job: "5", rare: 1, nskill: 100295, uskill: 200295, maxLvl: 100, evo: "0-295#30-296#50-296" },
    { id: 296, name: "Q", face: 296, attr: "1", job: "5", rare: 1, nskill: 100296, uskill: 200296, maxLvl: 100, evo: "0-295#30-296#50-296" },
    { id: 297, name: "o", face: 297, attr: "1", job: "5", rare: 1, nskill: 100297, uskill: 200297, maxLvl: 100, evo: "0-297#30-298#50-298" },
    { id: 298, name: "O", face: 298, attr: "1", job: "5", rare: 1, nskill: 100298, uskill: 200298, maxLvl: 100, evo: "0-297#30-298#50-298" },
    { id: 299, name: "i", face: 299, attr: "1", job: "5", rare: 1, nskill: 100299, uskill: 200299, maxLvl: 100, evo: "0-299#30-300#50-300" },
    { id: 300, name: "I", face: 300, attr: "1", job: "5", rare: 1, nskill: 100300, uskill: 200300, maxLvl: 100, evo: "0-299#30-300#50-300" },
    { id: 301, name: "\u4E00\u4E00", face: 301, attr: "12", job: "3", rare: 1, nskill: 100301, uskill: 200301, maxLvl: 100, evo: "0-301#20-302#50-303" },
    { id: 302, name: "\u4E00\u5341", face: 302, attr: "12", job: "3", rare: 1, nskill: 100302, uskill: 200302, maxLvl: 100, evo: "0-301#20-302#50-303" },
    { id: 303, name: "\u4F70\u4F70", face: 303, attr: "12", job: "3", rare: 1, nskill: 100303, uskill: 200303, maxLvl: 100, evo: "0-301#20-302#50-303" },
    { id: 304, name: "\u5C0F\u7EA2\u5E3D", face: 304, attr: "1", job: "2", rare: 1, nskill: 100304, uskill: 200304, maxLvl: 100, evo: "0-304#20-305#50-306" },
    { id: 305, name: "\u7EA2\u5E3D\u515C", face: 305, attr: "1", job: "2", rare: 1, nskill: 100305, uskill: 200305, maxLvl: 100, evo: "0-304#20-305#50-306" },
    { id: 306, name: "\u7EA2\u5E3D\u515C\u515C", face: 306, attr: "1", job: "2", rare: 1, nskill: 100306, uskill: 200306, maxLvl: 100, evo: "0-304#20-305#50-306" },
    { id: 307, name: "\u6697", face: 307, attr: "8", job: "2", rare: 1, nskill: 100307, uskill: 200307, maxLvl: 100, evo: "0-307#20-308#50-309" },
    { id: 308, name: "\u6697\u591C", face: 308, attr: "8", job: "2", rare: 1, nskill: 100308, uskill: 200308, maxLvl: 100, evo: "0-307#20-308#50-309" },
    { id: 309, name: "\u6697\u6C99", face: 309, attr: "8", job: "2", rare: 1, nskill: 100309, uskill: 200309, maxLvl: 100, evo: "0-307#20-308#50-309" },
    { id: 310, name: "\u660E", face: 310, attr: "14", job: "3", rare: 1, nskill: 100310, uskill: 200310, maxLvl: 100, evo: "0-310#20-311#50-312" },
    { id: 311, name: "\u660E\u5929", face: 311, attr: "14", job: "3", rare: 1, nskill: 100311, uskill: 200311, maxLvl: 100, evo: "0-310#20-311#50-312" },
    { id: 312, name: "\u660E\u9053", face: 312, attr: "14", job: "3", rare: 1, nskill: 100312, uskill: 200312, maxLvl: 100, evo: "0-310#20-311#50-312" },
    { id: 313, name: "\u9EC4\u91D1\u6587\u6D1B\u514B", face: 313, attr: "13", job: "3", rare: 1, nskill: 100313, uskill: 200313, maxLvl: 100, evo: "0-313#20-313#50-313" },
    { id: 314, name: "\u8FBE\u8428", face: 314, attr: "7", job: "5", rare: 3, nskill: 100314, uskill: 200314, maxLvl: 100, evo: "0-314#20-315#50-316" },
    { id: 315, name: "\u5361\u8428", face: 315, attr: "7", job: "5", rare: 3, nskill: 100315, uskill: 200315, maxLvl: 100, evo: "0-314#20-315#50-316" },
    { id: 316, name: "\u6D1B\u8428", face: 316, attr: "7", job: "5", rare: 3, nskill: 100316, uskill: 200316, maxLvl: 100, evo: "0-314#20-315#50-316" },
    { id: 317, name: "\u5C0F\u84DD\u8760", face: 317, attr: "12", job: "3", rare: 1, nskill: 100317, uskill: 200317, maxLvl: 100, evo: "0-317#20-318#50-319" },
    { id: 318, name: "\u6241\u5C3E\u8760", face: 318, attr: "12", job: "3", rare: 1, nskill: 100318, uskill: 200318, maxLvl: 100, evo: "0-317#20-318#50-319" },
    { id: 319, name: "\u7535\u5C3E\u8760", face: 319, attr: "12", job: "3", rare: 1, nskill: 100319, uskill: 200319, maxLvl: 100, evo: "0-317#20-318#50-319" },
    { id: 320, name: "\u6240\u7F57", face: 320, attr: "8", job: "1", rare: 3, nskill: 100320, uskill: 200320, maxLvl: 100, evo: "0-320#20-321#50-322" },
    { id: 321, name: "\u6240\u7F57\u65AF", face: 321, attr: "8", job: "1", rare: 3, nskill: 100321, uskill: 200321, maxLvl: 100, evo: "0-320#20-321#50-322" },
    { id: 322, name: "\u6697\u5F71\u6240\u7F57", face: 322, attr: "8", job: "1", rare: 3, nskill: 100322, uskill: 200322, maxLvl: 100, evo: "0-320#20-321#50-322" },
    { id: 323, name: "\u5C0F\u5E7D", face: 323, attr: "16", job: "2", rare: 1, nskill: 100323, uskill: 200323, maxLvl: 100, evo: "0-323#20-324#50-325" },
    { id: 324, name: "\u5E7D\u5E7D", face: 324, attr: "16", job: "2", rare: 1, nskill: 100324, uskill: 200324, maxLvl: 100, evo: "0-323#20-324#50-325" },
    { id: 325, name: "\u5C0F\u5E7D\u7075", face: 325, attr: "16", job: "2", rare: 1, nskill: 100325, uskill: 200325, maxLvl: 100, evo: "0-323#20-324#50-325" },
    { id: 326, name: "\u76AE\u76AE\u9E2D", face: 326, attr: "3", job: "5", rare: 1, nskill: 100326, uskill: 200326, maxLvl: 100, evo: "0-326#30-327#50-327" },
    { id: 327, name: "\u6A61\u76AE\u9E2D", face: 327, attr: "3", job: "5", rare: 1, nskill: 100327, uskill: 200327, maxLvl: 100, evo: "0-326#30-327#50-327" },
    { id: 328, name: "\u5C0F\u4EBA\u5175", face: 328, attr: "13", job: "3", rare: 1, nskill: 100328, uskill: 200328, maxLvl: 100, evo: "0-328#20-329#50-330" },
    { id: 329, name: "\u5C0F\u536B\u5175", face: 329, attr: "13", job: "3", rare: 1, nskill: 100329, uskill: 200329, maxLvl: 100, evo: "0-328#20-329#50-330" },
    { id: 330, name: "\u519B\u58EB\u957F", face: 330, attr: "13", job: "3", rare: 1, nskill: 100330, uskill: 200330, maxLvl: 100, evo: "0-328#20-329#50-330" },
    { id: 331, name: "\u95EA\u7535\u9E1F", face: 331, attr: "6", job: "2", rare: 1, nskill: 100331, uskill: 200331, maxLvl: 100, evo: "0-331#20-332#50-333" },
    { id: 332, name: "\u96F7\u7535\u9E1F", face: 332, attr: "6", job: "2", rare: 1, nskill: 100332, uskill: 200332, maxLvl: 100, evo: "0-331#20-332#50-333" },
    { id: 333, name: "\u96F7\u9E23\u9E1F", face: 333, attr: "6", job: "2", rare: 1, nskill: 100333, uskill: 200333, maxLvl: 100, evo: "0-333#20-333#50-333" },
    { id: 334, name: "\u6DD8\u6C14\u5154", face: 334, attr: "3", job: "3", rare: 1, nskill: 100334, uskill: 200334, maxLvl: 100, evo: "0-334#20-335#50-336" },
    { id: 335, name: "\u673A\u7075\u5154", face: 335, attr: "3", job: "3", rare: 1, nskill: 100335, uskill: 200335, maxLvl: 100, evo: "0-334#20-335#50-336" },
    { id: 336, name: "\u841D\u535C\u5154", face: 336, attr: "3", job: "3", rare: 1, nskill: 100336, uskill: 200336, maxLvl: 100, evo: "0-334#20-335#50-336" },
    { id: 337, name: "\u6CF0\u5409", face: 337, attr: "16", job: "1", rare: 1, nskill: 100337, uskill: 200337, maxLvl: 100, evo: "0-337#20-338#50-339" },
    { id: 338, name: "\u6CF0\u864E", face: 338, attr: "16", job: "1", rare: 1, nskill: 100338, uskill: 200338, maxLvl: 100, evo: "0-337#20-338#50-339" },
    { id: 339, name: "\u6CF0\u683C", face: 339, attr: "16", job: "1", rare: 1, nskill: 100339, uskill: 200339, maxLvl: 100, evo: "0-337#20-338#50-339" },
    { id: 340, name: "\u4F0A\u83AB", face: 340, attr: "1", job: "5", rare: 1, nskill: 100340, uskill: 200340, maxLvl: 100, evo: "0-340#20-340#50-340" },
    { id: 341, name: "\u571F\u4F0A\u83AB", face: 341, attr: "7", job: "1", rare: 1, nskill: 100341, uskill: 200341, maxLvl: 100, evo: "0-341#20-341#50-341" },
    { id: 342, name: "\u7535\u4F0A\u83AB", face: 342, attr: "6", job: "3", rare: 1, nskill: 100342, uskill: 200342, maxLvl: 100, evo: "0-342#20-342#50-342" },
    { id: 343, name: "\u4E4C\u5C0F\u5C0F", face: 343, attr: "1", job: "2", rare: 1, nskill: 100343, uskill: 200343, maxLvl: 100, evo: "0-343#20-344#50-345" },
    { id: 344, name: "\u4E4C\u62C9", face: 344, attr: "1", job: "2", rare: 1, nskill: 100344, uskill: 200344, maxLvl: 100, evo: "0-343#20-344#50-345" },
    { id: 345, name: "\u4E4C\u62C9\u62C9", face: 345, attr: "1", job: "2", rare: 1, nskill: 100345, uskill: 200345, maxLvl: 100, evo: "0-343#20-344#50-345" },
    { id: 346, name: "\u5976\u6CB9\u599E\u599E", face: 346, attr: "15", job: "4", rare: 1, nskill: 100346, uskill: 200346, maxLvl: 100, evo: "0-346#30-347#50-347" },
    { id: 347, name: "\u5976\u6CB9\u5C0F\u59B9", face: 347, attr: "15", job: "4", rare: 1, nskill: 100347, uskill: 200347, maxLvl: 100, evo: "0-346#30-347#50-347" },
    { id: 348, name: "\u84DD\u661F\u9E7F", face: 348, attr: "16", job: "1", rare: 1, nskill: 100348, uskill: 200348, maxLvl: 100, evo: "0-348#30-349#50-349" },
    { id: 349, name: "\u661F\u5149\u9E7F", face: 349, attr: "16", job: "1", rare: 1, nskill: 100349, uskill: 200349, maxLvl: 100, evo: "0-348#30-349#50-349" },
    { id: 350, name: "\u53E4\u62C9\u987F", face: 350, attr: "8", job: "2", rare: 1, nskill: 100350, uskill: 200350, maxLvl: 100, evo: "0-350#20-350#50-350" },
    { id: 351, name: "\u4E38\u5B50\u718A", face: 351, attr: "1", job: "1", rare: 1, nskill: 100351, uskill: 200351, maxLvl: 100, evo: "0-351#20-352#50-353" },
    { id: 352, name: "\u4E91\u6735\u718A", face: 352, attr: "1", job: "1", rare: 1, nskill: 100352, uskill: 200352, maxLvl: 100, evo: "0-351#20-352#50-353" },
    { id: 353, name: "\u5929\u4F7F\u5C0F\u718A", face: 353, attr: "1", job: "1", rare: 1, nskill: 100353, uskill: 200353, maxLvl: 100, evo: "0-351#20-352#50-353" },
    { id: 354, name: "\u98CE\u4F0A\u83AB", face: 354, attr: "5", job: "4", rare: 1, nskill: 100354, uskill: 200354, maxLvl: 100, evo: "0-354#20-354#50-354" },
    { id: 355, name: "\u6B66\u4F0A\u83AB", face: 355, attr: "14", job: "6", rare: 1, nskill: 100355, uskill: 200355, maxLvl: 100, evo: "0-355#20-355#50-355" },
    { id: 356, name: "\u6258\u514B", face: 356, attr: "1", job: "3", rare: 1, nskill: 100356, uskill: 200356, maxLvl: 100, evo: "0-356#30-357#50-357" },
    { id: 357, name: "\u6258\u5C3C", face: 357, attr: "1", job: "3", rare: 1, nskill: 100357, uskill: 200357, maxLvl: 100, evo: "0-356#30-357#50-357" },
    { id: 358, name: "\u661F\u683C\u7236\u4EB2", face: 358, attr: "6", job: "2", rare: 3, nskill: 100358, uskill: 200358, maxLvl: 100, evo: "0-358#20-358#50-358" },
    { id: 359, name: "\u661F\u683C\u6BCD\u4EB2", face: 359, attr: "11", job: "4", rare: 3, nskill: 100359, uskill: 200359, maxLvl: 100, evo: "0-359#20-359#50-359" },
    { id: 360, name: "\u53CC\u70AE\u8FBE\u9C81", face: 360, attr: "1", job: "3", rare: 1, nskill: 100360, uskill: 200360, maxLvl: 100, evo: "0-360#20-360#50-360" },
    { id: 361, name: "\u5C0F\u7075\u9F99", face: 361, attr: "12", job: "3", rare: 1, nskill: 100361, uskill: 200361, maxLvl: 100, evo: "0-361#30-362#50-362" },
    { id: 362, name: "\u98DE\u7075\u9F99", face: 362, attr: "12", job: "3", rare: 1, nskill: 100362, uskill: 200362, maxLvl: 100, evo: "0-361#30-362#50-362" },
    { id: 363, name: "\u772F\u773C\u9F9F", face: 363, attr: "7", job: "6", rare: 1, nskill: 100363, uskill: 200363, maxLvl: 100, evo: "0-363#30-364#50-364" },
    { id: 364, name: "\u6811\u82BD\u9F9F", face: 364, attr: "7", job: "6", rare: 1, nskill: 100364, uskill: 200364, maxLvl: 100, evo: "0-363#30-364#50-364" },
    { id: 365, name: "\u6B66\u827A", face: 365, attr: "14", job: "6", rare: 1, nskill: 100365, uskill: 200365, maxLvl: 100, evo: "0-365#30-366#50-366" },
    { id: 366, name: "\u6B66\u6708\u5929", face: 366, attr: "14", job: "6", rare: 1, nskill: 100366, uskill: 200366, maxLvl: 100, evo: "0-365#30-366#50-366" },
    { id: 367, name: "\u706B\u4F0A\u83AB", face: 367, attr: "4", job: "2", rare: 1, nskill: 100367, uskill: 200367, maxLvl: 100, evo: "0-367#20-367#50-367" },
    { id: 368, name: "\u94E0\u725B\u725B", face: 368, attr: "1", job: "1", rare: 1, nskill: 100368, uskill: 200368, maxLvl: 100, evo: "0-368#20-369#50-370" },
    { id: 369, name: "\u6218\u58EB\u725B\u725B", face: 369, attr: "1", job: "1", rare: 1, nskill: 100369, uskill: 200369, maxLvl: 100, evo: "0-368#20-369#50-370" },
    { id: 370, name: "\u677F\u65A7\u725B\u725B", face: 370, attr: "1", job: "1", rare: 1, nskill: 100370, uskill: 200370, maxLvl: 100, evo: "0-368#20-369#50-370" },
    { id: 371, name: "\u51B0\u7075\u513F", face: 371, attr: "10", job: "4", rare: 1, nskill: 100371, uskill: 200371, maxLvl: 100, evo: "0-371#30-372#50-372" },
    { id: 372, name: "\u51B0\u5947\u5E03", face: 372, attr: "10", job: "4", rare: 1, nskill: 100372, uskill: 200372, maxLvl: 100, evo: "0-371#30-372#50-372" },
    { id: 373, name: "\u5FC3\u5E7B", face: 373, attr: "17", job: "2", rare: 1, nskill: 100373, uskill: 200373, maxLvl: 100, evo: "0-373#30-374#50-374" },
    { id: 374, name: "\u5E7B\u5FC3\u6674", face: 374, attr: "17", job: "2", rare: 1, nskill: 100374, uskill: 200374, maxLvl: 100, evo: "0-373#30-374#50-374" },
    { id: 375, name: "\u706B\u821E", face: 375, attr: "4", job: "3", rare: 1, nskill: 100375, uskill: 200375, maxLvl: 100, evo: "0-375#30-376#50-376" },
    { id: 376, name: "\u4E0D\u77E5\u706B", face: 376, attr: "4", job: "3", rare: 1, nskill: 100376, uskill: 200376, maxLvl: 100, evo: "0-375#30-376#50-376" },
    { id: 377, name: "\u5149\u4E4B\u5B50", face: 377, attr: "11", job: "1", rare: 1, nskill: 100377, uskill: 200377, maxLvl: 100, evo: "0-377#30-378#50-378" },
    { id: 378, name: "\u5149\u4E4B\u5F71", face: 378, attr: "11", job: "1", rare: 1, nskill: 100378, uskill: 200378, maxLvl: 100, evo: "0-377#30-378#50-378" },
    { id: 379, name: "\u98DE\u9E1F", face: 379, attr: "5", job: "1", rare: 3, nskill: 100379, uskill: 200379, maxLvl: 100, evo: "0-379#20-380#50-381" },
    { id: 380, name: "\u98DE\u9E1F\u4E38", face: 380, attr: "5", job: "1", rare: 3, nskill: 100380, uskill: 200380, maxLvl: 100, evo: "0-379#20-380#50-381" },
    { id: 381, name: "\u5343\u9E1F\u4E38", face: 381, attr: "5", job: "1", rare: 3, nskill: 100381, uskill: 200381, maxLvl: 100, evo: "0-379#20-380#50-381" },
    { id: 382, name: "\u6697\u5F71", face: 382, attr: "8", job: "2", rare: 3, nskill: 100382, uskill: 200382, maxLvl: 100, evo: "0-382#20-383#50-384" },
    { id: 383, name: "\u6697\u5F71\u738B", face: 383, attr: "8", job: "2", rare: 3, nskill: 100383, uskill: 200383, maxLvl: 100, evo: "0-382#20-383#50-384" },
    { id: 384, name: "\u6697\u5F71\u5927\u5E1D", face: 384, attr: "8", job: "2", rare: 3, nskill: 100384, uskill: 200384, maxLvl: 100, evo: "0-382#20-383#50-384" },
    { id: 385, name: "\u56E2\u5B9D", face: 385, attr: "5", job: "2", rare: 1, nskill: 100385, uskill: 200385, maxLvl: 100, evo: "0-385#20-386#50-387" },
    { id: 386, name: "\u5C0F\u56E2", face: 386, attr: "5", job: "2", rare: 1, nskill: 100386, uskill: 200386, maxLvl: 100, evo: "0-385#20-386#50-387" },
    { id: 387, name: "\u56E2\u56E2", face: 387, attr: "5", job: "2", rare: 1, nskill: 100387, uskill: 200387, maxLvl: 100, evo: "0-385#20-386#50-387" },
    { id: 388, name: "\u5706\u5B9D", face: 388, attr: "5", job: "4", rare: 1, nskill: 100388, uskill: 200388, maxLvl: 100, evo: "0-388#20-389#50-390" },
    { id: 389, name: "\u5C0F\u5706", face: 389, attr: "5", job: "4", rare: 1, nskill: 100389, uskill: 200389, maxLvl: 100, evo: "0-388#20-389#50-390" },
    { id: 390, name: "\u5706\u5706", face: 390, attr: "5", job: "4", rare: 1, nskill: 100390, uskill: 200390, maxLvl: 100, evo: "0-388#20-389#50-390" },
    { id: 391, name: "\u718A\u732B\u5C0F\u5B9D", face: 391, attr: "14", job: "5", rare: 3, nskill: 100391, uskill: 200391, maxLvl: 100, evo: "0-391#20-392#50-393" },
    { id: 392, name: "\u718A\u732B\u5C11\u4FA0", face: 392, attr: "14", job: "5", rare: 3, nskill: 100392, uskill: 200392, maxLvl: 100, evo: "0-391#20-392#50-393" },
    { id: 393, name: "\u529F\u592B\u718A\u732B", face: 393, attr: "14", job: "5", rare: 3, nskill: 100393, uskill: 200393, maxLvl: 100, evo: "0-391#20-392#50-393" },
    { id: 394, name: "\u5C0F\u98CE", face: 394, attr: "5", job: "1", rare: 3, nskill: 100394, uskill: 200394, maxLvl: 100, evo: "0-394#20-395#50-396" },
    { id: 395, name: "\u5377\u98CE", face: 395, attr: "5", job: "1", rare: 3, nskill: 100395, uskill: 200395, maxLvl: 100, evo: "0-394#20-395#50-396" },
    { id: 396, name: "\u7075\u98CE", face: 396, attr: "5", job: "1", rare: 3, nskill: 100396, uskill: 200396, maxLvl: 100, evo: "0-394#20-395#50-396" },
    { id: 397, name: "\u84DD\u6C34\u9F20", face: 397, attr: "3", job: "3", rare: 1, nskill: 100397, uskill: 200397, maxLvl: 100, evo: "0-397#20-397#50-397" },
    { id: 398, name: "\u8D64\u706B\u9F20", face: 398, attr: "4", job: "1", rare: 1, nskill: 100398, uskill: 200398, maxLvl: 100, evo: "0-398#20-398#50-398" },
    { id: 399, name: "\u6697\u591C\u9F20", face: 399, attr: "8", job: "2", rare: 1, nskill: 100399, uskill: 200399, maxLvl: 100, evo: "0-399#20-399#50-399" },
    { id: 400, name: "\u54C8\u6BD4", face: 400, attr: "15", job: "3", rare: 3, nskill: 100400, uskill: 200400, maxLvl: 100, evo: "0-400#20-400#50-400" },
    { id: 401, name: "\u54C8\u8FEA\u65AF", face: 401, attr: "15", job: "3", rare: 3, nskill: 100401, uskill: 200401, maxLvl: 100, evo: "0-401#20-401#50-401" },
    { id: 402, name: "\u55B5\u55B5", face: 402, attr: "13", job: "2", rare: 1, nskill: 100402, uskill: 200402, maxLvl: 100, evo: "0-402#20-403#50-404" },
    { id: 403, name: "\u84DD\u55B5", face: 403, attr: "13", job: "2", rare: 1, nskill: 100403, uskill: 200403, maxLvl: 100, evo: "0-402#20-403#50-404" },
    { id: 404, name: "\u661F\u55B5", face: 404, attr: "13", job: "2", rare: 1, nskill: 100404, uskill: 200404, maxLvl: 100, evo: "0-402#20-403#50-404" },
    { id: 405, name: "\u6D77\u5B9D\u5B9D", face: 405, attr: "3", job: "3", rare: 1, nskill: 100405, uskill: 200405, maxLvl: 100, evo: "0-405#20-406#50-407" },
    { id: 406, name: "\u6D77\u6CE1\u6CE1", face: 406, attr: "3", job: "3", rare: 1, nskill: 100406, uskill: 200406, maxLvl: 100, evo: "0-405#20-406#50-407" },
    { id: 407, name: "\u6D77\u5B9D\u9A6C", face: 407, attr: "3", job: "3", rare: 1, nskill: 100407, uskill: 200407, maxLvl: 100, evo: "0-405#20-406#50-407" },
    { id: 408, name: "\u7AE0\u9C7C\u4E38\u4E38", face: 408, attr: "3", job: "1", rare: 1, nskill: 100408, uskill: 200408, maxLvl: 100, evo: "0-408#20-409#50-410" },
    { id: 409, name: "\u7AE0\u9C7C\u5C0F\u4E38\u5B50", face: 409, attr: "3", job: "1", rare: 1, nskill: 100409, uskill: 200409, maxLvl: 100, evo: "0-408#20-409#50-410" },
    { id: 410, name: "\u7AE0\u9C7C\u5C0F\u738B\u5B50", face: 410, attr: "3", job: "1", rare: 1, nskill: 100410, uskill: 200410, maxLvl: 100, evo: "0-408#20-409#50-410" },
    { id: 411, name: "\u6C34\u4F0A\u83AB", face: 411, attr: "3", job: "5", rare: 1, nskill: 100411, uskill: 200411, maxLvl: 100, evo: "0-411#20-411#50-411" },
    { id: 412, name: "\u94A2\u4F0A\u83AB", face: 412, attr: "13", job: "6", rare: 1, nskill: 100412, uskill: 200412, maxLvl: 100, evo: "0-412#20-412#50-412" },
    { id: 413, name: "\u51B0\u4F0A\u83AB", face: 413, attr: "10", job: "2", rare: 1, nskill: 100413, uskill: 200413, maxLvl: 100, evo: "0-413#20-413#50-413" },
    { id: 414, name: "\u5149\u4F0A\u83AB", face: 414, attr: "11", job: "4", rare: 1, nskill: 100414, uskill: 200414, maxLvl: 100, evo: "0-414#20-414#50-414" },
    { id: 415, name: "\u6697\u4F0A\u83AB", face: 415, attr: "8", job: "3", rare: 1, nskill: 100415, uskill: 200415, maxLvl: 100, evo: "0-415#20-415#50-415" },
    { id: 416, name: "\u738B\u8005\u4F0A\u83AB", face: 416, attr: "1", job: "1", rare: 3, nskill: 100416, uskill: 200416, maxLvl: 100, evo: "0-416#20-416#50-416" },
    { id: 417, name: "\u96EA\u5730\u718A", face: 417, attr: "10", job: "1", rare: 1, nskill: 100417, uskill: 200417, maxLvl: 100, evo: "0-417#20-418#50-419" },
    { id: 418, name: "\u96EA\u6218\u718A", face: 418, attr: "10", job: "1", rare: 1, nskill: 100418, uskill: 200418, maxLvl: 100, evo: "0-417#20-418#50-419" },
    { id: 419, name: "\u91D1\u7532\u5DE8\u718A", face: 419, attr: "10", job: "1", rare: 1, nskill: 100419, uskill: 200419, maxLvl: 100, evo: "0-417#20-418#50-419" },
    { id: 420, name: "\u91D1\u732A\u5FD7\u7965", face: 420, attr: "6", job: "5", rare: 1, nskill: 100420, uskill: 200420, maxLvl: 100, evo: "0-420#20-420#50-420" },
    { id: 421, name: "\u94F6\u732A\u5FD7\u7965", face: 421, attr: "10", job: "5", rare: 1, nskill: 100421, uskill: 200421, maxLvl: 100, evo: "0-421#20-421#50-421" },
    { id: 422, name: "\u571F\u732A\u5FD7\u7965", face: 422, attr: "7", job: "5", rare: 1, nskill: 100422, uskill: 200422, maxLvl: 100, evo: "0-422#20-422#50-422" },
    { id: 425, name: "\u9999\u9999\u516C\u4E3B", face: 425, attr: "5", job: "5", rare: 1, nskill: 100425, uskill: 200425, maxLvl: 100, evo: "0-425#20-425#50-425" },
    { id: 426, name: "\u706B\u6A31\u5F13\u624B", face: 426, attr: "4", job: "3", rare: 1, nskill: 100426, uskill: 200426, maxLvl: 100, evo: "0-426#20-427#50-428" },
    { id: 427, name: "\u706B\u6A31\u5C04\u624B", face: 427, attr: "4", job: "3", rare: 1, nskill: 100427, uskill: 200427, maxLvl: 100, evo: "0-426#20-427#50-428" },
    { id: 428, name: "\u706B\u6A31\u6E38\u4FA0", face: 428, attr: "4", job: "3", rare: 1, nskill: 100428, uskill: 200428, maxLvl: 100, evo: "0-426#20-427#50-428" },
    { id: 429, name: "\u5C0F\u9B3C\u5934", face: 429, attr: "16", job: "1", rare: 1, nskill: 100429, uskill: 200429, maxLvl: 100, evo: "0-429#20-430#50-431" },
    { id: 430, name: "\u9B3C\u5C06\u519B", face: 430, attr: "16", job: "1", rare: 1, nskill: 100430, uskill: 200430, maxLvl: 100, evo: "0-429#20-430#50-431" },
    { id: 431, name: "\u4E07\u5723\u9B3C\u738B", face: 431, attr: "16", job: "1", rare: 1, nskill: 100431, uskill: 200431, maxLvl: 100, evo: "0-429#20-430#50-431" },
    { id: 432, name: "\u5357\u74DC\u5C0F\u9B3C", face: 432, attr: "15", job: "3", rare: 1, nskill: 100432, uskill: 200432, maxLvl: 100, evo: "0-432#20-433#50-434" },
    { id: 433, name: "\u5357\u74DC\u602A", face: 433, attr: "15", job: "3", rare: 1, nskill: 100433, uskill: 200433, maxLvl: 100, evo: "0-432#20-433#50-434" },
    { id: 434, name: "\u5357\u74DC\u9B54", face: 434, attr: "15", job: "3", rare: 1, nskill: 100434, uskill: 200434, maxLvl: 100, evo: "0-432#20-433#50-434" },
    { id: 435, name: "\u9732\u54AA", face: 435, attr: "5", job: "1", rare: 1, nskill: 100435, uskill: 200435, maxLvl: 100, evo: "0-435#20-436#50-436" },
    { id: 436, name: "\u9732\u9732", face: 436, attr: "5", job: "1", rare: 1, nskill: 100436, uskill: 200436, maxLvl: 100, evo: "0-435#20-436#50-436" },
    { id: 437, name: "\u8BFA\u5361", face: 437, attr: "1", job: "3", rare: 1, nskill: 100437, uskill: 200437, maxLvl: 100, evo: "0-437#40-438#50-438" },
    { id: 438, name: "\u8BFA\u5361\u5C14", face: 438, attr: "1", job: "3", rare: 1, nskill: 100438, uskill: 200438, maxLvl: 100, evo: "0-438#20-438#50-438" },
    { id: 439, name: "\u8BFA\u5361", face: 439, attr: "1", job: "3", rare: 1, nskill: 100439, uskill: 200439, maxLvl: 100, evo: "0-439#40-0#50-440" },
    { id: 440, name: "\u8BFA\u6BD4\u65AF", face: 440, attr: "8", job: "2", rare: 1, nskill: 100440, uskill: 200440, maxLvl: 100, evo: "0-440#20-440#50-440" },
    { id: 442, name: "\u7EA6\u514B\u96F7", face: 442, attr: "13", job: "6", rare: 1, nskill: 100442, uskill: 200442, maxLvl: 100, evo: "0-442#20-442#50-442" },
    { id: 443, name: "\u7EA6\u514B\u900A", face: 443, attr: "13", job: "6", rare: 1, nskill: 100443, uskill: 200443, maxLvl: 100, evo: "0-443#20-443#50-443" },
    { id: 444, name: "\u5C3C\u68EE", face: 444, attr: "2", job: "6", rare: 1, nskill: 100444, uskill: 200444, maxLvl: 100, evo: "0-444#20-444#50-444" },
    { id: 445, name: "\u5C3C\u514B\u68EE", face: 445, attr: "2", job: "6", rare: 1, nskill: 100445, uskill: 200445, maxLvl: 100, evo: "0-445#20-445#50-445" },
    { id: 446, name: "\u59AE\u513F", face: 446, attr: "2", job: "5", rare: 1, nskill: 100446, uskill: 200446, maxLvl: 100, evo: "0-446#20-447#50-447" },
    { id: 447, name: "\u73CD\u59AE", face: 447, attr: "2", job: "5", rare: 1, nskill: 100447, uskill: 200447, maxLvl: 100, evo: "0-446#20-447#50-447" },
    { id: 448, name: "\u8FFD\u5F71", face: 448, attr: "14", job: "1", rare: 1, nskill: 100448, uskill: 200448, maxLvl: 100, evo: "0-448#20-449#50-449" },
    { id: 449, name: "\u75BE\u5F71", face: 449, attr: "14", job: "1", rare: 1, nskill: 100449, uskill: 200449, maxLvl: 100, evo: "0-448#20-449#50-449" },
    { id: 450, name: "\u8299\u62C9", face: 450, attr: "2", job: "4", rare: 3, nskill: 100450, uskill: 200450, maxLvl: 100, evo: "0-450#20-451#50-452" },
    { id: 451, name: "\u8299\u6D1B", face: 451, attr: "2", job: "4", rare: 3, nskill: 100451, uskill: 200451, maxLvl: 100, evo: "0-450#20-451#50-452" },
    { id: 452, name: "\u8299\u62C9\u6D1B", face: 452, attr: "2", job: "4", rare: 3, nskill: 100452, uskill: 200452, maxLvl: 100, evo: "0-450#20-451#50-452" },
    { id: 453, name: "\u6D1B\u5C14", face: 453, attr: "5", job: "2", rare: 1, nskill: 100453, uskill: 200453, maxLvl: 100, evo: "0-453#20-454#50-455" },
    { id: 454, name: "\u6D1B\u5947", face: 454, attr: "5", job: "2", rare: 1, nskill: 100454, uskill: 200454, maxLvl: 100, evo: "0-453#20-454#50-455" },
    { id: 455, name: "\u6D1B\u5947\u4E9A", face: 455, attr: "5", job: "2", rare: 1, nskill: 100455, uskill: 200455, maxLvl: 100, evo: "0-453#20-454#50-455" },
    { id: 456, name: "\u66B4\u51FB\u7075", face: 456, attr: "1", job: "5", rare: 1, nskill: 100456, uskill: 200456, maxLvl: 100, evo: "0-456#20-456#50-456" },
    { id: 457, name: "\u95EA\u907F\u7075", face: 457, attr: "1", job: "5", rare: 1, nskill: 100457, uskill: 200457, maxLvl: 100, evo: "0-457#20-457#50-457" },
    { id: 458, name: "\u751F\u547D\u7075", face: 458, attr: "1", job: "5", rare: 1, nskill: 100458, uskill: 200458, maxLvl: 100, evo: "0-458#20-458#50-458" },
    { id: 459, name: "\u9632\u5FA1\u7075", face: 459, attr: "1", job: "5", rare: 1, nskill: 100459, uskill: 200459, maxLvl: 100, evo: "0-459#20-459#50-459" },
    { id: 460, name: "\u683C\u6321\u7075", face: 460, attr: "1", job: "5", rare: 1, nskill: 100460, uskill: 200460, maxLvl: 100, evo: "0-460#20-460#50-460" },
    { id: 461, name: "\u9B54\u653B\u7075", face: 461, attr: "1", job: "5", rare: 1, nskill: 100461, uskill: 200461, maxLvl: 100, evo: "0-461#20-461#50-461" },
    { id: 462, name: "\u8D85\u653B\u7075", face: 462, attr: "1", job: "5", rare: 1, nskill: 100462, uskill: 200462, maxLvl: 100, evo: "0-462#20-462#50-462" },
    { id: 463, name: "\u6C14\u52BF\u7075", face: 463, attr: "1", job: "5", rare: 1, nskill: 100463, uskill: 200463, maxLvl: 100, evo: "0-463#20-463#50-463" },
    { id: 464, name: "\u547D\u4E2D\u7075", face: 464, attr: "1", job: "5", rare: 1, nskill: 100464, uskill: 200464, maxLvl: 100, evo: "0-464#20-464#50-464" },
    { id: 465, name: "\u7834\u6863\u7075", face: 465, attr: "1", job: "5", rare: 1, nskill: 100465, uskill: 200465, maxLvl: 100, evo: "0-465#20-465#50-465" },
    { id: 466, name: "\u5BD2\u51B0\u9F20", face: 466, attr: "10", job: "2", rare: 1, nskill: 100466, uskill: 200466, maxLvl: 100, evo: "0-466#20-466#50-466" },
    { id: 467, name: "\u88C2\u571F\u9F20", face: 467, attr: "7", job: "1", rare: 1, nskill: 100467, uskill: 200467, maxLvl: 100, evo: "0-467#20-467#50-467" },
    { id: 468, name: "\u82CD\u8349\u9F20", face: 468, attr: "2", job: "3", rare: 1, nskill: 100468, uskill: 200468, maxLvl: 100, evo: "0-468#20-468#50-468" },
    { id: 469, name: "\u7834\u574F\u8005", face: 469, attr: "12", job: "3", rare: 3, nskill: 100469, uskill: 200469, maxLvl: 100, evo: "0-469#20-470#50-471" },
    { id: 470, name: "\u7EC8\u7ED3\u8005", face: 470, attr: "12", job: "3", rare: 3, nskill: 100470, uskill: 200470, maxLvl: 100, evo: "0-469#20-470#50-471" },
    { id: 471, name: "\u788E\u7A7A\u7EC8\u7ED3\u8005", face: 471, attr: "12", job: "3", rare: 3, nskill: 100471, uskill: 200471, maxLvl: 100, evo: "0-469#20-470#50-471" },
    { id: 472, name: "\u94C1\u7532\u9F99", face: 472, attr: "13", job: "5", rare: 1, nskill: 100472, uskill: 200472, maxLvl: 100, evo: "0-472#20-473#50-474" },
    { id: 473, name: "\u94A2\u7532\u9F99", face: 473, attr: "13", job: "5", rare: 1, nskill: 100473, uskill: 200473, maxLvl: 100, evo: "0-472#20-473#50-474" },
    { id: 474, name: "\u64CE\u5929", face: 474, attr: "13", job: "5", rare: 1, nskill: 100474, uskill: 200474, maxLvl: 100, evo: "0-472#20-473#50-474" },
    { id: 475, name: "\u6DD8\u6728\u6728", face: 475, attr: "2", job: "1", rare: 1, nskill: 100475, uskill: 200475, maxLvl: 100, evo: "0-475#20-476#50-477" },
    { id: 476, name: "\u6DD8\u6728\u4ED4", face: 476, attr: "2", job: "1", rare: 1, nskill: 100476, uskill: 200476, maxLvl: 100, evo: "0-475#20-476#50-477" },
    { id: 477, name: "\u5E03\u6DD8\u6728", face: 477, attr: "2", job: "1", rare: 1, nskill: 100477, uskill: 200477, maxLvl: 100, evo: "0-475#20-476#50-477" },
    { id: 478, name: "\u5C0F\u706B\u4FA0", face: 478, attr: "4", job: "3", rare: 1, nskill: 100478, uskill: 200478, maxLvl: 100, evo: "0-478#20-479#50-480" },
    { id: 479, name: "\u8D64\u706B\u4FA0", face: 479, attr: "4", job: "3", rare: 1, nskill: 100479, uskill: 200479, maxLvl: 100, evo: "0-478#20-479#50-480" },
    { id: 480, name: "\u706B\u7075\u4FA0", face: 480, attr: "4", job: "3", rare: 1, nskill: 100480, uskill: 200480, maxLvl: 100, evo: "0-478#20-479#50-480" },
    { id: 481, name: "\u5251\u9F99", face: 481, attr: "13", job: "1", rare: 1, nskill: 100481, uskill: 200481, maxLvl: 100, evo: "0-481#20-482#50-483" },
    { id: 482, name: "\u65A9\u9F99", face: 482, attr: "13", job: "1", rare: 1, nskill: 100482, uskill: 200482, maxLvl: 100, evo: "0-481#20-482#50-483" },
    { id: 483, name: "\u9738\u5929", face: 483, attr: "13", job: "1", rare: 1, nskill: 100483, uskill: 200483, maxLvl: 100, evo: "0-481#20-482#50-483" },
    { id: 484, name: "\u74E6\u514B", face: 484, attr: "13", job: "5", rare: 1, nskill: 100484, uskill: 200484, maxLvl: 100, evo: "0-484#20-485#50-485" },
    { id: 485, name: "\u963F\u62C9\u74E6", face: 485, attr: "13", job: "5", rare: 1, nskill: 100485, uskill: 200485, maxLvl: 100, evo: "0-484#20-485#50-485" },
    { id: 486, name: "\u7FFC\u9F99", face: 486, attr: "13", job: "4", rare: 1, nskill: 100486, uskill: 200486, maxLvl: 100, evo: "0-486#20-487#50-488" },
    { id: 487, name: "\u7FD4\u9F99", face: 487, attr: "13", job: "4", rare: 1, nskill: 100487, uskill: 200487, maxLvl: 100, evo: "0-486#20-487#50-488" },
    { id: 488, name: "\u51CC\u5929", face: 488, attr: "13", job: "4", rare: 1, nskill: 100488, uskill: 200488, maxLvl: 100, evo: "0-486#20-487#50-488" },
    { id: 489, name: "\u66B4\u9F99", face: 489, attr: "13", job: "6", rare: 1, nskill: 100489, uskill: 200489, maxLvl: 100, evo: "0-489#20-490#50-491" },
    { id: 490, name: "\u6218\u9F99", face: 490, attr: "13", job: "6", rare: 1, nskill: 100490, uskill: 200490, maxLvl: 100, evo: "0-489#20-490#50-491" },
    { id: 491, name: "\u9707\u5929", face: 491, attr: "13", job: "6", rare: 1, nskill: 100491, uskill: 200491, maxLvl: 100, evo: "0-489#20-490#50-491" },
    { id: 492, name: "\u89D2\u9F99", face: 492, attr: "13", job: "2", rare: 1, nskill: 100492, uskill: 200492, maxLvl: 100, evo: "0-492#20-493#50-494" },
    { id: 493, name: "\u5578\u9F99", face: 493, attr: "13", job: "2", rare: 1, nskill: 100493, uskill: 200493, maxLvl: 100, evo: "0-492#20-493#50-494" },
    { id: 494, name: "\u50B2\u5929", face: 494, attr: "13", job: "2", rare: 1, nskill: 100494, uskill: 200494, maxLvl: 100, evo: "0-492#20-493#50-494" },
    { id: 495, name: "\u5C0F\u8BFA", face: 495, attr: "16", job: "2", rare: 3, nskill: 100495, uskill: 200495, maxLvl: 100, evo: "0-495#20-495#50-495" },
    { id: 496, name: "\u8BFA\u4E9A", face: 496, attr: "16", job: "2", rare: 3, nskill: 100496, uskill: 200496, maxLvl: 100, evo: "0-496#20-496#50-496" },
    { id: 498, name: "\u5143\u7075", face: 498, attr: "1", job: "5", rare: 1, nskill: 100498, uskill: 200498, maxLvl: 100, evo: "0-498#20-498#50-498" },
    { id: 499, name: "\u5E7B\u5149\u5E7C\u87B3\u8782", face: 499, attr: "2", job: "1", rare: 1, nskill: 100499, uskill: 200499, maxLvl: 100, evo: "0-499#20-500#50-501" },
    { id: 500, name: "\u5E7B\u5149\u70C8\u87B3\u8782", face: 500, attr: "2", job: "1", rare: 1, nskill: 100500, uskill: 200500, maxLvl: 100, evo: "0-499#20-500#50-501" },
    { id: 501, name: "\u5E7B\u5149\u5723\u87B3\u8782", face: 501, attr: "2", job: "1", rare: 1, nskill: 100501, uskill: 200501, maxLvl: 100, evo: "0-499#20-500#50-501" },
    { id: 502, name: "\u5E7B\u5149\u5495\u5495\u725B", face: 502, attr: "10", job: "6", rare: 1, nskill: 100502, uskill: 200502, maxLvl: 100, evo: "0-502#20-503#50-504" },
    { id: 503, name: "\u5E7B\u5149\u5495\u565C\u725B", face: 503, attr: "10", job: "6", rare: 1, nskill: 100503, uskill: 200503, maxLvl: 100, evo: "0-502#20-503#50-504" },
    { id: 504, name: "\u5E7B\u5149\u5723\u7266\u725B", face: 504, attr: "10", job: "6", rare: 1, nskill: 100504, uskill: 200504, maxLvl: 100, evo: "0-502#20-503#50-504" },
    { id: 505, name: "\u5947\u5E7B\u5495\u5495\u725B", face: 505, attr: "10", job: "6", rare: 1, nskill: 100505, uskill: 200505, maxLvl: 100, evo: "0-505#20-506#50-507" },
    { id: 506, name: "\u5947\u5E7B\u5495\u565C\u725B", face: 506, attr: "10", job: "6", rare: 1, nskill: 100506, uskill: 200506, maxLvl: 100, evo: "0-505#20-506#50-507" },
    { id: 507, name: "\u5947\u5E7B\u5723\u7266\u725B", face: 507, attr: "10", job: "6", rare: 1, nskill: 100507, uskill: 200507, maxLvl: 100, evo: "0-505#20-506#50-507" },
    { id: 508, name: "\u5494\u54C7\u718A", face: 508, attr: "14", job: "2", rare: 1, nskill: 100508, uskill: 200508, maxLvl: 100, evo: "0-508#20-509#50-510" },
    { id: 509, name: "\u5494\u6BD4\u718A", face: 509, attr: "14", job: "2", rare: 1, nskill: 100509, uskill: 200509, maxLvl: 100, evo: "0-508#20-509#50-510" },
    { id: 510, name: "\u83AB\u6BD4\u718A", face: 510, attr: "14", job: "2", rare: 1, nskill: 100510, uskill: 200510, maxLvl: 100, evo: "0-508#20-509#50-510" },
    { id: 511, name: "\u963F\u4FEE", face: 511, attr: "18", job: "1", rare: 3, nskill: 100511, uskill: 200511, maxLvl: 100, evo: "0-511#20-511#50-511" },
    { id: 512, name: "\u4FEE\u5C14", face: 512, attr: "18", job: "1", rare: 3, nskill: 100512, uskill: 200512, maxLvl: 100, evo: "0-512#20-512#50-512" },
    { id: 513, name: "\u6BC1\u706D\u8005", face: 513, attr: "18", job: "3", rare: 1, nskill: 100513, uskill: 200513, maxLvl: 100, evo: "0-513#20-514#50-515" },
    { id: 514, name: "\u7834\u706D\u8005", face: 514, attr: "18", job: "3", rare: 1, nskill: 100514, uskill: 200514, maxLvl: 100, evo: "0-513#20-514#50-515" },
    { id: 515, name: "\u5929\u9645\u6BC1\u706D\u8005", face: 515, attr: "18", job: "3", rare: 1, nskill: 100515, uskill: 200515, maxLvl: 100, evo: "0-513#20-514#50-515" },
    { id: 516, name: "\u5706\u5706\u9E1F", face: 516, attr: "2", job: "3", rare: 1, nskill: 100516, uskill: 200516, maxLvl: 100, evo: "0-516#20-517#50-518" },
    { id: 517, name: "\u7EFF\u53F6\u9E1F", face: 517, attr: "2", job: "3", rare: 1, nskill: 100517, uskill: 200517, maxLvl: 100, evo: "0-516#20-517#50-518" },
    { id: 518, name: "\u7FE0\u53F6\u9E1F", face: 518, attr: "2", job: "3", rare: 1, nskill: 100518, uskill: 200518, maxLvl: 100, evo: "0-516#20-517#50-518" },
    { id: 519, name: "\u5E7B\u5149\u84DD\u602A\u602A", face: 519, attr: "8", job: "1", rare: 1, nskill: 100519, uskill: 200519, maxLvl: 100, evo: "0-519#20-520#50-521" },
    { id: 520, name: "\u5E7B\u5149\u7D2B\u602A\u602A", face: 520, attr: "8", job: "1", rare: 1, nskill: 100520, uskill: 200520, maxLvl: 100, evo: "0-519#20-520#50-521" },
    { id: 521, name: "\u5E7B\u5149\u5723\u602A\u602A", face: 521, attr: "8", job: "1", rare: 1, nskill: 100521, uskill: 200521, maxLvl: 100, evo: "0-519#20-520#50-521" },
    { id: 522, name: "\u5929\u7FBD", face: 522, attr: "5", job: "3", rare: 1, nskill: 100522, uskill: 200522, maxLvl: 100, evo: "0-522#20-522#50-522" },
    { id: 523, name: "\u6218\u5CA9", face: 523, attr: "7", job: "1", rare: 1, nskill: 100523, uskill: 200523, maxLvl: 100, evo: "0-523#20-523#50-523" },
    { id: 524, name: "\u6D41\u5149", face: 524, attr: "11", job: "5", rare: 1, nskill: 100524, uskill: 200524, maxLvl: 100, evo: "0-524#20-524#50-524" },
    { id: 525, name: "\u7384\u706B", face: 525, attr: "4", job: "2", rare: 1, nskill: 100525, uskill: 200525, maxLvl: 100, evo: "0-525#20-525#50-525" },
    { id: 526, name: "\u5947\u5E7B\u84DD\u602A\u602A", face: 526, attr: "8", job: "1", rare: 1, nskill: 100526, uskill: 200526, maxLvl: 100, evo: "0-526#20-527#50-528" },
    { id: 527, name: "\u5947\u5E7B\u7D2B\u602A\u602A", face: 527, attr: "8", job: "1", rare: 1, nskill: 100527, uskill: 200527, maxLvl: 100, evo: "0-526#20-527#50-528" },
    { id: 528, name: "\u5947\u5E7B\u5723\u602A\u602A", face: 528, attr: "8", job: "1", rare: 1, nskill: 100528, uskill: 200528, maxLvl: 100, evo: "0-526#20-527#50-528" },
    { id: 529, name: "\u6731\u53E4\u9E7F", face: 529, attr: "15", job: "5", rare: 1, nskill: 100529, uskill: 200529, maxLvl: 100, evo: "0-529#30-530#50-530" },
    { id: 530, name: "\u5DE7\u514B\u9E7F", face: 530, attr: "15", job: "5", rare: 1, nskill: 100530, uskill: 200530, maxLvl: 100, evo: "0-529#30-530#50-530" },
    { id: 531, name: "\u5E7B\u5149\u5C0F\u58A8", face: 531, attr: "3", job: "2", rare: 1, nskill: 100531, uskill: 200531, maxLvl: 100, evo: "0-531#20-532#50-533" },
    { id: 532, name: "\u5E7B\u5149\u58A8\u58A8", face: 532, attr: "3", job: "2", rare: 1, nskill: 100532, uskill: 200532, maxLvl: 100, evo: "0-531#20-532#50-533" },
    { id: 533, name: "\u5E7B\u5149\u58A8\u672F\u5E08", face: 533, attr: "3", job: "2", rare: 1, nskill: 100533, uskill: 200533, maxLvl: 100, evo: "0-531#20-532#50-533" },
    { id: 534, name: "\u5947\u5E7B\u5C0F\u58A8", face: 534, attr: "3", job: "2", rare: 1, nskill: 100534, uskill: 200534, maxLvl: 100, evo: "0-534#20-535#50-536" },
    { id: 535, name: "\u5947\u5E7B\u58A8\u58A8", face: 535, attr: "3", job: "2", rare: 1, nskill: 100535, uskill: 200535, maxLvl: 100, evo: "0-534#20-535#50-536" },
    { id: 536, name: "\u5947\u5E7B\u58A8\u672F\u5E08", face: 536, attr: "3", job: "2", rare: 1, nskill: 100536, uskill: 200536, maxLvl: 100, evo: "0-534#20-535#50-536" },
    { id: 537, name: "\u84DD\u661F\u72D0", face: 537, attr: "5", job: "1", rare: 1, nskill: 100537, uskill: 200537, maxLvl: 100, evo: "0-537#30-538#50-538" },
    { id: 538, name: "\u661F\u5149\u72D0", face: 538, attr: "5", job: "1", rare: 1, nskill: 100538, uskill: 200538, maxLvl: 100, evo: "0-537#30-538#50-538" },
    { id: 539, name: "\u5E7B\u5149\u6D77\u5E03\u4E01", face: 539, attr: "3", job: "5", rare: 1, nskill: 100539, uskill: 200539, maxLvl: 100, evo: "0-539#20-540#50-541" },
    { id: 540, name: "\u5E7B\u5149\u6D77\u5E03\u5E03", face: 540, attr: "3", job: "5", rare: 1, nskill: 100540, uskill: 200540, maxLvl: 100, evo: "0-539#20-540#50-541" },
    { id: 541, name: "\u5E7B\u5149\u6D77\u5E03\u84DD", face: 541, attr: "3", job: "5", rare: 1, nskill: 100541, uskill: 200541, maxLvl: 100, evo: "0-539#20-540#50-541" },
    { id: 542, name: "\u5947\u5E7B\u6D77\u5E03\u4E01", face: 542, attr: "3", job: "5", rare: 1, nskill: 100542, uskill: 200542, maxLvl: 100, evo: "0-542#20-543#50-544" },
    { id: 543, name: "\u5947\u5E7B\u6D77\u5E03\u5E03", face: 543, attr: "3", job: "5", rare: 1, nskill: 100543, uskill: 200543, maxLvl: 100, evo: "0-542#20-543#50-544" },
    { id: 544, name: "\u5947\u5E7B\u6D77\u5E03\u84DD", face: 544, attr: "3", job: "5", rare: 1, nskill: 100544, uskill: 200544, maxLvl: 100, evo: "0-542#20-543#50-544" },
    { id: 545, name: "\u96F7\u514B", face: 545, attr: "6", job: "2", rare: 3, nskill: 100545, uskill: 200545, maxLvl: 100, evo: "0-545#20-546#50-547" },
    { id: 546, name: "\u96F7\u514B\u5C14", face: 546, attr: "6", job: "2", rare: 3, nskill: 100546, uskill: 200546, maxLvl: 100, evo: "0-545#20-546#50-547" },
    { id: 547, name: "\u96F7\u514B\u8428", face: 547, attr: "6", job: "2", rare: 3, nskill: 100547, uskill: 200547, maxLvl: 100, evo: "0-545#20-546#50-547" },
    { id: 548, name: "\u96F7\u517D", face: 548, attr: "6", job: "5", rare: 1, nskill: 100548, uskill: 200548, maxLvl: 100, evo: "0-548#20-548#50-548" },
    { id: 549, name: "\u91D1\u9F99\u5B9D\u5B9D", face: 549, attr: "9", job: "6", rare: 4, nskill: 100549, uskill: 200549, maxLvl: 100, evo: "0-549#20-550#50-551" },
    { id: 550, name: "\u9EC4\u91D1\u7FD4\u9F99", face: 550, attr: "9", job: "6", rare: 4, nskill: 100550, uskill: 200550, maxLvl: 100, evo: "0-549#20-550#50-551" },
    { id: 551, name: "\u9EC4\u91D1\u5723\u9F99", face: 551, attr: "9", job: "6", rare: 4, nskill: 100551, uskill: 200551, maxLvl: 100, evo: "0-549#20-550#50-551" },
    { id: 552, name: "\u5361\u62C9", face: 552, attr: "10", job: "2", rare: 3, nskill: 100552, uskill: 200552, maxLvl: 100, evo: "0-552#30-553#50-553" },
    { id: 553, name: "\u5361\u666E", face: 553, attr: "10", job: "2", rare: 3, nskill: 100553, uskill: 200553, maxLvl: 100, evo: "0-552#30-553#50-553" },
    { id: 554, name: "\u5361\u5229\u65AF", face: 554, attr: "11", job: "5", rare: 3, nskill: 100554, uskill: 200554, maxLvl: 100, evo: "0-554#30-555#50-555" },
    { id: 555, name: "\u963F\u5361\u5229\u65AF", face: 555, attr: "11", job: "5", rare: 3, nskill: 100555, uskill: 200555, maxLvl: 100, evo: "0-554#30-555#50-555" },
    { id: 556, name: "\u5E0C\u5A05", face: 556, attr: "3", job: "3", rare: 3, nskill: 100556, uskill: 200556, maxLvl: 100, evo: "0-556#30-557#50-557" },
    { id: 557, name: "\u5E15\u5E0C\u65AF", face: 557, attr: "3", job: "3", rare: 3, nskill: 100557, uskill: 200557, maxLvl: 100, evo: "0-556#30-557#50-557" },
    { id: 558, name: "\u827E\u745E", face: 558, attr: "5", job: "4", rare: 3, nskill: 100558, uskill: 200558, maxLvl: 100, evo: "0-558#30-559#50-559" },
    { id: 559, name: "\u827E\u745E\u65AF", face: 559, attr: "5", job: "4", rare: 3, nskill: 100559, uskill: 200559, maxLvl: 100, evo: "0-558#30-559#50-559" },
    { id: 560, name: "\u6258\u9C81", face: 560, attr: "14", job: "6", rare: 3, nskill: 100560, uskill: 200560, maxLvl: 100, evo: "0-560#30-561#50-561" },
    { id: 561, name: "\u6258\u9C81\u65AF", face: 561, attr: "14", job: "6", rare: 3, nskill: 100561, uskill: 200561, maxLvl: 100, evo: "0-560#30-561#50-561" },
    { id: 562, name: "\u51EF\u65AF", face: 562, attr: "4", job: "6", rare: 3, nskill: 100562, uskill: 200562, maxLvl: 100, evo: "0-562#30-563#50-563" },
    { id: 563, name: "\u51EF\u745F", face: 563, attr: "4", job: "6", rare: 3, nskill: 100563, uskill: 200563, maxLvl: 100, evo: "0-562#30-563#50-563" },
    { id: 564, name: "\u91CC\u6602", face: 564, attr: "16", job: "1", rare: 3, nskill: 100564, uskill: 200564, maxLvl: 100, evo: "0-564#30-565#50-565" },
    { id: 565, name: "\u91CC\u5965", face: 565, attr: "16", job: "1", rare: 3, nskill: 100565, uskill: 200565, maxLvl: 100, evo: "0-564#30-565#50-565" },
    { id: 566, name: "\u7EF4\u7EB3", face: 566, attr: "12", job: "4", rare: 3, nskill: 100566, uskill: 200566, maxLvl: 100, evo: "0-566#30-567#50-567" },
    { id: 567, name: "\u7EF4\u7EB3\u65AF", face: 567, attr: "12", job: "4", rare: 3, nskill: 100567, uskill: 200567, maxLvl: 100, evo: "0-566#30-567#50-567" },
    { id: 568, name: "\u83B1\u535A", face: 568, attr: "13", job: "5", rare: 3, nskill: 100568, uskill: 200568, maxLvl: 100, evo: "0-568#30-569#50-569" },
    { id: 569, name: "\u83B1\u535A\u62C9", face: 569, attr: "13", job: "5", rare: 3, nskill: 100569, uskill: 200569, maxLvl: 100, evo: "0-568#30-569#50-569" },
    { id: 570, name: "\u76AE\u6B27", face: 570, attr: "18", job: "2", rare: 3, nskill: 100570, uskill: 200570, maxLvl: 100, evo: "0-570#30-571#50-571" },
    { id: 571, name: "\u65AF\u514B\u76AE\u6B27", face: 571, attr: "18", job: "2", rare: 3, nskill: 100571, uskill: 200571, maxLvl: 100, evo: "0-570#30-571#50-571" },
    { id: 572, name: "\u8428\u5C14\u5229", face: 572, attr: "6", job: "3", rare: 3, nskill: 100572, uskill: 200572, maxLvl: 100, evo: "0-572#30-573#50-573" },
    { id: 573, name: "\u8428\u5C14\u5229\u65AF", face: 573, attr: "6", job: "3", rare: 3, nskill: 100573, uskill: 200573, maxLvl: 100, evo: "0-572#30-573#50-573" },
    { id: 578, name: "\u5C0F\u67AA\u624B", face: 578, attr: "4", job: "3", rare: 1, nskill: 100578, uskill: 200578, maxLvl: 100, evo: "0-578#20-579#50-580" },
    { id: 579, name: "\u706B\u67AA\u624B", face: 579, attr: "4", job: "3", rare: 1, nskill: 100579, uskill: 200579, maxLvl: 100, evo: "0-578#20-579#50-580" },
    { id: 580, name: "\u706B\u67AA\u514B\u65AF", face: 580, attr: "4", job: "3", rare: 1, nskill: 100580, uskill: 200580, maxLvl: 100, evo: "0-578#20-579#50-580" },
    { id: 581, name: "\u5E7B\u5149\u516B\u535F", face: 581, attr: "7", job: "5", rare: 1, nskill: 100581, uskill: 200581, maxLvl: 100, evo: "0-581#20-582#50-583" },
    { id: 582, name: "\u5E7B\u5149\u516B\u513F", face: 582, attr: "7", job: "5", rare: 1, nskill: 100582, uskill: 200582, maxLvl: 100, evo: "0-581#20-582#50-583" },
    { id: 583, name: "\u5E7B\u5149\u5C0F\u516B", face: 583, attr: "7", job: "5", rare: 1, nskill: 100583, uskill: 200583, maxLvl: 100, evo: "0-581#20-582#50-583" },
    { id: 584, name: "\u5947\u5E7B\u516B\u535F", face: 584, attr: "7", job: "5", rare: 1, nskill: 100584, uskill: 200584, maxLvl: 100, evo: "0-584#20-585#50-586" },
    { id: 585, name: "\u5947\u5E7B\u516B\u513F", face: 585, attr: "7", job: "5", rare: 1, nskill: 100585, uskill: 200585, maxLvl: 100, evo: "0-584#20-585#50-586" },
    { id: 586, name: "\u5947\u5E7B\u5C0F\u516B", face: 586, attr: "7", job: "5", rare: 1, nskill: 100586, uskill: 200586, maxLvl: 100, evo: "0-584#20-585#50-586" },
    { id: 587, name: "\u5C0F\u84DD\u9F99", face: 587, attr: "9", job: "2", rare: 1, nskill: 100587, uskill: 200587, maxLvl: 100, evo: "0-587#20-587#50-587" },
    { id: 588, name: "\u84DD\u9F99", face: 588, attr: "9", job: "2", rare: 1, nskill: 100588, uskill: 200588, maxLvl: 100, evo: "0-588#20-588#50-588" },
    { id: 589, name: "\u661F\xB7\u84DD\u9F99", face: 589, attr: "9", job: "2", rare: 1, nskill: 100589, uskill: 200589, maxLvl: 100, evo: "0-589#20-589#50-589" },
    { id: 590, name: "\u5C0F\u96F7\u89D2", face: 590, attr: "6", job: "6", rare: 1, nskill: 100590, uskill: 200590, maxLvl: 100, evo: "0-590#20-591#50-592" },
    { id: 591, name: "\u96F7\u89D2", face: 591, attr: "6", job: "6", rare: 1, nskill: 100591, uskill: 200591, maxLvl: 100, evo: "0-590#20-591#50-592" },
    { id: 592, name: "\u96F7\u987F", face: 592, attr: "6", job: "6", rare: 1, nskill: 100592, uskill: 200592, maxLvl: 100, evo: "0-590#20-591#50-592" },
    { id: 593, name: "\u840C\u840C\u9F20", face: 593, attr: "15", job: "5", rare: 1, nskill: 100593, uskill: 200593, maxLvl: 100, evo: "0-593#30-594#50-594" },
    { id: 594, name: "\u5446\u5446\u9F20", face: 594, attr: "15", job: "5", rare: 1, nskill: 100594, uskill: 200594, maxLvl: 100, evo: "0-593#30-594#50-594" },
    { id: 595, name: "\u5C0F\u5E78", face: 595, attr: "5", job: "3", rare: 1, nskill: 100595, uskill: 200595, maxLvl: 100, evo: "0-595#30-596#50-596" },
    { id: 596, name: "\u5E78\u8FD0\u661F", face: 596, attr: "5", job: "3", rare: 1, nskill: 100596, uskill: 200596, maxLvl: 100, evo: "0-595#30-596#50-596" },
    { id: 597, name: "\u661F\xB7\u5E78\u8FD0\u661F", face: 597, attr: "5", job: "3", rare: 1, nskill: 100597, uskill: 200597, maxLvl: 100, evo: "0-597#20-597#50-597" },
    { id: 598, name: "\u5C0F\u4E0D", face: 598, attr: "4", job: "6", rare: 1, nskill: 100598, uskill: 200598, maxLvl: 100, evo: "0-598#30-599#50-599" },
    { id: 599, name: "\u4E0D\u6B7B\u661F", face: 599, attr: "4", job: "6", rare: 1, nskill: 100599, uskill: 200599, maxLvl: 100, evo: "0-598#30-599#50-599" },
    { id: 600, name: "\u661F\xB7\u4E0D\u6B7B\u661F", face: 600, attr: "4", job: "6", rare: 1, nskill: 100600, uskill: 200600, maxLvl: 100, evo: "0-600#30-600#50-600" },
    { id: 602, name: "\u6CE1\u6CE1\u9E1F", face: 602, attr: "15", job: "1", rare: 1, nskill: 100602, uskill: 200602, maxLvl: 100, evo: "0-602#30-603#50-603" },
    { id: 603, name: "\u706F\u6CE1\u96C0", face: 603, attr: "15", job: "1", rare: 1, nskill: 100603, uskill: 200603, maxLvl: 100, evo: "0-602#30-603#50-603" },
    { id: 604, name: "\u5854\u535C", face: 604, attr: "17", job: "4", rare: 1, nskill: 100604, uskill: 200604, maxLvl: 100, evo: "0-604#30-605#50-605" },
    { id: 605, name: "\u5854\u7F57", face: 605, attr: "17", job: "4", rare: 1, nskill: 100605, uskill: 200605, maxLvl: 100, evo: "0-604#30-605#50-605" },
    { id: 606, name: "\u8428\u6469\u8036", face: 606, attr: "3", job: "5", rare: 1, nskill: 100606, uskill: 200606, maxLvl: 100, evo: "0-606#30-607#50-607" },
    { id: 607, name: "\u661F\u5149\u8428\u6469", face: 607, attr: "3", job: "5", rare: 1, nskill: 100607, uskill: 200607, maxLvl: 100, evo: "0-606#30-607#50-607" },
    { id: 608, name: "\u591A\u591A", face: 608, attr: "7", job: "2", rare: 1, nskill: 100608, uskill: 200608, maxLvl: 100, evo: "0-608#30-609#50-609" },
    { id: 609, name: "\u94B1\u591A\u591A", face: 609, attr: "7", job: "2", rare: 1, nskill: 100609, uskill: 200609, maxLvl: 100, evo: "0-608#30-609#50-609" },
    { id: 610, name: "\u6EE1\u6EE1", face: 610, attr: "7", job: "1", rare: 1, nskill: 100610, uskill: 200610, maxLvl: 100, evo: "0-610#30-611#50-611" },
    { id: 611, name: "\u94B1\u6EE1\u6EE1", face: 611, attr: "7", job: "1", rare: 1, nskill: 100611, uskill: 200611, maxLvl: 100, evo: "0-610#30-611#50-611" },
    { id: 612, name: "\u5C0F\u6B27", face: 612, attr: "12", job: "1", rare: 3, nskill: 100612, uskill: 200612, maxLvl: 100, evo: "0-612#20-613#50-614" },
    { id: 613, name: "\u6B27\u5361", face: 613, attr: "12", job: "1", rare: 3, nskill: 100613, uskill: 200613, maxLvl: 100, evo: "0-612#20-613#50-614" },
    { id: 614, name: "\u6B27\u5361\u65AF", face: 614, attr: "12", job: "1", rare: 3, nskill: 100614, uskill: 200614, maxLvl: 100, evo: "0-612#20-613#50-614" },
    { id: 615, name: "\u5C0F\u76F4", face: 615, attr: "2", job: "2", rare: 1, nskill: 100615, uskill: 200615, maxLvl: 100, evo: "0-615#30-616#50-616" },
    { id: 616, name: "\u76F4\u89C9\u661F", face: 616, attr: "2", job: "2", rare: 1, nskill: 100616, uskill: 200616, maxLvl: 100, evo: "0-615#30-616#50-616" },
    { id: 617, name: "\u661F\xB7\u76F4\u89C9\u661F", face: 617, attr: "2", job: "2", rare: 1, nskill: 100617, uskill: 200617, maxLvl: 100, evo: "0-617#30-617#50-617" },
    { id: 618, name: "\u5C0F\u6DE1", face: 618, attr: "6", job: "5", rare: 1, nskill: 100618, uskill: 200618, maxLvl: 100, evo: "0-618#30-619#50-619" },
    { id: 619, name: "\u6DE1\u5B9A\u661F", face: 619, attr: "6", job: "5", rare: 1, nskill: 100619, uskill: 200619, maxLvl: 100, evo: "0-618#30-619#50-619" },
    { id: 620, name: "\u661F\xB7\u6DE1\u5B9A\u661F", face: 620, attr: "6", job: "5", rare: 1, nskill: 100620, uskill: 200620, maxLvl: 100, evo: "0-620#30-620#50-620" },
    { id: 621, name: "\u5305\u5C0F\u5929", face: 621, attr: "15", job: "1", rare: 1, nskill: 100621, uskill: 200621, maxLvl: 100, evo: "0-621#30-622#50-622" },
    { id: 622, name: "\u5305\u661F\u5929", face: 622, attr: "15", job: "1", rare: 1, nskill: 100622, uskill: 200622, maxLvl: 100, evo: "0-621#30-622#50-622" },
    { id: 623, name: "\u6D77\u8482", face: 623, attr: "3", job: "1", rare: 1, nskill: 100623, uskill: 200623, maxLvl: 100, evo: "0-623#30-624#50-624" },
    { id: 624, name: "\u6D77\u8482\u4E1D", face: 624, attr: "3", job: "1", rare: 1, nskill: 100624, uskill: 200624, maxLvl: 100, evo: "0-623#30-624#50-624" },
    { id: 625, name: "\u8D22\u795E\u5C0F\u5B9D", face: 625, attr: "4", job: "4", rare: 1, nskill: 100625, uskill: 200625, maxLvl: 100, evo: "0-625#30-626#50-626" },
    { id: 626, name: "\u8D22\u795E\u5C0F\u7237", face: 626, attr: "4", job: "4", rare: 1, nskill: 100626, uskill: 200626, maxLvl: 100, evo: "0-625#30-626#50-626" },
    { id: 627, name: "\u5C0F\u98DE\u72EE", face: 627, attr: "11", job: "6", rare: 3, nskill: 100627, uskill: 200627, maxLvl: 100, evo: "0-627#20-628#50-629" },
    { id: 628, name: "\u98DE\u72EE\u738B", face: 628, attr: "11", job: "6", rare: 3, nskill: 100628, uskill: 200628, maxLvl: 100, evo: "0-627#20-628#50-629" },
    { id: 629, name: "\u5149\u660E\u72EE\u738B", face: 629, attr: "11", job: "6", rare: 3, nskill: 100629, uskill: 200629, maxLvl: 100, evo: "0-627#20-628#50-629" },
    { id: 630, name: "\u5229\u722A\u5C0F\u98DE\u517D", face: 630, attr: "11", job: "1", rare: 1, nskill: 100630, uskill: 200630, maxLvl: 100, evo: "0-630#30-630#50-630" },
    { id: 631, name: "\u9B54\u6CD5\u5C0F\u98DE\u517D", face: 631, attr: "11", job: "2", rare: 1, nskill: 100631, uskill: 200631, maxLvl: 100, evo: "0-631#30-631#50-631" },
    { id: 632, name: "\u5E73\u8861\u5C0F\u98DE\u517D", face: 632, attr: "11", job: "5", rare: 1, nskill: 100632, uskill: 200632, maxLvl: 100, evo: "0-632#30-632#50-632" },
    { id: 633, name: "\u6CBB\u7597\u5C0F\u98DE\u517D", face: 633, attr: "11", job: "4", rare: 1, nskill: 100633, uskill: 200633, maxLvl: 100, evo: "0-633#30-633#50-633" },
    { id: 634, name: "\u5C0F\u706B\u517D", face: 634, attr: "4", job: "2", rare: 3, nskill: 100634, uskill: 200634, maxLvl: 100, evo: "0-634#20-635#50-636" },
    { id: 635, name: "\u706B\u708E\u517D", face: 635, attr: "4", job: "2", rare: 3, nskill: 100635, uskill: 200635, maxLvl: 100, evo: "0-634#20-635#50-636" },
    { id: 636, name: "\u8D64\u5E74\u517D", face: 636, attr: "4", job: "2", rare: 3, nskill: 100636, uskill: 200636, maxLvl: 100, evo: "0-634#20-635#50-636" },
    { id: 637, name: "\u5C0F\u952E", face: 637, attr: "10", job: "1", rare: 1, nskill: 100637, uskill: 200637, maxLvl: 100, evo: "0-637#30-638#50-638" },
    { id: 638, name: "\u5173\u952E\u661F", face: 638, attr: "10", job: "1", rare: 1, nskill: 100638, uskill: 200638, maxLvl: 100, evo: "0-637#30-638#50-638" },
    { id: 639, name: "\u661F\xB7\u5173\u952E\u661F", face: 639, attr: "10", job: "1", rare: 1, nskill: 100639, uskill: 200639, maxLvl: 100, evo: "0-639#30-639#50-639" },
    { id: 640, name: "\u7CD6\u679C\u4F0A\u83AB", face: 640, attr: "15", job: "5", rare: 1, nskill: 100640, uskill: 200640, maxLvl: 100, evo: "0-640#30-640#50-640" },
    { id: 641, name: "\u6076\u9B54\u4F0A\u83AB", face: 641, attr: "18", job: "1", rare: 1, nskill: 100641, uskill: 200641, maxLvl: 100, evo: "0-641#30-641#50-641" },
    { id: 642, name: "\u94C3\u94DB\u55B5", face: 642, attr: "7", job: "1", rare: 1, nskill: 100642, uskill: 200642, maxLvl: 100, evo: "0-642#30-643#50-643" },
    { id: 643, name: "\u5409\u7965\u55B5", face: 643, attr: "7", job: "1", rare: 1, nskill: 100643, uskill: 200643, maxLvl: 100, evo: "0-642#30-643#50-643" },
    { id: 644, name: "\u5C0F\u7D20\u771F", face: 644, attr: "2", job: "3", rare: 1, nskill: 100644, uskill: 200644, maxLvl: 100, evo: "0-644#30-645#50-645" },
    { id: 645, name: "\u661F\u5149\u7D20\u771F", face: 645, attr: "2", job: "3", rare: 1, nskill: 100645, uskill: 200645, maxLvl: 100, evo: "0-644#30-645#50-645" },
    { id: 646, name: "\u6C64\u5C0F\u5E05", face: 646, attr: "15", job: "2", rare: 1, nskill: 100646, uskill: 200646, maxLvl: 100, evo: "0-646#30-647#50-647" },
    { id: 647, name: "\u6C64\u5E05", face: 647, attr: "15", job: "2", rare: 1, nskill: 100647, uskill: 200647, maxLvl: 100, evo: "0-646#30-647#50-647" },
    { id: 648, name: "\u5C0F\u77F3\u7075", face: 648, attr: "7", job: "1", rare: 1, nskill: 100648, uskill: 200648, maxLvl: 100, evo: "0-648#20-649#50-650" },
    { id: 649, name: "\u5B9D\u77F3\u7075", face: 649, attr: "7", job: "1", rare: 1, nskill: 100649, uskill: 200649, maxLvl: 100, evo: "0-648#20-649#50-650" },
    { id: 650, name: "\u5B9D\u77F3\u7075\u738B", face: 650, attr: "7", job: "1", rare: 1, nskill: 100650, uskill: 200650, maxLvl: 100, evo: "0-648#20-649#50-650" },
    { id: 651, name: "\u6C64\u5C0F\u59C6", face: 651, attr: "16", job: "4", rare: 1, nskill: 100651, uskill: 200651, maxLvl: 100, evo: "0-651#30-652#50-652" },
    { id: 652, name: "\u6C64\u59C6", face: 652, attr: "16", job: "4", rare: 1, nskill: 100652, uskill: 200652, maxLvl: 100, evo: "0-651#30-652#50-652" },
    { id: 653, name: "\u5C0F\u98DE\u514B\u65AF", face: 653, attr: "12", job: "2", rare: 1, nskill: 100653, uskill: 200653, maxLvl: 100, evo: "0-653#20-654#50-655" },
    { id: 654, name: "\u98DE\u514B\u65AF", face: 654, attr: "12", job: "2", rare: 1, nskill: 100654, uskill: 200654, maxLvl: 100, evo: "0-653#20-654#50-655" },
    { id: 655, name: "\u98DE\u5929\u514B\u65AF", face: 655, attr: "12", job: "2", rare: 1, nskill: 100655, uskill: 200655, maxLvl: 100, evo: "0-653#20-654#50-655" },
    { id: 656, name: "\u4EBA\u53C2\u5A03", face: 656, attr: "2", job: "5", rare: 1, nskill: 100656, uskill: 200656, maxLvl: 100, evo: "0-656#30-657#50-657" },
    { id: 657, name: "\u4EBA\u53C2\u679C", face: 657, attr: "2", job: "5", rare: 1, nskill: 100657, uskill: 200657, maxLvl: 100, evo: "0-656#30-657#50-657" },
    { id: 658, name: "\u5C0F\u91D1", face: 658, attr: "6", job: "2", rare: 3, nskill: 100658, uskill: 200658, maxLvl: 100, evo: "0-658#20-659#50-660" },
    { id: 659, name: "\u91D1\u89D2", face: 659, attr: "6", job: "2", rare: 3, nskill: 100659, uskill: 200659, maxLvl: 100, evo: "0-658#20-659#50-660" },
    { id: 660, name: "\u91D1\u89D2\u5927\u738B", face: 660, attr: "6", job: "2", rare: 3, nskill: 100660, uskill: 200660, maxLvl: 100, evo: "0-658#20-659#50-660" },
    { id: 661, name: "\u5C0F\u94F6", face: 661, attr: "5", job: "6", rare: 3, nskill: 100661, uskill: 200661, maxLvl: 100, evo: "0-661#20-662#50-663" },
    { id: 662, name: "\u94F6\u89D2", face: 662, attr: "5", job: "6", rare: 3, nskill: 100662, uskill: 200662, maxLvl: 100, evo: "0-661#20-662#50-663" },
    { id: 663, name: "\u94F6\u89D2\u5927\u738B", face: 663, attr: "5", job: "6", rare: 3, nskill: 100663, uskill: 200663, maxLvl: 100, evo: "0-661#20-662#50-663" },
    { id: 664, name: "\u5E03\u5E03\u864E", face: 664, attr: "15", job: "1", rare: 1, nskill: 100664, uskill: 200664, maxLvl: 100, evo: "0-664#30-665#50-665" },
    { id: 665, name: "\u5E03\u8001\u864E", face: 665, attr: "15", job: "1", rare: 1, nskill: 100665, uskill: 200665, maxLvl: 100, evo: "0-664#30-665#50-665" },
    { id: 666, name: "\u5C0F\u864E\u67E5\u5C14", face: 666, attr: "14", job: "1", rare: 1, nskill: 100666, uskill: 200666, maxLvl: 100, evo: "0-666#20-667#50-668" },
    { id: 667, name: "\u8001\u864E\u67E5\u7406", face: 667, attr: "14", job: "1", rare: 1, nskill: 100667, uskill: 200667, maxLvl: 100, evo: "0-666#20-667#50-668" },
    { id: 668, name: "\u864E\u738B\u67E5\u5FB7", face: 668, attr: "14", job: "1", rare: 1, nskill: 100668, uskill: 200668, maxLvl: 100, evo: "0-666#20-667#50-668" },
    { id: 669, name: "\u5C0F\u65B0", face: 669, attr: "2", job: "1", rare: 1, nskill: 100669, uskill: 200669, maxLvl: 100, evo: "0-669#30-670#50-670" },
    { id: 670, name: "\u65B0\u4E4B\u52A9", face: 670, attr: "2", job: "1", rare: 1, nskill: 100670, uskill: 200670, maxLvl: 100, evo: "0-669#30-670#50-670" },
    { id: 671, name: "\u7EA2\u5B69\u513F", face: 671, attr: "4", job: "3", rare: 3, nskill: 100671, uskill: 200671, maxLvl: 100, evo: "0-671#30-672#50-672" },
    { id: 672, name: "\u706B\u4E91\u5927\u738B", face: 672, attr: "4", job: "3", rare: 3, nskill: 100672, uskill: 200672, maxLvl: 100, evo: "0-671#30-672#50-672" },
    { id: 673, name: "\u963F\u6BDB", face: 673, attr: "7", job: "5", rare: 1, nskill: 100673, uskill: 200673, maxLvl: 100, evo: "0-673#30-674#50-674" },
    { id: 674, name: "\u6BDB\u6218\u58EB", face: 674, attr: "7", job: "5", rare: 1, nskill: 100674, uskill: 200674, maxLvl: 100, evo: "0-673#30-674#50-674" },
    { id: 675, name: "\u6BDB\u5C06\u519B", face: 675, attr: "7", job: "5", rare: 1, nskill: 100675, uskill: 200675, maxLvl: 100, evo: "0-675#30-675#50-675" },
    { id: 676, name: "\u8D64\u7075\u5B9D", face: 676, attr: "4", job: "1", rare: 1, nskill: 100676, uskill: 200676, maxLvl: 100, evo: "0-676#30-677#50-677" },
    { id: 677, name: "\u8D64\u5F71\u4FA0", face: 677, attr: "4", job: "1", rare: 1, nskill: 100677, uskill: 200677, maxLvl: 100, evo: "0-676#30-677#50-677" },
    { id: 678, name: "\u5C0F\u9152\u4ED9", face: 678, attr: "14", job: "5", rare: 3, nskill: 100678, uskill: 200678, maxLvl: 100, evo: "0-678#30-678#50-678" },
    { id: 679, name: "\u9189\u4ED9", face: 679, attr: "14", job: "5", rare: 3, nskill: 100679, uskill: 200679, maxLvl: 100, evo: "0-679#30-679#50-679" },
    { id: 680, name: "\u8C4C\u8C46\u55B7\u55B7", face: 680, attr: "2", job: "5", rare: 1, nskill: 100680, uskill: 200680, maxLvl: 100, evo: "0-680#30-680#50-680" },
    { id: 681, name: "\u51B0\u51BB\u55B7\u55B7", face: 681, attr: "10", job: "2", rare: 1, nskill: 100681, uskill: 200681, maxLvl: 100, evo: "0-681#30-681#50-681" },
    { id: 682, name: "\u706B\u7130\u55B7\u55B7", face: 682, attr: "4", job: "3", rare: 1, nskill: 100682, uskill: 200682, maxLvl: 100, evo: "0-682#30-682#50-682" },
    { id: 683, name: "\u5C0F\u871C", face: 683, attr: "12", job: "4", rare: 1, nskill: 100683, uskill: 200683, maxLvl: 100, evo: "0-683#30-684#50-684" },
    { id: 684, name: "\u6D0B\u871C", face: 684, attr: "12", job: "4", rare: 1, nskill: 100684, uskill: 200684, maxLvl: 100, evo: "0-683#30-684#50-684" },
    { id: 685, name: "\u5E7B\u5149\u5C0F\u4E9A\u7279", face: 685, attr: "3", job: "1", rare: 1, nskill: 100685, uskill: 200685, maxLvl: 100, evo: "0-685#20-686#50-687" },
    { id: 686, name: "\u5E7B\u5149\u4E9A\u7279", face: 686, attr: "3", job: "1", rare: 1, nskill: 100686, uskill: 200686, maxLvl: 100, evo: "0-685#20-686#50-687" },
    { id: 687, name: "\u5E7B\u5149\u5723\u4E9A\u7279", face: 687, attr: "3", job: "1", rare: 1, nskill: 100687, uskill: 200687, maxLvl: 100, evo: "0-685#20-686#50-687" },
    { id: 688, name: "\u5C0F\u82B1\u6247", face: 688, attr: "5", job: "1", rare: 1, nskill: 100688, uskill: 200688, maxLvl: 100, evo: "0-688#30-689#50-689" },
    { id: 689, name: "\u98DE\u98DE\u82B1\u6247", face: 689, attr: "5", job: "1", rare: 1, nskill: 100689, uskill: 200689, maxLvl: 100, evo: "0-688#30-689#50-689" },
    { id: 690, name: "\u5C0F\u5DE8\u7075", face: 690, attr: "14", job: "5", rare: 3, nskill: 100690, uskill: 200690, maxLvl: 100, evo: "0-690#30-691#50-691" },
    { id: 691, name: "\u5DE8\u7075\u795E", face: 691, attr: "14", job: "5", rare: 3, nskill: 100691, uskill: 200691, maxLvl: 100, evo: "0-690#30-691#50-691" },
    { id: 692, name: "\u5C0F\u4E66\u7AE5", face: 692, attr: "17", job: "1", rare: 1, nskill: 100692, uskill: 200692, maxLvl: 100, evo: "0-692#30-693#50-693" },
    { id: 693, name: "\u6587\u66F2\u661F", face: 693, attr: "17", job: "1", rare: 1, nskill: 100693, uskill: 200693, maxLvl: 100, evo: "0-692#30-693#50-693" },
    { id: 694, name: "\u5C0F\u70E7\u5356", face: 694, attr: "15", job: "2", rare: 1, nskill: 100694, uskill: 200694, maxLvl: 100, evo: "0-694#30-695#50-695" },
    { id: 695, name: "\u70E7\u5356\u5C0F\u516C\u5B50", face: 695, attr: "15", job: "2", rare: 1, nskill: 100695, uskill: 200695, maxLvl: 100, evo: "0-694#30-695#50-695" },
    { id: 696, name: "\u77F3\u5CA9", face: 696, attr: "7", job: "6", rare: 1, nskill: 100696, uskill: 200696, maxLvl: 100, evo: "0-696#30-697#50-697" },
    { id: 697, name: "\u94A2\u5CA9", face: 697, attr: "7", job: "6", rare: 1, nskill: 100697, uskill: 200697, maxLvl: 100, evo: "0-696#30-697#50-697" },
    { id: 698, name: "\u9752\u9E9F\u517D", face: 698, attr: "5", job: "2", rare: 3, nskill: 100698, uskill: 200698, maxLvl: 100, evo: "0-698#30-699#50-699" },
    { id: 699, name: "\u4E5D\u5929\u9752\u9E9F\u517D", face: 699, attr: "5", job: "2", rare: 3, nskill: 100699, uskill: 200699, maxLvl: 100, evo: "0-698#30-699#50-699" },
    { id: 700, name: "\u7D22\u5C0F\u55B5", face: 700, attr: "19", job: "1", rare: 1, nskill: 100700, uskill: 200700, maxLvl: 100, evo: "0-700#30-701#50-701" },
    { id: 701, name: "\u7D22\u5C0F\u9686", face: 701, attr: "19", job: "1", rare: 1, nskill: 100701, uskill: 200701, maxLvl: 100, evo: "0-700#30-701#50-701" },
    { id: 703, name: "\u5C0F\u91D1\u96D5", face: 703, attr: "12", job: "1", rare: 3, nskill: 100703, uskill: 200703, maxLvl: 100, evo: "0-703#30-704#50-704" },
    { id: 704, name: "\u91D1\u7FC5\u795E\u96D5", face: 704, attr: "12", job: "1", rare: 3, nskill: 100704, uskill: 200704, maxLvl: 100, evo: "0-703#30-704#50-704" },
    { id: 705, name: "\u5C0F\u9999", face: 705, attr: "8", job: "4", rare: 1, nskill: 100705, uskill: 200705, maxLvl: 100, evo: "0-705#30-706#50-706" },
    { id: 706, name: "\u6697\u9999", face: 706, attr: "8", job: "4", rare: 1, nskill: 100706, uskill: 200706, maxLvl: 100, evo: "0-705#30-706#50-706" },
    { id: 707, name: "\u95EA\u7535\u55B7\u55B7", face: 707, attr: "6", job: "1", rare: 1, nskill: 100707, uskill: 200707, maxLvl: 100, evo: "0-707#30-707#50-707" },
    { id: 708, name: "\u5C0F\u795E\u9E7F", face: 708, attr: "2", job: "2", rare: 3, nskill: 100708, uskill: 200708, maxLvl: 100, evo: "0-708#30-709#50-709" },
    { id: 709, name: "\u795E\u9E7F\u738B", face: 709, attr: "2", job: "2", rare: 3, nskill: 100709, uskill: 200709, maxLvl: 100, evo: "0-708#30-709#50-709" },
    { id: 710, name: "\u5C0F\u5E7D\u51A5", face: 710, attr: "18", job: "3", rare: 3, nskill: 100710, uskill: 200710, maxLvl: 100, evo: "0-710#20-711#50-712" },
    { id: 711, name: "\u5E7D\u51A5\u5C11\u4E3B", face: 711, attr: "18", job: "3", rare: 3, nskill: 100711, uskill: 200711, maxLvl: 100, evo: "0-710#20-711#50-712" },
    { id: 712, name: "\u5E7D\u51A5\u7075\u4E3B", face: 712, attr: "18", job: "3", rare: 3, nskill: 100712, uskill: 200712, maxLvl: 100, evo: "0-710#20-711#50-712" },
    { id: 713, name: "\u5C0F\u5929", face: 713, attr: "11", job: "3", rare: 3, nskill: 100713, uskill: 200713, maxLvl: 100, evo: "0-713#20-713#50-713" },
    { id: 714, name: "\u5E1D\u91CA\u5929", face: 714, attr: "11", job: "3", rare: 3, nskill: 100714, uskill: 200714, maxLvl: 100, evo: "0-714#20-714#50-714" },
    { id: 715, name: "\u51B0\u9C7C", face: 715, attr: "10", job: "3", rare: 1, nskill: 100715, uskill: 200715, maxLvl: 100, evo: "0-715#30-716#50-716" },
    { id: 716, name: "\u51B0\u9CDE", face: 716, attr: "10", job: "3", rare: 1, nskill: 100716, uskill: 200716, maxLvl: 100, evo: "0-715#30-716#50-716" },
    { id: 717, name: "\u5C0F\u5C38\u5F1F", face: 717, attr: "19", job: "2", rare: 1, nskill: 100717, uskill: 200717, maxLvl: 100, evo: "0-717#30-718#50-718" },
    { id: 718, name: "\u5927\u5C38\u5144", face: 718, attr: "19", job: "2", rare: 1, nskill: 100718, uskill: 200718, maxLvl: 100, evo: "0-717#30-718#50-718" },
    { id: 719, name: "\u6447\u6447\u9F13", face: 719, attr: "14", job: "1", rare: 1, nskill: 100719, uskill: 200719, maxLvl: 100, evo: "0-719#30-720#50-720" },
    { id: 720, name: "\u6447\u6446\u9F13", face: 720, attr: "14", job: "1", rare: 1, nskill: 100720, uskill: 200720, maxLvl: 100, evo: "0-719#30-720#50-720" },
    { id: 721, name: "\u9AB7\u9AC5\u5C0F\u514B", face: 721, attr: "19", job: "5", rare: 1, nskill: 100721, uskill: 200721, maxLvl: 100, evo: "0-721#30-722#50-722" },
    { id: 722, name: "\u5E03\u9C81\u5C0F\u514B", face: 722, attr: "19", job: "5", rare: 1, nskill: 100722, uskill: 200722, maxLvl: 100, evo: "0-721#30-722#50-722" },
    { id: 723, name: "\u661F\u5149\u5C0F\u8C61", face: 723, attr: "12", job: "6", rare: 1, nskill: 100723, uskill: 200723, maxLvl: 100, evo: "0-723#30-724#50-724" },
    { id: 724, name: "\u661F\u5149\u5C0F\u98DE\u8C61", face: 724, attr: "12", job: "6", rare: 1, nskill: 100724, uskill: 200724, maxLvl: 100, evo: "0-723#30-724#50-724" },
    { id: 725, name: "\u66B4\u51FB\u5E7D\u51A5\u517D", face: 725, attr: "18", job: "5", rare: 1, nskill: 100725, uskill: 200725, maxLvl: 100, evo: "0-725#30-725#50-725" },
    { id: 726, name: "\u7269\u653B\u5E7D\u51A5\u517D", face: 726, attr: "18", job: "5", rare: 1, nskill: 100726, uskill: 200726, maxLvl: 100, evo: "0-726#30-726#50-726" },
    { id: 727, name: "\u9B54\u653B\u5E7D\u51A5\u517D", face: 727, attr: "18", job: "5", rare: 1, nskill: 100727, uskill: 200727, maxLvl: 100, evo: "0-727#30-727#50-727" },
    { id: 728, name: "\u4F24\u5BB3\u5E7D\u51A5\u517D", face: 728, attr: "18", job: "5", rare: 1, nskill: 100728, uskill: 200728, maxLvl: 100, evo: "0-728#30-728#50-728" },
    { id: 729, name: "\u547D\u4E2D\u5E7D\u51A5\u517D", face: 729, attr: "18", job: "5", rare: 1, nskill: 100729, uskill: 200729, maxLvl: 100, evo: "0-729#30-729#50-729" },
    { id: 730, name: "\u95EA\u907F\u5E7D\u51A5\u517D", face: 730, attr: "18", job: "5", rare: 1, nskill: 100730, uskill: 200730, maxLvl: 100, evo: "0-730#30-730#50-730" },
    { id: 731, name: "\u6C14\u52BF\u5E7D\u51A5\u517D", face: 731, attr: "18", job: "5", rare: 1, nskill: 100731, uskill: 200731, maxLvl: 100, evo: "0-731#30-731#50-731" },
    { id: 732, name: "\u683C\u6321\u5E7D\u51A5\u517D", face: 732, attr: "18", job: "5", rare: 1, nskill: 100732, uskill: 200732, maxLvl: 100, evo: "0-732#30-732#50-732" },
    { id: 733, name: "\u8D85\u653B\u5E7D\u51A5\u517D", face: 733, attr: "18", job: "5", rare: 1, nskill: 100733, uskill: 200733, maxLvl: 100, evo: "0-733#30-733#50-733" },
    { id: 734, name: "\u706B\u71D5", face: 734, attr: "4", job: "1", rare: 1, nskill: 100734, uskill: 200734, maxLvl: 100, evo: "0-734#30-735#50-735" },
    { id: 735, name: "\u706B\u7FFC", face: 735, attr: "4", job: "1", rare: 1, nskill: 100735, uskill: 200735, maxLvl: 100, evo: "0-734#30-735#50-735" },
    { id: 736, name: "\u661F\u8FB0", face: 736, attr: "12", job: "5", rare: 3, nskill: 100736, uskill: 200736, maxLvl: 100, evo: "0-736#20-736#50-736" },
    { id: 737, name: "\u661F\u8FB0", face: 737, attr: "12", job: "5", rare: 3, nskill: 100737, uskill: 200737, maxLvl: 100, evo: "0-737#20-737#50-737" },
    { id: 738, name: "\u5C0F\u708E", face: 738, attr: "20", job: "5", rare: 3, nskill: 100738, uskill: 200738, maxLvl: 100, evo: "0-738#20-738#50-738" },
    { id: 739, name: "\u9F99\u708E", face: 739, attr: "20", job: "5", rare: 3, nskill: 100739, uskill: 200739, maxLvl: 100, evo: "0-739#20-739#50-739" },
    { id: 740, name: "\u82BD\u7AF9", face: 740, attr: "2", job: "5", rare: 1, nskill: 100740, uskill: 200740, maxLvl: 100, evo: "0-740#30-741#50-741" },
    { id: 741, name: "\u65AD\u7AF9", face: 741, attr: "2", job: "5", rare: 1, nskill: 100741, uskill: 200741, maxLvl: 100, evo: "0-740#30-741#50-741" },
    { id: 742, name: "\u8292\u86C7", face: 742, attr: "14", job: "2", rare: 1, nskill: 100742, uskill: 200742, maxLvl: 100, evo: "0-742#30-743#50-743" },
    { id: 743, name: "\u72C2\u87D2", face: 743, attr: "14", job: "2", rare: 1, nskill: 100743, uskill: 200743, maxLvl: 100, evo: "0-742#30-743#50-743" },
    { id: 744, name: "\u5C0F\u9B54\u725B", face: 744, attr: "8", job: "1", rare: 3, nskill: 100744, uskill: 200744, maxLvl: 100, evo: "0-744#50-745#50-745" },
    { id: 745, name: "\u725B\u9B54\u738B", face: 745, attr: "8", job: "1", rare: 3, nskill: 100745, uskill: 200745, maxLvl: 100, evo: "0-744#50-745#50-745" },
    { id: 746, name: "\u68A6\u6BD4\u7279", face: 746, attr: "16", job: "5", rare: 1, nskill: 100746, uskill: 200746, maxLvl: 100, evo: "0-746#20-747#50-748" },
    { id: 747, name: "\u68A6\u4E18\u7279", face: 747, attr: "16", job: "5", rare: 1, nskill: 100747, uskill: 200747, maxLvl: 100, evo: "0-747#20-747#50-748" },
    { id: 748, name: "\u68A6\u7075\u517D", face: 748, attr: "16", job: "5", rare: 3, nskill: 100748, uskill: 200748, maxLvl: 100, evo: "0-748#20-748#50-748" },
    { id: 749, name: "\u4EF2\u88C1\u8005", face: 749, attr: "17", job: "2", rare: 3, nskill: 100749, uskill: 200749, maxLvl: 100, evo: "0-749#20-749#50-749" },
    { id: 750, name: "\u4EF2\u88C1\u8005X", face: 750, attr: "17", job: "2", rare: 3, nskill: 100750, uskill: 200750, maxLvl: 100, evo: "0-750#20-750#50-750" },
    { id: 751, name: "\u68A6\u8FEA", face: 751, attr: "5", job: "1", rare: 1, nskill: 100751, uskill: 200751, maxLvl: 100, evo: "0-751#30-752#50-752" },
    { id: 752, name: "\u68A6\u5947", face: 752, attr: "5", job: "1", rare: 1, nskill: 100752, uskill: 200752, maxLvl: 100, evo: "0-751#30-752#50-752" },
    { id: 753, name: "\u5E1D\u91CA\u5929", face: 753, attr: "11", job: "3", rare: 3, nskill: 100753, uskill: 200753, maxLvl: 100, evo: "0-753#20-753#50-753" },
    { id: 754, name: "\u5E1D\u91CA\u5929", face: 754, attr: "11", job: "3", rare: 3, nskill: 100754, uskill: 200754, maxLvl: 100, evo: "0-754#20-754#50-754" },
    { id: 755, name: "\u5E1D\u91CA\u5929", face: 755, attr: "11", job: "3", rare: 3, nskill: 100755, uskill: 200755, maxLvl: 100, evo: "0-755#20-755#50-755" },
    { id: 756, name: "\u5E1D\u91CA\u5929", face: 756, attr: "11", job: "3", rare: 3, nskill: 100756, uskill: 200756, maxLvl: 100, evo: "0-756#20-756#50-756" },
    { id: 757, name: "\u5E1D\u91CA\u5929", face: 757, attr: "11", job: "3", rare: 3, nskill: 100757, uskill: 200757, maxLvl: 100, evo: "0-757#20-757#50-757" },
    { id: 758, name: "\u5E1D\u91CA\u5929", face: 758, attr: "11", job: "3", rare: 3, nskill: 100758, uskill: 200758, maxLvl: 100, evo: "0-758#20-758#50-758" },
    { id: 759, name: "\u5E1D\u91CA\u5929", face: 759, attr: "11", job: "3", rare: 3, nskill: 100759, uskill: 200759, maxLvl: 100, evo: "0-759#20-759#50-759" },
    { id: 760, name: "\u5E1D\u91CA\u5929", face: 760, attr: "11", job: "3", rare: 3, nskill: 100760, uskill: 200760, maxLvl: 100, evo: "0-760#20-760#50-760" },
    { id: 761, name: "\u5E1D\u91CA\u5929", face: 761, attr: "11", job: "3", rare: 3, nskill: 100761, uskill: 200761, maxLvl: 100, evo: "0-761#20-761#50-761" },
    { id: 762, name: "\u5149\u7FBD", face: 762, attr: "11", job: "1", rare: 3, nskill: 100762, uskill: 200762, maxLvl: 100, evo: "0-762#30-763#50-763" },
    { id: 763, name: "\u5723\u5149\u7FBD", face: 763, attr: "11", job: "1", rare: 3, nskill: 100763, uskill: 200763, maxLvl: 100, evo: "0-762#30-763#50-763" },
    { id: 764, name: "\u4EAE\u4ED4", face: 764, attr: "6", job: "3", rare: 1, nskill: 100764, uskill: 200764, maxLvl: 100, evo: "0-764#30-765#50-765" },
    { id: 765, name: "\u751C\u4EAE", face: 765, attr: "6", job: "3", rare: 1, nskill: 100765, uskill: 200765, maxLvl: 100, evo: "0-764#30-765#50-765" },
    { id: 766, name: "\u82B1\u82B1\u5C0F\u8475", face: 766, attr: "11", job: "5", rare: 1, nskill: 100766, uskill: 200766, maxLvl: 100, evo: "0-766#30-767#50-767" },
    { id: 767, name: "\u6C5F\u5357\u82B1\u82B1\u8475", face: 767, attr: "11", job: "5", rare: 1, nskill: 100767, uskill: 200767, maxLvl: 100, evo: "0-766#30-767#50-767" },
    { id: 768, name: "\u5C0F\u864E\u9CB8", face: 768, attr: "3", job: "3", rare: 1, nskill: 100768, uskill: 200768, maxLvl: 100, evo: "0-768#30-769#50-769" },
    { id: 769, name: "\u78A7\u6D77\u864E\u9CB8", face: 769, attr: "3", job: "3", rare: 1, nskill: 100769, uskill: 200769, maxLvl: 100, evo: "0-768#30-769#50-769" },
    { id: 770, name: "\u5F71\u7FFC", face: 770, attr: "8", job: "2", rare: 3, nskill: 100770, uskill: 200770, maxLvl: 100, evo: "0-770#30-771#50-771" },
    { id: 771, name: "\u6697\u5F71\u7FFC", face: 771, attr: "8", job: "2", rare: 3, nskill: 100771, uskill: 200771, maxLvl: 100, evo: "0-770#30-771#50-771" },
    { id: 772, name: "\u767D+\u9ED1", face: 772, attr: "1", job: "4", rare: 1, nskill: 100772, uskill: 200772, maxLvl: 100, evo: "0-772#30-772#50-772" },
    { id: 773, name: "\u9ED1\u5C0F\u9ED1", face: 773, attr: "8", job: "4", rare: 1, nskill: 100773, uskill: 200773, maxLvl: 100, evo: "0-773#30-773#50-773" },
    { id: 774, name: "\u767D\u5C0F\u767D", face: 774, attr: "11", job: "4", rare: 1, nskill: 100774, uskill: 200774, maxLvl: 100, evo: "0-774#30-774#50-774" },
    { id: 775, name: "\u565C\u565C", face: 775, attr: "8", job: "5", rare: 1, nskill: 100775, uskill: 200775, maxLvl: 100, evo: "0-775#30-776#50-776" },
    { id: 776, name: "\u80D6\u565C\u565C", face: 776, attr: "8", job: "5", rare: 1, nskill: 100776, uskill: 200776, maxLvl: 100, evo: "0-775#30-776#50-776" },
    { id: 777, name: "\u5361\u5361\u9F99", face: 777, attr: "5", job: "1", rare: 1, nskill: 100777, uskill: 200777, maxLvl: 100, evo: "0-777#30-778#50-778" },
    { id: 778, name: "\u5361\u65AF\u9F99", face: 778, attr: "5", job: "1", rare: 1, nskill: 100778, uskill: 200778, maxLvl: 100, evo: "0-777#30-778#50-778" },
    { id: 779, name: "\u4E54\u5C0F\u9E7F", face: 779, attr: "19", job: "4", rare: 1, nskill: 100779, uskill: 200779, maxLvl: 100, evo: "0-779#30-780#50-780" },
    { id: 780, name: "\u4E54\u5C0F\u5DF4", face: 780, attr: "19", job: "4", rare: 1, nskill: 100780, uskill: 200780, maxLvl: 100, evo: "0-779#30-780#50-780" },
    { id: 781, name: "\u96F7\u5203", face: 781, attr: "6", job: "3", rare: 3, nskill: 100781, uskill: 200781, maxLvl: 100, evo: "0-781#30-782#50-782" },
    { id: 782, name: "\u75BE\u96F7\u5203", face: 782, attr: "6", job: "3", rare: 3, nskill: 100782, uskill: 200782, maxLvl: 100, evo: "0-781#30-782#50-782" },
    { id: 783, name: "\u53D1\u6761\u4F01\u9E45", face: 783, attr: "13", job: "1", rare: 1, nskill: 100783, uskill: 200783, maxLvl: 100, evo: "0-783#30-784#50-784" },
    { id: 784, name: "\u65F6\u949F\u4F01\u9E45", face: 784, attr: "13", job: "1", rare: 1, nskill: 100784, uskill: 200784, maxLvl: 100, evo: "0-783#30-784#50-784" },
    { id: 785, name: "\u51B0\u5DDD\u5C0F\u7280\u725B", face: 785, attr: "10", job: "1", rare: 3, nskill: 100785, uskill: 200785, maxLvl: 100, evo: "0-785#30-786#50-786" },
    { id: 786, name: "\u51B0\u5DDD\u7280\u725B\u738B", face: 786, attr: "10", job: "1", rare: 3, nskill: 100786, uskill: 200786, maxLvl: 100, evo: "0-785#30-786#50-786" },
    { id: 787, name: "\u5170\u5FB7", face: 787, attr: "19", job: "5", rare: 1, nskill: 100787, uskill: 200787, maxLvl: 100, evo: "0-787#30-788#50-788" },
    { id: 788, name: "\u5F17\u5170\u5FB7", face: 788, attr: "19", job: "5", rare: 1, nskill: 100788, uskill: 200788, maxLvl: 100, evo: "0-787#30-788#50-788" },
    { id: 792, name: "\u70E4\u9C7C", face: 792, attr: "4", job: "13", rare: 1, nskill: 100792, uskill: 200792, maxLvl: 100, evo: "0-792#30-792#50-792" },
    { id: 793, name: "\u51B0\u7532", face: 793, attr: "10", job: "6", rare: 3, nskill: 100793, uskill: 200793, maxLvl: 100, evo: "0-793#30-794#50-794" },
    { id: 794, name: "\u51B0\u5C01\u76FE", face: 794, attr: "10", job: "6", rare: 3, nskill: 100794, uskill: 200794, maxLvl: 100, evo: "0-793#30-794#50-794" },
    { id: 795, name: "\u7A7A\u95F4\u521B\u9020\u8005", face: 795, attr: "16", job: "5", rare: 3, nskill: 100795, uskill: 200795, maxLvl: 100, evo: "0-795#30-795#50-795" },
    { id: 796, name: "\u541B\u541B", face: 796, attr: "13", job: "3", rare: 1, nskill: 100796, uskill: 200796, maxLvl: 100, evo: "0-796#30-797#50-797" },
    { id: 797, name: "\u5C0F\u4FCA\u541B", face: 797, attr: "13", job: "3", rare: 1, nskill: 100797, uskill: 200797, maxLvl: 100, evo: "0-796#30-797#50-797" },
    { id: 798, name: "\u5FEB\u9012\u5C0F\u5B50", face: 798, attr: "12", job: "1", rare: 1, nskill: 100798, uskill: 200798, maxLvl: 100, evo: "0-798#30-799#50-799" },
    { id: 799, name: "\u987A\u98CE\u5C0F\u54E5", face: 799, attr: "12", job: "1", rare: 1, nskill: 100799, uskill: 200799, maxLvl: 100, evo: "0-798#30-799#50-799" },
    { id: 800, name: "\u5C0F\u84DD\u9E70", face: 800, attr: "5", job: "3", rare: 1, nskill: 100800, uskill: 200800, maxLvl: 100, evo: "0-800#30-801#50-801" },
    { id: 801, name: "\u84DD\u7FBD\u795E\u9E70", face: 801, attr: "5", job: "3", rare: 1, nskill: 100801, uskill: 200801, maxLvl: 100, evo: "0-800#30-801#50-801" },
    { id: 802, name: "\u5409\u5C14", face: 802, attr: "17", job: "1", rare: 3, nskill: 100802, uskill: 200802, maxLvl: 100, evo: "0-802#30-803#50-803" },
    { id: 803, name: "\u5409\u5C14\u65AF", face: 803, attr: "17", job: "1", rare: 3, nskill: 100803, uskill: 200803, maxLvl: 100, evo: "0-802#30-803#50-803" },
    { id: 804, name: "\u54C6\u5566\u68A6\u68A6", face: 804, attr: "13", job: "6", rare: 3, nskill: 100804, uskill: 200804, maxLvl: 100, evo: "0-804#30-804#50-804" },
    { id: 805, name: "\u54C6\u5566\u68A6\u68A6", face: 805, attr: "13", job: "6", rare: 3, nskill: 100805, uskill: 200805, maxLvl: 100, evo: "0-805#30-805#50-805" },
    { id: 806, name: "\u624B\u65A7\u514B\u65AF", face: 806, attr: "14", job: "1", rare: 1, nskill: 100806, uskill: 200806, maxLvl: 100, evo: "0-806#30-807#50-807" },
    { id: 807, name: "\u5DE8\u65A7\u514B\u65AF", face: 807, attr: "14", job: "1", rare: 1, nskill: 100807, uskill: 200807, maxLvl: 100, evo: "0-806#30-807#50-807" },
    { id: 808, name: "\u8003\u62C9\u8D1D\u8D1D", face: 808, attr: "14", job: "5", rare: 1, nskill: 100808, uskill: 200808, maxLvl: 100, evo: "0-808#30-809#50-809" },
    { id: 809, name: "\u661F\u5149\u8003\u62C9", face: 809, attr: "14", job: "5", rare: 1, nskill: 100809, uskill: 200809, maxLvl: 100, evo: "0-808#30-809#50-809" },
    { id: 810, name: "\u597D\u5947\u874C\u86AA", face: 810, attr: "2", job: "5", rare: 1, nskill: 100810, uskill: 200810, maxLvl: 100, evo: "0-810#30-811#50-811" },
    { id: 811, name: "\u597D\u5947\u86D9", face: 811, attr: "2", job: "5", rare: 1, nskill: 100811, uskill: 200811, maxLvl: 100, evo: "0-810#30-811#50-811" },
    { id: 812, name: "\u72C2\u5984\u68A6\u9B54", face: 812, attr: "10", job: "3", rare: 3, nskill: 100812, uskill: 200812, maxLvl: 100, evo: "0-812#30-812#50-812" },
    { id: 813, name: "\u514B\u65AF\u5C0F\u661F", face: 813, attr: "2", job: "3", rare: 1, nskill: 100813, uskill: 200813, maxLvl: 100, evo: "0-813#30-814#50-814" },
    { id: 814, name: "\u514B\u65AF\u661F\u843D", face: 814, attr: "2", job: "3", rare: 1, nskill: 100814, uskill: 200814, maxLvl: 100, evo: "0-813#30-814#50-814" },
    { id: 815, name: "\u738B\u5C0F\u7CBD", face: 815, attr: "15", job: "6", rare: 3, nskill: 100815, uskill: 200815, maxLvl: 100, evo: "0-815#30-816#50-816" },
    { id: 816, name: "\u9738\u738B\u7CBD", face: 816, attr: "15", job: "6", rare: 3, nskill: 100816, uskill: 200816, maxLvl: 100, evo: "0-815#30-816#50-816" },
    { id: 817, name: "\u5C0F\u706B\u874C\u86AA", face: 817, attr: "4", job: "1", rare: 1, nskill: 100817, uskill: 200817, maxLvl: 100, evo: "0-817#30-818#50-818" },
    { id: 818, name: "\u730E\u9B54\u6218\u86D9", face: 818, attr: "4", job: "1", rare: 1, nskill: 100818, uskill: 200818, maxLvl: 100, evo: "0-817#30-818#50-818" },
    { id: 819, name: "\u70ED\u8840\u68A6\u68A6", face: 819, attr: "4", job: "1", rare: 3, nskill: 100819, uskill: 200819, maxLvl: 100, evo: "0-819#30-819#50-819" },
    { id: 820, name: "\u70ED\u8840\u68A6\u68A6", face: 820, attr: "4", job: "1", rare: 3, nskill: 100820, uskill: 200820, maxLvl: 100, evo: "0-820#30-820#50-820" },
    { id: 821, name: "\u821F\u821F", face: 821, attr: "3", job: "2", rare: 1, nskill: 100821, uskill: 200821, maxLvl: 100, evo: "0-821#30-822#50-822" },
    { id: 822, name: "\u9F99\u821F7\u53F7", face: 822, attr: "3", job: "2", rare: 1, nskill: 100822, uskill: 200822, maxLvl: 100, evo: "0-821#30-822#50-822" },
    { id: 823, name: "\u6050\u60E7\u68A6\u9B54", face: 823, attr: "6", job: "5", rare: 3, nskill: 100823, uskill: 200823, maxLvl: 100, evo: "0-823#30-823#50-823" },
    { id: 824, name: "\u5C0F\u7EB8\u8239", face: 824, attr: "3", job: "5", rare: 1, nskill: 100824, uskill: 200824, maxLvl: 100, evo: "0-824#30-824#50-824" },
    { id: 825, name: "\u865A\u65E0\u68A6\u9B54", face: 825, attr: "18", job: "2", rare: 3, nskill: 100825, uskill: 200825, maxLvl: 100, evo: "0-825#30-825#50-825" },
    { id: 826, name: "\u5468\u5C0F\u7329", face: 826, attr: "6", job: "4", rare: 1, nskill: 100826, uskill: 200826, maxLvl: 100, evo: "0-826#30-827#50-827" },
    { id: 827, name: "\u5468\u7329\u7329", face: 827, attr: "6", job: "4", rare: 1, nskill: 100827, uskill: 200827, maxLvl: 100, evo: "0-826#30-827#50-827" },
    { id: 828, name: "\u5C0F\u72D0", face: 828, attr: "14", job: "1", rare: 3, nskill: 100828, uskill: 200828, maxLvl: 100, evo: "0-828#30-829#50-829" },
    { id: 829, name: "\u5E7B\u7075\u6218\u72D0", face: 829, attr: "14", job: "1", rare: 3, nskill: 100829, uskill: 200829, maxLvl: 100, evo: "0-828#30-829#50-829" },
    { id: 830, name: "\u6CD5\u739B", face: 830, attr: "16", job: "2", rare: 3, nskill: 100830, uskill: 200830, maxLvl: 100, evo: "0-830#30-831#50-831" },
    { id: 831, name: "\u6CD5\u5C14\u739B", face: 831, attr: "16", job: "2", rare: 3, nskill: 100831, uskill: 200831, maxLvl: 100, evo: "0-830#30-831#50-831" },
    { id: 832, name: "\u70BC\u91D1\u68A6\u68A6", face: 832, attr: "7", job: "5", rare: 3, nskill: 100832, uskill: 200832, maxLvl: 100, evo: "0-832#30-832#50-832" },
    { id: 833, name: "\u70BC\u91D1\u68A6\u68A6", face: 833, attr: "7", job: "5", rare: 3, nskill: 100833, uskill: 200833, maxLvl: 100, evo: "0-833#30-833#50-833" },
    { id: 834, name: "\u7231\u5FC3\u68A6\u68A6", face: 834, attr: "3", job: "4", rare: 3, nskill: 100834, uskill: 200834, maxLvl: 100, evo: "0-834#30-834#50-834" },
    { id: 835, name: "\u7231\u5FC3\u68A6\u68A6", face: 835, attr: "3", job: "4", rare: 3, nskill: 100835, uskill: 200835, maxLvl: 100, evo: "0-835#30-835#50-835" },
    { id: 836, name: "\u5B64\u72EC\u68A6\u9B54", face: 836, attr: "4", job: "1", rare: 3, nskill: 100836, uskill: 200836, maxLvl: 100, evo: "0-836#30-836#50-836" },
    { id: 837, name: "\u9B54\u529B\u874C\u86AA", face: 837, attr: "7", job: "2", rare: 1, nskill: 100837, uskill: 200837, maxLvl: 100, evo: "0-837#30-838#50-838" },
    { id: 838, name: "\u9B54\u529B\u86D9", face: 838, attr: "7", job: "2", rare: 1, nskill: 100838, uskill: 200838, maxLvl: 100, evo: "0-837#30-838#50-838" },
    { id: 839, name: "\u8DB4\u8DB4", face: 839, attr: "3", job: "3", rare: 1, nskill: 100839, uskill: 200839, maxLvl: 100, evo: "0-839#30-840#50-840" },
    { id: 840, name: "\u9876\u7403\u8DB4\u8DB4", face: 840, attr: "3", job: "3", rare: 1, nskill: 100840, uskill: 200840, maxLvl: 100, evo: "0-839#30-840#50-840" },
    { id: 841, name: "\u6697\u9ED1\u68A6\u68A6", face: 841, attr: "8", job: "2", rare: 3, nskill: 100841, uskill: 200841, maxLvl: 100, evo: "0-841#30-841#50-841" },
    { id: 842, name: "\u6697\u9ED1\u68A6\u68A6", face: 842, attr: "8", job: "2", rare: 3, nskill: 100842, uskill: 200842, maxLvl: 100, evo: "0-842#30-842#50-842" },
    { id: 843, name: "\u94A5\u5319\u5C0F\u874C\u86AA", face: 843, attr: "8", job: "3", rare: 1, nskill: 100843, uskill: 200843, maxLvl: 100, evo: "0-843#30-844#50-844" },
    { id: 844, name: "\u94A5\u5319\u86D9", face: 844, attr: "8", job: "3", rare: 1, nskill: 100844, uskill: 200844, maxLvl: 100, evo: "0-843#30-844#50-844" },
    { id: 845, name: "\u75BE\u98CE\u5F13\u624B", face: 845, attr: "5", job: "3", rare: 3, nskill: 100845, uskill: 200845, maxLvl: 100, evo: "0-845#30-846#50-846" },
    { id: 846, name: "\u75BE\u98CE\u795E\u5C04\u624B", face: 846, attr: "5", job: "3", rare: 3, nskill: 100846, uskill: 200846, maxLvl: 100, evo: "0-845#30-846#50-846" },
    { id: 847, name: "\u7EDD\u671B\u68A6\u9B54", face: 847, attr: "5", job: "6", rare: 3, nskill: 100847, uskill: 200847, maxLvl: 100, evo: "0-847#30-847#50-847" },
    { id: 848, name: "\u5C0F\u8FF7\u8E2A", face: 848, attr: "2", job: "6", rare: 3, nskill: 100848, uskill: 200848, maxLvl: 100, evo: "0-848#30-848#50-848" },
    { id: 849, name: "\u8FF7\u8E2A", face: 849, attr: "2", job: "6", rare: 3, nskill: 100849, uskill: 200849, maxLvl: 100, evo: "0-849#30-849#50-849" },
    { id: 850, name: "\u5FB7\u9C81\u62C9", face: 850, attr: "4", job: "1", rare: 3, nskill: 100850, uskill: 200850, maxLvl: 100, evo: "0-850#30-851#50-851" },
    { id: 851, name: "\u70C8\u7130\u5FB7\u9C81\u62C9", face: 851, attr: "4", job: "1", rare: 3, nskill: 100851, uskill: 200851, maxLvl: 100, evo: "0-850#30-851#50-851" },
    { id: 852, name: "\u5403\u8D27\u8D1D\u8D1D", face: 852, attr: "15", job: "4", rare: 1, nskill: 100852, uskill: 200852, maxLvl: 100, evo: "0-852#30-853#50-853" },
    { id: 853, name: "\u8D2A\u5403\u5C0F\u8D1D", face: 853, attr: "15", job: "4", rare: 1, nskill: 100853, uskill: 200853, maxLvl: 100, evo: "0-852#30-853#50-853" },
    { id: 854, name: "\u840C\u840C\u5154", face: 854, attr: "19", job: "5", rare: 1, nskill: 100854, uskill: 200854, maxLvl: 100, evo: "0-854#30-855#50-855" },
    { id: 855, name: "\u840C\u5154\u5154", face: 855, attr: "19", job: "5", rare: 1, nskill: 100855, uskill: 200855, maxLvl: 100, evo: "0-854#30-855#50-855" },
    { id: 856, name: "\u963F\u745E", face: 856, attr: "2", job: "6", rare: 3, nskill: 100856, uskill: 200856, maxLvl: 100, evo: "0-856#20-856#50-856" },
    { id: 859, name: "\u5FA1\u6C34\u5C0F\u9CA8", face: 859, attr: "3", job: "1", rare: 1, nskill: 100859, uskill: 200859, maxLvl: 100, evo: "0-859#30-860#50-860" },
    { id: 860, name: "\u5FA1\u6C34\u72C2\u9CA8", face: 860, attr: "3", job: "1", rare: 1, nskill: 100860, uskill: 200860, maxLvl: 100, evo: "0-859#30-860#50-860" },
    { id: 861, name: "\u5357\u74DC\u56E2", face: 861, attr: "15", job: "1", rare: 1, nskill: 100861, uskill: 200861, maxLvl: 100, evo: "0-861#30-862#50-862" },
    { id: 862, name: "\u5357\u74DC\u8089\u56E2", face: 862, attr: "15", job: "1", rare: 1, nskill: 100862, uskill: 200862, maxLvl: 100, evo: "0-861#30-862#50-862" },
    { id: 863, name: "\u8717\u725B\u83C7\u51C9", face: 863, attr: "19", job: "5", rare: 1, nskill: 100863, uskill: 200863, maxLvl: 100, evo: "0-863#30-864#50-864" },
    { id: 864, name: "\u6BD2\u9B54\u83C7\u51C9", face: 864, attr: "19", job: "5", rare: 1, nskill: 100864, uskill: 200864, maxLvl: 100, evo: "0-863#30-864#50-864" },
    { id: 865, name: "\u5954\u5C0F\u725B", face: 865, attr: "2", job: "1", rare: 1, nskill: 100865, uskill: 200865, maxLvl: 100, evo: "0-865#30-866#50-866" },
    { id: 866, name: "\u5954\u5954\u725B", face: 866, attr: "2", job: "1", rare: 1, nskill: 100866, uskill: 200866, maxLvl: 100, evo: "0-865#30-866#50-866" },
    { id: 867, name: "\u5723\u9A91\xB7\u8FF7\u8E2A", face: 867, attr: "2", job: "6", rare: 3, nskill: 100867, uskill: 200867, maxLvl: 100, evo: "0-867#30-867#50-867" },
    { id: 868, name: "\u963F\u745E", face: 868, attr: "2", job: "6", rare: 3, nskill: 100868, uskill: 200868, maxLvl: 100, evo: "0-868#30-868#50-868" },
    { id: 869, name: "\u963F\u745E", face: 869, attr: "2", job: "6", rare: 3, nskill: 100869, uskill: 200869, maxLvl: 100, evo: "0-869#30-869#50-869" },
    { id: 870, name: "\u5C0F\u960E\u7F57", face: 870, attr: "18", job: "1", rare: 3, nskill: 100870, uskill: 200870, maxLvl: 100, evo: "0-870#30-870#50-870" },
    { id: 871, name: "\u960E\u7F57", face: 871, attr: "18", job: "1", rare: 3, nskill: 100871, uskill: 200871, maxLvl: 100, evo: "0-871#30-871#50-871" },
    { id: 872, name: "\u5723\u9A91\xB7\u960E\u7F57", face: 872, attr: "18", job: "1", rare: 3, nskill: 100872, uskill: 200872, maxLvl: 100, evo: "0-872#30-872#50-872" },
    { id: 873, name: "S\u6781\u6218\u58EB", face: 873, attr: "13", job: "6", rare: 3, nskill: 100873, uskill: 200873, maxLvl: 100, evo: "0-873#30-874#50-874" },
    { id: 874, name: "S\u6781\u6218\u5C06", face: 874, attr: "13", job: "6", rare: 3, nskill: 100874, uskill: 200874, maxLvl: 100, evo: "0-873#30-874#50-874" },
    { id: 875, name: "\u5C0F\u5BFF\u53F8", face: 875, attr: "15", job: "2", rare: 1, nskill: 100875, uskill: 200875, maxLvl: 100, evo: "0-875#30-876#50-876" },
    { id: 876, name: "\u5BFF\u53F8\u9171", face: 876, attr: "15", job: "2", rare: 1, nskill: 100876, uskill: 200876, maxLvl: 100, evo: "0-875#30-876#50-876" },
    { id: 877, name: "\u5C0F\u706F\u5934", face: 877, attr: "8", job: "1", rare: 1, nskill: 100877, uskill: 200877, maxLvl: 100, evo: "0-877#30-878#50-878" },
    { id: 878, name: "\u5E7D\u51A5\u706F", face: 878, attr: "8", job: "1", rare: 1, nskill: 100878, uskill: 200878, maxLvl: 100, evo: "0-877#30-878#50-878" },
    { id: 879, name: "\u5C0F\u96F7\u8C79", face: 879, attr: "5", job: "5", rare: 3, nskill: 100879, uskill: 200879, maxLvl: 100, evo: "0-879#30-880#50-880" },
    { id: 880, name: "\u6697\u9ED1\u96F7\u8C79", face: 880, attr: "5", job: "5", rare: 3, nskill: 100880, uskill: 200880, maxLvl: 100, evo: "0-879#30-880#50-880" },
    { id: 882, name: "\u5C0F\u8FEA", face: 882, attr: "2", job: "1", rare: 1, nskill: 100882, uskill: 200882, maxLvl: 100, evo: "0-882#30-883#50-883" },
    { id: 883, name: "\u523A\u6BDB\u5C0F\u8FEA", face: 883, attr: "2", job: "1", rare: 1, nskill: 100883, uskill: 200883, maxLvl: 100, evo: "0-882#30-883#50-883" },
    { id: 884, name: "\u7259\u7259", face: 884, attr: "19", job: "1", rare: 1, nskill: 100884, uskill: 200884, maxLvl: 100, evo: "0-884#30-885#50-885" },
    { id: 885, name: "\u8D85\u7259\u514B\u62C9\u514B", face: 885, attr: "19", job: "1", rare: 1, nskill: 100885, uskill: 200885, maxLvl: 100, evo: "0-884#30-885#50-885" },
    { id: 886, name: "\u5C0F\u5149\u8F6E", face: 886, attr: "16", job: "2", rare: 3, nskill: 100886, uskill: 200886, maxLvl: 100, evo: "0-886#30-886#50-886" },
    { id: 887, name: "\u5149\u8F6E", face: 887, attr: "16", job: "2", rare: 3, nskill: 100887, uskill: 200887, maxLvl: 100, evo: "0-887#30-887#50-887" },
    { id: 888, name: "N\u6781\u6218\u58EB", face: 888, attr: "13", job: "3", rare: 3, nskill: 100888, uskill: 200888, maxLvl: 100, evo: "0-888#30-889#50-889" },
    { id: 889, name: "N\u6781\u6218\u5C06", face: 889, attr: "13", job: "3", rare: 3, nskill: 100889, uskill: 200889, maxLvl: 100, evo: "0-888#30-889#50-889" },
    { id: 890, name: "\u7CEF\u7C73\u5C0F\u718A", face: 890, attr: "15", job: "6", rare: 1, nskill: 100890, uskill: 200890, maxLvl: 100, evo: "0-890#30-891#50-891" },
    { id: 891, name: "\u7CEF\u7C73\u718A", face: 891, attr: "15", job: "6", rare: 1, nskill: 100891, uskill: 200891, maxLvl: 100, evo: "0-890#30-891#50-891" },
    { id: 892, name: "\u6C34\u6676\u7075\u517D", face: 892, attr: "11", job: "2", rare: 3, nskill: 100892, uskill: 200892, maxLvl: 100, evo: "0-892#30-893#50-893" },
    { id: 893, name: "\u6C34\u6676\u5723\u517D", face: 893, attr: "11", job: "2", rare: 3, nskill: 100893, uskill: 200893, maxLvl: 100, evo: "0-892#30-893#50-893" },
    { id: 894, name: "\u706B\u7130\u5C0F\u718A", face: 894, attr: "4", job: "6", rare: 1, nskill: 100894, uskill: 200894, maxLvl: 100, evo: "0-894#30-895#50-895" },
    { id: 895, name: "\u7EA2\u7130\u6218\u718A", face: 895, attr: "4", job: "6", rare: 1, nskill: 100895, uskill: 200895, maxLvl: 100, evo: "0-894#30-895#50-895" },
    { id: 898, name: "\u5723\u9A91\xB7\u5149\u8F6E", face: 898, attr: "16", job: "2", rare: 3, nskill: 100898, uskill: 200898, maxLvl: 100, evo: "0-898#30-898#50-898" },
    { id: 899, name: "\u6C34\u6676\u5723\u517D", face: 899, attr: "11", job: "2", rare: 3, nskill: 100899, uskill: 200899, maxLvl: 100, evo: "0-899#30-899#50-899" },
    { id: 900, name: "\u6C34\u6676\u5723\u517D", face: 900, attr: "11", job: "2", rare: 3, nskill: 100900, uskill: 200900, maxLvl: 100, evo: "0-900#30-900#50-900" },
    { id: 901, name: "V\u4ED4\u5C0F\u718A", face: 901, attr: "19", job: "2", rare: 1, nskill: 100901, uskill: 200901, maxLvl: 100, evo: "0-901#30-902#50-902" },
    { id: 902, name: "V\u4ED4\u718A\u732B", face: 902, attr: "19", job: "2", rare: 1, nskill: 100902, uskill: 200902, maxLvl: 100, evo: "0-901#30-902#50-902" },
    { id: 903, name: "\u94F6\u5200\u6218\u58EB", face: 903, attr: "20", job: "1", rare: 3, nskill: 100903, uskill: 200903, maxLvl: 100, evo: "0-903#30-904#50-904" },
    { id: 904, name: "\u72C2\u5200\u6218\u5723", face: 904, attr: "20", job: "1", rare: 3, nskill: 100904, uskill: 200904, maxLvl: 100, evo: "0-903#30-904#50-904" },
    { id: 905, name: "\u51EF\u5C14\u7279", face: 905, attr: "7", job: "3", rare: 3, nskill: 100905, uskill: 200905, maxLvl: 100, evo: "0-905#30-906#50-906" },
    { id: 906, name: "\u5DE8\u5CA9\u51EF\u5C14\u7279", face: 906, attr: "7", job: "3", rare: 3, nskill: 100906, uskill: 200906, maxLvl: 100, evo: "0-905#30-906#50-906" },
    { id: 907, name: "\u751C\u751C\u5E03\u4E01", face: 907, attr: "15", job: "5", rare: 1, nskill: 100907, uskill: 200907, maxLvl: 100, evo: "0-907#30-908#50-908" },
    { id: 908, name: "\u751C\u751C\u5708", face: 908, attr: "15", job: "5", rare: 1, nskill: 100908, uskill: 200908, maxLvl: 100, evo: "0-907#30-908#50-908" },
    { id: 909, name: "\u5C0F\u5929\u95EA", face: 909, attr: "11", job: "3", rare: 3, nskill: 100909, uskill: 200909, maxLvl: 100, evo: "0-909#30-909#50-909" },
    { id: 910, name: "\u5929\u95EA", face: 910, attr: "11", job: "3", rare: 3, nskill: 100910, uskill: 200910, maxLvl: 100, evo: "0-910#30-910#50-910" },
    { id: 911, name: "\u5723\u9A91\xB7\u5929\u95EA", face: 911, attr: "11", job: "3", rare: 3, nskill: 100911, uskill: 200911, maxLvl: 100, evo: "0-911#30-911#50-911" },
    { id: 912, name: "\u5C0F\u7070\u72FC", face: 912, attr: "7", job: "3", rare: 1, nskill: 100912, uskill: 200912, maxLvl: 100, evo: "0-912#30-913#50-913" },
    { id: 913, name: "\u7EFF\u91CE\u6218\u72FC", face: 913, attr: "7", job: "3", rare: 1, nskill: 100913, uskill: 200913, maxLvl: 100, evo: "0-912#30-913#50-913" },
    { id: 915, name: "\u62181\u6E23", face: 915, attr: "1", job: "5", rare: 1, nskill: 100915, uskill: 200915, maxLvl: 100, evo: "0-915#30-915#50-915" },
    { id: 916, name: "\u62183\u6E23", face: 916, attr: "1", job: "5", rare: 1, nskill: 100916, uskill: 200916, maxLvl: 100, evo: "0-916#30-916#50-916" },
    { id: 917, name: "\u621810\u6E23", face: 917, attr: "1", job: "5", rare: 1, nskill: 100917, uskill: 200917, maxLvl: 100, evo: "0-917#30-917#50-917" },
    { id: 918, name: "\u5C0F\u708E\u795E", face: 918, attr: "4", job: "5", rare: 3, nskill: 100918, uskill: 200918, maxLvl: 100, evo: "0-918#30-918#50-918" },
    { id: 919, name: "\u708E\u795E", face: 919, attr: "4", job: "5", rare: 3, nskill: 100919, uskill: 200919, maxLvl: 100, evo: "0-919#30-919#50-919" },
    { id: 920, name: "\u5723\u9A91\xB7\u708E\u795E", face: 920, attr: "4", job: "5", rare: 3, nskill: 100920, uskill: 200920, maxLvl: 100, evo: "0-920#30-920#50-920" },
    { id: 921, name: "\u5F71\u8005", face: 921, attr: "18", job: "2", rare: 3, nskill: 100921, uskill: 200921, maxLvl: 100, evo: "0-921#30-922#50-922" },
    { id: 922, name: "\u5F71\u738B", face: 922, attr: "18", job: "2", rare: 3, nskill: 100922, uskill: 200922, maxLvl: 100, evo: "0-921#30-922#50-922" },
    { id: 923, name: "\u706B\u9F99\u840C\u679C", face: 923, attr: "15", job: "3", rare: 1, nskill: 100923, uskill: 200923, maxLvl: 100, evo: "0-923#30-924#50-924" },
    { id: 924, name: "\u706B\u9F99\u679C", face: 924, attr: "15", job: "3", rare: 1, nskill: 100924, uskill: 200924, maxLvl: 100, evo: "0-923#30-924#50-924" },
    { id: 925, name: "\u5E7B\u5149\u5C0F\u8FC8", face: 925, attr: "5", job: "2", rare: 1, nskill: 100925, uskill: 200925, maxLvl: 100, evo: "0-925#20-926#50-927" },
    { id: 926, name: "\u5E7B\u5149\u8FC8\u514B", face: 926, attr: "5", job: "2", rare: 1, nskill: 100926, uskill: 200926, maxLvl: 100, evo: "0-925#20-926#50-927" },
    { id: 927, name: "\u5E7B\u5149\u8FC8\u514B\u98CE", face: 927, attr: "5", job: "2", rare: 1, nskill: 100927, uskill: 200927, maxLvl: 100, evo: "0-925#20-926#50-927" },
    { id: 928, name: "\u5C0F\u5CA9\u9F9F", face: 928, attr: "7", job: "6", rare: 1, nskill: 100928, uskill: 200928, maxLvl: 100, evo: "0-928#20-929#50-930" },
    { id: 929, name: "\u5CA9\u77F3\u9F9F", face: 929, attr: "7", job: "6", rare: 1, nskill: 100929, uskill: 200929, maxLvl: 100, evo: "0-928#20-929#50-930" },
    { id: 930, name: "\u788E\u5CA9\u9F9F", face: 930, attr: "7", job: "6", rare: 1, nskill: 100930, uskill: 200930, maxLvl: 100, evo: "0-928#20-929#50-930" },
    { id: 934, name: "\u6218\u6B66\u9177\u62C9\u517D", face: 934, attr: "2", job: "5", rare: 3, nskill: 100934, uskill: 200934, maxLvl: 100, evo: "0-934#20-934#50-934" },
    { id: 935, name: "\u514B\u65AF\u5C0F\u96F7", face: 935, attr: "6", job: "2", rare: 3, nskill: 100935, uskill: 200935, maxLvl: 100, evo: "0-935#30-936#50-936" },
    { id: 936, name: "\u514B\u65AF\u96F7\u9E23", face: 936, attr: "6", job: "2", rare: 3, nskill: 100936, uskill: 200936, maxLvl: 100, evo: "0-935#30-936#50-936" },
    { id: 937, name: "\u7EC5\u58EB\u5C0F\u5317", face: 937, attr: "19", job: "3", rare: 1, nskill: 100937, uskill: 200937, maxLvl: 100, evo: "0-937#30-938#50-938" },
    { id: 938, name: "\u7EC5\u58EB\u5317\u5317", face: 938, attr: "19", job: "3", rare: 1, nskill: 100938, uskill: 200938, maxLvl: 100, evo: "0-937#30-938#50-938" },
    { id: 939, name: "\u706B\u7130\u970D\u5C14", face: 939, attr: "4", job: "2", rare: 3, nskill: 100939, uskill: 200939, maxLvl: 100, evo: "0-939#30-940#50-940" },
    { id: 940, name: "\u6D41\u7130\u970D\u5C14", face: 940, attr: "4", job: "2", rare: 3, nskill: 100940, uskill: 200940, maxLvl: 100, evo: "0-939#30-940#50-940" },
    { id: 941, name: "\u7EA2\u83B2\u7206\u7130\u9F99", face: 941, attr: "4", job: "1", rare: 3, nskill: 100941, uskill: 200941, maxLvl: 100, evo: "0-941#30-941#50-941" },
    { id: 942, name: "\u5C0F\u6C99\u514B", face: 942, attr: "7", job: "6", rare: 3, nskill: 100942, uskill: 200942, maxLvl: 100, evo: "0-942#30-943#50-943" },
    { id: 943, name: "\u5DF4\u6C99\u514B", face: 943, attr: "7", job: "6", rare: 3, nskill: 100943, uskill: 200943, maxLvl: 100, evo: "0-942#30-943#50-943" },
    { id: 944, name: "\u661F\u5149\u5C0F\u864E", face: 944, attr: "11", job: "2", rare: 1, nskill: 100944, uskill: 200944, maxLvl: 100, evo: "0-944#30-945#50-945" },
    { id: 945, name: "\u661F\u5149\u864E", face: 945, attr: "11", job: "2", rare: 1, nskill: 100945, uskill: 200945, maxLvl: 100, evo: "0-944#30-945#50-945" },
    { id: 946, name: "\u7EA2\u708E", face: 946, attr: "4", job: "3", rare: 1, nskill: 100946, uskill: 200946, maxLvl: 100, evo: "0-946#30-947#50-947" },
    { id: 947, name: "\u8D64\u708E", face: 947, attr: "4", job: "3", rare: 1, nskill: 100947, uskill: 200947, maxLvl: 100, evo: "0-946#30-947#50-947" },
    { id: 948, name: "\u767D\u5C0F\u6C99\u602A", face: 948, attr: "7", job: "5", rare: 1, nskill: 100948, uskill: 200948, maxLvl: 100, evo: "0-948#30-948#50-948" },
    { id: 949, name: "\u84DD\u5C0F\u6C99\u602A", face: 949, attr: "7", job: "5", rare: 1, nskill: 100949, uskill: 200949, maxLvl: 100, evo: "0-949#30-949#50-949" },
    { id: 950, name: "\u7EA2\u5C0F\u6C99\u602A", face: 950, attr: "7", job: "5", rare: 1, nskill: 100950, uskill: 200950, maxLvl: 100, evo: "0-950#30-950#50-950" },
    { id: 951, name: "\u7EFF\u5C0F\u6C99\u602A", face: 951, attr: "7", job: "5", rare: 1, nskill: 100951, uskill: 200951, maxLvl: 100, evo: "0-951#30-951#50-951" },
    { id: 952, name: "\u9EC4\u5C0F\u6C99\u602A", face: 952, attr: "7", job: "5", rare: 1, nskill: 100952, uskill: 200952, maxLvl: 100, evo: "0-952#30-952#50-952" },
    { id: 953, name: "\u78A7\u6D77\u84DD\u84DD\u9732", face: 953, attr: "3", job: "3", rare: 3, nskill: 100953, uskill: 200953, maxLvl: 100, evo: "0-953#30-953#50-953" },
    { id: 954, name: "\u5FCD\u8005\u55B5", face: 954, attr: "1", job: "5", rare: 1, nskill: 100954, uskill: 200954, maxLvl: 100, evo: "0-954#30-954#50-954" },
    { id: 955, name: "\u96F7\u51A5\u55B5", face: 955, attr: "6", job: "3", rare: 1, nskill: 100955, uskill: 200955, maxLvl: 100, evo: "0-955#30-955#50-955" },
    { id: 956, name: "\u58C1\u5CA9\u55B5", face: 956, attr: "7", job: "6", rare: 1, nskill: 100956, uskill: 200956, maxLvl: 100, evo: "0-956#30-956#50-956" },
    { id: 957, name: "\u70C8\u706B\u55B5", face: 957, attr: "4", job: "5", rare: 1, nskill: 100957, uskill: 200957, maxLvl: 100, evo: "0-957#30-957#50-957" },
    { id: 958, name: "\u5927\u529B\u718A", face: 958, attr: "14", job: "5", rare: 3, nskill: 100958, uskill: 200958, maxLvl: 100, evo: "0-958#30-959#50-959" },
    { id: 959, name: "\u5DE8\u529B\u6218\u718A", face: 959, attr: "14", job: "5", rare: 3, nskill: 100959, uskill: 200959, maxLvl: 100, evo: "0-958#30-959#50-959" },
    { id: 960, name: "\u5C0F\u4E9A\u65AF", face: 960, attr: "3", job: "2", rare: 3, nskill: 100960, uskill: 200960, maxLvl: 100, evo: "0-960#30-961#50-961" },
    { id: 961, name: "\u4E9A\u65AF\u7279", face: 961, attr: "3", job: "2", rare: 3, nskill: 100961, uskill: 200961, maxLvl: 100, evo: "0-960#30-961#50-961" },
    { id: 962, name: "\u5C0F\u9B54\u7532", face: 962, attr: "13", job: "2", rare: 3, nskill: 100962, uskill: 200962, maxLvl: 100, evo: "0-962#30-963#50-963" },
    { id: 963, name: "\u9B54\u80FD\u673A\u7532", face: 963, attr: "13", job: "2", rare: 3, nskill: 100963, uskill: 200963, maxLvl: 100, evo: "0-962#30-963#50-963" },
    { id: 964, name: "\u7075\u5F71\u55B5", face: 964, attr: "17", job: "1", rare: 1, nskill: 100964, uskill: 200964, maxLvl: 100, evo: "0-964#30-964#50-964" },
    { id: 965, name: "\u7A7A\u5F71\u55B5", face: 965, attr: "3", job: "2", rare: 1, nskill: 100965, uskill: 200965, maxLvl: 100, evo: "0-965#30-965#50-965" },
    { id: 966, name: "\u5C0F\u95EA", face: 966, attr: "5", job: "3", rare: 1, nskill: 100966, uskill: 200966, maxLvl: 100, evo: "0-966#30-967#50-967" },
    { id: 967, name: "\u95EA\u95EA", face: 967, attr: "5", job: "3", rare: 1, nskill: 100967, uskill: 200967, maxLvl: 100, evo: "0-966#30-967#50-967" },
    { id: 968, name: "\u998B\u864E\u4ED4", face: 968, attr: "19", job: "1", rare: 1, nskill: 100968, uskill: 200968, maxLvl: 100, evo: "0-968#30-969#50-969" },
    { id: 969, name: "\u998B\u5C0F\u864E", face: 969, attr: "19", job: "1", rare: 1, nskill: 100969, uskill: 200969, maxLvl: 100, evo: "0-968#30-969#50-969" },
    { id: 970, name: "\u5965\u4E49\xB7\u7075\u98CE", face: 970, attr: "5", job: "1", rare: 3, nskill: 100970, uskill: 200970, maxLvl: 100, evo: "0-970#20-970#50-970" },
    { id: 971, name: "\u5965\u4E49\xB7\u7075\u98CE", face: 971, attr: "5", job: "1", rare: 3, nskill: 100971, uskill: 200971, maxLvl: 100, evo: "0-971#20-971#50-971" },
    { id: 972, name: "\u706F\u5C0F\u5C0F", face: 972, attr: "19", job: "1", rare: 1, nskill: 100972, uskill: 200972, maxLvl: 100, evo: "0-972#30-973#50-973" },
    { id: 973, name: "\u706F\u7B3C\u5C0F\u5996", face: 973, attr: "19", job: "1", rare: 1, nskill: 100973, uskill: 200973, maxLvl: 100, evo: "0-972#30-973#50-973" },
    { id: 974, name: "\u98DE\u706F\u5154", face: 974, attr: "12", job: "2", rare: 1, nskill: 100974, uskill: 200974, maxLvl: 100, evo: "0-974#30-975#50-975" },
    { id: 975, name: "\u708E\u706F\u5154", face: 975, attr: "12", job: "2", rare: 1, nskill: 100975, uskill: 200975, maxLvl: 100, evo: "0-974#30-975#50-975" },
    { id: 976, name: "\u54C6\u54C6\u5494", face: 976, attr: "12", job: "3", rare: 1, nskill: 100976, uskill: 200976, maxLvl: 100, evo: "0-976#30-976#50-976" },
    { id: 977, name: "\u7FFC\u5494\u7AE5", face: 977, attr: "12", job: "3", rare: 1, nskill: 100977, uskill: 200977, maxLvl: 100, evo: "0-977#30-977#50-977" },
    { id: 978, name: "\u8FFD\u9B42\u55B5", face: 978, attr: "5", job: "1", rare: 3, nskill: 100978, uskill: 200978, maxLvl: 100, evo: "0-978#30-978#50-978" },
    { id: 979, name: "\u5200\u4ED4", face: 979, attr: "14", job: "1", rare: 1, nskill: 100979, uskill: 200979, maxLvl: 100, evo: "0-979#30-980#50-980" },
    { id: 980, name: "\u4E00\u5200", face: 980, attr: "14", job: "1", rare: 1, nskill: 100980, uskill: 200980, maxLvl: 100, evo: "0-979#30-980#50-980" },
    { id: 981, name: "\u795E\xB7\u8BFA\u4E9A", face: 981, attr: "16", job: "2", rare: 4, nskill: 100981, uskill: 200981, maxLvl: 100, evo: "0-981#30-981#50-981" },
    { id: 982, name: "\u5DF4\u8482\u5B89", face: 982, attr: "13", job: "2", rare: 3, nskill: 100982, uskill: 200982, maxLvl: 100, evo: "0-982#30-983#50-983" },
    { id: 983, name: "\u94A2\u94C1\u5DF4\u8482\u5B89", face: 983, attr: "13", job: "2", rare: 3, nskill: 100983, uskill: 200983, maxLvl: 100, evo: "0-982#30-983#50-983" },
    { id: 984, name: "\u673A\u7532\u5C0F\u8BFA\u03B1", face: 984, attr: "13", job: "3", rare: 1, nskill: 100984, uskill: 200984, maxLvl: 100, evo: "0-984#30-984#50-984" },
    { id: 985, name: "\u673A\u7532\u5C0F\u8BFA\u03B2", face: 985, attr: "13", job: "3", rare: 1, nskill: 100985, uskill: 200985, maxLvl: 100, evo: "0-985#30-985#50-985" },
    { id: 986, name: "\u673A\u7532\u5C0F\u8BFA\u03C0", face: 986, attr: "13", job: "1", rare: 1, nskill: 100986, uskill: 200986, maxLvl: 100, evo: "0-986#30-986#50-986" },
    { id: 987, name: "\u673A\u7532\u5C0F\u8BFA\u03B3", face: 987, attr: "13", job: "1", rare: 1, nskill: 100987, uskill: 200987, maxLvl: 100, evo: "0-987#30-987#50-987" },
    { id: 988, name: "\u8D85\u80FD\u5C0F\u68A6", face: 988, attr: "16", job: "1", rare: 1, nskill: 100988, uskill: 200988, maxLvl: 100, evo: "0-988#30-988#50-988" },
    { id: 990, name: "\u8D85\u80FD\u68A6\u68A6", face: 990, attr: "16", job: "3", rare: 1, nskill: 100990, uskill: 200990, maxLvl: 100, evo: "0-990#30-990#50-990" },
    { id: 991, name: "\u8D85\u80FD\u68A6\u68A6", face: 991, attr: "16", job: "3", rare: 3, nskill: 100991, uskill: 200991, maxLvl: 100, evo: "0-991#30-991#50-991" },
    { id: 992, name: "\u8D85\u80FD\u68A6\u68A6", face: 992, attr: "16", job: "3", rare: 3, nskill: 100992, uskill: 200992, maxLvl: 100, evo: "0-992#30-992#50-992" },
    { id: 993, name: "\u5E7D\u7075\u68A6\u9B54", face: 993, attr: "8", job: "2", rare: 3, nskill: 100993, uskill: 200993, maxLvl: 100, evo: "0-993#30-994#50-994" },
    { id: 994, name: "\u8D85\u7EA7\u68A6\u9B54", face: 994, attr: "8", job: "2", rare: 3, nskill: 100994, uskill: 200994, maxLvl: 100, evo: "0-993#30-994#50-994" },
    { id: 995, name: "\u8D85\u80FD\u874C\u86AA", face: 995, attr: "16", job: "6", rare: 1, nskill: 100995, uskill: 200995, maxLvl: 100, evo: "0-995#30-996#50-996" },
    { id: 996, name: "\u8D85\u80FD\u76FE\u86D9", face: 996, attr: "16", job: "6", rare: 1, nskill: 100996, uskill: 200996, maxLvl: 100, evo: "0-995#30-996#50-996" },
    { id: 1e3, name: "\u5C0F\u98DE\u732B", face: 1e3, attr: "5", job: "5", rare: 1, nskill: 101e3, uskill: 201e3, maxLvl: 100, evo: "0-1000#20-1001#50-1002" },
    { id: 1001, name: "\u98DE\u98DE\u732B", face: 1001, attr: "5", job: "5", rare: 1, nskill: 101001, uskill: 201001, maxLvl: 100, evo: "0-1000#20-1001#50-1002" },
    { id: 1002, name: "\u98DE\u7FFC\u732B", face: 1002, attr: "5", job: "5", rare: 1, nskill: 101002, uskill: 201002, maxLvl: 100, evo: "0-1000#20-1001#50-1002" },
    { id: 1003, name: "\u98CE\u65A9\u5929\u7FFC\u732B", face: 1003, attr: "5", job: "5", rare: 3, nskill: 101003, uskill: 201003, maxLvl: 100, evo: "0-1003#30-1003#50-1003" },
    { id: 1004, name: "\u4E03\u8679\u5E7C\u9F99", face: 1004, attr: "9", job: "2", rare: 3, nskill: 101004, uskill: 201004, maxLvl: 100, evo: "0-1004#30-1004#50-1004" },
    { id: 1005, name: "\u4E03\u8679\u98DE\u9F99", face: 1005, attr: "9", job: "2", rare: 3, nskill: 101005, uskill: 201005, maxLvl: 100, evo: "0-1005#30-1005#50-1005" },
    { id: 1006, name: "\u4E03\u8679\u6218\u9F99", face: 1006, attr: "9", job: "2", rare: 3, nskill: 101006, uskill: 201006, maxLvl: 100, evo: "0-1006#30-1006#50-1006" },
    { id: 1007, name: "\u77ED\u5251\u673A\u7532", face: 1007, attr: "13", job: "1", rare: 3, nskill: 101007, uskill: 201007, maxLvl: 100, evo: "0-1007#30-1008#50-1008" },
    { id: 1008, name: "\u5229\u5203\u673A\u7532", face: 1008, attr: "13", job: "1", rare: 3, nskill: 101008, uskill: 201008, maxLvl: 100, evo: "0-1007#30-1008#50-1008" },
    { id: 1009, name: "\u5E03\u5E03\u8FEA", face: 1009, attr: "13", job: "2", rare: 1, nskill: 101009, uskill: 201009, maxLvl: 100, evo: "0-1009#30-1010#50-1010" },
    { id: 1010, name: "\u5E03\u5E03\u9AD8", face: 1010, attr: "13", job: "2", rare: 1, nskill: 101010, uskill: 201010, maxLvl: 100, evo: "0-1009#30-1010#50-1010" },
    { id: 1011, name: "\u98CE\u9570", face: 1011, attr: "5", job: "1", rare: 3, nskill: 101011, uskill: 201011, maxLvl: 100, evo: "0-1011#30-1011#50-1011" },
    { id: 1012, name: "\u98CE\u9570\u4E4B\u738B", face: 1012, attr: "5", job: "1", rare: 3, nskill: 101012, uskill: 201012, maxLvl: 100, evo: "0-1012#30-1012#50-1012" },
    { id: 1013, name: "\u795E\u76FE\u963F\u745E\u65AF", face: 1013, attr: "2", job: "6", rare: 3, nskill: 101013, uskill: 201013, maxLvl: 100, evo: "0-1013#30-1013#50-1013" },
    { id: 1014, name: "\u795E\u62F3\u963F\u745E\u65AF", face: 1014, attr: "2", job: "1", rare: 3, nskill: 101014, uskill: 201014, maxLvl: 100, evo: "0-1014#30-1014#50-1014" },
    { id: 1015, name: "\u5929\u96F7", face: 1015, attr: "6", job: "2", rare: 3, nskill: 101015, uskill: 201015, maxLvl: 100, evo: "0-1015#30-1015#50-1015" },
    { id: 1016, name: "\u5929\u96F7\u4E4B\u738B", face: 1016, attr: "6", job: "2", rare: 3, nskill: 101016, uskill: 201016, maxLvl: 100, evo: "0-1016#30-1016#50-1016" },
    { id: 1017, name: "\u5446\u96F7\u5C0F\u4ED4", face: 1017, attr: "6", job: "5", rare: 1, nskill: 101017, uskill: 201017, maxLvl: 100, evo: "0-1017#30-1018#50-1018" },
    { id: 1018, name: "\u900A\u96F7", face: 1018, attr: "6", job: "5", rare: 1, nskill: 101018, uskill: 201018, maxLvl: 100, evo: "0-1017#30-1018#50-1018" },
    { id: 1019, name: "\u4E03\u8679\u5FA1\u9F99", face: 1019, attr: "9", job: "2", rare: 3, nskill: 101019, uskill: 201019, maxLvl: 100, evo: "0-1019#30-1019#50-1019" },
    { id: 1020, name: "\u5438\u8840\u5C0F\u9B3C", face: 1020, attr: "18", job: "1", rare: 3, nskill: 101020, uskill: 201020, maxLvl: 100, evo: "0-1020#30-1021#50-1021" },
    { id: 1021, name: "\u5438\u8840\u9B3C\u738B", face: 1021, attr: "18", job: "1", rare: 3, nskill: 101021, uskill: 201021, maxLvl: 100, evo: "0-1020#30-1021#50-1021" },
    { id: 1022, name: "\u6363\u86CB\u5C0F\u9B3C", face: 1022, attr: "19", job: "5", rare: 1, nskill: 101022, uskill: 201022, maxLvl: 100, evo: "0-1022#30-1023#50-1023" },
    { id: 1023, name: "\u6363\u86CB\u9B3C", face: 1023, attr: "19", job: "5", rare: 1, nskill: 101023, uskill: 201023, maxLvl: 100, evo: "0-1022#30-1023#50-1023" },
    { id: 1024, name: "\u8D2A\u5403\u5C0F\u9B3C", face: 1024, attr: "15", job: "5", rare: 1, nskill: 101024, uskill: 201024, maxLvl: 100, evo: "0-1024#30-1025#50-1025" },
    { id: 1025, name: "\u8D2A\u5403\u9B3C", face: 1025, attr: "15", job: "5", rare: 1, nskill: 101025, uskill: 201025, maxLvl: 100, evo: "0-1024#30-1025#50-1025" },
    { id: 1026, name: "\u7384\u51B0", face: 1026, attr: "10", job: "6", rare: 3, nskill: 101026, uskill: 201026, maxLvl: 100, evo: "0-1026#30-1026#50-1026" },
    { id: 1027, name: "\u7384\u51B0\u4E4B\u738B", face: 1027, attr: "10", job: "6", rare: 3, nskill: 101027, uskill: 201027, maxLvl: 100, evo: "0-1027#30-1027#50-1027" },
    { id: 1029, name: "\u6781\u5149", face: 1029, attr: "11", job: "4", rare: 3, nskill: 101029, uskill: 201029, maxLvl: 100, evo: "0-1029#30-1029#50-1029" },
    { id: 1030, name: "\u6781\u5149\u4E4B\u738B", face: 1030, attr: "11", job: "4", rare: 3, nskill: 101030, uskill: 201030, maxLvl: 100, evo: "0-1030#30-1030#50-1030" },
    { id: 1031, name: "\u5C0F\u9B3C\u9B3C", face: 1031, attr: "19", job: "5", rare: 1, nskill: 101031, uskill: 201031, maxLvl: 100, evo: "0-1031#30-1031#50-1031" },
    { id: 1032, name: "\u754C\xB7\u5C0F\u9B3C", face: 1032, attr: "11", job: "3", rare: 1, nskill: 101032, uskill: 201032, maxLvl: 100, evo: "0-1032#30-1032#50-1032" },
    { id: 1033, name: "\u51A5\xB7\u5C0F\u9B3C", face: 1033, attr: "8", job: "1", rare: 1, nskill: 101033, uskill: 201033, maxLvl: 100, evo: "0-1033#30-1033#50-1033" },
    { id: 1034, name: "\u5C0F\u51A5", face: 1034, attr: "8", job: "1", rare: 3, nskill: 101034, uskill: 201034, maxLvl: 100, evo: "0-1034#30-1034#50-1034" },
    { id: 1035, name: "\u51A5\u7687", face: 1035, attr: "8", job: "1", rare: 3, nskill: 101035, uskill: 201035, maxLvl: 100, evo: "0-1035#30-1035#50-1035" },
    { id: 1036, name: "\u5C0F\u754C", face: 1036, attr: "11", job: "2", rare: 3, nskill: 101036, uskill: 201036, maxLvl: 100, evo: "0-1036#30-1036#50-1036" },
    { id: 1037, name: "\u754C\u7687", face: 1037, attr: "11", job: "2", rare: 3, nskill: 101037, uskill: 201037, maxLvl: 100, evo: "0-1037#30-1037#50-1037" },
    { id: 1038, name: "\u718A\u732B\u5C0F\u9152\u9B3C", face: 1038, attr: "2", job: "1", rare: 3, nskill: 101038, uskill: 201038, maxLvl: 100, evo: "0-1038#30-1039#50-1039" },
    { id: 1039, name: "\u718A\u732B\u9152\u4ED9", face: 1039, attr: "2", job: "1", rare: 3, nskill: 101039, uskill: 201039, maxLvl: 100, evo: "0-1038#30-1039#50-1039" },
    { id: 1040, name: "\u9B3C\u96C4", face: 1040, attr: "14", job: "5", rare: 3, nskill: 101040, uskill: 201040, maxLvl: 100, evo: "0-1040#30-1040#50-1040" },
    { id: 1041, name: "\u9B3C\u96C4\u4E4B\u738B", face: 1041, attr: "14", job: "5", rare: 3, nskill: 101041, uskill: 201041, maxLvl: 100, evo: "0-1041#30-1041#50-1041" },
    { id: 1042, name: "\u9171\u9171", face: 1042, attr: "15", job: "5", rare: 1, nskill: 101042, uskill: 201042, maxLvl: 100, evo: "0-1042#30-1043#50-1043" },
    { id: 1043, name: "\u9171\u6CB9", face: 1043, attr: "15", job: "5", rare: 1, nskill: 101043, uskill: 201043, maxLvl: 100, evo: "0-1042#30-1043#50-1043" },
    { id: 1044, name: "\u5C0F\u7FBD\u683C", face: 1044, attr: "12", job: "2", rare: 3, nskill: 101044, uskill: 201044, maxLvl: 100, evo: "0-1044#30-1045#50-1045" },
    { id: 1045, name: "\u7FBD\u683C\u65AF\u7279", face: 1045, attr: "12", job: "2", rare: 3, nskill: 101045, uskill: 201045, maxLvl: 100, evo: "0-1044#30-1045#50-1045" },
    { id: 1046, name: "\u7EA2\u5C0F\u7FBD\u7075", face: 1046, attr: "12", job: "5", rare: 1, nskill: 101046, uskill: 201046, maxLvl: 100, evo: "0-1046#30-1046#50-1046" },
    { id: 1047, name: "\u9EC4\u5C0F\u7FBD\u7075", face: 1047, attr: "12", job: "5", rare: 1, nskill: 101047, uskill: 201047, maxLvl: 100, evo: "0-1047#30-1047#50-1047" },
    { id: 1048, name: "\u767D\u5C0F\u7FBD\u7075", face: 1048, attr: "12", job: "5", rare: 1, nskill: 101048, uskill: 201048, maxLvl: 100, evo: "0-1048#30-1048#50-1048" },
    { id: 1049, name: "\u84DD\u5C0F\u7FBD\u7075", face: 1049, attr: "12", job: "5", rare: 1, nskill: 101049, uskill: 201049, maxLvl: 100, evo: "0-1049#30-1049#50-1049" },
    { id: 1050, name: "\u5251\u950B", face: 1050, attr: "17", job: "3", rare: 3, nskill: 101050, uskill: 201050, maxLvl: 100, evo: "0-1050#30-1050#50-1050" },
    { id: 1051, name: "\u5251\u950B\u4E4B\u738B", face: 1051, attr: "17", job: "3", rare: 3, nskill: 101051, uskill: 201051, maxLvl: 100, evo: "0-1051#30-1051#50-1051" },
    { id: 1052, name: "\u70AE\u7B52\u673A\u7532", face: 1052, attr: "13", job: "3", rare: 3, nskill: 101052, uskill: 201052, maxLvl: 100, evo: "0-1052#30-1053#50-1053" },
    { id: 1053, name: "\u5DE8\u70AE\u673A\u7532", face: 1053, attr: "13", job: "3", rare: 3, nskill: 101053, uskill: 201053, maxLvl: 100, evo: "0-1052#30-1053#50-1053" },
    { id: 1054, name: "\u5C0F\u5F3A\u4ED4", face: 1054, attr: "19", job: "5", rare: 1, nskill: 101054, uskill: 201054, maxLvl: 100, evo: "0-1054#30-1055#50-1055" },
    { id: 1055, name: "\u5C0F\u5F3A", face: 1055, attr: "19", job: "5", rare: 1, nskill: 101055, uskill: 201055, maxLvl: 100, evo: "0-1054#30-1055#50-1055" },
    { id: 1056, name: "\u5723\u57DF\u5175\u4E01", face: 1056, attr: "13", job: "6", rare: 3, nskill: 101056, uskill: 201056, maxLvl: 100, evo: "0-1056#30-1057#50-1057" },
    { id: 1057, name: "\u5723\u57DF\u5B88\u536B", face: 1057, attr: "13", job: "6", rare: 3, nskill: 101057, uskill: 201057, maxLvl: 100, evo: "0-1056#30-1057#50-1057" },
    { id: 1058, name: "\u5C0F\u7C73", face: 1058, attr: "19", job: "5", rare: 1, nskill: 101058, uskill: 201058, maxLvl: 100, evo: "0-1058#30-1059#50-1059" },
    { id: 1059, name: "\u9ED1\u7C73", face: 1059, attr: "19", job: "5", rare: 1, nskill: 101059, uskill: 201059, maxLvl: 100, evo: "0-1058#30-1059#50-1059" },
    { id: 1060, name: "\u5C0F\u5FC3", face: 1060, attr: "1", job: "5", rare: 1, nskill: 101060, uskill: 201060, maxLvl: 100, evo: "0-1060#30-1060#50-1060" },
    { id: 1061, name: "\u5C0F\u94C1\u624B", face: 1061, attr: "13", job: "1", rare: 1, nskill: 101061, uskill: 201061, maxLvl: 100, evo: "0-1061#30-1062#50-1062" },
    { id: 1062, name: "\u94C1\u624B\u8C6A\u4FA0", face: 1062, attr: "13", job: "1", rare: 1, nskill: 101062, uskill: 201062, maxLvl: 100, evo: "0-1061#30-1062#50-1062" },
    { id: 1063, name: "\u5C0FT", face: 1063, attr: "11", job: "6", rare: 1, nskill: 101063, uskill: 201063, maxLvl: 100, evo: "0-1063#30-1064#50-1064" },
    { id: 1064, name: "\u725B\u5C0FT", face: 1064, attr: "11", job: "6", rare: 1, nskill: 101064, uskill: 201064, maxLvl: 100, evo: "0-1063#30-1064#50-1064" },
    { id: 1065, name: "\u5C0FSIX", face: 1065, attr: "16", job: "3", rare: 3, nskill: 101065, uskill: 201065, maxLvl: 100, evo: "0-1065#30-1066#50-1066" },
    { id: 1066, name: "SIX", face: 1066, attr: "16", job: "3", rare: 3, nskill: 101066, uskill: 201066, maxLvl: 100, evo: "0-1065#30-1066#50-1066" },
    { id: 1069, name: "\u53CB\u60C5\u4E4B\u5FC3", face: 1069, attr: "6", job: "1", rare: 1, nskill: 101069, uskill: 201069, maxLvl: 100, evo: "0-1069#30-1069#50-1069" },
    { id: 1070, name: "\u53CB\u60C5\u6218\u5FC3", face: 1070, attr: "6", job: "1", rare: 1, nskill: 101070, uskill: 201070, maxLvl: 100, evo: "0-1070#30-1070#50-1070" },
    { id: 1071, name: "\u65F6\u7A7A\u5C0F\u9A91\u58EB", face: 1071, attr: "14", job: "5", rare: 3, nskill: 101071, uskill: 201071, maxLvl: 100, evo: "0-1071#30-1072#50-1072" },
    { id: 1072, name: "\u65F6\u7A7A\u9A91\u58EB", face: 1072, attr: "14", job: "5", rare: 3, nskill: 101072, uskill: 201072, maxLvl: 100, evo: "0-1071#30-1072#50-1072" },
    { id: 1073, name: "\u4EBA\u6C14\u65FA", face: 1073, attr: "19", job: "4", rare: 1, nskill: 101073, uskill: 201073, maxLvl: 100, evo: "0-1073#30-1074#50-1074" },
    { id: 1074, name: "\u5934\u6761\u65FA", face: 1074, attr: "19", job: "4", rare: 1, nskill: 101074, uskill: 201074, maxLvl: 100, evo: "0-1073#30-1074#50-1074" },
    { id: 1075, name: "\u5C0F\u7535\u9524", face: 1075, attr: "6", job: "5", rare: 1, nskill: 101075, uskill: 201075, maxLvl: 100, evo: "0-1075#30-1076#50-1076" },
    { id: 1076, name: "\u7535\u9524\u9524", face: 1076, attr: "6", job: "5", rare: 1, nskill: 101076, uskill: 201076, maxLvl: 100, evo: "0-1075#30-1076#50-1076" },
    { id: 1077, name: "\u8D64\u8BDA\u4E4B\u5FC3\xA0", face: 1077, attr: "4", job: "6", rare: 1, nskill: 101077, uskill: 201077, maxLvl: 100, evo: "0-1077#30-1077#50-1077" },
    { id: 1078, name: "\u8D64\u8BDA\u6218\u5FC3\xA0", face: 1078, attr: "4", job: "6", rare: 1, nskill: 101078, uskill: 201078, maxLvl: 100, evo: "0-1078#30-1078#50-1078" },
    { id: 1079, name: "\u5723\u8BDE\u5C0F\u5C0F\u4EBA", face: 1079, attr: "19", job: "5", rare: 1, nskill: 101079, uskill: 201079, maxLvl: 100, evo: "0-1079#30-1080#50-1080" },
    { id: 1080, name: "\u5723\u8BDE\u5C0F\u4EBA", face: 1080, attr: "19", job: "5", rare: 1, nskill: 101080, uskill: 201080, maxLvl: 100, evo: "0-1079#30-1080#50-1080" },
    { id: 1081, name: "\u51B0\u971C\u5C0F\u72EE\u5B50", face: 1081, attr: "10", job: "1", rare: 3, nskill: 101081, uskill: 201081, maxLvl: 100, evo: "0-1081#30-1082#50-1082" },
    { id: 1082, name: "\u51B0\u971C\u72EE\u738B", face: 1082, attr: "10", job: "1", rare: 3, nskill: 101082, uskill: 201082, maxLvl: 100, evo: "0-1081#30-1082#50-1082" },
    { id: 1083, name: "\u9738\u5CA9\u6218\u7532\u9F9F", face: 1083, attr: "7", job: "6", rare: 3, nskill: 101083, uskill: 201083, maxLvl: 100, evo: "0-1083#30-1083#50-1083" },
    { id: 1084, name: "\u7EA2\u5C0F\u72EE\u5B50", face: 1084, attr: "10", job: "5", rare: 1, nskill: 101084, uskill: 201084, maxLvl: 100, evo: "0-1084#30-1084#50-1084" },
    { id: 1085, name: "\u7EFF\u5C0F\u72EE\u5B50", face: 1085, attr: "10", job: "5", rare: 1, nskill: 101085, uskill: 201085, maxLvl: 100, evo: "0-1085#30-1085#50-1085" },
    { id: 1086, name: "\u9EC4\u5C0F\u72EE\u5B50", face: 1086, attr: "10", job: "5", rare: 1, nskill: 101086, uskill: 201086, maxLvl: 100, evo: "0-1086#30-1086#50-1086" },
    { id: 1087, name: "\u7070\u5C0F\u72EE\u5B50", face: 1087, attr: "10", job: "5", rare: 1, nskill: 101087, uskill: 201087, maxLvl: 100, evo: "0-1087#30-1087#50-1087" },
    { id: 1088, name: "\u7EAF\u771F\u4E4B\u5FC3", face: 1088, attr: "5", job: "3", rare: 3, nskill: 101088, uskill: 201088, maxLvl: 100, evo: "0-1088#30-1088#50-1088" },
    { id: 1089, name: "\u7EAF\u771F\u6218\u5FC3", face: 1089, attr: "5", job: "3", rare: 3, nskill: 101089, uskill: 201089, maxLvl: 100, evo: "0-1089#30-1089#50-1089" },
    { id: 1090, name: "\u5965\u4E49\xB7\u661F\u683C", face: 1090, attr: "6", job: "1", rare: 4, nskill: 101090, uskill: 201090, maxLvl: 100, evo: "0-1090#30-1090#50-1090" },
    { id: 1091, name: "\u5965\u4E49\xB7\u661F\u683C", face: 1091, attr: "6", job: "1", rare: 4, nskill: 101091, uskill: 201091, maxLvl: 100, evo: "0-1091#30-1091#50-1091" },
    { id: 1092, name: "\u70BD\u706B\u5C0F\u72EE\u5B50", face: 1092, attr: "4", job: "5", rare: 3, nskill: 101092, uskill: 201092, maxLvl: 100, evo: "0-1092#30-1093#50-1093" },
    { id: 1093, name: "\u70BD\u706B\u72EE\u738B", face: 1093, attr: "4", job: "5", rare: 3, nskill: 101093, uskill: 201093, maxLvl: 100, evo: "0-1092#30-1093#50-1093" },
    { id: 1094, name: "\u706B\u4E4B\u77F3", face: 1094, attr: "4", job: "13", rare: 3, nskill: 101094, uskill: 201094, maxLvl: 100, evo: "0-1094#30-1094#50-1094" },
    { id: 1095, name: "\u51B0\u4E4B\u77F3", face: 1095, attr: "10", job: "13", rare: 3, nskill: 101095, uskill: 201095, maxLvl: 100, evo: "0-1095#30-1095#50-1095" },
    { id: 1096, name: "\u94BB\u5C0F\u5708", face: 1096, attr: "19", job: "5", rare: 1, nskill: 101096, uskill: 201096, maxLvl: 100, evo: "0-1096#30-1097#50-1097" },
    { id: 1097, name: "\u94BB\u5708\u5708", face: 1097, attr: "19", job: "5", rare: 1, nskill: 101097, uskill: 201097, maxLvl: 100, evo: "0-1096#30-1097#50-1097" },
    { id: 1098, name: "\u65F6\u7A7A\u5C0F\u9F99\u5B9D", face: 1098, attr: "9", job: "1", rare: 4, nskill: 101098, uskill: 201098, maxLvl: 100, evo: "0-1098#20-1099#50-1100" },
    { id: 1099, name: "\u65F6\u7A7A\u6218\u9F99", face: 1099, attr: "9", job: "1", rare: 4, nskill: 101099, uskill: 201099, maxLvl: 100, evo: "0-1098#20-1099#50-1100" },
    { id: 1100, name: "\u65F6\u7A7A\u5723\u9F99", face: 1100, attr: "9", job: "1", rare: 4, nskill: 101100, uskill: 201100, maxLvl: 100, evo: "0-1098#20-1099#50-1100" },
    { id: 1101, name: "\u6D41\u5149\u98DE\u9A6C", face: 1101, attr: "12", job: "2", rare: 3, nskill: 101101, uskill: 201101, maxLvl: 100, evo: "0-1101#30-1102#50-1102" },
    { id: 1102, name: "\u6D41\u5149\u5929\u9A6C", face: 1102, attr: "12", job: "2", rare: 3, nskill: 101102, uskill: 201102, maxLvl: 100, evo: "0-1101#30-1102#50-1102" },
    { id: 1103, name: "\u5E7B\u5149\u706B\u6BDB\u9E21", face: 1103, attr: "4", job: "3", rare: 1, nskill: 101103, uskill: 201103, maxLvl: 100, evo: "0-1103#20-1104#50-1105" },
    { id: 1104, name: "\u5E7B\u5149\u6124\u6012\u9E21", face: 1104, attr: "4", job: "3", rare: 1, nskill: 101104, uskill: 201104, maxLvl: 100, evo: "0-1103#20-1104#50-1105" },
    { id: 1105, name: "\u5E7B\u5149\u706B\u7BAD\u9E21", face: 1105, attr: "4", job: "3", rare: 1, nskill: 101105, uskill: 201105, maxLvl: 100, evo: "0-1103#20-1104#50-1105" },
    { id: 1109, name: "\u5947\u5E7B\u5C0F\u4E9A\u7279", face: 1109, attr: "3", job: "1", rare: 1, nskill: 101109, uskill: 201109, maxLvl: 100, evo: "0-1109#20-1110#50-1111" },
    { id: 1110, name: "\u5947\u5E7B\u4E9A\u7279", face: 1110, attr: "3", job: "1", rare: 1, nskill: 101110, uskill: 201110, maxLvl: 100, evo: "0-1109#20-1110#50-1111" },
    { id: 1111, name: "\u5947\u5E7B\u5723\u4E9A\u7279", face: 1111, attr: "3", job: "1", rare: 1, nskill: 101111, uskill: 201111, maxLvl: 100, evo: "0-1109#20-1110#50-1111" },
    { id: 1112, name: "\u4E00\u9636\u660E\u9053", face: 1112, attr: "14", job: "3", rare: 3, nskill: 101112, uskill: 201112, maxLvl: 100, evo: "0-1112#20-1112#50-1112" },
    { id: 1113, name: "\u4E8C\u9636\u660E\u9053", face: 1113, attr: "14", job: "3", rare: 3, nskill: 101113, uskill: 201113, maxLvl: 100, evo: "0-1113#20-1113#50-1113" },
    { id: 1114, name: "\u4E09\u9636\u660E\u9053", face: 1114, attr: "14", job: "3", rare: 3, nskill: 101114, uskill: 201114, maxLvl: 100, evo: "0-1114#20-1114#50-1114" },
    { id: 1115, name: "\u56DB\u9636\u660E\u9053", face: 1115, attr: "14", job: "3", rare: 3, nskill: 101115, uskill: 201115, maxLvl: 100, evo: "0-1115#20-1115#50-1115" },
    { id: 1116, name: "\u4E94\u9636\u660E\u9053", face: 1116, attr: "14", job: "3", rare: 3, nskill: 101116, uskill: 201116, maxLvl: 100, evo: "0-1116#20-1116#50-1116" },
    { id: 1117, name: "\u6EE1\u9636\u660E\u9053", face: 1117, attr: "14", job: "3", rare: 3, nskill: 101117, uskill: 201117, maxLvl: 100, evo: "0-1117#20-1117#50-1117" },
    { id: 1118, name: "\u4E00\u9636\u6697\u6C99", face: 1118, attr: "8", job: "2", rare: 3, nskill: 101118, uskill: 201118, maxLvl: 100, evo: "0-1118#20-1118#50-1118" },
    { id: 1119, name: "\u4E8C\u9636\u6697\u6C99", face: 1119, attr: "8", job: "2", rare: 3, nskill: 101119, uskill: 201119, maxLvl: 100, evo: "0-1119#20-1119#50-1119" },
    { id: 1120, name: "\u4E09\u9636\u6697\u6C99", face: 1120, attr: "8", job: "2", rare: 3, nskill: 101120, uskill: 201120, maxLvl: 100, evo: "0-1120#20-1120#50-1120" },
    { id: 1121, name: "\u56DB\u9636\u6697\u6C99", face: 1121, attr: "8", job: "2", rare: 3, nskill: 101121, uskill: 201121, maxLvl: 100, evo: "0-1121#20-1121#50-1121" },
    { id: 1122, name: "\u4E94\u9636\u6697\u6C99", face: 1122, attr: "8", job: "2", rare: 3, nskill: 101122, uskill: 201122, maxLvl: 100, evo: "0-1122#20-1122#50-1122" },
    { id: 1123, name: "\u6EE1\u9636\u6697\u6C99", face: 1123, attr: "8", job: "2", rare: 3, nskill: 101123, uskill: 201123, maxLvl: 100, evo: "0-1123#20-1123#50-1123" },
    { id: 1124, name: "\u6FC0\u6597\u5C0F\u5B50", face: 1124, attr: "20", job: "1", rare: 3, nskill: 101124, uskill: 201124, maxLvl: 100, evo: "0-1124#30-1125#50-1125" },
    { id: 1125, name: "\u6FC0\u6597\u738B", face: 1125, attr: "20", job: "1", rare: 3, nskill: 101125, uskill: 201125, maxLvl: 100, evo: "0-1124#30-1125#50-1125" },
    { id: 1126, name: "\u77E5\u8BC6\u4E4B\u5FC3", face: 1126, attr: "3", job: "5", rare: 1, nskill: 101126, uskill: 201126, maxLvl: 100, evo: "0-1126#30-1126#50-1126" },
    { id: 1127, name: "\u77E5\u8BC6\u6218\u5FC3", face: 1127, attr: "3", job: "5", rare: 1, nskill: 101127, uskill: 201127, maxLvl: 100, evo: "0-1127#30-1127#50-1127" },
    { id: 1128, name: "\u5E7B\u5149\u4F0A\u96F7", face: 1128, attr: "6", job: "1", rare: 1, nskill: 101128, uskill: 201128, maxLvl: 100, evo: "0-1128#20-1129#50-1130" },
    { id: 1129, name: "\u5E7B\u5149\u4F0A\u96F7\u514B", face: 1129, attr: "6", job: "1", rare: 1, nskill: 101129, uskill: 201129, maxLvl: 100, evo: "0-1128#20-1129#50-1130" },
    { id: 1130, name: "\u5E7B\u5149\u5723\u4F0A\u96F7", face: 1130, attr: "6", job: "1", rare: 1, nskill: 101130, uskill: 201130, maxLvl: 100, evo: "0-1128#20-1129#50-1130" },
    { id: 1131, name: "\u5947\u5E7B\u4F0A\u96F7", face: 1131, attr: "6", job: "1", rare: 1, nskill: 101131, uskill: 201131, maxLvl: 100, evo: "0-1131#20-1132#50-1133" },
    { id: 1132, name: "\u5947\u5E7B\u4F0A\u96F7\u514B", face: 1132, attr: "6", job: "1", rare: 1, nskill: 101132, uskill: 201132, maxLvl: 100, evo: "0-1131#20-1132#50-1133" },
    { id: 1133, name: "\u5947\u5E7B\u5723\u4F0A\u96F7", face: 1133, attr: "6", job: "1", rare: 1, nskill: 101133, uskill: 201133, maxLvl: 100, evo: "0-1131#20-1132#50-1133" },
    { id: 1134, name: "\u5947\u5E7B\u5E7C\u87B3\u8782", face: 1134, attr: "2", job: "1", rare: 1, nskill: 101134, uskill: 201134, maxLvl: 100, evo: "0-1134#20-1135#50-1136" },
    { id: 1135, name: "\u5947\u5E7B\u70C8\u87B3\u8782", face: 1135, attr: "2", job: "1", rare: 1, nskill: 101135, uskill: 201135, maxLvl: 100, evo: "0-1134#20-1135#50-1136" },
    { id: 1136, name: "\u5947\u5E7B\u5723\u87B3\u8782", face: 1136, attr: "2", job: "1", rare: 1, nskill: 101136, uskill: 201136, maxLvl: 100, evo: "0-1134#20-1135#50-1136" },
    { id: 1137, name: "\u7266\u725B\u5927\u914B\u957F", face: 1137, attr: "7", job: "6", rare: 1, nskill: 101137, uskill: 201137, maxLvl: 100, evo: "0-1137#20-1137#50-1137" },
    { id: 1138, name: "\u6696\u6D0B\u6D0B", face: 1138, attr: "15", job: "5", rare: 1, nskill: 101138, uskill: 201138, maxLvl: 100, evo: "0-1138#20-1138#50-1138" },
    { id: 1139, name: "\u772F\u773C\u91CE\u732A\u732A", face: 1139, attr: "7", job: "6", rare: 1, nskill: 101139, uskill: 201139, maxLvl: 100, evo: "0-1139#20-1139#50-1139" },
    { id: 1140, name: "\u5446\u5446\u53CC\u622A\u9F99", face: 1140, attr: "19", job: "1", rare: 1, nskill: 101140, uskill: 201140, maxLvl: 100, evo: "0-1140#20-1140#50-1140" },
    { id: 1141, name: "\u5C16\u53EB\u70B8\u5F39\u9E21", face: 1141, attr: "5", job: "3", rare: 1, nskill: 101141, uskill: 201141, maxLvl: 100, evo: "0-1141#20-1141#50-1141" },
    { id: 1142, name: "\u6124\u6012\u6218\u6597\u9E21", face: 1142, attr: "4", job: "3", rare: 1, nskill: 101142, uskill: 201142, maxLvl: 100, evo: "0-1142#20-1142#50-1142" },
    { id: 1143, name: "\u70ED\u8840\u706B\u7BAD\u9E21", face: 1143, attr: "12", job: "3", rare: 1, nskill: 101143, uskill: 201143, maxLvl: 100, evo: "0-1143#20-1143#50-1143" },
    { id: 1144, name: "\u8FDC\u53E4\u963F\u4FEE", face: 1144, attr: "18", job: "1", rare: 1, nskill: 101144, uskill: 201144, maxLvl: 100, evo: "0-1144#20-1144#50-1144" },
    { id: 1145, name: "\u8FDC\u53E4\u5C0F\u8BFA", face: 1145, attr: "16", job: "2", rare: 1, nskill: 101145, uskill: 201145, maxLvl: 100, evo: "0-1145#20-1145#50-1145" },
    { id: 1146, name: "\u82CD\u6D77\u5C0F\u9F99", face: 1146, attr: "3", job: "2", rare: 1, nskill: 101146, uskill: 201146, maxLvl: 100, evo: "0-1146#30-1147#50-1147" },
    { id: 1147, name: "\u82CD\u6D77\u817E\u9F99", face: 1147, attr: "3", job: "2", rare: 1, nskill: 101147, uskill: 201147, maxLvl: 100, evo: "0-1146#30-1147#50-1147" },
    { id: 1148, name: "\u5C0F\u7A7A", face: 1148, attr: "10", job: "7", rare: 3, nskill: 101148, uskill: 201148, maxLvl: 100, evo: "0-1148#30-1148#50-1148" },
    { id: 1149, name: "\u7A7A\u7687", face: 1149, attr: "10", job: "7", rare: 3, nskill: 101149, uskill: 201149, maxLvl: 100, evo: "0-1149#30-1149#50-1149" },
    { id: 1150, name: "\u4E00\u9636\u9752\u9E9F\u517D", face: 1150, attr: "5", job: "2", rare: 3, nskill: 101150, uskill: 201150, maxLvl: 100, evo: "0-1150#30-1150#50-1150" },
    { id: 1151, name: "\u4E8C\u9636\u9752\u9E9F\u517D", face: 1151, attr: "5", job: "2", rare: 3, nskill: 101151, uskill: 201151, maxLvl: 100, evo: "0-1151#30-1151#50-1151" },
    { id: 1152, name: "\u4E09\u9636\u9752\u9E9F\u517D", face: 1152, attr: "5", job: "2", rare: 3, nskill: 101152, uskill: 201152, maxLvl: 100, evo: "0-1152#30-1152#50-1152" },
    { id: 1153, name: "\u56DB\u9636\u9752\u9E9F\u517D", face: 1153, attr: "5", job: "2", rare: 3, nskill: 101153, uskill: 201153, maxLvl: 100, evo: "0-1153#30-1153#50-1153" },
    { id: 1154, name: "\u4E94\u9636\u9752\u9E9F\u517D", face: 1154, attr: "5", job: "2", rare: 3, nskill: 101154, uskill: 201154, maxLvl: 100, evo: "0-1154#30-1154#50-1154" },
    { id: 1155, name: "\u6EE1\u9636\u9752\u9E9F\u517D", face: 1155, attr: "5", job: "2", rare: 3, nskill: 101155, uskill: 201155, maxLvl: 100, evo: "0-1155#30-1155#50-1155" },
    { id: 1156, name: "\u5E0C\u671B\u4E4B\u5FC3", face: 1156, attr: "11", job: "2", rare: 1, nskill: 101156, uskill: 201156, maxLvl: 100, evo: "0-1156#30-1156#50-1156" },
    { id: 1157, name: "\u5E0C\u671B\u6218\u5FC3", face: 1157, attr: "11", job: "2", rare: 1, nskill: 101157, uskill: 201157, maxLvl: 100, evo: "0-1157#30-1157#50-1157" },
    { id: 1159, name: "\u6697\u51A5\u98DE\u9F99", face: 1159, attr: "8", job: "7", rare: 3, nskill: 101159, uskill: 201159, maxLvl: 100, evo: "0-1159#30-1159#50-1159" },
    { id: 1160, name: "\u5149\u7FBD\u98DE\u9E70", face: 1160, attr: "11", job: "8", rare: 3, nskill: 101160, uskill: 201160, maxLvl: 100, evo: "0-1160#30-1160#50-1160" },
    { id: 1161, name: "\u9B54\xB7\u4FEE\u5C14", face: 1161, attr: "18", job: "1", rare: 4, nskill: 101161, uskill: 201161, maxLvl: 100, evo: "0-1161#20-1161#50-1161" },
    { id: 1162, name: "\u4E00\u9636\u94F6\u89D2", face: 1162, attr: "5", job: "6", rare: 3, nskill: 101162, uskill: 201162, maxLvl: 100, evo: "0-1162#20-1162#50-1162" },
    { id: 1163, name: "\u4E8C\u9636\u94F6\u89D2", face: 1163, attr: "5", job: "6", rare: 3, nskill: 101163, uskill: 201163, maxLvl: 100, evo: "0-1163#20-1163#50-1163" },
    { id: 1164, name: "\u4E09\u9636\u94F6\u89D2", face: 1164, attr: "5", job: "6", rare: 3, nskill: 101164, uskill: 201164, maxLvl: 100, evo: "0-1164#20-1164#50-1164" },
    { id: 1165, name: "\u56DB\u9636\u94F6\u89D2", face: 1165, attr: "5", job: "6", rare: 3, nskill: 101165, uskill: 201165, maxLvl: 100, evo: "0-1165#20-1165#50-1165" },
    { id: 1166, name: "\u4E94\u9636\u94F6\u89D2", face: 1166, attr: "5", job: "6", rare: 3, nskill: 101166, uskill: 201166, maxLvl: 100, evo: "0-1166#20-1166#50-1166" },
    { id: 1167, name: "\u6EE1\u9636\u94F6\u89D2", face: 1167, attr: "5", job: "6", rare: 3, nskill: 101167, uskill: 201167, maxLvl: 100, evo: "0-1167#20-1167#50-1167" },
    { id: 1168, name: "\u4E00\u9636\u91D1\u89D2", face: 1168, attr: "6", job: "2", rare: 3, nskill: 101168, uskill: 201168, maxLvl: 100, evo: "0-1168#20-1168#50-1168" },
    { id: 1169, name: "\u4E8C\u9636\u91D1\u89D2", face: 1169, attr: "6", job: "2", rare: 3, nskill: 101169, uskill: 201169, maxLvl: 100, evo: "0-1169#20-1169#50-1169" },
    { id: 1170, name: "\u4E09\u9636\u91D1\u89D2", face: 1170, attr: "6", job: "2", rare: 3, nskill: 101170, uskill: 201170, maxLvl: 100, evo: "0-1170#20-1170#50-1170" },
    { id: 1171, name: "\u56DB\u9636\u91D1\u89D2", face: 1171, attr: "6", job: "2", rare: 3, nskill: 101171, uskill: 201171, maxLvl: 100, evo: "0-1171#20-1171#50-1171" },
    { id: 1172, name: "\u4E94\u9636\u91D1\u89D2", face: 1172, attr: "6", job: "2", rare: 3, nskill: 101172, uskill: 201172, maxLvl: 100, evo: "0-1172#20-1172#50-1172" },
    { id: 1173, name: "\u6EE1\u9636\u91D1\u89D2", face: 1173, attr: "6", job: "2", rare: 3, nskill: 101173, uskill: 201173, maxLvl: 100, evo: "0-1173#20-1173#50-1173" },
    { id: 1174, name: "\u9177\u5C0F\u5B50", face: 1174, attr: "2", job: "1", rare: 1, nskill: 101174, uskill: 201174, maxLvl: 100, evo: "0-1174#30-1175#50-1175" },
    { id: 1175, name: "\u9177\u9177", face: 1175, attr: "2", job: "1", rare: 1, nskill: 101175, uskill: 201175, maxLvl: 100, evo: "0-1174#30-1175#50-1175" },
    { id: 1176, name: "\u5C0F\u6A58\u5B50", face: 1176, attr: "15", job: "4", rare: 1, nskill: 101176, uskill: 201176, maxLvl: 100, evo: "0-1176#30-1177#50-1177" },
    { id: 1177, name: "\u6A58\u5B50\u9171", face: 1177, attr: "15", job: "4", rare: 1, nskill: 101177, uskill: 201177, maxLvl: 100, evo: "0-1176#30-1177#50-1177" },
    { id: 1178, name: "\u4F20\u5947\u771F\u9F99", face: 1178, attr: "9", job: "1", rare: 4, nskill: 101178, uskill: 201178, maxLvl: 100, evo: "0-1178#30-1178#50-1178" },
    { id: 1179, name: "\u9752\u8679\u5C0F\u9A6C", face: 1179, attr: "14", job: "3", rare: 3, nskill: 101179, uskill: 201179, maxLvl: 100, evo: "0-1179#30-1180#50-1180" },
    { id: 1180, name: "\u9752\u8679\u6218\u9A6C", face: 1180, attr: "14", job: "3", rare: 3, nskill: 101180, uskill: 201180, maxLvl: 100, evo: "0-1179#30-1180#50-1180" },
    { id: 1181, name: "\u62FD\u5C0F\u5B50", face: 1181, attr: "4", job: "5", rare: 1, nskill: 101181, uskill: 201181, maxLvl: 100, evo: "0-1181#30-1182#50-1182" },
    { id: 1182, name: "\u62FD\u62FD", face: 1182, attr: "4", job: "5", rare: 1, nskill: 101182, uskill: 201182, maxLvl: 100, evo: "0-1181#30-1182#50-1182" },
    { id: 1183, name: "\u6CA7\u6D77\u9738\u738B", face: 1183, attr: "3", job: "7", rare: 3, nskill: 101183, uskill: 201183, maxLvl: 100, evo: "0-1183#30-1183#50-1183" },
    { id: 1184, name: "\u6D74\u706B\u51E4\u51F0", face: 1184, attr: "4", job: "1", rare: 4, nskill: 101184, uskill: 201184, maxLvl: 100, evo: "0-1184#30-1184#50-1184" },
    { id: 1185, name: "\u62C9\u62C9", face: 1185, attr: "11", job: "1", rare: 3, nskill: 101185, uskill: 201185, maxLvl: 100, evo: "0-1185#30-1185#50-1186" },
    { id: 1186, name: "\u5965\u62C9", face: 1186, attr: "11", job: "1", rare: 3, nskill: 101186, uskill: 201186, maxLvl: 100, evo: "0-1185#30-1185#50-1186" },
    { id: 1187, name: "\u8FDC\u53E4\u963F\u745E", face: 1187, attr: "2", job: "6", rare: 1, nskill: 101187, uskill: 201187, maxLvl: 100, evo: "0-1187#30-1187#50-1187" },
    { id: 1188, name: "\u6E23\u738B\u5B50", face: 1188, attr: "1", job: "5", rare: 1, nskill: 101188, uskill: 201188, maxLvl: 100, evo: "0-1188#30-1188#50-1188" },
    { id: 1189, name: "\u9E21\u817F", face: 1189, attr: "2", job: "1", rare: 1, nskill: 101189, uskill: 201189, maxLvl: 100, evo: "0-1189#30-1189#50-1189" },
    { id: 1190, name: "\u5149\u7FFC\u5927\u5929\u4F7F", face: 1190, attr: "11", job: "7", rare: 4, nskill: 101190, uskill: 201190, maxLvl: 100, evo: "0-1190#30-1190#50-1190" },
    { id: 1191, name: "\u51E4\u51F0\u86CB", face: 1191, attr: "4", job: "1", rare: 1, nskill: 101191, uskill: 201191, maxLvl: 100, evo: "0-1191#30-1191#50-1191" },
    { id: 1192, name: "\u6218\u7FFC\xB7\u788E\u7A7A", face: 1192, attr: "12", job: "3", rare: 4, nskill: 101192, uskill: 201192, maxLvl: 100, evo: "0-1192#30-1192#50-1192" },
    { id: 1193, name: "\u5965\u4E49\xB7\u6D1B\u8428", face: 1193, attr: "7", job: "5", rare: 4, nskill: 101193, uskill: 201193, maxLvl: 100, evo: "0-1193#20-1193#50-1193" },
    { id: 1194, name: "\u5965\u4E49\xB7\u6D1B\u8428", face: 1194, attr: "7", job: "5", rare: 4, nskill: 101194, uskill: 201194, maxLvl: 100, evo: "0-1194#20-1194#50-1194" },
    { id: 1195, name: "\u4E00\u9636\u8D64\u5E74\u517D", face: 1195, attr: "4", job: "2", rare: 3, nskill: 101195, uskill: 201195, maxLvl: 100, evo: "0-1195#20-1195#50-1195" },
    { id: 1196, name: "\u4E8C\u9636\u8D64\u5E74\u517D", face: 1196, attr: "4", job: "2", rare: 3, nskill: 101196, uskill: 201196, maxLvl: 100, evo: "0-1196#20-1196#50-1196" },
    { id: 1197, name: "\u4E09\u9636\u8D64\u5E74\u517D", face: 1197, attr: "4", job: "2", rare: 3, nskill: 101197, uskill: 201197, maxLvl: 100, evo: "0-1197#20-1197#50-1197" },
    { id: 1198, name: "\u56DB\u9636\u8D64\u5E74\u517D", face: 1198, attr: "4", job: "2", rare: 3, nskill: 101198, uskill: 201198, maxLvl: 100, evo: "0-1198#20-1198#50-1198" },
    { id: 1199, name: "\u4E94\u9636\u8D64\u5E74\u517D", face: 1199, attr: "4", job: "2", rare: 3, nskill: 101199, uskill: 201199, maxLvl: 100, evo: "0-1199#20-1199#50-1199" },
    { id: 1200, name: "\u6EE1\u9636\u8D64\u5E74\u517D", face: 1200, attr: "4", job: "2", rare: 3, nskill: 101200, uskill: 201200, maxLvl: 100, evo: "0-1200#20-1200#50-1200" },
    { id: 1201, name: "\u5C0F\u5706\u5706", face: 1201, attr: "15", job: "4", rare: 1, nskill: 101201, uskill: 201201, maxLvl: 100, evo: "0-1201#30-1202#50-1202" },
    { id: 1202, name: "\u77EE\u5706\u5706", face: 1202, attr: "15", job: "4", rare: 1, nskill: 101202, uskill: 201202, maxLvl: 100, evo: "0-1201#30-1202#50-1202" },
    { id: 1203, name: "Lucky", face: 1203, attr: "11", job: "1", rare: 3, nskill: 101203, uskill: 201203, maxLvl: 100, evo: "0-1203#20-1203#50-1203" },
    { id: 1204, name: "\u9707\u5730\u5DE8\u5CA9", face: 1204, attr: "7", job: "5", rare: 3, nskill: 101204, uskill: 201204, maxLvl: 100, evo: "0-1204#20-1204#50-1204" },
    { id: 1205, name: "\u661F\u6C89\u5DE8\u5CA9", face: 1205, attr: "7", job: "5", rare: 3, nskill: 101205, uskill: 201205, maxLvl: 100, evo: "0-1205#20-1205#50-1205" },
    { id: 1206, name: "\u5929\u5D29\u5DE8\u5CA9", face: 1206, attr: "7", job: "5", rare: 3, nskill: 101206, uskill: 201206, maxLvl: 100, evo: "0-1206#20-1206#50-1206" },
    { id: 1207, name: "\u591C\u6708\u9F99\u738B", face: 1207, attr: "8", job: "8", rare: 4, nskill: 101207, uskill: 201207, maxLvl: 100, evo: "0-1207#20-1207#50-1207" },
    { id: 1208, name: "\u7206\u708E\u89D2\u9F99", face: 1208, attr: "4", job: "1", rare: 1, nskill: 101208, uskill: 201208, maxLvl: 100, evo: "0-1208#20-1208#50-1208" },
    { id: 1209, name: "\u602A\u602A\u5927\u4EBA", face: 1209, attr: "8", job: "1", rare: 1, nskill: 101209, uskill: 201209, maxLvl: 100, evo: "0-1209#20-1209#50-1209" },
    { id: 1210, name: "\u6B63\u4E49\u5C0F\u523A\u732C", face: 1210, attr: "6", job: "1", rare: 1, nskill: 101210, uskill: 201210, maxLvl: 100, evo: "0-1210#20-1210#50-1210" },
    { id: 1211, name: "\u4E00\u9636\u7C73\u6DC7\u6DCB", face: 1211, attr: "15", job: "2", rare: 1, nskill: 101211, uskill: 201211, maxLvl: 100, evo: "0-1211#20-1211#50-1211" },
    { id: 1212, name: "\u4E8C\u9636\u7C73\u6DC7\u6DCB", face: 1212, attr: "15", job: "2", rare: 1, nskill: 101212, uskill: 201212, maxLvl: 100, evo: "0-1212#20-1212#50-1212" },
    { id: 1213, name: "\u4E09\u9636\u7C73\u6DC7\u6DCB", face: 1213, attr: "15", job: "2", rare: 1, nskill: 101213, uskill: 201213, maxLvl: 100, evo: "0-1213#20-1213#50-1213" },
    { id: 1214, name: "\u56DB\u9636\u7C73\u6DC7\u6DCB", face: 1214, attr: "15", job: "2", rare: 1, nskill: 101214, uskill: 201214, maxLvl: 100, evo: "0-1214#20-1214#50-1214" },
    { id: 1215, name: "\u4E94\u9636\u7C73\u6DC7\u6DCB", face: 1215, attr: "15", job: "2", rare: 1, nskill: 101215, uskill: 201215, maxLvl: 100, evo: "0-1215#20-1215#50-1215" },
    { id: 1216, name: "\u516D\u9636\u7C73\u6DC7\u6DCB", face: 1216, attr: "15", job: "2", rare: 1, nskill: 101216, uskill: 201216, maxLvl: 100, evo: "0-1216#20-1216#50-1216" },
    { id: 1217, name: "\u4E03\u9636\u7C73\u6DC7\u6DCB", face: 1217, attr: "15", job: "2", rare: 1, nskill: 101217, uskill: 201217, maxLvl: 100, evo: "0-1217#20-1217#50-1217" },
    { id: 1218, name: "\u516B\u9636\u7C73\u6DC7\u6DCB", face: 1218, attr: "15", job: "2", rare: 1, nskill: 101218, uskill: 201218, maxLvl: 100, evo: "0-1218#20-1218#50-1218" },
    { id: 1219, name: "\u6EE1\u9636\u7C73\u6DC7\u6DCB", face: 1219, attr: "15", job: "2", rare: 3, nskill: 101219, uskill: 201219, maxLvl: 100, evo: "0-1219#20-1219#50-1219" },
    { id: 1220, name: "\u8FDC\u53E4\u5C0F\u5929", face: 1220, attr: "11", job: "3", rare: 1, nskill: 101220, uskill: 201220, maxLvl: 100, evo: "0-1220#20-1220#50-1220" },
    { id: 1221, name: "\u8FDC\u53E4\u5C0F\u708E", face: 1221, attr: "20", job: "5", rare: 1, nskill: 101221, uskill: 201221, maxLvl: 100, evo: "0-1221#20-1221#50-1221" },
    { id: 1222, name: "\u5BC2\u5BDE\u83AB\u6BD4\u718A", face: 1222, attr: "14", job: "2", rare: 1, nskill: 101222, uskill: 201222, maxLvl: 100, evo: "0-1222#20-1222#50-1222" },
    { id: 1223, name: "\u8FDC\u53E4\u51B0\u51BB\u517D", face: 1223, attr: "10", job: "5", rare: 1, nskill: 101223, uskill: 201223, maxLvl: 100, evo: "0-1223#20-1223#50-1223" },
    { id: 1224, name: "\u91CE\u751F\u5C0F\u6CF0\u683C", face: 1224, attr: "17", job: "1", rare: 1, nskill: 101224, uskill: 201224, maxLvl: 100, evo: "0-1224#20-1224#50-1224" },
    { id: 1225, name: "\u8FDC\u53E4\u514B\u65AF", face: 1225, attr: "3", job: "3", rare: 1, nskill: 101225, uskill: 201225, maxLvl: 100, evo: "0-1225#20-1225#50-1225" },
    { id: 1226, name: "\u8FDC\u53E4\u840C\u4F01\u9E45", face: 1226, attr: "13", job: "1", rare: 1, nskill: 101226, uskill: 201226, maxLvl: 100, evo: "0-1226#20-1226#50-1226" },
    { id: 1227, name: "\u5C0F\u5E7B", face: 1227, attr: "17", job: "5", rare: 3, nskill: 101227, uskill: 201227, maxLvl: 100, evo: "0-1227#20-1227#50-1227" },
    { id: 1228, name: "\u5E7B\u7687", face: 1228, attr: "17", job: "5", rare: 3, nskill: 101228, uskill: 201228, maxLvl: 100, evo: "0-1228#20-1228#50-1228" },
    { id: 1229, name: "\u6597\u6218\xB7\u6B66\u795E", face: 1229, attr: "14", job: "6", rare: 4, nskill: 101229, uskill: 201229, maxLvl: 100, evo: "0-1229#20-1229#50-1229" },
    { id: 1230, name: "\u5E7B\u7075\u5C0F\u72FC", face: 1230, attr: "3", job: "1", rare: 3, nskill: 101230, uskill: 201230, maxLvl: 100, evo: "0-1230#30-1231#50-1231" },
    { id: 1231, name: "\u5E7B\u7075\u5929\u72FC", face: 1231, attr: "3", job: "1", rare: 3, nskill: 101231, uskill: 201231, maxLvl: 100, evo: "0-1230#30-1231#50-1231" },
    { id: 1232, name: "\u9B54\u5200\u72C2\u6218\u58EB", face: 1232, attr: "8", job: "7", rare: 3, nskill: 101232, uskill: 201232, maxLvl: 100, evo: "0-1232#30-1232#50-1232" },
    { id: 1233, name: "\u795E\u706B\u5E7B\u7687", face: 1233, attr: "23", job: "5", rare: 4, nskill: 101233, uskill: 201233, maxLvl: 100, evo: "0-1233#30-1233#50-1233" },
    { id: 1234, name: "\u7D2B\u7130\u5929\u72FC", face: 1234, attr: "23", job: "1", rare: 4, nskill: 101234, uskill: 201234, maxLvl: 100, evo: "0-1234#30-1234#50-1234" },
    { id: 1235, name: "\u8FDC\u53E4\u5C0F\u5E7B", face: 1235, attr: "17", job: "5", rare: 1, nskill: 101235, uskill: 201235, maxLvl: 100, evo: "0-1235#30-1235#50-1235" },
    { id: 1236, name: "\u5143\u7D20\u4F7F", face: 1236, attr: "17", job: "2", rare: 3, nskill: 101236, uskill: 201236, maxLvl: 100, evo: "0-1236#30-1237#50-1237" },
    { id: 1237, name: "\u5143\u7D20\u6CD5\u5E08", face: 1237, attr: "17", job: "2", rare: 3, nskill: 101237, uskill: 201237, maxLvl: 100, evo: "0-1236#30-1237#50-1237" },
    { id: 1238, name: "\u5C0F\u58D5", face: 1238, attr: "11", job: "2", rare: 1, nskill: 101238, uskill: 201238, maxLvl: 100, evo: "0-1238#30-1239#50-1239" },
    { id: 1239, name: "\u58D5", face: 1239, attr: "11", job: "2", rare: 1, nskill: 101239, uskill: 201239, maxLvl: 100, evo: "0-1238#30-1239#50-1239" },
    { id: 1240, name: "\u591C\u9B54\u4E4B\u5B50", face: 1240, attr: "18", job: "1", rare: 3, nskill: 101240, uskill: 201240, maxLvl: 100, evo: "0-1240#30-1240#50-1240" },
    { id: 1241, name: "\u9B54\u715E\u591C\u9B54", face: 1241, attr: "24", job: "1", rare: 4, nskill: 101241, uskill: 201241, maxLvl: 100, evo: "0-1241#30-1241#50-1241" },
    { id: 1242, name: "\u5723\u5149\u5927\u6CD5\u5E08", face: 1242, attr: "25", job: "2", rare: 4, nskill: 101242, uskill: 201242, maxLvl: 100, evo: "0-1242#30-1242#50-1242" },
    { id: 1243, name: "\u6CF0\u5766\u6492\u53E4\u7279", face: 1243, attr: "21", job: "6", rare: 4, nskill: 101243, uskill: 201243, maxLvl: 100, evo: "0-1243#30-1243#50-1243" },
    { id: 1244, name: "\u6DF1\u6D77\u84DD\u6CE2\u8482", face: 1244, attr: "22", job: "3", rare: 4, nskill: 101244, uskill: 201244, maxLvl: 100, evo: "0-1244#30-1244#50-1244" },
    { id: 1245, name: "\u8FDC\u53E4\u5C0F\u67EF\u5317", face: 1245, attr: "2", job: "4", rare: 1, nskill: 101245, uskill: 201245, maxLvl: 100, evo: "0-1245#30-1245#50-1245" },
    { id: 1246, name: "\u661F\u9F99\u738B", face: 1246, attr: "9", job: "2", rare: 4, nskill: 101246, uskill: 201246, maxLvl: 100, evo: "0-1246#30-1246#50-1246" },
    { id: 1247, name: "\u6012\u708E\u5409\u65AF", face: 1247, attr: "23", job: "5", rare: 4, nskill: 101247, uskill: 201247, maxLvl: 100, evo: "0-1247#30-1247#50-1247" },
    { id: 1248, name: "\u70BD\u795E\u5175", face: 1248, attr: "4", job: "1", rare: 3, nskill: 101248, uskill: 201248, maxLvl: 100, evo: "0-1248#30-1248#50-1248" },
    { id: 1249, name: "\u70BD\u795E\u4F7F", face: 1249, attr: "23", job: "1", rare: 4, nskill: 101249, uskill: 201249, maxLvl: 100, evo: "0-1249#30-1249#50-1249" },
    { id: 1250, name: "\u8FDC\u53E4\u5C0F\u754C", face: 1250, attr: "11", job: "2", rare: 1, nskill: 101250, uskill: 201250, maxLvl: 100, evo: "0-1250#30-1250#50-1250" },
    { id: 1251, name: "\u8089\u76FE\u4E4B\u5251", face: 1251, attr: "4", job: "6", rare: 1, nskill: 101251, uskill: 201251, maxLvl: 100, evo: "0-1251#30-1251#50-1251" },
    { id: 1252, name: "\u5229\u722A\u4E4B\u5251", face: 1252, attr: "4", job: "1", rare: 1, nskill: 101252, uskill: 201252, maxLvl: 100, evo: "0-1252#30-1252#50-1252" },
    { id: 1253, name: "\u82F1\u96C4\u4E4B\u76D4", face: 1253, attr: "4", job: "7", rare: 1, nskill: 101253, uskill: 201253, maxLvl: 100, evo: "0-1253#30-1253#50-1253" },
    { id: 1254, name: "\u9B54\u6CD5\u4E4B\u76D4", face: 1254, attr: "4", job: "2", rare: 1, nskill: 101254, uskill: 201254, maxLvl: 100, evo: "0-1254#30-1254#50-1254" },
    { id: 1255, name: "\u9F99\u738B\u77F3", face: 1255, attr: "9", job: "5", rare: 1, nskill: 101255, uskill: 201255, maxLvl: 100, evo: "0-1255#30-1255#50-1255" },
    { id: 1256, name: "\u795E\u6C34\u7A7A\u7687", face: 1256, attr: "22", job: "7", rare: 4, nskill: 101256, uskill: 201256, maxLvl: 100, evo: "0-1256#30-1256#50-1256" },
    { id: 1257, name: "\u8D64\u706B\u7075\u517D", face: 1257, attr: "4", job: "2", rare: 3, nskill: 101257, uskill: 201257, maxLvl: 100, evo: "0-1257#30-1257#50-1257" },
    { id: 1258, name: "\u708E\u9633\u5723\u517D", face: 1258, attr: "23", job: "2", rare: 4, nskill: 101258, uskill: 201258, maxLvl: 100, evo: "0-1258#30-1258#50-1258" },
    { id: 1259, name: "\u5149\u795E\u5175", face: 1259, attr: "11", job: "1", rare: 3, nskill: 101259, uskill: 201259, maxLvl: 100, evo: "0-1259#30-1259#50-1259" },
    { id: 1260, name: "\u5149\u795E\u4F7F", face: 1260, attr: "25", job: "1", rare: 4, nskill: 101260, uskill: 201260, maxLvl: 100, evo: "0-1260#30-1260#50-1260" },
    { id: 1261, name: "\u8FDC\u53E4\u5C0F\u7A7A", face: 1261, attr: "10", job: "5", rare: 1, nskill: 101261, uskill: 201261, maxLvl: 100, evo: "0-1261#30-1261#50-1261" },
    { id: 1262, name: "\u795E\u5149\u4E4B\u5251", face: 1262, attr: "25", job: "1", rare: 3, nskill: 101262, uskill: 201262, maxLvl: 100, evo: "0-1262#30-1262#50-1262" },
    { id: 1263, name: "\u5723\u77F3", face: 1263, attr: "25", job: "6", rare: 3, nskill: 101263, uskill: 201263, maxLvl: 100, evo: "0-1263#30-1263#50-1263" },
    { id: 1264, name: "\u8089\u76FE\u5C01\u5370\u77F3", face: 1264, attr: "24", job: "6", rare: 3, nskill: 101264, uskill: 201264, maxLvl: 100, evo: "0-1264#30-1264#50-1264" },
    { id: 1265, name: "\u5229\u722A\u5C01\u5370\u77F3", face: 1265, attr: "24", job: "1", rare: 3, nskill: 101265, uskill: 201265, maxLvl: 100, evo: "0-1265#30-1265#50-1265" },
    { id: 1266, name: "\u9B54\u6CD5\u5C01\u5370\u77F3", face: 1266, attr: "24", job: "2", rare: 3, nskill: 101266, uskill: 201266, maxLvl: 100, evo: "0-1266#30-1266#50-1266" },
    { id: 1267, name: "\u5C04\u51FB\u5C01\u5370\u77F3", face: 1267, attr: "24", job: "3", rare: 3, nskill: 101267, uskill: 201267, maxLvl: 100, evo: "0-1267#30-1267#50-1267" },
    { id: 1268, name: "\u5E73\u8861\u5C01\u5370\u77F3", face: 1268, attr: "24", job: "5", rare: 3, nskill: 101268, uskill: 201268, maxLvl: 100, evo: "0-1268#30-1268#50-1268" },
    { id: 1269, name: "\u82F1\u96C4\u5C01\u5370\u77F3", face: 1269, attr: "24", job: "7", rare: 3, nskill: 101269, uskill: 201269, maxLvl: 100, evo: "0-1269#30-1269#50-1269" },
    { id: 1270, name: "\u6CBB\u7597\u5C01\u5370\u77F3", face: 1270, attr: "24", job: "4", rare: 3, nskill: 101270, uskill: 201270, maxLvl: 100, evo: "0-1270#30-1270#50-1270" },
    { id: 1271, name: "\u82F1\u96C4\u9F99\u708E", face: 1271, attr: "23", job: "7", rare: 4, nskill: 101271, uskill: 201271, maxLvl: 100, evo: "0-1271#30-1271#50-1271" },
    { id: 1272, name: "\u767D\u864E", face: 1272, attr: "5", job: "1", rare: 4, nskill: 101272, uskill: 201272, maxLvl: 100, evo: "0-1272#30-1272#50-1272" },
    { id: 1273, name: "\u5929\u51B0\u795E\u864E", face: 1273, attr: "22", job: "1", rare: 4, nskill: 101273, uskill: 201273, maxLvl: 100, evo: "0-1273#30-1273#50-1273" },
    { id: 1274, name: "\u9B3C\u5F71\u5343\u9E1F", face: 1274, attr: "24", job: "1", rare: 4, nskill: 101274, uskill: 201274, maxLvl: 100, evo: "0-1274#30-1274#50-1274" },
    { id: 1275, name: "\u767D\u864E\u4E4B\u722A", face: 1275, attr: "22", job: "1", rare: 1, nskill: 101275, uskill: 201275, maxLvl: 100, evo: "0-1275#30-1275#50-1275" },
    { id: 1276, name: "\u767D\u864E\u4E4B\u7FFC", face: 1276, attr: "22", job: "1", rare: 1, nskill: 101276, uskill: 201276, maxLvl: 100, evo: "0-1276#30-1276#50-1276" },
    { id: 1277, name: "\u5143\u7687", face: 1277, attr: "11", job: "6", rare: 3, nskill: 101277, uskill: 201277, maxLvl: 100, evo: "0-1277#30-1277#50-1277" },
    { id: 1278, name: "\u795E\u5149\u5143\u7687", face: 1278, attr: "25", job: "6", rare: 4, nskill: 101278, uskill: 201278, maxLvl: 100, evo: "0-1278#30-1278#50-1278" },
    { id: 1279, name: "\u8FDC\u53E4\u5C0F\u5143", face: 1279, attr: "11", job: "6", rare: 1, nskill: 101279, uskill: 201279, maxLvl: 100, evo: "0-1279#30-1279#50-1279" },
    { id: 1280, name: "\u6BD2\u9B42\u7075\u5B9D", face: 1280, attr: "24", job: "2", rare: 4, nskill: 101280, uskill: 201280, maxLvl: 100, evo: "0-1280#30-1280#50-1280" },
    { id: 1281, name: "\u6C49\u5B57\u82F1\u96C4", face: 1281, attr: "4", job: "5", rare: 3, nskill: 101281, uskill: 201281, maxLvl: 100, evo: "0-1281#30-1281#50-1281" },
    { id: 1282, name: "\u5723\u5149\u4E4B\u76FE", face: 1282, attr: "11", job: "13", rare: 3, nskill: 101282, uskill: 201282, maxLvl: 100, evo: "0-1282#30-1282#50-1282" },
    { id: 1283, name: "\u5723\u5149\u7ED3\u6676", face: 1283, attr: "11", job: "13", rare: 3, nskill: 101283, uskill: 201283, maxLvl: 100, evo: "0-1283#30-1283#50-1283" },
    { id: 1284, name: "\u5C0F\u5143", face: 1284, attr: "11", job: "6", rare: 1, nskill: 101284, uskill: 201284, maxLvl: 100, evo: "0-1284#30-1284#50-1284" },
    { id: 1285, name: "\u661F\u795E\u6708", face: 1285, attr: "11", job: "7", rare: 4, nskill: 101285, uskill: 201285, maxLvl: 100, evo: "0-1285#30-1285#50-1285" },
    { id: 1286, name: "\u5BD2\u51B0\u6218\u9A91", face: 1286, attr: "22", job: "5", rare: 4, nskill: 101286, uskill: 201286, maxLvl: 100, evo: "0-1286#30-1286#50-1286" },
    { id: 1287, name: "Lucky\u5927\u5E1D", face: 1287, attr: "22", job: "1", rare: 4, nskill: 101287, uskill: 201287, maxLvl: 100, evo: "0-1287#30-1287#50-1287" },
    { id: 1288, name: "\u7FFC\u795E\u5175", face: 1288, attr: "2", job: "3", rare: 3, nskill: 101288, uskill: 201288, maxLvl: 100, evo: "0-1288#30-1288#50-1288" },
    { id: 1289, name: "\u7FFC\u795E\u4F7F", face: 1289, attr: "21", job: "3", rare: 4, nskill: 101289, uskill: 201289, maxLvl: 100, evo: "0-1289#30-1289#50-1289" },
    { id: 1290, name: "\u6728\u6728", face: 1290, attr: "16", job: "2", rare: 1, nskill: 101290, uskill: 201290, maxLvl: 100, evo: "0-1290#30-1290#50-1290" },
    { id: 1291, name: "\u6700\u5F3A\u5927\u8111", face: 1291, attr: "3", job: "2", rare: 3, nskill: 101291, uskill: 201291, maxLvl: 100, evo: "0-1291#30-1291#50-1291" },
    { id: 1292, name: "\u751F\u547D\u5B88\u62A4\u8005", face: 1292, attr: "3", job: "5", rare: 3, nskill: 101292, uskill: 201292, maxLvl: 100, evo: "0-1292#30-1292#50-1292" },
    { id: 1293, name: "\u66B4\u51FB\u5B88\u62A4\u8005", face: 1293, attr: "3", job: "5", rare: 3, nskill: 101293, uskill: 201293, maxLvl: 100, evo: "0-1293#30-1293#50-1293" },
    { id: 1294, name: "\u95EA\u907F\u5B88\u62A4\u8005", face: 1294, attr: "3", job: "5", rare: 3, nskill: 101294, uskill: 201294, maxLvl: 100, evo: "0-1294#30-1294#50-1294" },
    { id: 1295, name: "\u6C14\u52BF\u5B88\u62A4\u8005", face: 1295, attr: "3", job: "5", rare: 3, nskill: 101295, uskill: 201295, maxLvl: 100, evo: "0-1295#30-1295#50-1295" },
    { id: 1296, name: "\u82F1\u96C4\u5E1D\u91CA\u5929", face: 1296, attr: "22", job: "7", rare: 4, nskill: 101296, uskill: 201296, maxLvl: 100, evo: "0-1296#30-1296#50-1296" },
    { id: 1297, name: "\u6D77\u795E\u5175", face: 1297, attr: "3", job: "6", rare: 3, nskill: 101297, uskill: 201297, maxLvl: 100, evo: "0-1297#30-1297#50-1297" },
    { id: 1298, name: "\u6D77\u795E\u4F7F", face: 1298, attr: "22", job: "6", rare: 4, nskill: 101298, uskill: 201298, maxLvl: 100, evo: "0-1298#30-1298#50-1298" },
    { id: 1299, name: "\u7384\u6C34\u7075\u517D", face: 1299, attr: "3", job: "1", rare: 3, nskill: 101299, uskill: 201299, maxLvl: 100, evo: "0-1299#30-1299#50-1299" },
    { id: 1300, name: "\u6012\u6D77\u5723\u517D", face: 1300, attr: "22", job: "1", rare: 4, nskill: 101300, uskill: 201300, maxLvl: 100, evo: "0-1300#30-1300#50-1300" },
    { id: 1301, name: "\u6728\u6728\xB7\u5915", face: 1301, attr: "16", job: "2", rare: 3, nskill: 101301, uskill: 201301, maxLvl: 100, evo: "0-1301#30-1301#50-1301" },
    { id: 1302, name: "\u5468\u5E74\u660E\u661F\u68A6", face: 1302, attr: "25", job: "2", rare: 4, nskill: 101302, uskill: 201302, maxLvl: 100, evo: "0-1302#30-1302#50-1302" },
    { id: 1303, name: "\u8FDC\u53E4\u5C0F\u91D1\u9F99", face: 1303, attr: "9", job: "6", rare: 1, nskill: 101303, uskill: 201303, maxLvl: 100, evo: "0-1303#30-1303#50-1303" },
    { id: 1304, name: "\u9B54\u6E0A\u5F71\u738B", face: 1304, attr: "24", job: "2", rare: 4, nskill: 101304, uskill: 201304, maxLvl: 100, evo: "0-1304#30-1304#50-1304" },
    { id: 1305, name: "\u7075\u52A8\u6C34\u7CBE\u7075", face: 1305, attr: "3", job: "5", rare: 3, nskill: 101305, uskill: 201305, maxLvl: 100, evo: "0-1305#30-1305#50-1305" },
    { id: 1306, name: "\u5B88\u62A4\u6C34\u7CBE\u7075", face: 1306, attr: "3", job: "5", rare: 3, nskill: 101306, uskill: 201306, maxLvl: 100, evo: "0-1306#30-1306#50-1306" },
    { id: 1307, name: "\u5723\xB7\u5E1D\u91CA\u5929", face: 1307, attr: "11", job: "3", rare: 4, nskill: 101307, uskill: 201307, maxLvl: 100, evo: "0-1307#30-1307#50-1307" },
    { id: 1308, name: "\u82CD\u7A79\u5723\u738B\xB7\u5E1D\u91CA\u5929", face: 1308, attr: "22", job: "3", rare: 4, nskill: 101308, uskill: 201308, maxLvl: 100, evo: "0-1308#30-1308#50-1308" },
    { id: 1309, name: "\u840C\u8BFA\u8BFA", face: 1309, attr: "16", job: "2", rare: 1, nskill: 101309, uskill: 201309, maxLvl: 100, evo: "0-1309#30-1309#50-1309" },
    { id: 1310, name: "\u9177\u5C0F\u4FEE", face: 1310, attr: "18", job: "1", rare: 1, nskill: 101310, uskill: 201310, maxLvl: 100, evo: "0-1310#30-1310#50-1310" },
    { id: 1311, name: "\u725B\u6D25\u8BCD\u9738", face: 1311, attr: "2", job: "1", rare: 3, nskill: 101311, uskill: 201311, maxLvl: 100, evo: "0-1311#30-1311#50-1311" },
    { id: 1312, name: "\u88C1\u51B3\u8005X", face: 1312, attr: "25", job: "2", rare: 4, nskill: 101312, uskill: 201312, maxLvl: 100, evo: "0-1312#30-1312#50-1312" },
    { id: 1313, name: "\u7384\u6B66", face: 1313, attr: "2", job: "6", rare: 4, nskill: 101313, uskill: 201313, maxLvl: 100, evo: "0-1313#30-1313#50-1313" },
    { id: 1314, name: "\u771F\u5143\u7384\u6B66", face: 1314, attr: "21", job: "6", rare: 4, nskill: 101314, uskill: 201314, maxLvl: 100, evo: "0-1314#30-1314#50-1314" },
    { id: 1315, name: "\u5F71\u795E\u5175", face: 1315, attr: "8", job: "5", rare: 3, nskill: 101315, uskill: 201315, maxLvl: 100, evo: "0-1315#30-1315#50-1315" },
    { id: 1316, name: "\u5F71\u795E\u4F7F", face: 1316, attr: "24", job: "5", rare: 4, nskill: 101316, uskill: 201316, maxLvl: 100, evo: "0-1316#30-1316#50-1316" },
    { id: 1317, name: "\u82F1\u96C4\u963F\u745E\u65AF", face: 1317, attr: "21", job: "7", rare: 4, nskill: 101317, uskill: 201317, maxLvl: 100, evo: "0-1317#30-1317#50-1317" },
    { id: 1318, name: "\u80CC\u9C7C\u5C0F\u9ED1", face: 1318, attr: "1", job: "1", rare: 1, nskill: 101318, uskill: 201318, maxLvl: 100, evo: "0-1318#30-1319#50-1319" },
    { id: 1319, name: "\u80CC\u9C7C\u732B", face: 1319, attr: "1", job: "1", rare: 1, nskill: 101319, uskill: 201319, maxLvl: 100, evo: "0-1318#30-1319#50-1319" },
    { id: 1320, name: "\u6655\u6655\u9C7C", face: 1320, attr: "1", job: "1", rare: 1, nskill: 101320, uskill: 201320, maxLvl: 100, evo: "0-1320#30-1320#50-1320" },
    { id: 1321, name: "\u8D85\u68D2\u82F1\u8C6A", face: 1321, attr: "11", job: "6", rare: 3, nskill: 101321, uskill: 201321, maxLvl: 100, evo: "0-1321#30-1321#50-1321" },
    { id: 1322, name: "\u4EC1\u5FB7\u541B\u738B", face: 1322, attr: "3", job: "7", rare: 4, nskill: 101322, uskill: 201322, maxLvl: 100, evo: "0-1322#30-1322#50-1322" },
    { id: 1323, name: "\u4EC1\u5FB7\u5E1D\u738B", face: 1323, attr: "22", job: "7", rare: 4, nskill: 101323, uskill: 201323, maxLvl: 100, evo: "0-1323#30-1323#50-1323" },
    { id: 1324, name: "\u7CBE\u5FE0\u6B66\u5C06", face: 1324, attr: "2", job: "7", rare: 3, nskill: 101324, uskill: 201324, maxLvl: 100, evo: "0-1324#30-1324#50-1324" },
    { id: 1325, name: "\u5FE0\u4E49\u6B66\u5723", face: 1325, attr: "21", job: "7", rare: 4, nskill: 101325, uskill: 201325, maxLvl: 100, evo: "0-1325#30-1325#50-1325" },
    { id: 1326, name: "\u72C2\u66B4\u731B\u5C06", face: 1326, attr: "4", job: "7", rare: 3, nskill: 101326, uskill: 201326, maxLvl: 100, evo: "0-1326#30-1326#50-1326" },
    { id: 1327, name: "\u795E\u52C7\u731B\u5C06", face: 1327, attr: "23", job: "7", rare: 4, nskill: 101327, uskill: 201327, maxLvl: 100, evo: "0-1327#30-1327#50-1327" },
    { id: 1328, name: "\u5C0F\u5175\u4E01", face: 1328, attr: "1", job: "1", rare: 1, nskill: 101328, uskill: 201328, maxLvl: 100, evo: "0-1328#30-1329#50-1329" },
    { id: 1329, name: "\u5C0F\u5175\u7532", face: 1329, attr: "1", job: "1", rare: 1, nskill: 101329, uskill: 201329, maxLvl: 100, evo: "0-1328#30-1329#50-1329" },
    { id: 1330, name: "\u6211\u662F\u6B4C\u624B", face: 1330, attr: "8", job: "3", rare: 3, nskill: 101330, uskill: 201330, maxLvl: 100, evo: "0-1330#30-1330#50-1330" },
    { id: 1331, name: "\u5929\u6781\u661F\u795E\u6708", face: 1331, attr: "25", job: "7", rare: 4, nskill: 101331, uskill: 201331, maxLvl: 100, evo: "0-1331#30-1331#50-1331" },
    { id: 1332, name: "\u5723\u7075\u5361\u96C5", face: 1332, attr: "21", job: "4", rare: 4, nskill: 101332, uskill: 201332, maxLvl: 100, evo: "0-1332#30-1332#50-1332" },
    { id: 1333, name: "\u7075\u864E\u6CF0\u683C", face: 1333, attr: "21", job: "1", rare: 3, nskill: 101333, uskill: 201333, maxLvl: 100, evo: "0-1333#30-1333#50-1333" },
    { id: 1334, name: "\u5367\u9F99\u8BF8\u845B", face: 1334, attr: "11", job: "2", rare: 3, nskill: 101334, uskill: 201334, maxLvl: 100, evo: "0-1334#30-1334#50-1334" },
    { id: 1336, name: "\u7389\u9F99\u8BF8\u845B", face: 1336, attr: "25", job: "2", rare: 4, nskill: 101336, uskill: 201336, maxLvl: 100, evo: "0-1336#30-1336#50-1336" },
    { id: 1337, name: "\u708E\u9F99\u8BF8\u845B", face: 1337, attr: "23", job: "2", rare: 4, nskill: 101337, uskill: 201337, maxLvl: 100, evo: "0-1337#30-1337#50-1337" },
    { id: 1338, name: "\u7075\xB7\u963F\u745E\u65AF", face: 1338, attr: "2", job: "6", rare: 4, nskill: 101338, uskill: 201338, maxLvl: 100, evo: "0-1338#30-1338#50-1338" },
    { id: 1339, name: "\u68EE\u7F57\u7075\u738B\xB7\u963F\u745E\u65AF", face: 1339, attr: "21", job: "6", rare: 4, nskill: 101339, uskill: 201339, maxLvl: 100, evo: "0-1339#30-1339#50-1339" },
    { id: 1340, name: "\u8D64\u5154\u5B9D\u9A6C", face: 1340, attr: "4", job: "1", rare: 3, nskill: 101340, uskill: 201340, maxLvl: 100, evo: "0-1340#30-1340#50-1340" },
    { id: 1341, name: "\u76D6\u4E16\u6218\u795E", face: 1341, attr: "24", job: "1", rare: 4, nskill: 101341, uskill: 201341, maxLvl: 100, evo: "0-1341#30-1341#50-1341" },
    { id: 1342, name: "\u5723\u5149\u5C0F\u68A6", face: 1342, attr: "19", job: "5", rare: 1, nskill: 101342, uskill: 201342, maxLvl: 100, evo: "0-1342#30-1342#50-1342" },
    { id: 1343, name: "\u795E\u5A01\u54C6\u5566", face: 1343, attr: "22", job: "7", rare: 4, nskill: 101343, uskill: 201343, maxLvl: 100, evo: "0-1343#30-1343#50-1343" },
    { id: 1344, name: "\u5723\u7130\u970D\u5C14", face: 1344, attr: "23", job: "2", rare: 3, nskill: 101344, uskill: 201344, maxLvl: 100, evo: "0-1344#30-1344#50-1344" },
    { id: 1345, name: "\u76D6\u4E16\u6B66\u5C06", face: 1345, attr: "4", job: "1", rare: 4, nskill: 101345, uskill: 201345, maxLvl: 100, evo: "0-1345#30-1345#50-1345" },
    { id: 1346, name: "\u82F1\u96C4\u4FEE\u5C14", face: 1346, attr: "24", job: "7", rare: 4, nskill: 101346, uskill: 201346, maxLvl: 100, evo: "0-1346#30-1346#50-1346" },
    { id: 1347, name: "\u5E38\u80DC\u6218\u5C06", face: 1347, attr: "11", job: "7", rare: 3, nskill: 101347, uskill: 201347, maxLvl: 100, evo: "0-1347#30-1347#50-1347" },
    { id: 1348, name: "\u5E38\u80DC\u5C06\u519B", face: 1348, attr: "25", job: "7", rare: 4, nskill: 101348, uskill: 201348, maxLvl: 100, evo: "0-1348#30-1348#50-1348" },
    { id: 1349, name: "\u795E\u52C7\u70ED\u8840", face: 1349, attr: "23", job: "1", rare: 4, nskill: 101349, uskill: 201349, maxLvl: 100, evo: "0-1349#30-1349#50-1349" },
    { id: 1350, name: "\u6731\u96C0", face: 1350, attr: "4", job: "2", rare: 4, nskill: 101350, uskill: 201350, maxLvl: 100, evo: "0-1350#30-1350#50-1350" },
    { id: 1351, name: "\u5929\u708E\u6731\u96C0", face: 1351, attr: "23", job: "2", rare: 4, nskill: 101351, uskill: 201351, maxLvl: 100, evo: "0-1351#30-1351#50-1351" },
    { id: 1352, name: "\u6697\u5F71\u4E4B\u5B50", face: 1352, attr: "8", job: "1", rare: 4, nskill: 101352, uskill: 201352, maxLvl: 100, evo: "0-1352#30-1352#50-1352" },
    { id: 1353, name: "\u9B54\u738B\u6697\u5F71", face: 1353, attr: "24", job: "1", rare: 4, nskill: 101353, uskill: 201353, maxLvl: 100, evo: "0-1353#30-1353#50-1353" },
    { id: 1354, name: "\u521B\u4E16\u5723\u5929\u4F7F", face: 1354, attr: "25", job: "7", rare: 4, nskill: 101354, uskill: 201354, maxLvl: 100, evo: "0-1354#30-1354#50-1354" },
    { id: 1355, name: "\u795E\u5947\u70BC\u91D1", face: 1355, attr: "21", job: "5", rare: 4, nskill: 101355, uskill: 201355, maxLvl: 100, evo: "0-1355#30-1355#50-1355" },
    { id: 1356, name: "\u6D77\u8D5B\u65AF", face: 1356, attr: "3", job: "4", rare: 3, nskill: 101356, uskill: 201356, maxLvl: 100, evo: "0-1356#30-1356#50-1356" },
    { id: 1357, name: "\u5723\u6C34\u6D77\u8D5B\u65AF", face: 1357, attr: "22", job: "4", rare: 4, nskill: 101357, uskill: 201357, maxLvl: 100, evo: "0-1357#30-1357#50-1357" },
    { id: 1358, name: "\u5965\u5947\u5C0F\u536B\u58EB", face: 1358, attr: "11", job: "6", rare: 3, nskill: 101358, uskill: 201358, maxLvl: 100, evo: "0-1358#30-1358#50-1358" },
    { id: 1359, name: "\u5965\u5947\u536B\u58EB", face: 1359, attr: "25", job: "6", rare: 4, nskill: 101359, uskill: 201359, maxLvl: 100, evo: "0-1359#30-1359#50-1359" },
    { id: 1360, name: "\u5C0F\u5929\u4F7F", face: 1360, attr: "11", job: "5", rare: 1, nskill: 101360, uskill: 201360, maxLvl: 100, evo: "0-1360#30-1360#50-1360" },
    { id: 1361, name: "\u5C0F\u6D77\u7075", face: 1361, attr: "3", job: "1", rare: 1, nskill: 101361, uskill: 201361, maxLvl: 100, evo: "0-1361#30-1361#50-1361" },
    { id: 1362, name: "\u6DF1\u6E0A\u68A6\u9B47", face: 1362, attr: "8", job: "5", rare: 3, nskill: 101362, uskill: 201362, maxLvl: 100, evo: "0-1362#30-1362#50-1362" },
    { id: 1363, name: "\u90AA\u9B54\u68A6\u9B47", face: 1363, attr: "24", job: "5", rare: 4, nskill: 101363, uskill: 201363, maxLvl: 100, evo: "0-1363#30-1363#50-1363" },
    { id: 1364, name: "\u795E\u5F71\u6697\u9ED1", face: 1364, attr: "24", job: "2", rare: 4, nskill: 101364, uskill: 201364, maxLvl: 100, evo: "0-1364#30-1364#50-1364" },
    { id: 1365, name: "\u5999\u624B\u6E38\u533B", face: 1365, attr: "16", job: "4", rare: 3, nskill: 101365, uskill: 201365, maxLvl: 100, evo: "0-1365#30-1365#50-1365" },
    { id: 1366, name: "\u5999\u624B\u795E\u533B", face: 1366, attr: "25", job: "4", rare: 4, nskill: 101366, uskill: 201366, maxLvl: 100, evo: "0-1366#30-1366#50-1366" },
    { id: 1367, name: "\u5C0F\u53A8\u795E", face: 1367, attr: "15", job: "2", rare: 1, nskill: 101367, uskill: 201367, maxLvl: 100, evo: "0-1367#30-1367#50-1367" },
    { id: 1368, name: "\u6218\xB7\u9F99\u708E", face: 1368, attr: "20", job: "5", rare: 4, nskill: 101368, uskill: 201368, maxLvl: 100, evo: "0-1368#30-1368#50-1368" },
    { id: 1369, name: "\u711A\u5929\u6218\u795E\xB7\u9F99\u708E", face: 1369, attr: "23", job: "5", rare: 4, nskill: 101369, uskill: 201369, maxLvl: 100, evo: "0-1369#30-1369#50-1369" },
    { id: 1370, name: "\u795E\u5723\u7231\u5FC3", face: 1370, attr: "25", job: "4", rare: 4, nskill: 101370, uskill: 201370, maxLvl: 100, evo: "0-1370#30-1370#50-1370" },
    { id: 1371, name: "\u76D6\u4E16\u718A\u732B\u4FA0", face: 1371, attr: "21", job: "5", rare: 4, nskill: 101371, uskill: 201371, maxLvl: 100, evo: "0-1371#30-1371#50-1371" },
    { id: 1372, name: "\u94A2\u7FFC\u738B\u9A6C", face: 1372, attr: "13", job: "7", rare: 3, nskill: 101372, uskill: 201372, maxLvl: 100, evo: "0-1372#30-1372#50-1372" },
    { id: 1373, name: "\u6C34\u9F99\u86CB\u86CB", face: 1373, attr: "3", job: "1", rare: 3, nskill: 101373, uskill: 201373, maxLvl: 100, evo: "0-1373#30-1373#50-1373" },
    { id: 1374, name: "\u6C34\u9F99\xB7\u9006\u6F6E", face: 1374, attr: "22", job: "1", rare: 4, nskill: 101374, uskill: 201374, maxLvl: 100, evo: "0-1374#30-1374#50-1374" },
    { id: 1375, name: "\u706B\u9F99\u86CB\u86CB", face: 1375, attr: "4", job: "1", rare: 3, nskill: 101375, uskill: 201375, maxLvl: 100, evo: "0-1375#30-1375#50-1375" },
    { id: 1376, name: "\u70C8\u9F99\xB7\u8352\u706B", face: 1376, attr: "23", job: "1", rare: 4, nskill: 101376, uskill: 201376, maxLvl: 100, evo: "0-1376#30-1376#50-1376" },
    { id: 1377, name: "\u82CD\u9F99\u86CB\u86CB", face: 1377, attr: "2", job: "1", rare: 3, nskill: 101377, uskill: 201377, maxLvl: 100, evo: "0-1377#30-1377#50-1377" },
    { id: 1378, name: "\u82CD\u9F99\xB7\u7FE0\u661F", face: 1378, attr: "21", job: "1", rare: 4, nskill: 101378, uskill: 201378, maxLvl: 100, evo: "0-1378#30-1378#50-1378" },
    { id: 1379, name: "\u8D1D\u514B\u6C49", face: 1379, attr: "19", job: "6", rare: 1, nskill: 101379, uskill: 201379, maxLvl: 100, evo: "0-1379#30-1379#50-1379" },
    { id: 1380, name: "\u5F71\u5203\u68A6\u68A6", face: 1380, attr: "8", job: "2", rare: 3, nskill: 101380, uskill: 201380, maxLvl: 100, evo: "0-1380#30-1380#50-1380" },
    { id: 1381, name: "\u795E\u5F71\u6218\u68A6", face: 1381, attr: "24", job: "2", rare: 4, nskill: 101381, uskill: 201381, maxLvl: 100, evo: "0-1381#30-1381#50-1381" },
    { id: 1382, name: "\u91D1\u521A\u68A6\u68A6", face: 1382, attr: "3", job: "6", rare: 3, nskill: 101382, uskill: 201382, maxLvl: 100, evo: "0-1382#30-1382#50-1382" },
    { id: 1383, name: "\u795E\u76FE\u6218\u68A6", face: 1383, attr: "22", job: "6", rare: 4, nskill: 101383, uskill: 201383, maxLvl: 100, evo: "0-1383#30-1383#50-1383" },
    { id: 1384, name: "\u6B66\u6597\u68A6\u68A6", face: 1384, attr: "2", job: "5", rare: 3, nskill: 101384, uskill: 201384, maxLvl: 100, evo: "0-1384#30-1384#50-1384" },
    { id: 1385, name: "\u795E\u6B66\u6218\u68A6", face: 1385, attr: "21", job: "5", rare: 4, nskill: 101385, uskill: 201385, maxLvl: 100, evo: "0-1385#30-1385#50-1385" },
    { id: 1386, name: "\u5BA1\u5224\u5929\u795E\xB7\u8BFA\u4E9A", face: 1386, attr: "25", job: "2", rare: 4, nskill: 101386, uskill: 201386, maxLvl: 100, evo: "0-1386#30-1386#50-1386" },
    { id: 1387, name: "\u82F1\u96C4\u8BFA\u4E9A", face: 1387, attr: "25", job: "8", rare: 4, nskill: 101387, uskill: 201387, maxLvl: 100, evo: "0-1387#30-1387#50-1387" },
    { id: 1388, name: "\u795E\u901A\u8D85\u80FD", face: 1388, attr: "25", job: "3", rare: 4, nskill: 101388, uskill: 201388, maxLvl: 100, evo: "0-1388#30-1388#50-1388" },
    { id: 1389, name: "\u9752\u9F99", face: 1389, attr: "9", job: "5", rare: 4, nskill: 101389, uskill: 201389, maxLvl: 100, evo: "0-1389#30-1389#50-1389" },
    { id: 1390, name: "\u7384\u51A5\u5929\u9F99", face: 1390, attr: "24", job: "5", rare: 4, nskill: 101390, uskill: 201390, maxLvl: 100, evo: "0-1390#30-1390#50-1390" },
    { id: 1391, name: "\u5929\u706B\u72EE\u738B", face: 1391, attr: "23", job: "5", rare: 4, nskill: 101391, uskill: 201391, maxLvl: 100, evo: "0-1391#30-1391#50-1391" },
    { id: 1392, name: "\u8FDC\u53E4\u5C0F\u51A5", face: 1392, attr: "8", job: "1", rare: 1, nskill: 101392, uskill: 201392, maxLvl: 100, evo: "0-1392#30-1392#50-1392" },
    { id: 1393, name: "\u5C0F\u660E\u738B", face: 1393, attr: "11", job: "10", rare: 3, nskill: 101393, uskill: 201393, maxLvl: 100, evo: "0-1393#30-1393#50-1393" },
    { id: 1394, name: "\u5149\u660E\u738B", face: 1394, attr: "11", job: "10", rare: 3, nskill: 101394, uskill: 201394, maxLvl: 100, evo: "0-1394#30-1394#50-1394" },
    { id: 1395, name: "\u795E\u5149\u660E\u738B", face: 1395, attr: "25", job: "10", rare: 4, nskill: 101395, uskill: 201395, maxLvl: 100, evo: "0-1395#30-1395#50-1395" },
    { id: 1396, name: "\u6218\u8292", face: 1396, attr: "11", job: "1", rare: 3, nskill: 101396, uskill: 201396, maxLvl: 100, evo: "0-1396#30-1396#50-1396" },
    { id: 1397, name: "\u795E\u517D\u6218\u8292", face: 1397, attr: "25", job: "1", rare: 4, nskill: 101397, uskill: 201397, maxLvl: 100, evo: "0-1397#30-1397#50-1397" },
    { id: 1398, name: "\u5723\u6B66", face: 1398, attr: "11", job: "6", rare: 3, nskill: 101398, uskill: 201398, maxLvl: 100, evo: "0-1398#30-1398#50-1398" },
    { id: 1399, name: "\u795E\u517D\u5723\u6B66", face: 1399, attr: "25", job: "6", rare: 4, nskill: 101399, uskill: 201399, maxLvl: 100, evo: "0-1399#30-1399#50-1399" },
    { id: 1400, name: "\u9B54\u5F71\u6240\u7F57", face: 1400, attr: "24", job: "1", rare: 4, nskill: 101400, uskill: 201400, maxLvl: 100, evo: "0-1400#30-1400#50-1400" },
    { id: 1401, name: "\u52C7\u8005\u68A6\u68A6", face: 1401, attr: "4", job: "7", rare: 3, nskill: 101401, uskill: 201401, maxLvl: 100, evo: "0-1401#30-1401#50-1401" },
    { id: 1402, name: "\u795E\u52C7\u6218\u68A6", face: 1402, attr: "23", job: "7", rare: 4, nskill: 101402, uskill: 201402, maxLvl: 100, evo: "0-1402#30-1402#50-1402" },
    { id: 1403, name: "\u65A9\u7834\u5929", face: 1403, attr: "13", job: "7", rare: 4, nskill: 101403, uskill: 201403, maxLvl: 100, evo: "0-1403#30-1403#50-1403" },
    { id: 1404, name: "\u70C8\u5203\u65A9\u7834\u5929", face: 1404, attr: "23", job: "7", rare: 4, nskill: 101404, uskill: 201404, maxLvl: 100, evo: "0-1404#30-1404#50-1404" },
    { id: 1405, name: "\u795E\u6697\u51A5\u7687", face: 1405, attr: "24", job: "1", rare: 4, nskill: 101405, uskill: 201405, maxLvl: 100, evo: "0-1405#30-1405#50-1405" },
    { id: 1406, name: "\u514B\u91CC\u65AF", face: 1406, attr: "16", job: "5", rare: 3, nskill: 101406, uskill: 201406, maxLvl: 100, evo: "0-1406#30-1406#50-1406" },
    { id: 1407, name: "\u5929\u7A7A\u514B\u91CC\u65AF", face: 1407, attr: "25", job: "5", rare: 4, nskill: 101407, uskill: 201407, maxLvl: 100, evo: "0-1407#30-1407#50-1407" },
    { id: 1408, name: "\u5168\u7403\u901A", face: 1408, attr: "22", job: "3", rare: 3, nskill: 101408, uskill: 201408, maxLvl: 100, evo: "0-1408#30-1408#50-1408" },
    { id: 1409, name: "\u5BD2\u971C\u72EE\u738B", face: 1409, attr: "22", job: "1", rare: 4, nskill: 101409, uskill: 201409, maxLvl: 100, evo: "0-1409#30-1409#50-1409" },
    { id: 1410, name: "\u5149\u7FFC\u68A6\u68A6", face: 1410, attr: "11", job: "3", rare: 3, nskill: 101410, uskill: 201410, maxLvl: 100, evo: "0-1410#30-1410#50-1410" },
    { id: 1411, name: "\u795E\u7FFC\u6218\u68A6", face: 1411, attr: "25", job: "3", rare: 4, nskill: 101411, uskill: 201411, maxLvl: 100, evo: "0-1411#30-1411#50-1411" },
    { id: 1412, name: "\u5929\u4E4B\u6C34\u6676", face: 1412, attr: "16", job: "5", rare: 1, nskill: 101412, uskill: 201412, maxLvl: 100, evo: "0-1412#30-1412#50-1412" },
    { id: 1413, name: "\u70C8\u7130\u9F99\u738B", face: 1413, attr: "23", job: "1", rare: 4, nskill: 101413, uskill: 201413, maxLvl: 100, evo: "0-1413#30-1413#50-1413" },
    { id: 1414, name: "\u5723\u6D77\u9F99\u738B", face: 1414, attr: "22", job: "2", rare: 4, nskill: 101414, uskill: 201414, maxLvl: 100, evo: "0-1414#30-1414#50-1414" },
    { id: 1415, name: "\u62A4\u547D\u9F99\u738B", face: 1415, attr: "21", job: "6", rare: 4, nskill: 101415, uskill: 201415, maxLvl: 100, evo: "0-1415#30-1415#50-1415" },
    { id: 1416, name: "\u5723\u8000\u65F6\u7A7A\u9F99", face: 1416, attr: "25", job: "1", rare: 4, nskill: 101416, uskill: 201416, maxLvl: 100, evo: "0-1416#30-1416#50-1416" },
    { id: 1417, name: "\u5C0F\u672B", face: 1417, attr: "20", job: "9", rare: 1, nskill: 101417, uskill: 201417, maxLvl: 100, evo: "0-1417#30-1417#50-1417" },
    { id: 1418, name: "\u672B\u708E", face: 1418, attr: "20", job: "9", rare: 4, nskill: 101418, uskill: 201418, maxLvl: 100, evo: "0-1418#30-1418#50-1418" },
    { id: 1419, name: "\u672B\u5973\u738B", face: 1419, attr: "23", job: "9", rare: 4, nskill: 101419, uskill: 201419, maxLvl: 100, evo: "0-1419#30-1419#50-1419" },
    { id: 1420, name: "\u4E0D\u7834", face: 1420, attr: "4", job: "2", rare: 1, nskill: 101420, uskill: 201420, maxLvl: 100, evo: "0-1420#30-1420#50-1420" },
    { id: 1421, name: "\u708E\u4E0D\u7834", face: 1421, attr: "4", job: "2", rare: 3, nskill: 101421, uskill: 201421, maxLvl: 100, evo: "0-1421#30-1421#50-1421" },
    { id: 1422, name: "\u795E\u708E\u4E0D\u7834", face: 1422, attr: "23", job: "2", rare: 4, nskill: 101422, uskill: 201422, maxLvl: 100, evo: "0-1422#30-1422#50-1422" },
    { id: 1423, name: "\u795E\u8349\u754C\u7687", face: 1423, attr: "21", job: "2", rare: 4, nskill: 101423, uskill: 201423, maxLvl: 100, evo: "0-1423#30-1423#50-1423" },
    { id: 1424, name: "\u5DF4\u7279\u96F7", face: 1424, attr: "6", job: "3", rare: 3, nskill: 101424, uskill: 201424, maxLvl: 100, evo: "0-1424#30-1424#50-1424" },
    { id: 1425, name: "\u6012\u7535\u5DF4\u7279\u96F7", face: 1425, attr: "24", job: "3", rare: 4, nskill: 101425, uskill: 201425, maxLvl: 100, evo: "0-1425#30-1425#50-1425" },
    { id: 1426, name: "\u6C14\u52BF\u62A4\u76FE\u7075", face: 1426, attr: "6", job: "5", rare: 3, nskill: 101426, uskill: 201426, maxLvl: 100, evo: "0-1426#30-1426#50-1426" },
    { id: 1427, name: "\u751F\u547D\u62A4\u76FE\u7075", face: 1427, attr: "6", job: "5", rare: 3, nskill: 101427, uskill: 201427, maxLvl: 100, evo: "0-1427#30-1427#50-1427" },
    { id: 1428, name: "\u66B4\u51FB\u62A4\u76FE\u7075", face: 1428, attr: "6", job: "5", rare: 3, nskill: 101428, uskill: 201428, maxLvl: 100, evo: "0-1428#30-1428#50-1428" },
    { id: 1429, name: "\u683C\u6321\u62A4\u76FE\u7075", face: 1429, attr: "6", job: "5", rare: 3, nskill: 101429, uskill: 201429, maxLvl: 100, evo: "0-1429#30-1429#50-1429" },
    { id: 1430, name: "\u95EA\u907F\u62A4\u76FE\u7075", face: 1430, attr: "6", job: "5", rare: 3, nskill: 101430, uskill: 201430, maxLvl: 100, evo: "0-1430#30-1430#50-1430" },
    { id: 1431, name: "\u9EC4\u91D1\xB7\u9F99\u9A91", face: 1431, attr: "9", job: "6", rare: 4, nskill: 101431, uskill: 201431, maxLvl: 100, evo: "0-1431#30-1431#50-1431" },
    { id: 1432, name: "\u5723\u76FE\xB7\u9EC4\u91D1\u9F99\u9A91", face: 1432, attr: "25", job: "6", rare: 4, nskill: 101432, uskill: 201432, maxLvl: 100, evo: "0-1432#30-1432#50-1432" },
    { id: 1433, name: "\u8FFD\u7535\u9ED1\u9A6C", face: 1433, attr: "6", job: "5", rare: 3, nskill: 101433, uskill: 201433, maxLvl: 100, evo: "0-1433#30-1433#50-1433" },
    { id: 1434, name: "\u661F\u7687", face: 1434, attr: "16", job: "7", rare: 4, nskill: 101434, uskill: 201434, maxLvl: 100, evo: "0-1434#30-1434#50-1434" },
    { id: 1435, name: "\u94F6\u6CB3\u661F\u7687", face: 1435, attr: "25", job: "7", rare: 4, nskill: 101435, uskill: 201435, maxLvl: 100, evo: "0-1435#30-1435#50-1435" },
    { id: 1436, name: "V\u53EF\u9F20", face: 1436, attr: "19", job: "2", rare: 1, nskill: 101436, uskill: 201436, maxLvl: 100, evo: "0-1436#30-1436#50-1436" },
    { id: 1437, name: "\u5E05\u5929\u5929", face: 1437, attr: "11", job: "3", rare: 1, nskill: 101437, uskill: 201437, maxLvl: 100, evo: "0-1437#30-1437#50-1437" },
    { id: 1438, name: "\u62FD\u5C0F\u708E", face: 1438, attr: "20", job: "5", rare: 1, nskill: 101438, uskill: 201438, maxLvl: 100, evo: "0-1438#30-1438#50-1438" },
    { id: 1439, name: "\u795E\u58D5", face: 1439, attr: "25", job: "2", rare: 3, nskill: 101439, uskill: 201439, maxLvl: 100, evo: "0-1439#30-1439#50-1439" },
    { id: 1440, name: "\u6012\u706B\u732A\u732A\u4FA0", face: 1440, attr: "23", job: "6", rare: 3, nskill: 101440, uskill: 201440, maxLvl: 100, evo: "0-1440#30-1440#50-1440" },
    { id: 1441, name: "\u6B7B\u4EA1\u4E4B\u7FFC\xB7\u788E\u7A7A", face: 1441, attr: "24", job: "3", rare: 4, nskill: 101441, uskill: 201441, maxLvl: 100, evo: "0-1441#30-1441#50-1441" },
    { id: 1442, name: "\u827E\u65AF\u514B", face: 1442, attr: "10", job: "1", rare: 3, nskill: 101442, uskill: 201442, maxLvl: 100, evo: "0-1442#30-1442#50-1442" },
    { id: 1443, name: "\u51B0\u5203\u827E\u65AF\u514B", face: 1443, attr: "22", job: "1", rare: 4, nskill: 101443, uskill: 201443, maxLvl: 100, evo: "0-1443#30-1443#50-1443" },
    { id: 1444, name: "\u9E92\u9E9F", face: 1444, attr: "20", job: "7", rare: 4, nskill: 101444, uskill: 201444, maxLvl: 100, evo: "0-1444#30-1444#50-1444" },
    { id: 1445, name: "\u5149\u660E\u5723\u9E92\u9E9F", face: 1445, attr: "25", job: "7", rare: 4, nskill: 101445, uskill: 201445, maxLvl: 100, evo: "0-1445#30-1445#50-1445" },
    { id: 1446, name: "X-six", face: 1446, attr: "23", job: "3", rare: 4, nskill: 101446, uskill: 201446, maxLvl: 100, evo: "0-1446#30-1446#50-1446" },
    { id: 1447, name: "\u51B0\u6676", face: 1447, attr: "10", job: "5", rare: 3, nskill: 101447, uskill: 201447, maxLvl: 100, evo: "0-1447#30-1447#50-1447" },
    { id: 1448, name: "\u6697\u9ED1\u9B54\u795E\xB7\u4FEE\u5C14", face: 1448, attr: "24", job: "1", rare: 4, nskill: 101448, uskill: 201448, maxLvl: 100, evo: "0-1448#30-1448#50-1448" },
    { id: 1449, name: "\u708E\u5C0A", face: 1449, attr: "4", job: "6", rare: 4, nskill: 101449, uskill: 201449, maxLvl: 100, evo: "0-1449#30-1449#50-1449" },
    { id: 1450, name: "\u4E0A\u53E4\u708E\u5C0A", face: 1450, attr: "23", job: "6", rare: 4, nskill: 101450, uskill: 201450, maxLvl: 100, evo: "0-1450#30-1450#50-1450" },
    { id: 1451, name: "\u70AB\u9EA6", face: 1451, attr: "4", job: "2", rare: 3, nskill: 101451, uskill: 201451, maxLvl: 100, evo: "0-1451#30-1451#50-1451" },
    { id: 1452, name: "\u4E3B\u5531-\u70AB\u9EA6", face: 1452, attr: "23", job: "2", rare: 4, nskill: 101452, uskill: 201452, maxLvl: 100, evo: "0-1452#30-1452#50-1452" },
    { id: 1453, name: "\u9739\u96F3\u5C0F\u864E", face: 1453, attr: "6", job: "1", rare: 1, nskill: 101453, uskill: 201453, maxLvl: 100, evo: "0-1453#30-1453#50-1453" },
    { id: 1454, name: "\u8424\u706B\u866B", face: 1454, attr: "16", job: "4", rare: 1, nskill: 101454, uskill: 201454, maxLvl: 100, evo: "0-1454#30-1454#50-1454" },
    { id: 1455, name: "\u96F7\u795E\xB7\u661F\u683C", face: 1455, attr: "6", job: "1", rare: 4, nskill: 101455, uskill: 201455, maxLvl: 100, evo: "0-1455#30-1455#50-1455" },
    { id: 1456, name: "\u5929\u5A01\u96F7\u795E\xB7\u661F\u683C", face: 1456, attr: "25", job: "1", rare: 4, nskill: 101456, uskill: 201456, maxLvl: 100, evo: "0-1456#30-1456#50-1456" },
    { id: 1457, name: "\u9B54\u77B3", face: 1457, attr: "8", job: "2", rare: 3, nskill: 101457, uskill: 201457, maxLvl: 100, evo: "0-1457#30-1457#50-1457" },
    { id: 1458, name: "\u6697\u6708\u9B54\u77B3", face: 1458, attr: "24", job: "2", rare: 4, nskill: 101458, uskill: 201458, maxLvl: 100, evo: "0-1458#30-1458#50-1458" },
    { id: 1459, name: "\u8346\u68D8\u6218\u9B54", face: 1459, attr: "18", job: "5", rare: 3, nskill: 101459, uskill: 201459, maxLvl: 100, evo: "0-1459#30-1459#50-1459" },
    { id: 1460, name: "\u8346\u68D8\u9B54\u5C06", face: 1460, attr: "21", job: "5", rare: 4, nskill: 101460, uskill: 201460, maxLvl: 100, evo: "0-1460#30-1460#50-1460" },
    { id: 1461, name: "\u9EA6\u5C0F\u8D24", face: 1461, attr: "19", job: "5", rare: 1, nskill: 101461, uskill: 201461, maxLvl: 100, evo: "0-1461#30-1461#50-1461" },
    { id: 1462, name: "\u5149\u4E4B\u660E\u9053", face: 1462, attr: "25", job: "3", rare: 3, nskill: 101462, uskill: 201462, maxLvl: 100, evo: "0-1462#30-1462#50-1462" },
    { id: 1463, name: "\u5E7B\u5F71\u5206\u8EAB", face: 1463, attr: "8", job: "2", rare: 3, nskill: 101463, uskill: 201463, maxLvl: 100, evo: "0-1463#30-1463#50-1463" },
    { id: 1464, name: "\u5723\u9A91\xB7\u4E07\u8C61\u8FF7\u8E2A", face: 1464, attr: "21", job: "6", rare: 4, nskill: 101464, uskill: 201464, maxLvl: 100, evo: "0-1464#30-1464#50-1464" },
    { id: 1465, name: "\u5C0F\u6708\u738B", face: 1465, attr: "8", job: "9", rare: 1, nskill: 101465, uskill: 201465, maxLvl: 100, evo: "0-1465#30-1465#50-1465" },
    { id: 1466, name: "\u5C0F\u6708\u738B", face: 1466, attr: "8", job: "9", rare: 1, nskill: 101466, uskill: 201466, maxLvl: 100, evo: "0-1466#30-1466#50-1466" },
    { id: 1467, name: "\u9738\u708E\xB7\u72C2\u795E", face: 1467, attr: "23", job: "6", rare: 4, nskill: 101467, uskill: 201467, maxLvl: 100, evo: "0-1467#30-1467#50-1467" },
    { id: 1468, name: "\u5723\u9A91\xB7\u706D\u9B54\u5149\u8F6E", face: 1468, attr: "25", job: "2", rare: 4, nskill: 101468, uskill: 201468, maxLvl: 100, evo: "0-1468#30-1468#50-1468" },
    { id: 1469, name: "\u5929\u5C0A", face: 1469, attr: "11", job: "2", rare: 4, nskill: 101469, uskill: 201469, maxLvl: 100, evo: "0-1469#30-1469#50-1469" },
    { id: 1470, name: "\u4E0A\u53E4\u5929\u5C0A", face: 1470, attr: "25", job: "2", rare: 4, nskill: 101470, uskill: 201470, maxLvl: 100, evo: "0-1470#30-1470#50-1470" },
    { id: 1471, name: "\u78A7\u5149\u7075\u517D", face: 1471, attr: "11", job: "3", rare: 3, nskill: 101471, uskill: 201471, maxLvl: 100, evo: "0-1471#30-1471#50-1471" },
    { id: 1472, name: "\u8F89\u8000\u5723\u517D", face: 1472, attr: "25", job: "3", rare: 4, nskill: 101472, uskill: 201472, maxLvl: 100, evo: "0-1472#30-1472#50-1472" },
    { id: 1473, name: "\u51CC\u5203", face: 1473, attr: "11", job: "1", rare: 3, nskill: 101473, uskill: 201473, maxLvl: 100, evo: "0-1473#30-1473#50-1473" },
    { id: 1474, name: "\u5723\u51CC\u5203", face: 1474, attr: "25", job: "1", rare: 4, nskill: 101474, uskill: 201474, maxLvl: 100, evo: "0-1474#30-1474#50-1474" },
    { id: 1475, name: "\u5B66\u5C0F\u9738", face: 1475, attr: "1", job: "5", rare: 1, nskill: 101475, uskill: 201475, maxLvl: 100, evo: "0-1475#30-1475#50-1475" },
    { id: 1476, name: "\u7834\u6653\u4E4B\u6708\xB7\u7075\u98CE", face: 1476, attr: "25", job: "1", rare: 4, nskill: 101476, uskill: 201476, maxLvl: 100, evo: "0-1476#30-1476#50-1476" },
    { id: 1477, name: "\u5723\u9A91\xB7\u98DE\u7FFC\u5929\u95EA", face: 1477, attr: "22", job: "3", rare: 4, nskill: 101477, uskill: 201477, maxLvl: 100, evo: "0-1477#30-1477#50-1477" },
    { id: 1478, name: "\u6708\u5F71\u738B", face: 1478, attr: "8", job: "9", rare: 3, nskill: 101478, uskill: 201478, maxLvl: 100, evo: "0-1478#30-1478#50-1478" },
    { id: 1479, name: "\u65A9\u5F71\u6708\u738B", face: 1479, attr: "24", job: "9", rare: 4, nskill: 101479, uskill: 201479, maxLvl: 100, evo: "0-1479#30-1479#50-1479" },
    { id: 1481, name: "\u661F\u6C89\u4E4B\u6708\xB7\u7075\u98CE", face: 1481, attr: "24", job: "1", rare: 4, nskill: 101481, uskill: 201481, maxLvl: 100, evo: "0-1481#30-1481#50-1481" },
    { id: 1482, name: "\u9ED1\u7FBD\u5929\u4F7F", face: 1482, attr: "8", job: "7", rare: 4, nskill: 101482, uskill: 201482, maxLvl: 100, evo: "0-1482#30-1482#50-1482" },
    { id: 1483, name: "\u70BC\u72F1\u6697\u5929\u4F7F", face: 1483, attr: "24", job: "7", rare: 4, nskill: 101483, uskill: 201483, maxLvl: 100, evo: "0-1483#30-1483#50-1483" },
    { id: 1484, name: "\u998B\u745E\u745E", face: 1484, attr: "2", job: "6", rare: 1, nskill: 101484, uskill: 201484, maxLvl: 100, evo: "0-1484#30-1484#50-1484" },
    { id: 1485, name: "Me\u5154", face: 1485, attr: "19", job: "5", rare: 1, nskill: 101485, uskill: 201485, maxLvl: 100, evo: "0-1485#30-1485#50-1485" },
    { id: 1486, name: "\u5C0F\u90AA\u7075", face: 1486, attr: "8", job: "5", rare: 1, nskill: 101486, uskill: 201486, maxLvl: 100, evo: "0-1486#30-1486#50-1486" },
    { id: 1487, name: "\u5C0F\u90AA\u7075", face: 1487, attr: "24", job: "5", rare: 1, nskill: 101487, uskill: 201487, maxLvl: 100, evo: "0-1487#30-1487#50-1487" },
    { id: 1488, name: "\u9B54\u5C0A", face: 1488, attr: "8", job: "1", rare: 4, nskill: 101488, uskill: 201488, maxLvl: 100, evo: "0-1488#30-1488#50-1488" },
    { id: 1489, name: "\u4E0A\u53E4\u9B54\u5C0A", face: 1489, attr: "24", job: "1", rare: 4, nskill: 101489, uskill: 201489, maxLvl: 100, evo: "0-1489#30-1489#50-1489" },
    { id: 1490, name: "\u5723\u9A91\xB7\u75BE\u5203\u960E\u7F57", face: 1490, attr: "24", job: "1", rare: 4, nskill: 101490, uskill: 201490, maxLvl: 100, evo: "0-1490#30-1490#50-1490" },
    { id: 1491, name: "\u7A7A\u6D41", face: 1491, attr: "3", job: "2", rare: 3, nskill: 101491, uskill: 201491, maxLvl: 100, evo: "0-1491#30-1491#50-1491" },
    { id: 1492, name: "\u65AD\u7A7A\u6D41", face: 1492, attr: "22", job: "2", rare: 4, nskill: 101492, uskill: 201492, maxLvl: 100, evo: "0-1492#30-1492#50-1492" },
    { id: 1493, name: "\u86CB\u4ED4", face: 1493, attr: "15", job: "1", rare: 1, nskill: 101493, uskill: 201493, maxLvl: 100, evo: "0-1493#30-1493#50-1493" },
    { id: 1494, name: "\u51A5\u591C\u8FFD\u5F71", face: 1494, attr: "8", job: "7", rare: 4, nskill: 101494, uskill: 201494, maxLvl: 100, evo: "0-1494#30-1494#50-1494" },
    { id: 1495, name: "\u51A5\u591C\u7EDD\u5F71", face: 1495, attr: "24", job: "7", rare: 4, nskill: 101495, uskill: 201495, maxLvl: 100, evo: "0-1495#30-1495#50-1495" },
    { id: 1496, name: "\u5929\u715E", face: 1496, attr: "17", job: "6", rare: 3, nskill: 101496, uskill: 201496, maxLvl: 100, evo: "0-1496#30-1496#50-1496" },
    { id: 1497, name: "\u6697\u5929\u715E", face: 1497, attr: "24", job: "6", rare: 4, nskill: 101497, uskill: 201497, maxLvl: 100, evo: "0-1497#30-1497#50-1497" },
    { id: 1498, name: "\u5723\u9A91\xB7\u5730\u72F1\u708E\u795E", face: 1498, attr: "23", job: "5", rare: 4, nskill: 101498, uskill: 201498, maxLvl: 100, evo: "0-1498#30-1498#50-1498" },
    { id: 1499, name: "\u72D0\u83F2\u83F2", face: 1499, attr: "19", job: "1", rare: 1, nskill: 101499, uskill: 201499, maxLvl: 100, evo: "0-1499#30-1499#50-1499" },
    { id: 1500, name: "\u4FEE\u8BFA", face: 1500, attr: "18", job: "1", rare: 4, nskill: 101500, uskill: 201500, maxLvl: 100, evo: "0-1500#30-1500#50-1500" },
    { id: 1501, name: "\u795E\u9B54\xB7\u4FEE\u8BFA", face: 1501, attr: "24", job: "1", rare: 4, nskill: 101501, uskill: 201501, maxLvl: 100, evo: "0-1501#30-1501#50-1501" },
    { id: 1502, name: "\u82F1\u96C4\xB7\u7A7A\u7687", face: 1502, attr: "10", job: "7", rare: 4, nskill: 101502, uskill: 201502, maxLvl: 100, evo: "0-1502#30-1502#50-1502" },
    { id: 1503, name: "\u82F1\u96C4\u738B\xB7\u7A7A\u7687", face: 1503, attr: "22", job: "7", rare: 4, nskill: 101503, uskill: 201503, maxLvl: 100, evo: "0-1503#30-1503#50-1503" },
    { id: 1504, name: "\u5929\u547D\u771F\u9F99", face: 1504, attr: "21", job: "1", rare: 4, nskill: 101504, uskill: 201504, maxLvl: 100, evo: "0-1504#30-1504#50-1504" },
    { id: 1505, name: "\u5E7D\u6697\u7075\u517D", face: 1505, attr: "8", job: "5", rare: 3, nskill: 101505, uskill: 201505, maxLvl: 100, evo: "0-1505#30-1505#50-1505" },
    { id: 1506, name: "\u70AB\u5F71\u5723\u517D", face: 1506, attr: "24", job: "5", rare: 4, nskill: 101506, uskill: 201506, maxLvl: 100, evo: "0-1506#30-1506#50-1506" },
    { id: 1507, name: "\u5723\u9A91\xB7\u70C8\u5FC3", face: 1507, attr: "20", job: "7", rare: 3, nskill: 101507, uskill: 201507, maxLvl: 100, evo: "0-1507#30-1507#50-1507" },
    { id: 1508, name: "\u5723\u9A91\xB7\u82CD\u708E\u70C8\u5FC3", face: 1508, attr: "23", job: "7", rare: 4, nskill: 101508, uskill: 201508, maxLvl: 100, evo: "0-1508#30-1508#50-1508" },
    { id: 1509, name: "\u6CE2\u585E\u51AC", face: 1509, attr: "3", job: "1", rare: 4, nskill: 101509, uskill: 201509, maxLvl: 100, evo: "0-1509#30-1509#50-1509" },
    { id: 1510, name: "\u6D77\u795E\u6CE2\u585E\u51AC", face: 1510, attr: "22", job: "1", rare: 4, nskill: 101510, uskill: 201510, maxLvl: 100, evo: "0-1510#30-1510#50-1510" },
    { id: 1511, name: "\u711A\u708E\u51E4\u51F0", face: 1511, attr: "23", job: "1", rare: 4, nskill: 101511, uskill: 201511, maxLvl: 100, evo: "0-1511#30-1511#50-1511" },
    { id: 1512, name: "\u706B\u51E4\u51F0\u86CB", face: 1512, attr: "23", job: "1", rare: 4, nskill: 101512, uskill: 201512, maxLvl: 100, evo: "0-1512#30-1512#50-1512" },
    { id: 1513, name: "\u8FD8\u73E0\u672B\u672B", face: 1513, attr: "20", job: "1", rare: 1, nskill: 101513, uskill: 201513, maxLvl: 100, evo: "0-1513#30-1513#50-1513" },
    { id: 1514, name: "\u5723\u7FFC\u98DE\u9F99", face: 1514, attr: "9", job: "7", rare: 4, nskill: 101514, uskill: 201514, maxLvl: 100, evo: "0-1514#30-1514#50-1514" },
    { id: 1515, name: "\u5723\u5149\u98DE\u9F99", face: 1515, attr: "25", job: "7", rare: 4, nskill: 101515, uskill: 201515, maxLvl: 100, evo: "0-1515#30-1515#50-1515" },
    { id: 1516, name: "\u5723\u5149\u5B9D\u5251", face: 1516, attr: "25", job: "7", rare: 4, nskill: 101516, uskill: 201516, maxLvl: 100, evo: "0-1516#30-1516#50-1516" },
    { id: 1517, name: "\u7384\u5C0A", face: 1517, attr: "3", job: "5", rare: 4, nskill: 101517, uskill: 201517, maxLvl: 100, evo: "0-1517#30-1517#50-1517" },
    { id: 1518, name: "\u4E0A\u53E4\u7384\u5C0A", face: 1518, attr: "22", job: "5", rare: 4, nskill: 101518, uskill: 201518, maxLvl: 100, evo: "0-1518#30-1518#50-1518" },
    { id: 1519, name: "\u6012\u6D9B\u96F7\u987F", face: 1519, attr: "22", job: "6", rare: 3, nskill: 101519, uskill: 201519, maxLvl: 100, evo: "0-1519#30-1519#50-1519" },
    { id: 1520, name: "\u5409\u661F", face: 1520, attr: "2", job: "3", rare: 3, nskill: 101520, uskill: 201520, maxLvl: 100, evo: "0-1520#30-1520#50-1520" },
    { id: 1521, name: "\u9738\u5409\u661F", face: 1521, attr: "21", job: "3", rare: 4, nskill: 101521, uskill: 201521, maxLvl: 100, evo: "0-1521#30-1521#50-1521" },
    { id: 1522, name: "\u94F6\u98CE", face: 1522, attr: "10", job: "3", rare: 3, nskill: 101522, uskill: 201522, maxLvl: 100, evo: "0-1522#30-1522#50-1522" },
    { id: 1523, name: "\u51B0\u8F6E\u94F6\u98CE", face: 1523, attr: "22", job: "3", rare: 4, nskill: 101523, uskill: 201523, maxLvl: 100, evo: "0-1523#30-1523#50-1523" },
    { id: 1524, name: "\u708E\u950B", face: 1524, attr: "4", job: "7", rare: 3, nskill: 101524, uskill: 201524, maxLvl: 100, evo: "0-1524#30-1524#50-1524" },
    { id: 1525, name: "\u70C8\u708E\u950B", face: 1525, attr: "23", job: "7", rare: 4, nskill: 101525, uskill: 201525, maxLvl: 100, evo: "0-1525#30-1525#50-1525" },
    { id: 1526, name: "\u7A7A\u5F71\u795E\u55B5", face: 1526, attr: "22", job: "2", rare: 3, nskill: 101526, uskill: 201526, maxLvl: 100, evo: "0-1526#30-1526#50-1526" },
    { id: 1527, name: "\u58C1\u5CA9\u795E\u55B5", face: 1527, attr: "21", job: "6", rare: 3, nskill: 101527, uskill: 201527, maxLvl: 100, evo: "0-1527#30-1527#50-1527" },
    { id: 1528, name: "\u4E0D\u8D25\u4F20\u8BF4\xB7\u661F\u9F99\u738B", face: 1528, attr: "22", job: "2", rare: 4, nskill: 101528, uskill: 201528, maxLvl: 100, evo: "0-1528#30-1528#50-1528" },
    { id: 1529, name: "\u5415\u5C0F\u4E0D", face: 1529, attr: "19", job: "5", rare: 1, nskill: 101529, uskill: 201529, maxLvl: 100, evo: "0-1529#30-1529#50-1529" },
    { id: 1530, name: "\u5C0F\u51B0\u9F99", face: 1530, attr: "10", job: "2", rare: 1, nskill: 101530, uskill: 201530, maxLvl: 100, evo: "0-1530#30-1530#50-1530" },
    { id: 1531, name: "\u5C0F\u7075\u738B", face: 1531, attr: "10", job: "9", rare: 1, nskill: 101531, uskill: 201531, maxLvl: 100, evo: "0-1531#30-1531#50-1531" },
    { id: 1532, name: "\u51B0\u7075\u738B", face: 1532, attr: "10", job: "9", rare: 3, nskill: 101532, uskill: 201532, maxLvl: 100, evo: "0-1532#30-1532#50-1532" },
    { id: 1533, name: "\u51B0\u5C01\u7075\u738B", face: 1533, attr: "22", job: "9", rare: 4, nskill: 101533, uskill: 201533, maxLvl: 100, evo: "0-1533#30-1533#50-1533" },
    { id: 1534, name: "\u51B0\u57CE\u6267\u4E8B", face: 1534, attr: "10", job: "2", rare: 3, nskill: 101534, uskill: 201534, maxLvl: 100, evo: "0-1534#30-1534#50-1534" },
    { id: 1535, name: "\u51B0\u57CE\u957F\u8001", face: 1535, attr: "22", job: "2", rare: 4, nskill: 101535, uskill: 201535, maxLvl: 100, evo: "0-1535#30-1535#50-1535" },
    { id: 1536, name: "\u6CA7\u6D77\u72C2\u795E", face: 1536, attr: "22", job: "7", rare: 4, nskill: 101536, uskill: 201536, maxLvl: 100, evo: "0-1536#30-1536#50-1536" },
    { id: 1537, name: "\u70C8\u706B\u795E\u55B5", face: 1537, attr: "23", job: "5", rare: 3, nskill: 101537, uskill: 201537, maxLvl: 100, evo: "0-1537#30-1537#50-1537" },
    { id: 1538, name: "\u9B54\u9B42\xB7\u6697\u5F71\u4E4B\u5B50", face: 1538, attr: "8", job: "1", rare: 4, nskill: 101538, uskill: 201538, maxLvl: 100, evo: "0-1538#30-1538#50-1538" },
    { id: 1539, name: "\u706D\u4E16\u9B54\u9B42\xB7\u6697\u5F71\u738B", face: 1539, attr: "24", job: "1", rare: 4, nskill: 101539, uskill: 201539, maxLvl: 100, evo: "0-1539#30-1539#50-1539" },
    { id: 1540, name: "\u5730\u72F1\u9B3C\u738B", face: 1540, attr: "24", job: "1", rare: 3, nskill: 101540, uskill: 201540, maxLvl: 100, evo: "0-1540#30-1540#50-1540" },
    { id: 1541, name: "\u55DC\u8840\u9B3C\u738B", face: 1541, attr: "24", job: "1", rare: 4, nskill: 101541, uskill: 201541, maxLvl: 100, evo: "0-1541#30-1541#50-1541" },
    { id: 1542, name: "\u53E4\u5821\u76D6\u4E9A", face: 1542, attr: "2", job: "2", rare: 4, nskill: 101542, uskill: 201542, maxLvl: 100, evo: "0-1542#30-1542#50-1542" },
    { id: 1543, name: "\u5DE8\u4EBA\u795E\u76D6\u4E9A", face: 1543, attr: "21", job: "2", rare: 4, nskill: 101543, uskill: 201543, maxLvl: 100, evo: "0-1543#30-1543#50-1543" },
    { id: 1544, name: "\u7761\u7761", face: 1544, attr: "18", job: "4", rare: 1, nskill: 101544, uskill: 201544, maxLvl: 100, evo: "0-1544#30-1544#50-1544" },
    { id: 1545, name: "\u9752\u6728\u7075\u517D", face: 1545, attr: "2", job: "5", rare: 3, nskill: 101545, uskill: 201545, maxLvl: 100, evo: "0-1545#30-1545#50-1545" },
    { id: 1546, name: "\u82CD\u7075\u5723\u517D", face: 1546, attr: "21", job: "5", rare: 4, nskill: 101546, uskill: 201546, maxLvl: 100, evo: "0-1546#30-1546#50-1546" },
    { id: 1547, name: "\u96F7\u51A5\u795E\u55B5", face: 1547, attr: "24", job: "3", rare: 3, nskill: 101547, uskill: 201547, maxLvl: 100, evo: "0-1547#30-1547#50-1547" },
    { id: 1548, name: "\u4E5D\u4E5D", face: 1548, attr: "9", job: "7", rare: 4, nskill: 101548, uskill: 201548, maxLvl: 100, evo: "0-1548#30-1548#50-1548" },
    { id: 1549, name: "\u5927\u5E08\xB7\u4E5D\u4E5D", face: 1549, attr: "21", job: "7", rare: 4, nskill: 101549, uskill: 201549, maxLvl: 100, evo: "0-1549#30-1549#50-1549" },
    { id: 1550, name: "\u7075\u5C0A", face: 1550, attr: "2", job: "3", rare: 4, nskill: 101550, uskill: 201550, maxLvl: 100, evo: "0-1550#30-1550#50-1550" },
    { id: 1551, name: "\u4E0A\u53E4\u7075\u5C0A", face: 1551, attr: "21", job: "3", rare: 4, nskill: 101551, uskill: 201551, maxLvl: 100, evo: "0-1551#30-1551#50-1551" },
    { id: 1552, name: "\u7075\u5F71\u795E\u55B5", face: 1552, attr: "25", job: "1", rare: 3, nskill: 101552, uskill: 201552, maxLvl: 100, evo: "0-1552#30-1552#50-1552" },
    { id: 1553, name: "\u75AF\u535A\u58EB", face: 1553, attr: "13", job: "2", rare: 3, nskill: 101553, uskill: 201553, maxLvl: 100, evo: "0-1553#30-1553#50-1553" },
    { id: 1554, name: "Dr.\u75AF\u535A\u58EB", face: 1554, attr: "21", job: "2", rare: 4, nskill: 101554, uskill: 201554, maxLvl: 100, evo: "0-1554#30-1554#50-1554" },
    { id: 1555, name: "\u75BE\u98CE\u795E\u7BAD\u624B", face: 1555, attr: "21", job: "3", rare: 4, nskill: 101555, uskill: 201555, maxLvl: 100, evo: "0-1555#30-1555#50-1555" },
    { id: 1556, name: "\u6EF4\u6EF4", face: 1556, attr: "19", job: "5", rare: 1, nskill: 101556, uskill: 201556, maxLvl: 100, evo: "0-1556#30-1556#50-1556" },
    { id: 1557, name: "\u8FFD\u9B42\u795E\u55B5", face: 1557, attr: "24", job: "7", rare: 4, nskill: 101557, uskill: 201557, maxLvl: 100, evo: "0-1557#30-1557#50-1557" },
    { id: 1558, name: "\u5929\u708E", face: 1558, attr: "20", job: "5", rare: 4, nskill: 101558, uskill: 201558, maxLvl: 100, evo: "0-1558#30-1558#50-1558" },
    { id: 1559, name: "\u5723\u6218\xB7\u5929\u708E", face: 1559, attr: "23", job: "5", rare: 4, nskill: 101559, uskill: 201559, maxLvl: 100, evo: "0-1559#30-1559#50-1559" },
    { id: 1560, name: "\u5929\u9E9F", face: 1560, attr: "2", job: "4", rare: 3, nskill: 101560, uskill: 201560, maxLvl: 100, evo: "0-1560#30-1560#50-1560" },
    { id: 1561, name: "\u5E7B\u7FBD\u5929\u9E9F", face: 1561, attr: "21", job: "4", rare: 4, nskill: 101561, uskill: 201561, maxLvl: 100, evo: "0-1561#30-1561#50-1561" },
    { id: 1562, name: "\u840C\u7F8E\u52A0", face: 1562, attr: "19", job: "2", rare: 1, nskill: 101562, uskill: 201562, maxLvl: 100, evo: "0-1562#30-1562#50-1562" },
    { id: 1563, name: "\u6C34\u6676\u7075\u738B", face: 1563, attr: "22", job: "1", rare: 3, nskill: 101563, uskill: 201563, maxLvl: 100, evo: "0-1563#30-1563#50-1563" },
    { id: 1564, name: "\u795E\u6B66\u9E7F\u738B", face: 1564, attr: "21", job: "2", rare: 3, nskill: 101564, uskill: 201564, maxLvl: 100, evo: "0-1564#30-1564#50-1564" },
    { id: 1565, name: "\u5C0F\u86EE\u738B", face: 1565, attr: "2", job: "9", rare: 1, nskill: 101565, uskill: 201565, maxLvl: 100, evo: "0-1565#30-1565#50-1565" },
    { id: 1566, name: "\u5929\u86EE\u738B", face: 1566, attr: "2", job: "9", rare: 3, nskill: 101566, uskill: 201566, maxLvl: 100, evo: "0-1566#30-1566#50-1566" },
    { id: 1567, name: "\u6218\u5929\u86EE\u738B", face: 1567, attr: "21", job: "9", rare: 4, nskill: 101567, uskill: 201567, maxLvl: 100, evo: "0-1567#30-1567#50-1567" },
    { id: 1568, name: "\u4E03\u8679\u5929\u9F99", face: 1568, attr: "25", job: "2", rare: 4, nskill: 101568, uskill: 201568, maxLvl: 100, evo: "0-1568#30-1568#50-1568" },
    { id: 1569, name: "\u900D\u9065\u9189\u4ED9", face: 1569, attr: "21", job: "5", rare: 3, nskill: 101569, uskill: 201569, maxLvl: 100, evo: "0-1569#30-1569#50-1569" },
    { id: 1570, name: "\u72C2\u6BD4\u5C14", face: 1570, attr: "7", job: "1", rare: 3, nskill: 101570, uskill: 201570, maxLvl: 100, evo: "0-1570#30-1570#50-1570" },
    { id: 1571, name: "Mr\xB7\u72C2\u6BD4\u5C14", face: 1571, attr: "21", job: "1", rare: 3, nskill: 101571, uskill: 201571, maxLvl: 100, evo: "0-1571#30-1571#50-1571" },
    { id: 1572, name: "\u5973\u7687\xB7\u672B\u708E", face: 1572, attr: "20", job: "9", rare: 4, nskill: 101572, uskill: 201572, maxLvl: 100, evo: "0-1572#30-1572#50-1572" },
    { id: 1573, name: "\u7EA2\u83B2\u5973\u7687\xB7\u672B\u708E", face: 1573, attr: "23", job: "9", rare: 4, nskill: 101573, uskill: 201573, maxLvl: 100, evo: "0-1573#30-1573#50-1573" },
    { id: 1574, name: "\u5723\u7FFC\u7075\u517D", face: 1574, attr: "11", job: "7", rare: 4, nskill: 101574, uskill: 201574, maxLvl: 100, evo: "0-1574#30-1574#50-1574" },
    { id: 1575, name: "\u5723\u7FFC\u7075\u738B", face: 1575, attr: "25", job: "7", rare: 4, nskill: 101575, uskill: 201575, maxLvl: 100, evo: "0-1575#30-1575#50-1575" },
    { id: 1576, name: "\u7AD9\u7AD9", face: 1576, attr: "10", job: "4", rare: 1, nskill: 101576, uskill: 201576, maxLvl: 100, evo: "0-1576#30-1576#50-1576" },
    { id: 1577, name: "\u661F\u7130\u9A91\u58EB", face: 1577, attr: "23", job: "5", rare: 4, nskill: 101577, uskill: 201577, maxLvl: 100, evo: "0-1577#30-1577#50-1577" },
    { id: 1578, name: "\u706B\u708E\u67AA\u5C06", face: 1578, attr: "14", job: "1", rare: 3, nskill: 101578, uskill: 201578, maxLvl: 100, evo: "0-1578#30-1578#50-1578" },
    { id: 1579, name: "\u795E\u7130\u67AA\u5C06", face: 1579, attr: "23", job: "1", rare: 4, nskill: 101579, uskill: 201579, maxLvl: 100, evo: "0-1579#30-1579#50-1579" },
    { id: 1580, name: "\u7C73\u4FEE\u65AF", face: 1580, attr: "4", job: "2", rare: 4, nskill: 101580, uskill: 201580, maxLvl: 100, evo: "0-1580#30-1580#50-1580" },
    { id: 1581, name: "\u706B\u795E\u7C73\u4FEE\u65AF", face: 1581, attr: "23", job: "2", rare: 4, nskill: 101581, uskill: 201581, maxLvl: 100, evo: "0-1581#30-1581#50-1581" },
    { id: 1582, name: "\u767D\u661F", face: 1582, attr: "17", job: "2", rare: 4, nskill: 101582, uskill: 201582, maxLvl: 100, evo: "0-1582#30-1582#50-1582" },
    { id: 1583, name: "\u9635\u672F\u5E08\u767D\u661F", face: 1583, attr: "22", job: "2", rare: 4, nskill: 101583, uskill: 201583, maxLvl: 100, evo: "0-1583#30-1583#50-1583" },
    { id: 1584, name: "\u706B\u661F\xB7\u4E0D\u6B7B\u661F", face: 1584, attr: "23", job: "6", rare: 3, nskill: 101584, uskill: 201584, maxLvl: 100, evo: "0-1584#30-1584#50-1584" },
    { id: 1585, name: "\u6D1B\u4E16\u5947", face: 1585, attr: "7", job: "1", rare: 1, nskill: 101585, uskill: 201585, maxLvl: 100, evo: "0-1585#30-1585#50-1585" },
    { id: 1586, name: "\u65ED\u5317\u706B", face: 1586, attr: "4", job: "1", rare: 4, nskill: 101586, uskill: 201586, maxLvl: 100, evo: "0-1586#30-1586#50-1586" },
    { id: 1587, name: "\u5317\u7130\u706B\u5723", face: 1587, attr: "23", job: "1", rare: 4, nskill: 101587, uskill: 201587, maxLvl: 100, evo: "0-1587#30-1587#50-1587" },
    { id: 1588, name: "\u51A5\u738B\u661F\xB7\u5173\u952E\u661F", face: 1588, attr: "24", job: "1", rare: 3, nskill: 101588, uskill: 201588, maxLvl: 100, evo: "0-1588#30-1588#50-1588" },
    { id: 1589, name: "\u526A\u526A", face: 1589, attr: "19", job: "5", rare: 1, nskill: 101589, uskill: 201589, maxLvl: 100, evo: "0-1589#30-1589#50-1589" },
    { id: 1590, name: "\u5BD2\u971C\u516C\u7235", face: 1590, attr: "10", job: "2", rare: 4, nskill: 101590, uskill: 201590, maxLvl: 100, evo: "0-1590#30-1590#50-1590" },
    { id: 1591, name: "\u51B0\u5C01\u9886\u4E3B", face: 1591, attr: "22", job: "2", rare: 4, nskill: 101591, uskill: 201591, maxLvl: 100, evo: "0-1591#30-1591#50-1591" },
    { id: 1592, name: "\u6C34\u661F\xB7\u5E78\u8FD0\u661F", face: 1592, attr: "22", job: "3", rare: 3, nskill: 101592, uskill: 201592, maxLvl: 100, evo: "0-1592#30-1592#50-1592" },
    { id: 1593, name: "\u817E\u7A7A\u6B27\u5361\u65AF", face: 1593, attr: "22", job: "1", rare: 4, nskill: 101593, uskill: 201593, maxLvl: 100, evo: "0-1593#30-1593#50-1593" },
    { id: 1594, name: "\u529F\u592B\u4F01\u9E45", face: 1594, attr: "14", job: "1", rare: 1, nskill: 101594, uskill: 201594, maxLvl: 100, evo: "0-1594#30-1594#50-1594" },
    { id: 1595, name: "\u5723\u8BDE\u5A03\u5A03", face: 1595, attr: "19", job: "2", rare: 1, nskill: 101595, uskill: 201595, maxLvl: 100, evo: "0-1595#30-1595#50-1595" },
    { id: 1596, name: "\u6B21\u5143\u5723\u9F99", face: 1596, attr: "9", job: "2", rare: 4, nskill: 101596, uskill: 201596, maxLvl: 100, evo: "0-1596#30-1596#50-1596" },
    { id: 1597, name: "\u5F02\u6B21\u5143\u5723\u9F99", face: 1597, attr: "25", job: "2", rare: 4, nskill: 101597, uskill: 201597, maxLvl: 100, evo: "0-1597#30-1597#50-1597" },
    { id: 1598, name: "\u5929\u5357\u661F", face: 1598, attr: "11", job: "3", rare: 4, nskill: 101598, uskill: 201598, maxLvl: 100, evo: "0-1598#30-1598#50-1598" },
    { id: 1599, name: "\u5357\u7075\u661F\u5C06", face: 1599, attr: "25", job: "3", rare: 4, nskill: 101599, uskill: 201599, maxLvl: 100, evo: "0-1599#30-1599#50-1599" },
    { id: 1600, name: "\u91D1\u661F\xB7\u6DE1\u5B9A\u661F", face: 1600, attr: "25", job: "5", rare: 3, nskill: 101600, uskill: 201600, maxLvl: 100, evo: "0-1600#30-1600#50-1600" },
    { id: 1601, name: "\u706B\u706B", face: 1601, attr: "4", job: "7", rare: 3, nskill: 101601, uskill: 201601, maxLvl: 100, evo: "0-1601#30-1601#50-1601" },
    { id: 1602, name: "\u5DE8\u661F\xB7\u8FB0", face: 1602, attr: "12", job: "5", rare: 4, nskill: 101602, uskill: 201602, maxLvl: 100, evo: "0-1602#30-1602#50-1602" },
    { id: 1603, name: "\u5929\u738B\u5DE8\u661F\xB7\u8FB0", face: 1603, attr: "25", job: "5", rare: 4, nskill: 101603, uskill: 201603, maxLvl: 100, evo: "0-1603#30-1603#50-1603" },
    { id: 1604, name: "\u6728\u661F\xB7\u76F4\u89C9\u661F", face: 1604, attr: "21", job: "2", rare: 3, nskill: 101604, uskill: 201604, maxLvl: 100, evo: "0-1604#30-1604#50-1604" },
    { id: 1605, name: "\u70C8\u7130\xB7Y", face: 1605, attr: "4", job: "1", rare: 3, nskill: 101605, uskill: 201605, maxLvl: 100, evo: "0-1605#30-1605#50-1605" },
    { id: 1606, name: "\u70C8\u7130\xB7\u6218Y", face: 1606, attr: "23", job: "1", rare: 4, nskill: 101606, uskill: 201606, maxLvl: 100, evo: "0-1606#30-1606#50-1606" },
    { id: 1607, name: "\u5409\u5409\u7F8A", face: 1607, attr: "19", job: "4", rare: 1, nskill: 101607, uskill: 201607, maxLvl: 100, evo: "0-1607#30-1607#50-1607" },
    { id: 1608, name: "\u541B\u7130", face: 1608, attr: "4", job: "7", rare: 4, nskill: 101608, uskill: 201608, maxLvl: 100, year: 2015, evo: "0-1608#30-1608#50-1608" },
    { id: 1609, name: "\u9F99\u541B\u7130", face: 1609, attr: "23", job: "7", rare: 4, nskill: 101609, uskill: 201609, maxLvl: 100, year: 2015, evo: "0-1609#30-1609#50-1609" },
    { id: 1610, name: "\u9524\u9524", face: 1610, attr: "19", job: "6", rare: 1, nskill: 101610, uskill: 201610, maxLvl: 100, year: 2015, evo: "0-1610#30-1610#50-1610" },
    { id: 1611, name: "\u5DE8\u9524\u5C3C\u514B\u68EE", face: 1611, attr: "21", job: "6", rare: 1, nskill: 101611, uskill: 201611, maxLvl: 100, year: 2015, evo: "0-1611#30-1611#50-1611" },
    { id: 1612, name: "\u5E03\u5E03", face: 1612, attr: "19", job: "2", rare: 1, nskill: 101612, uskill: 201612, maxLvl: 100, year: 2015, evo: "0-1612#30-1612#50-1612" },
    { id: 1613, name: "\u5947\u602A\u4ED9\u4EBA", face: 1613, attr: "2", job: "5", rare: 4, nskill: 101613, uskill: 201613, maxLvl: 100, year: 2015, evo: "0-1613#30-1613#50-1613" },
    { id: 1614, name: "\u897F\u5947\u6E38\u4ED9", face: 1614, attr: "21", job: "5", rare: 4, nskill: 101614, uskill: 201614, maxLvl: 100, year: 2015, evo: "0-1614#30-1614#50-1614" },
    { id: 1615, name: "\u94C1\u9524\u7EA6\u514B\u900A", face: 1615, attr: "22", job: "6", rare: 3, nskill: 101615, uskill: 201615, maxLvl: 100, year: 2015, evo: "0-1615#30-1615#50-1615" },
    { id: 1616, name: "N\u6781\u673A\u7532\u6218\u5C06", face: 1616, attr: "23", job: "3", rare: 4, nskill: 101616, uskill: 201616, maxLvl: 100, year: 2015, evo: "0-1616#30-1616#50-1616" },
    { id: 1617, name: "S\u6781\u673A\u7532\u6218\u5C06", face: 1617, attr: "22", job: "6", rare: 4, nskill: 101617, uskill: 201617, maxLvl: 100, year: 2015, evo: "0-1617#30-1617#50-1617" },
    { id: 1618, name: "\u86EE\u529B\u795E", face: 1618, attr: "8", job: "6", rare: 4, nskill: 101618, uskill: 201618, maxLvl: 100, year: 2015, evo: "0-1618#30-1618#50-1618" },
    { id: 1619, name: "\u4E1C\u6E0A\u529B\u795E", face: 1619, attr: "24", job: "6", rare: 4, nskill: 101619, uskill: 201619, maxLvl: 100, year: 2015, evo: "0-1619#30-1619#50-1619" },
    { id: 1620, name: "\u5947\u8FF9\xB7\u5143\u7687", face: 1620, attr: "11", job: "6", rare: 4, nskill: 101620, uskill: 201620, maxLvl: 100, year: 2015, evo: "0-1620#30-1620#50-1620" },
    { id: 1621, name: "\u5947\u8FF9\u738B\xB7\u5143\u7687", face: 1621, attr: "25", job: "6", rare: 4, nskill: 101621, uskill: 201621, maxLvl: 100, year: 2015, evo: "0-1621#30-1621#50-1621" },
    { id: 1622, name: "\u9738\u5200\u6218\u5723", face: 1622, attr: "23", job: "1", rare: 4, nskill: 101622, uskill: 201622, maxLvl: 100, year: 2015, evo: "0-1622#30-1622#50-1622" },
    { id: 1623, name: "\u7AE0\u5C0F\u4F1F", face: 1623, attr: "19", job: "5", rare: 1, nskill: 101623, uskill: 201623, maxLvl: 100, year: 2015, evo: "0-1623#30-1623#50-1623" },
    { id: 1624, name: "\u82CD\u7FE0\xB7Y", face: 1624, attr: "2", job: "5", rare: 3, nskill: 101624, uskill: 201624, maxLvl: 100, year: 2015, evo: "0-1624#30-1624#50-1624" },
    { id: 1625, name: "\u8FB0\u8FB0", face: 1625, attr: "11", job: "7", rare: 3, nskill: 101625, uskill: 201625, maxLvl: 100, year: 2015, evo: "0-1625#30-1625#50-1625" },
    { id: 1626, name: "\u8FB0\u5149", face: 1626, attr: "11", job: "7", rare: 4, nskill: 101626, uskill: 201626, maxLvl: 100, year: 2015, evo: "0-1626#30-1626#50-1626" },
    { id: 1627, name: "\u70BD\u8FB0\u5149", face: 1627, attr: "25", job: "7", rare: 4, nskill: 101627, uskill: 201627, maxLvl: 100, year: 2015, evo: "0-1627#30-1627#50-1627" },
    { id: 1628, name: "\u706B\u4E91\u6218\u738B", face: 1628, attr: "23", job: "3", rare: 4, nskill: 101628, uskill: 201628, maxLvl: 100, year: 2015, evo: "0-1628#30-1628#50-1628" },
    { id: 1629, name: "\u642C\u94BB\u5DE5", face: 1629, attr: "19", job: "1", rare: 3, nskill: 101629, uskill: 201629, maxLvl: 100, year: 2015, evo: "0-1629#30-1629#50-1629" },
    { id: 1630, name: "\u5BA1\u5224\u5929\u795E\xB7\u8BFA\u4E9A", face: 1630, attr: "25", job: "2", rare: 7, nskill: 101630, uskill: 201630, maxLvl: 100, year: 2015, evo: "0-1630#30-1630#50-1630" },
    { id: 1631, name: "\u6697\u9ED1\u9B54\u795E\xB7\u4FEE\u5C14", face: 1631, attr: "24", job: "1", rare: 7, nskill: 101631, uskill: 201631, maxLvl: 100, year: 2015, evo: "0-1631#30-1631#50-1631" },
    { id: 1632, name: "\u72F1\u9F99\u517D", face: 1632, attr: "18", job: "2", rare: 3, nskill: 101632, uskill: 201632, maxLvl: 100, year: 2015, evo: "0-1632#30-1632#50-1632" },
    { id: 1633, name: "\u70BC\u72F1\u9F99\u517D", face: 1633, attr: "24", job: "2", rare: 4, nskill: 101633, uskill: 201633, maxLvl: 100, year: 2015, evo: "0-1633#30-1633#50-1633" },
    { id: 1634, name: "\u5723\u5149\xB7\u660E\u738B", face: 1634, attr: "11", job: "10", rare: 4, nskill: 101634, uskill: 201634, maxLvl: 100, year: 2015, evo: "0-1634#30-1634#50-1634" },
    { id: 1635, name: "\u795E\u5723\xB7\u5149\u660E\u738B", face: 1635, attr: "25", job: "10", rare: 4, nskill: 101635, uskill: 201635, maxLvl: 100, year: 2015, evo: "0-1635#30-1635#50-1635" },
    { id: 1636, name: "\u711A\u5929\u6218\u795E\xB7\u9F99\u708E", face: 1636, attr: "23", job: "5", rare: 7, nskill: 101636, uskill: 201636, maxLvl: 100, year: 2015, evo: "0-1636#30-1636#50-1636" },
    { id: 1637, name: "\u68EE\u7F57\u7075\u738B\xB7\u963F\u745E\u65AF", face: 1637, attr: "21", job: "6", rare: 7, nskill: 101637, uskill: 201637, maxLvl: 100, year: 2015, evo: "0-1637#30-1637#50-1637" },
    { id: 1638, name: "\u82CD\u7A79\u5723\u738B\xB7\u5E1D\u91CA\u5929", face: 1638, attr: "22", job: "3", rare: 7, nskill: 101638, uskill: 201638, maxLvl: 100, year: 2015, evo: "0-1638#30-1638#50-1638" },
    { id: 1639, name: "\u963F\u6CE2\u7F57", face: 1639, attr: "11", job: "1", rare: 4, nskill: 101639, uskill: 201639, maxLvl: 100, year: 2015, evo: "0-1639#30-1639#50-1639" },
    { id: 1640, name: "\u592A\u9633\u795E\u963F\u6CE2\u7F57", face: 1640, attr: "25", job: "1", rare: 4, nskill: 101640, uskill: 201640, maxLvl: 100, year: 2015, evo: "0-1640#30-1640#50-1640" },
    { id: 1641, name: "\u5723\u708E\xB7\u51E4\u51F0", face: 1641, attr: "4", job: "1", rare: 4, nskill: 101641, uskill: 201641, maxLvl: 100, year: 2015, evo: "0-1641#30-1641#50-1641" },
    { id: 1642, name: "\u4E0D\u706D\u5723\u708E\xB7\u51E4\u51F0", face: 1642, attr: "23", job: "1", rare: 4, nskill: 101642, uskill: 201642, maxLvl: 100, year: 2015, evo: "0-1642#30-1642#50-1642" },
    { id: 1643, name: "\u5723\u708E\u51E4\u51F0\u86CB", face: 1643, attr: "4", job: "1", rare: 4, nskill: 101643, uskill: 201643, maxLvl: 100, year: 2015, evo: "0-1643#30-1643#50-1643" },
    { id: 1644, name: "\u4E0D\u706D\u5723\u708E\u51E4\u51F0\u86CB", face: 1644, attr: "23", job: "1", rare: 4, nskill: 101644, uskill: 201644, maxLvl: 100, year: 2015, evo: "0-1644#30-1640#50-1644" },
    { id: 1645, name: "\u70AE\u70AE\u7F8A", face: 1645, attr: "4", job: "1", rare: 1, nskill: 101645, uskill: 201645, maxLvl: 100, year: 2015, evo: "0-1645#30-1645#50-1645" },
    { id: 1646, name: "\u6CA7\u6D77\xB7Y", face: 1646, attr: "3", job: "3", rare: 3, nskill: 101646, uskill: 201646, maxLvl: 100, year: 2015, evo: "0-1646#30-1646#50-1646" },
    { id: 1647, name: "\u5723\u7075\xB7Y", face: 1647, attr: "11", job: "6", rare: 3, nskill: 101647, uskill: 201647, maxLvl: 100, year: 2015, evo: "0-1647#30-1647#50-1647" },
    { id: 1648, name: "\u6697\u7FFC\xB7Y", face: 1648, attr: "8", job: "8", rare: 3, nskill: 101648, uskill: 201648, maxLvl: 100, year: 2015, evo: "0-1648#30-1648#50-1648" },
    { id: 1649, name: "\u51CC\u9704", face: 1649, attr: "3", job: "1", rare: 3, nskill: 101649, uskill: 201649, maxLvl: 100, year: 2015, evo: "0-1649#30-1649#50-1649" },
    { id: 1650, name: "\u78A7\u6C34\u51CC\u9704\u517D", face: 1650, attr: "22", job: "1", rare: 4, nskill: 101650, uskill: 201650, maxLvl: 100, year: 2015, evo: "0-1650#30-1650#50-1650" },
    { id: 1651, name: "\u725B\u725B\u6668", face: 1651, attr: "14", job: "5", rare: 1, nskill: 101651, uskill: 201651, maxLvl: 100, year: 2015, evo: "0-1651#30-1651#50-1651" },
    { id: 1652, name: "\u738B\u8005\xB7\u6D1B\u8428", face: 1652, attr: "7", job: "5", rare: 4, nskill: 101652, uskill: 201652, maxLvl: 100, year: 2015, evo: "0-1652#30-1652#50-1652" },
    { id: 1653, name: "\u6C99\u4E4B\u738B\u8005\xB7\u6D1B\u8428", face: 1653, attr: "24", job: "5", rare: 4, nskill: 101653, uskill: 201653, maxLvl: 100, year: 2015, evo: "0-1653#30-1653#50-1653" },
    { id: 1654, name: "\u795E\u5175\xB7\u950B\u523A", face: 1654, attr: "3", job: "3", rare: 3, nskill: 101654, uskill: 201654, maxLvl: 100, year: 2015, evo: "0-1654#30-1654#50-1654" },
    { id: 1655, name: "\u7CBE\u7075\xB7\u950B\u523A", face: 1655, attr: "22", job: "3", rare: 4, nskill: 101655, uskill: 201655, maxLvl: 100, year: 2015, evo: "0-1655#30-1655#50-1655" },
    { id: 1656, name: "\u7CBE\u7075\xB7\u950B\u523A", face: 1656, attr: "22", job: "3", rare: 4, nskill: 101656, uskill: 201656, maxLvl: 100, year: 2015, evo: "0-1656#30-1656#50-1656" },
    { id: 1657, name: "\u51A5\u4E4B\u6697\u6C99", face: 1657, attr: "24", job: "2", rare: 3, nskill: 101657, uskill: 201657, maxLvl: 100, year: 2015, evo: "0-1657#30-1657#50-1657" },
    { id: 1658, name: "\u8C79\u8C79\u607A", face: 1658, attr: "5", job: "1", rare: 1, nskill: 101658, uskill: 201658, maxLvl: 100, year: 2015, evo: "0-1658#30-1658#50-1658" },
    { id: 1659, name: "\u795E\u5175\xB7\u706B\u88C2", face: 1659, attr: "4", job: "5", rare: 3, nskill: 101659, uskill: 201659, maxLvl: 100, year: 2015, evo: "0-1659#30-1659#50-1659" },
    { id: 1660, name: "\u7CBE\u7075\xB7\u706B\u88C2", face: 1660, attr: "23", job: "5", rare: 4, nskill: 101660, uskill: 201660, maxLvl: 100, year: 2015, evo: "0-1660#30-1660#50-1660" },
    { id: 1661, name: "\u7CBE\u7075\xB7\u706B\u88C2", face: 1661, attr: "23", job: "5", rare: 4, nskill: 101661, uskill: 201661, maxLvl: 100, year: 2015, evo: "0-1661#30-1661#50-1661" },
    { id: 1662, name: "\u732A\u732A\u8D64", face: 1662, attr: "15", job: "6", rare: 1, nskill: 101662, uskill: 201662, maxLvl: 100, year: 2015, evo: "0-1662#30-1662#50-1662" },
    { id: 1663, name: "\u5E78\u8FD0\u738B\xB7Lucky", face: 1663, attr: "11", job: "1", rare: 4, nskill: 101663, uskill: 201663, maxLvl: 100, year: 2015, evo: "0-1663#30-1663#50-1663" },
    { id: 1664, name: "\u4EBA\u54C1\u5E1D\xB7Lucky", face: 1664, attr: "22", job: "1", rare: 4, nskill: 101664, uskill: 201664, maxLvl: 100, year: 2015, evo: "0-1664#30-1664#50-1664" },
    { id: 1665, name: "\u795E\u5175\xB7\u96F7\u9B42", face: 1665, attr: "6", job: "2", rare: 3, nskill: 101665, uskill: 201665, maxLvl: 100, year: 2015, evo: "0-1665#30-1665#50-1665" },
    { id: 1666, name: "\u7CBE\u7075\xB7\u96F7\u9B42", face: 1666, attr: "25", job: "2", rare: 4, nskill: 101666, uskill: 201666, maxLvl: 100, year: 2015, evo: "0-1666#30-1666#50-1666" },
    { id: 1667, name: "\u7CBE\u7075\xB7\u96F7\u9B42", face: 1667, attr: "25", job: "2", rare: 4, nskill: 101667, uskill: 201667, maxLvl: 100, year: 2015, evo: "0-1667#30-1667#50-1667" },
    { id: 1668, name: "\u65FA\u65FA\u84DD", face: 1668, attr: "1", job: "3", rare: 1, nskill: 101668, uskill: 201668, maxLvl: 100, year: 2015, evo: "0-1668#30-1668#50-1668" },
    { id: 1669, name: "\u795E\u5175\xB7\u51A5\u75D5", face: 1669, attr: "8", job: "1", rare: 3, nskill: 101669, uskill: 201669, maxLvl: 100, year: 2015, evo: "0-1669#30-1669#50-1669" },
    { id: 1670, name: "\u7CBE\u7075\xB7\u51A5\u75D5", face: 1670, attr: "24", job: "1", rare: 4, nskill: 101670, uskill: 201670, maxLvl: 100, year: 2015, evo: "0-1670#30-1670#50-1670" },
    { id: 1671, name: "\u7CBE\u7075\xB7\u51A5\u75D5", face: 1671, attr: "24", job: "1", rare: 4, nskill: 101671, uskill: 201671, maxLvl: 100, year: 2015, evo: "0-1671#30-1671#50-1671" },
    { id: 1672, name: "\u840C\u840C", face: 1672, attr: "3", job: "7", rare: 3, nskill: 101672, uskill: 201672, maxLvl: 100, year: 2015, evo: "0-1672#30-1672#50-1672" },
    { id: 1673, name: "\u840C\u7A7A\u6D41", face: 1673, attr: "3", job: "7", rare: 4, nskill: 101673, uskill: 201673, maxLvl: 100, year: 2015, evo: "0-1673#30-1673#50-1673" },
    { id: 1674, name: "\u7A7A\u65E0\u6D41", face: 1674, attr: "22", job: "7", rare: 4, nskill: 101674, uskill: 201674, maxLvl: 100, year: 2015, evo: "0-1674#30-1674#50-1674" },
    { id: 1675, name: "\u72FC\u72FC\u8D85", face: 1675, attr: "16", job: "1", rare: 1, nskill: 101675, uskill: 201675, maxLvl: 100, year: 2015, evo: "0-1675#30-1675#50-1675" },
    { id: 1676, name: "\u72C2\u6F9C\u6D77\u8482\u4E1D", face: 1676, attr: "22", job: "1", rare: 3, nskill: 101676, uskill: 201676, maxLvl: 100, year: 2015, evo: "0-1676#30-1676#50-1676" },
    { id: 1677, name: "\u795E\u5175\xB7\u7384\u7532", face: 1677, attr: "2", job: "6", rare: 3, nskill: 101677, uskill: 201677, maxLvl: 100, year: 2015, evo: "0-1677#30-1677#50-1677" },
    { id: 1678, name: "\u7CBE\u7075\xB7\u7384\u7532", face: 1678, attr: "21", job: "6", rare: 4, nskill: 101678, uskill: 201678, maxLvl: 100, year: 2015, evo: "0-1678#30-1678#50-1678" },
    { id: 1679, name: "\u7CBE\u7075\xB7\u7384\u7532", face: 1679, attr: "21", job: "6", rare: 4, nskill: 101679, uskill: 201679, maxLvl: 100, year: 2015, evo: "0-1679#30-1679#50-1679" },
    { id: 1680, name: "Baby\u5154", face: 1680, attr: "19", job: "4", rare: 1, nskill: 101680, uskill: 201680, maxLvl: 100, year: 2015, evo: "0-1680#30-1680#50-1680" },
    { id: 1681, name: "\u7334\u5B9D\u5B9D", face: 1681, attr: "14", job: "1", rare: 1, nskill: 101681, uskill: 201681, maxLvl: 100, year: 2015, evo: "0-1681#30-1681#50-1681" },
    { id: 1682, name: "\u68A6\u4E4B\u5B88\u62A4\u8005", face: 1682, attr: "16", job: "6", rare: 4, nskill: 101682, uskill: 201682, maxLvl: 100, year: 2015, evo: "0-1682#30-1682#50-1682" },
    { id: 1683, name: "\u68A6\u4E4B\u5B88\u62A4\u795E", face: 1683, attr: "25", job: "6", rare: 4, nskill: 101683, uskill: 201683, maxLvl: 100, year: 2015, evo: "0-1683#30-1683#50-1683" },
    { id: 1684, name: "\u68A6\u7075\u5929\u7FD4\u517D", face: 1684, attr: "25", job: "5", rare: 4, nskill: 101684, uskill: 201684, maxLvl: 100, year: 2015, evo: "0-1684#30-1684#50-1684" },
    { id: 1685, name: "\u660E\u5C0F\u5E05", face: 1685, attr: "11", job: "2", rare: 1, nskill: 101685, uskill: 201685, maxLvl: 100, year: 2015, evo: "0-1685#30-1685#50-1685" },
    { id: 1686, name: "\u6218\u795E\u5B9D\u5251", face: 1686, attr: "20", job: "5", rare: 4, nskill: 101686, uskill: 201686, maxLvl: 100, year: 2015, evo: "0-1686#30-1686#50-1686" },
    { id: 1687, name: "\u6D2A\u8352\u6218\u795E", face: 1687, attr: "22", job: "5", rare: 4, nskill: 101687, uskill: 201687, maxLvl: 100, year: 2015, evo: "0-1687#30-1687#50-1687" },
    { id: 1688, name: "\u6D2A\u8352\u6218\u795E", face: 1688, attr: "22", job: "5", rare: 4, nskill: 101688, uskill: 201688, maxLvl: 100, year: 2015, evo: "0-1688#30-1688#50-1688" },
    { id: 1689, name: "\u7F8E\u98DF\u5BB6\xB7\u7C73\u6DC7\u6DCB", face: 1689, attr: "15", job: "2", rare: 4, nskill: 101689, uskill: 201689, maxLvl: 100, year: 2015, evo: "0-1689#30-1689#50-1689" },
    { id: 1690, name: "\u98DF\u795E\xB7\u7C73\u6DC7\u6DCB", face: 1690, attr: "22", job: "2", rare: 4, nskill: 101690, uskill: 201690, maxLvl: 100, year: 2015, evo: "0-1690#30-1690#50-1690" },
    { id: 1691, name: "\u7075\u5C0F\u574F", face: 1691, attr: "10", job: "6", rare: 1, nskill: 101691, uskill: 201691, maxLvl: 100, year: 2015, evo: "0-1691#30-1691#50-1691" },
    { id: 1692, name: "\u5BD2\u51B0\xB7\u7075\u738B", face: 1692, attr: "10", job: "9", rare: 4, nskill: 101692, uskill: 201692, maxLvl: 100, year: 2015, evo: "0-1692#30-1692#50-1692" },
    { id: 1693, name: "\u5BD2\u9B44\xB7\u51B0\u7075\u738B", face: 1693, attr: "22", job: "9", rare: 4, nskill: 101693, uskill: 201693, maxLvl: 100, year: 2015, evo: "0-1693#30-1693#50-1693" },
    { id: 1694, name: "\u86EE\u5C0F\u62FD", face: 1694, attr: "2", job: "5", rare: 1, nskill: 101694, uskill: 201694, maxLvl: 100, year: 2015, evo: "0-1694#30-1694#50-1694" },
    { id: 1695, name: "\u771F\u7237\u4EEC", face: 1695, attr: "2", job: "5", rare: 1, nskill: 101695, uskill: 201695, maxLvl: 100, year: 2015, evo: "0-1695#30-1695#50-1695" },
    { id: 1696, name: "\u96EA\u62C9\u5E1D", face: 1696, attr: "10", job: "1", rare: 4, nskill: 101696, uskill: 201696, maxLvl: 100, year: 2015, evo: "0-1696#30-1696#50-1696" },
    { id: 1697, name: "\u767D\u5C0A\xB7\u96EA\u62C9\u5E1D", face: 1697, attr: "22", job: "1", rare: 4, nskill: 101697, uskill: 201697, maxLvl: 100, year: 2015, evo: "0-1697#30-1697#50-1697" },
    { id: 1698, name: "\u5929\u7FFC-\u2160\u5F0F", face: 1698, attr: "5", job: "2", rare: 3, nskill: 101698, uskill: 201698, maxLvl: 100, year: 2015, evo: "0-1698#30-1698#50-1698" },
    { id: 1699, name: "\u75BE\u98CE\u5929\u7FFC-\u2160\u5F0F", face: 1699, attr: "21", job: "2", rare: 4, nskill: 101699, uskill: 201699, maxLvl: 100, year: 2015, evo: "0-1699#30-1699#50-1699" },
    { id: 1700, name: "\u6708\u5C0F\u61D2", face: 1700, attr: "8", job: "5", rare: 1, nskill: 101700, uskill: 201700, maxLvl: 100, year: 2015, evo: "0-1700#30-1700#50-1700" },
    { id: 1702, name: "\u6050\u722A\u718A\u541B-VI\u5F0F", face: 1702, attr: "23", job: "1", rare: 4, nskill: 101702, uskill: 201702, maxLvl: 100, year: 2015, evo: "0-1702#30-1702#50-1702" },
    { id: 1703, name: "\u91D1\u89D2\u6218\u738B", face: 1703, attr: "25", job: "2", rare: 4, nskill: 101703, uskill: 201703, maxLvl: 100, year: 2015, evo: "0-1703#30-1703#50-1703" },
    { id: 1704, name: "\u96F6\u96F6", face: 1704, attr: "13", job: "8", rare: 3, nskill: 101704, uskill: 201704, maxLvl: 100, year: 2015, evo: "0-1704#30-1704#50-1704" },
    { id: 1705, name: "\u96F6\u5F0F", face: 1705, attr: "13", job: "8", rare: 4, nskill: 101705, uskill: 201705, maxLvl: 100, year: 2015, evo: "0-1705#30-1705#50-1705" },
    { id: 1706, name: "\u82CD\u96F6\u5F0F", face: 1706, attr: "21", job: "8", rare: 4, nskill: 101706, uskill: 201706, maxLvl: 100, year: 2015, evo: "0-1706#30-1706#50-1706" },
    { id: 1707, name: "\u94F6\u89D2\u6218\u738B", face: 1707, attr: "22", job: "6", rare: 4, nskill: 101707, uskill: 201707, maxLvl: 100, year: 2015, evo: "0-1707#30-1707#50-1707" },
    { id: 1708, name: "\u9B54\u9CB8-\u2162\u5F0F", face: 1708, attr: "6", job: "2", rare: 3, nskill: 101708, uskill: 201708, maxLvl: 100, year: 2015, evo: "0-1708#30-1708#50-1708" },
    { id: 1709, name: "\u6012\u96F7\u9B54\u9CB8-\u2162\u5F0F", face: 1709, attr: "22", job: "2", rare: 4, nskill: 101709, uskill: 201709, maxLvl: 100, year: 2015, evo: "0-1709#30-1709#50-1709" },
    { id: 1710, name: "\u9B54\u5175\u5E7D\u8292", face: 1710, attr: "8", job: "1", rare: 3, nskill: 101710, uskill: 201710, maxLvl: 100, year: 2015, evo: "0-1710#30-1710#50-1710" },
    { id: 1711, name: "\u591C\u9B44", face: 1711, attr: "25", job: "2", rare: 3, nskill: 101711, uskill: 201711, maxLvl: 100, year: 2015, evo: "0-1711#30-1711#50-1711" },
    { id: 1712, name: "\u9B42\u591C\u715E", face: 1712, attr: "25", job: "9", rare: 4, nskill: 101712, uskill: 201712, maxLvl: 100, year: 2015, evo: "0-1712#30-1712#50-1712" },
    { id: 1713, name: "\u9B54\u5175\u6697\u8292", face: 1713, attr: "8", job: "1", rare: 1, nskill: 101713, uskill: 201713, maxLvl: 100, year: 2015, evo: "0-1713#30-1713#50-1713" },
    { id: 1714, name: "\u94A2\u94C1\u5927\u4FA0", face: 1714, attr: "13", job: "3", rare: 1, nskill: 101714, uskill: 201714, maxLvl: 100, year: 2015, evo: "0-1714#30-1714#50-1714" },
    { id: 1715, name: "\u7384\u5929\xB7\u86EE\u738B", face: 1715, attr: "2", job: "9", rare: 4, nskill: 101715, uskill: 201715, maxLvl: 100, year: 2015, evo: "0-1715#30-1715#50-1715" },
    { id: 1716, name: "\u6218\u795E\xB7\u5929\u86EE\u738B", face: 1716, attr: "21", job: "9", rare: 4, nskill: 101716, uskill: 201716, maxLvl: 100, year: 2015, evo: "0-1716#30-1716#50-1716" },
    { id: 1717, name: "\u667A\u6167\xB7\u54C6\u5566\u68A6\u68A6", face: 1717, attr: "13", job: "7", rare: 4, nskill: 101717, uskill: 201717, maxLvl: 100, year: 2015, evo: "0-1717#30-1717#50-1717" },
    { id: 1718, name: "\u667A\u6167\xB7\u795E\u5A01\u54C6\u5566", face: 1718, attr: "22", job: "7", rare: 4, nskill: 101718, uskill: 201718, maxLvl: 100, year: 2015, evo: "0-1718#30-1718#50-1718" },
    { id: 1719, name: "\u7EFF\u5927\u4EBA", face: 1719, attr: "14", job: "6", rare: 1, nskill: 101719, uskill: 201719, maxLvl: 100, year: 2015, evo: "0-1719#30-1719#50-1719" },
    { id: 1720, name: "\u5B88\u62A4\xB7\u6697\u9ED1\u68A6\u68A6", face: 1720, attr: "8", job: "2", rare: 4, nskill: 101720, uskill: 201720, maxLvl: 100, year: 2015, evo: "0-1720#30-1720#50-1720" },
    { id: 1721, name: "\u5B88\u62A4\xB7\u795E\u5F71\u6697\u9ED1", face: 1721, attr: "24", job: "2", rare: 4, nskill: 101721, uskill: 201721, maxLvl: 100, year: 2015, evo: "0-1721#30-1721#50-1721" },
    { id: 1722, name: "\u575A\u6BC5\xB7\u70BC\u91D1\u68A6\u68A6", face: 1722, attr: "7", job: "9", rare: 4, nskill: 101722, uskill: 201722, maxLvl: 100, year: 2015, evo: "0-1722#30-1722#50-1722" },
    { id: 1723, name: "\u575A\u6BC5\xB7\u795E\u5947\u70BC\u91D1", face: 1723, attr: "21", job: "9", rare: 4, nskill: 101723, uskill: 201723, maxLvl: 100, year: 2015, evo: "0-1723#30-1723#50-1723" },
    { id: 1724, name: "\u8D85\u8D8A\xB7\u8D85\u80FD\u68A6\u68A6", face: 1724, attr: "16", job: "3", rare: 4, nskill: 101724, uskill: 201724, maxLvl: 100, year: 2015, evo: "0-1724#30-1724#50-1724" },
    { id: 1725, name: "\u8D85\u8D8A\xB7\u795E\u901A\u8D85\u80FD", face: 1725, attr: "25", job: "3", rare: 4, nskill: 101725, uskill: 201725, maxLvl: 100, year: 2015, evo: "0-1725#30-1725#50-1725" },
    { id: 1726, name: "\u5965\u5947\u961F\u957F", face: 1726, attr: "16", job: "5", rare: 1, nskill: 101726, uskill: 201726, maxLvl: 100, year: 2015, evo: "0-1726#30-1726#50-1726" },
    { id: 1727, name: "\u52C7\u6C14\xB7\u70ED\u8840\u68A6\u68A6", face: 1727, attr: "4", job: "1", rare: 4, nskill: 101727, uskill: 201727, maxLvl: 100, year: 2015, evo: "0-1727#30-1727#50-1727" },
    { id: 1728, name: "\u52C7\u6C14\xB7\u795E\u52C7\u70ED\u8840", face: 1728, attr: "23", job: "1", rare: 4, nskill: 101728, uskill: 201728, maxLvl: 100, year: 2015, evo: "0-1728#30-1728#50-1728" },
    { id: 1729, name: "\u65E0\u654C\u9738\u738B\u7CBD", face: 1729, attr: "21", job: "6", rare: 4, nskill: 101729, uskill: 201729, maxLvl: 100, year: 2015, evo: "0-1729#30-1729#50-1729" },
    { id: 1730, name: "\u96F7\u5927\u9524", face: 1730, attr: "6", job: "2", rare: 1, nskill: 101730, uskill: 201730, maxLvl: 100, year: 2015, evo: "0-1730#30-1730#50-1730" },
    { id: 1731, name: "\u5929\u4F7F\xB7\u7231\u5FC3\u68A6\u68A6", face: 1731, attr: "3", job: "4", rare: 4, nskill: 101731, uskill: 201731, maxLvl: 100, year: 2015, evo: "0-1731#30-1731#50-1731" },
    { id: 1732, name: "\u5929\u4F7F\xB7\u795E\u5723\u7231\u5FC3", face: 1732, attr: "25", job: "4", rare: 4, nskill: 101732, uskill: 201732, maxLvl: 100, year: 2015, evo: "0-1732#30-1732#50-1732" },
    { id: 1733, name: "\u9E70\u773C\u5927\u5927", face: 1733, attr: "1", job: "3", rare: 1, nskill: 101733, uskill: 201733, maxLvl: 100, year: 2015, evo: "0-1733#30-1733#50-1733" },
    { id: 1734, name: "\u566C\u9B42\u68A6\u9B54", face: 1734, attr: "8", job: "5", rare: 4, nskill: 101734, uskill: 201734, maxLvl: 100, year: 2015, evo: "0-1734#30-1734#50-1734" },
    { id: 1735, name: "\u5730\u72F1\u68A6\u9B54", face: 1735, attr: "24", job: "5", rare: 4, nskill: 101735, uskill: 201735, maxLvl: 100, year: 2015, evo: "0-1735#30-1735#50-1735" },
    { id: 1736, name: "\u8054\u76DF\u5973\u795E", face: 1736, attr: "19", job: "3", rare: 1, nskill: 101736, uskill: 201736, maxLvl: 100, year: 2015, evo: "0-1736#30-1736#50-1736" },
    { id: 1737, name: "\u592A\u4E8C", face: 1737, attr: "16", job: "1", rare: 3, nskill: 101737, uskill: 201737, maxLvl: 100, year: 2015, evo: "0-1737#30-1737#50-1737" },
    { id: 1738, name: "\u592A\u4E00", face: 1738, attr: "16", job: "1", rare: 4, nskill: 101738, uskill: 201738, maxLvl: 100, year: 2015, evo: "0-1738#30-1738#50-1738" },
    { id: 1739, name: "\u4E1C\u7687\u592A\u4E00", face: 1739, attr: "24", job: "1", rare: 4, nskill: 101739, uskill: 201739, maxLvl: 100, year: 2015, evo: "0-1739#30-1739#50-1739" },
    { id: 1740, name: "\u6781\u5F71\xB7\u6708\u738B", face: 1740, attr: "8", job: "9", rare: 4, nskill: 101740, uskill: 201740, maxLvl: 100, year: 2015, evo: "0-1740#30-1740#50-1740" },
    { id: 1741, name: "\u6781\u591C\xB7\u6708\u5F71\u738B", face: 1741, attr: "24", job: "9", rare: 4, nskill: 101741, uskill: 201741, maxLvl: 100, year: 2015, evo: "0-1741#30-1741#50-1741" },
    { id: 1742, name: "\u4E5D\u5929\xB7\u767D\u864E", face: 1742, attr: "5", job: "1", rare: 4, nskill: 101742, uskill: 201742, maxLvl: 100, year: 2015, evo: "0-1742#30-1742#50-1742" },
    { id: 1743, name: "\u4E5D\u5929\xB7\u5578\u767D\u864E", face: 1743, attr: "22", job: "1", rare: 4, nskill: 101743, uskill: 201743, maxLvl: 100, year: 2015, evo: "0-1743#30-1743#50-1743" },
    { id: 1744, name: "\u6C38\u6052\xB7\u5927\u5929\u4F7F", face: 1744, attr: "11", job: "7", rare: 4, nskill: 101744, uskill: 201744, maxLvl: 100, year: 2015, evo: "0-1744#30-1744#50-1744" },
    { id: 1745, name: "\u6C38\u6052\xB7\u521B\u4E16\u5929\u4F7F", face: 1745, attr: "25", job: "7", rare: 4, nskill: 101745, uskill: 201745, maxLvl: 100, year: 2015, evo: "0-1745#30-1745#50-1745" },
    { id: 1746, name: "\u91D1\u521A\u5C0F\u8BFA", face: 1746, attr: "16", job: "1", rare: 1, nskill: 101746, uskill: 201746, maxLvl: 100, year: 2015, evo: "0-1746#30-1746#50-1746" },
    { id: 1747, name: "\u8759\u8760\u5C0F\u4FEE", face: 1747, attr: "18", job: "1", rare: 1, nskill: 101747, uskill: 201747, maxLvl: 100, year: 2015, evo: "0-1747#30-1747#50-1747" },
    { id: 1748, name: "\u8D85\u4EBA\u5C0F\u5929", face: 1748, attr: "11", job: "3", rare: 1, nskill: 101748, uskill: 201748, maxLvl: 100, year: 2015, evo: "0-1748#30-1748#50-1748" },
    { id: 1749, name: "\u7EFF\u5DE8\u5C0F\u745E", face: 1749, attr: "2", job: "6", rare: 1, nskill: 101749, uskill: 201749, maxLvl: 100, year: 2015, evo: "0-1749#30-1749#50-1749" },
    { id: 1750, name: "\u8718\u86DB\u5C0F\u708E", face: 1750, attr: "20", job: "3", rare: 1, nskill: 101750, uskill: 201750, maxLvl: 100, year: 2015, evo: "0-1750#30-1750#50-1750" },
    { id: 1751, name: "\u5EB7\u7199\u660E\u5E1D", face: 1751, attr: "11", job: "2", rare: 1, nskill: 101751, uskill: 201751, maxLvl: 100, year: 2015, evo: "0-1751#30-1751#50-1751" },
    { id: 1752, name: "\u5510\u592A\u6708\u5B97", face: 1752, attr: "8", job: "5", rare: 1, nskill: 101752, uskill: 201752, maxLvl: 100, year: 2015, evo: "0-1752#30-1752#50-1752" },
    { id: 1753, name: "\u79E6\u59CB\u7075\u7687", face: 1753, attr: "10", job: "6", rare: 1, nskill: 101753, uskill: 201753, maxLvl: 100, year: 2015, evo: "0-1753#30-1753#50-1753" },
    { id: 1754, name: "\u6210\u5409\u601D\u86EE", face: 1754, attr: "2", job: "5", rare: 1, nskill: 101754, uskill: 201754, maxLvl: 100, year: 2015, evo: "0-1754#30-1754#50-1754" },
    { id: 1755, name: "\u6B66\u672B\u5A18", face: 1755, attr: "20", job: "1", rare: 1, nskill: 101755, uskill: 201755, maxLvl: 100, year: 2015, evo: "0-1755#30-1755#50-1755" },
    { id: 1756, name: "\u4E03\u5BBF\xB7\u9752\u9F99", face: 1756, attr: "9", job: "5", rare: 4, nskill: 101756, uskill: 201756, maxLvl: 100, year: 2015, evo: "0-1756#30-1756#50-1756" },
    { id: 1757, name: "\u4E03\u5BBF\xB7\u7075\u9752\u9F99", face: 1757, attr: "24", job: "5", rare: 4, nskill: 101757, uskill: 201757, maxLvl: 100, year: 2015, evo: "0-1757#30-1757#50-1757" },
    { id: 1758, name: "\u591C\u591C", face: 1758, attr: "18", job: "7", rare: 3, nskill: 101758, uskill: 201758, maxLvl: 100, year: 2015, evo: "0-1758#30-1758#50-1758" },
    { id: 1759, name: "\u65E0\u5FE7", face: 1759, attr: "18", job: "7", rare: 4, nskill: 101759, uskill: 201759, maxLvl: 100, year: 2015, evo: "0-1759#30-1759#50-1759" },
    { id: 1760, name: "\u591C\u65E0\u5FE7", face: 1760, attr: "24", job: "7", rare: 4, nskill: 101760, uskill: 201760, maxLvl: 100, year: 2015, evo: "0-1760#30-1760#50-1760" },
    { id: 1761, name: "\u591C\u65E0\u5FE7", face: 1761, attr: "24", job: "7", rare: 4, nskill: 101761, uskill: 201761, maxLvl: 100, year: 2015, evo: "0-1761#30-1761#50-1761" },
    { id: 1762, name: "\u65E0\u53CC\u6B66\u5C06", face: 1762, attr: "4", job: "1", rare: 4, nskill: 101762, uskill: 201762, maxLvl: 100, year: 2015, evo: "0-1762#30-1762#50-1762" },
    { id: 1763, name: "\u65E0\u53CC\u6218\u795E", face: 1763, attr: "24", job: "1", rare: 4, nskill: 101763, uskill: 201763, maxLvl: 100, year: 2015, evo: "0-1763#30-1763#50-1763" },
    { id: 1764, name: "\u6781\u8000\u65F6\u7A7A\xB7\u6218\u9F99", face: 1764, attr: "9", job: "1", rare: 4, nskill: 101764, uskill: 201764, maxLvl: 100, year: 2015, evo: "0-1764#30-1764#50-1764" },
    { id: 1765, name: "\u6781\u8000\u65F6\u7A7A\xB7\u5723\u9F99", face: 1765, attr: "25", job: "1", rare: 4, nskill: 101765, uskill: 201765, maxLvl: 100, year: 2015, evo: "0-1765#30-1765#50-1765" },
    { id: 1766, name: "\u9668\u706D\u65F6\u7A7A\xB7\u6218\u9F99", face: 1766, attr: "9", job: "1", rare: 4, nskill: 101766, uskill: 201766, maxLvl: 100, year: 2015, evo: "0-1766#30-1766#50-1766" },
    { id: 1767, name: "\u9668\u706D\u65F6\u7A7A\xB7\u5723\u9F99", face: 1767, attr: "24", job: "1", rare: 4, nskill: 101767, uskill: 201767, maxLvl: 100, year: 2015, evo: "0-1767#30-1767#50-1767" },
    { id: 1768, name: "\u65E5\u708E\xB7\u6731\u96C0", face: 1768, attr: "4", job: "2", rare: 4, nskill: 101768, uskill: 201768, maxLvl: 100, year: 2015, evo: "0-1768#30-1768#50-1768" },
    { id: 1769, name: "\u65E5\u708E\xB7\u70BD\u6731\u96C0", face: 1769, attr: "23", job: "2", rare: 4, nskill: 101769, uskill: 201769, maxLvl: 100, year: 2015, evo: "0-1769#30-1769#50-1769" },
    { id: 1770, name: "\u661F\u6D1B", face: 1770, attr: "6", job: "1", rare: 4, nskill: 101770, uskill: 201770, maxLvl: 100, year: 2015, evo: "0-1770#30-1770#50-1770" },
    { id: 1771, name: "\u795E\u738B\xB7\u661F\u6D1B", face: 1771, attr: "24", job: "1", rare: 4, nskill: 101771, uskill: 201771, maxLvl: 100, year: 2015, evo: "0-1771#30-1771#50-1771" },
    { id: 1772, name: "\u5317\u51A5\xB7\u7384\u6B66", face: 1772, attr: "2", job: "6", rare: 4, nskill: 101772, uskill: 201772, maxLvl: 100, year: 2015, evo: "0-1772#30-1772#50-1772" },
    { id: 1773, name: "\u5317\u51A5\xB7\u9547\u7384\u6B66", face: 1773, attr: "21", job: "6", rare: 4, nskill: 101773, uskill: 201773, maxLvl: 100, year: 2015, evo: "0-1773#30-1773#50-1773" },
    { id: 1774, name: "1\u4E07\u7ECF\u9A8C\u602A\u602A", face: 1774, attr: "18", job: "1", rare: 3, nskill: 101774, uskill: 201774, maxLvl: 100, year: 2015, evo: "0-1774#30-1774#50-1774" },
    { id: 1775, name: "3\u4E07\u7ECF\u9A8C\u602A\u602A", face: 1775, attr: "18", job: "1", rare: 3, nskill: 101775, uskill: 201775, maxLvl: 100, year: 2015, evo: "0-1775#30-1775#50-1775" },
    { id: 1776, name: "10\u4E07\u7ECF\u9A8C\u602A\u602A", face: 1776, attr: "18", job: "1", rare: 3, nskill: 101776, uskill: 201776, maxLvl: 100, year: 2015, evo: "0-1776#30-1776#50-1776" },
    { id: 1777, name: "30\u4E07\u7ECF\u9A8C\u602A\u602A", face: 1777, attr: "18", job: "1", rare: 3, nskill: 101777, uskill: 201777, maxLvl: 100, year: 2015, evo: "0-1777#30-1777#50-1777" },
    { id: 1778, name: "\u840C\u4E5D\u6212", face: 1778, attr: "15", job: "6", rare: 1, nskill: 101778, uskill: 201778, maxLvl: 100, year: 2015, evo: "0-1778#30-1778#50-1778" },
    { id: 1779, name: "\u706B\u7334\u738B", face: 1779, attr: "20", job: "1", rare: 1, nskill: 101779, uskill: 201779, maxLvl: 100, year: 2015, evo: "0-1779#30-1779#50-1779" },
    { id: 1780, name: "\u96F6\u9F99\u9A6C", face: 1780, attr: "12", job: "3", rare: 1, nskill: 101780, uskill: 201780, maxLvl: 100, year: 2015, evo: "0-1780#30-1780#50-1780" },
    { id: 1781, name: "\u591C\u5C0F\u6C99", face: 1781, attr: "1", job: "5", rare: 1, nskill: 101781, uskill: 201781, maxLvl: 100, year: 2015, evo: "0-1781#30-1781#50-1781" },
    { id: 1782, name: "\u8FB0\u4E09\u85CF", face: 1782, attr: "11", job: "2", rare: 1, nskill: 101782, uskill: 201782, maxLvl: 100, year: 2015, evo: "0-1782#30-1782#50-1782" },
    { id: 1783, name: "\u77AC\u6740\xB7\u5343\u9E1F\u4E38", face: 1783, attr: "5", job: "1", rare: 4, nskill: 101783, uskill: 201783, maxLvl: 100, year: 2015, evo: "0-1783#30-1783#50-1783" },
    { id: 1784, name: "\u77AC\u6740\xB7\u9B3C\u5F71\u5343\u9E1F", face: 1784, attr: "24", job: "1", rare: 4, nskill: 101784, uskill: 201784, maxLvl: 100, year: 2015, evo: "0-1784#30-1784#50-1784" },
    { id: 1785, name: "\u77AC\u6740\xB7\u9B3C\u5F71\u5343\u9E1F", face: 1785, attr: "24", job: "1", rare: 4, nskill: 101785, uskill: 201785, maxLvl: 100, year: 2015, evo: "0-1785#30-1785#50-1785" },
    { id: 1786, name: "\u661F\u8292\xB7\u9E92\u9E9F", face: 1786, attr: "20", job: "7", rare: 4, nskill: 101786, uskill: 201786, maxLvl: 100, year: 2015, evo: "0-1786#30-1786#50-1786" },
    { id: 1787, name: "\u661F\u8292\xB7\u7389\u9E92\u9E9F", face: 1787, attr: "25", job: "7", rare: 4, nskill: 101787, uskill: 201787, maxLvl: 100, year: 2015, evo: "0-1787#30-1787#50-1787" },
    { id: 1788, name: "\u767E\u53D8\xB7\u5E7B\u7687", face: 1788, attr: "17", job: "5", rare: 4, nskill: 101788, uskill: 201788, maxLvl: 100, year: 2015, evo: "0-1788#30-1788#50-1788" },
    { id: 1789, name: "\u767E\u53D8\u738B\xB7\u5E7B\u7687", face: 1789, attr: "23", job: "5", rare: 4, nskill: 101789, uskill: 201789, maxLvl: 100, year: 2015, evo: "0-1789#30-1789#50-1789" },
    { id: 1790, name: "\u67AA\u68B0\u5143\u9996", face: 1790, attr: "13", job: "3", rare: 4, nskill: 101790, uskill: 201790, maxLvl: 100, year: 2015, evo: "0-1790#30-1790#50-1790" },
    { id: 1791, name: "\u673A\u68B0\u5143\u9996", face: 1791, attr: "24", job: "3", rare: 4, nskill: 101791, uskill: 201791, maxLvl: 100, year: 2015, evo: "0-1791#30-1791#50-1791" },
    { id: 1792, name: "\u5446\u840C\u753B\u5BB6*\u5E7B", face: 1792, attr: "17", job: "5", rare: 1, nskill: 101792, uskill: 201792, maxLvl: 100, year: 2015, evo: "0-1792#30-1792#50-1792" },
    { id: 1793, name: "\u6363\u86CB\u98DE\u884C\u5458*\u7A7A", face: 1793, attr: "12", job: "3", rare: 1, nskill: 101793, uskill: 201793, maxLvl: 100, year: 2015, evo: "0-1793#30-1793#50-1793" },
    { id: 1794, name: "\u8BDD\u5520\u9B54\u672F\u5E08*\u754C", face: 1794, attr: "16", job: "2", rare: 1, nskill: 101794, uskill: 201794, maxLvl: 100, year: 2015, evo: "0-1794#30-1794#50-1794" },
    { id: 1795, name: "\u50B2\u5A07\u4FA6\u63A2*\u5143", face: 1795, attr: "11", job: "6", rare: 1, nskill: 101795, uskill: 201795, maxLvl: 100, year: 2015, evo: "0-1795#30-1795#50-1795" },
    { id: 1796, name: "\u9738\u9053\u8B66\u957F*\u51A5", face: 1796, attr: "8", job: "1", rare: 1, nskill: 101796, uskill: 201796, maxLvl: 100, year: 2015, evo: "0-1796#30-1796#50-1796" },
    { id: 1797, name: "\u4E3B\u5BB0\u8005\xB7\u8BFA\u4E9A", face: 1797, attr: "16", job: "2", rare: 4, nskill: 101797, uskill: 201797, maxLvl: 100, year: 2015, evo: "0-1797#30-1797#50-1797" },
    { id: 1798, name: "\u65F6\u95F4\u4E3B\u5BB0\xB7\u8BFA\u4E9A", face: 1798, attr: "26", job: "2", rare: 4, nskill: 101798, uskill: 201798, maxLvl: 100, year: 2015, evo: "0-1798#30-1798#50-1798" },
    { id: 1799, name: "\u6B66\u6781\xB7\u529F\u592B\u718A\u732B", face: 1799, attr: "14", job: "5", rare: 4, nskill: 101799, uskill: 201799, maxLvl: 100, year: 2015, evo: "0-1799#30-1799#50-1799" },
    { id: 1800, name: "\u6B66\u6781\xB7\u76D6\u4E16\u718A\u732B", face: 1800, attr: "21", job: "5", rare: 4, nskill: 101800, uskill: 201800, maxLvl: 100, year: 2015, evo: "0-1800#30-1800#50-1800" },
    { id: 1801, name: "\u8FDC\u53E4\u5C0F\u68B5", face: 1801, attr: "12", job: "1", rare: 1, nskill: 101801, uskill: 201801, maxLvl: 100, year: 2015, evo: "0-1801#30-1801#50-1801" },
    { id: 1802, name: "\u5C0F\u7384", face: 1802, attr: "16", job: "5", rare: 3, nskill: 101802, uskill: 201802, maxLvl: 100, year: 2015, evo: "0-1802#30-1802#50-1802" },
    { id: 1803, name: "\u7384\u7687", face: 1803, attr: "16", job: "5", rare: 3, nskill: 101803, uskill: 201803, maxLvl: 100, year: 2015, evo: "0-1803#30-1803#50-1803" },
    { id: 1804, name: "\u795E\u7075\u7384\u7687", face: 1804, attr: "26", job: "5", rare: 4, nskill: 101804, uskill: 201804, maxLvl: 100, year: 2015, evo: "0-1804#30-1804#50-1804" },
    { id: 1805, name: "\u8FDC\u53E4\u5C0F\u7384", face: 1805, attr: "16", job: "5", rare: 1, nskill: 101805, uskill: 201805, maxLvl: 100, year: 2015, evo: "0-1805#30-1805#50-1805" },
    { id: 1806, name: "\u5929\u7FFC\xB7\u5149\u660E\u72EE\u738B", face: 1806, attr: "11", job: "6", rare: 4, nskill: 101806, uskill: 201806, maxLvl: 100, year: 2015, evo: "0-1806#30-1806#50-1806" },
    { id: 1807, name: "\u5723\u7FFC\xB7\u5149\u660E\u72EE\u738B", face: 1807, attr: "25", job: "6", rare: 4, nskill: 101807, uskill: 201807, maxLvl: 100, year: 2015, evo: "0-1807#30-1807#50-1807" },
    { id: 1808, name: "\u5C0A\u4E0A", face: 1808, attr: "12", job: "3", rare: 4, nskill: 101808, uskill: 201808, maxLvl: 100, year: 2015, evo: "0-1808#30-1808#50-1808" },
    { id: 1809, name: "\u753B\u4ED9\u5C0A\u4E0A", face: 1809, attr: "26", job: "3", rare: 4, nskill: 101809, uskill: 201809, maxLvl: 100, year: 2015, evo: "0-1809#30-1809#50-1809" },
    { id: 1810, name: "\u7075\u513F", face: 1810, attr: "3", job: "2", rare: 4, nskill: 101810, uskill: 201810, maxLvl: 100, year: 2015, evo: "0-1810#30-1810#50-1810" },
    { id: 1811, name: "\u9F99\u7075\u513F", face: 1811, attr: "22", job: "2", rare: 4, nskill: 101811, uskill: 201811, maxLvl: 100, year: 2015, evo: "0-1811#30-1811#50-1811" },
    { id: 1812, name: "\u8BFA\u4E00\u4E00", face: 1812, attr: "19", job: "6", rare: 1, nskill: 101812, uskill: 201812, maxLvl: 100, year: 2015, evo: "0-1812#30-1812#50-1812" },
    { id: 1813, name: "\u7384\u9704", face: 1813, attr: "3", job: "9", rare: 4, nskill: 101813, uskill: 201813, maxLvl: 100, year: 2015, evo: "0-1813#30-1813#50-1813" },
    { id: 1814, name: "\u9F99\u7384\u9704", face: 1814, attr: "22", job: "9", rare: 4, nskill: 101814, uskill: 201814, maxLvl: 100, year: 2015, evo: "0-1814#30-1814#50-1814" },
    { id: 1815, name: "\u9713\u5A1C\u5A1C", face: 1815, attr: "19", job: "2", rare: 1, nskill: 101815, uskill: 201815, maxLvl: 100, year: 2015, evo: "0-1815#30-1815#50-1815" },
    { id: 1816, name: "\u5154\u795E", face: 1816, attr: "4", job: "7", rare: 4, nskill: 101816, uskill: 201816, maxLvl: 100, year: 2015, evo: "0-1816#30-1816#50-1816" },
    { id: 1817, name: "\u706B\u6708\u5154\u795E", face: 1817, attr: "23", job: "7", rare: 4, nskill: 101817, uskill: 201817, maxLvl: 100, year: 2015, evo: "0-1817#30-1817#50-1817" },
    { id: 1818, name: "\u708E\xB7\u4E0D\u6B7B\u661F", face: 1818, attr: "4", job: "6", rare: 4, nskill: 101818, uskill: 201818, maxLvl: 100, year: 2015, evo: "0-1818#30-1818#50-1818" },
    { id: 1819, name: "\u708E\u9B42\xB7\u4E0D\u6B7B\u661F", face: 1819, attr: "23", job: "6", rare: 4, nskill: 101819, uskill: 201819, maxLvl: 100, year: 2015, evo: "0-1819#30-1819#50-1819" },
    { id: 1820, name: "\u68B5\u5929", face: 1820, attr: "12", job: "1", rare: 4, nskill: 101820, uskill: 201820, maxLvl: 100, year: 2015, evo: "0-1820#30-1820#50-1820" },
    { id: 1821, name: "\u547D\u8FD0\u68B5\u5929", face: 1821, attr: "26", job: "1", rare: 4, nskill: 101821, uskill: 201821, maxLvl: 100, year: 2015, evo: "0-1821#30-1821#50-1821" },
    { id: 1822, name: "\u5965\u4E01", face: 1822, attr: "20", job: "6", rare: 4, nskill: 101822, uskill: 201822, maxLvl: 100, year: 2015, evo: "0-1822#30-1822#50-1822" },
    { id: 1823, name: "\u5B88\u62A4\u795E\u5965\u4E01", face: 1823, attr: "26", job: "6", rare: 4, nskill: 101823, uskill: 201823, maxLvl: 100, year: 2015, evo: "0-1823#30-1823#50-1823" },
    { id: 1824, name: "\u5C0F\u68B5", face: 1824, attr: "12", job: "1", rare: 4, nskill: 101824, uskill: 201824, maxLvl: 100, year: 2015, evo: "0-1824#30-1824#50-1824" },
    { id: 1825, name: "\u5929\u7167\u6708\u795E\xB7\u7075\u98CE", face: 1825, attr: "25", job: "1", rare: 4, nskill: 101825, uskill: 201825, maxLvl: 100, year: 2015, evo: "0-1825#20-1825#50-1825" },
    { id: 1826, name: "\u51B7\u5496\u5561", face: 1826, attr: "20", job: "1", rare: 4, nskill: 101826, uskill: 201826, maxLvl: 100, year: 2015, evo: "0-1826#20-1826#50-1826" },
    { id: 1827, name: "4399\u51B7\u5496\u5561", face: 1827, attr: "25", job: "1", rare: 4, nskill: 101827, uskill: 201827, maxLvl: 100, year: 2015, evo: "0-1827#20-1827#50-1827" },
    { id: 1828, name: "\u4E3B\u5BB0\u8005\xB7\u9F99\u708E", face: 1828, attr: "20", job: "5", rare: 4, nskill: 101828, uskill: 201828, maxLvl: 100, year: 2015, evo: "0-1828#20-1828#50-1828" },
    { id: 1829, name: "\u529B\u91CF\u4E3B\u5BB0\xB7\u9F99\u708E", face: 1829, attr: "26", job: "5", rare: 4, nskill: 101829, uskill: 201829, maxLvl: 100, year: 2015, evo: "0-1829#20-1829#50-1829" },
    { id: 1830, name: "\u795E\u70BD\xB7\u6D41\u7130\u970D\u5C14", face: 1830, attr: "4", job: "2", rare: 4, nskill: 101830, uskill: 201830, maxLvl: 100, year: 2015, evo: "0-1830#30-1830#50-1830" },
    { id: 1831, name: "\u795E\u70BD\xB7\u5723\u7130\u970D\u5C14", face: 1831, attr: "23", job: "2", rare: 4, nskill: 101831, uskill: 201831, maxLvl: 100, year: 2015, evo: "0-1831#30-1831#50-1831" },
    { id: 1832, name: "\u5C0F\u592A\u5B50", face: 1832, attr: "4", job: "1", rare: 4, nskill: 101832, uskill: 201832, maxLvl: 100, year: 2015, evo: "0-1832#30-1832#50-1832" },
    { id: 1833, name: "\u6DF7\u5929\u592A\u5B50", face: 1833, attr: "23", job: "1", rare: 4, nskill: 101833, uskill: 201833, maxLvl: 100, year: 2015, evo: "0-1833#30-1833#50-1833" },
    { id: 1834, name: "\u82B1\u75F4\u5076", face: 1834, attr: "19", job: "5", rare: 1, nskill: 101834, uskill: 201834, maxLvl: 100, year: 2015, evo: "0-1834#30-1834#50-1834" },
    { id: 1835, name: "\u7F9E\u7F9E\u5076", face: 1835, attr: "19", job: "2", rare: 1, nskill: 101835, uskill: 201835, maxLvl: 100, year: 2015, evo: "0-1835#30-1835#50-1835" },
    { id: 1836, name: "\u7206\u7206\u5076", face: 1836, attr: "19", job: "1", rare: 1, nskill: 101836, uskill: 201836, maxLvl: 100, year: 2015, evo: "0-1836#30-1836#50-1836" },
    { id: 1837, name: "\u50BB\u7B11\u5076", face: 1837, attr: "19", job: "6", rare: 1, nskill: 101837, uskill: 201837, maxLvl: 100, year: 2015, evo: "0-1837#30-1837#50-1837" },
    { id: 1838, name: "\u9177\u9177\u5076", face: 1838, attr: "19", job: "3", rare: 1, nskill: 101838, uskill: 201838, maxLvl: 100, year: 2015, evo: "0-1838#30-1838#50-1838" },
    { id: 1839, name: "\u9547\u5854\u5C06\u519B", face: 1839, attr: "4", job: "5", rare: 3, nskill: 101839, uskill: 201839, maxLvl: 100, year: 2015, evo: "0-1839#30-1839#50-1839" },
    { id: 1840, name: "\u9547\u5854\u5929\u738B", face: 1840, attr: "23", job: "5", rare: 3, nskill: 101840, uskill: 201840, maxLvl: 100, year: 2015, evo: "0-1840#30-1840#50-1840" },
    { id: 1841, name: "\u597D\u5947\u5076", face: 1841, attr: "19", job: "1", rare: 1, nskill: 101841, uskill: 201841, maxLvl: 100, year: 2015, evo: "0-1841#30-1841#50-1841" },
    { id: 1842, name: "\u8D2A\u5403\u5076", face: 1842, attr: "19", job: "6", rare: 1, nskill: 101842, uskill: 201842, maxLvl: 100, year: 2015, evo: "0-1842#30-1842#50-1842" },
    { id: 1843, name: "\u840C\u840C\u5076", face: 1843, attr: "19", job: "2", rare: 1, nskill: 101843, uskill: 201843, maxLvl: 100, year: 2015, evo: "0-1843#30-1843#50-1843" },
    { id: 1844, name: "\u54ED\u54ED\u5076", face: 1844, attr: "19", job: "5", rare: 1, nskill: 101844, uskill: 201844, maxLvl: 100, year: 2015, evo: "0-1844#30-1844#50-1844" },
    { id: 1845, name: "\u65E0\u8BED\u5076", face: 1845, attr: "19", job: "3", rare: 1, nskill: 101845, uskill: 201845, maxLvl: 100, year: 2015, evo: "0-1845#30-1845#50-1845" },
    { id: 1846, name: "\u4E3B\u5BB0\u8005\xB7\u4FEE\u5C14", face: 1846, attr: "18", job: "1", rare: 4, nskill: 101846, uskill: 201846, maxLvl: 100, year: 2015, evo: "0-1846#30-1846#50-1846" },
    { id: 1847, name: "\u662F\u975E\u4E3B\u5BB0\xB7\u4FEE\u5C14", face: 1847, attr: "26", job: "1", rare: 4, nskill: 101847, uskill: 201847, maxLvl: 100, year: 2015, evo: "0-1847#30-1847#50-1847" },
    { id: 1848, name: "\u6D41\u513F", face: 1848, attr: "11", job: "6", rare: 4, nskill: 101848, uskill: 201848, maxLvl: 100, year: 2015, evo: "0-1848#30-1848#50-1848" },
    { id: 1849, name: "\u8FE6\u6D41\u513F", face: 1849, attr: "25", job: "6", rare: 4, nskill: 101849, uskill: 201849, maxLvl: 100, year: 2015, evo: "0-1849#30-1849#50-1849" },
    { id: 1850, name: "\u7085\u7085\u8759\u8760", face: 1850, attr: "8", job: "1", rare: 1, nskill: 101850, uskill: 201850, maxLvl: 100, year: 2015, evo: "0-1850#30-1850#50-1850" },
    { id: 1851, name: "\u6DF7\u5143\xB7\u771F\u9F99", face: 1851, attr: "9", job: "1", rare: 4, nskill: 101851, uskill: 201851, maxLvl: 100, year: 2015, evo: "0-1851#30-1851#50-1851" },
    { id: 1852, name: "\u6DF7\u5143\u5929\u547D\xB7\u771F\u9F99", face: 1852, attr: "21", job: "1", rare: 4, nskill: 101852, uskill: 201852, maxLvl: 100, year: 2015, evo: "0-1852#30-1852#50-1852" },
    { id: 1853, name: "\u5C0F\u9C7C\u513F", face: 1853, attr: "3", job: "5", rare: 3, nskill: 101853, uskill: 201853, maxLvl: 100, year: 2015, evo: "0-1853#30-1853#50-1853" },
    { id: 1854, name: "\u6728\u9C7C", face: 1854, attr: "22", job: "5", rare: 3, nskill: 101854, uskill: 201854, maxLvl: 100, year: 2015, evo: "0-1854#30-1854#50-1854" },
    { id: 1855, name: "\u601D\u603B", face: 1855, attr: "3", job: "1", rare: 3, nskill: 101855, uskill: 201855, maxLvl: 100, year: 2015, evo: "0-1855#30-1855#50-1855" },
    { id: 1856, name: "\u601D\u8033\u603B", face: 1856, attr: "22", job: "1", rare: 3, nskill: 101856, uskill: 201856, maxLvl: 100, year: 2015, evo: "0-1856#30-1856#50-1856" },
    { id: 1857, name: "\u5996\u5343\u9AA8", face: 1857, attr: "17", job: "8", rare: 4, nskill: 101857, uskill: 201857, maxLvl: 100, year: 2015, evo: "0-1857#30-1857#50-1857" },
    { id: 1858, name: "\u5996\u795E\u5343\u9AA8", face: 1858, attr: "26", job: "8", rare: 4, nskill: 101858, uskill: 201858, maxLvl: 100, year: 2015, evo: "0-1858#30-1858#50-1858" },
    { id: 1859, name: "\u4E09\u95EA\u771F\u4EBA", face: 1859, attr: "12", job: "1", rare: 4, nskill: 101859, uskill: 201859, maxLvl: 100, year: 2015, evo: "0-1859#30-1859#50-1859" },
    { id: 1860, name: "\u516D\u95EA\u4ED9\u4EBA", face: 1860, attr: "22", job: "1", rare: 4, nskill: 101860, uskill: 201860, maxLvl: 100, year: 2015, evo: "0-1860#30-1860#50-1860" },
    { id: 1861, name: "\u5C0F\u9AA8", face: 1861, attr: "19", job: "2", rare: 1, nskill: 101861, uskill: 201861, maxLvl: 100, year: 2015, evo: "0-1861#30-1861#50-1861" },
    { id: 1862, name: "\u8F6E\u56DE", face: 1862, attr: "2", job: "6", rare: 4, nskill: 101862, uskill: 201862, maxLvl: 100, year: 2015, evo: "0-1862#30-1862#50-1862" },
    { id: 1863, name: "\u516D\u9053\u8F6E\u56DE", face: 1863, attr: "21", job: "6", rare: 4, nskill: 101863, uskill: 201863, maxLvl: 100, year: 2015, evo: "0-1863#30-1863#50-1863" },
    { id: 1864, name: "\u9E9F\u5C11\u5E05", face: 1864, attr: "17", job: "3", rare: 4, nskill: 101864, uskill: 201864, maxLvl: 100, year: 2015, evo: "0-1864#30-1864#50-1864" },
    { id: 1865, name: "\u9E92\u9E9F\u5C11\u5E05", face: 1865, attr: "26", job: "3", rare: 4, nskill: 101865, uskill: 201865, maxLvl: 100, year: 2015, evo: "0-1865#30-1865#50-1865" },
    { id: 1866, name: "\u4E3B\u5BB0\u8005\xB7\u5E1D\u91CA\u5929", face: 1866, attr: "11", job: "3", rare: 4, nskill: 101866, uskill: 201866, maxLvl: 100, year: 2015, evo: "0-1866#30-1866#50-1866" },
    { id: 1867, name: "\u667A\u6167\u4E3B\u5BB0\xB7\u5E1D\u91CA\u5929", face: 1867, attr: "26", job: "3", rare: 4, nskill: 101867, uskill: 201867, maxLvl: 100, year: 2015, evo: "0-1867#30-1867#50-1867" },
    { id: 1868, name: "\u7075\u7130\u517D", face: 1868, attr: "8", job: "5", rare: 4, nskill: 101868, uskill: 201868, maxLvl: 100, year: 2015, evo: "0-1868#30-1868#50-1868" },
    { id: 1869, name: "\u6697\u7075\u7130\u517D", face: 1869, attr: "24", job: "5", rare: 4, nskill: 101869, uskill: 201869, maxLvl: 100, year: 2015, evo: "0-1869#30-1869#50-1869" },
    { id: 1870, name: "\u8FF7\u4F60\u8BFA", face: 1870, attr: "19", job: "2", rare: 1, nskill: 101870, uskill: 201870, maxLvl: 100, year: 2015, evo: "0-1870#30-1870#50-1870" },
    { id: 1871, name: "\u6D4E\u516C", face: 1871, attr: "11", job: "2", rare: 4, nskill: 101871, uskill: 201871, maxLvl: 100, year: 2015, evo: "0-1871#30-1871#50-1871" },
    { id: 1872, name: "\u964D\u9B54\u6D4E\u516C", face: 1872, attr: "25", job: "2", rare: 4, nskill: 101872, uskill: 201872, maxLvl: 100, year: 2015, evo: "0-1872#30-1872#50-1872" },
    { id: 1873, name: "\u708E\u4E4B\u6781\xB7\u4E0D\u7834", face: 1873, attr: "4", job: "2", rare: 4, nskill: 101873, uskill: 201873, maxLvl: 100, year: 2015, evo: "0-1873#30-1873#50-1873" },
    { id: 1874, name: "\u795E\u708E\u4E4B\u6781\xB7\u4E0D\u7834", face: 1874, attr: "23", job: "2", rare: 4, nskill: 101874, uskill: 201874, maxLvl: 100, year: 2015, evo: "0-1874#30-1874#50-1874" },
    { id: 1875, name: "\u5C0F\u4E00", face: 1875, attr: "14", job: "9", rare: 4, nskill: 101875, uskill: 201875, maxLvl: 100, year: 2015, evo: "0-1875#30-1875#50-1875" },
    { id: 1876, name: "\u4E00\u9E23", face: 1876, attr: "14", job: "9", rare: 4, nskill: 101876, uskill: 201876, maxLvl: 100, year: 2015, evo: "0-1876#30-1876#50-1876" },
    { id: 1877, name: "\u5E1D\u4E00\u9E23", face: 1877, attr: "26", job: "9", rare: 4, nskill: 101877, uskill: 201877, maxLvl: 100, year: 2015, evo: "0-1877#30-1877#50-1877" },
    { id: 1878, name: "\u846B\u82A6\u5C0F\u5B50", face: 1878, attr: "2", job: "5", rare: 4, nskill: 101878, uskill: 201878, maxLvl: 100, year: 2015, evo: "0-1878#30-1878#50-1878" },
    { id: 1879, name: "\u846B\u82A6\u91D1\u521A", face: 1879, attr: "21", job: "5", rare: 4, nskill: 101879, uskill: 201879, maxLvl: 100, year: 2015, evo: "0-1879#30-1879#50-1879" },
    { id: 1880, name: "Mr\u8D85", face: 1880, attr: "4", job: "7", rare: 4, nskill: 101880, uskill: 201880, maxLvl: 100, year: 2015, evo: "0-1880#30-1880#50-1880" },
    { id: 1881, name: "Super\u8D85", face: 1881, attr: "26", job: "7", rare: 4, nskill: 101881, uskill: 201881, maxLvl: 100, year: 2015, evo: "0-1881#30-1881#50-1881" },
    { id: 1882, name: "\u5927\u5A03", face: 1882, attr: "19", job: "5", rare: 1, nskill: 101882, uskill: 201882, maxLvl: 100, year: 2015, evo: "0-1882#30-1882#50-1882" },
    { id: 1883, name: "\u4E8C\u5A03", face: 1883, attr: "19", job: "5", rare: 1, nskill: 101883, uskill: 201883, maxLvl: 100, year: 2015, evo: "0-1883#30-1883#50-1883" },
    { id: 1884, name: "\u4E09\u5A03", face: 1884, attr: "19", job: "5", rare: 1, nskill: 101884, uskill: 201884, maxLvl: 100, year: 2015, evo: "0-1884#30-1884#50-1884" },
    { id: 1885, name: "\u56DB\u5A03", face: 1885, attr: "19", job: "5", rare: 1, nskill: 101885, uskill: 201885, maxLvl: 100, year: 2015, evo: "0-1885#30-1885#50-1885" },
    { id: 1886, name: "\u4E94\u5A03", face: 1886, attr: "19", job: "5", rare: 1, nskill: 101886, uskill: 201886, maxLvl: 100, year: 2015, evo: "0-1886#30-1886#50-1886" },
    { id: 1887, name: "\u516D\u5A03", face: 1887, attr: "19", job: "5", rare: 1, nskill: 101887, uskill: 201887, maxLvl: 100, year: 2015, evo: "0-1887#30-1887#50-1887" },
    { id: 1888, name: "\u4E03\u5A03", face: 1888, attr: "19", job: "5", rare: 1, nskill: 101888, uskill: 201888, maxLvl: 100, year: 2015, evo: "0-1888#30-1888#50-1888" },
    { id: 1889, name: "\u4E3B\u5BB0\u8005\xB7\u963F\u745E\u65AF", face: 1889, attr: "2", job: "6", rare: 4, nskill: 101889, uskill: 201889, maxLvl: 100, year: 2015, evo: "0-1889#30-1889#50-1889" },
    { id: 1890, name: "\u751F\u547D\u4E3B\u5BB0\xB7\u963F\u745E\u65AF", face: 1890, attr: "26", job: "6", rare: 4, nskill: 101890, uskill: 201890, maxLvl: 100, year: 2015, evo: "0-1890#30-1890#50-1890" },
    { id: 1891, name: "\u4E09\u5200", face: 1891, attr: "8", job: "3", rare: 4, nskill: 101891, uskill: 201891, maxLvl: 100, year: 2015, evo: "0-1891#30-1891#50-1891" },
    { id: 1892, name: "\u4E09\u5200\u6D41", face: 1892, attr: "24", job: "3", rare: 4, nskill: 101892, uskill: 201892, maxLvl: 100, year: 2015, evo: "0-1892#30-1892#50-1892" },
    { id: 1893, name: "\u8D85\u795E\u6218\u9F99", face: 1893, attr: "9", job: "3", rare: 4, nskill: 101893, uskill: 201893, maxLvl: 100, year: 2015, evo: "0-1893#30-1893#50-1893" },
    { id: 1894, name: "\u8D85\u795E\u5723\u9F99", face: 1894, attr: "26", job: "3", rare: 4, nskill: 101894, uskill: 201894, maxLvl: 100, year: 2015, evo: "0-1894#30-1894#50-1894" },
    { id: 1895, name: "\u6597\u7F57", face: 1895, attr: "6", job: "2", rare: 4, nskill: 101895, uskill: 201895, maxLvl: 100, year: 2015, evo: "0-1895#30-1895#50-1895" },
    { id: 1896, name: "\u9B42\u6597\u7F57", face: 1896, attr: "26", job: "2", rare: 4, nskill: 101896, uskill: 201896, maxLvl: 100, year: 2015, evo: "0-1896#30-1896#50-1896" },
    { id: 10059, name: "\u77F3\u6492\u53E4\u7279", face: 10059, attr: "2", job: "6", rare: 3, nskill: 100061, uskill: 200061, maxLvl: 100, evo: "0-10059#20-10059#50-10059" },
    { id: 10064, name: "\u77F3\u7206\u7532\u5409\u65AF", face: 10064, attr: "4", job: "5", rare: 3, nskill: 100064, uskill: 200064, maxLvl: 100, evo: "0-10064#20-10064#50-10064" },
    { id: 10106, name: "\u77F3\u5BD2\u51B0\u9A91\u58EB", face: 10106, attr: "10", job: "5", rare: 3, nskill: 100106, uskill: 200106, maxLvl: 100, evo: "0-10106#20-10106#50-10106" },
    { id: 10366, name: "\u77F3\u50CF\u6B66\u6708\u5929", face: 10366, attr: "14", job: "6", rare: 1, nskill: 100366, uskill: 200366, maxLvl: 100, evo: "0-10366#30-10366#50-10366" },
    { id: 10602, name: "\u6CE1\u6CE1\u9E1F", face: 10602, attr: "15", job: "1", rare: 1, nskill: 100602, uskill: 200602, maxLvl: 100, evo: "0-10602#30-10603#50-10603" },
    { id: 10603, name: "\u706F\u6CE1\u96C0", face: 10603, attr: "15", job: "1", rare: 1, nskill: 100603, uskill: 200603, maxLvl: 100, evo: "0-10602#30-10603#50-10603" },
    { id: 11158, name: "\u591C\u9B54\u4E4B\u5B50BOSS", face: 11158, attr: "18", job: "13", rare: 3, nskill: 121158, uskill: 221158, maxLvl: 100, evo: "0-11158#30-11158#50-11158" },
    { id: 30275, name: "\u6218\u795E\u7FD4\u7FD4", face: 30275, attr: "4", job: "1", rare: 1, nskill: 100277, uskill: 210277, maxLvl: 100, evo: "0-275#20-276#50-277" },
    { id: 30276, name: "\u6218\u795E\u7FD4\u7FD4", face: 30276, attr: "4", job: "1", rare: 1, nskill: 100277, uskill: 210277, maxLvl: 100, evo: "0-275#20-276#50-277" },
    { id: 30277, name: "\u6218\u795E\u7FD4\u7FD4", face: 30277, attr: "4", job: "1", rare: 1, nskill: 100277, uskill: 210277, maxLvl: 100, evo: "0-275#20-276#50-277" },
    { id: 60061, name: "\u6492\u53E4\u7279", face: 60061, attr: "2", job: "6", rare: 3, nskill: 100061, uskill: 200061, maxLvl: 100, evo: "0-59#20-60#50-61" },
    { id: 60064, name: "\u7206\u7532\u5409\u65AF", face: 60064, attr: "4", job: "5", rare: 3, nskill: 100064, uskill: 200064, maxLvl: 100, evo: "0-62#20-63#50-64" },
    { id: 60067, name: "\u84DD\u6CE2\u8482", face: 60067, attr: "3", job: "3", rare: 3, nskill: 100067, uskill: 200067, maxLvl: 100, evo: "0-65#20-66#50-67" },
    { id: 60070, name: "\u6028\u6BD2\u7075\u5B9D", face: 60070, attr: "7", job: "2", rare: 3, nskill: 100070, uskill: 200070, maxLvl: 100, evo: "0-68#20-69#50-70" },
    { id: 60089, name: "\u72FC\u738B\u8428\u5C14\u65AF", face: 60089, attr: "1", job: "13", rare: 4, nskill: 110089, uskill: 210089, maxLvl: 100, year: 2015, evo: "0-60089#30-60089#50-60089" },
    { id: 60106, name: "\u5BD2\u51B0\u9A91\u58EB", face: 60106, attr: "10", job: "5", rare: 3, nskill: 100106, uskill: 200106, maxLvl: 100, evo: "0-104#20-105#50-106" },
    { id: 60194, name: "\u68A6\u9B54", face: 60194, attr: "8", job: "13", rare: 1, nskill: 110194, uskill: 210194, maxLvl: 100, evo: "0-60194#20-60194#50-60194" },
    { id: 60322, name: "\u6697\u5F71\u6240\u7F57", face: 60322, attr: "8", job: "1", rare: 3, nskill: 100322, uskill: 200322, maxLvl: 100, evo: "0-320#20-321#50-322" },
    { id: 60366, name: "\u77F3\u50CF\u6B66\u6708\u5929", face: 60366, attr: "14", job: "13", rare: 3, nskill: 110366, uskill: 210366, maxLvl: 100, evo: "0-60366#30-60366#50-60366" },
    { id: 60379, name: "\u5FCD\u8005\u6728\u6869", face: 60379, attr: "5", job: "1", rare: 1, nskill: 110379, uskill: 210379, maxLvl: 100, evo: "0-60379#20-60379#50-60379" },
    { id: 60380, name: "\u5F71\u5343\u9E1F\u4E38", face: 60380, attr: "5", job: "1", rare: 1, nskill: 110381, uskill: 210381, maxLvl: 100, evo: "0-60380#20-60380#50-60380" },
    { id: 60381, name: "\u5343\u9E1F\u4E38", face: 60381, attr: "5", job: "1", rare: 1, nskill: 110381, uskill: 210381, maxLvl: 100, evo: "0-60381#20-60381#50-60381" },
    { id: 60384, name: "\u6697\u5F71\u5927\u5E1D", face: 60384, attr: "8", job: "13", rare: 3, nskill: 130384, uskill: 231384, maxLvl: 100, evo: "0-60384#30-60384#50-60384" },
    { id: 60392, name: "\u6885\u82B1\u602A", face: 60392, attr: "14", job: "5", rare: 1, nskill: 110392, uskill: 210392, maxLvl: 100, evo: "0-60392#20-60392#50-60392" },
    { id: 60393, name: "\u529F\u592B\u718A\u732B", face: 60393, attr: "14", job: "5", rare: 1, nskill: 110393, uskill: 210393, maxLvl: 100, evo: "0-60393#20-60393#50-60393" },
    { id: 60396, name: "\u7075\u98CE", face: 60396, attr: "5", job: "13", rare: 1, nskill: 130396, uskill: 230396, maxLvl: 100, evo: "0-60396#30-60396#50-60396" },
    { id: 60419, name: "\u91D1\u7532\u5DE8\u718A", face: 60419, attr: "10", job: "1", rare: 1, nskill: 100419, uskill: 200419, maxLvl: 100, evo: "0-60419#20-60419#50-60419" },
    { id: 60452, name: "\u8299\u62C9\u6D1B", face: 60452, attr: "2", job: "4", rare: 1, nskill: 110452, uskill: 210452, maxLvl: 100, evo: "0-60452#20-60452#50-60452" },
    { id: 60547, name: "\u96F7\u514B\u8428", face: 60547, attr: "6", job: "2", rare: 3, nskill: 110547, uskill: 210547, maxLvl: 100, evo: "0-60547#20-60547#50-60547" },
    { id: 60553, name: "\u5361\u666E", face: 60553, attr: "10", job: "2", rare: 3, nskill: 110553, uskill: 210553, maxLvl: 100, evo: "0-60553#30-60553#50-60553" },
    { id: 60612, name: "\u795E\u65CF\u795E\u9F99", face: 60612, attr: "9", job: "13", rare: 4, nskill: 110612, uskill: 210612, maxLvl: 100, year: 2015, evo: "0-60612#30-60612#50-60612" },
    { id: 60614, name: "\u6B27\u5361\u65AF", face: 60614, attr: "12", job: "13", rare: 3, nskill: 110614, uskill: 210614, maxLvl: 100, evo: "0-60614#20-60614#50-60614" },
    { id: 60623, name: "\u6D77\u8482\u4E1D", face: 60623, attr: "3", job: "13", rare: 1, nskill: 110623, uskill: 210623, maxLvl: 100, evo: "0-60623#30-60623#50-60623" },
    { id: 60624, name: "\u66B4\u51FB\u56FE\u817E", face: 60624, attr: "3", job: "5", rare: 1, nskill: 110624, uskill: 210624, maxLvl: 100, evo: "0-60624#30-60624#50-60624" },
    { id: 60625, name: "\u95EA\u907F\u56FE\u817E", face: 60625, attr: "3", job: "5", rare: 1, nskill: 110625, uskill: 210625, maxLvl: 100, evo: "0-60625#30-60625#50-60625" },
    { id: 60626, name: "\u683C\u6321\u56FE\u817E", face: 60626, attr: "3", job: "5", rare: 1, nskill: 110626, uskill: 210626, maxLvl: 100, evo: "0-60626#30-60626#50-60626" },
    { id: 60629, name: "\u5149\u660E\u72EE\u738B", face: 60629, attr: "11", job: "6", rare: 3, nskill: 110629, uskill: 210629, maxLvl: 100, evo: "0-60629#20-60629#50-60629" },
    { id: 60636, name: "\u8D64\u5E74\u517D", face: 60636, attr: "4", job: "13", rare: 3, nskill: 110636, uskill: 210636, maxLvl: 100, evo: "0-60636#20-60636#50-60636" },
    { id: 60712, name: "\u5E7D\u51A5\u7075\u4E3B", face: 60712, attr: "18", job: "3", rare: 3, nskill: 110712, uskill: 210712, maxLvl: 100, evo: "0-60712#30-60712#50-60712" },
    { id: 60922, name: "\u5F71\u738B", face: 60922, attr: "18", job: "13", rare: 3, nskill: 130922, uskill: 230922, maxLvl: 100, evo: "0-60922#30-60922#50-60922" },
    { id: 70075, name: "\u661F\u683C", face: 70075, attr: "6", job: "1", rare: 3, nskill: 110076, uskill: 210076, maxLvl: 100, evo: "0-74#20-75#50-76" },
    { id: 70076, name: "\u4F20\u8BF4\u661F\u683C", face: 70076, attr: "6", job: "1", rare: 3, nskill: 100076, uskill: 220076, maxLvl: 100, evo: "0-70076#20-70076#50-70076" },
    { id: 70077, name: "\u4F20\u5947\u661F\u683C", face: 70077, attr: "6", job: "13", rare: 3, nskill: 110077, uskill: 210077, maxLvl: 100, evo: "0-70077#20-70077#50-70077" },
    { id: 70148, name: "\u661F\u8FB0", face: 70148, attr: "12", job: "13", rare: 1, nskill: 110148, uskill: 210148, maxLvl: 100, evo: "0-70148#30-70148#50-70148" },
    { id: 70239, name: "\u4E71\u6597\u738B", face: 70239, attr: "14", job: "5", rare: 1, nskill: 100239, uskill: 200239, maxLvl: 100, evo: "0-237#20-238#50-239" },
    { id: 70251, name: "\u5927\u80C3\u738B", face: 70251, attr: "15", job: "1", rare: 1, nskill: 100251, uskill: 200251, maxLvl: 100, evo: "0-249#20-250#50-251" },
    { id: 70292, name: "\u6D77\u8D3C\u738B", face: 70292, attr: "3", job: "6", rare: 1, nskill: 100292, uskill: 200292, maxLvl: 100, evo: "0-290#20-291#50-292" },
    { id: 70313, name: "\u6D1B\u8428", face: 70313, attr: "7", job: "5", rare: 3, nskill: 100316, uskill: 200316, maxLvl: 100, evo: "0-70313#20-70313#50-70313" },
    { id: 70314, name: "\u6D1B\u8428", face: 70314, attr: "7", job: "5", rare: 3, nskill: 100316, uskill: 200316, maxLvl: 100, evo: "0-70314#20-70314#50-70314" },
    { id: 70315, name: "\u6D1B\u8428", face: 70315, attr: "7", job: "5", rare: 3, nskill: 100316, uskill: 200316, maxLvl: 100, evo: "0-70315#20-70315#50-70315" },
    { id: 70316, name: "\u738B\u8005\u6D1B\u8428", face: 70316, attr: "7", job: "5", rare: 3, nskill: 110316, uskill: 210316, maxLvl: 100, evo: "0-70316#20-70316#50-70316" },
    { id: 70317, name: "\u4F20\u5947\u6D1B\u8428", face: 70317, attr: "7", job: "13", rare: 3, nskill: 110317, uskill: 210317, maxLvl: 100, evo: "0-70317#20-70317#50-70317" },
    { id: 70366, name: "\u6B66\u6708\u5929", face: 70366, attr: "14", job: "13", rare: 3, nskill: 120366, uskill: 220366, maxLvl: 100, evo: "0-70366#30-70366#50-70366" },
    { id: 70382, name: "\u6697\u5F71", face: 70382, attr: "8", job: "13", rare: 3, nskill: 110382, uskill: 211382, maxLvl: 100, evo: "0-70382#30-70382#50-70382" },
    { id: 70383, name: "\u6697\u5F71\u738B", face: 70383, attr: "8", job: "13", rare: 3, nskill: 110383, uskill: 211383, maxLvl: 100, evo: "0-70383#30-70383#50-70383" },
    { id: 70384, name: "\u6697\u5F71\u5927\u5E1D", face: 70384, attr: "8", job: "13", rare: 3, nskill: 110384, uskill: 210384, maxLvl: 100, evo: "0-70384#20-70384#50-70384" },
    { id: 70394, name: "\u5C0F\u98CE", face: 70394, attr: "5", job: "13", rare: 3, nskill: 110394, uskill: 210394, maxLvl: 100, evo: "0-70394#20-70394#50-70394" },
    { id: 70395, name: "\u5377\u98CE", face: 70395, attr: "5", job: "13", rare: 3, nskill: 110395, uskill: 210395, maxLvl: 100, evo: "0-70395#20-70395#50-70395" },
    { id: 70396, name: "\u7075\u98CE", face: 70396, attr: "5", job: "1", rare: 3, nskill: 100396, uskill: 200396, maxLvl: 100, evo: "0-70396#20-70396#50-70396" },
    { id: 70410, name: "\u5927\u738B\u7AE0\u9C7C", face: 70410, attr: "3", job: "13", rare: 1, nskill: 110410, uskill: 210410, maxLvl: 100, evo: "0-70410#20-70410#50-70410" },
    { id: 70431, name: "\u4E07\u5723\u9B3C\u738B", face: 70431, attr: "16", job: "13", rare: 3, nskill: 110431, uskill: 210431, maxLvl: 100, evo: "0-70431#30-70431#50-70431" },
    { id: 70434, name: "\u5357\u74DC\u9B54\u738B", face: 70434, attr: "15", job: "3", rare: 1, nskill: 110434, uskill: 210434, maxLvl: 100, evo: "0-70434#20-70434#50-70434" },
    { id: 70474, name: "\u64CE\u5929", face: 70474, attr: "13", job: "13", rare: 1, nskill: 110474, uskill: 210474, maxLvl: 100, evo: "0-70474#30-70474#50-70474" },
    { id: 70491, name: "\u9707\u5929", face: 70491, attr: "13", job: "13", rare: 1, nskill: 110491, uskill: 210491, maxLvl: 100, evo: "0-70491#30-70491#50-70491" },
    { id: 70496, name: "\u4F20\u5947\u8BFA\u4E9A", face: 70496, attr: "16", job: "13", rare: 3, nskill: 110496, uskill: 210496, maxLvl: 100, year: 2015, evo: "0-70496#20-70496#50-70496" },
    { id: 70511, name: "\u963F\u4FEE", face: 70511, attr: "18", job: "1", rare: 3, nskill: 110511, uskill: 210511, maxLvl: 100, evo: "0-70511#20-70511#50-70511" },
    { id: 70512, name: "\u4FEE\u5C14", face: 70512, attr: "18", job: "13", rare: 3, nskill: 120512, uskill: 220512, maxLvl: 100, evo: "0-70512#30-70512#50-70512" },
    { id: 70515, name: "\u5929\u9645\u6BC1\u706D\u8005", face: 70515, attr: "18", job: "13", rare: 1, nskill: 110515, uskill: 210515, maxLvl: 100, evo: "0-70515#20-70515#50-70515" },
    { id: 70522, name: "\u5929\u7FBD", face: 70522, attr: "5", job: "3", rare: 1, nskill: 110522, uskill: 210522, maxLvl: 100, evo: "0-70522#20-70522#50-70522" },
    { id: 70523, name: "\u6218\u5CA9", face: 70523, attr: "7", job: "1", rare: 1, nskill: 110523, uskill: 210523, maxLvl: 100, evo: "0-70523#20-70523#50-70523" },
    { id: 70524, name: "\u6D41\u5149", face: 70524, attr: "11", job: "5", rare: 1, nskill: 110524, uskill: 210524, maxLvl: 100, evo: "0-70524#20-70524#50-70524" },
    { id: 70525, name: "\u7384\u706B", face: 70525, attr: "4", job: "2", rare: 1, nskill: 110525, uskill: 210525, maxLvl: 100, evo: "0-70525#20-70525#50-70525" },
    { id: 70551, name: "\u9EC4\u91D1\u5723\u9F99", face: 70551, attr: "9", job: "13", rare: 3, nskill: 110571, uskill: 210571, maxLvl: 100, evo: "0-70571#30-70571#50-70571" },
    { id: 70555, name: "\u963F\u5361\u5229\u65AF", face: 70555, attr: "11", job: "13", rare: 3, nskill: 110563, uskill: 210563, maxLvl: 100, evo: "0-70563#30-70563#50-70563" },
    { id: 70559, name: "\u827E\u745E\u65AF", face: 70559, attr: "5", job: "4", rare: 3, nskill: 110559, uskill: 210559, maxLvl: 100, evo: "0-70559#30-70559#50-70559" },
    { id: 70563, name: "\u51EF\u745F", face: 70563, attr: "4", job: "13", rare: 4, nskill: 110551, uskill: 210551, maxLvl: 100, evo: "0-70551#20-70551#50-70551" },
    { id: 70565, name: "\u91CC\u5965", face: 70565, attr: "16", job: "13", rare: 3, nskill: 110565, uskill: 210565, maxLvl: 100, evo: "0-70565#30-70565#50-70565" },
    { id: 70571, name: "\u65AF\u514B\u76AE\u6B27", face: 70571, attr: "18", job: "13", rare: 3, nskill: 110555, uskill: 210555, maxLvl: 100, evo: "0-70555#30-70555#50-70555" },
    { id: 70573, name: "\u8428\u5C14\u5229\u65AF", face: 70573, attr: "6", job: "13", rare: 3, nskill: 110573, uskill: 210573, maxLvl: 100, evo: "0-70573#30-70573#50-70573" },
    { id: 70592, name: "\u96F7\u987F", face: 70592, attr: "6", job: "13", rare: 1, nskill: 110592, uskill: 210592, maxLvl: 100, evo: "0-70592#30-70592#50-70592" },
    { id: 70614, name: "\u6B27\u5361\u65AF", face: 70614, attr: "12", job: "13", rare: 3, nskill: 120614, uskill: 220614, maxLvl: 100, evo: "0-70614#30-70614#50-70614" },
    { id: 70650, name: "\u5B9D\u77F3\u7075\u738B", face: 70650, attr: "7", job: "13", rare: 1, nskill: 110650, uskill: 210650, maxLvl: 100, evo: "0-70650#20-70650#50-70650" },
    { id: 70660, name: "\u91D1\u89D2\u5927\u738B", face: 70660, attr: "6", job: "13", rare: 3, nskill: 110660, uskill: 210660, maxLvl: 100, evo: "0-70660#30-70660#50-70660" },
    { id: 70663, name: "\u94F6\u89D2\u5927\u738B", face: 70663, attr: "5", job: "13", rare: 3, nskill: 110663, uskill: 210663, maxLvl: 100, evo: "0-70663#30-70663#50-70663" },
    { id: 70668, name: "\u864E\u738B\u67E5\u5FB7", face: 70668, attr: "14", job: "13", rare: 3, nskill: 110668, uskill: 210668, maxLvl: 100, evo: "0-70668#30-70668#50-70668" },
    { id: 70671, name: "\u7EA2\u5B69\u513F", face: 70671, attr: "4", job: "3", rare: 1, nskill: 110671, uskill: 210671, maxLvl: 100, evo: "0-70671#30-70671#50-70671" },
    { id: 70672, name: "\u706B\u4E91\u5927\u738B", face: 70672, attr: "4", job: "13", rare: 1, nskill: 110672, uskill: 210672, maxLvl: 100, evo: "0-70672#30-70672#50-70672" },
    { id: 70678, name: "\u9189\u82B1\u6811", face: 70678, attr: "14", job: "5", rare: 1, nskill: 110678, uskill: 210678, maxLvl: 100, evo: "0-70678#30-70678#50-70678" },
    { id: 70679, name: "\u9189\u4ED9", face: 70679, attr: "14", job: "13", rare: 1, nskill: 110679, uskill: 210679, maxLvl: 100, evo: "0-70679#30-70679#50-70679" },
    { id: 70690, name: "\u5C0F\u5DE8\u7075", face: 70690, attr: "14", job: "5", rare: 3, nskill: 110690, uskill: 210690, maxLvl: 100, evo: "0-70690#30-70690#50-70690" },
    { id: 70692, name: "\u5047\u5DE8\u7075\u795E", face: 70692, attr: "14", job: "13", rare: 3, nskill: 110692, uskill: 210692, maxLvl: 100, evo: "0-70692#30-70692#50-70692" },
    { id: 70697, name: "\u77F3\u5316\u94A2\u5CA9", face: 70697, attr: "7", job: "6", rare: 1, nskill: 110697, uskill: 210697, maxLvl: 100, evo: "0-70697#30-70697#50-70697" },
    { id: 70704, name: "\u91D1\u7FC5\u795E\u96D5", face: 70704, attr: "12", job: "1", rare: 3, nskill: 110704, uskill: 210704, maxLvl: 100, evo: "0-70704#30-70704#50-70704" },
    { id: 70709, name: "\u795E\u9E7F\u738B", face: 70709, attr: "2", job: "1", rare: 3, nskill: 110709, uskill: 210709, maxLvl: 100, evo: "0-70709#30-70709#50-70709" },
    { id: 70714, name: "\u5E1D\u91CA\u5929", face: 70714, attr: "11", job: "13", rare: 3, nskill: 110714, uskill: 210714, maxLvl: 100, evo: "0-70714#30-70714#50-70714" },
    { id: 70738, name: "\u5C0F\u708E", face: 70738, attr: "20", job: "16", rare: 3, nskill: 110738, uskill: 210738, maxLvl: 100, evo: "0-70738#30-70738#50-70738" },
    { id: 70739, name: "\u9F99\u708E", face: 70739, attr: "20", job: "13", rare: 3, nskill: 110739, uskill: 210739, maxLvl: 100, evo: "0-70739#20-70739#50-70739" },
    { id: 70744, name: "\u5C0F\u9B54\u725B", face: 70744, attr: "8", job: "1", rare: 3, nskill: 110744, uskill: 210744, maxLvl: 100, evo: "0-70744#50-70744#50-70744" },
    { id: 70786, name: "\u51B0\u5DDD\u7280\u725B\u738B", face: 70786, attr: "10", job: "13", rare: 3, nskill: 110786, uskill: 210786, maxLvl: 100, evo: "0-70786#30-70786#50-70786" },
    { id: 70795, name: "\u7A7A\u95F4\u521B\u9020\u8005", face: 70795, attr: "16", job: "5", rare: 3, nskill: 100795, uskill: 200795, maxLvl: 100, evo: "0-70795#30-70795#50-70795" },
    { id: 70803, name: "\u5409\u5C14\u65AF", face: 70803, attr: "17", job: "1", rare: 3, nskill: 110803, uskill: 210803, maxLvl: 100, evo: "0-70803#30-70803#50-70803" },
    { id: 70816, name: "\u9738\u738B\u7CBD", face: 70816, attr: "15", job: "13", rare: 3, nskill: 110816, uskill: 210816, maxLvl: 100, year: 2015, evo: "0-70816#30-70816#50-70816" },
    { id: 70822, name: "\u5B9D\u5E93\u5B88\u62A4\u8005", face: 70822, attr: "3", job: "13", rare: 3, nskill: 110822, uskill: 210822, maxLvl: 100, evo: "0-70822#30-70822#50-70822" },
    { id: 70823, name: "\u7EDD\u671B\u68A6\u9B54", face: 70823, attr: "6", job: "13", rare: 3, nskill: 110823, uskill: 210823, maxLvl: 100, evo: "0-70823#30-70823#50-70823" },
    { id: 70829, name: "\u5E7B\u7075\u6218\u72D0", face: 70829, attr: "14", job: "13", rare: 3, nskill: 110829, uskill: 210829, maxLvl: 100, evo: "0-70829#30-70829#50-70829" },
    { id: 70846, name: "\u75BE\u98CE\u795E\u5C04\u624B", face: 70846, attr: "5", job: "13", rare: 3, nskill: 110846, uskill: 210846, maxLvl: 100, evo: "0-70846#30-70846#50-70846" },
    { id: 70847, name: "\u6050\u60E7\u68A6\u9B54", face: 70847, attr: "5", job: "13", rare: 3, nskill: 110847, uskill: 210847, maxLvl: 100, evo: "0-70847#30-70847#50-70847" },
    { id: 70849, name: "\u8FF7\u8E2A", face: 70849, attr: "2", job: "13", rare: 3, nskill: 110849, uskill: 210849, maxLvl: 100, evo: "0-70849#30-70849#50-70849" },
    { id: 70851, name: "\u70C8\u7130\u5FB7\u9C81\u62C9", face: 70851, attr: "4", job: "1", rare: 3, nskill: 110851, uskill: 210851, maxLvl: 100, evo: "0-70851#30-70851#50-70851" },
    { id: 70856, name: "\u963F\u745E", face: 70856, attr: "2", job: "13", rare: 3, nskill: 110856, uskill: 210856, maxLvl: 100, evo: "0-70856#20-70856#50-70856" },
    { id: 70860, name: "\u5FA1\u6C34\u72C2\u9CA8", face: 70860, attr: "3", job: "13", rare: 1, nskill: 110860, uskill: 210860, maxLvl: 100, evo: "0-70860#30-70860#50-70860" },
    { id: 70871, name: "\u960E\u7F57", face: 70871, attr: "18", job: "1", rare: 3, nskill: 110874, uskill: 210874, maxLvl: 100, evo: "0-70874#30-70874#50-70874" },
    { id: 70874, name: "S\u6781\u6218\u5C06", face: 70874, attr: "13", job: "13", rare: 3, nskill: 110880, uskill: 210880, maxLvl: 100, evo: "0-70880#30-70880#50-70880" },
    { id: 70880, name: "\u6697\u9ED1\u96F7\u8C79", face: 70880, attr: "5", job: "13", rare: 3, nskill: 110871, uskill: 210871, maxLvl: 100, evo: "0-70871#30-70871#50-70871" },
    { id: 70887, name: "\u5149\u8F6E", face: 70887, attr: "16", job: "13", rare: 3, nskill: 110887, uskill: 210887, maxLvl: 100, evo: "0-70887#30-70887#50-70887" },
    { id: 70888, name: "\u7535\u6D46\u78C1\u6781", face: 70888, attr: "13", job: "3", rare: 3, nskill: 110888, uskill: 210888, maxLvl: 100, evo: "0-70888#30-70888#50-70888" },
    { id: 70889, name: "N\u6781\u6218\u5C06", face: 70889, attr: "13", job: "13", rare: 3, nskill: 110889, uskill: 210889, maxLvl: 100, evo: "0-70888#30-70889#50-70888" },
    { id: 70895, name: "\u7EA2\u7130\u6218\u718A", face: 70895, attr: "4", job: "13", rare: 1, nskill: 110895, uskill: 210895, maxLvl: 100, evo: "0-70895#30-70895#50-70895" },
    { id: 70898, name: "\u5723\u9A91\xB7\u5149\u8F6E", face: 70898, attr: "16", job: "2", rare: 3, nskill: 110898, uskill: 210898, maxLvl: 100, evo: "0-70898#30-70898#50-70898" },
    { id: 70904, name: "\u72C2\u5200\u6218\u5723", face: 70904, attr: "20", job: "13", rare: 3, nskill: 110904, uskill: 210904, maxLvl: 100, evo: "0-70904#30-70904#50-70904" },
    { id: 70906, name: "\u5DE8\u5CA9\u51EF\u5C14\u7279", face: 70906, attr: "7", job: "13", rare: 3, nskill: 110906, uskill: 210906, maxLvl: 100, evo: "0-70906#30-70906#50-70906" },
    { id: 70910, name: "\u5929\u95EA", face: 70910, attr: "11", job: "13", rare: 3, nskill: 110910, uskill: 210910, maxLvl: 100, evo: "0-70910#30-70910#50-70910" },
    { id: 70911, name: "\u5723\u9A91\xB7\u5929\u95EA", face: 70911, attr: "11", job: "3", rare: 3, nskill: 110911, uskill: 210911, maxLvl: 100, evo: "0-70911#30-70911#50-70911" },
    { id: 70913, name: "\u7EFF\u91CE\u6218\u72FC", face: 70913, attr: "7", job: "13", rare: 1, nskill: 110913, uskill: 210913, maxLvl: 100, evo: "0-70913#30-70913#50-70913" },
    { id: 70919, name: "\u708E\u795E", face: 70919, attr: "4", job: "5", rare: 3, nskill: 110919, uskill: 210919, maxLvl: 100, evo: "0-70919#30-70919#50-70919" },
    { id: 70920, name: "\u5F71\u8005", face: 70920, attr: "18", job: "13", rare: 3, nskill: 110920, uskill: 210920, maxLvl: 100, evo: "0-70920#30-70920#50-70920" },
    { id: 70921, name: "\u5F71\u738B", face: 70921, attr: "18", job: "13", rare: 3, nskill: 110921, uskill: 210921, maxLvl: 100, evo: "0-70920#30-70920#50-70920" },
    { id: 70922, name: "\u5F71\u738B", face: 70922, attr: "18", job: "13", rare: 3, nskill: 110922, uskill: 210922, maxLvl: 100, evo: "0-70922#30-70922#50-70922" },
    { id: 70936, name: "\u514B\u65AF\u96F7\u9E23", face: 70936, attr: "6", job: "2", rare: 1, nskill: 110936, uskill: 210936, maxLvl: 100, evo: "0-70936#30-70936#50-70936" },
    { id: 70943, name: "\u5DF4\u6C99\u514B", face: 70943, attr: "7", job: "6", rare: 3, nskill: 110943, uskill: 210943, maxLvl: 100, evo: "0-70943#30-70943#50-70943" },
    { id: 70959, name: "\u5DE8\u529B\u6218\u718A", face: 70959, attr: "14", job: "13", rare: 3, nskill: 110959, uskill: 210959, maxLvl: 100, evo: "0-70959#30-70959#50-70959" },
    { id: 70961, name: "\u4E9A\u65AF\u7279", face: 70961, attr: "3", job: "13", rare: 3, nskill: 110961, uskill: 210961, maxLvl: 100, evo: "0-70961#30-70961#50-70961" },
    { id: 70963, name: "\u9B54\u80FD\u673A\u7532", face: 70963, attr: "13", job: "13", rare: 3, nskill: 110963, uskill: 210963, maxLvl: 100, evo: "0-70963#30-70963#50-70963" },
    { id: 70971, name: "\u5965\u4E49\xB7\u7075\u98CE", face: 70971, attr: "5", job: "13", rare: 3, nskill: 110971, uskill: 210971, maxLvl: 100, evo: "0-70971#20-70971#50-70971" },
    { id: 70978, name: "\u8FFD\u9B42\u55B5", face: 70978, attr: "5", job: "13", rare: 3, nskill: 110978, uskill: 210978, maxLvl: 100, evo: "0-70978#30-70978#50-70978" },
    { id: 70981, name: "\u795E\xB7\u8BFA\u4E9A", face: 70981, attr: "16", job: "13", rare: 4, nskill: 110981, uskill: 210981, maxLvl: 100, evo: "0-70981#30-70981#50-70981" },
    { id: 70994, name: "\u8D85\u7EA7\u68A6\u9B54", face: 70994, attr: "8", job: "13", rare: 3, nskill: 110994, uskill: 210994, maxLvl: 100, evo: "0-70994#30-70994#50-70994" },
    { id: 70999, name: "\u571F\u4E4B\u9F99\u5B88", face: 70999, attr: "7", job: "2", rare: 3, nskill: 110999, uskill: 210999, maxLvl: 100, evo: "0-70999#20-70999#50-70999" },
    { id: 71004, name: "\u4E03\u8679\u5E7C\u9F99", face: 71004, attr: "9", job: "13", rare: 3, nskill: 111008, uskill: 211008, maxLvl: 100, evo: "0-71008#30-71008#50-71008" },
    { id: 71006, name: "\u4E03\u8679\u6218\u9F99", face: 71006, attr: "9", job: "13", rare: 3, nskill: 111014, uskill: 211014, maxLvl: 100, evo: "0-71014#30-71014#50-71014" },
    { id: 71008, name: "\u5229\u5203\u673A\u7532", face: 71008, attr: "13", job: "13", rare: 3, nskill: 111023, uskill: 211023, maxLvl: 100, evo: "0-71023#30-71023#50-71023" },
    { id: 71013, name: "\u795E\u76FE\u963F\u745E\u65AF", face: 71013, attr: "2", job: "13", rare: 3, nskill: 111004, uskill: 211004, maxLvl: 100, evo: "0-71004#30-71004#50-71004" },
    { id: 71014, name: "\u795E\u62F3\u963F\u745E\u65AF", face: 71014, attr: "2", job: "13", rare: 3, nskill: 111005, uskill: 211005, maxLvl: 100, evo: "0-71005#30-71005#50-71005" },
    { id: 71019, name: "\u4E03\u8679\u5FA1\u9F99", face: 71019, attr: "9", job: "13", rare: 3, nskill: 111020, uskill: 211020, maxLvl: 100, evo: "0-71020#30-71020#50-71020" },
    { id: 71020, name: "\u5438\u8840\u5C0F\u9B3C", face: 71020, attr: "18", job: "13", rare: 3, nskill: 111006, uskill: 211006, maxLvl: 100, evo: "0-71006#30-71006#50-71006" },
    { id: 71021, name: "\u5438\u8840\u9B3C\u738B", face: 71021, attr: "18", job: "13", rare: 4, nskill: 111021, uskill: 211021, maxLvl: 100, evo: "0-71021#30-71021#50-71021" },
    { id: 71023, name: "\u5438\u8840\u9B3C\u738B", face: 71023, attr: "18", job: "13", rare: 3, nskill: 111019, uskill: 211019, maxLvl: 100, evo: "0-71019#30-71019#50-71019" },
    { id: 71034, name: "\u51A5\u7687\u795E\u67F1", face: 71034, attr: "8", job: "13", rare: 3, nskill: 111034, uskill: 211034, maxLvl: 100, evo: "0-71034#30-71034#50-71034" },
    { id: 71035, name: "\u51A5\u7687", face: 71035, attr: "8", job: "13", rare: 3, nskill: 111035, uskill: 211035, maxLvl: 100, evo: "0-71035#30-71035#50-81035" },
    { id: 71036, name: "\u754C\u7687\u795E\u67F1", face: 71036, attr: "11", job: "13", rare: 3, nskill: 111036, uskill: 211036, maxLvl: 100, evo: "0-71036#30-71036#50-71036" },
    { id: 71037, name: "\u754C\u7687BOSS", face: 71037, attr: "11", job: "13", rare: 3, nskill: 111037, uskill: 211037, maxLvl: 100, evo: "0-71037#30-71037#50-71037" },
    { id: 71039, name: "\u718A\u732B\u9152\u4ED9", face: 71039, attr: "2", job: "13", rare: 3, nskill: 111039, uskill: 211039, maxLvl: 100, evo: "0-71039#30-71039#50-71039" },
    { id: 71045, name: "\u7FBD\u683C\u65AF\u7279", face: 71045, attr: "12", job: "2", rare: 3, nskill: 111045, uskill: 211045, maxLvl: 100, evo: "0-71045#30-71045#50-71045" },
    { id: 71051, name: "\u5251\u950B\u4E4B\u738B", face: 71051, attr: "17", job: "3", rare: 3, nskill: 111051, uskill: 211051, maxLvl: 100, evo: "0-71051#30-71051#50-71051" },
    { id: 71066, name: "SIX", face: 71066, attr: "16", job: "13", rare: 3, nskill: 121034, uskill: 221034, maxLvl: 100, evo: "0-81034#30-81034#50-81034" },
    { id: 71070, name: "\u53CB\u60C5\u6218\u5FC3", face: 71070, attr: "6", job: "13", rare: 3, nskill: 111070, uskill: 211070, maxLvl: 100, evo: "0-71070#30-71070#50-71070" },
    { id: 71071, name: "\u957F\u77DB", face: 71071, attr: "14", job: "13", rare: 3, nskill: 111071, uskill: 211071, maxLvl: 100, evo: "0-71071#30-71071#50-71071" },
    { id: 71072, name: "\u5927\u76FE", face: 71072, attr: "14", job: "13", rare: 3, nskill: 111072, uskill: 211072, maxLvl: 100, evo: "0-71072#30-71072#50-71072" },
    { id: 71073, name: "\u65F6\u7A7A\u9A91\u58EB", face: 71073, attr: "14", job: "13", rare: 3, nskill: 111073, uskill: 211073, maxLvl: 100, evo: "0-71073#30-71073#50-71073" },
    { id: 71078, name: "\u8D64\u8BDA\u6218\u5FC3\xA0", face: 71078, attr: "4", job: "13", rare: 1, nskill: 111078, uskill: 211078, maxLvl: 100, evo: "0-71078#30-71078#50-71078" },
    { id: 71082, name: "\u51B0\u971C\u72EE\u738B", face: 71082, attr: "10", job: "13", rare: 3, nskill: 111082, uskill: 211082, maxLvl: 100, evo: "0-71082#30-71082#50-71082" },
    { id: 71089, name: "\u7EAF\u771F\u6218\u5FC3", face: 71089, attr: "5", job: "13", rare: 3, nskill: 111089, uskill: 211089, maxLvl: 100, evo: "0-71089#30-71089#50-71089" },
    { id: 71093, name: "BOSS\u70BD\u706B\u72EE\u738B", face: 71093, attr: "4", job: "13", rare: 3, nskill: 111093, uskill: 211093, maxLvl: 100, evo: "0-71093#30-71093#50-71093" },
    { id: 71127, name: "\u77E5\u8BC6\u6218\u5FC3", face: 71127, attr: "3", job: "5", rare: 1, nskill: 111127, uskill: 211127, maxLvl: 100, evo: "0-71127#30-71127#50-71127" },
    { id: 71149, name: "\u7A7A\u7687", face: 71149, attr: "16", job: "13", rare: 3, nskill: 111149, uskill: 211149, maxLvl: 100, evo: "0-71149#30-71149#50-71149" },
    { id: 71155, name: "\u6EE1\u9636\u9752\u9E9F\u517D", face: 71155, attr: "5", job: "13", rare: 3, nskill: 111155, uskill: 211155, maxLvl: 100, evo: "0-71155#30-71155#50-71155" },
    { id: 71157, name: "\u5E0C\u671B\u6218\u5FC3", face: 71157, attr: "3", job: "13", rare: 3, nskill: 111157, uskill: 211157, maxLvl: 100, evo: "0-71157#30-71157#50-71157" },
    { id: 71158, name: "\u591C\u9B54\u4E4B\u5B50BOSS", face: 71158, attr: "18", job: "13", rare: 3, nskill: 111158, uskill: 211158, maxLvl: 100, evo: "0-71158#30-71158#50-71158" },
    { id: 71159, name: "\u6697\u51A5\u98DE\u9F99", face: 71159, attr: "8", job: "13", rare: 3, nskill: 111159, uskill: 211159, maxLvl: 100, evo: "0-71159#20-71159#50-71159" },
    { id: 71160, name: "\u5149\u7FBD\u98DE\u9E70", face: 71160, attr: "11", job: "13", rare: 3, nskill: 111160, uskill: 211160, maxLvl: 100, evo: "0-71160#20-71160#50-71160" },
    { id: 71161, name: "BOSS\u9B54\u4FEE\u5C14", face: 71161, attr: "18", job: "13", rare: 3, nskill: 111161, uskill: 211161, maxLvl: 100, evo: "0-71161#30-71161#50-71161" },
    { id: 71178, name: "\u4F20\u5947\u771F\u9F99", face: 71178, attr: "21", job: "13", rare: 4, nskill: 111178, uskill: 211178, maxLvl: 100, evo: "0-71178#30-71178#50-71178" },
    { id: 71183, name: "\u6CA7\u6D77\u9738\u738B", face: 71183, attr: "3", job: "13", rare: 3, nskill: 111183, uskill: 211183, maxLvl: 100, evo: "0-71183#20-71183#50-71183" },
    { id: 71184, name: "BOSS\u51E4\u51F0", face: 71184, attr: "4", job: "13", rare: 4, nskill: 111184, uskill: 211184, maxLvl: 100, evo: "0-71184#30-71184#50-71184" },
    { id: 71190, name: "\u5149\u7FFC\u5927\u5929\u4F7F", face: 71190, attr: "11", job: "13", rare: 3, nskill: 111190, uskill: 211190, maxLvl: 100, evo: "0-71190#20-71190#50-71190" },
    { id: 71192, name: "\u6218\u7FFC\xB7\u788E\u7A7A", face: 71192, attr: "12", job: "13", rare: 4, nskill: 111192, uskill: 211192, maxLvl: 100, evo: "0-71192#30-71192#50-71192" },
    { id: 71207, name: "\u591C\u6708\u9F99\u738B", face: 71207, attr: "8", job: "13", rare: 3, nskill: 111207, uskill: 211207, maxLvl: 100, evo: "0-71207#20-71207#50-71207" },
    { id: 71228, name: "\u5E7B\u7687", face: 71228, attr: "17", job: "13", rare: 3, nskill: 111228, uskill: 211228, maxLvl: 100, evo: "0-71228#30-71228#50-71228" },
    { id: 71229, name: "\u6597\u6218\xB7\u6B66\u795E", face: 71229, attr: "14", job: "13", rare: 3, nskill: 111229, uskill: 211229, maxLvl: 100, evo: "0-71229#30-71229#50-71229" },
    { id: 71233, name: "\u795E\u706B\u5E7B\u7687", face: 71233, attr: "23", job: "13", rare: 3, nskill: 111233, uskill: 211233, maxLvl: 100, evo: "0-71233#30-71233#50-71233" },
    { id: 71237, name: "\u5143\u7D20\u6CD5\u5E08", face: 71237, attr: "4", job: "13", rare: 3, nskill: 111237, uskill: 211237, maxLvl: 100, evo: "0-71237#30-71237#50-71237" },
    { id: 71241, name: "\u9B54\u715E\u591C\u9B54", face: 71241, attr: "24", job: "13", rare: 3, nskill: 111241, uskill: 211241, maxLvl: 100, evo: "0-71241#30-71241#50-71241" },
    { id: 71242, name: "\u5723\u5149\u5927\u6CD5\u5E08", face: 71242, attr: "25", job: "13", rare: 3, nskill: 111242, uskill: 211242, maxLvl: 100, evo: "0-71242#30-71242#50-71242" },
    { id: 71243, name: "\u6CF0\u5766\u6492\u53E4\u7279", face: 71243, attr: "21", job: "13", rare: 3, nskill: 111243, uskill: 211243, maxLvl: 100, evo: "0-71243#30-71243#50-71243" },
    { id: 71245, name: "\u767D\u864E", face: 71245, attr: "5", job: "13", rare: 3, nskill: 111245, uskill: 211245, maxLvl: 100, evo: "0-71245#30-71245#50-71245" },
    { id: 71246, name: "BOSS\u661F\u9F99\u738B", face: 71246, attr: "9", job: "13", rare: 1, nskill: 111246, uskill: 211246, maxLvl: 100, evo: "0-71246#30-71246#50-71246" },
    { id: 71256, name: "\u795E\u6C34\u7A7A\u7687", face: 71256, attr: "22", job: "13", rare: 3, nskill: 111256, uskill: 211256, maxLvl: 100, evo: "0-71256#30-71256#50-71256" },
    { id: 71259, name: "\u5149\u795E\u5175", face: 71259, attr: "11", job: "13", rare: 3, nskill: 111259, uskill: 211259, maxLvl: 100, evo: "0-71259#30-71259#50-71259" },
    { id: 71260, name: "\u5149\u795E\u4F7F", face: 71260, attr: "25", job: "13", rare: 3, nskill: 111260, uskill: 211260, maxLvl: 100, evo: "0-71260#30-71260#50-71260" },
    { id: 71271, name: "\u82F1\u96C4\u9F99\u708E", face: 71271, attr: "23", job: "13", rare: 4, nskill: 111271, uskill: 211271, maxLvl: 100, evo: "0-71271#30-71271#50-71271" },
    { id: 71273, name: "\u5929\u51B0\u795E\u864E", face: 71273, attr: "22", job: "13", rare: 1, nskill: 111273, uskill: 211273, maxLvl: 100, evo: "0-71273#30-71273#50-71273" },
    { id: 71277, name: "\u5143\u7687", face: 71277, attr: "11", job: "13", rare: 3, nskill: 111277, uskill: 211277, maxLvl: 100, evo: "0-71277#30-71277#50-71277" },
    { id: 71278, name: "\u795E\u5149\u5143\u7687", face: 71278, attr: "25", job: "13", rare: 3, nskill: 111278, uskill: 211278, maxLvl: 100, evo: "0-71278#30-71278#50-71278" },
    { id: 71285, name: "\u661F\u795E\u6708", face: 71285, attr: "11", job: "13", rare: 3, nskill: 111285, uskill: 211285, maxLvl: 100, evo: "0-71285#30-71285#50-71285" },
    { id: 71288, name: "\u7FFC\u795E\u5175", face: 71288, attr: "2", job: "13", rare: 3, nskill: 111288, uskill: 211288, maxLvl: 100, evo: "0-71288#30-71288#50-71288" },
    { id: 71296, name: "\u82F1\u96C4\u5E1D\u91CA\u5929", face: 71296, attr: "22", job: "13", rare: 4, nskill: 111296, uskill: 211296, maxLvl: 100, evo: "0-71296#30-71296#50-71296" },
    { id: 71297, name: "\u6D77\u795E\u5175", face: 71297, attr: "3", job: "13", rare: 3, nskill: 111297, uskill: 211297, maxLvl: 100, evo: "0-71297#30-71297#50-71297" },
    { id: 71307, name: "\u5723\xB7\u5E1D\u91CA\u5929", face: 71307, attr: "11", job: "13", rare: 4, nskill: 111307, uskill: 211307, maxLvl: 100, evo: "0-71307#30-71307#50-71307" },
    { id: 71313, name: "\u7384\u6B66", face: 71313, attr: "2", job: "13", rare: 3, nskill: 111313, uskill: 211313, maxLvl: 100, evo: "0-71313#30-71313#50-71313" },
    { id: 71314, name: "\u771F\u5143\u7384\u6B66", face: 71314, attr: "21", job: "13", rare: 4, nskill: 111314, uskill: 211314, maxLvl: 100, evo: "0-71314#30-71314#50-71314" },
    { id: 71317, name: "\u82F1\u96C4\u963F\u745E\u65AF", face: 71317, attr: "21", job: "13", rare: 4, nskill: 111317, uskill: 211317, maxLvl: 100, evo: "0-71315#30-71315#50-71315" },
    { id: 71322, name: "\u4EC1\u5FB7\u541B\u738B", face: 71322, attr: "3", job: "13", rare: 3, nskill: 111322, uskill: 211322, maxLvl: 100, evo: "0-71322#30-71322#50-71322" },
    { id: 71323, name: "\u4EC1\u5FB7\u5E1D\u738B", face: 71323, attr: "22", job: "13", rare: 4, nskill: 111323, uskill: 211323, maxLvl: 100, evo: "0-71323#30-71323#50-71323" },
    { id: 71324, name: "\u7CBE\u5FE0\u6B66\u5C06", face: 71324, attr: "2", job: "13", rare: 3, nskill: 111324, uskill: 211324, maxLvl: 100, evo: "0-71324#30-71324#50-71324" },
    { id: 71325, name: "\u5FE0\u4E49\u6B66\u5723", face: 71325, attr: "21", job: "13", rare: 4, nskill: 111325, uskill: 211325, maxLvl: 100, evo: "0-71325#30-71325#50-71325" },
    { id: 71326, name: "\u72C2\u66B4\u731B\u5C06", face: 71326, attr: "4", job: "13", rare: 3, nskill: 111326, uskill: 211326, maxLvl: 100, evo: "0-71326#30-71326#50-71326" },
    { id: 71327, name: "\u795E\u52C7\u731B\u5C06", face: 71327, attr: "23", job: "13", rare: 4, nskill: 111327, uskill: 211327, maxLvl: 100, evo: "0-71327#30-71327#50-71327" },
    { id: 71336, name: "\u7389\u9F99\u8BF8\u845B", face: 71336, attr: "25", job: "13", rare: 4, nskill: 111336, uskill: 211336, maxLvl: 100, evo: "0-71336#30-71336#50-71336" },
    { id: 71337, name: "\u708E\u9F99\u8BF8\u845B", face: 71337, attr: "23", job: "13", rare: 4, nskill: 111337, uskill: 211337, maxLvl: 100, evo: "0-71337#30-71337#50-71337" },
    { id: 71338, name: "\u7075\xB7\u963F\u745E\u65AF", face: 71338, attr: "2", job: "13", rare: 4, nskill: 111338, uskill: 211338, maxLvl: 100, year: 2015, evo: "0-71338#30-71338#50-71338" },
    { id: 71339, name: "\u68EE\u7F57\u7075\u738B\xB7\u963F\u745E\u65AF", face: 71339, attr: "21", job: "13", rare: 4, nskill: 111339, uskill: 211339, maxLvl: 100, evo: "0-71339#30-71339#50-71339" },
    { id: 71345, name: "\u76D6\u4E16\u6218\u795E", face: 71345, attr: "4", job: "13", rare: 4, nskill: 111345, uskill: 211345, maxLvl: 100, year: 2015, evo: "0-71345#30-71345#50-71345" },
    { id: 71346, name: "\u82F1\u96C4\u4FEE\u5C14", face: 71346, attr: "24", job: "13", rare: 4, nskill: 111346, uskill: 211346, maxLvl: 100, evo: "0-71346#30-71346#50-71346" },
    { id: 71347, name: "\u5E38\u80DC\u6218\u5C06", face: 71347, attr: "11", job: "13", rare: 3, nskill: 111347, uskill: 211347, maxLvl: 100, evo: "0-71347#30-71347#50-71347" },
    { id: 71348, name: "\u5E38\u80DC\u5C06\u519B", face: 71348, attr: "25", job: "13", rare: 4, nskill: 111348, uskill: 211348, maxLvl: 100, evo: "0-71348#30-71348#50-71348" },
    { id: 71350, name: "\u6731\u96C0", face: 71350, attr: "4", job: "13", rare: 3, nskill: 111350, uskill: 211350, maxLvl: 100, evo: "0-71350#30-71350#50-71350" },
    { id: 71351, name: "\u5929\u708E\u6731\u96C0", face: 71351, attr: "23", job: "13", rare: 4, nskill: 111351, uskill: 211351, maxLvl: 100, evo: "0-71351#30-71351#50-71351" },
    { id: 71352, name: "\u6697\u5F71\u4E4B\u5B50", face: 71352, attr: "8", job: "13", rare: 3, nskill: 111352, uskill: 211352, maxLvl: 100, evo: "0-71352#30-71352#50-71352" },
    { id: 71353, name: "\u9B54\u738B\u6697\u5F71", face: 71353, attr: "24", job: "13", rare: 4, nskill: 111353, uskill: 211353, maxLvl: 100, evo: "0-71353#30-71353#50-71353" },
    { id: 71356, name: "\u6D77\u8D5B\u65AF", face: 71356, attr: "3", job: "13", rare: 3, nskill: 111356, uskill: 211356, maxLvl: 100, evo: "0-71356#30-71356#50-71356" },
    { id: 71362, name: "\u6DF1\u6E0A\u68A6\u9B47", face: 71362, attr: "8", job: "13", rare: 3, nskill: 111362, uskill: 211362, maxLvl: 100, evo: "0-71362#30-71362#50-71362" },
    { id: 71363, name: "\u90AA\u9B54\u68A6\u9B47", face: 71363, attr: "24", job: "13", rare: 4, nskill: 111363, uskill: 211363, maxLvl: 100, evo: "0-71363#30-71363#50-71363" },
    { id: 71364, name: "\u9ED1\u6697\u6697\u9ED1\u68A6\u68A6", face: 71364, attr: "24", job: "13", rare: 4, nskill: 111364, uskill: 211364, maxLvl: 100, year: 2015, evo: "0-71364#30-71364#50-71364" },
    { id: 71366, name: "\u5999\u624B\u795E\u533B", face: 71366, attr: "25", job: "13", rare: 4, nskill: 111366, uskill: 211366, maxLvl: 100, evo: "0-71366#30-71366#50-71366" },
    { id: 71368, name: "\u6218\xB7\u9F99\u708E", face: 71368, attr: "20", job: "13", rare: 4, nskill: 111368, uskill: 211368, maxLvl: 100, evo: "0-71368#30-71368#50-71368" },
    { id: 71369, name: "\u711A\u5929\u6218\u795E\xB7\u9F99\u708E", face: 71369, attr: "23", job: "13", rare: 4, nskill: 111369, uskill: 211369, maxLvl: 100, evo: "0-71369#30-71369#50-71369" },
    { id: 71374, name: "\u6C34\u9F99\xB7\u9006\u6F6E", face: 71374, attr: "22", job: "13", rare: 4, nskill: 111374, uskill: 211374, maxLvl: 100, evo: "0-71374#30-71374#50-71374" },
    { id: 71376, name: "\u70C8\u9F99\xB7\u8352\u706B", face: 71376, attr: "23", job: "13", rare: 4, nskill: 111376, uskill: 211376, maxLvl: 100, evo: "0-71376#30-71376#50-71376" },
    { id: 71378, name: "\u82CD\u9F99\xB7\u7FE0\u661F", face: 71378, attr: "21", job: "13", rare: 4, nskill: 111378, uskill: 211378, maxLvl: 100, evo: "0-71378#30-71378#50-71378" },
    { id: 71387, name: "\u82F1\u96C4\u8BFA\u4E9A", face: 71387, attr: "25", job: "13", rare: 4, nskill: 111387, uskill: 211387, maxLvl: 100, evo: "0-71387#30-71387#50-71387" },
    { id: 71389, name: "\u9752\u9F99", face: 71389, attr: "9", job: "13", rare: 4, nskill: 111389, uskill: 211389, maxLvl: 100, evo: "0-71389#30-71389#50-71389" },
    { id: 71390, name: "\u7384\u51A5\u5929\u9F99", face: 71390, attr: "24", job: "13", rare: 4, nskill: 111390, uskill: 211390, maxLvl: 100, evo: "0-71390#30-71390#50-71390" },
    { id: 71394, name: "\u5149\u660E\u738B", face: 71394, attr: "11", job: "13", rare: 3, nskill: 111394, uskill: 211394, maxLvl: 100, year: 2015, evo: "0-71394#30-71394#50-71394" },
    { id: 71396, name: "\u6218\u8292", face: 71396, attr: "11", job: "13", rare: 3, nskill: 111396, uskill: 211396, maxLvl: 100, year: 2015, evo: "0-71396#30-71396#50-71396" },
    { id: 71397, name: "\u795E\u517D\u6218\u8292", face: 71397, attr: "25", job: "13", rare: 4, nskill: 111397, uskill: 211397, maxLvl: 100, evo: "0-71397#30-71397#50-71397" },
    { id: 71399, name: "\u795E\u517D\u5723\u6B66", face: 71399, attr: "25", job: "13", rare: 4, nskill: 111399, uskill: 211399, maxLvl: 100, evo: "0-71399#30-71399#50-71399" },
    { id: 71403, name: "\u65A9\u7834\u5929", face: 71403, attr: "13", job: "13", rare: 4, nskill: 111403, uskill: 211403, maxLvl: 100, evo: "0-71403#30-71403#50-71403" },
    { id: 71406, name: "\u514B\u91CC\u65AF", face: 71406, attr: "16", job: "13", rare: 4, nskill: 111406, uskill: 211406, maxLvl: 100, evo: "0-71406#30-71406#50-71406" },
    { id: 71412, name: "\u5929\u4E4B\u6C34\u6676", face: 71412, attr: "16", job: "13", rare: 1, nskill: 111412, uskill: 211412, maxLvl: 100, evo: "0-71412#30-71412#50-71412" },
    { id: 71413, name: "\u70C8\u7130\u9F99\u738B", face: 71413, attr: "23", job: "13", rare: 4, nskill: 111413, uskill: 211413, maxLvl: 100, evo: "0-71413#30-71413#50-71413" },
    { id: 71414, name: "\u9F99\u795E", face: 71414, attr: "9", job: "13", rare: 4, nskill: 111414, uskill: 211414, maxLvl: 100, year: 2015, evo: "0-71414#30-71414#50-71414" },
    { id: 71415, name: "\u62A4\u547D\u9F99\u738B", face: 71415, attr: "21", job: "13", rare: 4, nskill: 111415, uskill: 211415, maxLvl: 100, evo: "0-71415#30-71415#50-71415" },
    { id: 71416, name: "\u5723\u8000\u65F6\u7A7A\u9F99", face: 71416, attr: "25", job: "13", rare: 4, nskill: 111416, uskill: 211416, maxLvl: 100, year: 2015, evo: "0-71416#30-71416#50-71416" },
    { id: 71421, name: "\u708E\u4E0D\u7834", face: 71421, attr: "4", job: "13", rare: 3, nskill: 111421, uskill: 211421, maxLvl: 100, evo: "0-71421#30-71421#50-71421" },
    { id: 71424, name: "\u5DF4\u7279\u96F7", face: 71424, attr: "6", job: "13", rare: 3, nskill: 111424, uskill: 211424, maxLvl: 100, evo: "0-71424#30-71424#50-71424" },
    { id: 71431, name: "\u9EC4\u91D1\xB7\u9F99\u9A91", face: 71431, attr: "9", job: "13", rare: 4, nskill: 111431, uskill: 211431, maxLvl: 100, evo: "0-71431#30-71431#50-71431" },
    { id: 71434, name: "\u661F\u7687", face: 71434, attr: "16", job: "13", rare: 4, nskill: 111434, uskill: 211434, maxLvl: 100, evo: "0-71434#30-71434#50-71434" },
    { id: 71442, name: "\u827E\u65AF\u514B", face: 71442, attr: "10", job: "13", rare: 3, nskill: 111442, uskill: 211442, maxLvl: 100, evo: "0-71442#30-71442#50-71442" },
    { id: 71444, name: "\u9E92\u9E9F", face: 71444, attr: "20", job: "13", rare: 4, nskill: 111444, uskill: 211444, maxLvl: 100, evo: "0-71444#30-71444#50-71444" },
    { id: 71449, name: "\u708E\u5C0A", face: 71449, attr: "4", job: "13", rare: 4, nskill: 111449, uskill: 211449, maxLvl: 100, evo: "0-71449#30-71449#50-71449" },
    { id: 71455, name: "\u96F7\u795E\xB7\u661F\u683C", face: 71455, attr: "6", job: "13", rare: 4, nskill: 111455, uskill: 211455, maxLvl: 100, evo: "0-71455#30-71455#50-71455" },
    { id: 71457, name: "\u9B54\u77B3\u5E7B\u5F71", face: 71457, attr: "8", job: "13", rare: 3, nskill: 111457, uskill: 211457, maxLvl: 100, evo: "0-71457#30-71457#50-71457" },
    { id: 71460, name: "\u8346\u68D8\u9B54\u5C06", face: 71460, attr: "21", job: "13", rare: 4, nskill: 111460, uskill: 211460, maxLvl: 100, evo: "0-71460#30-71460#50-71460" },
    { id: 71465, name: "\u5C0F\u6708\u738B", face: 71465, attr: "8", job: "13", rare: 1, nskill: 111465, uskill: 211465, maxLvl: 100, evo: "0-71465#30-71465#50-71465" },
    { id: 71469, name: "\u5929\u5C0A", face: 71469, attr: "11", job: "13", rare: 3, nskill: 111469, uskill: 211469, maxLvl: 100, evo: "0-71469#30-71469#50-71469" },
    { id: 71473, name: "\u51CC\u5203", face: 71473, attr: "11", job: "13", rare: 3, nskill: 111473, uskill: 211473, maxLvl: 100, evo: "0-71473#30-71473#50-71473" },
    { id: 71476, name: "\u7834\u6653\u4E4B\u6708\xB7\u7075\u98CE", face: 71476, attr: "25", job: "13", rare: 4, nskill: 111476, uskill: 211476, maxLvl: 100, year: 2015, evo: "0-71476#20-71476#50-71476" },
    { id: 71478, name: "\u6708\u5F71\u738B", face: 71478, attr: "8", job: "13", rare: 3, nskill: 111478, uskill: 211478, maxLvl: 100, evo: "0-71478#30-71478#50-71478" },
    { id: 71481, name: "\u661F\u6C89\u4E4B\u6708\xB7\u7075\u98CE", face: 71481, attr: "24", job: "13", rare: 4, nskill: 111481, uskill: 211481, maxLvl: 100, evo: "0-71481#30-71481#50-71481" },
    { id: 71483, name: "\u70BC\u72F1\u6697\u5929\u4F7F", face: 71483, attr: "24", job: "13", rare: 4, nskill: 111483, uskill: 211483, maxLvl: 100, year: 2015, evo: "0-71483#30-71483#50-71483" },
    { id: 71485, name: "Me\u5154", face: 71485, attr: "19", job: "13", rare: 1, nskill: 111485, uskill: 211485, maxLvl: 100, evo: "0-71485#30-71485#50-71485" },
    { id: 71488, name: "\u9B54\u5C0A", face: 71488, attr: "8", job: "13", rare: 4, nskill: 111488, uskill: 211488, maxLvl: 100, evo: "0-71488#30-71488#50-71488" },
    { id: 71491, name: "\u7A7A\u6D41", face: 71491, attr: "3", job: "13", rare: 3, nskill: 111491, uskill: 211491, maxLvl: 100, evo: "0-71491#30-71491#50-71491" },
    { id: 71494, name: "\u51A5\u591C\u8FFD\u5F71", face: 71494, attr: "8", job: "13", rare: 4, nskill: 111494, uskill: 211494, maxLvl: 100, evo: "0-71494#30-71494#50-71494" },
    { id: 71496, name: "\u5929\u715E", face: 71496, attr: "17", job: "13", rare: 3, nskill: 111496, uskill: 211496, maxLvl: 100, evo: "0-71496#30-71496#50-71496" },
    { id: 71502, name: "\u82F1\u96C4\xB7\u7A7A\u7687", face: 71502, attr: "10", job: "13", rare: 4, nskill: 111502, uskill: 211502, maxLvl: 100, evo: "0-71502#30-71502#50-71502" },
    { id: 71507, name: "\u5723\u9A91\xB7\u70C8\u5FC3", face: 71507, attr: "20", job: "13", rare: 3, nskill: 111507, uskill: 211507, maxLvl: 100, evo: "0-71507#30-71507#50-71507" },
    { id: 71508, name: "\u5723\u9A91\xB7\u82CD\u708E\u70C8\u5FC3", face: 71508, attr: "23", job: "13", rare: 4, nskill: 111508, uskill: 211508, maxLvl: 100, evo: "0-71508#30-71508#50-71508" },
    { id: 71511, name: "\u711A\u708E\u51E4\u51F0", face: 71511, attr: "23", job: "13", rare: 4, nskill: 111511, uskill: 211511, maxLvl: 100, year: 2015, evo: "0-71511#30-71511#50-71511" },
    { id: 71514, name: "\u5723\u7FFC\u98DE\u9F99", face: 71514, attr: "9", job: "13", rare: 4, nskill: 111514, uskill: 211514, maxLvl: 100, evo: "0-71514#30-71514#50-71514" },
    { id: 71515, name: "\u5723\u5149\u98DE\u9F99", face: 71515, attr: "25", job: "13", rare: 4, nskill: 111515, uskill: 211515, maxLvl: 100, year: 2015, evo: "0-71515#30-71515#50-71515" },
    { id: 71516, name: "\u5723\u7FFC\u5B9D\u5251", face: 71516, attr: "9", job: "13", rare: 4, nskill: 111516, uskill: 211516, maxLvl: 100, year: 2015, evo: "0-71516#30-71516#50-71516" },
    { id: 71517, name: "\u7384\u5C0A", face: 71517, attr: "3", job: "13", rare: 4, nskill: 111517, uskill: 211517, maxLvl: 100, evo: "0-71517#30-71517#50-71517" },
    { id: 71520, name: "\u5409\u661F", face: 71520, attr: "2", job: "13", rare: 3, nskill: 111520, uskill: 211520, maxLvl: 100, evo: "0-71520#30-71520#50-71520" },
    { id: 71522, name: "\u94F6\u98CE", face: 71522, attr: "10", job: "13", rare: 3, nskill: 111522, uskill: 211522, maxLvl: 100, evo: "0-71522#30-71522#50-71522" },
    { id: 71524, name: "\u708E\u950B", face: 71524, attr: "4", job: "13", rare: 3, nskill: 111524, uskill: 211524, maxLvl: 100, evo: "0-71524#30-71524#50-71524" },
    { id: 71531, name: "\u5C0F\u7075\u738B", face: 71531, attr: "10", job: "13", rare: 3, nskill: 111531, uskill: 211531, maxLvl: 100, year: 2015, evo: "0-71531#30-71531#50-71531" },
    { id: 71532, name: "\u51B0\u7075\u738B", face: 71532, attr: "10", job: "13", rare: 3, nskill: 111532, uskill: 211532, maxLvl: 100, evo: "0-71532#30-71532#50-71532" },
    { id: 71533, name: "\u51B0\u5C01\u7075\u738B", face: 71533, attr: "22", job: "13", rare: 4, nskill: 111533, uskill: 211533, maxLvl: 100, year: 2015, evo: "0-71533#30-71533#50-71533" },
    { id: 71534, name: "\u51B0\u57CE\u6267\u4E8B", face: 71534, attr: "10", job: "13", rare: 3, nskill: 111534, uskill: 211534, maxLvl: 100, evo: "0-71534#30-71534#50-71534" },
    { id: 71538, name: "\u9B54\u9B42\xB7\u6697\u5F71\u4E4B\u5B50", face: 71538, attr: "8", job: "13", rare: 4, nskill: 111538, uskill: 211538, maxLvl: 100, evo: "0-71538#30-71538#50-71538" },
    { id: 71539, name: "\u706D\u4E16\u9B54\u9B42\xB7\u6697\u5F71\u738B", face: 71539, attr: "24", job: "13", rare: 4, nskill: 111539, uskill: 211539, maxLvl: 100, evo: "0-71539#30-71539#50-71539" },
    { id: 71548, name: "\u4E5D\u4E5D", face: 71548, attr: "9", job: "13", rare: 4, nskill: 111548, uskill: 211548, maxLvl: 100, evo: "0-71548#30-71548#50-71548" },
    { id: 71550, name: "\u7075\u5C0A", face: 71550, attr: "2", job: "13", rare: 4, nskill: 111550, uskill: 211550, maxLvl: 100, evo: "0-71550#30-71550#50-71550" },
    { id: 71553, name: "\u75AF\u535A\u58EB", face: 71553, attr: "13", job: "13", rare: 3, nskill: 111553, uskill: 211553, maxLvl: 100, evo: "0-71553#30-71553#50-71553" },
    { id: 71558, name: "\u5929\u708E", face: 71558, attr: "20", job: "13", rare: 4, nskill: 111558, uskill: 211558, maxLvl: 100, evo: "0-71558#30-71558#50-71558" },
    { id: 71560, name: "\u5929\u9E9F", face: 71560, attr: "2", job: "13", rare: 3, nskill: 111560, uskill: 211560, maxLvl: 100, evo: "0-71560#30-71560#50-71560" },
    { id: 71566, name: "\u5929\u86EE\u738B", face: 71566, attr: "2", job: "13", rare: 3, nskill: 111566, uskill: 211566, maxLvl: 100, evo: "0-71566#30-71566#50-71566" },
    { id: 71570, name: "\u72C2\u6BD4\u5C14", face: 71570, attr: "7", job: "13", rare: 3, nskill: 111570, uskill: 211570, maxLvl: 100, evo: "0-71570#30-71570#50-71570" },
    { id: 71572, name: "\u5973\u7687\xB7\u672B\u708E", face: 71572, attr: "20", job: "13", rare: 4, nskill: 111572, uskill: 211572, maxLvl: 100, evo: "0-71572#30-71572#50-71572" },
    { id: 71578, name: "\u706B\u708E\u67AA\u5C06", face: 71578, attr: "14", job: "13", rare: 3, nskill: 111578, uskill: 211578, maxLvl: 100, evo: "0-71578#30-71578#50-71578" },
    { id: 71582, name: "\u767D\u661F", face: 71582, attr: "17", job: "13", rare: 4, nskill: 111582, uskill: 211582, maxLvl: 100, evo: "0-71582#30-71582#50-71582" },
    { id: 71586, name: "\u65ED\u5317\u706B", face: 71586, attr: "4", job: "13", rare: 4, nskill: 111586, uskill: 211586, maxLvl: 100, evo: "0-71586#30-71586#50-71586" },
    { id: 71590, name: "\u5BD2\u971C\u516C\u7235", face: 71590, attr: "10", job: "13", rare: 4, nskill: 111590, uskill: 211590, maxLvl: 100, evo: "0-71590#30-71590#50-71590" },
    { id: 71598, name: "\u5929\u5357\u661F", face: 71598, attr: "11", job: "13", rare: 4, nskill: 111598, uskill: 211598, maxLvl: 100, evo: "0-71598#30-71598#50-71598" },
    { id: 71602, name: "\u5DE8\u661F\xB7\u8FB0", face: 71602, attr: "12", job: "13", rare: 4, nskill: 111602, uskill: 211602, maxLvl: 100, evo: "0-71602#30-71602#50-71602" },
    { id: 71608, name: "\u541B\u7130", face: 71608, attr: "4", job: "13", rare: 4, nskill: 111608, uskill: 211608, maxLvl: 100, year: 2015, evo: "0-71608#30-71608#50-71608" },
    { id: 71613, name: "\u5947\u602A\u4ED9\u4EBA", face: 71613, attr: "2", job: "13", rare: 4, nskill: 111613, uskill: 211613, maxLvl: 100, year: 2015, evo: "0-71613#30-71613#50-71613" },
    { id: 71618, name: "\u86EE\u529B\u795E", face: 71618, attr: "8", job: "13", rare: 4, nskill: 111618, uskill: 211618, maxLvl: 100, year: 2015, evo: "0-71618#30-71618#50-71618" },
    { id: 71620, name: "\u5947\u8FF9\xB7\u5143\u7687", face: 71620, attr: "11", job: "13", rare: 4, nskill: 111620, uskill: 211620, maxLvl: 100, year: 2015, evo: "0-71620#30-71620#50-71620" },
    { id: 71626, name: "\u8FB0\u5149", face: 71626, attr: "11", job: "13", rare: 4, nskill: 111626, uskill: 211626, maxLvl: 100, year: 2015, evo: "0-71626#30-71626#50-71626" },
    { id: 71630, name: "\u5BA1\u5224\u5929\u795E\xB7\u8BFA\u4E9A", face: 71630, attr: "25", job: "13", rare: 4, nskill: 111630, uskill: 211630, maxLvl: 100, year: 2015, evo: "0-71630#30-71630#50-71630" },
    { id: 71631, name: "\u6697\u9ED1\u9B54\u795E\xB7\u4FEE\u5C14", face: 71631, attr: "24", job: "13", rare: 4, nskill: 111631, uskill: 211631, maxLvl: 100, year: 2015, evo: "0-71631#30-71631#50-71631" },
    { id: 71632, name: "\u72F1\u9F99\u517D", face: 71632, attr: "18", job: "13", rare: 3, nskill: 111632, uskill: 211632, maxLvl: 100, year: 2015, evo: "0-71632#30-71632#50-71632" },
    { id: 71634, name: "\u5723\u5149\xB7\u660E\u738B", face: 71634, attr: "11", job: "13", rare: 4, nskill: 111634, uskill: 211634, maxLvl: 100, year: 2015, evo: "0-71632#30-71632#50-71632" },
    { id: 71641, name: "\u5723\u708E\xB7\u51E4\u51F0", face: 71641, attr: "4", job: "13", rare: 4, nskill: 111641, uskill: 211641, maxLvl: 100, year: 2015, evo: "0-71641#30-71641#50-71641" },
    { id: 71649, name: "\u51CC\u9704", face: 71649, attr: "3", job: "13", rare: 3, nskill: 111649, uskill: 211649, maxLvl: 100, year: 2015, evo: "0-71649#30-71649#50-71649" },
    { id: 71652, name: "\u738B\u8005\xB7\u6D1B\u8428", face: 71652, attr: "7", job: "13", rare: 4, nskill: 111652, uskill: 211652, maxLvl: 100, year: 2015, evo: "0-71652#30-71652#50-71652" },
    { id: 71656, name: "\u7CBE\u7075\xB7\u950B\u523A", face: 71656, attr: "22", job: "13", rare: 4, nskill: 111656, uskill: 211656, maxLvl: 100, year: 2015, evo: "0-71656#30-71656#50-71656" },
    { id: 71661, name: "\u7CBE\u7075\xB7\u706B\u88C2", face: 71661, attr: "23", job: "13", rare: 4, nskill: 111661, uskill: 211661, maxLvl: 100, year: 2015, evo: "0-71661#30-71661#50-71661" },
    { id: 71663, name: "\u5E78\u8FD0\u738B\xB7Lucky", face: 71663, attr: "11", job: "13", rare: 4, nskill: 111663, uskill: 211663, maxLvl: 100, year: 2015, evo: "0-71663#30-71663#50-71663" },
    { id: 71665, name: "\u795E\u5175\xB7\u96F7\u9B42", face: 71665, attr: "6", job: "13", rare: 3, nskill: 111665, uskill: 211665, maxLvl: 100, year: 2015, evo: "0-71665#30-71665#50-71665" },
    { id: 71667, name: "\u7CBE\u7075\xB7\u96F7\u9B42", face: 71667, attr: "25", job: "13", rare: 4, nskill: 111667, uskill: 211667, maxLvl: 100, year: 2015, evo: "0-71667#30-71667#50-71667" },
    { id: 71669, name: "\u795E\u5175\xB7\u51A5\u75D5", face: 71669, attr: "8", job: "13", rare: 3, nskill: 111669, uskill: 211669, maxLvl: 100, year: 2015, evo: "0-71669#30-71669#50-71669" },
    { id: 71671, name: "\u7CBE\u7075\xB7\u51A5\u75D5", face: 71671, attr: "24", job: "13", rare: 4, nskill: 111671, uskill: 211671, maxLvl: 100, year: 2015, evo: "0-71671#30-71671#50-71671" },
    { id: 71673, name: "\u840C\u840C\u8FDB\u5316", face: 71673, attr: "3", job: "13", rare: 4, nskill: 111673, uskill: 211673, maxLvl: 100, year: 2015, evo: "0-71673#30-71673#50-71673" },
    { id: 71679, name: "\u7CBE\u7075\xB7\u7384\u7532", face: 71679, attr: "21", job: "13", rare: 4, nskill: 111679, uskill: 211679, maxLvl: 100, year: 2015, evo: "0-71679#30-71679#50-71679" },
    { id: 71682, name: "\u68A6\u4E4B\u5B88\u62A4\u8005", face: 71682, attr: "16", job: "13", rare: 4, nskill: 111682, uskill: 211682, maxLvl: 100, year: 2015, evo: "0-71682#30-71682#50-71682" },
    { id: 71688, name: "\u6D2A\u8352\u6218\u795E", face: 71688, attr: "22", job: "13", rare: 4, nskill: 111688, uskill: 211686, maxLvl: 100, year: 2015, evo: "0-71688#30-71688#50-71688" },
    { id: 71692, name: "\u5BD2\u51B0\xB7\u7075\u738B", face: 71692, attr: "10", job: "13", rare: 4, nskill: 111692, uskill: 211692, maxLvl: 100, year: 2015, evo: "0-71692#30-71692#50-71692" },
    { id: 71698, name: "\u5929\u7FFC-\u2160\u5F0F", face: 71698, attr: "5", job: "13", rare: 3, nskill: 111698, uskill: 211698, maxLvl: 100, year: 2015, evo: "0-71698#30-71698#50-71698" },
    { id: 71708, name: "\u9B54\u9CB8", face: 71708, attr: "6", job: "13", rare: 3, nskill: 111708, uskill: 211708, maxLvl: 100, year: 2015, evo: "0-71708#30-71708#50-71708" },
    { id: 71715, name: "\u7384\u5929\xB7\u86EE\u738B", face: 71715, attr: "3", job: "13", rare: 4, nskill: 111715, uskill: 211715, maxLvl: 100, year: 2015, evo: "0-71715#30-71715#50-71715" },
    { id: 71727, name: "\u52C7\u6C14\xB7\u70ED\u8840\u68A6\u68A6", face: 71727, attr: "4", job: "13", rare: 4, nskill: 111727, uskill: 211727, maxLvl: 100, year: 2015, evo: "0-71727#30-71727#50-71727" },
    { id: 71729, name: "\u65E0\u654C\u9738\u738B\u7CBD", face: 71729, attr: "21", job: "13", rare: 4, nskill: 111729, uskill: 211729, maxLvl: 100, year: 2015, evo: "0-71729#30-71729#50-71729" },
    { id: 71734, name: "\u566C\u9B42\u68A6\u9B54", face: 71734, attr: "8", job: "13", rare: 4, nskill: 111734, uskill: 211734, maxLvl: 100, year: 2015, evo: "0-71734#30-71734#50-71734" },
    { id: 71740, name: "\u6781\u5F71\xB7\u6708\u738B", face: 71740, attr: "8", job: "13", rare: 4, nskill: 111740, uskill: 211740, maxLvl: 100, year: 2015, evo: "0-71740#30-71740#50-71740" },
    { id: 71756, name: "\u4E03\u5BBF\xB7\u9752\u9F99", face: 71756, attr: "9", job: "13", rare: 4, nskill: 111756, uskill: 211756, maxLvl: 100, year: 2015, evo: "0-71756#30-71756#50-71756" },
    { id: 71759, name: "\u65E0\u5FE7", face: 71759, attr: "18", job: "13", rare: 4, nskill: 111759, uskill: 211759, maxLvl: 100, year: 2015, evo: "0-71759#30-71759#50-71759" },
    { id: 71768, name: "\u65E5\u708E\xB7\u6731\u96C0", face: 71768, attr: "4", job: "13", rare: 4, nskill: 111768, uskill: 211768, maxLvl: 100, year: 2015, evo: "0-71768#30-71768#50-71768" },
    { id: 71772, name: "\u5317\u51A5\xB7\u7384\u6B66", face: 71772, attr: "2", job: "13", rare: 4, nskill: 111772, uskill: 211772, maxLvl: 100, year: 2015, evo: "0-71772#30-71772#50-71772" },
    { id: 71797, name: "\u4E3B\u5BB0\u8005\xB7\u8BFA\u4E9A", face: 71797, attr: "16", job: "13", rare: 4, nskill: 111797, uskill: 211797, maxLvl: 100, year: 2015, evo: "0-71797#30-71797#50-71797" },
    { id: 71803, name: "\u7384\u7687", face: 71803, attr: "16", job: "13", rare: 4, nskill: 111803, uskill: 211803, maxLvl: 100, year: 2015, evo: "0-71803#30-71803#50-71803" },
    { id: 71810, name: "\u7075\u513F", face: 71810, attr: "3", job: "13", rare: 4, nskill: 111810, uskill: 211810, maxLvl: 100, year: 2015, evo: "0-71810#30-71810#50-71810" },
    { id: 71813, name: "\u7384\u9704", face: 71813, attr: "3", job: "13", rare: 4, nskill: 111813, uskill: 211813, maxLvl: 100, year: 2015, evo: "0-71813#30-71813#50-71813" },
    { id: 71816, name: "\u5154\u795E", face: 71816, attr: "4", job: "13", rare: 4, nskill: 111816, uskill: 211816, maxLvl: 100, year: 2015, evo: "0-71816#30-71816#50-71816" },
    { id: 71820, name: "\u68B5\u5929", face: 71820, attr: "12", job: "13", rare: 4, nskill: 111820, uskill: 211820, maxLvl: 100, year: 2015, evo: "0-71820#30-71820#50-71820" },
    { id: 71828, name: "\u4E3B\u5BB0\u8005\xB7\u9F99\u708E", face: 71828, attr: "3", job: "13", rare: 4, nskill: 111828, uskill: 211828, maxLvl: 100, year: 2015, evo: "0-71828#20-71828#50-71828" },
    { id: 71830, name: "\u795E\u70BD\xB7\u6D41\u7130\u970D\u5C14", face: 71830, attr: "4", job: "13", rare: 4, nskill: 111830, uskill: 211830, maxLvl: 100, year: 2015, evo: "0-71830#20-71830#50-71830" },
    { id: 71832, name: "\u5C0F\u592A\u5B50", face: 71832, attr: "4", job: "13", rare: 4, nskill: 111832, uskill: 211832, maxLvl: 100, year: 2015, evo: "0-71832#30-71832#50-71832" },
    { id: 71839, name: "\u9547\u5854\u5C06\u519B", face: 71839, attr: "4", job: "13", rare: 3, nskill: 111839, uskill: 211839, maxLvl: 100, year: 2015, evo: "0-71839#30-71839#50-71839" },
    { id: 71848, name: "\u6D41\u513F", face: 71848, attr: "11", job: "13", rare: 4, nskill: 111848, uskill: 211848, maxLvl: 100, year: 2015, evo: "0-71848#30-71848#50-71848" },
    { id: 71851, name: "\u6DF7\u5143\xB7\u771F\u9F99", face: 71851, attr: "9", job: "13", rare: 4, nskill: 111851, uskill: 211851, maxLvl: 100, year: 2015, evo: "0-71851#30-71851#50-71851" },
    { id: 71853, name: "\u5C0F\u9C7C\u513F", face: 71853, attr: "3", job: "13", rare: 3, nskill: 111853, uskill: 211853, maxLvl: 100, year: 2015, evo: "0-71853#30-71853#50-71853" },
    { id: 71859, name: "\u4E09\u95EA\u771F\u4EBA", face: 71859, attr: "12", job: "13", rare: 4, nskill: 111859, uskill: 211859, maxLvl: 100, year: 2015, evo: "0-71859#30-71859#50-71859" },
    { id: 71862, name: "\u8F6E\u56DE", face: 71862, attr: "7", job: "13", rare: 4, nskill: 111862, uskill: 211862, maxLvl: 100, year: 2015, evo: "0-71862#30-71862#50-71862" },
    { id: 71866, name: "\u4E3B\u5BB0\u8005\xB7\u5E1D\u91CA\u5929", face: 71866, attr: "11", job: "13", rare: 4, nskill: 111866, uskill: 211866, maxLvl: 100, year: 2015, evo: "0-71866#30-71866#50-71866" },
    { id: 71868, name: "\u7075\u7130\u517D", face: 71868, attr: "8", job: "13", rare: 3, nskill: 111868, uskill: 211868, maxLvl: 100, year: 2015, evo: "0-71868#30-71868#50-71868" },
    { id: 71873, name: "\u708E\u4E4B\u6781\xB7\u4E0D\u7834", face: 71873, attr: "4", job: "13", rare: 4, nskill: 111873, uskill: 211873, maxLvl: 100, year: 2015, evo: "0-71873#30-71873#50-71873" },
    { id: 71876, name: "\u4E00\u9E23", face: 71876, attr: "14", job: "13", rare: 4, nskill: 111876, uskill: 211876, maxLvl: 100, year: 2015, evo: "0-71876#30-71876#50-71876" },
    { id: 71880, name: "Mr\u8D85", face: 71880, attr: "4", job: "13", rare: 4, nskill: 111880, uskill: 211880, maxLvl: 100, year: 2015, evo: "0-71880#30-71880#50-71880" },
    { id: 71889, name: "\u4E3B\u5BB0\u8005\xB7\u963F\u745E\u65AF", face: 71889, attr: "2", job: "13", rare: 4, nskill: 111889, uskill: 211889, maxLvl: 100, year: 2015, evo: "0-71889#30-71889#50-71889" },
    { id: 71891, name: "\u4E09\u5200", face: 71891, attr: "8", job: "13", rare: 4, nskill: 111891, uskill: 211891, maxLvl: 100, year: 2015, evo: "0-71891#30-71891#50-71891" },
    { id: 71895, name: "\u6597\u7F57", face: 71895, attr: "16", job: "13", rare: 4, nskill: 111895, uskill: 211895, maxLvl: 100, year: 2015, evo: "0-71895#30-71895#50-71895" },
    { id: 71897, name: "\u68B5\u661F", face: 71897, attr: "3", job: "13", rare: 4, nskill: 111897, uskill: 211897, maxLvl: 100, year: 2015, evo: "0-71897#30-71897#50-71897" },
    { id: 71899, name: "\u5B50\u5D16", face: 71899, attr: "10", job: "13", rare: 4, nskill: 111899, uskill: 211899, maxLvl: 100, year: 2015, evo: "0-71899#30-71899#50-71899" },
    { id: 71999, name: "\u7535\u4E4B\u9F99\u5B88", face: 71999, attr: "6", job: "3", rare: 3, nskill: 120999, uskill: 220999, maxLvl: 100, evo: "0-71999#20-71999#50-71999" },
    { id: 72999, name: "\u5730\u795E\u7ED3\u6676", face: 72999, attr: "7", job: "2", rare: 3, nskill: 130999, uskill: 230999, maxLvl: 100, evo: "0-72999#20-72999#50-72999" },
    { id: 73999, name: "\u96F7\u795E\u7ED3\u6676", face: 73999, attr: "6", job: "3", rare: 3, nskill: 140999, uskill: 240999, maxLvl: 100, evo: "0-73999#20-73999#50-73999" },
    { id: 74999, name: "\u9F13\u821E\u4E4B\u77F3", face: 74999, attr: "6", job: "4", rare: 3, nskill: 150999, uskill: 250999, maxLvl: 100, evo: "0-74999#20-74999#50-74999" },
    { id: 75999, name: "\u5438\u6536\u4E4B\u77F3", face: 75999, attr: "6", job: "6", rare: 3, nskill: 160999, uskill: 260999, maxLvl: 100, evo: "0-75999#20-75999#50-75999" },
    { id: 80061, name: "\u6492\u53E4\u7279", face: 80061, attr: "2", job: "6", rare: 3, nskill: 100061, uskill: 200061, maxLvl: 100, evo: "0-80061#20-80061#50-80061" },
    { id: 80067, name: "\u84DD\u6CE2\u8482", face: 80067, attr: "3", job: "3", rare: 3, nskill: 100067, uskill: 200067, maxLvl: 100, evo: "0-80067#20-80067#50-80067" },
    { id: 80070, name: "\u6028\u6BD2\u7075\u5B9D", face: 80070, attr: "7", job: "2", rare: 3, nskill: 100070, uskill: 200070, maxLvl: 100, evo: "0-80070#20-80070#50-80070" },
    { id: 80322, name: "\u6697\u5F71\u6240\u7F57", face: 80322, attr: "8", job: "1", rare: 3, nskill: 100322, uskill: 200322, maxLvl: 100, evo: "0-80322#20-80322#50-80322" },
    { id: 80358, name: "\u661F\u683C\u7236\u4EB2", face: 80358, attr: "6", job: "13", rare: 3, nskill: 120358, uskill: 220358, maxLvl: 100, evo: "0-80358#30-80358#50-80358" },
    { id: 80359, name: "\u661F\u683C\u6BCD\u4EB2", face: 80359, attr: "11", job: "13", rare: 3, nskill: 120359, uskill: 220359, maxLvl: 100, evo: "0-80359#30-80359#50-80359" },
    { id: 80384, name: "\u6697\u5F71\u5927\u5E1D", face: 80384, attr: "8", job: "13", rare: 3, nskill: 120384, uskill: 221384, maxLvl: 100, evo: "0-70384#30-70384#50-70384" },
    { id: 80396, name: "\u7075\u98CE", face: 80396, attr: "5", job: "13", rare: 3, nskill: 120396, uskill: 220396, maxLvl: 100, evo: "0-80396#20-80396#50-80396" },
    { id: 80496, name: "\u8BFA\u4E9A", face: 80496, attr: "16", job: "13", rare: 3, nskill: 120496, uskill: 220496, maxLvl: 100, evo: "0-80496#30-80496#50-80496" },
    { id: 80511, name: "\u963F\u4FEE", face: 80511, attr: "18", job: "1", rare: 3, nskill: 100511, uskill: 200511, maxLvl: 100, evo: "0-80511#20-80511#50-80511" },
    { id: 80512, name: "\u4F20\u5947\u4FEE\u5C14", face: 80512, attr: "18", job: "13", rare: 3, nskill: 110512, uskill: 210512, maxLvl: 100, evo: "0-80512#20-80512#50-80512" },
    { id: 80738, name: "\u5C0F\u708E", face: 80738, attr: "20", job: "13", rare: 3, nskill: 110738, uskill: 210738, maxLvl: 100, evo: "0-80738#30-80738#50-80738" },
    { id: 80739, name: "\u9F99\u708E", face: 80739, attr: "18", job: "13", rare: 3, nskill: 120739, uskill: 220739, maxLvl: 100, evo: "0-80739#30-80739#50-80739" },
    { id: 80803, name: "\u5409\u5C14\u65AF", face: 80803, attr: "17", job: "13", rare: 3, nskill: 120803, uskill: 220803, maxLvl: 100, evo: "0-80803#30-80803#50-80803" },
    { id: 80871, name: "\u960E\u7F57", face: 80871, attr: "18", job: "13", rare: 3, nskill: 120871, uskill: 220871, maxLvl: 100, evo: "0-80871#30-80871#50-80871" },
    { id: 80874, name: "S\u6781\u6218\u5C06", face: 80874, attr: "13", job: "13", rare: 3, nskill: 120874, uskill: 220874, maxLvl: 100, year: 2015, evo: "0-80874#30-80874#50-80874" },
    { id: 80889, name: "N\u6781\u6218\u5C06", face: 80889, attr: "13", job: "13", rare: 3, nskill: 120889, uskill: 220889, maxLvl: 100, year: 2015, evo: "0-80889#30-80889#50-80889" },
    { id: 80904, name: "\u72C2\u5200\u6218\u5723", face: 80904, attr: "20", job: "13", rare: 4, nskill: 120904, uskill: 220904, maxLvl: 100, year: 2015, evo: "0-80904#30-80904#50-80904" },
    { id: 80919, name: "\u708E\u795E", face: 80919, attr: "4", job: "13", rare: 3, nskill: 120919, uskill: 220919, maxLvl: 100, evo: "0-80919#30-80919#50-80919" },
    { id: 80922, name: "\u5F71\u738B", face: 80922, attr: "18", job: "13", rare: 3, nskill: 120922, uskill: 220922, maxLvl: 100, evo: "0-80922#30-80922#50-80922" },
    { id: 80963, name: "\u9B54\u80FD\u673A\u7532", face: 80963, attr: "13", job: "13", rare: 3, nskill: 120963, uskill: 220963, maxLvl: 100, evo: "0-80963#30-80963#50-80963" },
    { id: 80971, name: "\u5965\u4E49\xB7\u7075\u98CE", face: 80971, attr: "5", job: "13", rare: 3, nskill: 120971, uskill: 220971, maxLvl: 100, evo: "0-80971#30-80971#50-80971" },
    { id: 81008, name: "\u5229\u5203\u673A\u7532", face: 81008, attr: "13", job: "13", rare: 3, nskill: 121008, uskill: 221008, maxLvl: 100, evo: "0-81008#30-81008#50-81008" },
    { id: 81019, name: "\u4E03\u8679\u5FA1\u9F99", face: 81019, attr: "9", job: "13", rare: 3, nskill: 121019, uskill: 221019, maxLvl: 100, evo: "0-81019#30-81019#50-81019" },
    { id: 81034, name: "\u5C0F\u51A5", face: 81034, attr: "8", job: "13", rare: 3, nskill: 121036, uskill: 221036, maxLvl: 100, evo: "0-81036#30-81036#50-81036" },
    { id: 81036, name: "\u5C0F\u754C", face: 81036, attr: "11", job: "13", rare: 3, nskill: 111035, uskill: 211035, maxLvl: 100, evo: "0-71035#30-71035#50-81035" },
    { id: 81053, name: "\u5DE8\u70AE\u673A\u7532", face: 81053, attr: "13", job: "13", rare: 3, nskill: 121053, uskill: 221053, maxLvl: 100, evo: "0-81053#30-81053#50-81053" },
    { id: 81149, name: "\u7A7A\u7687", face: 81149, attr: "10", job: "13", rare: 3, nskill: 121149, uskill: 221149, maxLvl: 100, evo: "0-81149#30-81149#50-81149" },
    { id: 81184, name: "\u6D74\u706B\u51E4\u51F0", face: 81184, attr: "4", job: "13", rare: 4, nskill: 121184, uskill: 221184, maxLvl: 100, year: 2015, evo: "0-81184#30-81184#50-81184" },
    { id: 81496, name: "\u5929\u715E", face: 81496, attr: "17", job: "13", rare: 3, nskill: 121496, uskill: 221496, maxLvl: 100, evo: "0-81496#30-81496#50-81496" },
    { id: 90061, name: "\u6492\u53E4\u7279", face: 90061, attr: "2", job: "6", rare: 3, nskill: 110061, uskill: 210061, maxLvl: 100, evo: "0-90061#20-90061#50-90061" },
    { id: 90064, name: "\u7206\u7532\u5409\u65AF", face: 90064, attr: "4", job: "5", rare: 3, nskill: 110064, uskill: 210064, maxLvl: 100, evo: "0-90064#20-90064#50-90064" },
    { id: 90067, name: "\u84DD\u6CE2\u8482", face: 90067, attr: "3", job: "3", rare: 3, nskill: 110067, uskill: 210067, maxLvl: 100, evo: "0-90067#20-90067#50-90067" },
    { id: 90070, name: "\u6028\u6BD2\u7075\u5B9D", face: 90070, attr: "7", job: "2", rare: 3, nskill: 110070, uskill: 210070, maxLvl: 100, evo: "0-90070#20-90070#50-90070" },
    { id: 90073, name: "\u5361\u96C5\u516C\u4E3B", face: 90073, attr: "5", job: "4", rare: 3, nskill: 110073, uskill: 210073, maxLvl: 100, evo: "0-90073#20-90073#50-90073" },
    { id: 90106, name: "\u5BD2\u51B0\u9A91\u58EB", face: 90106, attr: "10", job: "5", rare: 3, nskill: 110106, uskill: 210106, maxLvl: 100, evo: "0-90106#20-90106#50-90106" },
    { id: 90322, name: "\u6697\u5F71\u6240\u7F57", face: 90322, attr: "8", job: "1", rare: 3, nskill: 110322, uskill: 210322, maxLvl: 100, evo: "0-90322#20-90322#50-90322" },
    { id: 90904, name: "\u72C2\u5200\u6218\u5723", face: 90904, attr: "20", job: "13", rare: 4, nskill: 130904, uskill: 230904, maxLvl: 100, year: 2015, evo: "0-80904#30-80904#50-80904" },
    { id: 91035, name: "\u51A5\u7687", face: 91035, attr: "8", job: "13", rare: 3, nskill: 111066, uskill: 211066, maxLvl: 100, evo: "0-71066#30-71066#50-71066" },
    { id: 101341, name: "\u76D6\u4E16\u6218\u795E", face: 101341, attr: "24", job: "1", rare: 4, nskill: 121341, uskill: 221341, maxLvl: 100, year: 2015, evo: "0-1341#30-1341#50-1341" },
    { id: 101414, name: "\u9F99\u795E\u4E4B\u529B", face: 101414, attr: "9", job: "1", rare: 4, nskill: 121414, uskill: 221414, maxLvl: 100, year: 2015, evo: "0-101414#30-101414#50-101414" },
    { id: 101833, name: "\u6DF7\u5929\u592A\u5B50", face: 101833, attr: "23", job: "1", rare: 4, nskill: 101833, uskill: 201833, maxLvl: 100, year: 2015, evo: "0-1833#30-1833#50-1833" },
    { id: 111691, name: "\u7EA2\u51B0\u96D5", face: 111691, attr: "10", job: "6", rare: 1, nskill: 111691, uskill: 211691, maxLvl: 100, year: 2015, evo: "0-111691#30-111691#50-111691" },
    { id: 120692, name: "\u5DE8\u7075\u795E", face: 120692, attr: "14", job: "5", rare: 3, nskill: 110691, uskill: 210691, maxLvl: 100, evo: "0-70691#30-70691#50-70691" },
    { id: 121691, name: "\u7EFF\u51B0\u96D5", face: 121691, attr: "10", job: "6", rare: 1, nskill: 121691, uskill: 221691, maxLvl: 100, year: 2015, evo: "0-121691#30-121691#50-121691" },
    { id: 131691, name: "\u6A59\u51B0\u96D5", face: 131691, attr: "10", job: "6", rare: 1, nskill: 131691, uskill: 231691, maxLvl: 100, year: 2015, evo: "0-131691#30-131691#50-131691" }
  ];

  // server/src/game/sfs2014/data/wild2014.json
  var wild2014_default = {
    "11": { scene: "windbellcrossing", fights: { "1": [10, 5], "2": [137, 5], "3": [25, 6], "4": [10, 5], "5": [25, 6], "6": [119, 5] } },
    "12": { scene: "bluedragonbay", fights: { "1": [16, 10], "2": [19, 8], "3": [13, 5], "4": [19, 6], "5": [143, 10] } },
    "15": { scene: "tacticalzone", fights: { "1": [86, 10], "2": [86, 15], "3": [87, 20], "4": [87, 20] } },
    "20": { scene: "qiaoqiaocun", fights: { "1": [10, 10], "2": [137, 12], "3": [25, 13], "4": [10, 15], "5": [137, 15] } },
    "22": { scene: "forest", fights: { "1": [11, 25], "2": [138, 20], "3": [26, 25], "4": [11, 20], "5": [138, 23] } },
    "29": { scene: "cryingcliff", fights: { "1": [122, 10], "2": [125, 10], "3": [125, 12], "4": [122, 10] } },
    "30": { scene: "fallingstargrass", fights: { "1": [110, 10], "2": [116, 12], "3": [110, 13], "4": [116, 15], "5": [508, 8] } },
    "34": { scene: "bluedragonadytum", fights: { "1": [16, 19], "2": [19, 13], "3": [13, 16], "4": [14, 22] } },
    "35": { scene: "watchdragonplatform", fights: { "1": [17, 28], "2": [20, 28], "3": [14, 25], "4": [14, 32] } },
    "36": { scene: "iceark", fights: { "1": [95, 10], "2": [98, 10], "3": [95, 12], "4": [98, 12], "5": [502, 10], "6": [508, 8] } },
    "37": { scene: "sandcity", fights: { "1": [92, 10], "2": [107, 12], "3": [107, 10], "4": [92, 12] } },
    "38": { scene: "doomsdaymountain", fights: { "1": [101, 10], "2": [113, 10], "3": [101, 12], "4": [113, 12] } },
    "39": { scene: "shenshe", fights: { "1": [101, 15], "2": [113, 15], "3": [101, 16], "4": [113, 16] } },
    "40": { scene: "hugestonelineup", fights: { "1": [141, 22], "2": [117, 22], "3": [111, 22], "4": [141, 25] } },
    "43": { scene: "kaya", fights: { "1": [125, 15], "2": [122, 15], "3": [125, 16], "4": [122, 18] } },
    "46": { scene: "xingkong", fights: { "1": [185, 6], "2": [185, 15], "3": [186, 22], "4": [186, 25] } },
    "47": { scene: "cloudtop", fights: { "1": [182, 8], "2": [182, 16], "3": [183, 25], "4": [183, 35] } },
    "51": { scene: "grange", fights: { "1": [205, 6], "2": [205, 8], "3": [206, 20], "4": [206, 20] } },
    "53": { scene: "loveisland", fights: { "1": [195, 6], "2": [195, 8], "3": [196, 20], "4": [196, 20] } },
    "54": { scene: "hitmonsterisland", fights: { "1": [1328, 8], "2": [1042, 15], "3": [520, 30], "4": [92, 14], "5": [140, 22], "6": [206, 24], "7": [98, 32] } },
    "57": { scene: "truthvillage", fights: { "1": [222, 15], "2": [224, 25], "3": [224, 25], "4": [222, 15] } },
    "58": { scene: "earthzone", fights: { "1": [221, 8], "2": [219, 10], "3": [220, 25], "4": [220, 20] } },
    "61": { scene: "middlehitmonsterisland", fights: { "1": [521, 40], "2": [1329, 40], "3": [1043, 35], "4": [220, 37], "5": [117, 36], "6": [111, 36], "7": [123, 38] } },
    "71": { scene: "olympicsquare", fights: { "1": [278, 8], "2": [279, 20], "3": [278, 8], "4": [279, 20] } },
    "74": { scene: "baijinhangong", fights: { "1": [297, 6], "2": [329, 35] } },
    "75": { scene: "guohuidasha", fights: { "1": [299, 6], "2": [329, 28] } },
    "76": { scene: "londontower", fights: { "1": [295, 6], "2": [328, 18] } },
    "77": { scene: "tairiver", fights: { "1": [293, 6], "2": [297, 6], "3": [297, 6] } },
    "79": { scene: "thunderroad", fights: { "1": [317, 10], "2": [318, 16], "3": [317, 16], "4": [318, 22], "5": [123, 25], "6": [126, 25] } },
    "80": { scene: "thundergodroom", fights: { "1": [317, 16], "2": [318, 35], "3": [318, 30], "4": [318, 35], "5": [123, 33], "6": [126, 37] } },
    "86": { scene: "luoshatemple", fights: { "1": [108, 23], "2": [93, 25], "3": [93, 28], "4": [108, 32], "5": [94, 35], "6": [109, 38] } },
    "88": { scene: "thunderbossroom", fights: { "1": [319, 40], "2": [318, 35], "3": [318, 32], "4": [319, 35], "5": [124, 36], "6": [127, 40] } },
    "91": { scene: "sandroad", fights: { "1": [108, 25], "2": [93, 25], "3": [92, 16], "4": [107, 18], "5": [92, 20], "6": [107, 23] } },
    "94": { scene: "highhitmonsterisland", fights: { "1": [521, 50], "2": [1043, 50], "3": [1329, 50], "4": [319, 50], "5": [103, 45], "6": [97, 48], "7": [184, 48] } },
    "99": { scene: "halfheavenandearth", fights: { "1": [363, 8], "2": [361, 8], "3": [362, 20], "4": [364, 20] } },
    "100": { scene: "undergroundcity", fights: { "1": [363, 8], "2": [364, 20], "3": [363, 14], "4": [364, 22] } },
    "101": { scene: "undergroundtemple", fights: { "1": [363, 8], "2": [364, 25], "3": [363, 18], "4": [364, 30] } },
    "102": { scene: "familycity", fights: { "1": [368, 8], "2": [369, 20], "3": [368, 14], "4": [369, 22] } },
    "103": { scene: "skycity", fights: { "1": [361, 8], "2": [362, 20], "3": [361, 14], "4": [362, 22] } },
    "104": { scene: "skytemple", fights: { "1": [361, 15], "2": [362, 25], "3": [361, 18], "4": [362, 30] } },
    "118": { scene: "lovepark", fights: { "1": [442, 8], "2": [442, 10], "3": [444, 8], "4": [444, 10] } },
    "119": { scene: "furnituremountain", fights: { "1": [475, 8], "2": [476, 20], "3": [475, 8], "4": [476, 20] } },
    "122": { scene: "weizhengbatleship", fights: { "1": [484, 8], "2": [485, 20], "3": [484, 8], "4": [485, 20] } },
    "126": { scene: "wondericeberg", fights: { "1": [516, 8], "2": [517, 20], "3": [516, 8], "4": [517, 20], "5": [508, 8] } },
    "127": { scene: "auroraarea", fights: { "1": [516, 8], "2": [517, 20], "3": [516, 8], "4": [517, 20] } },
    "139": { scene: "stargodspace", fights: { "1": [602, 8], "2": [603, 32], "3": [602, 10], "4": [603, 30] } },
    "140": { scene: "xingjiezhimen", fights: { "1": [602, 8], "2": [603, 32], "3": [602, 10], "4": [603, 30] } },
    "141": { scene: "xingshenjiejindi", fights: { "1": [602, 8], "2": [602, 10] } },
    "144": { scene: "shinianzhijing", fights: { "1": [602, 10], "2": [603, 30], "3": [602, 20] } },
    "145": { scene: "bainianzhijing", fights: { "1": [603, 38], "2": [602, 28], "3": [603, 42] } },
    "146": { scene: "qiannianzhijing", fights: { "1": [602, 28], "2": [603, 48], "3": [603, 58] } },
    "150": { scene: "shouhuzhilu", fights: { "1": [602, 8], "2": [602, 10] } },
    "152": { scene: "xinchunleyuan", fights: { "1": [642, 8], "2": [91, 50] } },
    "157": { scene: "dragoncitydoor", fights: { "1": [664, 8], "2": [665, 32], "3": [664, 10], "4": [665, 30] } },
    "161": { scene: "firecloudmountain", fights: { "1": [664, 8], "2": [665, 32], "3": [664, 10], "4": [665, 30] } },
    "163": { scene: "zuihuamigu", fights: { "1": [688, 8], "2": [689, 32], "3": [688, 10], "4": [689, 30] } },
    "165": { scene: "julingshen", fights: { "1": [694, 8], "2": [695, 32], "3": [694, 10], "4": [695, 30] } },
    "168": { scene: "taoyuanyabi", fights: { "1": [694, 8], "2": [695, 32], "3": [694, 10], "4": [695, 30] } },
    "170": { scene: "dragoncitypark", fights: { "1": [719, 8], "2": [720, 32], "3": [719, 10], "4": [720, 30] } },
    "179": { scene: "lightspace", fights: { "1": [766, 8], "2": [767, 32], "3": [766, 10], "4": [767, 30] } },
    "180": { scene: "nightspace", fights: { "1": [775, 8], "2": [776, 32], "3": [775, 10], "4": [776, 30] } },
    "181": { scene: "pastspace", fights: { "1": [775, 8], "2": [766, 1] } },
    "183": { scene: "furturespace", fights: { "1": [775, 8], "2": [766, 10] } },
    "184": { scene: "hetispace", fights: { "1": [775, 8], "2": [776, 32], "3": [775, 8], "4": [776, 30] } },
    "185": { scene: "hetispacefb", fights: { "1": [775, 8], "2": [776, 32], "3": [775, 8], "4": [776, 30] } },
    "199": { scene: "shengshouforest", fights: { "1": [25, 8], "2": [13, 8], "3": [16, 8] } },
    "200": { scene: "secretforest", fights: { "1": [10, 8], "2": [209, 8], "3": [19, 8], "4": [116, 8] } },
    "206": { scene: "milinhuanjing", fights: { "1": [865, 10], "2": [140, 12], "3": [95, 10], "4": [34, 8], "5": [863, 10] } },
    "208": { scene: "yanluoforest", fights: { "1": [877, 8], "2": [878, 32], "3": [877, 10], "4": [878, 30] } },
    "210": { scene: "xiaonuoforest", fights: { "1": [865, 10], "2": [866, 30], "3": [95, 10], "4": [96, 30] } },
    "235": { scene: "fishingsea", fights: { "1": [954, 8], "2": [954, 10], "3": [954, 12], "4": [954, 18] } },
    "237": { scene: "skyspace", fights: { "1": [221, 8], "2": [219, 10], "3": [220, 25], "4": [220, 20] } },
    "254": { scene: "vampriecastle", fights: { "1": [1031, 10], "2": [1031, 15], "3": [1031, 12], "4": [1031, 18] } },
    "263": { scene: "minghuangshengdi", fights: { "1": [243, 10], "2": [244, 22], "3": [243, 15], "4": [244, 25] } },
    "270": { scene: "heartholycity", fights: { "1": [775, 8], "2": [776, 32], "3": [516, 8], "4": [517, 20] } },
    "271": { scene: "disorderholycity", fights: { "1": [122, 10], "2": [186, 22], "3": [185, 6], "4": [123, 25] } },
    "272": { scene: "fellowshipholycity", fights: { "1": [209, 8], "2": [210, 22], "3": [1075, 15], "4": [1076, 32], "5": [1076, 32] } },
    "330": { scene: "youkongcity", fights: { "1": [1318, 15], "2": [1319, 32], "3": [1318, 22] } },
    "333": { scene: "sanguocamp", fights: { "1": [1328, 15], "2": [1328, 22], "3": [1329, 32], "4": [1329, 32] } },
    "334": { scene: "qingquanlangqiao", fights: { "1": [1318, 15], "2": [1318, 22], "3": [1319, 30], "4": [1319, 32] } },
    "358": { scene: "moonalley", fights: { "1": [1454, 15], "2": [1454, 22], "3": [1454, 30], "4": [1454, 32] } }
  };

  // server/src/game/sfs2014/battle.ts
  var PETS = new Map(pets2014_default.map((p) => [p.id, p]));
  function petDef(id) {
    return PETS.get(id);
  }
  function allPets() {
    return [...PETS.values()];
  }
  var MAX_VIGOUR = 100;
  var MAX_ROUNDS = 30;
  var JOB = {
    "1": [1, 1.25, 0.9, 1.05],
    "2": [1.35, 0.85, 1.35, 0.85],
    "3": [0.9, 1.15, 0.85, 1.3],
    "4": [1.1, 0.95, 1.05, 1],
    "5": [0.95, 1.2, 0.9, 1.1],
    "6": [1.1, 1.05, 1.05, 0.95]
  };
  function makeFighter(spec, team, player, cell, fid, rnd) {
    const def = PETS.get(spec.id);
    if (!def) return null;
    const lvl = Math.max(1, Math.min(def.maxLvl || 100, Math.floor(spec.lvl || 1)));
    const [fh, fa, fd, fs] = JOB[String(def.job).split(/[-,]/)[0]] ?? [1, 1, 1, 1];
    const rare = 1 + Math.max(0, (def.rare || 1) - 1) * 0.08;
    const maxHp = Math.round((120 + lvl * 28) * fh * rare * (spec.hpPct ?? 1));
    return {
      def,
      fid,
      team,
      player,
      cell,
      lvl,
      maxHp,
      hp: maxHp,
      atk: Math.round((22 + lvl * 5.2) * fa * rare * (spec.atkPct ?? 1)),
      dfn: Math.round((12 + lvl * 2.6) * fd * rare * (spec.dfnPct ?? 1)),
      spd: Math.round((30 + lvl * 1.5) * fs * rare + rnd() * 10),
      vig: 0
    };
  }
  function rng(seed) {
    let s = seed >>> 0 || 1;
    return () => {
      s ^= s << 13;
      s >>>= 0;
      s ^= s >>> 17;
      s ^= s << 5;
      s >>>= 0;
      return s / 4294967296;
    };
  }
  function fighterInfo(f) {
    return {
      id: f.fid,
      name: f.def.name,
      raceId: f.def.id,
      faceId: f.def.face,
      lvl: f.lvl,
      hp: f.hp,
      maxHp: f.maxHp,
      vigour: f.vig,
      ics: false,
      ias: false,
      ibs: false,
      nskill: f.def.nskill,
      uskills: f.def.uskill,
      suskill: 0,
      attr: f.def.attr,
      x: f.cell % 3,
      y: Math.floor(f.cell / 3),
      bfs: ""
    };
  }
  function fight(a, b, battleType, scene, seed = Date.now(), rules = {}) {
    const rnd = rng(seed);
    const sides = [a, b];
    const teams = [[], []];
    let fid = 1;
    sides.forEach((side, t) => {
      side.pets.slice(0, 9).forEach((spec, i) => {
        const f = makeFighter(spec, t, side.name, spec.cell ?? i, fid, rnd);
        if (f) {
          teams[t].push(f);
          fid++;
        }
      });
    });
    if (!teams[0].length || !teams[1].length) throw new Error("a side has no \u7CBE\u7075 the server knows");
    const all = [...teams[0], ...teams[1]];
    const rounds = [];
    const alive = (t) => teams[t].filter((f) => f.hp > 0);
    let csn = 0;
    const maxRounds = rules.maxRounds ?? MAX_ROUNDS;
    for (let round = 1; round <= maxRounds && alive(0).length && alive(1).length; round++) {
      const order = all.filter((f) => f.hp > 0).sort((x, y) => y.spd - x.spd || x.fid - y.fid);
      for (const src of order) {
        if (src.hp <= 0) continue;
        const foes = alive(1 - src.team);
        if (!foes.length) break;
        const tgt = foes.sort((x, y) => x.cell - y.cell)[0];
        const unique = src.vig >= MAX_VIGOUR;
        const hit = unique || rnd() >= 0.05;
        const crit = hit && rnd() < 0.1;
        let dmg = 0;
        if (hit) {
          const base = Math.max(1, src.atk * (0.95 + rnd() * 0.1) - tgt.dfn * 0.5);
          dmg = Math.max(1, Math.round(base * (unique ? 2 : 1) * (crit ? 1.5 : 1)));
          dmg = Math.min(dmg, tgt.hp);
        }
        const srcVig = unique ? -src.vig : Math.min(25, MAX_VIGOUR - src.vig);
        src.vig += srcVig;
        const tgtVig = hit && tgt.hp - dmg > 0 ? Math.min(15, MAX_VIGOUR - tgt.vig) : 0;
        tgt.hp -= dmg;
        tgt.vig += tgtVig;
        csn++;
        rounds.push({
          cti: src.team,
          cpn: src.player,
          cci: src.fid,
          si: unique ? src.def.uskill : src.def.nskill,
          ses: 1,
          isor: false,
          cn: { att_hps: "", att_vgs: srcVig ? String(srcVig) : "", ahp: src.hp, avg: src.vig },
          trl: [{
            tti: tgt.team,
            tpn: tgt.player,
            tci: tgt.fid,
            ishit: hit,
            iscr: crit,
            isbl: false,
            // issb: a counter-attack; isse: the skill reaches the target (SkillResult.effect: a
            // target it does not reach is not played).
            issb: false,
            isse: true,
            isIm: false,
            tn: { att_hps: hit ? String(-dmg) : "", att_vgs: tgtVig ? String(tgtVig) : "", ahp: tgt.hp, avg: tgt.vig }
          }],
          prl: [],
          csn,
          pr: round
        });
      }
    }
    let win;
    if (!alive(1).length) win = 0;
    else if (!alive(0).length) win = 1;
    else if (rules.timeoutWinner !== void 0) win = rules.timeoutWinner;
    else {
      const share = (t) => teams[t].reduce((s, f) => s + f.hp, 0) / teams[t].reduce((s, f) => s + f.maxHp, 0);
      win = share(0) >= share(1) ? 0 : 1;
    }
    for (const f of all) {
      f.hp = f.maxHp;
      f.vig = 0;
    }
    const player = (side, t) => ({
      id: t + 1,
      name: side.name,
      rn: side.nick,
      fp: teams[t].reduce((s, f) => s + f.atk + f.dfn + Math.round(f.maxHp / 10), 0),
      sp: 0,
      fm: 1,
      fl: 1,
      type: side.npc ? 1 : 0,
      x: 0,
      y: 0,
      hs: 0,
      cts: teams[t].map(fighterInfo)
    });
    const bi = String(seed);
    const br = {
      or: { sn: scene, team: [{ id: 0, players: [player(a, 0)] }, { id: 1, players: [player(b, 1)] }] },
      fr: [{ pan: a.name, pbn: b.name, bfn: 0, isf: true, pr: { ml: [], dl: [] }, rl: rounds }],
      win,
      bi,
      "1bt": battleType,
      abs: "",
      nn: a.nick,
      un: a.name
    };
    return { br, win };
  }
  function bagAndWarehouse(p) {
    const all = bagOf(p).filter((x) => PETS.has(x.id));
    const bag = all.filter((x) => !x.wh).slice(0, 6);
    return { bag, rest: all.filter((x) => !bag.includes(x)) };
  }
  function placeNew(p, pet) {
    if (bagAndWarehouse(p).bag.length >= 6) pet.wh = true;
    bagOf(p).push(pet);
  }
  var WILD = wild2014_default;
  var TEAM_SIZE = 3;
  var STARTER = { id: 1, lvl: 5 };
  var FORMATION_MAX_LEVEL = 10;
  function formationLevelUpCost(level) {
    return 1e3 * level;
  }
  var FORMATION_QUESTS = { 7: 1, 8: 3, 9: 2, 98: 4, 288: 5, 291: 8, 421: 6, 578: 7 };
  var FORMATION_STUDY_FIGHTS = [0, 9, 8, 38, 70, 72, 91, 95];
  var FORMATION_CHALLENGE_FIGHTS = [10, 12, 11, 39, 71, 73, 92, 96];
  function learnFormation(s, p, id) {
    const f = formationsOf(p);
    if (f.list.some((x) => x.id === id)) return false;
    const cur = f.list.find((x) => x.id === f.cfid);
    const rec = { id, lv: 1, ps: placeOn(id, cur ? cur.ps.split("#").map(Number).filter((x) => x > 0) : bagOf(p).map((x) => x.uid)) };
    f.list.push(rec);
    s.note(`formation: ${p.name} learns formation ${id}`);
    s.sendBytes(S.ext({ _cmd: "2_2_1", fs: { ...formationRow(rec), hr: false } }), "2_2_1 new formation");
    return true;
  }
  var OPENED_FORMATIONS = [10, 11];
  var FORMATION_OPEN_COST = 2e4;
  var FORMATION_CELLS = {
    1: [1, 3, 4, 5, 7],
    2: [0, 3, 4, 7, 8],
    3: [0, 2, 3, 5, 7],
    4: [0, 1, 2, 4, 7],
    5: [1, 2, 3, 5, 6],
    6: [1, 3, 5, 6, 8],
    7: [0, 2, 4, 6, 8],
    8: [0, 3, 4, 5, 8],
    9: [0, 1, 2, 3, 4, 5, 6, 7, 8],
    10: [2, 3, 4, 6, 8],
    11: [2, 3, 5, 6, 7]
  };
  function placeOn(id, uids) {
    const cells = [...FORMATION_CELLS[id] ?? FORMATION_CELLS[1]].sort((a, b) => Math.abs(a - 4) - Math.abs(b - 4) || a - b);
    const grid = Array(9).fill(0);
    uids.slice(0, 5).forEach((u, i) => {
      if (i < cells.length) grid[cells[i]] = u;
    });
    return grid.join("#");
  }
  function normalPs(ps) {
    const v = String(ps).split("#").map((x) => Math.max(0, Number(x) || 0));
    while (v.length < 9) v.push(0);
    return v.slice(0, 9).join("#");
  }
  function formationRow(x) {
    return { id: x.id, lv: x.lv, ps: x.ps, ct: 0, hs: 0, hr: false, pcs: 0, tsd: "", p: 0, n: "" };
  }
  function putOnFormation(p, uid) {
    const f = formationsOf(p);
    const cur = f.list.find((x) => x.id === f.cfid) ?? f.list[0];
    if (!cur) return;
    const grid = normalPs(cur.ps).split("#").map(Number).map((u) => u === uid ? 0 : u);
    const open2 = [...FORMATION_CELLS[cur.id] ?? FORMATION_CELLS[1]].sort((a, b) => a - b);
    const first = open2[0];
    const moved = grid[first];
    grid[first] = uid;
    if (moved > 0) {
      const free = open2.find((c) => grid[c] === 0);
      if (free !== void 0) grid[free] = moved;
    }
    cur.ps = grid.join("#");
  }
  var ALL_FORMATIONS = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
  function formationsOf(p) {
    let f = p.record.formations;
    if (!f || !Array.isArray(f.list) || !f.list.length) {
      f = { cfid: 1, list: [{ id: 1, lv: 1, ps: placeOn(1, bagOf(p).map((x) => x.uid)) }] };
      p.record.formations = f;
    }
    const missing = ALL_FORMATIONS.filter((id) => !f.list.some((x) => x.id === id));
    if (missing.length) {
      const cur = f.list.find((x) => x.id === f.cfid) ?? f.list[0];
      const uids = normalPs(cur.ps).split("#").map(Number).filter((x) => x > 0);
      for (const id of missing) f.list.push({ id, lv: 1, ps: placeOn(id, uids) });
      f.list.sort((x, y) => x.id - y.id);
    }
    return f;
  }
  function bagOf(p) {
    if (!Array.isArray(p.record.pets)) p.record.pets = p.record.starterGiven ? [] : [{ uid: 1, id: STARTER.id, lvl: STARTER.lvl }];
    p.record.starterGiven = true;
    return p.record.pets;
  }
  function sideOfPlayer(p) {
    const { bag } = bagAndWarehouse(p);
    const f = formationsOf(p);
    const cur = f.list.find((x) => x.id === f.cfid) ?? f.list[0];
    const byUid = new Map(bag.map((x) => [x.uid, x]));
    const placed = [];
    if (cur) {
      normalPs(cur.ps).split("#").forEach((u, cell) => {
        const pet = byUid.get(Number(u));
        if (pet && PETS.has(pet.id)) placed.push({ id: pet.id, lvl: pet.lvl, uid: pet.uid, cell });
      });
    }
    const pets = placed.length ? placed : bag.length ? bag.slice(0, TEAM_SIZE).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) : [STARTER];
    return { name: p.name, nick: p.name, npc: false, pets };
  }
  function battlePowerOf(p) {
    const byUid = new Map(bagOf(p).map((x) => [x.uid, x]));
    return sideOfPlayer(p).pets.reduce((n, x) => {
      const own = x.uid ? byUid.get(x.uid) : void 0;
      return n + (own ? petWire(own).zdl : 0);
    }, 0);
  }
  function sideOf(spec, p, fallbackName) {
    if (!Array.isArray(spec) || !spec.length) return sideOfPlayer(p);
    const pets = spec.map((x) => typeof x === "object" && x ? { id: Number(x.id), lvl: Number(x.lvl) || 1 } : { id: Number(x), lvl: 1 }).filter((x) => PETS.has(x.id)).slice(0, 9);
    if (!pets.length) return sideOfPlayer(p);
    return { name: fallbackName, nick: fallbackName, npc: true, pets };
  }
  function sceneOf(p) {
    return p.room?.name ?? "square";
  }
  var NEWBIE_FIGHTS = {
    101: { foes: [{ id: 28, lvl: 2 }], catches: true },
    102: { foes: [{ id: 13, lvl: 2 }, { id: 16, lvl: 2 }] }
  };
  var BALL2 = 1;
  var WILD_DROPS = { 776: [400, 1, 2] };
  function wildRacesOf(scene) {
    const out = [];
    for (const r of Object.values(WILD)) {
      if (r.scene !== scene) continue;
      for (const [id] of Object.values(r.fights)) if (PETS.has(id) && !out.includes(id)) out.push(id);
    }
    return out;
  }
  var SPECIAL_WILD = /* @__PURE__ */ new Map();
  function onWildFight(sid, cmid, h) {
    SPECIAL_WILD.set(`${sid}:${cmid}`, h);
  }
  function battleItemsOf(p) {
    const b = p.record.battleItem;
    if (!b || !(b.n > 0)) return [];
    const num = Math.min(b.n, amountOf(p, ITEM, b.id));
    return num > 0 ? [{ type: 0, id: b.id, num }] : [];
  }
  function useBall(s, p) {
    const cbi = battleItemsOf(p);
    if (!cbi.length) return false;
    const b = p.record.battleItem;
    b.n = cbi[0].num - 1;
    change(s, p, [[ITEM, b.id, -1]]);
    if (b.n <= 0) delete p.record.battleItem;
    s.sendBytes(S.ext({ _cmd: "3_1_4", cbi: battleItemsOf(p) }), "3_1_4 battle item");
    return true;
  }
  function raiseLevels(s, p, uid, levels, cap = 100) {
    const pet = bagOf(p).find((x) => x.uid === uid);
    if (!pet || !PETS.has(pet.id)) return void 0;
    const to = Math.min(cap, pet.lvl + Math.max(0, Math.floor(levels)));
    if (to <= pet.lvl) return void 0;
    let need = -(pet.exp ?? 0);
    for (let l = pet.lvl; l < to; l++) need += expToNext(l);
    const result = gainExp(p, [uid], Math.max(1, need))[0];
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 level");
    return result;
  }
  function sureCatch(p, br, wild) {
    const c = tryCatch(p, String(br.bi), wild, () => 0);
    if (c) br["1cr"] = c;
  }
  function installBattles(w) {
    w.on("MaterialExtension.3_1_1", (s, p) => {
      s.sendBytes(S.ext({ _cmd: "3_1_1", cbi: battleItemsOf(p) }), "3_1_1");
    });
    w.on("MaterialExtension.3_1_2", async (s, p, params) => {
      const q = params ?? {};
      const id = Number(q.id) || 0;
      const n = Math.min(Math.floor(Number(q.n) || 0), amountOf(p, ITEM, id));
      if (!id || n <= 0) return void s.sendBytes(S.ext({ _cmd: "3_1_2", r: 23 }), "3_1_2");
      p.record.battleItem = { id, n };
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: "3_1_2", r: 1, cbi: battleItemsOf(p) }), "3_1_2");
    });
    w.on("MaterialExtension.3_1_3", async (s, p) => {
      delete p.record.battleItem;
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: "3_1_3", r: 1, cbi: [] }), "3_1_3");
    });
    w.on("PJXExtension.2_3_0", async (s, p, params) => {
      const q = params ?? {};
      const special = SPECIAL_WILD.get(`${Number(q.sid)}:${Number(q.cmid)}`);
      if (special) return void await special(s, p);
      const wf = WILD[String(q.sid)]?.fights[String(q.cmid)];
      if (!wf || !PETS.has(wf[0])) {
        s.note(`battle: no wild \u7CBE\u7075 ${q.cmid} in scene ${q.sid}`);
        s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br: { "2r": "\u6CA1\u6709\u8FD9\u4E2A\u91CE\u751F\u7CBE\u7075" } }), "2_3_0 none");
        return;
      }
      const def = PETS.get(wf[0]);
      const me = sideOfPlayer(p);
      const wild = { id: wf[0], lvl: wf[1] };
      const { br, win } = fight(me, { name: def.name, nick: def.name, npc: true, pets: [wild] }, 100, sceneOf(p));
      s.note(`battle: ${p.name} against the wild ${def.name} (lv ${wf[1]}): ${win === 0 ? "won" : "lost"}`);
      const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
      let changed = false;
      let mi = 0;
      let mn = 0;
      if (win === 0) {
        br["1er"] = gainExp(p, fought, expFor([wild]));
        const ball = battleItemsOf(p)[0];
        if (ball && useBall(s, p)) {
          const caught = tryCatch(p, String(br.bi), wild, Math.random, BALL_POWER[ball.id] ?? 1);
          if (caught) br["1cr"] = caught;
        }
        questEvent(w, s, p, "beat", wild.id);
        const drop = WILD_DROPS[wild.id];
        if (drop) {
          [mi, mn] = [drop[0], drop[1] + Math.floor(Math.random() * (drop[2] - drop[1] + 1))];
          change(s, p, [[ITEM, mi, mn]]);
        }
        changed = true;
      }
      s.sendBytes(S.ext({ _cmd: "2_3_0", mi, mn, br }), "2_3_0 battle");
      if (changed) {
        s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid) && PETS.has(x.id)).map(petWire) }), "2_1_0 experience");
        await w.save(p);
      }
    });
    w.on("PJXExtension.2_3_2", async (s, p, params) => {
      const q = params ?? {};
      const tmid = Number(q.tmid) || 0;
      const me = sideOfPlayer(p);
      const newbie = NEWBIE_FIGHTS[tmid];
      const study = FORMATION_STUDY_FIGHTS.indexOf(tmid);
      const challenge = FORMATION_CHALLENGE_FIGHTS.indexOf(tmid);
      const lvl = study >= 0 ? 8 + 4 * study : challenge >= 0 ? 20 + 8 * challenge : Math.max(...me.pets.map((x) => x.lvl), 5);
      const pool = allPets().filter((x) => (x.rare || 1) <= 2);
      const foe = newbie ? newbie.foes.map((x) => ({ ...x })) : Array.from({ length: 3 }, (_, i) => ({ id: pool[(tmid * 7 + i * 131) % pool.length].id, lvl }));
      const foeName = newbie?.catches ? PETS.get(foe[0].id)?.name ?? "\u91CE\u751F\u7CBE\u7075" : "\u4EFB\u52A1\u5BF9\u624B";
      const { br, win } = fight(me, { name: foeName, nick: foeName, npc: true, pets: foe }, 2, sceneOf(p));
      s.note(`battle: ${p.name} against quest opponent ${tmid}: ${win === 0 ? "won" : "lost"}`);
      if (win === 0) {
        const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
        br["1er"] = gainExp(p, fought, expFor(foe));
        if (newbie?.catches) {
          const caught = tryCatch(p, String(br.bi), foe[0], () => 0);
          if (caught) br["1cr"] = caught;
          if (amountOf(p, ITEM, BALL2) > 0) change(s, p, [[ITEM, BALL2, -1]]);
        }
        questEvent(w, s, p, "task", tmid);
        s.sendBytes(S.ext({ _cmd: "2_3_2", br }), "2_3_2 battle");
        s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid) && PETS.has(x.id)).map(petWire) }), "2_1_0 experience");
        await w.save(p);
      } else s.sendBytes(S.ext({ _cmd: "2_3_2", br }), "2_3_2 battle");
    });
    w.on("PJXExtension.2_3_99", (s, p, params) => {
      const q = params ?? {};
      const a = sideOf(q.ta, p, p.name);
      a.name = p.name;
      a.nick = p.name;
      a.npc = false;
      const b = sideOf(q.tb, p, "\u5BF9\u624B");
      if (b.name === p.name) {
        b.name = "\u5BF9\u624B";
        b.nick = "\u5BF9\u624B";
        b.npc = true;
      }
      const { br, win } = fight(a, b, 1, sceneOf(p));
      s.note(`battle: sandbox ${a.pets.map((x) => x.id).join(",")} against ${b.pets.map((x) => x.id).join(",")}: ${win === 0 ? "won" : "lost"}`);
      s.sendBytes(S.ext({ _cmd: "2_3_99", br }), "2_3_99 battle");
    });
    w.on("PJXExtension.2_1_10", (s, p) => {
      s.sendBytes(S.ext({ _cmd: "2_1_10", ...bagMessage(p) }), "2_1_10");
    });
    w.on("PJXExtension.2_2_10", (s, p) => sendFormations(s, p));
    w.on("PJXExtension.2_2_14", async (s, p, params) => {
      const q = params ?? {};
      const f = formationsOf(p);
      const changed = [];
      (q.ids ?? []).forEach((id, i) => {
        const rec = f.list.find((x) => x.id === Number(id));
        if (rec && typeof q.pss?.[i] === "string") {
          rec.ps = normalPs(q.pss[i]);
          changed.push(rec);
        }
      });
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: "2_2_14", r: 1, fl: changed.map((x) => ({ ...formationRow(x), hf: false, addpi: 0 })) }), "2_2_14");
    });
    w.on("PJXExtension.2_2_11", async (s, p, params) => {
      const q = params ?? {};
      const f = formationsOf(p);
      const ok3 = f.list.some((x) => x.id === Number(q.id));
      if (ok3) f.cfid = Number(q.id);
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: "2_2_11", r: ok3 ? 1 : 0, id: f.cfid, p: 0 }), "2_2_11");
    });
    w.on("PJXExtension.2_2_12", async (s, p, params) => {
      const id = Number(params?.id);
      const f = formationsOf(p);
      if (!(id >= 1 && id <= 11) || f.list.some((x) => x.id === id)) return void s.sendBytes(S.ext({ _cmd: "2_2_12", r: 0 }), "2_2_12");
      const cur = f.list.find((x) => x.id === f.cfid);
      const rec = { id, lv: 1, ps: placeOn(id, cur ? cur.ps.split("#").map(Number).filter((x) => x > 0) : bagOf(p).map((x) => x.uid)) };
      f.list.push(rec);
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: "2_2_12", r: 1, id, lv: 1, ps: rec.ps, hs: 0, pcs: 0 }), "2_2_12");
    });
    w.on("PJXExtension.2_2_13", async (s, p, params) => {
      const id = Number(params?.id);
      const f = formationsOf(p);
      const rec = f.list.find((x) => x.id === id);
      if (!rec || rec.lv >= FORMATION_MAX_LEVEL) return void s.sendBytes(S.ext({ _cmd: "2_2_13", r: 0 }), "2_2_13");
      const cost = formationLevelUpCost(rec.lv);
      if (amountOf(p, MONEY, JIN_BI) < cost) return void s.sendBytes(S.ext({ _cmd: "2_2_13", r: 14 }), "2_2_13");
      change(s, p, [[MONEY, JIN_BI, -cost]]);
      rec.lv += 1;
      await w.save(p);
      s.note(`formation: ${p.name} levels formation ${id} up to ${rec.lv} for ${cost} \u91D1\u5E01`);
      s.sendBytes(S.ext({ _cmd: "2_2_13", r: 1, id, lv: rec.lv, ps: rec.ps + "$", ct: 0 }), "2_2_13");
    });
    w.on("PJXExtension.2_2_18", async (s, p, params) => {
      const id = Number(params?.id);
      const f = formationsOf(p);
      if (!OPENED_FORMATIONS.includes(id) || f.list.some((x) => x.id === id)) return void s.sendBytes(S.ext({ _cmd: "2_2_18", r: 0 }), "2_2_18");
      if (amountOf(p, MONEY, JIN_BI) < FORMATION_OPEN_COST) return void s.sendBytes(S.ext({ _cmd: "2_2_18", r: 14 }), "2_2_18");
      change(s, p, [[MONEY, JIN_BI, -FORMATION_OPEN_COST]]);
      const cur = f.list.find((x) => x.id === f.cfid);
      const rec = { id, lv: 1, ps: placeOn(id, cur ? cur.ps.split("#").map(Number).filter((x) => x > 0) : bagOf(p).map((x) => x.uid)) };
      f.list.push(rec);
      await w.save(p);
      s.note(`formation: ${p.name} opens formation ${id} for ${FORMATION_OPEN_COST} \u91D1\u5E01`);
      s.sendBytes(S.ext({ _cmd: "2_2_1", fs: { ...formationRow(rec), hr: false } }), "2_2_1 new formation");
      s.sendBytes(S.ext({ _cmd: "2_2_18", r: 1, id, lv: rec.lv, ps: rec.ps + "$", ct: 0 }), "2_2_18");
    });
    w.on("PJXExtension.2_1_13", async (s, p, params) => {
      const q = params ?? {};
      const pending = p.record.caught;
      const picked = String(q.c ?? "").split(",").filter(Boolean).map(Number);
      let r = 1;
      if (pending && String(pending.bid) === String(q.bid)) {
        const bag = bagOf(p);
        for (const c of pending.pets.filter((x) => picked.includes(x.id))) {
          const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
          placeNew(p, { uid, id: c.r, lvl: c.lv, exp: 0 });
          noteBook(p, c.r);
          s.note(`catch: ${p.name} keeps ${PETS.get(c.r)?.name ?? c.r} (lv ${c.lv})`);
        }
        delete p.record.caught;
        await w.save(p);
        if (picked.length) s.sendBytes(S.ext({ _cmd: "2_1_2", ...bagMessage(p) }), "2_1_2 bag");
      } else if (picked.length) r = 0;
      s.sendBytes(S.ext({ _cmd: "2_1_13", r }), "2_1_13");
    });
  }
  function expToNext(lvl) {
    return Math.round(20 + 10 * lvl + 2 * lvl * lvl);
  }
  function evolvedAt(id, lvl) {
    const line = PETS.get(id)?.evo;
    if (!line) return id;
    const steps = line.split("#").map((x) => x.split("-").map(Number)).filter(([l, i]) => Number.isFinite(l) && PETS.has(i));
    if (!steps.some(([, i]) => i === id)) return id;
    let to = id;
    const at = steps.findIndex(([, i]) => i === id);
    for (const [l, i] of steps.slice(at + 1)) if (lvl >= l) to = i;
    return to;
  }
  function propsOf(id, lvl) {
    const f = makeFighter({ id, lvl }, 0, "", 0, 0, () => 0.5);
    if (!f) return { s: "0#0#0#0#0#0#0#0#0#0#0#0", zdl: 0, hp: 0 };
    const zdl = Math.round(f.maxHp / 4 + f.atk * 2 + f.dfn * 1.5 + f.spd);
    return { s: [f.maxHp, f.atk, f.dfn, f.atk, f.dfn, f.atk, f.dfn, f.spd, 0, 0, 0, 0].join("#"), zdl, hp: f.maxHp };
  }
  var FULL_HP = 99999999;
  function petWire(x) {
    const def = PETS.get(x.id);
    const pr = propsOf(x.id, x.lvl);
    return { id: x.uid, n: def.name, r: def.id, fr: def.face, g: 1, gt: x.gt ?? 0, lv: x.lvl, ce: x.exp ?? 0, cte: 0, ne: expToNext(x.lvl), chp: FULL_HP, us: def.uskill, cc: 0, pr: 1, p: 0, zdl: pr.zdl };
  }
  function bagMessage(p) {
    const { bag, rest } = bagAndWarehouse(p);
    const all = [...bag, ...rest];
    return { ppc: 6, pps: [bag.map((x) => x.uid).join("#"), rest.map((x) => x.uid).join("#"), ""], pl: all.map(petWire), plo: [], fpid: Number(p.record.followPet ?? 0) };
  }
  function sendFormations(s, p) {
    const f = formationsOf(p);
    s.sendBytes(S.ext({ _cmd: "2_2_10", fis: { cfid: f.cfid, fl: f.list.map(formationRow) }, cbi: battleItemsOf(p), utp: "", tag: 1, bl: [] }), "2_2_10");
  }
  function bookOf(p) {
    const r = p.record;
    if (!Array.isArray(r.book)) r.book = [];
    return r.book;
  }
  function noteBook(p, id) {
    const book = bookOf(p);
    if (!book.includes(id)) book.push(id);
  }
  function givePet(s, p, id, lvl) {
    const def = PETS.get(id);
    if (!def) return void 0;
    noteBook(p, id);
    const bag = bagOf(p);
    const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
    const pet = { uid, id, lvl: Math.max(1, Math.min(def.maxLvl || 100, lvl)), exp: 0 };
    placeNew(p, pet);
    s.sendBytes(S.ext({ _cmd: "2_1_2", ...bagMessage(p) }), "2_1_2 bag");
    const f = formationsOf(p);
    const cur = f.list.find((x) => x.id === f.cfid);
    if (cur && !cur.ps.split("#").some((x) => Number(x) > 0) && bagAndWarehouse(p).bag.some((x) => x.uid === uid)) {
      cur.ps = placeOn(cur.id, [uid]);
    }
    return pet;
  }
  function gainExp(p, uids, gain) {
    const out = [];
    for (const x of bagOf(p).filter((y) => uids.includes(y.uid))) {
      const def = PETS.get(x.id);
      if (!def) continue;
      const before = propsOf(x.id, x.lvl);
      const oldFace = def.face;
      let state = 0;
      let exp = (x.exp ?? 0) + gain;
      const max = def.maxLvl || 100;
      while (x.lvl < max && exp >= expToNext(x.lvl)) {
        exp -= expToNext(x.lvl);
        x.lvl += 1;
        state = Math.max(state, 1);
      }
      if (x.lvl >= max) exp = 0;
      const to = evolvedAt(x.id, x.lvl);
      if (to !== x.id) {
        x.id = to;
        noteBook(p, to);
        state = 2;
      }
      x.exp = exp;
      const now = PETS.get(x.id);
      const after = propsOf(x.id, x.lvl);
      out.push({
        id: x.uid,
        n: now.name,
        fr: now.face,
        lv: x.lvl,
        zdl: after.zdl,
        ge: gain,
        le: state,
        ce: exp,
        ne: expToNext(x.lvl),
        de: false,
        cle: 0,
        fro: oldFace,
        fpo: before.s,
        fpn: after.s,
        zdld: after.zdl - before.zdl
      });
    }
    return out;
  }
  function expFor(beaten) {
    return beaten.reduce((n, b) => n + 10 + 12 * b.lvl, 0);
  }
  var BALL_POWER = { 1: 1, 2: 2, 3: 1e3, 4: 3 };
  function tryCatch(p, bid, wild, rnd = Math.random, power = 1) {
    const def = PETS.get(wild.id);
    if (!def) return void 0;
    if (rnd() >= Math.min(1, 0.5 * power / Math.max(1, def.rare || 1))) return void 0;
    const c = { id: 1, r: def.id, lv: wild.lvl };
    p.record.caught = { bid, pets: [c] };
    return { bid: Number(bid), cl: [{ id: c.id, r: c.r, n: def.name, lv: c.lv, gt: 0, g: 1 + Math.floor(rnd() * 2), sgp: 0, sgs: "" }] };
  }
  function makeToolbox(w) {
    const me = () => {
      const p = w.onlinePlayers()[0];
      if (!p) throw new Error("\u8FD8\u6CA1\u6709\u767B\u5F55");
      return p;
    };
    return {
      pets: () => allPets().map((x) => ({ id: x.id, name: x.name, attr: x.attr, job: x.job, maxLvl: x.maxLvl })),
      bag: () => bagOf(me()).map((x) => ({ ...x, name: PETS.get(x.id)?.name ?? String(x.id) })),
      async give(id, lvl = 1) {
        const def = PETS.get(Number(id));
        if (!def) throw new Error("2012\u20132015\u5E74\u6CA1\u6709\u8FD9\u4E2A\u7CBE\u7075\uFF1A" + id);
        const p = me();
        const bag = bagOf(p);
        const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
        const pet = { uid, id: def.id, lvl: Math.max(1, Math.min(def.maxLvl || 100, Math.floor(Number(lvl) || 1))) };
        placeNew(p, pet);
        await w.save(p);
        return pet;
      },
      async drop(uid) {
        const p = me();
        p.record.pets = bagOf(p).filter((x) => x.uid !== Number(uid));
        await w.save(p);
      },
      async setLevel(uid, lvl) {
        const p = me();
        const pet = bagOf(p).find((x) => x.uid === Number(uid));
        if (!pet) return;
        pet.lvl = Math.max(1, Math.min(PETS.get(pet.id)?.maxLvl || 100, Math.floor(Number(lvl) || 1)));
        await w.save(p);
      },
      /** Moves a 精灵 to the front of the bag and onto the current formation (the formation's 精灵 fight). */
      async toFront(uid) {
        const p = me();
        const bag = bagOf(p);
        const i = bag.findIndex((x) => x.uid === Number(uid));
        if (i >= 0) {
          const [x] = bag.splice(i, 1);
          if (x.wh) {
            const full = bagAndWarehouse(p).bag;
            if (full.length >= 6) full[full.length - 1].wh = true;
            x.wh = false;
          }
          bag.unshift(x);
          putOnFormation(p, x.uid);
        }
        await w.save(p);
      },
      /** Sets a 明星 friend's favour (2 林林奇, 3 乐乐, 52 诗诗, 174 咚咚; level = favour / 10), read at the next login. */
      async friendFavour(id, favour) {
        const p = me();
        const f = setFriendFavour(p, w.now(), Number(id), Number(favour));
        await w.save(p);
        return f;
      },
      /** The player's VIP level (0: not a VIP). */
      vipLevel() {
        return vipOf(me(), w.now().getTime())?.l ?? 0;
      },
      /** Makes the player a VIP of the level for a year, or (0) no longer one (vip.ts). */
      async vip(level) {
        return (await setVip(w, me(), level))?.l ?? 0;
      },
      /** Adds 钻石 (2) or 金币 (1), or n of an item, and tells the client (3_0). */
      async money(id, n) {
        const p = me();
        const s = w.sessionOf(p);
        const add = Math.max(0, Math.floor(Number(n) || 0));
        if (s) change(s, p, [[MONEY, Number(id), add]]);
        else (ownedOf(p)[MONEY] ??= {})[Number(id)] = amountOf(p, MONEY, Number(id)) + add;
        await w.save(p);
        return amountOf(p, MONEY, Number(id));
      },
      async item(id, n) {
        const p = me();
        const s = w.sessionOf(p);
        const add = Math.max(0, Math.floor(Number(n) || 0));
        if (s) change(s, p, [[ITEM, Number(id), add]]);
        else (ownedOf(p)[ITEM] ??= {})[Number(id)] = amountOf(p, ITEM, Number(id)) + add;
        await w.save(p);
        return amountOf(p, ITEM, Number(id));
      },
      /** Gives a piece of clothing (by its number in the clothes table) and tells the client (3_0). */
      async clothes(id) {
        const p = me();
        const s = w.sessionOf(p);
        const i = Math.floor(Number(id) || 0);
        if (i <= 0) return false;
        if (amountOf(p, CLOTHES, i) > 0) return false;
        if (s) change(s, p, [[CLOTHES, i, 1]]);
        else (ownedOf(p)[CLOTHES] ??= {})[i] = 1;
        await w.save(p);
        return true;
      },
      /** The wild 精灵 of a scene (wpconfig): sid the scene's number, f the fight's. */
      wildOf: (scene) => Object.entries(WILD).filter(([, r]) => r.scene === scene).flatMap(([sid, r]) => Object.entries(r.fights).map(([f, [d, lvl]]) => ({ sid: Number(sid), f: Number(f), id: d, lvl, name: PETS.get(d)?.name ?? String(d) }))),
      /** The scenes that have wild 精灵. */
      wildScenes: () => Object.entries(WILD).map(([sid, r]) => ({ sid: Number(sid), scene: r.scene }))
    };
  }

  // server/src/browser/idbStore.ts
  var IdbStore = class {
    db;
    constructor(name = "aoqi-revival") {
      this.db = new Promise((resolve, reject) => {
        const req = indexedDB.open(name, 1);
        req.onupgradeneeded = () => req.result.createObjectStore("kv");
        req.onsuccess = () => resolve(req.result);
        req.onerror = () => reject(req.error);
      });
    }
    async tx(mode, fn) {
      const db = await this.db;
      return new Promise((resolve, reject) => {
        const t = db.transaction("kv", mode);
        const req = fn(t.objectStore("kv"));
        t.oncomplete = () => resolve(req.result);
        t.onabort = () => reject(t.error ?? req.error ?? new Error("IndexedDB transaction aborted"));
        t.onerror = () => reject(t.error ?? req.error);
      });
    }
    async get(key2) {
      const v = await this.tx("readonly", (s) => s.get(key2));
      return v === void 0 ? void 0 : JSON.parse(v);
    }
    async set(key2, value) {
      await this.setText(key2, JSON.stringify(value));
    }
    async setText(key2, json) {
      if (globalThis.aoqiSavesFrozen) return;
      await this.tx("readwrite", (s) => s.put(json, key2));
    }
    async delete(key2) {
      await this.tx("readwrite", (s) => s.delete(key2));
    }
    async keys(prefix = "") {
      const all = await this.tx("readonly", (s) => s.getAllKeys());
      return all.map(String).filter((k) => k.startsWith(prefix)).sort();
    }
  };

  // server/src/browser/shim.ts
  function installInPageSockets(emu, opts) {
    const Real = globalThis.WebSocket;
    class InPageSocket extends EventTarget {
      static CONNECTING = 0;
      static OPEN = 1;
      static CLOSING = 2;
      static CLOSED = 3;
      CONNECTING = 0;
      OPEN = 1;
      CLOSING = 2;
      CLOSED = 3;
      url;
      protocol = "";
      extensions = "";
      readyState = 0;
      binaryType = "blob";
      bufferedAmount = 0;
      onopen = null;
      onmessage = null;
      onclose = null;
      onerror = null;
      session = null;
      constructor(url, _protocols) {
        super();
        this.url = String(url);
        const port = opts.match(this.url);
        queueMicrotask(() => {
          this.readyState = 1;
          this.session = emu.attach(
            {
              remote: `in-page ${this.url}`,
              send: (bytes) => this.deliver(bytes),
              close: () => this.finish(1e3, "server closed")
            },
            port
          );
          this.fire(new Event("open"), this.onopen);
        });
      }
      send(data) {
        if (this.readyState !== 1) throw new DOMException("socket is not open", "InvalidStateError");
        const s = this.session;
        if (typeof data === "string") s.receive(new TextEncoder().encode(data));
        else if (data instanceof Blob) void data.arrayBuffer().then((b) => s.receive(new Uint8Array(b)));
        else if (ArrayBuffer.isView(data)) s.receive(new Uint8Array(data.buffer, data.byteOffset, data.byteLength).slice());
        else s.receive(new Uint8Array(data).slice());
      }
      close(code = 1e3, reason = "") {
        if (this.readyState >= 2) return;
        this.readyState = 2;
        const s = this.session;
        queueMicrotask(() => {
          s?.close();
          this.finish(code, reason);
        });
      }
      deliver(bytes) {
        if (this.readyState !== 1) return;
        const copy = bytes.slice();
        const data = this.binaryType === "arraybuffer" ? copy.buffer : new Blob([copy]);
        setTimeout(() => this.fire(new MessageEvent("message", { data }), this.onmessage), 0);
      }
      finish(code, reason) {
        if (this.readyState === 3) return;
        this.readyState = 3;
        setTimeout(() => this.fire(new CloseEvent("close", { code, reason, wasClean: true }), this.onclose), 0);
      }
      fire(ev, handler) {
        handler?.call(this, ev);
        this.dispatchEvent(ev);
      }
    }
    const Patched = new Proxy(Real, {
      construct(target, args) {
        return opts.match(String(args[0])) !== void 0 ? new InPageSocket(args[0], args[1]) : Reflect.construct(target, args);
      }
    });
    globalThis.WebSocket = Patched;
    return Real;
  }

  // server/src/browser/entry.ts
  var FRAMES_KEPT = 5e3;
  function startInPage(cfg) {
    const memory = new MemoryRecorder(FRAMES_KEPT);
    const emulator = new Emulator({
      framing: SFS2014_FRAMING,
      codec: sfs2014Codec,
      clock: new GameClock(cfg.date || void 0),
      store: new IdbStore(),
      recorder: cfg.verbose ? new TeeRecorder(memory, new ConsoleRecorder()) : new NullRecorder(),
      answerPolicy: false
    });
    const world = installSfs2014(emulator);
    installInPageSockets(emulator, {
      match: (url) => url.startsWith(cfg.proxyPrefix) ? Number(url.slice(cfg.proxyPrefix.length)) || 0 : void 0
    });
    return { emulator, world, frames: memory.records, toolbox: makeToolbox(world) };
  }
  globalThis.AoqiEmulator = { startInPage };
})();
