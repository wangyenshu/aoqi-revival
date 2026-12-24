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
  return m;
}

export function amountOf(p: PlayerState, type: number, id: number): number {
  return ownedOf(p)[type]?.[id] ?? 0;
}

/** The 3_11 answer: everything the player has, by type. */
export function allOf(p: PlayerState): Record<string, { i: number; n: number }[]> {
  const m = ownedOf(p);
  return Object.fromEntries(
    MATERIAL_TYPES.map((t) => [String(t), Object.entries(m[t] ?? {}).filter(([, n]) => n > 0).map(([i, n]) => ({ i: Number(i), n }))]),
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

export function installMaterials(w: World): void {
  w.on("MaterialExtension.3_11", (s, p) => {
    s.sendBytes(S.ext({ _cmd: "3_11", ...allOf(p) }), "3_11");
  });
}
