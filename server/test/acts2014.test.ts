// Activities of the 2014 configuration written out in acts2014.ts (满级龙凤签到送), and the empty
// answers of the inferred shapes for the others (data/answers2014.json).
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { longfengDay } from "../src/game/sfs2014/acts2014.ts";
import { bagOf, makeToolbox } from "../src/game/sfs2014/battle.ts";
import { MONEY, amountOf } from "../src/game/sfs2014/materials.ts";
import { Up, clientPayload, encodeClientFrame } from "../src/game/sfs2014/protocol.ts";
import { SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../src/game/sfs2014/server.ts";

type Obj = Record<string, any>;

function setup(day: string) {
  const emu = new Emulator({ framing: SFS2014_FRAMING, codec: sfs2014Codec, clock: new GameClock(day), store: new MemoryStore(), recorder: new MemoryRecorder() });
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

test("满级龙凤签到送: its seven days, a sign-in a day, the 精灵 of the third day", async () => {
  assert.equal(longfengDay(new Date("2014-09-29T12:00:00+08:00")), -1);
  assert.equal(longfengDay(new Date("2014-09-30T00:10:00+08:00")), 0);
  assert.equal(longfengDay(new Date("2014-10-06T23:00:00+08:00")), 6);
  assert.equal(longfengDay(new Date("2014-10-07T01:00:00+08:00")), -1);
  const { s, sent, world } = setup("2014-10-01T10:00");
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const ask = async (cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xt(90, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  assert.deepEqual((await ask("90_157_1", {})).ao, { is: 0, sc: 0, hd: 0, hp: 0, id: 0, ip: 0 });
  const coins = amountOf(p, MONEY, 1);
  assert.equal((await ask("90_157_2", { ci: 5, pi: 0, index: 0 })).r, 1);
  assert.equal(amountOf(p, MONEY, 1), coins + 1000);
  // once a day
  assert.equal((await ask("90_157_2", { ci: 6, pi: 0, index: 0 })).r, 0);
  assert.deepEqual((await ask("90_157_1", {})).ao, { is: 1, sc: 1, hd: 0, hp: 0, id: 0, ip: 0 });
  // a missed day costs 30 钻石
  assert.equal((await ask("90_157_3", { ci: 7, pi: 1, index: 1 })).r, 32);
  makeToolbox(world).money(2, 100);
  assert.equal((await ask("90_157_3", { ci: 7, pi: 1, index: 1 })).r, 1);
  assert.equal(amountOf(p, MONEY, 2), 70);
  // the third: the 精灵 picked (浴火凤凰)
  const r = await ask("90_157_3", { ci: 8, pi: 1, index: 2 });
  assert.equal(r.r, 1);
  assert.ok(bagOf(p).some((x) => x.id === 1184));
  assert.equal((await ask("90_157_1", {})).ao.hp, 1);
});

test("1钻经验步步高: three chances a day, 10,000 experience for 1 钻石, the rounds, into a 精灵", async () => {
  const { s, sent, world } = setup("2014-10-01T10:00");
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  // a new player's first 精灵 (chosen in the newbie quest): 小爆
  await makeToolbox(world).give(1, 5);
  const ask = async (cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xt(90, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  assert.deepEqual((await ask("90_158_1", {})).ao, { exp: 0, rc: 3, times: [0, 0, 0, 0, 0] });
  assert.equal((await ask("90_158_2", {})).r, 32);
  makeToolbox(world).money(2, 100);
  assert.equal((await ask("90_158_2", {})).r, 1);
  assert.equal(amountOf(p, MONEY, 2), 99);
  const round = await ask("90_158_3", {});
  assert.equal(round.r, 1);
  assert.ok([1, 2, 3].includes(round.times));
  const info = (await ask("90_158_1", {})).ao;
  assert.equal(info.exp, 10000 * round.times);
  assert.equal(info.rc, 2);
  const pet = bagOf(p)[0];
  const lvl = pet.lvl;
  const r = await ask("90_158_4", { pi: pet.uid });
  assert.equal(r.r, 1);
  assert.ok(bagOf(p)[0].lvl > lvl);
  assert.equal(r.result.id, pet.uid);
  assert.equal((await ask("90_158_1", {})).ao.exp, 0);
});

test("an activity without rules gets the empty answer of its inferred shape", async () => {
  const { s, sent } = setup("2014-10-01T10:00");
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  sent.length = 0;
  // 圣灵系列精灵 (holyspiritpet)'s first request
  s.receive(xt(90, "90_142_1", {}));
  await wait();
  const m = exts(sent).find((x) => x._cmd === "90_142_1")!;
  assert.equal(m.r, 1);
  assert.equal(typeof m.info, "object");
});

test("TempActivityExtension (1005): the values of the scene scripts, actions counted, user variables", async () => {
  const { s, sent } = setup("2014-10-01T10:00");
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const ask = async (cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xt(1005, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  // getbingqibu: a once-off key and six counters of the day
  const info = await ask("1005_1", { ook: "156", tck: "527,526,525,524,522,523", ai: 11 });
  assert.deepEqual({ ...info, _cmd: undefined }, { _cmd: undefined, ai: 11, oov: 0, tcv: "0,0,0,0,0,0" });
  assert.equal((await ask("1005_2", { ai: 11, id: 523, ci: 3 })).r, 1);
  const again = await ask("1005_1", { ook: "523", tck: "527,523", ltk: "523", nook: "523,9", ai: 11 });
  assert.equal(again.oov, 1);
  assert.equal(again.tcv, "0,1");
  assert.equal(again.ltv, "1");
  assert.deepEqual(again.noov, [1, 0]);
  assert.equal((await ask("1005_3", { uvk: "a_11_6", uvv: "1-1" })).a_11_6, "1-1");
});

test("农场: a farm starts at level 1 of the client's table (5 experience)", async () => {
  const { s, sent, world } = setup("2014-10-01T10:00");
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  p.record.farm = { exp: 0, lands: [0, 1, 2, 3, 4, 5], next: 1, crops: [], planted: Array(16).fill(0) };
  sent.length = 0;
  s.receive(xt(42, "42_1", { m: "aoqi" }));
  await wait();
  assert.equal(exts(sent).find((m) => m._cmd === "42_1")!.g.exp, 5);
});

test("圣灵系列精灵, 卡之灵: the 精灵 for 28 钻石, then one gift of the wish", async () => {
  const { s, sent, world } = setup("2014-10-01T10:00");
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const ask = async (cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xt(90, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  assert.equal((await ask("90_159_0", {})).ao.sm, 0);
  const boss = (await ask("90_159_3", {})).bsi;
  assert.ok(boss >= 1 && boss <= 3);
  assert.equal((await ask("90_159_5", { ci: 3 })).r, 32);
  makeToolbox(world).money(2, 30);
  assert.equal((await ask("90_159_5", { ci: 3 })).r, 1);
  assert.ok(bagOf(p).some((x) => x.id === 1520));
  const coins = amountOf(p, MONEY, 1);
  assert.equal((await ask("90_159_6", { ci: 4, bsi: 0 })).r, 1);
  assert.equal(amountOf(p, MONEY, 1), coins + 2000);
  // once
  assert.equal((await ask("90_159_6", { ci: 5, bsi: 1 })).r, 0);
  assert.deepEqual((await ask("90_159_0", {})).ao.bs, 1);
});
