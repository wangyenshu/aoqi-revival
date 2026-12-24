// 活动 (ConfigurableActivityExtension 1007_1 {cai: activity, ai: action, ci: change set, ip: data}):
// the configurable activities of the 2014 client (NewActivityClitent.act). The answer repeats cai and
// ai with the action's result (r 1: done, the convention of the game's answers); an activity the
// server does not know yet gets {r: 1} and nothing else (its script then shows what it has, rather
// than the 出错:0 dialog at every login).
//
// Activity 51 is the newbie quest's opening fight (taskext/task0: Task0_1Initailler plays the
// battle result br it gets for act(51, 1)): RECONSTRUCTED, the 2014 server's line-up is not known;
// the story's (小诺's 诺亚 and 修尔 against 暗影大帝, whom they beat) is played.

import type { Session } from "../../core/emulator.ts";
import { fight } from "./battle.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

export type ActionHandler = (s: Session, p: PlayerState, ai: number, ip: unknown, ci: number) => Record<string, unknown> | Promise<Record<string, unknown>>;

const ACTIVITIES = new Map<number, ActionHandler>();

/** Registers what activity `cai`'s actions do (the activity modules of activities.ts and others). */
export function onActivity(cai: number, h: ActionHandler): void {
  ACTIVITIES.set(cai, h);
}

onActivity(51, (_s, p, ai) => {
  if (ai !== 1) return { r: 1 };
  const hero = { name: "小诺", nick: "小诺", npc: true, pets: [{ id: 496, lvl: 100 }, { id: 512, lvl: 100 }] };
  const shadow = { name: "暗影大帝", nick: "暗影大帝", npc: true, pets: [{ id: 384, lvl: 60 }] };
  const { br } = fight(hero, shadow, 1, p.room?.name ?? "petcentercopy", 51);
  return { r: 1, br };
});

export function installActivities(w: World): void {
  w.on("ConfigurableActivityExtension.1007_1", async (s, p, params) => {
    const q = (params ?? {}) as { cai?: unknown; ai?: unknown; ci?: unknown; ip?: unknown };
    const cai = Number(q.cai) || 0;
    const ai = Number(q.ai) || 0;
    const h = ACTIVITIES.get(cai);
    const out = h ? await h(s, p, ai, q.ip, Number(q.ci) || 0) : { r: 1 };
    if (!h) s.note(`activity ${cai} action ${ai}: not known`);
    s.sendBytes(S.ext({ _cmd: "1007_1", cai, ai, ...out }), `1007_1 ${cai}/${ai}`);
    await w.save(p);
  });
}
