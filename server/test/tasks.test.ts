// 任务 (tasks.ts): the newbie quests (of 2012) open, move on step by step and finish with their
// reward; the next quest opens by itself; the game's calendar starts in October 2014.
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

test("the newbie quests of 2012: open, the first 精灵 chosen, steps, 小迈, the next quest", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  // A new world's calendar: 1 October 2014.
  assert.ok(Math.abs(world.now().getTime() - ERA_START) < 60_000);
  // A new player has no 精灵 yet, and plays the 2012 quests.
  const p = world.onlinePlayers()[0];
  assert.deepEqual(p.record.pets, []);
  assert.equal(p.record.newbie, 2012);
  // the boot asks the formations (2_2_10): a new player's 格挡阵, empty
  s.receive(xt(2, "2_2_10", {}));
  s.receive(xt(6, "6_0", {}));
  await wait();
  assert.deepEqual(exts(sent).pop()!.tl, []);
  // The quest service opens the quests that open by themselves (6_6): quest 0 only (quest 1 needs it).
  sent.length = 0;
  s.receive(xt(6, "6_6", { tids: "0,1" }));
  await wait();
  let got = exts(sent);
  assert.deepEqual(got.filter((m) => m._cmd === "6_4").map((m) => [m.ut.tsk, m.ct]), [["0_1", 1]]);
  // 0_1 ends with the 精灵 chosen (its data: 小蓝, 7): it joins the bag (2_1_2), is shown (change set
  // −1), and is set in the formation in use (it held none); then 0_2.
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "0_1", xt: [7] }));
  await wait();
  got = exts(sent);
  assert.deepEqual(got.map((m) => m._cmd), ["2_1_2", "3_0", "6_4"]);
  assert.deepEqual(got[0].pl.map((x: Obj) => [x.r, x.lv]), [[7, 5]]);
  assert.deepEqual([got[1].t, got[1].c, got[1].l[0].i], [100, -1, 7]);
  assert.deepEqual([got[2].ut.tsk, got[2].ct], ["0_2", 2]);
  sent.length = 0;
  s.receive(xt(2, "2_2_10", {}));
  await wait();
  assert.ok(exts(sent)[0].fis.fl[0].ps.split("#").includes(String(got[0].pl[0].id)));
  // 0_2 ends quest 0 with 金币 under change set −2, then quest 1 opens.
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "0_2" }));
  await wait();
  got = exts(sent);
  assert.deepEqual([got[0]._cmd, got[0].t, got[0].c], ["3_0", 8, -2]);
  assert.deepEqual([got[1].ut.tsk, got[1].ut.s, got[1].ct], ["0_2", 3, 3]);
  const opened = got.slice(2).map((m) => [m.ut.tsk, m.ct]);
  assert.ok(opened.some(([k, ct]) => k === "1_1" && ct === 1));
  // A step that is not the current one does nothing.
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "1_5" }));
  await wait();
  assert.equal(exts(sent).length, 0);
  // Steps 1_1 … 1_6 move on; 1_7 ends the quest with 小迈 (22) and 金币 under change set −107.
  for (let step = 1; step <= 6; step++) {
    sent.length = 0;
    s.receive(xt(6, "6_2", { tsk: `1_${step}` }));
    await wait();
    assert.deepEqual(exts(sent).map((m) => [m.ut?.tsk, m.ct]), [[`1_${step + 1}`, 2]]);
  }
  sent.length = 0;
  s.receive(xt(6, "6_2", { tsk: "1_7" }));
  await wait();
  got = exts(sent);
  assert.ok(got.find((m) => m._cmd === "2_1_2")!.pl.some((x: Obj) => x.r === 22));
  assert.ok(got.some((m) => m._cmd === "3_0" && m.t === 100 && m.c === -107 && m.l[0].i === 22));
  const end = got.find((m) => m._cmd === "6_4" && m.ut.tsk === "1_7")!;
  assert.deepEqual([end.ut.s, end.ct], [3, 3]);
  // The quests are kept.
  s.receive(xt(6, "6_0", {}));
  await wait();
  const tl = exts(sent).pop()!.tl as Obj[];
  assert.deepEqual(tl.filter((t) => /^[01]_/.test(t.tsk)).map((t) => [t.tsk, t.s]).sort(), [["0_2", 3], ["1_7", 3]]);
});

test("the catching lesson (quest opponent 101): a 小土猪, caught, for a 初级精灵球", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  sent.length = 0;
  s.receive(xt(6, "6_6", { tids: "0" }));
  s.receive(xt(6, "6_2", { tsk: "0_1", xt: [1] }));
  // 林林奇's counter: one 初级精灵球 (4:1) for 200 金币
  s.receive(xt(3, "3_3_1", { bg: "4:1:1", ci: 0 }));
  await wait();
  sent.length = 0;
  s.receive(xt(2, "2_3_2", { tmid: 101 }));
  await wait();
  const got = exts(sent);
  const res = got.find((m) => m._cmd === "2_3_2")!;
  assert.equal(res.br.win, 0);
  assert.deepEqual(res.br["1cr"].cl.map((x: Obj) => [x.r, x.lv]), [[28, 2]]);
  // the ball is used
  assert.ok(got.some((m) => m._cmd === "3_0" && m.t === 4 && m.l.some((x: Obj) => x.i === 1 && x.n === -1)));
  // the catch panel keeps it
  sent.length = 0;
  s.receive(xt(2, "2_1_13", { bid: res.br["1cr"].bid, c: "1" }));
  await wait();
  assert.ok(exts(sent).find((m) => m._cmd === "2_1_2")!.pl.some((x: Obj) => x.r === 28));
  void world;
});

test("a player who began the newbie quests of the 2016 copies has them ended", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  delete p.record.newbie;
  p.record.tasks = { "0": { step: 2, s: 3, ed: "", t: 1, at: 0, ft: 0 }, "1": { step: 3, s: 2, ed: "", t: 0, at: 0, ft: 0 } };
  sent.length = 0;
  s.receive(xt(6, "6_0", {}));
  await wait();
  const tl = exts(sent).find((m) => m._cmd === "6_0")!.tl as Obj[];
  assert.deepEqual(tl.find((t) => t.tsk === "1_3")!.s, 3);
  assert.equal(p.record.newbie, 2012);
});
