// 精灵副本 (petfb.ts): the levels open one after another, a level's fights, its reward, the day's
// fights and sweeps.
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { makeToolbox } from "../src/game/sfs2014/battle.ts";
import { DUNGEONS, dungeonLevel } from "../src/game/sfs2014/petfb.ts";
import { Up, clientPayload, encodeClientFrame } from "../src/game/sfs2014/protocol.ts";
import { SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../src/game/sfs2014/server.ts";

type Obj = Record<string, any>;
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

test("精灵副本: the table, the levels' order, a passed level's reward and sweeps", async () => {
  assert.equal(DUNGEONS.size, 24);
  assert.equal(DUNGEONS.get("2:1")!.name, "童年幻境1");
  assert.equal(dungeonLevel(DUNGEONS.get("2:1")!), 13);
  const emu = new Emulator({ framing: SFS2014_FRAMING, codec: sfs2014Codec, clock: new GameClock("2014-10-01T10:00"), store: new MemoryStore(), recorder: new MemoryRecorder() });
  const world = installSfs2014(emu);
  const sent: Uint8Array[] = [];
  const s = emu.attach({ send: (b) => sent.push(b), close: () => {}, remote: "test" }, 9339);
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const p = world.onlinePlayers()[0];
  const ask = async (ext: number, cmd: string, params: Obj) => {
    sent.length = 0;
    s.receive(xt(ext, cmd, params));
    await wait();
    return exts(sent).find((m) => m._cmd === cmd)!;
  };
  const info = (await ask(15, "15_1", {})).i;
  assert.equal(info.i, "");
  assert.equal(info.ft.length, 24);
  assert.deepEqual((await ask(95, "95_1_1", {})).info, []);
  // the second level is not open before the first is passed
  assert.equal((await ask(15, "15_2", { zi: 2, fi: 2, at: false })).res, -3);
  // a strong team passes the first level of 童年幻境
  const tb = makeToolbox(world);
  for (const id of [1184, 1178, 1178]) await tb.toFront((await tb.give(id, 100)).uid);
  assert.equal((await ask(15, "15_2", { zi: 2, fi: 1, at: false })).res, 1);
  let last: Obj = {};
  for (const t of [1, 2, 3]) {
    last = await ask(15, "15_3", { t, at: false, c: 9 });
    assert.equal(last.res, 1);
    assert.ok(last.br);
  }
  assert.equal(last.p, 1);
  assert.equal(last.prize, "4:5:1");
  assert.equal(last.s[2], 3);
  assert.match((await ask(15, "15_1", {})).i.i, /^2:1:3$/);
  // now the second level opens, and the first can be swept (two fights of the day are left)
  assert.equal((await ask(15, "15_2", { zi: 2, fi: 2, at: false })).res, 1);
  await ask(15, "15_4", {});
  const sweep = await ask(15, "15_7", { fr: 5, zi: 2, fi: 1, c: 10 });
  assert.equal(sweep.res, 1);
  assert.equal(sweep.g, "4:5:2");
  assert.equal((await ask(15, "15_2", { zi: 2, fi: 1, at: false })).res, -5);
  assert.ok(p);
});
