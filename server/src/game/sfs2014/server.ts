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
import { installActivities } from "./activities.ts";
import { installFarm } from "./farm.ts";
import { installPets } from "./pets.ts";
import { installMall } from "./mall.ts";
import { installGames } from "./games.ts";
import { installKingRoad } from "./kingroad.ts";
import { installDaos } from "./daos.ts";
import { installActs2014 } from "./acts2014.ts";
import { installTempActs } from "./tempacts.ts";
import { installPetFb } from "./petfb.ts";
import { installHouse } from "./house.ts";
import { installMaterials } from "./materials.ts";
import { installGather } from "./gather.ts";
import { installVip, vipVar } from "./vip.ts";
import { installNpcBuddy } from "./npcbuddy.ts";
import { installLegendDragon } from "./legenddragon.ts";
import { installSpaces } from "./spaces.ts";
import { installSwimming } from "./swimming.ts";
import { installJewel } from "./jewel.ts";
import { NEWBIE_VERSION, installTasks } from "./tasks.ts";
import inferredShapes from "./data/answers2014.json" with { type: "json" };
import manualShapes from "./data/answers2014-manual.json" with { type: "json" };

// The inferred shapes (data/answers2014.json, tools/infer_answers.py), with the ones worked out by hand
// in their place (data/answers2014-manual.json).
type Shape = { shape?: Record<string, unknown> };
const INFERRED: Record<string, Shape> = {
  ...(inferredShapes as Record<string, Shape>),
  ...(Object.fromEntries(Object.entries(manualShapes).filter(([k]) => !k.startsWith("_"))) as Record<string, Shape>),
};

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

/**
 * A new player's clothes: the shadow, vest and base head and body every figure is drawn on
 * (clothes 2, 5, 6, 7 of the material data) and the red 新手 set: the hair-like 新手帽子 (worn where
 * the hair is: clothes type 1), clothes and shoes (8, 10, 11, the first of the six colours a 2014
 * player chose from).
 */
/** The first day of a new world's calendar: 1 October 2014, 10:00 China time (UTC+8). */
export const ERA_START = Date.UTC(2014, 9, 1, 2, 0, 0);

export const STARTER_AVATAR = "2;5;6;7;8;10;11";
/** A girl's starting clothes: the base figure and the pink 新手 set (14 hood, 12 clothes, 13 shoes). */
export const STARTER_AVATAR_GIRL = "2;5;6;7;14;12;13";
export const MAX_PROFILES = 3;

export function starterAvatar(gender: number): string {
  return gender === 1 ? STARTER_AVATAR_GIRL : STARTER_AVATAR;
}

/** The room's players are told of a change of the player's variables (their own client too). */
export function setVar(s: Session, p: PlayerState, name: string, value: string | number | boolean): void {
  const v = encodeVar(name, value);
  p.vars.set(name, v);
  if (p.room) for (const m of p.room.members) m.sendBytes(S.userVarsUpdate(p.room.id, p.id, [v]), "uVarsUpdate");
  else s.sendBytes(S.userVarsUpdate(-1, p.id, [v]), "uVarsUpdate");
}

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
  /** The game's calendar, as milliseconds to add to the real clock (see now()). */
  private eraOffset = 0;
  private readonly eraReady: Promise<void>;

  constructor(emu: Emulator) {
    this.emu = emu;
    this.eraReady = this.loadEra();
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

  /**
   * The game's time. The 2014 game and its later modules read the server's date (activities by
   * their dates, the newbie quest's version, the rare wild 精灵's hours), so the game keeps the
   * calendar of the 2014 configuration: a new world starts on 1 October 2014 (10:00, China time,
   * the configuration being that of 30 September) and runs on with the real clock from then on
   * (meta/eraOffset in the store). A clock given an anchor (the page's ?date=, the tests) is used
   * as it is.
   */
  now(): Date {
    if (!this.emu.clock.real) return this.emu.clock.now();
    return new Date(Date.now() + this.eraOffset);
  }

  private async loadEra(): Promise<void> {
    const kept = (await this.emu.store.get("meta/eraOffset")) as number | undefined;
    if (typeof kept === "number") this.eraOffset = kept;
    else {
      this.eraOffset = ERA_START - Date.now();
      await this.emu.store.set("meta/eraOffset", this.eraOffset);
    }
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

  /** The session of a player in a room (the 工具箱 tells the client of what it gives through it). */
  sessionOf(p: PlayerState): Session | undefined {
    for (const m of p.room?.members ?? []) if (this.player(m) === p) return m;
    return undefined;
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
        return this.login(s, msg.zone, msg.user, msg.pass);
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
          // DEFAULT_ANSWER (answers.ts): the command back, so a service waiting for it goes on; for a
          // script whose reading of the answer was worked out (data/answers2014.json, tools/
          // infer_answers.py: RECONSTRUCTED), an empty answer of that shape with r = 1, so that the
          // script shows its first state rather than throwing on a missing field.
          if (msg.kind === "xt") {
            const shape = INFERRED[msg.cmd]?.shape;
            const body = shape ? { ...structuredClone(shape), r: 1 } : {};
            s.sendBytes(S.ext({ _cmd: msg.cmd, ...body }), `default answer ${msg.cmd}${shape ? " (inferred)" : ""}`);
          }
          return;
        }
        await h(s, p, msg.kind === "xt" ? msg.params : msg.data, this);
        return;
      }
      default:
        s.note(`sfs2014: unhandled ${msg.kind}`);
    }
  }

  /**
   * The players kept in this browser (the login screen's three 角色), the last to play first:
   * name, number, gender (0 boy, 1 girl), clothes worn, when made and last played.
   */
  async profiles(): Promise<{ name: string; id: number; gender: number; avatar: string; created: number; last: number }[]> {
    const out = [];
    for (const k of await this.emu.store.keys("player/")) {
      const r = (await this.emu.store.get(k)) as PlayerRecord | undefined;
      if (!r) continue;
      out.push({
        name: r.name, id: r.id, gender: Number(r.gender) || 0, avatar: typeof r.avatar === "string" && r.avatar ? r.avatar : starterAvatar(Number(r.gender) || 0),
        created: r.created, last: Number(r.lastLogin) || r.created,
      });
    }
    return out.sort((a, b) => b.last - a.last);
  }

  /** The clothes a new boy (0) and girl (1) wears (the login screen's 创建角色 shows them). */
  starterAvatars(): string[] {
    return [starterAvatar(0), starterAvatar(1)];
  }

  /** Deletes a kept player (the login screen's 删除). */
  async deleteProfile(name: string): Promise<boolean> {
    const key = `player/${encodeURIComponent(name)}`;
    if (!(await this.emu.store.get(key))) return false;
    await this.emu.store.delete(key);
    return true;
  }

  private async login(s: Session, zone: string, user: string, pass = ""): Promise<void> {
    await this.eraReady;
    const name = user.trim();
    if (zone !== ZONE) return void s.sendBytes(S.logKO(`没有这个区：${zone}`), "logKO");
    if (!name || [...name].length > NAME_MAX) return void s.sendBytes(S.logKO("奥奇名字要有1到16个字。"), "logKO");
    const key = `player/${encodeURIComponent(name)}`;
    let record = (await this.emu.store.get(key)) as PlayerRecord | undefined;
    if (!record) {
      // A new 角色: the login screen's 创建角色 sends the gender as "g=0" (boy) or "g=1" (girl) in the
      // password, which the page does not use otherwise. At most three are kept, as the 2014 login
      // showed the last three.
      if ((await this.emu.store.keys("player/")).length >= MAX_PROFILES) {
        return void s.sendBytes(S.logKO(`最多只能有${MAX_PROFILES}个角色，请先删除一个。`), "logKO");
      }
      const gender = /(^|&)g=1(&|$)/.test(pass) ? 1 : 0;
      const next = ((await this.emu.store.get("meta/nextId")) as number | undefined) ?? 10001;
      // The newbie quest of 2012 (taskext/task0) has the player choose the first 精灵: a new player
      // starts with none.
      record = { id: next, name, created: this.now().getTime(), gender, avatar: starterAvatar(gender), pets: [], starterGiven: true, newbie: NEWBIE_VERSION };
      await this.emu.store.set("meta/nextId", next + 1);
      await this.emu.store.set(key, record);
      s.note(`sfs2014: new player ${name} (#${record.id}, ${gender ? "girl" : "boy"})`);
    }
    record.lastLogin = this.now().getTime();
    await this.emu.store.set(key, record);
    const p: PlayerState = { id: record.id, name, vars: new Map(), record };
    p.vars.set("n", encodeVar("n", name));
    // The room's players are drawn from these (DefaultPlayerGenerator): the nickname and the
    // clothes worn (ids separated by ";"; a new player wears the starting clothes).
    if (typeof record.avatar !== "string" || record.avatar === "") record.avatar = starterAvatar(Number(record.gender) || 0);
    p.vars.set("nn", encodeVar("nn", name));
    p.vars.set("avatar", encodeVar("avatar", record.avatar as string));
    // The 精灵 that follows the player (PetFollowManager: "<race>,<shiny>", or "" for none).
    p.vars.set("fp", encodeVar("fp", typeof record.follow === "string" ? record.follow : ""));
    // A VIP (made one in the page's 工具箱): the room draws their name in VIP colours (vip.ts).
    vipVar(p, this.now().getTime());
    const old = this.player(s);
    if (old) this.online.delete(old);
    s.data[PLAYER] = p;
    this.online.add(p);
    s.note(`sfs2014: ${name} (#${record.id}) logged in`);
    s.sendBytes(S.ext({ _cmd: "logOK", id: record.id, n: name, lastLoginTime: this.now().getTime() }), "logOK");
  }
}

export function installSfs2014(emu: Emulator): World {
  const w = new World(emu);
  installAnswers(w);
  installMaterials(w);
  installGather(w);
  installVip(w);
  installBattles(w);
  installTasks(w);
  installHouse(w);
  installNpcBuddy(w);
  installLegendDragon(w);
  installSpaces(w);
  installSwimming(w);
  installJewel(w);
  installFarm(w);
  installPets(w);
  installMall(w);
  installGames(w);
  installKingRoad(w);
  installDaos(w);
  installActs2014(w);
  installTempActs(w);
  installPetFb(w);
  installActivities(w);
  return w;
}
