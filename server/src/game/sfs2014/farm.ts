// 家园: the 农场 (FarmExtension 42_*), as the farm module asks for it (farm/farmplant, a later copy:
// FarmPlantClient, FarmDatas, the VOs of mmo.farm.farmplant.entity; the 2014 one is lost).
//
//   42_1 / 42_2 {m}        the farm of player m: {g: {exp, lc, me, music, wt, w, wc, l: "lands"},
//                          li: plantings per land, cs: [crop]}
//   42_3 {m, ci}           one crop, again
//   42_4 {r: seed, h: land} planting: {res, exp, c: crop}
//   42_5 {c: crop}         digging a crop up: {res, c}
//   42_6 {m, ci, c}        picking: {res, exp, num, c, bs}; the harvest comes as items (change set c)
//   42_7 / 42_8 {m, ci}    weeding, killing pests: {res, exp, c}
//   42_9 {ci, item}        an item on a crop (fertiliser): {res, c}
//   42_10 {c, l, d}        opening land l: {res, exp}
//   42_15 {c}              picking every crop: {res, haos: [{landId, …}]}
//   42_20 {m}              the farm's guard: none
// A crop (UserPlant.parseData): ci its number, r the plant, hi the land, s the season, fc the
// harvest, rm its state (1 growing, 2 fruiting, 3 gone), gt the time it has grown (ms), p picked,
// gp its phase (0–4), pest, weed, me / mo / mmo doubled experience / harvest.
//
// RECONSTRUCTED: the 2014 farm server's rules are lost. Here a seed (data/seeds.json, from the
// client's PlantSeedData) grows for its time, gives its harvest (items) and experience when picked,
// and grows again for each season it has; a new farm has six of its sixteen lands open, more cost
// 金币 (1000 × the land's number past six); a new player has five each of three seeds.

import type { Session } from "../../core/emulator.ts";
import seedsData from "./data/seeds.json" with { type: "json" };
import { ITEM, JIN_BI, MONEY, amountOf, change, ownedOf } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

interface Seed {
  plant: number;
  name: string;
  level: number;
  seasons: number;
  minutes: number;
  exp: number;
  qty: number;
  out: number;
}
const SEEDS = seedsData as unknown as Record<string, Seed>;
const PLANT_SEED = 10;
const TOTAL_LANDS = 16;
const START_LANDS = 6;
const STARTING_SEEDS: [number, number][] = [[1, 5], [2, 5], [4, 5]];
// The farm levels of the client's table (library/materialdata PlantData.levels, a later copy) start
// with level 1 at 5 experience: a farm with less has no level, and the farm's bar (FarmMainInterface)
// and its fields (FarmPlantService) stop on it. A farm starts at level 1.
const LEVEL_1_EXP = 5;

interface Crop {
  ci: number;
  seed: number;
  land: number;
  season: number;
  since: number;
  pest: boolean;
  weed: boolean;
}
interface FarmRec {
  exp: number;
  lands: number[];
  next: number;
  crops: Crop[];
  planted: number[];
}

function farmOf(w: World, p: PlayerState): FarmRec {
  let f = p.record.farm as FarmRec | undefined;
  if (!f) {
    f = { exp: LEVEL_1_EXP, lands: Array.from({ length: START_LANDS }, (_, i) => i), next: 1, crops: [], planted: Array(TOTAL_LANDS).fill(0) };
    const owned = ownedOf(p);
    owned[PLANT_SEED] ??= {};
    for (const [id, n] of STARTING_SEEDS) owned[PLANT_SEED][id] = (owned[PLANT_SEED][id] ?? 0) + n;
    p.record.farm = f;
  }
  if (!(f.exp >= LEVEL_1_EXP)) f.exp = LEVEL_1_EXP;
  void w;
  return f;
}

function cropWire(w: World, c: Crop) {
  const seed = SEEDS[String(c.seed)];
  const need = (seed?.minutes ?? 30) * 60000;
  const grown = Math.max(0, w.now().getTime() - c.since);
  const fruit = grown >= need;
  return {
    ci: c.ci, r: seed?.plant ?? c.seed, hi: c.land, s: c.season, fc: fruit ? seed?.qty ?? 1 : 0, rm: fruit ? 2 : 1,
    gt: Math.min(grown, need), p: 0, gp: fruit ? 4 : Math.min(3, Math.floor((grown / need) * 4)), pest: c.pest, weed: c.weed, me: 0, mo: 0, mmo: 0,
  };
}

function globalInfo(f: FarmRec) {
  return { exp: f.exp, lc: f.lands.length, me: 0, music: false, wt: false, w: 0, wc: 0, l: f.lands.join(",") };
}

export function installFarm(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  const whole = (s: Session, p: PlayerState, cmd: string) => {
    const f = farmOf(w, p);
    send(s, cmd, { g: globalInfo(f), li: f.planted, cs: f.crops.map((c) => cropWire(w, c)) });
  };
  w.on("FarmExtension.42_1", async (s, p) => {
    const fresh = !p.record.farm;
    whole(s, p, "42_1");
    if (fresh) await w.save(p);
  });
  w.on("FarmExtension.42_2", (s, p) => whole(s, p, "42_2"));
  w.on("FarmExtension.42_3", (s, p, params) => {
    const c = farmOf(w, p).crops.find((x) => x.ci === Number((params as { ci?: unknown }).ci));
    send(s, "42_3", c ? { res: 1, c: cropWire(w, c) } : { res: -15 });
  });
  w.on("FarmExtension.42_4", async (s, p, params) => {
    const q = (params ?? {}) as { r?: unknown; h?: unknown };
    const f = farmOf(w, p);
    const seedId = Number(q.r);
    const land = Number(q.h);
    const seed = SEEDS[String(seedId)];
    let res = 1;
    if (!seed) res = -14;
    else if (!f.lands.includes(land)) res = -8;
    else if (f.crops.some((c) => c.land === land)) res = -7;
    else if (amountOf(p, PLANT_SEED, seedId) <= 0) res = -13;
    if (res !== 1) {
      send(s, "42_4", { res });
      return;
    }
    change(s, p, [[PLANT_SEED, seedId, -1]]);
    const crop: Crop = { ci: f.next++, seed: seedId, land, season: 1, since: w.now().getTime(), pest: false, weed: false };
    f.crops.push(crop);
    f.planted[land] = (f.planted[land] ?? 0) + 1;
    f.exp += 1;
    send(s, "42_4", { res: 1, exp: 1, c: cropWire(w, crop) });
    await w.save(p);
  });
  w.on("FarmExtension.42_5", async (s, p, params) => {
    const f = farmOf(w, p);
    const i = f.crops.findIndex((x) => x.ci === Number((params as { c?: unknown }).c));
    if (i < 0) {
      send(s, "42_5", { res: -15 });
      return;
    }
    const [c] = f.crops.splice(i, 1);
    send(s, "42_5", { res: 1, c: { ...cropWire(w, c), rm: 3 } });
    await w.save(p);
  });
  const pick = (s: Session, p: PlayerState, c: Crop, set: number): { res: number; exp: number; num: number } => {
    const f = farmOf(w, p);
    const seed = SEEDS[String(c.seed)];
    const wire = cropWire(w, c);
    if (!seed || wire.rm !== 2) return { res: -9, exp: 0, num: 0 };
    change(s, p, [[ITEM, seed.out, seed.qty]], set);
    f.exp += seed.exp;
    if (c.season < seed.seasons) {
      c.season += 1;
      c.since = w.now().getTime();
    } else f.crops.splice(f.crops.indexOf(c), 1);
    return { res: 1, exp: seed.exp, num: seed.qty };
  };
  w.on("FarmExtension.42_6", async (s, p, params) => {
    const q = (params ?? {}) as { ci?: unknown; c?: unknown };
    const f = farmOf(w, p);
    const c = f.crops.find((x) => x.ci === Number(q.ci));
    if (!c) {
      send(s, "42_6", { res: -15 });
      return;
    }
    const r = pick(s, p, c, Number(q.c) || 0);
    const after = f.crops.includes(c) ? cropWire(w, c) : { ...cropWire(w, c), rm: 3 };
    send(s, "42_6", { ...r, c: after, bs: 0 });
    if (r.res === 1) await w.save(p);
  });
  const tend = (cmd: string, field: "pest" | "weed") =>
    w.on(`FarmExtension.${cmd}`, async (s, p, params) => {
      const c = farmOf(w, p).crops.find((x) => x.ci === Number((params as { ci?: unknown }).ci));
      if (!c) {
        send(s, cmd, { res: -15 });
        return;
      }
      if (!c[field]) {
        send(s, cmd, { res: field === "pest" ? -2 : -3, exp: 0, c: cropWire(w, c) });
        return;
      }
      c[field] = false;
      farmOf(w, p).exp += 2;
      send(s, cmd, { res: 1, exp: 2, c: cropWire(w, c) });
      await w.save(p);
    });
  tend("42_7", "weed");
  tend("42_8", "pest");
  w.on("FarmExtension.42_9", (s, p, params) => {
    const c = farmOf(w, p).crops.find((x) => x.ci === Number((params as { ci?: unknown }).ci));
    send(s, "42_9", c ? { res: 1, c: cropWire(w, c) } : { res: -15 });
  });
  w.on("FarmExtension.42_10", async (s, p, params) => {
    const q = (params ?? {}) as { l?: unknown };
    const f = farmOf(w, p);
    const land = Number(q.l);
    const cost = 1000 * Math.max(1, f.lands.length - START_LANDS + 1);
    if (f.lands.length >= TOTAL_LANDS) return send(s, "42_10", { res: -18 });
    if (f.lands.includes(land) || land < 0 || land >= TOTAL_LANDS) return send(s, "42_10", { res: -8 });
    if (amountOf(p, MONEY, JIN_BI) < cost) return send(s, "42_10", { res: -19 });
    change(s, p, [[MONEY, JIN_BI, -cost]]);
    f.lands.push(land);
    f.lands.sort((a, b) => a - b);
    send(s, "42_10", { res: 1, exp: 0 });
    await w.save(p);
  });
  w.on("FarmExtension.42_15", async (s, p, params) => {
    const set = Number((params as { c?: unknown }).c) || 0;
    const f = farmOf(w, p);
    const haos: Record<string, unknown>[] = [];
    for (const c of [...f.crops]) {
      const land = c.land;
      const r = pick(s, p, c, set);
      if (r.res === 1) haos.push({ landId: land, c: f.crops.includes(c) ? cropWire(w, c) : { ...cropWire(w, c), rm: 3 }, exp: r.exp, num: r.num });
    }
    send(s, "42_15", { res: haos.length ? 1 : -16, bsc: 0, haos });
    if (haos.length) await w.save(p);
  });
  w.on("FarmExtension.42_20", (s) => send(s, "42_20", { gl: [] }));
  // The farm's bar (farm/farminterface, FarmInterfaceClient): 42_11 {s, n} the ranking of friends'
  // farms {num, info: [{n, nn, exp, cp (can pick), w (weed), p (pest), wi (wish), cl (clothes), v,
  // nnc}]}; with no friends in a single-player world the list holds the player alone.
  w.on("FarmExtension.42_11", (s, p) => {
    const f = farmOf(w, p);
    const ripe = f.crops.some((c) => cropWire(w, c).rm === 2);
    const me = {
      n: p.name, nn: p.name, exp: f.exp, cp: ripe, w: f.crops.some((c) => c.weed), p: f.crops.some((c) => c.pest),
      wi: false, cl: String(p.record.avatar ?? ""), v: 0, nnc: "",
    };
    send(s, "42_11", { num: 1, info: [me] });
  });
  // 42_12 {m}: who came to the farm, as "time#name" strings: nobody.
  w.on("FarmExtension.42_12", (s) => send(s, "42_12", { r: [] }));
  // 42_13 {c}: the present for opening the farm the first time, which the client shows as
  // 10:41:3#10:42:3 (three each of seeds 41 and 42); given once.
  w.on("FarmExtension.42_13", async (s, p, params) => {
    const f = farmOf(w, p) as FarmRec & { bonus?: boolean };
    if (f.bonus) return send(s, "42_13", { res: -1 });
    f.bonus = true;
    change(s, p, [[PLANT_SEED, 41, 3], [PLANT_SEED, 42, 3]], Number((params as { c?: unknown }).c) || 0);
    send(s, "42_13", { res: 1 });
    await w.save(p);
  });
  // 42_14: raising the farm's level with 金豆 (FarmGoldLevelUp). RECONSTRUCTED: there is no 金豆
  // here, so it answers "not enough" (−19) and the farm grows by its experience alone.
  w.on("FarmExtension.42_14", (s) => send(s, "42_14", { res: -19 }));
}
