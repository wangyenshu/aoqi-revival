// 家园: the player's 小屋 (HouseExtension 26_*), as the 2014 furniture decorator asks for it
// (house/furnituredecorator.swf of May 2014: UserFurnitureInfoClient) and the house service
// (house/houseservice, a later copy: HouseLoader, HouseServiceClient).
//
//   26_1_1 {un, p}        the owner's house: {r: 1, uh: {h: house, mi, un}, nnc}
//   26_4   {m}            entering it: {rb: rubbish to clean}
//   26_1_2 {un, h, r, p}  the furniture placed in room r: {r: 1, hf: [{f, fi, x, y, a, ed}]}
//   26_1_3 {r, c, p}      the changes made in room r (c: [{f, fi, x, y, a, ed, o}], o the
//                         MaterialLayoutState: 1 added, 2 moved, 3 taken back): {r: 1}
//   26_1_4 {h, p}         another house: {r: 1, newHouseId}
//   26_1_5 {h, p, ris}    the one-click dressing of a house: {r: 1}
//   26_1, 26_2, 26_3      the 小屋's bar: friends' houses, a visit, the visitors (below)
//
// A player has the things of furniture type (material type 2) the materials hold; a house is one of
// them (1 奥奇小屋, 3 奥奇VIP小屋). RECONSTRUCTED: what a new player's 小屋 held in 2014 (the 2014
// server's figure is not known): the 奥奇小屋 with its fixed things (精灵锻炼仪 4, 精灵仓库 5,
// 精灵图鉴 6, 邮箱 7) and its glass wallpaper (8) and floor (9) put up, and the 精灵仓库 and the
// 精灵图鉴 standing in the room (as a 2014 picture of a 小屋 shows them: the 仓库's capsule in the middle,
// the 图鉴's book on its glowing stand to the right; a click on the 仓库 opens the warehouse). A house
// made before update 19 gets the two put in once (h.placed2014).

import type { Session } from "../../core/emulator.ts";
import { FURNITURE, ownedOf } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

interface Placed {
  f: number;
  fi: number;
  x: number;
  y: number;
  a: number;
  ed: unknown;
}

interface HouseRec {
  h: number;
  rooms: Record<string, Record<string, Placed>>;
  /** The 精灵仓库 and 精灵图鉴 were put in the room (a house made before they were). */
  placed2014?: boolean;
}

const STARTING_FURNITURE = [1, 4, 5, 6, 7, 8, 9];
const STARTING_PLACED: Placed[] = [
  { f: 8, fi: 1, x: 0, y: 0, a: 0, ed: "" },
  { f: 9, fi: 1, x: 0, y: 0, a: 0, ed: "" },
];
/** The things standing in a new 小屋 (RECONSTRUCTED places, after the 2014 picture). */
const STARTING_STANDING: Placed[] = [
  { f: 5, fi: 1, x: 600, y: 262, a: 0, ed: "" },
  { f: 6, fi: 1, x: 790, y: 262, a: 0, ed: "" },
];

export function houseOf(p: PlayerState): HouseRec {
  let h = p.record.house as HouseRec | undefined;
  if (!h || !h.rooms) {
    h = { h: Number((h as { h?: number } | undefined)?.h) || 1, rooms: { "1": {} } };
    for (const x of STARTING_PLACED) h.rooms["1"][`${x.f}_${x.fi}`] = { ...x };
    const owned = ownedOf(p);
    owned[FURNITURE] ??= {};
    for (const f of STARTING_FURNITURE) owned[FURNITURE][f] = Math.max(owned[FURNITURE][f] ?? 0, 1);
    p.record.house = h;
  }
  if (!h.placed2014) {
    h.placed2014 = true;
    const room = (h.rooms["1"] ??= {});
    const placedAnywhere = (f: number) => Object.values(h.rooms).some((r) => Object.values(r).some((x) => x.f === f));
    for (const x of STARTING_STANDING) if (!placedAnywhere(x.f)) room[`${x.f}_${x.fi}`] = { ...x };
  }
  return h;
}

export function installHouse(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) =>
    s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  w.on("HouseExtension.26_1_1", async (s, p, params) => {
    const owner = String((params as { un?: string })?.un ?? p.name);
    const fresh = !p.record.house || !(p.record.house as HouseRec).rooms;
    const h = houseOf(p);
    send(s, "26_1_1", { r: 1, uh: { h: h.h, mi: 0, un: owner }, nnc: "" });
    if (fresh) await w.save(p);
  });
  w.on("HouseExtension.26_4", (s) => send(s, "26_4", { rb: 0 }));
  w.on("HouseExtension.26_1_2", (s, p, params) => {
    const room = String((params as { r?: unknown }).r ?? 1);
    const placed = Object.values(houseOf(p).rooms[room] ?? {});
    send(s, "26_1_2", { r: 1, hf: placed });
  });
  w.on("HouseExtension.26_1_3", async (s, p, params) => {
    const q = (params ?? {}) as { r?: unknown; c?: unknown };
    const room = String(q.r ?? 1);
    const h = houseOf(p);
    const placed = (h.rooms[room] ??= {});
    for (const c of Array.isArray(q.c) ? (q.c as Record<string, unknown>[]) : []) {
      const k = `${Number(c.f)}_${Number(c.fi)}`;
      const o = Number(c.o);
      if (o === 3 || o === 4) delete placed[k];
      else if (o === 1 || o === 2) placed[k] = { f: Number(c.f), fi: Number(c.fi), x: Number(c.x) || 0, y: Number(c.y) || 0, a: Number(c.a) || 0, ed: c.ed ?? "" };
    }
    send(s, "26_1_3", { r: 1 });
    await w.save(p);
  });
  w.on("HouseExtension.26_1_4", async (s, p, params) => {
    const id = Number((params as { h?: unknown }).h) || 1;
    const h = houseOf(p);
    if ((ownedOf(p)[FURNITURE]?.[id] ?? 0) <= 0) {
      send(s, "26_1_4", { r: 0 });
      return;
    }
    h.h = id;
    send(s, "26_1_4", { r: 1, newHouseId: id });
    await w.save(p);
  });
  w.on("HouseExtension.26_1_5", (s) => send(s, "26_1_5", { r: 1 }));
  // The 小屋's own bar (house/houseinterfaceservice: HouseInterfaceClient): the friends' houses to
  // visit (26_1 {l, i}: c how many, tc / cc the house challenges a day and those used, info the
  // friends; the four NPC houses come first, the client's own: 林林奇, 诗诗, 乐乐, 咚咚), the visitors'
  // record (26_3: r) and a visit noted (26_2). 单机模式: no friends, no visitors.
  w.on("HouseExtension.26_1", (s) => send(s, "26_1", { c: 0, tc: 3, cc: 0, info: [] }));
  w.on("HouseExtension.26_2", (s) => send(s, "26_2", { r: 1 }));
  w.on("HouseExtension.26_3", (s) => send(s, "26_3", { r: [] }));
}
