// An interactive session in headless Chrome for trying the game by hand from a shell: boots the
// site, logs in (a new player, or the kept one with --profile), then reads commands from a file and
// carries them out, one per line, as they are added:
//   node server/test/e2e/play2014.mjs [--dir /tmp/play] [--port 8095] [--query "bootwait=2500"] [--profile dir] [--manual]
// Commands (append lines to <dir>/cmd.txt; results go to <dir>/out.txt, pictures to <dir>/NAME.png):
//   shot NAME            a screenshot of the page
//   click X Y            a click on the game's stage (960×560 coordinates)
//   drag X1 Y1 X2 Y2     a drag on the stage
//   key KEY              a key press (Playwright names: Enter, Escape, a …)
//   wait SECONDS
//   goto SCENE           go to a scene through the page's travel bar (window.aoqiPlayer.aoqiRevivalGoto)
//   eval JS              runs JS in the page; its result is written to out.txt
//   log N                the last N lines of the console into out.txt
//   grept TEXT           the console lines holding TEXT, each with the time it came
//   dumpt FILE           the whole console, each line with the time it came, into DIR/FILE
//   profile N FILE       a CPU profile of N seconds: the functions that took most time, into DIR/FILE
//   grep TEXT            the console lines with TEXT into out.txt
//   quit
import { spawn } from "node:child_process";
import { appendFileSync, existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import { chromium } from "playwright";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const { values: a } = parseArgs({
  options: {
    dir: { type: "string", default: "/tmp/play" },
    port: { type: "string", default: "8095" },
    query: { type: "string", default: "verbose=1&bootwait=2500&autologin=" + encodeURIComponent("奥奇") },
    profile: { type: "string", default: "" },
    // the start screen is left to the commands (trying the profiles and the new player's choices)
    manual: { type: "boolean", default: false },
  },
});
mkdirSync(a.dir, { recursive: true });
const cmdFile = path.join(a.dir, "cmd.txt");
const outFile = path.join(a.dir, "out.txt");
if (!existsSync(cmdFile)) writeFileSync(cmdFile, "");
writeFileSync(outFile, "");
const out = (s) => appendFileSync(outFile, s + "\n");
const log = [];
const server = spawn(process.execPath, [path.join(root, "scripts/serve.mjs"), "--port", a.port], { stdio: "ignore" });
await new Promise((r) => setTimeout(r, 800));
const opts = { executablePath: process.env.CHROME || "/usr/bin/google-chrome", args: ["--autoplay-policy=no-user-gesture-required"], viewport: { width: 1000, height: 700 } };
const ctx = a.profile ? await chromium.launchPersistentContext(a.profile, opts) : await (await chromium.launch(opts)).newContext({ viewport: opts.viewport });
const page = ctx.pages()[0] ?? (await ctx.newPage());
const logT = [];
page.on("console", (m) => {
  log.push(m.text().replace(/%c/g, "").replace(/ color: .*$/, ""));
  logT.push(Date.now());
});
page.on("pageerror", (e) => {
  log.push(`[pageerror] ${e.message}`);
  logT.push(Date.now());
});
const stageClick = async (x, y) => {
  const box = await page.locator("#stage").boundingBox();
  const sx = box.width / 960, sy = box.height / 560;
  const px = box.x + x * sx, py = box.y + y * sy;
  await page.mouse.move(px - 4, py - 4);
  await page.mouse.move(px, py, { steps: 3 });
  await page.mouse.down();
  await page.waitForTimeout(100);
  await page.mouse.up();
};
try {
  await page.goto(`http://127.0.0.1:${a.port}/?${a.query}`);
  if (a.manual) {
    await page.waitForTimeout(12000);
    out("start screen");
  } else {
    // 进入游戏 on the rebuilt start screen, once it is up.
    await page.waitForTimeout(12000);
    await stageClick(310 + 95 + 75, 300 + 142 + 19);
    await page.waitForTimeout(1500);
    await stageClick(310 + 95 + 75, 300 + 142 + 19);
    out("logged in; waiting for the first scene");
    const t0 = Date.now();
    while (!log.some((l) => l.includes("scene open:")) && Date.now() - t0 < 600000) await page.waitForTimeout(2000);
    out(`ready (${Math.round((Date.now() - t0) / 1000)} s)`);
  }
  let done = 0;
  for (;;) {
    const lines = readFileSync(cmdFile, "utf8").split("\n").filter((l) => l.trim());
    if (lines.length <= done) {
      await page.waitForTimeout(500);
      continue;
    }
    const line = lines[done++];
    const [cmd, ...rest] = line.trim().split(/\s+/);
    const arg = line.trim().slice(cmd.length).trim();
    try {
      if (cmd === "quit") break;
      else if (cmd === "shot") await page.screenshot({ path: path.join(a.dir, `${rest[0] || "shot"}.png`) });
      else if (cmd === "click") await stageClick(Number(rest[0]), Number(rest[1]));
      // the mouse over a stage point, without a click (tips)
      else if (cmd === "hover") {
        const box = await page.locator("#stage").boundingBox();
        const sx = box.width / 960, sy = box.height / 560;
        await page.mouse.move(box.x + Number(rest[0]) * sx - 6, box.y + Number(rest[1]) * sy - 6);
        await page.mouse.move(box.x + Number(rest[0]) * sx, box.y + Number(rest[1]) * sy, { steps: 4 });
      }
      else if (cmd === "drag") {
        const box = await page.locator("#stage").boundingBox();
        const sx = box.width / 960, sy = box.height / 560;
        await page.mouse.move(box.x + Number(rest[0]) * sx, box.y + Number(rest[1]) * sy);
        await page.mouse.down();
        await page.mouse.move(box.x + Number(rest[2]) * sx, box.y + Number(rest[3]) * sy, { steps: 10 });
        await page.mouse.up();
      } else if (cmd === "key") await page.keyboard.press(rest[0]);
      else if (cmd === "wait") await page.waitForTimeout(Number(rest[0]) * 1000);
      else if (cmd === "goto") out(String(await page.evaluate((s) => window.aoqiPlayer?.aoqiRevivalGoto?.(s), rest[0])));
      else if (cmd === "eval") out(JSON.stringify(await page.evaluate(arg)));
      else if (cmd === "log") out(log.slice(-Number(rest[0] || 30)).join("\n"));
      else if (cmd === "grep") out(log.filter((l) => l.includes(arg)).slice(-60).join("\n"));
      // the lines holding TEXT with the time they came (ms since 1970), to set against the page's
      // resource timings (performance.timeOrigin + responseEnd)
      // the whole console so far, each line with the time it came, into the file named
      else if (cmd === "dumpt") writeFileSync(path.join(a.dir, rest[0] || "console-times.txt"), log.map((l, i) => `${logT[i]} ${l}`).join("\n"));
      // a CPU profile of the page for N seconds: the functions that took the most time (self), into DIR/FILE
      else if (cmd === "profile") {
        const cdp = await page.context().newCDPSession(page);
        await cdp.send("Profiler.enable");
        await cdp.send("Profiler.setSamplingInterval", { interval: 500 });
        await cdp.send("Profiler.start");
        await page.waitForTimeout(Number(rest[0] || 10) * 1000);
        const { profile } = await cdp.send("Profiler.stop");
        const self = new Map();
        const dt = (profile.endTime - profile.startTime) / 1000 / Math.max(1, profile.samples.length);
        const byId = new Map(profile.nodes.map((n) => [n.id, n]));
        for (const id of profile.samples) {
          const n = byId.get(id);
          const k = `${n.callFrame.functionName || "(anon)"} ${n.callFrame.url.split("/").pop()}:${n.callFrame.lineNumber}`;
          self.set(k, (self.get(k) ?? 0) + dt);
        }
        const top = [...self].sort((x, y) => y[1] - x[1]).slice(0, 60).map(([k, v]) => `${v.toFixed(0).padStart(7)} ms ${k}`);
        writeFileSync(path.join(a.dir, rest[1] || "profile.txt"), top.join("\n"));
        await cdp.detach();
      }
      else if (cmd === "grept") out(log.map((l, i) => [logT[i], l]).filter(([, l]) => l.includes(arg)).slice(-60).map(([t, l]) => `${t} ${l.split("\n")[0]}`).join("\n"));
      out(`#${done} ok: ${line}`);
    } catch (e) {
      out(`#${done} failed: ${line}: ${e.message}`);
    }
  }
} finally {
  writeFileSync(path.join(a.dir, "console.txt"), log.join("\n"));
  await ctx.close();
  server.kill();
}
