// Visit every scene of the 2014 configuration in headless Chrome: log in, wait for the first scene,
// then go to each scene of dist/scenes.json through the page's travel bar (window.aoqiPlayer.
// aoqiRevivalGoto) and note whether it opened, with a small picture of each.
//   node server/test/e2e/scenes2014.mjs [--out work/e2e-scenes] [--port 8092] [--wait 20]
//        [--only name,name] [--from N] [--count N] [--map]
// results.json: [{nm, desc, result: "open" | "fail" | "timeout", seconds, errors}]; --map also
// opens the world map at the end (map.png).
import { spawn } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { chromium } from "playwright";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const { values: a } = parseArgs({
  options: {
    out: { type: "string", default: path.join(root, "work/e2e-scenes") },
    port: { type: "string", default: "8092" },
    wait: { type: "string", default: "20" },
    only: { type: "string", default: "" },
    from: { type: "string", default: "0" },
    count: { type: "string", default: "100000" },
    map: { type: "boolean", default: false },
  },
});
mkdirSync(a.out, { recursive: true });
const all = JSON.parse(readFileSync(path.join(root, "dist/scenes.json"), "utf8"));
let todo = all.filter((s) => s.have);
if (a.only) todo = todo.filter((s) => a.only.split(",").includes(s.nm));
todo = todo.slice(Number(a.from), Number(a.from) + Number(a.count));

const server = spawn(process.execPath, [path.join(root, "scripts/serve.mjs"), "--port", a.port], { stdio: "ignore" });
await new Promise((r) => setTimeout(r, 800));
const browser = await chromium.launch({ executablePath: process.env.CHROME || "/usr/bin/google-chrome", args: ["--autoplay-policy=no-user-gesture-required"] });
const results = [];
const log = [];
let opened = null;
let errors = [];
try {
  const page = await browser.newPage({ viewport: { width: 1000, height: 700 } });
  page.on("console", (m) => {
    const t = m.text();
    log.push(t);
    const o = /^\[aoqi\] scene open: (.*)$/.exec(t);
    if (o) opened = o[1];
    if (/^\[aoqi\] 这个场景打不开/.test(t)) opened = "\u0000fail";
    if (/ERROR/.test(t) && !/loader_res|ioError|onlineLimitMinute|HttpNotOk/.test(t) && errors.length < 5) errors.push(t.replace(/%c/g, "").split("\n").slice(0, 3).join(" | ").slice(0, 300));
  });
  await page.goto(`http://127.0.0.1:${a.port}/?verbose=1&bootwait=400&autologin=${encodeURIComponent("奥奇")}`);
  // 进入游戏 on the rebuilt start screen (login/LoginScreen.as: panel at 310,300; button at 95,142).
  await page.waitForTimeout(15000);
  const box = await page.locator("#stage").boundingBox();
  const x = box.x + 310 + 95 + 75, y = box.y + 300 + 142 + 19;
  for (let i = 0; i < 2; i++) {
    await page.mouse.move(x - 5, y - 5);
    await page.mouse.move(x, y, { steps: 4 });
    await page.mouse.down();
    await page.waitForTimeout(120);
    await page.mouse.up();
    await page.waitForTimeout(1500);
  }
  const t0 = Date.now();
  while (opened === null && Date.now() - t0 < 300000) await page.waitForTimeout(1000);
  console.log(`first scene: ${opened} after ${((Date.now() - t0) / 1000).toFixed(0)} s`);
  for (const sc of todo) {
    opened = null;
    errors = [];
    const start = Date.now();
    const r = await page.evaluate((nm) => {
      try {
        return window.aoqiPlayer.aoqiRevivalGoto(nm);
      } catch (e) {
        return String(e);
      }
    }, sc.nm);
    // Ending a load that stopped half way (the page's travel bar does) reports that one as failed:
    // not this scene's result.
    await page.waitForTimeout(300);
    if (opened === "\u0000fail") opened = null;
    let result = r === "ok" ? "timeout" : "fail";
    if (r === "ok") {
      while (Date.now() - start < Number(a.wait) * 1000) {
        await page.waitForTimeout(500);
        if (opened === sc.nm) { result = "open"; break; }
        if (opened === "\u0000fail") { result = "fail"; break; }
      }
    }
    // A scene that names another as its own (a room of a bigger scene) counts as opened.
    if (result === "timeout" && opened && opened !== "\u0000fail") result = "open as " + opened;
    try {
      await page.screenshot({ path: path.join(a.out, `${sc.nm}.jpg`), type: "jpeg", quality: 50, clip: { x: box.x, y: box.y, width: 960, height: 560 }, timeout: 60000 });
    } catch (e) {
      errors.push(`no picture: ${String(e).split("\n")[0]}`);
    }
    const row = { nm: sc.nm, desc: sc.desc, result, seconds: Math.round((Date.now() - start) / 100) / 10, errors };
    results.push(row);
    console.log(`${sc.nm}\t${result}\t${row.seconds}s\t${sc.desc}`);
    writeFileSync(path.join(a.out, "results.json"), JSON.stringify(results, null, 1));
  }
  if (a.map) {
    await page.evaluate(() => window.aoqiPlayer.aoqiRevivalOpenMap());
    await page.waitForTimeout(20000);
    await page.screenshot({ path: path.join(a.out, "map.png"), clip: { x: box.x, y: box.y, width: 960, height: 560 } });
  }
} finally {
  writeFileSync(path.join(a.out, "console.txt"), log.join("\n"));
  await browser.close();
  server.kill();
}
const n = (k) => results.filter((r) => r.result.startsWith(k)).length;
console.log(`${results.length} scenes: ${n("open")} open, ${n("fail")} failed, ${n("timeout")} timed out; results in ${a.out}`);
if (existsSync(a.out)) process.exit(0);
