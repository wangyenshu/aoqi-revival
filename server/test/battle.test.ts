// The battles the server fights (battle.ts): the result's shape that BattleResult.parseServerResponce
// reads, the hp changes adding up, a wild 精灵 of the 2014 configuration, the toolbox's bag.
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { MemoryStore } from "../src/core/store.ts";
import { fight, makeToolbox, petDef } from "../src/game/sfs2014/battle.ts";
import { Up, clientPayload, encodeClientFrame } from "../src/game/sfs2014/protocol.ts";
import { SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../src/game/sfs2014/server.ts";

type Obj = Record<string, any>;

test("a fight's result: teams, rounds, hp that adds up", () => {
  const { br, win } = fight(
    { name: "小诺", nick: "小诺", npc: false, pets: [{ id: 1, lvl: 20 }, { id: 10, lvl: 18 }] },
    { name: "对手", nick: "对手", npc: true, pets: [{ id: 25, lvl: 15 }] },
    1,
    "square",
    42,
  );
  const or = br.or as Obj;
  assert.equal(or.sn, "square");
  assert.equal(or.team.length, 2);
  const fighters: Obj[] = or.team.flatMap((t: Obj) => t.players[0].cts);
  assert.equal(fighters.length, 3);
  assert.equal(fighters[0].raceId, 1);
  assert.equal(fighters[0].faceId, 1);
  const hp = new Map(fighters.map((f) => [f.id, f.hp]));
  const fr = (br.fr as Obj[])[0];
  assert.deepEqual(fr.pr, { ml: [], dl: [] });
  assert.ok(fr.rl.length > 0);
  for (const r of fr.rl as Obj[]) {
    for (const t of r.trl as Obj[]) {
      assert.equal(t.isse, true); // SkillResult.effect: a target the skill does not reach is not played
      const d = t.tn.att_hps ? Number(t.tn.att_hps) : 0;
      hp.set(t.tci, hp.get(t.tci) + d);
      assert.equal(hp.get(t.tci), t.tn.ahp);
    }
  }
  const standing = (team: number) => fighters.filter((f) => (team === 0 ? f.id <= 2 : f.id > 2) && hp.get(f.id) > 0).length;
  if (standing(1) === 0) assert.equal(win, 0);
  if (standing(0) === 0) assert.equal(win, 1);
  assert.equal(br.win, win);
});

test("the same seed plays the same battle", () => {
  const a = { name: "a", nick: "a", npc: false, pets: [{ id: 3, lvl: 40 }] };
  const b = { name: "b", nick: "b", npc: true, pets: [{ id: 26, lvl: 40 }] };
  assert.deepEqual(fight(a, b, 1, "square", 7).br, fight(a, b, 1, "square", 7).br);
});

function setup() {
  const emu = new Emulator({ framing: SFS2014_FRAMING, codec: sfs2014Codec, clock: new GameClock(), store: new MemoryStore(), recorder: new MemoryRecorder() });
  const world = installSfs2014(emu);
  const sent: Uint8Array[] = [];
  const s = emu.attach({ send: (b) => sent.push(b), close: () => {}, remote: "test" }, 9339);
  return { s, sent, world };
}
const ext = (frame: Uint8Array) => amf3Decode(frame, 5).value as Obj;
const wait = () => new Promise((r) => setTimeout(r, 20));

test("a wild 精灵 of 风铃路口 (PJXExtension 2_3_0), with the toolbox's 精灵", async () => {
  const { s, sent, world } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const tb = makeToolbox(world);
  assert.ok(tb.pets().some((p) => p.id === 1 && p.name === "小爆"));
  await tb.give(3, 60);
  assert.deepEqual(tb.bag().map((p) => [p.id, p.lvl]), [[3, 60]]);
  assert.equal(petDef(10)?.name, "一叶兽");
  // windbellcrossing is scene 11 of the 2014 configuration; its fight 1 is 一叶兽 (10), level 5.
  s.receive(encodeClientFrame(1, clientPayload(1, Up.XtReq, -1).i16(2).utf("2_3_0").raw(amf3Encode({ sid: 11, cmid: 1 })).body()));
  await wait();
  const res = ext(sent[sent.length - 1]);
  assert.equal(res._cmd, "2_3_0");
  const teams = res.br.or.team;
  assert.equal(teams[0].players[0].cts[0].raceId, 3);
  assert.equal(teams[1].players[0].cts[0].raceId, 10);
  assert.equal(teams[1].players[0].cts[0].lvl, 5);
  assert.equal(res.br.win, 0);
  // The pet service's bag (2_1_10): the 工具箱's 精灵.
  s.receive(encodeClientFrame(2, clientPayload(1, Up.XtReq, -1).i16(2).utf("2_1_10").raw(amf3Encode({})).body()));
  await wait();
  const bag = ext(sent[sent.length - 1]);
  assert.equal(bag._cmd, "2_1_10");
  assert.deepEqual(bag.pl.map((x: Obj) => [x.r, x.lv]), [[3, 60]]);
  assert.equal(bag.pps[0], String(bag.pl[0].id));
});

test("a custom fight (2_3_99): the sandbox's two teams", async () => {
  const { s, sent } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小炎").utf("").body()));
  await wait();
  const ta = [{ id: 1, lvl: 10 }];
  const tb = [{ id: 137, lvl: 12 }, { id: 138, lvl: 12 }];
  s.receive(encodeClientFrame(1, clientPayload(1, Up.XtReq, -1).i16(2).utf("2_3_99").raw(amf3Encode({ ta, tb })).body()));
  await wait();
  const res = ext(sent[sent.length - 1]);
  assert.equal(res._cmd, "2_3_99");
  assert.deepEqual(res.br.or.team[1].players[0].cts.map((f: Obj) => f.raceId), [137, 138]);
  assert.equal(res.br.or.team[0].players[0].name, "小炎");
});
