// Buying (mall.ts, MaterialExtension 3_3_1): for 钻石 (the 奥奇商城) and 金币 (the shops of the
// scenes), a 礼包 giving what it holds, a 精灵 egg giving its 精灵, and the refusals.
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { bagOf, makeToolbox } from "../src/game/sfs2014/battle.ts";
import { DIAMOND } from "../src/game/sfs2014/mall.ts";
import { ITEM, MONEY, amountOf } from "../src/game/sfs2014/materials.ts";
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
const xt = (cmd: string, params: Obj) => encodeClientFrame(n++, clientPayload(1, Up.XtReq, -1).i16(3).utf(cmd).raw(amf3Encode(params)).body());
/** A PJXExtension request (extension 2). */
const xtp = (cmd: string, params: Obj) => encodeClientFrame(n++, clientPayload(1, Up.XtReq, -1).i16(2).utf(cmd).raw(amf3Encode(params)).body());

test("buying for 钻石 and 金币, a 礼包, a 精灵 egg, and not enough money", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const buy = async (bg: string) => {
    sent.length = 0;
    s.receive(xt("3_3_1", { bg, ci: -9, id: -1, tki: -1 }));
    await wait();
    return exts(sent).find((m) => m._cmd === "3_3_1")!;
  };
  // no 钻石 yet
  assert.equal((await buy("4:3:1")).r, 32);
  await makeToolbox(world).money(DIAMOND, 300);
  // 4:3 costs 50 钻石
  const r = await buy("4:3:1");
  assert.deepEqual([r.r, r.res], [1, "4:3:1"]);
  assert.equal(amountOf(p, MONEY, DIAMOND), 250);
  assert.equal(amountOf(p, ITEM, 3), 1);
  // 礼包 1 (50 钻石): 6 of item 45, 2 of 61, 20 of 7
  assert.equal((await buy("109:1:1")).r, 1);
  assert.deepEqual([amountOf(p, ITEM, 45), amountOf(p, ITEM, 61), amountOf(p, ITEM, 7)], [6, 2, 20]);
  // egg 54 (80 钻石) gives 精灵 340
  assert.equal((await buy("9:54:1")).r, 1);
  assert.ok(bagOf(p).some((x) => x.id === 340));
  assert.equal(amountOf(p, MONEY, DIAMOND), 120);
  // 4:2 costs 500 金币 (a new player has 2000)
  assert.equal((await buy("4:2:2")).r, 1);
  assert.equal(amountOf(p, MONEY, 1), 1000);
  assert.equal((await buy("4:2:3")).r, 33);
  // not sold
  assert.equal((await buy("4:999999:1")).r, 31);
});

test("a VIP pays the goods table's VIP price (the buy panel's 节省)", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小美").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const tb = makeToolbox(world);
  await tb.money(1, 10000);
  const before = amountOf(p, MONEY, 1);
  // 初级精灵球 (4:1): 200 金币, 160 for a VIP
  sent.length = 0;
  s.receive(xt("3_3_1", { bg: "4:1:1", ci: -9, id: -1, tki: -1 }));
  await wait();
  assert.equal(before - amountOf(p, MONEY, 1), 200);
  await tb.vip(1);
  s.receive(xt("3_3_1", { bg: "4:1:1", ci: -9, id: -1, tki: -1 }));
  await wait();
  assert.equal(before - amountOf(p, MONEY, 1), 360);
});

test("阵型: all eleven from level 1, a level-up for 金币 up to 10", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小林").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const tb = makeToolbox(world);
  const ask = async (cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xtp(cmd, params));
    await wait();
    return exts(sent);
  };
  // a new player has 格挡阵 at level 1: the first level-up costs 1000 金币, the next 2000
  const gold = amountOf(p, MONEY, 1);
  let r = (await ask("2_2_13", { id: 1 })).find((m) => m._cmd === "2_2_13")!;
  assert.deepEqual([r.r, r.lv, gold - amountOf(p, MONEY, 1)], gold >= 1000 ? [1, 2, 1000] : [14, undefined, 0]);
  if (gold >= 1000 && gold < 3000) assert.equal((await ask("2_2_13", { id: 1 })).find((m) => m._cmd === "2_2_13")!.r, 14);
  await tb.money(1, 100000);
  if (gold < 1000) assert.equal((await ask("2_2_13", { id: 1 })).find((m) => m._cmd === "2_2_13")!.lv, 2);
  for (let lv = 3; lv <= 10; lv++) assert.equal((await ask("2_2_13", { id: 1 })).find((m) => m._cmd === "2_2_13")!.lv, lv);
  assert.equal((await ask("2_2_13", { id: 1 })).find((m) => m._cmd === "2_2_13")!.r, 0);
  // every formation of 2014 is had from level 1 (智慧阵 and 奇迹阵 too: nothing to open)
  const fl = (await ask("2_2_10", {})).find((m) => m._cmd === "2_2_10")!.fis.fl as { id: number; lv: number }[];
  assert.deepEqual(fl.map((x) => x.id), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]);
  assert.deepEqual(fl.map((x) => x.lv), [10, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]);
  const left = amountOf(p, MONEY, 1);
  assert.equal((await ask("2_2_18", { id: 10 })).find((m) => m._cmd === "2_2_18")!.r, 0);
  assert.equal(amountOf(p, MONEY, 1), left);
});
