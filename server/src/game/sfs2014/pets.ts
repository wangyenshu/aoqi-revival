// The 精灵 bag's actions (PetClient of pet/petdataservice, a later copy; the 2014 one is lost):
//   2_1_11 {pps: "id#id…", ppt: 0 bag / 1 warehouse}  the new order of one list; the answer is the
//                                         whole bag list (as 2_1_10) with r = 1
//   2_1_12 {id}                          the 精灵 that follows the player (0: none)
//   2_1_S                                the warehouse (the 小屋's 仓库: petwarehousev2, a later copy):
//                                         {ns: the warehouse's 精灵, rb: those marked to let go,
//                                         es: those marked 精英} (PetWarehouseInfo: id, ri, n, fr, lv,
//                                         gd the day had, pr)
//   2_1_R  {pi}                          one 精灵 of the warehouse in full ({p}, as in 2_1_10)
//   2_1_O  {pi, e} / 2_1_P {pi, f}       mark it 精英 / to let go (kept: elite, bye)
//   2_1_16 {id} / 2_1_17 / 2_1_18        heal one / all (for 金币) / all (free)
//   3_1_0  {t, id, n, ext: [pet]}        use n of an item (MaterialClient.useMaterial) on a 精灵; the
//                                         answer {r, t, id, n, p} carries in p the 精灵's experience
//                                         report (GainExpInfo.parseServerResponce), which the item-use
//                                         service (materialuse/materialuse_service) shows
// RECONSTRUCTED: the 2014 server is lost. The 精灵 of this revival are always at full health (a
// battle starts them so), so healing only answers. Of the items, those that give experience (the
// later bag's table of them, ItemConfig.ItemSwitchExp, for the item numbers of 2014) work.
import type { Session } from "../../core/emulator.ts";
import { bagAndWarehouse, bagMessage, bagOf, expToNext, gainExp, petWire } from "./battle.ts";
import { ITEM, amountOf, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

/** Experience one of each experience item gives (the later bag's ItemConfig.ItemSwitchExp, ids ≤ 1000). */
const EXP_ITEMS: Record<number, number> = {
  5: 1000, 6: 3000, 7: 5000, 8: 24152, 9: 48305, 159: 241527, 177: 200000, 198: 241527, 223: 241527, 228: 500,
  271: 600, 272: 1500, 273: 4000, 274: 7000, 275: 120763, 276: 481852, 320: 10000, 327: 10000, 344: 6000,
  349: 10000, 378: 10000, 403: 10000, 452: 10000, 453: 476962, 476: 5991680, 510: 5991680, 511: 476962,
  556: 241527, 586: 10000, 593: 1000000, 731: 1000000, 739: 20000, 974: 100000, 975: 2361903,
};

/**
 * The items that raise a 精灵 to a level (the item-use table of materialuse_service, useType 15:
 * 453 50级经验果, 511 秘宝50级经验果, "可让低于50级的精灵立即升到50级").
 */
const LEVEL_ITEMS: Record<number, number> = { 453: 50, 511: 50 };

export function expOfItem(id: number): number {
  return EXP_ITEMS[id] ?? 0;
}

/** The experience a 精灵 at `lvl` with `exp` needs to reach `to`. */
function expToLevel(lvl: number, exp: number, to: number): number {
  let need = -exp;
  for (let l = lvl; l < to; l++) need += expToNext(l);
  return Math.max(0, need);
}

export function installPets(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  w.on("PJXExtension.2_1_11", async (s, p, params) => {
    const q = (params ?? {}) as { pps?: unknown; ppt?: unknown };
    const ids = String(q.pps ?? "").split("#").filter(Boolean).map(Number);
    const all = bagOf(p);
    const byId = new Map(all.map((x) => [x.uid, x]));
    const listed = ids.map((i) => byId.get(i)).filter((x): x is NonNullable<typeof x> => !!x);
    const { bag, rest } = bagAndWarehouse(p);
    let order: typeof all;
    if (Number(q.ppt) === 1) {
      // the warehouse's new order (a 精灵 of the bag named here goes to the warehouse)
      for (const x of listed) x.wh = true;
      order = [...bag.filter((x) => !listed.includes(x)), ...listed, ...rest.filter((x) => !listed.includes(x))];
    } else {
      // the bag's new order: those named, at most six; one of the bag not named goes to the warehouse
      const nb = listed.slice(0, 6);
      if (!nb.length) return send(s, "2_1_11", { r: 0 });
      for (const x of bag) if (!nb.includes(x)) x.wh = true;
      for (const x of nb) x.wh = false;
      order = [...nb, ...all.filter((x) => !nb.includes(x))];
    }
    all.splice(0, all.length, ...order);
    if (p.record.followPet && !bagAndWarehouse(p).bag.some((x) => x.uid === p.record.followPet)) p.record.followPet = 0;
    send(s, "2_1_11", { r: 1, ...bagMessage(p) });
    await w.save(p);
  });
  w.on("PJXExtension.2_1_12", async (s, p, params) => {
    const id = Number((params as { id?: unknown }).id) || 0;
    p.record.followPet = bagAndWarehouse(p).bag.some((x) => x.uid === id) ? id : 0;
    send(s, "2_1_12", { r: 1, id: p.record.followPet });
    await w.save(p);
  });
  const brief = (x: ReturnType<typeof bagOf>[number]) => {
    const wire = petWire(x);
    return { id: wire.id, ri: wire.r, n: wire.n, fr: wire.fr, lv: wire.lv, gd: Number((x as { got?: number }).got ?? w.now().getTime()), pr: wire.pr };
  };
  w.on("PJXExtension.2_1_S", (s, p) => {
    const { rest } = bagAndWarehouse(p);
    const flag = (x: object, k: string) => (x as Record<string, unknown>)[k] === true;
    send(s, "2_1_S", {
      ns: rest.filter((x) => !flag(x, "elite") && !flag(x, "bye")).map(brief),
      rb: rest.filter((x) => flag(x, "bye")).map(brief),
      es: rest.filter((x) => flag(x, "elite") && !flag(x, "bye")).map(brief),
    });
  });
  w.on("PJXExtension.2_1_R", (s, p, params) => {
    const id = Number((params as { pi?: unknown }).pi) || 0;
    const x = bagOf(p).find((y) => y.uid === id);
    send(s, "2_1_R", x ? { r: 1, p: petWire(x) } : { r: 0 });
  });
  for (const [cmd, key, arg] of [["2_1_O", "elite", "e"], ["2_1_P", "bye", "f"]] as const) {
    w.on(`PJXExtension.${cmd}`, async (s, p, params) => {
      const q = (params ?? {}) as Record<string, unknown>;
      const x = bagOf(p).find((y) => y.uid === (Number(q.pi) || 0)) as unknown as Record<string, unknown> | undefined;
      if (x) x[key] = q[arg] === true || q[arg] === "true" || q[arg] === 1;
      send(s, cmd, { r: x ? 1 : 0 });
      await w.save(p);
    });
  }
  // The client keeps the hp a battle left its 精灵 with (the battle module sets it when the battle
  // ends); healing tells it their full hp again (2_1_0: the pet data service's property change,
  // which the bag shows), then answers.
  const healed = (s: Session, p: PlayerState, uids?: number[]) => {
    const pl = bagAndWarehouse(p).bag.filter((x) => !uids || uids.includes(x.uid)).map(petWire);
    if (pl.length) s.sendBytes(S.ext({ _cmd: "2_1_0", pl }), "2_1_0 healed");
  };
  w.on("PJXExtension.2_1_16", (s, p, params) => {
    const id = Number((params as { id?: unknown })?.id) || 0;
    healed(s, p, [id]);
    send(s, "2_1_16", { r: 1, id, c: 0 });
  });
  w.on("PJXExtension.2_1_17", (s, p) => {
    healed(s, p);
    send(s, "2_1_17", { r: 1, c: 0 });
  });
  w.on("PJXExtension.2_1_18", (s, p) => {
    healed(s, p);
    send(s, "2_1_18", { r: 1 });
  });
  w.on("MaterialExtension.3_1_0", async (s, p, params) => {
    const q = (params ?? {}) as { t?: unknown; id?: unknown; n?: unknown; ext?: unknown };
    const type = Number(q.t);
    const id = Number(q.id);
    const n = Math.max(1, Number(q.n) || 1);
    const pet = Number(Array.isArray(q.ext) ? q.ext[0] : 0);
    const x = bagOf(p).find((y) => y.uid === pet);
    const to = LEVEL_ITEMS[id];
    const gain = to ? (x && x.lvl < to ? expToLevel(x.lvl, x.exp ?? 0, to) : 0) : expOfItem(id) * n;
    if (type !== ITEM || !gain || !x || amountOf(p, ITEM, id) < n) {
      return send(s, "3_1_0", { r: 0, t: type, id, n: 0 });
    }
    const report = useExpItem(s, p, id, to ? 1 : n, pet, gain);
    send(s, "3_1_0", { r: 1, t: type, id, n: to ? 1 : n, p: report });
    await w.save(p);
  });
}

/** Takes the items, gives the experience; returns the 精灵's experience report. */
function useExpItem(s: Session, p: PlayerState, id: number, n: number, pet: number, gain: number): Record<string, unknown> | undefined {
  change(s, p, [[ITEM, id, -n]]);
  const [report] = gainExp(p, [pet], gain);
  const x = bagOf(p).find((y) => y.uid === pet);
  if (x) s.sendBytes(S.ext({ _cmd: "2_1_0", pl: [petWire(x)] }), "2_1_0 experience");
  return report;
}
