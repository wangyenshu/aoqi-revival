// 宝石探险 of 宝石山 (JewelExtension 114_1_*), the jewel game of the scene of December 2014: rounds of
// the game (jewel/game/jewelgame), the player's level by rounds played, the deepest layer, the gems
// dug by kind (the achievements count them), achievements that give 宝石积分 (item 1083), extra
// rounds and the friends' ranking. The client is the live module's controller (REBUILT service
// mmo.jewel2014.JewelService2014) with the panels of December 2014.
//
// What the client sends and reads (mmo.jewel.service.model.JewelModel, JewelClient):
//   114_1_0  { ao: { dti: { userId, name, level, maxLayer, curCount, totalScore, remainScore },
//            c2n [gems dug by kind, 10 kinds], hcas [achievements taken], cd the wait in seconds,
//            ccn waits cleared, fc rounds left today, afc rounds bought } };
//   114_1_1  start a round: { gc a game code, m2n [free tools of the round by kind, 6] };
//   114_1_2  { gc, ci, c2n [gems dug, rows cleared], ml the layer reached } the round's end: { cd },
//            the gems (items 38–44, 361) and 金币 on ci;
//   114_1_3  the ranking: { mr my rank, br [ { userId, name, level, maxLayer, … } ] };
//   114_1_5  { ai, ci } an achievement's 宝石积分 (its score, on ci);
//   114_1_6  the wait cleared;  114_1_7 one more round (500 金币 the first two, then 3 钻石: the
//            client's prices);  114_1_8 { id } a tool used;  114_1_9 { gc, l, c2n } a layer's goals.
// The levels (by rounds played) and the achievements (kind, count, score) are the client's
// (JewelServiceConfig). RECONSTRUCTED: five rounds a day, no wait between rounds, a 提示手指 a round
// from level 2, 20 金币 a layer reached at a round's end (the gems dug are given as the result panel
// lists them); the 2014 server's figures are lost.
import type { Session } from "../../core/emulator.ts";
import { ITEM, MONEY, JIN_BI, amountOf, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

const DIAMOND = 2;
const SCORE_ITEM = 1083;
const KINDS = 10;
const TOOLS = 6;
const DAILY_ROUNDS = 5;
const GOLD_PER_LAYER = 20;
/** JewelServiceConfig.LevelCfg: rounds played for each level (from level 1). */
const LEVEL_MIN = [0, 2, 5, 10, 20, 30, 45, 60, 75, 90, 110, 130];
/** JewelServiceConfig.AchievementCfg: [stat kind, count, score] of the 30 achievements (kinds 0–7
 *  the gems, 8 the rows of four cleared, 9 the rows of five). */
const ACHIEVEMENTS: [number, number, number][] = [
  [0, 50, 20], [0, 200, 30], [0, 500, 50], [1, 50, 20], [1, 200, 30], [1, 500, 50],
  [2, 50, 30], [2, 200, 40], [2, 500, 60], [3, 30, 40], [3, 150, 50], [3, 400, 70],
  [4, 30, 40], [4, 150, 50], [4, 400, 70], [5, 20, 40], [5, 80, 50], [5, 200, 70],
  [6, 20, 50], [6, 80, 60], [6, 200, 80], [7, 20, 50], [7, 80, 60], [7, 200, 80],
  [8, 50, 50], [8, 200, 60], [8, 500, 80], [9, 20, 50], [9, 50, 60], [9, 200, 80],
];
/** The gems of kinds 0–7 as items (the round's result panel: 红 黄 蓝 烈焰 天空 王者 神之 时空宝石). */
const GEM_ITEMS = [38, 40, 39, 41, 42, 43, 44, 361];

interface Jewel {
  day: string;
  rounds: number;
  bought: number;
  played: number;
  maxLayer: number;
  stats: number[];
  taken: boolean[];
  total: number;
  game: number;
}

function chinaDate(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

function jewelOf(p: PlayerState, now: Date): Jewel {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  const r = ((acts.jewel as Jewel) ??= { day: "", rounds: 0, bought: 0, played: 0, maxLayer: 0, stats: new Array(KINDS).fill(0), taken: new Array(ACHIEVEMENTS.length).fill(false), total: 0, game: 0 });
  if (r.day !== chinaDate(now)) Object.assign(r, { day: chinaDate(now), rounds: DAILY_ROUNDS, bought: 0 });
  return r;
}

function levelOf(r: Jewel): number {
  let lvl = 1;
  for (let i = 1; i < LEVEL_MIN.length; i++) if (r.played >= LEVEL_MIN[i]) lvl = i + 1;
  return lvl;
}

export function installJewel(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 宝石探险`);
  type Q = Record<string, unknown>;
  const info = (p: PlayerState, r: Jewel) => ({
    dti: { userId: p.name, name: p.name, level: levelOf(r), maxLayer: r.maxLayer, curCount: r.played, totalScore: r.total, remainScore: amountOf(p, ITEM, SCORE_ITEM) },
    c2n: r.stats,
    hcas: r.taken,
    cd: 0,
    ccn: 0,
    fc: r.rounds,
    afc: r.bought,
  });

  w.on("JewelExtension.114_1_0", (s, p) => send(s, "114_1_0", { ao: info(p, jewelOf(p, w.now())) }));

  w.on("JewelExtension.114_1_1", async (s, p) => {
    const r = jewelOf(p, w.now());
    if (r.rounds <= 0) return send(s, "114_1_1", { r: 0 });
    r.rounds -= 1;
    r.game = 1 + Math.floor(Math.random() * 1e8);
    const m2n = new Array(TOOLS).fill(0);
    if (levelOf(r) >= 2) m2n[0] = 1;
    await w.save(p);
    send(s, "114_1_1", { gc: r.game, m2n });
  });

  w.on("JewelExtension.114_1_2", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = jewelOf(p, w.now());
    const layer = Math.max(0, Math.floor(Number(q.ml) || 0));
    const dug = Array.isArray(q.c2n) ? (q.c2n as unknown[]).map((n) => Math.max(0, Math.floor(Number(n) || 0))) : [];
    for (let k = 0; k < KINDS; k++) r.stats[k] = (r.stats[k] ?? 0) + (dug[k] ?? 0);
    r.played += 1;
    r.maxLayer = Math.max(r.maxLayer, layer);
    r.game = 0;
    // the gems dug are the player's (the result panel lists them), and 金币 for the layers
    const got: [number, number, number][] = GEM_ITEMS.map((id, k) => [ITEM, id, Math.min(999, dug[k] ?? 0)] as [number, number, number]).filter((x) => x[2] > 0);
    if (layer > 0) got.push([MONEY, JIN_BI, GOLD_PER_LAYER * layer]);
    if (got.length) change(s, p, got, Number(q.ci) || 0);
    await w.save(p);
    send(s, "114_1_2", { cd: 0 });
  });

  w.on("JewelExtension.114_1_3", (s, p) => {
    const r = jewelOf(p, w.now());
    send(s, "114_1_3", { mr: 1, br: [{ userId: p.name, name: p.name, level: levelOf(r), maxLayer: r.maxLayer, curCount: r.played, totalScore: r.total, remainScore: 0 }] });
  });

  w.on("JewelExtension.114_1_5", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const ai = Math.floor(Number(q.ai));
    const r = jewelOf(p, w.now());
    const a = ACHIEVEMENTS[ai];
    if (!a || r.taken[ai]) return send(s, "114_1_5", { r: 0 });
    const [kind, count, score] = a;
    if ((r.stats[kind] ?? 0) < count) return send(s, "114_1_5", { r: 0 });
    r.taken[ai] = true;
    r.total += score;
    change(s, p, [[ITEM, SCORE_ITEM, score]], Number(q.ci) || 0);
    await w.save(p);
    send(s, "114_1_5", {});
  });

  w.on("JewelExtension.114_1_6", (s) => send(s, "114_1_6", {}));

  w.on("JewelExtension.114_1_7", async (s, p) => {
    const r = jewelOf(p, w.now());
    const [money, price] = r.bought < 2 ? [JIN_BI, 500] : [DIAMOND, 3];
    if (amountOf(p, MONEY, money) < price) return send(s, "114_1_7", { r: money === DIAMOND ? 32 : 31 });
    change(s, p, [[MONEY, money, -price]], 0);
    r.bought += 1;
    r.rounds += 1;
    await w.save(p);
    send(s, "114_1_7", {});
  });

  w.on("JewelExtension.114_1_8", (s) => send(s, "114_1_8", {}));
  w.on("JewelExtension.114_1_9", (s) => send(s, "114_1_9", {}));
}
