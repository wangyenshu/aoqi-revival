# Features

What the revival has of 奥奇传说 as of autumn 2014, what it lacks, and the plan to recover the
rest. The client's lists (the 2014 configuration `config/config.swf?140929` and manifest
`versiondata.swf?20140930`) are the scope: what they name is what the 2014 game had.

Status words: **works**, **starts** (loads and runs, but waits for or lacks what it needs),
**fails** (an error stops it), **lost** (no copy of the file survives), **planned**.

## Now

| Part | Status | Notes |
| --- | --- | --- |
| Start page, loader, manifest, configuration | works | the 2014 originals from the Wayback Machine |
| Loading screen | works | the 2014 loader's own picture; its framed picture (`loader_res.swf?140929`) is lost |
| Libraries (`library/*`, `material/*`) | starts | rebuilt: 4,469 classes of the live libraries (2,168 of them stubs: mostly the live loader's), FairyGUI's classes as empty shells, the service container of 百田's framework, the 2014 service table (243 services, 6 of them stand-ins of later services that answer "none"); `uiskin` and `materialdata` are the live copies |
| Login | works | rebuilt; the panel stands on the 2014 loader's picture (no picture of the 2014 login screen survives) |
| Game server in the page | starts | login, rooms (join, leave, user variables, chat), the server's time, the start info, the player's things and clothes (a new player's: none), the VIP standing (not a VIP), the player's 精灵, battles; any other request gets its command back with nothing else |
| Boot after the login (`play.swf`) | starts | rebuilt: the 72 boot files load (10 of 2014, 62 later copies) and 4 resource libraries of 2014, the 113 services of the configuration start (table below) |
| First room (`square`, the 2014 `<defaultRoom>` for levels 1–30) | works | opens with the player in it (no clothes yet); its picture is the 2014 one again (RECONSTRUCTED from a January 2014 screenshot: the live file's is redrawn), its code the live scene service |
| Every other scene | works for most | the page's travel bar (under the game) goes to any of the 392 scenes of 2012–2014 the 2014 configuration names: its 347 active rows and the 45 it had switched off (opened again); 352 of the 388 whose files survive open in the automated visit (43 of the 45 switched-off ones), 11 do not, 25 were not open after their wait (mostly the mini-games); 4 files are lost (table below) |
| Scene pictures | mostly 2014 | the scene files are exports of 2024 or later; 37 backdrops are confirmed as the 2012–2014 ones, 奥奇广场's is put back from 2014, the town around it looks redrawn (see "The 2014 look of the scenes") |
| World map | works | the page's 世界地图 button and the bar's 地图; the live map (the 2014 one is lost), rebuilt so that the places of later years, which the 2014 configuration does not know, are hidden; its bar of common places is the 2013 one (RECONSTRUCTED from a January 2013 screenshot: 星辉圣殿, VIP殿堂, 奥奇广场, 商业街, 奥奇学院, 妙妙集市, 星神馆, 中心大道, 家族大联盟), with the "you are here" head; its search lists no 精灵 (the 精灵 dictionary needs a later data library) |
| Walking, exits | works | click to walk; walking into an exit goes to the next scene (奥奇广场's boat → 商业街, its right end → 奥奇学院 …); an exit of a later scene file to a place of later years is left shut; on the restored 奥奇广场 the player walks on the 2014 plaza |
| Music | works | each scene plays its 2014 piece (`mu` of the configuration, `music/ms_*`, 22 of the 23 pieces survive); the few rows without one, misspelt or with the lost `ms_zuma` play the town's `ms_home`; the page's 音乐 button switches it off and on |
| Control bar, chat line, place plate, side icons | works | REBUILT from a January 2014 game screenshot (the 2014 modules are lost, the live ones are FairyGUI): the chat line talks to the room (the 2014 talk bubble), the place plate names the scene, 地图 opens the world map; several buttons' services do not open their panels yet (see "The 2014 interface") |
| Activity HUD (`CommonHud`) | starts | REBUILT stand-in, so that the services that ask for it start; no activity icons (the 2014 list is lost) |
| Battles | works | the live battle module, rebuilt from its decompiled copy for the 2014 client (its 2014 copy is lost): the 2014 loading screen, battle backgrounds, battle figures and skill effects; the battle fought by the server by simple rules of this project (RECONSTRUCTED: the 2014 server and its rules are lost); the result panel, then back to the scene. Wild 精灵 stand in the scenes of the 2014 configuration (`wpconfig`, 81 scenes); clicking one fights it. Not yet: catching, experience, evolution, items |
| 工具箱, 沙盒 (under the game) | works | not of 2014, for testing (as in aola-revival): the 工具箱 gives any of the 1,587 精灵 of 2014 at a level into the player's bag (the first three fight; the game's own bag shows them from the next login); the 沙盒 fights 精灵 of one's choice, or the wild 精灵 of the scene, with no reward |

## The scenes of 2014

The 347 scenes of the 2014 configuration's `<roomMap>` and the 45 rows it had commented out
(scenes of 2012–2014 switched off by September 2014: the islands of 梦之岛, the zodiac temples,
the winter parks of 2013–2014 …; the boot adds them back, `ConfigCompat.addSwitchedOffScenes`).
The automated visit (`node server/test/e2e/scenes2014.mjs`: log in, then go to each scene through
the page's travel bar; `tools/scene_report.py` writes this table) found 352 that open. The others:

| Scene | Name | Now |
| --- | --- | --- |
| 竞技平台 | `arena` | does not open |
| 雷霆塔 | `tower` | lost (no file) |
| 家族领地 | `familyarea` | lost (no file) |
| 精灵道 | `fairydao2` | lost (no file) |
| 十年之境 | `shinianzhijing` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 百年之境 | `bainianzhijing` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 千年之境 | `qiannianzhijing` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 萌地盘 | `mengspace` | lost (no file) |
| 枢之领域副本 | `hubspacefb` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 降龙谷 | `xianglongvalley` | not open after its wait |
| 万圣城堡 | `vampriecastle` | does not open |
| 冥界之战 | `campfight` | does not open |
| 宠物园 | `petparkscene` | does not open |
| 威震号战舰 | `bossroom_weizheng` | does not open |
| 星龙秘境 | `xinglanlongjinhua` | does not open |
| 经验碰碰碰 | `exphit` | does not open |
| 蓝龙湾副本 | `fbbluedragonbay` | not open after its wait: Error: mmo.playermovestate.PlayerMoveStateService不是IService的实现类！ |
| 童年幻境 | `fbchildhood` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 草原迷宫 | `fbgrassmaze` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 草原迷宫 | `fbaoyuntraing` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 镜花水月 | `jinghuashuiyue` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 炽焰溶洞 | `chiyanrongdong` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 闪电遗迹 | `shandianyiji` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 幻光乐园 | `huanguangleyuanfb` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 飞天猫 | `flycat` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 吃豆 | `eatbeans` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 连连看 | `lianliankan` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 果宝爱吃豆游戏 | `eb2` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 绝绝闯天关 | `fightinggame` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 精灵密码 | `matchthree` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 海上宝藏争夺战 | `passtorch` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 飞人跨栏 | `hurdle` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 极限滑板 | `skateboard` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 冲上云霄 | `skyflyer` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 飞天杰伦 | `flyjielun` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 摘星高手 | `pickstar` | not open after its wait: Error: Error #1009: Cannot access a property or method of a null object reference. |
| 光之修炼 | `zuma` | does not open |
| 打砖块 | `hitbrick` | does not open |
| 流星花园 | `starsgarden` | does not open |
| 水上乐园 | `childday` | does not open |

"Does not open": the scene's class asks at once for a later service whose module does not load
(the arena's `ArenaV3Service`, a FairyGUI module), or the load fails. "Not open after its wait":
the load stopped half way (a picture class the 2014 configuration does not name, the mini-games'
game service) or the browser had grown slow late in the visit (the visit takes over an hour;
scenes near its end waited longest). The page's travel bar ends a load that stopped half way
before it goes elsewhere.

## The 2014 interface

The 2014 control bar, place plate and side icons are lost (`controlbar/`, `commonhud/` of 2014;
the live ones are FairyGUI modules). They are rebuilt from a game screenshot of January 2014 that
survives as image 98 of `interactext/spshieldfrog/frogcollectchipgame_res.swf` (uploaded
2014-01-09): the parts are cut from it where they were (`rebuild/src/controlbar`,
`tools/gen_hud_mask.py`). `node server/test/e2e/hud2014.mjs` presses each button:

| Part | Now |
| --- | --- |
| Chat line, send button, 聊天记录 (◀ and the tab) | works: says to the room (the 2014 talk bubble over the player, `play_res.swf`), the log keeps the room's messages |
| 表情 | starts: the panel opens and asks the 2014 face service for the 2014 faces (`faceview/`); they do not show yet |
| 动作 | lost: says its 2014 file is lost |
| 地图, compass of the plate | works: the world map (see below) |
| 人物 | starts: the user card service opens, its tips picture (`TipsView_Res`) is missing |
| 精灵 | starts: the pet bag service has the player's 精灵 (the 工具箱's); its panel, a later module, asks for ten more later services (星盘, 源兽, 元魂 …) and does not open |
| 战术 | not tried again since `PetDataService` loads (it failed for want of it) |
| 好友 | starts: `buddylist_res.swf` is lost |
| 小屋 | fails: the later house module needs `fl.containers.ScrollPane` |
| 商城 | fails: 进入商城失败 (the later mall needs `InstanceSelector`) |
| 能量 | starts: the energy service; its panel's pictures (`energy/energyservice_res.swf`) are lost |
| Place plate | works: the scene's name |
| 周刊 (book), 指引 (star) | start: the weekly and the guide services; neither shows a panel yet (the weekly stops on an error). Which icon opened which panel in 2014 is a guess |
| VIP badge | works: grey unless the player is a VIP |
| Activity icons (`CommonHud`) | REBUILT stand-in: none shown (the 2014 list is lost; their pictures survive in `commonhud/hudres/`) |

## The 2014 look of the scenes

The scene files survive only as exports of 2024 or later. Most still hold the 2012–2014 picture;
some were redrawn after 2014. `tools/match_scene_art.py` matched every backdrop against the
pictures of the 2014-dated files and 108 screenshots of the official site of 2012–2013 (Wayback
Machine):

| | Scenes |
| --- | --- |
| The 2012–2014 picture, confirmed (a 2012–2014 picture shows the same backdrop) | 37: `auroraarea`, `axiutower`, `cloudtop`, `doomsdaymountain`, `earthzone`, `fallingstargrass`, `firespace`, `firespacefb`, `flamespace`, `fulidiantang`, `furnitureshopunder`, `icearea`, `magictowerinner`, `materialhouse`, `mojietemple`, `petcenter`, `petcentercopy`, `petparkscene`, `purplebambooforest`, `reception`, `shenpopiece`, `shenshouzhigu`, `shikongdiantang`, `smalldragonvalley`, `squarefb`, `stargodspace`, `superdao`, `superlingfeng`, `thunderarea`, `thunderroad`, `thundertower`, `warriortower`, `xianglongvalley`, `xingshen`, `yanluoforest`, `yanspace`, `youkongcity` |
| Redrawn after 2014, 2014 picture put back (RECONSTRUCTED, `tools/restore_scene_art.py`) | `square` 奥奇广场: from the January 2014 screenshot (two players and the frames drawn on it painted out; the later file's lights made transparent; its hot spots stay those of the later scene: the exits to 商业街 and 奥奇学院) |
| Look later than 2014 by their style, no clean 2012–2014 picture found | the town around the square: `center` 中心大道, `business` 商业街, `academy` 奥奇学院, `hospital` 精灵医院, `bank` 奥奇银行, `clothesshop` 服装店, `itemshop` 道具店, `furnitureshop` 家具店, `library` 图书馆 (the official site's screenshots of them are covered by players and panels) |
| Not known | the others: no 2012–2014 picture of them was found; their style is that of 2012–2014 |

A clean picture of one of them (a 2012–2014 screenshot without panels) can be added to
`tools/data/scene-art-2014.json` (`docs/DEVELOPMENT.md`).

## The world map

The 世界地图 button of the page opens the world map. The 2014 map is lost; the live one
(`map/map_service`, rebuilt with patches; `map/map_resource` and its parts as later copies)
shows the world of later years: its places that the 2014 configuration does not know are hidden,
the others lead to their scenes (`MapServiceUtil.jumpScene`). The 2014 manifest names no
`map/common_icon`: the bar of common places was part of the 2014 `map_resource`, which is lost.
Its nearest surviving picture is the world map of January 2013 on the official site
(`aoqi.100bt.com/xinde/1358233228967_.jpg`, Wayback Machine; no picture of the 2014 bar was found
among the 2014-dated files or the site's 2012–2015 pictures), so the rebuilt map shows that bar
(nine places on two rows) in place of the live one (seven places, one of later years, and the
later hot and weekly icons): `tools/make_map_bar2013.py` cuts it out at build time, the "you are
here" head that covered VIP殿堂 in the picture is painted out and the plate's name written again
(RECONSTRUCTED), and `mmo.revival.MapPlaces2014` puts a hit area on each bubble. The recent places (`最近去过的地方`) are kept by `ConfigCompat`; the
精灵 search lists none (the 精灵 dictionary needs a later data library).

## The services the 2014 configuration starts

"Its file": `2014` the original, `later` a later copy (the date it was uploaded), `rebuilt`
classes compiled into `library/interfaces.swf`, `stand-in` a class of `library/interfaces` in
place of the later module, `missing` not on the CDN. "Boot now" is what the automated boot
(`npm run e2e -- --login --seconds 170 --query "verbose=1&bootwait=400"`) logged;
`tools/boot_report.py` writes the table from its console. Of the 113: 12 ready, 90 started late
(the boot waits 0.4 s for each in the automated run, 6 s in the page, and starts a service when
its module comes), 7 waiting for answers the server does not give yet, 4 stopped on an error.

### `<service>` (one after another)

| Service | Module | Its file | Boot now |
| --- | --- | --- | --- |
| UserDataService | `userdata/userdataservice` | later 2018-07 | started late (its module came after the boot went on) |
| GetMaterialDataService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| EnergyService | `energy/energyservice` | later 2015-01 | started late (its module came after the boot went on) |
| VipService | `vip/vipservice` | later 2026-02 | started late (its module came after the boot went on) |
| UserBuffService | `userbuff/userbuffservice` | later 2020-04 | started late (its module came after the boot went on) |
| PetDataService | `pet/petdataservice` | later 2026-12 | started late (its module came after the boot went on) |
| TaskService | `task/taskservice` | later 2026-12 | started late (its module came after the boot went on) |
| FormationService | `formation/formationservice` | later 2026-12 | started late (its module came after the boot went on) |
| MoneyService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PetHatch | `pethatch/pethatch_service` | later 2025-07 | started late (its module came after the boot went on) |
| VipGiftService | `vipgift/vipgift` | later 2025-07 | started late (its module came after the boot went on) |
| RobotAssistService | `robot/robotassistservice` | later 2026-11 | started late (its module came after the boot went on) |
| RobotDataService | `robot/robotdataservice` | later 2026-04 | started late (its module came after the boot went on) |
| BuddyService | `buddy/buddy` | later 2026-11 | started late (its module came after the boot went on) |
| TitleService | `title/titleservice` | later 2025-11 | started late (its module came after the boot went on) |
| NpcBuddy | `npcbuddy/npcbuddy` | later 2024-08 | started late (its module came after the boot went on) |
| GatherService | `gather/gather` | later 2024-04 | started late (its module came after the boot went on) |
| TreasurePetFollowService | `—` | not in the live table | waits (no answer it reads yet) |
| PlayerMoveStateService | `playermovestate/playermovestate` | 2014 2014-01 | waits (no answer it reads yet) |
| RideService | `ridev2/ridev2` | later 2026-12 | started late (its module came after the boot went on) |
| MasterService | `newmaster/newmasterservice` | later 2024-04 | started late (its module came after the boot went on) |
| Transfiguration | `transfiguration/transfiguration` | later 2016-08 | started late (its module came after the boot went on) |
| ShoppingPointService | `shoppingpoint/shoppingpointservice` | later 2025-01 | started late (its module came after the boot went on) |
| MoodService | `mood/moodservice` | 2014 2014-07 | started late (its module came after the boot went on) |

### `<concurrentservice>` (together)

| Service | Module | Its file | Boot now |
| --- | --- | --- | --- |
| AntiAddictionService | `—` | stand-in (no module, `tools/data/standin-services.txt`) | ready |
| ClothesService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PetEggService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| WildPetService | `pet/wildpetservice` | later 2024-08 | started late (its module came after the boot went on) |
| BattleService | `battle/battle` | later 2026-12 | started late (its module came after the boot went on) |
| ControlBarService | `controlbar/controlbar` | later 2026-12 | started late (its module came after the boot went on) |
| SceneTalkService | `baseservice/scenetalk` | 2014 2014-01 | started late (its module came after the boot went on) |
| ArenaService | `arenav3/arenav3service` | later 2026-11 | started late (its module came after the boot went on) |
| UserNameManager | `user/usernamemanager` | later 2017-07 | ready |
| NpcService | `npc/npcservice` | later 2025-09 | started late (its module came after the boot went on) |
| TaskExtManager | `task/taskextmanager` | later 2019-12 | init threw: Error #1065: Variable TaskDefines is not defined. |
| ItemService | `material/materialservice` | rebuilt (live classes) | ready |
| NNameCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FurnitureService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PackService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| RideCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FamilyItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| MaterialCountService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| StarGodItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| ShootCardService | `material/materialservice` | rebuilt (live classes) | ready |
| PlantService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| DiscountCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PlantSeedService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PlantItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FishService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| GuardStoneService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FishItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| MoodCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FlowerService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FossilService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| AntiqueService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| NobleScoreService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| HouseFishService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| AmountUpdateService | `material/materialservice` | rebuilt (live classes) | ready |
| InteractService | `interact/interactservice` | later 2020-04 | init threw: Error #1006: value is not a function. |
| BuyMaterialService | `buymaterial/buymaterialservice` | later 2024-04 | started late (its module came after the boot went on) |
| RobotIconService | `robot/roboticonservice` | later 2026-12 | started late (its module came after the boot went on) |
| ShootService | `shoot/shoot` | later 2026-12 | started late (its module came after the boot went on) |
| SceneInit | `baseservice/sceneinit` | later 2024-08 | started late (its module came after the boot went on) |
| InviteService | `invite/inviteservice` | later 2020-12 | started late (its module came after the boot went on) |
| TalkService | `talk/talk` | later 2026-11 | started late (its module came after the boot went on) |
| NotifyInit | `msg/notifyinit` | 2014 2014-01 | started late (its module came after the boot went on) |
| MaterialUseService | `materialuse/materialuse_service` | later 2026-03 | started late (its module came after the boot went on) |
| Survey | `survey/survey` | later 2023-10 | started late (its module came after the boot went on) |
| NewDiamondTask | `dailytask/dailytaskservice` | later 2026-10 | started late (its module came after the boot went on) |
| AntiCheatService | `anticheat/anticheatservice` | later 2024-01 | started late (its module came after the boot went on) |
| UserVariableMonitor | `uservariablemonitor/uservariablemonitor` | later 2019-12 | started late (its module came after the boot went on) |
| FamilyService | `family/familyservice` | later 2026-11 | started late (its module came after the boot went on) |
| QuestionBankService | `questionbank/questionbank` | later 2025-12 | waits (no answer it reads yet) |
| FamilyTaskService | `—` | not in the live table | waits (no answer it reads yet) |
| FamilyTalkService | `familytalk/familytalk` | later 2017-06 | started late (its module came after the boot went on) |
| InteractHelper | `interact/interacthelper` | later 2026-05 | ready |
| RiddlingPetService | `riddlingpet/riddlingpetservice` | later 2024-06 | started late (its module came after the boot went on) |
| FlyService | `fly/fly` | later 2019-07 | waits (no answer it reads yet) |
| MasterItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| SuperStarService | `superstar/superstar_service` | later 2026-11 | started late (its module came after the boot went on) |
| BudDomainItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| RandomGuardStoneService | `material/materialservice` | rebuilt (live classes) | ready |
| TeamService | `team/teamservice` | later 2025-12 | started late (its module came after the boot went on) |
| XiuNuoCombineService | `newactivityext/newact20140919/xiunuocombine/xiunuocombine` | later 2024-10 | started late (its module came after the boot went on) |
| ChatService | `chatv2/chatservicev2` | later 2026-12 | waits (no answer it reads yet) |
| FaceService | `baseservice/face` | later 2024-01 | started late (its module came after the boot went on) |
| NickNameCard | `nicknamecard/nicknamecardservice` | later 2026-12 | started late (its module came after the boot went on) |
| NewActivityService | `newactivity/newactivityservice` | later 2026-12 | started late (its module came after the boot went on) |
| PrettyImpressService | `prettyimpress/prettyimpressservice` | later 2026-06 | started late (its module came after the boot went on) |
| CampFightService | `campfight/campfightservice` | 2014 2014-09 | ready |

### `<sceneInitService>` (before the first room)

| Service | Module | Its file | Boot now |
| --- | --- | --- | --- |
| MessageBox | `messagebox/messagebox` | later 2026-05 | started late (its module came after the boot went on) |
| MoneyCatService | `moneycat/moneycat` | later 2024-06 | started late (its module came after the boot went on) |
| DoubleExchange | `interactext/activity20140613/doubleexchange/doubleexchange` | later 2016-06 | started late (its module came after the boot went on) |
| FamilyMonster | `familymonster/service/familymonster` | later 2016-06 | ready |
| CommonHud | `commonhud/commonhud` | later 2026-11 | ready |
| MarqueeService | `baseservice/marquee` | later 2026-02 | started late (its module came after the boot went on) |
| SecretStore | `secretstore/secretstore` | later 2023-06 | started late (its module came after the boot went on) |
| VipInviteService | `—` | not in the live table | waits (no answer it reads yet) |
| FamilyHegemony | `familyhegemony/familyhegemony` | later 2024-04 | init threw: Error #1009: Cannot access a property or method of a null object reference. |
| ClothesEffectService | `clotheseffect/clotheseffect` | 2014 2014-07 | started late (its module came after the boot went on) |
| DragonSoulService | `dragonsoul/dragonsoulservice` | later 2024-08 | started late (its module came after the boot went on) |
| PetFBService | `petfb/petfbservice` | later 2024-04 | started late (its module came after the boot went on) |
| AuctionService | `auction/auctionservice` | later 2023-08 | started late (its module came after the boot went on) |
| PreLoadService | `preload/preloadservice` | later 2017-12 | init threw: Error #1009: Cannot access a property or method of a null object reference. |
| NewStarWarshipService | `newstarwarship/newstarwarshipservice` | later 2015-03 | started late (its module came after the boot went on) |
| GoldDiamondClubService | `golddiamondclub/golddiamondclubservice` | later 2017-09 | started late (its module came after the boot went on) |
| PetCollection | `petcollectionv4/petcollection` | later 2026-12 | ready |
| OnePieceService | `onepiece/onepiece` | later 2025-04 | started late (its module came after the boot went on) |
| StarGodService | `stargodv3/stargodservice` | later 2026-12 | started late (its module came after the boot went on) |
| PetParkService | `petpark/petparkservice` | later 2025-01 | started late (its module came after the boot went on) |
| CampWarService | `campwar/campwar_service` | later 2014-01 | started late (its module came after the boot went on) |
| WarGodTest | `wargodtest/wargodtest_service` | later 2023-08 | started late (its module came after the boot went on) |
| DreamTeam | `dreamteam/dreamteam` | later 2025-04 | ready |

## The 2014 content that survives

Files uploaded before 2015 that the CDN still serves (16,757, 1,313 MB, `docs/ARCHIVE.md`), by
what they are. They need the services above (and the server's answers) before they can be shown.

| Content | 2014 files | Needs |
| --- | --: | --- |
| 交互 scripts of NPCs and activities (`interactext/`) | 1,018 | InteractService, InteractHelper, NpcService; the scenes |
| Battle effects, actions, buffs and backgrounds (`battleeffect/`, `battleaction/`, `battlebuffer/`, `battlebg/`) | 6,302 | used by the battles (above): the battle figures and skill effects of the 1,587 精灵 of 2014 |
| Activities of 2014 (`newactivityext/`, `commonhud/hudres/`, `chargeactivity/`, `zodiacchalleng/` …) | 306 | NewActivityService, CommonHud, each activity's server side |
| 精灵 (`fairy/`, `fairyicon/`, `fairyfb/`) | 202 | the fairy service of 2014 survives whole (`fairy/fairyservice`) |
| Items, clothes, pets' pictures (`item/`, `skin*/`, `suitview/`, `peticon/`, `petegg/`) | 6,305 | the material services (rebuilt), the user's bag on the server |
| Shops and catalogues (`rmbshoppingmall/`, `catalog/`, `shoppingpoint/`) | 203 | BuyMaterialService, ShoppingPointService, prices on the server |
| Quests (`taskext/`, `taskpanelres/`, `taskpanelbg/`, `tasktips/`, `aoqiguide/`) | 575 | TaskService, TaskExtManager, the task data (`task/taskdefines`) |
| NPC pictures (`npcview/`) | 414 | NpcService |
| Music (`music/`) | 23 | MusicService (2014, works with the scenes) |
| Message boxes, titles, bags, mounts (`messagebox/`, `title/`, `packview/`, `ride/`) | 952 | their services (TitleService, PackService, RideService) |
| Faces (`faceview/`) | 24 | FaceService (2014): the 表情 panel of the control bar asks for them; they do not show yet |
| 周刊, question bank, fossils, antiques, family monsters, clubs … | the rest | their services |

## Plan

Each step is done when the automated runs show it (`npm run e2e -- --login`,
`node server/test/e2e/scenes2014.mjs --map`); the tables above are regenerated from them
(`tools/boot_report.py`, `tools/scene_report.py`).

1. **Every boot service ready.** For each of the 113: read what its init waits for (the later
   module's code) and answer it in the server (`server/src/game/sfs2014/answers.ts`) with the
   values of a new player; fix what stops on an error:
   - later modules built on FairyGUI (`Illegal override of dispose`, `initComponents`: their
     panels extend FairyGUI's classes, which the 2014 client lacks; the chat, the HUD, the arena,
     the 精灵 collection): load the live FairyGUI library for them, or rebuild their 2014 panels;
   - `fl.controls.*` (Flash components a few later modules use, `TextArea`, `CellRenderer`) —
     take them from a library that has them;
   - the three services in no live row (`FamilyTaskService`, `TreasurePetFollowService`,
     `VipInviteService`) — rebuild, or leave out of the boot.
2. **The player in the room.** The clothes of a new player of 2014 (the starting outfit), walking
   and the other players (user variables `pt`, `ms`). The control bar and the chat are rebuilt;
   next, the panels its buttons open (table "The 2014 interface").
3. **The scenes that stop half way** (table above): each needs a later service whose module
   does not load yet (FairyGUI) or an answer of the server.
4. **精灵 and battles.** Battles and wild 精灵 work; next: catching, experience, evolution and
   skills learnt with the levels (from the pet dictionary's tables), the 精灵 bag's panel, the
   2014 精灵 system (`fairy/`).
5. **Quests and activities of 2014**, from the surviving files, newest first (September 2014).
6. **Saves**: export and import, as in aola-revival.
7. **More 2014 scene pictures**: a clean 2012–2014 screenshot of each scene of the town
   (中心大道, 商业街 …) would let `tools/restore_scene_art.py` put it back like 奥奇广场.
