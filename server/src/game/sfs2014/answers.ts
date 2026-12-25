// What the server answers the requests of the boot (the live client's services, which the 2014
// configuration starts: play/BootLoader.as). Each answer is an extension response, an AMF3 object
// whose "_cmd" is the request's command: SocketClient dispatches it as an event of that name.
//
// The 2014 server is lost. The answers here are RECONSTRUCTED from the client code that reads them
// (rebuild/gen/core, the later service modules), with the values of a new player of 2014.
// A request none of these answers gets its _cmd back and nothing else (DEFAULT_ANSWER), so that a
// service waiting for it goes on; the request is logged.

import { STARTER_AVATAR, setVar } from "./server.ts";
import { bagOf, bookOf } from "./battle.ts";
import { vipOf } from "./vip.ts";
import { S } from "./protocol.ts";
import type { World, XtHandler } from "./server.ts";

const ok = (cmd: string, body: Record<string, unknown> = {}) => S.ext({ _cmd: cmd, ...body });

export function installAnswers(w: World): void {
  const now = () => w.now().getTime();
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
  // The player's things (MaterialExtension 3_11): materials.ts.
  // The clothes worn (ClothesService.initMyCloths: c = "<model>@<ids;…>&<ids;…>" or the ids of the
  // classic model; csi = the suit in use + 1; s = the saved suits): none yet.
  // The player's VIP standing (VipExtension 21_*): vip.ts.
  w.on("MaterialExtension.3_0_1", (s) => {
    const p = w.player(s);
    const c = p && typeof p.record.avatar === "string" ? p.record.avatar : "";
    const suits = Array.isArray(p?.record.suits) ? (p!.record.suits as string[]) : ["", "", ""];
    s.sendBytes(ok("3_0_1", { c, csi: 1, s: suits }), "3_0_1");
  });
  // A saved suit (ClothesService.updateCustomizeSuit: si its index, st the model, cis the clothes;
  // CustomizeSuitInfo reads "<model>@<clothes>@<name>"), its name (3_0_9), the one in use (3_0_10).
  w.on("MaterialExtension.3_0_8", async (s, p, params) => {
    const q = (params ?? {}) as { si?: number; st?: number; cis?: string };
    const suits = Array.isArray(p.record.suits) ? (p.record.suits as string[]) : ["", "", ""];
    const i = Math.max(0, Math.min(suits.length - 1, Number(q.si) || 0));
    const name = (suits[i] || "").split("@")[2] || `我的套装${i + 1}`;
    suits[i] = `${Number(q.st) || 0}@${String(q.cis ?? "").replace(/,/g, ";")}@${name}`;
    p.record.suits = suits;
    await w.save(p);
    s.sendBytes(ok("3_0_8", { r: 1, c: false }), "3_0_8");
  });
  w.on("MaterialExtension.3_0_9", async (s, p, params) => {
    const q = (params ?? {}) as { si?: number; n?: string };
    const suits = Array.isArray(p.record.suits) ? (p.record.suits as string[]) : ["", "", ""];
    const i = Math.max(0, Math.min(suits.length - 1, Number(q.si) || 0));
    const parts = (suits[i] || "5@@").split("@");
    suits[i] = `${parts[0] || 5}@${parts[1] || ""}@${String(q.n ?? "").slice(0, 12)}`;
    p.record.suits = suits;
    await w.save(p);
    s.sendBytes(ok("3_0_9", { r: 1 }), "3_0_9");
  });
  w.on("MaterialExtension.3_0_10", (s) => s.sendBytes(ok("3_0_10", { r: 1 }), "3_0_10"));
  // Clothes put on and taken off (ClothesService.updateMyWearingClothes: st the model, cidw[st] the
  // ids put on, cidt those taken off, each separated by ","): the clothes worn change, and the
  // room sees them (the "avatar" variable).
  w.on("MaterialExtension.3_0_3", async (s, p, params) => {
    const q = (params ?? {}) as { st?: number; cidt?: string; cidw?: string[] };
    const ids = (x: unknown) => String(x ?? "").split(/[,;]/).map((v) => v.trim()).filter((v) => /^\d+$/.test(v));
    const off = new Set(ids(q.cidt));
    const on = ids(Array.isArray(q.cidw) ? q.cidw[Number(q.st) || 0] : "");
    const worn = ids(p.record.avatar ?? STARTER_AVATAR).filter((v) => !off.has(v));
    for (const v of on) if (!worn.includes(v)) worn.push(v);
    p.record.avatar = worn.join(";");
    await w.save(p);
    s.sendBytes(ok("3_0_3", { r: 1 }), "3_0_3");
    setVar(s, p, "avatar", p.record.avatar as string);
  });
  // QQ pictures of players (AvatarService.getBatchQQIconUrl): none.
  w.on("UserDisplayExtension.17_14", (s, _p, params) => {
    const uns = (params as { uns?: string[] })?.uns;
    s.sendBytes(ok("17_14", { as: (Array.isArray(uns) ? uns : []).map(() => "") }), "17_14");
  });
  // A room made for the player and joined (SocketClient.createAndJoinRoom: a house, a 副本 …).
  w.on("UserExtension.creatJoinRoom", (s, _p, params) => {
    const r = String((params as { r?: string })?.r ?? "");
    if (!r) return void s.sendBytes(ok("creatJoinRoom", { res: false }), "creatJoinRoom");
    w.join(s, r);
    s.sendBytes(ok("creatJoinRoom", { res: true, r }), "creatJoinRoom");
  });
  // A player's nickname by name: the player's own, or the name itself for others (单机: no others).
  w.on("UserExtension.getNicknameByName", (s, p, params) => {
    const n = String((params as { n?: string })?.n ?? "");
    s.sendBytes(ok("getNicknameByName", { n, nn: n === p.name ? p.name : n }), "getNicknameByName");
  });
  // The friend list (BuddyService.onLoadBuddylist, BuddyData.setData: bl the friends, bb those
  // blocked, lcl the recent contacts, ad the days active, sign …): 单机模式 has no other players.
  w.on("BuddyExtension.25_3", (s) => s.sendBytes(ok("25_3", { iop: false, igl: true, bl: [], bb: [], ad: 1, sign: "", lcl: [] }), "25_3"));
  // The 精灵 whose battle effects the player switched off (PetDataService.getPetEffectClosedRaceIds,
  // ext1035 1035_0 ids; 1035_1 off, 1035_2 on): none. The battle reads the list for every fight.
  w.on("ext1035.1035_0", (s) => s.sendBytes(ok("1035_0", { ids: [] }), "1035_0"));
  // Healing the 精灵 by itself after battles (PetDataService, PJXExtension 2_41_0: afs): off.
  w.on("PJXExtension.2_41_0", (s) => s.sendBytes(ok("2_41_0", { afs: 0 }), "2_41_0"));
  // 奥奇指引 (AoqiGuideManager.getMaxPower): the highest battle power the player has reached.
  w.on("UserDisplayExtension.17_9", (s, p) => {
    const pets = Array.isArray(p.record.pets) ? (p.record.pets as { lvl: number }[]) : [];
    const maxLvl = pets.reduce((m, x) => Math.max(m, x.lvl), 5);
    s.sendBytes(ok("17_9", { mx: maxLvl * 30 }), "17_9");
  });
  // A survey's statistics (ISurvey.sendStatistics): noted, nothing to answer.
  w.on("SurveyExtension.12_0", (s) => s.sendBytes(ok("12_0", {}), "12_0"));
  // The 小屋 (HouseExtension 26_*): house.ts.
  // The player's own card (UserCardInfo.parseInfo of the live user card): name, number, the days
  // since registering, the 精灵 (count, highest level), the battle power (zdl), not a VIP, no
  // league, family, title or house of later years.
  w.on("UserDisplayExtension.17_0", (s, p) => {
    const pets = Array.isArray(p.record.pets) ? (p.record.pets as { lvl: number }[]) : [];
    const maxLvl = pets.reduce((m, x) => Math.max(m, x.lvl), pets.length ? 0 : 5);
    const days = Math.max(1, Math.ceil((now() - Number(p.record.created || now())) / 86400000));
    s.sendBytes(ok("17_0", {
      uid: p.id, n: p.name, nnc: 0, did: 0, rt: days, pc: Math.max(1, pets.length), mpl: maxLvl, zdl: maxLvl * 30,
      b: "", gt: 0, ti: 0, mwtf: 0, mstf: 0, vipt: vipOf(p, now()) ? 1 : 0, vipl: vipOf(p, now())?.l ?? 0, bxl: 0, fsf: 0, s: 0, ol: true, isd: true, usi: 1,
      pwsst: 0, ab: 0, uis: "", mzdl: maxLvl * 30, cv: 0, sv: 0, hi: p.id, zn: "单机", isz: false, isf: true, hkp: false,
      hkc: false, gi: 0, gh: false, miu: 0, ad: 1, krg: 0, hld: "", pwss: 0, pwisk: false, fpi: null,
      ip: { code: 0, country: "中国", province: "", city: "", ext: "" }, shl: 0, cbl: 0, lczdl: 0, islczdl: false,
    }), "17_0");
  });

  // The rest of the live configuration's <serverInfo>, which the boot asks for before the services
  // start (play/BootLoader.as PRE_FETCH) and each service takes from GlobalVariable as it starts
  // (each read from its decompiled later module); the values of a new player of 2014.
  // UserDataService: the diamonds exchanged and the day of registering (17_13: dtec, rd ms).
  w.on("UserDisplayExtension.17_13", (s, p) => {
    s.sendBytes(ok("17_13", { dtec: 0, rd: Number(p.record.created) || now() }), "17_13");
  });
  // UserBuffService (76_A: bl, the buffs): none.
  w.on("UserBuffExtension.76_A", (s) => s.sendBytes(ok("76_A", { bl: [] }), "76_A"));
  // PetHatch (2_1_K: hl, the eggs hatching): none.
  w.on("PJXExtension.2_1_K", (s) => s.sendBytes(ok("2_1_K", { hl: [] }), "2_1_K"));
  // TitleService (11_1: n new, l lost, d had titles): none.
  w.on("TitleExtension.11_1", (s) => s.sendBytes(ok("11_1", { n: [], l: [], d: [] }), "11_1"));
  // PlayerMoveStateService (2_0_1: fi the flying clothes, fpid the 精灵 following, rpid the 精灵
  // ridden): none.
  w.on("PJXExtension.2_0_1", (s) => s.sendBytes(ok("2_0_1", { fi: 0, fpid: 0, rpid: 0 }), "2_0_1"));
  // RobotDataService (27_1: l the 奇奇 had, if following, qqid, lgst the time to its next gift,
  // hgs the gifts taken): none.
  w.on("QiQiExtension.27_1", (s) => s.sendBytes(ok("27_1", { l: [], if: false, qqid: -1, lgst: 0, hgs: 0 }), "27_1"));
  // GatherService (3_4_0: l, what is left to gather at each point): nothing gathered yet.
  w.on("MaterialExtension.3_4_0", (s) => s.sendBytes(ok("3_4_0", { l: [] }), "3_4_0"));
  // Transfiguration (60_A: i the form taken, t its end): none.
  w.on("TransfigurationExtension.60_A", (s) => s.sendBytes(ok("60_A", {}), "60_A"));
  // PrettyImpressService (111_2: rln received, sln sent, hs1… sent today, l the labels): none.
  w.on("AoQiLabelExtension.111_2", (s) => s.sendBytes(ok("111_2", { rln: 0, sln: 0, l: [] }), "111_2"));
  // VipGiftService: the gift bags checked together (33_3: ids, r for each: -1 not to be had).
  w.on("GiftBagExtension.33_3", (s, _p, params) => {
    const ids = Array.isArray((params as { ids?: unknown })?.ids) ? ((params as { ids: unknown[] }).ids) : [];
    s.sendBytes(ok("33_3", { ids, r: ids.map(() => -1) }), "33_3");
  });

  // 精灵图鉴 (PJXExtension 2_35_0: rids, the 精灵 the player has had): those given or caught since
  // update 12 (bookOf) and those in the bag and the warehouse.
  w.on("PJXExtension.2_35_0", (s, p) => {
    const ids = new Set<number>(bookOf(p));
    for (const x of bagOf(p)) ids.add(x.id);
    s.sendBytes(ok("2_35_0", { rids: [...ids].sort((a, b) => a - b), hrids: [] }), "2_35_0");
  });
}
