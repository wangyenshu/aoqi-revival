// 王者之路 (the rebuilt 2014 kingroad module, rebuild/src/kingroad2014; PJXExtension 2_29_*, the
// commands of the later kingroadnew module, which says "该功能已下线" in 2026):
//   2_29_0                       → {r: 1, n: guards of 王者之路 beaten in order, b: [the other guards
//                                    beaten: 8–13 七宝神殿, 14–19 飞龙圣殿], e: [elite guards beaten],
//                                    d: today's level-up used (0/1), g: [the guards]}
//   2_29_1 {gi: guard 1–7, ci: 1 normal / 2 elite, c: change set}  → {r, br, win, gi, ci, first}
//   2_29_5 {pi: 精灵}            the day's 升级: +1 level for each elite guard beaten (at most 7), once a day
// The guards and their numbers are those of 2014 (the 2015 kingroad module, kingroad/kingroadservice.swf
// of 2015-05, GuarderConfig: data, SEVEN_TREASURE_BOSS_DATAS, PTEROSAUR_BOSS_DATAS; the 2014 scripts
// that mark a guard beaten use the same numbers: interactext/renzhedao 8, kungfudao 9, fairydao 10,
// superdao 11, skydao 12, ghostdao 13, the seals 14 + seal: sigilofsky 17, qiseal 18, strengthseal 19).
// 1–7 stand in their scenes and are fought from the map's 挑战 panel or the scene; 8–13 are the 六道
// of 七宝神殿 (daos.ts: each 道's boss gives its 之魂, which calls the 道's 精灵; catching it marks the
// guard); 14–19 the seals of 飞龙圣殿 (the seals' scripts). RECONSTRUCTED: the 2014 server is lost. A
// guard of 王者之路 fights at level 20 + 4 × its number (elite: +15, at most 100) as the boss form the
// 2014 battles have for it (the 6xxxx and 9xxxx races of the battle files: 60061 撒古特 …) with four 精灵
// of its scene beside it (the 2012 video "怎样打败撒古特" shows 撒古特 with four forest 精灵); the first
// win gives its 精灵 (the 2014 box tip: 首次战胜守护者可获得他的精灵) and 金币; beating the seven opens
// their elite mode (战胜全部守护者可开启精英模式) and 七宝神殿.
import type { Session } from "../../core/emulator.ts";
import { type PetSpec, bagOf, expFor, fight, gainExp, givePet, petDef, petWire, sideOfPlayer, wildRacesOf } from "./battle.ts";
import { MONEY, TYPE_PET, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

/** [page, id, scene, raceId, name, power (normal), power (elite), place] of GuarderConfig (2015). */
export const GUARDS: [number, number, string, number, string, number, number, string][] = [
  [1, 1, "forest", 61, "撒古特", 2500, 6000, "乔乔森林"], [1, 2, "doomsdaymountain", 64, "爆甲吉斯", 3000, 8000, "末日山"],
  [1, 3, "bluedragonbay", 67, "蓝波蒂", 3500, 10000, "蓝龙湾"], [1, 4, "sandcity", 70, "怨毒灵宝", 4000, 12000, "沙之迷城"],
  [1, 5, "kaya", 73, "卡雅公主", 4500, 14000, "卡雅小筑"], [1, 6, "iceark", 106, "寒冰骑士", 5000, 16000, "冰雪方舟"],
  [1, 7, "fallingstargrass", 322, "暗影所罗", 5500, 18000, "流星草原"],
  [2, 8, "seventemple", 381, "千鸟丸", 11000, 16000, "忍者道"], [2, 9, "seventemple", 393, "功夫熊猫", 11000, 18000, "功夫道"],
  [2, 10, "seventemple", 452, "芙拉洛", 12000, 20000, "精灵道"], [2, 11, "seventemple", 547, "雷克萨", 12000, 22000, "超级道"],
  [2, 12, "seventemple", 629, "光明狮王", 12000, 24000, "天空道"], [2, 13, "seventemple", 712, "幽冥灵主", 12000, 26000, "幽冥道"],
  [3, 14, "dragonsquare", 943, "巴沙克", 12000, 56000, "枢之灵"], [3, 15, "dragonsquare", 1045, "羽格斯特", 12000, 58000, "慧之印"],
  [3, 16, "dragonsquare", 1356, "海赛斯", 12000, 58000, "精之印"], [3, 17, "dragonsquare", 1406, "克里斯", 12000, 58000, "天之印"],
  [3, 18, "dragonsquare", 1424, "巴特雷", 12000, 58000, "气之印"], [3, 19, "dragonsquare", 1442, "艾斯克", 12000, 58000, "力之印"],
];

/** The boss forms of the seven in the 2014 battle files (battleaction/action<race>): normal, elite. */
const BOSS_FORMS: Record<number, [number, number]> = {
  1: [60061, 90061], 2: [60064, 90064], 3: [60067, 90067], 4: [60070, 90070], 5: [73, 90073], 6: [60106, 90106], 7: [60322, 90322],
};

const JIN_BI = 1;
export const SEVEN_TREASURE = [8, 9, 10, 11, 12, 13];

interface KingRoadRec {
  n: number;
  e: number[];
  day: string;
  /** the guards after the seven beaten (七宝神殿's 道, 飞龙圣殿's seals) */
  b?: number[];
}

function recOf(p: PlayerState): KingRoadRec {
  const r = ((p.record.kingroad as KingRoadRec) ??= { n: 0, e: [], day: "" });
  r.b ??= [];
  return r;
}

/** The guards of 王者之路 beaten in order (the 道 open after the seven). */
export function kingRoadStep(p: PlayerState): number {
  return recOf(p).n;
}

export function isGuardBeaten(p: PlayerState, id: number): boolean {
  const r = recOf(p);
  return id <= 7 ? r.n >= id : r.b!.includes(id);
}

/** A guard after the seven beaten (a 道's 精灵 caught, a seal passed). */
export function markGuardBeaten(p: PlayerState, id: number): void {
  const r = recOf(p);
  if (id > 7 && !r.b!.includes(id)) r.b!.push(id);
}

export function guardLevel(id: number, elite: boolean): number {
  return Math.min(100, 20 + 4 * id + (elite ? 15 : 0));
}

/** The guard and four 精灵 of its scene beside it (the boss in the middle of the 3×3 grid). */
export function guardTeam(id: number, elite: boolean): PetSpec[] {
  const g = GUARDS.find((x) => x[1] === id)!;
  const lvl = guardLevel(id, elite);
  const form = BOSS_FORMS[id]?.[elite ? 1 : 0];
  const boss = form && petDef(form) ? form : g[3];
  const helpers = wildRacesOf(g[2]).filter((r) => r !== g[3]).slice(0, 4);
  const cells = [0, 2, 6, 8];
  return [{ id: boss, lvl, cell: 4 }, ...helpers.map((r, k) => ({ id: r, lvl: Math.max(1, lvl - 6), cell: cells[k] }))];
}

export function installKingRoad(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  const today = () => w.now().toISOString().slice(0, 10);
  const info = (p: PlayerState) => {
    const r = recOf(p);
    return {
      r: 1, n: r.n, b: r.b, e: r.e, d: r.day === today() ? 1 : 0,
      g: GUARDS.map(([page, id, scene, race, name, pn, pe, place]) => ({ pg: page, id, sn: scene, ri: race, nm: name, pn, pe, pl: place })),
    };
  };
  w.on("PJXExtension.2_29_0", (s, p) => send(s, "2_29_0", info(p)));
  w.on("PJXExtension.2_29_7", (s, p) => send(s, "2_29_7", info(p)));
  /** A fight against guard gi (elite or not): the r code of a refusal, or the battle and what it gave. */
  const fightGuard = (s: Session, p: PlayerState, gi: number, elite: boolean, set: number) => {
    const g = GUARDS.find((x) => x[1] === gi);
    const r = recOf(p);
    // only the seven of 王者之路 are fought here (the others in their 道 and seals)
    if (!g || g[0] !== 1) return { r: 2 };
    // a normal guard: the next one; an elite guard: one of 王者之路 once its seven are beaten
    if (!elite && gi > r.n + 1) return { r: 3 };
    if (elite && r.n < 7) return { r: 4 };
    const me = sideOfPlayer(p);
    const foes = guardTeam(gi, elite);
    const foe = { name: (elite ? "精英" : "") + g[4], nick: g[4], npc: true, pets: foes };
    const { br, win } = fight(me, foe, 1, g[2]);
    let first = false;
    if (win === 0) {
      const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
      br["1er"] = gainExp(p, fought, expFor(foes));
      s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
      if (!elite && gi === r.n + 1) {
        r.n = gi;
        first = true;
        change(s, p, [[MONEY, JIN_BI, 500]], set);
        if (givePet(s, p, g[3], 1)) announce(s, [[TYPE_PET, g[3], 1]], set);
      } else if (elite && !r.e.includes(gi)) {
        r.e.push(gi);
        change(s, p, [[MONEY, JIN_BI, 1000]], set);
      } else change(s, p, [[MONEY, JIN_BI, 100]], set);
    }
    s.note(`王者之路: ${p.name} against ${foe.name} (lv ${foes[0].lvl}, ${foes.length} 精灵): ${win === 0 ? "won" : "lost"}`);
    return { r: 1, br, win, first };
  };
  w.on("PJXExtension.2_29_1", async (s, p, params) => {
    const q = (params ?? {}) as { gi?: unknown; ci?: unknown; c?: unknown };
    const gi = Number(q.gi) || 0;
    const elite = Number(q.ci) === 2;
    const out = fightGuard(s, p, gi, elite, Number(q.c) || 0);
    if (out.r !== 1) return send(s, "2_29_1", out);
    send(s, "2_29_1", { ...info(p), br: out.br, win: out.win, gi, ci: elite ? 2 : 1, first: out.first });
    await w.save(p);
  });
  w.on("PJXExtension.2_29_5", async (s, p, params) => {
    const pi = Number((params as { pi?: unknown }).pi) || 0;
    const r = recOf(p);
    const pet = bagOf(p).find((x) => x.uid === pi);
    if (r.day === today()) return send(s, "2_29_5", { r: 5 });
    if (!r.e.length) return send(s, "2_29_5", { r: 6 });
    if (!pet) return send(s, "2_29_5", { r: 2 });
    const up = Math.min(7, r.e.length);
    pet.lvl = Math.min(100, pet.lvl + up);
    r.day = today();
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 level");
    send(s, "2_29_5", { r: 1, pi, lv: pet.lvl, up });
    await w.save(p);
  });
}
