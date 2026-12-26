// The 空间 activities of 失落之地 (ActivityExtension 37_75 … 37_82): the four 精灵 of the four spaces
// and 空间创造者, whom they make together in 合体空间. Their 2014 scripts survive (iconfig: lightspace
// shengguangyu, nightspace shadowwing, pastspace jileiren, furturespace iceshield, hetispace
// entergetspacecreater, hetispacefb fightspacecreater); what each sends and reads is written from them
// below. Prices, limits, items and the 精灵 are the scripts' (their Config classes and panel texts);
// what the 2014 server decided alone is RECONSTRUCTED and said so.
//
// 圣光羽 (光明空间, ShengGuangYuClient, ShengGuangYuModel, ShengGuangYuConfig). Items 光明之星 389,
// 光明之魂 390, 光明之晶 388 (3 for 1 钻石: formulas 234–236, materials.ts).
//   37_75_1            → {info: {cp the 精灵 called, pc games played today, lc level-ups today,
//                         lcd/gcd the level-up's and 天赋's cool-downs (server ms)}}
//   37_75_2            calling 光羽 for 50/40/40 of the items                   → {r}
//   37_75_3 {pi}       5 levels for 100/80/80 of them, twice a day, up to 80; 10 minutes' cool-down
//   37_75_4 {pi}       one 天赋 level for GIFT_NEED_ITEM_NUM[天赋]; 10 minutes' cool-down
//   37_75_5 {lcd}      a cool-down ended for ⌈minutes left / 3⌉ × 2 钻石 (lcd: the level-up's, else 天赋's)
//   37_75_6 {m1, m2, m3, ci} the game's items, five games a day             → {r}
//   37_75_7            one more game for 8 钻石
//   37_75_8            the fight with 光羽 called (a 精灵球 armed)           → {r, br}
// 暗影翼 (暗夜空间, ShadowWingClient, ShadowWingModel, ShadowWingConfig; codes ShadowWingResultHelper).
//   37_76_1            → {i: {gi: {uc trials used today, sc trials passed (-1: all five), cd the next
//                         trial's time}, lui: {hs training started today, hd done today}}}
//   37_76_2 / _3 {ci, is}  a trial begun / ended (is: passed, 30 dark balls): each pass gives its step's
//                      reward, the fifth the 暗影翼精灵蛋 (155: 影翼, 770); five trials a day, 10 minutes apart
//   37_76_4            one more trial for 10 钻石;  _5 the wait ended for ⌈seconds / 180⌉ × 2 钻石
//   37_76_6 {n}        20 bullets for each 钻石 of n
//   37_76_7 / _8 {c}   the day's training of the 暗影翼 following the player begun / ended with c balls
//                      broken: 3, 5, 8 or 10 levels for 30, 50, 80, 100 (up to 80) → {r, rge, pi: [gain]}
//   37_76_9 {id}       another life in the training for UpdateScoreConfigList[id − 1].cost 钻石
// 疾雷刃 (过去空间, JLRClient, JLRModel, JLRConfig; codes JLRResultHelper). Item 过去碎片 398.
//   37_80_1            → {uc games played today, il levels given today, ip 雷刃 out}
//   37_80_2 {ci} / _3 {ci, n}  the 记忆空间 game (hitbrick) begun / ended with n 过去碎片; five a day
//   37_80_4 {ci}       one more game for 4 钻石;  _5 {ci} (the ball board: no client asks for it)
//   37_80_6 {ci}       the seal opened with 4 过去碎片 → {r, i, ip}: i the film (Item1 2 大经验果, Item2
//                      200 金币, Item3 雷刃 out: "人品爆发，遇见雷刃！")
//   37_80_7 {ci, n, pi} n levels for n 过去碎片, 10 a day, up to 80 → {r, i: [gain]}
//   37_80_8            the fight with 雷刃 (a 精灵球 armed)                     → {r, br}
// 冰封盾 (未来空间, IceShieldClient, IceShieldModel, IceShieldConfig; codes IceShieldRltHelper). Item
// 时之印记 399.
//   37_81_1            → {inf: {hdgc games played today, cd the 天赋's cool-down, hluc level clocks
//                         turned today, cp the catching clock (12 to catch), cp_lv the levels won}}
//   37_81_2 / _3 {ci, gc}  the game begun / ended with gc 时之印记; seven a day
//   37_81_4            one more game for 5 钻石
//   37_81_5            the catching clock turned for 10 时之印记 → {r, incP}
//   37_81_6            the clock full: 冰甲 comes out; the client then fights it as the wild fight 3 of
//                      未来空间 (183, BattleService.fightWithWildPet(3, 183): onWildFight below)
//   37_81_11           the level clock turned for 35 时之印记, once a day → {r, incp}
//   37_81_7 {pi}       the levels won given to 冰封盾 pi, up to 80       → {r, lu: [gain], inl}
//   37_81_8            one more level clock for 6 钻石
//   37_81_9 {pi}       one 天赋 level for GENIUS_NEED_NUM[天赋] 时之印记; 10 minutes' cool-down
//   37_81_10           the cool-down ended for ⌈minutes / 3⌉ × 2 钻石
// 空间创造者 (合体空间 and its fb, EnterGetSpaceCreaterClient / FightSpaceCreaterClient and models).
//   37_82_1            → {r, ui: {sifs [{pi}] the four slots, p the phase (0, 1 合体 done, 2 攻击, 3 防御,
//                         4 全能 passed), vbf/ssf/swf the VIP blessing, 创世盾, 创世剑, da/dd the 空间之石
//                         put into weakening its attack and defence (up to 100), hd a challenge passed
//                         today}, hg 空间创造者 got}; r −26 when the 战斗力 is below 12000
//   37_82_2 {sid, pi} / _3 {sid}  a 精灵 of 50 or more (圣光羽, 暗影翼, 疾雷刃, 冰封盾 by slot) put / taken
//   37_82_4            创世合体: the four 精灵 go ("合体后这四只精灵将会消失"), phase 1
//   37_82_5            the VIP blessing;  _6 / _7 创世盾 / 创世剑 for 30 钻石 ("效果一直有效")
//   37_82_8 {dc} / _9 {dc}  dc 空间之石 put into weakening its attack / defence
//   37_82_10 {ci, tp}  the challenge of phase tp (one a day): 攻击 hold out five rounds, 防御 beat it
//                      within five, 全能 beat it; the last gives 空间创造者 (795) at level 1 → {r, br}
// RECONSTRUCTED: the 精灵 called or caught are fought at level 1 (the 疾雷刃 panel: "1级的雷刃") and
// caught for sure when beaten; the games' items are taken as the client counts them (at most 30 a
// game); the odds (疾雷刃's seal: one in three each; 冰封盾's clocks: 1–3 and 1–10); 暗影翼's step
// rewards (its panel shows ×300, ×2, ×4, ×500 and the egg: here 300 金币, 2 超级经验果, 4 大经验果,
// 500 金币); 空间创造者's challenges (its level and strengths, what the blessings and 空间之石 do); the
// eggs hatch at once (mall.ts).
import type { Session } from "../../core/emulator.ts";
import {
  type OwnedPet, type PetSpec, bagAndWarehouse, bagOf, battlePowerOf, fight, gainExp, givePet, onWildFight,
  petWire, raiseLevels, sideOfPlayer, sureCatch, useBall, expFor,
} from "./battle.ts";
import { eggPet } from "./mall.ts";
import { ITEM, JIN_BI, MONEY, TYPE_PET, amountOf, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";
import { vipOf } from "./vip.ts";

const DIAMOND = 2;
const BIG_EXP_FRUIT = 6;
const SUPER_EXP_FRUIT = 7;
const MINUTE = 60_000;
const CD = 10 * MINUTE;
/** The level the training activities raise their 精灵 to at most. */
const LEVEL_CAP = 80;

type Q = Record<string, unknown>;
type Line = [number, number, number];

interface Spaces {
  day: string;
  sgy: { cp: boolean; pc: number; lc: number; lcd: number; gcd: number };
  sw: { uc: number; sc: number; cd: number; hs: boolean; hd: boolean; on: boolean };
  jlr: { uc: number; il: number; ip: boolean; on: boolean };
  ice: { gc: number; cd: number; luc: number; cp: number; cpLv: number; out: boolean; on: boolean };
  sc: { slots: number[]; p: number; vbf: boolean; ssf: boolean; swf: boolean; da: number; dd: number; hd: boolean; hg: boolean };
}

function chinaDate(ms: number): string {
  return new Date(ms + 8 * 3600000).toISOString().slice(0, 10);
}

function spacesOf(p: PlayerState, now: number): Spaces {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  const r = ((acts.spaces as Spaces) ??= {
    day: "",
    sgy: { cp: false, pc: 0, lc: 0, lcd: 0, gcd: 0 },
    sw: { uc: 0, sc: 0, cd: 0, hs: false, hd: false, on: false },
    jlr: { uc: 0, il: 0, ip: false, on: false },
    ice: { gc: 0, cd: 0, luc: 0, cp: 0, cpLv: 0, out: false, on: false },
    sc: { slots: [0, 0, 0, 0], p: 0, vbf: false, ssf: false, swf: false, da: 0, dd: 0, hd: false, hg: false },
  });
  const day = chinaDate(now);
  if (r.day !== day) {
    r.day = day;
    Object.assign(r.sgy, { pc: 0, lc: 0 });
    Object.assign(r.sw, { uc: 0, hs: false, hd: false, on: false });
    Object.assign(r.jlr, { uc: 0, il: 0, on: false });
    Object.assign(r.ice, { gc: 0, luc: 0, on: false });
    r.sc.hd = false;
  }
  return r;
}

/** ⌈minutes left / 3⌉ × 2 钻石: the price of ending a cool-down (the scripts' own sum). */
function cdPrice(until: number, now: number): number {
  const left = Math.max(0, until - now);
  return Math.ceil(left / 1000 / 60 / 3) * 2;
}

function has(p: PlayerState, list: Line[]): boolean {
  return list.every(([t, i, n]) => amountOf(p, t, i) >= n);
}

function take(list: Line[]): Line[] {
  return list.map(([t, i, n]) => [t, i, -n]);
}

function petOf(p: PlayerState, uid: number, races: number[]): OwnedPet | undefined {
  return bagOf(p).find((x) => x.uid === uid && races.includes(x.id));
}

/** The 精灵 following the player (2_1_12), if it is one of `races`. */
function followOf(p: PlayerState, races: number[]): OwnedPet | undefined {
  return petOf(p, Number(p.record.followPet ?? 0), races);
}

/** Gives an egg's 精灵 (hatched at once) on the change set. */
function giveEgg(s: Session, p: PlayerState, egg: number, set: number): void {
  const race = eggPet(egg);
  if (race && givePet(s, p, race, 1)) announce(s, [[TYPE_PET, race, 1]], set);
}

/**
 * The fight with an activity's 精灵 at level 1: the player's formation against it; beaten, it is
 * caught for sure when a ball is armed (one is used). Answers the battle result and whether it was won.
 */
function catchFight(s: Session, p: PlayerState, race: number, name: string): { br: Record<string, unknown>; won: boolean } {
  const me = sideOfPlayer(p);
  const wild: PetSpec = { id: race, lvl: 1 };
  const { br, win } = fight(me, { name, nick: name, npc: true, pets: [wild] }, 100, p.room?.name ?? "lostland");
  const won = win === 0;
  if (won) {
    const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
    br["1er"] = gainExp(p, fought, expFor([wild]));
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
    if (useBall(s, p)) sureCatch(p, br, wild);
  }
  return { br, won };
}

// ───────────────────────── 圣光羽 ─────────────────────────
const SGY_ITEMS = [389, 390, 388];
const SGY_RACES = [762, 763];
const SGY_GOT = [50, 40, 40];
const SGY_LEVEL = [100, 80, 80];
const SGY_GIFT = [[20, 20, 15], [60, 50, 50], [110, 90, 90], [160, 150, 150]];
const SGY_GAMES = 5;
const SGY_LEVEL_UPS = 2;
const SGY_LEVEL_STEP = 5;
const MAX_GIFT = 4;
/** RECONSTRUCTED: the most of each item one game gives. */
const GAME_MOST = 30;
const items = (ids: number[], ns: number[]): Line[] => ids.map((id, k) => [ITEM, id, ns[k]]);

function installShengGuangYu(w: World, send: Send, pay: Pay): void {
  const ext = (cmd: string, h: Handler) => w.on(`ActivityExtension.37_75_${cmd}`, h);
  const info = (r: Spaces["sgy"]) => ({ cp: r.cp, pc: r.pc, lc: r.lc, lcd: r.lcd, gcd: r.gcd });
  ext("1", (s, p) => send(s, "37_75_1", { info: info(spacesOf(p, w.now().getTime()).sgy) }));
  ext("2", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sgy;
    if (!r.cp) {
      const need = items(SGY_ITEMS, SGY_GOT);
      if (!has(p, need)) return send(s, "37_75_2", { r: 23 });
      change(s, p, take(need));
      r.cp = true;
      await w.save(p);
    }
    send(s, "37_75_2", { r: 1 });
  });
  ext("3", async (s, p, params) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).sgy;
    const pet = petOf(p, Number((params as Q)?.pi) || 0, SGY_RACES);
    const need = items(SGY_ITEMS, SGY_LEVEL);
    // (ResultConst: 35 目标不存在, 36 已经满级, 14 超过来源每日限制, 24 CD中, 23 数量不足)
    if (!pet) return send(s, "37_75_3", { r: 35 });
    if (pet.lvl >= LEVEL_CAP) return send(s, "37_75_3", { r: 36 });
    if (r.lc >= SGY_LEVEL_UPS) return send(s, "37_75_3", { r: 14 });
    if (now < r.lcd) return send(s, "37_75_3", { r: 24 });
    if (!has(p, need)) return send(s, "37_75_3", { r: 23 });
    change(s, p, take(need));
    raiseLevels(s, p, pet.uid, SGY_LEVEL_STEP, LEVEL_CAP);
    r.lc += 1;
    if (r.lc < SGY_LEVEL_UPS) r.lcd = now + CD;
    await w.save(p);
    send(s, "37_75_3", { r: 1 });
  });
  ext("4", async (s, p, params) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).sgy;
    const pet = petOf(p, Number((params as Q)?.pi) || 0, SGY_RACES);
    if (!pet) return send(s, "37_75_4", { r: 35 });
    const gift = pet.gt ?? 0;
    if (gift >= MAX_GIFT) return send(s, "37_75_4", { r: 37 });
    if (now < r.gcd) return send(s, "37_75_4", { r: 24 });
    const need = items(SGY_ITEMS, SGY_GIFT[gift]);
    if (!has(p, need)) return send(s, "37_75_4", { r: 23 });
    change(s, p, take(need));
    pet.gt = gift + 1;
    if (pet.gt < MAX_GIFT) r.gcd = now + CD;
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 天赋");
    await w.save(p);
    send(s, "37_75_4", { r: 1 });
  });
  ext("5", async (s, p, params) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).sgy;
    const level = Boolean((params as Q)?.lcd);
    const until = level ? r.lcd : r.gcd;
    if (now < until && !pay(s, p, cdPrice(until, now))) return send(s, "37_75_5", { r: 32 });
    if (level) r.lcd = 0;
    else r.gcd = 0;
    await w.save(p);
    send(s, "37_75_5", { r: 1 });
  });
  ext("6", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = spacesOf(p, w.now().getTime()).sgy;
    if (r.pc >= SGY_GAMES) return send(s, "37_75_6", { r: 14 });
    const got = [q.m1, q.m2, q.m3].map((x) => Math.max(0, Math.min(GAME_MOST, Math.floor(Number(x) || 0))));
    r.pc += 1;
    const gives = items(SGY_ITEMS, got).filter(([, , n]) => n > 0);
    if (gives.length) change(s, p, gives, Number(q.ci) || 0);
    await w.save(p);
    send(s, "37_75_6", { r: 1 });
  });
  ext("7", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sgy;
    if (!pay(s, p, 8)) return send(s, "37_75_7", { r: 32 });
    r.pc = Math.max(0, r.pc - 1);
    await w.save(p);
    send(s, "37_75_7", { r: 1 });
  });
  ext("8", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sgy;
    if (!r.cp) return send(s, "37_75_8", { r: 35 });
    r.cp = false;
    const { br } = catchFight(s, p, 762, "光羽");
    await w.save(p);
    send(s, "37_75_8", { r: 1, br });
  });
}

// ───────────────────────── 暗影翼 ─────────────────────────
const SW_RACES = [770, 771];
const SW_TRIALS = 5;
const SW_STEPS = 5;
const SW_EGG = 155;
/** RECONSTRUCTED: the rewards of the first four passes (the panel's ×300, ×2, ×4, ×500). */
const SW_STEP_REWARDS: Line[] = [[MONEY, JIN_BI, 300], [ITEM, SUPER_EXP_FRUIT, 2], [ITEM, BIG_EXP_FRUIT, 4], [MONEY, JIN_BI, 500]];
/** ShadowWingConfig.UpdateScoreConfigList: the balls broken, the levels they give, a new life's price. */
const SW_TRAINING = [{ score: 30, level: 3, cost: 1 }, { score: 50, level: 5, cost: 2 }, { score: 80, level: 8, cost: 3 }, { score: 100, level: 10, cost: 3 }];

function swLevels(score: number): number {
  for (let k = SW_TRAINING.length - 1; k >= 0; k--) if (score >= SW_TRAINING[k].score) return SW_TRAINING[k].level;
  return 0;
}

function installShadowWing(w: World, send: Send, pay: Pay): void {
  const ext = (cmd: string, h: Handler) => w.on(`ActivityExtension.37_76_${cmd}`, h);
  ext("1", (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sw;
    send(s, "37_76_1", { i: { gi: { uc: r.uc, sc: r.sc, cd: r.cd }, lui: { hs: r.hs, hd: r.hd } } });
  });
  ext("2", async (s, p) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).sw;
    // (ShadowWingResultHelper: −1 没有机会了, −2 还在CD中, −3 没有开始过游戏)
    if (r.uc >= SW_TRIALS) return send(s, "37_76_2", { r: -1 });
    if (now < r.cd) return send(s, "37_76_2", { r: -2 });
    r.uc += 1;
    r.on = true;
    await w.save(p);
    send(s, "37_76_2", { r: 1 });
  });
  ext("3", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const now = w.now().getTime();
    const r = spacesOf(p, now).sw;
    if (!r.on) return send(s, "37_76_3", { r: -3 });
    r.on = false;
    const set = Number(q.ci) || 0;
    if (q.is === true || q.is === "true" || q.is === 1) {
      // the client's own count (ShadowWingControl.end_Get): from none or all five, the first again
      r.sc = r.sc <= 0 ? 1 : r.sc + 1;
      if (r.sc >= SW_STEPS) {
        r.sc = -1;
        giveEgg(s, p, SW_EGG, set);
      } else change(s, p, [SW_STEP_REWARDS[r.sc - 1]], set);
    }
    if (r.uc < SW_TRIALS) r.cd = now + CD;
    await w.save(p);
    send(s, "37_76_3", { r: 1 });
  });
  ext("4", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sw;
    if (!pay(s, p, 10)) return send(s, "37_76_4", { r: 32 });
    r.uc = Math.max(0, r.uc - 1);
    r.cd = 0;
    await w.save(p);
    send(s, "37_76_4", { r: 1 });
  });
  ext("5", async (s, p) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).sw;
    if (now < r.cd && !pay(s, p, cdPrice(r.cd, now))) return send(s, "37_76_5", { r: 32 });
    r.cd = 0;
    await w.save(p);
    send(s, "37_76_5", { r: 1 });
  });
  ext("6", async (s, p, params) => {
    const n = Math.max(0, Math.floor(Number((params as Q)?.n) || 0));
    if (!n || !pay(s, p, n)) return send(s, "37_76_6", { r: 32 });
    await w.save(p);
    send(s, "37_76_6", { r: 1 });
  });
  ext("7", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sw;
    // (−1 没有机会了, −9 no 精灵 following, −10 not 影翼 or 暗影翼, −11 levelled up already)
    if (r.hs || r.hd) return send(s, "37_76_7", { r: -1 });
    if (!Number(p.record.followPet ?? 0)) return send(s, "37_76_7", { r: -9 });
    const pet = followOf(p, SW_RACES);
    if (!pet) return send(s, "37_76_7", { r: -10 });
    if (pet.lvl >= LEVEL_CAP) return send(s, "37_76_7", { r: -11 });
    r.hs = true;
    await w.save(p);
    send(s, "37_76_7", { r: 1 });
  });
  ext("8", async (s, p, params) => {
    const r = spacesOf(p, w.now().getTime()).sw;
    if (!r.hs) return send(s, "37_76_8", { r: -3 });
    r.hs = false;
    r.hd = true;
    const pet = followOf(p, SW_RACES);
    const result = pet ? raiseLevels(s, p, pet.uid, swLevels(Number((params as Q)?.c) || 0), LEVEL_CAP) : undefined;
    await w.save(p);
    send(s, "37_76_8", { r: 1, rge: Boolean(result), pi: result ? [result] : [] });
  });
  ext("9", async (s, p, params) => {
    const id = Math.floor(Number((params as Q)?.id) || 0);
    const cost = SW_TRAINING[Math.max(0, Math.min(SW_TRAINING.length - 1, id - 1))].cost;
    if (!pay(s, p, cost)) return send(s, "37_76_9", { r: 32 });
    await w.save(p);
    send(s, "37_76_9", { r: 1 });
  });
}

// ───────────────────────── 疾雷刃 ─────────────────────────
const JLR_ITEM = 398;
const JLR_RACES = [781, 782];
const JLR_GAMES = 5;
const JLR_OPEN = 4;
const JLR_DAILY_LEVELS = 10;

function installJiLeiRen(w: World, send: Send, pay: Pay): void {
  const ext = (cmd: string, h: Handler) => w.on(`ActivityExtension.37_80_${cmd}`, h);
  ext("1", (s, p) => {
    const r = spacesOf(p, w.now().getTime()).jlr;
    send(s, "37_80_1", { uc: r.uc, il: r.il, ip: r.ip });
  });
  ext("2", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).jlr;
    // (JLRResultHelper: −1 没有次数, −2 没有开启, −6 精灵不对, −7 已经满级, −10 材料不足)
    if (r.uc >= JLR_GAMES) return send(s, "37_80_2", { r: -1 });
    r.uc += 1;
    r.on = true;
    await w.save(p);
    send(s, "37_80_2", { r: 1 });
  });
  ext("3", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = spacesOf(p, w.now().getTime()).jlr;
    if (!r.on) return send(s, "37_80_3", { r: -2 });
    r.on = false;
    const n = Math.max(0, Math.min(GAME_MOST, Math.floor(Number(q.n) || 0)));
    if (n) change(s, p, [[ITEM, JLR_ITEM, n]], Number(q.ci) || 0);
    await w.save(p);
    send(s, "37_80_3", { r: 1 });
  });
  ext("4", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).jlr;
    if (!pay(s, p, 4)) return send(s, "37_80_4", { r: 32 });
    r.uc = Math.max(0, r.uc - 1);
    await w.save(p);
    send(s, "37_80_4", { r: 1 });
  });
  ext("5", (s) => send(s, "37_80_5", { r: 1 }));
  ext("6", async (s, p, params) => {
    const r = spacesOf(p, w.now().getTime()).jlr;
    const set = Number((params as Q)?.ci) || 0;
    if (amountOf(p, ITEM, JLR_ITEM) < JLR_OPEN) return send(s, "37_80_6", { r: -10 });
    change(s, p, [[ITEM, JLR_ITEM, -JLR_OPEN]]);
    const i = r.ip ? 1 + Math.floor(Math.random() * 2) : 1 + Math.floor(Math.random() * 3);
    if (i === 1) change(s, p, [[ITEM, BIG_EXP_FRUIT, 2]], set);
    else if (i === 2) change(s, p, [[MONEY, JIN_BI, 200]], set);
    else r.ip = true;
    await w.save(p);
    send(s, "37_80_6", { r: 1, i, ip: r.ip });
  });
  ext("7", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = spacesOf(p, w.now().getTime()).jlr;
    const pet = petOf(p, Number(q.pi) || 0, JLR_RACES);
    if (!pet) return send(s, "37_80_7", { r: -6 });
    const n = Math.min(Math.floor(Number(q.n) || 0), amountOf(p, ITEM, JLR_ITEM), JLR_DAILY_LEVELS - r.il, LEVEL_CAP - pet.lvl);
    if (pet.lvl >= LEVEL_CAP || r.il >= JLR_DAILY_LEVELS) return send(s, "37_80_7", { r: -7 });
    if (n <= 0) return send(s, "37_80_7", { r: -10 });
    change(s, p, [[ITEM, JLR_ITEM, -n]], Number(q.ci) || 0);
    r.il += n;
    const result = raiseLevels(s, p, pet.uid, n, LEVEL_CAP);
    await w.save(p);
    send(s, "37_80_7", { r: 1, i: result ? [result] : [] });
  });
  ext("8", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).jlr;
    if (!r.ip) return send(s, "37_80_8", { r: -2 });
    const { br, won } = catchFight(s, p, 781, "雷刃");
    if (won) r.ip = false;
    await w.save(p);
    send(s, "37_80_8", { r: 1, br });
  });
}

// ───────────────────────── 冰封盾 ─────────────────────────
const ICE_ITEM = 399;
const ICE_RACES = [793, 794];
const ICE_GAMES = 7;
const ICE_TURN = 10;
const ICE_FULL = 12;
const ICE_LEVEL_TURN = 35;
const ICE_LEVEL_MOST = 10;
const ICE_GIFT = [10, 30, 50, 80];
const FURTURESPACE = 183;

function installIceShield(w: World, send: Send, pay: Pay): void {
  const ext = (cmd: string, h: Handler) => w.on(`ActivityExtension.37_81_${cmd}`, h);
  ext("1", (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    send(s, "37_81_1", { inf: { hdgc: r.gc, cd: r.cd, hluc: r.luc, cp: r.cp, cp_lv: r.cpLv } });
  });
  ext("2", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    // (IceShieldRltHelper: −1 没有次数, −2 没有开启, −6 钻石不足, −7 已经可以捕捉了, −8 材料不足,
    //  −9 达到每日升级上限, −12 不是冰封盾, −13 达到升级最高等级, −14 CD中, −15 达到最高天赋限制,
    //  −17 当前没CD, −18 还没达到捕捉要求, −19 已经能升级了, −20 还没达到升级要求)
    if (r.gc >= ICE_GAMES) return send(s, "37_81_2", { r: -1 });
    r.gc += 1;
    r.on = true;
    await w.save(p);
    send(s, "37_81_2", { r: 1 });
  });
  ext("3", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = spacesOf(p, w.now().getTime()).ice;
    if (!r.on) return send(s, "37_81_3", { r: -2 });
    r.on = false;
    const n = Math.max(0, Math.min(GAME_MOST, Math.floor(Number(q.gc) || 0)));
    if (n) change(s, p, [[ITEM, ICE_ITEM, n]], Number(q.ci) || 0);
    await w.save(p);
    send(s, "37_81_3", { r: 1 });
  });
  ext("4", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    if (!pay(s, p, 5)) return send(s, "37_81_4", { r: -6 });
    r.gc = Math.max(0, r.gc - 1);
    await w.save(p);
    send(s, "37_81_4", { r: 1 });
  });
  ext("5", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    if (r.cp >= ICE_FULL) return send(s, "37_81_5", { r: -7 });
    if (amountOf(p, ITEM, ICE_ITEM) < ICE_TURN) return send(s, "37_81_5", { r: -8 });
    change(s, p, [[ITEM, ICE_ITEM, -ICE_TURN]]);
    const incP = Math.min(ICE_FULL - r.cp, 1 + Math.floor(Math.random() * 3));
    r.cp += incP;
    await w.save(p);
    send(s, "37_81_5", { r: 1, incP });
  });
  ext("6", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    if (r.cp < ICE_FULL) return send(s, "37_81_6", { r: -18 });
    r.cp = 0;
    r.out = true;
    await w.save(p);
    send(s, "37_81_6", { r: 1 });
  });
  // the fight the client asks for next: 冰甲 as the wild fight 3 of 未来空间
  onWildFight(FURTURESPACE, 3, async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    if (!r.out) return void s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br: { "2r": "冰甲还没有出现" } }), "2_3_0 none");
    const { br, won } = catchFight(s, p, 793, "冰甲");
    if (won) r.out = false;
    await w.save(p);
    s.sendBytes(S.ext({ _cmd: "2_3_0", mi: 0, br }), "2_3_0 冰甲");
  });
  ext("7", async (s, p, params) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    const pet = petOf(p, Number((params as Q)?.pi) || 0, ICE_RACES);
    if (r.cpLv <= 0) return send(s, "37_81_7", { r: -20 });
    if (!pet) return send(s, "37_81_7", { r: -12 });
    if (pet.lvl >= LEVEL_CAP) return send(s, "37_81_7", { r: -13 });
    const inl = Math.min(r.cpLv, LEVEL_CAP - pet.lvl);
    r.cpLv = 0;
    const result = raiseLevels(s, p, pet.uid, inl, LEVEL_CAP);
    await w.save(p);
    send(s, "37_81_7", { r: 1, lu: result ? [result] : [], inl });
  });
  ext("8", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    if (!pay(s, p, 6)) return send(s, "37_81_8", { r: -6 });
    r.luc = Math.max(0, r.luc - 1);
    await w.save(p);
    send(s, "37_81_8", { r: 1 });
  });
  ext("9", async (s, p, params) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).ice;
    const pet = petOf(p, Number((params as Q)?.pi) || 0, ICE_RACES);
    if (!pet) return send(s, "37_81_9", { r: -12 });
    const gift = pet.gt ?? 0;
    if (gift >= MAX_GIFT) return send(s, "37_81_9", { r: -15 });
    if (now < r.cd) return send(s, "37_81_9", { r: -14 });
    if (amountOf(p, ITEM, ICE_ITEM) < ICE_GIFT[gift]) return send(s, "37_81_9", { r: -8 });
    change(s, p, [[ITEM, ICE_ITEM, -ICE_GIFT[gift]]]);
    pet.gt = gift + 1;
    r.cd = now + CD;
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 天赋");
    await w.save(p);
    send(s, "37_81_9", { r: 1 });
  });
  ext("10", async (s, p) => {
    const now = w.now().getTime();
    const r = spacesOf(p, now).ice;
    if (now >= r.cd) return send(s, "37_81_10", { r: -17 });
    if (!pay(s, p, cdPrice(r.cd, now))) return send(s, "37_81_10", { r: -6 });
    r.cd = 0;
    await w.save(p);
    send(s, "37_81_10", { r: 1 });
  });
  ext("11", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).ice;
    if (r.luc > 0) return send(s, "37_81_11", { r: -9 });
    if (r.cpLv > 0) return send(s, "37_81_11", { r: -19 });
    if (amountOf(p, ITEM, ICE_ITEM) < ICE_LEVEL_TURN) return send(s, "37_81_11", { r: -8 });
    change(s, p, [[ITEM, ICE_ITEM, -ICE_LEVEL_TURN]]);
    const incp = 1 + Math.floor(Math.random() * ICE_LEVEL_MOST);
    r.cpLv += incp;
    r.luc += 1;
    await w.save(p);
    send(s, "37_81_11", { r: 1, incp });
  });
}

// ───────────────────────── 空间创造者 ─────────────────────────
const SC_SLOTS = [SGY_RACES, SW_RACES, JLR_RACES, ICE_RACES];
const SC_LEVEL = 50;
const SC_POWER = 12000;
const SC_STONE = 400;
const SC_POINTS = 100;
const SC_BUFF_PRICE = 30;
const SC_PET = 795;
const PHASE_ATTACK = 2;
const PHASE_DEFEND = 3;
const PHASE_ALL = 4;
/** RECONSTRUCTED: the challenges' 空间创造者 (level, strengths) and the five rounds of the first two. */
const SC_BOSS: Record<number, { lvl: number; atk: number; dfn: number; hp: number }> = {
  [PHASE_ATTACK]: { lvl: 70, atk: 1.6, dfn: 1, hp: 1.2 },
  [PHASE_DEFEND]: { lvl: 70, atk: 0.8, dfn: 2, hp: 1.6 },
  [PHASE_ALL]: { lvl: 75, atk: 1.4, dfn: 1.5, hp: 1.6 },
};
const SC_ROUNDS = 5;

function installSpaceCreater(w: World, send: Send, pay: Pay): void {
  const ext = (cmd: string, h: Handler) => w.on(`ActivityExtension.37_82_${cmd}`, h);
  const info = (r: Spaces["sc"]) => ({
    ui: { sifs: r.slots.map((pi) => ({ pi })), p: r.p, vbf: r.vbf, ssf: r.ssf, swf: r.swf, da: r.da, dd: r.dd, hd: r.hd },
    hg: r.hg,
  });
  /** The slots' 精灵 still in the bag and fit (50 or more, of their pair). */
  const slotted = (p: PlayerState, r: Spaces["sc"]) =>
    r.slots.map((uid, k) => (uid ? petOf(p, uid, SC_SLOTS[k]) : undefined)).filter((x): x is OwnedPet => !!x && x.lvl >= SC_LEVEL);
  ext("1", (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sc;
    // a slot whose 精灵 has gone (released, given away) is empty again
    r.slots = r.slots.map((uid, k) => (uid && petOf(p, uid, SC_SLOTS[k]) ? uid : 0));
    if (!r.hg && r.p === 0 && battlePowerOf(p) < SC_POWER) return send(s, "37_82_1", { r: -26 });
    send(s, "37_82_1", { r: 1, ...info(r) });
  });
  ext("2", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = spacesOf(p, w.now().getTime()).sc;
    const k = Math.floor(Number(q.sid) || 0) - 1;
    const pet = k >= 0 && k < 4 ? petOf(p, Number(q.pi) || 0, SC_SLOTS[k]) : undefined;
    // (ResultConst: 35 目标不存在, 36 … the level: 38 数量有误 is no better; 35 for both)
    if (!pet || pet.lvl < SC_LEVEL || r.slots.includes(pet.uid)) return send(s, "37_82_2", { r: 35 });
    r.slots[k] = pet.uid;
    await w.save(p);
    send(s, "37_82_2", { r: 1 });
  });
  ext("3", async (s, p, params) => {
    const r = spacesOf(p, w.now().getTime()).sc;
    const k = Math.floor(Number((params as Q)?.sid) || 0) - 1;
    if (k >= 0 && k < 4) r.slots[k] = 0;
    await w.save(p);
    send(s, "37_82_3", { r: 1 });
  });
  ext("4", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sc;
    if (r.p >= 1) return send(s, "37_82_4", { r: 1 });
    const four = slotted(p, r);
    if (four.length < 4) return send(s, "37_82_4", { r: 35 });
    // the four 精灵 go into 空间创造者
    const gone = new Set(four.map((x) => x.uid));
    const bag = bagOf(p);
    for (let k = bag.length - 1; k >= 0; k--) if (gone.has(bag[k].uid)) bag.splice(k, 1);
    if (gone.has(Number(p.record.followPet ?? 0))) p.record.followPet = 0;
    r.slots = [0, 0, 0, 0];
    r.p = 1;
    s.sendBytes(S.ext({ _cmd: "2_1_2", ...bagMessageOf(p) }), "2_1_2 bag");
    await w.save(p);
    send(s, "37_82_4", { r: 1 });
  });
  ext("5", async (s, p) => {
    const r = spacesOf(p, w.now().getTime()).sc;
    // (−? not a VIP: the panel only offers it to a VIP; ResultConst 30 只有VIP才能购买)
    if (!vipOf(p, w.now().getTime())) return send(s, "37_82_5", { r: 30 });
    r.vbf = true;
    await w.save(p);
    send(s, "37_82_5", { r: 1 });
  });
  const buff = (cmd: string, key: "ssf" | "swf") =>
    ext(cmd, async (s, p) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      if (!r[key]) {
        if (!pay(s, p, SC_BUFF_PRICE)) return send(s, `37_82_${cmd}`, { r: 32 });
        r[key] = true;
        await w.save(p);
      }
      send(s, `37_82_${cmd}`, { r: 1 });
    });
  buff("6", "ssf");
  buff("7", "swf");
  const inject = (cmd: string, key: "da" | "dd") =>
    ext(cmd, async (s, p, params) => {
      const r = spacesOf(p, w.now().getTime()).sc;
      const dc = Math.min(Math.floor(Number((params as Q)?.dc) || 0), SC_POINTS - r[key]);
      if (dc <= 0) return send(s, `37_82_${cmd}`, { r: 37 });
      if (amountOf(p, ITEM, SC_STONE) < dc) return send(s, `37_82_${cmd}`, { r: 23 });
      change(s, p, [[ITEM, SC_STONE, -dc]]);
      r[key] += dc;
      await w.save(p);
      send(s, `37_82_${cmd}`, { r: 1 });
    });
  inject("8", "da");
  inject("9", "dd");
  ext("10", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const r = spacesOf(p, w.now().getTime()).sc;
    const tp = Math.floor(Number(q.tp) || r.p + 1);
    if (r.hg || r.p < 1 || tp !== r.p + 1 || !SC_BOSS[tp]) return send(s, "37_82_10", { r: 35 });
    if (r.hd) return send(s, "37_82_10", { r: 14 });
    const b = SC_BOSS[tp];
    // the blessings: VIP more hp, 创世剑 more damage, 创世盾 less damage taken (+20% each); 空间之石
    // weaken it by up to half (100 put)
    const me = sideOfPlayer(p);
    me.pets = me.pets.map((x) => ({ ...x, hpPct: r.vbf ? 1.2 : 1, atkPct: r.swf ? 1.2 : 1, dfnPct: r.ssf ? 1.2 : 1 }));
    const boss: PetSpec = {
      id: SC_PET, lvl: b.lvl, cell: 4,
      atkPct: b.atk * (1 - r.da / (2 * SC_POINTS)), dfnPct: b.dfn * (1 - r.dd / (2 * SC_POINTS)), hpPct: b.hp,
    };
    const rules = tp === PHASE_ATTACK ? { maxRounds: SC_ROUNDS, timeoutWinner: 0 as const }
      : tp === PHASE_DEFEND ? { maxRounds: SC_ROUNDS, timeoutWinner: 1 as const } : {};
    const { br, win } = fight(me, { name: "空间创造者", nick: "空间创造者", npc: true, pets: [boss] }, 100, p.room?.name ?? "hetispacefb", Date.now(), rules);
    if (win === 0) {
      r.p = tp;
      r.hd = true;
      if (tp >= PHASE_ALL) {
        r.hg = true;
        if (givePet(s, p, SC_PET, 1)) announce(s, [[TYPE_PET, SC_PET, 1]], Number(q.ci) || 0);
      }
    }
    await w.save(p);
    send(s, "37_82_10", { r: 1, br });
  });
}

/** The bag message (battle.ts's, read here so that this module needs no more of its insides). */
function bagMessageOf(p: PlayerState) {
  const { bag, rest } = bagAndWarehouse(p);
  const all = [...bag, ...rest];
  return { ppc: 6, pps: [bag.map((x) => x.uid).join("#"), rest.map((x) => x.uid).join("#"), ""], pl: all.map(petWire), plo: [], fpid: Number(p.record.followPet ?? 0) };
}

type Send = (s: Session, cmd: string, body: Record<string, unknown>) => void;
type Pay = (s: Session, p: PlayerState, n: number) => boolean;
type Handler = (s: Session, p: PlayerState, params: unknown) => void | Promise<void>;

export function installSpaces(w: World): void {
  const send: Send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 空间`);
  const pay: Pay = (s, p, n) => {
    if (n <= 0) return true;
    if (amountOf(p, MONEY, DIAMOND) < n) return false;
    change(s, p, [[MONEY, DIAMOND, -n]]);
    return true;
  };
  installShengGuangYu(w, send, pay);
  installShadowWing(w, send, pay);
  installJiLeiRen(w, send, pay);
  installIceShield(w, send, pay);
  installSpaceCreater(w, send, pay);
}
