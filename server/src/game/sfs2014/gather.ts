// 采集 (GatherService, gather/gather): the gathering points in the scenes (its GatherData: the point,
// the item it gives, the scene). The game asks what is left at each point today (3_4_0: l [{i, n}]);
// a gathering done (five seconds by the point) ends with 3_4_2 {id: the point, c: the change set}:
// the server gives the point's item under that change set and answers {r, id}, and the game shows
// what was gathered (MaterialGetPanel). The 2014 server's numbers are lost: RECONSTRUCTED, one item
// a gathering and five gatherings at each point a day.

import type { Session } from "../../core/emulator.ts";
import { ITEM, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

/** Each point's item (the client's GatherData; points 1–18 of 2012–2014 and the later ones it keeps). */
export const GATHER_POINTS: Record<number, number> = {
  1: 109, 2: 109, 3: 109, 4: 108, 5: 108, 6: 108, 7: 110, 8: 110, 9: 110,
  13: 184, 14: 184, 15: 185, 16: 185, 17: 186, 18: 186, 24: 352, 25: 352, 26: 298, 30: 681,
};

/** RECONSTRUCTED: gatherings at one point a day. */
export const GATHERS_A_DAY = 5;

interface Gathered {
  day: string;
  used: Record<string, number>;
}

function chinaDate(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

function gatheredOf(p: PlayerState, now: Date): Gathered {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  let g = acts.gather as Gathered | undefined;
  const day = chinaDate(now);
  if (!g || g.day !== day) {
    g = { day, used: {} };
    acts.gather = g;
  }
  return g;
}

function left(g: Gathered): { i: number; n: number }[] {
  return Object.keys(GATHER_POINTS).map((id) => ({ i: Number(id), n: Math.max(0, GATHERS_A_DAY - (g.used[id] ?? 0)) }));
}

export function installGather(w: World): void {
  w.on("MaterialExtension.3_4_0", (s, p) => {
    s.sendBytes(S.ext({ _cmd: "3_4_0", l: left(gatheredOf(p, w.now())) }), "3_4_0");
  });
  w.on("MaterialExtension.3_4_2", async (s: Session, p, params) => {
    const q = (params ?? {}) as { id?: unknown; c?: unknown };
    const id = Number(q.id) || 0;
    const item = GATHER_POINTS[id];
    const reply = (r: number) => s.sendBytes(S.ext({ _cmd: "3_4_2", r, id }), "3_4_2");
    // (the codes are the client's ResultConst: 16 超过来源限制, 14 超过来源每日限制)
    if (!item) return reply(16);
    const g = gatheredOf(p, w.now());
    if ((g.used[String(id)] ?? 0) >= GATHERS_A_DAY) return reply(14);
    g.used[String(id)] = (g.used[String(id)] ?? 0) + 1;
    change(s, p, [[ITEM, item, 1]], Number(q.c) || 0);
    await w.save(p);
    reply(1);
  });
}
