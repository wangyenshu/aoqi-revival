// The 2014 login: a frame as the rebuilt library/socketserver writes it (salt 0x58), answered
// with the policy file and logOK; the same frame as recorded from the client in the browser.
import assert from "node:assert/strict";
import { test } from "node:test";
import { amf3Decode, amf3Encode } from "../src/core/amf3.ts";
import { GameClock } from "../src/core/clock.ts";
import { Emulator } from "../src/core/emulator.ts";
import { MemoryStore } from "../src/core/store.ts";
import { MemoryRecorder } from "../src/core/recorder.ts";
import { Up, clientPayload, encodeClientFrame } from "../src/game/sfs2014/protocol.ts";
import { SFS2014_FRAMING, installSfs2014, sfs2014Codec } from "../src/game/sfs2014/server.ts";

function setup() {
  const emu = new Emulator({ framing: SFS2014_FRAMING, codec: sfs2014Codec, clock: new GameClock(), store: new MemoryStore(), recorder: new MemoryRecorder() });
  const world = installSfs2014(emu);
  const sent: Uint8Array[] = [];
  const s = emu.attach({ send: (b) => sent.push(b), close: () => {}, remote: "test" }, 9339);
  return { s, sent, world };
}

/** The AMF3 object of an extension answer (handler byte 1). */
function ext(frame: Uint8Array): Record<string, unknown> {
  assert.equal(frame[4], 1);
  return amf3Decode(frame, 5).value as Record<string, unknown>;
}

const wait = () => new Promise((r) => setTimeout(r, 20));

test("login from the browser's recorded frame", async () => {
  const { s, sent } = setup();
  // Recorded in headless Chrome (work/e2e/frames.json): zone "aoqi", user "奥奇", no password.
  s.receive(Uint8Array.from(Buffer.from("000000190058002720ffffffff0004616f71690006e5a5a5e5a5870000", "hex")));
  await wait();
  assert.equal(new TextDecoder().decode(sent[0]).slice(0, 21), "<cross-domain-policy>");
  const ok = ext(sent[1]);
  assert.equal(ok._cmd, "logOK");
  assert.equal(ok.n, "奥奇");
  assert.equal(ok.id, 10001);
});

test("same name, same player; another zone is refused", async () => {
  const { s, sent } = setup();
  const login = (zone: string, user: string) =>
    encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf(zone).utf(user).utf("").body());
  s.receive(login("aoqi", "小诺"));
  await wait();
  assert.equal(ext(sent[1]).id, 10001);
  const other = setup();
  other.s.receive(login("other", "小诺"));
  await wait();
  assert.equal(other.sent[1][4], 0); // a system answer: logKO
});

test("joining a room answers joinOK with the player in it", async () => {
  const { s, sent } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小炎").utf("").body()));
  await wait();
  s.receive(encodeClientFrame(1, clientPayload(0, Up.JoinRoom, -1).utf("square").bool(true).i32(-1).bool(false).utf("").body()));
  await wait();
  const last = sent[sent.length - 1];
  assert.equal(last[4], 0);
  assert.equal(new DataView(last.buffer, last.byteOffset).getInt16(5), 20019); // joinOK
});

test("a new player's things and clothes (MaterialExtension 3_11, 3_0_1)", async () => {
  const { s, sent } = setup();
  s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf("小诺").utf("").body()));
  await wait();
  const xt = (n: number, cmd: string) =>
    encodeClientFrame(n, clientPayload(1, Up.XtReq, -1).i16(3).utf(cmd).raw(amf3Encode({})).body());
  s.receive(xt(1, "3_11"));
  await wait();
  const things = ext(sent[sent.length - 1]);
  assert.equal(things._cmd, "3_11");
  // clothes: the starting clothes worn are the player's own (materials.ts ownedOf, for 换装)
  assert.deepEqual(things["1"], [2, 5, 6, 7, 8, 10, 11].map((i) => ({ i, n: 1 })));
  assert.deepEqual(things["8"], [{ i: 1, n: 2000 }]); // money: the starting 金币 (materials.ts)
  s.receive(xt(2, "3_0_1"));
  await wait();
  const worn = ext(sent[sent.length - 1]);
  assert.equal(worn._cmd, "3_0_1");
  // The starting clothes (server.ts STARTER_AVATAR: the base figure and the red 新手 set).
  assert.equal(worn.c, "2;5;6;7;8;10;11");
  // Three saved suits, all empty, the first in use (ClothesService: csi − 1 is the suit's index).
  assert.equal(worn.csi, 1);
  assert.deepEqual(worn.s, ["", "", ""]);
});

test("profiles: a girl's clothes, at most three, deleting one", async () => {
  const { s, sent, world: w } = setup();
  const login = async (name: string, pass: string) => {
    s.receive(encodeClientFrame(0, clientPayload(0, Up.Login, -1).utf("aoqi").utf(name).utf(pass).body()));
    await new Promise((r) => setTimeout(r, 20));
  };
  await login("小红", "g=1");
  await login("小明", "g=0");
  await login("小刚", "");
  await login("小四", "g=1");
  const last = sent[sent.length - 1];
  assert.match(new TextDecoder().decode(last), /最多只能有3个角色/);
  const list = await w.profiles();
  assert.equal(list.length, 3);
  const girl = list.find((p) => p.name === "小红")!;
  assert.equal(girl.gender, 1);
  assert.equal(girl.avatar, "2;5;6;7;14;12;13");
  assert.equal(await w.deleteProfile("小刚"), true);
  assert.equal((await w.profiles()).length, 2);
});
