// Boot sequence: service worker (the archive under the original URLs) -> the in-page game
// server -> Ruffle with a socket proxy -> the original start.swf?140324 of 2014.
(async () => {
  const cfg = Object.assign({}, window.AOQI_CONFIG, window.AOQI_CONFIG_OVERRIDE || {});
  // On an https page (GitHub Pages) the browser blocks http:// requests before the service
  // worker sees them: ask for the original hosts over https instead; the worker answers either.
  const secure = location.protocol === "https:";
  const upgrade = (u) => (secure && typeof u === "string" ? u.replace(/^http:\/\//, "https://") : u);
  cfg.bootUrl = upgrade(cfg.bootUrl);
  cfg.base = upgrade(cfg.base);
  cfg.pageScripts = (cfg.pageScripts || []).map(upgrade);
  const status = document.getElementById("status");
  const say = (t) => {
    status.textContent = t;
    console.log("[aoqi] " + t);
  };
  // The saves (IndexedDB) share this origin's storage with the game files the service worker
  // keeps (up to a few GB): a browser that needs space evicts a whole origin, saves included,
  // unless its storage is persistent. Asked for once a visit (the browser may grant it silently,
  // ask the player, or refuse); the 导出存档 button stays the safe copy.
  try {
    if (navigator.storage && navigator.storage.persist) {
      navigator.storage
        .persisted()
        .then((p) => p || navigator.storage.persist())
        .then((ok) => console.log("[aoqi] persistent storage: " + (ok ? "yes" : "no (export the saves now and then)")))
        .catch(() => undefined);
    }
  } catch (e) {
    // not offered by this browser
  }
  try {
    if (!("serviceWorker" in navigator)) {
      throw new Error("Service workers are unavailable. Open this page from http://localhost or http://127.0.0.1, not file://.");
    }
    say("正在准备游戏文件……");
    const swUrl =
      `sw.js?hosts=${encodeURIComponent(cfg.hosts.join(","))}&mirror=${encodeURIComponent(cfg.mirror)}` +
      (cfg.index ? `&index=${encodeURIComponent(cfg.index)}` : "") +
      (cfg.rev ? `&rev=${encodeURIComponent(cfg.rev)}` : "") +
      (cfg.build ? `&build=${encodeURIComponent(cfg.build)}` : "");
    const reg = await navigator.serviceWorker.register(swUrl);
    // The page must be served by the worker of this build (its URL carries the build's revision):
    // after an update the worker of the last visit still controls the page, and it would serve the
    // files of the last build. The new one installs, skips waiting and claims the page.
    const want = new URL(swUrl, location.href).href;
    const ours = () => !!navigator.serviceWorker.controller && navigator.serviceWorker.controller.scriptURL === want;
    if (!ours()) {
      const t0 = Date.now();
      while (!ours() && Date.now() - t0 < 15000) {
        const changed = new Promise((r) => navigator.serviceWorker.addEventListener("controllerchange", () => r(true), { once: true }));
        if (reg.active && reg.active.scriptURL === want) reg.active.postMessage("aoqi-claim");
        await Promise.race([changed, new Promise((r) => setTimeout(r, 500))]);
      }
      if (!ours()) {
        let again = false;
        try { again = sessionStorage.getItem("aoqi-sw-reload") === "1"; sessionStorage.setItem("aoqi-sw-reload", "1"); } catch (e) {}
        if (!again) return location.reload();
        if (!navigator.serviceWorker.controller) await new Promise((r) => navigator.serviceWorker.addEventListener("controllerchange", r, { once: true }));
      }
    }
    try { sessionStorage.removeItem("aoqi-sw-reload"); } catch (e) {}

    // 单机模式: the 2014 game server runs in this page. Ruffle's sockets to 127.0.0.1:9339 go to it.
    const PREFIX = "ws://in-page.aoqi/";
    const socketProxy = cfg.sockets.map((s) => ({ host: s.host, port: s.port, proxyUrl: PREFIX + s.port }));
    window.aoqi = window.AoqiEmulator.startInPage({ proxyPrefix: PREFIX, date: cfg.date, verbose: !!cfg.verbose });

    for (const src of cfg.pageScripts) {
      await new Promise((resolve) => {
        const s = document.createElement("script");
        s.src = src;
        s.onload = resolve;
        s.onerror = () => {
          console.warn("[aoqi] page script missing: " + src);
          resolve();
        };
        document.head.appendChild(s);
      });
    }
    // REVIVAL: the page functions play.html defined itself. startSite: where start.swf asks for
    // start.xml (the 2014 page gave "http://login.9aoqi.com/"; without the slash here, as start.swf
    // adds one). The leave-page prompt of aoqi.js is not wanted.
    window.startSite = () => upgrade("http://login.9aoqi.com");
    window.onbeforeunload = null;
    window.onunload = null;
    window.aoqiRevivalLoggedIn = (name) => say("登录成功：" + name);
    // The login screen's 角色 (login/LoginScreen.as): the players kept in this browser, at most
    // three, the last to play first (ExternalInterface is synchronous: the list is read ahead and
    // read again after each change).
    let profiles = [];
    const readProfiles = async () => {
      try {
        profiles = await window.aoqi.world.profiles();
      } catch (e) {
        profiles = [];
      }
    };
    await readProfiles();
    window.aoqiRevivalProfiles = () => profiles.map((p) => ({ name: p.name, gender: p.gender, avatar: p.avatar }));
    window.aoqiRevivalStarterAvatars = () => {
      try { return window.aoqi.world.starterAvatars(); } catch (e) { return []; }
    };
    window.aoqiRevivalAutoLogin = () => {
      const m = /[?&]autologin=([^&]*)/.exec(location.search);
      return m ? decodeURIComponent(m[1]) : "";
    };
    window.aoqiRevivalDeleteProfile = (name) => {
      profiles = profiles.filter((p) => p.name !== name);
      window.aoqi.world.deleteProfile(String(name)).then(readProfiles);
      return true;
    };
    // The rebuilt boot after the login tells each step (play/BootLoader.as).
    // ?bootwait=<ms>: how long the boot waits for each service (the automated tests: less).
    window.aoqiRevivalVerbose = () => /[?&]verbose=1(&|$)/.test(location.search);
    window.aoqiRevivalBootWait = () => {
      const m = /[?&]bootwait=(\d+)(&|$)/.exec(location.search);
      return m ? Number(m[1]) : 0;
    };
    window.aoqiRevivalLog = (msg) => {
      console.log("[aoqi boot] " + msg);
      if (/boot done|first scene|play files loaded/.test(msg)) say(msg);
    };
    // The page's travel bar (index.html #travel): the world map and every scene of the 2014
    // configuration (scenes.json, written by scripts/build-static.mjs). It shows once a scene is open.
    window.aoqiRevivalSceneOpen = (name) => {
      const sc = scenes.find((x) => x.nm === name);
      say("当前场景：" + (sc && sc.desc ? sc.desc + "（" + name + "）" : name));
      document.getElementById("travel").hidden = false;
      const sel = document.getElementById("scene");
      if (sel && [...sel.options].some((o) => o.value === name)) sel.value = name;
      console.log("[aoqi] scene open: " + name);
      window.dispatchEvent(new CustomEvent("aoqi-scene", { detail: { name, desc: (sc && sc.desc) || name } }));
    };
    window.aoqiRevivalSceneFail = () => say("这个场景打不开。");
    let scenes = [];
    try {
      scenes = await (await fetch("scenes.json")).json();
    } catch (e) {
      console.warn("[aoqi] scenes.json missing");
    }
    {
      const sel = document.getElementById("scene");
      for (const sc of scenes) {
        const o = document.createElement("option");
        o.value = sc.nm;
        o.textContent = (sc.desc || sc.nm) + (sc.off ? "（2014年已关闭）" : "") + (sc.y2015 ? "（2014年10月后）" : "") + (sc.have ? "" : "（文件已失传）");
        o.disabled = !sc.have;
        sel.appendChild(o);
      }
      document.getElementById("skip-guide").onclick = () => {
        const r = window.aoqiPlayer && window.aoqiPlayer.aoqiRevivalSkipGuide && window.aoqiPlayer.aoqiRevivalSkipGuide();
        say(r ? "跳过引导：" + r : "游戏还没准备好。");
      };
      document.getElementById("go").onclick = () => {
        const r = window.aoqiPlayer && window.aoqiPlayer.aoqiRevivalGoto && window.aoqiPlayer.aoqiRevivalGoto(sel.value);
        if (r === "game") say("正在打开小游戏：" + sel.options[sel.selectedIndex].textContent);
        else if (r && r !== "ok") say("前往失败：" + r);
        else say("正在前往：" + sel.options[sel.selectedIndex].textContent);
      };
      // The scenes' music (the 2014 setting was in the game's options): on or off, kept.
      const mbtn = document.getElementById("music");
      let musicOn = localStorage.getItem("aoqi-music") !== "off";
      const showMusic = () => { mbtn.textContent = "音乐：" + (musicOn ? "开" : "关"); };
      showMusic();
      mbtn.onclick = () => {
        musicOn = !musicOn;
        try { localStorage.setItem("aoqi-music", musicOn ? "on" : "off"); } catch (e) { /* private mode */ }
        showMusic();
        try { window.aoqiPlayer && window.aoqiPlayer.aoqiRevivalMusic && window.aoqiPlayer.aoqiRevivalMusic(musicOn); } catch (e) { /* not booted yet */ }
      };
      window.aoqiRevivalMusicOn = () => musicOn;
      document.getElementById("map").onclick = () => {
        const r = window.aoqiPlayer && window.aoqiPlayer.aoqiRevivalOpenMap && window.aoqiPlayer.aoqiRevivalOpenMap();
        if (r && r !== "ok") say("地图打不开：" + r);
      };
    }

    say("正在载入 Ruffle……");
    window.RufflePlayer = window.RufflePlayer || {};
    window.RufflePlayer.config = {
      autoplay: "on",
      unmuteOverlay: "hidden",
      splashScreen: false,
      letterbox: "on",
      upgradeToHttps: secure,
      allowScriptAccess: true,
      socketProxy,
      deviceFontRenderer: "canvas",
      playerVersion: 32,
      logLevel: cfg.verbose ? "info" : "warn",
      publicPath: "ruffle/",
      // The game's links to 百田's pages open nothing.
      openUrlMode: "deny",
    };
    // ?renderer=canvas (or webgl, wgpu-webgl, webgpu): Ruffle's renderer, for a browser without a
    // GPU (where the default draws in software and the boot spends its time drawing).
    {
      const m = /[?&]renderer=([a-z-]+)(&|$)/.exec(location.search);
      if (m) window.RufflePlayer.config.preferredRenderer = m[1];
    }
    await new Promise((resolve, reject) => {
      const s = document.createElement("script");
      s.src = "ruffle/ruffle.js";
      s.onload = resolve;
      s.onerror = () => reject(new Error("ruffle/ruffle.js missing: build the site with `npm run build`"));
      document.head.appendChild(s);
    });
    const player = window.RufflePlayer.newest().createPlayer();
    player.id = cfg.playerId;
    document[cfg.playerId] = player;
    player.style.width = cfg.width + "px";
    player.style.height = cfg.height + "px";
    document.getElementById("stage").appendChild(player);
    window.aoqiPlayer = player;
    say("正在进入奥奇传说……");
    const opts = { url: cfg.bootUrl, parameters: cfg.flashvars, base: cfg.base };
    await (typeof player.ruffle === "function" ? player.ruffle().load(opts) : player.load(opts));
  } catch (e) {
    say("出错了：" + e.message);
    console.error(e);
  }
})();
