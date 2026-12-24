// Open the built site in headless Chrome, let the 2014 client boot, click through the rebuilt
// login and keep screenshots and the console:  node server/test/e2e/boot2014.mjs [--out dir]
//   [--seconds 40] [--port 8080] [--login]  (dist/ is served by scripts/serve.mjs)
import { spawn } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { chromium } from "playwright";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const { values: a } = parseArgs({
  options: {
    out: { type: "string", default: path.join(root, "work/e2e") },
    seconds: { type: "string", default: "40" },
    port: { type: "string", default: "8091" },
    login: { type: "boolean", default: false },
    query: { type: "string", default: "verbose=1" },
  },
});
mkdirSync(a.out, { recursive: true });
const server = spawn(process.execPath, [path.join(root, "scripts/serve.mjs"), "--port", a.port], { stdio: "ignore" });
await new Promise((r) => setTimeout(r, 800));
const log = [];
const reqs = new Map();
const browser = await chromium.launch({ executablePath: process.env.CHROME || "/usr/bin/google-chrome", args: ["--autoplay-policy=no-user-gesture-required"] });
try {
  const page = await browser.newPage({ viewport: { width: 1000, height: 700 } });
  page.on("console", (m) => log.push(`[${m.type()}] ${m.text()}`));
  page.on("pageerror", (e) => log.push(`[pageerror] ${e.message}`));
  // Every file the page asked for, with the second it ended at (requests.txt): a load that never
  // ends shows as "started" only.
  const t0 = Date.now();
  const sec = () => ((Date.now() - t0) / 1000).toFixed(1);
  page.on("request", (r) => reqs.set(r, { url: r.url(), start: sec(), end: "", status: "started" }));
  page.on("requestfinished", async (r) => {
    const e = reqs.get(r);
    if (!e) return;
    e.end = sec();
    try { e.status = String((await r.response())?.status() ?? "?"); } catch { e.status = "?"; }
  });
  page.on("requestfailed", (r) => {
    const e = reqs.get(r);
    if (e) { e.end = sec(); e.status = "failed " + (r.failure()?.errorText ?? ""); }
  });
  // --login: the login screen's autologin (a boy named 奥奇, made if new).
  await page.goto(`http://127.0.0.1:${a.port}/?${a.query}${a.login ? "&autologin=" + encodeURIComponent("奥奇") : ""}`);
  const end = Date.now() + Number(a.seconds) * 1000;
  let shot = 0;
  let clicked = false;
  while (Date.now() < end) {
    await page.waitForTimeout(5000);
    await page.screenshot({ path: path.join(a.out, `shot${String(shot++).padStart(2, "0")}.png`) });
    if (a.login && !clicked && shot >= 3) {
      // 进入游戏 on the rebuilt start screen (login/LoginScreen.as: panel at 310,300; button at 95,142).
      const box = await page.locator("#stage").boundingBox();
      await page.waitForTimeout(1500);
      const x = box.x + 310 + 95 + 75, y = box.y + 300 + 142 + 19;
      for (let i = 0; i < 2; i++) {
        await page.mouse.move(x - 5, y - 5);
        await page.mouse.move(x, y, { steps: 4 });
        await page.mouse.down();
        await page.waitForTimeout(120);
        await page.mouse.up();
        await page.waitForTimeout(1500);
      }
      clicked = true;
    }
  }
  const frames = await page.evaluate(() => (window.aoqi ? window.aoqi.frames.slice(-40) : []));
  writeFileSync(path.join(a.out, "frames.json"), JSON.stringify(frames, null, 1));
  writeFileSync(path.join(a.out, "status.txt"), await page.locator("#status").innerText());
} finally {
  writeFileSync(path.join(a.out, "console.txt"), log.join("\n"));
  writeFileSync(path.join(a.out, "requests.txt"), [...reqs.values()].map((e) => `${e.start}\t${e.end}\t${e.status}\t${e.url}`).join("\n") + "\n");
  await browser.close();
  server.kill();
}
console.log(`screenshots and console in ${a.out}`);
