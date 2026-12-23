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

import pets2014 from "./data/pets2014.json" with { type: "json" };
import wild2014 from "./data/wild2014.json" with { type: "json" };
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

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
      const f = makeFighter(spec, t, side.name, i, fid, rnd);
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
}

const WILD = wild2014 as unknown as Record<string, { scene: string; fights: Record<string, [number, number]> }>;
/** At most this many of the player's 精灵 fight (the first ones of the bag). */
export const TEAM_SIZE = 3;
/** A new player's 精灵 (the starting 精灵 of 2014: 小爆, the fire dragon, in the client's story). */
const STARTER: PetSpec = { id: 1, lvl: 5 };

export function bagOf(p: PlayerState): OwnedPet[] {
  if (!Array.isArray(p.record.pets)) p.record.pets = [];
  return p.record.pets as OwnedPet[];
}

function sideOfPlayer(p: PlayerState): SideSpec {
  const bag = bagOf(p).filter((x) => PETS.has(x.id));
  const pets = bag.length ? bag.slice(0, TEAM_SIZE).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) : [STARTER];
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

function sceneOf(p: PlayerState): string {
  return p.room?.name ?? "square";
}

export function installBattles(w: World): void {
  // A wild 精灵 of the scene (BattleService.fightWithWildPet: sid the scene's number in the 2014
  // configuration, cmid the wild 精灵's fight number, wpconfig): mi/mn an item won (none).
  w.on("PJXExtension.2_3_0", (s, p, params) => {
    const q = (params ?? {}) as { sid?: number; cmid?: number };
    const wf = WILD[String(q.sid)]?.fights[String(q.cmid)];
    if (!wf || !PETS.has(wf[0])) {
      s.note(`battle: no wild 精灵 ${q.cmid} in scene ${q.sid}`);
      s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br: { "2r": "没有这个野生精灵" } }), "2_3_0 none");
      return;
    }
    const def = PETS.get(wf[0])!;
    const { br, win } = fight(sideOfPlayer(p), { name: def.name, nick: def.name, npc: true, pets: [{ id: wf[0], lvl: wf[1] }] }, 100, sceneOf(p));
    s.note(`battle: ${p.name} against the wild ${def.name} (lv ${wf[1]}): ${win === 0 ? "won" : "lost"}`);
    s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br }), "2_3_0 battle");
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
    const bag = bagOf(p).filter((x) => PETS.has(x.id)).slice(0, 6);
    const pl = bag.map((x) => {
      const def = PETS.get(x.id)!;
      const f = makeFighter({ id: x.id, lvl: x.lvl }, 0, p.name, 0, x.uid, () => 0.5)!;
      return { id: x.uid, n: def.name, r: def.id, fr: def.face, g: 1, lv: f.lvl, ce: 0, cte: 0, ne: 100 * f.lvl, chp: f.maxHp, us: def.uskill, cc: 0, pr: 1, p: 0 };
    });
    s.sendBytes(S.ext({ _cmd: "2_1_10", ppc: 6, pps: [bag.map((x) => x.uid).join("#"), "", ""], pl, plo: [], fpid: 0 }), "2_1_10");
  });
  // The client's note of a 精灵 caught (BattleClient.notifyCatchRusult): nothing more.
  w.on("PJXExtension.2_1_13", (s) => s.sendBytes(S.ext({ _cmd: "2_1_13" }), "2_1_13"));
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
      if (!def) throw new Error("2014年没有这个精灵：" + id);
      const p = me();
      const bag = bagOf(p);
      const uid = bag.reduce((m, x) => Math.max(m, x.uid), 0) + 1;
      const pet = { uid, id: def.id, lvl: Math.max(1, Math.min(def.maxLvl || 100, Math.floor(Number(lvl) || 1))) };
      bag.push(pet);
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
    /** Moves a 精灵 to the front of the bag (the first ones fight). */
    async toFront(uid: number): Promise<void> {
      const p = me();
      const bag = bagOf(p);
      const i = bag.findIndex((x) => x.uid === Number(uid));
      if (i > 0) bag.unshift(...bag.splice(i, 1));
      await w.save(p);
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
