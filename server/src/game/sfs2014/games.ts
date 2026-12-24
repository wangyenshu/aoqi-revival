// The mini-games (SmallGameExtension; GameClient of the client and of game/gameservice, the later
// game service that holds the later copies' game code):
//   18_0 {gid, g | jr}           a game (or its level) starts          → {r: 1}
//   18_1 / 18_2 {pos}            a level ends / the game pauses        → {r: 1}
//   18_3 {s: score, g: level, c: change set, x}  the game ends         → {r: 1, g: 金币, pc: −1}
//   18_4 {gi} / 18_5 / 18_10     the best level, the games, the week's ranking
// r is a GameResult (1 SUCCESS). RECONSTRUCTED: the 2014 server's rewards are lost; a game gives
// 金币 by its score (the curve of the 摘星高手 code's own estimate, getGameCoin: 3 for each 1,000
// points up to 100,000, then fewer), at least 10 for any score (精灵连连看: its panel's score / 9), under the game's change set, and
// the server keeps each game's best score and level (the 游戏王 ranking of 单机模式 holds the player
// alone).
import type { Session } from "../../core/emulator.ts";
import { MONEY, change } from "./materials.ts";
import { S } from "./protocol.ts";
import type { PlayerState, World } from "./server.ts";

const JIN_BI = 1;

interface GameRec {
  best: number;
  level: number;
  plays: number;
}

function gamesOf(p: PlayerState): Record<string, GameRec> {
  return ((p.record.games as Record<string, GameRec>) ??= {});
}

/** Games whose code shows the 金币 it expects by its own rule: 精灵连连看 (gid 1, llk FinishForm:
 *  score / 9). */
const OWN_RULE: Record<string, (score: number) => number> = { "1": (score) => Math.floor(score / 9) };

/** 金币 for a score of game gid (the 摘星高手 code's getGameCoin, doubled as it does, at least 10;
 *  the game's own rule where its code shows one). */
export function coinsFor(score: number, gid = ""): number {
  if (OWN_RULE[gid]) return OWN_RULE[gid](Math.max(0, score));
  if (score <= 0) return 0;
  let k = Math.floor(score / 1000);
  if (k <= 100) k *= 3;
  else if (k <= 500) k = 300 + (k - 100);
  else k = 700 + Math.floor((k - 500) / 8);
  return Math.max(10, k * 2);
}

export function installGames(w: World): void {
  const send = (s: Session, cmd: string, body: Record<string, unknown>) => s.sendBytes(S.ext({ _cmd: cmd, ...body }), cmd);
  w.on("SmallGameExtension.18_0", (s, p, params) => {
    const gid = String((params as { gid?: unknown }).gid ?? "0");
    p.record.playingGame = gid;
    send(s, "18_0", { r: 1, gid: Number(gid) });
  });
  w.on("SmallGameExtension.18_1", (s) => send(s, "18_1", { r: 1 }));
  w.on("SmallGameExtension.18_2", (s) => send(s, "18_2", { r: 1 }));
  w.on("SmallGameExtension.18_3", async (s, p, params) => {
    const q = (params ?? {}) as { s?: unknown; g?: unknown; c?: unknown };
    const score = Math.max(0, Math.floor(Number(q.s) || 0));
    const level = Math.max(0, Math.floor(Number(q.g) || 0));
    const gid = String(p.record.playingGame ?? "0");
    const rec = (gamesOf(p)[gid] ??= { best: 0, level: 0, plays: 0 });
    rec.best = Math.max(rec.best, score);
    rec.level = Math.max(rec.level, level);
    rec.plays += 1;
    const gold = coinsFor(score, gid);
    if (gold) change(s, p, [[MONEY, JIN_BI, gold]], Number(q.c) || 0);
    s.note(`game ${gid}: ${p.name} scored ${score} (level ${level}), ${gold} 金币`);
    send(s, "18_3", { r: 1, g: gold, pc: -1, s: score });
    await w.save(p);
  });
  w.on("SmallGameExtension.18_4", (s, p, params) => {
    const gid = String((params as { gi?: unknown }).gi ?? "0");
    send(s, "18_4", { r: 1, gi: Number(gid), g: gamesOf(p)[gid]?.level ?? 0 });
  });
  w.on("SmallGameExtension.18_5", (s, p) => {
    const gl = Object.entries(gamesOf(p)).map(([id, r]) => ({ gi: Number(id), s: r.best, g: r.level, c: r.plays }));
    send(s, "18_5", { r: 1, gl });
  });
  w.on("SmallGameExtension.18_10", (s, p, params) => {
    const gid = String((params as { gi?: unknown }).gi ?? "0");
    const r = gamesOf(p)[gid];
    send(s, "18_10", { r: 1, gi: Number(gid), rl: r ? [{ n: p.name, s: r.best, rk: 1 }] : [], mr: r ? 1 : 0 });
  });
}
