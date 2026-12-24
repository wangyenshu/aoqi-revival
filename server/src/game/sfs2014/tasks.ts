// 任务 (TaskExtension 6_*): the quests of 2012–2014 (data/tasks2014.json, written with the client's
// quest list by tools/gen_taskdefines2014.py).
//
//   6_0 the player's quests: {tl: [{tsk: "quest_step", s: state, ed: step data, t: times done,
//       at: accepted, ft: finished}]} (mmo.interfaces.task.data.UserTask.parse)
//   6_1 open a quest {tid}; 6_6 open several {tids: "a,b"} (the quests that open by themselves)
//   6_2 a step done {tsk, xt}; 6_8 the same, done with an item
//   6_3 give a quest up {tid}; 6_7 keep a step's data {tsk, xt}
//   6_4 (pushed) a quest changed {ut: UserTask, ct: 1 added, 2 moved on, 3 finished, 4 dropped, x}
//
// States (UserTaskState): 2 doing, 3 finished. A step is done when the client says so (most steps,
// type 11, are the client's: talks, films, moving to a place), or for the steps the server checks
// (15 beat a 精灵, 30 beat wild ones, 14 catch one) when the battle server reports it.
//
// RECONSTRUCTED: what a quest gives. The quests' rewards were the 2014 server's; the client only
// shows the change set the server sent with the last step (TaskBonusManager: -(quest × 100 + step)).
// Here a finished quest gives 金币, more for longer quests.

import type { Session } from "../../core/emulator.ts";
import tasksData from "./data/tasks2014.json" with { type: "json" };
import { givePet } from "./battle.ts";
import { JIN_BI, MONEY, TYPE_PET, announce, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

interface QuestDef {
  name: string;
  auto: boolean;
  /** Not switched off (TaskStarter.state 0, OFFLINE). */
  on: boolean;
  pre: number[];
  steps: number[];
  end: number[];
  types: Record<string, number>;
  params?: Record<string, string>;
}

export const QUESTS = tasksData as unknown as Record<string, QuestDef>;

const DOING = 2;
const FINISH = 3;

interface QuestRec {
  step: number;
  s: number;
  ed: string;
  t: number;
  at: number;
  ft: number;
}

function questsOf(p: PlayerState): Record<string, QuestRec> {
  return ((p.record.tasks as Record<string, QuestRec> | undefined) ??= {}) as Record<string, QuestRec>;
}

function wire(id: string, q: QuestRec) {
  return { tsk: `${id}_${q.step}`, s: q.s, ed: q.ed, t: q.t, at: q.at, ft: q.ft };
}

function push(s: Session, id: string, q: QuestRec, ct: number, x: unknown = null): void {
  s.sendBytes(S.ext({ _cmd: "6_4", ut: wire(id, q), ct, x }), `6_4 ${id}_${q.step} ct ${ct}`);
}

function canStart(p: PlayerState, id: string): boolean {
  const def = QUESTS[id];
  if (!def || !def.on || !def.steps.length) return false;
  const all = questsOf(p);
  if (all[id]) return false;
  return def.pre.every((pre) => all[pre]?.s === FINISH);
}

function open(w: World, s: Session, p: PlayerState, id: string): boolean {
  if (!canStart(p, id)) return false;
  const q: QuestRec = { step: QUESTS[id].steps[0], s: DOING, ed: "", t: 0, at: Math.floor(w.now().getTime() / 1000), ft: 0 };
  questsOf(p)[id] = q;
  push(s, id, q, 1);
  return true;
}

/** The quests that open by themselves once the ones before them are done (the newbie quests …). */
function openAuto(w: World, s: Session, p: PlayerState): void {
  for (const id of Object.keys(QUESTS)) if (QUESTS[id].auto) open(w, s, p, id);
}

function reward(id: string): [number, number, number][] {
  const n = QUESTS[id].steps.length;
  return [[MONEY, JIN_BI, Math.min(1000, 100 + 50 * n)]];
}

/**
 * 精灵 a quest gives: the newbie quest's partner. The newbie quests are the copies of January and
 * May 2016 (taskext/task0, task1: the 2014 ones are lost), whose talk at the end of quest 0 gives
 * 小元 (1284) as the player's partner, and whose guide in quest 1 points at it in the bag.
 */
const PET_REWARDS: Record<string, [number, number]> = { "0": [1284, 5] };

/** Moves quest `id` past its current step (the step must be `step`); finishes it after the last. */
function advance(w: World, s: Session, p: PlayerState, id: string, step: number, data?: string): boolean {
  const q = questsOf(p)[id];
  const def = QUESTS[id];
  if (!q || !def || q.s !== DOING || q.step !== step) return false;
  const at = def.steps.indexOf(step);
  if (def.end.includes(step) || at < 0 || at === def.steps.length - 1) {
    q.s = FINISH;
    q.t += 1;
    q.ft = Math.floor(w.now().getTime() / 1000);
    q.ed = data ?? q.ed;
    const set = -(Number(id) * 100 + step);
    const pet = PET_REWARDS[id];
    if (pet && givePet(s, p, pet[0], pet[1])) announce(s, [[TYPE_PET, pet[0], 1]], set);
    change(s, p, reward(id), set);
    push(s, id, q, 3);
    openAuto(w, s, p);
  } else {
    q.step = def.steps[at + 1];
    q.ed = "";
    push(s, id, q, 2, data ?? null);
  }
  return true;
}

function key(tsk: unknown): [string, number] | null {
  const m = /^(\d+)_(\d+)$/.exec(String(tsk ?? ""));
  return m ? [m[1], Number(m[2])] : null;
}

/**
 * The battle server's report: the player beat (`beat`) or caught (`catch`) the 精灵 `petId`, or
 * beat the quest's opponent number `petId` (`task`). Moves on the quest steps that wait for it:
 * 15 (beat "ids:count"), 30 (beat wild ones, "…|ids:count"), 14 (catch "id:count"), 16 (a quest's
 * opponent "number:count"). Returns whether any quest changed.
 */
export function questEvent(w: World, s: Session, p: PlayerState, kind: "beat" | "catch" | "task", petId: number): boolean {
  let changed = false;
  for (const [id, q] of Object.entries(questsOf(p))) {
    if (q.s !== DOING) continue;
    const def = QUESTS[id];
    const type = def?.types[String(q.step)];
    const want = kind === "catch" ? [14] : kind === "task" ? [16] : [15, 30];
    if (!type || !want.includes(type)) continue;
    const param = (def.params?.[String(q.step)] ?? "").split("|").pop() ?? "";
    const [ids, count] = param.split(":");
    const list = (ids ?? "").split(",").map(Number).filter(Boolean);
    if (list.length && !list.includes(petId)) continue;
    const need = Math.max(1, Number(count) || 1);
    const done = (Number(q.ed) || 0) + 1;
    if (done >= need) advance(w, s, p, id, q.step, String(done));
    else {
      q.ed = String(done);
      push(s, id, q, 2);
    }
    changed = true;
  }
  return changed;
}

export function installTasks(w: World): void {
  w.on("TaskExtension.6_0", (s, p) => {
    s.sendBytes(S.ext({ _cmd: "6_0", tl: Object.entries(questsOf(p)).map(([id, q]) => wire(id, q)) }), "6_0");
  });
  w.on("TaskExtension.6_1", async (s, p, params) => {
    const id = String((params as { tid?: unknown }).tid ?? "");
    const ok = open(w, s, p, id);
    s.sendBytes(S.ext({ _cmd: "6_1", tid: Number(id), r: ok ? 0 : 1 }), "6_1");
    if (ok) await w.save(p);
  });
  w.on("TaskExtension.6_6", async (s, p, params) => {
    const ids = String((params as { tids?: unknown }).tids ?? "").split(",").filter(Boolean);
    let any = false;
    for (const id of ids) any = open(w, s, p, id) || any;
    s.sendBytes(S.ext({ _cmd: "6_6" }), "6_6");
    if (any) await w.save(p);
  });
  const step = async (s: Session, p: PlayerState, params: unknown) => {
    const k = key((params as { tsk?: unknown }).tsk);
    if (!k) return;
    const xt = (params as { xt?: unknown }).xt;
    if (advance(w, s, p, k[0], k[1], Array.isArray(xt) ? xt.join(",") : undefined)) await w.save(p);
  };
  w.on("TaskExtension.6_2", step);
  w.on("TaskExtension.6_8", step);
  w.on("TaskExtension.6_3", async (s, p, params) => {
    const id = String((params as { tid?: unknown }).tid ?? "");
    const q = questsOf(p)[id];
    if (!q || q.s !== DOING) return;
    delete questsOf(p)[id];
    push(s, id, { ...q, s: 4 }, 4);
    await w.save(p);
  });
  w.on("TaskExtension.6_7", async (s, p, params) => {
    const k = key((params as { tsk?: unknown }).tsk);
    const q = k && questsOf(p)[k[0]];
    if (!q || !k || q.step !== k[1]) return;
    q.ed = String((params as { xt?: unknown }).xt ?? "");
    push(s, k[0], q, 2);
    await w.save(p);
  });
}
