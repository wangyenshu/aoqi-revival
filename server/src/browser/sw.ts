// Service worker (bundled to dist/sw.js). It answers requests for the original
// hosts (http://aoqi.100bt.com/play/…, or https:// on an https page) from the game
// files served next to the page, so the SWFs see their real URLs: domain
// checks pass with no hosts-file edit and no network. Requests for other
// sites (百田 statistics and other hosts the 2014 client names) are
// answered as missing: nothing goes out but to the page's own origin and to a
// shared server's API (/__api/…: the page's 存档, 改名字 and 改密码, on the server
// the start screen named, which may be another site: the split setup).
//
// Static hosting (GitHub Pages, any file server): the build writes the files
// under files/ with "%" in their names turned into "~" and lists them in
// files/index.json, so each request is one fetch and misses cost nothing. An
// exported mod has a build (?build=…, from config.js): the list and the files
// are asked for with it (…?v=<build>), so a browser that kept an earlier
// export's copies, which the host may call unchanged (the export's files all
// carry the same date), takes the new ones. The list (files/index.json: each file with its version,
// and the list's revision, which config.js gives as rev) and every whole file fetched are kept in
// Cache Storage: a file is fetched once until a build changes its version.
// Without an index (the Node server's roots), each root is tried in turn and
// the server's emulated HTTP endpoints are the last resort.

import { flvCodecs } from "../core/flv.ts";
import { contentType, staticName, urlToRelpath, withoutQuery } from "../core/mirrorPath.ts";

// Minimal service-worker typings (lib "webworker" clashes with lib "dom").
interface FetchEvt extends Event {
  readonly request: Request;
  respondWith(r: Promise<Response> | Response): void;
}
interface ExtendableEvt extends Event {
  waitUntil(p: Promise<unknown>): void;
}
declare const self: {
  readonly location: Location;
  skipWaiting(): Promise<void>;
  readonly clients: { claim(): Promise<void> };
  addEventListener(type: "install", fn: (e: ExtendableEvt) => void): void;
  addEventListener(type: "activate", fn: (e: ExtendableEvt) => void): void;
  addEventListener(type: "fetch", fn: (e: FetchEvt) => void): void;
  addEventListener(type: "message", fn: (e: ExtendableEvt & { data: unknown }) => void): void;
};

const params = new URL(self.location.href).searchParams;
const HOSTS = new Set((params.get("hosts") ?? "aoqi.100bt.com,www.9aoqi.com,login.9aoqi.com,service.9aoqi.com").split(","));
// Roots searched in order, e.g. "../rebuilt/,../mirror/,../supplement/".
const ROOTS = (params.get("mirror") ?? "./mirror/").split(",").filter(Boolean).map((r) => new URL(r, self.location.href).href);
const ORIGINAL = new URL("./__original", self.location.href).href;
const INDEX = params.get("index") ? new URL(params.get("index")!, self.location.href).href : "";
const BUILD = params.get("build") ?? "";
/** Added to what is fetched from the static files: this build's own copy. */
const VERSION = BUILD ? `?v=${encodeURIComponent(BUILD)}` : "";
/** The revision of the build's file list (config.js rev, from scripts/build-static.mjs). */
const REV = params.get("rev") ?? "";
/** Cache Storage: the game files fetched (each by its version) and the file list (by its rev).
 *  Every file used to be fetched again each time (no-cache: a round trip per file, and the 1 MB
 *  list again whenever the browser restarted the worker). */
const FILES_CACHE = "aoqi-files";
const LIST_CACHE = "aoqi-list";
const caching = () => typeof caches !== "undefined";

interface Listing {
  files: Set<string>;
  /** relpath → the file's version (empty for a list of an older build, which has none). */
  version: Map<string, string>;
}
let listed: Promise<Listing | null> | null = null;

/** The list as the build wrote it: { rev, files: { relpath: version } }, or an older build's array. */
function readListing(l: unknown): Listing | null {
  if (Array.isArray(l)) return { files: new Set(l as string[]), version: new Map() };
  const f = (l as { files?: Record<string, string> } | null)?.files;
  if (!f) return null;
  return { files: new Set(Object.keys(f)), version: new Map(Object.entries(f)) };
}

async function fetchListing(): Promise<Listing | null> {
  const key = INDEX + (REV ? `?rev=${encodeURIComponent(REV)}` : "");
  if (REV && caching()) {
    try {
      const kept = await (await caches.open(LIST_CACHE)).match(key);
      if (kept) return readListing(await kept.json());
    } catch {
      // Cache Storage refused: fetched below
    }
  }
  const res = await fetch(INDEX + VERSION).catch(() => null);
  if (!res?.ok) return null;
  const body = await res.clone().json().catch(() => null);
  const listing = readListing(body);
  if (listing && REV && caching()) {
    try {
      const c = await caches.open(LIST_CACHE);
      for (const k of await c.keys()) await c.delete(k);
      await c.put(key, res);
    } catch {
      // quota or a private window: the list is fetched again next time
    }
  }
  return listing;
}

/** The files the static build put up (relpaths as the mirror names them), or null without an index. */
function index(): Promise<Listing | null> {
  listed ??= INDEX ? fetchListing().catch(() => null) : Promise.resolve(null);
  return listed;
}

/** Takes out of the files kept those whose version is not this build's any more (a file a later
 *  build changed or dropped), once the list is known. */
async function pruneFiles(): Promise<void> {
  const l = await index();
  if (!l || !caching() || l.version.size === 0) return;
  const c = await caches.open(FILES_CACHE);
  for (const req of await c.keys()) {
    const u = new URL(req.url);
    const rel = u.searchParams.get("rel") ?? "";
    if (l.version.get(rel) !== u.searchParams.get("c")) await c.delete(req);
  }
}

self.addEventListener("install", () => void self.skipWaiting());
self.addEventListener("activate", (e) => e.waitUntil(self.clients.claim().then(() => void pruneFiles().catch(() => undefined))));
// A page loaded with a forced reload (Ctrl+Shift+R) is not served by the worker, which is
// already active and does not activate again: the page asks it to take it over (boot.js).
self.addEventListener("message", (e) => {
  if (e.data === "aoqi-claim") e.waitUntil(self.clients.claim());
});

self.addEventListener("fetch", (event) => {
  const url = new URL(event.request.url);
  if (HOSTS.has(url.hostname)) {
    event.respondWith(fromMirror(event.request));
    return;
  }
  // Nothing goes out to other sites (百田's statistics, video and picture hosts the
  // 2013 client names): only the page's own origin is fetched, and a shared server's API
  // (saves.js, start.js), which the 2013 client never asks for.
  if (url.pathname.startsWith("/__api/")) return;
  if (url.origin !== self.location.origin && /^https?:$/.test(url.protocol)) event.respondWith(missing(event.request.url));
});

/** Mirror file names are already percent-encoded; escape "%" once more for HTTP. */
const fileUrl = (root: string, rel: string) => root + rel.replace(/%/g, "%25");

function respond(res: Response, rel: string): Response {
  const headers = new Headers(res.headers);
  headers.set("Access-Control-Allow-Origin", "*");
  // Static hosts cannot tell the type of "x.js%3F2012": give it from the name.
  headers.set("Content-Type", contentType(rel));
  return new Response(res.body, { status: res.status, headers });
}

const isFlv = (rel: string) => withoutQuery(rel).toLowerCase().endsWith(".flv");

/**
 * A game file fetched from the static files or a root; an FLV with its codecs told (withVideoCodec).
 * A failure that may pass (no answer, 429 too many requests, a 5xx of the static host, as a hosted
 * copy gives when a scene asks for many files at once) is tried twice more after a pause: a file
 * the game asks for once (a wild 精灵's figure …) would otherwise be lost until the page is reloaded.
 */
async function getFile(url: string, rel: string, range: string | null): Promise<Response | null> {
  let res: Response | null = null;
  for (let attempt = 0; attempt < 3; attempt++) {
    if (attempt) await new Promise((r) => setTimeout(r, 400 * attempt * attempt + Math.random() * 300));
    res = await fetch(url, range ? { headers: { Range: range } } : undefined).catch(() => null);
    if (res && res.status !== 429 && res.status < 500) break;
  }
  // A part of the file (Range) is passed on as it is: its offsets are the file's own.
  return res?.ok && res.body && res.status === 200 && isFlv(rel) ? withVideoCodec(res) : res;
}

/**
 * An FLV whose onMetaData lacks videocodecid (218 of the 229 videos of 奥拉星's site: their
 * metadata are creationdate, duration, framerate, width, height, lastkeyframetimestamp and
 * lasttimestamp) plays in Ruffle with its sound and no picture. The first tags are read, and
 * videocodecid (and audiocodecid) are added to the metadata from the first video (and audio)
 * tag; the rest of the file follows as it comes. Anything else passes unchanged.
 */
async function withVideoCodec(res: Response): Promise<Response> {
  const reader = res.body!.getReader();
  let head = new Uint8Array(0);
  let ended = false;
  let fixed: Uint8Array | null = null;
  try {
    for (;;) {
      const r = flvCodecs(head, ended);
      if (r !== "more") {
        fixed = r;
        break;
      }
      const c = await reader.read();
      if (c.done) ended = true;
      else {
        const next = new Uint8Array(head.length + c.value.length);
        next.set(head);
        next.set(c.value, head.length);
        head = next;
      }
    }
  } catch {
    return new Response(null, { status: 502 });
  }
  const first = fixed ?? head;
  const body = new ReadableStream<Uint8Array>({
    start(c) {
      if (first.length) c.enqueue(first);
      if (ended) c.close();
    },
    async pull(c) {
      try {
        const r = await reader.read();
        if (r.done) c.close();
        else c.enqueue(r.value);
      } catch (e) {
        c.error(e);
      }
    },
    cancel(reason) {
      return reader.cancel(reason);
    },
  });
  const headers = new Headers(res.headers);
  const len = Number(headers.get("Content-Length"));
  if (len > 0) headers.set("Content-Length", String(len + first.length - head.length));
  else headers.delete("Content-Length");
  return new Response(body, { status: res.status, statusText: res.statusText, headers });
}

const CROSSDOMAIN = '<?xml version="1.0"?><cross-domain-policy><allow-access-from domain="*" to-ports="*"/></cross-domain-policy>';
const missing = (url: string) => {
  console.warn("[aoqi-sw] not in mirror:", url);
  return new Response(`not in mirror: ${url}\n`, { status: 404, headers: { "Access-Control-Allow-Origin": "*" } });
};

async function fromMirror(req: Request): Promise<Response> {
  const rel = urlToRelpath(req.url);
  const listing = await index();
  if (listing) {
    const files = listing.files;
    const hit = [rel, withoutQuery(rel)].find((c) => files.has(c));
    if (hit) {
      const range = req.headers.get("Range");
      const v = listing.version.get(hit);
      // Kept by its version (a whole file; a part asked for with Range is fetched as it is).
      const key = v && !range && caching() ? `${self.location.origin}/__aoqi-file?rel=${encodeURIComponent(hit)}&c=${encodeURIComponent(v)}` : "";
      if (key) {
        try {
          const kept = await (await caches.open(FILES_CACHE)).match(key);
          if (kept) return respond(kept, hit);
        } catch {
          // fetched below
        }
      }
      // A request for part of the file (Range, as media players ask): pass that on, the static host answers 206.
      const res = await getFile(ROOTS[0] + encodeURI(staticName(hit)) + VERSION, hit, range);
      if (res?.ok) {
        if (key && res.status === 200) {
          const copy = res.clone();
          void caches
            .open(FILES_CACHE)
            .then((c) => c.put(key, copy))
            .catch(() => undefined);
        }
        return respond(res, hit);
      }
    }
    if (withoutQuery(rel).endsWith("/crossdomain.xml")) {
      return new Response(CROSSDOMAIN, { headers: { "Content-Type": "text/xml", "Access-Control-Allow-Origin": "*" } });
    }
    return missing(req.url);
  }
  for (const root of ROOTS) {
    for (const candidate of new Set([rel, withoutQuery(rel)])) {
      const res = await getFile(fileUrl(root, candidate), candidate, null);
      if (res?.ok) return respond(res, candidate);
    }
  }
  const body = req.method === "GET" || req.method === "HEAD" ? undefined : await req.arrayBuffer();
  const fallback = await fetch(`${ORIGINAL}?url=${encodeURIComponent(req.url)}`, {
    method: req.method,
    headers: req.headers,
    body,
  }).catch(() => null);
  if (fallback && fallback.status !== 404) {
    const headers = new Headers(fallback.headers);
    headers.set("Access-Control-Allow-Origin", "*");
    return new Response(fallback.body, { status: fallback.status, headers });
  }
  return missing(req.url);
}
