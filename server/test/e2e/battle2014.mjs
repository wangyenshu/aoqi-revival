// Try the battles in headless Chrome: log in, wait for the first scene, give the player 精灵 with the
// page's 工具箱, then fight with its 沙盒 (and, with --wild, a wild 精灵 of 风铃路口), with a
// picture every few seconds (work/e2e-battle/<fight>-<n>.png) and what the page logged (console.txt).
//   node server/test/e2e/battle2014.mjs [--out work/e2e-battle] [--port 8094] [--seconds 60] [--wild]
//        [--ta "1:20,10:18"] [--tb "25:15"]   (teams: race:level, comma separated)
//        [--every s] [--lead s]   (a picture every s seconds, starting s seconds after the server's answer)
//        [--wildclick]   (click the wild 精灵 in the scene instead of asking the page for the fight)
//        [--bag]   (open the page again after the 工具箱 and press the game's 精灵 button)
import { spawn } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { chromium } from "playwright";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const { values: a } = parseArgs({
  options: {
    out: { type: "string", default: path.join(root, "work/e2e-battle") },
    port: { type: "string", default: "8094" },
    seconds: { type: "string", default: "60" },
    wild: { type: "boolean", default: false },
    wildclick: { type: "boolean", default: false },
    bag: { type: "boolean", default: false },
    ta: { type: "string", default: "1:20,10:18" },
    tb: { type: "string", default: "25:15" },
    every: { type: "string", default: "4" },
    lead: { type: "string", default: "0" },
  },
});
mkdirSync(a.out, { recursive: true });
const team = (s) => s.split(",").filter(Boolean).map((x) => ({ id: Number(x.split(":")[0]), lvl: Number(x.split(":")[1] || 1) }));
const server = spawn(process.execPath, [path.join(root, "scripts/serve.mjs"), "--port", a.port], { stdio: "ignore" });
await new Promise((r) => setTimeout(r, 800));
const browser = await chromium.launch({ executablePath: process.env.CHROME || "/usr/bin/google-chrome" });
const log = [];
try {
  const page = await browser.newPage({ viewport: { width: 1000, height: 700 } });
  const tr = Date.now();
  const reqs = [];
  page.on("response", (r) => reqs.push(`${((Date.now() - tr) / 1000).toFixed(1)}\t${r.status()}\t${r.url()}`));
  process.on("exit", () => { try { writeFileSync(path.join(a.out, "requests.txt"), reqs.join("\n") + "\n"); } catch (e) { /* */ } });
  page.on("console", (m) => log.push(m.text().replace(/%c/g, "")));
  await page.goto(`http://127.0.0.1:${a.port}/?verbose=1&bootwait=400&autologin=${encodeURIComponent("奥奇")}`);
  await page.waitForTimeout(15000);
  // Stage points: the stage's box is read again each time (the panels scroll the page).
  const click = async (x, y) => {
    const box = await page.locator("#stage").boundingBox();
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
  console.log(`first scene after ${((Date.now() - t0) / 1000).toFixed(0)} s`);
  // The page's 工具箱: 领取精灵 for each of --ta.
  await page.click("#open-toolbox");
  for (const p of team(a.ta)) {
    await page.fill("#give-pet", String(p.id));
    await page.fill("#give-lv", String(p.lvl));
    await page.click("#give");
    await page.waitForTimeout(300);
    console.log("工具箱:", await page.textContent("#give-note"));
  }
  console.log("bag:", JSON.stringify(await page.evaluate(() => window.aoqi.toolbox.bag())));
  await page.screenshot({ path: path.join(a.out, "toolbox.png"), fullPage: true });
  if (a.bag) {
    // The game's own bag shows the 工具箱's 精灵 from the next login (PJXExtension 2_1_10): the page
    // is opened again (the save is in IndexedDB), then the control bar's 精灵 button is pressed.
    const mark0 = log.length;
    await page.reload();
    await page.waitForTimeout(15000);
    for (let i = 0; i < 2; i++) {
      await click(310 + 95 + 75, 300 + 142 + 19);
      await page.waitForTimeout(1500);
    }
    const t1 = Date.now();
    while (!log.slice(mark0).some((l) => l.includes("[aoqi] scene open:")) && Date.now() - t1 < 300000) await page.waitForTimeout(1000);
    await page.waitForTimeout(6000);
    console.log(log.slice(mark0).filter((l) => /2_1_10|PetDataService|DataEventHandler|PetBrief|PetBuild/.test(l)).slice(0, 12).join("\n"));
    await click(597, 536);
    await page.waitForTimeout(6000);
    await page.screenshot({ path: path.join(a.out, "bag.png") });
    console.log(log.slice(mark0).filter((l) => /ERROR|threw/.test(l)).slice(-8).join("\n"));
  }
  // Pictures every --every seconds for --seconds, from when the battle screen is up (the
  // loading screen is skipped: the first battle step's log line, or 20 s at most).
  const film = async (name, from) => {
    const t2 = Date.now();
    while (Date.now() - t2 < 20000 && !log.slice(from).some((l) => /2_3_(0|99) battle/.test(l))) await page.waitForTimeout(200);
    await page.waitForTimeout(Number(a.lead) * 1000);
    const n = Math.ceil(Number(a.seconds) / Number(a.every));
    for (let i = 0; i < n; i++) {
      await page.waitForTimeout(Number(a.every) * 1000);
      await page.screenshot({ path: path.join(a.out, `${name}-${String(i).padStart(2, "0")}.png`), type: "jpeg", quality: 80 });
    }
  };
  const mark = log.length;
  // The page's 沙盒: the opponents of --tb, then 开始对战.
  await page.click("#open-sandbox");
  await page.click("#clear-a");
  await page.click("#clear-b");
  for (const p of team(a.tb)) {
    await page.click("#add-b");
    await page.locator("#side-b .row").last().locator("input.who").fill(String(p.id));
    await page.locator("#side-b .row").last().locator("input.lv").fill(String(p.lvl));
  }
  await page.screenshot({ path: path.join(a.out, "sandbox-panel.png"), fullPage: true });
  await page.click("#fight");
  console.log("沙盒:", await page.textContent("#fight-note"));
  await page.click("#open-sandbox"); // closed again
  await page.evaluate(() => window.scrollTo(0, 0));
  await film("sandbox", mark);
  console.log(log.slice(mark).filter((l) => /battle|Error|error|2_3_|404/.test(l)).slice(0, 40).join("\n"));
  // The result panel's button (太棒了), then whatever follows it, back to the scene.
  for (let i = 0; i < 3; i++) {
    await click(480, 320);
    await page.waitForTimeout(2500);
    await page.screenshot({ path: path.join(a.out, `after-${i}.png`) });
  }
  if (a.wild) {
    await page.evaluate(() => window.aoqiPlayer.aoqiRevivalGoto("windbellcrossing"));
    await page.waitForTimeout(15000);
    await page.screenshot({ path: path.join(a.out, "wild-scene.png") });
    const m2 = log.length;
    // The wild 精灵 is clicked where it stands (--wildclick: found with aoqiRevivalWhatIsAt), or
    // asked for by the page.
    if (a.wildclick) {
      let at = null;
      for (let y = 140; y < 500 && !at; y += 20) {
        for (let x = 40; x < 920 && !at; x += 20) {
          const what = await page.evaluate(([x, y]) => window.aoqiPlayer.aoqiRevivalWhatIsAt(x, y), [x, y]);
          if (what.some((p) => /WildPetAvatar/.test(p))) at = [x, y];
        }
      }
      console.log("wild 精灵 at", at);
      // The box getObjectsUnderPoint gives is larger than the figure: points around it are tried
      // until the server is asked for the fight.
      for (const [dx, dy] of [[10, 10], [10, 20], [20, 10], [0, 25], [20, 25], [-10, 20]]) {
        if (!at || log.some((l) => l.includes("2_3_0 battle"))) break;
        await click(at[0] + dx, at[1] + dy);
        await page.waitForTimeout(4000);
      }
    } else {
      const w = await page.evaluate(() => { try { return window.aoqiPlayer.aoqiRevivalWildFight(11, 1); } catch (e) { return String(e); } });
      console.log("wild fight:", w);
    }
    await film("wild", m2);
    console.log(log.slice(m2).filter((l) => /battle|Error|error|2_3_|404/.test(l)).slice(0, 40).join("\n"));
  }
} finally {
  writeFileSync(path.join(a.out, "console.txt"), log.join("\n") + "\n");
  await browser.close();
  server.kill();
}
