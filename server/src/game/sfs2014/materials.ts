// The player's things (MaterialExtension): money, items, furniture, seeds … by material type
// (mmo.interfaces.material.MaterialTypes). The game loads them once (3_11: {type: [{i, n}]}) and the
// server tells it of each change (3_0: {t: type, c: change set, l: [{i, n: the change}]}); a quest's
// or an activity's rewards come under one change set, which the reward panel (MaterialGetPanel
// .showPanelWithChangeSet) shows.

import type { Session } from "../../core/emulator.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

/** Every material type the 2014 client loads (GetMaterialDataService reads each as an Array). */
export const MATERIAL_TYPES = [
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32,
  33, 34, 35, 36, 37, 100, 104, 106, 109, 113, 114, 120, 121, 124, 127, 128, 129, 130, 132, 133, 134, 138, 139, 140, 200,
];

export const MONEY = 8;
export const ITEM = 4;
export const FURNITURE = 2;
export const CLOTHES = 1;
/** 精灵, as a reward panel shows them (MaterialTypes.TYPE_PET); the bag keeps them (battle.ts). */
export const TYPE_PET = 100;
/** Money ids (mmo.interfaces.material.money.MoneyType). */
export const JIN_BI = 1;

/** RECONSTRUCTED: what a new player of 2014 started with (the 2014 server's figure is not known). */
const STARTING: [number, number, number][] = [[MONEY, JIN_BI, 2000]];

type Owned = Record<string, Record<string, number>>;

export function ownedOf(p: PlayerState): Owned {
  let m = p.record.materials as Owned | undefined;
  if (!m) {
    m = {};
    for (const [t, i, n] of STARTING) (m[t] ??= {})[i] = n;
    p.record.materials = m;
  }
  // The clothes worn are the player's own (a new player's starting clothes among them): the 换装
  // panel lists the clothes owned (ClothesService.getMyClothesInfos).
  if (typeof p.record.avatar === "string") {
    const clothes = (m[CLOTHES] ??= {});
    for (const id of p.record.avatar.split(/[;,]/)) if (/^\d+$/.test(id) && !clothes[id]) clothes[id] = 1;
  }
  return m;
}

export function amountOf(p: PlayerState, type: number, id: number): number {
  return ownedOf(p)[type]?.[id] ?? 0;
}

/** How many of each furniture stand in the player's house (house.ts keeps them by room). */
function furniturePlaced(p: PlayerState): Map<number, number> {
  const out = new Map<number, number>();
  const rooms = (p.record.house as { rooms?: Record<string, Record<string, { f?: number }>> } | undefined)?.rooms ?? {};
  for (const room of Object.values(rooms)) for (const x of Object.values(room ?? {})) out.set(Number(x.f), (out.get(Number(x.f)) ?? 0) + 1);
  return out;
}

/**
 * The 3_11 answer: everything the player has, by type, as each material service reads it: {i, n}
 * for most; the furniture as {id, tn: how many, un: how many stand in the house} (FurnitureService
 * .initMyFurnitures: with {i, n} it read furniture 0 and its init threw "没有家具： 0").
 */
export function allOf(p: PlayerState): Record<string, Record<string, number>[]> {
  const m = ownedOf(p);
  const placed = furniturePlaced(p);
  return Object.fromEntries(
    MATERIAL_TYPES.map((t) => [
      String(t),
      Object.entries(m[t] ?? {})
        .filter(([i, n]) => n > 0 && Number(i) > 0)
        .map(([i, n]): Record<string, number> => (t === FURNITURE ? { id: Number(i), tn: n, un: Math.min(n, placed.get(Number(i)) ?? 0) } : { i: Number(i), n })),
    ]),
  );
}

/**
 * Changes the player's things by the given amounts (negative to take) and tells the game, under
 * change set `set` (0: no reward panel). Does not save; the caller does.
 */
export function change(s: Session, p: PlayerState, list: [number, number, number][], set = 0): void {
  const m = ownedOf(p);
  const byType = new Map<number, { i: number; n: number }[]>();
  for (const [t, i, n] of list) {
    if (!n) continue;
    const kind = (m[t] ??= {});
    const now = Math.max(0, (kind[i] ?? 0) + n);
    const d = now - (kind[i] ?? 0);
    if (now) kind[i] = now;
    else delete kind[i];
    if (!d) continue;
    if (!byType.has(t)) byType.set(t, []);
    byType.get(t)!.push({ i, n: d });
  }
  for (const [t, l] of byType) s.sendBytes(S.ext({ _cmd: "3_0", t, c: set, l }), `3_0 type ${t}`);
}

/** Tells the game of things given that the materials do not keep (a 精灵 for the reward panel). */
export function announce(s: Session, list: [number, number, number][], set: number): void {
  for (const [t, i, n] of list) s.sendBytes(S.ext({ _cmd: "3_0", t, c: set, l: [{ i, n }] }), `3_0 type ${t}`);
}

/**
 * The exchange formulas the server knows (the 2014 server's table is lost; each is written from the
 * client that offers it): what one exchange takes and gives, and how often it may be done.
 */
const FORMULAS: Record<number, { take: [number, number, number][]; give: [number, number, number][]; max: number }> = {
  // 宝石探险's exchange (JewelServiceConfig.ExchangeConfig): 宝石积分 (item 1083) for its clothes
  958: { take: [[ITEM, 1083, 150]], give: [[CLOTHES, 1056, 1]], max: 1 },
  959: { take: [[ITEM, 1083, 100]], give: [[CLOTHES, 1058, 1]], max: 1 },
  960: { take: [[ITEM, 1083, 200]], give: [[CLOTHES, 1057, 1]], max: 1 },
  961: { take: [[ITEM, 1083, 150]], give: [[CLOTHES, 1059, 1]], max: 1 },
  962: { take: [[ITEM, 1083, 100]], give: [[CLOTHES, 1061, 1]], max: 1 },
  963: { take: [[ITEM, 1083, 200]], give: [[CLOTHES, 1060, 1]], max: 1 },
  // the 空间 activities (spaces.ts): 圣光羽's three items, 3 for 1 钻石 (ShengGuangYuConfig.FORMULA_ID,
  // BuySGYItemPanel), and 空间之石 for the 空间创造者 challenge, 1 for 1 钻石 ("1钻石=1空间之石")
  234: { take: [[MONEY, 2, 1]], give: [[ITEM, 389, 3]], max: Infinity },
  235: { take: [[MONEY, 2, 1]], give: [[ITEM, 390, 3]], max: Infinity },
  236: { take: [[MONEY, 2, 1]], give: [[ITEM, 388, 3]], max: Infinity },
  239: { take: [[MONEY, 2, 1]], give: [[ITEM, 400, 1]], max: Infinity },
};

export function installMaterials(w: World): void {
  w.on("MaterialExtension.3_11", (s, p) => {
    s.sendBytes(S.ext({ _cmd: "3_11", ...allOf(p) }), "3_11");
  });
  const done = (p: PlayerState) => ((p.record.formulas as Record<string, number>) ??= {});
  // the times each formula was used (ExchangeUtil.getExchangeInfo: { fi: [ids] } → { c: [times] })
  w.on("MaterialExtension.3_3_6", (s, p, params) => {
    const ids = ((params as { fi?: unknown })?.fi as unknown[]) ?? [];
    const d = done(p);
    s.sendBytes(S.ext({ _cmd: "3_3_6", c: (Array.isArray(ids) ? ids : []).map((i) => d[String(i)] ?? 0) }), "3_3_6");
  });
  // a formula used ({ fi, ci, n }: ExchangeUtil.formulaExchange): { r } and the things on ci
  w.on("MaterialExtension.3_3_5", async (s, p, params) => {
    const q = (params ?? {}) as { fi?: unknown; ci?: unknown; n?: unknown };
    const fi = Number(q.fi) || 0;
    const n = Math.max(1, Math.floor(Number(q.n) || 1));
    const f = FORMULAS[fi];
    const reply = (r: number) => s.sendBytes(S.ext({ _cmd: "3_3_5", r, fi }), "3_3_5");
    if (!f) return reply(0);
    const d = done(p);
    if ((d[String(fi)] ?? 0) + n > f.max) return reply(14);
    // (ResultConst: 32 不够钻石购买, 23 数量不足)
    const short = f.take.find(([t, i, k]) => amountOf(p, t, i) < k * n);
    if (short) return reply(short[0] === MONEY && short[1] === 2 ? 32 : 23);
    change(s, p, [...f.take.map(([t, i, k]) => [t, i, -k * n] as [number, number, number]), ...f.give.map(([t, i, k]) => [t, i, k * n] as [number, number, number])], Number(q.ci) || 0);
    d[String(fi)] = (d[String(fi)] ?? 0) + n;
    await w.save(p);
    reply(1);
  });
}
