// The revival's 工具箱 and 沙盒 (not of the 2014 game; for testing, like aola-revival's): panels under
// the game, opened from the travel bar (index.html).
//   工具箱: 领取精灵 (any 精灵 of 2014 by number or name, at a level) into the player's bag, which the
//           server keeps (window.aoqi.toolbox, server/src/game/sfs2014/battle.ts); the first three of
//           the bag fight.
//   沙盒:   a fight against 精灵 of your choice (PJXExtension 2_3_99, the battle module's custom
//           fight), and the wild 精灵 of the scene you are in (2_3_0, the 2014 configuration's).
(() => {
  const $ = (id) => document.getElementById(id);
  const tb = () => window.aoqi && window.aoqi.toolbox;
  const player = () => window.aoqiPlayer;
  let pets = [];
  let byId = new Map();
  let scene = "";
  let sceneDesc = "";
  const store = {
    get(k, d) { try { const v = localStorage.getItem(k); return v ? JSON.parse(v) : d; } catch (e) { return d; } },
    set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* private mode */ } },
  };
  const note = (el, t, bad) => { el.textContent = t; el.className = "note" + (bad ? " bad" : ""); };
  const el = (tag, props, ...kids) => {
    const e = Object.assign(document.createElement(tag), props || {});
    for (const k of kids) e.append(k);
    return e;
  };
  const petsLoaded = () => {
    if (pets.length || !tb()) return pets.length > 0;
    pets = tb().pets();
    byId = new Map(pets.map((p) => [p.id, p]));
    const dl = $("pet-names");
    for (const p of pets) dl.append(el("option", { value: `${p.id} ${p.name}` }));
    return true;
  };
  /** A 精灵 typed as its number, "number name", or its name. */
  const findPet = (text) => {
    const t = String(text).trim();
    const m = /^(\d+)/.exec(t);
    if (m) return byId.get(Number(m[1])) || null;
    return pets.find((p) => p.name === t) || null;
  };
  const level = (v) => Math.max(1, Math.min(100, Math.floor(Number(v) || 1)));

  // ── 工具箱 ──
  const bagList = $("bag-list");
  const showBag = () => {
    bagList.replaceChildren();
    let bag = [];
    try { bag = tb().bag(); } catch (e) { bagList.append(el("li", { textContent: "登录后才有背包。" })); return; }
    if (!bag.length) bagList.append(el("li", { textContent: "背包里还没有精灵（对战时由小爆出战）。" }));
    bag.forEach((p, i) => {
      const lv = el("input", { type: "number", min: 1, max: 100, value: p.lvl, className: "lv" });
      lv.onchange = async () => { await tb().setLevel(p.uid, level(lv.value)); showBag(); };
      const first = el("button", { type: "button", textContent: "首发", disabled: i === 0 });
      first.onclick = async () => { await tb().toFront(p.uid); showBag(); };
      const drop = el("button", { type: "button", textContent: "放生" });
      drop.onclick = async () => { await tb().drop(p.uid); showBag(); };
      bagList.append(el("li", { className: i < 3 ? "fights" : "" },
        el("span", { className: "pet", textContent: `${p.name}（${p.id}）` }), " 等级 ", lv, " ", first, " ", drop,
        i < 3 ? el("span", { className: "tag", textContent: "出战" }) : ""));
    });
  };
  $("give").onclick = async () => {
    const msg = $("give-note");
    if (!petsLoaded()) return note(msg, "游戏还没载入完。", true);
    const p = findPet($("give-pet").value);
    if (!p) return note(msg, "2012–2015 年没有这个精灵。", true);
    try {
      const got = await tb().give(p.id, level($("give-lv").value));
      note(msg, `领取了 ${p.name}（${p.id}），等级 ${got.lvl}。`);
      showBag();
    } catch (e) { note(msg, String(e.message || e), true); }
  };
  const giveMoney = async (what, f) => {
    try { note($("money-note"), `${what}：现在有 ${await f()}。`); } catch (e) { note($("money-note"), String(e.message || e), true); }
  };
  $("give-diamond").onclick = () => giveMoney("钻石", () => tb().money(2, 1000));
  $("give-gold").onclick = () => giveMoney("金币", () => tb().money(1, 10000));
  $("give-fruit").onclick = () => giveMoney("超级经验果", () => tb().item(7, 10));
  // 衣服: a piece of clothing by its number (the clothes table of the material data).
  $("give-cloth").onclick = async () => {
    const id = Math.floor(Number($("cloth-id").value) || 0);
    try {
      note($("cloth-note"), (await tb().clothes(id)) ? `领取了 ${id} 号衣服。` : `${id} 号衣服已经有了（或没有这个编号）。`);
    } catch (e) { note($("cloth-note"), String(e.message || e), true); }
  };
  // VIP (server/src/game/sfs2014/vip.ts): levels 1–9, for a year.
  for (let l = 1; l <= 9; l++) $("vip-level").append(el("option", { value: String(l), textContent: `VIP ${l}` }));
  const showVip = () => {
    try { $("vip-level").value = String(tb().vipLevel()); } catch (e) { /* not logged in yet */ }
  };
  const setVip = async (level) => {
    const msg = $("vip-note");
    try {
      const l = await tb().vip(level);
      $("vip-level").value = String(l);
      note(msg, l ? `现在是 VIP ${l}（一年）。` : "现在不是 VIP。");
      // the game takes the new standing when a scene starts: enter this one again
      if (scene && player() && player().aoqiRevivalGoto) player().aoqiRevivalGoto(scene);
    } catch (e) { note(msg, String(e.message || e), true); }
  };
  $("vip-set").onclick = () => setVip(Number($("vip-level").value));
  $("vip-become").onclick = () => setVip(Math.max(1, Number($("vip-level").value) || 0));
  $("give-pet").oninput = () => {
    if (!petsLoaded()) return;
    const p = findPet($("give-pet").value);
    note($("give-note"), p ? `${p.name}（${p.id}）` : "");
  };

  // ── 沙盒 ──
  const rows = { a: $("side-a"), b: $("side-b") };
  const addRow = (side, v = { id: "", lvl: 10 }) => {
    const box = rows[side];
    if (box.children.length >= 6) return;
    const pet = el("input", { type: "text", value: v.id ? `${v.id}${byId.get(v.id) ? " " + byId.get(v.id).name : ""}` : "", placeholder: "编号或名字", className: "who" });
    pet.setAttribute("list", "pet-names");
    const lv = el("input", { type: "number", min: 1, max: 100, value: v.lvl, className: "lv" });
    const del = el("button", { type: "button", textContent: "删" });
    const who = el("span", { className: "note" });
    const row = el("div", { className: "row" }, pet, " 等级 ", lv, " ", del, who);
    const name = () => {
      const p = petsLoaded() && findPet(pet.value);
      note(who, pet.value.trim() ? (p ? p.name : "2012–2015 年没有这个精灵") : "", pet.value.trim() && !p);
    };
    del.onclick = () => { row.remove(); keep(); };
    pet.oninput = name;
    pet.onchange = lv.onchange = () => { name(); keep(); };
    name();
    box.append(row);
  };
  const team = (side) => [...rows[side].children].map((r) => {
    const [pet, lv] = r.querySelectorAll("input");
    const p = findPet(pet.value);
    return p ? { id: p.id, lvl: level(lv.value) } : null;
  }).filter(Boolean);
  function keep() { store.set("aoqi-sandbox", { a: team("a"), b: team("b") }); }
  for (const side of ["a", "b"]) {
    $(`add-${side}`).onclick = () => { petsLoaded(); addRow(side); };
    $(`clear-${side}`).onclick = () => { rows[side].replaceChildren(); keep(); };
  }
  $("fight").onclick = () => {
    const msg = $("fight-note");
    if (!petsLoaded()) return note(msg, "游戏还没载入完。", true);
    const b = team("b");
    if (!b.length) return note(msg, "先添加对手。", true);
    const a = team("a");
    keep();
    const r = player() && player().aoqiRevivalCustomFight ? player().aoqiRevivalCustomFight(a.length ? a : null, b) : "游戏还没载入完";
    note(msg, r === "ok" ? "对战开始。" : "开始不了：" + r, r !== "ok");
  };
  const showWild = () => {
    const box = $("wild-list");
    box.replaceChildren();
    if (!tb() || !scene) return;
    const wild = tb().wildOf(scene);
    $("wild-scene").textContent = sceneDesc;
    if (!wild.length) { box.append(el("li", { textContent: "这个场景没有野生精灵。" })); return; }
    for (const w of wild) {
      const go = el("button", { type: "button", textContent: "挑战" });
      go.onclick = () => {
        const r = player().aoqiRevivalWildFight(w.sid, w.f);
        note($("fight-note"), r === "ok" ? `挑战野生的${w.name}。` : "开始不了：" + r, r !== "ok");
      };
      box.append(el("li", {}, `${w.name}（${w.id}）等级 ${w.lvl} `, go));
    }
  };

  // ── panels ──
  const panels = { toolbox: $("toolbox"), sandbox: $("sandbox") };
  const open = (name) => {
    for (const [k, p] of Object.entries(panels)) p.hidden = k !== name || !p.hidden;
    petsLoaded();
    if (!panels.toolbox.hidden) { showBag(); showVip(); }
    if (!panels.sandbox.hidden) showWild();
  };
  $("open-toolbox").onclick = () => open("toolbox");
  $("open-sandbox").onclick = () => open("sandbox");
  window.addEventListener("aoqi-scene", (e) => {
    scene = e.detail.name;
    sceneDesc = e.detail.desc;
    if (!panels.sandbox.hidden) showWild();
  });
  const last = store.get("aoqi-sandbox", { a: [], b: [{ id: 25, lvl: 10 }] });
  window.addEventListener("aoqi-scene", () => {
    if (rows.a.children.length || rows.b.children.length || !petsLoaded()) return;
    for (const v of last.a) addRow("a", v);
    for (const v of last.b) addRow("b", v);
  }, { once: true });
})();

// 导出存档 / 导入存档 (not of the 2014 game): the saves are the in-page server's IndexedDB store
// (server/src/browser/idbStore.ts: database "aoqi-revival", object store "kv"; keys player/<name>
// for the three profiles, meta/* for the account). Export writes every key into one JSON file;
// import checks the file, replaces the whole store with it and reloads the page, so that the
// in-page server starts from the imported saves (it keeps the logged-in player in memory).
(() => {
  const $ = (id) => document.getElementById(id);
  const FORMAT = "aoqi-revival-save";
  const note = (t, bad) => { const n = $("save-note"); n.textContent = t; n.className = "note" + (bad ? " bad" : ""); };
  const openDb = () => new Promise((resolve, reject) => {
    const req = indexedDB.open("aoqi-revival", 1);
    req.onupgradeneeded = () => req.result.createObjectStore("kv");
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
  const done = (t) => new Promise((resolve, reject) => {
    t.oncomplete = () => resolve();
    t.onabort = () => reject(t.error || new Error("IndexedDB transaction aborted"));
    t.onerror = () => reject(t.error);
  });
  const readAll = async () => {
    const db = await openDb();
    const t = db.transaction("kv", "readonly");
    const s = t.objectStore("kv");
    const keys = s.getAllKeys();
    const vals = s.getAll();
    await done(t);
    db.close();
    const kv = {};
    keys.result.forEach((k, i) => { kv[String(k)] = vals.result[i]; });
    return kv;
  };
  const writeAll = async (kv) => {
    const db = await openDb();
    const t = db.transaction("kv", "readwrite");
    const s = t.objectStore("kv");
    s.clear();
    for (const [k, v] of Object.entries(kv)) s.put(v, k);
    await done(t);
    db.close();
  };
  const profiles = (kv) => Object.keys(kv).filter((k) => k.startsWith("player/")).map((k) => decodeURIComponent(k.slice(7)));
  $("save-export").onclick = async () => {
    try {
      const kv = await readAll();
      const names = profiles(kv);
      if (!names.length) { note("这个浏览器里还没有存档", true); return; }
      const file = { format: FORMAT, version: 1, exported: new Date().toISOString(), profiles: names, kv };
      const blob = new Blob([JSON.stringify(file, null, 1)], { type: "application/json" });
      const a = document.createElement("a");
      const d = new Date();
      const pad = (n) => String(n).padStart(2, "0");
      a.download = `aoqi-revival-save-${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}-${pad(d.getHours())}${pad(d.getMinutes())}.json`;
      a.href = URL.createObjectURL(blob);
      document.body.append(a);
      a.click();
      a.remove();
      setTimeout(() => URL.revokeObjectURL(a.href), 10000);
      note(`已导出：${names.join("、")}`);
    } catch (e) {
      note("导出失败：" + (e && e.message ? e.message : e), true);
    }
  };
  $("save-import").onclick = () => { $("save-file").value = ""; $("save-file").click(); };
  $("save-file").onchange = async () => {
    const f = $("save-file").files[0];
    if (!f) return;
    try {
      const file = JSON.parse(await f.text());
      if (!file || file.format !== FORMAT || typeof file.kv !== "object" || !file.kv) throw new Error("不是 aoqi-revival 导出的存档文件");
      const kv = {};
      for (const [k, v] of Object.entries(file.kv)) {
        if (!/^(player|meta)\//.test(k) || typeof v !== "string") continue;
        JSON.parse(v); // each value is the server's JSON text
        kv[k] = v;
      }
      const names = profiles(kv);
      if (!names.length) throw new Error("文件里没有角色");
      if (!confirm(`用文件里的存档（${names.join("、")}）换掉这个浏览器里现在的全部存档？换掉的存档不能找回，可以先导出备份。`)) return;
      window.aoqiSavesFrozen = true;
      await writeAll(kv);
      note("已导入，正在重新载入……");
      setTimeout(() => location.reload(), 300);
    } catch (e) {
      window.aoqiSavesFrozen = false;
      note("导入失败：" + (e && e.message ? e.message : e), true);
    }
  };
})();
