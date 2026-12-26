// 王者之路 (kingroad.ts), 七宝神殿's 道 (daos.ts) and the mini-games (games.ts): the guards in order,
// the first win's 精灵, the elite mode after the seven; 超级道's five wins, its 之魂 and 雷克 caught;
// a game's score paid in 金币 and kept.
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
  const ask = async (cmd: string, params: Obj, ext = 2) => {
    sent.length = 0;
    s.receive(xt(ext, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  let info = await ask("2_29_0", {});
  assert.equal(info.n, 0);
  assert.equal(info.g.length, 19);
  // 千鸟丸 is the eighth guard (2014's numbers: interactext/renzhedao marks 8)
  assert.equal(info.g.find((g: Obj) => g.id === 8).nm, "千鸟丸");
  // the third guard is not open yet; the first is
  assert.equal((await ask("2_29_1", { gi: 3, ci: 1 })).r, 3);
  const r = await ask("2_29_1", { gi: 1, ci: 1, c: -5 });
  assert.equal(r.win, 0);
  // the guard fights with four 精灵 of its scene
  const foes = r.br.or.team[1].players[0].cts;
  assert.ok(foes.length > 1);
  // the 道 are not fought from the map
  assert.equal((await ask("2_29_1", { gi: 8, ci: 1 })).r, 2);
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

  // 超级道: five wins give a 超级之魂, which calls 雷克; caught with a 100% ball, the guard 11 is beaten
  let to = (await ask("2_11_1", {})).to;
  assert.deepEqual([to.wc, to.fi], [0, 3]);
  const first = await ask("2_11_2", { ci: 0, mi: 11 });
  assert.equal(first.br.or.team[1].players[0].cts.length, 5);
  for (let k = 1; k < 5; k++) to = (await ask("2_11_2", { ci: 0, mi: 11 })).to;
  assert.deepEqual([to.wc, to.fi], [0, 3]);
  assert.equal(amountOf(p, 4, 285), 1);
  assert.equal((await ask("2_11_3", { ci: 0 })).r, 2);
  assert.equal((await ask("2_11_4", {})).r, 1);
  assert.equal(amountOf(p, 4, 285), 0);
  await tb.item(3, 1);
  assert.equal((await ask("3_1_2", { id: 3, n: 1 }, 3)).r, 1);
  const c = await ask("2_11_3", { ci: 0 });
  assert.equal(c.br.win, 0);
  assert.equal(c.br["1cr"].cl[0].r, 545);
  info = await ask("2_29_0", {});
  assert.deepEqual(info.b, [11]);

  // each 道 answers its scene and its fights
  assert.equal((await ask("2_8_0", {})).r, 1);
  const ninja = await ask("2_8_1", { ci: 0 });
  assert.equal(ninja.br.or.team[1].players[0].cts.length, 5);
  assert.equal((await ask("2_9_0", {})).r, 1);
  assert.equal((await ask("2_9_1", { ci: 0 })).br.or.team[1].players[0].cts.length, 5);
  const fairy = (await ask("2_10_1", {})).to;
  assert.equal(fairy.ri.split(",").length, 5);
  assert.equal((await ask("2_10_0", {})).r, 1);
  const spirit = await ask("2_10_2", { ci: 0, pi: Number(fairy.ri.split(",")[0]) - 186 });
  assert.equal(spirit.to.fc, 1);
  const fairyBoss = await ask("2_10_2", { ci: 0, pi: 11 });
  assert.ok(fairyBoss.br.or.team[1].players[0].cts.length >= 4);
  assert.equal((await ask("2_15_1", {})).to.fc, 0);
  assert.equal((await ask("2_15_A", {})).r, 1);
  assert.equal((await ask("2_15_2", { ci: 0, fi: 6 })).to.fc, 1);
  assert.equal((await ask("2_15_2", { ci: 0, fi: 0 })).r, 1);
  const ghost = (await ask("2_16_1", {})).to;
  assert.equal(ghost.ri.split(",").length, 4);
  assert.equal((await ask("2_16_2", { ci: 0, fi: 0 })).r, 2);
  assert.equal((await ask("2_16_A", {})).r, 1);
  assert.equal((await ask("2_16_2", { ci: 0, fi: Number(ghost.ri.split(",")[0]) })).r, 1);
  assert.equal((await ask("2_16_2", { ci: 0, fi: 0 })).r, 1);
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
