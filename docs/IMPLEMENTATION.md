# Implementation

## Overview

```
dist/index.html + boot.js
 ├── service worker (sw.js)
 │     answers every request for aoqi.100bt.com, login.9aoqi.com and the other
 │     original hosts from dist/files/
 ├── server emulator (emulator.js)
 │     the 2014 game server in TypeScript; saves in IndexedDB
 └── Ruffle (ruffle/)
       runs the original start.swf?140324, which loads start.xml, the 2014
       loader, the manifest, the configuration, the libraries and the login from
       their original URLs; the client's socket to 127.0.0.1:9339 goes through
       Ruffle's socket proxy to the emulator
```

## Rules for every file

As in aola-revival:

1. A 2012–2014 original is used as it is.
2. A lost module is rebuilt against the 2014 interfaces. Its source says
   REBUILT.
3. A later copy is used only where nothing older survives, and is listed as
   such in `game/FILES.jsonl`.
4. A value the client does not contain is reconstructed and marked
   RECONSTRUCTED with its source.

Markers in source comments: REBUILT, REVIVAL (an addition or a change of the
revival), RECONSTRUCTED, LATER.

## The boot

1. `web/boot.js` registers the service worker, starts the emulator, loads the
   page scripts `qs.js` and `aoqi.js`, defines `startSite()` (the 2014
   `play.html` gave `http://login.9aoqi.com/`) and starts Ruffle with
   `start.swf?140324`.
2. `start.swf` asks `startSite() + "/start.xml?" + time` and loads
   `loader.swf?20140930` (`<v>` of `start.xml`).
3. The loader loads `versiondata.swf?20140930` (the versions of every module),
   `config.xml?20140930` and `config/config.swf?140929`, then the `<libs>` of the
   configuration into one application domain, then asks the service container
   for `ILoginService` and calls `startPlay()`.

## The rebuilt libraries (rebuild/src)

The 2014 libraries are lost; they are rebuilt in the order the loader loads
them, and each becomes an SWC the later modules compile against
(`rebuild/build/build-swf.sh`). The first SWC is the 2014 loader itself.

| Module | Document class | Now |
| --- | --- | --- |
| `library/util` | `mmo.common.Util` | stand-in |
| `library/interfaces` | `mmo.interfaces.ServiceContainer` | the service container and builder of 百田's framework (the 2013 奥拉星 `library/interfaces`, whose container the 2014 loader calls the same way: `ServiceContainer.instance.tryGetService`; REVIVAL: a service the table lacks is left out with a note in the console instead of thrown, by `tryGetService`); the 2014 service table (`ServiceConfig`, 259 services, stand-ins of 21 later ones among them: services of later years that the later modules ask for and that answer "none", `tools/gen_standins.py`); a class of the later configuration that the later 商城 reads by name, with empty lists (`mmo.config.BuyMaterialConfig`); REVIVAL: `tryGetService` takes the later fifth argument, and the later names `tryGetServiceToDomain`, `getService4BL`, `initService`; and every class of the lost libraries the 2014 modules name, with what those need (`rebuild/gen/core`, 4,613 classes, see below) |
| `library/common` | `mmo.common.DocClass` | stand-in |
| `library/socketserver` | `mmo.ServerClient` | 百田's socket library (the 2013 奥拉星 one: SmartFoxServer-style binary protocol); the salt comes from the 2014 loader (`[88]`) |
| `library/socketclient`, `material/avatarservice`, `materialservice` | as the live copies name them | stand-ins (their classes are in `library/interfaces`) |
| `library/uiskin`, `library/materialdata` | | the live copies (later copies: the UI skins and the material tables; they need nothing of the live loader) |
| `play` | `mmo.play.DocPlay` | the boot after the login (`BootLoader`): the socket client, the player's things (`3_11`, kept for the material services), the 72 files of `<play>`, the services of `<service>` and `<concurrentservice>` (each module downloaded first), the scene service, then the first scene; the services of `<sceneInitService>` start when the first scene is about to be shown (`SCENE_PRERENDER`), as the game's SceneInit (`baseservice/sceneinit`) starts them: some read the scene they start in (FamilyHegemony threw when started before it). The server infos the live services wait for in `GlobalVariable` (the live configuration's `<serverInfo>`; the 2014 one has none) are asked here, all 25 rows (`PRE_FETCH`), as the live `PreGetServerInfo` does. REVIVAL: `mmo.revival.MagicSpring2014` moves the 魔术之泉's button (the 2017 magic spring script's) onto the spring of the 精灵医院's copy (`hospitalcopy`, the newbie quest's), whose older room has the spring elsewhere than the later 精灵医院. REVIVAL: the 76 files of `<play>` load not in order (the live boot's `CustomLoader(NORMAL, false)`); `<service>` start one after another, `<concurrentservice>` together, `<sceneInitService>` together without being waited for; a service is passed over at once when the table lacks it (`ServiceContainer.hasService`) or its start throws, after `LOAD_MS` (30 s) when its module does not come and after `WAIT_MS` (6 s; `?bootwait=`) when it does not say it is ready; one of `IDownloadInitService` is not started twice (the container's builder starts it); a service passed over is started when its module comes; a service whose start asks for another one gets that one's module first (`NEEDS`: the task service needs the activity HUD); each step is logged in the page's console (`[aoqi boot]`); the page's travel bar can go to any scene and open the world map (`aoqiRevivalGoto`, `aoqiRevivalOpenMap`); for the automated runs `aoqiRevivalClosePanels`, `aoqiRevivalWhatIsAt(x, y)` (the display objects at a stage point), `aoqiRevivalDumpAt(x, y)` and `aoqiRevivalFindAll(class text)` (every display object at a point, or of a class, with its containers' mouse flags), `aoqiRevivalTraceClicks(on)` (every mouse event's target in the console) and `aoqiRevivalProbe(class, "a.b().c")` (a value read by a dotted path). REVIVAL (update 16): `mmo.revival.FormationLevels2014` keeps a formation's new level from the formation service's `LEVEL_UP_FORMATION` (the patched `FormationDefine` reads the player's levels); `mmo.revival.SceneDoors2014` also wires the 道具店's counters (the 商城's 道具 and 精灵 pages, the 材料手册) and puts the 家具店's two catalogs back from its scene file's classes (taken from the scene's domain, `SceneInfo.applicationDomain`). After the boot (`ServiceContainer.initOnGet`), a service that starts (`IInitService`) and is first asked for is started on that use and handed over when it says it is ready (or after 5 s), as the live loader's container does (`ServiceInitCommand`): the later modules make their data in `init()` (the quest panel's service was handed over never started); update 17: `WildPetClicks2014` (a press on a wild 精灵 starts the walk to it, `ScenePetBase.addClick`, and the click ending that press is kept from the stage, whose capture listener would end the chase; the 龙城六灵 stones dispatch `show_six_ling_mainpanel` as an InteractEvent; the house interface's right column is moved in; 星辉圣殿's later 13年费回顾 plate is hidden), `aoqiRevivalWildCheck` (the page's report of the scene's wild 精灵); update 19: `WildPetClicks2014` also keeps the player after a wild 精灵 it pressed (it walks again while the 精灵 walks on, held still by its own `stop()`, until the fight starts or 8 s pass); `BattleItems2014` adds 战术's 战斗道具 tab (the 2015 handbook's 精灵捕捉 page: the armed 精灵球, the balls owned, the number to arm; `3_1_1`–`3_1_3`), which the control bar's 装备 badge opens too; `SceneDoors2014` puts 七宝神殿's map back (its later script never does: the six doors to the 道, the door to 飞龙圣殿, the 道's icons grey until beaten); `ConfigCompat.fixCatalogs` gives the 精灵手册 (catalog 120627) the later book frame with its close button (`catalog/petcatalog/petcatalogcontainer`) |
| `map/map_service` | `mmo.map.DocClass` | the world map: the live copy (the 2014 one is lost) rebuilt from its decompiled code (`tools/gen_module.py`, `rebuild/gen/map`) with the patches of `tools/data/module-patches.json`: the areas and places of later years, which the configuration does not know, are hidden with their names (`mmo.revival.MapPlaces2014.hideNamesOf`) instead of stopping the map; its tips and areas are those of 2012–2015 (`mmo.revival.MapTips2015`, `tools/gen_maptips2015.py`: the 2014 configuration library has no `tipsresource`); the recent places are kept by `ConfigCompat` |
| `weekly/weekly` | `mmo.weekly.DocClass` | 周刊: the live copy rebuilt the same way, opening the newest 2014 issue that the 2014 configuration names (`<weekly>weekly127</weekly>`, 奥奇快报第127期: `weekly/weekly127/aoqiweekly127_1…4.swf`, files of 29 September 2014) instead of the later configuration's catalog `weekly` |
| `interact/interactservice` | `mmo.interact.service.DocClass` | the scene script service: the live copy rebuilt (`rebuild/gen/interact`) with the patches of `tools/data/module-patches.json`: the scripts load as in 2014; a script whose file is lost, that stops on an error or is not ready in 8 s is left out (its error thrown again on its own, so the log shows where it stopped); a script of the login's list that stops for want of a scene (later copies put their objects into the scene, and there is none at login) is started again with the first scene; activity scripts go through `mmo.revival.ActivityInteract` (which, for a script whose 2014 copy stood in its scene as a thing to click and whose later copy opens its panel at once, puts the thing of its 2014 picture in the scene and starts it on a click: 传奇真龙's `et_res` on 商业街); a script whose file comes after the player has left its scene is dropped (it stopped the new scene's scripts); `ConfigCompat.checkXmlIsShow` leaves out a script whose scene parts the surviving scene file no longer has (宝石山挖矿), and (update 16, the player's request) the scripts 修炼兑换 and 战斗力狂飙仪 (`LEFT_OUT_SCRIPTS`) and the activity things 兑钻送海神波塞冬 on 奥奇广场 and VIP殿堂 and 1钻经验步步高 on 奥奇广场 (`LEFT_OUT_OBJECTS`: the row's scene and name in `newactivitysceneobjectconfig`; the newactivity module reads it through the same check) |
| `aoqiguide/aoqiguideservice` | `mmo.aoqiguide.DocClass` | 奥奇指引: the live copy rebuilt, its `showMainPanel` (empty in the live game) opening the manager's main panel again (`aoqiguide/aoqiguidepanel_res`, November 2013); its drop list's scroll bar skins (`Tp_…`) are drawn ones (`rebuild/src/uiskin`); compiled without the strict type checks |
| `house/housefurnitureservice` | `mmo.housefurniture.DocClass` | the house furniture service, rebuilt with the house base classes of `house/housecommon` its houses extend; its configuration is made when the house scene first asks for a house's class (the scene asks it with `getService`, before an init) |
| `rmbshoppingmall/rmbshoppingmall2014` | `mmo.mall2014.DocClass` | REBUILT: the 2014 奥奇商城 (`IRmbShoppingMallPanel`; the 2014 `rmbshoppingmall.swf` and `rmbshoppingmall_res.swf` are lost, the CDN's are of 2025). What survives of it is shown in a frame drawn in the colours of its 2014 rolling ad: the rolling ad itself (`rmbshoppingrollingpanel6.swf`, 2014-02-20) and the 64 item panels of 2014 (`rmbshoppingpanel/materialpanel{type}_{id}.swf`), whose buttons buy (`buy_{type}_{id}`, `btnSetBuy_{suit}`); and shelves of the goods sold for 钻石 (`Goods2014`, written by `tools/gen_mall2014.py`). Buying goes through the buy service, which shows the 2014 buy panel (`buymaterial/buymaterialpanel.swf`). RECONSTRUCTED: the frame, the tabs and the shelves |
| `kingroad/kingroadservice2014` | `mmo.kingroad2014.DocClass` | REBUILT: the 2014 王者之路 (`IKingRoadService`; the 2014 `kingroad/kingroadservice.swf` is lost, the CDN's `kingroadnew` module of later years says the feature is closed). Its 2014 pictures survive (`kingroad/kingroadservice_res.swf`, 2014-08-07): the map's three pages, the guards' five states, the 挑战 panel, the box and its tip, 每日升级, the panels sending on to 七宝神殿 and 飞龙圣殿; the module plays them by their parts' names (the 挑战 panel's tip from the pet dictionary, `IPetDictionaryDataService`), tells `KingRoadEvent.DATA_INIT` when its data is in (the 道 scenes' scripts wait for it), and the server keeps the progress and plays the fights of the seven (`2_29_*`). The 七宝神殿 and 飞龙圣殿 pages work as the 2015 module of the same pictures (`kingroad/kingroadservice.swf` of 2015-05, decompiled for its rules: GuarderConfig's order and numbers 1–19, SevenTreasure, PterosaurPalace, TempleGuardPanel): `GuardPanel_res` under the mouse, GO to the 道 or 飞龙圣殿, the crystals; `isChallenge`/`setChallengeSuc` keep the guards after the seven by number (update 19). RECONSTRUCTED: what the other parts do |
| `usercard/usercard2014` | `mmo.usercard2014.DocClass` | REBUILT: the 个人信息 card (`IUserCardService`; the 2014 module is lost and no picture of it was found). RECONSTRUCTED in the look of the 2014 bag: the player's figure (`IAvatarService.getFullAvatar`), and the numbers of `17_0` with the money; `Wardrobe`, 换装 (`IClothesService.getMyClothesInfos`, `getConflictClothes`, `updateMyWearingClothes`) |
| `petpackage/petpackage2014` | `mmo.petpackage2014.DocClass` | REBUILT: the 2014 精灵背包 (`IPetPackage`; the 2014 `petpackage/petpackage` is lost, the CDN's is of 2026). It is a window of the dialog manager (`addModalDialog`, as the later bag), sends `NewbieEvent.PET_PACKAGE_SHOWN` once shown, `pet_ball_click` {info} on a 精灵 and `item_info_switch_click` on 道具 (the later bag's events, which the newbie quest of 2016 waits for), and asks before an item is used with the item-use table's question (`IMaterialUseService.getUseDefine(4, id).confirmMessage`, or the later bag's "你确定要使用1个…吗？"). No screenshot of the whole bag was found; the 2014 奥奇指引 book (`catalog/aoqiguide/aoqiguide2.swf`, the pages "如何使用经验果" and of healing) shows its parts: the row of 精灵 (image 320), the card of one 精灵 with its buttons (image 309), its item grid (image 316) and 全体恢复 (image 93). Its buttons are those pictures, cut at build time by `tools/cut_bag2014.py`; the rest is drawn in their colours: the balls of the row (head, `lv` badge, 出阵, name, health), the card (figure, gender, name plate, a metal tag of the 系别), the numbers of the chosen 精灵 and the item grid. Its actions go through the pet data service (`IPetDataService`: order, warehouse, follow, heal, the later info panel) and the item service (`useMaterial`). RECONSTRUCTED: the layout and the numbers field |
| `taskext/task0`, `taskext/task1` | `mmo.task0.DocClass`, `mmo.task1.DocClass` | REBUILT: the newbie quests of 2012 (`rebuild/src/task0of2012`, `task1of2012`; the scripts of 2012–2014 are lost, the CDN's are the rewrite of 2016), after the 2012 walkthrough (aoqi.100bt.com/gonglue/22580.html). Quest scripts in the live framework's way (`TaskExtServiceBase`, the talk XML `talkXml`, step scripts that run in their scenes while their steps are going on: `mmo.revival.newbie2012.Step2012`); quest 0 in `petcentercopy` (乐飞, the first 精灵: `StarterPanel2012`, then the step's data to the server), quest 1 in `itemshopcopy` (林林奇: `BallShop2012`, buying through the buy service), `petcentercopy` (the catching lesson, quest opponent 101), `formationcentercopy` (格兰特: the 战术 panel's newbie events `OPEN_FORMATION_PANEL`, `FORMATION_CHANGE`, `ON_CLICK_PETICON`, `CLOSE_FORMATION_PANEL`; the practice fight, 102), `hospitalcopy` (the magic spring's `CLICK_MAGICSPRING` / `AFTER_HEAL`; `Reward2012`: 小迈). The tips are the quest's own panels that survive (`tasktips0`, `tasktips1`: `Tips2012`, their GO to the copies of the scenes); the pointers (`Pointer2012`) are drawn in the 2012 pictures' look and follow their targets by name (the bar's `btnFormation`, the 战术 panel's `icon1`, its `btnClose`). The first 精灵 is set in the client's formation (`Formation2012`: `setFormPosition`), which the formation service read once at the start, when it was empty |
| `interactext/formationstudy` | `mmo.interact.ext.formationstudy.DocClass` | REBUILT (update 16, `rebuild/src/formationstudy2014`): 阵型学习, the scene script of 战术空间, 大地空间 and 天空空间, served in place of the CDN's rewrite of 2016 (which only hands out the 九宫精灵's eggs). Its 九宫精灵 (`pet1`–`pet8` of the scene's container) and formations on the ground (`formation1`–`8` of its background) open the formation service's 学习/挑战 panel (`IFormationService.showStudyAndChallengePanel`), the formations follow their quests' steps (7, 8, 9, 98, 288, 291, 421, 578), a won study plays the formation's picture (`formation/studysuc<id>_res`). The server teaches the formation when the quest ends (`battle.ts` `FORMATION_QUESTS`, `learnFormation`: the new formation is pushed, `2_2_1`) and makes the study and challenge fights weaker than the player's best (quest opponents 9, 8, 38 … and 10, 12, 11 …) |
| `controlbar/controlbar` | `mmo.controlbar.DocClass` | REBUILT: the 2014 control bar (`ControlBarService`, `IControlBarService`; the 2014 module is lost, the live one is FairyGUI). Its pictures are cut at build time from a January 2014 game screenshot (image 98 of `interactext/spshieldfrog/frogcollectchipgame_res.swf`, uploaded 2014-01-09) with a mask of its parts (`rebuild/src/controlbar/art/hud2014-mask.png`, made by `tools/gen_hud_mask.py`: the bar, the place plate, the 周刊 book, the 指引 star), placed where they were (picture + (1, −6)). The bar's buttons call the services the 2014 buttons opened (表情, 聊天记录, 地图, 人物, 精灵, 战术: the first formation panel, the one of the 2014 manifest's `formation/mainpanel_res`; 好友; 小屋: the house furniture service is loaded first; 商城, 能量; the VIP badge opens VIP特权 (update 17: for every player); 动作 plays the clothes' own action `<direction>sn` for three seconds through the scene's `actionHelper` (update 16: the only row of frames the 2012–2014 clothes have beside standing, walking, riding and flying)); the chat line sends to the room (`say`) and the chat log keeps the room's messages; the plate shows the scene's name (`SceneManagerEvent.SCENE_RENDER`) and its compass opens the map; the top-right row's 王者之路 (its picture `art/kingroad2014.png`, cut from a video of September 2014) and 精灵图鉴 icons (`SideIcons`); the 奇奇 container stands in the VIP badge's pot (update 17: the rebuilt 奇奇 service, `robot/roboticonservice2014`, puts the 2014 奇奇 there) |
| `commonhud/commonhud` | `mmo.commonhudv2.DocClass` | REBUILT activity HUD (`ICommonHud`; the 2014 module is lost, the live one is FairyGUI): after the first newbie quest it puts the icons of its activities (`CommonHud.HUD_KEYS`, `commonhud/hudres/<key>/<key>_icon.swf`, class `mmo.commonhud.<key>_icon`) into `IconServiceLeftTop`; an icon opens `<key>_panel.swf` (`HudPanel`, an `InteractDialogBase` with the 2014 buttons: btnArrow_, btnNewAct_, btnCEvent, btnService, btnPanel_<key>_<n> → `extpanel<n>.swf`, btnHud_<key>, btnClose). The later interface's calls (addHudIcon …) put an icon there too |
| `baseservice/iconservice` | `mmo.iconservice2014.DocClass` | REBUILT from the later copy (decompiled) with the 2014 places of the HUD icons: top left from x 5, top right ending at x 880 (left of the 周刊 book), 55 wide and 65 apart, from y 12 (the slots of the January 2014 screenshot); the right column starts above the 指引 star; no plate behind the top-left icons; icons kept off the bars by key or tip (`IconServiceBase.HIDDEN_KEYS`, `HIDDEN_TIPS`: kept for `getIconByKey`, not shown); the top-right row starts at the screen edge (`RIGHT_TOP_EDGE` 955), the quest book (68 wide) first |
| `petcollection/petcollection2014` | `mmo.petcollection2014.DocClass` | REBUILT: the 精灵图鉴 (`IPetCollection`: the 2012–2014 module is lost; the later `petcollectionv4` is a FairyGUI panel): `BookPanel`, the 精灵 of `Races` (`tools/gen_petbook2015.py` from the server's table) found in the pet dictionary; which ones the player has had from the server (`2_35_0`, `battle.ts` `bookOf`) |
| `viphandbook/viphandbook2014` | `mmo.viphandbook2014.DocClass` | REBUILT: the VIP handbook (`IVipHandbookService`: the 2014 module is lost; the CDN's of 2025 opens through later services, 次元圣使 and the sign-back controller): `HandbookPanel`, a book of the handbook's pages of 2014 (`viphandbookres/viphb_tab0, 4, 10` and `page/page*`, January–September 2014) |
| `petwarehousev2/petwarehouse2014` | `mmo.petwarehouse2014.DocClass` | REBUILT: the 精灵 warehouse (`IPetWarehouseService`; the later one is FairyGUI panels and pictures of 2026): `WarehousePanel` in the 2014 精灵背包's look, the 精灵 kept in the warehouse (`2_1_S`), 放入背包 through `IPetDataService.sendPet2Package`; update 19: redrawn on the user's 2014 picture of the panel (the capsule machine: search, the chosen 精灵's card with 放入背包 / 设为精英 / 放生, its page 信息 with level, 天赋, experience and 战力; the tabs 精灵仓库 · 精英仓库 · 放生仓库 with their counts, sorting by 属性 / 职业 / 等级 / 时间, 6 × 2 cells and pages), opened by the 小屋's 精灵仓库 machine (`house.ts` places the 2014 room's machine and 精灵图鉴 book in every house once) |
| `robot/roboticonservice2014` | `mmo.roboticon2014.DocClass` | REBUILT (update 17, `rebuild/src/roboticon2014`): `IRobotIconService`, the 奇奇 of the control bar in the VIP badge's pot (`IControlBarService.getQiQiContainer`), on the surviving 2014 pictures (`robot/roboticonresource`: `mmo.robot.icon.Expression<n>` for a player without VIP; `_vip`: `VipExpression<n>`): the still picture (0) scaled to the pot, its films played once (HAPPY on coming, EXCITED/WEAR_GLASS/HAPPY/CUTE now and then, GRIMACE with the bubble "点我了解更多VIP特权！" under the pointer), a click opens the VIP handbook; `showExpression` plays a later service's expression by its number. The CDN's `robot/roboticonservice` (2026) asks for `roboticonresource_vip1/3/6`, gone from the CDN |
| `interact/interacthelper` | `mmo.interacthelper.InteractHelper` | LATER, rebuilt (update 17, `rebuild/gen/interacthelper`, `tools/gen_module.py` with `tools/data/module-patches.json`): the live helper (2026) decompiled with two patches: its skill-icon preload gives the 2014 loader a callback (the later loader passes a null callback over, the 2014 one called it and threw at every boot), and its QR code picture of a later year, which needs the later library's encoder, gives no picture |
| `interactext/kingroadguarder` | `mmo.interact.ext.kingroad.DocClass` | REBUILT (update 17, `rebuild/src/kingroadguarder2014`): `mmo.interact.ext.kingroad.Guarder`, the scene script of the seven 王者之路 guards' scenes in the 2014 configuration: the guard's big picture (`IPetIcon` LARGE) on a pedestal at the first walkable of a few places, "守护者 <name>" (已战胜 once beaten, `2_29_0`); a click calls the 王者之路 service's `showGuardChallenge(id)` (its 挑战 panel) |
| `taskpanel/taskpanel2014` | `mmo.taskpanel2014.DocClass` | REBUILT (update 17, `rebuild/src/taskpanel2014`): `ITaskPanelService` of the 2014 quest panel 奥奇任务. The panel and its code survive in `taskpanel/taskpanel_res` (09 Jan 2014: `mmo.taskpanel.view.TaskPanelMainPanel`, which lays itself out when made, its model, group list and page setter; the scroll bar skins `Tp_Scroll*` it asks for are in `library/interfaces`, `rebuild/src/uiskin`); the service loads it, makes the panel and puts it up as a modal dialog, centred by its frame (the list inside reaches far below it). `showPanelWithTaskId` also clicks that quest's row. The service table points `TaskPanelService` here (`tools/gen_service_config.py`); the CDN's `taskpanel/taskpanel` (the later 奥奇故事, same class names) is no longer loaded |
| `jewel/service/jewelservice2014` | `mmo.jewel2014.DocClass` | REBUILT: `IJewelService` of 宝石探险 (宝石山, December 2014): the live module (`jewel/service/jewelservice`, 2022) loaded as a library, its controller started and asked for the main panel and the introduction (the live service's own main panel is a notice that 宝石探险 was taken down) |
| `login/loginservice` | `mmo.login.login.DocClass` | `LoginService.startPlay()` shows the start screen (`LoginScreen`: the 2014 loader's full-screen picture, image 134 of `loader.swf?20140930`, taken at build time, and a login panel) and logs in to `127.0.0.1:9339`, zone `aoqi`. Update 16: each 角色 is drawn by the avatar service in its clothes (`IAvatarService.getFullAvatar` with the profile's `avatar`, fitted into its box while its pictures come; the drawn 新手 stays until then), 创建角色 shows the red 新手 (the page's `aoqiRevivalStarterAvatars`: the world's `starterAvatars()`) and makes a boy |

## The emulator (server/)

`server/src/core/` is aola-revival's emulator core (sessions, framing, AMF3,
storage, clock, recorder). `server/src/game/sfs2014/` is the 2014 game:

- `protocol.ts`: the wire format. Client frames: `int32 length | u8 packet
  number | salt 0x58 | u8 type | i16 action | i32 room | fields`; server
  frames: `int32 length | u8 handler | …`, extension answers as AMF3 objects.
- `server.ts`: the world. It sends the policy file the client discards, and
  answers the zone login with `logOK` (`id`, `n`, `lastLoginTime`): a new name
  is a new player, saved under `player/<name>` (at most three, `MAX_PROFILES`; the login
  screen's 创建角色 sends the gender as `g=0` / `g=1` in the password, which sets the starting
  clothes: the red or the pink 新手 set). `profiles()`, `starterAvatars()` and `deleteProfile()` serve the login
  screen through the page (`aoqiRevivalProfiles`). Rooms (SmartFoxServer's joinRoom,
  leaveRoom, user variables and chat), one a scene. The game's time is `now()`: the real clock
  moved to a calendar that starts on 1 October 2014 for a new world (`meta/eraOffset`), or the
  page's `?date=`.
- `answers.ts`: the answers to the boot's and the panels' requests: the server's time, the
  start info, offline mail, the player's things `3_11`, the clothes worn `3_0_1` and put on or
  taken off `3_0_3` (the `avatar` user variable changes with them), the saved suits
  (`3_0_8`–`3_0_10`), the user card `17_0`, the highest battle power
  `17_9` (奥奇指引), QQ pictures `17_14` (none), the friend list `25_3` (empty), the house
  (`26_1_1`, `26_4`), rooms made for the player (`creatJoinRoom`), nicknames. `battle.ts`: the
  battles, the player's 精灵 (`2_1_10`), the formations (`2_2_10`–`2_2_14`) and the page's 工具箱
  (see Battles); experience, levels, evolution and catching after a win (`gainExp`, `tryCatch`,
  `2_1_13`, `2_1_0`/`2_1_2` pushes), quest opponents (`2_3_2`). `vip.ts`: the VIP standing
  (`21_1`, `21_2`, the `mtype` user variable, the card's `vipt`/`vipl`); the 工具箱 makes the player a
  VIP (`setVip`).
- `materials.ts`: the player's things by material type (`3_11`; changes pushed as `3_0` under a
  change set, which the reward panel shows); the exchange formulas the server knows (`3_3_5`, and
  `3_3_6` the times each was used: 宝石探险's six, written from its client). `tasks.ts`: the quests of 2012–2014
  (`data/tasks2014.json`, written with the quest list module by `tools/gen_taskdefines2014.py`):
  `6_0`–`6_8` and the `6_4` pushes; the steps the server checks are moved on by the battle
  server's `questEvent`. `house.ts`: the 小屋 (`26_1_1`–`26_1_5`, `26_4`), as the 2014 furniture
  decorator asks for it. `farm.ts`: the 农场 (`42_*`), as the farm module asks for it, with the
  seeds of `data/seeds.json` (the client's PlantSeedData), and its bar (`42_11`–`42_14`: the
  friends' ranking, visits, the first visit's present of seeds). `activities.ts`: the configurable
  activities (`1007_1`), with the opening fight of the 2016 newbie copies (activity 51). `pets.ts`: the 精灵
  bag's actions (`2_1_11` order and warehouse, `2_1_12` the 精灵 that follows, `2_1_16`–`2_1_18`
  healing, `3_1_0` an item used on a 精灵: the 经验果 give experience, the 50级经验果 (453, 511)
  raise a 精灵 under 50 to 50, and the answer's `p` is the 精灵's experience report, which the
  item-use service reads: `GainExpInfo.parseServerResponce`); a 精灵 is in the bag (the
  first six not in the warehouse) or in the warehouse (`wh`). `mall.ts`: buying (`3_3_1`) for 钻石 or
  金币 at the goods table's prices (`data/mall2014.json`, `tools/gen_mall2014.py`): a 礼包 gives what it
  holds, a 精灵 egg its 精灵. `games.ts`: the mini-games (`18_*`): 金币 by the score, the best kept.
  `kingroad.ts`: 王者之路 (`2_29_0`, `2_29_1`, `2_29_5`): the 19 guards of 2014 (the seven in order,
  each with four 精灵 of its scene; the others beaten in their 道 and seals). `daos.ts` (update 19):
  the 六道 of 七宝神殿 (`2_8` 忍者道, `2_9` 功夫道, `2_10` 精灵道, `2_11` 超级道, `2_15` 天空道, `2_16`
  幽冥道): their bosses and line-ups, the 之魂, the called 精灵 and its catch. `acts2014.ts`: activities of the 2014
  configuration written out (满级龙凤签到送, `90_157_*`; 1钻经验步步高, `90_158_*`; 圣灵系列精灵's 卡之灵,
  `90_159_*`). `npcbuddy.ts`: the 明星 friends (`30_*`): their favour, work, blessing, gifts,
  challenges and fight-score exchange, their games and favour-level prizes, by the friends' config
  (`npcbuddy/npcbuddyconfig`) and their panels, reset each day (China time); the 工具箱's
  `friendFavour`. `legenddragon.ts`: 传奇真龙 of 商业街 (`37_229_*`): the five trials, the 钻石
  prices of its config, the 精灵 after the last. `swimming.ts`: 黄金海岸's pool (`31_*`): the day's
  time, into and out of the water (the user variable `6`), the 精灵's experience pushed every 30
  seconds (`31_9`) with a timer per swimmer, stopped when the player leaves the water or the
  scene. `jewel.ts`: 宝石探险 (`114_1_*`): rounds, the gems dug as items, levels, achievements.
  `gather.ts` (update 17): 采集 (`3_4_0` what is left at each point today, `3_4_2` a gathering
  ended: the point's item under the client's change set), points and items after the client's
  GatherData. The player's side of a fight (`battle.ts` `sideOfPlayer`) is the current
  formation's 精灵 at their cells (update 17); the 工具箱's 出战 puts one on it (`putOnFormation`).
  `spaces.ts` (update 18): the 空间 activities (`37_75` 圣光羽, `37_76` 暗影翼, `37_80` 疾雷刃, `37_81`
  冰封盾, `37_82` 空间创造者), written from their 2014 scripts; their exchange formulas (234–236, 239)
  are in `materials.ts`, 冰甲's fight is the wild fight 3 of 未来空间 (`battle.ts` `onWildFight`).
  `battle.ts` also keeps the 精灵球 armed in 战术 (`3_1_1`–`3_1_4`, the formation's `cbi`; `useBall`),
  raises levels for activities (`raiseLevels`), catches an activity's 精灵 for sure (`sureCatch`),
  lets a fight end after its own rounds (`FightRules`), gives 胖噜噜's 空间之石 (`WILD_DROPS`), sends a
  精灵's hp as full (`FULL_HP`, shown as the client's maximum: a core patch of `PetBriefInfo.curHp`)
  and gives every player the eleven 阵型 of 2014 from level 1 (`ALL_FORMATIONS`). Eggs in 礼包 hatch
  (`mall.ts`, the egg table of every `PetEggData` egg).
  `tempacts.ts`: `TempActivityExtension` (`1005_*`), the counters and marks the scene
  scripts ask for through the core's `ActivityClient` (once-off keys, the day's, the week's and all
  time's counters by key, user variables).
- Any other request gets its command back, so a service waiting for it goes on; it is logged
  (`sfs2014: unhandled …`). Where the shape of the answer the asking code reads was worked out
  (`data/answers2014.json`: `tools/infer_answers.py` follows each command's handlers in the
  decompiled modules, the fields they read, a list where they loop over one or type it `Array`,
  its first elements where they index it), the answer is an empty one of that shape with `r: 1`,
  so that the script shows its first state instead of throwing on a missing field (RECONSTRUCTED);
  `data/answers2014-manual.json` holds shapes worked out by hand, in place of inferred ones that a
  script still threw on (the 圣灵系列精灵 answers wrapped in `info`, arrays the tool took for numbers; the
  2017 钻石任务 of the later daily-task service, `1008_20170623_dt_0`, whose red-dot check indexes its
  prize states at once; NpcBuddy's `30_1` / `30_1_1`). The quests (`tasks.ts`): the newbie quests of 2012 (see `taskext/task0`, `task1` above): a new player starts with no 精灵 (`pets: []`, `newbie: 2012`); step 0_1's data is the 精灵 chosen (小酷 4, 小爆 1, 小蓝 7; 小爆 when none is named), given at level 5 and set in the formation in use when it holds none (`givePet`); quest 1 ends with 小迈 (22). A profile that began the 2016 copies (no `newbie` mark) has quests 0 and 1 ended where they were when its quests load. The newbie quest's fights (`2_3_2`, `NEWBIE_FIGHTS` in `battle.ts`): 101 the catching lesson, a 小土猪 at level 2, always caught (`1cr`), for one 初级精灵球 (item 1); 102 格兰特's practice, two weak 精灵 of 2012. The players of a room are drawn from
  their user variables: the server sets `nn` (the name) and `avatar` (the clothes worn: a new
  player's are `STARTER_AVATAR`, the base figure and the red 新手 set of 2014: hood, clothes,
  shoes — clothes 2, 5, 6, 7, 8, 10, 11 of the material data).

- The saves (update 16): the in-page store is IndexedDB (`server/src/browser/idbStore.ts`, database
  `aoqi-revival`, object store `kv`: `player/<name>`, `meta/*`). The page's 导出存档 / 导入存档
  (`web/tools.js`) read and replace it directly; while an import writes, `globalThis.aoqiSavesFrozen`
  holds the server's own writes (the player in memory would put its old save back), then the page
  loads again.
- Update 16 on the server: 阵型升级 (`2_2_13`), 开启阵型 for 智慧阵 and 奇迹阵 (`2_2_18`), the formations
  the 阵型学习 quests teach (`learnFormation`, pushed as `2_2_1`); a VIP pays the goods table's VIP
  prices (`mall.ts` `priceOf`, the prices of `tools/gen_mall2014.py`, which keeps them now).

## Battles

The battles of 奥奇传说 are fought by the server and played by the client: the client asks
(`PJXExtension` `2_3_0` a wild 精灵 by scene and fight number, `2_3_99` a custom fight of two
given teams) and gets the whole battle back (`br`): the teams (`or`: players and fighters on the
3×3 formation grid) and the flow (`fr`: every round's attacker, skill and targets with their hp
and vigour after it). The 2014 battle module (`battle/battle`) and the 2014 server are lost.

- **Client.** The live battle module, rebuilt from its decompiled copy like the world map
  (`rebuild/gen/battle`, `tools/data/module-patches.json`; compiled without the strict type
  checks, its code names Spine, which no 2014 battle uses). The patches: the Flash battle player
  only (the H5 one is later); the 2014 loader's battle loading screen; no Spine files; failed
  files fall back on their defaults (`battleeffect/effect_default` …), and a lost buff picture or
  unique skill movie (`battlebuffer/`, `battlemovie/`: most movies are lost) is left out; the 2014 battle
  backgrounds (`battlebg/`, the scene's own only when the 2014 manifest has it); the battle's
  text box a text field (`mmo.revival.BattleTextArea`: `fl.controls.TextArea` is in no
  library); the wild 精灵 is fought without the client's check of the formation (the server
  keeps none); the catch panel's card leaves out the caught 精灵's 星神 slots (a system of 2017
  and later, whose service's pictures were never loaded: the panel stopped there). Its files: the 2014 battle figures, effects, buffs and backgrounds, and later
  copies of what the live module adds (`battle/common_res`, `ui_res`, `digit/` …).
- **Services it needs.** The pet dictionary's service (`pet/petdictionarydataservice`, loaded
  before the battle service, with stand-ins of the two later classes it reads); services of later
  years it asks about every fighter (双形态, skins, titles, 精灵 dragons, the league) are
  stand-ins that answer "none" (`tools/gen_standins.py`, `tools/data/standin-services.txt`,
  in `library/interfaces`, no module); so is the anti-addiction service (no limit). The VIP
  service gets its answer (`VipExtension 21_1`: not a VIP), the pet service its bag
  (`2_1_10`), the formation service the formations (`2_2_10`) and the friend service its list
  (`BuddyExtension 25_3`) before the services start, as the live boot's `PreGetServerInfo` asks
  them. The
  resource libraries of 2014 that the lost `library/common` held (`library_res/common_res_progress`
  …: the waiting movie, the tips frame) are loaded with the `<play>` files.
- **Server** (`server/src/game/sfs2014/battle.ts`, RECONSTRUCTED rules): a 精灵's numbers come
  from its level, job and rarity; each round every 精灵 standing acts, fastest first: its normal
  skill on the first enemy standing, its unique skill (twice as strong) when its vigour is full;
  5% of attacks miss, 10% are critical; at most 30 rounds. The 精灵 are the pet dictionary's
  of 2012–2014: a battle figure uploaded before 2015, or a later figure with a 2014 精灵 icon, and
  those of 2015: a figure uploaded in 2015 or a 图鉴 number of 2015's releases (1525–1797)
  (`tools/gen_pets2014.py --until 2015` → `data/pets2014.json`: 2,261, 377 of them of 2015, see
  FEATURES "精灵 of 2012–2015");
  the wild 精灵 of each scene are the 2014 configuration's (`wpconfig`, `tools/gen_wild2014.py`
  → `data/wild2014.json`: 81 scenes). The player's team is the first three of the bag (the record's `pets`): a new player's bag
  is empty until the newbie quest's choice (a profile of before that holds 小爆), the 工具箱 adds to it. The formations (战术, RECONSTRUCTED): a new player
  has learned 格挡阵 (formation 1 of `FormationImageConfig`) with the bag's 精灵 on its open
  cells, the middle first; since update 18 every player has all of 1–11 from level 1. The battle
  module's representer (a later fighter standing for the player) is kept unseen (module patch).
- **Page.** The 工具箱 (领取精灵, the bag) and the 沙盒 (a fight against 精灵 of one's choice,
  the wild 精灵 of the scene) under the game (`web/tools.js`) call the server's toolbox
  (`window.aoqi.toolbox`) and the client's `aoqiRevivalCustomFight` / `aoqiRevivalWildFight`.

## The lost libraries' classes (rebuild/gen/core)

`tools/gen_core.py` writes them from the decompiled live libraries (`library/interfaces`,
`common`, `util`, `socketclient`, `materialdata`, `uiskin`, `material/*` and `play.swf`,
December 2026): the classes the 2014 modules name (below) and the 2014 service table's
interfaces, and every class those need in turn. A class whose code needs what the 2014 client
lacks (FairyGUI, Spine, Laya, Box2D, the 2026 loader's own classes) becomes a stub: its
declaration, fields and method signatures, the bodies empty. Then it compiles the lot and
turns every class the compiler rejects into a stub, until it compiles. The classes the later
boot services name count too (`api_surface.py --include-later`). The live loader's classes the
2014 loader lacks are written as stubs (`--later-loader-src`), so the classes that name them need
not be. Classes of later engines that no decompiled library holds (FairyGUI's `com.fairygui.*` …) are
written as empty dynamic shells with the static members the taken code names, so that the code
that only names them (a test whether a panel is a FairyGUI one, which in 2014 it never is) stays
whole; a stub's singleton accessor (`getInstance()`, `instance`) returns an object, not null.
A stub whose parent is such a shell (the FairyGUI panels' base `AQGPanel` …) overrides nothing:
the compile loop takes its `override`s away before it would empty it, so that its methods stay
and the live modules' classes that extend it and override them still load (`PetDataService`).
The live `play.swf`'s global functions the taken code names (`optValue` …) are kept too.
A few live classes are replaced by REVIVAL ones in `rebuild/src/shared`
(`mmo.region.Translator`: the text as it is; `mmo.common.ProgressFullSprite` and `Loading`: the
2014 loader shows its own pictures; `mmo.revival.ConfigCompat`: what the live engine asks the
live ConfigReader), and `tools/data/core-patches.json` points the live scene manager's calls
there. Every stub the compile loop makes is listed in `rebuild/gen/core-stubbed.log` with the
compiler's reason. The files say LATER and where they come from. The crypto library
(`com.hurlant.*`) is taken as code, not as a stub (the 2014 loader has none of it); its `Hex`, which
the compiler rejects as decompiled, is our own in `rebuild/src/interfaces`. So are small stand-ins
for the Ash framework's signals (`ash.signals.Signal0`–`2`), which the later 战术 panel names.
`core-patches.json` also makes `FormationDefine` take the 2014 arguments (id, name, level, positions,
attribute, power) as well as the later ones, the tips use the 2014 tip frame (`TipsView` of
`library_res/common_res_tips`) and the later farm interface's two notices of later years count as
seen (`OnceKeyUtil`). `SceneDomain` and `CompactDomain`, which the compile loop had made empty
stubs (the later panels and scene scripts ask them for their class domains and got null), are
written out (`"stub": true` entries of `core-patches.json`): the scene's domain wraps the current
one, and an activity's auto or movie domain is a new child domain. The later house's farm door
asks for the activity `farmv2` (activity ended); `InnerActPartOther.toShowNewAct` sends it to the
2014 farm instead (`mmo.revival.Revival2014Farm`: `IFarmService.enterFarm` of the house's owner).

`tools/gen_service_config.py` writes the 2014 service table from the live one: the rows whose
module is in the 2014 manifest or whose service the 2014 configuration starts, and the later
services the live code standing in for lost 2014 code asks for (`tools/data/later-services.txt`:
the scene service, which gives each scene's class, and the services the scenes ask for on
entering); with `--game`, rows whose module is neither in `game/` nor rebuilt are left out (a
module that cannot be downloaded stops the loader's queue; none is now), and the stand-ins of
`tools/data/standin-services.txt` (see Battles): 259 services and the rebuilt login. Three services the 2014 configuration starts are in no live row
(`FamilyTaskService`, `TreasurePetFollowService`, `VipInviteService`). The three farm services (`FarmService`, `FarmInterfaceService`,
`FarmPlantService`) are made single (`SINGLE_2014`): the live rows give them none, the 2014
container makes a new one at each request, and the farm keeps its parts in its instance (the
fields were given their data in one and shown from another, so they were never drawn).

## Speed

- The page makes no frame records unless it is opened with `?verbose=1` (`server/src/browser/entry.ts`:
  `NullRecorder`, whose `keeps` false makes the emulator skip the records; with `?verbose=1` the
  last 5,000 are kept in `window.aoqi.frames` and printed). A record formats its frame as hex
  (`toHex`, built with one join: a string added to byte by byte stays a chain of pieces that
  holds many times its length).
- The service worker (`sw.ts`) keeps every whole game file it fetched in Cache Storage
  (`aoqi-files`), keyed by the file's version in `files/index.json` (its size and time:
  `scripts/build-static.mjs` writes `{rev, files: {path: version}}`), and the list itself
  (`aoqi-list`) by its revision, which the build writes into `config.js` (`rev`) and the page
  gives the worker (`sw.js?rev=`). When the worker starts it drops the files whose version is
  not this build's. A part asked for with `Range` is fetched as it is.
- Each game file's version in `files/index.json` is its size and SHA-1 (update 17; the SHA-1 kept
  in `game/FILES.jsonl` when its size matches, else read): a fresh checkout keeps the versions, so
  the visitors' cached files survive a publish. The page asks for persistent storage
  (`navigator.storage.persist`) for the saves that share the origin with the cache.
- The boot (`BootLoader`): a service the container already started (`ServiceContainer
  .wasStartedOnGet`, set by `ServiceInitCommand.initOnGet`) is not started again; SceneService is
  waited for at most `WAIT_MS`; the <concurrentservice> of `NO_WAIT` are started and not waited
  for; a module that cannot be loaded calls its callers back at once with no service.
- The service worker tries a game file twice more after a pause when its fetch gets no answer, a
  429 or a 5xx (update 17): a hosted copy can refuse files when a scene asks for many at once, and a
  file the game asks for once (a wild 精灵's figure, an activity's picture) was lost until a reload.
- The scene script service (`InteractService`, a later module rebuilt with patches) takes a
  script it leaves out off the list the scene waits for at once and disposes it with the
  scene's others.

## Scenes and the world map

The 2014 configuration lists 347 scenes in `<roomMap>` (`<r nm rm id swf desc>`); 46 more rows
are commented out there: scenes of 2012–2014 switched off by September 2014 (the islands of
梦之岛, the zodiac temples, the festival parks of the winter of 2013–2014 …). REVIVAL: the boot
adds those 45 rows back to the configuration before the first scene
(`ConfigCompat.addSwitchedOffScenes`, the same fields as the 2014 reader gives the active rows),
so every scene of 2012–2014 the 2014 client knows can be visited; the page's list marks them
(2014年已关闭). The scenes of October 2014 to December 2015 are rows the 2014 configuration
cannot have: `tools/gen_scenes2015.py` takes the live configuration's `<roomMap>` rows numbered
after the 2014 ones (384) up to 圣诞乐园 2015 (473; its NPC picture is of 24 December 2015, the next
rows are of 2016) into `mmo.revival.Scenes2015` (90 rows, kept whole: the live rows also name their
pictures' class, `rescls`) and `tools/data/scenes2015.json`; the boot adds them after the
switched-off ones (`ConfigCompat.addScenes2015`, the same reader as `addSwitchedOffScenes`) and the
page lists them (2014年10月后). `ConfigCompat` is in the boot module but the modules compile
against `library_interfaces.swc`, which declares it: a new function of it needs the whole build
(`build-swf.sh`), or a module calls a class without it (#1006). The travel bar opens a row whose
file is under `game/` with the scene manager's `loadGame` (a mini-game is no scene: the scene
service has no class for it). The scene files on the CDN are all exports of 2024 or later (later copies). In the live game the scene files hold the
pictures (`mmo.scene.<name>.<Name>_Res`) and the scenes' code is in `scene/sceneservice.swf` (a
later copy), which the boot downloads and starts before the first scene. The live scene manager
loads a scene in steps (`LoadSceneCommand`: leave, clear, join the room and download the file,
dispose the last scene, build the new one, render, open); each step is logged
(`[aoqi boot] scene: step …`, `mmo.revival.Trace`). A step that throws leaves the manager busy;
the page's travel bar ends such a load before going elsewhere (`revivalEndStuckLoad`, a REVIVAL
patch). A scene's own setup and leaving (`onJoinRoom`, `onInitedRoom`, `onLeaveRoom`) that throws,
because a later service it calls is not ready (most often the task service's `TaskHelper`), is
logged and the scene opens or closes without that part (a REVIVAL patch of `AbstractScene`); a
scene whose class throws when it is made (it asks at once for a later service whose module does
not load, such as the arena's `ArenaV3Service`) fails the load, which the page shows. The live check whether an activity of later years forbids a scene
(`dreamislanddestroying`) is skipped. `scripts/build-static.mjs` writes `dist/scenes.json` from
the 2014 configuration for the page's scene list.

Most scene files hold the 2012–2014 picture of the scene (37 are confirmed by a 2012–2014 picture:
`tools/match_scene_art.py`: the backdrop's features match a picture of a 2014-dated file or a
2012–2013 screenshot of the official site). A few, among them the town around
奥奇广场, were redrawn after 2014. `tools/restore_scene_art.py` puts a 2014 backdrop back where a
clean 2014 picture survives (RECONSTRUCTED; `tools/data/scene-art-2014.json`): the picture is
moved onto the stage, the players in it and the marks drawn on it are painted out (OpenCV
shift-map inpainting), it replaces the backdrop bitmap of the later file (FFDec), and lights the
later scene draws over its backdrop are made transparent. Done for 奥奇广场 (from the January
2014 screenshot that also gave the control bar).

Walking: the live client moves its own player and sends its position as the user variable `pt`;
the server sends that variable to the others in the room but not back to the sender (the live code
took its own echo for another player's move and started it again, for ever). A scene file's exits
(`SceneBase.addEntrances`) to places the 2014 configuration does not know are left shut (a REVIVAL
patch); for a scene whose 2014 picture was put back, the walk grid comes from areas traced on that
picture (`mmo.revival.WalkAreas2014`, a REVIVAL patch of `AbstractScene`) instead of the later
file's walk mask. The control bar's picture is shown in its opaque pieces only, so that a click
under it reaches the scene. Music: the later scene-init service (`baseservice/sceneinit`, with its
companion `sceneinit_ext`) plays each scene's `mu` (`music/ms_*.swf`, MP3 data) through
`SoundManager`; `ConfigCompat.fixSceneMusic` gives the rows without a piece the town's; the
page's 音乐 button calls `aoqiRevivalMusic` (`SoundManager.switchMusic`).

The world map (`map/map_service`, rebuilt from the live copy, see the table above) loads
`map/map_resource` and its parts (`common_icon`, `area_module`, `search_group`, `hot_icon`,
`weelyscene_icon`, the area maps and the scenes' icons), all later copies: the 2014 world map is
lost. Its places of later years are hidden; its bar of common places is the one of January 2013
(`mmo.revival.MapPlaces2014`, see FEATURES.md).

## What the surviving 2014 modules need

`tools/api_surface.py` reads the bytecode of every 2014 module in `game/` and
lists the classes of the lost libraries each one names
(`work/api-surface.json`). Over the 3,667 modules with code in `game/`: 4,432
classes, 3,788 of them in `mmo.interfaces.*`, 361 in `mmo.common.*`, 170 in
`mmo.play.*` (the scene engine), 43 in the loader (30 of them in the 2014 loader; the rest are newer loader classes some files name),
26 in `mmo.util.*`, 19 in `mmo.socketserver.*`, 18 in `mmo.framework.*`. The rebuilt libraries must
define them; most interfaces and data classes keep their names and members in
the live libraries, whose decompiled code is the reference.

## Where the boot stops now

After the login, `play.swf` asks the server's time, start info and the player's things, loads the
72 files of `<play>` (10 of 2014, 62 later copies: nothing older survives) and starts the 113
services of the configuration (see [FEATURES.md](FEATURES.md), `tools/boot_report.py`). The first
room (`square`) opens with the player in it; the travel bar of the page reaches the other scenes
and the world map ([FEATURES.md](FEATURES.md) lists which scenes open, `tools/scene_report.py`).
The 2014 control bar is rebuilt (above); most services still wait for answers or stop on classes
of later engines (FairyGUI panels), so several of its buttons open nothing yet.

## Plan

1. **Libraries and login from 2014 pictures.** Fill `library/interfaces` with
   the 2014 interfaces the surviving 2014 modules call (the live interfaces
   library keeps the same names: the live game still loads those modules),
   then `common`, `util`, `socketclient` (the 2014 ExtMap) and `materialdata`.
   Redraw the login and server list from 2014 screenshots.
2. **Into the world.** First the 62 lost boot services: the later copies where they link
   against the rebuilt libraries (as LATER files, `tools/data/later.jsonl`), else rebuilt; and
   the server's answers to what each one asks when it starts. The services of `<play>` in `config.swf?140929`: the
   2014 ones survive (`baseservice/follow`, `movestateservice`, `scenetalk`,
   `userstate`, `msg/notifyinit`, `sounds/*`, `clotheseffect`, `campfight` …);
   the others are rebuilt. The scene engine and the scenes (the 2024 exports
   are later copies of the 2014 scenes).
3. **精灵 and battles.** Battles work (see Battles); next, catching, experience and
   evolution after a battle, the 精灵 bag's panel (the live one needs ten later services), and
   the 2014 `fairy/` modules, which survive whole.
4. **Activities of 2014**, from the surviving `newactivityext/`,
   `commonhud/hudres/` and `interactext/` files.
