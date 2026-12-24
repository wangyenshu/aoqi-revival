// 任务 (tasks.ts): the newbie quests open, move on step by step and finish with their reward; the
// next quest opens by itself; the game's calendar starts in October 2014.
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { Up, clientPayload, encodeClientFrame } from "../src/game/sfs2014/protocol.ts";
import { ERA_START, SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../src/game/sfs2014/server.ts";

type Obj = Record<string, any>;

function setup() {
  const emu = new Emulator({ framing: SFS2014_FRAMING, codec: sfs2014Codec, clock: new GameClock(), store: new MemoryStore(), recorder: new MemoryRecorder() });
  const world = installSfs2014(emu);
  const sent: Uint8Array[] = [];
  const s = emu.attach({ send: (b) => sent.push(b), close: () => {}, remote: "test" }, 9339);
  return { s, sent, world };
}
const exts = (sent: Uint8Array[]): Obj[] =>
  sent.flatMap((f) => {
    try {
      return [amf3Decode(f, 5).value as Obj];
    } catch {
      return [];
    }
  });
const wait = () => new Promise((r) => setTimeout(r, 20));
let n = 1;
const xt = (ext: number, cmd: string, params: Obj) => encodeClientFrame(n++, clientPayload(1, Up.XtReq, -1).i16(ext).utf(cmd).raw(amf3Encode(params)).body());

test("the newbie quests: open, steps, reward, the next quest", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  // A new world's calendar: 1 October 2014.
  assert.ok(Math.abs(world.now().getTime() - ERA_START) < 60_000);
  s.receive(xt(6, "6_0", {}));
  await wait();
  assert.deepEqual(exts(sent).pop()!.tl, []);
  // The quest service opens the quests that open by themselves (6_6): quest 0 only (quest 1 needs it).
  sent.length = 0;
  s.receive(xt(6, "6_6", { tids: "0,1" }));
  await wait();
  let got = exts(sent);
  assert.deepEqual(got.filter((m) => m._cmd === "6_4").map((m) => [m.ut.tsk, m.ct]), [["0_1", 1]]);
  // Its steps: 0_1 moves on to 0_2; 0_2 finishes it, with 金币 under change set −2, then quest 1 opens.
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "0_1" }));
  await wait();
  assert.deepEqual(exts(sent).map((m) => [m._cmd, m.ut?.tsk, m.ct]), [["6_4", "0_2", 2]]);
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "0_2" }));
  await wait();
  got = exts(sent);
  // 小元 joins the bag (2_1_2) and is shown with the 金币 under change set −2, then quest 0 ends.
  assert.deepEqual(got.slice(0, 4).map((m) => m._cmd), ["2_1_2", "3_0", "3_0", "6_4"]);
  assert.ok(got[0].pl.some((x: Obj) => x.r === 1284));
  assert.deepEqual([got[1].t, got[1].c, got[1].l[0].i], [100, -2, 1284]);
  assert.deepEqual([got[2].t, got[2].c], [8, -2]);
  assert.deepEqual([got[3].ut.tsk, got[3].ut.s, got[3].ct], ["0_2", 3, 3]);
  // … then the quests that open by themselves now: quest 1 and those that need nothing before them.
  const opened = got.slice(4).map((m) => [m.ut.tsk, m.ct]);
  assert.ok(opened.some(([k, ct]) => k === "1_1" && ct === 1));
  assert.ok(opened.every(([, ct]) => ct === 1));
  // A step that is not the current one does nothing.
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "1_5" }));
  await wait();
  assert.equal(exts(sent).length, 0);
  // The quests are kept.
  s.receive(xt(6, "6_0", {}));
  await wait();
  const tl = exts(sent).pop()!.tl as Obj[];
  assert.deepEqual(tl.filter((t) => /^[01]_/.test(t.tsk)).map((t) => [t.tsk, t.s]).sort(), [["0_2", 3], ["1_1", 2]]);
});
