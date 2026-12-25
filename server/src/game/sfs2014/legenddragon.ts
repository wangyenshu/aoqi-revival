// 传奇真龙 of 商业街 (ActivityExtension 37_229_*): five trials of the dragon, 金 木 水 火 土; who has
// passed all five gets the 精灵 传奇真龙 (1178). The 2014 script (iconfig of 商业街) survives only as
// a copy of 2016 (interactext/legenddragon/legenddragon), which the scene shows as the dragon of its
// 2014 picture (et_res, mmo.revival.ActivityInteract) and opens on a click.
//
// What the client sends and reads (mmo.interact.ext.legenddragon.control.LDClient, LDModel):
//   37_229_0  { ao: { gp got the 精灵, st [5 passed], bt 水 wins, ft fights used today, hpMin, hpMax
//             the 水 trial's damage range (in 万; the fight panel's lottery has the labels p2, p8,
//             p10, p20, p55) } };
//   37_229_1  { bi trial 0–4, ci } a fight: { br, iw won; 水: dhp the damage, hpMin, hpMax the next
//             range; 土: rd the rounds held }, and the 精灵 on ci when the last trial is passed;
//   37_229_2  { ci } the 精灵 for 328 钻石;  37_229_3 { bi, ci } a trial passed for its price in 钻石
//             (88 148 108 108 108), and the 精灵 when it was the last;
//   37_229_4  a new 水 range for 12 钻石: { hpMin, hpMax };  37_229_5 one more fight for 10 钻石.
// The prices, the 12 fights a day and the trials' rules are the client's (LegendDragonConfig and the
// fight panel's words: 金 only critical hits hurt it, 木 it heals 50000 a round, 水 three wins with
// the damage in the drawn range, 火 it burns all but 冰 and 水 精灵, 土 hold out six rounds).
// RECONSTRUCTED: the dragon's level and the fights themselves (the server's simple battle; its
// special rules are not played), the 水 ranges' upper ends.
import type { Session } from "../../core/emulator.ts";
import { bagAndWarehouse, bagOf, fight, givePet } from "./battle.ts";
import { MONEY, TYPE_PET, amountOf, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

const DIAMOND = 2;
const PET_ID = 1178;
const COST = [88, 148, 108, 108, 108];
const BUY_PET_COST = 328;
const RELOTTERY_COST = 12;
const BUY_TIMES_COST = 10;
const MAX_TIMES = 12;
const SHUI = 2;
const TU = 4;
/** The 水 trial's ranges (万): the lottery's labels and RECONSTRUCTED upper ends. */
const RANGES: [number, number][] = [[2, 8], [8, 20], [10, 30], [20, 55], [55, 60]];
/** The dragon's level in each trial (RECONSTRUCTED). */
const LEVEL = [60, 60, 65, 65, 70];

interface Dragon {
  gp: boolean;
  st: boolean[];
  bt: number;
  ft: number;
  day: string;
  range: number;
}

function chinaDate(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

function dragonOf(p: PlayerState, now: Date): Dragon {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  const r = ((acts.legenddragon as Dragon) ??= { gp: false, st: [false, false, false, false, false], bt: 0, ft: 0, day: "", range: 0 });
  if (r.day !== chinaDate(now)) {
    r.day = chinaDate(now);
    r.ft = 0;
  }
  return r;
}

function info(r: Dragon) {
  const [hpMin, hpMax] = RANGES[r.range] ?? RANGES[0];
  return { gp: r.gp, st: r.st, bt: r.bt, ft: r.ft, hpMin, hpMax };
}

export function installLegendDragon(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 传奇真龙`);
  type Q = Record<string, unknown>;
  const pay = (s: Session, p: PlayerState, n: number) => {
    if (amountOf(p, MONEY, DIAMOND) < n) return false;
    change(s, p, [[MONEY, DIAMOND, -n]], 0);
    return true;
  };
  const getPet = (s: Session, p: PlayerState, r: Dragon, set: number) => {
    if (r.gp) return;
    r.gp = true;
    if (givePet(s, p, PET_ID, 1)) announce(s, [[TYPE_PET, PET_ID, 1]], set);
  };
  const allPassed = (r: Dragon) => r.st.every(Boolean);

  w.on("ActivityExtension.37_229_0", (s, p) => {
    send(s, "37_229_0", { ao: info(dragonOf(p, w.now())) });
  });

  w.on("ActivityExtension.37_229_1", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const bi = Math.max(0, Math.min(4, Number(q.bi) || 0));
    const set = Number(q.ci) || 0;
    const r = dragonOf(p, w.now());
    if (r.ft >= MAX_TIMES) return send(s, "37_229_1", { r: 0 });
    r.ft += 1;
    const { bag } = bagAndWarehouse(p);
    const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((x) => ({ id: x.id, lvl: x.lvl, uid: x.uid })) };
    const foe = { name: "传奇真龙", nick: "传奇真龙", npc: true, pets: [{ id: PET_ID, lvl: LEVEL[bi] }] };
    const { br, win } = fight(me, foe, 1, p.room?.name ?? "business");
    const rl = ((br.fr as { rl: { pr: number }[] }[])[0]?.rl ?? []);
    const rounds = rl.length ? rl[rl.length - 1].pr : 0;
    const body: Record<string, unknown> = { br };
    let iw = win === 0;
    if (bi === SHUI) {
      const [lo, hi] = RANGES[r.range] ?? RANGES[0];
      const dhp = iw ? (lo + Math.random() * (hi - lo)) * 10000 : hi * 10000 + 1 + Math.random() * 50000;
      body.dhp = Math.round(dhp);
      if (iw) r.bt += 1;
      r.range = Math.floor(Math.random() * RANGES.length);
      const [hpMin, hpMax] = RANGES[r.range];
      Object.assign(body, { hpMin, hpMax });
      if (r.bt >= 3) r.st[SHUI] = true;
    } else {
      if (bi === TU) {
        iw = iw || rounds >= 6;
        body.rd = Math.max(rounds, iw ? 7 : 1);
      }
      if (iw) r.st[bi] = true;
    }
    body.iw = iw;
    if (allPassed(r)) getPet(s, p, r, set);
    await w.save(p);
    send(s, "37_229_1", body);
  });

  w.on("ActivityExtension.37_229_2", async (s, p, params) => {
    const r = dragonOf(p, w.now());
    if (r.gp) return send(s, "37_229_2", { r: 0 });
    if (!pay(s, p, BUY_PET_COST)) return send(s, "37_229_2", { r: 32 });
    r.st = [true, true, true, true, true];
    getPet(s, p, r, Number((params as Q)?.ci) || 0);
    await w.save(p);
    send(s, "37_229_2", {});
  });

  w.on("ActivityExtension.37_229_3", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const bi = Math.max(0, Math.min(4, Number(q.bi) || 0));
    const r = dragonOf(p, w.now());
    if (r.st[bi]) return send(s, "37_229_3", {});
    if (!pay(s, p, COST[bi])) return send(s, "37_229_3", { r: 32 });
    r.st[bi] = true;
    if (bi === SHUI) r.bt = Math.max(r.bt, 3);
    if (allPassed(r)) getPet(s, p, r, Number(q.ci) || 0);
    await w.save(p);
    send(s, "37_229_3", {});
  });

  w.on("ActivityExtension.37_229_4", async (s, p) => {
    const r = dragonOf(p, w.now());
    if (!pay(s, p, RELOTTERY_COST)) return send(s, "37_229_4", { r: 32 });
    r.range = Math.floor(Math.random() * RANGES.length);
    await w.save(p);
    const [hpMin, hpMax] = RANGES[r.range];
    send(s, "37_229_4", { hpMin, hpMax });
  });

  w.on("ActivityExtension.37_229_5", async (s, p) => {
    const r = dragonOf(p, w.now());
    if (!pay(s, p, BUY_TIMES_COST)) return send(s, "37_229_5", { r: 32 });
    r.ft = Math.max(0, r.ft - 1);
    await w.save(p);
    send(s, "37_229_5", {});
  });
}
