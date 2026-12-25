// Bundled to dist/emulator.js. Starts the 2014 game server inside the page and routes Ruffle's
// proxied sockets to it (单机模式: one player, saves in IndexedDB).

import { GameClock } from "../core/clock.ts";
import { Emulator } from "../core/emulator.ts";
import { ConsoleRecorder, MemoryRecorder, NullRecorder, TeeRecorder } from "../core/recorder.ts";
import { makeToolbox } from "../game/sfs2014/battle.ts";
import { SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../game/sfs2014/server.ts";
import { IdbStore } from "./idbStore.ts";
import { installInPageSockets } from "./shim.ts";

export interface InPageConfig {
  /** Prefix of the fake proxy URLs, e.g. "ws://in-page.aoqi/" + port. */
  proxyPrefix: string;
  date?: string;
  verbose?: boolean;
}

/** Frames the page keeps with ?verbose=1 (window.aoqi.frames). Without it the page keeps none and
 *  makes no records (a record formats its frame as hex and text: kept for hours, thousands of them
 *  took hundreds of MB and made a long session slow). */
export const FRAMES_KEPT = 5000;

export function startInPage(cfg: InPageConfig) {
  const memory = new MemoryRecorder(FRAMES_KEPT);
  const emulator = new Emulator({
    framing: SFS2014_FRAMING,
    codec: sfs2014Codec,
    clock: new GameClock(cfg.date || undefined),
    store: new IdbStore(),
    recorder: cfg.verbose ? new TeeRecorder(memory, new ConsoleRecorder()) : new NullRecorder(),
    answerPolicy: false,
  });
  const world = installSfs2014(emulator);
  installInPageSockets(emulator, {
    match: (url) => (url.startsWith(cfg.proxyPrefix) ? Number(url.slice(cfg.proxyPrefix.length)) || 0 : undefined),
  });
  // The page's toolbox and battle sandbox (boot.js) reach the server here.
  return { emulator, world, frames: memory.records, toolbox: makeToolbox(world) };
}

(globalThis as unknown as { AoqiEmulator: unknown }).AoqiEmulator = { startInPage };
