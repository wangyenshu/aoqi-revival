// VIP (VipExtension 21_*): a player's VIP standing, which the 2014 game sold for money on the
// official site. The single-player revival takes no payment: the page's 工具箱 makes the player a
// VIP for testing (makeToolbox().vip), and the game then treats them as one.
//
// What the client reads (the live VipService and the 2014 core):
//   21_1  the player's own standing: info { l level, s score, t type (0 not a VIP, 1 VIP, 2 trial),
//         n name, d detail, e the end date "y-m-d" or "" } (VipInfo.parseServerResponse); asked at
//         each scene's start;
//   21_2  another player's standing ({ n }): the same info, of that player;
//   21_3  pushed when a player becomes a VIP: the client shows its "you are a VIP" panel
//         (navigate/chargevip_res, of which only a copy of 2026 survives) and loads the game again
//         (VipService.onNonVip2Vip): not sent; the page enters the scene again instead, and the
//         VipService asks for 21_1 at each scene's start;
//   the user variable mtype (1 for a VIP): the room's players draw a VIP's name in VIP colours
//   (User.setCustomPropertyByVars, DefaultPlayerGenerator);
//   17_0  the player's card: vipt, vipl.
import type { Session } from "../../core/emulator.ts";
import { S, encodeVar } from "./protocol.ts";
import { setVar } from "./server.ts";
import type { PlayerState, World } from "./server.ts";

const ok = (cmd: string, body: Record<string, unknown> = {}) => S.ext({ _cmd: cmd, ...body });

export interface VipStanding {
  /** level 1–9 (the toolbox's choice; no table of the levels of 2014 survives) */
  l: number;
  /** the VIP score (成长值) */
  s: number;
  /** the end date, ms since 1970 */
  end: number;
}

export const VIP_MAX_LEVEL = 9;
const DAY = 86400000;

/** The player's VIP standing, or null (none, or ended). */
export function vipOf(p: PlayerState, now: number): VipStanding | null {
  const v = p.record.vip as VipStanding | undefined;
  if (!v || typeof v !== "object" || !(Number(v.l) > 0)) return null;
  if (Number(v.end) && Number(v.end) < now) return null;
  return v;
}

function ymd(ms: number): string {
  const d = new Date(ms);
  return `${d.getFullYear()}-${d.getMonth() + 1}-${d.getDate()}`;
}

/** VipInfo of a player (21_1, 21_2). */
export function vipInfo(name: string, v: VipStanding | null): Record<string, unknown> {
  return v ? { l: v.l, s: v.s, t: 1, n: name, d: 0, e: ymd(v.end) } : { l: 0, s: 0, t: 0, n: name, d: 0, e: "" };
}

/** The user variable that tells the room's players (mtype), set at login. */
export function vipVar(p: PlayerState, now: number): void {
  p.vars.set("mtype", encodeVar("mtype", vipOf(p, now) ? 1 : 0));
}

export function installVip(w: World): void {
  const now = () => w.now().getTime();
  w.on("VipExtension.21_1", (s, p) => {
    s.sendBytes(ok("21_1", { info: vipInfo(p.name, vipOf(p, now())) }), "21_1");
  });
  w.on("VipExtension.21_2", (s, p, params) => {
    const n = String((params as { n?: string } | null)?.n ?? "");
    const other = w.onlinePlayers().find((x) => x.name === n);
    s.sendBytes(ok("21_2", { info: vipInfo(n, other ? vipOf(other, now()) : n === p.name ? vipOf(p, now()) : null) }), "21_2");
  });
}

/**
 * Makes the player a VIP of the level for a year (level 0: no longer a VIP); the room is told
 * (mtype); the client takes the new standing at the next scene's start (21_1).
 */
export async function setVip(w: World, p: PlayerState, level: number): Promise<VipStanding | null> {
  const t = w.now().getTime();
  const l = Math.max(0, Math.min(VIP_MAX_LEVEL, Math.floor(Number(level) || 0)));
  if (l === 0) delete p.record.vip;
  else p.record.vip = { l, s: l * 1000, end: t + 365 * DAY } satisfies VipStanding;
  await w.save(p);
  const v = vipOf(p, t);
  const s: Session | undefined = w.sessionOf(p);
  if (s) {
    setVar(s, p, "mtype", v ? 1 : 0);
  }
  return v;
}
