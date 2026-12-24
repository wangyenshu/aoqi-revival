// Try the rebuilt 2014 interface in headless Chrome: log in, wait for the control bar, say
// something in the chat line, then press each of the bar's buttons and the side icons, with a
// picture after each (work/e2e-hud/<n>-<button>.png) and what the page logged (console.txt,
// results.json: per button the console lines it caused).
//   node server/test/e2e/hud2014.mjs [--out work/e2e-hud] [--port 8093] [--wait 5] [--only map,pet] [--at x,y;x,y]
//        [--clicks name:x,y;name:x,y]  (more stage points to click after the buttons, e.g. a scene's exit)
import { spawn } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { chromium } from "playwright";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const { values: a } = parseArgs({
  options: {
    out: { type: "string", default: path.join(root, "work/e2e-hud") },
    port: { type: "string", default: "8093" },
    wait: { type: "string", default: "5" },
    only: { type: "string", default: "" },
    at: { type: "string", default: "" },
    clicks: { type: "string", default: "" },
  },
});
mkdirSync(a.out, { recursive: true });
// Stage points (the picture's + (1, −6); rebuild/src/controlbar).
const BUTTONS = [
  ["vip", 41, 534], ["faces", 113, 530], ["tab", 222, 505], ["action", 385, 537], ["map", 453, 529], ["person", 528, 536],
  ["pet", 597, 536], ["tactic", 661, 536], ["friend", 722, 536],
  ["energy", 927, 494], ["book", 922, 35], ["star", 931, 343], ["compass", 544, 18],
  ["shop", 859, 536],
  ["house", 787, 536], // last: it leaves the scene for the house
];
const server = spawn(process.execPath, [path.join(root, "scripts/serve.mjs"), "--port", a.port], { stdio: "ignore" });
await new Promise((r) => setTimeout(r, 800));
const browser = await chromium.launch({ executablePath: process.env.CHROME || "/usr/bin/google-chrome" });
const log = [];
const results = [];
let barUp = false;
try {
  const page = await browser.newPage({ viewport: { width: 1000, height: 700 } });
  // Every file asked for, with its second and status (requests.txt).
  const tr = Date.now();
  const reqs = [];
  page.on("response", (r) => reqs.push(`${((Date.now() - tr) / 1000).toFixed(1)}\t${r.status()}\t${r.url()}`));
  process.on("exit", () => { try { writeFileSync(path.join(a.out, "requests.txt"), reqs.join("\n") + "\n"); } catch (e) { /* */ } });
  page.on("console", (m) => {
    const t = m.text().replace(/%c/g, "");
    log.push(t);
    if (t.includes("hud: the 2014 control bar is up")) barUp = true;
  });
  await page.goto(`http://127.0.0.1:${a.port}/?verbose=1&bootwait=400&autologin=${encodeURIComponent("奥奇")}`);
  await page.waitForTimeout(15000);
  const box = await page.locator("#stage").boundingBox();
  const click = async (x, y) => {
    await page.mouse.move(box.x + x - 4, box.y + y - 4);
    await page.mouse.move(box.x + x, box.y + y, { steps: 3 });
    await page.mouse.down();
    await page.waitForTimeout(100);
    await page.mouse.up();
  };
  for (let i = 0; i < 2; i++) {
    await click(310 + 95 + 75, 300 + 142 + 19);
    await page.waitForTimeout(1500);
  }
  const t0 = Date.now();
  while (!log.some((l) => l.includes("[aoqi] scene open:")) && Date.now() - t0 < 300000) await page.waitForTimeout(1000);
  await page.waitForTimeout(4000);
  console.log(`bar up: ${barUp}, first scene after ${((Date.now() - t0) / 1000).toFixed(0)} s`);
  await page.screenshot({ path: path.join(a.out, "00-scene.png") });
  // What is drawn at a few points of the first scene (--at x,y;x,y): names and classes, top first.
  if (a.at) {
    const at = {};
    for (const pt of a.at.split(";")) {
      const [x, y] = pt.split(",").map(Number);
      at[pt] = await page.evaluate(([x, y]) => { try { return window.aoqiPlayer.aoqiRevivalWhatIsAt(x, y); } catch (e) { return String(e); } }, [x, y]);
    }
    writeFileSync(path.join(a.out, "at.json"), JSON.stringify(at, null, 1));
  }
  // Say something in the chat line.
  await click(205, 532);
  await page.keyboard.type("你好，2014！");
  await page.keyboard.press("Enter");
  await page.waitForTimeout(2500);
  await page.screenshot({ path: path.join(a.out, "01-chat.png") });
  let n = 2;
  // --clicks name:x,y;name:x,y — more stage points to click (an exit of the scene …), after the buttons.
  const extra = a.clicks ? a.clicks.split(";").map((c) => { const [nm, xy] = c.split(":"); const [x, y] = xy.split(",").map(Number); return [nm, x, y]; }) : [];
  for (const [name, x, y] of [...BUTTONS, ...extra]) {
    if (a.only && !a.only.split(",").includes(name) && !extra.some((e) => e[0] === name)) continue;
    const from = log.length;
    await click(x, y);
    await page.waitForTimeout(Number(a.wait) * 1000);
    const file = `${String(n).padStart(2, "0")}-${name}.png`;
    await page.screenshot({ path: path.join(a.out, file) });
    const said = log.slice(from).filter((l) => /hud:|ERROR|Error #|unhandled/.test(l)).map((l) => l.split("\n")[0].slice(0, 240));
    results.push({ name, file, said: said.slice(0, 8) });
    console.log(`${name}\t${said.length} lines\t${said[0] ?? ""}`);
    // Close what it opened: the faces by their button again, a dialog by its button, then Escape.
    if (name === "faces") await click(x, y);
    if (name === "map" || name === "compass") await click(950, 14); // the world map's close button
    await page.keyboard.press("Escape");
    await page.evaluate(() => { try { return window.aoqiPlayer.aoqiRevivalClosePanels(); } catch (e) { return -1; } });
    await page.waitForTimeout(800);
    n++;
  }
} finally {
  writeFileSync(path.join(a.out, "console.txt"), log.join("\n"));
  writeFileSync(path.join(a.out, "results.json"), JSON.stringify(results, null, 1));
  await browser.close();
  server.kill();
}
