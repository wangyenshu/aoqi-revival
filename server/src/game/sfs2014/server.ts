// Server side of the 2014 奥奇传说 protocol (protocol.ts): the zone login, rooms, user and room
// variables and the dispatch of extension requests to handlers. The 2014 server is lost; what it
// answered is read from the client code that reads the answers (the rebuilt libraries and the
// surviving 2014 modules). Behaviour follows SmartFoxServer 1.x, which 百田's framework mirrors.

import type { Codec, Message } from "../../core/codec.ts";
import type { Emulator, Session } from "../../core/emulator.ts";
import type { FramingSpec } from "../../core/framing.ts";
import { installAnswers } from "./answers.ts";
import { installBattles } from "./battle.ts";
import { type ClientMsg, type SfsVar, type WireUser, S, decodeClientFrame, encodeVar } from "./protocol.ts";

/** int32 length counting the bytes after it. */
export const SFS2014_FRAMING: FramingSpec = {
  lengthOffset: 0,
  lengthBytes: 4,
  littleEndian: false,
  lengthIncludesHeader: false,
  headerBytes: 4,
  maxFrame: 1 << 20,
};

export const sfs2014Codec: Codec = {
  name: "sfs2014",
  decode(frame: Uint8Array): Message {
    const f = decodeClientFrame(frame);
    const cmd = f.msg.kind === "xt" || f.msg.kind === "xtB" ? `${f.msg.ext}.${f.msg.kind === "xt" ? f.msg.cmd : "bytes"}` : f.msg.kind;
    return { cmd, seq: f.packetNum, body: f.msg, raw: frame };
  },
  encode() {
    throw new Error("sfs2014: send with Session.sendBytes(S.*)");
  },
};

/** The zone the rebuilt login names (login/LoginScreen.as ZONE). */
export const ZONE = "aoqi";

export interface PlayerRecord {
  id: number;
  name: string;
  created: number;
  /** Every field the game keeps for the player; grows as the services are rebuilt. */
  [k: string]: unknown;
}

export interface PlayerState {
  id: number;
  name: string;
  vars: Map<string, SfsVar>;
  record: PlayerRecord;
  room?: Room;
}

/** A room: one a scene (its name as the client gives it), with its players. */
export interface Room {
  id: number;
  name: string;
  maxUsers: number;
  vars: SfsVar[];
  members: Set<Session>;
}

export type XtHandler = (s: Session, p: PlayerState, params: unknown, world: World) => void | Promise<void>;

const PLAYER = "sfs2014.player";
const NAME_MAX = 16;

export class World {
  readonly handlers = new Map<string, XtHandler>();
  readonly rooms = new Map<string, Room>();
  private nextRoomId = 1;
  private readonly online = new Set<PlayerState>();
  private readonly emu: Emulator;

  constructor(emu: Emulator) {
    this.emu = emu;
    emu.onConnect((s) => {
      // The client discards everything up to the first "<…>\0" (the policy file of the era).
      s.sendBytes(S.policy(), "sfs2014: policy (client discards it)");
    });
    emu.onUnhandled((s, m) => this.handle(s, m.body as ClientMsg));
    emu.onClose((s) => {
      this.leave(s);
      const p = this.player(s);
      if (p) this.online.delete(p);
    });
  }

  private wire(s: Session): WireUser | null {
    const p = this.player(s);
    return p ? { id: p.id, name: p.name, vars: [...p.vars.values()] } : null;
  }

  /** Into a room (SmartFoxServer joinRoom): joinOK with who is there, the others told. */
  join(s: Session, name: string): void {
    const p = this.player(s);
    if (!p) return void s.sendBytes(S.joinKO("not logged in"), "joinKO");
    this.leave(s);
    let room = this.rooms.get(name);
    if (!room) {
      room = { id: this.nextRoomId++, name, maxUsers: 100, vars: [], members: new Set() };
      this.rooms.set(name, room);
    }
    room.members.add(s);
    p.room = room;
    const users = [...room.members].map((m) => this.wire(m)).filter((u): u is WireUser => !!u);
    s.sendBytes(S.joinOK(room, users), `joinOK ${name}`);
    const me = this.wire(s)!;
    for (const m of room.members) if (m !== s) m.sendBytes(S.userEnterRoom(room.id, me), "uER");
  }

  leave(s: Session): void {
    const p = this.player(s);
    const room = p?.room;
    if (!p || !room) return;
    room.members.delete(s);
    p.room = undefined;
    for (const m of room.members) m.sendBytes(S.userGone(room.id, p.id), "userGone");
    if (room.members.size === 0) this.rooms.delete(room.name);
  }

  player(s: Session): PlayerState | undefined {
    return s.data[PLAYER] as PlayerState | undefined;
  }

  /** The players logged in (单机模式: one). */
  onlinePlayers(): PlayerState[] {
    return [...this.online];
  }

  /** Writes the player's record (the store: IndexedDB in the page). */
  async save(p: PlayerState): Promise<void> {
    await this.emu.store.set(`player/${encodeURIComponent(p.name)}`, p.record);
  }

  /** An extension command: "<ExtensionName>.<cmd>". */
  on(cmd: string, h: XtHandler): this {
    this.handlers.set(cmd, h);
    return this;
  }

  private async handle(s: Session, msg: ClientMsg): Promise<void> {
    switch (msg.kind) {
      case "login":
        return this.login(s, msg.zone, msg.user);
      case "hit":
        return;
      case "logout": {
        const p = this.player(s);
        if (p) this.online.delete(p);
        s.data[PLAYER] = undefined;
        s.sendBytes(S.logout(), "logout");
        return;
      }
      case "setUvars": {
        const p = this.player(s);
        if (!p) return;
        for (const v of msg.vars) p.vars.set(v.name, v);
        if (p.room) {
          // The live client (2026 code) moves its own player itself and takes an echo of its own
          // position ("pt") for a move of another player: it would start the same move again and
          // send it again, for ever (and jump back). The sender gets its other variables only.
          const own = msg.vars.filter((v) => v.name !== "pt");
          for (const m of p.room.members) {
            if (m === s) {
              if (own.length) m.sendBytes(S.userVarsUpdate(p.room.id, p.id, own), "uVarsUpdate");
            } else m.sendBytes(S.userVarsUpdate(p.room.id, p.id, msg.vars), "uVarsUpdate");
          }
        }
        return;
      }
      case "joinRoom":
        return this.join(s, msg.room);
      case "leaveRoom":
        return this.leave(s);
      case "pubMsg": {
        const p = this.player(s);
        if (p?.room) for (const m of p.room.members) m.sendBytes(S.pubMsg(p.room.id, p.id, msg.message), "pubMsg");
        return;
      }
      case "xt":
      case "xtB": {
        const p = this.player(s);
        const key = `${msg.ext}.${msg.kind === "xt" ? msg.cmd : "bytes"}`;
        const h = this.handlers.get(key);
        if (!p) return void s.note(`sfs2014: ${key} before login`);
        if (!h) {
          s.note(`sfs2014: unhandled ${key} ${JSON.stringify(msg.kind === "xt" ? msg.params : msg.data.length)}`);
          // DEFAULT_ANSWER (answers.ts): the command back, so a service waiting for it goes on.
          if (msg.kind === "xt") s.sendBytes(S.ext({ _cmd: msg.cmd }), `default answer ${msg.cmd}`);
          return;
        }
        await h(s, p, msg.kind === "xt" ? msg.params : msg.data, this);
        return;
      }
      default:
        s.note(`sfs2014: unhandled ${msg.kind}`);
    }
  }

  private async login(s: Session, zone: string, user: string): Promise<void> {
    const name = user.trim();
    if (zone !== ZONE) return void s.sendBytes(S.logKO(`没有这个区：${zone}`), "logKO");
    if (!name || [...name].length > NAME_MAX) return void s.sendBytes(S.logKO("奥奇名字要有1到16个字。"), "logKO");
    const key = `player/${encodeURIComponent(name)}`;
    let record = (await this.emu.store.get(key)) as PlayerRecord | undefined;
    if (!record) {
      const next = ((await this.emu.store.get("meta/nextId")) as number | undefined) ?? 10001;
      record = { id: next, name, created: this.emu.clock.now().getTime() };
      await this.emu.store.set("meta/nextId", next + 1);
      await this.emu.store.set(key, record);
      s.note(`sfs2014: new player ${name} (#${record.id})`);
    }
    const p: PlayerState = { id: record.id, name, vars: new Map(), record };
    p.vars.set("n", encodeVar("n", name));
    // The room's players are drawn from these (DefaultPlayerGenerator): the nickname and the
    // clothes worn (ids separated by ";"; none yet: the 2014 starting clothes are not known).
    p.vars.set("nn", encodeVar("nn", name));
    p.vars.set("avatar", encodeVar("avatar", typeof record.avatar === "string" ? record.avatar : ""));
    const old = this.player(s);
    if (old) this.online.delete(old);
    s.data[PLAYER] = p;
    this.online.add(p);
    s.note(`sfs2014: ${name} (#${record.id}) logged in`);
    s.sendBytes(S.ext({ _cmd: "logOK", id: record.id, n: name, lastLoginTime: this.emu.clock.now().getTime() }), "logOK");
  }
}

export function installSfs2014(emu: Emulator): World {
  const w = new World(emu);
  installAnswers(w);
  installBattles(w);
  return w;
}
