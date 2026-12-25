// 精灵副本 (FbExtension 15_*): the pet dungeons of 2012–2014, as the dungeon module asks for them
// (petfb/petfbservice, a later copy: FBPetClient, FBModel, BattleHelper, NewAutoFightPanel; the 2014
// module is lost). The dungeons are the client's table (data/petfb2014.json, tools/gen_petfb2014.py):
// six zones (1 蓝龙神庙, 2 童年幻境, 3 草原迷宫, 4 闪电遗迹, 5 镜花水月, 6 炽焰熔洞) of four levels, the
// fourth a boss's; a level opens once the one before it is passed.
//
//   15_1                     → {i: {i: "zone:level:score,…" (the levels passed), aft: sweeps used
//                              today, iaft / ift: sweeps / fights bought, ft: [the fights of each level
//                              today, 24]}}
//   15_2 {zi, fi, at, d}     entering level fi of zone zi → {res: 1} (res -3: not open yet; -5: its
//                              three fights of the day are used)
//   15_3 {t, at, c}          a fight of the level: its team t (FBPetDefine.fightId) → {res: 1, br,
//                              p: the level passed, prize, s: [attack, defence, score], passExp}
//   15_4                     leaving → {res: 1}
//   15_7 {fr, zi, fi, c}     sweeping a passed level fr times → {res: 1, passExp, g: prize}
//   15_9 {zi, fi}            one more fight of a level for 钻石 → {res: 1}
//   95_1_1                   the team dungeons' players → {info: []} (单机模式: none)
//
// RECONSTRUCTED: the 2014 server's rules are lost. The 精灵 of a level fight at a level from the
// battle power it recommends (the power ÷ 40, 5 to 100; the boss three more); a level passed gives
// its reward of the table ("4:5:1": item 5, 小经验果; the boss levels a 迷你 learning potion) and the
// experience of its 精灵 to the 精灵 that fought; the score is 3 when no fight was lost, 2 with one, 1
// else. Three fights of each level a day (FBPetConfig.EVERY_FB_FIGHT_TIMES), nine sweeps
// (AUTO_FIGHT_TIMES); one more fight costs 5 钻石.
import type { Session } from "../../core/emulator.ts";
import petfbData from "./data/petfb2014.json" with { type: "json" };
import { bagOf, expFor, fight, gainExp, petWire, sideOfPlayer, sceneOf } from "./battle.ts";
import type { PetSpec } from "./battle.ts";
import { MONEY, amountOf, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";
import { chinaDay } from "./tempacts.ts";

interface Dungeon {
  name: string;
  commend: number;
  zone: number;
  fb: number;
  boss: boolean;
  show: number;
  fights: { t: number; show: number; pets: number[] }[];
  bonus: string;
  team: boolean;
}

/** The single-player dungeons by "zone:level" (not the team ones, nor the training camp). */
export const DUNGEONS = new Map<string, Dungeon>(
  Object.values(petfbData as Record<string, Dungeon>)
    .filter((d) => !d.team && d.commend > 0 && d.fights.every((f) => f.pets.length))
    .map((d) => [`${d.zone}:${d.fb}`, d]),
);
const ZONES = 6;
const FIGHTS_A_DAY = 3;
const SWEEPS_A_DAY = 9;
const DIAMOND = 2;
const FIGHT_PRICE = 5;

interface FbRec {
  /** "zone:level" → the best score */
  passed: Record<string, number>;
  day: string;
  /** "zone:level" → the fights started today */
  fights: Record<string, number>;
  sweeps: number;
  bought: number;
  /** the level entered, its fights lost and the teams beaten */
  at?: { key: string; lost: number; beaten: number[] };
}

function fbOf(p: PlayerState, now: Date): FbRec {
  const r = ((p.record.petfb as FbRec | undefined) ??= { passed: {}, day: "", fights: {}, sweeps: 0, bought: 0 });
  const day = chinaDay(now);
  if (r.day !== day) Object.assign(r, { day, fights: {}, sweeps: 0, bought: 0 });
  return r;
}

/** The level the 精灵 of a dungeon fight at. */
export function dungeonLevel(d: Dungeon, boss = false): number {
  return Math.max(5, Math.min(100, Math.round(d.commend / 40))) + (boss ? 3 : 0);
}

function isOpen(r: FbRec, zone: number, fb: number): boolean {
  return fb === 1 || `${zone}:${fb - 1}` in r.passed;
}

/** The 15_1 answer's info. */
export function fbInfo(r: FbRec) {
  const ft: number[] = [];
  for (let z = 1; z <= ZONES; z++) for (let f = 1; f <= 4; f++) ft.push(r.fights[`${z}:${f}`] ?? 0);
  return {
    i: Object.entries(r.passed).map(([k, s]) => `${k}:${s}`).join(","),
    aft: r.sweeps, iaft: 0, ift: r.bought, ft,
  };
}

/** "type:id:count#…" to change lists. */
function prizeList(bonus: string): [number, number, number][] {
  return bonus.split("#").filter(Boolean).map((x) => x.split(":").map(Number) as [number, number, number]).filter((x) => x.length === 3 && x.every(Number.isFinite));
}

export function installPetFb(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 副本`);
  const keyOf = (q: Record<string, unknown>) => `${Number(q.zi) || 0}:${Number(q.fi) || 0}`;

  w.on("FbExtension.15_1", (s, p) => send(s, "15_1", { i: fbInfo(fbOf(p, w.now())) }));
  w.on("TeamExtension.95_1_1", (s) => send(s, "95_1_1", { info: [] }));

  w.on("FbExtension.15_2", async (s, p, params) => {
    const q = (params ?? {}) as Record<string, unknown>;
    const r = fbOf(p, w.now());
    const key = keyOf(q);
    const d = DUNGEONS.get(key);
    if (!d) return send(s, "15_2", { res: -2 });
    if (!isOpen(r, d.zone, d.fb)) return send(s, "15_2", { res: -3 });
    if ((r.fights[key] ?? 0) >= FIGHTS_A_DAY) return send(s, "15_2", { res: -5 });
    r.fights[key] = (r.fights[key] ?? 0) + 1;
    r.at = { key, lost: 0, beaten: [] };
    await w.save(p);
    send(s, "15_2", { res: 1 });
  });

  w.on("FbExtension.15_3", async (s, p, params) => {
    const q = (params ?? {}) as Record<string, unknown>;
    const r = fbOf(p, w.now());
    const at = r.at;
    const d = at && DUNGEONS.get(at.key);
    const team = d?.fights.find((f) => f.t === (Number(q.t) || 0));
    if (!at || !d || !team) return send(s, "15_3", { res: -2 });
    const lvl = dungeonLevel(d);
    const foe: PetSpec[] = team.pets.map((id) => ({ id, lvl: d.boss && id === d.show ? dungeonLevel(d, true) : lvl }));
    const me = sideOfPlayer(p);
    const { br, win } = fight(me, { name: d.name, nick: d.name, npc: true, pets: foe }, 1, sceneOf(p));
    const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
    const out: Record<string, unknown> = { res: 1, br };
    if (win === 0) {
      br["1er"] = gainExp(p, fought, expFor(foe));
      if (!at.beaten.includes(team.t)) at.beaten.push(team.t);
      if (d.fights.every((f) => at.beaten.includes(f.t))) {
        const score = at.lost === 0 ? 3 : at.lost === 1 ? 2 : 1;
        r.passed[at.key] = Math.max(r.passed[at.key] ?? 0, score);
        const prize = prizeList(d.bonus);
        if (prize.length) change(s, p, prize, Number(q.c) || 0);
        const gain = d.fights.reduce((n, f) => n + expFor(f.pets.map((id) => ({ id, lvl }))), 0);
        Object.assign(out, {
          p: 1, prize: d.bonus, s: [Math.max(10, 50 - at.lost * 15), Math.max(10, 45 - at.lost * 15), score],
          passExp: fought.map((id) => ({ id, ge: gain })),
        });
        r.at = undefined;
      }
    } else at.lost += 1;
    s.note(`副本: ${p.name} in ${d.name}, team ${team.t} (lv ${lvl}): ${win === 0 ? "won" : "lost"}`);
    send(s, "15_3", out);
    if (win === 0) s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
    await w.save(p);
  });

  w.on("FbExtension.15_4", async (s, p) => {
    fbOf(p, w.now()).at = undefined;
    await w.save(p);
    send(s, "15_4", { res: 1 });
  });

  w.on("FbExtension.15_7", async (s, p, params) => {
    const q = (params ?? {}) as Record<string, unknown>;
    const r = fbOf(p, w.now());
    const key = keyOf(q);
    const d = DUNGEONS.get(key);
    if (!d || !(key in r.passed)) return send(s, "15_7", { res: -3 });
    const times = Math.max(1, Math.min(Number(q.fr) || 1, SWEEPS_A_DAY - r.sweeps, FIGHTS_A_DAY - (r.fights[key] ?? 0)));
    if (times <= 0 || r.sweeps >= SWEEPS_A_DAY || (r.fights[key] ?? 0) >= FIGHTS_A_DAY) return send(s, "15_7", { res: -5 });
    r.sweeps += times;
    r.fights[key] = (r.fights[key] ?? 0) + times;
    const lvl = dungeonLevel(d);
    const gain = times * d.fights.reduce((n, f) => n + expFor(f.pets.map((id) => ({ id, lvl }))), 0);
    const fought = sideOfPlayer(p).pets.map((x) => x.uid ?? 0).filter(Boolean);
    gainExp(p, fought, gain);
    const prize = prizeList(d.bonus).map(([t, id, n]) => [t, id, n * times] as [number, number, number]);
    if (prize.length) change(s, p, prize, Number(q.c) || 0);
    send(s, "15_7", { res: 1, passExp: fought.map((id) => ({ id, ge: gain })), g: prize.map((x) => x.join(":")).join("#") });
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
    await w.save(p);
  });

  w.on("FbExtension.15_8", (s) => send(s, "15_8", { res: 1 }));

  w.on("FbExtension.15_9", async (s, p, params) => {
    const q = (params ?? {}) as Record<string, unknown>;
    const r = fbOf(p, w.now());
    const key = keyOf(q);
    if (!DUNGEONS.has(key)) return send(s, "15_9", { res: -2 });
    if (amountOf(p, MONEY, DIAMOND) < FIGHT_PRICE) return send(s, "15_9", { res: 32 });
    change(s, p, [[MONEY, DIAMOND, -FIGHT_PRICE]], 0);
    r.fights[key] = Math.max(0, (r.fights[key] ?? 0) - 1);
    r.bought += 1;
    await w.save(p);
    send(s, "15_9", { res: 1 });
  });
}
