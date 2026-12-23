// What the server answers the requests of the boot (the live client's services, which the 2014
// configuration starts: play/BootLoader.as). Each answer is an extension response, an AMF3 object
// whose "_cmd" is the request's command: SocketClient dispatches it as an event of that name.
//
// The 2014 server is lost. The answers here are RECONSTRUCTED from the client code that reads them
// (rebuild/gen/core, the later service modules), with the values of a new player of 2014.
// A request none of these answers gets its _cmd back and nothing else (DEFAULT_ANSWER), so that a
// service waiting for it goes on; the request is logged.

import { S } from "./protocol.ts";
import type { World, XtHandler } from "./server.ts";

const ok = (cmd: string, body: Record<string, unknown> = {}) => S.ext({ _cmd: cmd, ...body });

export function installAnswers(w: World): void {
  const now = () => Date.now();
  const reply = (cmd: string, make: () => Record<string, unknown>): XtHandler => (s) => {
    s.sendBytes(ok(cmd, make()), cmd);
  };
  // SocketClient.getTime: DateUtil.init(params.t) (milliseconds).
  w.on("UserExtension.getCurrentTime", reply("getCurrentTime", () => ({ t: now() })));
  // SocketClient.getStartInfo (BootLoader.getInfo of the live play.swf): real-name and anti-addiction
  // settings; none of them apply in the page.
  w.on("UserExtension.getStartInfo", reply("getStartInfo", () => ({ inrn: false, ssi: 0, otsi: false, olt: 0, olm: 0, irn: 1, nppas: 0 })));
  // Mail left while away: none.
  w.on("UserExtension.getOfflineMsg", reply("getOfflineMsg", () => ({ msgs: [] })));
  // The player's things, by material type (mmo.interfaces.material.MaterialTypes: 1 clothes,
  // 2 furniture, 4 items, 8 money …; GetMaterialDataService reads each as an Array): a new player's.
  w.on("MaterialExtension.3_11", reply("3_11", () => Object.fromEntries(MATERIAL_TYPES.map((t) => [String(t), []]))));
  // The clothes worn (ClothesService.initMyCloths: c = "<model>@<ids;…>&<ids;…>" or the ids of the
  // classic model; csi = the suit in use + 1; s = the saved suits): none yet.
  // The player's VIP standing (VipService: VipInfo.parseServerResponse of params.info: l level,
  // s score, t type (0 not a VIP), n name, d detail, e the end date "y-m-d" or ""): not a VIP.
  w.on("VipExtension.21_1", (s, p) => {
    s.sendBytes(ok("21_1", { info: { l: 0, s: 0, t: 0, n: p.name, d: 0, e: "" } }), "21_1");
  });
  w.on("MaterialExtension.3_0_1", (s) => {
    const p = w.player(s);
    const c = p && typeof p.record.avatar === "string" ? p.record.avatar : "";
    s.sendBytes(ok("3_0_1", { c, csi: 0, s: [] }), "3_0_1");
  });
}

const MATERIAL_TYPES = [
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32,
  33, 34, 35, 36, 37, 100, 104, 106, 109, 113, 114, 120, 121, 124, 127, 128, 129, 130, 132, 133, 134, 138, 139, 140, 200,
];
