// Front-end settings for the autumn 2014 client (copied into dist/ by the build).
window.AOQI_CONFIG = {
  // Entry SWF at its ORIGINAL URL; the service worker serves it from files/. play.html of
  // aoqi.100bt.com/play/ embedded start.swf?140324 (Wayback Machine, 29 September 2014).
  bootUrl: "http://aoqi.100bt.com/play/start.swf?140324",
  flashvars: {},
  // The original play page's scripts (served from the mirror). They give the functions the
  // client calls through ExternalInterface (getQS, startSite …).
  pageScripts: ["http://aoqi.100bt.com/play/qs.js?20120709", "http://aoqi.100bt.com/play/js/aoqi.js?20121207"],
  // The play page embedded the movie as id "myFlash".
  playerId: "myFlash",
  base: "http://aoqi.100bt.com/play/",
  width: 960,
  height: 560,
  // Hosts the service worker answers from the mirror.
  hosts: ["aoqi.100bt.com", "www.9aoqi.com", "login.9aoqi.com", "service.9aoqi.com"],
  mirror: "files/",
  index: "files/index.json",
  // this build's file list (scripts/build-static.mjs): the service worker keeps files by it
  rev: "c66c1a265686",
  build: "",
  // The game server the rebuilt login connects to (login/LoginScreen.as).
  sockets: [{ host: "127.0.0.1", port: 9339 }],
  // The game clock is the real time; ?date=2014-10-01 starts it at that day at each page load.
  date: (function () {
    var m = /[?&]date=(\d{4}-\d{2}-\d{2}(?:T\d{2}:\d{2})?)(&|$)/.exec(location.search);
    return m ? m[1] : "";
  })(),
  verbose: /[?&](verbose|dev)=1(&|$)/.test(location.search),
};
