// Battles (RECONSTRUCTED). The battles of 奥奇传说 are fought by the server: the client sends a
// request (PJXExtension 2_3_0 a wild 精灵, 2_3_99 a custom fight …) and gets the whole battle
// back ("br"), which the battle module (battle/battle, a later copy) plays: the teams ("or": teams,
// players, fighters on the 3×3 formation grid) and the flow ("fr": every action with its targets'
// hp and vigour changes). The 2014 server and its rules are lost; this one fights by simple rules
// in the same format (BattleResult.parseServerResponce and the classes it calls, rebuild/gen/core):
//
//   - a 精灵's numbers come from its level, job and rarity (the formulas are this project's);
//   - each round every 精灵 still standing acts once, fastest first: its normal skill on the
//     enemy in front (the lowest cell of the enemy grid still standing), or its unique skill when
//     its vigour is full (100, gained by attacking and being hit), twice as strong;
//   - 5% of attacks miss, 10% are critical (1.5×); the battle ends when a side has none standing,
//     or after 30 rounds (then the side with the larger share of hp left wins).
//
// The 精灵 are those of server/src/game/sfs2014/data/pets2014.json (tools/gen_pets2014.py: the
// pet dictionary's 精灵 whose battle figure is a 2014 file).

import { setFriendFavour } from "./npcbuddy.ts";
import type { Session } from "../../core/emulator.ts";
import { setVip, vipOf } from "./vip.ts";
import pets2014 from "./data/pets2014.json" with { type: "json" };
import wild2014 from "./data/wild2014.json" with { type: "json" };
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";
import { questEvent } from "./tasks.ts";
import { CLOTHES, ITEM, JIN_BI, MONEY, amountOf, change, ownedOf } from "./materials.ts";

export interface PetDef {
  id: number;
  name: string;
  face: number;
  attr: string;
  job: string;
  rare: number;
  nskill: number;
  uskill: number;
  maxLvl: number;
  /** The evolution line, "level-精灵#…" (小爆: "0-1#20-2#50-3"). */
  evo?: string;
}

const PETS = new Map<number, PetDef>((pets2014 as PetDef[]).map((p) => [p.id, p]));

export function petDef(id: number): PetDef | undefined {
  return PETS.get(id);
}

export function allPets(): PetDef[] {
  return [...PETS.values()];
}

/** One 精灵 of a side: its number and level (and, for the player's, its own id). */
export interface PetSpec {
  id: number;
  lvl: number;
  uid?: number;
  /** its cell of the 3×3 grid (0–8 row by row), else its place in the list */
  cell?: number;
}

export interface SideSpec {
  /** The player's name (the user name for the player's side) and the name shown. */
  name: string;
  nick: string;
  npc: boolean;
  pets: PetSpec[];
}

interface Fighter {
  def: PetDef;
  fid: number;
  team: number;
  player: string;
  cell: number;
  lvl: number;
  hp: number;
  maxHp: number;
  atk: number;
  dfn: number;
  spd: number;
  vig: number;
}

const MAX_VIGOUR = 100;
const MAX_ROUNDS = 30;

// job (the dictionary's first job number) → [hp, attack, defence, speed] factors
const JOB: Record<string, [number, number, number, number]> = {
  "1": [1.0, 1.25, 0.9, 1.05],
  "2": [1.35, 0.85, 1.35, 0.85],
  "3": [0.9, 1.15, 0.85, 1.3],
  "4": [1.1, 0.95, 1.05, 1.0],
  "5": [0.95, 1.2, 0.9, 1.1],
  "6": [1.1, 1.05, 1.05, 0.95],
};

function makeFighter(spec: PetSpec, team: number, player: string, cell: number, fid: number, rnd: () => number): Fighter | null {
  const def = PETS.get(spec.id);
  if (!def) return null;
  const lvl = Math.max(1, Math.min(def.maxLvl || 100, Math.floor(spec.lvl || 1)));
  const [fh, fa, fd, fs] = JOB[String(def.job).split(/[-,]/)[0]] ?? [1, 1, 1, 1];
  const rare = 1 + Math.max(0, (def.rare || 1) - 1) * 0.08;
  const maxHp = Math.round((120 + lvl * 28) * fh * rare);
  return {
    def, fid, team, player, cell, lvl, maxHp, hp: maxHp,
    atk: Math.round((22 + lvl * 5.2) * fa * rare),
    dfn: Math.round((12 + lvl * 2.6) * fd * rare),
    spd: Math.round((30 + lvl * 1.5) * fs * rare + rnd() * 10),
    vig: 0,
  };
}

/** A seeded random number generator (one battle plays the same way again). */
function rng(seed: number): () => number {
  let s = seed >>> 0 || 1;
  return () => {
    s ^= s << 13; s >>>= 0;
    s ^= s >>> 17;
    s ^= s << 5; s >>>= 0;
    return s / 4294967296;
  };
}

function fighterInfo(f: Fighter): Record<string, unknown> {
  return {
    id: f.fid,
    name: f.def.name,
    raceId: f.def.id,
    faceId: f.def.face,
    lvl: f.lvl,
    hp: f.hp,
    maxHp: f.maxHp,
    vigour: f.vig,
    ics: false,
    ias: false,
    ibs: false,
    nskill: f.def.nskill,
    uskills: f.def.uskill,
    suskill: 0,
    attr: f.def.attr,
    x: f.cell % 3,
    y: Math.floor(f.cell / 3),
    bfs: "",
  };
}

/**
 * Fights side a (team 0) against side b (team 1); answers the battle result the client plays and
 * the winner (0 or 1). battleType: mmo.interfaces.battle.consts.BattleType (100 a wild 精灵).
 */
export function fight(a: SideSpec, b: SideSpec, battleType: number, scene: string, seed = Date.now()): { br: Record<string, unknown>; win: number } {
  const rnd = rng(seed);
  const sides = [a, b];
  const teams: Fighter[][] = [[], []];
  let fid = 1;
  sides.forEach((side, t) => {
    side.pets.slice(0, 9).forEach((spec, i) => {
      const f = makeFighter(spec, t, side.name, spec.cell ?? i, fid, rnd);
      if (f) {
        teams[t].push(f);
        fid++;
      }
    });
  });
  if (!teams[0].length || !teams[1].length) throw new Error("a side has no 精灵 the server knows");
  const all = [...teams[0], ...teams[1]];
  const rounds: Record<string, unknown>[] = [];
  const alive = (t: number) => teams[t].filter((f) => f.hp > 0);
  let csn = 0;
  for (let round = 1; round <= MAX_ROUNDS && alive(0).length && alive(1).length; round++) {
    const order = all.filter((f) => f.hp > 0).sort((x, y) => y.spd - x.spd || x.fid - y.fid);
    for (const src of order) {
      if (src.hp <= 0) continue;
      const foes = alive(1 - src.team);
      if (!foes.length) break;
      const tgt = foes.sort((x, y) => x.cell - y.cell)[0];
      const unique = src.vig >= MAX_VIGOUR;
      const hit = unique || rnd() >= 0.05;
      const crit = hit && rnd() < 0.1;
      let dmg = 0;
      if (hit) {
        const base = Math.max(1, src.atk * (0.95 + rnd() * 0.1) - tgt.dfn * 0.5);
        dmg = Math.max(1, Math.round(base * (unique ? 2 : 1) * (crit ? 1.5 : 1)));
        dmg = Math.min(dmg, tgt.hp);
      }
      const srcVig = unique ? -src.vig : Math.min(25, MAX_VIGOUR - src.vig);
      src.vig += srcVig;
      const tgtVig = hit && tgt.hp - dmg > 0 ? Math.min(15, MAX_VIGOUR - tgt.vig) : 0;
      tgt.hp -= dmg;
      tgt.vig += tgtVig;
      csn++;
      rounds.push({
        cti: src.team,
        cpn: src.player,
        cci: src.fid,
        si: unique ? src.def.uskill : src.def.nskill,
        ses: 1,
        isor: false,
        cn: { att_hps: "", att_vgs: srcVig ? String(srcVig) : "", ahp: src.hp, avg: src.vig },
        trl: [{
          tti: tgt.team,
          tpn: tgt.player,
          tci: tgt.fid,
          ishit: hit,
          iscr: crit,
          isbl: false,
          // issb: a counter-attack; isse: the skill reaches the target (SkillResult.effect: a
          // target it does not reach is not played).
          issb: false,
          isse: true,
          isIm: false,
          tn: { att_hps: hit ? String(-dmg) : "", att_vgs: tgtVig ? String(tgtVig) : "", ahp: tgt.hp, avg: tgt.vig },
        }],
        prl: [],
        csn,
        pr: round,
      });
    }
  }
  let win: number;
  if (!alive(1).length) win = 0;
  else if (!alive(0).length) win = 1;
  else {
    const share = (t: number) => teams[t].reduce((s, f) => s + f.hp, 0) / teams[t].reduce((s, f) => s + f.maxHp, 0);
    win = share(0) >= share(1) ? 0 : 1;
  }
  // The teams as they were before the first round.
  for (const f of all) {
    f.hp = f.maxHp;
    f.vig = 0;
  }
  const player = (side: SideSpec, t: number) => ({
    id: t + 1,
    name: side.name,
    rn: side.nick,
    fp: teams[t].reduce((s, f) => s + f.atk + f.dfn + Math.round(f.maxHp / 10), 0),
    sp: 0,
    fm: 1,
    fl: 1,
    type: side.npc ? 1 : 0,
    x: 0,
    y: 0,
    hs: 0,
    cts: teams[t].map(fighterInfo),
  });
  const bi = String(seed);
  const br: Record<string, unknown> = {
    or: { sn: scene, team: [{ id: 0, players: [player(a, 0)] }, { id: 1, players: [player(b, 1)] }] },
    fr: [{ pan: a.name, pbn: b.name, bfn: 0, isf: true, pr: { ml: [], dl: [] }, rl: rounds }],
    win,
    bi,
    "1bt": battleType,
    abs: "",
    nn: a.nick,
    un: a.name,
  };
  return { br, win };
}

// ───────────────────────── the server's side ─────────────────────────


/** One 精灵 the player has (the record's "pets"; the toolbox gives them). */
export interface OwnedPet {
  uid: number;
  id: number;
  lvl: number;
  /** Experience into the current level. */
  exp?: number;
  /** In the warehouse (仓库) rather than the bag. */
  wh?: boolean;
}

/** The bag: the first six 精灵 not in the warehouse; the rest are the warehouse. */
export function bagAndWarehouse(p: PlayerState): { bag: OwnedPet[]; rest: OwnedPet[] } {
  const all = bagOf(p).filter((x) => PETS.has(x.id));
  const bag = all.filter((x) => !x.wh).slice(0, 6);
  return { bag, rest: all.filter((x) => !bag.includes(x)) };
}

/** Where a 精灵 the player gets goes: the bag while it has room, else the warehouse. */
function placeNew(p: PlayerState, pet: OwnedPet): void {
  if (bagAndWarehouse(p).bag.length >= 6) pet.wh = true;
  bagOf(p).push(pet);
}

const WILD = wild2014 as unknown as Record<string, { scene: string; fights: Record<string, [number, number]> }>;
/** With no 精灵 on the formation, this many of the bag's first 精灵 fight. */
export const TEAM_SIZE = 3;
/** A new player's 精灵 (the starting 精灵 of 2014: 小爆, the fire dragon, in the client's story). */
const STARTER: PetSpec = { id: 1, lvl: 5 };

/** A formation learned (the 2014 战术): its number, level and the 3×3 grid's 精灵 ("uid#0#…"). */
interface FormationRec {
  id: number;
  lv: number;
  ps: string;
}
interface Formations {
  cfid: number;
  list: FormationRec[];
}
/** The formations' levels (阵型升级): learned at level 1, up to 10; a level-up's 金币. */
export const FORMATION_MAX_LEVEL = 10;
export function formationLevelUpCost(level: number): number {
  return 1000 * level;
}
/** 阵型学习 (the formation service's StudyAndChallengePanel, FormationStudy in 战术空间, 大地空间 and
 *  天空空间): the quests of the eight formations and the formation each teaches when it ends (by the
 *  quest's name: 学习阵型【物防阵】 …), and the quest opponents of their study and challenge fights. */
export const FORMATION_QUESTS: Record<string, number> = { 7: 1, 8: 3, 9: 2, 98: 4, 288: 5, 291: 8, 421: 6, 578: 7 };
const FORMATION_STUDY_FIGHTS = [0, 9, 8, 38, 70, 72, 91, 95];
const FORMATION_CHALLENGE_FIGHTS = [10, 12, 11, 39, 71, 73, 92, 96];
/** A formation learned (a quest's end): added at level 1 and told to the client (2_2_1). */
export function learnFormation(s: Session, p: PlayerState, id: number): boolean {
  const f = formationsOf(p);
  if (f.list.some((x) => x.id === id)) return false;
  const cur = f.list.find((x) => x.id === f.cfid);
  const rec = { id, lv: 1, ps: placeOn(id, cur ? cur.ps.split("#").map(Number).filter((x) => x > 0) : bagOf(p).map((x) => x.uid)) };
  f.list.push(rec);
  s.note(`formation: ${p.name} learns formation ${id}`);
  s.sendBytes(S.ext({ _cmd: "2_2_1", fs: { ...formationRow(rec), hr: false } }), "2_2_1 new formation");
  return true;
}
/** 智慧阵 and 奇迹阵, opened with 金币 from their panels (2_2_18), and the price. */
export const OPENED_FORMATIONS = [10, 11];
export const FORMATION_OPEN_COST = 20000;
/** The open cells of the 2014 formations (FormationImageConfig, cells 0–8 row by row). */
const FORMATION_CELLS: Record<number, number[]> = {
  1: [1, 3, 4, 5, 7], 2: [0, 3, 4, 7, 8], 3: [0, 2, 3, 5, 7], 4: [0, 1, 2, 4, 7], 5: [1, 2, 3, 5, 6], 6: [1, 3, 5, 6, 8],
  7: [0, 2, 4, 6, 8], 8: [0, 3, 4, 5, 8], 9: [0, 1, 2, 3, 4, 5, 6, 7, 8], 10: [2, 3, 4, 6, 8], 11: [2, 3, 5, 6, 7],
};
/** The 精灵 (their uids) on a formation's open cells, the middle ones first; at most five. */
function placeOn(id: number, uids: number[]): string {
  const cells = [...(FORMATION_CELLS[id] ?? FORMATION_CELLS[1])].sort((a, b) => Math.abs(a - 4) - Math.abs(b - 4) || a - b);
  const grid = Array(9).fill(0);
  uids.slice(0, 5).forEach((u, i) => {
    if (i < cells.length) grid[cells[i]] = u;
  });
  return grid.join("#");
}
function normalPs(ps: string): string {
  const v = String(ps).split("#").map((x) => Math.max(0, Number(x) || 0));
  while (v.length < 9) v.push(0);
  return v.slice(0, 9).join("#");
}
function formationRow(x: FormationRec) {
  return { id: x.id, lv: x.lv, ps: x.ps, ct: 0, hs: 0, hr: false, pcs: 0, tsd: "", p: 0, n: "" };
}
/**
 * Puts a 精灵 on the current formation, first of its 精灵 (the toolbox's 出战): at the formation's
 * first open cell, the one there going to a free open cell, or off the formation when none is free.
 * Told to the client at its next login (the formations come with 2_2_1).
 */
function putOnFormation(p: PlayerState, uid: number): void {
  const f = formationsOf(p);
  const cur = f.list.find((x) => x.id === f.cfid) ?? f.list[0];
  if (!cur) return;
  const grid = normalPs(cur.ps).split("#").map(Number).map((u) => (u === uid ? 0 : u));
  const open = [...(FORMATION_CELLS[cur.id] ?? FORMATION_CELLS[1])].sort((a, b) => a - b);
  const first = open[0];
  const moved = grid[first];
  grid[first] = uid;
  if (moved > 0) {
    const free = open.find((c) => grid[c] === 0);
    if (free !== undefined) grid[free] = moved;
  }
  cur.ps = grid.join("#");
}
export function formationsOf(p: PlayerState): Formations {
  const f = p.record.formations as Formations | undefined;
  if (f && Array.isArray(f.list) && f.list.length) return f;
  const made = { cfid: 1, list: [{ id: 1, lv: 1, ps: placeOn(1, bagOf(p).map((x) => x.uid)) }] };
  p.record.formations = made;
  return made;
}

/** The player's 精灵; a new player starts with the starting 精灵 in the bag. */
export function bagOf(p: PlayerState): OwnedPet[] {
  if (!Array.isArray(p.record.pets)) p.record.pets = p.record.starterGiven ? [] : [{ uid: 1, id: STARTER.id, lvl: STARTER.lvl }];
  p.record.starterGiven = true;
  return p.record.pets as OwnedPet[];
}

/**
 * The player's side: the 精灵 on the current formation (战术), at their cells, as the 2014 game
 * fought (the bag's 出阵 marks them); with none placed, the first ones of the bag.
 */
export function sideOfPlayer(p: PlayerState): SideSpec {
  const { bag } = bagAndWarehouse(p);
  const f = formationsOf(p);
  const cur = f.list.find((x) => x.id === f.cfid) ?? f.list[0];
  const byUid = new Map(bag.map((x) => [x.uid, x]));
  const placed: PetSpec[] = [];
  if (cur) {
    normalPs(cur.ps).split("#").forEach((u, cell) => {
      const pet = byUid.get(Number(u));
      if (pet && PETS.has(pet.id)) placed.push({ id: pet.id, lvl: pet.lvl, uid: pet.uid, cell });
    });
  }
  const pets = placed.length ? placed : bag.length ? bag.slice(0, TEAM_SIZE).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) : [STARTER];
  return { name: p.name, nick: p.name, npc: false, pets };
}

/** A side given by the page (the sandbox): a list of {id, lvl}, or nothing for the player's own team. */
function sideOf(spec: unknown, p: PlayerState, fallbackName: string): SideSpec {
  if (!Array.isArray(spec) || !spec.length) return sideOfPlayer(p);
  const pets = spec
    .map((x) => (typeof x === "object" && x ? { id: Number((x as PetSpec).id), lvl: Number((x as PetSpec).lvl) || 1 } : { id: Number(x), lvl: 1 }))
    .filter((x) => PETS.has(x.id))
    .slice(0, 9);
  if (!pets.length) return sideOfPlayer(p);
  return { name: fallbackName, nick: fallbackName, npc: true, pets };
}

export function sceneOf(p: PlayerState): string {
  return p.room?.name ?? "square";
}

/**
 * The newbie quest's fights (taskext/task1 of this game: the 2012 quest, REBUILT). 101 the catching
 * lesson in the 精灵中心: a 小土猪 (28) at level 2, caught when beaten (the walkthrough of 2012 shows
 * the ball thrown there), for one 初级精灵球 (item 1) if the player has one. 102 格兰特's practice
 * after the 战术 lesson: two weak 精灵 of 2012 (蟹小星, 小豌豆) at level 2. RECONSTRUCTED: the line-ups.
 */
const NEWBIE_FIGHTS: Record<number, { foes: PetSpec[]; catches?: boolean }> = {
  101: { foes: [{ id: 28, lvl: 2 }], catches: true },
  102: { foes: [{ id: 13, lvl: 2 }, { id: 16, lvl: 2 }] },
};
const BALL = 1;

export function installBattles(w: World): void {
  // A wild 精灵 of the scene (BattleService.fightWithWildPet: sid the scene's number in the 2014
  // configuration, cmid the wild 精灵's fight number, wpconfig): mi/mn an item won (none).
  w.on("PJXExtension.2_3_0", async (s, p, params) => {
    const q = (params ?? {}) as { sid?: number; cmid?: number };
    const wf = WILD[String(q.sid)]?.fights[String(q.cmid)];
    if (!wf || !PETS.has(wf[0])) {
      s.note(`battle: no wild 精灵 ${q.cmid} in scene ${q.sid}`);
      s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br: { "2r": "没有这个野生精灵" } }), "2_3_0 none");
      return;
    }
    const def = PETS.get(wf[0])!;
    const me = sideOfPlayer(p);
    const wild = { id: wf[0], lvl: wf[1] };
    const { br, win } = fight(me, { name: def.name, nick: def.name, npc: true, pets: [wild] }, 100, sceneOf(p));
    s.note(`battle: ${p.name} against the wild ${def.name} (lv ${wf[1]}): ${win === 0 ? "won" : "lost"}`);
    const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
    let changed = false;
    if (win === 0) {
      br["1er"] = gainExp(p, fought, expFor([wild]));
      const caught = tryCatch(p, String(br.bi), wild);
      if (caught) br["1cr"] = caught;
      questEvent(w, s, p, "beat", wild.id);
      changed = true;
    }
    s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br }), "2_3_0 battle");
    if (changed) {
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid) && PETS.has(x.id)).map(petWire) }), "2_1_0 experience");
      await w.save(p);
    }
  });
  // A quest's opponent (BattleService.fightTaskMonster: tmid its number, fp the place). RECONSTRUCTED:
  // the opponents' line-ups were the 2014 server's; here each number is a team of three 精灵 of
  // 2014 chosen by the number, at the level of the player's strongest 精灵, but for the newbie
  // quest's own fights (NEWBIE_FIGHTS).
  w.on("PJXExtension.2_3_2", async (s, p, params) => {
    const q = (params ?? {}) as { tmid?: unknown };
    const tmid = Number(q.tmid) || 0;
    const me = sideOfPlayer(p);
    const newbie = NEWBIE_FIGHTS[tmid];
    // 阵型学习's fights (the formation service's StudyAndChallengePanel: the study fight with the
    // 九宫精灵's team, then its challenge): weaker than the player's best, by the formation's order
    // (RECONSTRUCTED: the panel asks a power of 400–2000 for the study and 1800–6000 for the challenge).
    const study = FORMATION_STUDY_FIGHTS.indexOf(tmid);
    const challenge = FORMATION_CHALLENGE_FIGHTS.indexOf(tmid);
    const lvl = study >= 0 ? 8 + 4 * study : challenge >= 0 ? 20 + 8 * challenge : Math.max(...me.pets.map((x) => x.lvl), 5);
    const pool = allPets().filter((x) => (x.rare || 1) <= 2);
    const foe = newbie ? newbie.foes.map((x) => ({ ...x })) : Array.from({ length: 3 }, (_, i) => ({ id: pool[(tmid * 7 + i * 131) % pool.length].id, lvl }));
    const foeName = newbie?.catches ? PETS.get(foe[0].id)?.name ?? "野生精灵" : "任务对手";
    const { br, win } = fight(me, { name: foeName, nick: foeName, npc: true, pets: foe }, 2, sceneOf(p));
    s.note(`battle: ${p.name} against quest opponent ${tmid}: ${win === 0 ? "won" : "lost"}`);
    if (win === 0) {
      const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
      br["1er"] = gainExp(p, fought, expFor(foe));
      if (newbie?.catches) {
        const caught = tryCatch(p, String(br.bi), foe[0], () => 0);
        if (caught) br["1cr"] = caught;
        if (amountOf(p, ITEM, BALL) > 0) change(s, p, [[ITEM, BALL, -1]]);
      }
      questEvent(w, s, p, "task", tmid);
      s.sendBytes(S.ext({ _cmd: "2_3_2", br }), "2_3_2 battle");
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid) && PETS.has(x.id)).map(petWire) }), "2_1_0 experience");
      await w.save(p);
    } else s.sendBytes(S.ext({ _cmd: "2_3_2", br }), "2_3_2 battle");
  });
  // A custom fight (BattleService.customFight(ta, tb)): the sandbox's. Each side a list of
  // {id, lvl} (精灵 numbers of the 2014 pet dictionary), or none for the player's team.
  w.on("PJXExtension.2_3_99", (s, p, params) => {
    const q = (params ?? {}) as { ta?: unknown; tb?: unknown };
    const a = sideOf(q.ta, p, p.name);
    a.name = p.name;
    a.nick = p.name;
    a.npc = false;
    const b = sideOf(q.tb, p, "对手");
    if (b.name === p.name) {
      b.name = "对手";
      b.nick = "对手";
      b.npc = true;
    }
    const { br, win } = fight(a, b, 1, sceneOf(p));
    s.note(`battle: sandbox ${a.pets.map((x) => x.id).join(",")} against ${b.pets.map((x) => x.id).join(",")}: ${win === 0 ? "won" : "lost"}`);
    s.sendBytes(S.ext({ _cmd: "2_3_99", br }), "2_3_99 battle");
  });
  // The player's 精灵 (PetDataService, PetClient.cmdLoadPetPackList: DataEventHandler and
  // PetBriefInfo/PetBuild.parseInfo read it): ppc the bag's size, pps the 精灵 ids of the bag, the
  // warehouse and the third list ("id#id"), pl the 精灵 (id, n name, r race, fr face, g gender,
  // lv, ce/ne experience, chp hp, us unique skill …), plo, fpid the 精灵 that follows: the bag the
  // 工具箱 gave (the first six).
  w.on("PJXExtension.2_1_10", (s, p) => {
    s.sendBytes(S.ext({ _cmd: "2_1_10", ...bagMessage(p) }), "2_1_10");
  });
  // 战术 (FormationService, FormationData.setFormationInfos): fis.cfid the formation in use, fis.fl
  // those learned (id, lv, ps the 3×3 grid's 精灵 ids "a#b#…", p the plan …), cbi the battle items,
  // utp, tag (0: the later V3 panel), bl the team buffs. A new player has learned 格挡阵 (1).
  w.on("PJXExtension.2_2_10", (s, p) => sendFormations(s, p));
  // The 精灵 placed on formations (FormationData.onChangeFormPositionSeq: ids, plans, pss).
  w.on("PJXExtension.2_2_14", async (s, p, params) => {
    const q = (params ?? {}) as { ids?: number[]; pss?: string[] };
    const f = formationsOf(p);
    const changed: FormationRec[] = [];
    (q.ids ?? []).forEach((id, i) => {
      const rec = f.list.find((x) => x.id === Number(id));
      if (rec && typeof q.pss?.[i] === "string") {
        rec.ps = normalPs(q.pss[i]);
        changed.push(rec);
      }
    });
    await w.save(p);
    s.sendBytes(S.ext({ _cmd: "2_2_14", r: 1, fl: changed.map((x) => ({ ...formationRow(x), hf: false, addpi: 0 })) }), "2_2_14");
  });
  // The formation in use (FormationData.changeFormation: id, p).
  w.on("PJXExtension.2_2_11", async (s, p, params) => {
    const q = (params ?? {}) as { id?: number; p?: number };
    const f = formationsOf(p);
    const ok = f.list.some((x) => x.id === Number(q.id));
    if (ok) f.cfid = Number(q.id);
    await w.save(p);
    s.sendBytes(S.ext({ _cmd: "2_2_11", r: ok ? 1 : 0, id: f.cfid, p: 0 }), "2_2_11");
  });
  // A formation learned (FormationData.onLearnNewFormation: r, id, lv, ps, hs, pcs): the 2014
  // formations 1–11 (FormationImageConfig), at level 1, with the 精灵 of the one in use.
  w.on("PJXExtension.2_2_12", async (s, p, params) => {
    const id = Number((params as { id?: number })?.id);
    const f = formationsOf(p);
    if (!(id >= 1 && id <= 11) || f.list.some((x) => x.id === id)) return void s.sendBytes(S.ext({ _cmd: "2_2_12", r: 0 }), "2_2_12");
    const cur = f.list.find((x) => x.id === f.cfid);
    const rec = { id, lv: 1, ps: placeOn(id, cur ? cur.ps.split("#").map(Number).filter((x) => x > 0) : bagOf(p).map((x) => x.uid)) };
    f.list.push(rec);
    await w.save(p);
    s.sendBytes(S.ext({ _cmd: "2_2_12", r: 1, id, lv: 1, ps: rec.ps, hs: 0, pcs: 0 }), "2_2_12");
  });
  // 阵型升级 (FormationData.levelUpFormation: id → r, id, lv, ps "grid$…", ct the cool-down's end;
  // r 14 not enough 金币). RECONSTRUCTED: the 2014 costs are lost; the client's FormationDefine
  // (patched, tools/data/core-patches.json) asks 1000 金币 for each level the formation has, up to 10.
  w.on("PJXExtension.2_2_13", async (s, p, params) => {
    const id = Number((params as { id?: number })?.id);
    const f = formationsOf(p);
    const rec = f.list.find((x) => x.id === id);
    if (!rec || rec.lv >= FORMATION_MAX_LEVEL) return void s.sendBytes(S.ext({ _cmd: "2_2_13", r: 0 }), "2_2_13");
    const cost = formationLevelUpCost(rec.lv);
    if (amountOf(p, MONEY, JIN_BI) < cost) return void s.sendBytes(S.ext({ _cmd: "2_2_13", r: 14 }), "2_2_13");
    change(s, p, [[MONEY, JIN_BI, -cost]]);
    rec.lv += 1;
    await w.save(p);
    s.note(`formation: ${p.name} levels formation ${id} up to ${rec.lv} for ${cost} 金币`);
    s.sendBytes(S.ext({ _cmd: "2_2_13", r: 1, id, lv: rec.lv, ps: rec.ps + "$", ct: 0 }), "2_2_13");
  });
  // 开启阵型 (FormationData.upgradeFormation → 2_2_18 {id}): the panels of 智慧阵 and 奇迹阵 (the two
  // formations of FormationAdvancedConfig.NEW_FORMATION_IDS, "未开启" in the 战术 list) open them for
  // 20000 金币 (the 智慧阵 panel's own price; 奇迹阵's RECONSTRUCTED as the same). The new formation is
  // told first (2_2_1 fs: the client adds it, FormationData.onFormationChanged), then the answer
  // (r, id, lv, ps, ct; r 14 not enough 金币). The others are made 高阶 already (the client's class),
  // so their 升阶 is refused.
  w.on("PJXExtension.2_2_18", async (s, p, params) => {
    const id = Number((params as { id?: number })?.id);
    const f = formationsOf(p);
    if (!OPENED_FORMATIONS.includes(id) || f.list.some((x) => x.id === id)) return void s.sendBytes(S.ext({ _cmd: "2_2_18", r: 0 }), "2_2_18");
    if (amountOf(p, MONEY, JIN_BI) < FORMATION_OPEN_COST) return void s.sendBytes(S.ext({ _cmd: "2_2_18", r: 14 }), "2_2_18");
    change(s, p, [[MONEY, JIN_BI, -FORMATION_OPEN_COST]]);
    const cur = f.list.find((x) => x.id === f.cfid);
    const rec = { id, lv: 1, ps: placeOn(id, cur ? cur.ps.split("#").map(Number).filter((x) => x > 0) : bagOf(p).map((x) => x.uid)) };
    f.list.push(rec);
    await w.save(p);
    s.note(`formation: ${p.name} opens formation ${id} for ${FORMATION_OPEN_COST} 金币`);
    s.sendBytes(S.ext({ _cmd: "2_2_1", fs: { ...formationRow(rec), hr: false } }), "2_2_1 new formation");
    s.sendBytes(S.ext({ _cmd: "2_2_18", r: 1, id, lv: rec.lv, ps: rec.ps + "$", ct: 0 }), "2_2_18");
  });
  // The 精灵 the player keeps of those caught (BattleClient.notifyCatchRusult {bid, c: "ids"}):
  // they join the bag (the warehouse past six), and the client is sent the new bag (2_1_2).
  w.on("PJXExtension.2_1_13", async (s, p, params) => {
    const q = (params ?? {}) as { bid?: unknown; c?: unknown };
    const pending = p.record.caught as { bid: string; pets: { id: number; r: number; lv: number }[] } | undefined;
    const picked = String(q.c ?? "").split(",").filter(Boolean).map(Number);
    let r = 1;
    if (pending && String(pending.bid) === String(q.bid)) {
      const bag = bagOf(p);
      for (const c of pending.pets.filter((x) => picked.includes(x.id))) {
        const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
        placeNew(p, { uid, id: c.r, lvl: c.lv, exp: 0 });
        s.note(`catch: ${p.name} keeps ${PETS.get(c.r)?.name ?? c.r} (lv ${c.lv})`);
      }
      delete p.record.caught;
      await w.save(p);
      if (picked.length) s.sendBytes(S.ext({ _cmd: "2_1_2", ...bagMessage(p) }), "2_1_2 bag");
    } else if (picked.length) r = 0;
    s.sendBytes(S.ext({ _cmd: "2_1_13", r }), "2_1_13");
  });
}

// ───────────────────────── growing: experience, levels, evolution, catching ─────────────────────────
// RECONSTRUCTED: the 2014 server's numbers are lost. A won battle gives each of the player's 精灵
// that fought experience by the beaten 精灵's levels; a level takes expToNext(level); a 精灵 whose
// evolution line (the pet dictionary's, "level-精灵#…") reaches its new level becomes the next
// 精灵 of the line. A beaten wild 精灵 is caught with a chance by its rarity (half for the commonest),
// and the player picks which of those caught to keep (the battle's catch panel).

/** Experience a 精灵 of level `lvl` needs for the next level. */
export function expToNext(lvl: number): number {
  return Math.round(20 + 10 * lvl + 2 * lvl * lvl);
}

/** The 精灵 a 精灵 of the line becomes at level `lvl` (itself when none). */
export function evolvedAt(id: number, lvl: number): number {
  const line = PETS.get(id)?.evo;
  if (!line) return id;
  const steps = line.split("#").map((x) => x.split("-").map(Number) as [number, number]).filter(([l, i]) => Number.isFinite(l) && PETS.has(i));
  if (!steps.some(([, i]) => i === id)) return id;
  let to = id;
  const at = steps.findIndex(([, i]) => i === id);
  for (const [l, i] of steps.slice(at + 1)) if (lvl >= l) to = i;
  return to;
}

function propsOf(id: number, lvl: number): { s: string; zdl: number; hp: number } {
  const f = makeFighter({ id, lvl }, 0, "", 0, 0, () => 0.5);
  if (!f) return { s: "0#0#0#0#0#0#0#0#0#0#0#0", zdl: 0, hp: 0 };
  const zdl = Math.round(f.maxHp / 4 + f.atk * 2 + f.dfn * 1.5 + f.spd);
  return { s: [f.maxHp, f.atk, f.dfn, f.atk, f.dfn, f.atk, f.dfn, f.spd, 0, 0, 0, 0].join("#"), zdl, hp: f.maxHp };
}

/** One 精灵 of the bag as the client lists it (PetBriefInfo.parse). */
export function petWire(x: OwnedPet) {
  const def = PETS.get(x.id)!;
  const pr = propsOf(x.id, x.lvl);
  return { id: x.uid, n: def.name, r: def.id, fr: def.face, g: 1, lv: x.lvl, ce: x.exp ?? 0, cte: 0, ne: expToNext(x.lvl), chp: pr.hp, us: def.uskill, cc: 0, pr: 1, p: 0, zdl: pr.zdl };
}

/** The bag message (2_1_10, and 2_1_2 when it changes): the first six in the bag, the rest in the warehouse. */
export function bagMessage(p: PlayerState) {
  const { bag, rest } = bagAndWarehouse(p);
  const all = [...bag, ...rest];
  return { ppc: 6, pps: [bag.map((x) => x.uid).join("#"), rest.map((x) => x.uid).join("#"), ""], pl: all.map(petWire), plo: [], fpid: Number(p.record.followPet ?? 0) };
}

/** The player's formations (the 2_2_10 answer; also pushed when the server changes them). */
export function sendFormations(s: Session, p: PlayerState): void {
  const f = formationsOf(p);
  s.sendBytes(S.ext({ _cmd: "2_2_10", fis: { cfid: f.cfid, fl: f.list.map(formationRow) }, cbi: [], utp: "", tag: 1, bl: [] }), "2_2_10");
}

/**
 * Puts a 精灵 into the player's bag (the warehouse past six) and tells the client (2_1_2). A player
 * whose formation in use holds no 精灵 (a new player's first 精灵, the newbie quest's choice) gets it
 * set there for the server's fights; the client's own formation (read once, at the start) is set by
 * the newbie quest's script (2_2_14, mmo.revival.newbie2012.Formation2012).
 */
/** The 精灵 the player has had (the 精灵图鉴's 已拥有: PJXExtension 2_35_0), kept as they come. */
export function bookOf(p: PlayerState): number[] {
  const r = p.record as { book?: number[] };
  if (!Array.isArray(r.book)) r.book = [];
  return r.book;
}

function noteBook(p: PlayerState, id: number): void {
  const book = bookOf(p);
  if (!book.includes(id)) book.push(id);
}

export function givePet(s: Session, p: PlayerState, id: number, lvl: number): OwnedPet | undefined {
  const def = PETS.get(id);
  if (!def) return undefined;
  noteBook(p, id);
  const bag = bagOf(p);
  const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
  const pet: OwnedPet = { uid, id, lvl: Math.max(1, Math.min(def.maxLvl || 100, lvl)), exp: 0 };
  placeNew(p, pet);
  s.sendBytes(S.ext({ _cmd: "2_1_2", ...bagMessage(p) }), "2_1_2 bag");
  const f = formationsOf(p);
  const cur = f.list.find((x) => x.id === f.cfid);
  if (cur && !cur.ps.split("#").some((x) => Number(x) > 0) && bagAndWarehouse(p).bag.some((x) => x.uid === uid)) {
    cur.ps = placeOn(cur.id, [uid]);
  }
  return pet;
}

/** Gives the fighting 精灵 `gain` experience each; returns the battle result's 1er list. */
export function gainExp(p: PlayerState, uids: number[], gain: number) {
  const out: Record<string, unknown>[] = [];
  for (const x of bagOf(p).filter((y) => uids.includes(y.uid))) {
    const def = PETS.get(x.id);
    if (!def) continue;
    const before = propsOf(x.id, x.lvl);
    const oldFace = def.face;
    let state = 0;
    let exp = (x.exp ?? 0) + gain;
    const max = def.maxLvl || 100;
    while (x.lvl < max && exp >= expToNext(x.lvl)) {
      exp -= expToNext(x.lvl);
      x.lvl += 1;
      state = Math.max(state, 1);
    }
    if (x.lvl >= max) exp = 0;
    const to = evolvedAt(x.id, x.lvl);
    if (to !== x.id) {
      x.id = to;
      noteBook(p, to);
      state = 2;
    }
    x.exp = exp;
    const now = PETS.get(x.id)!;
    const after = propsOf(x.id, x.lvl);
    out.push({
      id: x.uid, n: now.name, fr: now.face, lv: x.lvl, zdl: after.zdl, ge: gain, le: state, ce: exp, ne: expToNext(x.lvl), de: false, cle: 0,
      fro: oldFace, fpo: before.s, fpn: after.s, zdld: after.zdl - before.zdl,
    });
  }
  return out;
}

/** Experience a win against these 精灵 gives each 精灵 that fought. */
export function expFor(beaten: PetSpec[]): number {
  return beaten.reduce((n, b) => n + 10 + 12 * b.lvl, 0);
}

/** The catch of a beaten wild 精灵 (the battle result's 1cr), kept until the player picks. */
export function tryCatch(p: PlayerState, bid: string, wild: PetSpec, rnd = Math.random): Record<string, unknown> | undefined {
  const def = PETS.get(wild.id);
  if (!def) return undefined;
  if (rnd() >= 0.5 / Math.max(1, def.rare || 1)) return undefined;
  const c = { id: 1, r: def.id, lv: wild.lvl };
  p.record.caught = { bid, pets: [c] };
  return { bid: Number(bid), cl: [{ id: c.id, r: c.r, n: def.name, lv: c.lv, gt: 0, g: 1 + Math.floor(rnd() * 2), sgp: 0, sgs: "" }] };
}

/** The page's toolbox (index.html): the 精灵 of 2014 and the player's bag (单机模式: the one player). */
export function makeToolbox(w: World) {
  const me = (): PlayerState => {
    const p = w.onlinePlayers()[0];
    if (!p) throw new Error("还没有登录");
    return p;
  };
  return {
    pets: () => allPets().map((x) => ({ id: x.id, name: x.name, attr: x.attr, job: x.job, maxLvl: x.maxLvl })),
    bag: () => bagOf(me()).map((x) => ({ ...x, name: PETS.get(x.id)?.name ?? String(x.id) })),
    async give(id: number, lvl = 1): Promise<OwnedPet> {
      const def = PETS.get(Number(id));
      if (!def) throw new Error("2012–2015年没有这个精灵：" + id);
      const p = me();
      const bag = bagOf(p);
      const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
      const pet: OwnedPet = { uid, id: def.id, lvl: Math.max(1, Math.min(def.maxLvl || 100, Math.floor(Number(lvl) || 1))) };
      placeNew(p, pet);
      await w.save(p);
      return pet;
    },
    async drop(uid: number): Promise<void> {
      const p = me();
      p.record.pets = bagOf(p).filter((x) => x.uid !== Number(uid));
      await w.save(p);
    },
    async setLevel(uid: number, lvl: number): Promise<void> {
      const p = me();
      const pet = bagOf(p).find((x) => x.uid === Number(uid));
      if (!pet) return;
      pet.lvl = Math.max(1, Math.min(PETS.get(pet.id)?.maxLvl || 100, Math.floor(Number(lvl) || 1)));
      await w.save(p);
    },
    /** Moves a 精灵 to the front of the bag and onto the current formation (the formation's 精灵 fight). */
    async toFront(uid: number): Promise<void> {
      const p = me();
      const bag = bagOf(p);
      const i = bag.findIndex((x) => x.uid === Number(uid));
      if (i >= 0) {
        const [x] = bag.splice(i, 1);
        if (x.wh) {
          // it takes the place of the bag's last one when the bag is full
          const full = bagAndWarehouse(p).bag;
          if (full.length >= 6) full[full.length - 1].wh = true;
          x.wh = false;
        }
        bag.unshift(x);
        putOnFormation(p, x.uid);
      }
      await w.save(p);
    },
    /** Sets a 明星 friend's favour (2 林林奇, 3 乐乐, 52 诗诗, 174 咚咚; level = favour / 10), read at the next login. */
    async friendFavour(id: number, favour: number): Promise<number> {
      const p = me();
      const f = setFriendFavour(p, w.now(), Number(id), Number(favour));
      await w.save(p);
      return f;
    },
    /** The player's VIP level (0: not a VIP). */
    vipLevel(): number {
      return vipOf(me(), w.now().getTime())?.l ?? 0;
    },
    /** Makes the player a VIP of the level for a year, or (0) no longer one (vip.ts). */
    async vip(level: number): Promise<number> {
      return (await setVip(w, me(), level))?.l ?? 0;
    },
    /** Adds 钻石 (2) or 金币 (1), or n of an item, and tells the client (3_0). */
    async money(id: number, n: number): Promise<number> {
      const p = me();
      const s = w.sessionOf(p);
      const add = Math.max(0, Math.floor(Number(n) || 0));
      if (s) change(s, p, [[MONEY, Number(id), add]]);
      else (ownedOf(p)[MONEY] ??= {})[Number(id)] = amountOf(p, MONEY, Number(id)) + add;
      await w.save(p);
      return amountOf(p, MONEY, Number(id));
    },
    async item(id: number, n: number): Promise<number> {
      const p = me();
      const s = w.sessionOf(p);
      const add = Math.max(0, Math.floor(Number(n) || 0));
      if (s) change(s, p, [[ITEM, Number(id), add]]);
      else (ownedOf(p)[ITEM] ??= {})[Number(id)] = amountOf(p, ITEM, Number(id)) + add;
      await w.save(p);
      return amountOf(p, ITEM, Number(id));
    },
    /** Gives a piece of clothing (by its number in the clothes table) and tells the client (3_0). */
    async clothes(id: number): Promise<boolean> {
      const p = me();
      const s = w.sessionOf(p);
      const i = Math.floor(Number(id) || 0);
      if (i <= 0) return false;
      if (amountOf(p, CLOTHES, i) > 0) return false;
      if (s) change(s, p, [[CLOTHES, i, 1]]);
      else (ownedOf(p)[CLOTHES] ??= {})[i] = 1;
      await w.save(p);
      return true;
    },
    /** The wild 精灵 of a scene (wpconfig): sid the scene's number, f the fight's. */
    wildOf: (scene: string) =>
      Object.entries(WILD)
        .filter(([, r]) => r.scene === scene)
        .flatMap(([sid, r]) => Object.entries(r.fights).map(([f, [d, lvl]]) => ({ sid: Number(sid), f: Number(f), id: d, lvl, name: PETS.get(d)?.name ?? String(d) }))),
    /** The scenes that have wild 精灵. */
    wildScenes: () => Object.entries(WILD).map(([sid, r]) => ({ sid: Number(sid), scene: r.scene })),
  };
}
