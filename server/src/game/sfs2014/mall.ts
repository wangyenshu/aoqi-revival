// Buying (BuyMaterialClient of buymaterial/buymaterialservice, a later copy; the 2014 one is lost):
//   3_3_1 {bg: "type:id:n#…", ci: change set, id, tki}  →  {r, res: "type:id:n#…"}
// for the 奥奇商城 (钻石) and the shops of the scenes (金币: 服装店, 道具店 …). r is a ResultConst:
// 1 done, 31 not for sale, 32 not enough 钻石, 33 not enough 金币.
// The prices are those of the material data's goods table (data/mall2014.json, tools/gen_mall2014.py:
// the goods whose pictures are of 2014); a good with a 钻石 price is paid in 钻石, else in 金币.
// A 礼包 gives what it holds; a 精灵 egg gives its 精灵 (the 2014 eggs hatched at the 精灵医院:
// RECONSTRUCTED, here it hatches at once, at level 1).
import type { Session } from "../../core/emulator.ts";
import { givePet } from "./battle.ts";
import mall from "./data/mall2014.json" with { type: "json" };
import { CLOTHES, ITEM, MONEY, TYPE_PET, amountOf, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import { vipOf } from "./vip.ts";
import type { PlayerState, World } from "./server.ts";

/** Money ids (MoneyType): 钻石. */
export const DIAMOND = 2;
const JIN_BI = 1;
const PACK = 109;
const EGG = 9;
/** [金币, 钻石, a VIP's 金币, a VIP's 钻石] by "type_id" (the goods table's common and vip prices). */
const GOODS = mall.goods as unknown as Record<string, [number, number, number?, number?]>;
const PACKS = mall.packs as Record<string, string>;
const EGGS = mall.eggs as Record<string, number>;

type Line = [number, number, number];

function parse(s: string): Line[] {
  return String(s ?? "")
    .split("#")
    .map((x) => x.split(":").map(Number))
    .filter((x) => x.length >= 3 && x.every((n) => Number.isFinite(n)) && x[2] > 0)
    .map((x) => [x[0], x[1], x[2]] as Line);
}

/** The price of n of a good: [金币, 钻石], or undefined when it is not sold. A VIP pays the goods
 *  table's vip price (as the buy panel, BuySingleMaterialPanel.setPrice, shows it: "VIP或者特价为你节省了"). */
export function priceOf(type: number, id: number, n: number, vip = false): [number, number] | undefined {
  const g = GOODS[`${type}_${id}`];
  if (!g) return undefined;
  const gold = vip && g[2] ? g[2] : g[0];
  const rmb = vip && g[3] ? g[3] : g[1];
  return g[1] > 0 ? [0, rmb * n] : [gold * n, 0];
}

export function installMall(w: World): void {
  w.on("MaterialExtension.3_3_1", (s, p, params) => buy(w, s, p, params));
}

async function buy(w: World, s: Session, p: PlayerState, params: unknown): Promise<void> {
  const q = (params ?? {}) as { bg?: unknown; ci?: unknown };
  const lines = parse(String(q.bg ?? ""));
  const ci = Number(q.ci) || 0;
  const reply = (r: number, res = "") => s.sendBytes(S.ext({ _cmd: "3_3_1", r, res }), `3_3_1 r=${r}`);
  let gold = 0;
  let diamonds = 0;
  const vip = !!vipOf(p, w.now().getTime());
  for (const [t, i, n] of lines) {
    const pr = priceOf(t, i, n, vip);
    if (!pr) return reply(31);
    gold += pr[0];
    diamonds += pr[1];
  }
  if (!lines.length) return reply(31);
  if (amountOf(p, MONEY, DIAMOND) < diamonds) return reply(32);
  if (amountOf(p, MONEY, JIN_BI) < gold) return reply(33);
  const gets: Line[] = [];
  const pets: [number, number][] = [];
  for (const [t, i, n] of lines) {
    if (t === PACK) {
      for (const [ct, cid, cn] of parse(PACKS[String(i)] ?? "")) {
        if (ct === TYPE_PET) pets.push([cid, cn]);
        else if (ct === EGG && EGGS[String(cid)]) for (let k = 0; k < cn * n; k++) pets.push([EGGS[String(cid)], 1]);
        else gets.push([ct, cid, cn * n]);
      }
    } else if (t === EGG && EGGS[String(i)]) {
      for (let k = 0; k < n; k++) pets.push([EGGS[String(i)], 1]);
    } else gets.push([t, i, n]);
  }
  const pay: Line[] = [];
  if (gold) pay.push([MONEY, JIN_BI, -gold]);
  if (diamonds) pay.push([MONEY, DIAMOND, -diamonds]);
  change(s, p, [...pay, ...gets], ci);
  for (const [race, lvl] of pets) {
    if (givePet(s, p, race, lvl)) announce(s, [[TYPE_PET, race, 1]], ci);
  }
  s.note(`buy: ${p.name} bought ${lines.map((l) => l.join(":")).join("#")} for ${gold} 金币 ${diamonds} 钻石`);
  reply(1, lines.map((l) => l.join(":")).join("#"));
  await w.save(p);
}

// The clothes and items bought keep their usual types (CLOTHES 1, ITEM 4); referenced for the reader.
void CLOTHES;
void ITEM;

/** The 精灵 an egg hatches into (PetEggData), if the egg is known. */
export function eggPet(egg: number): number | undefined {
  return EGGS[String(egg)];
}
