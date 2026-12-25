// Build the static site (dist/) that plays the game from any static host,
// GitHub Pages included. Nothing is downloaded: the game files come from
// game/ (the archive) and build/rebuilt/ (npm run build:swf).
//
//   node scripts/build-static.mjs [--out dist] [--rebuilt build/rebuilt] [--game game]
//                                 [--exclude dir,dir] [--copy]
//
// dist/
//   index.html, config.js, boot.js,   the front end (web/)
//   emulator.js                         the in-page server emulator (server/src/browser/entry.ts)
//   sw.js                               the service worker that answers the original URLs
//   ruffle/                             Ruffle 0.7.1 (npm @ruffle-rs/ruffle)
//   files/<host>/<path>                 game files, "%" in names turned into "~"
//   files/index.json                    the list of game files the service worker answers from
//
// The two roots are merged as the old lookup searched them: build/rebuilt
// first, then game/; a file the first root answers for is left out. Files
// game/ only keeps for later (FILES.jsonl "added": 保存 (not rebuilt …), the
// activities not rebuilt) are not published: the game asks for some of their
// paths (a 2014 button), and they would open panels whose server is not there.
// Files are hard-linked into dist/ where possible (--copy to copy them).

import { build } from "esbuild";
import { inflateSync } from "node:zlib";
import { createHash } from "node:crypto";
import { cpSync, existsSync, linkSync, copyFileSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { staticName, withoutQuery } from "../server/src/core/mirrorPath.ts";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const { values: a } = parseArgs({
  options: {
    out: { type: "string", default: path.join(root, "dist") },
    rebuilt: { type: "string", default: path.join(root, "build/rebuilt") },
    game: { type: "string", default: path.join(root, "game") },
    exclude: { type: "string", default: "" },
    copy: { type: "boolean", default: false },
  },
});
const out = path.resolve(a.out);
const roots = [path.resolve(a.rebuilt), path.resolve(a.game)];
for (const r of roots) {
  if (!existsSync(r)) {
    console.error(`missing ${path.relative(root, r) || r}: ` + (r === roots[0] ? "build the rebuilt modules first (npm run build:swf)" : "the game files are not there"));
    process.exit(1);
  }
}
const excluded = new Set(a.exclude.split(",").filter(Boolean));
const SKIP = new Set(["FILES.jsonl", "README.md"]);
const keptOnly = keptFiles(path.resolve(a.game));

/** game/'s files kept for later only (not served): FILES.jsonl rows whose "added" begins 保存 (not rebuilt. */
function keptFiles(dir) {
  const f = path.join(dir, "FILES.jsonl");
  if (!existsSync(f)) return new Set();
  const out = new Set();
  for (const line of readFileSync(f, "utf8").split("\n")) {
    if (!line.trim()) continue;
    const r = JSON.parse(line);
    if (String(r.added ?? "").startsWith("保存 (not rebuilt")) out.add(r.path);
  }
  return out;
}

rmSync(out, { recursive: true, force: true });
mkdirSync(out, { recursive: true });

// Front end.
// robots.txt at the site's root: every crawler and AI robot is asked to stay out.
for (const f of readdirSync(path.join(root, "web"))) copyFileSync(path.join(root, "web", f), path.join(out, f));
await build({
  entryPoints: [path.join(root, "server/src/browser/entry.ts")],
  outfile: path.join(out, "emulator.js"),
  bundle: true,
  format: "iife",
  target: "es2022",
  legalComments: "none",
  logLevel: "warning",
});
await build({
  entryPoints: [path.join(root, "server/src/browser/sw.ts")],
  outfile: path.join(out, "sw.js"),
  bundle: true,
  format: "iife",
  target: "es2022",
  logLevel: "warning",
});
const ruffle = path.join(root, "node_modules/@ruffle-rs/ruffle");
if (!existsSync(ruffle)) {
  console.error("Ruffle is not installed: run `npm ci` first");
  process.exit(1);
}
cpSync(ruffle, path.join(out, "ruffle"), { recursive: true, filter: (src) => !src.endsWith(".map") && !src.endsWith("package.json") });
// GitHub Pages: serve every file as it is (no Jekyll; names may start with "_").
writeFileSync(path.join(out, ".nojekyll"), "");

// Game files.
function* walk(dir, rel = "") {
  for (const e of readdirSync(dir, { withFileTypes: true }).sort((x, y) => (x.name < y.name ? -1 : 1))) {
    const r = rel ? `${rel}/${e.name}` : e.name;
    if (e.isDirectory()) yield* walk(path.join(dir, e.name), r);
    else if (e.isFile()) yield [r, path.join(dir, e.name)];
  }
}
const files = path.join(out, "files");
// Each file's version is its content's: the SHA-1 that game/FILES.jsonl keeps for the archive's
// files (when the size there is the file's), else the SHA-1 of the file read here (the rebuilt
// files). A version made of the size and the time changed for every file of a fresh checkout (CI)
// and the service worker dropped everything it kept at each publish.
const knownSha1 = new Map();
try {
  for (const line of readFileSync(path.join(path.resolve(a.game), "FILES.jsonl"), "utf8").split("\n")) {
    if (!line.trim()) continue;
    const d = JSON.parse(line);
    if (d.path && d.sha1) knownSha1.set(d.path, [d.sha1, d.size]);
  }
} catch {
  // no list: every file is read
}
const contentVersion = (rel, full, size) => {
  const k = knownSha1.get(rel);
  const sha1 = k && k[1] === size ? k[0] : createHash("sha1").update(readFileSync(full)).digest("hex");
  return size.toString(36) + "." + sha1.slice(0, 12);
};
const listed = [];
const versions = {};
const plainHave = new Set();
const exactHave = new Set();
const names = new Map();
let bytes = 0;
let linked = 0;
const perRoot = new Map();
for (const r of roots) {
  for (const [rel, full] of walk(r)) {
    if (SKIP.has(rel)) continue;
    if (r === path.resolve(a.game) && keptOnly.has(rel)) continue;
    const top = rel.split("/")[1];
    if (excluded.has(top)) continue;
    const p = withoutQuery(rel);
    if (plainHave.has(p) || exactHave.has(rel)) continue; // the root above answers for it
    exactHave.add(rel);
    if (p === rel) plainHave.add(p);
    const name = staticName(rel);
    if (names.has(name)) throw new Error(`two files would both be ${name}: ${names.get(name)} and ${rel}`);
    names.set(name, rel);
    const dest = path.join(files, ...name.split("/"));
    mkdirSync(path.dirname(dest), { recursive: true });
    if (!a.copy) {
      try {
        linkSync(full, dest);
        linked++;
      } catch {
        copyFileSync(full, dest);
      }
    } else copyFileSync(full, dest);
    const st = statSync(full);
    const size = st.size;
    bytes += size;
    perRoot.set(r, (perRoot.get(r) ?? 0) + 1);
    listed.push(rel);
    // the file's own version (its size and content): the service worker keeps what it fetched by it
    versions[rel] = contentVersion(rel, full, size);
  }
}
// The list of the files with their versions, and the list's own revision (rev), which the page
// gives the service worker (config.js): with the same rev the worker keeps using the list it has
// (Cache Storage) instead of fetching it again, and it keeps each file it fetched by the file's
// version, so a file is fetched once until a build changes it.
const rev = createHash("sha1").update(JSON.stringify(versions)).digest("hex").slice(0, 12);
writeFileSync(path.join(files, "index.json"), JSON.stringify({ rev, files: versions }));
{
  const cfgFile = path.join(out, "config.js");
  const cfg = readFileSync(cfgFile, "utf8");
  const line = '  index: "files/index.json",\n';
  if (!cfg.includes(line)) throw new Error("config.js: no index line to put the list's revision after");
  writeFileSync(cfgFile, cfg.replace(line, line + `  // this build's file list (scripts/build-static.mjs): the service worker keeps files by it\n  rev: "${rev}",\n`));
}
const scenes = sceneList(path.resolve(a.game), new Set(listed));
writeFileSync(path.join(out, "scenes.json"), JSON.stringify(scenes));
console.log(`${String(scenes.length).padStart(6)} scenes in scenes.json (the page's scene list: the 2014 configuration's, ${scenes.filter((x) => x.off).length} it had switched off, and ${scenes.filter((x) => x.y2015).length} of October 2014 to 2015), ${scenes.filter((x) => x.have).length} with their files`);

/** The scenes of the 2014 configuration (config/config.swf?140929, its <roomMap> <r nm rm id swf desc> rows):
 *  the page lists them, to go to any scene (web/boot.js). have: its scene file is published. */
function sceneList(gameDir, published) {
  const f = path.join(gameDir, "aoqi.100bt.com/play/config/config.swf%3F140929");
  if (!existsSync(f)) return [];
  let d = readFileSync(f);
  if (d.subarray(0, 3).toString() === "CWS") d = Buffer.concat([d.subarray(0, 8), inflateSync(d.subarray(8))]);
  const nbits = d[8] >> 3;
  let p = 8 + Math.ceil((5 + nbits * 4) / 8) + 4;
  const out = [];
  const seen = new Set();
  while (p < d.length) {
    const h = d.readUInt16LE(p);
    p += 2;
    const t = h >> 6;
    let l = h & 63;
    if (l === 63) { l = d.readUInt32LE(p); p += 4; }
    if (t === 0) break;
    if (t === 87) {
      // Rows inside <!-- --> were switched off in the 2014 configuration (the islands of 梦之岛
      // among them): the rebuilt boot adds them back (ConfigCompat.addSwitchedOffScenes), and the
      // list marks them (off).
      const raw = d.subarray(p + 6, p + l).toString("utf8");
      const rm = raw.indexOf("<roomMap");
      if (rm < 0) { p += l; continue; }
      const section = raw.substring(rm, raw.indexOf("</roomMap>", rm));
      const live = section.replace(/<!--[\s\S]*?-->/g, "");
      const off = [...section.matchAll(/<!--([\s\S]*?)-->/g)].map((c) => c[1]).join("\n");
      for (const [xml, isOff] of [[live, false], [off, true]]) {
        for (const m of xml.matchAll(/<r\s+([^>]*?)\/?>/g)) {
          const at = Object.fromEntries([...m[1].matchAll(/(\w+)\s*=\s*"([^"]*)"/g)].map((x) => [x[1], x[2]]));
          if (!at.nm || !at.swf || seen.has(at.nm)) continue;
          seen.add(at.nm);
          const rel = `aoqi.100bt.com/play/${at.swf}.swf`;
          out.push({ nm: at.nm, desc: at.desc ?? "", swf: at.swf, have: published.has(rel), ...(isOff ? { off: true } : {}) });
        }
      }
    }
    p += l;
  }
  // The scenes of October 2014 to December 2015 (tools/gen_scenes2015.py: the live configuration's
  // rows after the 2014 ones, which the rebuilt boot adds, ConfigCompat.addScenes2015): listed after
  // them (y2015).
  const later = path.join(root, "tools", "data", "scenes2015.json");
  if (existsSync(later)) {
    for (const at of JSON.parse(readFileSync(later, "utf8"))) {
      if (seen.has(at.nm)) continue;
      seen.add(at.nm);
      out.push({ nm: at.nm, desc: at.desc ?? "", swf: at.swf, have: published.has(`aoqi.100bt.com/play/${at.swf}.swf`), y2015: true });
    }
  }
  return out;
}

let total = 0;
for (const [, full] of walk(out)) total += statSync(full).size;
for (const r of roots) console.log(`${String(perRoot.get(r) ?? 0).padStart(6)} files from ${path.relative(root, r)}`);
console.log(`${String(keptOnly.size).padStart(6)} files of game/ kept for later, not published`);
console.log(`${String(listed.length).padStart(6)} game files, ${(bytes / 1e6).toFixed(1)} MB${linked ? " (hard-linked)" : ""}`);
console.log(`dist: ${(total / 1e6).toFixed(1)} MB in ${path.relative(process.cwd(), out) || out}`);
