// Activities of the 2014 configuration (config.swf?140929 newactivityconfig) whose server side is
// written out here; the others get the empty answer of the shape their code reads
// (data/answers2014.json, tools/infer_answers.py), so that their panels open.
//
// 满级龙凤签到送 (longfenglottery, NewTempActivityExtension; its code: newactivityext/newact20140930/
// longfenglottery, LongFengLotteryClient): seven days from 2014-09-30, a sign-in each day.
//   90_157_1                      → {ao: {is: signed today, sc: days signed, hd/hp: 真龙/凤凰 given,
//                                         id/ip: their 神属 given}}
//   90_157_2 {ci, pi, index}      today's sign-in                    → {r: 1, result}
//   90_157_3 {ci, pi, index}      a missed day's sign-in for 30 钻石  → {r: 1, result} (r 32: too few 钻石)
// RECONSTRUCTED: the 2014 server's rewards are lost. A day's sign-in gives 1,000 金币; the special
// days of the code (LongFengLotteryConfig.SpecialBonusIndexs: the third and the seventh) give the
// 精灵 picked (pi 0: 传奇真龙 1178, 1: 浴火凤凰 1184, the code's PetInfoConfigs) at level 1, once each.
//
// 1钻经验步步高 (onediamondexp, on 奥奇广场; its code: newactivityext/newact20140930/onediamondexp,
// OneDiamondExpClient and its panels):
//   90_158_1                → {ao: {exp: the experience bought and not yet given, rc: the chances
//                              left today, times: the five rounds' multipliers (0: not played)}}
//   90_158_2                buying the 10,000 experience for 1 钻石 (a chance)     → {r: 1}
//   90_158_3                a round: ×1, ×2 or ×3 for 1, 3, 8, 29, 49 钻石        → {r: 1, times}
//   90_158_4 {pi}           the experience into 精灵 pi                        → {r: 1, result}
//   90_158_5                one more chance for 8 钻石                           → {r: 1}
// The prices are the code's (MainPanel._doubleDiamond, StartPanel); r 32: too few 钻石.
// Three chances a day (the panel: 每天3次机会). RECONSTRUCTED: the multiplier's odds (one in three each).
import type { Session } from "../../core/emulator.ts";
import { bagAndWarehouse, bagOf, fight, gainExp, givePet, petWire } from "./battle.ts";
import { ITEM, MONEY, TYPE_PET, amountOf, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

const JIN_BI = 1;
const DIAMOND = 2;

interface LongFeng {
  /** The days signed (0-based day numbers). */
  days: number[];
  /** The day of the last sign-in of the day itself (YYYY-MM-DD). */
  today?: string;
  /** The 精灵 given: 0 真龙, 1 凤凰. */
  pets: number[];
}

const LONGFENG_START = Date.UTC(2014, 8, 29, 16); // 2014-09-30 00:00 China time
const LONGFENG_DAYS = 7;
const LONGFENG_SPECIAL = [2, 6];
const LONGFENG_PETS = [1178, 1184];
const AFTER_SIGN_COST = 30;

function longfengOf(p: PlayerState): LongFeng {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  return ((acts.longfenglottery as LongFeng) ??= { days: [], pets: [] });
}

/** The activity's day number at `now` (−1 outside its seven days). */
export function longfengDay(now: Date): number {
  const d = Math.floor((now.getTime() - LONGFENG_START) / 86400000);
  return d >= 0 && d < LONGFENG_DAYS ? d : -1;
}

function chinaDate(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

function longfengInfo(p: PlayerState, now: Date) {
  const r = longfengOf(p);
  return {
    is: r.today === chinaDate(now) ? 1 : 0,
    sc: r.days.length,
    hd: r.pets.includes(0) ? 1 : 0,
    hp: r.pets.includes(1) ? 1 : 0,
    id: 0,
    ip: 0,
  };
}

function longfengSign(s: Session, p: PlayerState, now: Date, q: { ci?: unknown; pi?: unknown }, paid: boolean): Record<string, unknown> {
  const r = longfengOf(p);
  const day = longfengDay(now);
  if (day < 0) return { r: 0 };
  const ci = Number(q.ci) || 0;
  if (!paid) {
    if (r.today === chinaDate(now)) return { r: 0 };
    r.today = chinaDate(now);
  } else if (amountOf(p, MONEY, DIAMOND) < AFTER_SIGN_COST) {
    return { r: 32 };
  }
  // the next day not yet signed (the days are signed in their order, as the panel shows them)
  const index = r.days.length;
  if (index >= LONGFENG_DAYS) return { r: 0 };
  r.days.push(index);
  const list: [number, number, number][] = [];
  if (paid) list.push([MONEY, DIAMOND, -AFTER_SIGN_COST]);
  let result: unknown = { index };
  const pick = Number(q.pi) === 1 ? 1 : 0;
  if (LONGFENG_SPECIAL.includes(index) && !r.pets.includes(pick)) {
    r.pets.push(pick);
    const pet = givePet(s, p, LONGFENG_PETS[pick], 1);
    result = { index, pet: pet ? { id: pet.uid, r: pet.id } : null };
    if (list.length) change(s, p, list, ci);
  } else {
    list.push([MONEY, JIN_BI, 1000]);
    change(s, p, list, ci);
  }
  return { r: 1, result };
}

interface DiamondExp {
  exp: number;
  rc: number;
  times: number[];
  day: string;
}

const DOUBLE_PRICE = [1, 3, 8, 29, 49];
const DAILY_CHANCES = 3;

function diamondExpOf(p: PlayerState, now: Date): DiamondExp {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  const r = ((acts.onediamondexp as DiamondExp) ??= { exp: 0, rc: DAILY_CHANCES, times: [0, 0, 0, 0, 0], day: chinaDate(now) });
  if (r.day !== chinaDate(now)) {
    r.day = chinaDate(now);
    r.rc = Math.max(r.rc, DAILY_CHANCES);
  }
  return r;
}

function pay(s: Session, p: PlayerState, diamonds: number): boolean {
  if (amountOf(p, MONEY, DIAMOND) < diamonds) return false;
  change(s, p, [[MONEY, DIAMOND, -diamonds]], 0);
  return true;
}

function installDiamondExp(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 1钻经验`);
  w.on("NewTempActivityExtension.90_158_1", (s, p) => {
    const r = diamondExpOf(p, w.now());
    send(s, "90_158_1", { r: 1, ao: { exp: r.exp, rc: r.rc, times: r.times } });
  });
  w.on("NewTempActivityExtension.90_158_2", async (s, p) => {
    const r = diamondExpOf(p, w.now());
    if (r.rc <= 0) return send(s, "90_158_2", { r: 0 });
    if (!pay(s, p, 1)) return send(s, "90_158_2", { r: 32 });
    r.rc -= 1;
    r.exp = 10000;
    r.times = [0, 0, 0, 0, 0];
    await w.save(p);
    send(s, "90_158_2", { r: 1 });
  });
  w.on("NewTempActivityExtension.90_158_3", async (s, p) => {
    const r = diamondExpOf(p, w.now());
    const round = r.times.findIndex((x) => x <= 0);
    if (!r.exp || round < 0) return send(s, "90_158_3", { r: 0 });
    if (!pay(s, p, DOUBLE_PRICE[round])) return send(s, "90_158_3", { r: 32 });
    const times = 1 + Math.floor(Math.random() * 3);
    r.times[round] = times;
    r.exp *= times;
    await w.save(p);
    send(s, "90_158_3", { r: 1, times });
  });
  w.on("NewTempActivityExtension.90_158_4", async (s, p, params) => {
    const r = diamondExpOf(p, w.now());
    const pi = Number((params as { pi?: unknown })?.pi) || 0;
    if (!r.exp) return send(s, "90_158_4", { r: 0 });
    const result = gainExp(p, [pi], r.exp)[0];
    if (!result) return send(s, "90_158_4", { r: 2 });
    r.exp = 0;
    r.times = [0, 0, 0, 0, 0];
    const pet = bagOf(p).find((x) => x.uid === pi);
    if (pet) s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 level");
    await w.save(p);
    send(s, "90_158_4", { r: 1, result });
  });
  w.on("NewTempActivityExtension.90_158_5", async (s, p) => {
    const r = diamondExpOf(p, w.now());
    if (!pay(s, p, 8)) return send(s, "90_158_5", { r: 32 });
    r.rc += 1;
    await w.save(p);
    send(s, "90_158_5", { r: 1 });
  });
}


// 圣灵系列精灵 (newactivityext/newact20140829/holyspiritpet), 卡之灵 (spiritofcard: CardMainPanel,
// HolySpiritPetClientV3, NewTempActivityExtension 90_159_*): a card picks the boss (大吉, 吉, 小吉:
// HolySpiritPetConfig.BOSS_HP_ARR 5, 10, 20 万 HP), beating it (or 28 钻石, DIAMOND_GAIN_PET) gives the
// 精灵 卡之灵 (1520, the panel's PetDetailPanel), then a card of the wish gives one of the three gifts of
// GIFT_CARD_NAME_ARR (2000 金币, 16 超级经验果, 3 random 小学习力药水).
//   90_159_0            → {ao: {sm: 精灵 got, bs: gift taken, bsi: the boss (1–3)}}
//   90_159_3            the boss's card → {r: 1, bsi}
//   90_159_4 {ci}       the fight → {r: 1, br, win}
//   90_159_5 {ci}       28 钻石 instead of the fight → {r: 1} (r 32: too few 钻石)
//   90_159_6 {ci, bsi}  the gift of card bsi (0–2) → {r: 1}
// RECONSTRUCTED: the boss's odds (one in three each), its fighter (卡之灵 itself at level 40, 60 or 80
// by the boss's HP), the potions picked at random.
interface CardSpirit {
  sm: number;
  bs: number;
  bsi: number;
}
export const CARD_SPIRIT_PET = 1520;
const CARD_BOSS_LEVEL = [40, 60, 80];
const SMALL_POTIONS = [10, 13, 16, 19, 22, 25, 28, 48];
const SUPER_EXP_FRUIT = 7;

function cardOf(p: PlayerState): CardSpirit {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  return ((acts.holyspiritcard as CardSpirit) ??= { sm: 0, bs: 0, bsi: 0 });
}

function installCardSpirit(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 卡之灵`);
  const gotPet = (s: Session, p: PlayerState, set: number) => {
    const r = cardOf(p);
    r.sm = 1;
    if (givePet(s, p, CARD_SPIRIT_PET, 1)) announce(s, [[TYPE_PET, CARD_SPIRIT_PET, 1]], set);
  };
  w.on("NewTempActivityExtension.90_159_0", (s, p) => {
    const r = cardOf(p);
    send(s, "90_159_0", { r: 1, ao: { sm: r.sm, bs: r.bs, bsi: r.bsi, gf: 0, sd: 0 } });
  });
  w.on("NewTempActivityExtension.90_159_3", async (s, p) => {
    const r = cardOf(p);
    if (r.sm) return send(s, "90_159_3", { r: 1, bsi: r.bsi || 1 });
    r.bsi = 1 + Math.floor(Math.random() * 3);
    await w.save(p);
    send(s, "90_159_3", { r: 1, bsi: r.bsi });
  });
  w.on("NewTempActivityExtension.90_159_4", async (s, p, params) => {
    const r = cardOf(p);
    const set = Number((params as { ci?: unknown })?.ci) || 0;
    const boss = Math.min(3, Math.max(1, r.bsi || 1));
    const { bag } = bagAndWarehouse(p);
    const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) };
    const foe = { name: "卡之灵", nick: "卡之灵", npc: true, pets: [{ id: CARD_SPIRIT_PET, lvl: CARD_BOSS_LEVEL[boss - 1] }] };
    const { br, win } = fight(me, foe, 1, "holyheaven");
    if (win === 0 && !r.sm) gotPet(s, p, set);
    await w.save(p);
    send(s, "90_159_4", { r: 1, br, win });
  });
  w.on("NewTempActivityExtension.90_159_5", async (s, p, params) => {
    const r = cardOf(p);
    if (r.sm) return send(s, "90_159_5", { r: 1 });
    if (!pay(s, p, 28)) return send(s, "90_159_5", { r: 32 });
    gotPet(s, p, Number((params as { ci?: unknown })?.ci) || 0);
    await w.save(p);
    send(s, "90_159_5", { r: 1 });
  });
  w.on("NewTempActivityExtension.90_159_6", async (s, p, params) => {
    const r = cardOf(p);
    const q = (params ?? {}) as { ci?: unknown; bsi?: unknown };
    if (!r.sm || r.bs) return send(s, "90_159_6", { r: 0 });
    const set = Number(q.ci) || 0;
    const pick = Math.min(2, Math.max(0, Number(q.bsi) || 0));
    if (pick === 0) change(s, p, [[MONEY, JIN_BI, 2000]], set);
    else if (pick === 1) change(s, p, [[ITEM, SUPER_EXP_FRUIT, 16]], set);
    else {
      const got: Record<number, number> = {};
      for (let i = 0; i < 3; i++) {
        const id = SMALL_POTIONS[Math.floor(Math.random() * SMALL_POTIONS.length)];
        got[id] = (got[id] ?? 0) + 1;
      }
      change(s, p, Object.entries(got).map(([id, n]) => [ITEM, Number(id), n] as [number, number, number]), set);
    }
    r.bs = 1;
    await w.save(p);
    send(s, "90_159_6", { r: 1 });
  });
}

export function installActs2014(w: World): void {
  installDiamondExp(w);
  installCardSpirit(w);
  w.on("NewTempActivityExtension.90_157_1", (s, p) => {
    s.sendBytes(S.ext({ _cmd: "90_157_1", r: 1, ao: longfengInfo(p, w.now()) }), "90_157_1 龙凤签到");
  });
  for (const [cmd, paid] of [["90_157_2", false], ["90_157_3", true]] as const) {
    w.on(`NewTempActivityExtension.${cmd}`, async (s, p, params) => {
      const out = longfengSign(s, p, w.now(), (params ?? {}) as { ci?: unknown; pi?: unknown }, paid);
      await w.save(p);
      s.sendBytes(S.ext({ _cmd: cmd, ...out }), `${cmd} 龙凤签到`);
    });
  }
}
