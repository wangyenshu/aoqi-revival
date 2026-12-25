// The 明星 friends (NpcBuddyExtension 30_*): 林林奇 (2), 乐乐 (3), 诗诗 (52) and 咚咚 (174), whose
// houses (npchouse2 …) the players visit to work for them, give them gifts, take their blessing,
// challenge them and play their game. The client is the live npcbuddy module (a later copy) with
// its config (npcbuddy/npcbuddyconfig: the friends, their gifts, prices and liked gifts, the
// fight-score exchange) and the friends' panels (npcbuddy/npcbuddyres/npcbuddyN, npcbuddygameN).
//
// What the client sends and reads (mmo.npcbuddy.*):
//   30_1    at login: { i: { n: [ { i id, f favour, bt blessings left, dt work left, lt low and ht
//           high challenges left, fs fight score, exc "1:n,2:n,3:n" exchanges left } ], g: { d
//           "giftId:left;…" the day's gift stock } }, nbg "id:got,got#…" the favour-level prizes
//           taken } (Model, NpcBuddyData.parseServerObj, Model.setBonusData);
//   30_1_1  at login: { llq, ll, ss } whether 林林奇's, 乐乐's and 诗诗's game was played today;
//   30_1_2  { id } before 诗诗's star game: { i "frame,frame,…" } what the stars hold (sent empty:
//           every star shows its plain frame);
//   30_1_32 { id, n score, ci key } a game's end: { r 1, or 0 when played today }, the things on
//           the key, and 30_A;
//   30_2    { n friend, i gift, m count } give a gift: { res 1, n, f the new favour };
//   30_3    { n, c key } work: { res 1, eid 0/1/2 the extra 0/200/500 金币 } and the pay on the key;
//   30_4    { n, l 1 low / 2 high } challenge: { res 1, br the battle };
//   30_5    { n, c key } blessing: { res 1 } and, for 林林奇, the fruit of his favour level on the key;
//   30_7    { f exchange, c key, n friend } fight-score exchange: { res 1 } and the thing on the key;
//   30_8    { n } choose the blessing: { res 1 };
//   30_10   { n, b prize, ci key } a favour-level prize: { res 1 } and the prize on the key;
//   30_A    pushed: { n, f } favour gained.
//
// The rewards the panels show are kept: work 200 金币 + 大经验果 (the work panel), 林林奇's blessing
// by favour level (his blessing panel: from 10级 3 小经验果 to 50级 2 天星果), the gifts' prices and favour (config), the exchanges' things (config:
// 初级精灵球, 200 金币, and the friend's egg, balloon or clock). RECONSTRUCTED: the daily counts
// (one work, one blessing, the challenges as NpcBuddyData's defaults), the chance of the extra pay,
// the game rewards by score (the things the game panels show: favour, 小/大经验果, 金币), the
// favour-level prizes and the friends' line-ups for the challenges; the 2014 server's are lost.
import type { Session } from "../../core/emulator.ts";
import { bagAndWarehouse, bagOf, fight } from "./battle.ts";
import { FURNITURE, CLOTHES, ITEM, MONEY, JIN_BI, amountOf, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

const PET_EGG = 9;
const DIAMOND = 2;
const SMALL_EXP_FRUIT = 5;
const BIG_EXP_FRUIT = 6;
const SUPER_EXP_FRUIT = 7;
const HUOXING_FRUIT = 8;
const TIANXING_FRUIT = 9;
const BALL = 1;

interface Friend {
  /** the gifts they like (config lg) */
  likes: number[];
  /** the fight-score exchange: costs and things (config exchangeCost, exchangeDesc) */
  exchange: [number, [number, number, number]][];
  /** their 精灵 for the challenges (config trainPets: id, level) */
  pet: [number, number];
  /** blessing of things (config bt 1) or of a battle strength (bt 0) */
  blessThings: boolean;
}

const FRIENDS: Record<number, Friend> = {
  2: { likes: [1, 5, 13, 14], pet: [190, 40], blessThings: true, exchange: [[2, [ITEM, BALL, 5]], [4, [MONEY, JIN_BI, 200]], [50, [PET_EGG, 17, 1]]] },
  3: { likes: [2, 11, 13, 14], pet: [201, 40], blessThings: false, exchange: [[2, [ITEM, BIG_EXP_FRUIT, 1]], [4, [MONEY, JIN_BI, 200]], [50, [PET_EGG, 15, 1]]] },
  52: { likes: [8, 10, 13, 14], pet: [201, 45], blessThings: false, exchange: [[2, [ITEM, BIG_EXP_FRUIT, 1]], [4, [MONEY, JIN_BI, 200]], [50, [CLOTHES, 77, 1]]] },
  174: { likes: [16, 17, 13, 14], pet: [190, 45], blessThings: false, exchange: [[2, [ITEM, BIG_EXP_FRUIT, 1]], [4, [MONEY, JIN_BI, 200]], [50, [FURNITURE, 45, 1]]] },
};

/** The gifts (config npcgift): price [money id, amount], the day's stock, favour if liked / not. */
const GIFTS: Record<number, { price: [number, number]; stock: number; liked: number; normal: number }> = {
  1: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
  2: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
  5: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
  8: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
  10: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
  11: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
  13: { price: [DIAMOND, 5], stock: 9, liked: 12, normal: 12 },
  14: { price: [DIAMOND, 25], stock: 3, liked: 50, normal: 50 },
  16: { price: [JIN_BI, 900], stock: 3, liked: 15, normal: 6 },
  17: { price: [JIN_BI, 300], stock: 3, liked: 6, normal: 3 },
};

/** The favour levels with a prize (NpcBuddyData.lvlGetPrize) and the prizes (RECONSTRUCTED). */
const PRIZE_LEVELS = [1, 5, 10, 15, 20, 25, 50];
const PRIZES: [number, number, number][][] = [
  [[MONEY, JIN_BI, 500]],
  [[ITEM, BIG_EXP_FRUIT, 3]],
  [[MONEY, JIN_BI, 2000], [ITEM, BIG_EXP_FRUIT, 5]],
  [[ITEM, SUPER_EXP_FRUIT, 3]],
  [[MONEY, JIN_BI, 5000], [ITEM, SUPER_EXP_FRUIT, 5]],
  [[ITEM, SUPER_EXP_FRUIT, 10]],
  [[MONEY, JIN_BI, 20000], [ITEM, SUPER_EXP_FRUIT, 20]],
];

/** 林林奇's blessing by favour level (the blessing panel's table: 10级 3 小经验果 … 50级 2 天星果). */
function blessingOf(lvl: number): [number, number, number] {
  if (lvl >= 50) return [ITEM, TIANXING_FRUIT, 2];
  if (lvl >= 40) return [ITEM, HUOXING_FRUIT, 2];
  if (lvl >= 30) return [ITEM, SUPER_EXP_FRUIT, 3];
  if (lvl >= 20) return [ITEM, BIG_EXP_FRUIT, 3];
  return [ITEM, SMALL_EXP_FRUIT, 3];
}

const GAME_FLAG: Record<number, string> = { 2: "llq", 3: "ll", 52: "ss" };

interface FriendState {
  f: number;
  fs: number;
  /** favour-level prizes taken (1-based) */
  got: number[];
  bt: number;
  dt: number;
  lt: number;
  ht: number;
  exc: number[];
  game: boolean;
}

interface BuddyState {
  day: string;
  bless: number;
  friends: Record<string, FriendState>;
  gifts: Record<string, number>;
}

function chinaDate(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

/** NpcBuddyData's daily challenge counts: two on Friday to Sunday, one on the other days. */
function challenges(now: Date): number {
  const day = new Date(now.getTime() + 8 * 3600000).getUTCDay();
  return day === 0 || day > 4 ? 2 : 1;
}

function stateOf(p: PlayerState, now: Date): BuddyState {
  const r = ((p.record.npcbuddy as BuddyState) ??= { day: "", bless: 0, friends: {}, gifts: {} });
  for (const id of Object.keys(FRIENDS)) {
    r.friends[id] ??= { f: 0, fs: 0, got: [], bt: 1, dt: 1, lt: 1, ht: 1, exc: [5, 5, 1], game: false };
  }
  const today = chinaDate(now);
  if (r.day !== today) {
    r.day = today;
    const c = challenges(now);
    for (const x of Object.values(r.friends)) Object.assign(x, { bt: 1, dt: 1, lt: c, ht: c, exc: [5, 5, 1], game: false });
    r.gifts = Object.fromEntries(Object.entries(GIFTS).map(([id, g]) => [id, g.stock]));
  }
  return r;
}

function friendWire(id: string, x: FriendState) {
  return { i: Number(id), f: x.f, bt: x.bt, dt: x.dt, lt: x.lt, ht: x.ht, fs: x.fs, exc: x.exc.map((n, i) => `${i + 1}:${n}`).join(",") };
}

/** Sets a 明星 friend's favour (the toolbox, for testing); the game reads it at the next login. */
export function setFriendFavour(p: PlayerState, now: Date, id: number, favour: number): number {
  const x = stateOf(p, now).friends[String(id)];
  if (!x) throw new Error("没有这个明星好友：" + id + "（2 林林奇、3 乐乐、52 诗诗、174 咚咚）");
  x.f = Math.max(0, Math.floor(Number(favour) || 0));
  return x.f;
}

export function installNpcBuddy(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 明星好友`);
  const num = (v: unknown) => Number(v) || 0;
  type Q = Record<string, unknown>;
  const friendOf = (p: PlayerState, n: unknown) => {
    const r = stateOf(p, w.now());
    const x = r.friends[String(num(n))];
    return { r, x, cfg: FRIENDS[num(n)] };
  };
  const addFavour = (s: Session, n: number, x: FriendState, by: number) => {
    x.f += by;
    send(s, "30_A", { n, f: by });
  };

  w.on("NpcBuddyExtension.30_1", (s, p) => {
    const r = stateOf(p, w.now());
    const nbg = Object.entries(r.friends)
      .filter(([, x]) => x.got.length)
      .map(([id, x]) => `${id}:${x.got.join(",")}`)
      .join("#");
    send(s, "30_1", {
      i: {
        n: Object.entries(r.friends).map(([id, x]) => friendWire(id, x)),
        g: { d: Object.entries(r.gifts).map(([id, n]) => `${id}:${n}`).join(";") },
      },
      nbg,
    });
  });

  w.on("NpcBuddyExtension.30_1_1", (s, p) => {
    const r = stateOf(p, w.now());
    send(s, "30_1_1", Object.fromEntries(Object.entries(GAME_FLAG).map(([id, k]) => [k, r.friends[id]?.game ?? false])));
  });

  w.on("NpcBuddyExtension.30_1_2", (s, p, params) => {
    send(s, "30_1_2", { id: num((params as Q)?.id) });
  });

  // a game's end: favour and things by the score (RECONSTRUCTED; the panels show the kinds)
  w.on("NpcBuddyExtension.30_1_32", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.id);
    const { x } = friendOf(p, n);
    if (!x || x.game) return send(s, "30_1_32", { r: 0, id: n });
    x.game = true;
    const score = num(q.n);
    // 林林奇's game sends the time used (9999 when not finished), the others what was got right
    const good = n === 2 ? (score > 0 && score < 9999 ? Math.max(0, Math.min(3, Math.ceil((90 - score) / 20))) : 0) : Math.min(3, Math.floor(score / 5));
    const things: [number, number, number][] = [[MONEY, JIN_BI, 200 + 100 * good]];
    things.push(good >= 2 ? [ITEM, n === 3 && good === 3 ? SUPER_EXP_FRUIT : BIG_EXP_FRUIT, 1] : [ITEM, SMALL_EXP_FRUIT, 1 + good]);
    change(s, p, things, num(q.ci));
    addFavour(s, n, x, 1 + (good >= 2 ? 1 : 0));
    await w.save(p);
    send(s, "30_1_32", { r: 1, id: n });
  });

  w.on("NpcBuddyExtension.30_2", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.n);
    const gid = num(q.i);
    const { r, x, cfg } = friendOf(p, n);
    const g = GIFTS[gid];
    if (!x || !g) return send(s, "30_2", { res: 0, r: 0, n });
    if ((r.gifts[gid] ?? 0) <= 0) return send(s, "30_2", { res: -3, r: -3, n });
    const [money, price] = g.price;
    if (amountOf(p, MONEY, money) < price) return send(s, "30_2", { res: -2, r: money === DIAMOND ? 32 : 31, n });
    change(s, p, [[MONEY, money, -price]], 0);
    r.gifts[gid] -= 1;
    x.f += cfg.likes.includes(gid) ? g.liked : g.normal;
    await w.save(p);
    send(s, "30_2", { res: 1, n, f: x.f });
  });

  w.on("NpcBuddyExtension.30_3", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.n);
    const { x } = friendOf(p, n);
    if (!x) return send(s, "30_3", { res: 0 });
    if (x.dt <= 0) return send(s, "30_3", { res: -1 });
    x.dt -= 1;
    x.f += 1;
    const roll = Math.random();
    const eid = roll < 0.1 ? 2 : roll < 0.35 ? 1 : 0;
    change(s, p, [[MONEY, JIN_BI, 200 + [0, 200, 500][eid]], [ITEM, BIG_EXP_FRUIT, 1]], num(q.c));
    await w.save(p);
    send(s, "30_3", { res: 1, eid });
  });

  w.on("NpcBuddyExtension.30_4", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.n);
    const high = num(q.l) === 2;
    const { x, cfg } = friendOf(p, n);
    if (!x) return send(s, "30_4", { res: 0 });
    if ((high ? x.ht : x.lt) <= 0) return send(s, "30_4", { res: -1 });
    if (high) x.ht -= 1;
    else x.lt -= 1;
    const { bag } = bagAndWarehouse(p);
    const me = { name: p.name, nick: p.name, npc: false, pets: (bag.length ? bag : bagOf(p)).slice(0, 3).map((b) => ({ id: b.id, lvl: b.lvl, uid: b.uid })) };
    const [pid, lvl] = cfg.pet;
    const foePets = high ? [{ id: pid, lvl: lvl + 20 }, { id: pid, lvl: lvl + 15 }] : [{ id: pid, lvl }];
    const { br, win } = fight(me, { name: `npc${n}`, nick: `npc${n}`, npc: true, pets: foePets }, 1, p.room?.name ?? "npchouse2");
    if (win === 0) x.fs += high ? 3 : 1;
    await w.save(p);
    send(s, "30_4", { res: 1, br });
  });

  w.on("NpcBuddyExtension.30_5", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.n);
    const { r, x, cfg } = friendOf(p, n);
    if (!x) return send(s, "30_5", { res: 0 });
    if (x.bt <= 0 || (cfg.blessThings && Math.floor(x.f / 10) < 10)) return send(s, "30_5", { res: -1 });
    x.bt -= 1;
    if (cfg.blessThings) change(s, p, [blessingOf(Math.floor(x.f / 10))], num(q.c));
    else r.bless = n;
    await w.save(p);
    send(s, "30_5", { res: 1 });
  });

  w.on("NpcBuddyExtension.30_7", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.n);
    const idx = num(q.f);
    const { x, cfg } = friendOf(p, n);
    const ex = cfg?.exchange[idx];
    if (!x || !ex) return send(s, "30_7", { res: 0 });
    const [cost, thing] = ex;
    if (x.fs < cost || (x.exc[idx] ?? 0) <= 0) return send(s, "30_7", { res: -1 });
    x.fs -= cost;
    x.exc[idx] -= 1;
    change(s, p, [thing], num(q.c));
    await w.save(p);
    send(s, "30_7", { res: 1 });
  });

  w.on("NpcBuddyExtension.30_8", async (s, p, params) => {
    const r = stateOf(p, w.now());
    r.bless = num((params as Q)?.n);
    await w.save(p);
    send(s, "30_8", { res: 1 });
  });

  w.on("NpcBuddyExtension.30_9", (s) => send(s, "30_9", { res: 1 }));

  w.on("NpcBuddyExtension.30_10", async (s, p, params) => {
    const q = (params ?? {}) as Q;
    const n = num(q.n);
    const b = num(q.b);
    const { x } = friendOf(p, n);
    if (!x || !(b >= 1 && b <= PRIZE_LEVELS.length)) return send(s, "30_10", { res: 0 });
    if (Math.floor(x.f / 10) < PRIZE_LEVELS[b - 1]) return send(s, "30_10", { res: -1 });
    if (x.got.includes(b)) return send(s, "30_10", { res: -2 });
    x.got.push(b);
    change(s, p, PRIZES[b - 1], num(q.ci));
    await w.save(p);
    send(s, "30_10", { res: 1 });
  });
}
