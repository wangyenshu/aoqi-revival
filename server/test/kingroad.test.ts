// 王者之路 (kingroad.ts) and the mini-games (games.ts): the guards in order, the first win's 精灵,
// the elite mode after the seven; a game's score paid in 金币 and kept.
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { bagOf, makeToolbox } from "../src/game/sfs2014/battle.ts";
import { coinsFor } from "../src/game/sfs2014/games.ts";
import { MONEY, amountOf } from "../src/game/sfs2014/materials.ts";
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
const xt = (ext: number, cmd: string, params: Obj) => encodeClientFrame(n++, clientPayload(1, Up.XtReq, -1).i16(ext).utf(cmd).raw(amf3Encode(params)).body());

test("王者之路: the guards in order, the first win's 精灵, the elite mode", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const tb = makeToolbox(world);
  // a strong team, so that the guards fall
  for (const id of [384, 384, 384]) await tb.toFront((await tb.give(id, 100)).uid);
  const ask = async (cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xt(2, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  let info = await ask("2_29_0", {});
  assert.equal(info.n, 0);
  assert.equal(info.g.length, 21);
  // the third guard is not open yet; the first is
  assert.equal((await ask("2_29_1", { gi: 3, ci: 1 })).r, 3);
  const r = await ask("2_29_1", { gi: 1, ci: 1, c: -5 });
  assert.equal(r.win, 0);
  assert.equal(r.first, true);
  assert.equal(r.n, 1);
  // 撒古特 (61) joins
  const p = world.onlinePlayers()[0];
  assert.ok(bagOf(p).some((x) => x.id === 61));
  // no elite before the seven
  assert.equal((await ask("2_29_1", { gi: 1, ci: 2 })).r, 4);
  for (let gi = 2; gi <= 7; gi++) assert.equal((await ask("2_29_1", { gi, ci: 1 })).win, 0);
  info = await ask("2_29_0", {});
  assert.equal(info.n, 7);
  const e = await ask("2_29_1", { gi: 3, ci: 2 });
  assert.equal(e.win, 0);
  assert.deepEqual(e.e, [3]);
  // the day's 升级
  const pet = bagOf(p).find((x) => x.id === 61)!;
  const up = await ask("2_29_5", { pi: pet.uid });
  assert.deepEqual([up.r, up.lv], [1, 2]);
  assert.equal((await ask("2_29_5", { pi: pet.uid })).r, 5);
});

test("a mini-game: start, score, 金币, best kept", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const before = amountOf(p, MONEY, 1);
  s.receive(xt(18, "18_0", { gid: 12, jr: true }));
  await wait();
  assert.equal(exts(sent).find((m) => m._cmd === "18_0")!.r, 1);
  sent.length = 0;
  s.receive(xt(18, "18_3", { s: 25000, g: 3, c: -7 }));
  await wait();
  const end = exts(sent).find((m) => m._cmd === "18_3")!;
  assert.deepEqual([end.r, end.g], [1, coinsFor(25000)]);
  assert.equal(amountOf(p, MONEY, 1), before + coinsFor(25000));
  sent.length = 0;
  s.receive(xt(18, "18_5", {}));
  await wait();
  assert.deepEqual(exts(sent).find((m) => m._cmd === "18_5")!.gl, [{ gi: 12, s: 25000, g: 3, c: 1 }]);
});
