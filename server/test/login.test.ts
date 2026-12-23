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
  installSfs2014(emu);
  const sent: Uint8Array[] = [];
  const s = emu.attach({ send: (b) => sent.push(b), close: () => {}, remote: "test" }, 9339);
  return { s, sent };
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
  other.s.receive(login("aola", "小诺"));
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
  assert.deepEqual(things["1"], []); // clothes
  assert.deepEqual(things["8"], []); // money
  s.receive(xt(2, "3_0_1"));
  await wait();
  const worn = ext(sent[sent.length - 1]);
  assert.equal(worn._cmd, "3_0_1");
  assert.equal(worn.c, "");
  assert.equal(worn.csi, 0);
});
