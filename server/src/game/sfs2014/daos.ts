// The 六道 of 七宝神殿 (seventemple): 忍者道, 功夫道, 精灵道, 超级道, 天空道, 幽冥道, the guards 8–13 of
// 王者之路 (kingroad.ts). Their 2014 scripts survive (interactext/renzhedao/renzhedao1 and 2, kungfudao,
// fairydao, superdao, skydao, ghostdao, all of 2014-01); what each sends and reads is written from them
// below, and the rules from their panels' words. Each 道 is open once the seven of 王者之路 are beaten
// (r 7: "对不起，你还没挑战完王者之路的守护者哦！"); its boss, beaten, gives one of its 之魂 (a limit a day:
// rc 12 "…之魂已达今日获得上限！"); one 之魂 put into the 道's 封印 calls the 道's 精灵 into the scene
// ("一个…之魂只能召唤一只…哦！捕捉失败的话，就要再次召唤哦"), and catching it (a 精灵球 armed in 战术)
// marks the guard beaten (the client's kingRoadService.setChallengeSuc; here too, for the map).
//
// 忍者道 (renzhedao2 the boss, renzhedao1 the seal; PJXExtension 2_8_*; 忍者之魂 158, 飞鸟 379):
//   2_8_0              → {hb the 飞鸟 called, brn the real one shown today (10 钻石)}
//   2_8_1 {ci}         a fight with one of the five 影分身: "从5个影分身中找到千鸟丸的真身"; the real
//                      one: 千鸟丸 with four 影千鸟丸 (60381, 60380: the 2012 video "威震天下VS忍者道"
//                      shows him with four dark copies); another: the 忍者木桩 (60379; "可恶！这次没有
//                      找到真身！") → {r, br, ninja: the real one, rc}
//   2_8_3 {ci}         the real one shown for 10 钻石 for the day → {r} (10: shown already)
//   2_8_A / 2_8_2 {ci} 飞鸟 called with a 忍者之魂 / fought (a catch)
// 功夫道 (kungfudao; 2_9_*; 功夫之魂 171, 熊猫小宝 391): 七步梅花桩, the panda at the end.
//   2_9_0              → {hb}; the player is back on the bank (the steps start again)
//   2_9_1 {ci}         the next step: five 梅花怪 (60392; the video "威震天下VS功夫道"), a win may leave a
//                      不良状态 (si: "打败5只梅花怪，有机会获得不良状态", at most three); the seventh
//                      step 功夫熊猫 (60393) → {r, br, si, kungfu: the panda's fight, rc}; lost: back
//                      to the bank ("真可惜！输给了梅花怪，只能重头再来了！")
//   2_9_3 {ci, si}     a 状态 cleared for 10 钻石;  2_9_A / 2_9_2 {ci} 熊猫小宝 called / fought
// 精灵道 (fairydao; 2_10_*; 精灵之魂 203, 芙拉 450): 芙拉洛 calls five of the ten 召唤精灵 (暴击灵 …
//   破档灵, 456–465), each making her stronger ("对芙拉洛：三防增加30%" …); three fights a round with
//   them weaken her.  to: {fc spirit fights used, wi the spirits beaten and ri those called (186 +
//   1–10, "a,b"), in: not called yet}.
//   2_10_1 → {hb, to};  2_10_0 the call;  2_10_2 {ci, pi}: pi 1–10 a spirit (five of it), 11 芙拉洛
//   with the spirits left → {r, br, to, rc};  2_10_4 {ci, pi} a spirit sent away for 10 钻石;
//   2_10_5 {ci} a new round for 3 钻石 → {r, to};  2_10_6 / 2_10_3 {ci} 芙拉 called / fought
// 超级道 (superdao; 2_11_*; 超级之魂 285, 雷克 545): 雷克萨 (60547) with fi + 1 雷兽 (548; 3 at first):
//   "胜利5场即可通过试炼 … 每次胜利将增多1只雷兽，战败则减少1只雷兽" (at least two; three losses end
//   it: SuperDaoData.MaxLoseCount).  to: {wc wins, fc losses, fi, hb}.
//   2_11_1 → {to};  2_11_2 {ci, mi} → {r, br, to, rc};  2_11_5 {ci} a 雷兽 sent away for 10 钻石;
//   2_11_4 / 2_11_3 {ci} 雷克 called / fought
// 天空道 (skydao; 2_15_*; 天空之魂 319, 小飞狮 627): 光明狮王 (60629) flies ("飞翔状态的光明狮王免疫精灵的
//   近身攻击") with four 小飞兽 (pet6–9); each 小飞兽 beaten takes ten levels from him; five rounds,
//   the last is his; 10 钻石 of magic bind him.  to: {hb, ht bound, hs called, fc, wi the beaten}.
//   2_15_1 → {to};  2_15_A the call;  2_15_2 {ci, fi}: 0 光明狮王, 6–9 a 小飞兽 → {r, br, to, rc};
//   2_15_5 {ci} the binding;  2_15_4 / 2_15_3 {ci} 小飞狮 called / fought
// 幽冥道 (ghostdao; 2_16_*; 幽冥之魂 346, 小幽冥 710): 幽冥灵主 (60712) trains in the dark (his hp
//   grows each round) for ten rounds; four 幽冥兽 (725–733, one per 增益: 暴击 物攻 魔攻 伤害 命中 闪避
//   气势 格挡 超攻) beaten make the player stronger; 圣灵石 (10 钻石) stops his training.
//   to: {fc, wi the 幽冥兽 beaten (1–9, "a,b"), ri the four in the scene, sc the round stopped (−1),
//   hs started, hb}.
//   2_16_1 → {to};  2_16_A the start;  2_16_2 {ci, fi}: 0 幽冥灵主, 1–9 a 幽冥兽 → {r, br, to, rc};
//   2_16_5 {ci} the 圣灵石 → {r, to};  2_16_4 / 2_16_3 {ci} 小幽冥 called / fought
//
// RECONSTRUCTED: the levels (the bosses 50–60, their 精灵 below), how the panels' strengths become the
// battle's (the 召唤精灵's and 幽冥兽's 增益 as attack, defence and hp factors; 飞翔: three times the
// defence unless bound; the dark: hp +30% a round), the 之魂 a day (5), what a 小飞兽 or 幽冥兽 gives
// (100 金币), the 状态 of 功夫道 (each takes 12% of the player's attack in the panda's fight), and
// the called 精灵's level (20, the panels' "20").
import type { Session } from "../../core/emulator.ts";
import {
  BALL_POWER, type PetSpec, type SideSpec, bagOf, battleItemsOf, expFor, fight, gainExp, petWire, sideOfPlayer, tryCatch, useBall,
} from "./battle.ts";
import { isGuardBeaten, kingRoadStep, markGuardBeaten } from "./kingroad.ts";
import { ITEM, MONEY, amountOf, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

const DIAMOND = 2;
const JIN_BI = 1;
const SOULS_A_DAY = 5;
const CALLED_LEVEL = 20;

type Send = (s: Session, cmd: string, body: Record<string, unknown>) => void;
type Handler = (s: Session, p: PlayerState, params: unknown) => void | Promise<void>;

interface Dao {
  /** the guard of 王者之路 the 道 is */
  guard: number;
  soul: number;
  /** the 精灵 the 之魂 calls */
  called: number;
  scene: string;
  level: number;
}

const DAOS: Record<string, Dao> = {
  rz: { guard: 8, soul: 158, called: 379, scene: "renzhedao2", level: 50 },
  kf: { guard: 9, soul: 171, called: 391, scene: "kungfudao", level: 52 },
  fy: { guard: 10, soul: 203, called: 450, scene: "fairydao", level: 55 },
  sp: { guard: 11, soul: 285, called: 545, scene: "superdao", level: 55 },
  sk: { guard: 12, soul: 319, called: 627, scene: "skydao", level: 60 },
  gh: { guard: 13, soul: 346, called: 710, scene: "ghostdao", level: 60 },
};

const NINJA = 60381;
const NINJA_SHADOW = 60380;
const NINJA_STUMP = 60379;
const PLUM = 60392;
const PANDA = 60393;
const FAIRY = 60452;
const SPIRIT_BASE = 455; // 456 暴击灵 … 465 破档灵 (FairyDaoPet.petNameArray, 1–10)
const SPIRIT_FRAME = 186; // the spirits' numbers in the messages: 186 + 1–10
const REXXAR = 60547;
const THUNDER_BEAST = 548;
const LION = 60629;
const SKY_BEAST = 627;
const GHOST_LORD = 60712;
const GHOST_BEAST_BASE = 724; // 725 暴击幽冥兽 … 733 超攻幽冥兽 (GhostDaoData.BUFFER_NAME, 1–9)

/** The 召唤精灵's strength given to 芙拉洛 (the panel: 暴击率+30%, 闪避率+20%, 生命上限+5000, 三防+30%,
 *  格挡率+50%, 魔攻+40%, 超攻+3000, 起始气势+50, 命中率+50%, 破除格挡+50%) as attack/defence/hp. */
const SPIRIT_BUFF: [number, number, number][] = [
  [1.15, 1, 1], [1, 1.15, 1], [1, 1, 1.5], [1, 1.3, 1], [1, 1.2, 1], [1.25, 1, 1], [1.2, 1, 1], [1.1, 1, 1], [1.1, 1, 1], [1.1, 1, 1],
];
/** The 幽冥兽's 增益 for the player (伤害+10% 物攻+1000 魔攻+10% … 格挡+10% 超攻+10% 起始气势+15). */
const GHOST_BUFF: [number, number][] = [
  [0.08, 0], [0.08, 0], [0.08, 0], [0.08, 0], [0.06, 0], [0, 0.1], [0.06, 0], [0, 0.1], [0.08, 0],
];
// the boss in the middle, the first four beside it at the corners (spread over the arena), then the rest
const CELLS = [4, 0, 2, 6, 8, 1, 3, 5, 7];

interface DaoRecs {
  day: string;
  souls: Record<string, number>;
  rz: { hb: boolean; shown: boolean };
  kf: { hb: boolean; step: number; states: number[] };
  fy: { hb: boolean; fc: number; wi: number[]; ri: number[]; called: boolean };
  sp: { hb: boolean; wc: number; fc: number; fi: number };
  sk: { hb: boolean; fc: number; wi: number[]; ht: boolean; hs: boolean };
  gh: { hb: boolean; fc: number; wi: number[]; ri: number[]; sc: number; hs: boolean };
}

function chinaDate(ms: number): string {
  return new Date(ms + 8 * 3600000).toISOString().slice(0, 10);
}

function pick<T>(list: T[], n: number, rnd: () => number): T[] {
  const a = [...list];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(rnd() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a.slice(0, n);
}

const range = (a: number, b: number) => Array.from({ length: b - a + 1 }, (_, k) => a + k);
const newFairy = (rnd: () => number) => ({ fc: 0, wi: [] as number[], ri: pick(range(1, 10), 5, rnd), called: false });
const newSuper = () => ({ wc: 0, fc: 0, fi: 3 });
const newSky = () => ({ fc: 0, wi: [] as number[], ht: false, hs: false });
const newGhost = (rnd: () => number) => ({ fc: 0, wi: [] as number[], ri: pick(range(1, 9), 4, rnd), sc: -1, hs: false });

function daosOf(p: PlayerState, now: number, rnd: () => number): DaoRecs {
  const acts = ((p.record.acts as Record<string, unknown>) ??= {});
  const r = ((acts.daos as DaoRecs) ??= {
    day: "",
    souls: {},
    rz: { hb: false, shown: false },
    kf: { hb: false, step: 0, states: [] },
    fy: { hb: false, ...newFairy(rnd) },
    sp: { hb: false, ...newSuper() },
    sk: { hb: false, ...newSky() },
    gh: { hb: false, ...newGhost(rnd) },
  });
  const day = chinaDate(now);
  if (r.day !== day) {
    r.day = day;
    r.souls = {};
    r.rz.shown = false;
    Object.assign(r.kf, { step: 0, states: [] });
    Object.assign(r.fy, newFairy(rnd));
    Object.assign(r.sp, newSuper());
    Object.assign(r.sk, newSky());
    Object.assign(r.gh, newGhost(rnd));
  }
  return r;
}

/** The player's side, its attack and defence raised by a, d (0.1: +10%). */
function strengthened(p: PlayerState, a: number, d: number): SideSpec {
  const me = sideOfPlayer(p);
  if (a || d) me.pets = me.pets.map((x) => ({ ...x, atkPct: Math.max(0.1, 1 + a), dfnPct: Math.max(0.1, 1 + d) }));
  return me;
}

/** A 道's fight: the battle, experience for a win. */
function daoFight(s: Session, p: PlayerState, me: SideSpec, foes: PetSpec[], name: string, scene: string, rules = {}) {
  const pets = foes.slice(0, 9).map((f, k) => ({ ...f, cell: f.cell ?? CELLS[k] }));
  const { br, win } = fight(me, { name, nick: name, npc: true, pets }, 1, scene, Date.now(), rules);
  if (win === 0) {
    const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
    br["1er"] = gainExp(p, fought, expFor(pets));
    s.sendBytes(S.ext({ _cmd: "2_1_0", pl: bagOf(p).filter((x) => fought.includes(x.uid)).map(petWire) }), "2_1_0 experience");
  }
  s.note(`七宝神殿 ${scene}: ${p.name} against ${name} (${pets.length} 精灵, lv ${pets[0].lvl}): ${win === 0 ? "won" : "lost"}`);
  return { br, won: win === 0 };
}

const copies = (id: number, lvl: number, n: number): PetSpec[] => Array.from({ length: n }, () => ({ id, lvl }));

export function installDaos(w: World): void {
  const send: Send = (s, cmd, body) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), `${cmd} 七宝神殿`);
  const on = (cmd: string, h: Handler) => w.on(`PJXExtension.${cmd}`, h);
  const recs = (p: PlayerState) => daosOf(p, w.now().getTime(), Math.random);
  const pay = (s: Session, p: PlayerState, n: number) => {
    if (amountOf(p, MONEY, DIAMOND) < n) return false;
    change(s, p, [[MONEY, DIAMOND, -n]]);
    return true;
  };
  const open = (p: PlayerState) => kingRoadStep(p) >= 7;
  /** The boss's 之魂 on the change set, under the day's limit: the answer's rc. */
  const soul = (s: Session, p: PlayerState, key: string, set: number): number => {
    const r = recs(p);
    if ((r.souls[key] ?? 0) >= SOULS_A_DAY) return 12;
    r.souls[key] = (r.souls[key] ?? 0) + 1;
    change(s, p, [[ITEM, DAOS[key].soul, 1]], set);
    return 1;
  };
  /** 2_x frontend call: a 之魂 put into the 封印 calls the 道's 精灵 into the scene. */
  const callPet = (cmd: string, key: keyof Omit<DaoRecs, "day" | "souls">) =>
    on(cmd, async (s, p) => {
      const d = DAOS[key];
      const r = recs(p)[key];
      if (r.hb) return send(s, cmd, { r: 1 });
      if (isGuardBeaten(p, d.guard)) return send(s, cmd, { r: 10 });
      if (amountOf(p, ITEM, d.soul) < 1) return send(s, cmd, { r: 23 });
      change(s, p, [[ITEM, d.soul, -1]]);
      r.hb = true;
      send(s, cmd, { r: 1 });
      await w.save(p);
    });
  /** 2_x beckon: the fight with the called 精灵; beaten, a 精灵球 armed is thrown (the guard beaten when
   *  it catches). */
  const fightPet = (cmd: string, key: keyof Omit<DaoRecs, "day" | "souls">) =>
    on(cmd, async (s, p) => {
      const d = DAOS[key];
      const r = recs(p)[key];
      if (!r.hb) return send(s, cmd, { r: 2 });
      r.hb = false;
      const wild: PetSpec = { id: d.called, lvl: CALLED_LEVEL };
      const me = sideOfPlayer(p);
      const { br, win } = fight(me, { name: "召唤精灵", nick: "召唤精灵", npc: true, pets: [wild] }, 100, d.scene);
      if (win === 0) {
        const fought = me.pets.map((x) => x.uid ?? 0).filter(Boolean);
        br["1er"] = gainExp(p, fought, expFor([wild]));
        const ball = battleItemsOf(p)[0];
        if (ball && useBall(s, p)) {
          const caught = tryCatch(p, String(br.bi), wild, Math.random, BALL_POWER[ball.id] ?? 1);
          if (caught) {
            br["1cr"] = caught;
            markGuardBeaten(p, d.guard);
          }
        }
      }
      send(s, cmd, { r: 1, br });
      await w.save(p);
    });

  // ───────────── 忍者道 ─────────────
  on("2_8_0", (s, p) => {
    const r = recs(p).rz;
    send(s, "2_8_0", { r: 1, hb: r.hb, brn: r.shown ? 1 : 0 });
  });
  on("2_8_1", async (s, p, params) => {
    if (!open(p)) return send(s, "2_8_1", { r: 7 });
    const set = Number((params as { ci?: unknown })?.ci) || 0;
    const r = recs(p).rz;
    const L = DAOS.rz.level;
    const real = r.shown || Math.random() < 0.2;
    const foes = real ? [{ id: NINJA, lvl: L }, ...copies(NINJA_SHADOW, L - 5, 4)] : copies(NINJA_STUMP, L - 15, 5);
    const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, real ? "千鸟丸" : "影分身", DAOS.rz.scene);
    let rc = 1;
    if (won && real) {
      rc = soul(s, p, "rz", set);
      r.shown = false;
    }
    send(s, "2_8_1", { r: 1, br, ninja: real, rc });
    await w.save(p);
  });
  on("2_8_3", async (s, p) => {
    const r = recs(p).rz;
    if (!open(p)) return send(s, "2_8_3", { r: 7 });
    if (r.shown) return send(s, "2_8_3", { r: 10 });
    if (!pay(s, p, 10)) return send(s, "2_8_3", { r: 32 });
    r.shown = true;
    send(s, "2_8_3", { r: 1 });
    await w.save(p);
  });
  callPet("2_8_A", "rz");
  fightPet("2_8_2", "rz");

  // ───────────── 功夫道 ─────────────
  on("2_9_0", async (s, p) => {
    const r = recs(p).kf;
    Object.assign(r, { step: 0, states: [] });
    send(s, "2_9_0", { r: 1, hb: r.hb });
    await w.save(p);
  });
  on("2_9_1", async (s, p, params) => {
    if (!open(p)) return send(s, "2_9_1", { r: 7 });
    const set = Number((params as { ci?: unknown })?.ci) || 0;
    const r = recs(p).kf;
    const L = DAOS.kf.level;
    if (r.step < 6) {
      const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(PLUM, L - 8, 5), "梅花怪", DAOS.kf.scene);
      let si = 0;
      if (won) {
        r.step++;
        if (r.states.length < 3 && Math.random() < 0.35) {
          si = 1 + Math.floor(Math.random() * 3);
          r.states.push(si);
        }
      } else Object.assign(r, { step: 0, states: [] });
      send(s, "2_9_1", { r: 1, br, kungfu: false, ...(si ? { si } : {}) });
    } else {
      const me = strengthened(p, -0.12 * r.states.length, 0);
      const { br, won } = daoFight(s, p, me, [{ id: PANDA, lvl: L }, ...copies(PLUM, L - 8, 2)], "功夫熊猫", DAOS.kf.scene);
      const rc = won ? soul(s, p, "kf", set) : 1;
      Object.assign(r, { step: 0, states: [] });
      send(s, "2_9_1", { r: 1, br, kungfu: true, rc });
    }
    await w.save(p);
  });
  on("2_9_3", async (s, p, params) => {
    const si = Number((params as { si?: unknown })?.si) || 0;
    const r = recs(p).kf;
    const k = r.states.indexOf(si);
    if (k < 0) return send(s, "2_9_3", { r: 2 });
    if (!pay(s, p, 10)) return send(s, "2_9_3", { r: 32 });
    r.states.splice(k, 1);
    send(s, "2_9_3", { r: 1 });
    await w.save(p);
  });
  callPet("2_9_A", "kf");
  fightPet("2_9_2", "kf");

  // ───────────── 精灵道 ─────────────
  const fairyTo = (r: DaoRecs["fy"]) => ({
    fc: r.fc, wi: r.wi.map((x) => x + SPIRIT_FRAME).join(","), ri: r.ri.map((x) => x + SPIRIT_FRAME).join(","), in: !r.called,
  });
  on("2_10_1", (s, p) => {
    const r = recs(p).fy;
    send(s, "2_10_1", { r: 1, hb: r.hb, to: fairyTo(r) });
  });
  on("2_10_0", async (s, p) => {
    if (!open(p)) return send(s, "2_10_0", { r: 7 });
    recs(p).fy.called = true;
    send(s, "2_10_0", { r: 1 });
    await w.save(p);
  });
  on("2_10_2", async (s, p, params) => {
    if (!open(p)) return send(s, "2_10_2", { r: 7 });
    const q = (params ?? {}) as { ci?: unknown; pi?: unknown };
    const set = Number(q.ci) || 0;
    const pi = Number(q.pi) || 0;
    const r = recs(p).fy;
    const L = DAOS.fy.level;
    if (pi >= 1 && pi <= 10) {
      if (!r.called || !r.ri.includes(pi) || r.wi.includes(pi)) return send(s, "2_10_2", { r: 2 });
      if (r.fc >= 3) return send(s, "2_10_2", { r: 3 });
      r.fc++;
      const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(SPIRIT_BASE + pi, L - 10, 5), "召唤精灵", DAOS.fy.scene);
      if (won) r.wi.push(pi);
      send(s, "2_10_2", { r: 1, br, to: fairyTo(r) });
    } else {
      const left = r.called ? r.ri.filter((x) => !r.wi.includes(x)) : [];
      const boss: PetSpec = { id: FAIRY, lvl: L, atkPct: 1, dfnPct: 1, hpPct: 1 };
      for (const x of left) {
        const [a, d, h] = SPIRIT_BUFF[x - 1];
        boss.atkPct! *= a;
        boss.dfnPct! *= d;
        boss.hpPct! *= h;
      }
      const foes = [boss, ...left.map((x) => ({ id: SPIRIT_BASE + x, lvl: L - 10 }))];
      const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, "芙拉洛", DAOS.fy.scene);
      const rc = won ? soul(s, p, "fy", set) : 1;
      Object.assign(r, newFairy(Math.random));
      send(s, "2_10_2", { r: 1, br, to: fairyTo(r), rc });
    }
    await w.save(p);
  });
  on("2_10_4", async (s, p, params) => {
    const pi = (Number((params as { pi?: unknown })?.pi) || 0) - SPIRIT_FRAME;
    const r = recs(p).fy;
    if (!r.ri.includes(pi) || r.wi.includes(pi)) return send(s, "2_10_4", { r: 2 });
    if (!pay(s, p, 10)) return send(s, "2_10_4", { r: 32 });
    r.wi.push(pi);
    send(s, "2_10_4", { r: 1, to: fairyTo(r) });
    await w.save(p);
  });
  on("2_10_5", async (s, p) => {
    const r = recs(p).fy;
    if (!pay(s, p, 3)) return send(s, "2_10_5", { r: 32 });
    Object.assign(r, newFairy(Math.random));
    send(s, "2_10_5", { r: 1, to: fairyTo(r) });
    await w.save(p);
  });
  callPet("2_10_6", "fy");
  fightPet("2_10_3", "fy");

  // ───────────── 超级道 ─────────────
  const superTo = (r: DaoRecs["sp"]) => ({ wc: r.wc, fc: r.fc, fi: r.fi, hb: r.hb });
  on("2_11_1", (s, p) => send(s, "2_11_1", { r: 1, to: superTo(recs(p).sp) }));
  on("2_11_2", async (s, p, params) => {
    if (!open(p)) return send(s, "2_11_2", { r: 7 });
    const set = Number((params as { ci?: unknown })?.ci) || 0;
    const r = recs(p).sp;
    const L = DAOS.sp.level;
    const foes = [{ id: REXXAR, lvl: L }, ...copies(THUNDER_BEAST, L - 10, r.fi + 1)];
    const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, "雷克萨", DAOS.sp.scene);
    let rc = 1;
    if (won) {
      r.wc++;
      r.fi = Math.min(7, r.fi + 1);
    } else {
      r.fc++;
      r.fi = Math.max(1, r.fi - 1);
    }
    if (r.wc >= 5) {
      rc = soul(s, p, "sp", set);
      Object.assign(r, newSuper());
    } else if (r.fc >= 3) Object.assign(r, newSuper());
    send(s, "2_11_2", { r: 1, br, to: superTo(r), rc });
    await w.save(p);
  });
  on("2_11_5", async (s, p) => {
    const r = recs(p).sp;
    if (r.fi <= 1) return send(s, "2_11_5", { r: 2 });
    if (!pay(s, p, 10)) return send(s, "2_11_5", { r: 32 });
    r.fi--;
    send(s, "2_11_5", { r: 1, to: superTo(r) });
    await w.save(p);
  });
  callPet("2_11_4", "sp");
  fightPet("2_11_3", "sp");

  // ───────────── 天空道 ─────────────
  const skyTo = (r: DaoRecs["sk"]) => ({ hb: r.hb, ht: r.ht, hs: r.hs, fc: r.fc, wi: r.wi.join(",") });
  on("2_15_1", (s, p) => send(s, "2_15_1", { r: 1, to: skyTo(recs(p).sk) }));
  on("2_15_A", async (s, p) => {
    if (!open(p)) return send(s, "2_15_A", { r: 7 });
    recs(p).sk.hs = true;
    send(s, "2_15_A", { r: 1 });
    await w.save(p);
  });
  on("2_15_2", async (s, p, params) => {
    if (!open(p)) return send(s, "2_15_2", { r: 7 });
    const q = (params ?? {}) as { ci?: unknown; fi?: unknown };
    const set = Number(q.ci) || 0;
    const fi = Number(q.fi) || 0;
    const r = recs(p).sk;
    const L = DAOS.sk.level;
    if (r.fc >= 5) return send(s, "2_15_2", { r: 3 });
    if (fi && (fi < 6 || fi > 9 || r.wi.includes(fi))) return send(s, "2_15_2", { r: 2 });
    r.fc++;
    const fly = r.ht ? 1 : 3;
    const beastsLeft = [6, 7, 8, 9].filter((x) => !r.wi.includes(x));
    let rc = 1;
    if (fi === 0) {
      const lvl = Math.max(10, L - 10 * r.wi.length);
      const foes = [{ id: LION, lvl, dfnPct: fly }, ...beastsLeft.map(() => ({ id: SKY_BEAST, lvl: L - 15, dfnPct: fly }))];
      const { br, won } = daoFight(s, p, sideOfPlayer(p), foes, "光明狮王", DAOS.sk.scene, { maxRounds: 5, timeoutWinner: 1 });
      if (won) {
        rc = soul(s, p, "sk", set);
        Object.assign(r, newSky());
      } else if (r.fc >= 5) Object.assign(r, newSky());
      send(s, "2_15_2", { r: 1, br, to: skyTo(r), rc });
    } else {
      const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(SKY_BEAST, L - 15, 3).map((x) => ({ ...x, dfnPct: fly })), "小飞兽", DAOS.sk.scene);
      if (won) {
        r.wi.push(fi);
        change(s, p, [[MONEY, JIN_BI, 100]], set);
      }
      if (!won && r.fc >= 5) Object.assign(r, newSky());
      send(s, "2_15_2", { r: 1, br, to: skyTo(r), rc });
    }
    await w.save(p);
  });
  on("2_15_5", async (s, p) => {
    const r = recs(p).sk;
    if (r.ht) return send(s, "2_15_5", { r: 1 });
    if (!pay(s, p, 10)) return send(s, "2_15_5", { r: 32 });
    r.ht = true;
    send(s, "2_15_5", { r: 1 });
    await w.save(p);
  });
  callPet("2_15_4", "sk");
  fightPet("2_15_3", "sk");

  // ───────────── 幽冥道 ─────────────
  const ghostTo = (r: DaoRecs["gh"]) => ({ fc: r.fc, wi: r.wi.join(","), hb: r.hb, ri: r.ri.join(","), sc: r.sc, hs: r.hs });
  on("2_16_1", (s, p) => send(s, "2_16_1", { r: 1, to: ghostTo(recs(p).gh) }));
  on("2_16_A", async (s, p) => {
    if (!open(p)) return send(s, "2_16_A", { r: 7 });
    recs(p).gh.hs = true;
    send(s, "2_16_A", { r: 1 });
    await w.save(p);
  });
  on("2_16_2", async (s, p, params) => {
    if (!open(p)) return send(s, "2_16_2", { r: 7 });
    const q = (params ?? {}) as { ci?: unknown; fi?: unknown };
    const set = Number(q.ci) || 0;
    const fi = Number(q.fi) || 0;
    const r = recs(p).gh;
    const L = DAOS.gh.level;
    if (!r.hs) return send(s, "2_16_2", { r: 2 });
    if (r.fc >= 10) return send(s, "2_16_2", { r: 3 });
    if (fi && !r.ri.includes(fi)) return send(s, "2_16_2", { r: 2 });
    r.fc++;
    let rc = 1;
    if (fi === 0) {
      let a = 0;
      let d = 0;
      for (const x of r.wi) {
        a += GHOST_BUFF[x - 1][0];
        d += GHOST_BUFF[x - 1][1];
      }
      const dark = r.sc >= 0 ? r.sc : r.fc;
      const foes = [{ id: GHOST_LORD, lvl: L, hpPct: 1 + 0.3 * dark }, ...r.ri.slice(0, 2).map((x) => ({ id: GHOST_BEAST_BASE + x, lvl: L - 8 }))];
      const { br, won } = daoFight(s, p, strengthened(p, a, d), foes, "幽冥灵主", DAOS.gh.scene);
      if (won) {
        rc = soul(s, p, "gh", set);
        Object.assign(r, newGhost(Math.random));
      } else if (r.fc >= 10) Object.assign(r, newGhost(Math.random));
      send(s, "2_16_2", { r: 1, br, to: ghostTo(r), rc });
    } else {
      const { br, won } = daoFight(s, p, sideOfPlayer(p), copies(GHOST_BEAST_BASE + fi, L - 8, 3), "幽冥兽", DAOS.gh.scene);
      if (won) {
        r.wi.push(fi);
        change(s, p, [[MONEY, JIN_BI, 100]], set);
        // another 幽冥兽 takes its place
        const others = range(1, 9).filter((x) => !r.ri.includes(x));
        r.ri[r.ri.indexOf(fi)] = others[Math.floor(Math.random() * others.length)];
      }
      if (r.fc >= 10) Object.assign(r, newGhost(Math.random));
      send(s, "2_16_2", { r: 1, br, to: ghostTo(r), rc });
    }
    await w.save(p);
  });
  on("2_16_5", async (s, p) => {
    const r = recs(p).gh;
    if (r.sc >= 0) return send(s, "2_16_5", { r: 1, to: ghostTo(r) });
    if (!pay(s, p, 10)) return send(s, "2_16_5", { r: 32 });
    r.sc = r.fc;
    send(s, "2_16_5", { r: 1, to: ghostTo(r) });
    await w.save(p);
  });
  callPet("2_16_4", "gh");
  fightPet("2_16_3", "gh");
}
