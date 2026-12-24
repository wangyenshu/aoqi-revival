// Build a second static site that serves some folders of the game files for the main one
// (GitHub Pages publishes sites of up to 1 GB; the main site's build leaves these folders to it:
// scripts/build-static.mjs --elsewhere BASE=dir,dir, docs/DEVELOPMENT.md "Publishing").
// It needs nothing but Node: the part's workflow (tools/pages-part.yml) checks out only these
// folders of game/ and this script.
//
//   node scripts/build-part.mjs --dirs battleaction,battleeffect [--game game] [--out dist-part]
//
// dist-part/
//   index.html                  a note that says which site this belongs to
//   files/<host>/<path>         the files, "%" in names turned into "~" (as the main site's)

import { copyFileSync, existsSync, mkdirSync, readdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import path from "node:path";
import { parseArgs } from "node:util";

const { values: a } = parseArgs({
  options: {
    dirs: { type: "string", default: "battleaction,battleeffect" },
    game: { type: "string", default: "game" },
    out: { type: "string", default: "dist-part" },
    main: { type: "string", default: "" },
  },
});
const dirs = a.dirs.split(",").filter(Boolean);
const out = path.resolve(a.out);
rmSync(out, { recursive: true, force: true });
mkdirSync(path.join(out, "files"), { recursive: true });
const staticName = (rel) => rel.replace(/%/g, "~");
let n = 0;
let bytes = 0;
function* walk(dir, rel) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const r = `${rel}/${e.name}`;
    if (e.isDirectory()) yield* walk(path.join(dir, e.name), r);
    else if (e.isFile()) yield [r, path.join(dir, e.name)];
  }
}
for (const d of dirs) {
  const src = path.join(a.game, "aoqi.100bt.com/play", d);
  if (!existsSync(src)) {
    console.error(`missing ${src}`);
    process.exit(1);
  }
  for (const [rel, full] of walk(src, `aoqi.100bt.com/play/${d}`)) {
    const dest = path.join(out, "files", ...staticName(rel).split("/"));
    mkdirSync(path.dirname(dest), { recursive: true });
    copyFileSync(full, dest);
    n++;
    bytes += statSync(full).size;
  }
}
writeFileSync(path.join(out, ".nojekyll"), "");
writeFileSync(
  path.join(out, "index.html"),
  `<!doctype html><meta charset="utf-8"><title>aoqi-revival: game files</title>` +
    `<p>Game files (${dirs.join(", ")}) for the aoqi-revival site${a.main ? `: <a href="${a.main}">${a.main}</a>` : ""}.</p>\n`,
);
console.log(`${n} files, ${(bytes / 1e6).toFixed(1)} MB in ${path.relative(process.cwd(), out) || out}`);
