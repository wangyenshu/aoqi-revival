// 黄金海岸's swimming pool (SwimmingExtension 31_*): the player and the 精灵 that follows them swim
// for the day's time, and the 精灵 gains experience. The 2014 scene script (iconfig of goldenbeach:
// interactext/swimmingpool) survives as a copy of 2019, with the 2014 pool of the scene: 更衣室,
// 告示牌, the beach and the water.
//
// What the client sends and reads (mmo.interact.ext.swimmingpool):
//   31_1  the day's info: { at seconds left today, asc the swimsuits bought (bit 1 normal, 2 deluxe),
//         de the double-experience drink bought, cbt more time can be bought, dtcst the day's
//         time } (SwimInfo.parseServerResponce);
//   31_2  { sc } buy a swimsuit (1, 2: 100 金币; 3, 4: 5 钻石, SwimClothCard's words): { r, sc };
//         the copy of 2019 no longer sells them (its cards only pick one), so any is worn;
//   31_3  the drink (5 钻石, the panel): { r };
//   31_4  more time (VIP 每天20分钟, the panel): { r, at, dtcst };
//   31_5  { sc } into the water: { r } (18: no 精灵 follows; 19: no such swimsuit; 16: no time);
//         the user variable "6" is the swimsuit (0 out of the water), which every player in the
//         room draws (SwimAvatarManager);
//   31_6  out of the water: { r, at };   31_7 { sc } wear another swimsuit: { r, sc };
//   31_8  pushed: out of the water ({ r: 16 } the day's time is up);
//   31_9  pushed: { ge, at } experience gained by the 精灵 that follows, and the time left (the
//         countdown starts again from it, SwimCountDownPanel).
// The experience is the bath house panel's own reckoning: every 6 seconds int(√level × 10) × 10 + 900,
// twice that (the panel's × 2), twice again with the drink. RECONSTRUCTED: the day's 30 minutes (the
// 2014 server's figure is not known), the 20 more for a VIP, the 30-second pushes.
import type { Session } from "../../core/emulator.ts";
import { bagOf, gainExp, petDef, petWire } from "./battle.ts";
import { MONEY, JIN_BI, amountOf, change } from "./materials.ts";
import { S } from "./protocol.ts";
import { setVar } from "./server.ts";
import type { PlayerState, World } from "./server.ts";
import { vipOf } from "./vip.ts";

const DIAMOND = 2;
const DAY_TIME = 30 * 60;
const VIP_TIME = 20 * 60;
/** The swimsuits: 1 and 2 the normal ones (100 金币), 3 and 4 the deluxe (5 钻石), as the cards' words say. */
const SUIT_PRICE: Record<number, [number, number]> = { 1: [JIN_BI, 100], 2: [JIN_BI, 100], 3: [DIAMOND, 5], 4: [DIAMOND, 5] };
const DRINK_PRICE = 5;
const TICK_S = 6;
const PUSH_MS = 30000;
const SWIM_VAR = "6";
const R = { OK: 1, NO_TIME: 16, HAS_DRINK: 11, HAS_SUIT: 12, NO_JINBI: 13, NO_DIAMOND: 14, NO_SUIT: 15, SWIMMING: 17, NO_PET: 18, NOT_SWIMMING: 20, MAX_BUY: 10 };

interface Swim {
  day: string;
  /** seconds used today */
  used: number;
  /** seconds bought today */
  bought: number;
  suits: number;
  drink: boolean;
  wear: number;
}

function chinaDate(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

function swimOf(p: PlayerState, now: Date): Swim {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  const r = ((acts.swimming as Swim) ??= { day: "", used: 0, bought: 0, suits: 0, drink: false, wear: 1 });
  if (r.day !== chinaDate(now)) Object.assign(r, { day: chinaDate(now), used: 0, bought: 0, drink: false });
  return r;
}

const total = (r: Swim) => DAY_TIME + r.bought;
const left = (r: Swim) => Math.max(0, total(r) - r.used);

/** The swimmers: the player's session, the time they went in, the timer. */
const swimming = new Map<PlayerState, { s: Session; since: number; counted: number; timer: ReturnType<typeof setInterval> }>();

export function installSwimming(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 游泳`);
  const nowMs = () => w.now().getTime();
  const info = (p: PlayerState, r: Swim) => ({
    at: left(r),
    asc: r.suits,
    de: r.drink,
    cbt: !!vipOf(p, nowMs()) && r.bought === 0,
    dtcst: total(r),
  });

  /** Counts the time swum since the last count and gives its experience; out when it is up. */
  const tick = async (p: PlayerState, final = false): Promise<void> => {
    const sw = swimming.get(p);
    if (!sw) return;
    const r = swimOf(p, w.now());
    const secs = Math.max(0, Math.floor((nowMs() - sw.counted) / 1000));
    const take = Math.min(secs, left(r));
    const ticks = Math.floor(take / TICK_S);
    if (ticks > 0 || final) {
      sw.counted += ticks * TICK_S * 1000;
      r.used += ticks * TICK_S;
      const pet = bagOf(p).find((x) => x.uid === p.record.followPet);
      if (pet && ticks > 0) {
        const per = (Math.floor(Math.sqrt(pet.lvl) * 10) * 10 + 900) * 2 * (r.drink ? 2 : 1);
        const ge = per * ticks;
        gainExp(p, [pet.uid], ge);
        if (petDef(pet.id)) sw.s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(pet)] }), "2_1_0 experience");
        send(sw.s, "31_9", { ge, at: left(r) });
      }
      await w.save(p);
    }
    if (left(r) <= 0 && !final) {
      stop(p);
      setVar(sw.s, p, SWIM_VAR, 0);
      send(sw.s, "31_8", { r: R.NO_TIME });
    }
  };
  const stop = (p: PlayerState) => {
    const sw = swimming.get(p);
    if (!sw) return;
    clearInterval(sw.timer);
    swimming.delete(p);
  };
  const leaveWater = async (p: PlayerState, s: Session) => {
    await tick(p, true);
    stop(p);
    setVar(s, p, SWIM_VAR, 0);
  };

  w.on("SwimmingExtension.31_1", (s, p) => {
    send(s, "31_1", info(p, swimOf(p, w.now())));
  });

  w.on("SwimmingExtension.31_2", async (s, p, params) => {
    const sc = Number((params as { sc?: unknown })?.sc) || 0;
    const r = swimOf(p, w.now());
    const price = SUIT_PRICE[sc];
    if (!price) return send(s, "31_2", { r: R.NO_SUIT, sc });
    if (r.suits & (1 << (sc - 1))) return send(s, "31_2", { r: R.HAS_SUIT, sc });
    const [money, n] = price;
    if (amountOf(p, MONEY, money) < n) return send(s, "31_2", { r: money === DIAMOND ? R.NO_DIAMOND : R.NO_JINBI, sc });
    change(s, p, [[MONEY, money, -n]], 0);
    r.suits |= 1 << (sc - 1);
    await w.save(p);
    send(s, "31_2", { r: R.OK, sc });
  });

  w.on("SwimmingExtension.31_3", async (s, p) => {
    const r = swimOf(p, w.now());
    if (r.drink) return send(s, "31_3", { r: R.HAS_DRINK });
    if (amountOf(p, MONEY, DIAMOND) < DRINK_PRICE) return send(s, "31_3", { r: R.NO_DIAMOND });
    change(s, p, [[MONEY, DIAMOND, -DRINK_PRICE]], 0);
    r.drink = true;
    await w.save(p);
    send(s, "31_3", { r: R.OK });
  });

  w.on("SwimmingExtension.31_4", async (s, p) => {
    const r = swimOf(p, w.now());
    if (!vipOf(p, nowMs()) || r.bought > 0) return send(s, "31_4", { r: R.MAX_BUY });
    r.bought += VIP_TIME;
    await w.save(p);
    send(s, "31_4", { r: R.OK, at: left(r), dtcst: total(r) });
  });

  w.on("SwimmingExtension.31_5", async (s, p, params) => {
    const sc = Number((params as { sc?: unknown })?.sc) || 0;
    const r = swimOf(p, w.now());
    if (swimming.has(p)) return send(s, "31_5", { r: R.SWIMMING });
    if (!p.record.followPet || !bagOf(p).some((x) => x.uid === p.record.followPet)) return send(s, "31_5", { r: R.NO_PET });
    if (!SUIT_PRICE[sc]) return send(s, "31_5", { r: R.NO_SUIT });
    if (left(r) <= 0) return send(s, "31_5", { r: R.NO_TIME });
    r.wear = sc;
    const since = nowMs();
    const timer = setInterval(() => {
      // gone from the pool's scene or the game: out of the water
      if (w.sessionOf(p) !== s || p.room?.name !== "goldenbeach") {
        void tick(p, true).then(() => stop(p));
        return;
      }
      void tick(p);
    }, PUSH_MS);
    swimming.set(p, { s, since, counted: since, timer });
    setVar(s, p, SWIM_VAR, sc);
    await w.save(p);
    send(s, "31_5", { r: R.OK });
  });

  w.on("SwimmingExtension.31_6", async (s, p) => {
    if (!swimming.has(p)) return send(s, "31_6", { r: R.NOT_SWIMMING, at: left(swimOf(p, w.now())) });
    await leaveWater(p, s);
    send(s, "31_6", { r: R.OK, at: left(swimOf(p, w.now())) });
  });

  w.on("SwimmingExtension.31_7", async (s, p, params) => {
    const sc = Number((params as { sc?: unknown })?.sc) || 0;
    const r = swimOf(p, w.now());
    if (!SUIT_PRICE[sc]) return send(s, "31_7", { r: R.NO_SUIT, sc });
    r.wear = sc;
    if (swimming.has(p)) setVar(s, p, SWIM_VAR, sc);
    await w.save(p);
    send(s, "31_7", { r: R.OK, sc });
  });
}
