// 王者之路 (the rebuilt 2014 kingroad module, rebuild/src/kingroad2014; PJXExtension 2_29_*, the
// commands of the later kingroadnew module, which says "该功能已下线" in 2026):
//   2_29_0                       → {r: 1, n: normal guards beaten in order, e: [elite guards beaten],
//                                    d: today's level-up used (0/1), g: [the guards]}
//   2_29_1 {gi: guard 1–21, ci: 1 normal / 2 elite, c: change set}  → {r, br, win, gi, ci, first}
//   2_29_5 {pi: 精灵}            the day's 升级: +1 level for each elite guard beaten (at most 7), once a day
// The guards are those of 2012–2014 (the later module's GuarderDefine list, pages 1–3: 王者之路, 七宝
// 神殿, 飞龙圣殿 of September 2014). RECONSTRUCTED: the 2014 server is lost. A guard fights alone at
// level 20 + 4 × its number (elite: +15, at most 100); the first win over a guard gives its 精灵 (the
// 2014 box tip: 首次战胜守护者可获得他的精灵) and 金币; beating the seven of 王者之路 opens their
// elite mode (战胜全部守护者可开启精英模式), and the next page opens after the last of a page.
import type { Session } from "../../core/emulator.ts";
import { bagAndWarehouse, bagOf, fight, givePet, petWire } from "./battle.ts";
import { MONEY, TYPE_PET, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

/** [page, id, scene, raceId, name, power (normal), power (elite)] of the later GuarderDefine list. */
export const GUARDS: [number, number, string, number, string, number, number][] = [
  [1, 1, "forest", 61, "撒古特", 25000, 30000], [1, 2, "doomsdaymountain", 64, "爆甲吉斯", 27000, 31000],
  [1, 3, "bluedragonbay", 67, "蓝波蒂", 29000, 32000], [1, 4, "sandcity", 70, "怨毒灵宝", 31000, 33000],
  [1, 5, "kaya", 73, "卡雅公主", 33000, 34000], [1, 6, "iceark", 106, "寒冰骑士", 35000, 35000],
  [1, 7, "fallingstargrass", 322, "暗影所罗", 40000, 36000], [2, 8, "kungfudao", 393, "功夫熊猫", 35000, 37000],
  [2, 9, "renzhedao", 381, "千鸟丸", 37000, 38000], [2, 10, "superdao", 547, "雷克萨", 39000, 39000],
  [2, 11, "fairydao", 452, "芙拉洛", 41000, 40000], [2, 12, "ghostdao", 712, "幽冥灵主", 43000, 41000],
  [2, 13, "skydao", 629, "光明狮王", 45000, 42000], [2, 14, "seventemple", 1516, "圣光宝剑", 50000, 43000],
  [3, 15, "hubspace", 943, "巴沙克", 45000, 44000], [3, 16, "wisdomspace", 1045, "羽格斯特", 47000, 45000],
  [3, 17, "jingzhiyin", 1356, "海赛斯", 49000, 46000], [3, 18, "tianzhiyinchangjing", 1406, "克里斯", 51000, 47000],
  [3, 19, "strengthseal", 1442, "艾斯克", 53000, 48000], [3, 20, "wangzhezhiludian", 1424, "巴特雷", 55000, 49000],
  [3, 21, "dragonsquare", 1514, "圣翼飞龙", 60000, 50000],
];

const JIN_BI = 1;

interface KingRoadRec {
  n: number;
  e: number[];
  day: string;
}

function recOf(p: PlayerState): KingRoadRec {
  return ((p.record.kingroad as KingRoadRec) ??= { n: 0, e: [], day: "" });
}

export function guardLevel(id: number, elite: boolean): number {
  return Math.min(100, 20 + 4 * id + (elite ? 15 : 0));
}

export function installKingRoad(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  const today = () => w.now().toISOString().slice(0, 10);
  const info = (p: PlayerState) => {
    const r = recOf(p);
    return { r: 1, n: r.n, e: r.e, d: r.day === today() ? 1 : 0, g: GUARDS.map(([page, id, scene, race, name, pn, pe]) => ({ pg: page, id, sn: scene, ri: race, nm: name, pn, pe })) };
  };
  w.on("PJXExtension.2_29_0", (s, p) => send(s, "2_29_0", info(p)));
  w.on("PJXExtension.2_29_7", (s, p) => send(s, "2_29_7", info(p)));
  /** A fight against guard gi (elite or not): the r code of a refusal, or the battle and what it gave. */
  const fightGuard = (s: Session, p: PlayerState, gi: number, elite: boolean, set: number) => {
    const g = GUARDS.find((x) => x[1] === gi);
    const r = recOf(p);
    if (!g) return { r: 2 };
    // a normal guard: the next one; an elite guard: one of 王者之路 once its seven are beaten
    if (!elite && gi > r.n + 1) return { r: 3 };
    if (elite && (g[0] !== 1 || r.n < 7)) return { r: 4 };
    const { bag } = bagAndWarehouse(p);
    const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) };
    const foe = { name: (elite ? "精英" : "") + g[4], nick: g[4], npc: true, pets: [{ id: g[3], lvl: guardLevel(gi, elite) }] };
    const { br, win } = fight(me, foe, 1, g[2]);
    let first = false;
    if (win === 0) {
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
    s.note(`王者之路: ${p.name} against ${foe.name} (lv ${foe.pets[0].lvl}): ${win === 0 ? "won" : "lost"}`);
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
  // 功夫道 (interactext/kungfudao, KungFuDaoClient: PJXExtension 2_9_*), the 道 of the eighth
  // guard, 功夫熊猫, open once the seven of 王者之路's first page are beaten (r 7 before):
  //   2_9_0 entering → {hb: the panda beaten}; 2_9_1 {ci} the fight → {r, br, si, kungfu};
  //   2_9_2 / 2_9_A the 召唤 of helpers, 2_9_3 {ci, si} clearing a state → {r: 1}.
  // RECONSTRUCTED: the fight is the guard's of 王者之路 (2_29_1's rules).
  w.on("PJXExtension.2_9_0", (s, p) => send(s, "2_9_0", { r: 1, hb: recOf(p).n >= 8 ? 1 : 0 }));
  w.on("PJXExtension.2_9_1", async (s, p, params) => {
    if (recOf(p).n < 7) return send(s, "2_9_1", { r: 7 });
    const out = fightGuard(s, p, 8, false, Number((params as { ci?: unknown })?.ci) || 0);
    if (out.r !== 1) return send(s, "2_9_1", { r: 7 });
    send(s, "2_9_1", { r: 1, br: out.br, si: 0, kungfu: 0 });
    await w.save(p);
  });
  w.on("PJXExtension.2_9_A", (s) => send(s, "2_9_A", { r: 1, rids: [] }));
  w.on("PJXExtension.2_9_2", (s) => send(s, "2_9_2", { r: 0 }));
  w.on("PJXExtension.2_9_3", (s) => send(s, "2_9_3", { r: 1 }));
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
