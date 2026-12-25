// TempActivityExtension (1005_*): the counters and marks of the scene scripts of 2012–2014 that ask
// for them through the core's ActivityClient (mmo.framework.comm.ActivityClient): getbingqibu (冰淇布),
// agglomeratedream (梦之队), the 奥奇指引 questions and others.
//
//   1005_1 {ai, ook | key, nook, tck, wck, ltk}   the activity's values  → {ai, oov, noov, tcv, wcv, ltv}
//          ook: a once-off key (oov: 1 once marked; for several keys their marks, comma-separated); nook: once-off keys, comma-separated (noov: their
//          0/1 marks, an array); tck / wck / ltk: counter keys of the day, the week, all time
//          (tcv / wcv / ltv: their counts, comma-separated, in the same order). The client keeps the
//          answer in its cache (ActivityClient.getInfoByCache, Activity_<ai>) and reads it by key.
//   1005_2 {ai, id, ci, ip}                      an action of the activity    → {r: 1, ai, id, ci}
//   1005_3 {uvk, uvv}                            a user variable set          → {[uvk]: uvv}
//   1005_A / 1005_B {ai, id, cn, ci}             counters set by the client  → {r: 1, ai, id}
// RECONSTRUCTED: what the 2014 server counted for each action is lost. Here an action counts one
// for the day, the week and all time under its id (and under "<ai>:<id>"), and marks its id once
// off; a counter key is read under its own name or under "<ai>:<key>". An action gives nothing
// (the change set ci is answered empty).
import type { Session } from "../../core/emulator.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

interface TempActs {
  /** The day (China time, YYYY-MM-DD) and the counts of that day. */
  day: string;
  today: Record<string, number>;
  /** The week (the day of its Monday) and the counts of that week. */
  week: string;
  weekly: Record<string, number>;
  ever: Record<string, number>;
  once: Record<string, number>;
  vars: Record<string, unknown>;
}

export function chinaDay(now: Date): string {
  return new Date(now.getTime() + 8 * 3600000).toISOString().slice(0, 10);
}

function chinaMonday(now: Date): string {
  const t = new Date(now.getTime() + 8 * 3600000);
  const back = (t.getUTCDay() + 6) % 7;
  return new Date(t.getTime() - back * 86400000).toISOString().slice(0, 10);
}

export function tempActsOf(p: PlayerState, now: Date): TempActs {
  const r = ((p.record.tempActs as TempActs | undefined) ??= { day: "", today: {}, week: "", weekly: {}, ever: {}, once: {}, vars: {} });
  const day = chinaDay(now);
  if (r.day !== day) Object.assign(r, { day, today: {} });
  const week = chinaMonday(now);
  if (r.week !== week) Object.assign(r, { week, weekly: {} });
  return r;
}

const keysOf = (v: unknown): string[] => (v == null || v === "" ? [] : String(v).split(",").map((k) => k.trim()));

function read(counts: Record<string, number>, ai: number, key: string): number {
  return counts[key] ?? counts[`${ai}:${key}`] ?? 0;
}

/** The answer of 1005_1 for the request `q` (exported for the tests). */
export function tempActInfo(r: TempActs, q: Record<string, unknown>): Record<string, unknown> {
  const ai = Number(q.ai) || 0;
  const ook = q.ook ?? q.key;
  const out: Record<string, unknown> = { ai };
  if (ook != null && ook !== "") {
    // one key: its mark; several (comma-separated): their marks, comma-separated
    const ks = keysOf(ook);
    out.oov = ks.length > 1 ? ks.map((k) => read(r.once, ai, k)).join(",") : read(r.once, ai, ks[0]);
  }
  if (q.nook != null) out.noov = keysOf(q.nook).map((k) => read(r.once, ai, k));
  if (q.tck != null) out.tcv = keysOf(q.tck).map((k) => read(r.today, ai, k)).join(",");
  if (q.wck != null) out.wcv = keysOf(q.wck).map((k) => read(r.weekly, ai, k)).join(",");
  if (q.ltk != null) out.ltv = keysOf(q.ltk).map((k) => read(r.ever, ai, k)).join(",");
  return out;
}

export function tempActDo(r: TempActs, ai: number, id: number): void {
  for (const k of [String(id), `${ai}:${id}`]) {
    r.today[k] = (r.today[k] ?? 0) + 1;
    r.weekly[k] = (r.weekly[k] ?? 0) + 1;
    r.ever[k] = (r.ever[k] ?? 0) + 1;
    r.once[k] = 1;
  }
}

export function installTempActs(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  const q = (params: unknown) => (params ?? {}) as Record<string, unknown>;
  w.on("TempActivityExtension.1005_1", (s, p, params) => {
    send(s, "1005_1", tempActInfo(tempActsOf(p, w.now()), q(params)));
  });
  w.on("TempActivityExtension.1005_2", async (s, p, params) => {
    const { ai, id, ci } = q(params);
    tempActDo(tempActsOf(p, w.now()), Number(ai) || 0, Number(id) || 0);
    await w.save(p);
    send(s, "1005_2", { r: 1, ai: Number(ai) || 0, id: Number(id) || 0, ci: Number(ci) || 0 });
  });
  w.on("TempActivityExtension.1005_3", async (s, p, params) => {
    const { uvk, uvv } = q(params);
    if (uvk == null) return send(s, "1005_3", {});
    tempActsOf(p, w.now()).vars[String(uvk)] = uvv;
    await w.save(p);
    send(s, "1005_3", { [String(uvk)]: uvv });
  });
  for (const cmd of ["1005_A", "1005_B"]) {
    w.on(`TempActivityExtension.${cmd}`, (s, p, params) => {
      const { ai, id } = q(params);
      send(s, cmd, { r: 1, ai: Number(ai) || 0, id: Number(id) || 0 });
    });
  }
}
