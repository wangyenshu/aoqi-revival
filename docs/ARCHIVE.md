# What survives of the 2014 client

The target is the release of 30 September 2014, the last one whose whole boot
chain the Wayback Machine saved (captures of 6 October 2014). Files of 2012 to
the end of 2014 are taken wherever they survive, and since update 15 those of 2015 too.

## What `game/` holds

| Origin (`game/FILES.jsonl`) | Files | Size |
| --- | --: | --: |
| `capture`: the Wayback Machine's captures of the 2014 boot chain | 9 | 0.6 MB |
| `era`: files of 2012–2015 that 百田's CDN still serves | 23,924 | 2,103 MB |
| `later`: copies listed in `tools/data/later.jsonl`, each with its reason | 5,709 | 938 MB |
| `restored`: a scene with its 2014 backdrop put back (`tools/restore_scene_art.py`) | 1 | 0.3 MB |
| All | 29,643 | 3,042 MB |

By upload date (the CDN's `Last-Modified`): 50 files of before 2014, 22,995 of 2014, 5,080 of
2015 and 1,509 of 2016 or later (the 9 captures have no upload date). `later` holds files of every year: since update 16 the files
found after the archive was made go in as later copies whatever their date, so that
`tools/make_game_root.py` can fetch them by name.

The sections below tell where each part comes from, in the order the archive was made, and what
is lost.

## Sources

### The Wayback Machine: the boot chain

| File (as the client asks for it) | Capture | Notes |
| --- | --- | --- |
| `aoqi.100bt.com/play/start.swf?140324` | 2014-03-30 | the entry SWF; every play page captured from March to 29 September 2014 embeds it |
| `aoqi.100bt.com/play/loader.swf?20140930` | 2014-10-06 | the loader (220 KB) |
| `aoqi.100bt.com/play/versiondata.swf?20140930` | 2014-10-06 | the manifest: 4,517 files with their versions (131010–140929) |
| `aoqi.100bt.com/play/config.xml?20140930` | 2014-10-06 | the hosts and socket settings |
| `aoqi.100bt.com/play/config/config.swf?140929` | 2014-10-06 | the client configuration: the libraries, the services loaded after the login, NPCs, titles, the battle configuration |
| `aoqi.100bt.com/play/qs.js?20120709`, `js/aoqi.js?20121207` | 2014-01-22 | the page functions the client calls |
| `aoqi.100bt.com/play/play.html` | 2015-01-01 | the play page (its scripts as above but `aoqi.js?20141230`) |

`tools/data/wayback-2014.jsonl` lists them. Nothing else of the client was
captured: the Wayback Machine has no capture at all under `play/library/`,
`play/login/`, `play/controlbar/` or `play/commonhud/`, in any year.

`start.xml`, which `start.swf` asked `login.9aoqi.com` for with the time in its
URL, was never captured. It is RECONSTRUCTED (`rebuild/static/login.9aoqi.com/start.xml`):
`<t>open</t>`, and the version `20140930` of the captured loader and manifest.

### 百田's live CDN: the files nobody changed since

`http://aoqi.100bt.com/play/` still serves the game in December 2026 (the
2026 client). It keeps each file's upload date in `Last-Modified`, and a file
not changed since 2014 is still the 2014 file. Every path of the 2014 manifest
and the 2014 configuration was asked for (`tools/live_archive.py head`), 5,240
paths:

| | Files | Size |
| --- | --: | --: |
| exist | 5,084 | |
| uploaded before 2015 (`era`) | 3,707 | 485 MB |
| uploaded in 2015 or later | 1,377 | |
| not on the CDN | 156 | |

Then every other name the code writes was asked for: the paths that the 2014-dated modules'
code and the live modules' code put together (`"faceview/view" + id`, the activity, task, battle,
item and clothes folders …), 19,085 more names. 10,481 of them are files uploaded before 2015
(about 600 MB more). Then the skill effects of every 精灵 of 2014 (`battleeffect/effect<skill>`
for the normal and unique skills of the 1,587 精灵 whose battle figure is a 2014 file,
`tools/gen_pets2014.py`): 2,592 names, 2,577 of them uploaded in 2014 (226 MB; the numbered
patterns had found the others). Then every 精灵's battle figure: the dates of all 9,459 of the
live pet dictionary were asked (`battleaction/action<id>.swf`): 262 more figures uploaded before
2015 (133 MB, special and NPC forms of 精灵 of those years), with the skill effects of their
skills and of the 35 精灵 whose figure is later but whose 精灵 icon is of 2014 (471 more of 2014,
93 MB), the unique skills' movies that survive (`battlemovie/`, 9 of 2014) and the four pages of
the 2014 周刊 (`weekly/weekly127/`). With them, and the files fetched as the work went on (the farm's seeds and plants, the HUD activities, the 游戏王 files, and the resources that the code of the 2014 activities and scene scripts names — each path found in their files' strings was asked for: 670 more of 2014), the archive holds **18,533 files of 2012–2014,
1,665 MB**: battle actions, buffs, effects and movies (7,044), items, clothes and pets' pictures (6,305), quests (575), NPC
pictures (414), the 交互 scripts (1,018), the activities (306), the shops (203), the 精灵 system
(202), the faces (`faceview/`, 24), message boxes, titles, bags and mounts (952) …

1,964 of the first 3,707 era files carry the date of January 2014 (most of them 9 January
2014, when 百田 uploaded files again unchanged; their own embedded dates go back
to 2010–2013). The rest are 2014 updates, month by month.

What survives as of 2014, by folder: the 交互 scripts and their resources (`interactext/`, 1,631),
battle effects, actions and buffs (`battleeffect/`, `battleaction/`,
`battlebuffer/`: 1,137), the activities of 2014 (`newactivityext/`, 264),
items (176), 英雄岛 (the `fairy` system: `fairy/` 39 modules and `fairyicon/` 100, all of
January–June 2014), clothes (`skin/`, `skinicon/`, `skinview/`, `suitview/`),
the activity panels of the HUD (`commonhud/hudres/`, 106), the 游戏王 files of the
mini-games (`gameking/`, 21), the shop, catalogues and music.

## Update 15: 2015, and the names of the 2026 tables

The archive was taken on to the end of 2015 (files whose upload date is before 2016) and searched
again with what the earlier passes did not have:

- the files of 2014–2015 already found on the CDN and left out for their date: 577;
- every clothes item, pack, item and 精灵 egg of the 2026 material tables (`library/materialdata`
  of the live client: 5,261 clothes, 530 packs, 1,207 items, 341 eggs) that had not been asked
  for: 12,353 names, 3,622 of them uploaded before 2016 (clothes `skin/`, `skinview/`,
  `skinicon/`; packs; items);
- every NPC (2,617), title (711), quest (823: its script, panel pictures, tips and icon) and mount
  card of the live configuration and quest list: 6,425 names, 268 before 2016; the furniture and
  plants of the 2026 tables: 92 more; the activities of 2014–2015 the live configuration still
  names: 66;
- the paths named inside the activity and quest files of 2014–2015 so fetched (their movies,
  panels and comics): 765 more, after which a further pass found nothing new.

The archive now holds **23,917 files of 2012–2015, 2,103 MB** (3,332 of them of 2015, 287 MB);
all of them go into `game/` (origin `era`).

## Update 16: the names the client builds

Update 15's archive asked the CDN for every name it could list: the
manifests, the configuration's files, the names in the decompiled code and in
the SWFs' strings. It missed the names the client puts together at run time
and the names written only in files it had not scanned. Update 16 found 2,261
more files on the CDN (1,825 of them copies of 2012–2015; listed in
`tools/data/later.jsonl` with why each is needed, fetched by
`tools/make_game_root.py` like the other later copies):

- the pages of the catalogs and weeklies of the 2014 configuration (`bconfig`
  `<catalog f p cf>`: the file name and each page's number, 722 files:
  小美优品, 家具手册, 钻石服装册, VIP服装册, 精灵手册, 奥奇快报 …);
- the art of the services (`<service>_res`, 28: the anti-cheat question of the
  21st battle, `taskpanel/taskpanel_res` of 2014 …);
- every name in the strings of the game's SWFs (not the 精灵, clothes and
  scene files) whose folder exists but whose file was missing, asked as it is
  (1,294: 925 of 2012–2015, and 369 later copies named by a 2012–2015 file or
  by the 2014 manifest);
- the numbered series those names begin (a name not found as it is, with a
  number 1–8 and `_res` or nothing after it: `formation/cartoon1_res` …
  `aoqiguide/panelpageres/page1` …, 200).

## Update 20: every 周刊, 英雄岛, and the folders of 2014

The CDN was asked again for two families in full, and for the gaps of every numbered series
(`tools/gen_update20_candidates.py`: 14,797 names; asked with `tools/fasthead.py`, downloaded with
`tools/fastfetch.py`). 96 files were found that `game/` lacked (7.6 MB), and the check of the 2014
folders below found 301 more (39.7 MB): 397 in all, 375 of them uploaded in 2013–2015. They are
later copies of `tools/data/later.jsonl`, each with its reason, like the files of update 16.

### The 周刊

The 2014 configuration lists 128 issues of 奥奇快报 (`bconfig` catalogs `weekly0`–`weekly127`:
`weekly/weekly1` … `weekly127`, with `weekly4ex`), 663 pages, and all of them were in `game/`. Every
issue number 1–1500 was asked (pages 1–3 and `aoqiweeklyexchange`; then pages 4–15 of each issue
found), and the `ex` issues 1–300:

- issues 128–136 survive, three pages each (27 files, 10 October to 30 December 2014, one a week
  to 27 November); no issue after 136 has a file under this name;
- pages the 2014 page lists leave out: `weekly19/aoqiweekly19_4` (the list skips 4),
  `weekly28/aoqiweekly28_11`, `weekly102/aoqiweekly102_5`, `weekly103/aoqiweekly103_5`; and the
  exchange page of `weekly74` (`weekly73`'s is in the 2014 manifest);
- the later configuration (`config/config_predev.swf`, of late December 2014) replaces the numbered
  issues with one rolling 奥奇周刊 (catalog `weekly`: `weekly/weeklyres/aoqiweekly_res<n>` in
  `aoqiweekly_container`), whose files were replaced every week. The CDN keeps its last issue:
  the container (30 November 2017) and four pages (2017); and `weekly/weekly_hud` (14 March 2024),
  which the later `weekly/weekly.swf` loads.

The Wayback Machine has no capture under `play/weekly/`, so the rolling issues of 2015–2017 are
lost.

### 英雄岛 and its 副本

英雄岛 (January 2014) is the client's `fairy` system: `library/interfaces` names `FairyService`
英雄岛系统 and `FairyBattleService` 英雄岛战斗系统. Its heroes are `fairyicon/fairyicon<n>`, its
副本 are the table of `fairyconfig/fairyconfig` (26 June 2014: 124 副本 from 英雄教本 to W地带,
with the event 副本 of 2014 — 暗冥飞龙, 光羽飞鹰, 百田英雄 奥拉星/奥比岛/奥奇战记/奥雅之光, 沧海霸王,
the fruit and firework dragons, 光翼大天使, 夜月龙王, 元宵派对 … — 522 sub-副本, 3,825 stages),
fought on the battle backgrounds `fairyfb/fairyfb<fightBgId>` (1–11) and drawn on the backgrounds
`mmo.fairy.fbentrance.BG<fbBgId>` (1–42; the table uses 41 of them) of `fairy/fbentrance/entrancebg`.
The heroes and the monsters are tables compiled into `fairyconfig` (`FairysData`,
`FairyMonsterData`): 145 heroes, every one with its icon in `game/`, and 2,723 monsters, of which
the 副本 spawn 2,668, drawn as 141 of the heroes (`FairyMonster`'s `fairyId`); one stage names a
monster the table lacks (10026). Every file the 2014 manifest and
`fairy/fairyservice` name was in `game/` already (the modules of `fairy/`, the battle modules of
`fairybattle/`, `fairyconfig`, `fairyfb1`–`11`, `fairyicon1`–`145`). Asked: `fairyfb0`–`120`,
`fairyicon0`–`2500`, `petexchange_res0`–`60`, `petexchangeinfo0`–`120` and the module names of
`fairyservice` that `game/` lacks (`fairy/teach/fairyteach` …): only
`fairy/petexchange/petexchange_res9` (15 May 2014) is new. No 副本 background after `fairyfb11`
and no hero after `fairyicon145` exists, and the Wayback Machine has nothing under `play/fairy*`.

### The gaps of the numbered series

Every numbered series of `game/` with three files or more (485 of 1,029: `npcview/npc<n>`,
`taskpanelres/tp<n>`, `item/view<n>` …): the numbers missing inside it when it is at least a fifth
full, and 5 to 50 after its last, 5,770 names. 1,403 exist; 57 of them were uploaded in 2014–2015
and are added (VIP服装册 pages `catalog/vipclothescatalog/`, faces `faceview/`, the 奥奇指引's
pages `aoqiguide/panelpageres/`, the 金钻俱乐部's clothes, suits, gathering resources, activity
panels …); the others are later replacements and stay out. The strings of the 96 new files name
no file that `game/` lacks.

### The folders of 2014

Then every name the 2014 client writes was checked against the folders of `game/`
(`tools/audit_folders2014.py`): the paths of the 2014 manifest, and the strings of every file of
`game/` uploaded before 2015 (each SWF's ActionScript constants and the XML it embeds, the
configuration's included): 7,219 names. 514 of them were not in `game/`, 92 of those in 79
folders it did not have. 250 of the 514 are on the CDN, 235 of them uploaded before 2016 (228 of
2014). The strings of those 235 named 48 more, and 44 of them exist (all of 2014); the files so
found name nothing further. The catalogs of the 2014 configuration were checked page by page too
(146 catalogs, 852 files with their containers): one lacked its pages, VIP指引 (`catalog/vipguide/`,
6 pages of 9 January 2014). Added: 301 files, 285 of 2013–2015 and 16 later copies, 39 folders of
them new to `game/`:

- modules of 2014 that neither the manifest nor the configuration lists, named by a table of
  module paths compiled into eight files of 2014 (`aoqiguide/pay/limitlvup_res`,
  `interactext/bluedragonwing` …), with the resources their code names (`<module>_res`, panels,
  movies): `alchemy/`, `challenge/`, `crystaltower/`, `dragoncitypanel/`, `dragontownfight/`,
  `fishing/`, `helixtower/`, `hundredleveldream/`, `olympicteam/`, `teacherstudent/`,
  `trainprimarypet/`, `newbieseriallandgift/`, `messagesend/`, `useravatar/`, `vipinvite/`,
  `viplottery/` …, and `lottery/petlottery` (named by `interactext/starparty/starpartyhud`); they
  are in `game/`, but the revival does not start them yet;
- the movies, comics, panels and games of the 交互 scripts and activities of 2013–2014
  (`interactext/`, 189 files: `superstarparty`, `trainingofcourage`, `trainingofxiaoxin`, the
  activities of April–July 2014 …) and the pet games (`pet_game_*`) of `misteriousevolution/petgame/`;
- the vote pages of the 周刊 issues 45–49, `weekly51/gopanel_res` and `weekly/weekly_riddle`;
- later copies where the 2014 client names a file whose 2014 copy is lost: `flowerview/view12`–`15`
  (2024; the 2014 manifest names them), `petwarehouse/petwarehouse` and `petwarehouse_resource`,
  `weeklydefeat/` (two), `robtobuy/`, `dragoncity/dragoncityservice`, three activity modules of
  the 2014 configuration (`qinglongchallenge`, `trainarea_sceneres`, `millionexplottery`;
  2016–2018) and two activity resources; and the scene 雷霆塔. The 2014 configuration names that
  scene `scene/towerr` (id 78), a name the CDN lacks; the scene itself (`mmo.scene.tower`) is on
  the CDN as `scene/tower.swf`, the export of 28 March 2024 like every scene, and is now in
  `game/`. The configuration still points at `scene/towerr`.

Still missing: 268 names, none of them on the CDN, and the Wayback Machine has nothing of the
client but the boot chain. 189 are stems that the code completes with a number
(`weekly/weekly<N>/aoqiweekly<N>_` and the page, `catalog/vipguide/vipguide` and the page,
`fairyicon/fairyicon` and the hero …), and 29 are strings run together or misspelt
(`effect_201327_temp…`, `action_1327_frame0_…`, `mussic/ms_home`). The other 50 name files that
are lost: the scenes 家族领地 (`familyarea`), 精灵道 (`fairydao2`, and `interactext/fairydao2`),
萌地盘 (`mengspace`) and `scene/towerr` (see above); `extmonitor/`, `pet/bosspetservice` and
`pet/petskillmesservice`, two daily tasks (`dailytask20130906/NewDiamondTask`,
`dailytask20140424/Anniversary2ndTask`, asked in lower case too),
`newactivityext/newact20140711/shouduipack`, `music/ms_zuma`, and movies and panels of 2014
activities. Two of them are slips in the code itself: `newactivityext/act20140905/exchange4angel/exchange4angel_petInfo`
(the file is in `game/` under `newact20140905`) and a doubled `interactext/dreamteambackhud` path.

Three files of `game/` (`battleaction/action1085`, `battleeffect/effect200843`,
`newactivityext/newact20141205/godattrstaraward/godattrstaraward`, all of 2014) begin with `CWS` and
a size of 0, but what follows is not compressed; the CDN serves the same bytes today. The check
reads them as they are.

`game/` now holds 29,643 files.

## What is lost

The core of the client was replaced after 2014 and survives in no 2014 copy:

- the libraries: `library/util`, `interfaces`, `common`, `socketserver`,
  `socketclient`, `materialdata`, `uiskin`; `material/avatarservice`,
  `materialservice` (the CDN has copies of 2024–2026, built for the 2026
  loader with FairyGUI, Spine and an encrypted message layer);
- the login (`login/loginservice`, `login_res`, `serverlist_res`) and the HUD
  (`controlbar`, `commonhud/commonhud`, `chat/chatservice`);
- most services the configuration loads after the login (`battle/battle`,
  `pet/*`, `task/*`, `npc/npcservice`, `interact/interacthelper`, `map/*` …);
- every scene: the scene files on the CDN were exported again on 28 March 2024 or later
  (SWF 18, no embedded date); `game/` holds 461 of them as later copies.

Later copies are used only where nothing older survives and they fit the 2014
code (`tools/data/later.jsonl`, each with its reason: the scenes, the later modules
rebuilt for the 2014 client, the dialog pictures `library_res/common_res_dialog.swf` of
2024 …). Update 20's check of the 2014 folders lists the names the 2014 client writes
that no copy answers (above). The loader's own picture survives
in `loader.swf?20140930` (the dragon and 小奥奇 of the 2014 loading screen); the
picture in its frame (`loader_res.swf?140929`, the news of the week) is lost,
and the live copy (2026) shows a 2026 精灵, so the frame shows a REBUILT picture: the
official site's banner of 28 September 2014 (`docs/FEATURES.md`, "Loading screen").

## game/FILES.jsonl

One line per file of `game/`, sorted by path: `path`, `size`, `sha1`, `origin`
(`capture`, `era`, `later`, `restored`), `lm` (the CDN's upload date), `ts` (the
capture's time), `src` (where it was downloaded from), `added` (why a later copy is
used), `restored` (what `tools/restore_scene_art.py` put back).
`tools/data/game-sources.jsonl` holds the same with the URLs
`tools/fetch_game.py` downloads from (`urls`); for a restored scene it gives the
downloaded file (`sha1`, origin `later`) and the restored one (`restored_sha1`, `restore`).
`tools/data/later.jsonl` lists the later copies (`path`, `why`), which
`tools/make_game_root.py` fetches.
