// The 精灵 bag's actions (pets.ts): a new order of the bag (设为首发), one sent to the warehouse
// (入库), the one that follows (跟随), healing, and a 经验果 used on a 精灵 (道具).
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { makeToolbox } from "../src/game/sfs2014/battle.ts";
import { ITEM, amountOf, ownedOf } from "../src/game/sfs2014/materials.ts";
import { Up, clientPayload, encodeClientFrame } from "../src/game/sfs2014/protocol.ts";
import { SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../src/game/sfs2014/server.ts";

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
const xt = (ext: number, cmd: string, params: Obj | null) => encodeClientFrame(n++, clientPayload(1, Up.XtReq, -1).i16(ext).utf(cmd).raw(amf3Encode(params)).body());

test("the bag's order, the warehouse, following, healing and a 经验果", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const tb = makeToolbox(world);
  // a new player's first 精灵 (chosen in the newbie quest): 小爆
  await tb.give(1, 5);
  const a = await tb.give(3, 30);
  const b = await tb.give(10, 5);
  const first = tb.bag()[0].uid;
  // 设为首发: b first
  sent.length = 0;
  s.receive(xt(2, "2_1_11", { pps: [b.uid, first, a.uid].join("#"), ppt: 0 }));
  await wait();
  let m = exts(sent).find((x) => x._cmd === "2_1_11")!;
  assert.equal(m.r, 1);
  assert.equal(m.pps[0], [b.uid, first, a.uid].join("#"));
  // 入库: a leaves the bag for the warehouse
  sent.length = 0;
  s.receive(xt(2, "2_1_11", { pps: [b.uid, first].join("#"), ppt: 0 }));
  await wait();
  m = exts(sent).find((x) => x._cmd === "2_1_11")!;
  assert.equal(m.pps[0], [b.uid, first].join("#"));
  assert.equal(m.pps[1], String(a.uid));
  // 跟随: b follows; the bag list says so
  sent.length = 0;
  s.receive(xt(2, "2_1_12", { id: b.uid }));
  await wait();
  assert.equal(exts(sent).find((x) => x._cmd === "2_1_12")!.id, b.uid);
  s.receive(xt(2, "2_1_10", {}));
  await wait();
  assert.equal(exts(sent).filter((x) => x._cmd === "2_1_10").pop()!.fpid, b.uid);
  // 全体恢复
  sent.length = 0;
  s.receive(xt(2, "2_1_18", null));
  await wait();
  assert.equal(exts(sent).find((x) => x._cmd === "2_1_18")!.r, 1);
  // a 经验果 (item 5: 1000 experience) on b, level 5
  const p = world.onlinePlayers()[0];
  ownedOf(p)[ITEM] = { 5: 2 };
  sent.length = 0;
  s.receive(xt(3, "3_1_0", { t: ITEM, id: 5, n: 1, ext: [b.uid] }));
  await wait();
  const got = exts(sent);
  const used = got.find((x) => x._cmd === "3_1_0")!;
  assert.equal(used.r, 1);
  assert.ok(got.find((x) => x._cmd === "2_1_0")!.pl[0].lv > 5);
  assert.equal(amountOf(p, ITEM, 5), 1);
  // the answer carries the experience report the item-use service shows (GainExpInfo)
  assert.equal(used.p.id, b.uid);
  assert.equal(used.p.ge, 1000);
  assert.ok(used.p.le >= 1);
  // a 50级经验果 (453) raises a 精灵 under 50 to 50, once
  ownedOf(p)[ITEM] = { 453: 2 };
  sent.length = 0;
  s.receive(xt(3, "3_1_0", { t: ITEM, id: 453, n: 1, ext: [b.uid] }));
  await wait();
  const up = exts(sent).find((x) => x._cmd === "3_1_0")!;
  assert.equal(up.r, 1);
  assert.equal(up.p.lv, 50);
  assert.equal(amountOf(p, ITEM, 453), 1);
  sent.length = 0;
  s.receive(xt(3, "3_1_0", { t: ITEM, id: 453, n: 1, ext: [b.uid] }));
  await wait();
  assert.equal(exts(sent).find((x) => x._cmd === "3_1_0")!.r, 0);
});
